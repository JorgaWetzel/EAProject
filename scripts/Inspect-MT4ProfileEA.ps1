param(
    [string]$DataRoot = "C:\Users\JorgaWetzel\AppData\Roaming\MetaQuotes\Terminal\A742C20D3CB9E226FCACC967FB1262C8",
    [string]$ProjectRoot = "C:\EAProject",
    [string]$ExpertName = "XAUUSD_RobiTrendEA",
    [string]$BuildTag = "2026-03-18_1502-live-verify",
    [int]$JournalTail = 400,
    [int]$MqlLogTail = 400
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Get-PrintableStrings {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,
        [int]$MinLength = 4
    )

    $bytes = [System.IO.File]::ReadAllBytes($Path)
    $text = [System.Text.Encoding]::ASCII.GetString($bytes)
    return [regex]::Matches($text, "[ -~]{$MinLength,}") | ForEach-Object { $_.Value }
}

function Get-TailLines {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Path,
        [int]$Tail = 200
    )

    if (-not (Test-Path $Path)) {
        return @()
    }

    return Get-Content -Path $Path -Tail $Tail
}

$profilesRoot = Join-Path $DataRoot 'profiles'
$lastProfilePath = Join-Path $profilesRoot 'lastprofile.ini'
if (-not (Test-Path $lastProfilePath)) {
    throw "lastprofile.ini fehlt: $lastProfilePath"
}

$activeProfile = (Get-Content -Path $lastProfilePath -ErrorAction Stop | Select-Object -First 1).Trim()
if ([string]::IsNullOrWhiteSpace($activeProfile)) {
    throw "lastprofile.ini ist leer: $lastProfilePath"
}

$activeProfileDir = Join-Path $profilesRoot $activeProfile
if (-not (Test-Path $activeProfileDir)) {
    throw "Aktives Profilverzeichnis fehlt: $activeProfileDir"
}

$chartFiles = @(Get-ChildItem -Path $activeProfileDir -File | Where-Object { $_.Extension -ieq '.chr' } | Sort-Object Name)
$chartResults = @(
foreach ($chartFile in $chartFiles) {
    $strings = Get-PrintableStrings -Path $chartFile.FullName
    $uniqueStrings = $strings | Select-Object -Unique
    $expertHit = $uniqueStrings | Where-Object { $_ -match [regex]::Escape($ExpertName) }
    $symbolHints = $uniqueStrings | Where-Object { $_ -match 'symbol=' -or $_ -match 'name=' } | Select-Object -First 20

    [pscustomobject]@{
        ChartFile = $chartFile.FullName
        HasExpertReference = [bool]($expertHit)
        ExpertReference = if ($expertHit) { ($expertHit -join '; ') } else { '' }
        SymbolHints = ($symbolHints -join ' | ')
    }
}
)

$today = Get-Date -Format 'yyyyMMdd'
$terminalJournalPath = Join-Path $ProjectRoot ("terminal-journal\{0}.log" -f $today)
$mql4LogPath = Join-Path $ProjectRoot ("mql4-logs\{0}.log" -f $today)

$journalTailLines = Get-TailLines -Path $terminalJournalPath -Tail $JournalTail
$mqlTailLines = Get-TailLines -Path $mql4LogPath -Tail $MqlLogTail

$journalHits = $journalTailLines | Where-Object {
    $_ -match [regex]::Escape($ExpertName) -or $_ -match [regex]::Escape($BuildTag)
}
$mqlHits = $mqlTailLines | Where-Object {
    $_ -match [regex]::Escape($ExpertName) -or $_ -match [regex]::Escape($BuildTag) -or $_ -match '\[RobiTrendEA\]'
}

$chartExpertRefs = @($chartResults | Where-Object { $_.HasExpertReference })
$chartFileCount = (@($chartFiles) | Measure-Object).Count
$chartExpertRefCount = (@($chartExpertRefs) | Measure-Object).Count
$journalHitCount = (@($journalHits) | Measure-Object).Count
$mqlHitCount = (@($mqlHits) | Measure-Object).Count

$summary = [pscustomobject]@{
    ActiveProfile = $activeProfile
    ActiveProfileDir = $activeProfileDir
    ChartCount = $chartFileCount
    AnyChartReferencesExpert = [bool]($chartExpertRefCount)
    TerminalJournalPath = $terminalJournalPath
    TerminalJournalHitCount = $journalHitCount
    Mql4LogPath = $mql4LogPath
    Mql4LogHitCount = $mqlHitCount
    BlockerAssessment = if ($chartExpertRefCount -eq 0 -and $journalHitCount -eq 0 -and $mqlHitCount -eq 0) {
        'EA is not referenced by the active chart profile and no runtime fingerprint is visible in current logs.'
    }
    elseif ($chartExpertRefCount -eq 0) {
        'No expert reference found in the active chart profile.'
    }
    else {
        'Expert reference or runtime traces detected; inspect details below.'
    }
}

Write-Host '=== MT4 PROFILE EA INSPECTION ==='
$summary | Format-List | Out-String | Write-Host

Write-Host '=== ACTIVE CHART FILES ==='
if ((@($chartResults) | Measure-Object).Count -eq 0) {
    Write-Host 'No .chr files found in active profile.'
}
else {
    $chartResults | Format-Table -AutoSize | Out-String | Write-Host
}

Write-Host '=== TERMINAL JOURNAL HITS ==='
if ((@($journalHits) | Measure-Object).Count -eq 0) {
    Write-Host 'No journal hits for expert/build tag.'
}
else {
    $journalHits | ForEach-Object { Write-Host $_ }
}

Write-Host '=== MQL4 LOG HITS ==='
if ((@($mqlHits) | Measure-Object).Count -eq 0) {
    Write-Host 'No MQL4 log hits for expert/build tag/debug marker.'
}
else {
    $mqlHits | ForEach-Object { Write-Host $_ }
}
