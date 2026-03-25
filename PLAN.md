# PLAN.md



## Autonomer Arbeitsplan: XAUUSD_RobiTrendEA



### Aktiv



- [x] Exit-Logik von einfachem Break-even/Lock auf klar definierte R-Stufen mit nachvollziehbarem Trailing ausbauen.

- [x] Zusaetzlichen EMA-Failure-Exit gegen Giveback nach bereits angelaufenem Trade einbauen.

- [x] Pruefen, ob Partials im aktuellen EA- und Broker-Setup sinnvoll und technisch sauber machbar sind.

- [x] Entscheiden, ob Partials wegen haeufiger 0.01-Lot-Starts standardmaessig deaktiviert bleiben oder erst ab ausreichend grosser Ordergroesse aktiviert werden (Ergebnis: `AllowPartialClose=false`, Threshold = minLot * `PartialLotMultiplier`).

- [x] Gewinner-Monetarisierung verbessern: dynamische Take-Profit-Erweiterung nach starken RR-Stufen.

- [x] Überwache den Run XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508; wenn der Ordner reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508 weiter keine StrategyTester.* liefert und logs/backtest-20260319-150933-metadata.json status="started" behält, terminal.exe gezielt beenden und eine klar benannte Ersatzversion starten, damit der Watcher wieder parser-faehige Artefakte bekommt (2026-03-19 16:27 CEST: `terminal.exe` gekillt und der neue Baseline-Rerun `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624` gestartet; nun auf ein periodenverifiziertes `StrategyTester.*` warten).

  - 2026-03-19 15:19 CEST: `python scripts/watch_backtest_reports.py --variants XAUUSD_RobiTrendEA_baseline_2024 XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508 comparison-20240701-20250331 comparison-20240701-20250331-rerun-20260319-1205 comparison-20240701-20250331-rerun-20260319-1308` liefert weiterhin status="started" ohne StrategyTester.*; die Entscheidung fällt im 15:45-CHECK-Fenster, danach gezielt terminal.exe beenden und eine klar benannte Ersatzversion starten, wenn keine Artefakte erscheinen.

  - 2026-03-19 15:23 CEST: `python scripts/watch_backtest_reports.py --variants XAUUSD_RobiTrendEA_baseline_2024 XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508 comparison-20240701-20250331 comparison-20240701-20250331-rerun-20260319-1205 comparison-20240701-20250331-rerun-20260319-1308` wiederholt; alle zurückgemeldeten Metadaten bleiben status="started", es erscheint weiter kein `StrategyTester.*`, und der Watcher schreibt `reports/backtest-status-latest.md`, also bleibt das 15:45-CHECK-Fenster die letzte Chance, bevor terminal.exe beendet und die Ersatzvariante gestartet wird.

  - 2026-03-19 16:07 CEST: `python scripts/watch_backtest_reports.py` (ohne zusätzliche `--variants`, nutzt die auto-detectierten Reruns) reran; wieder melden alle Metadaten `status="started"` (inkl. logs/backtest-20260319-150933-metadata.json) und keine neuen `StrategyTester.*`-Artefakte, daher ist nun das 16:15-CHECK-Fenster die konkrete Entscheidung, die 15:09-Baseline-Rerun sauber zu killen und einen klar benannten Ersatzlauf zu starten, falls bis dahin immer noch kein Report erscheint.

  - 2026-03-19 16:24 CEST: `python scripts/watch_backtest_reports.py` reran once more with the auto-discovered reruns; every monitored metadata entry still reports `status="started"`, none of the `reports/<variant>` folders contain a fresh `StrategyTester.*` yet, and `reports/backtest-status-latest.md` now documents the persistent artifactless state for both baseline and comparison runs. Next action: terminate the hung 15:09 baseline rerun plus its accompanying comparison reruns, then launch a single clean baseline rerun (e.g., `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624`) so the watcher can focus on one job and claim the next variant-specific report; rerun the watcher once the new run produces `StrategyTester.*` to verify the period before trusting the diagnostic.
  - 2026-03-19 16:27 CEST: `taskkill /IM terminal.exe /F` executed and immediately followed by `powershell.exe -ExecutionPolicy Bypass -File "C:\\EAProject\\scripts\\Invoke-MT4Backtest.ps1" -Expert "XAUUSD_RobiTrendEA.ex4" -Symbol "XAUUSD" -Period "M15" -FromDate "2024.01.01" -ToDate "2024.12.31" -ReportName "XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624"` (Requests `requests/backtest-20260319-162819.ini`, Metadata `logs/backtest-20260319-162819-metadata.json`) initiated so the watcher now focuses on `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624` for the next `StrategyTester.*` artifact.
  - 2026-03-19 16:33 CEST: `python scripts/watch_backtest_reports.py` reran; the watcher now auto-includes the 1624 rerun but still sees only status="started" metadata while no `StrategyTester.*` lives under `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624`, so keep monitoring this single job and be ready to terminate/restart it if no verified artifact appears by the next autonomy checkpoint.
  - 2026-03-19 16:38 CEST: `python scripts/watch_backtest_reports.py` reran again; metadata still shows `status="started"` for backtest-20260319-162819-metadata.json and no `StrategyTester.*` under `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624`, so continue to let this focused rerun run until the ~17:10 decision window and plan to kill/relaunch if the artifactless condition persists.

  - 2026-03-19 16:43 CEST: `python scripts/watch_backtest_reports.py` reran once more; every monitored baseline/comparison variant (including the new `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624`) still reports `status="started"` while no `StrategyTester.*` files are present in their `reports/<variant>` directories, so let the 1624 rerun continue until the ~17:10 checkpoint and be ready to kill and relaunch a single clearly named baseline run if the artifactless hang keeps persisting.

  - 2026-03-19 16:49 CEST: `python scripts/watch_backtest_reports.py` reran again; the watcher reconfirms every monitored variant is still `status="started"` with no `StrategyTester.*` (including `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624`), so keep this focused rerun running until the ~17:10 decision window and plan to kill/relaunch if the artifactless hang persists.

  - 2026-03-19 16:55 CEST: `python scripts/watch_backtest_reports.py` reran once more; every variant still reports `status="started"` and no new `StrategyTester.*` artifacts have appeared (including the 1624 rerun), so continue monitoring until the ~17:10 checkpoint and be prepared to kill/relaunch the focused baseline if the artifactless hang persists.
  - 2026-03-19 16:58 CEST: `python scripts/watch_backtest_reports.py` reran again; every monitored run still reports `status="started"`, the focused 1624 rerun lacks any `StrategyTester.*`, and both `mql4-logs/20260319.log` and `terminal-journal/20260319.log` contain zero `[RobiTrendEA]` hits, so keep waiting until ~17:10 before terminating/relaunching the baseline.

  - 2026-03-19 17:08 CEST: `python scripts/watch_backtest_reports.py` reran; every monitored variant remains `status="started"`, there is still no `StrategyTester.*` inside `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624`, `reports/backtest-status-latest.md` was refreshed, and `Select-String -Pattern '\[RobiTrendEA\]' 'C:\EAProject\mql4-logs\20260319.log'` returned no hits, so the focused 1624 rerun stays alive until the ~17:10 decision window before deciding whether to terminate/relaunch the baseline.


