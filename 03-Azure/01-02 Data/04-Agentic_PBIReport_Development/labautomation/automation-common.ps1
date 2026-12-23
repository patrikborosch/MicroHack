Set-StrictMode -Version Latest

function ConvertTo-LabCanonicalJson {
    param([Parameter(Mandatory)][object]$Value)
    # Canonical ordering makes hashes independent of JSON/object key order.
    function ConvertTo-CanonicalValue($Item) {
        if ($Item -is [System.Collections.IDictionary]) {
            $ordered = [ordered]@{}
            foreach ($key in @($Item.Keys | Sort-Object)) { $ordered[$key] = ConvertTo-CanonicalValue $Item[$key] }
            return $ordered
        }
        if ($Item -is [array]) { return ,@($Item | ForEach-Object { ConvertTo-CanonicalValue $_ }) }
        return $Item
    }
    return ConvertTo-CanonicalValue $Value | ConvertTo-Json -Depth 40 -Compress
}

function Get-LabFingerprint {
    param([Parameter(Mandatory)][object]$Value)
    $json = ConvertTo-LabCanonicalJson $Value
    return [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($json))).ToLowerInvariant()
}

function Assert-LabPublicUri {
    param([string]$Value)
    $uri = $null
    if (-not [uri]::TryCreate($Value, [UriKind]::Absolute, [ref]$uri) -or $uri.Scheme -ne 'https' -or
        $uri.UserInfo -or $uri.Query -or $uri.Fragment -or $uri.IsLoopback -or -not $uri.IsDefaultPort -or $uri.HostNameType -ne 'Dns') {
        throw 'Assets must use public HTTPS DNS URLs without credentials, query strings or fragments.'
    }
}

function Read-LabSettings {
    $settings = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'lab-settings.psd1')
    if ($settings.SourceRef -notmatch '^[a-f0-9]{40}$') { throw 'Student source must use an immutable commit.' }
    if ($settings.PackagePolicy -ne 'latest-stable-at-provisioning') { throw 'Unsupported package policy.' }
    return $settings
}

function Get-LabPlatformContext {
    param([string]$SubscriptionId, [string[]]$PreferredLocation, [string[]]$AllowedEntraUserIds)
    if ($SubscriptionId -notmatch '^[a-fA-F0-9-]{36}$') { throw 'A platform subscription ID is required.' }
    if ($AllowedEntraUserIds.Count -eq 0 -or
        @($AllowedEntraUserIds | Select-Object -Unique).Count -ne $AllowedEntraUserIds.Count -or
        @($AllowedEntraUserIds | Where-Object { $_ -notmatch '^[a-fA-F0-9-]{36}$' }).Count) {
        throw 'Platform participant IDs must be nonempty, unique GUIDs.'
    }
    $context = Invoke-LabAzureOperation { Get-AzContext -ErrorAction Stop } 'Read Azure context'
    if ($context.Subscription.Id -ne $SubscriptionId) { throw 'Azure context subscription mismatch; hooks never authenticate or switch context.' }
    $settings = Read-LabSettings
    $regions = @($PreferredLocation | ForEach-Object { $_.Split(',') } |
        ForEach-Object { $_.Trim().ToLowerInvariant() } | Where-Object { $_ } | Select-Object -Unique)
    if ($regions.Count -eq 0) { $regions = @($settings.DefaultRegion) }
    foreach ($region in $regions) {
        if ($region -notmatch '^[a-z0-9]+$') { throw 'Invalid preferred Azure region.' }
    }
    foreach ($provider in 'Microsoft.Fabric', 'Microsoft.Compute', 'Microsoft.Network') {
        $registration = @(Invoke-LabAzureOperation { Get-AzResourceProvider -ProviderNamespace $provider -ErrorAction Stop } 'Read resource-provider registration' -RetryRead)
        if (@($registration | Where-Object RegistrationState -EQ 'Registered').Count -eq 0) {
            if (@($registration | Where-Object RegistrationState -EQ 'Registering').Count -eq 0) {
                $null = Invoke-LabAzureOperation { Register-AzResourceProvider -ProviderNamespace $provider -ErrorAction Stop } "Register $provider"
            }
            $registered = $false
            $deadline = [DateTimeOffset]::UtcNow.AddMinutes(10)
            for ($attempt = 0; $attempt -lt 120; $attempt++) {
                $remaining = [int][Math]::Floor(($deadline - [DateTimeOffset]::UtcNow).TotalSeconds)
                if ($remaining -lt 1) { break }
                Start-Sleep -Seconds ([Math]::Min(5, $remaining))
                $registration = @(Invoke-LabAzureOperation { Get-AzResourceProvider -ProviderNamespace $provider -ErrorAction Stop } "Wait for $provider registration" -RetryRead)
                if (@($registration | Where-Object RegistrationState -EQ 'Registered').Count -gt 0) {
                    $registered = $true
                    break
                }
            }
            if (-not $registered) { throw "$provider did not become Registered within the registration wait limit. No lab deployment was started; inspect provider registration before retrying." }
        }
    }
    return @{ Settings = $settings; Regions = $regions; Context = $context }
}

