param(
    [int]$Port = 8789
)

$ErrorActionPreference = "Stop"

$DashboardDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ServerPath = Join-Path $DashboardDir "server.js"
$GuardPath = Join-Path (Split-Path -Parent $DashboardDir) "Tools\workbench-edit-guard.js"
$Url = "http://127.0.0.1:$Port/"

try {
    $NodePath = (Get-Command node.exe -ErrorAction Stop).Source
    Write-Host "Running Workbench edit guard..."
    & $NodePath $GuardPath
    if ($LASTEXITCODE -ne 0) { throw "Workbench edit guard found problems. Fix them before launching the dashboard." }
    Write-Host ""

    Write-Host "Starting Windrose Mod Workbench dashboard at $Url"
    Write-Host "Node: $NodePath"
    Write-Host "Server: $ServerPath"
    Write-Host "Keep this admin window open while using the dashboard."
    Write-Host ""

    Start-Process $Url | Out-Null
    & $NodePath $ServerPath --port $Port
} catch {
    Write-Host ""
    Write-Host "Could not start the dashboard:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    Read-Host "Press Enter to close this window"
    exit 1
}
