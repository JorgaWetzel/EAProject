# NEXT.md

## Next Concrete Steps

1. Treat report ownership validation as the active blocker: the watcher can now claim flat `StrategyTester*` exports into a variant folder, but the latest claimed baseline-rerun file still parses as the 2025.01.01–2025.03.31 slice instead of the intended 2024 baseline run. The next concrete step is to prove report ownership, not just report presence.
   - For the next claimed report, verify the parsed `period` against the requested metadata dates before trusting it as baseline/comparison evidence.
   - If the period mismatches again, assume MT4 is still exporting an older/stale tester result and reset to a single clean run with no competing jobs before parsing further.
2. Keep the refreshed `reports/XAUUSD_RobiTrendEA_baseline_2024-short-diagnostic.md` as the current evidence file, but treat it as documenting the persistent exposure issue plus the export-assignment bug, not as a trustworthy 2024 baseline result.
3. Keep watching runtime logs for `[RobiTrendEA]` / `build=2026-03-18_1502-live-verify`; as soon as they appear rerun `scripts/watch_robi_runtime.py`, `scripts/Inspect-MT4ProfileEA.ps1`, and `scripts/Parse-MT4Report.ps1` so the runtime trace is aligned with the ADX/ATR gate diagnostics.
4. Keep the `short-arm-variant-20260319-v9` instrumentation ready, but avoid blind watcher loops while report ownership remains unresolved.

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
