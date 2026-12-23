param([string]$LabRoot = 'C:\MicroHack', [ValidateSet('All','CLI','VSCode','App')][string]$HostMode = 'All')

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

function Read-LabUserJson {
    param([string]$Path)
    if (-not (Test-Path -LiteralPath $Path)) { return [pscustomobject]@{} }
    $value = Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json -ErrorAction Stop
    if ($value -isnot [pscustomobject]) { throw "Expected a JSON object in $Path; existing configuration was not replaced." }
    return $value
}

function Write-LabUserJson {
    param([string]$Path, $Value)
    $json = $Value | ConvertTo-Json -Depth 40
    if ((Test-Path -LiteralPath $Path) -and (Get-Content -LiteralPath $Path -Raw).Trim() -ceq $json.Trim()) { return }
    New-Item -ItemType Directory -Path (Split-Path -Parent $Path) -Force | Out-Null
    $temporary = "$Path.$([guid]::NewGuid().ToString('N')).tmp"
    try {
        [IO.File]::WriteAllText($temporary, $json, [Text.UTF8Encoding]::new($false))
        if (Test-Path -LiteralPath $Path) {
            [IO.File]::Replace($temporary, $Path, "$Path.microhack-backup-$([guid]::NewGuid().ToString('N'))")
        }
        else { [IO.File]::Move($temporary, $Path) }
    } finally {
        if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force }
    }
}

function Set-LabCoreMcp {
    param([string]$Path, [string]$Container)
    $document = Read-LabUserJson $Path
    if (-not $document.PSObject.Properties[$Container]) {
        $document | Add-Member -NotePropertyName $Container -NotePropertyValue ([pscustomobject]@{})
    }
    $servers = $document.$Container
    if ($servers -isnot [pscustomobject]) { throw "Invalid $Container in $Path." }
    $entry = $servers.PSObject.Properties['fabric-core']
    if ($entry) {
        if (-not $entry.Value.PSObject.Properties['type'] -or -not $entry.Value.PSObject.Properties['url'] -or
            $entry.Value.type -ne 'http' -or $entry.Value.url -ne 'https://api.fabric.microsoft.com/v1/mcp/core') {
            throw "Existing fabric-core entry conflicts with the lab in $Path; ask the coach to merge it."
        }
    } else {
        $server = [ordered]@{ type = 'http'; url = 'https://api.fabric.microsoft.com/v1/mcp/core' }
        if ($Container -eq 'mcpServers') { $server.tools = @('*') }
        $servers | Add-Member -NotePropertyName 'fabric-core' -NotePropertyValue ([pscustomobject]$server)
    }
    Write-LabUserJson $Path $document
}

function Set-LabEditorSettings {
    param([string]$Path, [switch]$Project)
    $settings = Read-LabUserJson $Path
    foreach ($pair in @{
        'extensions.autoUpdate' = $false
        'extensions.autoCheckUpdates' = $false
        'update.mode' = 'none'
    }.GetEnumerator()) {
        $settings | Add-Member -NotePropertyName $pair.Key -NotePropertyValue $pair.Value -Force
    }
    if ($Project) { $settings | Add-Member -NotePropertyName 'chat.useAgentSkills' -NotePropertyValue $true -Force }
    Write-LabUserJson $Path $settings
}

function Invoke-LabProfileCommand {
    param([string]$Executable, [string[]]$Arguments, [string]$DiagnosticPath = '')
    $null = Get-Command -Name $Executable -CommandType Application -ErrorAction Stop
    $preference = $ErrorActionPreference
    try {
        # Windows PowerShell otherwise terminates on benign native stderr before checking the exit code.
        $ErrorActionPreference = 'Continue'
        $output = & $Executable @Arguments 2>&1 | Out-String
        $exitCode = $LASTEXITCODE
    } finally { $ErrorActionPreference = $preference }
    if ($null -eq $exitCode -or $exitCode -ne 0) {
        $failure = "Lab setup command failed (exit $exitCode): $([IO.Path]::GetFileName($Executable)) $($Arguments -join ' '). Setup was not marked complete."
        if ($DiagnosticPath) {
            try {
                [IO.Directory]::CreateDirectory((Split-Path -Parent $DiagnosticPath)) | Out-Null
                [IO.File]::WriteAllText($DiagnosticPath, "Exit code: $exitCode`r`n$output", [Text.UTF8Encoding]::new($false))
            } catch [IO.IOException], [UnauthorizedAccessException] {
                throw "$failure Private diagnostic logging also failed: $($_.Exception.Message)"
            }
            throw "$failure Inspect captured output privately: $DiagnosticPath"
        }
        throw "$failure Inspect this command privately."
    }
    return $output
}