function Get-LabCapacityAdministrator {
    param([string[]]$ParticipantIds)
    # Read only the caller's oid claim; no Graph directory permission is required.
    $access = Invoke-LabAzureOperation { Get-AzAccessToken -ResourceUrl 'https://management.azure.com/' -ErrorAction Stop } 'Resolve deployment principal'
    $credential = $null
    try {
        $token = if ($access.Token -is [securestring]) {
            $credential = [pscredential]::new('token', $access.Token)
            $credential.GetNetworkCredential().Password
        } else { [string]$access.Token }
        $part = $token.Split('.')[1].Replace('-', '+').Replace('_', '/')
        $part = $part.PadRight($part.Length + ((4 - $part.Length % 4) % 4), '=')
        $claims = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($part)) | ConvertFrom-Json
        $objectId = [string]$claims.oid
        if ($objectId -notmatch '^[a-fA-F0-9-]{36}$' -or $objectId -in $ParticipantIds) {
            throw 'Deployment principal must be a nonparticipant capacity administrator.'
        }
        return $objectId
    } finally { $token = $null; $credential = $null; $access = $null }
}

function Get-LabRegionImage {
    param([string]$SubscriptionId, [string[]]$Regions, [hashtable]$Settings)
    $fabricSkus = @()
    $next = "/subscriptions/$SubscriptionId/providers/Microsoft.Fabric/skus?api-version=2023-11-01"
    for ($page = 0; $next; $page++) {
        if ($page -ge 20) { throw 'Fabric SKU metadata pagination exceeded its bound.' }
        $fabric = Invoke-LabArmRequest -Path $next
        $fabricSkus += @($fabric.value)
        $next = if ($fabric.ContainsKey('nextLink')) { $fabric.nextLink } else { $null }
        if ($next) {
            $next = ConvertTo-LabArmPath $next
            if ((($next.Split('?')[0] -split '/')[2]) -ne $SubscriptionId) {
                throw 'Fabric SKU pagination changed subscription.'
            }
        }
    }
    $network = Invoke-LabAzureOperation { Get-AzResourceProvider -ProviderNamespace 'Microsoft.Network' -ErrorAction Stop } 'Read network regions' -RetryRead
    $bastionLocations = @($network.ResourceTypes | Where-Object ResourceTypeName -EQ 'bastionHosts' | ForEach-Object Locations |
        ForEach-Object { $_.Replace(' ', '').ToLowerInvariant() })
    foreach ($region in $Regions) {
        $sku = @($fabricSkus | Where-Object {
            $_.name -eq 'F16' -and $region -in @($_.locations | ForEach-Object { $_.Replace(' ', '').ToLowerInvariant() })
        })
        if ($sku.Count -eq 0 -or $region -notin $bastionLocations) {
            Write-Warning "Skipping ${region}: F16 or Bastion is unavailable in provider metadata."
            continue
        }
        $image = $Settings.Image
        $versions = Invoke-LabArmRequest -Path "/subscriptions/$SubscriptionId/providers/Microsoft.Compute/locations/$region/publishers/$($image.publisher)/artifacttypes/vmimage/offers/$($image.offer)/skus/$($image.sku)/versions?api-version=2024-03-01"
        $available = @($versions | Where-Object name -Match '^\d+\.\d+\.\d+$' | Sort-Object { [version]$_.name } -Descending)
        if ($available.Count -eq 0) { Write-Warning "Skipping ${region}: Windows image has no available version."; continue }
        $resolved = $image.Clone()
        $resolved.version = $available[0].name
        return @{ Region = $region; Image = $resolved }
    }
    throw 'No preferred region advertises F16, Bastion and the Windows image. Check region availability; no paid deployment was attempted.'
}

function Get-LabGuestConfiguration {
    param([hashtable]$Settings)
    $files = Get-Content -LiteralPath (Join-Path $PSScriptRoot 'student-files.json') -Raw | ConvertFrom-Json -AsHashtable
    return @{
        bootstrap = Get-LabFingerprint @{ script = (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'bootstrap.ps1') -Raw).Replace("`r`n", "`n") }
        source = @{ ref = $Settings.SourceRef; files = $files }
        packagePolicy = $Settings.PackagePolicy
        scripts = @{
            resolver = (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'resolve-packages.ps1') -Raw).Replace("`r`n", "`n")
            initializer = (Get-Content -LiteralPath (Join-Path $PSScriptRoot 'initialize-user.ps1') -Raw).Replace("`r`n", "`n")
        }
    }
}