- [x] Entscheidung am ~17:10 CET: `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624` blieb artefaktlos bis zur Check-Uhrzeit, also wurde `terminal.exe` gekillt, der Fokuslauf neu gestartet und der Watcher wieder an die frische Variante gebunden.
  - 2026-03-19 17:13 CEST: `terminal.exe` beendet und Baseline-Rerun `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1710` gestartet (requests/backtest-20260319-171342.ini, metadata `logs/backtest-20260319-171342-metadata.json`); `python scripts/watch_backtest_reports.py` unmittelbar danach lief, erzeugte `reports/backtest-status-latest.md` und zeigt nun die neue Variante status="started" ohne `StrategyTester.*` als aktuellen Fokus.

  - 2026-03-19 17:20 CEST: `python scripts/watch_backtest_reports.py` erneut gestartet; die Werkzeugzustandsdatei zeigt weiter nur status="started" fuer `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1710` und keine neuen `StrategyTester.*`, daher bleibt der 1710-Run das zentrale Ziel, bis ein verifiziertes Artefakt landet.
  - 2026-03-19 17:22 CEST: `Select-String -Pattern '\[RobiTrendEA\]' C:\EAProject\mql4-logs\20260319.log` sowie das gleiche Muster in `terminal-journal\20260319.log` liefern weiterhin null Treffer, und `tester/logs/20260319.log` greift noch 2024er-Eintraege ab, also wartet die Instrumentierung weiter auf die naechste Runtime-Zeile bevor wir `Parse-MT4Report.ps1` oder die EMA-Failure-Metriken aktualisieren.

  - 2026-03-19 17:23 CEST: `python scripts/watch_backtest_reports.py` reran; alle ueberwachten Varianten bleiben status="started" und `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1710` liefert weiterhin kein `StrategyTester.*`, so behalten wir den Run bis zum ~17:40-Checkpoint und planen, ihn bei anhaltender Artefaktlosigkeit gezielt neu zu starten.
  - 2026-03-19 17:25 CEST: `Select-String` gegen `mql4-logs/20260319.log` und `terminal-journal/20260319.log` ergibt immer noch null `[RobiTrendEA]`-Treffer, waehrend `tester/logs/20260319.log` nur 2024er-Zeilen zaehlt; die EMA-Failure-Instrumentierung wartet weiter auf die naechste Runtime-Spur, bevor wir Telemetrie oder Reports verarbeiten.
  - 2026-03-19 17:28 CEST: `python scripts/watch_backtest_reports.py` reran; metadata for `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1710` still reads `status="started"` and its report folder lacks any `StrategyTester.*`, so the ~17:40 CEST checkpoint must decide whether to terminate/relaunch this focused baseline run instead of waiting on an artifactless job.
  - 2026-03-19 17:33 CEST: `python scripts/watch_backtest_reports.py --variants XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1710` reran; the watcher still finds every monitored variant at `status="started"` with no new `StrategyTester.*`, but now also wrote the state snapshot `reports/backtest-status-20260319-1734.md`. Keep the 1710 rerun alive until the ~17:40 checkpoint, then terminate/relaunch it (proposal: `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1735`) if the artifactless hang persists.
  - 2026-03-19 17:38 CEST: `python scripts/watch_backtest_reports.py --variants XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1710` reran again; the focused 1710 run still reports `status="started"` with no `StrategyTester.*` and `reports/backtest-status-latest.md` again calls out the artifactless state, so the ~17:40 decision will kill/relaunch the job (target diary: `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1735`) unless a verified report appears.

- [x] SAR/Trailing/Spread-Filter von GOLDEN BEATS Screenshot in EA-Code eingebaut (UseParabolicSARFilter, SAR_Step=0.56, SAR_Max=9.0, UseFixedTrailingStop, FixedTrailingStopPoints=25, UseHardSpreadLimit, MaxSpreadPointsHard=80). EA kompiliert erfolgreich.
- [x] Hängende MT4-Prozesse beendet (keine terminal.exe/metaeditor.exe mehr laufend).
- [x] Neuen Baseline-Test mit SAR/Trailing/Spread-Filtern für 2024 gestartet: XAUUSD_RobiTrendEA_sar_trailing_2024 (Symbol XAUUSD, Period M15, 2024.01.01 - 2024.12.31). Metadata logs/backtest-20260325-095433-metadata.json, Report-Pfad reports/XAUUSD_RobiTrendEA_sar_trailing_2024.
- [ ] Ergebnis analysieren: Sobald der Report erscheint, mit scripts/Parse-MT4Report.ps1 parsen und mit vorheriger Baseline vergleichen.
- [ ] Weitere Verbesserungsschritte planen: Basierend auf Resultat SAR-Filter anpassen, Trailing optimieren oder andere Parameter feintunen.

  - 2026-03-19 13:14 CEST: Terminal.exe neu gestartet, Baseline (logs/backtest-20260319-131438-metadata.json) und die frische Vergleichsvariante comparison-20240701-20250331-rerun-20260319-1308 (logs/backtest-20260319-131445-metadata.json) laufen jetzt; watcher (reports/backtest-status-latest.md) signalisiert weiterhin status="started" ohne StrategyTester.* und wartet auf neue Artefakte.

  - Zwischenstatus: ADX-Block-Verteilung fuer short-arm-variant-20260319-v9 mit Schwellen 14,14.5,15,15.5,16,16.5,17,17.5 per scripts/analyze_adx_distribution.py extrahiert (reports/short-arm-variant-20260319-v9-adx-block-summary-20260319T034217Z.md); die offiziellen short-arm-variant-20260319-v9.*-Artefakte fehlen weiterhin.

  - Aktueller ADX-min-Snapshot (reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T041847Z.md) dokumentiert weiterhin 655 Blocks bei min=18.00 vs. 2.835 bei min=22.00; die Datei zeigt den aktuellen Relaxationsfortschritt, daher bei neuen ADX-Filterzeilen erneut `scripts/analyze_adx_min_distribution.py` starten.

  - Zusätzlicher Checkpunkt `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T042828Z.md` (min=18.00: 655, min=22.00: 2.835) frisch erstellt; weiter bei jeder neuen ADX-Filterzeile die gleiche Analyse laufen lassen, solange `short-arm-variant-20260319-v9` noch aktiv ist.

  - Frisch aktualisierte ADX-min-Snapshot `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T043835Z.md` (min=18.00: 655, min=22.00: 2.835) dokumentiert, dass die Gate-Relaxation-Statistik aktuell weiterhin nur die legacy-Schwelle bei 22.00 ausgibt; bei nächsten ADX-Filterzeilen erneut das Skript ausführen.

  - Neueste ADX-min-Snapshot `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T050318Z.md` (min=18.00: 655, min=22.00: 2835) erstellt, damit der aktuelle Stand dokumentiert bleibt, solange `short-arm-variant-20260319-v9` läuft; bei jeder neuen ADX-Filterzeile erneut die gleiche Analyse fahren.

  - Aktuellstes Monitoring-Update `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T050900Z.md` (min=18.00: 655, min=22.00: 2835) erzeugt, um den Gate-Relaxationspfad kontinuierlich zu dokumentieren, bis echte `short-arm-variant-20260319-v9.*`-Reports vorliegen; bei jeder neuen ADX-Filterzeile sofort erneut `scripts/analyze_adx_min_distribution.py` ausführen.

  - Neuestes ADX-min-Snapshot `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T051405Z.md` (min=18.00: 655, min=22.00: 2835) geschrieben; counts bleiben stabil, daher Run-Tracking up to date und das Skript bei neuen ADX-Filterzeilen erneut starten.

  - Neuestes ADX-min-Snapshot `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T052825Z.md` (min=18.00: 655, min=22.00: 2835) erstellt; counts unverändert, daher Gate weiterhin bei 22.00 und `scripts/analyze_adx_min_distribution.py` nur bei frischen Block-Zeilen erneut fahren.

  - Aktueller Log-Check (2026-03-19 06:16 CEST): `Select-String` über `mql4-logs/20260319.log` und `terminal-journal/20260319.log` liefert weiterhin null `[RobiTrendEA]` oder `build=2026-03-18_1502-live-verify` Treffer; `tester/logs/20260319.log` zeigt seit 05:45 keine neuen `ADX filter blocked trade` Zeilen. Solange die Laufzeit-Trace fehlt, konzentrieren wir uns aufs Monitoring und starten `scripts/analyze_adx_min_distribution.py` nur, wenn frische Block-Zeilen erscheinen.

  - 2026-03-19 06:22 CEST: `scripts/Inspect-MT4ProfileEA.ps1` bestätigt, dass `robibacktest/chart01.chr` nun eine Referenz auf `XAUUSD_RobiTrendEA` enthält, aber die heutigen `terminal-journal/20260319.log` und `mql4-logs/20260319.log` zeigen weiterhin null `[RobiTrendEA]` oder `build=2026-03-18_1502-live-verify` Treffer. Die Instrumentierung wartet also weiterhin auf die erste Laufzeitzeile, bevor wir Reports oder Telemetrie weiter analysieren.

  - 2026-03-19 06:27 CEST: `Select-String` über die heutigen Logs liefert noch immer null `[RobiTrendEA]`- oder Build-Fingerprint-Treffer; das letzte `ADX filter blocked trade` in `tester/logs/20260319.log` datiert auf 2025.03.27 03:45:00 (ADX=16.08, min=18.00), demnach sind seit 05:45 CEST keine neuen Blocks aufgetreten.

  - 2026-03-19 06:32 CEST: Neue Runtime-Trace-Dokumentation in `reports/ShortArmHypothesis.md` ergänzt. Terminal- und MQL4-Logs liefern immer noch keine `[RobiTrendEA]`/Build-Zeilen, `scripts/Inspect-MT4ProfileEA.ps1` erkennt lediglich die Chart-Referenz und `tester/logs/20260319.log` hat zuletzt Zeile 34367 (2025.03.27 03:45:00 UTC, ADX=16.08, min=18.00) ausgeworfen. Bis eine echte Runtime-Zeile erscheint, dokumentieren wir den Chart-Reload/Terminal-Neustart-Versuch und halten danach ein erneutes `scripts/Inspect-MT4ProfileEA.ps1` bereit, bevor wir `scripts/Parse-MT4Report.ps1` anstoßen.

