# Supabase, Handelsautomat, Spieldepot

## Supabase
- SQL (wiederholbar), in dieser Reihenfolge: `schema.sql` (`push_abos`, Cron-Geheimnis im Vault, Cron-Block),
  `spieldepot.sql`, `automat.sql`. RLS „nur eigene Zeilen“, `anon` ohne Rechte.
  `aufraeumen.sql` ist einmalig und löscht Tabellen früherer Fassungen.
- `supabase/functions/depot/index.ts`: Aktionen `bot_status`, `sim_*`, `test` (Anmelde-Token) und
  `cron`/`automat`/`status` (Kopfzeile `x-cron-secret`). „Verify JWT“ aus – die Funktion prüft selbst.
- Anmeldung per E-Mail/Passwort, Registrierung aus. `body.abgemeldet` steuert die Anzeige.
- Geheimnisse nur als Function-Secrets; lokal in `.secrets/supabase-geheimnisse.txt` (gitignored).
  `config.js` enthält nur öffentliche Werte.
- Deployt wird von Hand im Supabase-Dashboard (kein CLI installiert), siehe `ANLEITUNG.md`.
- Testen ohne Deno: Funktion mit Node und nachgebauter Datenbank ausführen (Imports durch Stubs ersetzen).
- Yahoo-Suche findet nicht jede ISIN – dann Ticker verwenden.

## Handelsautomat (supabase/functions/depot/handel.ts, universum.ts)
- `handel.ts` ist reine Rechenlogik ohne Abhängigkeiten: Gebühren/Spread, FIFO-Lose, Steuern (Abgeltung inkl.
  Soli, Aktien- und allgemeiner Verlusttopf, Erstattung im Jahr, ETF-Teilfreistellung, Krypto-Haltefrist,
  Freigrenze, Rücklage + Jahresabrechnung), Strategie (Momentum, Trend-/Marktfilter, Stop-Loss, Krypto-Bremse)
  und Backtest. **Live und Backtest nutzen dieselben Funktionen** – Änderungen immer dort, nie doppelt.
- `universum.ts`: Werte nach fester Regel (DAX 40 + Nasdaq 100 + 5 ETFs + 9 Krypto) – keine handverlesenen
  Gewinner, die schönen den Backtest (Rückschaufehler).
- Tests: `node --test "tests/*.test.ts"` (Node ≥ 22.18 führt .ts direkt aus; Importe mit Endung `.ts`), läuft auch auf GitHub.
- Backtest lokal: `node scripts/backtest.ts [Jahre] [Startkapital]` (Kurse in `.cache/`, gitignored).
- Live (`supabase/automat.sql`, `index.ts` → `botLauf`): Bot-Depot `art = 'bot'`, Cron ab 16:00 Berlin (werktags bis 17:25),
  ein Lauf je Tag, Umschichtung gilt erst als erledigt, wenn 4 Plätze besetzt sind. Orders nur über `bot_buchen()`,
  Protokoll in `bot_protokoll`. Kurz anhalten: `update spieldepots set pausiert = true where art = 'bot'`.
- Kaufprüfung (Phase 4): neue Werte → `bot_pruefungen` (`offen`), der Cron prüft eine je Lauf mit Claude (`claudeFragen()`,
  `claude-opus-5-5`, max. 3 Websuchen, Ergebnis über ein Werkzeug mit `strict`,
  `pause_turn` wird fortgesetzt; Preise in `PREISE`, Kurs `USD_PRO_EUR` von Hand pflegen), danach `nachlauf = true` → zweiter Lauf am selben Tag kauft. Veto = Wert bis Wochenende gesperrt,
  der nächste rückt nach. Ohne API-Schlüssel `demo` (sofort frei); Fehler/Grenze (8 je Tag, 5 €/Monat) → Kauf ohne Prüfung.
  Aufstocken und Verkäufe werden nie geprüft.
- App: Reiter „Automat“ (`#v-bot`, `body.v-bot`, `automat.js`) zeigt das Bot-Depot über `bot_status` (Kennzahlen, Kosten, Steuern,
  Verlauf gegen MSCI World/Bitcoin, Protokoll, Prüfungen, Orders) und hat den Not-Aus (`pausiert`). Das Bot-Depot erscheint
  nicht in der Auswahl der normalen Spieldepots (`sim_status` filtert `art = 'bot'`).
- Begründung „Warum diese Werte?“: Der Umschichtungs-Eintrag (`art = 'lauf'`) speichert in `daten` Markt-Ampel (`markt` = Abstand zum
  200-Tage-Schnitt) und die besten 12 der Rangliste mit `r3`, `r6`, `vol`, `score`, `trend` und `ergebnis` (depot/markt/trend/gesperrt/
  pruefung/voll). `bot_status` liefert den letzten als `begruendung`; `automat.js` erklärt ihn für Laien. Alte Einträge ohne diese Felder
  werden mit „–“ angezeigt.
- Rechenzeit: Edge Functions brechen nach ~2 s CPU ab („CPU Time exceeded“). Im Automaten keine teuren Aufrufe je Kurstag
  (z. B. kein neues `Intl.DateTimeFormat`); ein Lauf braucht ~0,8 s.

## Spieldepot (supabase/spieldepot.sql, spiel.js)
- Tabellen `spieldepots`, `sim_orders`, `sim_regeln`, `sim_tageswerte`; Nutzer lesen Orders/Tageswerte nur.
  `bargeld` setzt ein Trigger beim Anlegen = Startkapital; ändern darf es nur `sim_buchen()` (service_role).
- Orders: Edge Function `sim_order` holt den Kurs selbst und bucht über `sim_buchen()` (Zeile gesperrt,
  prüft Spielgeld/Bestand, Meldungen im deutschen Zahlenformat über `de_zahl()`).
- `regelEntscheiden()` ist die **eine** Entscheidungslogik für den täglichen Lauf (Cron, werktags ab 17:40,
  danach Tageswert) und den Backtest (`sim_backtest`, Tagesschlusskurse, 1 Jahr, Vergleich „am Start kaufen“).
- Bestand und Einstand werden aus den Orders berechnet (Durchschnittskosten inkl. Gebühren).
- Eingabefehler als `Hinweis` → HTTP 400, sonst 500.
