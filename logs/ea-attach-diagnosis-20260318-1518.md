# EA attach diagnosis — 2026-03-18 15:18 Europe/Zurich

## Scope
Diagnose, warum der aktuelle Build `XAUUSD_RobiTrendEA` trotz erfolgreichem Compile/Deploy nicht in den Live-Logs erscheint.

## Evidence checked
- Active profile marker: `C:\EAProject\profiles\lastprofile.ini`
- Active chart file: `C:\Users\JorgaWetzel\AppData\Roaming\MetaQuotes\Terminal\A742C20D3CB9E226FCACC967FB1262C8\profiles\robibacktest\chart01.chr`
- Printable string dump: `C:\EAProject\logs\chart01-strings-20260318-1516.txt`
- Terminal journal: `C:\EAProject\terminal-journal\20260318.log`
- MQL log: `C:\EAProject\mql4-logs\20260318.log`
- Profile inspection helper output: `C:\EAProject\logs\profile-inspect-20260318-1510.log`

## Findings
1. `lastprofile.ini` points to active profile `robibacktest`.
2. `robibacktest` currently contains exactly one chart file: `chart01.chr`.
3. `chart01.chr` does contain `symbol=XAUUSD`, so this is the active XAU chart profile file.
4. The extracted printable strings from `chart01.chr` show indicator/expert sections for:
   - `Smart Market Structure Concepts MT4_Update`
   - `Sync_Numb`
   - `Sync_Trend_Scanner`
   - generic `Custom Indicator` sections
5. The string dump contains no `XAUUSD_RobiTrendEA` reference and no `2026-03-18_1502-live-verify` build fingerprint.
6. `terminal-journal\20260318.log` at 15:08 after restart shows only M5 indicator loads/removals on `XAUUSD,M5`; there is no `Expert XAUUSD_RobiTrendEA ... loaded successfully` line.
7. `mql4-logs\20260318.log` also has zero hits for `XAUUSD_RobiTrendEA`, `[RobiTrendEA]`, or `build=2026-03-18_1502-live-verify`.

## Conclusion
Compile/deploy is no longer the blocking layer. The live MT4 chart/profile currently loads indicator stacks on XAUUSD but does not reference or initialize `XAUUSD_RobiTrendEA`. Therefore the new EMA-failure-exit logic cannot yet be verified with runtime evidence.

## Why this is blocked now
`chart01.chr` is a binary MT4 chart file. Blindly patching it to inject an EA reference is unsafe and not reproducible without MT4-level save/load support. The safe next action is to attach/reload the EA from inside MT4 and then re-check logs for the fingerprint.

## Required human action
In the running MT4 instance tied to data folder
`C:\Users\JorgaWetzel\AppData\Roaming\MetaQuotes\Terminal\A742C20D3CB9E226FCACC967FB1262C8`
attach `XAUUSD_RobiTrendEA` to the intended XAUUSD chart (currently the chart stack is rotating across M15/H1/M5) and allow AutoTrading if needed. Then the next agent run can verify the exact fingerprint in logs.
