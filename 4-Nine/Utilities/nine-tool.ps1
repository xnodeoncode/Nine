<#
# NINE_TOOLSET_VERSION=1.3.0
.SYNOPSIS
    Download, validate, install, and manage Nine on Windows.

.DESCRIPTION
    Uses the public GitHub Releases Windows ZIP and its checksum manifest. Draft
    releases are intentionally excluded. A completed validation may optionally
    continue into the setup executable; install runs that flow directly.

.EXAMPLE
    .\nine-tool.ps1 validate

.EXAMPLE
    .\nine-tool.ps1 validate 1.3.0 -CiMode

.EXAMPLE
    .\nine-tool.ps1 install

.EXAMPLE
    .\nine-tool.ps1 install -Local C:\Downloads\Nine-1.3.0-Windows-x64.zip
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Command,

    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Arguments
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$ScriptDirectory = Split-Path -Parent $PSCommandPath
$Repository = if ($env:NINE_RELEASE_REPOSITORY) {
    $env:NINE_RELEASE_REPOSITORY
} else {
    'xnodeoncode/Nine'
}
$ReleaseApi = "https://api.github.com/repos/$Repository/releases"
$InstallRoot = if ($env:LOCALAPPDATA) {
    Join-Path $env:LOCALAPPDATA 'Nine'
} else {
    Join-Path $HOME 'AppData\Local\Nine'
}
$UtilitiesDirectory = Join-Path $InstallRoot 'Utilities'
$ManifestDirectory = $InstallRoot
$LogDirectory = Join-Path $HOME 'Downloads/Nine/Logs'

function Show-Usage {
    @'
Usage:
  nine-tool.ps1 install [version] [-Local <zip-or-directory>] [-Force]
  nine-tool.ps1 validate [version] [-Local <zip-or-directory>] [-CiMode]
  nine-tool.ps1 start [path-to-Nine.exe]
  nine-tool.ps1 status
  nine-tool.ps1 remove [options]
  nine-tool.ps1 diagnose [path-to-Nine.exe]
  nine-tool.ps1 help

Without a version, install and validate use the latest public GitHub release.
Validation checks the Windows ZIP checksum, archive paths, required files, and
the packaged Install/CHECKSUMS.sha256 manifest. Draft releases are never used.
'@ | Write-Host
}

