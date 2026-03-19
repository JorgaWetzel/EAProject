# NEXT.md

## Next Concrete Steps

1. Keep the fresh single-run recovery in focus: monitor `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1325` (request `requests/backtest-20260319-132541.ini`, metadata `logs/backtest-20260319-132541-metadata.json`, target `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1325/StrategyTester.htm`). As soon as `StrategyTester.*` lands there, run `python scripts/watch_backtest_reports.py` so the parser refreshes the baseline diagnostic and reveals whether the 0-short / avg-loss>avg-win imbalance still holds on the clean rerun.
   - Do not keep polling the older overlapping runs as primary targets anymore; the 13:25 reset intentionally collapsed the situation to one clear baseline rerun after killing the hung MT4 process.
2. If `[RobiTrendEA]` / `build=2026-03-18_1502-live-verify` appears in `mql4-logs/20260319.log` or `terminal-journal/20260319.log`, rerun `scripts/watch_robi_runtime.py`, then `scripts/Inspect-MT4ProfileEA.ps1` and `scripts/Parse-MT4Report.ps1` so the runtime trace is aligned with the ADX/ATR gate diagnostics.
3. Keep the `short-arm-variant-20260319-v9` instrumentation ready, but do not burn turns on blind watcher loops while the clean baseline rerun is the active top-priority test.
4. After parsing the clean baseline rerun, decide whether the next code-backed change should target the sell-path blocker (ADX/ATR/session gates) or the winner-monetization logic (RR stages / dynamic TP extensions).

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
