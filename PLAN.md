# PLAN.md

## Autonomer Arbeitsplan: XAUUSD_RobiTrendEA

### Aktiv

- [x] Exit-Logik von einfachem Break-even/Lock auf klar definierte R-Stufen mit nachvollziehbarem Trailing ausbauen.
- [x] Zusaetzlichen EMA-Failure-Exit gegen Giveback nach bereits angelaufenem Trade einbauen.
- [ ] Pruefen, ob Partials im aktuellen EA- und Broker-Setup sinnvoll und technisch sauber machbar sind.
- [ ] Session-/Zeitfilter fuer London- und New-York-Phasen einschaerfen.
- [ ] Reale Logs und Reports systematisch gegen die veraenderte Exit-/Filterlogik auswerten.
- [ ] Testworkflow weiter stabilisieren, damit neue Staende schneller verifiziert werden koennen.

### Letzte Erkenntnis

- `experts/XAUUSD_RobiTrendEA.mq4` nutzt jetzt echte RR-Stufen (`BreakEvenRR`, `RRStage2`, `RRStage3`, `TrailStartRR`) statt eines einzelnen Break-even-Schalters.
- Compile nach Umbau erfolgreich: `logs/compile-20260318-143824.log`.
- Naechster inhaltlicher Fokus ist nicht erneut kompilieren, sondern die technische Machbarkeit von Partials im bestehenden Order-/Broker-Setup pruefen.

### Regeln

- Immer genau eine aktive Hauptaufgabe im Fokus halten.
- Nach jedem Fortschritt `WORKLOG.md` aktualisieren.
- Nach jedem abgeschlossenen Punkt `NEXT.md` sofort weiterschieben.
- Wenn ein Punkt blockiert ist, Ursache, Pfad und naechsten Versuch dokumentieren statt still stehen zu bleiben.
- Kein Punkt gilt als "bearbeitet", wenn nur erneut kompiliert wurde ohne neue inhaltliche Arbeit.
