# NEXT.md

## Next Concrete Steps

1. Stop treating the current 13:19 batch as likely-to-finish soon: `python scripts/watch_backtest_reports.py --variants XAUUSD_RobiTrendEA_baseline_2024 comparison-20240701-20250331-rerun-20260319-1308` still reports no `StrategyTester.*` artifacts while `logs/backtest-20260319-131951-metadata.json` and `logs/backtest-20260319-131958-metadata.json` remain `status="started"` long past the prior grace window. The next concrete step is no longer another blind wait loop, but a targeted export-path diagnosis or a controlled single-run restart if nothing changes.
   - Before restarting again, inspect why MT4 keeps a run at `started` without writing `StrategyTester.htm` despite the report folder existing and `TestReport` now pointing into `reports/<variant>/StrategyTester.htm`.
   - Use the refreshed snapshot in `reports/backtest-status-latest.md` as the current reference for the two stuck runs.
2. Keep watch on runtime telemetry in parallel: if `[RobiTrendEA]` / `build=2026-03-18_1502-live-verify` finally appears, rerun `scripts/watch_robi_runtime.py`, then `scripts/Inspect-MT4ProfileEA.ps1` and `scripts/Parse-MT4Report.ps1` so the runtime trace is aligned with the ADX/ATR gate diagnostics.
3. Keep the `short-arm-variant-20260319-v9` instrumentation ready, but do not spend turns on blind watcher loops while the export-path blocker for the baseline/comparison runs is unresolved.
4. After the export-path blocker is understood, continue with the next clean parseable run and then decide whether the next code-backed change should target the sell-path blocker (ADX/ATR/session gates) or winner monetization (RR stages / dynamic TP extensions).

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
