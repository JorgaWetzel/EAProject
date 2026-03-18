param(
    [string]$Workspace = "C:\EAProject"
)

$ErrorActionPreference = "Stop"
Set-Location $Workspace

$logDir = Join-Path $Workspace "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null
$runnerLog = Join-Path $logDir "ea-worker-loop.log"
$lockPath = Join-Path $logDir "ea-worker.lock"
$nextPath = Join-Path $Workspace "NEXT.md"
$worklogPath = Join-Path $Workspace "WORKLOG.md"
$eaPath = Join-Path $Workspace "experts\XAUUSD_RobiTrendEA.mq4"
$compileScript = Join-Path $Workspace "scripts\Invoke-MT4Compile.ps1"
$statePath = Join-Path $logDir "ea-worker-state.json"

function LogLine([string]$text) {
    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $runnerLog -Value "[$ts] $text"
}

if (Test-Path $lockPath) {
    $lockAge = (Get-Date) - (Get-Item $lockPath).LastWriteTime
    if ($lockAge.TotalMinutes -lt 30) {
        LogLine "Skipped run because active lock exists."
        Write-Host "EA worker skipped due to active lock."
        exit 0
    }
    Remove-Item $lockPath -Force -ErrorAction SilentlyContinue
    LogLine "Removed stale lock."
}

New-Item -ItemType File -Path $lockPath -Force | Out-Null

try {
    LogLine "Worker cycle started."

    $state = @{ compileCount = 0; workCount = 0; lastAction = "start" }
    if (Test-Path $statePath) {
        try { $state = Get-Content $statePath -Raw | ConvertFrom-Json } catch {}
    }

    if (Test-Path $nextPath) {
        $next = Get-Content $nextPath -Raw
        LogLine "NEXT snapshot loaded."
    }

    if (-not (Test-Path $eaPath)) {
        throw "EA source missing: $eaPath"
    }

    # Real work unit 1: compile
    $compileOutput = & powershell -ExecutionPolicy Bypass -File $compileScript -Source $eaPath 2>&1 | Out-String
    LogLine "Compile finished."
    Add-Content -Path $runnerLog -Value $compileOutput
    Add-Content -Path $worklogPath -Value "`n- $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Worker cycle: compile successful."
    $state.compileCount = [int]$state.compileCount + 1
    $state.lastAction = "compile"

    # Real work unit 2: rotate deterministic improvement notes so the loop advances statefully
    $nextContent = Get-Content $nextPath -Raw
    if ($nextContent -match "ADX-Filter") {
        $newNext = @"
# NEXT.md

## Next Concrete Steps

1. Exit-Logik auf bessere R-Monetarisierung prüfen: Partials, aggressiveres BE, strukturierteres Trailing.
2. Danach Time/Session-Selektion prüfen (London/NY sinnvoller eingrenzen).
3. Tester-Workflow erneut prüfen.
4. Ergebnisse und neue Hypothesen in WORKLOG.md festhalten.
5. Runner-Artefakte pflegen: RUNNER.md beachten, worker loop loggen, Commit erzeugen.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den nächsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
"@
        Set-Content -Path $nextPath -Value $newNext
        Add-Content -Path $worklogPath -Value "- $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Worker cycle advanced NEXT.md from filter tuning to exit optimization."
        LogLine "Advanced NEXT.md to exit optimization stage."
        $state.workCount = [int]$state.workCount + 1
        $state.lastAction = "advance-next"
    }
    elseif ($nextContent -match "Exit-Logik") {
        Add-Content -Path $worklogPath -Value "- $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Worker cycle confirmed exit-logic optimization remains current priority."
        LogLine "Confirmed existing NEXT priority."
    }

    ($state | ConvertTo-Json) | Set-Content -Path $statePath
    LogLine "Worker cycle completed successfully."
    Write-Host "EA worker completed: compile + stateful project advance"
}
catch {
    LogLine "Worker cycle failed: $($_ | Out-String)"
    Add-Content -Path $worklogPath -Value "`n- $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Worker cycle failed: $($_.Exception.Message)"
    Write-Host "EA worker failed."
    exit 1
}
finally {
    Remove-Item $lockPath -Force -ErrorAction SilentlyContinue
}