function ConvertTo-LabGuestConfigurationParameter {
    param([Parameter(Mandatory)][object]$Configuration)
    $utf8 = [Text.UTF8Encoding]::new($false, $true)
    try { $bytes = $utf8.GetBytes((ConvertTo-LabCanonicalJson $Configuration)) }
    catch [Text.EncoderFallbackException] { throw 'Guest configuration is not valid UTF-8.' }
    if ($bytes.Length -gt 256KB) { throw 'Guest configuration expanded size limit exceeded.' }
    $output = [IO.MemoryStream]::new()
    try {
        $gzip = [IO.Compression.GZipStream]::new($output, [IO.Compression.CompressionLevel]::Optimal, $true)
        try { $gzip.Write($bytes, 0, $bytes.Length) } finally { $gzip.Dispose() }
        $compressed = $output.ToArray()
    } finally { $output.Dispose() }
    $inputStream = [IO.MemoryStream]::new($compressed, $false)
    $roundTrip = [IO.MemoryStream]::new()
    try {
        $gzip = [IO.Compression.GZipStream]::new($inputStream, [IO.Compression.CompressionMode]::Decompress, $true)
        try { $gzip.CopyTo($roundTrip) } finally { $gzip.Dispose() }
        if ([Convert]::ToBase64String($roundTrip.ToArray()) -cne [Convert]::ToBase64String($bytes)) {
            throw 'Guest configuration compression round-trip failed.'
        }
    } finally { $roundTrip.Dispose(); $inputStream.Dispose() }
    $checksum = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($compressed)).ToLowerInvariant()
    $parameter = 'gzip-v1:' + $checksum + ':' + [Convert]::ToBase64String($compressed)
    # Windows limits the entire process command line to 32,767 UTF-16 characters.
    if ($parameter.Length -gt 16384) { throw 'Protected guest configuration exceeds the 16384-character transport budget; no deployment was started.' }
    return $parameter
}

function ConvertTo-LabDiagnosticText {
    param([AllowEmptyString()][string]$Text, [object[]]$SensitiveValues = @())
    foreach ($value in $SensitiveValues) {
        $plain = if ($value -is [securestring]) { [pscredential]::new('redact', $value).GetNetworkCredential().Password } else { [string]$value }
        if ($plain) {
            $Text = $Text.Replace($plain, '[REDACTED]')
            $escaped = ConvertTo-Json -InputObject $plain -Compress
            $Text = $Text.Replace($escaped.Substring(1, $escaped.Length - 2), '[REDACTED]')
            $Text = $Text.Replace([uri]::EscapeDataString($plain), '[REDACTED]')
        }
        $plain = $null
    }
    $Text = [regex]::Replace($Text, '(?i)\bBearer\s+[^\s"''<>]+', 'Bearer [REDACTED]')
    $Text = [regex]::Replace($Text, '\beyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\b', '[REDACTED_TOKEN]')
    $Text = [regex]::Replace($Text, '(?i)(["'']?(?:\w*password|\w*secret|access_token|refresh_token|token|authorization|api_?key|accountKey|sharedAccessKey|sasToken|sig|ConfigurationBase64|bootstrapConfigurationBase64)["'']?\s*[:=]\s*)("(?:\\.|[^"\\])*"|''(?:\\.|[^''\\])*''|[^\s,;}]+)', '$1[REDACTED]')
    $Text = [regex]::Replace($Text, '(?i)(https?://[^\s"''<>?]+)\?[^\s"''<>]+', '$1?[REDACTED_QUERY]')
    $Text = [regex]::Replace($Text, '[A-Za-z0-9+/=_-]{512,}', '[REDACTED_PAYLOAD]')
    $Text = [regex]::Replace($Text, '[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]', '')
    $Text = $Text.Replace("`r", '').Replace("`n", ' | ')
    if ($Text.Length -gt 3000) { $Text = $Text.Substring(0, 3000) + ' [TRUNCATED]' }
    return $Text
}

function Write-LabExceptionDiagnostic {
    param([Management.Automation.ErrorRecord]$Record, [object[]]$SensitiveValues = @())
    Write-Host ('[lab:error] ErrorId: ' + (ConvertTo-LabDiagnosticText $Record.FullyQualifiedErrorId $SensitiveValues))
    $exception = $Record.Exception
    for ($depth = 0; $exception -and $depth -lt 8; $depth++) {
        Write-Host ("[lab:error] Exception[$depth] $($exception.GetType().FullName): " +
            (ConvertTo-LabDiagnosticText $exception.Message $SensitiveValues))
        $exception = $exception.InnerException
    }
    if ($Record.ErrorDetails) {
        Write-Host ('[lab:error] Details: ' + (ConvertTo-LabDiagnosticText $Record.ErrorDetails.Message $SensitiveValues))
    }
    if ($Record.InvocationInfo) {
        Write-Host ("[lab:error] Source: $([IO.Path]::GetFileName($Record.InvocationInfo.ScriptName)):$($Record.InvocationInfo.ScriptLineNumber)")
    }
}

