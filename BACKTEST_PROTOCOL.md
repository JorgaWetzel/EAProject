# BACKTEST_PROTOCOL.md

## Goal
Backtests dürfen nicht nur gestartet, sondern müssen als auswertbare Artefakte enden.

## Mindest-Artefakte pro Testlauf
- HTML- oder vergleichbarer MT4-Report in `reports/`
- JSON-Zusammenfassung via `scripts/Parse-MT4Report.ps1`
- kurzer Eintrag in `WORKLOG.md`
- wenn sinnvoll: Vergleich mit vorherigem Stand in `results/`

## Mindestmetriken
- Total Net Profit
- Profit Factor
- Expected Payoff
- Maximal/Relative Drawdown
- Total Trades
- Profit/Loss Trades

## Entscheidungsregel
Ein EA-Stand gilt nicht als "besser", nur weil er logisch besser klingt.
Er gilt erst dann als besser, wenn die Backtest-Metriken das stützen.

## Current Blocker
Die CLI-/INI-Auslösung des MT4-Backtests ist noch nicht stabil genug. Solange das so ist:
- weiter EA verbessern
- Auswertungspfad fertig halten
- sobald ein GUI-Testreport vorliegt, sofort parsen und bewerten
