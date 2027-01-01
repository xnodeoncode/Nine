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
    # The first positional value selects the command, for example "package-windows".
    [Parameter(Position = 0)]
    [string]$Command = 'help',

    # Any remaining values are collected for forwarding to the selected script.
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Arguments,

    # This switch makes -h an alias for -Help.
    [Alias('h')]
    [switch]$Help
)

# Stop immediately when a command throws an error instead of continuing.
$ErrorActionPreference = 'Stop'

# Find the repository that contains this script, even when it is launched elsewhere.
$repositoryRoot = (& git -C $PSScriptRoot rev-parse --show-toplevel).Trim()
if (-not $repositoryRoot) {
    throw "Could not determine the Nine repository root from $PSScriptRoot"
}
Set-Location $repositoryRoot

<#
.SYNOPSIS
Prints the commands supported by this dispatcher.

.DESCRIPTION
The text is a here-string: PowerShell returns it exactly as written between @' and '@.
#>
function Show-Help {
    @'
Usage:
  .\nt.ps1 <command> [options]

Commands:
  package-windows [options]  Run the Windows release packaging workflow.
  package [options]          Placeholder for the Linux packaging workflow.
  version <version>          Set the application version explicitly.
  version set <version>      Explicit alias for setting the application version.
  version bump <type>        Bump the major, minor, or patch version.
  version sync [-Latest]     Sync global.json with the project's target framework.
  bump <type>                Short alias for version bump.
  set <version>              Short alias for version set.
  licenses [options]         Placeholder for dependency/license inventory.
  validate [options]         Placeholder for clean/restore/build/test validation.
  run [options]              Invokes a logged development run.
    -Help                           Show command specific help.
    -SkipBuild                      Reuse existing build output.
    -Configuration <Debug|Release>  Select the build configuration.
  watch [options]            Placeholder for dotnet watch.
  appimage [options]         Placeholder for AppImage submission tooling.
  copilot-pr <PR_NUMBER>     Placeholder for Copilot PR backlog export.
  help                       Show this help.

Examples:
  .\nt.ps1 package-windows -SkipBuild
  .\nt.ps1 version 1.4.0
  .\nt.ps1 bump patch
  .\nt.ps1 version bump minor -IncludeDatabase
  .\nt.ps1 version sync
  .\nt.ps1 -Command help
'@
}

if ($Help) {
    if ($Command -eq 'help') {
        Show-Help
    } else {
        $Arguments += '-Help'
    }
}

# Select the implementation for the command supplied on the command line.
switch ($Command.ToLowerInvariant()) {
    'package' {
        # Build a hashtable of named parameters. Hashtables are splatted with @.
        $packageOptions = @{}
        foreach ($argument in $Arguments) {
            if ($argument -ne '-SkipBuild') {
                throw "Unknown package option '$argument'."
            }
            $packageOptions.SkipBuild = $true
        }
        # & invokes the script; @packageOptions forwards its values as named parameters.
        & (Join-Path $repositoryRoot 'Tools/Packaging/package-release.ps1') @packageOptions

        # Return the child process's status so callers can detect packaging failure.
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
    { $_ -in @('version', 'bump', 'set') } {
        $versionOptions = @{}
        $operation = $Command.ToLowerInvariant()
        $optionStart = 0

        if ($Arguments -contains 'Help' -or
            $Arguments -contains '-Help' -or
            $Arguments -contains '--help') {
            $versionOptions.Help = $true
        } else {
            if ($operation -eq 'bump') {
                if ($Arguments.Count -lt 1) {
                    throw 'Usage: nt bump <major|minor|patch> [-IncludeDatabase]'
                }

                $versionOptions.Bump = $Arguments[0]
                $optionStart = 1
            } elseif ($operation -eq 'set') {
                if ($Arguments.Count -lt 1) {
                    throw 'Usage: nt set <version> [-IncludeDatabase]'
                }

                $versionOptions.Set = $Arguments[0]
                $optionStart = 1
            } elseif ($Arguments.Count -gt 0 -and $Arguments[0] -eq 'bump') {
                if ($Arguments.Count -lt 2) {
                    throw 'Usage: nt version bump <major|minor|patch> [-IncludeDatabase]'
                }

                $versionOptions.Bump = $Arguments[1]
                $optionStart = 2
            } elseif ($Arguments.Count -gt 0 -and $Arguments[0] -eq 'set') {
                if ($Arguments.Count -lt 2) {
                    throw 'Usage: nt version set <version> [-IncludeDatabase]'
                }

                $versionOptions.Set = $Arguments[1]
                $optionStart = 2
            } elseif ($Arguments.Count -gt 0 -and $Arguments[0] -eq 'sync') {
                if ($Arguments.Count -gt 2) {
                    throw 'Usage: nt version sync [-Latest]'
                }

                $versionOptions.Sync = $true
                $optionStart = 1

                if ($Arguments.Count -eq 2) {
                    if ($Arguments[1] -ne '-Latest') {
                        throw "Unknown version sync option '$($Arguments[1])'."
                    }

                    $versionOptions.Latest = $true
                    $optionStart = 2
                }
            } elseif ($Arguments.Count -gt 0) {
                $versionOptions.Set = $Arguments[0]
                $optionStart = 1
            } else {
                throw 'Usage: nt version <version> or nt version bump <major|minor|patch>'
            }

            for ($index = $optionStart; $index -lt $Arguments.Count; $index++) {
                switch ($Arguments[$index]) {
                    { $_ -in @('-IncludeDatabase', '-IncludeDB', '--include-db') } {
                        $versionOptions.IncludeDatabase = $true
                    }

                    default {
                        throw "Unknown version option '$($Arguments[$index])'."
                    }
                }
            }
        }
        & (Join-Path $repositoryRoot 'Tools/Packaging/set-version.ps1') @versionOptions
        exit $LASTEXITCODE
    }
    'licenses' {
        throw 'The PowerShell licenses command is not implemented yet. Invoke Tools/Licensing/generate-license-inventory.py with Python.'
    }
    'validate' {
        throw 'The PowerShell validate command is not implemented yet. Add Tools/Validation/validate-build.ps1 before using it on native Windows.'
    }
    'run' {
         # Build a hashtable of named parameters. Hashtables are splatted with @.
        $runOptions = @{}

        # Parse the command-line arguments for the run command.
        for ($index = 0; $index -lt $Arguments.Count; $index++) {
            switch -Regex ($Arguments[$index]) {
                '^-SkipBuild$' {
                    $runOptions.SkipBuild = $true
                }

                '^-Configuration$' {
                    $index++

                    if ($index -ge $Arguments.Count) {
                        throw '-Configuration requires Debug or Release.'
                    }

                    $runOptions.Configuration = $Arguments[$index]
                }
                '^-Help$' {
                    $runOptions.Help = $true
                }

                default {
                    throw "Unknown run option '$($Arguments[$index])'."
                }
            }
        }

        # Invoke the run script with the parsed options.
        & (Join-Path $repositoryRoot 'Tools/Development/run.ps1') @runOptions
        exit $LASTEXITCODE
    }
    'watch' {
        throw 'The PowerShell watch command is not implemented yet. Add Tools/Development/watch.ps1 before using it on native Windows.'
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