function Write-LabDeploymentDiagnostics {
    param([string]$ResourceGroupName, [string]$DeploymentName, [object[]]$SensitiveValues = @())
    Write-Host "[lab:diagnostic] Inspecting deployment $DeploymentName in $ResourceGroupName (read-only)."
    try {
        $deployment = Invoke-LabAzureOperation {
            Get-AzResourceGroupDeployment -ResourceGroupName $ResourceGroupName -Name $DeploymentName -ErrorAction Stop
        } 'Read failed deployment metadata' -SensitiveValues $SensitiveValues
        foreach ($name in 'DeploymentName', 'ProvisioningState', 'CorrelationId', 'Timestamp') {
            $property = $deployment.PSObject.Properties[$name]
            if ($property -and $null -ne $property.Value) {
                Write-Host ("[lab:diagnostic] ${name}: " + (ConvertTo-LabDiagnosticText ([string]$property.Value) $SensitiveValues))
            }
        }
    } catch {
        Write-Host '[lab:diagnostic] Deployment metadata unavailable; validation or a local client failure may have occurred before ARM recorded the deployment. Original failure retained.'
    }
    try {
        $operations = @(Invoke-LabAzureOperation {
            Get-AzResourceGroupDeploymentOperation -ResourceGroupName $ResourceGroupName -DeploymentName $DeploymentName -ErrorAction Stop
        } 'Read failed deployment operations' -SensitiveValues $SensitiveValues)
        if ($operations.Count -eq 0) { Write-Host '[lab:diagnostic] ARM returned no recorded deployment operations.' }
        foreach ($operation in @($operations | Select-Object -Last 30)) {
            $properties = if ($operation.PSObject.Properties['Properties']) { $operation.Properties } else { $operation }
            foreach ($name in 'OperationId', 'ProvisioningOperation', 'ProvisioningState', 'StatusCode', 'Timestamp', 'ServiceRequestId') {
                $property = $properties.PSObject.Properties[$name]
                if (-not $property) { $property = $operation.PSObject.Properties[$name] }
                if ($property -and $null -ne $property.Value) {
                    Write-Host ("[lab:operation] ${name}: " + (ConvertTo-LabDiagnosticText ([string]$property.Value) $SensitiveValues))
                }
            }
            $target = $properties.PSObject.Properties['TargetResource']
            if ($target -and $target.Value) {
                foreach ($name in 'Id', 'ResourceType') {
                    $property = $target.Value.PSObject.Properties[$name]
                    if ($property) {
                        Write-Host ("[lab:operation] Target ${name}: " + (ConvertTo-LabDiagnosticText ([string]$property.Value) $SensitiveValues))
                    }
                }
            }
            $status = $properties.PSObject.Properties['StatusMessage']
            if ($status -and $null -ne $status.Value) {
                $text = if ($status.Value -is [string]) { $status.Value } else { ConvertTo-Json -InputObject $status.Value -Depth 10 -Compress }
                Write-Host ('[lab:operation] StatusMessage: ' + (ConvertTo-LabDiagnosticText $text $SensitiveValues))
            }
        }
    } catch {
        Write-Host '[lab:diagnostic] Deployment operation inspection failed; original deployment failure retained.'
    }
}

function Test-LabTransientReadException {
    param([Exception]$Exception)
    $transient = $false
    for ($current = $Exception; $null -ne $current; $current = $current.InnerException) {
        if ($current -is [UnauthorizedAccessException] -or $current -is [ArgumentException] -or
            $current -is [Security.Authentication.AuthenticationException]) { return $false }
        if ($current -is [Net.Http.HttpRequestException] -and $null -ne $current.StatusCode) {
            if ([int]$current.StatusCode -notin 408, 429, 500, 502, 503, 504) { return $false }
            $transient = $true
        }
        if ($current -is [TimeoutException] -or
            ($current -is [Net.Sockets.SocketException] -and $current.SocketErrorCode -in
                [Net.Sockets.SocketError]::ConnectionReset, [Net.Sockets.SocketError]::ConnectionAborted,
                [Net.Sockets.SocketError]::NetworkReset, [Net.Sockets.SocketError]::TimedOut)) {
            $transient = $true
        }
    }
    return $transient
}

function Invoke-LabAzureOperation {
    param([scriptblock]$Operation, [string]$Description, [object[]]$SensitiveValues = @(), [switch]$RetryRead)
    $timer = [Diagnostics.Stopwatch]::StartNew()
    Write-Host "[lab] $([DateTimeOffset]::UtcNow.ToString('o')) START $Description"
    $attempt = 0
    $maxAttempts = if ($RetryRead) { 4 } else { 1 }
    try {
        if (Get-Command Update-MhhToken -ErrorAction SilentlyContinue) { Update-MhhToken | Out-Null }
        for ($attempt = 1; $attempt -le $maxAttempts; $attempt++) {
            try {
                if ($RetryRead) {
                    # Discard partial output from a failed read before retrying it.
                    $result = @(& $Operation 3>$null 4>$null 5>$null 6>$null)
                    Write-Host "[lab] DONE $Description ($([Math]::Round($timer.Elapsed.TotalSeconds, 1))s)"
                    return $result
                }
                & $Operation 3>$null 4>$null 5>$null 6>$null
                Write-Host "[lab] DONE $Description ($([Math]::Round($timer.Elapsed.TotalSeconds, 1))s)"
                return
            } catch {
                if (-not $RetryRead -or $attempt -ge $maxAttempts -or
                    -not (Test-LabTransientReadException $_.Exception)) { throw }
                $delay = [int](1000 * [Math]::Pow(2, $attempt)) + (Get-Random -Minimum 0 -Maximum 501)
                Write-Warning "$Description transient read failure (attempt $attempt/$maxAttempts); retrying in $delay ms."
                Start-Sleep -Milliseconds $delay
            }
        }
    }
    catch {
        Write-Host "[lab:error] FAILED $Description ($([Math]::Round($timer.Elapsed.TotalSeconds, 1))s)"
        Write-LabExceptionDiagnostic $_ -SensitiveValues $SensitiveValues
        $detail = if ($RetryRead) { " Read attempts: $attempt/$maxAttempts; exception type: $($_.Exception.GetType().FullName)." } else { '' }
        throw [InvalidOperationException]::new("$Description failed.$detail See redacted [lab:error] and [lab:diagnostic] entries above.")
    }
}

