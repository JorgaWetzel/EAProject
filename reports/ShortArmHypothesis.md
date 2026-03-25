# Short Arm Hypothesis (2026-03-18)



## 1. Beobachtete Asymmetrie

- `reports/StrategyTester.summary.json` (eingelesen 2026-03-18T20:06:07) verzeichnet 10 Trades, davon 5 Gewinner/5 Verlierer, einen Profitfaktor von 0.73 und ein MaxDD von 3.53 %. Die Statistik zeigt explizit

  - **10 Long Trades** (50 % Winrate, largest profit 11.38, largest loss -11.22)

  - **0 Short Trades** in der Auswertung (die Felder `shortPositionsWon`/`shortPositionsLost` bleiben bei 0)

  Daraus ergibt sich ein klares Profil: Das System versucht nur Longs, kassiert aber immer wieder Giveback, weil die Verkaufsseite eingefroren ist.



## 2. Log-Beweise aus `tester/logs/20260318.log`

- Die Zeilen **394289–398538** (2025.01.22 bis 2025.03.27) zeigen fortlaufend „Volatility regime blocked bull trade. ATR ratio=0.69‑0.85, allowed=0.85‑1.80“. Der Filter liegt also weiterhin bei `MinATRRatioToBaseline=0.85` (bull) und blockiert den Einstig bei moderater Volatilität; die Kurve sitzt im Bereich zwischen 0.70 und 0.85, also knapp unter der Schwelle.

- Gleichzeitig erscheinen die Einträge **362001–362008**, **361812–361941** usw. mit `bearTrend=1` und `bearSignal=1`, aber die unmittelbar folgenden Zeilen (z. B. 386782–398260) melden, dass der **ADX-Filter** (Min=22) den Trade abwürgt, bevor er weiterprüft. Daher sehen wir keine `Volatility regime blocked bear trade`-Logzeilen, weil die Bear-Zugänge wegen ADX/Trendstärke bzw. Session-State ganz oben in der Kontrolle landen.

- Kurzum: Das System erkennt genug Bären‑Momente, um Short-Signale zu produzieren, lässt sie aber durch mehrere aufeinanderfolgende Filter (Session, ADX, Volatility) sterben, sodass keine Short-Trades im Report auftauchen.



## 3. Hypothese

1. **Volatility-Fenster ist für Shorts und Bulls zu starr.** Obwohl `MinATRRatioToBaselineBear=0.70` heißt, sehen wir keinen entsprechenden Logeintrag, weil die ADX- und Session-Checks vorher greifen. Wenn Shorts nicht einmal bis zu `VolatilityRegimeOKForDirection(true)` kommen, bringt das separate Parameterpaar nichts. Gleichzeitig ist 0.70 für moderate ATR-Ratios knapp zu hoch, wie die Linien mit `ATR ratio=0.69` zeigen. Eine Anpassung auf ~0.65 würde dieselben Bar-Cluster zulassen.

2. **Der ADX-Filter bläst frühe Bären weg.** Die Logzeilen zeigen konstant `ADX=18.96` bis `21.28`, also knapp unter `MinADXTrendStrength=22`. In Kombination mit der Volatility-Grenze führt das dazu, dass der Short-Arm dicht bleibt, obwohl das Marktgeschehen nach einem Short-Setup riecht. Wir müssen prüfen, ob der Short-Arm eine mildere ADX-Schwelle verträgt oder ob wir einen `DelayedBearADX`-Modus brauchen.

   Der EA hat inzwischen ein separates `MinADXTrendStrengthBear`-Input (Standard 18) und loggt beide Schwellen im Build-Fingerprint. Die kommende Variante kann so diesen Wert auf ca. 16 senken und im Testerlog beobachten, ob der `ADX filter blocked bear trade` verschwindet, bevor wir die Telemetrie abschliessend auswerten.



3. **EMAFailure-Exit braucht Richtungssensitivität.** Da die EMA-Failure-Logik schon für Longs aggressiv ausgelöst wird (MinRRForEMAFailure=0.90, MinBars=12, MinEMADelta=0.03), muss eine Short-Einführung dafür sorgen, dass dieser Exit nicht sofort den neuen Short-Einstieg killt. Deshalb sollten wir die EMA-Failure-Parameter für Shorts separieren oder zumindest sicherstellen, dass die Short-Einstiegsseite immer einen eigenen `MinEMADeltaBear` bekommt.



