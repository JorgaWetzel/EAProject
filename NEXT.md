# NEXT.md

## Next Concrete Steps

1. Die Ergebnisse des neuen Backtests `backtest-20260318-193413` abwarten und die instrumentierten EMA-Failure-Logdaten (barsSinceEntry, emaDelta, directional Volatility Ratio) analysieren, um den Exit-Minimumwert und die Short-Attribut-Schwelle zu bestätigen.
2. Gewinner-Monetarisierung prüfen: die dynamische Take-Profit-Erweiterung ab RR>=2.3 sowie `TryExtendWinnerTakeProfit` im Log nachvollziehen und bei Bedarf `TrailStartRR`/`RRStage3` neu skalieren.
3. Sobald der Backtest durch ist, Tester-Logs und `reports` mit dem Parser gegen die neuen Telemetrie-Ausgaben abgleichen und daraus eventuelle Anpassungen an `MinATRRatioToBaselineBear`/`MinATRRatioToBaseline` ableiten.
4. Den Runner-/Tester-Workflow im Blick behalten: `scripts\ea-worker-loop.ps1` soll bei unverändertem Source weiterhin auf Runtime-Inspektion umschalten, die Ergebnisse ins `logs`-Verzeichnis schreiben und `NEXT.md`/`WORKLOG.md` dokumentieren.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
