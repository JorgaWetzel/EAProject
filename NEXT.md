# NEXT.md

## Next Concrete Steps

1. Monitor the short-arm variant run artifacts: wait for `reports/short-arm-variant-20260319.*` and the matching lines in `tester/logs/20260319.log` to finally show the relaxed fingerprint (`UseSplitSessionWindows=0`, `AvoidFridayLateSession=0`, `MinATRRatioToBaselineBear=0.55`, `MinADXTrendStrength=18`, `bearATRRelax=0.20`, variant EMA-Failure inputs). Until that fingerprint appears, any parsed telemetry reflects the legacy bundle, so hold off on parsing.  
2. Once the variant fingerprint is confirmed, run `scripts/Parse-MT4Report.ps1` on the new report, capture telemetries (barsSinceEntry, emaDelta, ATR ratio, Winner TP extension, Sell logs) and document them in `reports/ShortArmHypothesis.md` plus `WORKLOG.md`.  
3. After the short-arm variant path is finally unblocked, continue the broader validation/backtest study (`XAUUSD_RobiTrendEA_validation_2024_2025`, winner monetization, EMA-Failure checks) to keep making tangible progress.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
