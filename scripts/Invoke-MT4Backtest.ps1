param(
    [Parameter(Mandatory = $true)]
    [string]$Expert,

    [Parameter(Mandatory = $true)]
    [string]$Symbol,

    [Parameter(Mandatory = $true)]
    [ValidateSet("M1","M5","M15","M30","H1","H4","D1","W1","MN")]
    [string]$Period,

    [Parameter(Mandatory = $true)]
    [string]$FromDate,

    [Parameter(Mandatory = $true)]
    [string]$ToDate,

    [string]$Workspace = "C:\EAProject",
    [string]$SetFile = "",
    [string]$ReportName = "",
    [string]$Model = "0",
    [string]$Spread = "Current",
    [string]$Deposit = "10000",
    [string]$Currency = "USD",
    [string]$Leverage = "1:100",
    [switch]$ShutdownTerminal
)

$ErrorActionPreference = "Stop"

$presetName = $null
$presetSourceFullPath = $null

function Read-WorkspaceConfig {
    param([string]$WorkspacePath)
    $configPath = Join-Path $WorkspacePath "workspace.json"
    if (-not (Test-Path $configPath)) {
        throw "workspace.json not found at $configPath"
    }
    return Get-Content $configPath -Raw | ConvertFrom-Json
}

function Parse-SetFileInputs {
    param([string]$Path)
    $result = [ordered]@{}
    foreach ($line in Get-Content -Path $Path -Encoding ASCII) {
        $trimmed = $line.Trim()
        if ([string]::IsNullOrWhiteSpace($trimmed) -or $trimmed.StartsWith(";")) {
            continue
        }
        if ($trimmed -notmatch "=") {
            continue
        }
        $parts = $trimmed -split "=", 2
        $result[$parts[0]] = $parts[1]
    }
    return $result
}

function Update-TesterIniInputs {
    param(
        [string]$TesterIniPath,
        [hashtable]$SetValues,
        [string]$SetName
    )
    if (-not (Test-Path $TesterIniPath)) {
        Write-Warning "Tester INI '$TesterIniPath' not found; skipping preset overlay."
        return
    }

    $content = Get-Content -Path $TesterIniPath -Raw
    $updated = $false
    $missingKeys = New-Object System.Collections.ArrayList

    foreach ($entry in $SetValues.GetEnumerator()) {
        $key = $entry.Key
        $value = $entry.Value
        $pattern = "(?m)^" + [regex]::Escape($key) + "=.*$"
        $newContent = [regex]::Replace($content, $pattern, "$key=$value", 1)
        if ($newContent -ne $content) {
            $content = $newContent
            $updated = $true
        } else {
            $missingKeys.Add($entry) | Out-Null
        }
    }

    if ($missingKeys.Count -gt 0) {
        $insertLines = $missingKeys | ForEach-Object { "$($_.Key)=$($_.Value)" }
        $closePattern = "(?ms)(</inputs>)"
        if ($content -match $closePattern) {
            $content = [regex]::Replace($content, $closePattern, ($insertLines -join "`r`n") + "`r`n$1", 1)
        } else {
            $content += "`r`n" + ($insertLines -join "`r`n")
        }
        $updated = $true
        $addedKeys = $missingKeys | ForEach-Object { $_.Key }
        Write-Host "Preset '$SetName' added missing inputs: $($addedKeys -join ', ')"
    }

    if ($updated) {
        Set-Content -Path $TesterIniPath -Value $content -Encoding ASCII
        Write-Host "Tester INI '$TesterIniPath' updated with preset '$SetName'."
    } else {
        Write-Host "Preset '$SetName' did not match any inputs inside '$TesterIniPath'; no changes made."
    }
}

$cfg = Read-WorkspaceConfig -WorkspacePath $Workspace
$terminal = $cfg.mt4.terminalExe
$requestsDir = $cfg.paths.requests
$reportsDir = $cfg.paths.reports
$logsDir = $cfg.paths.logs