### Konkrete Anpassungen zur Validierung

- **Minimale ATR-Schranke für Shorts**: Reduziere `MinATRRatioToBaselineBear` auf ~0.65 und füge optional `BearATRRelaxation` hinzu, damit sich das Fenster in Richtung 0.60‑0.70 erweitern kann, wenn `lastATRRatio` über mehrere Bars unter dem Baseline liegt.

- **Volatility-Regime-Logging**: Ergänze `VolatilityRegimeOKForDirection(true)` um ein `DebugLog` mit `direction`, `lastATRRatio` und `lastATRTrendLabel`, damit wir im Testerlog sehen, wann Shorts die Volatility-Prüfung passieren oder scheitern.

- **ADX vs. Sessions**: Prüfe, ob `MinADXTrendStrength` für den Short-Arm halbiert (`MinADXTrendStrengthBear ≈ 18`) oder zeitlich geglättet werden kann, damit `bearTrend=1` Events nicht vom Start weg verboten werden.

- **EMAFailure-Balance**: Erstelle separate `MinRRForEMAFailureBear`, `MinBarsForExitBear` und `MinEMADeltaBear`, damit Giveback-Protection für Shorts genauso sauber funktioniert wie für Longs, ohne die neue Seite im Ansatz wieder zu killen.



## 4. Follow-up-Testplan

1. **Preset vorbereiten**: Dupliziere `presets/XAUUSD_RobiTrendEA_v2_baseline.set` nach `presets/XAUUSD_RobiTrendEA_short-arm-test.set` und überschreibe dort

   - `MinATRRatioToBaselineBear=0.65`

   - `MinADXTrendStrengthBear=18` (neue Input, wenn notwendig)

   - ggf. `MinRRForEMAFailureBear=0.90`, `MinBarsForExitBear=12`, `MinEMADeltaBear=0.03`

2. **Backtest starten**:

   ```powershell

   powershell.exe -ExecutionPolicy Bypass -File "C:\EAProject\scripts\Invoke-MT4Backtest.ps1" -Expert "XAUUSD_RobiTrendEA.ex4" -Symbol "XAUUSD" -Period M15 -FromDate "2025.01.01" -ToDate "2025.03.31" -Preset "presets/XAUUSD_RobiTrendEA_short-arm-test.set"

   ```

3. **Report auswerten**: Nach Laufende `scripts\Parse-MT4Report.ps1` verwenden und die neuen `reports/StrategyTester.summary.json`-Felder prüfen: Short-Trade-Anzahl, Short-ProfitFactor, Drawdowns. Zusätzlich `tester/logs/20260318.log` auf neue `Volatility regime blocked bear trade` und `EMA failure exit triggered for sell` Entries scannen.

4. **Next Steps**: Basierend auf den Ergebnissen entscheiden, ob die Short-Activation hinreichend ist oder ob wir weiter mit `BearVolatilityPage=0.85` + `DelayedADX` experimentieren.



## 5. Aktueller Backtest-Snapshot (2026-03-18 20:56)

- Der M15-Short-Arm-Lauf aus `requests/backtest-20260318-204323.ini` läuft noch; die jüngsten Zeilen in `tester/logs/20260318.log` (20:34:21.813–20:34:21.873) dokumentieren weiterhin ausschließlich Long-Ereignisse: Nur Trade #9 (Buy 0.01 @ 2025.03.28 13:15) erschien, danach meldet die Engine über etwa zwei Stunden `No entry: existing open position detected`, in der Nähe von 15:54 wird `modify #9` mehrfach geloggt und ab 16:00 UTC greift der Friday-Cutoff (`sessionState=friday-cutoff`) für jede neue Bar.

- Zwischen 11:00 und 12:45 UTC liegen die Bars im `sessionState=closed`, was zusätzlich verhindert, dass der Short-Arm in dieser Zeit überhaupt geprüft wird. Ohne einen geschlossenen Long, eine andere Session-Phase oder neue `bearTrend=1`-Signale kommt der Short-Pfad nicht einmal bis zu den Volatility- oder EMA-Failure-Prüfungen, daher tauchen weiterhin keine `Volatility regime blocked bear trade`- oder `EMA failure exit triggered for sell`-Zeilen auf.

