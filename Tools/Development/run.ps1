<#
.SYNOPSIS
Executes the development (dotnet run) workflow for the project.

.DESCRIPTION
This script chains dotnet commands for development to clean, build, and test all libraries prior to running the project on Windows.

.PARAMETER SkipBuild
Specifies whether to skip the build step before running the project.
#>
[CmdletBinding()]
param(
    [switch]$SkipBuild,

    [ValidateSet('Debug', 'Release')]
    [string]$Configuration = 'Debug',

    [string]$SolutionPath = '.\Nine.sln',
    [string]$ProjectPath = '.\4-Nine\Nine.csproj',

    [switch]$Help
)

#Strict mode ensures that PowerShell stops on uninitialized variables and other common errors.
Set-StrictMode -Version Latest

#Stop immediately when a command throws an error instead of continuing.
$ErrorActionPreference = 'Stop'

<#
.SYNOPSIS
Prints the options accepted by the development run script.
#>
function Show-Help {
    @'
Usage:
  .\run.ps1 [options]

Options:
  -Help                           Show this help.
  -SkipBuild                      Reuse existing build output.
  -Configuration <Debug|Release>  Select the build configuration.

Examples:
  .\run.ps1 -SkipBuild
  .\run.ps1 -Configuration Debug
  .\run.ps1 -Help
'@
}

if ($Help) {
    Show-Help
    exit 0
}

# Determine the tool and repository root directories.
$toolRoot = Split-Path -Parent $PSCommandPath
$repositoryRoot = (& git -C $toolRoot rev-parse --show-toplevel).Trim()
if (-not $repositoryRoot) {
    throw "Could not determine the repository root from $toolRoot."
}
# Change the current location to the repository root.
Set-Location $repositoryRoot

# Resolve the full paths for the solution and project files.
$SolutionPath = (Resolve-Path -LiteralPath $SolutionPath).Path
$ProjectPath = (Resolve-Path -LiteralPath $ProjectPath).Path


# Determine the log directory and log file for this run.
$logRoot = Join-Path $HOME 'Downloads/Nine/Logs'
$logTimestamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
$logFile = Join-Path $logRoot "nine-run-windows-$logTimestamp.log"

# The catch block reports this value so the failing stage is easy to identify.
$currentStep = 'initialization'

# Start a transcript so the console output is also saved in a timestamped log.
New-Item -ItemType Directory -Force -Path $logRoot | Out-Null
Start-Transcript -Path $logFile -Append | Out-Null

<#
.SYNOPSIS
Records the current packaging stage and prints a timestamped heading.

.PARAMETER Name
The stage name shown in the console and retained for failure reporting.
#>
function Write-Step {
    param([string]$Name)
    $script:currentStep = $Name
    Write-Host
    Write-Host "===== $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')) | $Name ====="
}

<#
.SYNOPSIS
Runs a native program and converts its exit code into a PowerShell exception.

.DESCRIPTION
Native programs such as dotnet do not automatically throw when they fail, so this
function checks $LASTEXITCODE after every invocation.

.PARAMETER FilePath
The executable or native command to run. This should be the full path to the executable or a command available in the system PATH.

.PARAMETER ArgumentList
Each command-line argument to pass to the native program.
#>
function Invoke-Native {
    param(
        [string]$FilePath,
        [string[]]$ArgumentList
    )

    & $FilePath @ArgumentList
    if ($LASTEXITCODE -ne 0) {
        throw "$FilePath exited with code $LASTEXITCODE"
    }
}

<#
.SYNOPSIS
Stops the run workflow when a Nine instance is already using the Electron files.

.DESCRIPTION
Checks both the installed process name and Electron executables launched from this
repository's build output. Other Electron applications are intentionally ignored.
#>
function Assert-NineNotRunning {
    $installedProcesses = @(Get-Process -Name 'Nine' -ErrorAction SilentlyContinue)
    $developmentRoot = Join-Path $repositoryRoot '4-Nine\bin'
    $developmentProcesses = @(Get-Process -Name 'electron' -ErrorAction SilentlyContinue |
        Where-Object {
            $_.Path -and $_.Path.StartsWith(
                $developmentRoot,
                [StringComparison]::OrdinalIgnoreCase
            )
        })

    $runningProcesses = @($installedProcesses + $developmentProcesses)
    if ($runningProcesses.Count -eq 0) {
        return
    }

    $processList = ($runningProcesses |
        Select-Object -ExpandProperty Id |
        Sort-Object -Unique) -join ', '
    throw "Nine is already running (process ID(s): $processList). Close it before starting another instance."
}

# The top-level workflow is wrapped so failures are reported and the transcript stops.
try {
    Write-Host 'Nine Windows Run Script' -ForegroundColor Green
    Write-Host '========================================'
    Write-Host "Project path: $ProjectPath"
    Write-Host "Packaging log: $logFile"

    Write-Step 'Validate development dotnet environment'

    Assert-NineNotRunning

    # Confirm that the required .NET command is available before changing outputs.
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        Write-Host 'dotnet is not installed.' -ForegroundColor Red
        throw 'dotnet is not installed.'
    }

    # A normal run rebuilds everything; -SkipBuild only stages existing output.
    if (-not $SkipBuild) {

        Write-Step 'dotnet clean'
        Invoke-Native dotnet @('clean', $SolutionPath)

        Write-Step 'dotnet restore for win-x64'
        Invoke-Native dotnet @('restore', $SolutionPath, '--runtime', 'win-x64')

        Write-Step 'dotnet build'
        Invoke-Native dotnet @('build', $SolutionPath, '--no-restore', '--configuration', $Configuration)

        Write-Step 'dotnet test'
        Invoke-Native dotnet @('test', $SolutionPath, '--no-restore', '--no-build', '--configuration', $Configuration)

    } else {
        Write-Host 'Skipping clean/build/test; using existing output.' -ForegroundColor Yellow
    }

    Write-Step 'dotnet run'
        Invoke-Native dotnet @('run','--project', $ProjectPath, '--no-restore', '--no-build', '--configuration', $Configuration)

} catch {
    Write-Host "Error(s) occurred: $_" -ForegroundColor Red
    throw
} finally{
    Stop-Transcript | Out-Null
}