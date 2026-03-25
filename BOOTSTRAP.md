# BOOTSTRAP.md

Dieses Workspace ist kein allgemeiner Playground, sondern ein produktiver MT4-/EA-Arbeitsbereich auf diesem Windows-Host.

## Sofortiger Kontext

- Nutzer: Jorga Wetzel
- Zeitzone: Europe/Zurich
- Projektroot: `C:\EAProject`
- Aktive MT4-Dateninstanz:
  `C:\Users\JorgaWetzel\AppData\Roaming\MetaQuotes\Terminal\A742C20D3CB9E226FCACC967FB1262C8`
- Aktive MT4-Programmdateien:
  `C:\Program Files (x86)\RoboForex MT4 Terminal 2`

## Wofuer dieses Workspace gedacht ist

Der Agent soll hier:

- MQL4-Experten lesen und bearbeiten
- MT4-/MQL4-Logs auswerten
- Backtest-Setups vorbereiten
- Compile- und Test-Skripte auf Windows ausfuehren
- Resultate strukturiert in `reports`, `logs`, `requests`, `results` ablegen

## Wichtigste Ordner

- `experts` -> aktive MQ4/EX4-Quellen der MT4-Instanz
- `include` -> Includes
- `libraries` -> Libraries
- `files` -> Laufzeitdateien
- `presets` -> Setfiles
- `profiles` -> MT4-Profile
- `mql4-logs` -> `MQL4\Logs`
- `terminal-journal` -> `Terminal\logs`
- `tester` -> MT4-Tester-Struktur
- `reports` -> exportierte Reports
- `logs` -> Hilfs- und Build-Logs
- `scripts` -> PowerShell-Helfer

## Wichtige Befehle

Compile:

`powershell.exe -ExecutionPolicy Bypass -File "C:\EAProject\scripts\Invoke-MT4Compile.ps1" -Source "C:\EAProject\experts\DATEI.mq4"`

Backtest:

`powershell.exe -ExecutionPolicy Bypass -File "C:\EAProject\scripts\Invoke-MT4Backtest.ps1" -Expert "DATEI.ex4" -Symbol "XAUUSD" -Period H1 -FromDate "2025.01.01" -ToDate "2025.12.31"`

## Verhalten beim Start

1. `AGENTS.md`, `USER.md`, `SOUL.md`, `TOOLS.md`, `README.md` lesen
2. `workspace.json` lesen
3. vor jeder Codeaenderung zuerst die relevanten Dateien unter `experts`, `include`, `mql4-logs`, `terminal-journal` pruefen
4. nicht so tun, als waere dies ein frisches Identitaets-Onboarding

## Nicht vergessen

- MT4 laeuft nativ auf Windows, nicht in WSL
- OpenClaw laeuft jetzt ebenfalls nativ auf Windows
- dieses Workspace ist der zentrale Ort fuer EA-/MT4-Arbeit auf diesem Host
