param(
    [Parameter(Mandatory = $true)]
    [string]$SubscriptionId,
    [Parameter(Mandatory = $true)]
    [AllowEmptyCollection()]
    [string[]]$PreferredLocation = @(),
    [Parameter(Mandatory = $false)]
    [string[]]$AllowedEntraUserIds = @()
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
. (Join-Path $PSScriptRoot 'automation-common.ps1')
Write-Host "[lab] Shared preflight: subscription=$SubscriptionId; participants=$($AllowedEntraUserIds.Count)"
$runtime = Get-LabPlatformContext $SubscriptionId $PreferredLocation $AllowedEntraUserIds
$settings = $runtime.Settings
foreach ($helper in 'Get-MhhStableHash', 'Get-MhhLabUser') {
    if (-not (Get-Command $helper -ErrorAction SilentlyContinue)) { throw "Required platform helper unavailable: $helper" }
}
$suffix = Get-MhhStableHash -Value @($SubscriptionId) -Length 12
$resourceGroup = "rg-apbi-shared-$suffix"
$capacityName = "apbi$suffix"
$administrator = Get-LabCapacityAdministrator $AllowedEntraUserIds
$users = @($AllowedEntraUserIds | Sort-Object)
if ($users.Count -gt 1000) { throw 'The subnet address plan supports at most 1000 identities; this is not a measured F16 cohort limit.' }
$participantAdministrators = @(
    foreach ($userId in $users) {
        $labUser = @(Get-MhhLabUser -UserId $userId -ErrorAction Stop)
        if ($labUser.Count -ne 1 -or $labUser[0].Id -ne $userId -or
            [string]$labUser[0].UserPrincipalName -notmatch '^[^@\s]+@[^@\s]+$') {
            throw 'Cannot resolve an assigned participant to a capacity-administrator user identity.'
        }
        [string]$labUser[0].UserPrincipalName
    }
)
if (@($participantAdministrators | Select-Object -Unique).Count -ne $users.Count) {
    throw 'Assigned participants resolved to duplicate capacity-administrator user identities.'
}
$capacityAdministrators = @($administrator) + $participantAdministrators
# Permission-only rollout: retain ownership fingerprints for the unchanged roster and guest configuration.
$fingerprint = Get-LabFingerprint @{ settings = $settings; administrator = $administrator; users = $users }
$existing = @(Invoke-LabAzureOperation { Get-AzResourceGroup -ErrorAction Stop } 'Read shared resource group' |
    Where-Object ResourceGroupName -EQ $resourceGroup)
if ($existing.Count) {
    if (@(Get-LabTagMismatch $existing[0].Tags @{ LabConfig = $fingerprint }).Count) { throw 'Shared configuration or roster changed; inspect existing resources before migration.' }
    $region = Get-LabTagValue $existing[0].Tags 'LabRegion'
    if ($region -notin $runtime.Regions) { throw 'Existing shared region is not in the supplied preferred regions.' }
    $image = $settings.Image.Clone()
    $image.version = Get-LabTagValue $existing[0].Tags 'LabImageVersion'
} else {
    $selection = Get-LabRegionImage $SubscriptionId $runtime.Regions $settings
    $region = $selection.Region
    $image = $selection.Image
}
if ($image.version -notmatch '^\d+\.\d+\.\d+$') { throw 'Shared deployment did not retain an exact image version.' }
$tags = @{
    LabEvent = $settings.EventId; LabOwner = 'shared'; LabComponent = 'shared'
    LabConfig = $fingerprint; LabRegion = $region; LabImageVersion = $image.version
}
Assert-LabResourceGroup -Name $resourceGroup -Location $region -Tags $tags
# The deterministic name is subscription-wide, not participant- or event-derived.
$allCapacities = @(Invoke-LabAzureOperation { Get-AzResource -ResourceType 'Microsoft.Fabric/capacities' -ErrorAction Stop } 'Check subscription capacity collisions')
if (@($allCapacities | Where-Object { $_.Name -eq $capacityName -and $_.ResourceGroupName -ne $resourceGroup }).Count -gt 0) {
    throw 'The lab capacity name already exists outside its owned resource group; refusing adoption.'
}
$participantSubnets = @(
    for ($i = 0; $i -lt $users.Count; $i++) {
        $block = $i + 1
        @{
            name = 'participant-' + (Get-MhhStableHash -Value @($users[$i]) -Length 12)
            prefix = "10.90.$([int][Math]::Floor($block / 4)).$(($block % 4) * 64)/26"
        }
    }
)
$prefix = "/subscriptions/$SubscriptionId/resourceGroups/$resourceGroup/providers"
$required = @(
    @{ Id = "$prefix/Microsoft.Fabric/capacities/$capacityName"; ApiVersion = '2023-11-01'; Kind = 'Capacity' },
    @{ Id = "$prefix/Microsoft.Network/virtualNetworks/vnet-$suffix"; ApiVersion = '2024-05-01'; Kind = 'VirtualNetwork'; SubnetNames = @('AzureBastionSubnet') + @($participantSubnets.name) }
)
foreach ($resource in @(
    @{ Type = 'publicIPAddresses'; Name = "egress-$suffix" },
    @{ Type = 'natGateways'; Name = "nat-$suffix" },
    @{ Type = 'publicIPAddresses'; Name = "bastion-ip-$suffix" },
    @{ Type = 'bastionHosts'; Name = "bastion-$suffix" }
)) {
    $required += @{ Id = "$prefix/Microsoft.Network/$($resource.Type)/$($resource.Name)"; ApiVersion = '2024-05-01'; Kind = 'Resource' }
}
Invoke-LabConvergentDeployment -ResourceGroupName $resourceGroup -DeploymentName 'apbi-shared' `
    -Tags $tags -RequiredResources $required -TimeoutSeconds 900 -Deploy {
    Write-Host "[lab] Shared template: shared.bicep; deployment=apbi-shared; region=$region; imageVersion=$($image.version); participants=$($users.Count)"
    try {
        $deployment = Invoke-LabAzureOperation {
            New-AzResourceGroupDeployment -Name 'apbi-shared' -ResourceGroupName $resourceGroup `
                -TemplateFile (Join-Path $PSScriptRoot 'shared.bicep') -TemplateParameterObject @{
                    location = $region; capacityName = $capacityName; suffix = $suffix
                    capacityAdministrators = $capacityAdministrators; tags = $tags
                    participantSubnets = $participantSubnets
                    bastionScaleUnits = $settings.BastionScaleUnits
                } -Mode Incremental -ErrorAction Stop -Verbose:$false -Debug:$false
        } 'Shared F16 ARM deployment'
        if ($deployment.ProvisioningState -ne 'Succeeded') {
            Write-LabDeploymentDiagnostics $resourceGroup 'apbi-shared'
        }
        $deployment
    } catch {
        Write-LabDeploymentDiagnostics $resourceGroup 'apbi-shared'
        throw
    }
}
Write-Warning 'Infrastructure provisioned only. Organizers must verify Fabric assignment permissions, ItemCreation policy coverage, licenses and both host journeys before participant admission.'
Write-Warning "All $($users.Count) assigned participants are configured as administrators of ${capacityName}, alongside the deployment principal. They can change shared capacity settings and disrupt other participants; this is not a least-privilege capacity Contributor grant. Workspace creation tenant settings, licensing and live Fabric assignment still require verification."
@{ HackboxCredential = @{ name = 'Shared capacity'; value = $capacityName; note = "F16 in $resourceGroup. You are a capacity administrator; do not change shared capacity settings during the exercise. Create your workspace with Copilot in Challenge 1." } }
@{ HackboxCredential = @{ name = 'Shared Bastion'; value = "bastion-$suffix"; note = 'Browser RDP to private participant VMs. Shared NAT, Bastion and public endpoint charges are additional to F16.' } }
