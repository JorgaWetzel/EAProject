# NEXT.md

## Next Concrete Steps

1. Winner-Monetarisierung evaluieren: `ModifyOrderTP`/`TryExtendWinnerTakeProfit` und das RR>=2.3-TP-Upgrade anhand aktueller Tester-Events beobachten, um zu prüfen, welche Trades die Zusatz-Arbeitslogik erhalten und ob die geänderten Take-Profit-Levels halten.
2. Tester-/Backtest-Logs (insbesondere `tester/logs/20260318.log`) sowie der neue Report `reports/backtest-20260318-193413.*` parsergestützt auswerten, um die Telemetrie (barsSinceEntry, emaDelta, ATR ratio) sowie eventuelle neue Winner/Game-Logs systematisch zu erfassen.
3. Runner-/Tester-Workflow im Blick behalten: `scripts\ea-worker-loop.ps1` soll bei unverändertem Source weiterhin auf Runtime-Inspektion umschalten, `logs\ea-worker-loop.log` schreiben, eventuell fehlende Artefakte (reports, logs, state json) nachpflegen und `WORKLOG.md`/`PLAN.md` mit jedem echten Arbeitsschritt aktualisieren.
4. Alle neuen Erkenntnisse, Hypothesen und Blocker dokumentieren und nach jedem Fortschritt neue Git-Artefakte (Code, logs, reports) hinzufügen und committen.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
