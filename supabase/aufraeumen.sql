-- EINMALIG und UNWIDERRUFLICH: löscht die Tabellen früherer Fassungen samt allen Daten darin.
-- Erst ausführen, NACHDEM die neue Edge Function "depot" deployt ist. Neue Projekte brauchen dieses Skript nicht.
-- Nicht betroffen: Spieldepot, Automat, Push-Abos, Cron-Geheimnis.

begin;

-- Zuerst der Trigger: Er würde sonst beim Anlegen eines Kontos in eine gelöschte Tabelle schreiben.
drop trigger if exists standard_alerts on auth.users;
drop function if exists public.standard_alerts();

drop table if exists
  public.buchungen,
  public.positionen,
  public.alert_regeln,
  public.alert_zustand,
  public.alert_protokoll,
  public.recherchen;

commit;
