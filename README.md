# Handelsautomat

Ein Automat, der nach festen Regeln Aktien, ETFs und Kryptowährungen handelt – **zurzeit nur mit Spielgeld**.
Er läuft werktags selbstständig in der Cloud, jede Entscheidung ist in der App nachvollziehbar.
Später sollen erste echte Transaktionen mit sehr begrenztem Budget folgen.

App: https://dilldapp74.github.io/depot-dashboard/ (mit Anmeldung) · Einrichtung: [ANLEITUNG.md](ANLEITUNG.md)

## Der Automat

- **Strategie:** wöchentliche Umschichtung in die 4 Werte mit dem stärksten Momentum (DAX 40, Nasdaq 100,
  5 ETFs, 9 Kryptowährungen), Trend- und Marktfilter, täglicher Stop-Loss
- **Kosten und Steuern** wie im echten Leben gerechnet: Gebühr, Spread, Abgeltungsteuer, Verlusttöpfe, Krypto-Regeln
- **Kaufprüfung:** Claude sucht vor jedem neuen Kauf nach Nachrichten und kann ein Veto einlegen
  (ohne `ANTHROPIC_API_KEY` Demo-Modus ohne Kosten; sonst höchstens 8 Prüfungen je Tag, 5 € je Monat)
- **In der App:** Kennzahlen, Vergleich mit MSCI World und Bitcoin, „Warum diese Werte?“, Protokoll,
  Not-Aus (Anhalten), Push-Mitteilung bei Orders und Veto
- **Backtest:** `node scripts/backtest.ts [Jahre] [Startkapital]`

## Spieldepot (Nebenschauplatz)

Eigene Spielgeld-Depots mit manuellen Orders und einfachen Regeln (Sparplan, Nachkaufen, Trendfolge,
Rebalancing) samt Backtest über ein Jahr.

## Entwickeln

```bash
node --test "tests/*.test.ts"
```

```bash
python3 scripts/vorschau.py
```

Die Vorschau läuft auf http://localhost:8765 und spricht mit demselben Supabase-Projekt wie die App.
Die Symbole werden mit `python3 scripts/make_icons.py` erzeugt (braucht Pillow).

Vor jedem Push:

```bash
scripts/check_secrets.sh
```

## Als App installieren

- **Android (Chrome):** ⋮ → „App installieren“
- **Mac:** Chrome/Edge: Installieren-Symbol in der Adressleiste · Safari: Ablage → „Zum Dock hinzufügen“

Kurse von Yahoo Finance (inoffizielle Schnittstelle), teils verzögert, ohne Gewähr. Keine Anlageempfehlung.

Siehe [CLAUDE.md](CLAUDE.md) für Aufbau und Konventionen.
