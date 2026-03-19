# NEXT.md

## Next Concrete Steps

1. Monitor the running backtest `XAUUSD_RobiTrendEA_baseline_2024` (2024.01.01–2024.12.31). A fresh report-directory check at 10:44 CEST shows that only `reports/XAUUSD_RobiTrendEA_baseline_2024-short-diagnostic.md` exists so far; the actual baseline tester export (`.htm`/`.html`/`.xml`) is still missing. As soon as that file appears together with the associated `StrategyTester`/`tester\logs` artifacts, parse it immediately, update `reports/XAUUSD_RobiTrendEA_baseline_2024-short-diagnostic.md`, and confirm whether the 0 short trades / avg loss > avg profit pattern persists.
2. Immediately follow up with the planned comparison run (either the 2024-07-01–2025-03-31 slice or a focused short-arm variant) so we keep generating fresh reports instead of waiting on the same stagnant state.
3. Use the latest reports and telemetry to isolate the sell-path blocker (ADX, ATR, session splits, `MinADXTrendStrengthBear`, `MinATRRatioToBaselineBear`); capture the blocking condition via logging/telemetry and plan the targeted code tweak.
4. Once the direction imbalance is understood, continue improving the winner-monetization logic (RR stages, dynamic TP extensions) and trigger the next test run after implementing the code changes.

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt. Wenn ein Lauf hängt oder keine neuen Artefakte liefert, aktiv abbrechen und einen neuen klaren Test starten.
