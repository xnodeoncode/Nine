<#
# NINE_TOOLSET_VERSION=1.3.0
.SYNOPSIS
    Diagnose Nine Windows startup performance and readiness.

.DESCRIPTION
    Starts a specified installed or portable Nine executable, captures startup
    timing, waits for the loopback backend and web UI, records database/system
    information, and stops only the process tree started by this diagnostic.

.EXAMPLE
    .\diagnose-startup.ps1

.EXAMPLE
    .\diagnose-startup.ps1 -Path C:\Downloads\Nine-1.3.0-x64-Portable.exe
#>
[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [string]$Path,
    [ValidateRange(5, 300)]
    [int]$TimeoutSeconds = 60
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Find-InstalledNine {
    $registryPaths = @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    $candidates = foreach ($registryPath in $registryPaths) {
        Get-ItemProperty -Path $registryPath -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -eq 'Nine' -and $_.InstallLocation }
    }

    foreach ($candidate in $candidates | Sort-Object DisplayVersion -Descending) {
        $executable = Get-ChildItem -LiteralPath $candidate.InstallLocation -File -Filter 'Nine.exe' -Recurse -ErrorAction SilentlyContinue |
            Select-Object -First 1
        if ($executable) {
            return $executable.FullName
        }
    }

    throw 'Nine was not found in the Windows installed-program registry. Pass -Path to a setup-installed or portable executable.'
}

function Get-DescendantProcesses {
    param([int]$ParentId)

    $children = Get-CimInstance Win32_Process -Filter "ParentProcessId=$ParentId" -ErrorAction SilentlyContinue
    foreach ($child in $children) {
        $child
        Get-DescendantProcesses -ParentId $child.ProcessId
    }
}

function Stop-StartedProcessTree {
    param([int]$RootProcessId)

    $descendants = @(Get-DescendantProcesses -ParentId $RootProcessId)
    foreach ($process in $descendants | Sort-Object ProcessId -Descending) {
        Stop-Process -Id $process.ProcessId -Force -ErrorAction SilentlyContinue
    }
    Stop-Process -Id $RootProcessId -Force -ErrorAction SilentlyContinue
}

function Get-StartedProcessIds {
    param([int]$RootProcessId)

    @($RootProcessId) + @(
        Get-DescendantProcesses -ParentId $RootProcessId |
            Select-Object -ExpandProperty ProcessId
    )
}

function Get-NineListeners {
    param([int]$RootProcessId)

    $processIds = @(Get-StartedProcessIds -RootProcessId $RootProcessId)
    Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue |
        Where-Object { $_.OwningProcess -in $processIds } |
        Sort-Object LocalPort, LocalAddress
}

function Wait-ForNine {
    param(
        [Parameter(Mandatory)][datetime]$StartedAt,
        [int]$RootProcessId,
        [int]$Seconds
    )

    $deadline = [datetime]::UtcNow.AddSeconds($Seconds)
    $webResult = $null
    while ([datetime]::UtcNow -lt $deadline) {
        $listeners = @(Get-NineListeners -RootProcessId $RootProcessId)
        foreach ($webPort in @($listeners.LocalPort | Select-Object -Unique)) {
            try {
                $webResult = Invoke-WebRequest -UseBasicParsing -Uri "http://127.0.0.1:$webPort/" -TimeoutSec 5
                if ($webResult.StatusCode -ge 200 -and $webResult.StatusCode -lt 500) {
                    return [pscustomobject]@{
                        Listeners = $listeners
                        WebPort = $webPort
                        StatusCode = $webResult.StatusCode
                        ReadyAt = [datetime]::UtcNow
                    }
                }
            } catch {
                # Backend may be listening before the first application response is ready.
            }
        }
        Start-Sleep -Milliseconds 500
    }
    throw "Nine did not become ready within $Seconds seconds."
}

$logDirectory = Join-Path $HOME 'Downloads/Nine/Logs'
New-Item -ItemType Directory -Force -Path $logDirectory | Out-Null
$timestamp = Get-Date -Format 'yyyyMMddTHHmmss'
$reportPath = Join-Path $logDirectory "nine-windows-diagnostic-$timestamp.log"
$standardOutputPath = Join-Path $logDirectory "nine-windows-startup-$timestamp.stdout.log"
$standardErrorPath = Join-Path $logDirectory "nine-windows-startup-$timestamp.stderr.log"

try {
    $executable = if ($Path) {
        (Resolve-Path -LiteralPath $Path).Path
    } else {
        Find-InstalledNine
    }
    if (-not (Test-Path -LiteralPath $executable -PathType Leaf)) {
        throw "Nine executable was not found: $executable"
    }

    $existing = @(Get-Process -Name 'Nine' -ErrorAction SilentlyContinue)
    if ($existing) {
        throw 'Nine is already running. Close it before diagnosing a new startup instance.'
    }

    $file = Get-Item -LiteralPath $executable
    $startedAt = [datetime]::UtcNow
    $process = Start-Process -FilePath $executable `
        -RedirectStandardOutput $standardOutputPath `
        -RedirectStandardError $standardErrorPath `
        -PassThru

    try {
        $ready = Wait-ForNine -StartedAt $startedAt -RootProcessId $process.Id -Seconds $TimeoutSeconds
        $startupSeconds = ($ready.ReadyAt - $startedAt).TotalSeconds

        $databaseFiles = @(
            Get-ChildItem -LiteralPath (Join-Path $env:APPDATA 'Nine') `
                -File -Filter 'app_v*.db' -ErrorAction SilentlyContinue
        )

        $report = @(
            'Nine Windows Startup Diagnostic'
            '================================'
            "Executable: $($file.FullName)"
            "Executable size: $([math]::Round($file.Length / 1MB, 2)) MB"
            "Started: $($startedAt.ToString('o'))"
            "Web ready: $($ready.ReadyAt.ToString('o'))"
            "Startup time: $([math]::Round($startupSeconds, 3)) seconds"
            "Web port: $($ready.WebPort)"
            "HTTP status: $($ready.StatusCode)"
            ''
            'Listeners:'
        )
        foreach ($listener in $ready.Listeners) {
            $report += "  $($listener.LocalAddress):$($listener.LocalPort) PID=$($listener.OwningProcess)"
        }
        $report += ''
        $report += 'Databases:'
        if ($databaseFiles) {
            foreach ($database in $databaseFiles) {
                $report += "  $($database.Name): $([math]::Round($database.Length / 1MB, 2)) MB ($($database.FullName))"
            }
        } else {
            $report += '  No database files found; first launch may take longer.'
        }
        $report += ''
        $report += "Operating system: $([Environment]::OSVersion.VersionString)"
        $report += "Architecture: $([Runtime.InteropServices.RuntimeInformation]::OSArchitecture)"
        $report += "Standard output: $standardOutputPath"
        $report += "Standard error: $standardErrorPath"
        $report += ''
        $report += 'Diagnostic completed successfully.'
        $report | Set-Content -LiteralPath $reportPath -Encoding utf8
        $report | Write-Host
    } finally {
        Stop-StartedProcessTree -RootProcessId $process.Id
        Start-Sleep -Milliseconds 500
    }

    Write-Host
    Write-Host "Diagnostic report: $reportPath"
} catch {
    Write-Host "Diagnostic failed: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Standard output: $standardOutputPath"
    Write-Host "Standard error: $standardErrorPath"
    Write-Host "Diagnostic report: $reportPath"
    exit 1
}
