# NEXT.md

## Next Concrete Steps

1. Partials im aktuellen Broker-/EA-Setup technisch pruefen: Lotstep, MinLot, Close-Teilmenge und moegliche Fehlerpfade fuer `OrderClose` sauber ableiten.
2. Danach entscheiden, ob ein Teilverkauf bei `RRStage2` sinnvoll direkt in `XAUUSD_RobiTrendEA.mq4` eingebaut werden soll oder bewusst verworfen wird.
3. Danach gezielt pruefen, ob der neue EMA-Failure-Exit zu frueh kappt oder Giveback sinnvoll reduziert.
4. Danach Session-/Zeitfilter fuer London und New York schaerfen.
5. Danach Reports/Logs aus `reports`, `mql4-logs` und `terminal-journal` gegen die neuen Exit-Regeln auswerten.
6. Ergebnisse, Blocker und naechste Hypothesen in `WORKLOG.md` und `PLAN.md` festhalten.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
