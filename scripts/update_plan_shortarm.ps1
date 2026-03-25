$path = 'C:\EAProject\PLAN.md'
$text = Get-Content $path -Raw
$start = $text.IndexOf('- [ ] Confirm the short-arm variant run actually loads')
if ($start -lt 0) {
    throw 'start not found'
}
$end = $text.IndexOf('`n`n### Letzte Erkenntnis', $start)
if ($end -lt 0) {
    throw 'end not found'
}
$new_block = @'
- [x] Ensure the short-arm variant preset is mirrored into both `MQL4\Presets` and the tester data folder and the generated INI writes `ExpertParameters`/`TestExpertParameters=tester\files\<name>` so the relaxed session/ATR/ADX bundle can actually load.
  - Status: `scripts/Invoke-MT4Backtest.ps1` now copies the requested set into `MQL4\Presets` and `tester\files`, logs every destination, and points the INI at the tester location.
  - Next step: rerun the short-arm variant via the updated runner, wait for the `Init complete` fingerprint to show `UseSplitSessionWindows=0` plus the relaxed ATR/ADX thresholds, and only then parse the resulting `reports/short-arm-variant-20260318-v7.*` and telemetry for sell activity.

'@
Set-Content -Path $path -Value ($text.Substring(0, $start) + $new_block + $text.Substring($end))
