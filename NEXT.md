# NEXT.md

## Next Concrete Steps

1. Runner-/Tester-Workflow im Blick behalten: sicherstellen, dass `scripts\ea-worker-loop.ps1` bei unverändertem Source auf Runtime-Inspektion umschaltet, `logs\ea-worker-loop.log` aktualisiert und alle Beobachtungen (Build-Fingerprint, Partial/TP-Logs) sauber erfasst werden.
2. Tester-/Backtest-Logs (insbesondere `tester/logs/20260318.log` sowie `reports/backtest-20260318-193413.*`, sobald vorhanden) parsergestützt auswerten, um Telemetriefelder (barsSinceEntry, emaDelta, ATR ratio, Winner TP extension) zuverlässig zu extrahieren und mit konkreten Trades zu verknüpfen.
3. Ergebnisse, neue Hypothesen und aufgetretene Blocker dokumentieren; bei jeder echten Erkenntnis passende Artefakte (Code, Logs, Reports) committen, damit Heartbeats echten Fortschritt liefern.
4. Wenn die automatisierte Auswertung derzeit noch keine Treffer liefert, einen weiteren Backtest oder gezielte Log-Abfragen aufsetzen, um EMA-Failure- und Winner-Erweiterungen unter anderen Marktbedingungen zu testen.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
