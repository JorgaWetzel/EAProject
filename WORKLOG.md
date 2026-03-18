# WORKLOG.md

## 2026-03-18

- Workspace und MT4-Umgebung gesichtet.
- Compile-Workflow repariert (`Invoke-MT4Compile.ps1`).
- Backtest-Startpfad untersucht und mehrfach eingegrenzt.
- Portable-Profil-Problem in MT4-Startlogik beseitigt.
- `XAUUSD_RobiTrendEA` deutlich verschärft:
  - stärkerer Trendfilter
  - EMA-Gap-/Slope-Filter
  - stärkere Candle-/Breakout-Qualitätsfilter
  - Cooldown nach Trades
  - robusteres SL-/Trailing-Handling
- Baseline-Preset `presets/XAUUSD_RobiTrendEA_v2_baseline.set` angelegt.
- `XAUUSD_RobiTrendEA` um einen Volatilitäts-/Regimefilter erweitert:
  - aktuelle H1-ATR wird gegen eine ATR-Baseline verglichen
  - Trades werden in zu flachen und in stark überdehnten Phasen blockiert
- `XAUUSD_RobiTrendEA` um einen ADX-Trendstärkefilter erweitert:
  - neuer H1-ADX-Mindestwert blockiert Entries in schwachen Trendphasen
  - kompiliert erfolgreich via `logs/compile-20260318-134804.log`

## Current Assessment

- Codebasis ist besser als der ursprüngliche Prototyp.
- Profitabilität ist noch nicht bewiesen.
- Nächster Fokus: weitere inhaltliche Verbesserung + belastbarer Arbeits-/Testloop.
- Zusätzlich wird ein lokaler Windows-Scheduler-Heartbeat eingerichtet, damit der Worker regelmäßig selbst wieder anläuft.
- Scheduler-Intervall wurde testweise auf 1 Minute verschärft, dann aber wieder entfernt, weil der sichtbare Popup-/Fenster-Effekt im Alltag stört.

- 2026-03-18 13:46:55 Runner loop heartbeat: workspace worker invoked.
- 2026-03-18 13:52:04 Runner loop heartbeat: workspace worker invoked.
- Runner loop wird jetzt auf echte Arbeit umgestellt: mindestens Compile + Protokoll statt bloßem Heartbeat.
- Entry-Selektion weiter verschärft:
  - Filter gegen überdehnte Entry-Candles relativ zur EMA
  - Wick/Body-Qualitätsfilter gegen späte, erschöpfte Breakout-Kerzen

- 2026-03-18 13:55:21 Runner loop executed: compile-ok

- 2026-03-18 13:57:04 Runner loop executed: compile-ok

- 2026-03-18 14:02:04 Runner loop executed: compile-ok

- 2026-03-18 14:05:27 Worker cycle: compile successful.
- 2026-03-18 14:05:27 Worker cycle advanced NEXT.md from filter tuning to exit optimization.
- Backtest-Auswertungspfad ergänzt:
  - `scripts/Parse-MT4Report.ps1` für Report-Extraktion
  - `BACKTEST_PROTOCOL.md` als Bewertungsregelwerk
  - aktuell noch keine Reports im Workspace vorhanden, daher noch keine echte Performance-Auswertung möglich.
- Exit-Logik weiter ausgebaut:
  - Break-even wurde von reinem Flat-BE auf ein kleines Gewinn-Lock (`BreakEvenLockRR`) umgestellt
  - Ziel: Gewinner nicht mehr nur auf Entry absichern, sondern etwas Profit konservieren

- 2026-03-18 14:07:09 Worker cycle: compile successful.
- 2026-03-18 14:07:09 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:12:09 Worker cycle: compile successful.
- 2026-03-18 14:12:09 Worker cycle confirmed exit-logic optimization remains current priority.
- Exit-Logik leicht aggressiver gemacht:
  - neuer Input `BreakEvenLockRR`
  - bei Erreichen von `BreakEvenRR` wird SL nicht mehr nur auf Entry, sondern mit kleinem Gewinnpuffer nachgezogen
  - Ziel: weniger Flat-/Scratch-Exits nach gut angelaufenen Trades
- 2026-03-18 14:14:22 Compile erfolgreich nach Exit-Update (`logs/compile-20260318-141422.log`).

- 2026-03-18 14:13:54 Worker cycle: compile successful.
- 2026-03-18 14:13:54 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:14:27 Worker cycle: compile successful.
- 2026-03-18 14:14:27 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:17:09 Worker cycle: compile successful.
- 2026-03-18 14:17:09 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:22:10 Worker cycle: compile successful.
- 2026-03-18 14:22:10 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:23:09 Worker cycle: compile successful.
- 2026-03-18 14:23:09 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:24:07 Worker cycle: compile successful.
- 2026-03-18 14:24:07 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:25:06 Worker cycle: compile successful.
- 2026-03-18 14:25:06 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:26:07 Worker cycle: compile successful.
- 2026-03-18 14:26:07 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:27:09 Worker cycle: compile successful.
- 2026-03-18 14:27:09 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:28:07 Worker cycle: compile successful.
- 2026-03-18 14:28:07 Worker cycle confirmed exit-logic optimization remains current priority.

- 2026-03-18 14:29:07 Worker cycle: compile successful.
- 2026-03-18 14:29:07 Worker cycle confirmed exit-logic optimization remains current priority.
- Exit-Logik auf echte RR-Stufen umgebaut:
  - neue Inputs `RRStage2`, `RRStage2LockRR`, `RRStage3`, `RRStage3LockRR`, `TrailStartRR`
  - Buy-/Sell-SL wird jetzt stufenweise ueber feste RR-Locks nachgezogen statt nur ueber einen einzelnen Break-even-Sprung
  - ATR-Trailing startet erst ab konfigurierbarer RR-Schwelle und arbeitet auf den gestaffelten Locks auf
- 2026-03-18 14:38:24 Compile erfolgreich nach RR-Stufen-Umbau (`logs/compile-20260318-143824.log`).
- Naechster Fokus verschoben auf technische Partial-Close-Pruefung, damit der naechste Lauf nicht wieder in einem Compile-only-Loop endet.
- Exit-Logik erneut verbessert gegen Giveback/Scratch:
  - neuer EMA-Failure-Exit nach bereits angelaufenem Trade
  - wenn ein Buy nach >= definiertem RR wieder bearish unter die Fast-EMA schliesst, wird aktiv geschlossen
  - spiegelbildlich fuer Sells
- Technical check fuer Partials durchgefuehrt:
  - reale Journal-Eintraege zeigen weiter haeufige 0.01-Lot-Starts im aktuellen Setup
  - damit ist ein klassischer 50%-Teilverkauf meist nicht broker-faehig, weil Schliess- oder Restmenge unter `MODE_MINLOT` fallen wuerde
  - in `XAUUSD_RobiTrendEA.mq4` wurden deshalb saubere Broker-Helfer fuer Lotstep-/Restmengen-Pruefung ergaenzt (`IsLotStepAligned`, `CanPartialCloseLots`)
  - aktiver Partial-Close wurde bewusst noch nicht freigeschaltet, bis die Mindestgroessen-Entscheidung sauber getroffen ist
- 2026-03-18 14:45:49 Compile erfolgreich nach Partial-Feasibility-Absicherung (`logs/compile-20260318-144549.log`).
