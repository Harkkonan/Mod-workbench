param(
    [string]$Label = "windrose",
    [string]$OutputDirectory = (Join-Path $env:TEMP "windrose-perf"),
    [string]$CaptureCsvPath = "",
    [string]$SummaryPath = "",
    [string]$MarkerPath = "",
    [string]$NotesPath = "",
    [string]$TestRoute = "",
    [string]$WorldName = "",
    [string]$ModState = "unknown",
    [string]$Notes = "",
    [string]$GameUserSettingsPath = (Join-Path $env:LOCALAPPDATA "R5\Saved\Config\Windows\GameUserSettings.ini"),
    [string]$EngineIniPath = (Join-Path $env:LOCALAPPDATA "R5\Saved\Config\Windows\Engine.ini"),
    [string]$LogDirectory = (Join-Path $env:LOCALAPPDATA "R5\Saved\Logs"),
    [string]$OutputPath = ""
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot

function Resolve-OutputPath {
    param([string]$Path)

    if ([string]::IsNullOrWhiteSpace($Path)) {
        return ""
    }

    if ([System.IO.Path]::IsPathRooted($Path)) {
        return $Path
    }

    return (Join-Path $repoRoot $Path)
}

function ConvertTo-SafeLabel {
    param([string]$Value)

    $safe = ($Value -replace "[^A-Za-z0-9_.-]", "_").Trim("_")
    if ([string]::IsNullOrWhiteSpace($safe)) {
        return "windrose"
    }

    return $safe
}

function Convert-IniFile {
    param([string]$Path)

    $sections = [ordered]@{}
    if (-not (Test-Path -LiteralPath $Path)) {
        return $sections
    }

    $current = "__root__"
    $sections[$current] = [ordered]@{}

    foreach ($rawLine in Get-Content -LiteralPath $Path) {
        $line = $rawLine.Trim()
        if ([string]::IsNullOrWhiteSpace($line) -or $line.StartsWith(";") -or $line.StartsWith("#")) {
            continue
        }

        if ($line -match "^\[(.+)\]$") {
            $current = $Matches[1]
            if (-not $sections.Contains($current)) {
                $sections[$current] = [ordered]@{}
            }
            continue
        }

        if ($line -match "^([^=]+)=(.*)$") {
            $key = $Matches[1].Trim()
            $value = $Matches[2].Trim()
            if ($sections[$current].Contains($key)) {
                $existing = $sections[$current][$key]
                if ($existing -is [System.Collections.IList]) {
                    $existing.Add($value) | Out-Null
                } else {
                    $list = New-Object System.Collections.ArrayList
                    $list.Add($existing) | Out-Null
                    $list.Add($value) | Out-Null
                    $sections[$current][$key] = $list
                }
            } else {
                $sections[$current][$key] = $value
            }
        }
    }

    return $sections
}

function Select-Keys {
    param(
        [hashtable]$Source,
        [string[]]$Keys
    )

    $selected = [ordered]@{}
    if ($null -eq $Source) {
        return $selected
    }

    foreach ($key in $Keys) {
        if ($Source.Contains($key)) {
            $selected[$key] = $Source[$key]
        }
    }

    return $selected
}

function Get-FileEvidence {
    param([string]$Path)

    $resolved = Resolve-OutputPath -Path $Path
    if ([string]::IsNullOrWhiteSpace($resolved)) {
        return $null
    }

    if (-not (Test-Path -LiteralPath $resolved)) {
        return [ordered]@{
            path = $resolved
            exists = $false
        }
    }

    $item = Get-Item -LiteralPath $resolved
    $hash = $null
    try {
        $hash = (Get-FileHash -LiteralPath $resolved -Algorithm SHA256).Hash
    } catch {
        $hash = "unavailable"
    }

    return [ordered]@{
        path = $item.FullName
        exists = $true
        lengthBytes = $item.Length
        lastWriteLocal = $item.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss")
        sha256 = $hash
    }
}

function Get-LatestLogEvidence {
    param([string]$Directory)

    if ([string]::IsNullOrWhiteSpace($Directory) -or -not (Test-Path -LiteralPath $Directory)) {
        return $null
    }

    $latest = Get-ChildItem -LiteralPath $Directory -Filter "*.log" -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1

    if ($null -eq $latest) {
        return $null
    }

    return [ordered]@{
        path = $latest.FullName
        lengthBytes = $latest.Length
        lastWriteLocal = $latest.LastWriteTime.ToString("yyyy-MM-dd HH:mm:ss")
    }
}

function Get-SystemEvidence {
    $computer = $null
    $os = $null
    $cpu = $null
    $gpus = @()
    $disks = @()

    try { $computer = Get-CimInstance Win32_ComputerSystem } catch {}
    try { $os = Get-CimInstance Win32_OperatingSystem } catch {}
    try { $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1 } catch {}
    try {
        $gpus = @(Get-CimInstance Win32_VideoController | ForEach-Object {
            [ordered]@{
                name = $_.Name
                adapterRamGB = if ($null -ne $_.AdapterRAM) { [math]::Round([double]$_.AdapterRAM / 1GB, 2) } else { $null }
                driverVersion = $_.DriverVersion
            }
        })
    } catch {}
    try {
        $disks = @(Get-PhysicalDisk | ForEach-Object {
            [ordered]@{
                friendlyName = $_.FriendlyName
                mediaType = [string]$_.MediaType
                busType = [string]$_.BusType
                sizeGB = [math]::Round([double]$_.Size / 1GB, 1)
                healthStatus = [string]$_.HealthStatus
                operationalStatus = ($_.OperationalStatus -join ",")
            }
        })
    } catch {}

    return [ordered]@{
        computer = if ($computer) { "$($computer.Manufacturer) $($computer.Model)".Trim() } else { "unavailable" }
        os = if ($os) { "$($os.Caption) $($os.Version)" } else { "unavailable" }
        cpu = if ($cpu) { $cpu.Name } else { "unavailable" }
        logicalProcessors = if ($computer -and $computer.NumberOfLogicalProcessors) { [int]$computer.NumberOfLogicalProcessors } else { [Environment]::ProcessorCount }
        installedRamGB = if ($computer -and $computer.TotalPhysicalMemory) { [math]::Round([double]$computer.TotalPhysicalMemory / 1GB, 2) } else { $null }
        gpus = $gpus
        disks = $disks
    }
}

$OutputDirectory = Resolve-OutputPath -Path $OutputDirectory
New-Item -ItemType Directory -Force -Path $OutputDirectory | Out-Null

$safeLabel = ConvertTo-SafeLabel -Value $Label
$stamp = Get-Date -Format "yyyyMMdd_HHmmss"

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    if (-not [string]::IsNullOrWhiteSpace($CaptureCsvPath)) {
        $resolvedCsv = Resolve-OutputPath -Path $CaptureCsvPath
        $csvBase = [System.IO.Path]::Combine(
            [System.IO.Path]::GetDirectoryName($resolvedCsv),
            [System.IO.Path]::GetFileNameWithoutExtension($resolvedCsv)
        )
        $OutputPath = "$csvBase-manifest.json"
    } else {
        $OutputPath = Join-Path $OutputDirectory "$($stamp)_$($safeLabel)_manifest.json"
    }
} else {
    $OutputPath = Resolve-OutputPath -Path $OutputPath
}