if (-not (Test-Path $terminal)) {
    throw "terminal.exe not found at $terminal"
}

New-Item -ItemType Directory -Force -Path $requestsDir | Out-Null
New-Item -ItemType Directory -Force -Path $reportsDir | Out-Null
New-Item -ItemType Directory -Force -Path $logsDir | Out-Null

$testerDir = if ($cfg.paths -and ($cfg.paths.PSObject.Properties.Name -contains "tester")) {
    $cfg.paths.tester
} else {
    Join-Path $cfg.mt4.dataRoot "tester"
}
New-Item -ItemType Directory -Force -Path $testerDir | Out-Null

$mt4TesterDir = Join-Path $cfg.mt4.dataRoot "tester"
New-Item -ItemType Directory -Force -Path $mt4TesterDir | Out-Null

$workspacePresetsDir = $cfg.paths.presets
$mt4PresetsDir = Join-Path $cfg.mt4.dataRoot "MQL4\Presets"
New-Item -ItemType Directory -Force -Path $mt4PresetsDir | Out-Null

$testerFilesDir = Join-Path $cfg.mt4.dataRoot "tester\files"
New-Item -ItemType Directory -Force -Path $testerFilesDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
if ([string]::IsNullOrWhiteSpace($ReportName)) {
    $ReportName = "backtest-$stamp"
}

$reportBaseName = [System.IO.Path]::GetFileName($ReportName)
$reportPath = Join-Path $reportsDir $reportBaseName
New-Item -ItemType Directory -Force -Path $reportPath | Out-Null
$reportFile = Join-Path $reportPath "StrategyTester.htm"
$iniPath = Join-Path $requestsDir "backtest-$stamp.ini"
$testSpreadValue = if ($Spread -eq "Current") { "0" } else { $Spread }

$lines = @(
    "; MT4 startup/test configuration",
    "Profile=robibacktest",
    "ExpertsEnable=true",
    "ExpertsDllImport=true",
    "ExpertsExpImport=true",
    "ExpertsTrades=true",
    "TestExpert=$Expert",
    "TestSymbol=$Symbol",
    "TestPeriod=$Period",
    "TestModel=$Model",
    "TestSpread=$testSpreadValue",
    "TestOptimization=false",
    "TestDateEnable=true",
    "TestFromDate=$FromDate",
    "TestToDate=$ToDate",
    "TestVisualEnable=false",
    "TestReport=$reportFile",
    "TestReplaceReport=true",
    "TestShutdownTerminal=$(([bool]$ShutdownTerminal.IsPresent).ToString().ToLower())"
)