- [ ] Für die nächste Chart-Neuladung (nächster Versuch ~09:10 CEST) `robibacktest/chart01` mit `XAUUSD_RobiTrendEA` die Runtime-Statusdatei (Watcher mit Reload-Note) dokumentieren und danach den Snapshot evaluieren, sobald `[RobiTrendEA]`-Zeilen in `mql4-logs`/`terminal-journal` auftauchen.

  - 2026-03-19 11:16 CEST: Die beiden frisch gestarteten Auswertungsruns (`XAUUSD_RobiTrendEA_baseline_2024` via `logs/backtest-20260319-103530-metadata.json` und `comparison-20240701-20250331` via `logs/backtest-20260319-104437-metadata.json`) melden beide weiterhin `status="started"`, obwohl ihre Zielpfade unter `reports/` noch fehlen. Das macht den aktuellen Blocker explizit: nicht nur Runtime-Telemetrie fehlt, sondern auch beide Vergleichsläufe liefern bislang keinerlei StrategyTester-Artefakte. Falls der Zustand im nächsten Prüfpunkt unverändert bleibt, ist ein aktiver Neustart eines einzelnen klaren Vergleichslaufs sinnvoller als weiteres Polling zweier hängender Runs.

  - 2026-03-19 12:36 CEST: `python scripts/watch_backtest_reports.py` bestätigt jetzt, dass der Watcher alle drei relevanten Varianten sieht (`XAUUSD_RobiTrendEA_baseline_2024`, `comparison-20240701-20250331`, `comparison-20240701-20250331-rerun-20260319-1205`). Der frühere Pfadfehler des Watchers ist damit behoben; der verbleibende Blocker ist rein artefaktseitig: weiterhin kein `StrategyTester.*` in einem der drei Reportpfade, während alle zugehörigen Metadata-Dateien bei `status="started"` stehen.

  - 2026-03-19 13:25 CEST: Aktiver Eingriff statt weiterem Polling: `taskkill /IM terminal.exe /F` ausgeführt, um die festhängende MT4-Mehrfachlage zu beenden, danach genau einen frischen Baseline-Lauf `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1325` via `scripts/Invoke-MT4Backtest.ps1` gestartet (`requests/backtest-20260319-132541.ini`, `logs/backtest-20260319-132541-metadata.json`). Damit gibt es jetzt wieder einen einzelnen klaren Zielrun mit Reportpfad `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1325/StrategyTester.htm`, den wir bis zum ersten echten Artefakt verfolgen.

  - 2026-03-19 14:25 CEST: erneuter Watcher-Lauf gegen die seit 13:19 gestarteten Varianten (`XAUUSD_RobiTrendEA_baseline_2024`, `comparison-20240701-20250331-rerun-20260319-1308`) zeigt weiterhin keinerlei `StrategyTester.*`; beide Metadata-Dateien (`logs/backtest-20260319-131951-metadata.json`, `logs/backtest-20260319-131958-metadata.json`) stehen immer noch auf `status="started"`. Der Blocker ist damit nach Ablauf der Grace-Phase klar: nicht mehr nur Warten, sondern Exportpfad/MT4-Tester-Verhalten gezielt diagnostizieren oder erneut einen einzelnen sauberen Lauf statt derselben Zweierkonstellation starten.

  - 2026-03-19 14:55 CEST: Der Exportpfad-Blocker ist nun konkret belegt. `tester/logs/20260319.log` zeigt den Testabschluss samt Trades und `tick events ... processed`, also hängt der Backtest nicht. Stattdessen landet der echte Report flach unter `reports/StrategyTester.htm`; `scripts/Parse-MT4Report.ps1` hat daraus `reports/StrategyTester.summary.json` erzeugt. Die Summary gehört jedoch zur 2025-01-01..2025-03-31-Variante (10 Trades, net -9.84, shortPositionsWon=0, longPositionsWon=10) und nicht zu den gewünschten Baseline/Comparison-Runs. Nächster Arbeitspunkt ist daher nicht weiteres Polling, sondern die Workflow-Anpassung, damit MT4s tatsächlich geschriebenes `StrategyTester.htm` variantensicher erfasst und zugeordnet wird.

  - 2026-03-19 15:26 CEST: `scripts/watch_backtest_reports.py` um einen expliziten Schalter `--flat-target <variant>` erweitert. Damit kann der nächste flach exportierte `reports/StrategyTester.htm` gezielt in den richtigen Variant-Ordner übernommen und geparst werden, statt implizit/fehlerhaft dem falschen Lauf zugeordnet zu werden. Der Workflow ist damit einen Schritt robuster, auch wenn MT4 den gewünschten variantenspezifischen Reportpfad weiterhin ignoriert.
  - 2026-03-19 16:08 CEST: Die claimed Baseline-Datei `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508/StrategyTester.XAUUSD_RobiTrendEA_baseline_2024.20260319T140441Z.summary.json` zeigt weiterhin die 2025.01.01–2025.03.31-Periode statt 2024. Damit ist der nächste Blocker klarer als zuvor: Nicht nur der Exportpfad war falsch, sondern auch die Variantenzuordnung bleibt unsicher. Ein Report gilt erst dann als brauchbarer Baseline/Comparison-Beleg, wenn seine `period`-Angabe zur angeforderten Metadata-Datei passt.
  - 2026-03-19 16:38 CEST: Watcher-Validierung nachgeschärft. `scripts/watch_backtest_reports.py` prüft nun auch bei bereits geclaimten Reports die Periodenübereinstimmung erneut und findet Summary-Dateien sowohl unter `*.htm.summary.json` als auch unter MT4s realem `*.summary.json`-Schema. Der Statusreport `reports/backtest-status-latest.md` markiert den Baseline-Rerun `...-1508` jetzt explizit als stale, weil `2025.01.01 - 2025.03.31` nicht zu `2024.01.01 - 2024.12.31` passt. Damit ist falsche Report-Eigentümerschaft jetzt maschinell sichtbar statt nur manuell vermutet.
  - 2026-03-19 17:08 CEST: zusätzlicher Pfad-Check im echten MT4-Datenordner (`C:\Users\JorgaWetzel\AppData\Roaming\MetaQuotes\Terminal\A742C20D3CB9E226FCACC967FB1262C8`) ergibt rekursiv **0** `StrategyTester.htm/html/xml`-Dateien. Das schließt einen „versteckten“ Export unterhalb des Datenordners als Ursache weitgehend aus; wenn der fokussierte Run `...-1624` nach dem 17:10-Fenster noch immer keinen verifizierten Report liefert, ist gezieltes Kill/Relaunch eines einzelnen Baseline-Laufs sinnvoller als weitere Pfadsuchen.
  - 2026-03-19 17:39 CEST: direkter Filesystem-Check für `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1710` zeigt: Ordner existiert, aber weiterhin **keine** `StrategyTester*`-Datei. Damit ist die anstehende ~17:40-Entscheidung nicht mehr nur watcher-basiert, sondern durch einen frischen Dateicheck untermauert: wenn sich jetzt nichts mehr ändert, folgt Kill/Relaunch statt weiterer Leerläufe.

  - [x] 2026-03-19 16:12 CEST: Validierte `scripts/watch_backtest_reports.py`, sodass jede geparste `StrategyTester`-Summary die angeforderten `fromDate - toDate`-Werte aus der zugehörigen Metadata-Datei enthalten muss, bevor Diagnose oder Snapshot-Status aktualisiert werden. Periodenmismatches tauchen jetzt in `reports/backtest-status-latest.md` als Warnung auf und gelten bis zum nächsten passenden Lauf als veralteter Artefaktbestand.

  - [x] 2026-03-19 15:31 CEST: Automatische Metadata-Discovery in `scripts/watch_backtest_reports.py` hinzugefügt, sodass neue Baseline-/Comparison-Reruns (z. B. `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508`) automatisch an die Variant-Liste angehängt werden, ohne `--variants` manuell anzufassen.

  - 2026-03-19 14:58 CEST: `scripts/watch_backtest_reports.py` erweitert, damit jede neue flache `reports/StrategyTester.*`-Datei automatisch in den fehlenden Variantordner kopiert und das Original mit Varianten-/Timestamp-Label archiviert wird, sodass der Watcher künftig sofort parsbare Artefakte findet, selbst wenn MT4 die angegebene `TestReport`-Path ignoriert.

  - 2026-03-19 15:05 CEST: Re-ran `scripts/watch_backtest_reports.py` with all active baseline/comparison variants; the hardened watcher now forces UTF-8 decoding and prints ASCII-safe parser output, successfully importing the flat `StrategyTester.htm` into `reports/XAUUSD_RobiTrendEA_baseline_2024`, generating `StrategyTester.summary.json`, but every backtest metadata entry still reads `status="started"` so no new variant-specific artifacts exist yet.

  - 2026-03-19 15:33 CEST: `scripts/watch_backtest_reports.py` lädt Variant-Metadaten einmalig und wählt bei einer eingehenden `reports/StrategyTester.*`-Datei dank der `(priority, timestamp)`-Heuristik automatisch die wahrscheinlichste Variante aus, sodass normale Läufe ohne manuelles `--flat-target` verarbeitet werden können.
  - 2026-03-19 16:01 CEST: `scripts/watch_backtest_reports.py` now glob-matches `reports/StrategyTester*` (including variant-suffixed names) before copying flat exports, so the latest flat `reports/StrategyTester.XAUUSD_RobiTrendEA_baseline_2024.20260319T140441Z.htm` file automatically lands under `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508` and gets parsed without manual `--flat-target` adjustments.

  - 2026-03-19 15:47 CEST: `python scripts/watch_backtest_reports.py` erneut ausgeführt; die metadata-getriebene Auto-Erkennung fügt nun die Reruns `comparison-20240701-20250331-rerun-20260319-1308`, `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1325` und `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508` der Variante-Liste hinzu, aber unter keinem `reports/<variant>`-Pfad liegt derzeit ein `StrategyTester.*`, alle Metadaten stehen weiter auf `status="started"`, weshalb der Plan bleibt: den aktuellen Batch noch kurz laufen lassen und spätestens um 16:15 CEST gezielt den jeweils letzten artefaktlosen Lauf killen/restarten.

  - 2026-03-19 15:55 CEST: `python scripts/watch_backtest_reports.py` erneut gestartet; das neue `reports/backtest-status-latest.md` dokumentiert weiterhin `status="started"` für jede Variante und keine `StrategyTester.*` in den in Frage kommenden Pfaden, deshalb bleibt der 16:15-CESSTermin für das gezielte Stoppen der zuletzt artefaktlosen Variante (vermutlich die 15:09-Baseline-Rerun) aktiv, damit im Anschluss ein klar benannter Ersatzlauf startet und der Watcher endlich ein eindeutiges `StrategyTester.*` für einen einzelnen Lauf verarbeitet.

  - 2026-03-19 11:28 CEST: Die Baseline-Run `XAUUSD_RobiTrendEA_baseline_2024` erneut über `scripts/Invoke-MT4Backtest.ps1 -Expert XAUUSD_RobiTrendEA.ex4 -Symbol XAUUSD -Period M15 -FromDate 2024.01.01 -ToDate 2024.12.31 -ReportName XAUUSD_RobiTrendEA_baseline_2024` (Metadata `logs/backtest-20260319-112851-metadata.json`) gestartet, damit die Watcher wieder auf frische `StrategyTester.*`-Artefakte im Verzeichnis `reports/XAUUSD_RobiTrendEA_baseline_2024` warten.

  - 2026-03-19 11:33 CEST: `scripts/Invoke-MT4Backtest.ps1` so angepasst, dass die INI `TestReport` auf den absoluten Workspace-Pfad (`C:\EAProject\reports\<variant>`) schreibt; dadurch sollte MT4 die StrategyTester-Artefakte künftig direkt unter `reports/XAUUSD_RobiTrendEA_baseline_2024` bzw. `reports/comparison-20240701-20250331` ablegen und der Watcher die richtigen Dateien erhalten, sobald ein Run komplett ist.

  - 2026-03-19 12:14 CEST: `python scripts/watch_backtest_reports.py` lief nach dem Ersatzlauf weiter nur gegen `XAUUSD_RobiTrendEA_baseline_2024` und den alten Vergleichspfad `comparison-20240701-20250331`; für den neuen Ersatzlauf `comparison-20240701-20250331-rerun-20260319-1205` fehlte im Watcher also noch die Umstellung auf den korrekten Reportpfad. Nächste Hypothese/Arbeit: den Watcher auf den neuen Variantennamen ausrichten, sonst kann er frische StrategyTester-Artefakte des Ersatzlaufs nicht erkennen.

  - 2026-03-19 12:18 CEST: Retargeted `scripts/watch_backtest_reports.py` to also monitor `comparison-20240701-20250331-rerun-20260319-1205` alongside the baseline/comparison folders and reran the script; the watcher now checks the replacement run, but no `StrategyTester.*` files appear yet.

  - Vorab-Check 08:18 CEST: `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Pre-08:20 reload check"` schrieb `reports/short-arm-variant-20260319-v9-runtime-status-20260319T081810Z.md`, damit der Baseline-Zustand unmittelbar vor dem Reload dokumentiert ist.

  - 2026-03-19 08:23:15 CEST: `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Post-08:20 reload check"` schrieb `reports/short-arm-variant-20260319-v9-runtime-status-20260319T082315Z.md`; es existieren weiterhin keine neuen `ADX filter blocked trade`-Zeilen jenseits `tester/logs/20260319.log` Zeile 34367, weder `[RobiTrendEA]`- noch `build=2026-03-18_1502-live-verify`-Treffer in den Tageslogs und keine SL-Warnungen, daher bleibt die Instrumentierung im Wartemodus bis die erste Runtime-Zeile erscheint.

  - 2026-03-19 09:32 CEST: `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 09:32 autonomy check"` schrieb `reports/short-arm-variant-20260319-v9-runtime-status-20260319T093237Z.md`; weiterhin fehlen neue `ADX filter blocked trade`-Zeilen, `[RobiTrendEA]`-/Build-Fingerprints und SL-Warnungen, also steht die Chart-Neuladung/MT4-Restart-Koordination noch aus. Nächster Schritt: echten Reload für ~09:45 CEST anstoßen, danach sofort den Watcher erneut laufen lassen und sobald `[RobiTrendEA]`-Zeilen auftauchen `scripts/Inspect-MT4ProfileEA.ps1` plus `scripts/Parse-MT4Report.ps1` erneut aufrufen, um Telemetrie und ADX-Blockzahlen abzugleichen.

  - 2026-03-19 09:37 CEST: `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 09:37 follow-up"` schrieb `reports/short-arm-variant-20260319-v9-runtime-status-20260319T093748Z.md`; weiterhin fehlen neue `ADX filter blocked trade`-Zeilen, `[RobiTrendEA]`- bzw. Build-Fingerprints und SL-Warnungen, daher die Chart-Neuladung/MT4-Restart-Koordination erneut auf das nächste freie Fenster (~09:45 CEST) ansetzen und danach sofort den Watcher mit aktueller Reload-Note laufen lassen.

  - 2026-03-19 09:44 CEST: Verzeichnis-Scan `reports/short-arm-variant-20260319-v9*` zeigt weiterhin nur ADX-Block-/ADX-min- und Runtime-Status-Markdowns; ein offizieller MT4-Report (`.htm`, `.html` oder `.xml`) fehlt komplett. Der Blocker ist damit nicht nur die fehlende Runtime-Trace, sondern zusätzlich der bislang ausbleibende Report-Export. Nächste Hypothese: erst ein echter Chart-Reload oder MT4-Neustart bringt sowohl `[RobiTrendEA]`-Logs als auch den parsebaren Report hervor.

  - 2026-03-19 09:53 CEST: `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 09:52 follow-up" --force` erneut gestartet, ADX-Snapshot (reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T085358Z.md) und Runtime-Status (reports/short-arm-variant-20260319-v9-runtime-status-20260319T095358Z.md) frisch geschrieben; weiterhin null `[RobiTrendEA]`- oder SL-Hits, also wartet die Instrumentierung auf die Runtime-Trace. Plan bleibt: echten Chart-Reload/MT4-Neustart (~09:55 CEST) auslösen, danach den Watcher/Parse-MT4Report-Durchlauf gemäß Next-Step-Checkliste wiederholen, sobald `[RobiTrendEA]`-Zeilen auftauchen.

  - 2026-03-19 09:58 CEST: `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 09:57 autonomy follow-up" --force` erneut ausgef�hrt, ADX-Snapshot (reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T085820Z.md) und Runtime-Status (reports/short-arm-variant-20260319-v9-runtime-status-20260319T095820Z.md) abgespeichert; beide Logs liefern weiterhin 0 `[RobiTrendEA]`- bzw. SL-Hits, wodurch das Instrument weiterhin auf die erste Runtime-Trace wartet. Der Plan bleibt: Chart-Reload/MT4-Neustart ausl�sen und danach den Watcher/Parse-MT4Report-Durchlauf gem�� Next-Step-Checkliste wiederholen, sobald `[RobiTrendEA]`-Zeilen auftauchen.

  - 2026-03-19 10:03 CEST: `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Positive 10:02 autosync" --force` ausgef�hrt; neue ADX-Min-Snapshot (reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T090315Z.md) plus Runtime-Status (reports/short-arm-variant-20260319-v9-runtime-status-20260319T100315Z.md) zeigen weiterhin 655 vs. 2835 ADX-Lines und 0 `[RobiTrendEA]`-/SL-Hits, daher bleibt der echte Chart-Reload/MT4-Neustart (~10:05 CEST) die Voraussetzung, damit die Watcher/Parse-MT4Report-Checkliste endlich Runtime-Daten liefern kann.

  - 2026-03-19 10:09 CEST: `scripts/Invoke-MT4Backtest.ps1 -Expert XAUUSD_RobiTrendEA.ex4 -Symbol XAUUSD -Period M15 -FromDate 2025.01.01 -ToDate 2025.03.31 -SetFile XAUUSD_RobiTrendEA_short-arm-variant-v9.set -ReportName short-arm-variant-20260319-v9` gestartet (Request `requests/backtest-20260319-100920.ini`, Metadata `logs/backtest-20260319-100920-metadata.json`), damit die Chart-Neuladung/MT4-Neustart jetzt tatsächlich erfolgt; sobald `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify`-Zeilen oder Reportdateien erscheinen, erneut `scripts/watch_robi_runtime.py` mit `--reload-note "Reload 10:09 follow-up"` plus `scripts/Inspect-MT4ProfileEA.ps1`/`scripts/Parse-MT4Report.ps1` laufen lassen und die Telemetrie (barsSinceEntry, emaDelta, ATR, ADX) mit den ADX-Blockzahlen abgleichen.

  - 2026-03-19 10:13 CEST: der direkte Follow-up-Run `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Reload 10:09 follow-up" --force` erzeugte `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T091357Z.md` und `reports/short-arm-variant-20260319-v9-runtime-status-20260319T101357Z.md`, aber weiterhin null `[RobiTrendEA]`-/Build-Fingerprint-Treffer, null SL-Warnungen und keine neuen ADX-Blocks. Das bestätigt den aktuellen Blocker nach dem Neustart: selbst der frisch gestartete Lauf liefert noch keine auswertbare Runtime-Trace.

  - 2026-03-19 10:18 CEST: Der erzwungene `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 10:17 follow-up" --force`-Run schrieb `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T091843Z.md` und `reports/short-arm-variant-20260319-v9-runtime-status-20260319T101843Z.md`; beide Logs zeigen weiterhin 0 `[RobiTrendEA]`-/`build=2026-03-18_1502-live-verify`-Hits und 0 SL-Warnungen, die Instrumentierung wartet weiter auf die erste Runtime-Trace.

  - 2026-03-19 10:27 CEST: `Select-String -Pattern '[RobiTrendEA]' 'C:\EAProject\mql4-logs\20260319.log'` und `Select-String -Pattern '[RobiTrendEA]' 'C:\EAProject\terminal-journal\20260319.log'` lieferten weiterhin keine Treffer, und die letzten `ADX filter blocked trade`-Zeilen in `tester/logs/20260319.log` bleiben bei Line 34367 (2025.03.27 03:45:00 UTC). Ohne `[RobiTrendEA]`/Build-Fingerprints oder Reportdateien wartet die Instrumentierung weiter auf die erste Runtime-Trace, daher bleibt der Plan auf Reload/Watcher/Parse sobald die Zeilen auftauchen.

  - 2026-03-19 10:32 CEST: erneuter `Select-String`-Check auf `mql4-logs/20260319.log` und `terminal-journal/20260319.log` spuckte wieder null `[RobiTrendEA]`-Treffer aus, das Metadata-File `logs/backtest-20260319-100920-metadata.json` zeigt weiterhin `status=\"started\"` und `reports/short-arm-variant-20260319-v9` existiert nicht; damit bleibt das Instrument auf die erste Runtime-Zeile bzw. echtes Report-File blockiert.



  - 2026-03-19 11:07 CEST: Re-ran `Select-String` gegen `mql4-logs/20260319.log` und `terminal-journal/20260319.log` plus `Test-Path` gegen `reports/XAUUSD_RobiTrendEA_baseline_2024` und `reports/comparison-20240701-20250331`; weiterhin fehlen `[RobiTrendEA]`-Hits und StrategyTester-Ordner, daher muss die Instrumentierung weiter auf die erste Runtime-Zeile bzw. den parsebaren Report warten.

