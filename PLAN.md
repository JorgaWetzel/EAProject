# PLAN.md

## Autonomer Arbeitsplan: XAUUSD_RobiTrendEA

### Aktiv

- [x] Exit-Logik von einfachem Break-even/Lock auf klar definierte R-Stufen mit nachvollziehbarem Trailing ausbauen.
- [x] Zusaetzlichen EMA-Failure-Exit gegen Giveback nach bereits angelaufenem Trade einbauen.
- [x] Pruefen, ob Partials im aktuellen EA- und Broker-Setup sinnvoll und technisch sauber machbar sind.
- [x] Entscheiden, ob Partials wegen haeufiger 0.01-Lot-Starts standardmaessig deaktiviert bleiben oder erst ab ausreichend grosser Ordergroesse aktiviert werden (Ergebnis: `AllowPartialClose=false`, Threshold = minLot * `PartialLotMultiplier`).
- [x] Gewinner-Monetarisierung verbessern: dynamische Take-Profit-Erweiterung nach starken RR-Stufen.
- [ ] Reale Logs und Reports systematisch gegen die jetzt tatsaechlich aktive EMA-Failure-Exit-Logik auswerten (Instrumentation fügt barsSinceEntry/emaDelta hinzu, neue Tester-Laufdaten fehlen noch).
- [x] Profil-/Chart-Anbindungsblocker der laufenden MT4-Instanz fuer `XAUUSD_RobiTrendEA` reproduzierbar pruefen und dokumentieren.
- [x] Broker-Mindestdistanz/Freeze-Level im SL-Management beruecksichtigen, nachdem reale Journal-Logs `Invalid S/L or T/P` bei Sell-Updates gezeigt haben.
- [x] Session-/Zeitfilter fuer London- und New-York-Phasen einschaerfen.
- [ ] Testworkflow weiter stabilisieren, damit neue Staende schneller verifiziert werden koennen.
- [x] Bear-Entry/Regime-Gate analysieren: `tester/logs/20260318.log` dokumentiert bei jeder `bearTrend=1`/`bearSignal=1` das "Volatility regime blocked trade"-Log mit ATR ratios zwischen 0.69 und 0.82, also unter dem bisherigen `MinATRRatioToBaseline`. Deshalb wurde eine separate `MinATRRatioToBaselineBear` (0.70) plus directionale Prüfung eingeführt, so dass Shorts bei moderater, aber noch nicht zu niedriger Volatilität jetzt zugelassen werden, während die Buy-Freigabe weiter bei 0.85 bleibt. Sobald neue Testerläufe den neuen Threshold bestätigen, ist der Bear-Entry-Blocker als aufgeklärt zu sehen.

### Letzte Erkenntnis

