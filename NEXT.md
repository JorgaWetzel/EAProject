# NEXT.md

## Erledigter Schritt
- **SAR/Trailing/Spread Backtest 2024 abgeschlossen** (2026-03-25)
- Report: `reports/XAUUSD_RobiTrendEA_sar_trailing_2024/StrategyTester.htm`
- Ergebnis: Profit Factor 0.86 (leichte Verbesserung vs. Baseline 0.73), aber netto -57.64

## Infrastruktur-Fix (WICHTIG)
`Invoke-MT4Backtest.ps1` muss angepasst werden: MT4 ignoriert absolute Pfade in `TestReport`.
**Fix:** `TestReport` als relativen Namen übergeben, danach Report aus dem MT4 Data Folder kopieren.
- MT4 schreibt Report immer nach: `C:\Users\JorgaWetzel\AppData\Roaming\MetaQuotes\Terminal\A742C20D3CB9E226FCACC967FB1262C8\<ReportName>.htm`

## Nächste Schritte

### 1. SAR-Parameter optimieren (Priorität: HOCH)
Der aktuelle SAR-Filter (Step=0.56, Max=9.0) verbessert zwar den Profit Factor, aber die Win-Rate
ist zu tief (42%). Mögliche Anpassungen:
- `SAR_Step` reduzieren (z.B. 0.02 Standard, oder 0.1) → weniger Fehlsignale
- `SAR_Max` anpassen (Standard 0.2, aktuell 9.0 ist sehr hoch)
- SAR-Filter eventuell nur für Short-Trades aktivieren (Short 40.48% vs Long 44.16%)

### 2. Trailing Stop adjustieren
- Aktuell: `FixedTrailingStopPoints=25`
- Short-Trades verlieren öfter → möglicherweise Trail zu eng
- Test: 50 oder 100 Points

### 3. Direkten Vergleich 2024 herstellen
- Baseline-Run für 2024 (ohne SAR-Filter) starten um apple-to-apple Vergleich zu haben
- Aktueller Baseline ist 2025 Q1 mit nur 10 Trades → nicht repräsentativ

### 4. Invoke-MT4Backtest.ps1 fixen
Relativen Report-Pfad verwenden + Post-Copy implementieren.

## Erkenntnisse
- SAR_Step=0.56 ist sehr aggressiv (Standard MT4 ist 0.02)
- Win-Rate Short < Win-Rate Long → Short-Arm Hypothese bestätigt sich weiter
- Spread-Filter (MaxSpreadPointsHard=80) hat bei 161 Trades kaum gefiltert

## Rule
Warten auf denselben unveränderten Lauf/Logzustand gilt nicht als Fortschritt.
Wenn der Lauf nach angemessener Zeit (ca. 30 Minuten) keine Artefakte liefert, aktiv abbrechen und neu starten.
