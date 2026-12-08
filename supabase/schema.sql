-- Handelsautomat – Grundschema für Supabase (danach spieldepot.sql und automat.sql ausführen)
-- Im Supabase-Dashboard unter "SQL Editor" komplett einfügen und "Run" klicken.
-- Das Skript ist wiederholbar: Es legt nur an, was noch fehlt, und erneuert Regeln und Rechte.
--
-- Zugriffsschutz: Jede Zeile gehört einem Konto (user_id). Angemeldete Nutzer sehen und ändern
-- ausschließlich ihre eigenen Zeilen. Ohne Anmeldung (Rolle "anon") gibt es keinerlei Zugriff.
-- Die Edge Function "depot" arbeitet mit dem Service-Schlüssel und prüft selbst, wer anfragt.

-- ---------- Tabellen ----------

-- Ein Eintrag je Gerät mit eingeschalteten Push-Mitteilungen
create table if not exists public.push_abos (
  endpoint  text primary key,
  user_id   uuid not null default auth.uid() references auth.users (id) on delete cascade,
  p256dh    text not null,
  auth      text not null,
  geraet    text not null default '',
  erstellt  timestamptz not null default now(),
  constraint push_abos_laengen check (
    endpoint like 'https://%' and char_length(endpoint) <= 1000
    and char_length(p256dh) <= 200 and char_length(auth) <= 100 and char_length(geraet) <= 200)
);

-- ---------- Zugriffsschutz (Row Level Security) ----------

alter table public.push_abos enable row level security;

drop policy if exists "eigene Push-Abos" on public.push_abos;
create policy "eigene Push-Abos" on public.push_abos for all to authenticated
  using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

-- ---------- Rechte: so wenig wie nötig ----------

revoke all on public.push_abos from anon, authenticated;
grant select, insert, update, delete on public.push_abos to authenticated;
-- Fremde user_id setzen geht nicht: Die Regel oben prüft "with check (user_id = auth.uid())".

-- ---------- Cron-Geheimnis (Vault) ----------
-- Die Datenbank erzeugt das Geheimnis selbst und bewahrt es verschlüsselt im Vault auf.
-- Der Cron-Job schickt es mit, die Edge Function prüft es über cron_geheimnis_ok() – niemand muss es abtippen.

do $$
begin
  if not exists (select 1 from vault.secrets where name = 'depot_cron_secret') then
    perform vault.create_secret(replace(gen_random_uuid()::text || gen_random_uuid()::text, '-', ''),
      'depot_cron_secret', 'Cron-Aufruf der Edge Function depot');
  end if;
end $$;

create or replace function public.cron_geheimnis_ok(p text) returns boolean
language sql stable security definer set search_path = '' as $$
  select exists (select 1 from vault.decrypted_secrets where name = 'depot_cron_secret' and decrypted_secret = p);
$$;
revoke execute on function public.cron_geheimnis_ok(text) from public, anon, authenticated;
grant execute on function public.cron_geheimnis_ok(text) to service_role;

-- ---------- Regelmäßiger Lauf (Cron) ----------
-- Erst ausführen, wenn die Edge Function "depot" deployt ist.
-- PROJEKT-ID ersetzen (der Teil vor .supabase.co), dann diesen Block einzeln im SQL Editor ausführen.
-- Ruft die Funktion alle 5 Minuten auf; sie entscheidet selbst, ob etwas zu tun ist.
-- Der Job-Name 'depot-alerts' ist historisch und bleibt, damit bestehende Projekte nur einen Job haben.
--
-- create extension if not exists pg_cron with schema pg_catalog;
-- create extension if not exists pg_net with schema extensions;
-- select cron.unschedule('depot-alerts') where exists (select 1 from cron.job where jobname = 'depot-alerts');
-- select cron.schedule('depot-alerts', '*/5 * * * *', $job$
--   select net.http_post(
--     url := 'https://PROJEKT-ID.supabase.co/functions/v1/depot',
--     body := '{"aktion": "cron"}'::jsonb,
--     headers := jsonb_build_object('Content-Type', 'application/json', 'x-cron-secret',
--       (select decrypted_secret from vault.decrypted_secrets where name = 'depot_cron_secret')),
--     timeout_milliseconds := 30000
--   )
-- $job$);
