<#
# NINE_TOOLSET_VERSION=1.3.0
.SYNOPSIS
    Install the Nine Windows setup and register the synchronized PowerShell toolset.

.DESCRIPTION
    Runs the NSIS setup from an extracted Nine Windows release, then copies the
    packaged PowerShell utilities into %LOCALAPPDATA%\Nine\Utilities and adds
    command shims for nine-tool, nine-tool.ps1, and nine to the current user's
    PATH. Existing application data is never removed.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$ReleaseDirectory,
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-ReleaseRoot {
    param([string]$Source)
    $root = if ($Source) {
        (Resolve-Path -LiteralPath $Source).Path
    } else {
        Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
    }
    if (Test-Path -LiteralPath (Join-Path $root 'Install') -PathType Container) {
        return $root
    }
    throw "Release directory was not found or does not contain Install: $root"
}

function Assert-NotRunning {
    $processes = @(Get-Process -Name 'Nine' -ErrorAction SilentlyContinue)
    if ($processes) {
        throw 'Nine is currently running. Close all Nine windows and retry installation.'
    }
}

function Confirm-DatabaseBackup {
    $dataDirectory = Join-Path $env:APPDATA 'Nine'
    $database = Get-ChildItem -LiteralPath $dataDirectory -File -Filter 'app_v*.db' -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $database -or $Force) {
        return
    }

    Write-Host "Existing Nine database found: $($database.FullName)" -ForegroundColor Yellow
    Write-Host 'Create a recovery backup before installation.'
    $reply = Read-Host 'Backup complete? Continue with installation? [y/N]'
    if ($reply -notmatch '^[Yy]$') {
        throw 'Installation cancelled. No application files were changed.'
    }
}

