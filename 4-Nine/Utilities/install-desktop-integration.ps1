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
    $manifest = Join-Path $toolRoot ("install-" + (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ') + '.manifest')
    @(
        "VERSION=$version"
        "SETUP=$($setup.FullName)"
        "UTILITIES=$toolDirectory"
        "DATA_DIRECTORY=$(Join-Path $env:APPDATA 'Nine')"
        "INSTALLED_ON=$((Get-Date).ToUniversalTime().ToString('o'))"
    ) | Set-Content -LiteralPath $manifest -Encoding ascii

    Write-Host 'Windows toolset registration complete.'
    Write-Host "Utilities: $toolDirectory"
    Write-Host "Manifest: $manifest"
    Write-Host 'Refresh the terminal before using nine-tool or nine.'
} catch {
    Write-Host "Installation failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
