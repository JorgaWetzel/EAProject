# NEXT.md

## Next Concrete Steps

1. Runner-/Tester-Workflow stabil halten: sicherstellen, dass `scripts\ea-worker-loop.ps1` bei unverändertem Source auf Runtime-Diagnose umschaltet, `logs\ea-worker-loop.log`/`logs\ea-worker-state.json` aktualisiert und Build-/Partial-/Winner-Logs dokumentiert werden.
2. Haufige Tester-Logs trichterartig mit dem Parser/Regex auswerten (`tester/logs/20260318.log`), damit die Telemetrie (barsSinceEntry, emaDelta, ATR ratio, Winner TP extension, Session-State) automatisch klassifiziert und mit Trade IDs verknüpft wird.
3. Auf neue Backtest-Reports (insbesondere `reports/backtest-20260318-204323.*`) warten und bei Eingang erneut `scripts/Parse-MT4Report.ps1` starten, um die Kennzahlen zu aktualisieren.
4. Erkenntnisse, Telemetrie-Beobachtungen und Hypothesen rigoros in `WORKLOG.md`/`PLAN.md` dokumentieren und bei echten Änderungen neue Artefakte committen.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
