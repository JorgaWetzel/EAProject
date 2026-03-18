# NEXT.md

## Next Concrete Steps

1. Gewinner-Monetarisierung verbessern: durchschnittlicher Gewinn (5.44) liegt unter durchschnittlichem Verlust (-7.41), also Exit-/TP-/Lock-Logik fuer Gewinner nachziehen.
2. Danach entscheiden, ob der EMA-Failure-Exit zu frueh kappt oder Giveback sinnvoll reduziert.
3. Danach ueber Partials nur ab ausreichend grosser Ordergroesse entscheiden und erst dann ggf. `OrderClose`-Schutzlogik bei `RRStage2` aktivieren.
4. Danach anhand echter Laufzeitdaten pruefen, ob das London-/New-York-Fenster weiter enger oder symbol-/wochentagsspezifisch werden muss.
5. Weitere Reports/Logs aus `reports`, `tester\logs`, `mql4-logs` und `terminal-journal` systematisch mit dem Parser abgleichen.

## Rule
Wenn ein Schritt abgeschlossen ist, diesen Eintrag sofort auf den naechsten konkreten Schritt aktualisieren statt auf den Nutzer zu warten.