- `experts/XAUUSD_RobiTrendEA.mq4` nutzt jetzt echte RR-Stufen (`BreakEvenRR`, `RRStage2`, `RRStage3`, `TrailStartRR`) statt eines einzelnen Break-even-Schalters.
- Reale Journal-Eintraege zeigen weiterhin haeufige Starts mit 0.01 Lot; ein klassischer 50%-Partial waere dort ungueltig, weil Schliess- oder Restmenge unter `MODE_MINLOT` fallen.
- Deshalb wurden broker-saubere Helfer fuer Partial-Faehigkeit eingebaut (`IsLotStepAligned`, `CanPartialCloseLots`), aber noch kein aktiver Teilverkauf freigeschaltet.
- `AllowPartialClose` bleibt vorlaeufig `false`; der Threshold (`partialActivationLot`) ergibt sich aus `MODE_MINLOT * PartialLotMultiplier` und wird zusammen mit dem Allow-Flag in `OnInit()` geloggt. Sobald `terminal-journal.log` echte Orders oberhalb dieses Schwellenwerts zeigt, kann die Aktivierung erneut bewertet werden.
- Terminal-Journal `terminal-journal/20260318.log` zeigt zusaetzlich einen echten Brokerfehler beim Sell-SL-Update (`Invalid S/L or T/P` um 07:54:09); das SL-Management muss daher `MODE_STOPLEVEL` und `MODE_FREEZELEVEL` konservativer beruecksichtigen.
- Reports fehlen aktuell weiterhin (`reports` enthaelt 0 Dateien), und in `mql4-logs/20260318.log` liegen bislang keine `[RobiTrendEA]`-Debugzeilen fuer den neu gefixten EMA-Failure-Exit vor.
- Der frisch kompilierte `XAUUSD_RobiTrendEA.ex4` wird korrekt sowohl in `C:\EAProject\experts` als auch im echten MT4-Datenpfad `C:\Users\JorgaWetzel\AppData\Roaming\MetaQuotes\Terminal\A742C20D3CB9E226FCACC967FB1262C8\MQL4\Experts` aktualisiert (gleiche Dateigroesse und gleicher Zeitstempel nach Compile).
- `terminal-journal\20260318.log` zeigt aktuell jedoch keine `Expert XAUUSD_RobiTrendEA ... loaded successfully`-Zeile; sichtbar geladen sind stattdessen andere XAUUSD-EAs/Tools. Der Hauptblocker ist damit nicht mehr Deployment, sondern fehlende Chart-Anbindung bzw. fehlender Reload der laufenden MT4-Instanz.
- Zur naechsten Verifikation schreibt `experts/XAUUSD_RobiTrendEA.mq4` jetzt einen eindeutigen Build-Fingerprint (`build=2026-03-18_1502-live-verify`) in `OnInit()` und beim ersten neuen Bar. Sobald diese Zeile in `mql4-logs` oder `terminal-journal` auftaucht, kann die EMA-Failure-Exit-Logik gegen echte Laufzeitdaten bewertet werden.
- `scripts\Inspect-MT4ProfileEA.ps1` wurde repariert (StrictMode-sicher gegen Einzelobjekt-/Leerfall bei `.Count`) und liefert jetzt reproduzierbar denselben Blocker: aktives MT4-Profil `robibacktest` (`profiles\lastprofile.ini`) enthaelt genau ein Chart `profiles\robibacktest\chart01.chr`, aber keinen String-Hinweis auf `XAUUSD_RobiTrendEA`; gleichzeitig enthalten `terminal-journal\20260318.log` und `mql4-logs\20260318.log` weiterhin 0 Treffer fuer Expertname/Fingerprint.
- Zusaetzliche Rohanalyse zeigt jetzt eindeutig: `profiles\robibacktest\chart01.chr` referenziert zwar `symbol=XAUUSD`, laedt aber nur bestehende Indicator-/Tool-Stacks (`Smart Market Structure Concepts MT4_Update`, `Sync_Numb`, `Sync_Trend_Scanner` etc.) und weiterhin nicht `XAUUSD_RobiTrendEA`.
- `terminal-journal\20260318.log` bestaetigt dazu den aktuellen Live-Zustand nach Restart um `15:08`: auf `XAUUSD,M5` werden nur diese Indikatoren geladen, aber kein `Expert XAUUSD_RobiTrendEA ... loaded successfully`.
- Artefakte der Pruefung liegen unter `logs\profile-inspect-20260318-1510.log`, `logs\chart01-strings-20260318-1516.txt` und `logs\ea-attach-diagnosis-20260318-1518.md`.
- Naechste Entscheidung ist damit enger gefasst: nach erfolgreichem Tester-Run den Fokus von Chart-Anbindung auf Ergebnisverbesserung verlagern; wichtigste neue Hypothese ist aktuell die Buy-/Sell-Asymmetrie und das schwache Gewinn/Verlust-Verhaeltnis.
- 2026-03-18 19:34:13 Backtest `backtest-20260318-193413` gestartet, um die neuen EMA-Failure-Telemetriedaten (barsSinceEntry, emaDelta) zu sammeln und Short-Freigaben via `MinATRRatioToBaselineBear` zu prüfen.
- `experts/XAUUSD_RobiTrendEA.mq4` hat jetzt einen engeren Session-Gatekeeper: getrennte UTC-Fenster fuer London (`07-11`) und New York (`12-17`), Weekend-Block und Freitag-Cutoff ab `16` UTC. Damit werden tote Mittagsphasen und spaete Freitags-Entries standardmaessig unterdrueckt, ohne die bestehende Legacy-Sessionlogik komplett zu verlieren (`UseSplitSessionWindows` kann abgeschaltet werden).
- Das erweiterte Session-Debugging (`CurrentSessionLabel()`) liefert kuenftig in `mql4-logs` direkt den Ablehnungsgrund (`closed`, `weekend`, `friday-cutoff`) und macht reale Laufzeit-Auswertung nach manueller EA-Anbindung deutlich schneller.
- `scripts\ea-worker-loop.ps1` wurde jetzt gegen Compile-Spinning repariert: bei unveraendertem EA-Hash kompiliert der Runner nicht erneut, sondern ruft automatisch `scripts\Inspect-MT4ProfileEA.ps1` mit dem aktuellen `EA_BUILD_TAG` auf und protokolliert den Live-/Profilstatus in `logs\ea-worker-loop.log`.
- Der verifizierte Zweitlauf um `15:30:59-15:31:03` bestaetigt den neuen Workflow: kein Recompile, stattdessen automatische Profil-/Log-Pruefung mit demselben Befund (`robibacktest`, 0 Chart-Referenzen auf `XAUUSD_RobiTrendEA`, 0 Fingerprint-Treffer in `terminal-journal\20260318.log` und `mql4-logs\20260318.log`).

### Regeln

- Immer genau eine aktive Hauptaufgabe im Fokus halten.
- Nach jedem Fortschritt `WORKLOG.md` aktualisieren.
- Nach jedem abgeschlossenen Punkt `NEXT.md` sofort weiterschieben.
- Wenn ein Punkt blockiert ist, Ursache, Pfad und naechsten Versuch dokumentieren statt still stehen zu bleiben.
- Kein Punkt gilt als "bearbeitet", wenn nur erneut kompiliert wurde ohne neue inhaltliche Arbeit.
 `NEXT.md` sofort weiterschieben.
- Wenn ein Punkt blockiert ist, Ursache, Pfad und naechsten Versuch dokumentieren statt still stehen zu bleiben.
- Kein Punkt gilt als "bearbeitet", wenn nur erneut kompiliert wurde ohne neue inhaltliche Arbeit.
nn nur erneut kompiliert wurde ohne neue inhaltliche Arbeit.
 `NEXT.md` sofort weiterschieben.
- Wenn ein Punkt blockiert ist, Ursache, Pfad und naechsten Versuch dokumentieren statt still stehen zu bleiben.
- Kein Punkt gilt als "bearbeitet", wenn nur erneut kompiliert wurde ohne neue inhaltliche Arbeit.
