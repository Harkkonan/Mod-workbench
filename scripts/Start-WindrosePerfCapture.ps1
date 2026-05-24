param(
    [int]$DurationSeconds = 600,
    [int]$WaitSeconds = 900,
    [int]$IntervalSeconds = 1,
    [string]$Label = "windrose-load",
    [string]$OutputDirectory = (Join-Path $env:TEMP "windrose-perf"),
    [string]$TestRoute = "",
    [string]$WorldName = "",
    [string]$ModState = "unknown",
    [string]$Notes = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

if ($DurationSeconds -lt 1) {
    throw "DurationSeconds must be at least 1."
}

if ($WaitSeconds -lt 0) {
    throw "WaitSeconds cannot be negative."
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
    $safeLabel = "windrose-load"
}

New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null

$startedLocal = Get-Date
$stamp = $startedLocal.ToString("yyyyMMdd_HHmmss")
$csvPath = Join-Path $OutputDirectory "$($stamp)_$($safeLabel)_samples.csv"
$summaryPath = Join-Path $OutputDirectory "$($stamp)_$($safeLabel)_summary.txt"
$markerPath = Join-Path $OutputDirectory "$($stamp)_$($safeLabel)_markers.txt"
$statusPath = Join-Path $OutputDirectory "$($stamp)_$($safeLabel)_status.txt"
$latestPath = Join-Path $OutputDirectory "windrose-perf-latest.txt"
$logicalProcessors = [Environment]::ProcessorCount

function Write-Status {
    param([string]$Message)

    $line = "{0} {1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $Message
    $line | Set-Content -Path $statusPath -Encoding UTF8
    Write-Host $line
}

function Get-OneProcess {
    param([string]$Name)

    Get-Process -Name $Name -ErrorAction SilentlyContinue |
        Sort-Object CPU -Descending |
        Select-Object -First 1
}

function Get-SystemCounters {
    $processor = $null
    $memory = $null
    $disk = $null

    try { $processor = Get-CimInstance Win32_PerfFormattedData_PerfOS_Processor -Filter "Name='_Total'" } catch {}
    try { $memory = Get-CimInstance Win32_PerfFormattedData_PerfOS_Memory } catch {}
    try { $disk = Get-CimInstance Win32_PerfFormattedData_PerfDisk_PhysicalDisk -Filter "Name='_Total'" } catch {}

    [ordered]@{
        system_cpu_percent = if ($processor) { [double]$processor.PercentProcessorTime } else { $null }
        available_memory_mb = if ($memory) { [double]$memory.AvailableMBytes } else { $null }
        commit_used_percent = if ($memory) { [double]$memory.PercentCommittedBytesInUse } else { $null }
        pages_per_sec = if ($memory) { [double]$memory.PagesPersec } else { $null }
        page_reads_per_sec = if ($memory) { [double]$memory.PageReadsPersec } else { $null }
        disk_active_percent = if ($disk) { [double]$disk.PercentDiskTime } else { $null }
        disk_queue_length = if ($disk) { [double]$disk.CurrentDiskQueueLength } else { $null }
        disk_read_mb_per_sec = if ($disk) { [math]::Round([double]$disk.DiskReadBytesPersec / 1MB, 2) } else { $null }
        disk_write_mb_per_sec = if ($disk) { [math]::Round([double]$disk.DiskWriteBytesPersec / 1MB, 2) } else { $null }
    }
}

function Get-ProcessCpuPercent {
    param(
        [System.Diagnostics.Process]$Process,
        [hashtable]$State,
        [datetime]$Now
    )

    if ($null -eq $Process) {
        return $null
    }

    $key = [string]$Process.Id
    if (-not $State.ContainsKey($key)) {
        $State[$key] = [pscustomobject]@{
            Cpu = [double]$Process.CPU
            Time = $Now
        }
        return $null
    }

    $previous = $State[$key]
    $elapsedSeconds = ($Now - $previous.Time).TotalSeconds
    $deltaCpu = [double]$Process.CPU - [double]$previous.Cpu
    $State[$key] = [pscustomobject]@{
        Cpu = [double]$Process.CPU
        Time = $Now
    }

    if ($elapsedSeconds -le 0) {
        return $null
    }

    $percent = ($deltaCpu / $elapsedSeconds / $logicalProcessors) * 100
    if ($percent -lt 0) {
        $percent = 0
    }

    return [math]::Round($percent, 2)
}

function ConvertTo-MB {
    param([nullable[long]]$Bytes)

    if ($null -eq $Bytes) {
        return $null
    }

    return [math]::Round([double]$Bytes / 1MB, 1)
}

function New-SampleRow {
    param(
        [datetime]$Now,
        [int]$Sample,
        [System.Diagnostics.Process]$Client,
        [System.Diagnostics.Process]$Server,
        [System.Diagnostics.Process]$Launcher,
        [hashtable]$CpuState,
        [hashtable]$SystemCounters
    )

    $clientCpu = Get-ProcessCpuPercent -Process $Client -State $CpuState -Now $Now
    $serverCpu = Get-ProcessCpuPercent -Process $Server -State $CpuState -Now $Now
    $launcherCpu = Get-ProcessCpuPercent -Process $Launcher -State $CpuState -Now $Now

    [pscustomobject]@{
        timestamp_local = $Now.ToString("yyyy-MM-dd HH:mm:ss.fff")
        timestamp_utc = $Now.ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ss.fffZ")
        seconds_from_start = [math]::Round(($Now - $startedLocal).TotalSeconds, 1)
        sample = $Sample
        label = $safeLabel
        system_cpu_percent = $SystemCounters.system_cpu_percent
        available_memory_mb = $SystemCounters.available_memory_mb
        commit_used_percent = $SystemCounters.commit_used_percent
        pages_per_sec = $SystemCounters.pages_per_sec
        page_reads_per_sec = $SystemCounters.page_reads_per_sec
        disk_active_percent = $SystemCounters.disk_active_percent
        disk_queue_length = $SystemCounters.disk_queue_length
        disk_read_mb_per_sec = $SystemCounters.disk_read_mb_per_sec
        disk_write_mb_per_sec = $SystemCounters.disk_write_mb_per_sec
        client_pid = if ($Client) { $Client.Id } else { "" }
        client_cpu_percent = if ($null -ne $clientCpu) { $clientCpu } else { "" }
        client_working_set_mb = if ($Client) { ConvertTo-MB $Client.WorkingSet64 } else { "" }
        client_private_mb = if ($Client) { ConvertTo-MB $Client.PrivateMemorySize64 } else { "" }
        client_thread_count = if ($Client) { $Client.Threads.Count } else { "" }
        server_pid = if ($Server) { $Server.Id } else { "" }
        server_cpu_percent = if ($null -ne $serverCpu) { $serverCpu } else { "" }
        server_working_set_mb = if ($Server) { ConvertTo-MB $Server.WorkingSet64 } else { "" }
        server_private_mb = if ($Server) { ConvertTo-MB $Server.PrivateMemorySize64 } else { "" }
        server_thread_count = if ($Server) { $Server.Threads.Count } else { "" }
        launcher_pid = if ($Launcher) { $Launcher.Id } else { "" }
        launcher_cpu_percent = if ($null -ne $launcherCpu) { $launcherCpu } else { "" }
        launcher_working_set_mb = if ($Launcher) { ConvertTo-MB $Launcher.WorkingSet64 } else { "" }
        launcher_private_mb = if ($Launcher) { ConvertTo-MB $Launcher.PrivateMemorySize64 } else { "" }
    }
}

function Add-SummaryStats {
    param(
        [object[]]$Rows,
        [string[]]$Fields,
        [System.Collections.Generic.List[string]]$Lines
    )

    foreach ($field in $Fields) {
        $values = @($Rows | ForEach-Object { $_.$field } | Where-Object { $null -ne $_ -and $_ -ne "" })
        if ($values.Count -gt 0) {
            $stats = $values | Measure-Object -Average -Minimum -Maximum
            $Lines.Add(("{0}: avg={1:N2}, max={2:N2}, min={3:N2}" -f $field, $stats.Average, $stats.Maximum, $stats.Minimum)) | Out-Null
        }
    }
}

Write-Status "armed; waiting up to $WaitSeconds seconds for Windrose-Win64-Shipping"
@(
    "Status: armed"
    "CSV: $csvPath"
    "Summary: $summaryPath"
    "Markers: $markerPath"
    "StatusFile: $statusPath"
) | Set-Content -Path $latestPath -Encoding UTF8

"{0} CAPTURE_ARMED label={1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $safeLabel |
    Set-Content -Path $markerPath -Encoding UTF8

$deadline = (Get-Date).AddSeconds($WaitSeconds)
$client = $null
while ((Get-Date) -lt $deadline) {
    $client = Get-OneProcess -Name "Windrose-Win64-Shipping"
    if ($client) {
        break
    }
    Start-Sleep -Milliseconds 500
}

if ($null -eq $client) {
    Write-Status "timed out; Windrose-Win64-Shipping did not appear"
    exit 2
}

"{0} CAPTURE_STARTED client_pid={1}" -f (Get-Date -Format "yyyy-MM-dd HH:mm:ss"), $client.Id |
    Add-Content -Path $markerPath -Encoding UTF8
Write-Status "capturing for $DurationSeconds seconds; client PID $($client.Id)"

$rows = New-Object System.Collections.Generic.List[object]
$cpuState = @{}
$endAt = (Get-Date).AddSeconds($DurationSeconds)
$sample = 0

while ((Get-Date) -lt $endAt) {
    $now = Get-Date
    $clientProcess = Get-OneProcess -Name "Windrose-Win64-Shipping"
    $serverProcess = Get-OneProcess -Name "WindroseServer-Win64-Shipping"
    $launcherProcess = Get-OneProcess -Name "Windrose"

    if (($null -eq $clientProcess) -and ($null -eq $serverProcess)) {
        Write-Status "game processes exited after $sample samples"
        break
    }

    $sample++
    $systemCounters = Get-SystemCounters
    $rows.Add((New-SampleRow -Now $now -Sample $sample -Client $clientProcess -Server $serverProcess -Launcher $launcherProcess -CpuState $cpuState -SystemCounters $systemCounters)) | Out-Null

    if (($sample % 30) -eq 0) {
        Write-Status "capturing; sample $sample; elapsed $([int]((Get-Date) - $startedLocal).TotalSeconds)s of $DurationSeconds`s"
    }

    Start-Sleep -Seconds $IntervalSeconds
}

$rows | Export-Csv -Path $csvPath -NoTypeInformation

$summaryLines = New-Object System.Collections.Generic.List[string]
$summaryLines.Add("Windrose performance capture") | Out-Null
$summaryLines.Add("Started: $($startedLocal.ToString("yyyy-MM-dd HH:mm:ss"))") | Out-Null
$summaryLines.Add("Ended: $((Get-Date).ToString("yyyy-MM-dd HH:mm:ss"))") | Out-Null
$summaryLines.Add("Samples: $($rows.Count)") | Out-Null
$summaryLines.Add("CSV: $csvPath") | Out-Null
$summaryLines.Add("Markers: $markerPath") | Out-Null
$summaryLines.Add("") | Out-Null

Add-SummaryStats -Rows @($rows) -Fields @(
    "system_cpu_percent",
    "available_memory_mb",
    "commit_used_percent",
    "pages_per_sec",
    "page_reads_per_sec",
    "disk_active_percent",
    "disk_queue_length",
    "disk_read_mb_per_sec",
    "disk_write_mb_per_sec",
    "client_cpu_percent",
    "client_working_set_mb",
    "client_private_mb",
    "server_cpu_percent",
    "server_working_set_mb",
    "server_private_mb"
) -Lines $summaryLines

$summaryLines | Set-Content -Path $summaryPath -Encoding UTF8

$manifestScript = Join-Path $PSScriptRoot "New-WindrosePerfManifest.ps1"
$manifestPath = ""
if (Test-Path -LiteralPath $manifestScript) {
    $manifestPath = & $manifestScript `
        -Label $safeLabel `
        -OutputDirectory $OutputDirectory `
        -CaptureCsvPath $csvPath `
        -SummaryPath $summaryPath `
        -MarkerPath $markerPath `
        -TestRoute $TestRoute `
        -WorldName $WorldName `
        -ModState $ModState `
        -Notes $Notes
}

@(
    "Status: complete"
    "CSV: $csvPath"
    "Summary: $summaryPath"
    "Markers: $markerPath"
    "Manifest: $manifestPath"
    "StatusFile: $statusPath"
) | Set-Content -Path $latestPath -Encoding UTF8

Write-Status "complete; summary $summaryPath"
Write-Host "Manifest: $manifestPath"
