# NEXT.md

## Next Concrete Steps

1. Bear-Entry-/Trendpfad gezielt gegen den echten Q1-2025-Report pruefen: warum wurden 0 Sell-Trades erzeugt, obwohl die Strategie symmetrisch gedacht ist.
2. Danach Gewinner-Monetarisierung verbessern: durchschnittlicher Gewinn (5.44) liegt unter durchschnittlichem Verlust (-7.41), also Exit-/TP-/Lock-Logik fuer Gewinner nachziehen.
3. Danach entscheiden, ob der EMA-Failure-Exit zu frueh kappt oder Giveback sinnvoll reduziert.
4. Danach ueber Partials nur ab ausreichend grosser Ordergroesse entscheiden und erst dann ggf. `OrderClose`-Schutzlogik bei `RRStage2` aktivieren.
5. Danach anhand echter Laufzeitdaten pruefen, ob das London-/New-York-Fenster weiter enger oder symbol-/wochentagsspezifisch werden muss.
6. Weitere Reports/Logs aus `reports`, `tester\logs`, `mql4-logs` und `terminal-journal` systematisch mit dem Parser abgleichen.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
