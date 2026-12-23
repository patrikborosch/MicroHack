param([switch]$SkipFileSystem)
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$hack = Split-Path -Parent $PSScriptRoot
$repo = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $hack))
$lab = Join-Path $hack 'labautomation'
. (Join-Path $lab 'automation-common.ps1')
. (Join-Path $lab 'bootstrap.ps1') -ConfigurationBase64 'e30='
$script:passed = 0
$script:diagnosticMessages = [Collections.Generic.List[string]]::new()
function Write-Host { param([object]$Object) $script:diagnosticMessages.Add([string]$Object) }
$script:httpResponses = [Collections.Generic.List[Net.Http.HttpResponseMessage]]::new()
function New-TestHttpHeaders($Values = @{}) {
    $message = [Net.Http.HttpResponseMessage]::new()
    $script:httpResponses.Add($message)
    foreach ($key in $Values.Keys) {
        if (-not $message.Headers.TryAddWithoutValidation($key, [string[]]@($Values[$key]))) { throw 'Invalid HTTP header fixture.' }
    }
    return ,$message.Headers
}
function Assert-True([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "FAIL: $Message" }
    $script:passed++
}
function Assert-Throws([scriptblock]$Operation, [string]$Expected) {
    $threw = $false
    try { & $Operation | Out-Null }
    catch {
        $threw = $true
        if ($Expected -and $_.Exception.Message -notmatch $Expected) { throw "Unexpected failure: $($_.Exception.Message)" }
    }
    Assert-True $threw "Expected rejection: $Expected"
}
$scratch = $null
if (-not $SkipFileSystem) {
    $tempRoot = [IO.Path]::GetFullPath([IO.Path]::GetTempPath())
    if ($tempRoot.TrimEnd('\') -eq $repo -or $tempRoot.StartsWith($repo.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase)) {
        throw 'OS temp must be outside the repository; refusing repository scratch writes.'
    }
    $scratch = Join-Path $tempRoot ('MicroHack-automation-' + [guid]::NewGuid().ToString('N'))
    if (Test-Path -LiteralPath $scratch) { throw 'Unique test scratch path already exists; refusing adoption.' }
    New-Item -ItemType Directory -Path $scratch | Out-Null
}
try {
    foreach ($file in Get-ChildItem -LiteralPath $lab -Filter '*.ps1') {
        $tokens = $null; $errors = $null
        $ast = [Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
        Assert-True (@($errors).Count -eq 0) "$($file.Name) parses"
        if ($file.Name -in 'deploy-lab.ps1', 'shared-deploy-lab.ps1') {
            $expected = if ($file.Name -eq 'deploy-lab.ps1') { 'DeploymentType,SubscriptionId,ResourceGroupName,PreferredLocation,AllowedEntraUserIds' } else { 'SubscriptionId,PreferredLocation,AllowedEntraUserIds' }
            Assert-True (($ast.ParamBlock.Parameters.Name.VariablePath.UserPath -join ',') -ceq $expected) 'Exact hook signature'
            $idParam = $ast.ParamBlock.Parameters | Where-Object { $_.Name.VariablePath.UserPath -eq 'AllowedEntraUserIds' }
            Assert-True ($idParam.StaticType -eq [string[]]) 'Identity array contract'
        }
    }
    $defaults = Get-Content -LiteralPath "$lab\lab-defaults.json" -Raw
    Assert-True (Test-Json -Json $defaults -SchemaFile "$repo\lab-defaults-schema.json") 'Platform defaults schema'
    $defaultsObject = $defaults | ConvertFrom-Json
    Assert-True (($defaultsObject.groups -join ',') -eq 'M365-E5-Users' -and $defaultsObject.Quality -eq 'Testing') 'Temporary fork activation groups and Testing; restore GHCPUsers before the upstream PR per CONTRIBUTING.md'
    $sub = '11111111-1111-1111-1111-111111111111'
    $user = '22222222-2222-2222-2222-222222222222'
    $admin = '33333333-3333-3333-3333-333333333333'
    $settings = Read-LabSettings
    Assert-True ($settings.PackagePolicy -eq 'latest-stable-at-provisioning') 'Provision once, then freeze package policy'
    $guest = Get-LabGuestConfiguration $settings
    Assert-True ($guest.source.files.Count -eq 25) 'Both scenarios and required support files supplied without a private config'
    Assert-True ($guest.scripts.resolver -match 'function Resolve-LabPackages' -and $guest.scripts.initializer -match 'function Invoke-LabUserInitialization') 'Local resolver and profile setup embedded without a moving script URL'
    $guestJson = ConvertTo-LabCanonicalJson $guest
    $legacyParameter = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($guestJson))
    $guestParameter = ConvertTo-LabGuestConfigurationParameter $guest
    $decodedGuest = ConvertFrom-LabGuestConfigurationParameter $guestParameter
    Assert-True ($legacyParameter.Length -gt 32767 -and $guestParameter.Length -le 16384) 'Actual deployment configuration exceeds the old Windows argument ceiling but fits the protected compressed transport budget'
    Assert-True ($decodedGuest.CanonicalBase64 -ceq $legacyParameter -and
        $decodedGuest.Configuration.scripts.initializer -ceq $guest.scripts.initializer -and
        $decodedGuest.Configuration.scripts.resolver -ceq $guest.scripts.resolver) 'Production encoder/guest decoder round-trip exact canonical bytes and embedded scripts'
    Assert-True ((ConvertFrom-LabGuestConfigurationParameter $legacyParameter).CanonicalBase64 -ceq $decodedGuest.CanonicalBase64) 'Compressed and legacy transport retain identical canonical fingerprint input'
    $unicodeText = 'fixture-' + [char]0x00E4 + [char]0x65E5 + [char]::ConvertFromUtf32(0x1F680)
    $unicodeParameter = ConvertTo-LabGuestConfigurationParameter @{text=$unicodeText}
    Assert-True ((ConvertFrom-LabGuestConfigurationParameter $unicodeParameter).Configuration.text -ceq $unicodeText) 'Unicode including non-BMP text survives strict UTF-8 transport'
    $parts = $guestParameter.Split(':')
    Assert-Throws { ConvertFrom-LabGuestConfigurationParameter ('gzip-v2:' + $parts[1] + ':' + $parts[2]) } 'Unsupported.*version'
    Assert-Throws { ConvertFrom-LabGuestConfigurationParameter 'gzip-v1:not-a-checksum:AA==' } 'Invalid.*envelope'
    Assert-Throws { ConvertFrom-LabGuestConfigurationParameter ('gzip-v1:' + ('0'*64) + ':A') } 'Invalid.*encoding'
    Assert-Throws { ConvertFrom-LabGuestConfigurationParameter ('gzip-v1:' + ('0'*64) + ':' + $parts[2]) } 'checksum mismatch'
    $compressedBytes = [Convert]::FromBase64String($parts[2])
    $truncatedParameter = $parts[0] + ':' + $parts[1] + ':' +
        [Convert]::ToBase64String($compressedBytes[0..($compressedBytes.Length - 9)])
    Assert-Throws { ConvertFrom-LabGuestConfigurationParameter $truncatedParameter } 'checksum mismatch'
    $badGzip = [byte[]]@(1,2,3,4)
    $badChecksum = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($badGzip)).ToLowerInvariant()
    Assert-Throws { ConvertFrom-LabGuestConfigurationParameter ('gzip-v1:' + $badChecksum + ':' + [Convert]::ToBase64String($badGzip)) } 'Invalid compressed.*data'
    foreach ($invalid in @('!', '/w==', [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"private-fixture":')),
        [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('null')))) {
        Assert-Throws { ConvertFrom-LabGuestConfigurationParameter $invalid } 'Invalid legacy|not valid UTF-8|JSON is invalid|must be a JSON object'
    }
    Assert-Throws { ConvertTo-LabGuestConfigurationParameter @{text=('x'*256KB)} } 'expanded size limit'
    $entropy = [byte[]]::new(20000)
    [Random]::new(42).NextBytes($entropy)
    Assert-Throws { ConvertTo-LabGuestConfigurationParameter @{text=[Convert]::ToBase64String($entropy)} } 'transport budget'
    $expandedJson = '{"text":"' + ('x'*256KB) + '"}'
    $stream = [IO.MemoryStream]::new()
    try {
        $gzip = [IO.Compression.GZipStream]::new($stream, [IO.Compression.CompressionLevel]::Optimal, $true)
        try { $bytes=[Text.Encoding]::UTF8.GetBytes($expandedJson); $gzip.Write($bytes,0,$bytes.Length) } finally { $gzip.Dispose() }
        $bytes = $stream.ToArray()
    } finally { $stream.Dispose() }
    $sum = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData($bytes)).ToLowerInvariant()
    $oversizedParameter = 'gzip-v1:'+$sum+':'+[Convert]::ToBase64String($bytes)
    Assert-Throws { ConvertFrom-LabGuestConfigurationParameter $oversizedParameter } 'expanded size limit'
    Assert-Throws { ConvertFrom-LabGuestConfigurationParameter ('gzip-v1:'+('0'*64)+':'+('A'*16384)) } 'transport budget'
    if ($scratch -and $IsWindows) {
        $template = Get-Content -LiteralPath "$lab\main.bicep" -Raw
        Assert-True ($template -match "source:\s*\{\s*script:\s*loadTextContent\('bootstrap.ps1'\)" -and
            $template -match "parameters:\s*\[\{\s*name:\s*'RunId'" -and
            $template -match "protectedParameters:\s*\[\{\s*name:\s*'ConfigurationBase64',\s*value:\s*bootstrapConfigurationBase64") 'Actual template passes local bootstrap and exact named protected/public arguments'
        $deploymentSource = Get-Content -LiteralPath "$lab\deploy-lab.ps1" -Raw
        $encodingOffset = $deploymentSource.IndexOf('$encodedBootstrap = ConvertTo-LabGuestConfigurationParameter $bootstrapConfig', [StringComparison]::Ordinal)
        Assert-True ($encodingOffset -gt 0 -and
            $encodingOffset -lt $deploymentSource.IndexOf('Assert-LabResourceGroup', [StringComparison]::Ordinal) -and
            $deploymentSource.Contains('ConvertTo-SecureString $encodedBootstrap -AsPlainText -Force') -and
            $deploymentSource.Contains('bootstrapConfigurationBase64 = $secureBootstrap.PSObject.BaseObject')) 'Deployment encodes and bounds configuration before resource-group claims and retains native secure template input'
        $tokens=$null; $errors=$null
        $bootstrapAst = [Management.Automation.Language.Parser]::ParseFile("$lab\bootstrap.ps1",[ref]$tokens,[ref]$errors)
        $decoder = $bootstrapAst.Find({
            param($node)
            $node -is [Management.Automation.Language.FunctionDefinitionAst] -and
            $node.Name -eq 'ConvertFrom-LabGuestConfigurationParameter'
        }, $true)
        $probe = Join-Path $scratch 'guest transport probe.ps1'
        $probeBody = @'
try {
    if ($PSVersionTable.PSVersion.Major -ne 5 -or $PSVersionTable.PSVersion.Minor -ne 1) {
        throw 'Guest transport probe requires Windows PowerShell 5.1.'
    }
    $decoded = ConvertFrom-LabGuestConfigurationParameter $ConfigurationBase64
    $bytes = [Convert]::FromBase64String($decoded.CanonicalBase64)
    $hasher = [Security.Cryptography.SHA256]::Create()
    try {
        $digest = ([BitConverter]::ToString($hasher.ComputeHash($bytes))).Replace('-','').ToLowerInvariant()
        $textDigest = ''
        if ($decoded.Configuration.PSObject.Properties['text']) {
            $textDigest = ([BitConverter]::ToString($hasher.ComputeHash([Text.Encoding]::UTF8.GetBytes($decoded.Configuration.text)))).Replace('-','').ToLowerInvariant()
        }
    } finally { $hasher.Dispose() }
    [Console]::Out.WriteLine("OK|$($bytes.Length)|$digest|$textDigest")
    exit 0
} catch {
    [Console]::Error.WriteLine($_.Exception.Message)
    exit 91
}
'@
        # Only the production param block and pure decoder run; never provision this host.
        [IO.File]::WriteAllText($probe, $bootstrapAst.ParamBlock.Extent.Text + "`r`n" + $decoder.Extent.Text + "`r`n" + $probeBody, [Text.UTF8Encoding]::new($false))
        function Invoke-TestGuestTransport([string]$Parameter, [string]$RunIdentifier = '2026-12-23T09:31:07Z') {
            $native = "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe"
            $arguments = '-NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "' + $probe +
                '" -ConfigurationBase64 "' + $Parameter + '" -RunId "' + $RunIdentifier + '"'
            $info = [Diagnostics.ProcessStartInfo]::new()
            $info.FileName=$native; $info.Arguments=$arguments
            $info.UseShellExecute=$false; $info.CreateNoWindow=$true
            $info.RedirectStandardOutput=$true; $info.RedirectStandardError=$true
            $process = [Diagnostics.Process]::Start($info)
            try {
                $stdout=$process.StandardOutput.ReadToEnd()
                $stderr=$process.StandardError.ReadToEnd()
                $process.WaitForExit()
                return @{code=$process.ExitCode;output=$stdout.Trim();error=$stderr.Trim();commandCharacters=($native.Length+$arguments.Length+4)}
            } finally { $process.Dispose() }
        }
        $launchFailure = $null
        try { $null = Invoke-TestGuestTransport $legacyParameter } catch { $launchFailure=$_.Exception.GetBaseException() }
        Assert-True ($launchFailure -is [ComponentModel.Win32Exception] -and $launchFailure.NativeErrorCode -eq 206) 'Actual old full-configuration invocation fails before PowerShell with Windows launch error206'
        $expectedDigest = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($guestJson))).ToLowerInvariant()
        $result = Invoke-TestGuestTransport $guestParameter ('R'*8192)
        Assert-True ($result.code -eq 0 -and $result.output -ceq "OK|$([Text.Encoding]::UTF8.GetByteCount($guestJson))|$expectedDigest|" -and
            $result.commandCharacters -lt 24576 -and -not $result.error) 'Real WinPS5.1 binds template arguments and production decoder recovers exact current configuration with8192 reserved argument characters'
        [Console]::WriteLine("Transport proof: old argument=$($legacyParameter.Length); compressed argument=$($guestParameter.Length); full native command with8192 reserved=$($result.commandCharacters); old launch error206; exact JSON recovered on WinPS5.1.")
        $result = Invoke-TestGuestTransport $unicodeParameter
        $unicodeDigest = [Convert]::ToHexString([Security.Cryptography.SHA256]::HashData([Text.Encoding]::UTF8.GetBytes($unicodeText))).ToLowerInvariant()
        Assert-True ($result.code -eq 0 -and $result.output.EndsWith("|$unicodeDigest")) 'Real WinPS5.1 parses Unicode property without changing its UTF-8 value'
        $legacyUnicode = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes((ConvertTo-LabCanonicalJson @{text=$unicodeText})))
        $result = Invoke-TestGuestTransport $legacyUnicode
        Assert-True ($result.code -eq 0 -and $result.output.EndsWith("|$unicodeDigest")) 'Real WinPS5.1 decoder retains valid legacy argument compatibility'
        foreach ($invalid in @($truncatedParameter, $oversizedParameter, 'gzip-v1:not-a-checksum:AA==', '/w==',
            [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('{"private-fixture":')))) {
            $result = Invoke-TestGuestTransport $invalid
            Assert-True ($result.code -eq 91 -and -not $result.output -and
                $result.error -notmatch 'private-fixture' -and -not $result.error.Contains($invalid)) 'Real guest rejects malformed/truncated/oversized/UTF8/JSON input without printing configuration bytes'
        }
    }
    if ($scratch -and -not $IsWindows) {
        [Console]::WriteLine('SKIP: native Windows PowerShell 5.1 transport boundary requires Windows; pure codec assertions still run.')
    }
    $npmLock = Get-Content -LiteralPath "$lab\npm-runtime\package-lock.json" -Raw | ConvertFrom-Json -AsHashtable
    Assert-True ($npmLock.packages['node_modules/@microsoft/powerbi-report-authoring-cli'].version -eq '0.1.1') 'Report CLI lock supplied'
    foreach ($package in $npmLock.packages.Values) {
        if ($package.ContainsKey('resolved')) {
            Assert-True ($package.integrity -match '^sha512-' -and $package.resolved -match '^https://') 'Transitive package HTTPS/SHA512 lock'
        }
    }
    foreach ($bad in 'http://example.com/a', 'https://example.com/a?token=x', 'https://user:pass@example.com/a') {
        Assert-Throws { Assert-LabPublicUri $bad } 'public HTTPS'
    }
    Assert-True ((Get-LabFingerprint @{b=2;a=@{d=4;c=3}}) -eq (Get-LabFingerprint @{a=@{c=3;d=4};b=2})) 'Canonical hash stable under key ordering'
    Assert-True ((ConvertTo-LabCanonicalJson @{b=2;a=@{d=4;c=3}}) -ceq (ConvertTo-LabCanonicalJson @{a=@{c=3;d=4};b=2})) 'Guest wire JSON is deterministic across hashtable ordering'
    Assert-True ((Get-LabFingerprint @{a=1}) -ne (Get-LabFingerprint @{a=2})) 'Configuration drift changes fingerprint'
    Assert-True ((Get-LabRetryDelay '7') -eq 7) 'Retry-After seconds'
    Assert-True ((Get-LabRetryDelay ([DateTimeOffset]::UtcNow.AddSeconds(60).ToString('R'))) -gt 50) 'Retry-After HTTP date'
    Assert-Throws { Get-LabRetryDelay 'never' } 'Invalid ARM'
    Assert-Throws { ConvertTo-LabArmPath 'https://evil.example/subscriptions/a' } 'Untrusted'
    Assert-Throws { ConvertTo-LabArmPath '//evil.example/subscriptions/a' } 'Untrusted'
    Assert-True ((ConvertTo-LabArmPath "https://management.azure.com/subscriptions/$sub/providers/test?api-version=1") -like '/subscriptions/*') 'Trusted ARM URL normalized'

    # Local mocks only: no Az module, context, CLI login, network or deployment.
    $script:responses = [Collections.Queue]::new()
    function Invoke-AzRestMethod { param($Method,$Path,$ErrorAction) if(-not $script:responses.Count){throw 'Unexpected request'}; $script:responses.Dequeue() }
    function Start-Sleep { param($Seconds) $script:lastDelay=$Seconds }
    function Add-Response($Status,$Body,$Headers=@{}) { $script:responses.Enqueue([pscustomobject]@{StatusCode=$Status;Content=$Body;Headers=$Headers}) }
    Add-Response 200 '[{"name":"1.0.0"},{"name":"1.0.1"}]' (New-TestHttpHeaders)
    $result=@(Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1")
    Assert-True ($result.Count -eq 2 -and $result[1].name -eq '1.0.1') 'ARM array responses are not mistaken for LRO objects'
    Add-Response 202 '{}' (New-TestHttpHeaders @{'azure-asyncoperation'="https://management.azure.com/subscriptions/$sub/operations/a?api-version=1";'retry-after'='2'})
    Add-Response 200 '{"status":"Succeeded"}' (New-TestHttpHeaders)
    $result=Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1"
    Assert-True ($result.status -eq 'Succeeded' -and $script:lastDelay -eq 2) 'Real HttpResponseHeaders LRO polling honors case-insensitive headers and Retry-After'
    Add-Response 201 '{}' @{'Azure-AsyncOperation'="/subscriptions/$sub/operations/a?api-version=1"}
    Add-Response 200 '{"status":"Succeeded"}'
    $result=Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1"
    Assert-True ($result.status -eq 'Succeeded') '201 with async header is not premature success'
    Add-Response 202 '{}' (New-TestHttpHeaders @{'location'="/subscriptions/$sub/operations/location?api-version=1";'retry-after'='4'})
    Add-Response 200 '{"status":"Succeeded"}' (New-TestHttpHeaders)
    $result=Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1"
    Assert-True ($result.status -eq 'Succeeded' -and $script:lastDelay -eq 4) 'Real HttpResponseHeaders Location fallback polls successfully'
    Add-Response 429 '{}' @{'Retry-After'='3'}
    Add-Response 200 '{"properties":{"provisioningState":"Succeeded"}}'
    $result=Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1"
    Assert-True ($result.properties.provisioningState -eq 'Succeeded' -and $script:lastDelay -eq 3) 'Throttle recovery'
    Add-Response 503 '{}' (New-TestHttpHeaders @{'Retry-After'='6'})
    Add-Response 200 '{}' (New-TestHttpHeaders)
    $null=Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1"
    Assert-True ($script:lastDelay -eq 6) 'Real HttpResponseHeaders transient failure honors Retry-After'
    Add-Response 202 '{}' (New-TestHttpHeaders @{'Location'=@("/subscriptions/$sub/operations/a?api-version=1","/subscriptions/$sub/operations/b?api-version=1")})
    Assert-Throws { Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1" } 'Invalid ARM Location header'
    Add-Response 200 '{"status":"Failed","error":{"message":"sensitive"}}'
    Assert-Throws { Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1" } 'failed or was cancelled'
    Add-Response 202 '{}' @{}
    Assert-Throws { Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1" } 'without a supported polling'
    Add-Response 202 '{}' @{'Location'='https://evil.example/a'}
    Assert-Throws { Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1" } 'Untrusted'
    Add-Response 202 '{}' @{'Location'='/subscriptions/44444444-4444-4444-4444-444444444444/operations/a?api-version=1'}
    Assert-Throws { Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1" } 'changed subscription'
    Add-Response 503 '{}' @{'Retry-After'='9000'}
    Assert-Throws { Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1" } 'deadline'
    Add-Response 200 '{"status":"Running"}' @{}
    Assert-Throws { Invoke-LabArmRequest -Path "/subscriptions/$sub/resources?api-version=1" -MaxRequests 1 } 'request limit'
    $before=$script:diagnosticMessages.Count
    $privatePassword='Synthetic-Fixture-Only-1!'
    $privatePayload=[Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes('Synthetic protected bootstrap fixture'))
    $secret=ConvertTo-SecureString $privatePassword -AsPlainText -Force
    $exception=[InvalidOperationException]::new("InvalidTemplate: $privatePassword $privatePayload",
        [ArgumentException]::new('VmSizeUnavailable: choose a supported VM size.'))
    $record=[Management.Automation.ErrorRecord]::new($exception,'SyntheticDeploymentError',
        [Management.Automation.ErrorCategory]::InvalidArgument,$null)
    $record.ErrorDetails=[Management.Automation.ErrorDetails]::new('{"error":{"code":"SyntheticQuotaError","message":"Check regional cores","password":"unregistered-sensitive-field","url":"https://example.test/x?sig=private-query"}}')
    Assert-Throws { Invoke-LabAzureOperation { throw $record } 'Synthetic operation' -SensitiveValues @($secret,$privatePayload) } '^Synthetic operation failed\.'
    $logged=($script:diagnosticMessages | Select-Object -Skip $before) -join "`n"
    Assert-True ($logged -match 'InvalidTemplate' -and $logged -match 'VmSizeUnavailable' -and $logged -match 'SyntheticQuotaError') 'Diagnostics retain outer/inner causes and provider error details'
    Assert-True (-not $logged.Contains($privatePassword) -and -not $logged.Contains($privatePayload) -and
        $logged -notmatch 'unregistered-sensitive-field|private-query') 'Exception diagnostics redact SecureString, protected payload, secret fields and URL queries'
    $secret.Dispose()
    $token='eyJ'+('a'*20)+'.'+('b'*20)+'.'+('c'*20)
    $redacted=ConvertTo-LabDiagnosticText "Bearer opaque-fixture-token token=$token"
    Assert-True ($redacted -notmatch 'opaque-fixture-token' -and -not $redacted.Contains($token)) 'Bearer and JWT diagnostics are redacted'
    $script:resources=@()
    $script:groupTags=@{}
    $script:claimed=$false
    function Get-AzResourceGroup { param($ErrorAction) [pscustomobject]@{ResourceGroupName='rg-test';Location='testregion';Tags=$script:groupTags} }
    function Get-AzResource { param($ResourceGroupName,$ErrorAction) $script:resources }
    function Set-AzResourceGroup { param($Name,$Tag,$ErrorAction) $script:groupTags=$Tag; $script:claimed=$true }
    $tags=@{LabEvent='offline-fixture';LabOwner='participant';LabConfig='abc';LabComponent='participant'}
    Assert-LabResourceGroup -Name 'rg-test' -Location 'testregion' -Tags $tags -ClaimEmpty
    Assert-True $script:claimed 'Empty platform participant group can be claimed'
    $script:claimed=$false
    Assert-LabResourceGroup -Name 'rg-test' -Location 'testregion' -Tags $tags -ClaimEmpty
    Assert-True (-not $script:claimed) 'Rerun does not reclaim group'
    $script:groupTags=@{LabOwner='foreign-partial-owner'}
    Assert-Throws { Assert-LabResourceGroup -Name 'rg-test' -Location 'testregion' -Tags $tags -ClaimEmpty } 'ownership/configuration collision'
    $script:groupTags=$tags
    $script:resources=@([pscustomobject]@{Tags=@{}})
    Assert-Throws { Assert-LabResourceGroup -Name 'rg-test' -Location 'testregion' -Tags $tags -ClaimEmpty } 'resource ownership'
    $script:resources=@()
    $drift=$tags.Clone();$drift.LabConfig='changed'
    Assert-Throws { Assert-LabResourceGroup -Name 'rg-test' -Location 'testregion' -Tags $drift -ClaimEmpty } 'ownership/configuration collision'
    $vmId="/subscriptions/$sub/resourceGroups/rg-test/providers/Microsoft.Compute/virtualMachines/vm-test"
    $diskId="/subscriptions/$sub/resourceGroups/rg-test/providers/Microsoft.Compute/disks/os-test"
    $script:resources=@(
        [pscustomobject]@{ResourceId=$vmId;ResourceType='Microsoft.Compute/virtualMachines';Tags=$tags},
        [pscustomobject]@{ResourceId=$diskId;ResourceType='Microsoft.Compute/disks';Tags=@{}}
    )
    $script:taggedDisk=$false
    function Update-AzTag { param($ResourceId,$Operation,$Tag,$ErrorAction) $script:taggedDisk=($ResourceId -eq $diskId -and $Operation -eq 'Merge') }
    Add-Response 200 ('{"managedBy":"' + $vmId + '"}')
    Assert-LabResourceGroup -Name 'rg-test' -Location 'testregion' -Tags $tags -ImplicitVmId $vmId
    Assert-True $script:taggedDisk 'Implicit OS disk tagged only after owning VM verified'
    Add-Response 200 '{"managedBy":"other-vm"}'
    Assert-Throws { Assert-LabResourceGroup -Name 'rg-test' -Location 'testregion' -Tags $tags -ImplicitVmId $vmId } 'not attached'

    if (-not $SkipFileSystem) {
    # Real ZIP extraction and final student copies share the production staging helpers.
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $badZip=Join-Path $scratch 'unsafe.zip'
    $zip=[IO.Compression.ZipFile]::Open($badZip,[IO.Compression.ZipArchiveMode]::Create)
    $null=$zip.CreateEntry('..\escape.txt'); $zip.Dispose()
    Assert-Throws { Expand-VerifiedZip $badZip (Join-Path $scratch 'unsafe') } 'Unsafe ZIP'
    New-Item -ItemType Directory -Path "$scratch\tree-source" | Out-Null
    Set-Content -LiteralPath "$scratch\tree-source\SKILL.md" -Value '# Synthetic retry fixture'
    Copy-StudentTree "$scratch\tree-source" "$scratch\tree-destination"
    Copy-StudentTree "$scratch\tree-source" "$scratch\tree-destination"
    Assert-True ((Test-Path -LiteralPath "$scratch\tree-destination\SKILL.md") -and
        -not (Test-Path -LiteralPath "$scratch\tree-destination\tree-source")) 'Skill staging retries merge content without nesting source directories'
    $studentZip=Join-Path $scratch 'source.zip'
    $zip=[IO.Compression.ZipFile]::Open($studentZip,[IO.Compression.ZipArchiveMode]::Create)
    $null=$zip.CreateEntry('archive/lab/datasets/banking/Table.csv')
    $null=$zip.CreateEntry('archive/lab/walkthrough/answer.md')
    $zip.Dispose()
    Expand-VerifiedZip $studentZip "$scratch\selected" -AllowedRelativePaths @('archive\lab\datasets\banking')
    Assert-True (Test-Path -LiteralPath "$scratch\selected\archive\lab\datasets\banking\Table.csv") 'Allowlisted source extracted'
    Assert-True (-not (Test-Path -LiteralPath "$scratch\selected\archive\lab\walkthrough")) 'Coach solution never extracted'
    # Exercise the production selective downloader with local bytes, not a network request.
    function Get-VerifiedAsset($Asset, [string]$Destination) {
        $prefix = "https://raw.githubusercontent.com/microsoft/MicroHack/$($settings.SourceRef)/03-Azure/01-02%20Data/04-Agentic_PBIReport_Development/"
        if (-not $Asset.uri.StartsWith($prefix)) { throw 'Unexpected source URI.' }
        $relative = [uri]::UnescapeDataString($Asset.uri.Substring($prefix.Length))
        $start = [Diagnostics.ProcessStartInfo]::new('git')
        $start.WorkingDirectory = $repo
        $start.UseShellExecute = $false
        $start.RedirectStandardOutput = $true
        foreach ($argument in @('cat-file','blob',"$($settings.SourceRef):03-Azure/01-02 Data/04-Agentic_PBIReport_Development/$relative")) {
            $start.ArgumentList.Add($argument)
        }
        $process = [Diagnostics.Process]::Start($start)
        $stream = [IO.File]::Create($Destination)
        try { $process.StandardOutput.BaseStream.CopyTo($stream) }
        finally { $stream.Dispose() }
        $process.WaitForExit()
        try {
            if ($process.ExitCode -ne 0 -or (Get-FileHash -LiteralPath $Destination -Algorithm SHA256).Hash -ne $Asset.sha256) {
                throw 'Committed source descriptor checksum mismatch.'
            }
        } finally { $process.Dispose() }
    }
    $stagedStudent = Join-Path $scratch 'dictionary-student'
    Copy-LabStudentFiles $guest.source $stagedStudent
    Assert-CsvManifest $stagedStudent
    $dictionary = @($guest.source.files | Where-Object target -EQ 'datasets/dictionary.md')[0]
    Assert-True ((Get-FileHash "$stagedStudent\datasets\dictionary.md").Hash -eq $dictionary.sha256) 'Production staging preserves committed dictionary bytes, independent of autocrlf'
    Assert-True (-not (Test-Path -LiteralPath "$stagedStudent\walkthrough")) 'Student staging excludes coach source'
    $badSource = @{ref=$settings.SourceRef;files=@(@{path='datasets/../walkthrough/answer.md';target='datasets/answer.md';sha256=('a'*64)})}
    Assert-Throws { Copy-LabStudentFiles $badSource "$scratch\bad-student" } 'Unsafe student'
    foreach ($scenario in 'banking', 'insurance') {
        $brief = Join-Path "$stagedStudent\briefs" "$scenario-business-brief.md"
        $link = [regex]::Match((Get-Content -LiteralPath $brief -Raw), '\]\(([^)]+dictionary\.md)\)').Groups[1].Value
        $target = [IO.Path]::GetFullPath((Join-Path (Split-Path -Parent $brief) $link))
        Assert-True ($target -eq "$stagedStudent\datasets\dictionary.md" -and (Test-Path -LiteralPath $target)) "Staged $scenario brief dictionary link resolves to staged datasets path"
    }
    New-Item -ItemType Directory -Path "$scratch\student\datasets\banking","$scratch\student\datasets\insurance" -Force | Out-Null
    $manifest=@{scenarios=@{}}
    foreach($scenario in 'banking','insurance') {
        $csv="$scratch\student\datasets\$scenario\Table.csv"
        Set-Content -LiteralPath $csv -Value "Id`n1"
        $manifest.scenarios[$scenario]=@{tables=@{Table=@{file="$scenario/Table.csv";sha256=(Get-FileHash $csv -Algorithm SHA256).Hash;bytes=(Get-Item $csv).Length}}}
    }
    $manifest | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath "$scratch\student\datasets\manifest.json"
    Assert-CsvManifest "$scratch\student"
    $script:passed++
    Add-Content -LiteralPath "$scratch\student\datasets\banking\Table.csv" -Value '2'
    Assert-Throws { Assert-CsvManifest "$scratch\student" } 'checksum/size'
    }
    $coverage = if ($SkipFileSystem) { 'Filesystem regressions SKIPPED (read-only subset).' } else { 'Includes actual archive extraction and selective student staging with real CSV checksum verification in unique OS temp.' }
    Write-Output "PASS: $script:passed offline automation assertions. $coverage No cloud checks performed."
} finally {
    foreach ($message in $script:httpResponses) { $message.Dispose() }
    if ($scratch -and (Test-Path -LiteralPath $scratch)) { Remove-Item -LiteralPath $scratch -Recurse -Force }
}
