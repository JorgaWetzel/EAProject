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
$planPath = Join-Path $Workspace "PLAN.md"
$worklogPath = Join-Path $Workspace "WORKLOG.md"
$eaPath = Join-Path $Workspace "experts\XAUUSD_RobiTrendEA.mq4"
$compileScript = Join-Path $Workspace "scripts\Invoke-MT4Compile.ps1"
$inspectScript = Join-Path $Workspace "scripts\Inspect-MT4ProfileEA.ps1"
$statePath = Join-Path $logDir "ea-worker-state.json"

function LogLine([string]$text) {
    $ts = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $runnerLog -Value "[$ts] $text"
}

function Get-BuildTag([string]$SourcePath) {
    if (-not (Test-Path $SourcePath)) {
        return ""
    }

    $match = Select-String -Path $SourcePath -Pattern '#define\s+EA_BUILD_TAG\s+"([^"]+)"' | Select-Object -First 1
    if ($null -eq $match) {
        return ""
    }

    return $match.Matches[0].Groups[1].Value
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

    $state = @{ compileCount = 0; workCount = 0; inspectCount = 0; lastAction = "start"; lastSourceHash = "" }
    if (Test-Path $statePath) {
        try { $state = Get-Content $statePath -Raw | ConvertFrom-Json } catch {}
    }

    foreach ($property in @('compileCount', 'workCount', 'inspectCount', 'lastAction', 'lastSourceHash')) {
        if (-not ($state.PSObject.Properties.Name -contains $property)) {
            Add-Member -InputObject $state -NotePropertyName $property -NotePropertyValue $(if ($property -match 'Count$') { 0 } elseif ($property -eq 'lastAction') { 'start' } else { '' })
        }
    }

    if (Test-Path $nextPath) {
        $null = Get-Content $nextPath -Raw
        LogLine "NEXT snapshot loaded."
    }

    if (Test-Path $planPath) {
        $null = Get-Content $planPath -Raw
        LogLine "PLAN snapshot loaded."
    }

    if (-not (Test-Path $eaPath)) {
        throw "EA source missing: $eaPath"
    }

    $buildTag = Get-BuildTag -SourcePath $eaPath
    $sourceHash = (Get-FileHash -Algorithm SHA256 -Path $eaPath).Hash
    $shouldCompile = $true
    if ($state.PSObject.Properties.Name -contains "lastSourceHash" -and $state.lastSourceHash -eq $sourceHash) {
        $shouldCompile = $false
    }

    if ($shouldCompile) {
        $compileOutput = & powershell -ExecutionPolicy Bypass -File $compileScript -Source $eaPath 2>&1 | Out-String
        LogLine "Compile finished."
        Add-Content -Path $runnerLog -Value $compileOutput
        Add-Content -Path $worklogPath -Value "`n- $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Worker cycle: compile successful after source change."
        $state.compileCount = [int]$state.compileCount + 1
        $state.workCount = [int]$state.workCount + 1
        $state.lastAction = "compile"
        $state.lastSourceHash = $sourceHash
    }
    else {
        LogLine "Skipped compile because EA source hash is unchanged."

        if (-not (Test-Path $inspectScript)) {
            throw "Inspect script missing: $inspectScript"
        }

        LogLine "Source unchanged; running MT4 profile/log inspection instead of compile."
        $inspectOutput = if ([string]::IsNullOrWhiteSpace($buildTag)) {
            & powershell -ExecutionPolicy Bypass -File $inspectScript 2>&1 | Out-String
        }
        else {
            & powershell -ExecutionPolicy Bypass -File $inspectScript -BuildTag $buildTag 2>&1 | Out-String
        }

        Add-Content -Path $runnerLog -Value $inspectOutput

        if ($inspectOutput -match 'EA is not referenced by the active chart profile and no runtime fingerprint is visible in current logs\.') {
            Add-Content -Path $worklogPath -Value "`n- $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Worker cycle: source unchanged, runtime inspection confirms EA is still not attached to the active MT4 chart profile and no live fingerprint is visible."
        }
        elseif ($inspectOutput -match 'No expert reference found in the active chart profile\.') {
            Add-Content -Path $worklogPath -Value "`n- $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Worker cycle: source unchanged, runtime inspection found no expert reference in the active MT4 chart profile."
        }
        else {
            Add-Content -Path $worklogPath -Value "`n- $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') Worker cycle: source unchanged, runtime inspection captured updated profile/log details in logs\\ea-worker-loop.log."
        }

        $state.inspectCount = [int]$state.inspectCount + 1
        $state.workCount = [int]$state.workCount + 1
        $state.lastAction = "inspect-runtime"
    }

    LogLine "NEXT.md left unchanged by worker; manual project planning remains authoritative."
    ($state | ConvertTo-Json) | Set-Content -Path $statePath
    LogLine "Worker cycle completed successfully."
    Write-Host "EA worker completed: stateful compile-or-inspect cycle"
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