$setFileForIni = $null
if (-not [string]::IsNullOrWhiteSpace($SetFile)) {
    $setCandidate = $SetFile
    if (-not [System.IO.Path]::IsPathRooted($setCandidate)) {
        $workspaceCandidate = Join-Path $workspacePresetsDir $setCandidate
        if (Test-Path $workspaceCandidate) {
            $setCandidate = $workspaceCandidate
        }
    }

    if (-not (Test-Path $setCandidate)) {
        throw "SetFile path '$SetFile' was not found. Checked workspace presets and absolute paths."
    }

    $setName = Split-Path $setCandidate -Leaf
    $presetName = $setName
    $expertBaseName = [System.IO.Path]::GetFileNameWithoutExtension($Expert)
    $defaultTesterSetName = "$expertBaseName.set"
    $destPaths = @(
        @{ Label = "MQL4\Presets"; Path = Join-Path $mt4PresetsDir $setName },
        @{ Label = "tester\files (variant)"; Path = Join-Path $testerFilesDir $setName }
    )
    $defaultTesterSetPath = Join-Path $testerFilesDir $defaultTesterSetName
    if (-not ($destPaths | Where-Object { $_.Path -eq $defaultTesterSetPath })) {
        $destPaths += @{ Label = "tester\files (default)"; Path = $defaultTesterSetPath }
    }

    $sourceFullPath = [System.IO.Path]::GetFullPath($setCandidate)
    $presetSourceFullPath = $sourceFullPath

    foreach ($dest in $destPaths) {
        $destFullPath = [System.IO.Path]::GetFullPath($dest.Path)
        if ($sourceFullPath -eq $destFullPath) {
            Write-Host "Preset already resides at $destFullPath"
            continue
        }

        $shouldCopy = $true
        if (Test-Path $dest.Path) {
            try {
                $sourceHash = Get-FileHash -Path $setCandidate -Algorithm SHA256
                $destHash = Get-FileHash -Path $dest.Path -Algorithm SHA256
                if ($sourceHash.Hash -eq $destHash.Hash) {
                    $shouldCopy = $false
                }
            } catch {
                Write-Warning "Failed to hash preset files: $($_.Exception.Message)"
            }
        }

        if ($shouldCopy) {
            try {
                Copy-Item -Path $setCandidate -Destination $dest.Path -Force
            } catch {
                Write-Warning "Unable to overwrite $($dest.Path) because it is locked. Proceeding with existing file."
                $shouldCopy = $false
            }
        }

        if (-not $shouldCopy -and (Test-Path $dest.Path)) {
            Write-Host "Reusing existing preset file at $($dest.Path)"
        }
    }

    Write-Host "Using preset $setName (source: $setCandidate)."
    foreach ($dest in $destPaths) {
        Write-Host "  -> $($dest.Path)"
    }

    $setInputs = Parse-SetFileInputs -Path $setCandidate
    if ($setInputs.Count -gt 0) {
        $testerIniPaths = @(
            (Join-Path $testerDir "$expertBaseName.ini"),
            (Join-Path $testerDir "$expertBaseName.ex4.ini"),
            (Join-Path $mt4TesterDir "$expertBaseName.ini"),
            (Join-Path $mt4TesterDir "$expertBaseName.ex4.ini")
        ) | Select-Object -Unique
        foreach ($testerIniPath in $testerIniPaths) {
            Update-TesterIniInputs -TesterIniPath $testerIniPath -SetValues $setInputs -SetName $setName
        }
    }

    $setFileForIni = "MQL4\\Presets\\$setName"
    $testerSetForIni = "tester\\files\\$setName"
}

if ($setFileForIni) {
    $lines += "SetFile=$setFileForIni"
    $lines += "ExpertParameters=$setFileForIni"
    $lines += "TestExpertParameters=$testerSetForIni"
}

Set-Content -Path $iniPath -Value $lines -Encoding ASCII

$metadata = [ordered]@{
    timestamp       = (Get-Date).ToString("s")
    iniPath         = (Resolve-Path $iniPath).Path
    reportName      = $reportBaseName
    reportPath      = $reportPath
    reportFile      = $reportFile
    expert          = $Expert
    symbol          = $Symbol
    period          = $Period
    fromDate        = $FromDate
    toDate          = $ToDate
    model           = $Model
    spread          = $Spread
    deposit         = $Deposit
    leverage        = $Leverage
    presetRequest   = $SetFile
    presetApplied   = $presetName
    presetSource    = $presetSourceFullPath
    setFileForIni   = $setFileForIni
    status          = "started"
}

$metadataPath = Join-Path $logsDir ("backtest-" + $stamp + "-metadata.json")
$metadata | ConvertTo-Json -Depth 3 | Set-Content -Path $metadataPath -Encoding UTF8
Write-Host "Metadata -> $metadataPath"

Write-Host "Starting MT4 backtest"
Write-Host "INI     : $iniPath"
Write-Host "Report  : $reportFile (folder: $reportPath)"

$terminalArgs = @($iniPath)

Start-Process -FilePath $terminal `
    -ArgumentList $terminalArgs `
    -WindowStyle Normal | Out-Null

Write-Host "MT4 started with data-folder profile. Monitor reports in $reportsDir and logs in $logsDir."