- Solange `reports/short-arm-test-20260318.*` noch nicht vorliegen, bleibt die Aufgabe: Lauf beobachten, sobald der Report erschienen ist `scripts/Parse-MT4Report.ps1` durchlaufen lassen und die Telemetrie für den Short-Arm analysieren. Wenn auch dieser Durchlauf nur Longs liefert, planen wir eine weitere Variante (z. B. weniger restriktive Session- oder ADX-Regeln), weil erst dann der Short-Arm in die Filter-Pipeline gelangen kann.



## 6. Neuer Snapshot (2026-03-18 21:02)

- Der Log-Tail um 21:02 bestätigt das gleiche Muster: `tester/logs/20260318.log` endet weiterhin bei Trade #9, danach wiederholt sich für jede neue Bar entweder `No entry: existing open position detected` oder `sessionState=friday-cutoff` ab 16 UTC. Dadurch bleibt der Short-Arm erneut unter einer bereits geöffneten Long-Position hängen und wird gar nicht erst durch die Richtungs-/Volatility-Filter geschleust.

- Die zeitliche Schliessung von 11:00–12:45 UTC (`sessionState=closed`) plus der frühe Freitag-Cutoff lassen kaum Raum, um einen Short zu prüfen; der nächste Short-Fenster müsste mindestens entweder ein zusätzliches Session-Fenster oder eine Variante ohne `UseSplitSessionWindows` sehen.

- Solange kein Report erzeugt wurde, wird das Parsing weiter verzögert. Sollte dieser Lauf erneut nur Longs liefern, ist der nächste konkrete Schritt, ein Gegenstück zu `presets/XAUUSD_RobiTrendEA_short-arm-test.set` zu bauen, das temporär folgende Anpassungen enthält:

  - Sessionfenster weiter öffnen (z. B. `UseSplitSessionWindows=false` oder `BearSessionStartUTC=08`, `BearSessionEndUTC=16`), um die geschlossenen Phasen zu überbrücken.

  - `MinADXTrendStrengthBear` auf ~18 absenken, damit Bärenmomente mit leichtem Trend nicht sofort wieder aussortiert werden.

  - `MinATRRatioToBaselineBear` ggf. auf 0.65 oder darunter absinken sowie `BearATRRelaxation` verwenden, damit moderat volatile Bars überhaupt in den Filter gelangen.

  - Die Short-Arm-Variant zudem mit klaren Log-Flags versehen, welche Filter wann greift, damit kommende Testerun-Logs die echte Blocker-Kaskade zeigen.

Diese Variant-Planung sollte bereitstehen, sobald wir den nächsten Roundtable-Backtest schieben und nach wie vor nur Long-Events sehen.







## 7. Short-Arm Variant Run (short-arm-variant-20260318-v3)

- `tester/logs/20260318.log:398721` (20:34:13.837 UTC) still shows `UseSplitSessionWindows=1`, `AvoidFridayLateSession=1` and the original session window, so the variant preset that flattens the gating never loaded despite the run name. The same inputs line reports `MinATRRatioToBaselineBear=0.65` and `BearATRRelaxation=0.05`, matching the baseline defaults rather than the preset values (0.55/0.20).

- The tail around 20:34:21.817�22:45:00 repeats `No entry: existing open position detected` and `sessionState=friday-cutoff`/`closed` while Trade #9 (modified at 2025.03.28 15:54:51) stays open. As long as the preset is ignored, the short arm never reaches the Volatility or EMA-Failure gates.

- To force future variant runs to load the preset from the MT4 data folder, `requests/backtest-20260318-213918.ini` now sets `TestExpertParameters=MQL4\Presets\XAUUSD_RobiTrendEA_short-arm-variant.set`. Once `reports/short-arm-variant-20260318-v3.*` appear, confirm the `Init complete` line logs `UseSplitSessionWindows=0`, `AvoidFridayLateSession=0` and the relaxed ATR/ADX settings; if not, rerun the variant with `-SetFile "MQL4\Presets\XAUUSD_RobiTrendEA_short-arm-variant.set"` so the widened session/volatility windows actually apply.



## 8. Short-Arm Variant Run (short-arm-variant-20260319)