function Get-LabTagMismatch {
    param([System.Collections.IDictionary]$Actual, [hashtable]$Expected)
    foreach ($key in $Expected.Keys) {
        # Azure tag names are case-insensitive, unlike SDK Dictionary<string,string> keys.
        $keys = @(if ($Actual) { $Actual.Keys | Where-Object { $_ -ieq $key } })
        if ($keys.Count -eq 0) { "$key (missing)" }
        elseif ($keys.Count -ne 1) { "$key (ambiguous)" }
        elseif ($Actual[$keys[0]] -ne $Expected[$key]) { "$key (different)" }
    }
}

function Get-LabTagValue {
    param([System.Collections.IDictionary]$Tags, [string]$Name)
    $keys = @(if ($Tags) { $Tags.Keys | Where-Object { $_ -ieq $Name } })
    if ($keys.Count -ne 1) { throw "Required tag $Name is missing or ambiguous." }
    return $Tags[$keys[0]]
}

function Wait-LabDeploymentState {
    param(
        [string]$ResourceGroupName, [string]$DeploymentName, [hashtable]$Tags,
        [hashtable[]]$RequiredResources, [string]$ImplicitVmId = '',
        [ValidateRange(1, 6000)][int]$TimeoutSeconds = 6000,
        [ValidateRange(1, 1200)][int]$MaxChecks = 1200
    )
    $timer = [Diagnostics.Stopwatch]::StartNew()
    for ($check = 0; $check -lt $MaxChecks; $check++) {
        if ($timer.Elapsed.TotalSeconds -ge $TimeoutSeconds) { break }
        Assert-LabResourceGroup -Name $ResourceGroupName -Tags $Tags -ImplicitVmId $ImplicitVmId
        $records = @(Invoke-LabAzureOperation {
            Get-AzResourceGroupDeployment -ResourceGroupName $ResourceGroupName -ErrorAction Stop
        } 'Read deployment state' -RetryRead | Where-Object DeploymentName -EQ $DeploymentName)
        if ($records.Count -gt 1) { throw 'Ambiguous deployment state.' }
        $deploymentState = if ($records.Count) { [string]$records[0].ProvisioningState } else { 'Missing' }
        if ($deploymentState -notin 'Missing', 'Succeeded', 'Failed', 'Canceled', 'Cancelled', 'Accepted', 'Running', 'Ready', 'Creating', 'Updating') {
            throw 'Unknown deployment state; no deployment was replayed.'
        }
        $pending = $deploymentState -in 'Accepted', 'Running', 'Ready', 'Creating', 'Updating'
        $complete = $true
        $resources = @(Invoke-LabAzureOperation { Get-AzResource -ResourceGroupName $ResourceGroupName -ErrorAction Stop } 'Read required resources' -RetryRead)
        $queue = [Collections.Queue]::new()
        foreach ($spec in $RequiredResources) { $queue.Enqueue($spec) }
        while ($queue.Count) {
            $spec = $queue.Dequeue()
            $matches = @($resources | Where-Object ResourceId -EQ $spec.Id)
            if ($matches.Count -eq 0) { $complete = $false; continue }
            if ($matches.Count -ne 1) { throw 'Ambiguous required resource identity.' }
            $path = "$($spec.Id)?api-version=$($spec.ApiVersion)"
            if ($spec.Kind -eq 'Bootstrap') { $path += '&$expand=instanceView' }
            $remaining = [int][Math]::Floor($TimeoutSeconds - $timer.Elapsed.TotalSeconds)
            if ($remaining -lt 1) { throw 'Required deployment completion timed out.' }
            $detail = Invoke-LabArmRequest -Path $path -ReadState -TimeoutSeconds ([Math]::Min(300, $remaining))
            $properties = $detail.properties
            $state = if ($properties.ContainsKey('provisioningState')) { [string]$properties.provisioningState } else { '' }
            if ($state -in 'Creating', 'Updating', 'Accepted', 'Running', 'InProgress', 'Deleting') {
                $pending = $true; $complete = $false; continue
            }
            if ($state -in 'Failed', 'Canceled', 'Cancelled') { $complete = $false; continue }
            if ($state -ne 'Succeeded') { throw "Required resource provisioning state is unknown: $($spec.Id)." }
            switch ($spec.Kind) {
                'Bootstrap' {
                    if (-not $properties.ContainsKey('instanceView') -or -not $properties.instanceView -or
                        -not $properties.instanceView.ContainsKey('executionState')) { throw 'Bootstrap completion is unknown; no deployment was replayed.' }
                    $execution = [string]$properties.instanceView.executionState
                    if ($execution -in 'Pending', 'Running') { $pending = $true; $complete = $false }
                    elseif ($execution -in 'Failed', 'Canceled', 'Cancelled', 'TimedOut') { $complete = $false }
                    elseif ($execution -eq 'Succeeded') {
                        $exitCode = 0
                        if (-not $properties.instanceView.ContainsKey('exitCode') -or
                            -not [int]::TryParse([string]$properties.instanceView.exitCode, [ref]$exitCode)) { throw 'Bootstrap exit status is unknown.' }
                        if ($exitCode -ne 0) { $complete = $false }
                    } else { throw 'Unknown bootstrap execution state.' }
                }
                'VirtualMachine' {
                    if (-not $properties.ContainsKey('storageProfile') -or -not $properties.storageProfile.ContainsKey('osDisk') -or
                        -not $properties.storageProfile.osDisk.ContainsKey('managedDisk') -or
                        -not $properties.storageProfile.osDisk.managedDisk.ContainsKey('id')) { throw 'VM OS disk identity is unknown.' }
                    $diskId = [string]$properties.storageProfile.osDisk.managedDisk.id
                    $groupPrefix = $spec.Id.Substring(0, $spec.Id.IndexOf('/providers/', [StringComparison]::OrdinalIgnoreCase))
                    if (-not $diskId.StartsWith("$groupPrefix/providers/Microsoft.Compute/disks/", [StringComparison]::OrdinalIgnoreCase)) { throw 'VM OS disk is outside its owned resource group.' }
                    $queue.Enqueue(@{ Id = $diskId; ApiVersion = '2024-03-02'; Kind = 'Disk'; VmId = $spec.Id })
                }
                'Disk' {
                    if (-not $detail.ContainsKey('managedBy') -or $detail.managedBy -ne $spec.VmId) { throw 'OS disk is not attached to its expected owned VM.' }
                }
                'Capacity' {
                    if (-not $detail.ContainsKey('sku') -or $detail.sku.name -ne 'F16' -or -not $properties.ContainsKey('state')) { throw 'Shared F16 readiness is unknown.' }
                    if ($properties.state -in 'Paused', 'Suspended', 'Deleted', 'Failed') { throw 'Shared capacity is not active; inspect its state before retrying.' }
                    if ($properties.state -ne 'Active') {
                        if ($properties.state -notin 'Provisioning', 'Creating', 'Updating', 'Resuming', 'Scaling') { throw 'Unknown shared capacity state.' }
                        $pending = $true; $complete = $false
                    }
                }
                'VirtualNetwork' {
                    if (-not $properties.ContainsKey('subnets')) { throw 'Shared subnet readiness is unknown.' }
                    foreach ($name in $spec.SubnetNames) {
                        $subnet = @($properties.subnets | Where-Object name -EQ $name)
                        if ($subnet.Count -eq 0) { $complete = $false; continue }
                        if ($subnet.Count -ne 1) { throw 'Ambiguous shared subnet identity.' }
                        $subnetState = $subnet[0].properties.provisioningState
                        if ($subnetState -in 'Creating', 'Updating', 'Deleting') { $pending = $true; $complete = $false }
                        elseif ($subnetState -in 'Failed', 'Canceled', 'Cancelled') { $complete = $false }
                        elseif ($subnetState -ne 'Succeeded') { throw 'Shared subnet provisioning state is unknown.' }
                    }
                }
            }
        }
        if (-not $pending) { return @{ Complete = $complete; DeploymentState = $deploymentState } }
        if ($timer.Elapsed.TotalSeconds + 5 -ge $TimeoutSeconds) { break }
        Start-Sleep -Seconds 5
    }
    throw 'Required deployment completion timed out; inspect status before rerunning. No pending deployment was replayed.'
}

