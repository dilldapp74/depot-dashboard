# Handelsautomat – Einrichtung mit Supabase

Der Automat läuft damit rund um die Uhr in der Cloud, die App auf Mac und Android – im kostenlosen Tarif.

**Projekt:** `depot` (ID `ulxfxsirinucxxprlwjd`, Region Frankfurt) im Konto von dilldapp74.

## Einmalig: Umstellung auf „nur Automat“
Reihenfolge einhalten:
1. Änderung nach `main` übernehmen (GitHub Pages liefert die neue App aus).
2. Edge Function `depot` neu deployen (`index.ts`, `handel.ts`, `universum.ts`; die alte `bestand.ts` entfällt).
3. `supabase/aufraeumen.sql` ausführen. **Löscht die alten Tabellen samt Inhalt unwiderruflich.**

## Eingerichtet
- Projekt in Frankfurt, Datenbank aus `schema.sql`, `spieldepot.sql`, `automat.sql`
- Edge Function `depot`, „Verify JWT“ aus (prüft selbst)
- Cron `depot-alerts` alle 5 Minuten (liest das Geheimnis aus dem Vault; der Name ist historisch)
- Registrierung neuer Konten abgeschaltet, Site URL `https://dilldapp74.github.io/depot-dashboard/`
- `config.js` mit Project URL und Publishable Key

## Nur du (Passwörter und geheime Schlüssel gibt Claude nicht ein)
1. **Konto anlegen:** Authentication → Users → **Add user → Create new user**, **Auto Confirm User** anhaken.
2. **Push-Schlüssel hinterlegen:** Edge Functions → **Secrets** → Name `VAPID_PRIVATE_KEY`,
   Wert aus `.secrets/supabase-geheimnisse.txt` (nur auf deinem Mac).

## Optional: echte Kaufprüfungen statt Demo-Modus
1. Auf https://platform.claude.com einen API-Schlüssel anlegen und etwas Guthaben aufladen
   (getrennt vom Claude-Abo; die Prüfungen sind auf 5 € im Monat gedeckelt).
2. Supabase → Edge Functions → **Secrets** → Name `ANTHROPIC_API_KEY`, Wert = der Schlüssel.

## Auf den Geräten
App öffnen, installieren, anmelden und unter ⚙ **Push aktivieren**.

## Prüfen und Fehlersuche
- **Cron-Läufe:** Integrations → Cron → Jobs → `depot-alerts` → History
- **Diagnose:** im SQL Editor
  ```sql
  select net.http_post(url := 'https://ulxfxsirinucxxprlwjd.supabase.co/functions/v1/depot',
    body := '{"aktion": "status"}'::jsonb,
    headers := jsonb_build_object('Content-Type', 'application/json', 'x-cron-secret',
      (select decrypted_secret from vault.decrypted_secrets where name = 'depot_cron_secret')));
  -- ein paar Sekunden später:
  select status_code, content from net._http_response order by id desc limit 1;
  ```
  Antwort `yahoo: "erreichbar"` = Kurse kommen an, `push: true` = Push-Schlüssel ist gesetzt.

## Neu aufsetzen (anderes Projekt)
1. Neues Projekt, dann im SQL Editor nacheinander `supabase/schema.sql`, `spieldepot.sql`, `automat.sql`.
2. `supabase/functions/depot/` als Edge Function `depot` deployen, „Verify JWT“ aus.
3. Cron-Block am Ende von `schema.sql` mit der neuen Projekt-ID ausführen.
4. Registrierung abschalten, Site URL setzen, `config.js` anpassen, Schritte „Nur du“.

## Gut zu wissen
- Kostenlose Supabase-Projekte werden nach etwa einer Woche ohne Nutzung pausiert. Im Dashboard
  lassen sie sich mit einem Klick wieder starten.
- **Abmelden** in der App schaltet Push auf diesem Gerät ab und löscht den gespeicherten Stand dort.
