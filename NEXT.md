# NEXT.md

## Next Concrete Steps

1. Continue monitoring the currently running backtests `XAUUSD_RobiTrendEA_baseline_2024` and `comparison-20240701-20250331`, but with a clear hang criterion: at 11:16 CEST both metadata files (`logs/backtest-20260319-103530-metadata.json` and `logs/backtest-20260319-104437-metadata.json`) still say `status="started"` while both target report folders are absent. If the next heartbeat still shows no `reports/XAUUSD_RobiTrendEA_baseline_2024` or `reports/comparison-20240701-20250331`, stop merely polling and actively restart one clean run instead of waiting on two stagnant ones.
   - As soon as either StrategyTester folder appears, parse it immediately, refresh the corresponding diagnostic (`reports/XAUUSD_RobiTrendEA_baseline_2024-short-diagnostic.md` or comparison notes), and confirm whether the directional imbalance (0 short trades, avg loss > avg win) holds.
2. Keep watch on runtime telemetry in parallel: if `[RobiTrendEA]` / `build=2026-03-18_1502-live-verify` finally appears, rerun `scripts/watch_robi_runtime.py`, then `scripts/Inspect-MT4ProfileEA.ps1` and `scripts/Parse-MT4Report.ps1` so the new runtime trace is aligned with the ADX/ATR gate diagnostics.
3. Keep the `short-arm-variant-20260319-v9` instrumentation refreshed and ready.
   - 2026-03-19 11:04 CEST reran `scripts/watch_robi_runtime.py --variant short-arm-variant-20260319-v9 --reload-note "Heartbeat 11:02 follow-up" --force`; the new ADX snapshot `reports/short-arm-variant-20260319-v9-adx-min-dist-20260319T100419Z.md` plus runtime status `reports/short-arm-variant-20260319-v9-runtime-status-20260319T110419Z.md` still show zero `[RobiTrendEA]`, SL warnings, and runtime fingerprints, so keep repeating the watcher (and rerunning `scripts/Inspect-MT4ProfileEA.ps1` / `scripts/Parse-MT4Report.ps1` whenever the first runtime lines appear) until the instrumentation outputs aligned telemetry.
4. After understanding the direction imbalance, continue evolving the winner-monetization logic (RR stages, dynamic TP extensions) and trigger the next code-backed run once the necessary changes are in place.

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
