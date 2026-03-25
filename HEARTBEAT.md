# HEARTBEAT.md

## Zweck

Ein Heartbeat ist ein echter Wiederanlauf fuer autonome Arbeit, kein bloesser Lebenszeichen-Ping.

## Pflichtablauf pro Heartbeat

1. `BOOTSTRAP.md`, `TASKS.md`, `PLAN.md`, `NEXT.md`, `WORKLOG.md` lesen.
2. Den naechsten offenen, konkreten Schritt bestimmen.
3. Einen echten Arbeitsschritt ausfuehren.
4. Ergebnis in `WORKLOG.md` protokollieren.
5. `PLAN.md` und `NEXT.md` sofort auf den neuen Stand bringen.

## Was als echter Arbeitsschritt gilt

- EA-Code aendern
- reale Logs oder Reports auswerten
- Compile/Test als Folge einer inhaltlichen Aenderung
- Workflow/Skripte/Presets verbessern
- einen echten Blocker mit Ursache, betroffenem Pfad und naechster Hypothese dokumentieren

## Was nicht zaehlt

- denselben Compile erneut laufen lassen, obwohl weder Code noch Hypothese noch Datengrundlage geaendert wurden
- reine Statusmeldungen
- "HEARTBEAT_OK", obwohl noch klare Arbeit offen ist

## Fallback

Wenn MT4-Tests gerade nicht automatisch laufen, trotzdem am besten naechsten Schritt weiterfuehren:

- Codequalitaet
- Exit-/Entry-Logik
- Presets
- Auswertungspfad
- Dokumentation

Nur wenn wirklich kein sinnvoller Schritt offen ist, antworte `HEARTBEAT_OK`.
