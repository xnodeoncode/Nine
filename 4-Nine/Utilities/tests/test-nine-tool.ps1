$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$scriptDirectory = Split-Path -Parent $PSCommandPath
$tool = Join-Path (Split-Path -Parent $scriptDirectory) 'nine-tool.ps1'
$temporaryDirectory = Join-Path ([IO.Path]::GetTempPath()) ("Nine-tool-test-" + [guid]::NewGuid().ToString('N'))
$releaseRoot = Join-Path $temporaryDirectory 'release'
$installDirectory = Join-Path $releaseRoot 'Install'
$utilitiesDirectory = Join-Path $installDirectory 'Utilities'

try {
    New-Item -ItemType Directory -Force -Path $utilitiesDirectory | Out-Null
    Set-Content -LiteralPath (Join-Path $installDirectory 'Nine-9.9.9-x64-Setup.exe') -Value 'setup'
    Set-Content -LiteralPath (Join-Path $installDirectory 'Nine-9.9.9-x64-Portable.exe') -Value 'portable'
    Set-Content -LiteralPath (Join-Path $utilitiesDirectory 'nine-tool.ps1') -Value '# tool'
    Set-Content -LiteralPath (Join-Path $utilitiesDirectory 'install-desktop-integration.ps1') -Value '# installer'

    $installManifest = Join-Path $installDirectory 'CHECKSUMS.sha256'
    Get-ChildItem -LiteralPath $installDirectory -Recurse -File |
        Where-Object { $_.FullName -ne $installManifest } |
        ForEach-Object {
            $hash = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
            $relative = $_.FullName.Substring($installDirectory.Length).TrimStart('\', '/') -replace '\\', '/'
            "$hash  ./$relative"
        } | Set-Content -LiteralPath $installManifest -Encoding ascii

    $zipPath = Join-Path $temporaryDirectory 'Nine-9.9.9-Windows-x64.zip'
    Compress-Archive -LiteralPath $installDirectory -DestinationPath $zipPath

    $checksumPath = Join-Path $temporaryDirectory 'CHECKSUMS.sha256'
    $zipHash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLowerInvariant()
    "$zipHash  $([IO.Path]::GetFileName($zipPath))" |
        Set-Content -LiteralPath $checksumPath -Encoding ascii

    & pwsh -NoProfile -File $tool validate -Local $zipPath -CiMode
    if ($LASTEXITCODE -ne 0) {
        throw "Local Windows release validation failed with exit code $LASTEXITCODE."
    }
    & pwsh -NoProfile -File $tool validate -Local $releaseRoot -CiMode
    if ($LASTEXITCODE -ne 0) {
        throw "Extracted Windows release validation failed with exit code $LASTEXITCODE."
    }

    $oldRelease = Join-Path $temporaryDirectory 'old-release'
    $oldInstall = Join-Path $oldRelease 'Install'
    $oldUtilities = Join-Path $oldInstall 'Utilities'
    New-Item -ItemType Directory -Force -Path $oldUtilities | Out-Null
    @'
#!/bin/sh
exit 0
'@ | Set-Content -LiteralPath (Join-Path $oldInstall 'Nine-1.2.3-x64-Setup.exe')
    if (-not $IsWindows) {
        & chmod +x (Join-Path $oldInstall 'Nine-1.2.3-x64-Setup.exe')
    }
    Set-Content -LiteralPath (Join-Path $oldInstall 'Nine-1.2.3-x64-Portable.exe') -Value 'portable'
    @'
# NINE_TOOLSET_VERSION=1.2.3
# PLACEHOLDER
'@ | Set-Content -LiteralPath (Join-Path $oldUtilities 'nine-tool.ps1')
    @'
# NINE_TOOLSET_VERSION=1.2.3
# PLACEHOLDER
'@ | Set-Content -LiteralPath (Join-Path $oldUtilities 'install-desktop-integration.ps1')
    $oldManifest = Join-Path $oldInstall 'CHECKSUMS.sha256'
    Get-ChildItem -LiteralPath $oldInstall -Recurse -File |
        Where-Object { $_.FullName -ne $oldManifest } |
        ForEach-Object {
            $hash = (Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
            $relative = $_.FullName.Substring($oldInstall.Length).TrimStart('\', '/') -replace '\\', '/'
            "$hash  ./$relative"
        } | Set-Content -LiteralPath $oldManifest -Encoding ascii

    $env:LOCALAPPDATA = Join-Path $temporaryDirectory 'local'
    $env:APPDATA = Join-Path $temporaryDirectory 'roaming'
    $env:NINE_TOOLSET_DIRECTORY = Split-Path -Parent $tool
    New-Item -ItemType Directory -Force -Path $env:LOCALAPPDATA, $env:APPDATA | Out-Null
    & pwsh -NoProfile -File $tool install -Local $oldRelease -Force
    if ($LASTEXITCODE -ne 0) {
        throw "Older release installation with current toolset failed with exit code $LASTEXITCODE."
    }
    $installedTool = Join-Path $env:LOCALAPPDATA 'Nine\Utilities\nine-tool.ps1'
    if (-not (Select-String -LiteralPath $installedTool -Pattern 'NINE_TOOLSET_VERSION=1.3.0' -Quiet)) {
        throw 'The current 1.3.0 toolset was not preserved for the older application install.'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $env:LOCALAPPDATA 'Nine\Utilities\nine-tool.cmd'))) {
        throw 'The nine-tool command wrapper was not registered.'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $env:LOCALAPPDATA 'Nine\Utilities\nine.cmd'))) {
        throw 'The nine launch command wrapper was not registered.'
    }
    if (-not (Test-Path -LiteralPath (Join-Path $env:LOCALAPPDATA 'Nine\Utilities\install-desktop-integration.ps1'))) {
        throw 'The synchronized Windows installer helper was not staged.'
    }

    $portablePath = Join-Path $env:LOCALAPPDATA 'Nine-1.2.3-x64-Portable.exe'
    Set-Content -LiteralPath $portablePath -Value 'portable'
    & pwsh -NoProfile -File $tool status
    if ($LASTEXITCODE -ne 0) {
        throw "Windows status failed with exit code $LASTEXITCODE."
    }

    Write-Host 'Windows nine-tool tests passed.'
} finally {
    Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force -ErrorAction SilentlyContinue
}
