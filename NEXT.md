# NEXT.md

## Next Concrete Steps

1. Continue monitoring the freshly restarted baseline run `XAUUSD_RobiTrendEA_baseline_2024` and both comparison targets (`comparison-20240701-20250331` and `comparison-20240701-20250331-rerun-20260319-1205`). The watcher path issue is now resolved: `python scripts/watch_backtest_reports.py` correctly enumerates all three variants, but none of their report directories contains `StrategyTester.*` yet and all latest metadata files still report `status="started"`.
   - Next concrete action: do not retarget the watcher again; instead wait for the first real `StrategyTester.*` artifact under one of those three report paths, then rerun `python scripts/watch_backtest_reports.py` immediately so it can parse the finished run.
   - Once a `StrategyTester.*` artifact lands under either path, confirm the watcher parsed it by checking `reports/XAUUSD_RobiTrendEA_baseline_2024-short-diagnostic.md` and the comparison summary, then note whether the directional imbalance (0 short trades, avg loss > avg win) still holds.
   - 2026-03-19 12:36 CEST reran `python scripts/watch_backtest_reports.py`; it now reports all three watched variants correctly, but still no `StrategyTester.*` files exist under `reports/XAUUSD_RobiTrendEA_baseline_2024`, `reports/comparison-20240701-20250331`, or `reports/comparison-20240701-20250331-rerun-20260319-1205`, and the latest metadata files remain `status="started"`.
2. Keep watch on runtime telemetry in parallel: if `[RobiTrendEA]` / `build=2026-03-18_1502-live-verify` finally appears, rerun `scripts/watch_robi_runtime.py`, then `scripts/Inspect-MT4ProfileEA.ps1` and `scripts/Parse-MT4Report.ps1` so the new runtime trace is aligned with the ADX/ATR gate diagnostics.
3. Keep the `short-arm-variant-20260319-v9` instrumentation refreshed and ready.
   - 2026-03-19 11:44 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 11:40 follow-up" --force`; ADX snapshot `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T104415Z.md` and runtime status `reports/short-arm-variant-20260319-v9-runtime-status-20260319T114415Z.md` refreshed while both logs still show no `[RobiTrendEA]` or SL warnings, so keep this watcher loop active until a runtime fingerprint emerges.
4. After understanding the direction imbalance, continue evolving the winner-monetization logic (RR stages, dynamic TP extensions) and trigger the next code-backed run once the necessary changes are in place.

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