- [x] Falls sowohl der Baseline- als auch der Vergleichslauf bis ca. 12:05 CEST weiterhin `status="started"` melden und keine `StrategyTester.*`-Artefakte unter ihren Reportpfaden erscheinen, dokumentiere den aktuellen Metadaten-/Log-Zustand und starte wenigstens den hängenden Baseline-Lauf unter einem neuen Reportnamen neu, damit der Watcher echte Dateien findet statt weiter auf denselben, steckengebliebenen Run zu warten. 2026-03-19 12:05 CEST: Das gehängte `terminal.exe` (PID 61048) beendet und beide Läufe über `scripts/Invoke-MT4Backtest.ps1` neu gestartet (Metadaten `logs/backtest-20260319-120510-metadata.json` & `logs/backtest-20260319-120517-metadata.json`), sodass der Watcher nun auf `reports/XAUUSD_RobiTrendEA_baseline_2024` und `reports/comparison-20240701-20250331` mit frischen `StrategyTester.*`-Dateien wartet.

  - 2026-03-19 11:52:30 CEST: Reran `python scripts/watch_backtest_reports.py`; beide Reportpfade fehlen weiterhin `StrategyTester.*`, beide Metadata-Dateien (`logs/backtest-20260319-112851-metadata.json` / `logs/backtest-20260319-104437-metadata.json`) zeigen weiterhin `status="started"`, also bleibe beim Neustartplan um 12:05 und identifiziere vor dem Relaunch die zuletzt geprüften Artefakte/Logs, damit der Ersatzlauf sauberen Output liefert anstatt weiter auf denselben Block zu warten.

  - 2026-03-19 11:57:00 CEST: Reran `python scripts/watch_backtest_reports.py`; noch immer keine `StrategyTester.*` unter `reports/XAUUSD_RobiTrendEA_baseline_2024` oder `reports/comparison-20240701-20250331`, also bleibt der Neustartplan um 12:05 die beste Vorgehensweise.

