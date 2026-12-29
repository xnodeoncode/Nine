<#
# NINE_TOOLSET_VERSION=1.3.0
.SYNOPSIS
    Safely remove Nine Windows application leftovers, data, and the encryption key.

.DESCRIPTION
    Removes known portable executables and Nine-owned utility integration while
    preserving user data unless -RemoveData is explicitly selected. NSIS installs
    should normally be removed through Add or Remove Programs.

.PARAMETER All
    Remove portable executables, toolset commands, data, the encryption key, and
    exact verified Nine registry entries.

.PARAMETER RemoveData
    Delete %APPDATA%\Nine, including databases, backups, settings, and ASP.NET
    Data Protection keys.

.PARAMETER RemoveKeychain
    Delete the DPAPI-protected encryption key.

.PARAMETER RemoveKeychainOnly
    Delete only the encryption key and make no other changes.

.PARAMETER RemoveRegistry
    Remove the verified per-user Nine uninstall registry entry.

.PARAMETER KeepExecutables
    Keep portable executables.

.PARAMETER Only
    Remove one known portable executable by file name or full path.

.PARAMETER Force
    Skip confirmation prompts.
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [switch]$All,
    [switch]$RemoveData,
    [switch]$RemoveKeychain,
    [switch]$RemoveKeychainOnly,
    [switch]$RemoveRegistry,
    [switch]$KeepExecutables,
    [string]$Only,
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$DataDirectory = if ($env:APPDATA) { Join-Path $env:APPDATA 'Nine' } else { $null }
$KeyPath = if ($DataDirectory) { Join-Path $DataDirectory 'aquiis_Nine-Electron.key' } else { $null }
$ToolDirectory = Join-Path $env:LOCALAPPDATA 'Nine\Utilities'
$SearchRoots = @(
    $HOME,
    (Join-Path $HOME 'Downloads'),
    (Join-Path $HOME 'Desktop')
) | Where-Object { $_ -and (Test-Path -LiteralPath $_ -PathType Container) } |
    Select-Object -Unique

function Confirm-Yes {
    param([string]$Message)
    if ($Force -or $WhatIfPreference) {
        return $true
    }
    return (Read-Host "$Message [y/N]") -match '^[Yy]$'
}

function Confirm-Delete {
    param([string]$Message)
    if ($Force -or $WhatIfPreference) {
        return $true
    }
    return (Read-Host "$Message Type DELETE to continue") -ceq 'DELETE'
}