function Get-CurrentToolsetSource {
    param([string]$PreferredDirectory)

    if ($env:NINE_TOOLSET_DIRECTORY -and
        (Test-Path -LiteralPath (Join-Path $env:NINE_TOOLSET_DIRECTORY 'nine-tool.ps1') -PathType Leaf) -and
        (Get-ToolsetVersion (Join-Path $env:NINE_TOOLSET_DIRECTORY 'nine-tool.ps1')) -ge (Get-ToolsetVersion $PSCommandPath)) {
        Install-CurrentToolset -SourceDirectory $env:NINE_TOOLSET_DIRECTORY
        return $env:NINE_TOOLSET_DIRECTORY
    }
    if ($PreferredDirectory -and
        (Test-Path -LiteralPath (Join-Path $PreferredDirectory 'nine-tool.ps1') -PathType Leaf) -and
        (Get-ToolsetVersion (Join-Path $PreferredDirectory 'nine-tool.ps1')) -ge (Get-ToolsetVersion $PSCommandPath)) {
        Install-CurrentToolset -SourceDirectory $PreferredDirectory
        return $PreferredDirectory
    }

    $toolsetVersion = (Get-ToolsetVersion $PSCommandPath).ToString()
    $temporaryDirectory = Join-Path ([IO.Path]::GetTempPath()) ("Nine-toolset-" + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Path $temporaryDirectory | Out-Null
    try {
        $release = Get-PublishedRelease -Version $toolsetVersion
        $archiveName = "Nine-$toolsetVersion-Windows-x64.zip"
        $archiveAsset = Find-ReleaseAsset -Release $release -Name $archiveName
        $checksumAsset = Find-ReleaseAsset -Release $release -Name 'CHECKSUMS.sha256'
        $archivePath = Join-Path $temporaryDirectory $archiveName
        $checksumPath = Join-Path $temporaryDirectory 'CHECKSUMS.sha256'
        Invoke-Web -Uri $checksumAsset.browser_download_url -OutFile $checksumPath
        Invoke-Web -Uri $archiveAsset.browser_download_url -OutFile $archivePath
        Assert-FileChecksum -FilePath $archivePath -ManifestPath $checksumPath
        Assert-ZipPaths -ZipPath $archivePath
        $extractDirectory = Join-Path $temporaryDirectory 'extracted'
        Expand-Archive -LiteralPath $archivePath -DestinationPath $extractDirectory -Force
        $utilities = Join-Path $extractDirectory 'Install\Utilities'
        if ((Get-ToolsetVersion (Join-Path $utilities 'nine-tool.ps1')) -lt (Get-ToolsetVersion $PSCommandPath)) {
            throw "The matching release ZIP is older than the running toolset."
        }
        Install-CurrentToolset -SourceDirectory $utilities
        return $utilities
    } finally {
        Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force -ErrorAction SilentlyContinue
    }
}

function Get-ReleaseVersion {
    param([string]$Tag)
    if ($Tag.StartsWith('v')) {
        return $Tag.Substring(1)
    }
    return $Tag
}

function Get-ToolsetVersion {
    param([Parameter(Mandatory)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) {
        return [version]'0.0.0'
    }
    $line = Get-Content -LiteralPath $Path | Where-Object {
        $_ -match '^# NINE_TOOLSET_VERSION='
    } | Select-Object -First 1
    if ($line -match '^# NINE_TOOLSET_VERSION=(.+)$') {
        try {
            return [version]$Matches[1]
        } catch {
            return [version]'0.0.0'
        }
    }
    return [version]'0.0.0'
}

function Invoke-Web {
    param(
        [Parameter(Mandatory)]
        [uri]$Uri,
        [string]$OutFile
    )

    $headers = @{
        'User-Agent' = 'Nine-Release-Tool'
        'Accept' = 'application/vnd.github+json'
    }
    if ($env:GH_TOKEN) {
        $headers.Authorization = "Bearer $($env:GH_TOKEN)"
    }

    if ($OutFile) {
        Invoke-WebRequest -Uri $Uri -Headers $headers -OutFile $OutFile
        return
    }
    Invoke-RestMethod -Uri $Uri -Headers $headers
}

function Find-ReleaseAsset {
    param(
        [Parameter(Mandatory)]
        $Release,
        [Parameter(Mandatory)]
        [string]$Name
    )

    $asset = @($Release.assets | Where-Object { $_.name -eq $Name } | Select-Object -First 1)
    if (-not $asset) {
        throw "Release v$($Release.tag_name.TrimStart('v')) is missing required asset: $Name"
    }
    return $asset
}

function Get-PublishedRelease {
    param([string]$Version)

    $uri = if ($Version) {
        "$ReleaseApi/tags/v$(Get-ReleaseVersion $Version)"
    } else {
        "$ReleaseApi/latest"
    }
    $release = Invoke-Web -Uri $uri
    if ($release.draft -eq $true) {
        throw "Draft releases cannot be used by the public install flow."
    }
    if ($release.prerelease -eq $true -and -not $Version) {
        throw "The latest release unexpectedly resolved to a prerelease."
    }
    return $release
}

function Get-ChecksumEntry {
    param(
        [Parameter(Mandatory)]
        [string]$ManifestPath,
        [Parameter(Mandatory)]
        [string]$FileName
    )

    foreach ($line in Get-Content -LiteralPath $ManifestPath) {
        if ($line -match '^([0-9a-fA-F]{64})\s+\*?(?:\.\/)?(.+)$') {
            $candidate = $Matches[2].Replace('\', '/')
            if ($candidate -eq $FileName -or [IO.Path]::GetFileName($candidate) -eq $FileName) {
                return $Matches[1].ToLowerInvariant()
            }
        }
    }
    throw "Checksum entry was not found for $FileName in $ManifestPath"
}

function Assert-FileChecksum {
    param(
        [Parameter(Mandatory)]
        [string]$FilePath,
        [Parameter(Mandatory)]
        [string]$ManifestPath
    )

    $expected = Get-ChecksumEntry -ManifestPath $ManifestPath -FileName ([IO.Path]::GetFileName($FilePath))
    $actual = (Get-FileHash -LiteralPath $FilePath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actual -ne $expected) {
        throw "SHA-256 mismatch for $([IO.Path]::GetFileName($FilePath))."
    }
    Write-Host "  PASS  SHA-256 $([IO.Path]::GetFileName($FilePath))"
}

function Assert-ZipPaths {
    param([Parameter(Mandatory)][string]$ZipPath)

    Add-Type -AssemblyName System.IO.Compression
    $archive = [IO.Compression.ZipFile]::OpenRead($ZipPath)
    try {
        foreach ($entry in $archive.Entries) {
            $name = $entry.FullName.Replace('\', '/')
            $segments = @($name -split '/')
            if ([string]::IsNullOrWhiteSpace($name) -or
                $name.StartsWith('/') -or
                ($segments -contains '..') -or
                $name -match '^[A-Za-z]:') {
                throw "Unsafe ZIP path detected: $($entry.FullName)"
            }
        }
    } finally {
        $archive.Dispose()
    }
    Write-Host '  PASS  ZIP paths'
}

function Assert-InstallChecksums {
    param([Parameter(Mandatory)][string]$InstallDirectory)

    $manifest = Join-Path $InstallDirectory 'CHECKSUMS.sha256'
    if (-not (Test-Path -LiteralPath $manifest -PathType Leaf)) {
        throw "Install checksum manifest was not found: $manifest"
    }
    foreach ($line in Get-Content -LiteralPath $manifest) {
        if ($line -notmatch '^([0-9a-fA-F]{64})\s+\*?(?:\.\/)?(.+)$') {
            if ($line.Trim()) { throw "Invalid checksum manifest entry: $line" }
            continue
        }
        $relative = $Matches[2].Replace('\', '/')
        $expected = $Matches[1].ToLowerInvariant()
        $file = Join-Path $InstallDirectory $relative
        if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
            if ($relative -like '*.AppImage' -or
                ($relative -like 'Utilities/*.sh')) {
                continue
            }
            throw "Checksum target is missing from the release: $relative"
        }
        $actual = (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actual -ne $expected) {
            throw "SHA-256 mismatch in Install manifest: $relative"
        }
    }
    Write-Host '  PASS  Install/CHECKSUMS.sha256'
}

function Resolve-Release {
    param(
        [string]$Version,
        [string]$LocalSource,
        [switch]$KeepDownload
    )

    $temporaryDirectory = $null
    $releaseDirectory = $null
    $archivePath = $null
    $checksumPath = $null

    try {
        if ($LocalSource) {
            if (Test-Path -LiteralPath $LocalSource -PathType Container) {
                $releaseDirectory = (Resolve-Path -LiteralPath $LocalSource).Path
            } elseif (Test-Path -LiteralPath $LocalSource -PathType Leaf) {
                $archivePath = (Resolve-Path -LiteralPath $LocalSource).Path
                $checksumPath = Join-Path (Split-Path -Parent $archivePath) 'CHECKSUMS.sha256'
                if (-not (Test-Path -LiteralPath $checksumPath -PathType Leaf)) {
                    $checksumPath = Join-Path (Split-Path -Parent $archivePath) 'CHECKSUMS.txt'
                }
                if (-not (Test-Path -LiteralPath $checksumPath -PathType Leaf)) {
                    throw 'A CHECKSUMS.sha256 or CHECKSUMS.txt file is required beside a local archive.'
                }
            } else {
                throw "Local release source was not found: $LocalSource"
            }
        } else {
            $release = Get-PublishedRelease -Version $Version
            $Version = Get-ReleaseVersion $release.tag_name
            $archiveName = "Nine-$Version-Windows-x64.zip"
            $checksumAsset = Find-ReleaseAsset -Release $release -Name 'CHECKSUMS.sha256'
            $archiveAsset = Find-ReleaseAsset -Release $release -Name $archiveName
            $temporaryDirectory = Join-Path ([IO.Path]::GetTempPath()) ("Nine-release-" + [guid]::NewGuid().ToString('N'))
            New-Item -ItemType Directory -Path $temporaryDirectory | Out-Null
            $archivePath = Join-Path $temporaryDirectory $archiveName
            $checksumPath = Join-Path $temporaryDirectory 'CHECKSUMS.sha256'
            Invoke-Web -Uri $checksumAsset.browser_download_url -OutFile $checksumPath
            Write-Host "Downloading Nine $Version Windows release..."
            Invoke-Web -Uri $archiveAsset.browser_download_url -OutFile $archivePath
        }

        if ($archivePath) {
            Assert-FileChecksum -FilePath $archivePath -ManifestPath $checksumPath
            Assert-ZipPaths -ZipPath $archivePath
            if (-not $temporaryDirectory) {
                $temporaryDirectory = Join-Path ([IO.Path]::GetTempPath()) ("Nine-release-" + [guid]::NewGuid().ToString('N'))
                New-Item -ItemType Directory -Path $temporaryDirectory | Out-Null
            }
            $extractDirectory = Join-Path $temporaryDirectory 'extracted'
            if (Test-Path -LiteralPath $extractDirectory) {
                Remove-Item -LiteralPath $extractDirectory -Recurse -Force
            }
            Expand-Archive -LiteralPath $archivePath -DestinationPath $extractDirectory -Force
            $releaseDirectory = $extractDirectory
        }

        $installDirectory = Join-Path $releaseDirectory 'Install'
        if (-not (Test-Path -LiteralPath $installDirectory -PathType Container)) {
            $installDirectory = Get-ChildItem -LiteralPath $releaseDirectory -Directory -Filter 'Install' -Recurse |
                Select-Object -First 1 -ExpandProperty FullName
        }
        if (-not $installDirectory) {
            throw "The release does not contain an Install directory."
        }

        Assert-InstallChecksums -InstallDirectory $installDirectory

        if (-not $Version) {
            $portable = Get-ChildItem -LiteralPath $installDirectory -File -Filter 'Nine-*-Portable.exe' |
                Select-Object -First 1
            if ($portable -and $portable.Name -match '^Nine-(.+)-x64-Portable\.exe$') {
                $Version = $Matches[1]
            }
        }
        if (-not $Version) {
            throw 'Could not determine the release version.'
        }

        $setup = Get-ChildItem -LiteralPath $installDirectory -File -Filter "Nine-$Version-x64-Setup.exe"
        $portable = Get-ChildItem -LiteralPath $installDirectory -File -Filter "Nine-$Version-x64-Portable.exe"
        $utilities = Join-Path $installDirectory 'Utilities'
        if (-not $setup -or -not $portable) {
            throw "The release is missing Nine-$Version Windows setup or portable executables."
        }
        foreach ($required in @('nine-tool.ps1', 'install-desktop-integration.ps1')) {
            $requiredPath = Join-Path $utilities $required
            if (-not (Test-Path -LiteralPath $requiredPath -PathType Leaf)) {
                throw "The release is missing Install/Utilities/$required."
            }
        }

        return @{
            Version = $Version
            ReleaseDirectory = $releaseDirectory
            InstallDirectory = $installDirectory
            TemporaryDirectory = $temporaryDirectory
        }
    } catch {
        if ($temporaryDirectory -and -not $KeepDownload) {
            Remove-Item -LiteralPath $temporaryDirectory -Recurse -Force -ErrorAction SilentlyContinue
        }
        throw
    }
}

function Read-InstallArguments {
    param([string[]]$InputArguments)

    $result = @{
        Version = $null
        Local = $null
        CiMode = $false
        Force = $false
        KeepDownload = $false
    }
    for ($index = 0; $index -lt $InputArguments.Count; $index++) {
        switch ($InputArguments[$index]) {
            '--local' {
                if ($index + 1 -ge $InputArguments.Count) { throw '--local requires a ZIP or directory path.' }
                $result.Local = $InputArguments[++$index]
            }
            '-Local' {
                if ($index + 1 -ge $InputArguments.Count) { throw '-Local requires a ZIP or directory path.' }
                $result.Local = $InputArguments[++$index]
            }
            { $_ -in @('--ci-mode', '-CiMode') } { $result.CiMode = $true }
            { $_ -in @('-Force', '--force') } { $result.Force = $true }
            '--latest' { $result.Version = $null }
            '--keep-download' { $result.KeepDownload = $true }
            default {
                if ($_.StartsWith('-')) { throw "Unknown option: $_" }
                if ($result.Version) { throw 'Only one release version may be supplied.' }
                $result.Version = $_
            }
        }
    }
    return $result
}

function Invoke-ReleaseInstall {
    param(
        [Parameter(Mandatory)]
        $Resolved,
        [string]$RequestedVersion,
        [switch]$Force
    )

    $requestedVersion = if ($RequestedVersion) {
        [version](Get-ReleaseVersion $RequestedVersion)
    } else {
        [version]$Resolved.Version
    }
    $installedTool = Join-Path $InstallRoot 'Utilities\nine-tool.ps1'
    $runningToolsetVersion = Get-ToolsetVersion $PSCommandPath
    $packagedToolsetVersion = Get-ToolsetVersion (Join-Path $Resolved.InstallDirectory 'Utilities\nine-tool.ps1')
    $currentToolsetVersion = @($runningToolsetVersion, $packagedToolsetVersion) |
        Sort-Object -Descending | Select-Object -First 1
    $installedToolsetVersion = Get-ToolsetVersion $installedTool
    $isCrossVersionInstall = $null -ne $RequestedVersion -and
        $requestedVersion -ne $runningToolsetVersion
    if ($isCrossVersionInstall -and $installedToolsetVersion -lt $currentToolsetVersion) {
        Write-Host "Installing current Nine toolset $currentToolsetVersion before application version $($Resolved.Version)..."
        $packagedToolset = Join-Path $Resolved.InstallDirectory 'Utilities'
        if ($packagedToolsetVersion -ge $runningToolsetVersion) {
            Get-CurrentToolsetSource -PreferredDirectory $packagedToolset | Out-Null
        } else {
            Get-CurrentToolsetSource | Out-Null
        }
    } elseif ($installedToolsetVersion -lt $currentToolsetVersion) {
        Write-Host "Updating Nine toolset to $currentToolsetVersion..."
        Get-CurrentToolsetSource -PreferredDirectory (Join-Path $Resolved.InstallDirectory 'Utilities') | Out-Null
    }

    $packagedInstaller = Join-Path $Resolved.InstallDirectory 'Utilities\install-desktop-integration.ps1'
    $installer = $packagedInstaller
    if ((Get-Content -LiteralPath $packagedInstaller -Raw) -match 'PLACEHOLDER|not implemented yet') {
        $installer = $null
    }

    if (-not $installer) {
        $candidateInstallers = @(
            (Join-Path $InstallRoot 'Utilities\install-desktop-integration.ps1'),
            (Join-Path $ScriptDirectory 'install-desktop-integration.ps1')
        )
        $candidateInstallers = $candidateInstallers | Sort-Object {
            Get-ToolsetVersion $_
        } -Descending
        foreach ($candidate in $candidateInstallers) {
            if ((Test-Path -LiteralPath $candidate -PathType Leaf) -and
                (Get-Content -LiteralPath $candidate -Raw) -notmatch 'PLACEHOLDER|not implemented yet') {
                $installer = $candidate
                break
            }
        }
    }

    if (-not $installer) {
        $setup = Get-ChildItem -LiteralPath $Resolved.InstallDirectory -File -Filter "Nine-$($Resolved.Version)-x64-Setup.exe" |
            Select-Object -First 1
        if (-not $setup) {
            throw "The release is missing Nine-$($Resolved.Version) setup and has no usable installer helper."
        }
        Write-Host "Installing $($setup.Name) with current toolset..."
        $process = Start-Process -FilePath $setup.FullName -Wait -PassThru
        if ($process.ExitCode -ne 0) {
            throw "Nine installer exited with code $($process.ExitCode)."
        }
        return
    }

    $hostExe = (Get-Process -Id $PID).Path
    & $hostExe -NoProfile -ExecutionPolicy Bypass -File $installer `
        -ReleaseDirectory $Resolved.ReleaseDirectory -Force:$Force
    if ($LASTEXITCODE -ne 0) {
        throw "Installation failed with exit code $LASTEXITCODE."
    }

}

function Install-CurrentToolset {
    param(
        [string]$SourceDirectory = $ScriptDirectory
    )

    $toolDirectory = Join-Path $InstallRoot 'Utilities'
    New-Item -ItemType Directory -Force -Path $toolDirectory | Out-Null
    $sourceVersion = Get-ToolsetVersion $PSCommandPath
    $installedVersion = Get-ToolsetVersion (Join-Path $toolDirectory 'nine-tool.ps1')
    $candidateVersion = Get-ToolsetVersion (Join-Path $SourceDirectory 'nine-tool.ps1')
    $useSourceSet = $candidateVersion -ge $sourceVersion -and
        $candidateVersion -ge $installedVersion

    if ($useSourceSet) {
        Get-ChildItem -LiteralPath $SourceDirectory -File -Filter '*.ps1' |
            ForEach-Object {
                $installedPath = Join-Path $toolDirectory $_.Name
                if ((Get-ToolsetVersion $_.FullName) -ge (Get-ToolsetVersion $installedPath)) {
                    Copy-Item -LiteralPath $_.FullName -Destination $installedPath -Force
                }
            }
    } elseif ($sourceVersion -ge $installedVersion) {
        Copy-Item -LiteralPath $PSCommandPath -Destination (Join-Path $toolDirectory 'nine-tool.ps1') -Force
    }

    $toolCommand = @'
@echo off
set "NINE_TOOL=%LOCALAPPDATA%\Nine\Utilities\nine-tool.ps1"
where pwsh >nul 2>nul
if %ERRORLEVEL% EQU 0 (
  pwsh -NoProfile -ExecutionPolicy Bypass -File "%NINE_TOOL%" %*
) else (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%NINE_TOOL%" %*
)
'@
    $nineCommand = @'
@echo off
set "NINE_TOOL=%LOCALAPPDATA%\Nine\Utilities\nine-tool.ps1"
where pwsh >nul 2>nul
if %ERRORLEVEL% EQU 0 (
  pwsh -NoProfile -ExecutionPolicy Bypass -File "%NINE_TOOL%" start %*
) else (
  powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%NINE_TOOL%" start %*
)
'@
    Set-Content -LiteralPath (Join-Path $toolDirectory 'nine-tool.cmd') -Value $toolCommand -Encoding ascii
    Set-Content -LiteralPath (Join-Path $toolDirectory 'nine.cmd') -Value $nineCommand -Encoding ascii

    $currentPath = [Environment]::GetEnvironmentVariable('Path', 'User')
    if (-not (($currentPath -split ';') -contains $toolDirectory)) {
        [Environment]::SetEnvironmentVariable(
            'Path',
            (($currentPath -split ';' | Where-Object { $_ }) + $toolDirectory -join ';'),
            'User'
        )
    }
    if (-not (($env:Path -split ';') -contains $toolDirectory)) {
        $env:Path += ";$toolDirectory"
    }
}

function Invoke-Validation {
    param(
        [string]$Version,
        [string]$Local,
        [switch]$CiMode,
        [switch]$Force,
        [switch]$KeepDownload
    )

    $resolved = Resolve-Release -Version $Version -LocalSource $Local -KeepDownload:$KeepDownload
    try {
        $logPath = Join-Path $LogDirectory ("nine-$($resolved.Version)-validation.log")
        New-Item -ItemType Directory -Force -Path $LogDirectory | Out-Null
        $result = @(
            "Validated Nine $($resolved.Version) Windows release."
            "Release directory: $($resolved.ReleaseDirectory)"
            'Overall: READY TO INSTALL'
        )
        $result | Set-Content -LiteralPath $logPath
        $result | Write-Host

        if (-not $CiMode) {
            $reply = Read-Host 'Install now? [y/N]'
            if ($reply -match '^[Yy]$') {
                Invoke-ReleaseInstall -Resolved $resolved -RequestedVersion $Version -Force:$Force
            }
        }
        Write-Host "Validation log: $logPath"
    } finally {
        if ($resolved.TemporaryDirectory -and -not $KeepDownload) {
            Remove-Item -LiteralPath $resolved.TemporaryDirectory -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

function Get-InstalledNine {
    $registryScopes = @(
        @{
            Scope = 'CurrentUser'
            Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
        },
        @{
            Scope = 'AllUsers'
            Path = 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
        }
    )
    foreach ($registryScope in $registryScopes) {
        $candidates = Get-ItemProperty -Path $registryScope.Path -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -eq 'Nine' -and $_.InstallLocation } |
            Sort-Object DisplayVersion -Descending
        foreach ($candidate in $candidates) {
            $exe = Get-ChildItem -LiteralPath $candidate.InstallLocation -File -Filter 'Nine.exe' -Recurse -ErrorAction SilentlyContinue |
                Select-Object -First 1
            if ($exe) {
                return @{
                    Version = $candidate.DisplayVersion
                    Path = $exe.FullName
                    InstallLocation = $candidate.InstallLocation
                    InstallType = 'NSIS'
                    Scope = $registryScope.Scope
                    ArpPath = $candidate.PSPath
                    UninstallCommand = $candidate.UninstallString
                }
            }
        }
    }

    $manifest = Get-ChildItem -LiteralPath $ManifestDirectory -File -Filter 'install-*.manifest' -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
    if ($manifest) {
        $manifestValues = Read-Manifest -Path $manifest.FullName
        if ($manifestValues.APPLICATION_PATH -and
            (Test-Path -LiteralPath $manifestValues.APPLICATION_PATH -PathType Leaf)) {
            return @{
                Version = $manifestValues.VERSION
                Path = $manifestValues.APPLICATION_PATH
                InstallLocation = Split-Path -Parent $manifestValues.APPLICATION_PATH
                InstallType = $manifestValues.INSTALL_TYPE
                Scope = $manifestValues.INSTALL_SCOPE
                ArpPath = $null
                UninstallCommand = $manifestValues.UNINSTALL_COMMAND
            }
        }
    }

    $portableRoots = @(
        $HOME,
        (Join-Path $HOME 'Downloads'),
        (Join-Path $HOME 'Desktop'),
        $env:LOCALAPPDATA
    ) | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Container) } |
        Select-Object -Unique
    $portable = foreach ($root in $portableRoots) {
        Get-ChildItem -LiteralPath $root -File -Filter 'Nine-*-x64-Portable.exe' `
            -ErrorAction SilentlyContinue
    }
    $portable = $portable |
        Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
    if ($portable) {
        $version = if ($portable.Name -match '^Nine-(.+)-x64-Portable\.exe$') { $Matches[1] } else { $null }
        return @{
            Version = $version
            Path = $portable.FullName
            InstallLocation = $portable.DirectoryName
            InstallType = 'Portable'
            Scope = 'CurrentUser'
            ArpPath = $null
            UninstallCommand = $null
        }
    }
    throw 'No registered NSIS installation or known portable Nine executable was found. Pass an explicit portable path to diagnose/start.'
}

function Read-Manifest {
    param([Parameter(Mandatory)][string]$Path)

    $values = @{}
    foreach ($line in Get-Content -LiteralPath $Path) {
        if ($line -match '^([^=]+)=(.*)$') {
            $values[$Matches[1]] = $Matches[2]
        }
    }
    return $values
}

function Show-Status {
    $installed = Get-InstalledNine
    $manifest = Get-ChildItem -LiteralPath $ManifestDirectory -File -Filter 'install-*.manifest' -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
    $values = if ($manifest) { Read-Manifest -Path $manifest.FullName } else { @{} }

    Write-Host 'Nine Installation Status'
    Write-Host '========================'
    Write-Host "Manifest: $(if ($manifest) { $manifest.FullName } else { 'not found' })"
    Write-Host "Toolset: $(if ($values.ACTIVE_TOOLSET_VERSION) { $values.ACTIVE_TOOLSET_VERSION } else { Get-ToolsetVersion $PSCommandPath })"
    Write-Host
    Write-Host "Installed: $(if ($values.INSTALLED_ON) { $values.INSTALLED_ON } else { 'unknown' })"
    Write-Host "Result: $(if ($values.INSTALL_SUCCESS -eq 'true') { 'successful' } elseif ($manifest) { 'completed-with-errors' } else { 'not recorded' })"
    Write-Host "Warnings: $(if ($values.INSTALL_WARNINGS) { $values.INSTALL_WARNINGS } else { '0' })"
    Write-Host "Errors: $(if ($values.INSTALL_ERRORS) { $values.INSTALL_ERRORS } else { '0' })"

    Write-Host
    Write-Host 'Active Installation'
    Write-Host '-------------------'
    Write-Host "Install type: $($installed.InstallType)"
    Write-Host "Install scope: $($installed.Scope)"
    Write-Host "Nine version: $(if ($installed.Version) { $installed.Version } else { 'unknown' })"
    Write-Host "Install path: $($installed.InstallLocation)"
    Write-Host "Active executable: $($installed.Path)"
    Write-Host "Utilities path: $(Join-Path $InstallRoot 'Utilities')"
    Write-Host "Command path: $(Join-Path $InstallRoot 'Utilities')"
    Write-Host "Data path: $(if ($values.DATA_DIRECTORY) { $values.DATA_DIRECTORY } else { Join-Path $env:APPDATA 'Nine' })"

    Write-Host
    Write-Host 'Integration Steps'
    Write-Host '-----------------'
    $integration = @(
        'UTILITY_DIAGNOSE_STARTUP',
        'UTILITY_INSTALL_DESKTOP',
        'UTILITY_TOOL',
        'COMMAND_NINE',
        'COMMAND_NINE_TOOL',
        'START_MENU_PRESENT',
        'DESKTOP_PRESENT'
    )
    foreach ($key in $integration) {
        $value = if ($values.ContainsKey($key)) { $values[$key] } else { 'not recorded' }
        '{0,-34}{1}' -f "${key}:", $value | Write-Host
    }

    Write-Host
    Write-Host 'System Integration'
    Write-Host '------------------'
    '{0,-34}{1}' -f 'ARP_ENTRY:', $(if ($installed.ArpPath) { 'present' } else { 'missing' }) | Write-Host
    '{0,-34}{1}' -f 'ARP_REGISTRY_PATH:', $(if ($installed.ArpPath) { $installed.ArpPath } else { 'not registered' }) | Write-Host
    '{0,-34}{1}' -f 'UNINSTALL_COMMAND:', $(if ($installed.UninstallCommand) { $installed.UninstallCommand } else { 'not available' }) | Write-Host
    '{0,-34}{1}' -f 'PATH_ADDED_BY_NINE:', $(if ($values.PATH_ADDED_BY_NINE) { $values.PATH_ADDED_BY_NINE } else { 'not recorded' }) | Write-Host
}

function Invoke-Sibling {
    param([string]$Name, [string[]]$SiblingArguments)
    $path = Join-Path $ScriptDirectory $Name
    if (-not (Test-Path -LiteralPath $path -PathType Leaf)) {
        throw "$Name was not found in $ScriptDirectory."
    }
    $hostExe = (Get-Process -Id $PID).Path
    & $hostExe -NoProfile -ExecutionPolicy Bypass -File $path @SiblingArguments
    exit $LASTEXITCODE
}

try {
    switch ($Command) {
        'install' {
            $options = Read-InstallArguments $Arguments
            $resolved = Resolve-Release -Version $options.Version -LocalSource $options.Local -KeepDownload:$options.KeepDownload
            try {
                Invoke-ReleaseInstall -Resolved $resolved -RequestedVersion $options.Version -Force:$options.Force
            } finally {
                if ($resolved.TemporaryDirectory -and -not $options.KeepDownload) {
                    Remove-Item -LiteralPath $resolved.TemporaryDirectory -Recurse -Force -ErrorAction SilentlyContinue
                }
            }
        }
        'validate' {
            $options = Read-InstallArguments $Arguments
            Invoke-Validation -Version $options.Version -Local $options.Local -CiMode:$options.CiMode `
                -Force:$options.Force -KeepDownload:$options.KeepDownload
        }
        'start' {
            if ($Arguments.Count -gt 1) { throw 'start accepts at most one executable path.' }
            $path = if ($Arguments.Count -eq 1) { (Resolve-Path -LiteralPath $Arguments[0]).Path } else { (Get-InstalledNine).Path }
            Start-Process -FilePath $path
        }
        'status' {
            Show-Status
        }
        'remove' { Invoke-Sibling 'nine-removal.ps1' $Arguments }
        'diagnose' { Invoke-Sibling 'diagnose-startup.ps1' $Arguments }
        { $_ -in @('help', '-h', '--help', $null) } { Show-Usage }
        default { throw "Unknown command: $Command" }
    }
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
