<#
.SYNOPSIS
    Set or update the version of Nine's Windows release binaries and artifacts.

.DESCRIPTION
    Updates the version information in each project file, electron builder configuration,
    and the appsettings.json files used by the Windows release.

.PARAMETER Set
    The version to set for Nine's Windows release binaries and artifacts.
    This should be a semantic version string, for example "1.2.3" or "v1.2.3".

.PARAMETER Bump
    The semantic-version component to increment. Valid values are "Major",
    "Minor", or "Patch".

.PARAMETER Sync
    Updates global.json to use the .NET SDK family required by the application's
    TargetFramework.

.PARAMETER IncludeDatabase
    Indicates that the database filename and schema version should also be updated.
#>
[CmdletBinding(DefaultParameterSetName = 'Set')]
param(
    [Parameter(
        ParameterSetName = 'Set',
        Mandatory,
        Position = 0
    )]
    [ValidateNotNullOrEmpty()]
    [string]$Set,

    [Parameter(
        ParameterSetName = 'Bump',
        Mandatory,
        Position = 0
    )]
    [ValidateSet('Major', 'Minor', 'Patch')]
    [string]$Bump,

    [Parameter(ParameterSetName = 'Sync', Mandatory)]
    [switch]$Sync,

    [Parameter(ParameterSetName = 'Sync')]
    [switch]$Latest,

    [Alias('IncludeDB')]
    [Parameter(ParameterSetName = 'Set')]
    [Parameter(ParameterSetName = 'Bump')]
    [switch]$IncludeDatabase,

    [Parameter(ParameterSetName = 'Help')]
    [switch]$Help
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

#region Help Text

$helpText = @"
Usage: set-version.ps1 [-Set <version>] [-Bump <Major|Minor|Patch>] [-Sync] [-Latest] [-IncludeDatabase] [-Help]

Parameters:
    -Set <version>           The version to set for Nine's Windows release binaries and artifacts.
    -Bump <Major|Minor|Patch> The semantic-version component to increment.
    -Sync                    Updates global.json to use the .NET SDK family required by the application's TargetFramework.
    -Latest                  When used with -Sync, updates to the latest compatible .NET SDK version.
    -IncludeDatabase         Indicates that the database filename and schema version should also be updated.
    -Help                    Displays this help text.
"@
if ($Help) {
    Write-Output $helpText
    exit 0
}
#endregion


$scriptRoot = Split-Path -Parent $PSCommandPath
$repositoryRoot = (& git -C $scriptRoot rev-parse --show-toplevel).Trim()
if (-not $repositoryRoot) {
    throw "Could not determine the Nine repository root from $scriptRoot"
}
Set-Location $repositoryRoot

$projectDirectory = Join-Path $repositoryRoot '4-Nine'
$projectPath = Join-Path $projectDirectory 'Nine.csproj'
$appSettingsPath = Join-Path $projectDirectory "appsettings.json"
$globalJsonPath = Join-Path $repositoryRoot 'global.json'
$electronBuilderConfigPath = Join-Path $projectDirectory "Properties\electron-builder.json"

#region Helper Functions

function Get-CurrentVersion {
    param()

    $currentVersion = (Get-Content -LiteralPath $appSettingsPath -Raw |
        ConvertFrom-Json).ApplicationSettings.Version
    return $currentVersion
}

function Get-NewVersion {
    param(
        [string]$Bump,
        [version]$currentVersion
    )

    $newVersion = [version]$currentVersion
    
    switch ($Bump) {
        'major' {
            $newVersion = [version]("$($newVersion.Major + 1).0.0")
        }
        'minor' {
            $newVersion = [version]("$($newVersion.Major).$($newVersion.Minor + 1).0")
        }
        'patch' {
            $newVersion = [version]("$($newVersion.Major).$($newVersion.Minor).$($newVersion.Build + 1)")
        }
        default {
            throw "Unknown version type '$Bump'. Use 'major', 'minor', or 'patch'."
        }
    }

    return $newVersion.ToString()
}

function Assert-ValidVersion {
    param(
        [string]$v
    )

    if (-not $v) {
        throw "The 'Set' parameter is required."
    }
    
    $v = $v.Trim()

    if($v.StartsWith('v')) {
        $v = $v.Substring(1)
    }

    if ($v -notmatch '^\d+\.\d+\.\d+$') {
        throw "The 'Set' parameter must be a valid version string (e.g., '1.2.3')."
    }

    return $v
}


#endregion

#region Version Functions
function Sync-TargetFramework {


    [xml]$project = Get-Content -LiteralPath $projectPath -Raw
    $targetFramework = $project.SelectSingleNode(
        '/Project/PropertyGroup/TargetFramework'
    )?.InnerText

    if (-not $targetFramework) {
        throw "Could not find TargetFramework in $projectPath"
    }

    if ($targetFramework -notmatch '^net(?<major>\d+)\.(?<minor>\d+)$') {
        throw "Unsupported TargetFramework '$targetFramework'. Expected a value such as net11.0."
    }

    $targetSdkMajor = [int]$Matches.major
    $globalJson = Get-Content -LiteralPath $globalJsonPath -Raw |
        ConvertFrom-Json

    if (-not $globalJson.sdk) {
        throw "Could not find the sdk section in $globalJsonPath"
    }

    $configuredSdkVersion = [version]$globalJson.sdk.version
    if ($configuredSdkVersion.Major -eq $targetSdkMajor -and -not $Latest) {
        Write-Host "global.json SDK $($globalJson.sdk.version) already targets the $targetFramework family."
        return
    }

    $installedSdkOutput = @(dotnet --list-sdks)
    $dotnetExitCode = $LASTEXITCODE

    if ($dotnetExitCode -ne 0) {
        throw "dotnet --list-sdks failed with exit code $dotnetExitCode."
    }

    $matchingSdks = @($installedSdkOutput | ForEach-Object {
                            # Parse successful output
                            if ($_ -match '^(?<version>\d+\.\d+\.\d+)\s') {
                                    [version]$Matches.version
                                }
                            } | Where-Object Major -eq $targetSdkMajor | Sort-Object -Descending)

    if ($matchingSdks.Count -eq 0) {
        throw "No installed .NET SDK matches $targetFramework. Install an SDK from the $targetSdkMajor.x family before syncing."
    }

    $targetSdkVersion = $matchingSdks[0].ToString()

    if ($configuredSdkVersion -ge [version]$targetSdkVersion) {
        Write-Host "global.json SDK $($globalJson.sdk.version) is already the latest installed $targetSdkMajor.x SDK."
        return
    }

    $previousSdkVersion = $globalJson.sdk.version
    $globalJson.sdk.version = $targetSdkVersion
    $globalJson |
        ConvertTo-Json -Depth 10 |
        Set-Content -LiteralPath $globalJsonPath

    Write-Host "Updated global.json SDK from $previousSdkVersion to $targetSdkVersion for $targetFramework."
    return
}

function Set-Version {
     param(
        [string]$Set,
        [switch]$IncludeDatabase
    )

    Write-Host "Validating input for setting version."
    $Set = (Assert-ValidVersion $Set -v $Set);

    [version]$version = $Set
    $schemaVersion = "$($version.Major).$($version.Minor).0"
    $databaseFileName = "app_v$schemaVersion.db"

    Write-Host "Setting version to '$Set'."

    # Implementation for setting the version goes here.
    if(Test-Path $appSettingsPath && Test-Path $electronBuilderConfigPath && Test-Path $projectPath) {
        # 1. Get all csproj files in the repository.
        $csprojFiles = Get-ChildItem -Path "$repositoryRoot" -Recurse -Filter *.csproj

        foreach ($file in $csprojFiles) {
            [xml]$csproj = Get-Content -LiteralPath $file.FullName
            $versionNode = $csproj.SelectSingleNode("/Project/PropertyGroup/Version")
            $assemblyVersionNode = $csproj.SelectSingleNode("/Project/PropertyGroup/AssemblyVersion")
            $fileVersionNode = $csproj.SelectSingleNode("/Project/PropertyGroup/FileVersion")
            $infoVersionNode = $csproj.SelectSingleNode("/Project/PropertyGroup/InformationalVersion")

            if ($versionNode) {
                $versionNode.InnerText = $Set
            } else {
                $propertyGroup = $csproj.SelectSingleNode("/Project/PropertyGroup")
                $versionElement = $csproj.CreateElement("Version")
                $versionElement.InnerText = $Set
                $propertyGroup.AppendChild($versionElement) | Out-Null
            }

            if ($assemblyVersionNode) {
                $assemblyVersionNode.InnerText = $Set + ".0"
            } else {
                $propertyGroup = $csproj.SelectSingleNode("/Project/PropertyGroup")
                $assemblyVersionElement = $csproj.CreateElement("AssemblyVersion")
                $assemblyVersionElement.InnerText = $Set + ".0"
                $propertyGroup.AppendChild($assemblyVersionElement) | Out-Null
            }

            if ($fileVersionNode) {
                $fileVersionNode.InnerText = $Set + ".0"
            } else {
                $propertyGroup = $csproj.SelectSingleNode("/Project/PropertyGroup")
                $fileVersionElement = $csproj.CreateElement("FileVersion")
                $fileVersionElement.InnerText = $Set + ".0"
                $propertyGroup.AppendChild($fileVersionElement) | Out-Null
            }

            if ($infoVersionNode) {
                $infoVersionNode.InnerText = $Set
            } else {
                $propertyGroup = $csproj.SelectSingleNode("/Project/PropertyGroup")
                $infoVersionElement = $csproj.CreateElement("InformationalVersion")
                $infoVersionElement.InnerText = $Set
                $propertyGroup.AppendChild($infoVersionElement) | Out-Null
            }

            $csproj.Save($file.FullName)
            Write-Host "Updated version in $($file.FullName)."
        }
    } else {
        Write-Host "One or more required paths do not exist. Skipping version update."
    }
    
    # 2. Update the appsettings.json with the new version.
    Write-Host "Updating appsettings.json with the new version."
    $appSettings = Get-Content -LiteralPath $appSettingsPath -Raw | ConvertFrom-Json
    $appSettings.ApplicationSettings.Version = $Set
    #$appSettings | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $appSettingsPath

    if ($IncludeDatabase) {
        Write-Host "Including database version update."
        # Implementation for updating the database version goes here.
        $appSettings.ApplicationSettings.PreviousDatabaseFileName = $appSettings.ApplicationSettings.DatabaseFileName
        $appSettings.ApplicationSettings.SchemaVersion = $schemaVersion
        $appSettings.ApplicationSettings.DatabaseFileName = $databaseFileName
        $appSettings.ConnectionStrings.DefaultConnection = "DataSource=app_v$Set.db;Cache=Shared"
    }
    $appSettings | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $appSettingsPath
    Write-Host "Updated appsettings.json with the new version."

    # 3. Update the electron-builder.json with the new version.
    if (Test-Path $electronBuilderConfigPath) {
        Write-Host "Updating electron-builder.json with the new version."
        $electronBuilderConfig = Get-Content -LiteralPath $electronBuilderConfigPath -Raw | ConvertFrom-Json
        $electronBuilderConfig.buildVersion = $Set
        $electronBuilderConfig | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath $electronBuilderConfigPath
        Write-Host "Updated electron-builder.json with the new version."
    }
}

function Step-Version {

    param(
        [string]$Bump,
        [switch]$IncludeDatabase
    )

    Write-Host "Bumping version with type '$Bump'."
    #1. Get the current version from the project and appsettings.json.
    $currentVersion = [version](Get-CurrentVersion)
    Write-Host "Current version is '$currentVersion'."

    # 1. Determine the new version based on the bump type.
    $newVersion = [version](Get-NewVersion $Bump $currentVersion)
    Write-Host "Determined new version as '$newVersion'."

    # 3. Call Set-Version to apply the new version.
    if ($Bump -eq 'Patch' -and $IncludeDatabase) {
        throw 'Database updates are not allowed for patch bumps.'
    }
    elseif ($Bump -eq 'Patch') {
        Set-Version -Set $newVersion.ToString()
    } else {
        Set-Version -Set $newVersion.ToString() -IncludeDatabase:$IncludeDatabase
    }
}

#endregion


if ($PSCmdlet.ParameterSetName -eq 'Sync') {
    Sync-TargetFramework
} elseif ($PSCmdlet.ParameterSetName -eq 'Bump') {
    Step-Version -Bump $Bump -IncludeDatabase:$IncludeDatabase
} elseif ($PSCmdlet.ParameterSetName -eq 'Set') {
    Set-Version -Set $Set -IncludeDatabase:$IncludeDatabase
}