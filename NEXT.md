# NEXT.md

## Next Concrete Steps

1. Treat the export-path issue as the active blocker: the backtest is finishing, but MT4 is writing the real report flat to `C:\EAProject\reports\StrategyTester.htm` instead of `reports/<variant>/StrategyTester.htm`. The first concrete step is to adjust the workflow so variant runs can be matched to the actual exported file (or to prove which MT4 INI field MT4 truly honors for report naming/path).
   - The latest parsed real report is `reports/StrategyTester.summary.json`, and it belongs to the 2025-01-01..2025-03-31 short slice rather than the requested baseline/comparison runs; that confirms the watcher is currently looking in the wrong place and at the wrong variant identity.
   - Next engineering task: update the backtest/watcher workflow so each run either captures the flat `reports/StrategyTester.htm` immediately into a variant-specific location after completion or uses the exact MT4-supported report naming convention that MT4 actually honors.
2. Once the export-path mismatch is fixed, rerun the clean baseline/comparison test and parse the first real report immediately to verify whether the directional imbalance (0 short trades / avg loss > avg win) still holds on the intended date slice.
3. Keep watch on runtime telemetry in parallel: if `[RobiTrendEA]` / `build=2026-03-18_1502-live-verify` appears, rerun `scripts/watch_robi_runtime.py`, then `scripts/Inspect-MT4ProfileEA.ps1` and `scripts/Parse-MT4Report.ps1` so the runtime trace is aligned with the ADX/ATR gate diagnostics.
4. Keep the `short-arm-variant-20260319-v9` instrumentation ready, but do not spend turns on blind watcher loops while the report-export mismatch is unresolved.

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