- Die `Init complete`-Zeile in `tester/logs/20260319.log` (00:02:21.403 UTC) protokolliert weiterhin `UseSplitSessionWindows=1`, `AvoidFridayLateSession=1`, `MinATRRatioToBaselineBear=0.65`, `BearATRRelaxation=0.05`, `MinADXTrendStrength=22` und die bisherige MagicNumber, also wurde das Variant-Preset noch nicht geladen. Das liegt daran, dass `TestExpertParameters` im INI bisher auf `tester\files\XAUUSD_RobiTrendEA.set` zeigte und der EA deshalb auf die Standard-Inputs zurückfällt.

- `requests/backtest-20260319-000211.ini` wurde zwischenzeitlich manuell auf `tester\files\XAUUSD_RobiTrendEA_short-arm-variant-v5.set` angepasst, aber dauerhaft löst das `scripts/Invoke-MT4Backtest.ps1`: das Skript kopiert das angefragte Preset nun sowohl nach `MQL4\Presets` als auch nach `tester\files` und schreibt `ExpertParameters=MQL4\Presets\<name>` plus `TestExpertParameters=tester\files\<name>`, damit jeder neue Variant-Run wirklich die geflachten Session-/ATR/ADX-Werte lädt.

- Neue Beobachtung (`short-arm-variant-20260319-v2` / `requests/backtest-20260319-001929.ini`): `terminal-journal/20260319.log` (00:19:30.767) bestätigt, dass MT4 mit dieser Konfiguration gestartet wurde und die INI sowohl `ExpertParameters=MQL4\Presets\XAUUSD_RobiTrendEA_short-arm-variant-v5.set` als auch `TestExpertParameters=tester\files\XAUUSD_RobiTrendEA_short-arm-variant-v5.set` enthält, aber `tester/logs/20260319.log` (Zeilen 30 und 5768) loggt weiterhin `UseSplitSessionWindows=1`, `AvoidFridayLateSession=1`, `MinATRRatioToBaselineBear=0.65` und `MinADXTrendStrength=22`. Damit bleibt die Variant-Section im `Init complete`-Fingerprint unsichtbar; offenbar lädt der Tester noch `tester/XAUUSD_RobiTrendEA.ini` oder eine gecachte Eingabekopie, bevor `TestExpertParameters` greifen kann. Der nächste Debug-Schritt ist daher, diese INI-/Preset-Zuordnung nachzuvollziehen und die Datei zu ersetzen, damit die `Init complete`-Zeile endlich die entspannten Session-/ATR-/ADX-Werte meldet und wir die Reports/Telemetrie danach auswerten können. Diese Beobachtung dokumentiere ich hier, damit der nächste Loop die eigentliche Parameterquelle überprüft, statt nur die gleiche Konfiguration erneut zu starten.

- Nächster Schritt: Das aktuell laufende `short-arm-variant-20260319`-Testset bestätigt inzwischen, dass `Init complete` (Zeile 28721 in `tester/logs/20260319.log`) `sessionUTC=1-23`, `MinADXTrendStrengthBear=18`, `MinATRRatioToBaselineBear=0.55` und die relaxierten EMA-Failure-Werte loggt, aber die folgenden Bars (Zeilen 28722–28741) werden immer noch vom ADX-Filter bei ADX≈15.76 (Min=18) abgewiesen. Bevor wir endgültige Reports/Telemetrie auswerten, senken wir `MinADXTrendStrengthBear` auf ~16 (oder fügen ein ADX-Relax ein) und starten die Variant erneut via `scripts/Invoke-MT4Backtest.ps1`, damit die ersten Bars mit moderatem Trend endlich den Entry-Pfad durchlaufen; erst danach macht es Sinn, den Bericht/Telemetrie zu parsen.

- Ergänzende Beobachtung: Der Build-Fingerprint mit `sessionUTC=1-23` beeinflusst nun auch den ersten neuen Bar: `tester/logs/20260319.log:28761` meldet `First new-bar evaluation reached... sessionUTC=1-23 ... bearATRRelax=0.20`. Danach folgen Logzeilen (z. B. 30391, 30403, 30411) wo `Volatility regime allowed bear trade. ATR ratio=0.98‑1.11, allowed=0.35‑1.80, relax=0.20` erscheint, was beweist, dass die Variante nun wirklich die entspannten Volatility-Filter lädt. Der verbleibende Blocker ist also der ADX-Wert um 15.7, daher sollten wir das `MinADXTrendStrengthBear`-Input vor dem nächsten Backtest noch weiter lockern.



