<#
.SYNOPSIS
    Dispatches Nine repository-maintenance tools.

.DESCRIPTION
    Placeholder Windows wrapper for the Nine Tools directory. The command
    contract mirrors nt.sh; individual Windows implementations will be added
    as their corresponding packaging and utility scripts become available.
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Command = 'help',

    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Arguments,

    [Alias('h')]
    [switch]$Help
)

$ErrorActionPreference = 'Stop'

$repositoryRoot = (& git -C $PSScriptRoot rev-parse --show-toplevel).Trim()
if (-not $repositoryRoot) {
    throw "Could not determine the Nine repository root from $PSScriptRoot"
}
Set-Location $repositoryRoot

function Show-Help {
    @'
Usage:
  .\nt.ps1 <command> [options]

Commands:
  package-windows [options]  Run the Windows release packaging workflow.
  package [options]          Placeholder for the Linux packaging workflow.
  version <operation>        Placeholder for version bump/set/sync.
  bump [options]             Compatibility alias for version bump.
  set <version> [options]    Compatibility alias for version set.
  licenses [options]         Placeholder for dependency/license inventory.
  validate [options]         Placeholder for clean/restore/build/test validation.
  run [options]              Placeholder for logged development run.
  run --clean [options]       Placeholder for validate-then-run.
  watch [options]            Placeholder for dotnet watch.
  appimage [options]         Placeholder for AppImage submission tooling.
  copilot-pr <PR_NUMBER>     Placeholder for Copilot PR backlog export.
  help                       Show this help.

Examples:
  .\nt.ps1 package-windows -SkipBuild
  .\nt.ps1 -Command help
'@
}

if ($Help) {
    Show-Help
    exit 0
}

switch ($Command.ToLowerInvariant()) {
    'package-windows' {
        # Array splatting binds positionally, so switches must be forwarded by name.
        $packageOptions = @{}
        foreach ($argument in $Arguments) {
            if ($argument -ne '-SkipBuild') {
                throw "Unknown package-windows option '$argument'."
            }
            $packageOptions.SkipBuild = $true
        }
        & (Join-Path $repositoryRoot 'Tools/Packaging/package-release.ps1') @packageOptions
        exit $LASTEXITCODE
    }
    'help' {
        Show-Help
    }
    '-h' {
        Show-Help
    }
    '--help' {
        Show-Help
    }
    'package' {
        throw 'The package command is implemented by nt.sh on Linux. Use package-windows on Windows.'
    }
    'version' {
        throw 'The PowerShell version command is not implemented yet. Run Tools/Packaging/set-version.sh from a Bash-compatible environment.'
    }
    'bump' {
        throw 'The PowerShell bump command is not implemented yet. Run Tools/Packaging/set-version.sh bump from a Bash-compatible environment.'
    }
    'set' {
        throw 'The PowerShell set command is not implemented yet. Run Tools/Packaging/set-version.sh from a Bash-compatible environment.'
    }
    'licenses' {
        throw 'The PowerShell licenses command is not implemented yet. Invoke Tools/Licensing/generate-license-inventory.py with Python.'
    }
    'validate' {
        throw 'The PowerShell validate command is not implemented yet. Add Tools/Validation/validate-build.ps1 before using it on native Windows.'
    }
    'run' {
        throw 'The PowerShell run command is not implemented yet. Add Tools/Development/run.ps1 before using it on native Windows.'
    }
    'watch' {
        throw 'The PowerShell watch command is not implemented yet. Add Tools/Development/watch.ps1 before using it on native Windows.'
    }
    'appimage' {
        throw 'The AppImage helper requires the Linux/Bash workflow.'
    }
    'copilot-pr' {
        throw 'The PowerShell copilot-pr command is not implemented yet.'
    }
    default {
        Write-Error "Unknown nt command '$Command'."
        Show-Help
        exit 1
    }
}