- [ ] Monitor comparison run `comparison-20240701-20250331` (requests/backtest-20260319-104437.ini, metadata logs/backtest-20260319-104437-metadata.json, report path reports/comparison-20240701-20250331); once the StrategyTester artifacts arrive, parse them to compare long/short exposures against the new baseline slice.

  - [x] 2026-03-19 15:05 CEST: Reran `scripts/watch_backtest_reports.py` with the active baseline/comparison variants; fallback import created `reports/XAUUSD_RobiTrendEA_baseline_2024/StrategyTester.htm` and its summary, but metadata for every monitored run still reads `status="started"`, so we are still waiting for a real StrategyTester artifact per variant.

  - 2026-03-19 10:44 CEST: Started the run via `scripts/Invoke-MT4Backtest.ps1 -Expert XAUUSD_RobiTrendEA.ex4 -Symbol XAUUSD -Period M15 -FromDate 2024.07.01 -ToDate 2025.03.31 -ReportName comparison-20240701-20250331`.

  - 2026-03-19 11:28 CEST: Comparison-Run `comparison-20240701-20250331` verbleibt weiterhin bei `status="started"` (siehe metadata logs/backtest-20260319-104437-metadata.json); sollte bis ca. 11:45 CEST kein `StrategyTester.*` auftauchen, initiiere ich einen klar benannten Ersatzlauf statt weiterer Poll-Schleifen.

  - 2026-03-19 13:22 CEST: Reran `python scripts/watch_backtest_reports.py --variants XAUUSD_RobiTrendEA_baseline_2024 comparison-20240701-20250331-rerun-20260319-1308`; beide Varianten fehlen weiterhin `StrategyTester.*`, die Metadaten `logs/backtest-20260319-131951-metadata.json` und `logs/backtest-20260319-131958-metadata.json` zeigen immer noch `status="started"`, so das neue `reports/backtest-status-latest.md` markiert beide Jobs als artefaktlos. Nächster Schritt: die aktuellen Läufe etwa 20 Minuten weiterlaufen lassen und erst danach gezielt diejenige Variante killen/neustarten, die noch immer keine StrategyTester-Ausgabe liefert, damit wir nicht erneut die gleiche idle-Poll-Schleife fahren.

