// Datenzugriff: Anmeldung und Tabellen in Supabase, Kurse und Handel über die Edge Function "depot".

const sb = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

const API = (() => {
  const pruefe = ({ error }) => { if (error) throw new Error(error.message); };

  async function funktion(aktion, daten = {}) {
    const { data, error } = await sb.functions.invoke('depot', { body: { ...daten, aktion } });
    if (error) {
      let text = error.message;
      try { text = (await error.context.json()).error || text; } catch (e) { /* keine Details */ }
      throw new Error(text);
    }
    return data;
  }

  return {
    async test() { return funktion('test'); },
    // Spieldepot: Orders, Status und Backtest laufen über die Edge Function, Verwaltung direkt über die Tabellen
    async simStatus(depotId) { return funktion('sim_status', { depot_id: depotId }); },
    async simOrder(order) { return funktion('sim_order', order); },
    async simBacktest(typ, parameter, startkapital, gebuehr) { return funktion('sim_backtest', { typ, parameter, startkapital, gebuehr }); },
    async simAnlegen(name, startkapital, gebuehr) {
      const { data, error } = await sb.from('spieldepots').insert({ name, startkapital, gebuehr }).select('id').single();
      if (error) throw new Error(error.message);
      return data.id;
    },
    async simLoeschen(depotId) { pruefe(await sb.from('spieldepots').delete().eq('id', depotId)); },
    async simRegelNeu(depotId, typ, parameter) { pruefe(await sb.from('sim_regeln').insert({ depot_id: depotId, typ, parameter })); },
    async simRegelAktiv(id, aktiv) { pruefe(await sb.from('sim_regeln').update({ aktiv }).eq('id', id)); },
    async simRegelLoeschen(id) { pruefe(await sb.from('sim_regeln').delete().eq('id', id)); },
    // Handelsautomat: Status über die Edge Function, Anhalten/Fortsetzen direkt (Nutzer darf nur „pausiert“ ändern)
    async botStatus() { return funktion('bot_status'); },
    async botPausieren(depotId, pausiert) { pruefe(await sb.from('spieldepots').update({ pausiert }).eq('id', depotId)); },
  };
})();

// ---------------------------------------------------------------- Push-Mitteilungen

const pushMoeglich = () => typeof VAPID_PUBLIC_KEY === 'string' && VAPID_PUBLIC_KEY
  && 'serviceWorker' in navigator && 'PushManager' in window && 'Notification' in window;

function schluesselAusBase64(text) {
  const b = (text + '='.repeat((4 - text.length % 4) % 4)).replace(/-/g, '+').replace(/_/g, '/');
  return Uint8Array.from(atob(b), c => c.charCodeAt(0));
}

async function pushStatus() {
  if (!pushMoeglich()) return 'nicht verfügbar';
  if (Notification.permission === 'denied') return 'blockiert';
  const reg = await navigator.serviceWorker.ready;
  return (await reg.pushManager.getSubscription()) ? 'aktiv' : 'aus';
}

async function pushAktivieren() {
  if (await Notification.requestPermission() !== 'granted') throw new Error('Mitteilungen wurden nicht erlaubt.');
  const reg = await navigator.serviceWorker.ready;
  const abo = await reg.pushManager.subscribe({ userVisibleOnly: true, applicationServerKey: schluesselAusBase64(VAPID_PUBLIC_KEY) });
  const j = abo.toJSON();
  const { error } = await sb.from('push_abos').upsert({ endpoint: j.endpoint, p256dh: j.keys.p256dh, auth: j.keys.auth,
    geraet: navigator.userAgent.slice(0, 200) });
  if (error) { await abo.unsubscribe(); throw new Error(error.message); }
}

async function pushAbmelden() {
  const reg = await navigator.serviceWorker.ready;
  const abo = await reg.pushManager.getSubscription();
  if (!abo) return;
  await sb.from('push_abos').delete().eq('endpoint', abo.endpoint);
  await abo.unsubscribe();
}
