# NEXT.md

## Next Concrete Steps

1. Treat stale-report rejection as active and working: the watcher now flags a claimed report as stale when its parsed `period` does not match the requested metadata date range. The next concrete step is to wait for the first genuinely matching export, not merely the next claimed file.
   - Current proof case: `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508/StrategyTester.XAUUSD_RobiTrendEA_baseline_2024.20260319T140441Z.htm` is now explicitly marked stale because its period is `2025.01.01 - 2025.03.31` instead of the requested `2024.01.01 - 2024.12.31`.
   - Use `reports/backtest-status-latest.md` as the canonical stale-vs-valid snapshot; do not trust a claimed report unless the warning disappears.
2. If the next export is still stale or no matching export appears, reset again to one single clean run with no competing jobs and validate ownership by period before updating any baseline/comparison conclusions.
3. Keep watching runtime logs for `[RobiTrendEA]` / `build=2026-03-18_1502-live-verify`; as soon as they appear rerun `scripts/watch_robi_runtime.py`, `scripts/Inspect-MT4ProfileEA.ps1`, and `scripts/Parse-MT4Report.ps1` so the runtime trace is aligned with the ADX/ATR gate diagnostics.
4. Keep the `short-arm-variant-20260319-v9` instrumentation ready, but avoid blind watcher loops while report ownership remains unresolved.

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