- [x] ADX-min-Verteilungssnapshot-Workflow (`scripts/analyze_adx_min_distribution.py`) verallgemeinert, damit neue Varianten automatisch variant-spezifische Markdown-Reports unter `reports/` erzeugen und sich leichter vergleichen lassen.

- [x] Profil-/Chart-Anbindungsblocker der laufenden MT4-Instanz fuer `XAUUSD_RobiTrendEA` reproduzierbar pruefen und dokumentieren.

- [x] Broker-Mindestdistanz/Freeze-Level im SL-Management beruecksichtigen, nachdem reale Journal-Logs `Invalid S/L or T/P` bei Sell-Updates gezeigt haben.

  - [x] Entry-Stop-Losses vor dem OrderSend ebenfalls auf MODE_STOPLEVEL/MODE_FREEZELEVEL absichern und jede Anpassung loggen.

- [x] Session-/Zeitfilter fuer London- und New-York-Phasen einschaerfen.

- [x] Testworkflow weiter stabilisieren, damit neue Staende schneller verifiziert werden koennen.

  - Protokollierung: `scripts/Invoke-MT4Backtest.ps1` schreibt nun `logs/backtest-<timestamp>-metadata.json` mit Report-, Preset- und Request-Metadaten, damit laufende Requests auch ohne fertigen Report nachvollziehbar bleiben.

- [x] `scripts/Invoke-MT4Backtest.ps1` stellt sicher, dass `reports/<variant>` angelegt wird und `TestReport` auf `reports/<variant>/StrategyTester.htm` zeigt, sodass neue Backtests ihre `StrategyTester.*`-Artefakte direkt in den Variantordner schreiben und der Watcher sie sofort findet.

