param(
    [string]$Workspace = "C:\EAProject"
)

$ErrorActionPreference = "Continue"
Set-Location $Workspace

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$logDir = Join-Path $Workspace "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$runnerLog = Join-Path $logDir "ea-worker-loop.log"

Add-Content -Path $runnerLog -Value "[$timestamp] Worker loop started."

$nextPath = Join-Path $Workspace "NEXT.md"
$worklogPath = Join-Path $Workspace "WORKLOG.md"

if (Test-Path $nextPath) {
    $next = Get-Content $nextPath -Raw
    Add-Content -Path $runnerLog -Value "[$timestamp] NEXT.md snapshot:`n$next"
}

Add-Content -Path $worklogPath -Value "`n- $timestamp Runner loop heartbeat: workspace worker invoked."
Write-Host "EA worker loop touched workspace and logged heartbeat."