function Invoke-LabConvergentDeployment {
    param(
        [string]$ResourceGroupName, [string]$DeploymentName, [hashtable]$Tags,
        [hashtable[]]$RequiredResources, [string]$ImplicitVmId = '', [scriptblock]$Deploy,
        [ValidateRange(1, 6000)][int]$TimeoutSeconds = 6000
    )
    $stateArgs = @{
        ResourceGroupName = $ResourceGroupName; DeploymentName = $DeploymentName
        Tags = $Tags; RequiredResources = $RequiredResources; ImplicitVmId = $ImplicitVmId; TimeoutSeconds = $TimeoutSeconds
    }
    $before = Wait-LabDeploymentState @stateArgs
    if ($before.Complete) {
        if ($before.DeploymentState -in 'Failed', 'Canceled', 'Cancelled') {
            Write-Warning 'Earlier deployment record is unsuccessful, but all required current resource and execution states are verified successful.'
        }
        return
    }
    # Submit once. A transport failure can mean ARM accepted the mutation.
    $submissionFailed = $false
    $submissionState = ''
    try {
        $submission = & $Deploy
        if ($null -ne $submission -and $submission.PSObject.Properties['ProvisioningState']) {
            $submissionState = [string]$submission.ProvisioningState
        }
    } catch {
        $submissionFailed = $true
        Write-Warning 'Deployment submission reported an error; verifying final state without replaying the submission.'
    }
    $after = Wait-LabDeploymentState @stateArgs
    if ($submissionState -in 'Failed', 'Canceled', 'Cancelled') { throw 'Deployment did not complete successfully; the submitted operation failed or was cancelled.' }
    if (-not $after.Complete -or $after.DeploymentState -ne 'Succeeded') {
        throw "Deployment did not complete successfully. Required final state was not verified; deployment state: $($after.DeploymentState)."
    }
    if ($submissionFailed) { Write-Warning 'Deployment submission reported an error; ARM deployment and all required final states are now verified successful. No submission was replayed.' }
}