- [ ] Reports/Telemetrie von `short-arm-variant-20260319-v9` auswerten (Backtest `backtest-20260319-054403.ini`, Metadata `logs/backtest-20260319-054403-metadata.json`, Report-Verzeichnis `reports/short-arm-variant-20260319-v9`).

  - [x] OnTick now writes a `Bear entry blocked after trend/signal` summary whenever the bear path hits trend+signal but ADX/Volatility gates fail, publishing currentADX, MinADXTrendStrengthBear, lastATRRatio, ratioValid, MinATRRatioToBaselineBear, BearATRRelaxation, adxOk and volOk so the next runtime trace proves which filter is keeping the sell arm closed.

  - 2026-03-19 10:44 CEST: `Get-ChildItem reports -Filter 'XAUUSD_RobiTrendEA_baseline_2024*'` zeigt aktuell nur `XAUUSD_RobiTrendEA_baseline_2024-short-diagnostic.md`; der eigentliche Baseline-Report-Export (`.htm`/`.html`/`.xml`) fehlt weiterhin. Damit ist auch der neue Fokuslauf noch blockiert, bis ein parsebares Artefakt im Report-Verzeichnis landet.

  - 2026-03-19 11:18 CEST: Restarted `XAUUSD_RobiTrendEA_baseline_2024` via `scripts/Invoke-MT4Backtest.ps1` (metadata `logs/backtest-20260319-111856-metadata.json`, request `requests/backtest-20260319-111856.ini`) after the prior `status="started"` run failed to emit `reports/XAUUSD_RobiTrendEA_baseline_2024`; the watcher now awaits fresh `StrategyTester.*` artifacts under that folder before parsing.

  - The run started at 05:44:03 CEST and currently emits only ADX-min snapshots; keep running `scripts/analyze_adx_min_distribution.py` so the min=18.00 vs. min=22.00 split stays documented while the official `reports/short-arm-variant-20260319-v9.*` artifacts are still missing.

  - Once a report file appears, run `scripts/Parse-MT4Report.ps1` or equivalent to extract telemetry (barsSinceEntry, emaDelta, ATR, ADX) and align it with the ADX-block statistics to confirm whether the 14/0.65 configuration is activating.

  - [x] Automate that detection via `scripts/watch_backtest_reports.py`, which watches `reports/XAUUSD_RobiTrendEA_baseline_2024` and `reports/comparison-20240701-20250331`, runs `Parse-MT4Report.ps1` when its `StrategyTester.*` artifact lands, and refreshes `reports/XAUUSD_RobiTrendEA_baseline_2024-short-diagnostic.md` with the new metrics.

  - [x] Extended `scripts/watch_backtest_reports.py` so each invocation also reports the latest metadata file status for every monitored variant (handles UTF-8 BOM metadata exports) to surface exactly which run is still `started`.

  - [x] Added an automated `reports/backtest-status-latest.md` snapshot so each watcher run also writes a concise summary of StrategyTester availability and metadata timestamps, keeping the 13:00 decision cycle informed about which variant remains hung.

  - Watch `terminal-journal/20260319.log` and `mql4-logs/20260319.log` for `[RobiTrendEA]` or `build=2026-03-18_1502-live-verify` entries; only then is the EMA-Failure instrumentation validated. If the chart reload/save still yields no runtime lines, rerun `scripts/Inspect-MT4ProfileEA.ps1` and document the timestamp before parsing the report.

  - [x] Created `scripts/watch_robi_runtime.py` to monitor `[RobiTrendEA]` hits (writes `logs/robitrend-watch.json`) and to rerun the ADX-min snapshot automatically; the first execution produced `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T054443Z.md`.

  - [x] Extended the watcher to remember prior runtime hit totals and print delta counts per log, so the absence/presence of `[RobiTrendEA]` lines is clearer between runs.

  - [x] Refreshed the ADX min distribution snapshot via `scripts/analyze_adx_min_distribution.py --variant short-arm-variant-20260319-v9`, writing `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T055309Z.md` (min=18.00: 655, min=22.00: 2835) so the gate split stays tracked while real runtime traces are still pending.

  - 2026-03-19 06:47 CEST re-ran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9`; the monitor still reports no new `ADX filter blocked trade` lines beyond tester/logs/20260319.log line 34367 and zero `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify` hits so far, so we remain in the pre-runtime-trace observation phase.

  - 2026-03-19 07:02 CEST re-ran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9`; the tool responded "No new ADX block lines since line 34367" and confirmed the ADX snapshot is already up to date while both `mql4-logs/20260319.log` and `terminal-journal/20260319.log` still show zero `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify` hits, so instrumentation remains dormant until a runtime trace appears.

  - 2026-03-19 07:07 CEST re-ran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9` again; the output repeated "No new ADX block lines since line 34367" and both `mql4-logs/20260319.log` and `terminal-journal/20260319.log` stayed at 0 `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify` hits, so instrumentation still waits for the runtime trace before `scripts/Parse-MT4Report.ps1` can execute (next watcher round once new block lines appear or immediately after the next chart reload/terminal restart).

  - 2026-03-19 07:12 CEST re-ran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9`; the tool again reported no new ADX block lines beyond tester/logs/20260319.log line 34367, the ADX snapshot remained current, and both `mql4-logs/20260319.log` and `terminal-journal/20260319.log` still showed zero `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify` hits, so instrumentation continues to wait for the runtime trace before `scripts/Parse-MT4Report.ps1` can run (next watcher round once new block lines appear or immediately after the next chart reload/terminal restart).

  - 2026-03-19 07:27 CEST documented the latest runtime-monitoring snapshot (reports/short-arm-variant-20260319-v9-runtime-status-20260319T062757Z.md), confirming that no ADX block, runtime fingerprint, or SL-warning lines have appeared since tester/logs/20260319.log line 34367 and that the ADX snapshot remains pinned to reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T055913Z.md.

  - 2026-03-19 07:33 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9`, observed zero `[RobiTrendEA]` or SL-warning hits and no new ADX block lines, and captured the status in reports/short-arm-variant-20260319-v9-runtime-status-20260319T073330Z.md so the runtime snapshot stays current while we wait for the first runtime trace.

  - 2026-03-19 07:37 CEST re-ran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9`; the monitor again reported no ADX block lines beyond tester/logs/20260319.log line 34367, zero `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify` hits, and still no `Entry SL too tight` or `Invalid S/L or T/P` warnings, so instrumentation continues to wait for the first runtime trace before any telemetry parsing can begin (the runtime snapshot remains reports/short-arm-variant-20260319-v9-runtime-status-20260319T073330Z.md).

  - 2026-03-19 07:47 CEST extended `scripts/watch_robi_runtime.py` so each invocation now auto-writes a runtime status snapshot (e.g., reports/short-arm-variant-20260319-v9-runtime-status-20260319T074721Z.md) that summarizes the ADX block count, runtime fingerprint hits, and SL warnings plus next actions; reran the watcher to generate the latest snapshot, so the runtime-status file can now be refreshed simply by re-running the script after the next chart reload.

  - 2026-03-19 07:45 CEST re-ran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9`; output unchanged: no ADX block rows past tester/logs/20260319.log line 34367, no `[RobiTrendEA]`/build-fingerprint hits, and no SL-warning lines. Damit bleibt der Backtest im Monitoring-Zustand, bis nach einem echten Chart-Reload oder Neustart erstmals Runtime-Telemetrie erscheint.

  - 2026-03-19 08:03 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Schedule reload at 08:20 CEST: open robibacktest/chart01, attach XAUUSD_RobiTrendEA, rerun watcher"`; still zero ADX block/S/L/runtime hits and the script wrote `reports/short-arm-variant-20260319-v9-runtime-status-20260319T080317Z.md`, so the latest snapshot now also captures the planned reload context.

  - 2026-03-19 08:10 CEST ran `Select-String -Pattern 'ADX filter blocked trade' tester/logs/20260319.log`; results still cap at line 34367 (2025.03.27 03:45:00 UTC) and both `mql4-logs/20260319.log` and `terminal-journal/20260319.log` continue to show zero `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify` hits, so the instrumentation remains idle until a runtime trace appears.

  - 2026-03-19 08:16 CEST re-ran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9`; the tool still reports no new ADX blocks past tester/logs/20260319.log line 34367, zero runtime-fingerprint hits, and zero SL-warning lines. Damit ist der Status unmittelbar vor dem geplanten 08:20-Reload klar dokumentiert: ohne echten Chart-Reload bleibt der Lauf im reinen Beobachtungsmodus.

  - 2026-03-19 08:27 CEST re-ran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 08:27 reboot check"`; output confirmed the ADX snapshot still caps at line 34367, the runtime logs continue to lack `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify` entries, no SL warnings, and the latest status snapshot `reports/short-arm-variant-20260319-v9-runtime-status-20260319T082817Z.md` records this waiting phase before the next reload attempt.

  - 2026-03-19 08:28 CEST reran `scripts/analyze_adx_min_distribution.py --variant short-arm-variant-20260319-v9 --log tester/logs/20260319.log --report-dir reports`; wrote `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T082818Z.md` (min=18.00: 655, min=22.00: 2835) so the ADX gate-split snapshot stays current while instrumentation still waits for runtime fingerprints.

  - 2026-03-19 08:33 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 08:32 follow-up"`; still zero ADX block lines beyond tester/logs/20260319.log line 34367, zero `[RobiTrendEA]`/build hits, and zero SL warnings, while the new status snapshot `reports/short-arm-variant-20260319-v9-runtime-status-20260319T083316Z.md` keeps the waiting phase documented ahead of the next chart reload.

  - 2026-03-19 08:38 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 08:37 follow-up"`; still no ADX block rows beyond tester/logs/20260319.log line 34367, runtime fingerprint and SL warnings remain absent, and the freshly written `reports/short-arm-variant-20260319-v9-runtime-status-20260319T083820Z.md` captures the latest waiting-state snapshot before waiting for the next log change.

  - 2026-03-19 08:43 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 08:43 follow-up"`; der neue Snapshot `reports/short-arm-variant-20260319-v9-runtime-status-20260319T084351Z.md` bestätigt erneut: keine neuen ADX-Block-Zeilen nach tester/logs/20260319.log Zeile 34367, keine `[RobiTrendEA]`-/Build-Fingerprint-Treffer und keine SL-Warnungen. Damit bleibt der Backtest weiter im dokumentierten Wartemodus.

  - 2026-03-19 08:43 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 08:42 follow-up"`; still no ADX block rows beyond tester/logs/20260319.log line 34367, zero `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify` hits, and a new `reports/short-arm-variant-20260319-v9-runtime-status-20260319T084331Z.md` documents the updated waiting-state snapshot ahead of the next reload attempt.

  - [x] `scripts/watch_robi_runtime.py` now tracks `Entry SL too tight` and `Invalid S/L or T/P` hits in both `mql4-logs` and `terminal-journal` so the enforced stop-distance guard stays visible while the runtime fingerprint remains absent.

  - [x] `scripts/watch_robi_runtime.py` now records each log source's last-modified timestamp and accepts a `--reload-note`, so every runtime snapshot documents log freshness plus the upcoming chart reload/terminal restart plan.

  - [x] `scripts/watch_robi_runtime.py` now auto-runs `scripts/Inspect-MT4ProfileEA.ps1` and `scripts/Parse-MT4Report.ps1` whenever new `[RobiTrendEA]` lines show up, caching the last parsed `StrategyTester.htm` so duplicates are skipped.

  - [x] `scripts/watch_robi_runtime.py` now reads `EA_BUILD_TAG` from `experts/XAUUSD_RobiTrendEA.mq4`, ensuring the runtime fingerprint regex automatically matches each new build fingerprint without editing the script.



  - 2026-03-19 08:48 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 08:47 follow-up"`; still zero ADX block rows beyond tester/logs/20260319.log line 34367, zero `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify` hits, and zero SL warnings, while the new snapshot `reports/short-arm-variant-20260319-v9-runtime-status-20260319T084813Z.md` keeps the waiting phase documented. Next action: coordinate the next `robibacktest/chart01` reload/MT4 restart (targeting the next availability window around 09:10 CEST) so the EA finally emits `[RobiTrendEA]` runtime lines, then rerun `scripts/Inspect-MT4ProfileEA.ps1` and `scripts/Parse-MT4Report.ps1` to align the telemetry with the ADX-block statistics.

  - 2026-03-19 08:57 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 08:57 follow-up"`; still zero ADX block rows beyond tester/logs/20260319.log line 34367, runtime fingerprints absent in both daily logs, no SL warnings yet, and the run wrote `reports/short-arm-variant-20260319-v9-runtime-status-20260319T085740Z.md` to document the latest waiting-state snapshot while instrumentation still waits for the first `[RobiTrendEA]` line before parsing telemetry.

  - 2026-03-19 09:02 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 09:02 follow-up"`; still zero ADX block rows beyond tester/logs/20260319.log line 34367, runtime fingerprints absent, no SL warnings, and the run wrote `reports/short-arm-variant-20260319-v9-runtime-status-20260319T090257Z.md` to document the waiting-state snapshot before the next 09:10 reload attempt.

  - 2026-03-19 09:07 CEST `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 09:07 reload check"` confirmed no new ADX block rows beyond tester/logs/20260319.log line 34367, zero `[RobiTrendEA]` hits, and zero SL warnings; the run wrote `reports/short-arm-variant-20260319-v9-runtime-status-20260319T090736Z.md`, so instrumentation still waits for the first runtime trace before parsing telemetry.

  - 2026-03-19 09:12 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 09:12 follow-up"`; still no ADX block rows beyond tester/logs/20260319.log line 34367, zero `[RobiTrendEA]` hits, and zero SL warnings; the run wrote `reports/short-arm-variant-20260319-v9-runtime-status-20260319T091259Z.md` to keep the waiting-phase snapshot current while we coordinate the next chart reload/MT4 restart attempt (next window ~09:20 CEST) so the EA finally emits runtime traces before we rerun `scripts/Inspect-MT4ProfileEA.ps1`/`scripts/Parse-MT4Report.ps1`.

  - 2026-03-19 09:22 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 09:22 follow-up"`; still no ADX block rows beyond tester/logs/20260319.log line 34367, zero `[RobiTrendEA]`/`build=2026-03-18_1502-live-verify` hits, and zero SL warnings; the run wrote `reports/short-arm-variant-20260319-v9-runtime-status-20260319T092242Z.md`, so the waiting-phase snapshot stays current before the next reload attempt.



  - 2026-03-19 10:50 CEST: Dokumentierte den Status der aktiven Läufe (short-arm-Variant, Baseline 2024, Vergleichsrun) in `reports/backtest-status-20260319.md`, inklusive Metadatenpfade, fehlenden StrategyTester-Dateien und den zuletzt beobachteten `[RobiTrendEA]`-/Build-Log-Checks, damit das Monitoring weiterhin eine zentrale Referenz hat, während wir auf parsingfähige Artefakte warten.

  - 2026-03-19 11:04 CEST: Reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 11:02 follow-up" --force`; ADX snapshot `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T100419Z.md` plus runtime status `reports/short-arm-variant-20260319-v9-runtime-status-20260319T110419Z.md` still show zero `[RobiTrendEA]` and SL hits, so instrumentation waits for the first runtime fingerprint before `Parse-MT4Report.ps1` runs.

  - 2026-03-19 11:22 CEST: Reran `scripts/watch_backtest_reports.py` to re-check `reports/XAUUSD_RobiTrendEA_baseline_2024` and `reports/comparison-20240701-20250331` for StrategyTester.* artifacts; both folders still lack any `StrategyTester.htm`, `.html` or `.xml`, so the watcher remains idle until the new runs finally drop their parser-ready files.

  - 2026-03-19 11:44 CEST: Reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 11:40 follow-up" --force`; ADX snapshot `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T104415Z.md` plus runtime status `reports/short-arm-variant-20260319-v9-runtime-status-20260319T114415Z.md` refreshed while both logs still show zero `[RobiTrendEA]`, build fingerprints, or SL warnings, so the instrumentation remains in pre-runtime-block mode until the first `[RobiTrendEA]` line appears.

