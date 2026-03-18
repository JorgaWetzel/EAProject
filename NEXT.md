# NEXT.md

## Next Concrete Steps

1. Auf neue Backtest-Reports (insbesondere `reports/backtest-20260318-204323.*`) warten und sobald sie fertig sind, `scripts/Parse-MT4Report.ps1` einsetzen, damit Telemetriefelder (barsSinceEntry, emaDelta, ATR ratio, Winner TP extension) automatisch extrahiert werden.
2. Laufende Tester-Logs (`tester/logs/20260318.log`) weiter beobachten: Telemetrie, Winner/Partial-Meldungen und Session-States erfassen und mit Parser/Log-Checks abgleichen.
3. Runner-/Tester-Workflow stabil halten: der Worker-Loop (`scripts\ea-worker-loop.ps1`) soll bei unverändertem Source auf Runtime-Diagnose umschalten, Artefakte (`logs\ea-worker-loop.log`, `logs\ea-worker-state.json`, Reports) pflegen und echte Ergebnisse liefern.
4. Erkenntnisse, Telemetrie-Beobachtungen und neue Hypothesen in `WORKLOG.md`/`PLAN.md` dokumentieren und im nächsten Commit festhalten.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
