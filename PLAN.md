# PLAN.md

## Autonomer Arbeitsplan: XAUUSD_RobiTrendEA

### Aktiv

- [x] Exit-Logik von einfachem Break-even/Lock auf klar definierte R-Stufen mit nachvollziehbarem Trailing ausbauen.
- [x] Zusaetzlichen EMA-Failure-Exit gegen Giveback nach bereits angelaufenem Trade einbauen.
- [x] Pruefen, ob Partials im aktuellen EA- und Broker-Setup sinnvoll und technisch sauber machbar sind.
- [ ] Entscheiden, ob Partials wegen haeufiger 0.01-Lot-Starts standardmaessig deaktiviert bleiben oder erst ab ausreichend grosser Ordergroesse aktiviert werden.
- [ ] Session-/Zeitfilter fuer London- und New-York-Phasen einschaerfen.
- [ ] Reale Logs und Reports systematisch gegen die veraenderte Exit-/Filterlogik auswerten.
- [ ] Testworkflow weiter stabilisieren, damit neue Staende schneller verifiziert werden koennen.

### Letzte Erkenntnis

- `experts/XAUUSD_RobiTrendEA.mq4` nutzt jetzt echte RR-Stufen (`BreakEvenRR`, `RRStage2`, `RRStage3`, `TrailStartRR`) statt eines einzelnen Break-even-Schalters.
- Reale Journal-Eintraege zeigen weiterhin haeufige Starts mit 0.01 Lot; ein klassischer 50%-Partial waere dort ungueltig, weil Schliess- oder Restmenge unter `MODE_MINLOT` fallen.
- Deshalb wurden broker-saubere Helfer fuer Partial-Faehigkeit eingebaut (`IsLotStepAligned`, `CanPartialCloseLots`), aber noch kein aktiver Teilverkauf freigeschaltet.
- Naechste Entscheidung: Partials bewusst an Mindestgroessen koppeln oder im aktuellen Setup verwerfen.

### Regeln

- Immer genau eine aktive Hauptaufgabe im Fokus halten.
- Nach jedem Fortschritt `WORKLOG.md` aktualisieren.
- Nach jedem abgeschlossenen Punkt `NEXT.md` sofort weiterschieben.
- Wenn ein Punkt blockiert ist, Ursache, Pfad und naechsten Versuch dokumentieren statt still stehen zu bleiben.
- Kein Punkt gilt als "bearbeitet", wenn nur erneut kompiliert wurde ohne neue inhaltliche Arbeit.
