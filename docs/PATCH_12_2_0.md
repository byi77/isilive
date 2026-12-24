# WoW 12.2.0: Stand und offene Arbeit

Branch `patch-12.2.0`, abgezweigt von `main` bei 0.9.562. Stand 2026-12-24, Vergleich 12.1.7 (71586) gegen
12.2.0 vom xPTR (71601, Interface `120200`) aus den Branches `live` und `ptr2` von `Gethe/wow-ui-source`.
Alles aus Doku und Code gelesen, **nichts im Spiel getestet**. Diese Datei entfaellt, wenn 12.2.0 erledigt ist.

## Erledigt in diesem Branch

- Defensiv-Schaetzung (Regel 268) bleibt auf Clients mit Secret Capabilities aus, der Selbsttest nennt den Grund.
  Damit fehlt dort auch die Anzeige laufender Buffs, die an derselben Schaetzung haengt.
- Der API-Abgleich (Regel 262) meldet geaenderte Secret-Regeln als `secret`, auch fuer Widget-Methoden.

## Warum die Schaetzung nicht mehr geht

12.2.0 gibt jedem Secret Value Freigaben (Scalar, Index, Format, Toggle, Color, Asset); jede Funktion verlangt eine.

1. `IsMouseOver` liefert im Key ein Secret ohne dokumentierte Freigabe, `EvaluateColorValueFromBoolean` verlangt `Toggle`.
2. Dessen Ergebnis traegt nur `Color`, `StatusBar:SetValue` (Fuellbalken und Zahlenstreifen) verlangt `Scalar`.

Die Fehler werden abgefangen, jeder Cast wuerde also verpasst und der Slot zeigte faelschlich "bereit".

## Geprueft, nach Codelage unkritisch

- `SendAddonMessage`, `SendChatMessage`: neuer Typ `ChatType`; isiLive uebergibt immer einen festen Kanal.
- `CHAT_MSG_ADDON`: `senderGUID` nur hinten angehaengt.
- TTK, Stats-Box, Mob-Prozente: Secrets gehen nur in `SetText`/`SetFormattedText`, dort gilt keine neue Regel.
- `SetDesaturated` nimmt von Addons keine Secrets mehr; isiLive uebergibt nur Klartext.
- Tooltip `SetText` ist neu `IsProtectedFunction` wie `Show` und `SetPoint`; vermutlich harmlos, im Spiel pruefen.

## Offen

- [ ] `main` in den Branch holen und den API-Abgleich gegen den dann aktuellen Testclient neu laufen lassen.
      Hat Blizzard die Freigaben geaendert (`IsMouseOver` mit `Toggle`, Auswahl-Ergebnis mit `Scalar`), kann die
      Schaetzung zurueck; dann die Sperre `HasSecretCaps` entfernen.
- [ ] Verbleibende `secret`-Zeilen pruefen und harmlose in `tools/patch_watch_ack.lua` quittieren.
- [ ] Entscheiden: Schaetzung ersetzen, streichen oder nur die Anzeige laufender Buffs behalten.
- [ ] xPTR: `/isilive selftest`, dann ein Key mit Blick auf TTK, Stats-Box, Mob-Prozente, Sync und Tooltips.
- [ ] TOC `120200`, Changelog und Version erst zum Patch-Tag und nur auf ausdruecklichen Auftrag.

## Abgleich lokal

`lua tools/check_api_surface.lua --live=<docs live> --target=<docs ptr2> --label=ptr2 --live-version=12.1.7
--target-version=12.2.0`, die Doku-Ordner holt `.github/workflows/patch-watch.yml` (Schritt "API surface check").
