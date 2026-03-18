# RUNNER.md

## EA Project Job-Runner Rules

Ab sofort gilt für das Forex-EA-Projekt:

1. Nicht auf neue Nutzer-Nachrichten warten, wenn ein sinnvoller nächster Schritt klar ist.
2. Jede Arbeitsphase muss mindestens eines erzeugen:
   - Codeänderung
   - Compile-Lauf
   - Test-/Workflow-Arbeit
   - Update von WORKLOG.md / NEXT.md
   - Git-Commit
3. Der Scheduler-Loop muss stateful sein: Lockfile, Log, Fortschrittsaktualisierung, kein reiner Ping.
3. Statusmeldungen ohne Artefakte vermeiden.
4. Nach jedem Meilenstein sofort den nächsten konkreten Schritt in NEXT.md setzen.
5. Wenn MT4-Backtests gerade nicht sauber automatisiert starten, trotzdem weiterarbeiten an:
   - EA-Logik
   - Presets
   - Auswertungslogik
   - Testworkflow
6. Erst autoresearch einsetzen, wenn die manuelle EA-Basis stark genug ist.

## Success Condition

Der Runner arbeitet sichtbar entlang von Dateien und Commits, nicht entlang von Versprechen.
