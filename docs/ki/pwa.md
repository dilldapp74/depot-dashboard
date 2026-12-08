# PWA und Wiederverwendbares

## PWA
- `manifest.webmanifest`, `icons/` (aus `scripts/make_icons.py`), `sw.js`
- **`"id": "/depot-dashboard/"` nicht ändern.** Chrome löst `id` relativ zur Domain auf, nicht zum Manifest:
  `"./"` wäre `https://dilldapp74.github.io/` – dieselbe Kennung wie das Family Kanban (gleiche Pages-Domain),
  Android meldet dann „bereits installiert“. Eine geänderte id macht installierte Apps zu Waisen.
- `sw.js`: „Netz zuerst, sonst Cache“ für Seite, Symbole und Bibliotheken; Supabase-Anfragen nie aus dem Cache.
  Offline zeigt `automat.js` den letzten Stand aus `localStorage` (`dd.botStand`, Abmelden löscht ihn).
- **Updates in der installierten App:** GitHub Pages sendet `cache-control: max-age=600`. Der Service Worker holt
  eigene Dateien deshalb mit `cache: 'no-cache'` (Nachfrage per ETag). Die Seite ruft beim Zurückkehren in die
  App `reg.update()` auf und lädt sich bei `controllerchange` einmal neu – die App hat keinen Neu-laden-Knopf.
  Neue Version ausliefern = `CACHE` hochzählen.
- `scripts/vorschau.py` liefert nur Dateien aus der festen Liste `DATEIEN` aus – neue Dateien dort **und** in `sw.js` eintragen.
- Handy-Layout (≤ 640 px): Tabellen als Karten (`data-label` an jeder Zelle), Dialoge als Vollbild,
  Eingabefelder 16 px, damit Android/iOS nicht hineinzoomen.
- Die eingebaute Browser-Vorschau der Claude-App registriert keine Service Worker – zum Prüfen
  echtes Chrome nehmen (`data-sw="aktiv"` am `<html>`).

## Wiederverwendbar aus anderen Projekten
- `~/Claude/project1/kanban`: PWA (Manifest, `sw.js` „Netz zuerst, sonst Cache“, Push-Empfang),
  Web-Push mit VAPID, Benachrichtigungs-Einstellungen, Supabase + Row Level Security, GitHub Pages
- `~/Claude/maestrale/proxy`: Muster „Geheimnisse nur auf dem Server“, App-Token, Ratenbegrenzung
- `~/Claude/lebendiges-dorf`: `check_secrets.sh`, Budget-/Kostenkontrolle für KI-Aufrufe, pytest-Aufbau