$settings = Convert-IniFile -Path $GameUserSettingsPath
$r5Local = $null
$scalability = $null
if ($settings.Contains("/Script/R5.R5SettingsLocal")) {
    $r5Local = $settings["/Script/R5.R5SettingsLocal"]
}
if ($settings.Contains("ScalabilityGroups")) {
    $scalability = $settings["ScalabilityGroups"]
}

$r5PerformanceKeys = @(
    "ResolutionSizeX",
    "ResolutionSizeY",
    "LastUserConfirmedResolutionSizeX",
    "LastUserConfirmedResolutionSizeY",
    "DesiredScreenWidth",
    "DesiredScreenHeight",
    "FullscreenMode",
    "LastConfirmedFullscreenMode",
    "PreferredFullscreenMode",
    "bUseDynamicResolution",
    "CustomResolutionScale",
    "UpscalerType",
    "UpscalerQuality",
    "UpscalerSharpnessStrength",
    "FrameGeneratorType",
    "FrameGeneratorMode",
    "ReflexMode",
    "MotionBlurQuality",
    "DisplayGamma",
    "CurrentFOV"
)

$manifest = [ordered]@{
    schema = "windrose-performance-capture-manifest.v1"
    evidenceLabel = "local-confirmed"
    localOnly = $true
    createdLocal = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    createdUtc = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ssZ")
    label = $safeLabel
    task = [ordered]@{
        testRoute = $TestRoute
        worldName = $WorldName
        modState = $ModState
        notes = $Notes
    }
    captureFiles = [ordered]@{
        csv = Get-FileEvidence -Path $CaptureCsvPath
        summary = Get-FileEvidence -Path $SummaryPath
        markers = Get-FileEvidence -Path $MarkerPath
        notes = Get-FileEvidence -Path $NotesPath
    }
    gameFiles = [ordered]@{
        gameUserSettings = Get-FileEvidence -Path $GameUserSettingsPath
        engineIni = Get-FileEvidence -Path $EngineIniPath
        latestLog = Get-LatestLogEvidence -Directory $LogDirectory
    }
    settings = [ordered]@{
        r5LocalPerformance = Select-Keys -Source $r5Local -Keys $r5PerformanceKeys
        scalabilityGroups = if ($null -ne $scalability) { $scalability } else { [ordered]@{} }
    }
    system = Get-SystemEvidence
    privacy = [ordered]@{
        doNotCommit = $true
        reason = "Contains local machine paths, hardware details, and game settings; keep beside local perf captures only."
    }
}

$manifest | ConvertTo-Json -Depth 10 | Set-Content -Path $OutputPath -Encoding UTF8
Write-Output $OutputPath
