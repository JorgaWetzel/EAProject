# NEXT.md

## Next Concrete Steps

1. Tester-/Backtest-Logs (insbesondere `tester/logs/20260318.log`) sowie der neue Report `reports/backtest-20260318-193413.*` parsergestützt auswerten, um die Telemetrie (barsSinceEntry, emaDelta, ATR ratio) sowie eventuelle weitere Winner-/Signal-Logs automatisch zu erfassen.
2. Runner-/Tester-Workflow im Blick behalten: `scripts\ea-worker-loop.ps1` soll bei unverändertem Source weiterhin auf Runtime-Inspektion umschalten, `logs\ea-worker-loop.log` aktualisieren und fehlende Artefakte (reports, logs, state json) nachführen.
3. Weitere Erkenntnisse, Hypothesen und Blocker dokumentieren sowie neue Artefakte (Code, Logs, Reports) committen, damit jeder Heartbeat echten Fortschritt erzeugt.
4. Falls die Log-Auswertung keine neuen Erkenntnisse bringt: weiteren Backtest oder gezielte Log-Abfragen vorbereiten, um EMA-Failure- und Winner-Erweiterungen in einem anderen Marktfenster zu prüfen.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
