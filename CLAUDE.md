# Handelsautomat (Repo `depot-dashboard`)

## Ziel
Ein Handelsautomat, der nach festen Regeln Aktien, ETFs und Krypto handelt. **Alle Weiterentwicklung geht in den Automaten.**
Heute nur Spielgeld; in einiger Zeit erste echte Transaktionen mit sehr begrenztem Budget.
Das Spieldepot bleibt, ist aber nachgelagert. Ein Überblick über private Depots gehört nicht mehr dazu.

## Stack
- **Frontend:** `index.html`, `automat.js`, `spiel.js`, `api.js` – reines HTML/CSS/JavaScript, Chart.js 4.4.1 per CDN, GitHub Pages
- **Backend:** Supabase mit Edge Function `depot` (`supabase/functions/depot/`), Cron alle 5 Minuten
- **Kurse:** Yahoo Finance (inoffiziell)
- **Tests:** `node --test "tests/*.test.ts"`

Die technischen Namen `depot-dashboard` (Repo, Adresse) und `depot` (Projekt, Funktion) bleiben.

## Regeln
- **Echtes Geld:** Bisher gibt es keine Broker-Anbindung. Sie kommt nur nach ausdrücklicher Entscheidung des Nutzers,
  mit hart begrenztem Budget und Not-Aus; Zugangsschlüssel ausschließlich als Geheimnisse auf dem Server.
- Handelslogik steht nur in `handel.ts` (Live und Backtest teilen sie) – nie doppeln.
- Edge Functions: ~2 s CPU, keine teuren Aufrufe je Kurstag.
- **PWA-`id` `"/depot-dashboard/"` nie ändern.** Bei größeren Änderungen `CACHE` in `sw.js` hochzählen.
- Vor jedem Push `scripts/check_secrets.sh`.
- Die Browser-Vorschau der Claude-App registriert keine Service Worker – mit echtem Chrome prüfen.
- Code einfach und gut lesbar halten, Kommentare auf Deutsch.
- Der Nutzer ist Hobby-Entwickler: wichtige Schritte kurz erklären.

## Themen-Index (Details nur bei Bedarf lesen, spart Tokens)
- `docs/ki/supabase-automat.md` – Supabase/Edge Function, Handelsautomat, Kaufprüfung mit Claude, Spieldepot
- `docs/ki/pwa.md` – PWA/Service Worker, Handy-Layout, Bausteine aus anderen Projekten

Neues Detailwissen in die passende Datei unter `docs/ki/`, nicht hierher (Ziel: unter 4 KB).
Große Dateien (`index.html`, `index.ts`, `handel.ts`) gezielt per Suche/Zeilenbereich lesen.
