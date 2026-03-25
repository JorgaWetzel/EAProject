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
4. Statusmeldungen ohne Artefakte vermeiden.
4. Nach jedem Meilenstein sofort den nächsten konkreten Schritt in NEXT.md setzen.
5. Wenn MT4-Backtests gerade nicht sauber automatisiert starten, trotzdem weiterarbeiten an:
   - EA-Logik
   - Presets
   - Auswertungslogik
   - Testworkflow
6. Erst autoresearch einsetzen, wenn die manuelle EA-Basis stark genug ist.
7. Reines Compile-Spinning ist verboten. Ein Compile ohne neue Code- oder Analysebasis darf nur einmal zur Verifikation laufen, nicht endlos.
8. `PLAN.md` ist die Checkliste fuer die mittlere Frist, `NEXT.md` fuer den naechsten konkreten Schritt, `WORKLOG.md` fuer den Nachweis.
9. Jeder Runner-Lauf muss vor dem Beenden entweder:
   - eine Aufgabe in `PLAN.md` weiterbringen,
   - einen neuen Befund in `WORKLOG.md` eintragen,
   - oder einen klaren Blocker dokumentieren.

## Success Condition

Der Runner arbeitet sichtbar entlang von Dateien und Commits, nicht entlang von Versprechen oder Leerlauf-Zyklen.
