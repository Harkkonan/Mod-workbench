param(
    [int]$DurationSeconds = 300,
    [int]$IntervalSeconds = 1,
    [string]$Label = "ptd",
    [string]$OutputDirectory = "scratch\ptd-perf",
    [string[]]$ProcessName = @(
        "R5-Win64-Shipping",
        "Windrose-Win64-Shipping",
        "Windrose",
        "R5"
    )
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if ($DurationSeconds -lt 1) {
    throw "DurationSeconds must be at least 1."
}

if ($IntervalSeconds -lt 1) {
    throw "IntervalSeconds must be at least 1."
}

$repoRoot = Split-Path -Parent $PSScriptRoot

if (-not [System.IO.Path]::IsPathRooted($OutputDirectory)) {
    $OutputDirectory = Join-Path $repoRoot $OutputDirectory
}

$safeLabel = ($Label -replace "[^A-Za-z0-9_.-]", "_").Trim("_")
if ([string]::IsNullOrWhiteSpace($safeLabel)) {
    $safeLabel = "ptd"
}

New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null

$startedLocal = Get-Date
$stamp = $startedLocal.ToString("yyyyMMdd_HHmmss")
$csvPath = Join-Path $OutputDirectory "$($stamp)_$($safeLabel)_process-samples.csv"
$notesPath = Join-Path $OutputDirectory "$($stamp)_$($safeLabel)_feel-notes.txt"
$logicalProcessors = [Environment]::ProcessorCount

@(
    "PTD performance capture started: $($startedLocal.ToString("yyyy-MM-dd HH:mm:ss"))"
    "CSV: $csvPath"
    "Process names: $($ProcessName -join ", ")"
    "Sample interval: $IntervalSeconds second(s)"
    ""
    "During the test, tell Codex the approximate clock time when the game feels worse."
    "Codex can compare that time to this CSV and the PTD/UE4SS log markers."
) | Set-Content -Path $notesPath -Encoding UTF8

function Get-TargetProcess {
    $matches = foreach ($name in $ProcessName) {
        Get-Process -Name $name -ErrorAction SilentlyContinue
    }

    $matches |
        Sort-Object -Property WorkingSet64 -Descending |
        Select-Object -First 1
}

function Get-SystemSample {
    $systemCpuPercent = ""
    $availableMemoryMb = ""
    $totalMemoryMb = ""

    try {
        $processor = Get-CimInstance -ClassName Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'"
        $systemCpuPercent = "{0:N2}" -f ([double]$processor.PercentProcessorTime)
    } catch {
        $systemCpuPercent = "unavailable"
    }

    try {
        $os = Get-CimInstance -ClassName Win32_OperatingSystem
        $availableMemoryMb = "{0:N2}" -f ([double]$os.FreePhysicalMemory / 1024)
        $totalMemoryMb = "{0:N2}" -f ([double]$os.TotalVisibleMemorySize / 1024)
    } catch {
        $availableMemoryMb = "unavailable"
        $totalMemoryMb = "unavailable"
    }

    @{
        system_cpu_percent = $systemCpuPercent
        available_memory_mb = $availableMemoryMb
        total_memory_mb = $totalMemoryMb
    }
}

function New-MissingRow {
    param(
        [datetime]$Now,
        [hashtable]$SystemSample
    )

    [pscustomobject]@{
        timestamp_local = $Now.ToString("yyyy-MM-dd HH:mm:ss.fff")
        timestamp_utc = $Now.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ss.fffZ")
        label = $safeLabel
        state = "process-missing"
        process_name = ""
        pid = ""
        cpu_percent = ""
        cpu_seconds = ""
        working_set_mb = ""
        private_memory_mb = ""
        virtual_memory_mb = ""
        thread_count = ""
        handle_count = ""
        responding = ""
        logical_processors = $logicalProcessors
        system_cpu_percent = $SystemSample.system_cpu_percent
        available_memory_mb = $SystemSample.available_memory_mb
        total_memory_mb = $SystemSample.total_memory_mb
    }
}

function New-ProcessRow {
    param(
        [datetime]$Now,
        [System.Diagnostics.Process]$Process,
        [nullable[double]]$CpuPercent,
        [hashtable]$SystemSample
    )

    $responding = ""
    try {
        $responding = [string]$Process.Responding
    } catch {
        $responding = "unknown"
    }

    [pscustomobject]@{
        timestamp_local = $Now.ToString("yyyy-MM-dd HH:mm:ss.fff")
        timestamp_utc = $Now.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ss.fffZ")
        label = $safeLabel
        state = "ok"
        process_name = $Process.ProcessName
        pid = $Process.Id
        cpu_percent = if ($null -eq $CpuPercent) { "" } else { "{0:N2}" -f $CpuPercent }
        cpu_seconds = "{0:N3}" -f ([double]($Process.CPU))
        working_set_mb = "{0:N2}" -f ($Process.WorkingSet64 / 1MB)
        private_memory_mb = "{0:N2}" -f ($Process.PrivateMemorySize64 / 1MB)
        virtual_memory_mb = "{0:N2}" -f ($Process.VirtualMemorySize64 / 1MB)
        thread_count = $Process.Threads.Count
        handle_count = $Process.HandleCount
        responding = $responding
        logical_processors = $logicalProcessors
        system_cpu_percent = $SystemSample.system_cpu_percent
        available_memory_mb = $SystemSample.available_memory_mb
        total_memory_mb = $SystemSample.total_memory_mb
    }
}

Write-Host "Writing PTD performance samples to:"
Write-Host "  $csvPath"
Write-Host "Notes helper:"
Write-Host "  $notesPath"
Write-Host "Press Ctrl+C to stop early."

$previousPid = $null
$previousCpuSeconds = $null
$previousAt = $null
$deadline = $startedLocal.AddSeconds($DurationSeconds)

while ((Get-Date) -lt $deadline) {
    $now = Get-Date
    $systemSample = Get-SystemSample
    $target = Get-TargetProcess

    if ($null -eq $target) {
        New-MissingRow -Now $now -SystemSample $systemSample |
            Export-Csv -Path $csvPath -NoTypeInformation -Append
        $previousPid = $null
        $previousCpuSeconds = $null
        $previousAt = $null
    } else {
        $cpuPercent = $null
        $cpuSeconds = [double]$target.CPU

        if (($previousPid -eq $target.Id) -and ($null -ne $previousCpuSeconds) -and ($null -ne $previousAt)) {
            $elapsedSeconds = ($now - $previousAt).TotalSeconds
            if ($elapsedSeconds -gt 0) {
                $cpuPercent = (($cpuSeconds - $previousCpuSeconds) / $elapsedSeconds / $logicalProcessors) * 100
                if ($cpuPercent -lt 0) {
                    $cpuPercent = 0
                }
            }
        }

        New-ProcessRow -Now $now -Process $target -CpuPercent $cpuPercent -SystemSample $systemSample |
            Export-Csv -Path $csvPath -NoTypeInformation -Append

        $previousPid = $target.Id
        $previousCpuSeconds = $cpuSeconds
        $previousAt = $now
    }

    Start-Sleep -Seconds $IntervalSeconds
}

Write-Host "PTD performance capture complete."

$manifestScript = Join-Path $PSScriptRoot "New-WindrosePerfManifest.ps1"
if (Test-Path -LiteralPath $manifestScript) {
    $manifestPath = & $manifestScript `
        -Label $safeLabel `
        -OutputDirectory $OutputDirectory `
        -CaptureCsvPath $csvPath `
        -NotesPath $notesPath `
        -TestRoute "PTD performance capture" `
        -ModState "unknown" `
        -Notes "Legacy PTD process capture; use the notes file for clock-time observations."

    Write-Host "Manifest:"
    Write-Host "  $manifestPath"
}
