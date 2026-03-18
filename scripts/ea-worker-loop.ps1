param(
    [string]$Workspace = "C:\EAProject"
)

$ErrorActionPreference = "Continue"
Set-Location $Workspace

$timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
$logDir = Join-Path $Workspace "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$runnerLog = Join-Path $logDir "ea-worker-loop.log"
$compileScript = Join-Path $Workspace "scripts\Invoke-MT4Compile.ps1"
$eaSource = Join-Path $Workspace "experts\XAUUSD_RobiTrendEA.mq4"

Add-Content -Path $runnerLog -Value "[$timestamp] Worker loop started."

$nextPath = Join-Path $Workspace "NEXT.md"
$worklogPath = Join-Path $Workspace "WORKLOG.md"

if (Test-Path $nextPath) {
    $next = Get-Content $nextPath -Raw
    Add-Content -Path $runnerLog -Value "[$timestamp] NEXT.md snapshot:`n$next"
}

$compileSummary = "not-run"
if ((Test-Path $compileScript) -and (Test-Path $eaSource)) {
    try {
        $compileOutput = & powershell -ExecutionPolicy Bypass -File $compileScript -Source $eaSource 2>&1 | Out-String
        $compileSummary = "compile-ok"
        Add-Content -Path $runnerLog -Value "[$timestamp] Compile output:`n$compileOutput"
    }
    catch {
        $compileSummary = "compile-failed"
        Add-Content -Path $runnerLog -Value "[$timestamp] Compile failed: $($_ | Out-String)"
    }
}

Add-Content -Path $worklogPath -Value "`n- $timestamp Runner loop executed: $compileSummary"
Write-Host "EA worker loop executed real work: $compileSummary"