## 9. Short-Arm Variant Run (short-arm-variant-20260319-v3)

- 2026-03-19 00:55:00 Variant run triggered via `scripts/Invoke-MT4Backtest.ps1 -SetFile presets/XAUUSD_RobiTrendEA_short-arm-variant-v5.set -ReportName short-arm-variant-20260319-v3` (`requests/backtest-20260319-005500.ini`). `TestExpertParameters` and the in-data-root `tester/XAUUSD_RobiTrendEA.ini` now contain the intended flattened session and relaxed ATR/ADX values, but the new `Init complete` (lines 11506/00:55:10) still logs `sessionSplit=1:7-11,1:12-17,friCutoff=1:16`, `UseSplitSessionWindows=1`/`AvoidFridayLateSession=1` and the default `MinATRRatioToBaselineBear=0.65`/`MinADXTrendStrength=22`. The `inputs:` line also repeats the baseline bundle instead of the preset values.

- Diese Beobachtung belegt: Die Tester-Konfiguration lädt weiterhin die Defaults, obwohl die variant-Preset-Dateien auf Platte vorliegen. Der nächste Debug-Schritt ist somit, die `ExpertParameters`/`TestExpertParameters`-Resolution gemeinsam mit der `tester/XAUUSD_RobiTrendEA.ini`-Herrichtung zu prüfen (z. B. durch direkte Sichtung der aktiven `tester`-INI nach Laufstart oder durch instrumentierte Logging der tatsächlich geladenen Eingaben) und die Quelle der `UseSplitSessionWindows=1`/`AvoidFridayLateSession=1`-Werte zu finden, bevor die Report-Parsing-Phase überhaupt Sinn ergibt.



## 10. Short-Arm Variant Run (short-arm-variant-20260319-v5)