function Assert-LabResourceGroup {
    param([string]$Name, [string]$Location, [hashtable]$Tags, [switch]$ClaimEmpty, [string]$ImplicitVmId = '')
    $groups = @(Invoke-LabAzureOperation { Get-AzResourceGroup -ErrorAction Stop } 'List resource groups')
    $group = @($groups | Where-Object ResourceGroupName -EQ $Name)
    if ($group.Count -eq 0) {
        if ($ClaimEmpty) { throw 'Participant resource group must already be provisioned by the platform.' }
        $null = Invoke-LabAzureOperation { New-AzResourceGroup -Name $Name -Location $Location -Tag $Tags -ErrorAction Stop } 'Create owned shared resource group'
        return
    }
    # An RG's metadata location need not match its resources' deployment region.
    $resources = @(Invoke-LabAzureOperation { Get-AzResource -ResourceGroupName $Name -ErrorAction Stop } 'Inspect resource ownership')
    $existingTags = $group[0].Tags
    $hasOwnershipTag = $existingTags -and @($existingTags.Keys | Where-Object { $_ -iin $Tags.Keys }).Count -gt 0
    $isEmptyClaim = $ClaimEmpty -and $resources.Count -eq 0 -and -not $hasOwnershipTag
    if (-not $isEmptyClaim) {
        $mismatch = @(Get-LabTagMismatch $existingTags $Tags)
        if ($mismatch.Count) { throw "Resource group ownership/configuration collision; refusing adoption. Tag checks: $($mismatch -join ', ')." }
    }
    foreach ($resource in $resources) {
        $hasResourceOwnershipTag = $resource.Tags -and @($resource.Tags.Keys | Where-Object { $_ -iin $Tags.Keys }).Count -gt 0
        if ($ImplicitVmId -and $resource.ResourceType -eq 'Microsoft.Compute/disks' -and -not $hasResourceOwnershipTag) {
            $owningVm = @($resources | Where-Object ResourceId -EQ $ImplicitVmId)
            if ($owningVm.Count -ne 1) { throw 'Implicit disk has no matching owned VM.' }
            $mismatch = @(Get-LabTagMismatch $owningVm[0].Tags $Tags)
            if ($mismatch.Count) { throw "Implicit disk VM ownership mismatch. Tag checks: $($mismatch -join ', ')." }
            $disk = Invoke-LabArmRequest -Path "$($resource.ResourceId)?api-version=2024-03-02"
            if (-not $disk.ContainsKey('managedBy') -or $disk.managedBy -ne $ImplicitVmId) { throw 'Implicit disk is not attached to its expected owned VM.' }
            $null = Invoke-LabAzureOperation {
                Update-AzTag -ResourceId $resource.ResourceId -Operation Merge -Tag $Tags -ErrorAction Stop
            } 'Tag verified implicit VM disk'
            continue
        }
        $mismatch = @(Get-LabTagMismatch $resource.Tags $Tags)
        if ($mismatch.Count) {
            $resourceType = if ($resource.PSObject.Properties['ResourceType']) { $resource.ResourceType } else { 'unavailable' }
            $resourceId = if ($resource.PSObject.Properties['ResourceId']) { $resource.ResourceId } else { 'unavailable' }
            throw "Existing resource ownership/configuration collision. Resource type: $resourceType; resource ID: $resourceId. Tag checks: $($mismatch -join ', ')."
        }
    }
    if ($isEmptyClaim) {
        $merged = @{}
        if ($existingTags) { foreach ($key in $existingTags.Keys) { $merged[$key] = $existingTags[$key] } }
        foreach ($key in $Tags.Keys) { $merged[$key] = $Tags[$key] }
        $null = Invoke-LabAzureOperation { Set-AzResourceGroup -Name $Name -Tag $merged -ErrorAction Stop } 'Claim empty participant resource group'
    }
}

function Get-LabRetryDelay {
    param([object]$RetryAfter, [int]$DefaultSeconds = 5)
    if ([string]::IsNullOrWhiteSpace([string]$RetryAfter)) { return $DefaultSeconds }
    $seconds = 0
    if ([int]::TryParse([string]$RetryAfter, [ref]$seconds)) { return [Math]::Max(1, $seconds) }
    $date = [DateTimeOffset]::MinValue
    if ([DateTimeOffset]::TryParse([string]$RetryAfter, [ref]$date)) {
        return [Math]::Max(1, [int][Math]::Ceiling(($date - [DateTimeOffset]::UtcNow).TotalSeconds))
    }
    throw 'Invalid ARM Retry-After header.'
}

function ConvertTo-LabArmPath {
    param([string]$Value)
    if ($Value.StartsWith('/subscriptions/', [StringComparison]::OrdinalIgnoreCase) -and $Value -notmatch '\.\.|[\\#]|%(2e|2f|5c)') { return $Value }
    $uri = $null
    if ([uri]::TryCreate($Value, [UriKind]::Absolute, [ref]$uri) -and $uri.Scheme -eq 'https' -and
        $uri.Host -eq 'management.azure.com' -and $uri.IsDefaultPort -and -not $uri.UserInfo -and -not $uri.Fragment) {
        return ConvertTo-LabArmPath $uri.PathAndQuery
    }
    throw 'Untrusted ARM polling URL.'
}

