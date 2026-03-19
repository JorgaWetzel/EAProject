# NEXT.md

## Next Concrete Steps

1. Use the new explicit flat-export binding in the report watcher: when MT4 next writes `C:\EAProject\reports\StrategyTester.htm`, run `python scripts/watch_backtest_reports.py --variants <target-variant> --flat-target <target-variant>` so the flat export is copied into the intended variant folder instead of being misassigned or ignored.
   - Primary target should be the next clean baseline/comparison run that finishes after this workflow fix.
   - The watcher no longer needs to guess which variant owns a flat `StrategyTester.htm`; `--flat-target` is now the controlled mechanism.
2. After the next real flat export is claimed into its variant folder, let `scripts/watch_backtest_reports.py` parse it immediately and verify whether the intended slice still shows the direction imbalance (especially `shortPositionsWon=0` and avg loss > avg win for the baseline diagnostic).
3. Keep watch on runtime telemetry in parallel: if `[RobiTrendEA]` / `build=2026-03-18_1502-live-verify` appears, rerun `scripts/watch_robi_runtime.py`, then `scripts/Inspect-MT4ProfileEA.ps1` and `scripts/Parse-MT4Report.ps1` so the runtime trace is aligned with the ADX/ATR gate diagnostics.
4. Keep the `short-arm-variant-20260319-v9` instrumentation ready, but do not spend turns on blind watcher loops while the report-export mismatch is the main blocker.

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
