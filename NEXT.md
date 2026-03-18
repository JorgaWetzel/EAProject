# NEXT.md

## Next Concrete Steps

1. Laufenden Validierungs-Backtest `XAUUSD_RobiTrendEA_validation_2024_2025` abschliessen lassen und Report/Tester-Log sofort auswerten.
2. Danach Bear-Entry-/Trendpfad gezielt gegen die Reports pruefen: warum entstehen bisher 0 Sell-Trades.
3. Danach Gewinner-Monetarisierung verbessern: durchschnittlicher Gewinn liegt unter durchschnittlichem Verlust, also Exit-/TP-/Lock-Logik fuer Gewinner nachziehen.
4. Danach entscheiden, ob der EMA-Failure-Exit zu frueh kappt oder Giveback sinnvoll reduziert.
5. Danach ueber Partials nur ab ausreichend grosser Ordergroesse entscheiden und erst dann ggf. `OrderClose`-Schutzlogik bei `RRStage2` aktivieren.
6. Weitere Reports/Logs aus `reports`, `tester\logs`, `mql4-logs` und `terminal-journal` systematisch mit dem Parser abgleichen.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
