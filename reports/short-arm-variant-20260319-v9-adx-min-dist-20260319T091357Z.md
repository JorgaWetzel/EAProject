# ADX min distribution snapshot for short-arm-variant-20260319-v9

- generated: 2026-03-19T09:13:57Z UTC
- log: tester\logs\20260319.log
- total ADX block rows: 3490

## Distribution by min threshold (sorted)
- min=18.00: 655 blocked trades (18.8% of total), avg ADX=15.42
- min=22.00: 2835 blocked trades (81.2% of total), avg ADX=17.89

## Observations
- first matching log line: 0	00:02:24.518	2025.01.02 07:00:00  XAUUSD_RobiTrendEA.ex4 XAUUSD,M15: [RobiTrendEA] ADX filter blocked trade. ADX=15.76, min=22.00
- majority of blocks still reference legacy min thresholds; watch for new min values once the variant relaxes the gate.