- `tester/logs/20260319.log:34585` (2025.01.02 01:00:00) dokumentiert die neue `Init complete`-Zeile mit `sessionUTC=1-23`, getrennten EMA-Failure-Schwellen (MinRR 0.90/0.75, MinBars 12/8, MinDelta 0.030/0.015), `minADX=18.00`, `minADXBear=16.00` und `bearATRRelax=0.20`, sodass die Variant-Inputs endlich im Fingerprint auftauchen.
- Die Zeilen 30391/30403/30411 liefern `Volatility regime allowed bear trade`-Einträge mit ATR ratio=1.11/1.00/0.98, `allowed=0.35-1.80` und `relax=0.20`, was bestätigt, dass die gelockerten Bear-Volatility-Fenster aktiv sind.
- Die ersten Bars um 2025.01.02 07:00 (00:02:24.518) melden weiterhin `ADX filter blocked trade. ADX=15.76, min=18.00`, also blockiert der ADX-Filter mit 18er-Schwelle die Entry-Checks so lange, bis ADX deutlich über 15.8 steigt; wir müssen nach Run-Ende entscheiden, ob `MinADXTrendStrengthBear` weiter auf ~15 fällt oder ein ADX-Relax die Blockade auflöst.
- Die aktuellsten Zeilen rund um 2025.03.28 14:30–22:58 (Log-Tail) bestätigen, dass der Run weiterhin Long-only bleibt: Trade #41 wird modifiziert, #42 geöffnet und geschlossen, und danach häufen sich `No entry: existing open position detected`-Einträge bis zum letzten Log, ohne dass die Bärenseite aktiviert wird. Die ADX-Blockade bei ~15.7 besteht weiter, somit hat der Short-Arm noch keinen Zugriff auf die Volatility- oder EMA-Failure-Prüfungen. Das beobachten wir, bevor wir nach Laufende die Report-/Telemetrie-Auswertung starten und ggf. `MinADXTrendStrengthBear≈15` oder ein Relax-Merkmal testen.
- Solange der Run noch läuft, warten wir auf `reports/short-arm-variant-20260319-v5.*`. Sobald die Report-Dateien existieren, `scripts/Parse-MT4Report.ps1` ausführen, barsSinceEntry/emaDelta/ATR ratio und ADX-Ereignisse dokumentieren, die Erkenntnisse in diese Hypothese und in den Worklog übertragen und ggf. die nächste Variante (z. B. `MinADXTrendStrengthBear≈15` oder ein ADX-Relax) vorbereiten.
- 2026-03-19 02:47:00 Statuscheck: `reports/short-arm-variant-20260319-v5.*` sind noch nicht aufgetaucht, und die aktuelle Spitze von `tester/logs/20260319.log` (2025.03.28 14:30–22:58) zeigt immer noch ausschließlich Long-Trades (#41/#42) und danach `No entry: existing open position detected`. Damit bleibt der ADX-Filter bei etwa 15.7 der einzig dokumentierte Blocker; solange der Run nicht abgeschlossen ist, warten wir weiter auf das Report-Parsing und bereiten ggf. `MinADXTrendStrengthBear≈15` oder ein ADX-Relax als nächste Variante vor.


## 11. Short-Arm Variant Run (short-arm-variant-20260319-v6)

- Der Run nutzt presets/XAUUSD_RobiTrendEA_short-arm-variant-v6.set mit UseSplitSessionWindows=0, SessionUTC=1-23, MinADXTrendStrengthBear=15.0, MinATRRatioToBaselineBear=0.55 und BearATRRelaxation=0.20, ansonsten entspricht er dem vorherigen Short-Arm-Variant-Profil.
- Aus den Logzeilen 	ester/logs/20260319.log:28722-28990 wurden 655 ADX filter blocked trade-Zeilen mit min=18.00 extrahiert. Die ADX-Werte liegen zwischen 10.97 und 17.99, der Mittelwert beträgt 15.42, der Median 15.76. Die absoluten Haeufigkeiten pro Integer sind: 10→4, 11→12, 12→48, 13→72, 14→104, 15→150, 16→129, 17→136 (keine Zeile erreichte 18+).
- Die Blockade zeigt deutlich, dass der Filter immer noch die alte MinADXTrendStrength=18 greift. Da ADX selbst im Short-Setup selten ueber 16 steigt, bleibt der Short-Arm ohne Chance. Der naechste Schritt muss daher entweder 1) eine echte MinADXTrendStrengthBear von ca. 15.0 sicherstellen oder 2) eine ADXRelaxationBear-Logik einbauen, die die Schwelle nach mehreren Bars mit ADX>15 automatisch freischaltet.
- Solange eports/short-arm-variant-20260319-v6.* noch fehlen, dienen diese Log-Statistiken als einzige Entscheidungsgrundlage; sobald der Report da ist, sollte das Parsing erneut mit Fokus auf arsSinceEntry/maDelta/ADX erfolgen und die neue Schwelle verifiziert werden.
## 12. Runtime-Trace-Check (short-arm-variant-20260319-v9, 2026-03-19 06:32 CEST)

- Terminal-Journal (C:\EAProject\terminal-journal\20260319.log) und mql4-log (C:\EAProject\mql4-logs\20260319.log) liefern weiterhin 0 Treffer f�r [RobiTrendEA] oder uild=2026-03-18_1502-live-verify; per Select-String bleibt die Instrumentierung also im Dunkeln.
- scripts/Inspect-MT4ProfileEA.ps1 (06:32 CEST) best�tigt, dass obibacktest/chart01.chr auf XAUUSD_RobiTrendEA referenziert, aber TerminalJournalHitCount und Mql4LogHitCount bleiben bei 0 und die BlockerAssessment-Zeile ermahnt: keine Runtime-Traces vorhanden.
- Der letzte ADX filter blocked trade-Eintrag in 	ester/logs/20260319.log ist Zeile 34367 (2025.03.27 03:45:00 UTC, ADX=16.08, min=18.00); seitdem habe ich keine neuen Blockzeilen mehr gesehen, also bleibt der Run beim alten Gate festsitzen.
- Solange wir keine [RobiTrendEA]-Zeile sehen, l�sst sich die Telemetrie nicht validieren. Der n�chste konkrete Schritt ist ein dokumentierter Chart-Reload/Terminal-Neustart (mit Timestamp) plus erneutes scripts/Inspect-MT4ProfileEA.ps1, und erst wenn der Build-Tag erscheint, startet scripts/Parse-MT4Report.ps1.

