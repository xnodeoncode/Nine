<#
.SYNOPSIS
    Build and stage Nine's Windows release binaries.

.DESCRIPTION
    Runs the Windows release pipeline from a clean development checkout, removes stale
    build and publish artifacts, performs the win-x64 restore/build/test/publish, and
    copies the setup and portable executables to the user's Downloads directory.

    The resulting files are ready to copy to the Linux release workspace and add with
    Tools/Packaging/package-release.sh --add-windows.

.PARAMETER SkipBuild
    Reuse existing Windows publish output instead of cleaning and rebuilding.
#>
[CmdletBinding()]
param(
    # A switch becomes $true when -SkipBuild is supplied and $false otherwise.
    [switch]$SkipBuild
)

# StrictMode catches common mistakes such as references to undefined variables.
Set-StrictMode -Version Latest

# Make non-terminating PowerShell errors stop the script and enter the catch block.
$ErrorActionPreference = 'Stop'

# Locate the repository from this script's own directory, not the caller's directory.
$toolRoot = Split-Path -Parent $PSCommandPath
$scriptRoot = (& git -C $toolRoot rev-parse --show-toplevel).Trim()
if (-not $scriptRoot) {
    throw "Could not determine the Nine repository root from $toolRoot"
}
Set-Location $scriptRoot

# These settings can be overridden by environment variables in a CI or local session.
$publishCleanRoot = if ($env:PUBLISH_CLEAN_ROOT) {
    $env:PUBLISH_CLEAN_ROOT
} else {
    Join-Path $HOME 'Downloads/Nine/Publish'
}
$publishRoot = if ($env:PUBLISH_ROOT) {
    $env:PUBLISH_ROOT
} else {
    Join-Path $publishCleanRoot 'Release\net11.0'
}
$downloadsRoot = if ($env:WINDOWS_DOWNLOAD_DIR) {
    $env:WINDOWS_DOWNLOAD_DIR
} else {
    Join-Path $HOME 'Downloads'
}
$logRoot = Join-Path $HOME 'Downloads/Nine/Logs'
$logTimestamp = (Get-Date).ToUniversalTime().ToString('yyyyMMddTHHmmssZ')
$logFile = Join-Path $logRoot "package-release-windows-$logTimestamp.log"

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
The executable or native command to run.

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
Guards against clearing an unsafe directory such as the home or drive root.