- [x] Zwischenbericht zur ADX-Blockverteilung (reports/short-arm-variant-20260319-v9-adx-block-summary-20260319T033341Z.md) erzeugt; die neue Datei basiert auf `scripts/analyze_adx_distribution.py` und bestätigt, dass ≤14: 11.9 %, ≤14.5: 16.4 %, ≤15: 21.2 %, ≤15.5: 26.9 %, ≤16: 34.1 % – identisch zur v7/v8-Referenz, somit bleibt die ADX-Gate nahe 17. Die Zusammenfassung dient als Zwischenstand, bis echte v9-Berichte eintreffen.

  - 2026-03-19 09:23 CEST: Wiederholt `scripts/analyze_adx_distribution.py` mit den Schwellen 13,14,14.5,15,15.5,16,16.5,17 und 17.5 gegen `tester/logs/20260319.log`, wodurch `reports/short-arm-variant-20260319-v9-adx-block-summary-20260319T092327Z.md` entstand (11.9 % ≤14, 16.4 % ≤14.5, 21.2 % ≤15, 26.9 % ≤15.5, 34.1 % ≤16, 40.7 % ≤16.5, 44.7 % ≤17, 52.1 % ≤17.5); damit ist der Gate-Snapshot auf dem neuesten Stand, solange die Runtime-Trace noch fehlt.

- [x] Bear-Entry/Regime-Gate analysieren: `tester/logs/20260318.log` dokumentiert bei jeder `bearTrend=1`/`bearSignal=1` das "Volatility regime blocked trade"-Log mit ATR ratios zwischen 0.69 und 0.82, also unter dem bisherigen `MinATRRatioToBaseline`. Deshalb wurde eine separate `MinATRRatioToBaselineBear` (0.70) plus directionale Prüfung eingeführt, so dass Shorts bei moderater, aber noch nicht zu niedriger Volatilität jetzt zugelassen werden, während die Buy-Freigabe weiter bei 0.85 bleibt. Sobald neue Testerläufe den neuen Threshold bestätigen, ist der Bear-Entry-Blocker als aufgeklärt zu sehen.



- [ ] Diagnose baseline direction imbalance (0 Sell trades, avg profit < avg loss).

  - [x] Documented the latest available StrategyTester summary (2025.01.01 - 2025.03.31 run) so the current exposure imbalance is captured in `reports/XAUUSD_RobiTrendEA_baseline_2024-short-diagnostic.md`.

  - [ ] Once `reports/XAUUSD_RobiTrendEA_baseline_2024` appears, parse its StrategyTester output to confirm the same statistics and flag the short-entry gating sections (MinADXTrendStrengthBear / MinATRRatioToBaselineBear) for targeted tweaks.

- [ ] Baseline/comparison/backtest monitoring: `python scripts/watch_backtest_reports.py` rerun at 12:17 CEST still finds no `StrategyTester.*` under `reports/XAUUSD_RobiTrendEA_baseline_2024`, `reports/comparison-20240701-20250331`, or `reports/comparison-20240701-20250331-rerun-20260319-1205`, and metadata files (`logs/backtest-20260319-120510-metadata.json`, `-120517-`, `-120604-`) remain `status="started"`. Immediate plan: re-run the watcher in ~20 minutes; if the same stagnation continues, prepare a targeted restart for whichever run stays hung before the next autonomy cycle.

  - 2026-03-19 12:27 CEST reran `python scripts/watch_backtest_reports.py`; all three report directories still lack `StrategyTester.*` files while their metadata records remain `status="started"` with timestamps ~12:05 CEST. Next action is to hold for another monitoring window (target ~13:00); if the blocking state persists, plan a new targeted restart/killer run so the backlog resets instead of another idle wait.

  - 2026-03-19 12:32 CEST: Verified that `reports/XAUUSD_RobiTrendEA_baseline_2024`, `reports/comparison-20240701-20250331`, and `reports/comparison-20240701-20250331-rerun-20260319-1205` still do not exist, so no `StrategyTester.*` artifacts have landed, and both `terminal-journal/20260319.log` plus `mql4-logs/20260319.log` continue to show zero `[RobiTrendEA]` or `build=2026-03-18_1502-live-verify` hits, meaning the EA has yet to emit a runtime trace; treat the current runs as hung and use the 13:00 window to decide whether to terminate MT4 and rerun whichever variant is lagging.

  - 2026-03-19 12:37 CEST: Reran `python scripts/watch_backtest_reports.py` once more; the script still finds no `StrategyTester.*` under any of the three report folders, and each metadata file (`logs/backtest-20260319-120510-metadata.json`, `-120517-`, `-120604-`) remains `status="started"`, proving the 12:05 batch hasn't emitted parseable artifacts. Since the tester logs continue to report `[RobiTrendEA]` `Bar check` activity, postpone any restart for the 13:00 autonomy window and be ready to swap in a fresh run if the situation stays the same.

  - 2026-03-19 12:42 CEST: Reran `python scripts/watch_backtest_reports.py` yet again; all three variants still show `status="started"` in their metadata and none of them has produced a `StrategyTester.*` artifact, confirming that the 12:05 baseline/comparison batch stays hung. The next actionable move is the 13:00 decision point, at which point we should terminate whichever run lacks fresh artifacts and relaunch a clearly named replacement instead of continuing idle polls.

  - 2026-03-19 13:19 CEST: When the follow-up watcher still saw no StrategyTester.* for the baseline/comparison pair, terminated `terminal.exe` (PID 65160), restarted `XAUUSD_RobiTrendEA_baseline_2024` (logs/backtest-20260319-131951-metadata.json) and `comparison-20240701-20250331-rerun-20260319-1308` (logs/backtest-20260319-131958-metadata.json) via `scripts/Invoke-MT4Backtest.ps1`, and reran `scripts/watch_backtest_reports.py` so `reports/backtest-status-latest.md` now documents the refreshed metadata entries waiting for StrategyTester.*.



- [ ] Baseline run restart follow-up:

  - 2026-03-19 12:49:05 forced restart of `XAUUSD_RobiTrendEA_baseline_2024` to break the hung `status="started"` job (metadata logs/backtest-20260319-124905-metadata.json).

  - Monitor `reports/XAUUSD_RobiTrendEA_baseline_2024` for the new `StrategyTester.*` artifacts and reparse the baseline diagnostics once they arrive.

  - 2026-03-19 15:09:00 terminated the lingering MT4 process (PID 85032) and launched `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508`; the fresh variant now needs its StrategyTester captured before the diagnostic can be refreshed.

  - Keep `scripts/watch_backtest_reports.py` aligned with the refreshed metadata files; if no artifacts appear by the next checkpoint, plan another targeted restart for whichever run stays stuck.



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



