# EAProject

Gemeinsamer Arbeitsbereich fuer MT4 auf Windows und OpenClaw in WSL.

## Ziel

- MT4 bleibt nativ auf Windows.
- OpenClaw arbeitet in WSL direkt auf denselben Dateien.
- Reports, Logs und Testanfragen liegen zentral unter `C:\EAProject`.

## Wichtige Pfade

- Projektroot: `C:\EAProject`
- WSL-Pfad: `/mnt/c/EAProject`
- Aktive MT4-Instanz: `C:\Program Files (x86)\RoboForex MT4 Terminal 2`
- Aktiver MT4-Datenordner: `C:\Users\JorgaWetzel\AppData\Roaming\MetaQuotes\Terminal\A742C20D3CB9E226FCACC967FB1262C8`

## Verknuepfte Ordner

- `experts` -> `MT4 dataRoot\\MQL4\\Experts`
- `include` -> `MT4 dataRoot\\MQL4\\Include`
- `libraries` -> `MT4 dataRoot\\MQL4\\Libraries`
- `files` -> `MT4 dataRoot\\MQL4\\Files`
- `presets` -> `MT4 dataRoot\\MQL4\\Presets`
- `profiles` -> `MT4 dataRoot\\profiles`
- `mql4-logs` -> `MT4 dataRoot\\MQL4\\Logs`
- `terminal-journal` -> `MT4 dataRoot\\logs`
- `terminal-logs` -> `MT4 dataRoot\\logs`
- `tester` -> `MT4 dataRoot\\tester`

## Lokale Arbeitsordner

- `reports` fuer exportierte HTML/XML/CSV Reports
- `logs` fuer Compile- und Hilfslogs
- `requests` fuer ausloesende Dateien und erzeugte INI-Dateien
- `results` fuer zusammengefasste Resultate
- `scripts` fuer Windows-Helferskripte

## Typischer Ablauf

1. OpenClaw bearbeitet in WSL Dateien unter `/mnt/c/EAProject/experts`.
2. Compile ueber:

   `powershell.exe -ExecutionPolicy Bypass -File "C:\EAProject\scripts\Invoke-MT4Compile.ps1" -Source "C:\EAProject\experts\MyEA.mq4"`

3. Backtest ueber:

   `powershell.exe -ExecutionPolicy Bypass -File "C:\EAProject\scripts\Invoke-MT4Backtest.ps1" -Expert "MyEA.ex4" -Symbol "XAUUSD" -Period H1 -FromDate "2025.01.01" -ToDate "2025.12.31"`

## WSL Interop

Windows-Programme koennen aus der Ubuntu-WSL direkt gestartet werden.

Beispiele in WSL:

- `cmd.exe /C echo ok`
- `powershell.exe -Command "Write-Output hello"`
- `pwsh.exe -Command "Get-ChildItem C:\EAProject"`

## Hinweise

- `Invoke-MT4Backtest.ps1` erzeugt eine MT4-Tester-INI und startet `terminal.exe`.
- Falls ein Broker-build spezielle Testeroptionen erwartet, kann die INI in `requests` angepasst werden.
- Telegram/WhatsApp/OpenClaw koennen denselben Arbeitsordner lesen, ohne dass Dateien kopiert werden muessen.
