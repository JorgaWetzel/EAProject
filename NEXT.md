# NEXT.md

## Next Concrete Steps

1. The focused baseline rerun `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1710` has now been checked both via watcher and by direct filesystem inspection; its report folder exists but still contains no `StrategyTester*` files. At the ~17:40 CEST decision window, terminate `terminal.exe` and relaunch one single clearly named baseline rerun if this remains unchanged.
   - The fresh pre-17:40 filesystem check is the final confirmation that this is not just a stale watcher snapshot.
   - After relaunch, rerun `python scripts/watch_backtest_reports.py` and trust the first report only if `reports/backtest-status-latest.md` shows no period-mismatch warning.
2. Keep watching runtime logs for `[RobiTrendEA]` / `build=2026-03-18_1502-live-verify`; the latest traces remain empty, so rerun `scripts/watch_robi_runtime.py`, `scripts/Inspect-MT4ProfileEA.ps1`, and `scripts/Parse-MT4Report.ps1` once those lines or a fresh verified report file appear.
3. Keep the `short-arm-variant-20260319-v9` instrumentation ready, but avoid blind watcher loops while verified report ownership remains unresolved.
4. After the next verified single-run report is parsed, decide whether the next code-backed change should target the sell-path blocker (ADX/ATR/session gates) or winner monetization (RR stages / dynamic TP extensions).

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
