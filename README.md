# Maktabati · مكتبتي — Ryoku desktop widget

A read-only desktop tile for the Maktabati library app. It shows:

- total books, currently reading, finished, and total pages read
- the current reading streak (consecutive days with reading sessions)
- a window of three rotating Arabic quotes (every 4 hours), taken from the
  library's quotes when any exist, otherwise from the built-in
  `assets/quotes-ar.json` set, on a dark panel that stays readable
- a friendly empty state when the library has no books yet

## What it runs

`bin/maktabati-stats` — a Python 3 script that opens
`~/.local/share/com.maktabati.desktop/library.db` in **read-only** mode,
queries `books`, `reading_sessions` and `quotes`, and prints one JSON object.
The Qt
service runs it with an argv array (never through a shell), polls every 60 s by
default, and parses the JSON. An optional `dbPath` setting overrides the
database location.

## What it reads / writes

- Reads: the local Maktabati SQLite database (WAL-safe read-only URI).
- Writes: nothing. No database writes, no plugin state writes, no network access.
- No credentials, tokens, network hosts, or privileged commands.

## Settings

- `refreshSeconds` (30–600, default 60)
- `dbPath` (blank = Maktabati's default location)

## Origin

Authored for this machine by Hatem Shindy. Licensed MIT.
