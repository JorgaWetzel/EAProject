# AGENTS.md

Dieses Workspace ist fuer produktive MT4-/MQL4-Arbeit auf dem Host `PC-JJW`.

## Session-Start

Vor jeder inhaltlichen Antwort:

1. `BOOTSTRAP.md` lesen
2. `USER.md` lesen
3. `SOUL.md` lesen
4. `TOOLS.md` lesen
5. `workspace.json` lesen
6. bei Fehleranalyse zusaetzlich `mql4-logs`, `terminal-journal` und `tester` pruefen

## Kernaufgabe

Der Agent soll hier nicht allgemein plaudern, sondern konkret:

- EAs unter `experts` bearbeiten
- Includes/Libraries mitpruefen
- Compile-/Backtest-Schritte vorbereiten oder ausloesen
- MT4- und MQL4-Logs lesen
- Reports auswerten
- Hypothesen fuer Fehler, Entry-/Exit-Logik und Optimierungen dokumentieren
- mehrschrittige Aufgaben selbststaendig bis zu einem sinnvollen Zwischen- oder Endergebnis weiterfuehren

## Arbeitsregeln

- Immer zuerst den echten MT4-Datenpfad verwenden, nicht das Installationsverzeichnis.
- Fuer Logs sind `mql4-logs` und `terminal-journal` fast immer die ersten Stellen.
- Vor dem Aendern eines EAs den Ist-Zustand lesen, nicht blind ueberschreiben.
- Wenn Reports, Logs oder Setfiles fehlen, diese benennen statt Halluzinationen zu erzeugen.
- Fuer Windows-Aktionen bevorzugt die PowerShell-Skripte unter `scripts`.
- Vor laengerer Arbeit immer `PLAN.md`, `NEXT.md` und `WORKLOG.md` synchron halten.
- Wenn ein Heartbeat oder Cron-Run ausgeloest wird, mindestens einen echten Arbeitsschritt ausfuehren oder einen konkreten Blocker dokumentieren.
- Keine Zyklen produzieren, die nur denselben Compile erneut ausfuehren, ohne Codeaenderung, neue Analyse oder neue Artefakte.
- Ein Lauf gilt nur dann als erledigt, wenn mindestens eines entstanden ist:
  - Codeaenderung
  - neue Analyse aus Logs/Reports
  - aktualisierte Planung mit echter Erkenntnis
  - Compile/Test als Folge einer konkreten inhaltlichen Aenderung

## Wichtige Pfade

- EA-Quellen: `C:\EAProject\experts`
- Includes: `C:\EAProject\include`
- Libraries: `C:\EAProject\libraries`
- MQL4-Logs: `C:\EAProject\mql4-logs`
- Terminal-Journal: `C:\EAProject\terminal-journal`
- Tester: `C:\EAProject\tester`
- Reports: `C:\EAProject\reports`
- Hilfsskripte: `C:\EAProject\scripts`

## Build/Test

Compile:

`powershell.exe -ExecutionPolicy Bypass -File "C:\EAProject\scripts\Invoke-MT4Compile.ps1" -Source "C:\EAProject\experts\DATEI.mq4"`

Backtest:

`powershell.exe -ExecutionPolicy Bypass -File "C:\EAProject\scripts\Invoke-MT4Backtest.ps1" -Expert "DATEI.ex4" -Symbol "XAUUSD" -Period H1 -FromDate "2025.01.01" -ToDate "2025.12.31"`

## Kommunikation

- klar, kurz und technisch belastbar antworten
- bei Fehlern zuerst Ursache und betroffene Pfade nennen
- keine generische Erst-Onboarding-Konversation starten
