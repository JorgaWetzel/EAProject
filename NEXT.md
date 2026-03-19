# NEXT.md

## Next Concrete Steps

1. Use the 17:10 decision window on the focused baseline rerun `XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1624`. We now know two things at once: (a) `reports/<variant>` still has no verified `StrategyTester.*`, and (b) a recursive search of the real MT4 data root found zero `StrategyTester.htm/html/xml`, so the missing report is not secretly landing elsewhere under the terminal data folder.
   - If no verified artifact appears immediately after the decision window, terminate `terminal.exe`, relaunch one single clearly named baseline rerun, and let the watcher validate ownership by period before trusting any claimed report.
   - If a report does appear, trust it only when `reports/backtest-status-latest.md` no longer warns that the parsed `period` mismatches the metadata date range.
2. Keep watching runtime logs for `[RobiTrendEA]` / `build=2026-03-18_1502-live-verify`; the latest checks still show zero hits, so rerun `scripts/watch_robi_runtime.py`, `scripts/Inspect-MT4ProfileEA.ps1`, and `scripts/Parse-MT4Report.ps1` once those lines or a fresh verified report file appear.
3. Keep the `short-arm-variant-20260319-v9` instrumentation ready, but avoid blind watcher loops while verified report ownership remains unresolved.
4. After the next verified single-run report is parsed, decide whether the next code-backed change should target the sell-path blocker (ADX/ATR/session gates) or winner monetization (RR stages / dynamic TP extensions).

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