function Assert-LabBundledVSCodeExtension {
    param([string]$Root, $Snapshot, $Extension, [string]$Code)
    $codeRoot = [IO.Path]::GetFullPath((Join-Path $Root 'tools\vscode')).TrimEnd('\')
    $appRoot = [IO.Path]::GetFullPath($Snapshot.appRoot).TrimEnd('\')
    if ($appRoot -notmatch ('^' + [regex]::Escape($codeRoot) + '\\(?:[a-fA-F0-9]{7,40}\\)?resources\\app$') -or
        $Snapshot.archiveSha256 -notmatch '^[a-fA-F0-9]{64}$') {
        throw 'Bundled extension provenance is outside the frozen VS Code archive.'
    }
    $path = [IO.Path]::GetFullPath($Extension.path).TrimEnd('\')
    if ($path -notmatch ('^' + [regex]::Escape($appRoot) + '\\extensions\\[^\\]+$')) {
        throw "Bundled extension path is outside the selected VS Code: $($Extension.id)."
    }
    $application = Get-Content -LiteralPath (Join-Path $appRoot 'package.json') -Raw | ConvertFrom-Json
    $package = Get-Content -LiteralPath (Join-Path $path 'package.json') -Raw | ConvertFrom-Json
    if ($application.version -cne $Snapshot.version -or "$($package.publisher).$($package.name)" -ne $Extension.id -or
        $package.version -cne $Extension.version) {
        throw "Bundled extension identity/version differs from the frozen selection: $($Extension.id)."
    }
    # --list-extensions lists User extensions, not bundled System extensions.
    $locations = @((
        Invoke-LabProfileCommand $Code @('--locate-extension', $Extension.id.ToLowerInvariant())
    ) -split '\r?\n' | Where-Object { $_.Trim() })
    if ($locations.Count -ne 1 -or
        [IO.Path]::GetFullPath($locations[0].Trim()).TrimEnd('\') -ne $path) {
        throw "VS Code did not resolve the selected bundled extension unambiguously: $($Extension.id)."
    }
}

function Invoke-LabUserInitialization {
    param([string]$Root, [string]$ProfileRoot, [string]$CodeUserRoot, [ValidateSet('All','CLI','VSCode','App')][string]$HostMode = 'All')
    $hostRoot = Join-Path $Root 'host'
    $manifestPath = Join-Path $hostRoot 'host-manifest.json'
    $manifest = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    foreach ($file in $manifest.files) {
        if (-not (Test-Path -LiteralPath $file.path -PathType Leaf) -or
            (Get-FileHash -LiteralPath $file.path -Algorithm SHA256).Hash -ne $file.sha256) {
            throw "Frozen lab content is missing or changed: $($file.path). Ask the coach to repair from this VM's snapshot; do not update."
        }
    }
    $target = Join-Path $ProfileRoot '.copilot'
    if ($env:COPILOT_HOME -and [IO.Path]::GetFullPath($env:COPILOT_HOME).TrimEnd('\') -ne [IO.Path]::GetFullPath($target)) {
        throw 'A custom COPILOT_HOME is set. Ask the coach to resolve it; the lab will not share or overwrite another profile.'
    }
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    try {
        $setupLock = [IO.File]::Open((Join-Path $target 'microhack-setup.lock'), 'OpenOrCreate', 'Write', 'None')
    } catch [IO.IOException] {
        throw "Profile setup lock failed. Another profile initializer may be running; wait, then retry. If it persists, check profile storage/access. $($_.Exception.Message)"
    }
    $originalHome = $env:COPILOT_HOME
    $env:COPILOT_HOME = $target
    $env:COPILOT_AUTO_UPDATE = 'false'
    try {
        $includeVSCode = $HostMode -in 'All', 'VSCode'
        $statusName = if ($includeVSCode) { 'microhack-configured.json' } else { "microhack-$($HostMode.ToLowerInvariant())-configured.json" }
        $statusPath = Join-Path $target $statusName
        # A partial or failed preparation must not certify all-host readiness.
        $previousStamps = @($statusPath, (Join-Path $target 'microhack-configured.json')) | Select-Object -Unique
        foreach ($path in $previousStamps) {
            if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path -Force }
        }
        $settingsPath = Join-Path $target 'settings.json'
        $settings = Read-LabUserJson $settingsPath
        $settings | Add-Member -NotePropertyName autoUpdate -NotePropertyValue $false -Force
        if (-not $settings.PSObject.Properties['extraKnownMarketplaces']) {
            $settings | Add-Member -NotePropertyName extraKnownMarketplaces -NotePropertyValue ([pscustomobject]@{})
        }
        $marketplaces = $settings.extraKnownMarketplaces
        $existing = $marketplaces.PSObject.Properties['fabric-collection']
        if ($existing) {
            $source = $existing.Value.PSObject.Properties['source']
            if (-not $source -or -not $source.Value.PSObject.Properties['source'] -or $source.Value.source -ne 'directory' -or
                -not $source.Value.PSObject.Properties['path'] -or $source.Value.path -ne $manifest.marketplace) {
                throw 'An existing fabric-collection marketplace points elsewhere; ask the coach to merge it. It was not overwritten.'
            }
            $existing.Value | Add-Member -NotePropertyName autoUpdate -NotePropertyValue $false -Force
        }
        Write-LabUserJson $settingsPath $settings
        Set-LabCoreMcp (Join-Path $target 'mcp-config.json') 'mcpServers'
        if ($includeVSCode) { Set-LabEditorSettings (Join-Path $CodeUserRoot 'settings.json') }
        $copilot = Join-Path $Root 'tools\copilot\copilot.exe'
        $installed = Invoke-LabProfileCommand $copilot @('plugin', 'list', '--json') | ConvertFrom-Json
        $installed = @($installed)
        foreach ($bundle in $manifest.bundles) {
            foreach ($entry in @($installed | Where-Object name -EQ $bundle.name)) {
                if (-not $entry.PSObject.Properties['marketplace'] -or $entry.marketplace -ne 'fabric-collection' -or $entry.version -ne $bundle.version) {
                    throw "Existing plugin $($bundle.name) conflicts with the frozen lab bundle; ask the coach to merge it."
                }
            }
        }
        if (-not $existing) {
            $null = Invoke-LabProfileCommand $copilot @('plugin', 'marketplace', 'add', $manifest.marketplace)
            $settings = Read-LabUserJson $settingsPath
            $settings.extraKnownMarketplaces.'fabric-collection' | Add-Member -NotePropertyName autoUpdate -NotePropertyValue $false -Force
            Write-LabUserJson $settingsPath $settings
        }
        foreach ($bundle in $manifest.bundles) {
            if (@($installed | Where-Object name -EQ $bundle.name).Count -eq 0) {
                $null = Invoke-LabProfileCommand $copilot @('plugin', 'install', "$($bundle.name)@fabric-collection")
            }
        }
        $installed = Invoke-LabProfileCommand $copilot @('plugin', 'list', '--json') | ConvertFrom-Json
        $installed = @($installed)
        foreach ($bundle in $manifest.bundles) {
            if (@($installed | Where-Object { $_.name -eq $bundle.name -and $_.version -eq $bundle.version -and $_.enabled }).Count -ne 1) {
                throw "Frozen plugin is missing or disabled: $($bundle.name)."
            }
        }
        if ($includeVSCode) {
            $code = Join-Path $Root 'tools\vscode\bin\code.cmd'
            $extensions = Invoke-LabProfileCommand $code @('--list-extensions', '--show-versions')
            foreach ($extension in $manifest.extensions) {
                $installed = @($extensions -split '\r?\n' | Where-Object { $_ -match ('^' + [regex]::Escape($extension.id) + '@') })
                if ($extension.source -eq 'builtin') {
                    if ($installed.Count) { throw "User extension overrides the frozen bundled component: $($extension.id). Ask the coach to review; no extension was removed." }
                    Assert-LabBundledVSCodeExtension $Root $manifest.vscode $extension $code
                } elseif ($extension.source -eq 'vsix') {
                    if ($installed.Count -gt 1 -or ($installed.Count -eq 1 -and $installed[0] -ine "$($extension.id)@$($extension.version)")) {
                        throw "Existing VS Code extension conflicts with the frozen standalone version: $($extension.id). No downgrade was attempted."
                    }
                    if ($installed.Count -eq 1) { continue }
                    $null = Invoke-LabProfileCommand $code @('--install-extension', $extension.path, '--force', '--do-not-sync', '--do-not-include-pack-dependencies') `
                        -DiagnosticPath (Join-Path $target 'logs\microhack-vscode-extension-install.log')
                } else { throw "Unsupported frozen VS Code extension source: $($extension.id)." }
            }
            $extensions = Invoke-LabProfileCommand $code @('--list-extensions', '--show-versions')
            foreach ($extension in $manifest.extensions) {
                $installed = @($extensions -split '\r?\n' | Where-Object { $_ -match ('^' + [regex]::Escape($extension.id) + '@') })
                if ($extension.source -eq 'builtin') {
                    if ($installed.Count) {
                        throw "User extension overrides the frozen bundled component after preparation: $($extension.id)."
                    }
                    Assert-LabBundledVSCodeExtension $Root $manifest.vscode $extension $code
                } elseif ($installed.Count -ne 1 -or $installed[0] -ine "$($extension.id)@$($extension.version)") {
                    throw "Frozen VS Code extension is missing: $($extension.id)."
                }
            }
        }
        $status = [pscustomobject]@{
            snapshot = (Get-FileHash -LiteralPath $manifestPath -Algorithm SHA256).Hash
            configurationComplete = $true
            fabricAuthentication = 'NOT VERIFIED: sign in as the lab Entra identity and list workspaces through fabric-core.'
        }
        if (-not $includeVSCode) { $status | Add-Member -NotePropertyName host -NotePropertyValue $HostMode }
        Write-LabUserJson $statusPath $status
        if ($includeVSCode) { Write-Host 'Frozen lab configuration ready. GitHub sign-in and Fabric Core MCP sign-in/tool-call verification are separate, interactive steps.' }
        else { Write-Host "$HostMode profile configuration ready; VS Code extension preparation was not checked. GitHub and Fabric Core MCP sign-in/tool-call verification remain separate, interactive steps." }
    } finally {
        $env:COPILOT_HOME = $originalHome
        $setupLock.Dispose()
    }
}

if ($MyInvocation.InvocationName -ne '.') {
    Invoke-LabUserInitialization $LabRoot $env:USERPROFILE (Join-Path $env:APPDATA 'Code\User') -HostMode $HostMode
}
