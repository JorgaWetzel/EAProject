# NEXT.md

## Next Concrete Steps

1. Continue monitoring the `short-arm-variant-20260319-v5` run launched via `scripts/Invoke-MT4Backtest.ps1 -ReportName short-arm-variant-20260319-v5` (see `requests/backtest-20260319-022824.ini`) until `reports/short-arm-variant-20260319-v5.*` appear; verify the current `Init complete` fingerprint still shows the variant inputs (sessionUTC=1-23, MinATRRatioToBaselineBear=0.55, MinADXTrendStrengthBear=18, bearATRRelax=0.20) while the tail entries (e.g., `tester/logs/20260319.log:28722`‑`28741`) keep recording `ADX filter blocked trade. ADX=15.76, min=18.00`, so the ADX gate still prevents additional short signals despite the relaxed session window.
2. After the run ends and the report files exist, execute `scripts/Parse-MT4Report.ps1` on `reports/short-arm-variant-20260319-v5.htm`, capture barsSinceEntry/emaDelta/ATR ratio/ADX telemetry, update `reports/ShortArmHypothesis.md` and `WORKLOG.md`, and assess whether the new statistics show true short activity or if the ADX filter still chokes the entries.
3. If the telemetry still shows the ADX filter blocking at ADX≈15.7 despite `MinADXTrendStrengthBear=16`, prepare the follow-up variant (e.g., `MinADXTrendStrengthBear≈15` or an ADX relaxation) and include that rerun in the next validation wave, documenting the preset/INI paths so the next `reports/short-arm-variant-*.htm` can be compared immediately.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den nächsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
