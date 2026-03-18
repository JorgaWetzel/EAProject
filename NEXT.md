# NEXT.md

## Next Concrete Steps

1. Entscheiden, ob Partials im aktuellen Setup nur ab ausreichend grosser Ordergroesse aktiviert werden oder bewusst deaktiviert bleiben.
2. Falls Aktivierung sinnvoll ist: saubere Mindestgroessen- und `OrderClose`-Schutzlogik bei `RRStage2` einbauen.
3. Danach gezielt pruefen, ob der neue EMA-Failure-Exit zu frueh kappt oder Giveback sinnvoll reduziert.
4. Danach Session-/Zeitfilter fuer London und New York schaerfen.
5. Danach Reports/Logs aus `reports`, `mql4-logs` und `terminal-journal` gegen die neuen Exit-Regeln auswerten.
6. Ergebnisse, Blocker und naechste Hypothesen in `WORKLOG.md` und `PLAN.md` festhalten.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
