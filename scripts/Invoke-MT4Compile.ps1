param(
    [Parameter(Mandatory = $true)]
    [string]$Source,

    [string]$Workspace = "C:\EAProject"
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
$metaeditor = $cfg.mt4.metaeditorExe
$logsDir = $cfg.paths.logs

if (-not (Test-Path $metaeditor)) {
    throw "MetaEditor not found at $metaeditor"
}

$fullSource = (Resolve-Path $Source).Path
if (-not (Test-Path $fullSource)) {
    throw "Source not found: $Source"
}

New-Item -ItemType Directory -Force -Path $logsDir | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$logFile = Join-Path $logsDir "compile-$stamp.log"

Write-Host "Compiling: $fullSource"
Write-Host "Log file : $logFile"

$proc = Start-Process -FilePath $metaeditor `
    -ArgumentList "/compile:$fullSource", "/log:$logFile" `
    -PassThru -Wait -WindowStyle Hidden

$logText = ""
if (Test-Path $logFile) {
    $logText = Get-Content $logFile -Raw -Encoding Unicode
    Write-Output $logText
}

$compileSucceeded = $false
if ($logText -match "Result:\s*0\s+errors?,\s*0\s+warnings?") {
    $compileSucceeded = $true
}
elseif (Test-Path ([System.IO.Path]::ChangeExtension($fullSource, ".ex4"))) {
    $compileSucceeded = $true
}

if (-not $compileSucceeded) {
    throw "MetaEditor compile did not report success. ExitCode=$($proc.ExitCode) Log=$logFile"
}

Write-Host "Compile finished successfully."
