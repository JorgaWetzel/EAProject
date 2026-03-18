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

function Read-WorkspaceConfig {
    param([string]$WorkspacePath)
    $configPath = Join-Path $WorkspacePath "workspace.json"
    if (-not (Test-Path $configPath)) {
        throw "workspace.json not found at $configPath"
    }
    return Get-Content $configPath -Raw | ConvertFrom-Json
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

$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
if ([string]::IsNullOrWhiteSpace($ReportName)) {
    $ReportName = "backtest-$stamp"
}

$reportPath = Join-Path $reportsDir $ReportName
$iniPath = Join-Path $requestsDir "backtest-$stamp.ini"

$lines = @(
    "[TestConfiguration]",
    "Expert=$Expert",
    "Symbol=$Symbol",
    "Period=$Period",
    "Model=$Model",
    "Spread=$Spread",
    "FromDate=$FromDate",
    "ToDate=$ToDate",
    "Deposit=$Deposit",
    "Currency=$Currency",
    "Leverage=$Leverage",
    "Optimization=0",
    "Visual=0",
    "ReplaceReport=1",
    "ShutdownTerminal=$([int][bool]$ShutdownTerminal.IsPresent)",
    "Report=$reportPath"
)

if (-not [string]::IsNullOrWhiteSpace($SetFile)) {
    $lines += "ExpertParameters=$SetFile"
}

Set-Content -Path $iniPath -Value $lines -Encoding ASCII

Write-Host "Starting MT4 backtest"
Write-Host "INI     : $iniPath"
Write-Host "Report  : $reportPath"

$terminalArgs = @("/config:$iniPath")

Start-Process -FilePath $terminal `
    -ArgumentList $terminalArgs `
    -WindowStyle Normal | Out-Null

Write-Host "MT4 started with data-folder profile. Monitor reports in $reportsDir and logs in $logsDir."