.PARAMETER Path
The directory that the clean operation proposes to remove.
#>
function Assert-SafePublishRoot {
    param([string]$Path)

    $resolved = [IO.Path]::GetFullPath($Path).TrimEnd('\', '/')
    $homePath = [IO.Path]::GetFullPath($HOME).TrimEnd('\', '/')
    $rootPath = [IO.Path]::GetPathRoot($resolved).TrimEnd('\', '/')
    if ([string]::IsNullOrWhiteSpace($resolved) -or
        $resolved -eq $homePath -or
        $resolved -eq $rootPath) {
        throw "Refusing to clear unsafe publish directory: $Path"
    }
}

<#
.SYNOPSIS
Reads the release version from the main .NET project file.

.DESCRIPTION
Casting the file contents to [xml] creates an XML object that can be queried
with SelectSingleNode. The returned version determines installer file names.
#>
function Get-ProjectVersion {
    $projectPath = Join-Path $scriptRoot '4-Nine/Nine.csproj'
    [xml]$project = Get-Content -LiteralPath $projectPath
    $version = $project.SelectSingleNode('/Project/PropertyGroup/Version')
    if ([string]::IsNullOrWhiteSpace($version)) {
        throw "Could not read Version from $projectPath"
    }
    return $version.InnerText
}

<#
.SYNOPSIS
Requires release packaging to run from a clean development checkout.

.DESCRIPTION
Packaging from a clean branch makes the generated binaries traceable to one
committed source state and prevents local edits from being included accidentally.
#>
function Assert-CleanDevelopment {
    $branch = (& git branch --show-current).Trim()
    if ($LASTEXITCODE -ne 0) {
        throw 'Unable to determine the current Git branch.'
    }
    if ($branch -ne 'development') {
        throw "Package Windows releases only from development. Current branch: $branch"
    }

    $status = & git status --porcelain
    if ($LASTEXITCODE -ne 0) {
        throw 'Unable to inspect the Git worktree.'
    }
    if ($status) {
        & git status --short
        throw 'The worktree is not clean. Commit or stash pending changes before packaging.'
    }
}

<#
.SYNOPSIS
Deletes stale publish, bin, and obj output before a fresh build.

.DESCRIPTION
The publish root is validated before deletion. Project outputs are also removed
so the build cannot reuse generated files from an earlier release attempt.
#>
function Clear-BuildArtifacts {
    Assert-SafePublishRoot $publishCleanRoot
    New-Item -ItemType Directory -Force -Path $publishCleanRoot | Out-Null
    Get-ChildItem -LiteralPath $publishCleanRoot -Force |
        Remove-Item -Recurse -Force
    Remove-Item -LiteralPath (Join-Path $scriptRoot '4-Nine\bin') -Recurse -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath (Join-Path $scriptRoot '4-Nine\obj') -Recurse -Force -ErrorAction SilentlyContinue
}

<#
.SYNOPSIS
Locates one generated Windows release executable under the publish root.

.PARAMETER FileName
The expected installer or portable executable name.
#>
function Find-ReleaseExecutable {
    param(
        [string]$FileName
    )

    $match = Get-ChildItem -LiteralPath $publishRoot -Recurse -File -Filter $FileName -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTimeUtc -Descending |
        Select-Object -First 1
    if (-not $match) {
        throw "Windows publish output was not found: $FileName under $publishRoot"
    }
    return $match.FullName
}

# The top-level workflow is wrapped so failures are reported and the transcript stops.
try {
    Write-Host 'Nine Windows Release Packager' -ForegroundColor Green
    Write-Host '========================================'
    $version = Get-ProjectVersion
    Write-Host "Version: $version"
    Write-Host "Publish root: $publishRoot"
    Write-Host "Destination: $downloadsRoot"
    Write-Host "Packaging log: $logFile"

    Write-Step 'Validate development branch and worktree'
    Assert-CleanDevelopment

    # Confirm that the required .NET command is available before changing outputs.
    if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
        throw 'dotnet is not installed.'
    }

    # A normal run rebuilds everything; -SkipBuild only stages existing output.
    if (-not $SkipBuild) {
        Write-Step 'Clear previous build and publish output'
        Clear-BuildArtifacts

        Write-Step 'dotnet clean'
        Invoke-Native dotnet @('clean', 'Nine.sln')

        Write-Step 'dotnet restore for win-x64'
        Invoke-Native dotnet @('restore', 'Nine.sln', '--runtime', 'win-x64')

        Write-Step 'dotnet build'
        Invoke-Native dotnet @('build', 'Nine.sln', '--no-restore', '--configuration', 'Release')

        Write-Step 'dotnet test'
        Invoke-Native dotnet @('test', 'Nine.sln', '--no-restore', '--configuration', 'Release')

        Write-Step 'Windows publish'

        # Publish from the application directory, then restore the repository location.
        Push-Location (Join-Path $scriptRoot '4-Nine')
        try {
            Invoke-Native dotnet @('publish', 'Nine.csproj', '/p:PublishProfile=win-x64', '--no-restore')
        } finally {
            Pop-Location
        }
    } else {
        Write-Host 'Skipping clean/build/test/publish; using existing output.' -ForegroundColor Yellow
    }

    Write-Step 'Stage Windows release binaries'
    $setupName = "Nine-$version-x64-Setup.exe"
    $portableName = "Nine-$version-x64-Portable.exe"
    $setupPath = Find-ReleaseExecutable $setupName
    $portablePath = Find-ReleaseExecutable $portableName

    # Copy the generated executables to the handoff location used by the Linux workflow.
    New-Item -ItemType Directory -Force -Path $downloadsRoot | Out-Null
    Copy-Item -LiteralPath $setupPath -Destination (Join-Path $downloadsRoot $setupName) -Force
    Copy-Item -LiteralPath $portablePath -Destination (Join-Path $downloadsRoot $portableName) -Force

    # Record each executable's SHA-256 digest so it can be verified after transfer.
    $handoffChecksum = Join-Path $downloadsRoot "Nine-$version-Windows-x64.CHECKSUMS.sha256"
    $setupHash = (Get-FileHash -LiteralPath (Join-Path $downloadsRoot $setupName) -Algorithm SHA256).Hash.ToLowerInvariant()
    $portableHash = (Get-FileHash -LiteralPath (Join-Path $downloadsRoot $portableName) -Algorithm SHA256).Hash.ToLowerInvariant()
    @(
        "$setupHash  $setupName"
        "$portableHash  $portableName"
    ) | Set-Content -LiteralPath $handoffChecksum -Encoding ascii

    Write-Host
    Write-Host 'Windows release binaries staged successfully.' -ForegroundColor Green
    Write-Host "Setup: $(Join-Path $downloadsRoot $setupName)"
    Write-Host "Portable: $(Join-Path $downloadsRoot $portableName)"
    Write-Host "Checksums: $handoffChecksum"
    Write-Host 'Copy the executables to the Linux ~/Downloads directory, then run:'
    Write-Host '  ./Tools/Packaging/package-release.sh --add-windows --skip-build'
} catch {
    # Report the failed stage and the original error, then return a failure exit code.
    Write-Host "FAILED: $currentStep" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host "Packaging log: $logFile" -ForegroundColor Red
    if ([Environment]::UserInteractive -and [Console]::IsInputRedirected -eq $false) {
        [void](Read-Host 'Press Enter to close the Windows release packager')
    }
    exit 1
} finally {
    # finally runs after both successful and failed attempts to close the transcript.
    Stop-Transcript | Out-Null
}
