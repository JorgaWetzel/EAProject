param(
    [Parameter(Mandatory = $true)]
    [string]$ReportPath,

    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ReportPath)) {
    throw "Report not found: $ReportPath"
}

$html = Get-Content $ReportPath -Raw -Encoding Default

function Get-CellTexts {
    param(
        [string]$Html
    )

    $pattern = "<td[^>]*>(.*?)</td>"
    $options = [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::Singleline
    $matches = [regex]::Matches($Html, $pattern, $options)
    $cells = [System.Collections.Generic.List[string]]::new()

    foreach ($match in $matches) {
        $value = [regex]::Replace($match.Groups[1].Value, "<.*?>", "")
        $value = $value.Replace("&nbsp;", " ").Trim()
        $cells.Add($value)
    }

    return $cells.ToArray()
}

$cellTexts = Get-CellTexts -Html $html

function Normalize-Label {
    param([string]$Text)

    if ([string]::IsNullOrWhiteSpace($Text)) { return "" }
    $t = $Text.ToLowerInvariant()
    $t = $t.Replace("ä","a").Replace("ö","o").Replace("ü","u").Replace("ß","ss")
    $t = $t.Replace("�","a")
    $t = [regex]::Replace($t, "\s+", " ").Trim()
    return $t
}

function Get-MetricValue {
    param(
        [string[]]$Labels,
        [string[]]$CellTexts
    )

    $normalizedLabels = $Labels | ForEach-Object { Normalize-Label $_ }

    for ($i = 0; $i -lt $CellTexts.Length - 1; $i++) {
        $cell = $CellTexts[$i]
        if ([string]::IsNullOrWhiteSpace($cell)) { continue }

        $normalizedCell = Normalize-Label $cell
        foreach ($label in $normalizedLabels) {
            if ([string]::IsNullOrWhiteSpace($label)) { continue }
            if ($normalizedCell.Contains($label)) {
                $value = $CellTexts[$i + 1]
                if (-not [string]::IsNullOrWhiteSpace($value)) {
                    return $value
                }
            }
        }
    }

    return $null
}

function Get-ExpertFromReportHeader {
    param(
        [string]$Html
    )

    $pattern = "<div[^>]*font:\s*16pt[^>]*><b>([^<]+)</b></div>"
    $match = [regex]::Match($Html, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::Singleline)
    if ($match.Success) {
        return $match.Groups[1].Value.Trim()
    }
    return $null
}

$expertValue = Get-MetricValue -Labels @("Expert Advisor", "Expert") -CellTexts $cellTexts
if (-not $expertValue) {
    $expertValue = Get-ExpertFromReportHeader -Html $html
}

$result = [ordered]@{
    report = (Resolve-Path $ReportPath).Path
    parsedAt = (Get-Date).ToString("s")
    expert = $expertValue
    symbol = Get-MetricValue -Labels @("Symbol") -CellTexts $cellTexts
    period = Get-MetricValue -Labels @("Period", "Periode") -CellTexts $cellTexts
    model = Get-MetricValue -Labels @("Model", "Modell") -CellTexts $cellTexts
    totalNetProfit = Get-MetricValue -Labels @("Total net profit", "Nettoprofit gesamt", "Nettoprofit") -CellTexts $cellTexts
    grossProfit = Get-MetricValue -Labels @("Gross profit", "Bruttoprofit") -CellTexts $cellTexts
    grossLoss = Get-MetricValue -Labels @("Gross loss", "Bruttoverlust") -CellTexts $cellTexts
    profitFactor = Get-MetricValue -Labels @("Profit factor", "Profitfaktor") -CellTexts $cellTexts
    expectedPayoff = Get-MetricValue -Labels @("Expected payoff", "Erwartetes Ergebnis") -CellTexts $cellTexts
    absoluteDrawdown = Get-MetricValue -Labels @("Absolute drawdown", "Absoluter Rückgang", "Absoluter R", "Absolute R") -CellTexts $cellTexts
    maximalDrawdown = Get-MetricValue -Labels @("Maximal drawdown", "Maximaler Rückgang", "Maximaler R") -CellTexts $cellTexts
    relativeDrawdown = Get-MetricValue -Labels @("Relative drawdown", "Relativer Rückgang", "Relativer R") -CellTexts $cellTexts
    totalTrades = Get-MetricValue -Labels @("Total trades", "Anzahl an Trades") -CellTexts $cellTexts
    shortPositionsWon = Get-MetricValue -Labels @("Short positions (won %)", "Sell-Positionen (davon gewonnen %)") -CellTexts $cellTexts
    longPositionsWon = Get-MetricValue -Labels @("Long positions (won %)", "Buy-Positionen (davon gewonnen %)") -CellTexts $cellTexts
    profitTrades = Get-MetricValue -Labels @("Profit trades (% of total)", "Gewonne Trades (in % von Gesamt)") -CellTexts $cellTexts
    lossTrades = Get-MetricValue -Labels @("Loss trades (% of total)", "Verlorene Trades (in % von Gesamt)") -CellTexts $cellTexts
    largestProfitTrade = Get-MetricValue -Labels @("Largest profit trade", "Gewinntrade") -CellTexts $cellTexts
    largestLossTrade = Get-MetricValue -Labels @("Largest loss trade", "Verlusttrade") -CellTexts $cellTexts
    consecutiveWins = Get-MetricValue -Labels @("Maximum consecutive wins", "Gewinntrades in Folge (Profit in Geld)") -CellTexts $cellTexts
    consecutiveLosses = Get-MetricValue -Labels @("Maximum consecutive losses", "Verlusttrades in Folge (Verlust in Geld)") -CellTexts $cellTexts
}

$json = $result | ConvertTo-Json -Depth 3

if ([string]::IsNullOrWhiteSpace($OutputPath)) {
    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($ReportPath)
    $dir = Split-Path $ReportPath -Parent
    $OutputPath = Join-Path $dir ($baseName + ".summary.json")
}

Set-Content -Path $OutputPath -Value $json -Encoding UTF8
Write-Host "Parsed report -> $OutputPath"
Write-Output $json
