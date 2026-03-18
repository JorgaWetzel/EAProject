param(
    [Parameter(Mandatory = $true)]
    [string]$ReportPath,

    [string]$OutputPath = ""
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $ReportPath)) {
    throw "Report not found: $ReportPath"
}

$html = Get-Content $ReportPath -Raw

function Get-MetricValue {
    param(
        [string]$Html,
        [string[]]$Labels
    )

    foreach ($label in $Labels) {
        $pattern = [regex]::Escape($label) + "</td>\s*<td[^>]*>(.*?)</td>"
        $match = [regex]::Match($Html, $pattern, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase -bor [System.Text.RegularExpressions.RegexOptions]::Singleline)
        if ($match.Success) {
            $value = $match.Groups[1].Value
            $value = [regex]::Replace($value, "<.*?>", "")
            $value = $value.Replace("&nbsp;", " ").Trim()
            if ($value) { return $value }
        }
    }
    return $null
}

$result = [ordered]@{
    report = (Resolve-Path $ReportPath).Path
    parsedAt = (Get-Date).ToString("s")
    expert = Get-MetricValue -Html $html -Labels @("Expert Advisor", "Expert")
    symbol = Get-MetricValue -Html $html -Labels @("Symbol")
    period = Get-MetricValue -Html $html -Labels @("Period")
    model = Get-MetricValue -Html $html -Labels @("Model")
    totalNetProfit = Get-MetricValue -Html $html -Labels @("Total net profit")
    grossProfit = Get-MetricValue -Html $html -Labels @("Gross profit")
    grossLoss = Get-MetricValue -Html $html -Labels @("Gross loss")
    profitFactor = Get-MetricValue -Html $html -Labels @("Profit factor")
    expectedPayoff = Get-MetricValue -Html $html -Labels @("Expected payoff")
    absoluteDrawdown = Get-MetricValue -Html $html -Labels @("Absolute drawdown")
    maximalDrawdown = Get-MetricValue -Html $html -Labels @("Maximal drawdown")
    relativeDrawdown = Get-MetricValue -Html $html -Labels @("Relative drawdown")
    totalTrades = Get-MetricValue -Html $html -Labels @("Total trades")
    shortPositionsWon = Get-MetricValue -Html $html -Labels @("Short positions (won %)")
    longPositionsWon = Get-MetricValue -Html $html -Labels @("Long positions (won %)")
    profitTrades = Get-MetricValue -Html $html -Labels @("Profit trades (% of total)")
    lossTrades = Get-MetricValue -Html $html -Labels @("Loss trades (% of total)")
    largestProfitTrade = Get-MetricValue -Html $html -Labels @("Largest profit trade")
    largestLossTrade = Get-MetricValue -Html $html -Labels @("Largest loss trade")
    consecutiveWins = Get-MetricValue -Html $html -Labels @("Maximum consecutive wins")
    consecutiveLosses = Get-MetricValue -Html $html -Labels @("Maximum consecutive losses")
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
