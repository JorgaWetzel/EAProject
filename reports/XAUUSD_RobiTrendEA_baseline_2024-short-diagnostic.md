# Baseline run diagnostic: direction imbalance

## Source
- Latest usable `StrategyTester` data: `reports/XAUUSD_RobiTrendEA_baseline_2024-rerun-20260319-1508/StrategyTester.XAUUSD_RobiTrendEA_baseline_2024.20260319T140441Z.summary.json`.
- Important caveat: although this file was claimed into the baseline-rerun folder at 16:01 CEST, its parsed period still covers `2025.01.01–2025.03.31` rather than the intended 2024 baseline slice. So the current diagnostic still documents the persistent exposure issue, but also proves the export-assignment problem is not fully solved yet.

## Key figures
- **Total net profit**: –9.84
- **Profit factor**: 0.73, **expected payoff**: –0.98
- **Profit trades**: 5 (long trades only), **loss trades**: 5
- **Short positions won**: 0 (0.00 %), **long positions won**: 10 (50.00 %)
- **Largest profit/loss**: +11.38 / –11.22
- **Average profit per win**: 27.21 / 5 = **+5.44**
- **Average loss per loss**: 37.05 / 5 = **–7.41** (absolute loss > profit)
- **Consecutive wins/losses**: 1 / 2

## Observations & hypotheses
1. **No short exposure**: the currently parseable report still logs zero short positions and every trade is long, so the bear path remains effectively disabled by current filters (ADX, ATR, session) in the available slice.
2. **Reward-to-risk skew**: even the profitable longs only average +5.44 while the losers average –7.41, so the exit management (RR stages, trailing) is not compensating for losing streaks. The same holds for insufficient monetization/inflexible stop adjustments.
3. **Export-assignment bug remains active**: the watcher successfully claimed a report into the baseline rerun folder, but the parsed period still reads `2025.01.01–2025.03.31`. That means we still cannot trust the claimed file as evidence for the intended 2024 baseline run until the workflow can prove the exported `StrategyTester` really belongs to the requested date slice.
4. **Instrumentation gap**: we still rely on log entries to verify whether `MinADXTrendStrengthBear` and `MinATRRatioToBaselineBear` are actually reached; once a genuinely correct baseline report arrives we should align it to the ADX/EMA telemetry to see which filter is blocking shorts.

## Next actions
- When `reports/XAUUSD_RobiTrendEA_baseline_2024/StrategyTester.htm` (and `StrategyTester.summary.json`) appear, update this diagnostic with the fresh metrics and compare the long/short split to the 2025 slice.
- If the new run still shows 0 short entries, target the bear gating (`MinADXTrendStrengthBear`, `MinATRRatioToBaselineBear`, ADXRelaxationBear) and log the reasons via debug prints so the first runtime trace proves which condition is failing.
- After diagnosing the directional imbalance, we can revisit the winner-monetization trail and ensure the profit stages genuinely amplify the outsized winners.