function Get-LabResponseHeader {
    param([object]$Headers, [string]$Name)
    if ($null -eq $Headers) { return $null }
    $values = $null
    if ($Headers -is [Net.Http.Headers.HttpHeaders]) {
        if (-not $Headers.TryGetValues($Name, [ref]$values)) { return $null }
    } elseif ($Headers -is [System.Collections.IDictionary]) {
        $keys = @($Headers.Keys | Where-Object { $_ -ieq $Name })
        if ($keys.Count -eq 0) { return $null }
        $values = $Headers[$keys[0]]
    } else { throw 'Unsupported ARM response header type.' }
    $entries = @($values)
    if ($entries.Count -ne 1 -or [string]::IsNullOrWhiteSpace([string]$entries[0])) {
        throw "Invalid ARM $Name header."
    }
    return [string]$entries[0]
}

function Invoke-LabArmRequest {
    param(
        [ValidateSet('GET', 'POST', 'PUT', 'DELETE')][string]$Method = 'GET',
        [Parameter(Mandatory)][string]$Path,
        [ValidateRange(1, 3600)][int]$TimeoutSeconds = 900,
        [ValidateRange(1, 600)][int]$MaxRequests = 120,
        [switch]$ReadState
    )
    if ($ReadState -and $Method -ne 'GET') { throw 'State inspection only supports GET.' }
    $pathToPoll = ConvertTo-LabArmPath $Path
    $subscriptionPrefix = ($pathToPoll.Split('?')[0] -split '/')[2]
    $timer = [Diagnostics.Stopwatch]::StartNew()
    for ($attempt = 0; $attempt -lt $MaxRequests; $attempt++) {
        if ($timer.Elapsed.TotalSeconds -ge $TimeoutSeconds) { throw 'ARM operation timed out; inspect status before rerunning.' }
        $response = Invoke-LabAzureOperation { Invoke-AzRestMethod -Method $Method -Path $pathToPoll -ErrorAction Stop } 'ARM request' -RetryRead:($Method -eq 'GET')
        $status = [int]$response.StatusCode
        Write-Host ("[lab:arm] $Method " + (ConvertTo-LabDiagnosticText ($pathToPoll.Split('?')[0])) + "; HTTP $status; attempt=$($attempt + 1)")
        if ($status -notin 200, 201, 202, 204, 429, 503) { throw "ARM HTTP $status; no success fallback." }
        $body = $null
        if ($response.Content) {
            try { $body = $response.Content | ConvertFrom-Json -AsHashtable -ErrorAction Stop }
            catch { throw 'Invalid JSON from ARM.' }
        }
        $objectBody = $body -is [System.Collections.IDictionary]
        if ($ReadState -and $status -eq 200) {
            if (-not $objectBody -or -not $body.ContainsKey('properties') -or
                $body.properties -isnot [System.Collections.IDictionary]) { throw 'Invalid ARM resource state response.' }
            return $body
        }
        $operationStatus = if ($objectBody -and $body.ContainsKey('status')) { $body['status'] } else { '' }
        $resourceState = if ($objectBody -and $body.ContainsKey('properties') -and $body.properties -and $body.properties.ContainsKey('provisioningState')) {
            $body.properties['provisioningState']
        } else { '' }
        if ($operationStatus -in 'Failed', 'Canceled', 'Cancelled' -or $resourceState -in 'Failed', 'Canceled', 'Cancelled') {
            throw 'ARM operation failed or was cancelled.'
        }
        $headers = $response.Headers
        $next = Get-LabResponseHeader $headers 'Azure-AsyncOperation'
        if (-not $next) { $next = Get-LabResponseHeader $headers 'Location' }
        $pending = $operationStatus -in 'InProgress', 'Running', 'Accepted' -or
            ($resourceState -and $resourceState -ne 'Succeeded')
        if ($operationStatus -and $operationStatus -notin 'Succeeded', 'InProgress', 'Running', 'Accepted') { throw 'Unknown ARM operation state.' }
        if ($status -in 200, 201, 204 -and -not $pending -and -not $next) { return $body }
        if ($status -notin 429, 503) {
            if ($next) {
                $pathToPoll = ConvertTo-LabArmPath ([string]$next)
                if ((($pathToPoll.Split('?')[0] -split '/')[2]) -ne $subscriptionPrefix) { throw 'ARM polling URL changed subscription.' }
                $Method = 'GET'
            }
            elseif ($status -eq 202) { throw 'ARM accepted the request without a supported polling URL.' }
        }
        $delay = Get-LabRetryDelay (Get-LabResponseHeader $headers 'Retry-After')
        if ($timer.Elapsed.TotalSeconds + $delay -ge $TimeoutSeconds) { throw 'ARM Retry-After exceeds remaining operation deadline.' }
        Start-Sleep -Seconds $delay
    }
    throw 'ARM request limit reached; inspect status before retrying.'
}