function Assert-SafeNineDirectory {
    param([string]$Path)
    if ([string]::IsNullOrWhiteSpace($Path) -or
        [IO.Path]::GetFileName($Path.TrimEnd('\')) -ne 'Nine' -or
        $Path.TrimEnd('\') -eq $HOME.TrimEnd('\') -or
        $Path.TrimEnd('\').Length -le 3) {
        throw "Refusing to remove unexpected path: $Path"
    }
}

function Get-NineRegistryEntries {
    Get-ItemProperty `
        -Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' `
        -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -eq 'Nine' } |
        ForEach-Object {
            [pscustomobject]@{
                RegistryPath = $_.PSPath
                InstallLocation = $_.InstallLocation
                UninstallCommand = $_.UninstallString
            }
        }
}

function Remove-ItemSafely {
    param(
        [Parameter(Mandatory)][string]$Path,
        [switch]$Recurse
    )
    if ($PSCmdlet.ShouldProcess($Path, 'Remove')) {
        Remove-Item -LiteralPath $Path -Recurse:$Recurse -Force -ErrorAction Stop
    }
}

function Get-PortableExecutables {
    foreach ($root in $SearchRoots) {
        Get-ChildItem -LiteralPath $root -File -Filter 'Nine-*-x64-Portable.exe' `
            -ErrorAction SilentlyContinue
    }
}

try {
    if (Get-Process -Name 'Nine' -ErrorAction SilentlyContinue) {
        throw 'Nine is currently running. Close all Nine windows and run this command again.'
    }

    if ($RemoveKeychainOnly -and (
        $All -or $RemoveData -or $RemoveKeychain -or $RemoveRegistry -or
        $KeepExecutables -or $Only
    )) {
        throw '-RemoveKeychainOnly cannot be combined with another removal option.'
    }
    if ($Only -and ($All -or $RemoveData -or $RemoveKeychain -or $RemoveRegistry -or $KeepExecutables)) {
        throw '-Only cannot be combined with another removal option.'
    }
    if ($All -and $KeepExecutables) {
        throw '-All cannot be combined with -KeepExecutables.'
    }

    if ($All) {
        $RemoveData = $true
        $RemoveKeychain = $true
        $RemoveRegistry = $true
    }

    if ($RemoveKeychainOnly) {
        if (-not $KeyPath -or -not (Test-Path -LiteralPath $KeyPath -PathType Leaf)) {
            Write-Host 'No Nine database encryption key was found. Nothing to do.'
            exit 0
        }
        Write-Host 'This removes the key shared by every Nine version on this Windows account.' -ForegroundColor Red
        Write-Host 'Encrypted databases and backups cannot be opened without it.' -ForegroundColor Yellow
        if (-not (Confirm-Delete -Message 'Remove the encryption key?')) {
            Write-Host 'Cancelled.'
            exit 0
        }
        Remove-ItemSafely -Path $KeyPath
        Write-Host 'Removed the Nine database encryption key.'
        exit 0
    }

    if ($Only) {
        $portableMatches = @(Get-PortableExecutables | Where-Object {
            [string]::Equals($_.Name, $Only, [StringComparison]::OrdinalIgnoreCase) -or
            [string]::Equals($_.FullName, $Only, [StringComparison]::OrdinalIgnoreCase)
        })
        if ($portableMatches.Count -eq 0) {
            throw "Portable executable was not found: $Only"
        }
        if ($portableMatches.Count -gt 1) {
            throw "Portable executable name is ambiguous: $Only. Pass the full path."
        }
        $portable = $portableMatches[0]
        Write-Host "Will remove: $($portable.FullName)"
        Write-Host 'Your data and encryption key will not be changed.'
        if (-not (Confirm-Yes -Message 'Remove this portable executable?')) {
            Write-Host 'Cancelled.'
            exit 0
        }
        Remove-ItemSafely -Path $portable.FullName
        Write-Host 'Done.'
        exit 0
    }

    $portableExecutables = @(Get-PortableExecutables)
    $registryEntries = @(Get-NineRegistryEntries)
    $utilityFiles = @(
        if (Test-Path -LiteralPath $ToolDirectory -PathType Container) {
            Get-ChildItem -LiteralPath $ToolDirectory -File -Filter '*.ps1' -ErrorAction SilentlyContinue
            Get-ChildItem -LiteralPath $ToolDirectory -File -Filter '*.cmd' -ErrorAction SilentlyContinue
        }
    )

    Write-Host 'Nine Windows Removal'
    Write-Host '===================='
    if ($WhatIfPreference) {
        Write-Host 'Preview mode: no changes will be made.' -ForegroundColor Yellow
    }
    Write-Host 'Planned changes:'
    if (-not $KeepExecutables) {
        foreach ($portable in $portableExecutables) {
            Write-Host "  - portable executable: $($portable.FullName)"
        }
    }
    foreach ($utility in $utilityFiles) {
        Write-Host "  - toolset file: $($utility.FullName)"
    }
    if ($RemoveData -and $DataDirectory) {
        Write-Host "  - DATA FOLDER (all versions): $DataDirectory"
    }
    if ($RemoveKeychain -and $KeyPath -and (Test-Path -LiteralPath $KeyPath -PathType Leaf)) {
        Write-Host "  - encryption key: $KeyPath"
    }
    if ($RemoveRegistry) {
        foreach ($entry in $registryEntries) {
            Write-Host "  - registry entry: $($entry.RegistryPath)"
        }
    }
    if (-not $RemoveData) {
        Write-Host "  - KEEP data folder: $DataDirectory"
    }
    if (-not $RemoveKeychain) {
        Write-Host "  - KEEP encryption key: $KeyPath"
    }
    if (-not (Confirm-Yes -Message 'Continue with these changes?')) {
        Write-Host 'Cancelled.'
        exit 0
    }

    if ($RemoveData -and $DataDirectory) {
        Write-Host "This permanently deletes every Nine database, backup, and ASP.NET Data Protection key in $DataDirectory." -ForegroundColor Red
        if (-not (Confirm-Delete -Message 'Delete all Nine data?')) {
            throw 'Cancelled before any files were changed.'
        }
    }
    if ($RemoveKeychain -and $KeyPath -and (Test-Path -LiteralPath $KeyPath -PathType Leaf)) {
        Write-Host 'Removing the key can make retained encrypted databases permanently unreadable.' -ForegroundColor Red
        if (-not (Confirm-Delete -Message 'Delete the encryption key?')) {
            throw 'Cancelled before any files were changed.'
        }
    }
    if ($RemoveRegistry -and $registryEntries.Count -gt 0) {
        Write-Host 'Only the exact Nine uninstall entries discovered above will be removed.' -ForegroundColor Yellow
        if (-not (Confirm-Delete -Message 'Remove the listed registry entries?')) {
            throw 'Cancelled before any files were changed.'
        }
    }

    if (-not $KeepExecutables) {
        foreach ($portable in $portableExecutables) {
            Remove-ItemSafely -Path $portable.FullName
        }
    }
    foreach ($utility in $utilityFiles) {
        if ($utility.FullName -eq $PSCommandPath) {
            continue
        }
        Remove-ItemSafely -Path $utility.FullName
    }
    if ($RemoveKeychain -and $KeyPath -and (Test-Path -LiteralPath $KeyPath -PathType Leaf)) {
        Remove-ItemSafely -Path $KeyPath
    }
    if ($RemoveData -and $DataDirectory -and (Test-Path -LiteralPath $DataDirectory -PathType Container)) {
        Assert-SafeNineDirectory -Path $DataDirectory
        Remove-ItemSafely -Path $DataDirectory -Recurse
    }
    if ($RemoveRegistry) {
        foreach ($entry in $registryEntries) {
            if ($PSCmdlet.ShouldProcess($entry.RegistryPath, 'Remove registry entry')) {
                Remove-Item -LiteralPath $entry.RegistryPath -Recurse -Force
            }
        }
    }

    if (Test-Path -LiteralPath $ToolDirectory -PathType Container) {
        $remaining = @(Get-ChildItem -LiteralPath $ToolDirectory -Force -ErrorAction SilentlyContinue)
        if ($remaining.Count -eq 1 -and $remaining[0].FullName -eq $PSCommandPath) {
            Write-Host "The running script remains at $PSCommandPath and can be deleted after this window closes." -ForegroundColor Yellow
        }
    }
    Write-Host 'Done.'
} catch {
    Write-Host "Removal failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