function Add-UserPath {
    param([Parameter(Mandatory)][string]$Directory)

    $current = [Environment]::GetEnvironmentVariable('Path', 'User')
    $entries = @($current -split ';' | Where-Object { $_ })
    $exists = $entries | Where-Object {
        $expanded = [Environment]::ExpandEnvironmentVariables($_)
        [string]::Equals(
            [IO.Path]::GetFullPath($expanded).TrimEnd('\'),
            [IO.Path]::GetFullPath($Directory).TrimEnd('\'),
            [StringComparison]::OrdinalIgnoreCase
        )
    } | Select-Object -First 1
    if (-not $exists) {
        $newPath = if ([string]::IsNullOrWhiteSpace($current)) {
            $Directory
        } else {
            "$current;$Directory"
        }
        [Environment]::SetEnvironmentVariable('Path', $newPath, 'User')
    }
    if (($env:Path -split ';') -notcontains $Directory) {
        $env:Path += ";$Directory"
    }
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

function Get-NineRegistration {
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
        $candidate = Get-ItemProperty -Path $registryScope.Path -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -eq 'Nine' -and $_.InstallLocation } |
            Sort-Object DisplayVersion -Descending |
            Select-Object -First 1
        if ($candidate) {
            return [pscustomobject]@{
                RegistryPath = $candidate.PSPath
                InstallLocation = $candidate.InstallLocation
                DisplayVersion = $candidate.DisplayVersion
                Scope = $registryScope.Scope
                UninstallCommand = $candidate.UninstallString
            }
        }
    }
    return $null
}

try {
    $releaseRoot = Get-ReleaseRoot $ReleaseDirectory
    $installSource = Join-Path $releaseRoot 'Install'
    $utilitySource = Join-Path $installSource 'Utilities'
    $setup = Get-ChildItem -LiteralPath $installSource -File -Filter 'Nine-*-x64-Setup.exe' |
        Sort-Object Name -Descending | Select-Object -First 1
    if (-not $setup) {
        throw "Nine Windows setup executable was not found under $installSource."
    }
    if (-not (Test-Path -LiteralPath (Join-Path $utilitySource 'nine-tool.ps1') -PathType Leaf)) {
        throw "Packaged utilities were not found under $utilitySource."
    }

    Assert-NotRunning
    Confirm-DatabaseBackup

    Write-Host "Installing $($setup.Name)..."
    $process = Start-Process -FilePath $setup.FullName -Wait -PassThru
    if ($process.ExitCode -ne 0) {
        throw "Nine installer exited with code $($process.ExitCode)."
    }

    $toolRoot = Join-Path $env:LOCALAPPDATA 'Nine'
    $toolDirectory = Join-Path $toolRoot 'Utilities'
    New-Item -ItemType Directory -Force -Path $toolDirectory | Out-Null
    Get-ChildItem -LiteralPath $utilitySource -File -Filter '*.ps1' |
        ForEach-Object {
            $installedPath = Join-Path $toolDirectory $_.Name
            if ((Get-ToolsetVersion $_.FullName) -ge (Get-ToolsetVersion $installedPath)) {
                Copy-Item -LiteralPath $_.FullName -Destination $installedPath -Force
            }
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
    Add-UserPath -Directory $toolDirectory

    $version = if ($setup.Name -match '^Nine-(.+)-x64-Setup\.exe$') { $Matches[1] } else { 'unknown' }
    $registration = Get-NineRegistration
    $applicationPath = if ($registration) {
        Get-ChildItem -LiteralPath $registration.InstallLocation -File -Filter 'Nine.exe' -Recurse -ErrorAction SilentlyContinue |
            Select-Object -First 1 -ExpandProperty FullName
    } else {
        $null
    }
    $toolCommandPath = Join-Path $toolDirectory 'nine-tool.cmd'
    $nineCommandPath = Join-Path $toolDirectory 'nine.cmd'
    $startMenuPath = Join-Path $env:APPDATA 'Microsoft\Windows\Start Menu\Programs\Nine.lnk'
    $desktopPath = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Nine.lnk'
    $pathAdded = (($env:Path -split ';') -contains $toolDirectory) -or
        (([Environment]::GetEnvironmentVariable('Path', 'User') -split ';') -contains $toolDirectory)
    $manifest = Join-Path $toolRoot ("install-" + (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ') + '.manifest')
    @(
        "ACTIVE_TOOLSET_VERSION=$(Get-ToolsetVersion (Join-Path $toolDirectory 'nine-tool.ps1'))"
        "VERSION=$version"
        "INSTALL_SUCCESS=true"
        "INSTALL_WARNINGS=0"
        "INSTALL_ERRORS=0"
        "DATA_DIRECTORY=$(Join-Path $env:APPDATA 'Nine')"
        "INSTALLED_ON=$((Get-Date).ToUniversalTime().ToString('o'))"
        "SETUP=$($setup.FullName)"
        "APPLICATION_PATH=$applicationPath"
        "INSTALL_LOCATION=$(if ($registration) { $registration.InstallLocation } else { '' })"
        "INSTALL_TYPE=NSIS"
        "INSTALL_SCOPE=$(if ($registration) { $registration.Scope } else { 'Unknown' })"
        "ARP_REGISTRY_PATH=$(if ($registration) { $registration.RegistryPath } else { '' })"
        "ARP_ENTRY=$(if ($registration) { 'present' } else { 'missing' })"
        "UNINSTALL_COMMAND=$(if ($registration) { $registration.UninstallCommand } else { '' })"
        "UTILITIES_DIR=$toolDirectory"
        "COMMAND_PATH=$toolDirectory"
        "START_MENU_ENTRY=$startMenuPath"
        "START_MENU_PRESENT=$(if (Test-Path -LiteralPath $startMenuPath) { 'present' } else { 'missing' })"
        "DESKTOP_ENTRY=$desktopPath"
        "DESKTOP_PRESENT=$(if (Test-Path -LiteralPath $desktopPath) { 'present' } else { 'missing' })"
        "UTILITY_DIAGNOSE_STARTUP=$(if (Test-Path (Join-Path $toolDirectory 'diagnose-startup.ps1')) { 'present' } else { 'missing' })"
        "UTILITY_INSTALL_DESKTOP=$(if (Test-Path (Join-Path $toolDirectory 'install-desktop-integration.ps1')) { 'present' } else { 'missing' })"
        "UTILITY_TOOL=$(if (Test-Path (Join-Path $toolDirectory 'nine-tool.ps1')) { 'present' } else { 'missing' })"
        "COMMAND_NINE=$(if (Test-Path $nineCommandPath) { 'present' } else { 'missing' })"
        "COMMAND_NINE_TOOL=$(if (Test-Path $toolCommandPath) { 'present' } else { 'missing' })"
        "PATH_ADDED_BY_NINE=$pathAdded"
    ) | Set-Content -LiteralPath $manifest -Encoding ascii

    Write-Host 'Windows toolset registration complete.'
    Write-Host "Utilities: $toolDirectory"
    Write-Host "Manifest: $manifest"
    Write-Host 'Refresh the terminal before using nine-tool or nine.'
} catch {
    Write-Host "Installation failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
