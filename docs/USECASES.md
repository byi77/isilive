# isiLive Anwendungsfaelle

Versionsbasis: `0.9.560`
Zuletzt aktualisiert: `2026-12-05`

Audit-Zwischenstand (2026-10-30, unveroeffentlicht): Deterministische Regressionen pruefen abgelehnte Same-Realm-Aliase, mehrdeutige und unresolved Owner-Hinweise, Party-Wechsel im laufenden Key mit Datenerhalt sowie veraltete Sync-Snapshots nach Updates und Clears. Die Folgefindings aus Audit und Nachaudit sind als deterministische Regressionen abgedeckt und behoben; das Nachaudit brach vor der Pruefung von Events/Tracker, Factory/Core, UI und Locale ab. Reproduktionen verwenden simulierte Blizzard-APIs; ein Ingame-Nachweis liegt nicht vor.

Folgeaudit (0.9.456): Deterministische Regressionen pruefen numerische Sendeablehnung mit erfolgreichem Retry, leere KEY-/HELLO-Felder, Ghost-Owner-Hinweise, partielle Inspect-Antworten mit spaeterem RIO 0, maskierten Ziel-Todesstatus und ein beim Weltwechsel nachgeholtes Kampfende. Ein synthetisches Regeldokument beweist die Ablehnung fehlender Detailbloecke; die Center-Notice prueft Artwork und Zauber-Icon-Fallback.

Pace-/TTK-Fixes (0.9.455): Ein Bosskill ohne lesbaren Forces-Checkpoint
sperrt Lernen und Tempoziel fuer diesen Run; bestehende Referenzen bleiben
erhalten und ein neuer Run kann wieder lernen. Viele kleine Forces-Schritte
erzeugen Zeit-Tempo-Samples; ein identischer Replay zeigt keinen falschen
Rueckstand. TTK nimmt ein verifiziertes laufendes Gefecht nach Reload mit
der neuen Beobachtungszeit wieder auf, unabhaengig von der Event-Reihenfolge
des M+-Timers. Einschalten im Kampf und Anzeige-Defaults starten genau einen
Ticker samt Health-Beobachtung; Ausschalten und Raid-Eintritt beenden beide.
Raid-Events und der TTK-Testmodus erzeugen im Raid keine Unit-/Nameplate-
Abfragen oder Diagnoseausgaben. Ausgeschlossene Anzeigen verursachen ueber
den Diagnosepfad keine Nameplate-Scans; der Schriftzuschlag bleibt auch nach
mehreren Updates und geaenderter Overlay-Schriftgroesse erhalten.

BL-Nachbesserung (2026-10-20): Der Debuff-Scan fragt die gepflegten
Sated-IDs zuerst ueber `GetPlayerAuraBySpellID` ab. Wenn beide Listen-APIs
werfen, muss ein direkt lesbarer Debuff weiterhin Countdown, Zehn-Sekunden-
Vorwarnung, Ready-Ansage und Erinnerung liefern, sichtbar wie hidden.
Fehler und maskierte Ablaufzeiten beweisen keine Bereitschaft. Der BL-Dump
zeigt die direkten Abfragen je Spell-ID fuer die noch offene Live-Pruefung.

Review-Fixes (2026-10-17): Layoutklicks im Kampf uebernehmen weiterhin den
gewuenschten Modus. Mark-T/H behaelt dabei seine sichere Sichtbarkeit,
Groesse und Verankerung bis zum naechsten sichtbaren Render ausserhalb des
Kampfs; bei verborgenem Fenster erfolgt dies beim Wiedereroeffnen. Ein
Reload im laufenden Key stellt den Timer samt Level, Zeitlimit und Toden
aus lesbaren Live-APIs wieder her. Unaufgeloeste Daten erzeugen keinen
geratenen Zustand; ein bereits beendeter oder zurueckgesetzter Run bleibt aus.

Seelenernter-Warnung (0.9.429): Mit aktivierter VIP-Option erscheint das
Kreuz direkt nach DT fuer sieben Sekunden und erneut in den letzten sieben
Sekunden bis zur naechsten DT-Bereitschaft. Bei einem 45-Sekunden-Cooldown
bleibt Seelenernter zwischen Sekunde 7 und 38 ohne Kreuz; Putrefys Kreuz
erscheint wie bisher ab Sekunde 30. Recasts ersetzen die alten Timer;
Refreshs verlaengern keine Frist und jede Warnphase endet unabhaengig.

Settings-Anzeigefix (0.9.428): Alle Klanghinweis-Labels und Beschreibungen
bleiben nach Refresh und Sprachwechsel neben beziehungsweise unter den
Controls mit Abstand zum Play-Button. Mausrad und Abschnittsspruenge
aktualisieren Scrollposition, rechten Balken und aktive Navigation gemeinsam.
Die deterministischen Settings-Tests pruefen die Textanker nach Refresh und
den erhaltenen Scroll-Template-Handler bei Mausrad und Abschnittsspruengen.

Audit-Runde 6 (0.9.427): Lust-Scans liefern einen expliziten Aufloesungsstatus.
Maskierte Felder, API-Fehler und ein Scan ohne bestaetigtes Listenende beweisen
keine Abwesenheit; Ready-Klang, Erinnerung und Anzeige bleiben dabei aus.
Ein zuvor beobachteter aktiver Zyklus bleibt fuer eine spaetere bestaetigte
Entfernung erhalten. Verifizierte Activity-Zuordnungen der aktuellen Season
haben im Teleport-Resolver Vorrang; Map-Caches werden beim Season-Wechsel
verworfen und Portal-Spells jeweils aktuell aufgeloest. Die gemeinsame Fixture
pflegt Parent-Beziehungen und effektive Sichtbarkeit mit idempotenten,
rekursiven Show-/Hide-Uebergaengen.

Audit-Runde 5 (0.9.427): Der gemeinsame
Regressions-Runner verbindet Aura-/Health-Flut, vier KICK-Peers,
Nameplate-Pooling, Wipe und Completion ueber echte Factory-/Frame-Dispatcher.
Phasenbudgets begrenzen geschuetzte Aufrufe, Frame-Erzeugungen, Render- und
API-Arbeit; normale Laeufe pruefen zusaetzlich Retained-Heap nach GC.
Usecases und beide CI-Einstiege nutzen denselben Runner. Umfang, Baseline,
Grenzen und Findings sind in den internen Audit-Notizen dokumentiert.
Ingame-Messungen bleiben offen.

Audit-Runde 4, D5/E6/E8 (0.9.426): `ExitTestMode` kehrt bei
Kampf-Lockdown vor jedem State- oder UI-Callback zurueck; Demo-Flags, Roster,
Timer und temporaere Einstellungen bleiben erhalten. Es wird kein
Exit nach Kampfende geplant; eine erneute Exit-Anforderung ausserhalb des
Kampfes fuehrt den normalen idempotenten Abbau aus.
`CdTracker.ScanLust` beendet den HARMFUL-Indexscan beim ersten erfolgreich
gelesenen, nicht maskierten `nil`-Slot. Fehler, maskierte Aura-Objekte und
maskierte Spell-IDs sind kein Listenende; spaetere verifizierte Treffer
bleiben erreichbar. Die Obergrenze bleibt 40 Slots.
Der Mob-Tooltip prueft weiterhin zuerst den laufenden Key und danach die
Creature-/Vehicle-GUID; erst dann wird die saisongepruefte Forces-DB geholt.
Nicht-NPCs und unresolved GUIDs erzeugen keine Datenbankabfrage.

Audit-Runde 4, C2/C3/C4/D4 (0.9.426):
`LFG_LIST_SEARCH_RESULT_UPDATED` verwirft nur die Bonus-Caches des betroffenen
Ergebnisses und zeichnet dessen Herzchen neu. Ein Spec-Wechsel fuer `player`
aktualisiert alle bekannten Such- und Bewerberzeilen; Realm-Flaggen bleiben
gecacht. Flagge und Herzen verwenden je Bewerber-Render dieselbe
Mitgliedsstichprobe; die aeusseren Blizzard-Hooks wiederholen den bereits
gehookten Mitglieds-Render nicht. Ein Tooltip ohne passenden Besitzer liest
keine Bewerberdaten. Augmentation-Text wird nur fuer EVOKER anhand des
verifizierten Clientnamens aus `GetSpecializationInfoByID(1473)` erkannt;
unbekannte, maskierte und fehlende Werte bleiben unresolved.

Settings-Controls registrieren beim einmaligen Bau ihre Layout-Funktionen
und urspruenglichen Zeilengrenzen. Nach Text-Refresh werden vorhandene
Controls neu gemessen und verankert; feste Abschnittsabstaende und
Child-Einrueckungen bleiben erhalten. Navigationsziele, Content-Hoehe und
Scrollbereich werden aktualisiert, die Scrollposition bei Bedarf begrenzt.
Vor dem ersten Oeffnen bleibt das lazy gebaute Panel unangetastet.

Audit-Runde 4, A8/A9 (0.9.425): Private Roster-Tooltips sammeln ihre Zeilen
und messen/verankern beim abschliessenden `Show` jede aktive Zeile einmal.
Inaktive Pool-Zeilen bleiben ausgeblendet; Breitenbudget und Abstaende bleiben
erhalten. Ein vorhandener Unit-Token fuehrt weiterhin ueber den privaten
Tooltip und ruft kein `SetUnit` auf. Der zu A9 gemeldete tote Zweig ist bereits
im geprueften Stand 0.9.421 nicht vorhanden; der Blizzard-Sprach-Hook bleibt.

Audit-Runde 4, A4/A5/A6 (0.9.425): Wiederholte Spieler-GUID-Hovers nutzen
verifizierte Sprachaufloesungen auch nach Tooltip-Clear weiter; nach 128
Eintraegen wird der GUID-Cache beim naechsten erfolgreichen neuen Eintrag
geleert. Fehlende oder maskierte Ergebnisse werden erneut gelesen.
Sprachmarkup wird nur fuer bekannte Tags je Anzeigesprache gespeichert;
ein Sprachwechsel zeigt daher den passenden Namen. Die Key-Zeile nutzt die
aktive Uebersetzung, und Debug-Ersatzlabels enthalten keine Format-Platzhalter.

Audit-Runde 4, A3 (0.9.425): Der Blizzard-Unit-Tooltip liest fuer seine
Sprachzeile `UnitGUID` nur, wenn LibRealmInfo `GetRealmInfoByGUID` bereitstellt.
Ohne nutzbare Bibliothek bleibt die Sprachaufloesung ueber verifizierte
statische Realm-Daten erhalten; unbekannte Realm-Sprache erzeugt keine Zeile.

Solo-Leerlauf bei Event-Schwaellen: Ohne normale oder automatische Instanzgruppe
bleibt das Hauptfenster gemaess bestehender Sichtbarkeitsregeln bedienbar, aber
die Inspect-Schleife ist entfernt und Inspect-/Retry-Queues sind leer. Der
naechste verifizierte Gruppenbeitritt aktiviert Inspect bei sichtbarer Main-UI.
Geschlossene Settings ignorieren `GET_ITEM_INFO_RECEIVED` und `TOYS_UPDATED`
ohne Scans oder geplante Refresh-Callbacks. Bei sichtbaren Settings fuehrt ein
Burst nur zu einer verzoegerten Aktualisierung der Ruhestein-Auswahl; ein
zwischenzeitliches Schliessen verwirft diese Arbeit. Beim Oeffnen wird die
gesamte Einstellungsansicht aktualisiert. Die deaktivierte Statsbox sammelt
keine Werte, auch nicht bei Stat-Events; aktiviert ignoriert sie fremde
`UNIT_STATS`-Tokens und erzwingt bei unveraenderter Zeilenstruktur kein Layout.

Stand 0.9.389: Die M+-Mockup-Modernisierung ist vollstaendig zurueckgenommen. Die bisherige UI mit Sprachflaggen, vorheriger Typografie, Farben und Timer-Anordnung gilt wieder; die unabhaengigen VIP-DK-Aenderungen aus 0.9.388 bleiben erhalten.

Stand 0.9.402: Ein Klick auf einen der zehn Settings-Abschnitte scrollt zum Abschnitt; manuelles Scrollen aktualisiert die aktive Navigation. Skalierung und Deckkraft aktualisieren die Anzeige-Vorschau direkt. Die Anzeige-Standardwert-Aktion setzt nur Anzeigeoptionen zurueck und wendet ihre Live-Callbacks an. Leader-Sperren und Share-Keys-Cooldown erhalten getrennte visuelle Zustaende.

Stand 0.9.403: Center-Notices unterscheiden Information, Warnung und Portal-Aktion per Marker und Farbstreifen. Ein kurzer, wiederverwendeter Fade kennzeichnet ihr Einblenden und Statuswechsel; Center-Notice-Karten behalten ihre gemeinsame Flaechen- und Titelgestaltung.

Stand 0.9.404: Die Display-Option `reduceMotion` schaltet aktuelle und kuenftige dekorative Notice-Fades und Portal-Zielpulse aus, ohne statische Inhalte oder die aktive Zielmarkierung auszublenden. Display-Reset setzt die Option auf `false`. Im kompakten M+-Layout sind Prozentwert (14 px) und Balken (10 px) innerhalb der bestehenden 20-px-Zeile besser lesbar; Daten, Farben und Verhalten bleiben unveraendert.

Stand 0.9.405: Statsbox-Zahlenwerte sind 1 px groesser als Labels. Die Zeilen nutzen 18 px Grundhoehe und skalieren proportional mit der Schriftoption, ohne die Statfarben oder Datenquellen zu aendern. Private Tooltip-Karten haben mindestens 220 px Breite; Seitenrand (10 px) und Zeilenabstand (3 px) entsprechen den Roster-Tooltips.

## Akteure

1. Spieler (Gruppenleiter oder Mitglied).
2. isiLive-Addon-Runtime (interner Namespace: `isiLive_*`).
3. WoW-APIs und Events.

## Voraussetzungen

1. Das Addon ist geladen und nicht im Zustand `stopped`.
2. Das Season-Dataset wird ueber `activeSeasonID` im normalisierten Manifest `data/isiLive_seasons.lua` ausgewaehlt; aktuell `midnight_s2` mit dem live 8-Dungeon-Midnight-Season-2-Portalpool. Portal-, LFG-Activity-, Anzeige-, Stufengate- und Portalraum-Indizes werden aus denselben Dungeon-Datensaetzen erzeugt. Bei Login und `CHALLENGE_MODE_MAPS_UPDATE` darf ein exakter, eindeutiger Blizzard-Challenge-Map-Satz nur auf Datensaetze mit `autoDetectFromChallengeMaps=true` automatisch wechseln. Beide Midnight-Seasons tragen diese Freigabe, die Auswahl bleibt runtime-only und schreibt `activeSeasonID` nie um; `activeSeasonID` bleibt der manuelle Fallback, wenn kein exakter Map-Satz matcht. `requiresForces` ist ein reines Build-Gate-Flag und beschreibt kein Runtime-Verhalten: S2 traegt `requiresForces=true` und verlangt damit eine zur Season passende generierte MDT-Forces-DB, das ebenfalls weiterhin waehlbare S1 traegt `requiresForces=false` und bleibt ohne eigene DB nutzbar. Unabhaengig davon bleibt der Blizzard-basierte Dungeon-Gesamtfortschritt immer sichtbar, waehrend Nameplate-Mobprozente, Mob-Forces-Tooltips und MDT-Gesamtwert-Fallbacks ohne exakten Season-Match, nach Ablauf von `expiresAt` oder ohne verifizierbares aktuelles Datum geschlossen bleiben.
3. Die relevante UI ist fuer Queue-Scanning und Rendering sichtbar; waehrend hidden duerfen Addon-Message-Sync und Roster-Updates im Hintergrund weiterlaufen, die UI darf durch frischen Gruppenjoin, Key-Ende, echten Dungeon-Entry-Transition-Flow oder UI-Reload waehrend bestehender Gruppe auto-openen, und explizite Refresh-Requests duerfen genau eine hidden Sync-Reply triggern, auch waehrend eines aktiven Mythic+-Runs; derselbe Refresh-Pfad darf zusaetzlich genau eine `LibKS`-Party-Anfrage an kompatible Nicht-`isiLive`-Peers senden. Der dedizierte Kick-Heartbeat bleibt hidden nur fuer verifizierte normale Gruppen oder automatische Instanzgruppen aktiv; solo darf er nicht scannen oder senden. Wenn LFGDetect bereits einen konkreten lokalen Map-Kontext kennt, gewinnt dieser fuer das Portal-Highlight gegen peer-synced Zielkontext. Nur stopped oder paused unterdruecken die hidden `isiLive`-Reply.
4. Nicht-`isiLive`-Spieler koennen nur dann `Key` und `RIO` beitragen, wenn auf ihrer Seite ein kompatibles `LibKeystone`-sprechendes Addon laeuft; ohne sendenden Addon-Code bleiben diese Daten unresolved.
5. Raid-Gruppen sind ein eigener Hard-off-Zustand: UI aus und Background-Processing aus; eine vor dem Raid sichtbare Main-UI wird beim Rueckweg aus dem Raid wieder geoeffnet.
6. Die optionalen `Esc`-Tooling-, Travel-, Mounts- und Addons-Strips sind aktiv, solange der User sie nicht explizit in den Addon-Settings deaktiviert.
7. Die Addon-Sprache kommt aus der Lokalisierungstabelle. Neue produktive Texte werden in Deutsch und Englisch gepflegt; vorbereitete weitere Locales duerfen englischen Fallback oder nachbearbeitete Community-Uebersetzungen tragen. Settings-Texte sind fuer die vorbereiteten Locales `frFR`, `ruRU` und `trTR` nachbearbeitet (`esES`, `ptBR` und `itIT` sind seit 2026-10-20 keine UI-Sprachen mehr); andere Bereiche duerfen weiterhin englische Fallbacks tragen.

## Usecase-Matrix

| ID | Titel | Primaeres Ergebnis |
|---|---|---|
| UC-01 | Invite-Erkennung und Target-Aufloesung | Das korrekte Dungeon-Ziel wird deterministisch aufgeloest |
| UC-02 | Chat-Hinweis und Teleport-Highlight | Der User bekommt einen Chat-/Info-Hinweis und sieht das korrekte Portal-Highlight |
| UC-03 | Exaktes Ziel-Dungeon betreten | Das Highlight geht sofort aus, wenn das exakte Ziel betreten wird |
| UC-04 | Portal-Cast benutzen | Alle Portal-Casts bekommen das 8h-Cooldown-Verhalten |
| UC-05 | Cooldown-Lifecycle | Cooldown laeuft natuerlich ab oder wird nach Dungeon-Ende zurueckgesetzt |
| UC-06 | Share-Keys-Aktion | Gruppen-Keys werden ueber einen Button im Party-Chat angekuendigt |
| UC-07 | RIO-Delta-Sichtbarkeit | Pro-Run-RIO-Delta wird als nicht-negatives Praefix `(+X)` angezeigt |
| UC-08 | Post-Run-Stats-Snapshot | Letzte Dungeon-DPS pro Spieler werden aus dem Blizzard-Damage-Meter gelesen und in Roster plus Tooltip gezeigt |
| UC-09 | Manuelle Rollen-Marker-Buttons | Tank-/Heiler-Rollenicons sind Secure Buttons zum Setzen von Raid-Markern |
| UC-10 | Raid-Zero-Process-Transition | Raid-Gruppen blenden die Addon-UI aus und unterdruecken Background-Processing |
| UC-11 | M+Marker World Marker | 8 sichere World-Marker-Buttons fuer direktes Place/Clear |
| UC-12 | Roster-Panel Mini Mode | Collapse-Toggle blendet Roster-Liste und `Travel` aus, waehrend kompakte Marker- und Management-Tools sichtbar bleiben; im V-Layout ohne Tool-Ueberschriften und mit M+Markern als zwei Spalten mit je vier Markern |
| UC-13 | Esc-Shortcuts und Addon-Settings | Der User bekommt zwei Blizzard-UI-Einstiegsflaechen plus lokalisierte Config-Toggles und eine dedizierte Sounds-Sektion |
| UC-14 | Combat-Utility-Tracker | Live-BRes, Lust, Mythic+-Timer, M+-Killtracker und gesyncter Interrupt-State bleiben im Roster-Panel sichtbar |
| UC-15 | LFG-Detektion und Portal-Highlight | LFG-Einladungen und eigene Listings loesen lokalisierte Hinweise und das passende Portal-Highlight deterministisch aus |
| UC-16 | BR- und Bloodlust-Gruppen-Announce im Mythic+ | Jeder BR- und Bloodlust-Cast eines isiLive-Spielers wird innerhalb eines aktiven Keys genau einmal als lokalisierte Chat-Zeile an alle isiLive-Peers verteilt |
| UC-17 | Mob-Tooltip mit Forces-Anteil | Hovern ueber einen Mob in einem aktiven M+-Run haengt eine Forces-Zeile aus der DB an den Blizzard-Tooltip an |
| UC-18 | Nameplate-Forces-Overlay im Mythic+ | Optionales Live-Overlay auf jeder feindlichen Namensplakette zeigt den Mob-Forces-Beitrag |
| UC-19 | (reserviert / nicht vergeben) | Nummer ausgelassen; nicht neu belegen, damit bereits referenzierte Test-/Commit-Querverweise stabil bleiben |
| UC-20 | Clear-Log-Buttons im Settings-Administrativ | Zwei dedizierte Action-Buttons in Settings -> Administrative leeren Runtime-Log und Queue-Debug-Log ohne Slash-Command |
| UC-21 | Multi-Kick-Extras im Roster-Tooltip | Zusaetzliche Interrupt-Spells einer Klasse (Prot Pala Avenger's Shield) werden separat vom Primary getrackt, ueber den Sync-Pfad an Peers verteilt und im Hover-Tooltip angezeigt |
| UC-22 | LFG-Invite-Liste entfernt | Die verworfene offene Premade-LFG-Invite-Liste hat keine Module, keine Settings, keine SavedVariable und kein Runtime-Wiring |
| UC-23 | Spieler-Stats-Box | Eine optionale, eigenstaendige Stats-Box zeigt live gelesene Spielerwerte ohne Guessing und bleibt unabhaengig von den Main-UI-Layouts verschiebbar |
| UC-24 | Gruppensuche- und Roster-Klassenbonus-Hinweise | Bewerber-, Suchergebnis- und Roster-Zeilen zeigen relevante nicht-Utility-Gruppenboni kompakt an und ergaenzen LFG-Tooltips mit lokalisierten Bonusdetails |
| UC-25 | VIP-DK-Hilfen | Optionale VIP-Schalter warnen Unholy-DKs nach eigenem Dark-Transformation-Cast, muten verifizierte DK-Pferde-Sounds und zeigen einen verschiebbaren Missing-Ghoul-Reminder |
| UC-26 | VIP-Bloodlust-Debuff-Button-Warnung | Ein default-aus VIP-Schalter markiert bei verifizierten Bloodlust-Klassen den eigenen Bloodlust-Button mit rotem Kreuz, solange ein verifizierter Erschoepfungs-/Satt-Debuff aktiv ist |
| Talent-/Beute-Check vor dem Keystart (Regel 215) | `isiLive_loadout_check.lua`, `isiLive_loadout_check_card.lua`, `isiLive_factory_combat_announces.lua`, `isiLive_factory_notices.lua`, `isiLive_settings_sections.lua`, `isiLive_db_schema.lua`, `isiLive_texts.lua` |
| UC-27 | Versteckter Non-Challenge-PartyRun-Utility-Kontext | Ausgewaehlte Utility-Pfade bleiben in verifizierten normalen, heroischen oder sonstigen verfolgten Party-Dungeons aktiv, ohne isiLive als M+-Tool umzudefinieren |
| UC-28 | Tank-/Heiler-Todesalarm | Tank- und Heiler-Tode erzeugen im verifizierten Utility-Kontext genau einen sichtbaren und konfigurierbaren Alarm |

## UC-01 Invite-Erkennung ohne Target-Guessing

Ziel: Queue-Invite- und Join-Kontext erkennen, ohne ein Dungeon-Ziel zu raten.

1. Trigger: LFG-List- und Queue-Events treffen ein, waehrend die Main-UI sichtbar ist.
2. Inputs: Pending-Status plus eventuell sichtbare Gruppenmetadaten und Activity-/Map-Kontext aus dem Queue-Payload.
3. Verarbeitung: Das Queue-Handling speichert nur den Kontext fuer einen gruppierten Join und darf Dungeon-/Teleport-Ziele nur aus eindeutig verifiziertem Activity-/Map-Kontext ableiten. Ein informationsloses Folgeevent ohne verifizierten Gruppennamen behaelt einen bereits erfassten Pending-Kontext; ein neuer verifizierter Gruppenname ersetzt ihn vor dem Gruppenbeitritt. Nach dem bestaetigten Beitritt gewinnt der zuvor erfasste Pending-Kontext und wird genau einmal verbraucht. Mehrdeutige `activityIDs`, fehlende Maps oder reine Namen bleiben unresolved.
4. Output: Der Pending-Kontext fuer den gruppierten Join enthaelt hoechstens den erfassten Gruppennamen.
5. Erfolgskriterium: Der gruppierte Queue-Chat kann den erfassten Gruppenkontext nutzen, und aus Queue-Events wird nur dann ein Dungeon-Ziel gesetzt, wenn die Activity-/Map-Quelle eindeutig ist.

## UC-02 Gruppierte Queue-Chat-Zusammenfassung

Ziel: Den User ueber einen gruppierten Queue-Join informieren, ohne Portal- oder Dungeon-Kontext zu erfinden.

1. Trigger: Gruppenjoin ist bestaetigt, gruppierter Queue-Kontext ist vorhanden, und der Spieler ist nicht der lokale Gruppenleiter.
2. Verarbeitung: Das Addon schreibt genau einen gruppierten Queue-/Join-Zusammenfassungsblock in den Chat; Invite-Hint, Queue-Center-Notice und queue-basiertes Teleport-Highlight werden dabei nicht erzeugt.
3. Verarbeitung: Queue-Joins aktualisieren den Dungeon-Target-State nicht.
4. Benutzeraktion: Der Spieler kann den Portal-Button klicken oder manuell ins Dungeon gehen.
5. Regel: Negative Application-Status-Follow-ups duerfen queue-basierten Dungeon-Kontext weder erfinden noch wiederherstellen.
6. Regel: Es gibt keine separate generische Chat-Zeile `Dungeon erkannt`; persistenter Target-Kontext lebt in `Target Dungeon`, wenn er aus nicht-Queue-Quellen verfuegbar ist.
7. Erfolgskriterium: Gruppierter Queue-Chat feuert nur fuer gueltige Mitglieder-Joins, bleibt leader-suppressed und erzeugt nie ein geratenes Dungeon-Ziel.

## UC-03 Exaktes Target-Dungeon betreten

Ziel: Das Highlight sofort entfernen, sobald sich der Spieler im exakten Ziel-Dungeon befindet.

1. Trigger: Zone- oder Instance-Change-Events melden die aktuelle Dungeon-Map.
2. Verarbeitung: Die aktuelle Map wird mit der aktiven Ziel-Map abgeglichen.
3. Regel: Wenn die exakte Ziel-Map bekannt ist und die aktuelle Map identisch ist, wird das Highlight sofort ausgeschaltet.
4. Regel: Bei Shared-Portcasts wie Tazavesh Streets/Gambit darf spell-only-Suppression nicht mehrdeutig leeren, solange mehrere Maps auf denselben Spell gemappt sind.
5. Regel: Spell-only-Suppression ist nur erlaubt, wenn das Mapping genau eine Ziel-Map aufloest.
6. Erfolgskriterium: Kein aktives Highlight, waehrend man bereits im exakten Ziel-Dungeon ist, und kein zu fruehes Clear auf sibling Shared-Portcast-Maps.

## UC-04 Portal-Cast benutzen

Ziel: Das Portal-Cooldown-Verhalten nur dann anwenden, wenn der Portal-Cast tatsaechlich benutzt wurde.

1. Trigger: Der Spieler klickt einen Portal-Button und der Cast ist erfolgreich.
2. Verarbeitung: Portal-Action-Buttons verwenden `InsecureActionButtonTemplate`, damit Show/Hide des Parent-Frames combat-togglebar bleibt.
3. Verarbeitung: Der Cooldown-State wird aus den WoW-Spell-Cooldown-APIs gelesen.
4. Regel: Alle Dungeon-Portal-Casts teilen sich nach Benutzung dasselbe 8h-Cooldown-Fenster.
5. Regel: Sichtbare Portal-Slots bleiben in deterministischer Season-Display-Reihenfolge, auch wenn mehrere Dungeons denselben Teleport-Spell nutzen.
6. Output: Das Teleport-Grid zeigt Cooldown-Zeit und Lock-State konsistent. Ein fuer einen konfigurierten Portalzauber live beobachtetes positives Blizzard-Spellbook-Ergebnis wird in `verifiedAccountTeleportSpells` accountweit persistiert; ein spaeteres charakterlokales `false` loescht diese verifizierte Freischaltung nicht. Nicht konfigurierte Zauber und reine Cooldown-Beobachtungen befuellen diesen Speicher nicht. Ohne positive Live- oder persistierte Quelle beschreiben gesperrte Portale den M+10-Abschluss als accountweite Freischaltung. Nur neue Midnight-Dungeons mit explizitem `minimumPlayerLevelByMapID[mapID] = 90` zeigen auf Charakteren unter Stufe 90 den Stufenhinweis; alte Dungeons besitzen keine Stufe-90-Sperre. In `M2` zeigen ready Buttons zusaetzlich den locale-aware Dungeon-Short-Code direkt auf dem Icon.
7. Regel: Solange ein Teleport auf Cooldown ist, wird das `M2`-Short-Code-Overlay versteckt, damit der Cooldown-Timer lesbar bleibt.
8. Regel: Das Teleport-Grid spielt beim Ready- oder Highlight-Wechsel keinen Portal-Sound mehr; `sounds/Portal.ogg` gehoert zum eingehenden Beschwoerungsdialog des lokalen Spielers. Auf `deDE`-Clients wird fuer diesen Beschwoerungsdialog stattdessen die statische Ansage `sounds/Portal_deDE.ogg` mit dem gesprochenen Text `Du wirst beschworen.` verwendet.
9. Erfolgskriterium: Jeder Portal-Button spiegelt den gemeinsamen Cooldown ohne Slot-Drift wider, und `M2` behaelt die Zielerkennung ohne Mouseover.

## UC-05 Cooldown-Lifecycle

Ziel: Sowohl natuerliches Cooldown-Ende als auch Dungeon-Finish-Reset unterstuetzen.

1. Trigger A: Der Cooldown-Timer erreicht natuerlich null.
2. Ergebnis A: Portal-Casts kehren in den ready-Zustand zurueck.
3. Trigger B: Dungeon-Completion- oder Reset-Flow erzeugt Completion-Signale.
4. Ergebnis B: Der Cooldown kann entsprechend der Completion-Logik zurueckgesetzt werden.
5. Erfolgskriterium: Der Cooldown-State konvergiert in beiden unterstuetzten Pfaden wieder zu ready.

## UC-06 Share-Keys-Aktion

Ziel: Dem User erlauben, aktuelle Party-Keys schnell zu posten.

1. Trigger: Der User klickt den Button `Share Keys` im rechten Kontrollstapel.
2. Verarbeitung: Das Addon broadcastet zuerst `SHAREKEYS` ueber den Addon-Sync-Channel, damit andere `isiLive`-Peers ihre eigene lokale Key-Zeile posten koennen, ohne einen vollen `Re-Sync` zu brauchen; dieser Request gilt nur dann als erfolgreich, wenn der Addon-Message-Dispatch selbst Erfolg meldet.
3. Verarbeitung: Danach postet das Addon die Key-Zeile des lokalen Spielers in den passenden verifizierten Gruppenchat: automatische Instanzgruppen nutzen `INSTANCE_CHAT`, normale Gruppen nutzen `PARTY`, und ohne verifizierten Gruppenchat-Kanal bleibt der sichtbare Post geschlossen. Bevorzugt wird ein Blizzard-Owned-Keystone-Hyperlink (`|Hkeystone:...|h`) oder ein verifizierter Keystone-Itemlink fuer `itemID 180653` (`|Hitem:180653...|h`). Wenn kein echter Blizzard-Link verfuegbar ist, wird nur eine ungefaerbte Klartext-Zeile mit Dungeon und Level genutzt; ein Fake-Hyperlink wird nicht gebaut.
4. Output: Der Peer-Request wird vor der sichtbaren lokalen Key-Zeile dispatcht; bei Sendefehler gibt es einen lokalen Print-Fallback, der nicht als erfolgreicher Gruppenchat-Share zaehlt. Weitere Peer-Zeilen duerfen danach von antwortenden Gruppenmitgliedern folgen.
5. Regel: `Share Keys`-Button-Klicks werden entprellt, um schnelle doppelte Chat-Ausgaben zu vermeiden, und der Button zeigt waehrend der Sperre sichtbar die Restzeit als Cooldown-Text ohne Wechsel auf den nackten Buttontext; ein fehlgeschlagener eigener Gruppenchat-Post ohne erfolgreich dispatchten `SHAREKEYS`-Request darf keine Sperre starten.
5a. Regel: Wenn ein Client eine eingehende `SHAREKEYS`-Sync-Message erhaelt, wird der lokale `Share Keys`-Button ueber `TriggerRemoteCooldown` fuer `30s` gesperrt, auch wenn dieser Empfangspfad keinen eigenen Gruppenchat-Share ausloesen kann; ein bereits laufender lokaler Cooldown wird nicht zurueckgesetzt.
5b. Regel: Im Hello-Ack-/REQSYNC-Fan-out spiegelt jeder Client eine laufende Button-Sperre als `SKCD:<rest>`-Payload an neu beigetretene Gruppenmitglieder. Der Empfaenger uebernimmt die Restzeit per Max-Merge (verlaengern ja, verkuerzen nie) und klemmt sie auf das lokale `30s`-Fenster; aeltere Clients ignorieren das unbekannte Payload.
5c. Regel: Die laufende Button-Sperre wirkt zugleich als Ruhefenster fuer den Antwortpfad: solange sie aktiv ist, beantwortet der Client eingehende `SHAREKEYS` nicht mit einem erneuten eigenen Key-Post (schliesst den Doppelpost nach eigenem Klick aus, da der Klickpfad den Antwort-Zeitstempel nicht schreibt).
6. Verwandte Aktion: Der danebenliegende `Re-Sync`-Button erzwingt den Hidden-Peer-Sync-Handshake, sendet zusaetzlich eine `LibKS`-Party-Anfrage fuer kompatible Nicht-`isiLive`-Peers und bleibt danach sichtbar `10s` auf Cooldown. Im kompakten vertikalen `V`-Layout ist der `Re-Sync`-Button verborgen; in den anderen Layouts bleibt er sichtbar.
7. Erfolgskriterium: Der ausloesende User bekommt eine eigene Owned-Keystone-Zeile, waehrend der Peer-Request vorher bereits dispatcht wurde, und Peer-Antworten bleiben senderverteilt statt aus gecachten Remote-Roster-Daten rekonstruiert zu werden.

## UC-07 RIO-Delta-Sichtbarkeit

Ziel: Rating-Aenderungen vor und nach einem Run pro Spieler im Roster zeigen, ohne negatives Anzeige-Rauschen.

1. Trigger: `CHALLENGE_MODE_START` feuert, waehrend ein Roster verfuegbar ist.
2. Verarbeitung: Das Addon erfasst eine RIO-Baseline pro normalisierter Spieleridentitaet.
3. Trigger: `CHALLENGE_MODE_COMPLETED` oder `CHALLENGE_MODE_RESET` planen einen delayed Post-Run-Refresh.
4. Verarbeitung: Die Delta-Anzeige wird erst aktiviert, nachdem der delayed Refresh-Pfad erfolgreich war; wenn er durch transientes Challenge-State-Timing blockiert ist, wird retryt. Das gilt auch, wenn Completion oder Reset eingetroffen sind, waehrend das Main-Window hidden war. Wenn vor Ausfuehrung des delayed Callbacks Raid-Hard-off aktiv wird, wird der Refresh verschoben und erst nach Raid-Ende fortgesetzt.
5. Trigger: Das Roster wird nach Rating-Updates gerendert.
6. Output: Die `RIO`-Spalte zeigt `(+X)RIO`, wenn Baseline und aktueller Wert vorhanden sind.
7. Regel: Delta wird auf nicht-negative Werte geklemmt; Minimum ist `+0`, Minus-Rendering ist verboten.
8. Regel: Der Admin-Testmodus (`/isilive testall`) verwendet den Full-Dummy-Preview-Pfad und startet ruhig (Regel 271): sichtbar sind das Fenster mit positivem Dummy-Delta und einer Ghost-/Leaver-Zeile, die Demo-Daten fuer M+-Timer, Combat-CDs und unteren M+-Forces-Tracker sowie das verschiebbare Demo-Simulations-Tablet. Statsbox, Portal-Navigator, Centerbox-Portal, Non-Mythic-Dungeon-Entry-Centerbox, M+-Forces-Nameplates/-Tooltip, LFG-Bonusmarker, Ready-Check-Hold-Zeilen, Share-Keys-Cooldown, Death-Alert-, Power-Infusion- und Sound-Preview sowie der Leitungs-Hinweis erscheinen erst ueber ihre Tablett-Aktion oder gesammelt ueber `Komplette Vorschau`. Das Tablet ist zusaetzlich ueber `/isilive sim` umschaltbar, fuehrt nur lokale Vorschau-Hooks aus, markiert blockierte Simulationen farblich und textuell und sendet keine echten Chatposts oder Gruppenaktionen. Es dockt standardmaessig mit 12 px Abstand rechts an der tatsaechlichen Main-UI an und richtet die Oberkanten aus, soweit der Sichtbereich dies erlaubt; reichen die effektiven physischen Sichtbereichsgrenzen dort nicht, waehlt es deterministisch links, unterhalb oder oberhalb beziehungsweise verschiebt die Seitenposition nur entlang der Bildschirmkante. Solange es sichtbar und angedockt bleibt, wird diese Platzwahl nach Main-UI-Drag, Layoutgroessenwechsel, UI-Scale-Wechsel und Sichtbereichsaenderung erneut berechnet. Ein manueller Drag loest die Verankerung fuer die Sitzung und unterdrueckt diese automatischen Neuberechnungen, waehrend `Andocken` sie anhand des aktuellen Zustands wieder aktiviert. Die Aktionsoberflaeche haelt `Komplette Vorschau` oben und `Alles zuruecksetzen` unten separat erreichbar und ordnet die uebrigen Aktionen in sechs Reiter nach dem Spielablauf: `Gruppe`, `Vor dem Key`, `Im Key`, `Key-Ende`, `Warnungen`, `Oberflaeche` und `Sprache` (je ein Button pro Sprache und Schrift, die aktuelle Wahl blau markiert), jeweils mit einer Beschreibungszeile. Die Buttons zeigen nur ihren Titel; Aktionscode und Status stehen im Tooltip, der farbige Rand bleibt. Centerbox-Portal und Non-Mythic-Dungeon-Entry-Centerbox bleiben im Demomodus parallel sichtbar, damit sie sich nicht gegenseitig verdraengen. Demo-Feature-Schalter einschliesslich `Accepted-invite notice`, `Group-join target notice` und Sound-Preview-Settings werden nur temporaer gesetzt und beim Verlassen auf die vorherigen User-Settings zurueckgesetzt. Beim ersten Demo-Start nach Reload erzeugte Rosterzeilen duerfen die rosterabhaengige M+-Framehoehe nicht mit der generischen Layout-Hoehe ueberschreiben; erster und spaetere Demo-Starts bleiben gleich gross.
9. Erfolgskriterium: Die Anzeige bleibt pro Spieler ueber Unit-Slot-Wechsel stabil und zeigt niemals ein negatives Delta.

## UC-08 Post-Run-Stats-Snapshot

Ziel: Die letzte abgeschlossene Dungeon-DPS pro Spieler aus dem Blizzard-Damage-Meter ohne Guessing und ohne Layout-Churn verfuegbar machen, waehrend persistente Speicherung begrenzt bleibt.

1. Trigger: `CHALLENGE_MODE_COMPLETED` oder `CHALLENGE_MODE_RESET` zeichnen einen abgeschlossenen `M+`-Run auf; das Verlassen eines verfolgten Non-Challenge-Party-Dungeons (`Normal`, `Heroic`, `Mythic`) zeichnet einen Non-Key-Run-Snapshot auf.
2. Verarbeitung: Das Addon liest die Blizzard-`C_DamageMeter`-Overall-Run-Session, wenn `combatSources` verfuegbar sind.
3. Verarbeitung: Wenn der erste Post-Run-Read noch leer ist, weil Blizzard die Session noch nicht finalisiert hat, wird kurz auf einem deterministischen Timer retryt, statt einen leeren Snapshot dauerhaft zu akzeptieren.
4. Verarbeitung: Non-Challenge-Matching nutzt den auf Dungeon-Entry eingefrorenen Roster-Snapshot, damit spaetere Gruppenleaver am Dungeon-Ausgang weiterhin matchbar bleiben.
5. Verarbeitung: Damage-Meter-Source-Namen werden deterministisch gegen das aktuelle Roster oder den eingefrorenen Roster-Snapshot gematcht; behalten werden nur exakte Spielermatches.
6. Speicherung: Foreign-Player-Stats-Snapshots bleiben runtime-only fuer die aktuelle Session; persistent gespeichert werden nur die Last-Run-Snapshot-Felder des passenden lokalen Charakters.
7. Output: Das Roster zeigt eine eigene `DPS`-Spalte, und beim Hover ueber eine Roster-Zeile zeigt der Tooltip eine lokalisierte Zeile `Last run DPS`, wenn fuer diesen Spieler aktuell Werte vorhanden sind.
8. Output: Der Tooltip zeigt ausserdem `Level` und `Lang`, ohne das Roster-Layout erneut aufzuspannen.
9. UI-Regel: Hover ueber Roster, Buttons und Teleports nutzt isolierte `isiLive`-Tooltip-Frames mit kompakter, umbrochener Textdarstellung statt des geteilten Blizzard-`GameTooltip`.
10. Regel: Wenn Blizzard-Damage-Meter-API oder Session nicht verfuegbar sind oder fuer einen Spieler kein exakter Source-Match existiert, werden keine Stats-Zeilen gezeigt.
11. Erfolgskriterium: Roster und Tooltip zeigen in der Session die letzten Dungeon-Stats fuer passende Roster-Spieler, behalten persistent nur den Snapshot des passenden lokalen Charakters und bleiben fuer unresolved Spieler leer statt zu raten.

## UC-09 Manuelle Rollen-Marker-Buttons

Ziel: Tank und Heiler aus der sichtbaren Roster-Zeile manuell und combat-sicher
markieren.

1. Trigger: Der User klickt das Tank- oder Heiler-Rollensymbol einer konkreten
   Roster-Zeile.
2. Verarbeitung: Der vorab konfigurierte Secure-Button verwendet den
   verifizierten Charakternamen inklusive Realm statt eines instabilen Unit-Slots.
3. Ergebnis: Tank wird mit dem blauen, Heiler mit dem gruenen Zielmarker markiert.
4. Combat-Lockdown: Im Kampf ist `SetAttribute` gesperrt, das Makro einer Zeile
   kann also nicht aktualisiert werden. Da der Rollen-Button ein geschuetzter
   `SecureActionButtonTemplate`-Frame ist, sind im Kampf auch `Show`, `Hide`,
   `EnableMouse` und Re-Anchoring fuer Addon-Code gesperrt
   (`ADDON_ACTION_BLOCKED`, der Aufruf wird nicht ausgefuehrt). Der Renderer
   fasst den Button im Kampf daher gar nicht an, auch nicht beim Leeren einer
   Roster-Zeile; er behaelt bis Kampfende das Makro des letzten Renders. Damit
   ein solches Makro keinen falschen Spieler markiert, lautet es
   je Rolle `/cleartarget`, `/targetexact <Name[-Realm]>`, `/tm [exists] <n>`,
   `/targetlasttarget`: findet `/targetexact` den Spieler nicht mehr (Gruppe
   verlassen), bleibt kein Ziel stehen und `/tm` markiert niemanden; ein
   anderer Spieler mit gleichem Namensanfang wird nicht getroffen. Wechselt der
   Spieler im Kampf auf V oder H, wird der Button bis Kampfende per Alpha 0 und
   Klickblocker verdeckt.
5. Ergebnis nach Kampfende: `PLAYER_REGEN_ENABLED` rendert das Roster neu,
   stellt den Button mit korrektem Makro wieder her und blendet ihn fuer
   Ghost-, geleerte oder eingeklappte Zeilen aus; ein eigener Retry-Frame ist
   dafuer nicht noetig.
6. Erfolgskriterium: Es gibt keinen direkten geschuetzten Marker-API-Aufruf aus
   unsicherem Runtime-Code, keinen geschuetzten Frame-Aufruf am Rollen-Button
   waehrend Combat-Lockdown, kein Namensraten, und nach Kampfende addressiert
   jedes sichtbare Rollen-Marker-Makro genau den Spieler der Zeile.

## UC-10 Raid-Zero-Process-Transition

Ziel: Eine Raidgruppe ist fuer isiLive ein echter Hard-off-Zustand.

1. Trigger: Die Gruppengroesse wechselt von Party auf Raid beziehungsweise
   wieder zurueck auf Party.
2. Verarbeitung: Beim Eintritt in den Raid werden UI, Sync, Queue-Scanning,
   Polling und Notices unterdrueckt; notwendige Party-Zustaende werden nach dem
   dokumentierten Transition-Vertrag bereinigt.
3. Ergebnis: Im Raid arbeitet isiLive nicht im Hintergrund weiter. Nach der
   Rueckkehr in eine Party wird nur der erlaubte Party-Zustand wiederhergestellt.
4. Erfolgskriterium: Raid ist nicht lediglich ein verstecktes Fenster, sondern
   ein deterministisch getesteter Zero-Process-Zustand.

## UC-11 Sichere M+World-Marker

Ziel: Acht Worldmarker direkt setzen und entfernen, ohne geschuetzte APIs aus
unsicherem Code aufzurufen.

1. Trigger: Linksklick oder Rechtsklick auf einen M+Marker-Button.
2. Verarbeitung: Jeder vorab konfigurierte `SecureActionButtonTemplate` nutzt
   `type="worldmarker"`, seine feste Marker-ID sowie `action1="set"` und
   `action2="clear"`.
3. Ergebnis: Linksklick setzt, Rechtsklick entfernt den gewaehlten Worldmarker.
4. Erfolgskriterium: Die sichere Klickflaeche bleibt erreichbar und die Runtime
   ruft keine geschuetzte Markerfunktion direkt auf.

## UC-12 Roster-Panel Mini Mode

Ziel: Das Roster-Panel platzsparend reduzieren, ohne Management-Werkzeuge oder
sichere Buttons inkonsistent umzubauen.

1. Trigger: Der User betaetigt den Collapse-/Layout-Schalter.
2. Ergebnis: Roster-Liste und `Travel` werden ausgeblendet; kompakte Marker- und
   Management-Werkzeuge bleiben sichtbar. Das V-Layout zeigt keine
   Tool-Ueberschriften und ordnet M+Marker als zwei Vierer-Spalten an.
3. Combat-Regel: Der gewaehlte Layoutmodus darf gespeichert werden, waehrend
   direkte Mutation sicherer Kinder bis `PLAYER_REGEN_ENABLED` wartet.
4. Erfolgskriterium: Der sichtbare Modus entspricht nach dem naechsten erlaubten
   Refresh exakt der User-Auswahl.

## UC-13 Esc-Shortcuts und Addon-Settings

Ziel: Schnelle Blizzard-Panel-Shortcuts und lokalisierte Addon-Toggles anbieten, ohne live CVars oder SavedVariables zu desynchronisieren.

1. Trigger A: Der Spieler oeffnet das WoW-`Esc`-Game-Menu, waehrend `IsiLiveDB.showEscPanel ~= false`.
2. Ergebnis A: Das Addon zeigt links von `GameMenuFrame` einen lokalisierten Tooling-Strip mit Buttons fuer `Professions`, `Talents`, `Spells`, `Achievements`, `Quests`, `Dungeons`, `Journal`, `Collections`, `Guild` und einen abgesetzten `ReloadUI`-Button, plus einen zweiten Travel-Strip weiter links mit `Arkantine`, `Hearthstone`, verifiziert besessenem `Dalaran`-Toy und `Housing`, einen Mounts-Strip unter `Reisen` mit verifizierten Shortcuts fuer Favoriten-Mount, Auktionshaus-Mount und Reparatur-Mount sowie einen Addons-Strip mit installierten und aktivierten Schnellzugriffen fuer isiLive, MDT, MRT, DBM, BigWigs, Details, SimC und Platynator.
3. Aktion: Ein Klick auf einen Tooling-Shortcut schliesst zuerst das Game-Menu und oeffnet dann das Zielpanel ueber den dedizierten Microbutton- oder Direct-Opener-Pfad; `ReloadUI` nutzt stattdessen einen Secure-Macro-Pfad, der Blizzard-`Continue` klickt und dann `/reload` ausfuehrt. Mount-Shortcuts sind sichere Macro-Buttons, schliessen zuerst das Game-Menu und casten danach den verifizierten lokalisierten Spellnamen; der Favoriten-Shortcut castet den Spell eines verifiziert favorisierten Mounts statt den globalen Random-Favorite-Spellnamen. Mount-Shortcuts werden nur angezeigt, wenn die Favoriten- beziehungsweise Mount-Verfuegbarkeit ueber `C_MountJournal` und der Spellname ueber Blizzard-Spell-APIs verifiziert ist. Externe Addon-Schnellzugriffe erscheinen nur fuer den aktuellen Charakter aktivierte Addons, laden ein aktiviertes Load-on-Demand-Addon verifiziert nach, warten vor dem Slash-Dispatch auf ein beobachtet geschlossenes `GameMenuFrame`, tolerieren eine kurze verzoegerte Registrierung desselben exakten Slash-Alias und rufen danach dessen registrierten `SlashCmdList`-Handler direkt mit `msg, editBox` auf, ohne Slash-Text in den Chat zu schreiben; der isiLive-Schnellzugriff oeffnet direkt die isiLive-Settings.
4. Combat-Sicherheit: Wenn Combat-Lockdown Secure-`ReloadUI`-Button-Refreshes oder sichere Mount-Button-Attribute blockiert, zum Beispiel Click-Registration oder Macro-Attribute-Updates, verschiebt das Addon diese Aktualisierung und wiederholt sie auf `PLAYER_REGEN_ENABLED`. Die gemounteten `Esc`-Strips selbst bleiben im Combat read-only, bleiben ueber `GameMenuFrame` sichtbar und machen aus insecure Shortcut-Klicks No-Ops statt Overlay-Layout zu mutieren.
5. Regel: Der Spellbook-Shortcut muss spellbook-spezifische Opener nutzen und darf nicht ueber das Talents-Panel routen.
6. Trigger B: Der Spieler oeffnet `Settings -> AddOns -> isiLive`.
7. Ergebnis B: Blizzard Settings zeigen — gruppiert in eigene Hauptsektionen mit Beta-Hinweis oben und VIP-Gast-Einstellungen unten:
   Die feste dreizeilige Abschnittsnavigation bleibt beim Scrollen sichtbar, springt beim Klick zum gewaehlten Abschnitt und markiert beim manuellen Scrollen den aktuellen Abschnitt. Ihre elf Buttons haben feste Breiten und aktualisieren ihre Texte beim Sprachwechsel. Der Abschnitt `Raid` folgt direkt auf `Sounds` und enthaelt drei standardmaessig ausgeschaltete Raid-Opt-ins: `Incoming summon alert in raids`, `Pet-stuck voice alert in raids` und `Lead-transfer alert in raids`.
   - **Beta-Hinweis**: Issue-Tracker- und CurseForge-Kommentar-Link.
   - **General**: Sprache und `Default UI on Open`.
   - **ESC-Menue**: `Show ESC Menu Shortcuts` und `Hearthstone Selection`.
   - **Display**: `UI Scale`, `Background Opacity`, Spieler-Stats-Box mit Enable-, Lock-, Hintergrund-Deckkraft-, Schriftgroessen-Offset-, Zahlenmodus- und Detailzeilen-Control fuer Leech, Speed, Haltbarkeit, Ausdauer und Vermeidung, `Minimap Button`, `Show Timeways Navigator`, `Group Finder: Language Flags`, `Group Finder: Buff rating plus signs`, `Tooltip: Language Flags`, `M+ Accepted-invite notice`, `Group-join target notice`.
   - **Behavior**: `Addon Sync`, `Lock main frame position`, `Fade out in Combat (M2 only)`, gefolgt vom Auto-Show/Hide-Block mit Erklaerung (`Show on Login / Reload`, `Auto-Open on M+ Queue`, `Auto-Open on Key End`, `Auto-close when key starts`, `Auto-close when leaving the group`), und einem statischen Raid-Behavior-Hinweis statt einem 1-Optionen-Selector.
   - **Nameplates**: 3-Modi-Selector `Off / Tooltip / Nameplate` fuer den M+-Forces-Overlay, plus `Show percentage`, `Show remaining needed`, `Font size`, `Position`, `X offset`, `Y offset` und ein Live-Preview.
   - **Sounds**: Soundkanal-Selector `Master / SFX` mit Default `Master`; `Sound: Lead Transfer`, `Sound: Full Group`, `Sound: Incoming Summon`, `Eingehende-Beschwoerung-Hinweis alle 5 Sekunden wiederholen`, `Sound: Group invite`, `Gruppeneinladungs-Hinweis alle 5 Sekunden wiederholen`, `Sound: Removed from group`, `Sound: Battle Res`, `Sound: Battle Res Ready`, `Sound: Bloodlust`, `Sound: Bloodlust Ready`, `Sound: PI received`, `Sound: Pet stuck`, `Sound: Ready Check Complete`, `Sound: Tank died` und `Sound: Healer died`, jeweils mit eigenem Texture-Play-Button zum Probehoeren fuer direkte Soundausgaben auch bei deaktiviertem Toggle. Die Eigen-Tod-Schalter fuer Tank und Heiler werden als eingerueckte Child-Option direkt unter dem jeweiligen Tank-/Heiler-Tod-Klanghinweis gerendert. Native WoW-Text-to-Speech-Controls werden nicht gerendert. Settings-Texte sind fuer alle acht gepflegten UI-Locale-Tabellen nachbearbeitet; andere Bereiche der vorbereiteten Locales duerfen weiterhin englische Fallbacks tragen. Eingehende Beschwoerungen des lokalen Spielers spielen den Summon-Sound ueber den klassischen `CONFIRM_SUMMON`-Pfad und ueber den statusbasierten `INCOMING_SUMMON_CHANGED`-Pfad nur bei `Enum.SummonStatus.Pending`; bei aktiviertem Loop-Schalter wird der Klang alle 5 Sekunden wiederholt, solange derselbe Live-Status fuer `player` verifiziert `Pending` bleibt. `deDE` nutzt dafuer die statische Ansage `Du wirst beschworen.`, alle anderen Addon-Sprachen behalten `Portal.ogg`.
   - **Chat Announcements**: `Chat: Announce Battle Res usage in M+`, `Chat: Announce Bloodlust casts in M+`.
   - **Administrative**: `Advanced Combat Logging`, `DM Reset on Dungeon Entry`, `Queue Debug Log (resets on reload)`, `Clear Queue Debug Log`, `Runtime Log (resets on reload)`, `Clear Runtime Log`.
   - **Reset-Aktionen**: `/isilive resetui` und `Reset All Settings`, jeweils mit Bestaetigung.
   - **VIP Guest Settings**: VIP-Gast-Sound-Schalter fuer Astral Aurochs, Grand Expedition Yak (Reittier und separat die Stimmen der beiden Haendler) und Trader's Gilded Brutosaur, danach die normale default-aus VIP-Bloodlust-Debuff-Button-Warnung und ein durch eine duenne blaue Linie abgetrennter DK-Block fuer Seelenernter-/Putrefy-Warnungen, DK-Pferdeklang-Mute und verschiebbaren Ghoul-Reminder.
8. Regel: Settings-Controls spiegeln live Blizzard-CVars und SavedVariables und wenden Aenderungen sofort an, ohne dass das Main-Addon-Fenster sichtbar sein muss; eine Aenderung von `Background Opacity` aktualisiert live den Main-Frame, seine Titelflaeche, Portaltiles, BR-/BL- und M+-Timerflaechen, den M+-Killtracker, die optionalen `Esc`-Tooling-, Travel-, Mounts- und Addons-Strips und den Settings-Canvas. Titel- und M+-Run-Flaechen verwenden dabei nur eine mit `Background Opacity * 0,24` berechnete Strukturtinte, damit die globale Transparenz nicht durch eine fast deckende zweite Hintergrundschicht ausgehebelt wird. Der neue `Lock main frame position`-Schalter, der Top-right-Lock-Button sowie die Slash-Commands `/isilive lock`, `/isilive unlock` und `/isilive resetui` spiegeln denselben gespeicherten Lock-State und verhindern unabsichtliches Verschieben der Haupt-UI; `resetui` setzt Position, UI-Skalierung und Hintergrund-Deckkraft wieder auf ihre Default-Werte zurueck und zeigt den Default-Hinweis als separate Textzeile unter dem Button, bevor eine Reset-Bestaetigung abgefragt wird. Die Admin-Diagnosebefehle `/isilive seasondump` mit Alias `/isilive s2d` und `/isilive hearthdump` geben nur direkt beobachtete Season-/Instanz-/Challenge-/LFG- beziehungsweise Ruhestein-Toy-Daten aus und markieren fehlende Blizzard-APIs als nicht verfuegbar, ohne Runtime-Ziele, Portalzuordnungen oder Toy-Daten zu raten. Hidden Legacy-Controls (`Name Length`, `Teleport Grid Columns`, `Show DPS Column`, `Markers: Leader Only`) bleiben aus der Settings-UI draussen und nutzen derzeit feste Runtime-Defaults: `DPS` an, Marker fuer alle sichtbar, feste Namenstrunkierung und Legacy-`Travel`-Layout mit 2 Spalten.
9. Regel: Die Ruhestein-Auswahl bietet `random-owned`, den Standard-Ruhestein `item:6948` und nur konkret besessene Ruhestein-Toys an. Die Liste aktualisiert sich bei `TOYS_UPDATED` und `GET_ITEM_INFO_RECEIVED`, zeigt client-lokalisierte Namen der Blizzard-Item-API, wenn die Addon-Sprache der Clientsprache entspricht (`Languages.IsClientLocale`), und sonst sowie bei kaltem Item-Cache die verifizierten englischen Namen aus `data/isiLive_travel_items.lua`. Nicht verifizierte oder nicht besessene Toy-Ziele bleiben verborgen statt als numerischer Fallback angezeigt zu werden.
10. Regel: Der `Esc`-Travel-Ruhestein-Button wendet die gespeicherte Auswahl auf seinen sicheren Action-Button an. Wenn Combat-Lockdown oder ein aktiver Keydown sichere Attribut-Updates blockiert, wird die Aktualisierung verschoben und auf dem naechsten erlaubten Refresh wiederholt.
11. Regel: VIP-Gast-Sound-Schalter muten oder entmuten nur die verifizierten Sound-Datei-IDs fuer Astral Aurochs, Grand Expedition Yak (Reittier und Haendlerstimmen) und Trader's Gilded Brutosaur, persistieren als SavedVariables und werden beim Laden sowie bei Settings-Aenderungen erneut angewendet.
12. Regel: Wenn die Addon-Sprache `ruRU` aktiv ist, nutzen lokalisierte Hauptfenster-Texte und gefittete Button-Labels einen kyrillisch-faehigen Font. Addon-eigene sichtbare FontStrings und private isiLive-Tooltips wechseln bei konkreten kyrillischen Payload-Texten aus Locale-, Blizzard-API-, Spieler-/Realm- oder Dungeon-/Map-Daten ebenfalls vor dem Schreiben auf diesen Font, damit russische Zeichen auch auf nicht-russischen WoW-Clients nicht als Platzhalterkaestchen erscheinen. Hat der Nutzer eine kyrillisch-faehige Schrift gewaehlt (Roboto, Arial Narrow), gilt diese Auswahl als kyrillisch-faehiger Font und bleibt stehen. Blizzard-eigene Fenster bleiben unveraendert. Zum Pruefen ohne Einstellungswechsel bietet der Tablett-Reiter `Sprache` (`/isilive sim`) je einen Button pro Sprache und pro Schrift als reine Vorschau.
13. Erfolgskriterium: Beide Einstiegspunkte bleiben lokalisiert, deterministisch und spiegeln den aktuellen Config- und Runtime-State.

## UC-14 Combat-Utility-Tracker

Ziel: Live-BRes, Bloodlust/Heroism/Time Warp, aktive Mythic+-Timer-Cutoffs, den M+-Killtracker und gesyncten Interrupt-Cooldown-State im Roster-Panel zeigen, ohne zu raten; in verifizierten Non-Challenge-Party-Dungeons duerfen nur BRes-/Bloodlust-Anzeige und weitere ausdruecklich freigegebene Utility-Pfade aktiv bleiben.

1. Trigger: Das Roster-Panel ist sichtbar und der One-Second-Utility-Ticker feuert, oder ein manueller Refresh, ein lokaler Lust-Spellcast oder ein `UNIT_AURA`-Update des Spielers verlangt einen Tracker-Refresh, oder die UI wird erneut sichtbar, waehrend der Utility-Tracker aus dem Hidden-Modus als dirty markiert ist.
2. Verarbeitung: Das Addon scannt `C_Spell.GetSpellCharges` mit Struct-Return (`currentCharges`, `maxCharges`, `cooldownStartTime`, `cooldownDuration`) fuer Battle Resurrection und iteriert die `HARMFUL`-Auren des Spielers ueber `C_UnitAuras.GetAuraDataByIndex("player", index, "HARMFUL")` fuer die Erschoepfungsvarianten von Bloodlust, Heroism und Time Warp.
3. Regel: Nur numerische Aura-`spellId`-Werte duerfen am Lust-Lookup teilnehmen; geschuetzte, geheime, String- oder sonstige nicht-numerische Werte muessen sicher ignoriert werden, ohne den gesamten Lust-Scan abzubrechen.
4. Regel: `UNIT_AURA`-Updates mit `isFullUpdate=true` nach Zone-/World-Transitions oder UI-Reloads muessen den aktiven Lust-State hydrieren, ohne einen neuen Onset-Callback auszufeuern.
5. Regel: `PLAYER_ENTERING_WORLD` darf beim Uebergang in eine Party-Instanz keine Battle-Res-ready- oder Bloodlust-ready-Ansage ausloesen; ein aktiver Challenge-Kontext darf dabei keinen synthetischen Timer-Reset erhalten. Beim Verlassen einer Party-Instanz wird ein stale Challenge-Timer mit unterdrueckten BR-/Bloodlust-ready-Klanghinweisen zurueckgesetzt, damit keine 60-Sekunden-Erinnerung ausserhalb des Dungeons weiterlaeuft.
6. Verarbeitung: Solange ein aktiver Mythic+-Timer laeuft und das Roster-Panel sichtbar ist, darf der One-Second-Utility-Ticker nur die betroffenen CD-, Ready- und M+-Zeilen gezielt aktualisieren und keinen vollstaendigen Roster-/Layout-Render ausloesen. Der M+-Timer besitzt keinen eigenen Frame-`OnUpdate`-Poller; jeder produktive `GetTimerData()`-Read liest die Blizzard-World-Elapsed-Zeit geschuetzt bei Bedarf und behaelt bei fehlenden, fehlerhaften, geschuetzten oder nicht-finiten Werten den letzten belastbaren Stand. In einem verifizierten `trackedPartyRun` ohne M+-Timer darf der Ticker nur den Utility-Rescan fuer BRes-/Bloodlust-Anzeige treiben. Hidden-Modus darf diesen Utility-Poller nicht weiterlaufen lassen, und beim erneuten Oeffnen der UI darf genau ein frischer Utility-Rescan nur auf dem ersten sichtbaren Render nach Dirty-Markierung stattfinden.
6a. Verarbeitung: Nach einem verifizierten LFG-Invite-Target-Announce zeigt die untere M+-Killtracker-Zeile bis `CHALLENGE_MODE_START` den belastbaren Ziel-Dungeon plus Keystufe linksbuendig und pulsierend auf dem leeren Balken, der dabei gedaempft golden leuchtet und von einem langsamen Lichtstreifen ueberlaufen wird; Prozent-Platzhalter bleibt sichtbar; die Keystufe erscheint nur, wenn sie positiv verifiziert numerisch vorliegt. Sobald der Key gestartet ist, endet der Puls; der Balken zeigt wieder den Forces-Fortschritt, und Dungeonname plus gestartete Keystufe aus dem M+-Timer bleiben ruhig darauf stehen.
6b. Verarbeitung: Wenn waehrend aktiver Prozentdaten ein verifizierter Ziel-Dungeon bekannt ist, bleibt dessen Name linksbuendig als helles Outline-Label mit dunkler Hinterlegung auf dem Prozentbalken sichtbar; die aktive Keystufe wird direkt daneben nur angezeigt, wenn sie positiv aus dem gestarteten M+-Timer-Keylevel stammt, und darf nicht aus der Target-Dungeon-Aufloesung uebernommen werden.
6c. Verarbeitung: `KillTrack` muss auf `PLAYER_REGEN_ENABLED` und vor jedem aktiven Refresh-Ticker-Notify die Blizzard-Live-Szenariodaten erneut lesen und daraus die Pull-/Gesamtprozentwerte aktualisieren, damit abgeschlossene Pulls sofort in UI und Nameplate-Restbedarf sichtbar werden.
6d. Verarbeitung: Der periodische Killtracker-Notify darf nur bereits durch Nameplate-Events oder einen expliziten Vollscan entdeckte aktive Overlays aktualisieren. Ein erneuter Scan aller moeglichen Nameplate-Unit-Tokens bleibt Aktivierung, Key-Start und Einstellungswechseln vorbehalten.
7. Output: Die Tracker-Zeile zeigt BRes-Charges/Cooldown, das aktuelle Lust-Icon samt kompakter Restzeit ohne redundantes `BL:`-Praefix, aktive `+3/+2/+1`-Timer-Cutoffs und Death-Penalty-Loss, den Pre-Key-Zieltext oder den aktuellen Killtracker-Prozentstand mit aktivem Dungeon-plus-Keylevel-Label, oder `--`, wenn Daten fehlen. In einem verifizierten `trackedPartyRun` ohne M+-Timer duerfen BRes und Lust angezeigt werden; Mythic+-Timer-Cutoffs, Death-Penalty-Loss, M+-Killtracker-Prozentdaten und Keylevel bleiben leer beziehungsweise M+-gebunden. Wenn der Tracker waehrend eines laufenden M+-Timers zuvor null verfuegbare Battle-Res-Aufladungen oder einen positiven Battle-Res-Cooldown beobachtet hat und ein spaeterer natuerlicher Scan entweder den angezeigten Battle-Res-Cooldown bei null sieht oder mindestens eine verfuegbare Aufladung findet, spielt der eigene Battle-Res-ready-Klanghinweis genau einmal pro Wiederverfuegbarkeit; der erste verfuegbare Battle-Res-Zustand direkt nach Key-Start bleibt stumm, danach wird jede weitere Wiederverfuegbarkeit angesagt. Sichtbare UI-Rescans muessen denselben Transition-Pfad verwenden wie der Factory-CD-Tracker, damit der angezeigte Nullpunkt nicht an der Ready-Ansage vorbei aktualisiert wird. Key-Ende-, Key-Abbruch-, Dungeon-Eintritts-, Dungeon-Verlassen-, Gruppen-Verlassen-, `trackedPartyRun`-Refreshes oder sonstige Nicht-laufend-Refreshes duerfen diesen Klanghinweis nicht ausloesen und verwerfen den beobachteten Ready-Zyklus, damit ein spaeterer Welt-/Zonen-Refresh keine nachtraegliche Ansage erzeugt. Wenn der Tracker waehrend eines laufenden M+-Timers mit aktiver Gruppe zuvor einen aktiven Bloodlust-/Heroism-/Time-Warp-Erschoepfungsdebuff beobachtet hat und entweder der angezeigte Erschoepfungs-Timer null erreicht oder ein spaeterer natuerlicher Scan keinen aktiven Erschoepfungsdebuff mehr findet, spielt der eigene Bloodlust-ready-Klanghinweis und wiederholt ihn bei unbenutzter Verfuegbarkeit alle 60 Sekunden, bis ein neuer aktiver Erschoepfungsdebuff beobachtet wird; UNIT_AURA-Removal-Payloads muessen dafuer einen CD-Scan ausloesen, weil Aura-Entfernungen keine belastbare `spellId` mehr liefern muessen. Key-Ende-, Key-Abbruch-, Dungeon-Eintritts-, Dungeon-Verlassen-, Gruppen-Verlassen-, `trackedPartyRun`-Refreshes oder sonstige Nicht-laufend-Refreshes oder fehlende aktive Gruppe duerfen diesen Klanghinweis und seine 60-Sekunden-Erinnerungen nicht ausloesen und verwerfen den beobachteten Ready-Zyklus, damit ein spaeterer Welt-/Zonen-Refresh keine nachtraegliche Ansage erzeugt. Bei Addon-Sprache `deDE` verwenden Battle-Res-ready und Bloodlust-ready die deutschen statischen Ogg-Dateien, alle anderen Addon-Sprachen bleiben bei den englischen Dateien. Bei ausgeblendeter UI bleiben die eventgetriebenen CD-Refreshes fuer diese Ready-Klanghinweise erlaubt, waehrend der dauerhafte Hidden-CD-Ticker aus bleibt.
8. Output: Roster-Zeilen zeigen zusaetzlich gesyncten Interrupt-Status in der `Kick`-Spalte: `ready` in Gruen, wenn verfuegbar, rote Restsekunden waehrend Cooldown und `-` in Grau, wenn die Spec keinen Interrupt hat oder der Pet-Interrupt aktuell nicht verfuegbar ist, zum Beispiel Demonology Warlock ohne Pet. Ein gedaempftes `?` heisst unbekannt: kein isiLive oder keine frischen Kick-Daten (im Key ist der Addon-Chat gesperrt).
9. Verarbeitung: Interrupt-State wird lokal ueber `KickTracker` verfolgt; pet-basierte Interrupts fuer Warlock Affliction/Destruction (`Spell Lock`) und Demonology (`Axe Toss`/`Spell Lock`) tracken die Pet-Cast-Unit getrennt, damit der Cooldown nur startet, wenn das Pet wirklich castet und nicht der Spieler. Heal-Specs ohne Interrupt (Holy Paladin spec 65, Mistweaver Monk spec 270, Restoration Druid spec 105, Discipline Priest spec 256, Holy Priest spec 257) sind explizit in `NO_INTERRUPT_SPEC_IDS` gelistet und liefern `hasKick=false`, sodass die `Kick`-Spalte ein graues `-` rendert statt einen ungueltigen Cooldown.
10. Regel: Gesynctes `hasKick = false` fuer No-Interrupt-Specs muss in der `Kick`-Spalte als `-` gerendert werden, nicht als `0s` oder `ready`, und als `KICK:-1:0` uebertragen werden, damit Peers es von einem ready Interrupt unterscheiden koennen.
11. Regel: Ein lokaler Kick-Cooldown darf nur durch beobachteten Interrupt-Cast oder exakte Blizzard-Cooldown-API-Daten in den laufenden Zustand wechseln; wenn keine dieser Quellen einen aktiven Cooldown belegt, darf das Addon keinen synthetischen oder geratenen Cooldown erzeugen.
12. Regel: Wenn Raid-Hard-off lokales Kick-Tracking unterdrueckt, darf Kick-Sync erst wieder aufgenommen werden, nachdem exakte Blizzard-Cooldown-Daten, ein neu beobachteter Post-Raid-Interrupt-Cast oder eine exakte `no kick`-Aufloesung den Zustand erneut belastbar hergestellt haben; malformed KICK-Payloads werden fail-closed verworfen, fremde Casts duerfen die Suppression nicht aufheben, und solange kein exakter Zustand vorhanden ist, bleibt der Kick-State unresolved und unsent.
13. Regel: `CHALLENGE_MODE_COMPLETED` und `CHALLENGE_MODE_RESET` raeumen den M+-Timer-Snapshot sofort vollstaendig auf (`completed=false`, `timer=0`, `timeLimit=0`, `keyLevel=0`, `deaths=0`) und aktualisieren die CD-Tracker-Zeile, sodass die Timer-Box nach beendetem oder abgebrochenem Key nicht mit veralteten Werten stehen bleibt. `PLAYER_ENTERING_WORLD` darf einen aktiv laufenden Key niemals stoppen oder Zeitstaende zuruecksetzen und bleibt nach bereits geloeschtem Snapshot wirkungslos.
14. Erfolgskriterium: Die Zeile, der M+-Killtracker und die `Kick`-Spalte aktualisieren deterministisch, bleiben nicht-negativ und verhalten sich stabil, wenn relevante APIs fehlen, gemischte Aura-Payloads mit valider und invalider Datenform auftreten oder Zone-/Reload-Aura-Restores spaet eintreffen; beim erneuten Oeffnen nach Hidden-Modus muss der aktuelle Utility-Zeilenstate sofort sichtbar sein, und ein abgeschlossener Pull darf nicht bis zum naechsten Combat-Start unsichtbar bleiben.

## UC-15 LFG-Detektion und Portal-Highlight

Ziel: LFG-Einladungen und eigene Listings sollen das Portal-Highlight und die Chat-Hinweise deterministisch ausloesen, ohne Pending-Invite-Races oder Sprach-Fallbacks.

1. Trigger: `LFG_LIST_APPLICATION_STATUS_UPDATED` meldet `invited` oder `inviteaccepted`, `LFG_LIST_ACTIVE_ENTRY_UPDATE` meldet eine eigene aktive Listing-Info, oder ein bestaetigter Gruppenbeitritt trifft ein, nachdem der lokale LFG-Status bereits ein verifiziertes Dungeon-Ziel kennt.
2. Verarbeitung: Der zentrale geschuetzte Dispatcher reicht fuer `LFG_LIST_APPLICATION_STATUS_UPDATED` nur `searchResultID` und `newStatus` in seinen wiederverwendeten Argument-Slot; das eingeschraenkte `kstringLfgListChat`-Gruppennamenfeld wird dort nicht persistiert. Der Status wird kleingeschrieben normalisiert; Listingdetails werden anhand der SearchResult-ID gelesen und die Activity-zu-Map-Aufloesung nutzt nur exakte Aktivitaetsdaten. Namen, Tokens oder andere heuristische Fallbacks bleiben unresolved.
3. Verarbeitung: Der Invite-Kontext bleibt bis zur exakten Bestaetigung per `inviteaccepted` pending; danach wird der erkannte Dungeon-Zielzustand gesetzt und das Portal-Highlight ohne Sound aktiviert. Wenn LFGDetect bereits einen konkreten lokalen Map-Kontext hat, wird dieser an den gemeinsamen Highlight-Resolver weitergereicht und hat Vorrang vor peer-synced Highlight-Quellen. Der direkte Target-Dungeon-Chat fuer einen Accepted-Invite nutzt denselben verifizierten Listing-Payload wie die Centerbox und wird vor einem moeglichen synchronen Highlight-/Status-Refresh gelockt, damit stale Resolver-Zustaende keine zweite alte Chatzeile ausgeben.
4. Regel: Eine eigene Queue-/Listing-Detektion triggert das Portal-Highlight ueber den injizierten Callback; Portal-Sound bleibt fuer Queue- und Invite-getriebene Updates unterdrueckt.
5. Anzeige: Die Centerbox fuer eine angenommene M+-Einladung zeigt den verifizierten Dungeon und, wenn der akzeptierte LFG-Kontext eine konkrete `activityID` oder `mapID` liefert, einen klickbaren Portal-Button ueber denselben strikten Activity-/Map-Resolver. Angenommene Raid-LFG-Anmeldungen rendern keine isiLive-Centerbox.
6. Fallback: Wenn beim Gruppenbeitritt kein direktes `inviteaccepted` beim Accepted-Invite-Pfad angekommen ist, darf dieselbe Centerbox nur bei aktiviertem `Group-join target notice` aus `ResolveLocalStatusTargetMapID` plus vorhandener Status-Dungeon-Info gerendert werden. Die Dungeon-Zeile darf die Keystufe aus Status-Dungeon-Info oder aus einem konkret im LFG-Gruppentitel enthaltenen `+N` anzeigen; ohne diese Quelle bleibt die Dungeon-Zeile level-los. Ein accepted `mapID` darf nicht mit einem veralteten `latestQueueDungeonName` aus einem anderen Queue-/Activity-Kontext kombiniert werden; der Name muss entweder aus passendem Queue-Kontext, Teleport-MapID-Aufloesung oder gar nicht kommen. Ohne diesen verifizierten lokalen Zielkontext, bei deaktiviertem Gruppenbeitritts-Zielhinweis oder bei einem Reload-Roster-Mirror-Restore einer bestehenden Gruppe bleibt der Fallback stumm; `Accepted-invite notice` und `Group-join target notice` sind getrennt schaltbar. Wenn die direkte Accepted-Invite-Centerbox bereits gerendert wurde, erzeugt der Gruppenbeitritt keine zweite Centerbox fuer denselben Join.
7. Regel: `GROUP_ROSTER_UPDATE` ohne Gruppe loescht den gesamten LFG-Zustand inklusive pending invites, aber nur beim echten Gruppenende (`GetNumGroupMembers() == 0`); `CHALLENGE_MODE_START` und die aktive Challenge-Map allein loeschen den Invite-Zustand nicht mehr, sondern erst der echte Dungeon-Eintritt ueber den finalen Map-Check.
8. Erfolgskriterium: Erkennungen erscheinen einmalig und lokalisiert, late `inviteaccepted`-Events bleiben korrekt aufloesbar, identische Listing-Updates erzeugen keinen inkonsistenten Highlight-State, und unbekannte Namen werden nie als Dungeon-Ziel geraten.

## UC-16 BR- und Bloodlust-Gruppen-Announce

Ziel: Jeder BR- und Bloodlust-Cast eines isiLive-Spielers wird im Mythic+ und in einem verifizierten `trackedPartyRun` genau einmal als lokalisierte Chat-Zeile an alle isiLive-Peers verteilt, ohne die 12.0-`ADDON_ACTION_FORBIDDEN`-Regression von `SendChatMessage` zu treffen und ohne `"table index is secret"`-Spam durch Casts anderer Spieler zu produzieren.

1. Trigger: `UNIT_SPELLCAST_SUCCEEDED` feuert mit `unit == "player"` waehrend `C_ChallengeMode.GetActiveChallengeMapID()` einen aktiven Key meldet oder `RuntimeState.IsTrackedPartyRunActive()` einen verifizierten Non-Challenge-PartyRun-Kontext meldet.
2. Regel: Casts anderer Spieler werden vor jeder Spell-ID-Inspektion verworfen, weil deren `spellID` in 12.0-Protected-Zonen als Secret-Value maskiert ist und ein direkter Table-Lookup `BR_SPELL_IDS[spellID]` die Fehlermeldung `"table index is secret"` ausloest.
3. Verarbeitung: Die eigene `spellID` wird gegen die aus `data/isiLive_spells.lua` abgeleiteten Sets `BR_SPELL_IDS` (Rebirth, Raise Ally, Intercession, Soulstone Resurrection) und `LUST_CAST_IDS` (Bloodlust, Heroism, Time Warp, Primal Rage, Fury of the Aspects, Harrier's Cry, Feral Hide Drums, Drums of Fury / Mountain / Maelstrom / Deathly Ferocity, Ancient Hysteria, Netherwinds) geprueft.
4. Regel: Ein 3-Sekunden-Dedup-Fenster pro verifiziertem `sourceName|spellID` schluckt duplizierte Cast-Events im selben Burst; bleibt der Castername unresolved, wird weder geraten noch gesendet. `CHALLENGE_MODE_START` und `CHALLENGE_MODE_COMPLETED` rufen `Reset()` und loeschen die Dedup-Map vollstaendig.
5. Regel: Der Sender broadcastet nur, wenn der zugehoerige Toggle aktiv ist. `chatAnnounceBR == false` blockiert BR-Announces, `chatAnnounceLust == false` blockiert Lust-Announces; beide sind standardmaessig aktiv und leben in der `Chat Announcements`-Sektion der Blizzard-Settings.
6. Verarbeitung: Der Sender ruft `Sync.SendCombatAnnounce(kind, sourceName, spellID)` auf. Die Payload `BRLUST:<KIND>:<caster>:<spellID>` geht mit Prioritaet `NORMAL` ueber `DispatchAddonMessage` und damit ueber den ChatThrottleLib-Pfad; wenn die Lib nicht geladen ist, fallback auf raw `C_ChatInfo.SendAddonMessage`. `SendChatMessage` wird nicht verwendet, damit 12.0-Taint-Zonen keinen `ADDON_ACTION_FORBIDDEN`-Popup ausloesen.
7. Verarbeitung: Der Sender rendert parallel die eigene Chat-Zeile lokal via `ctx.ShowCombatAnnounce` in `DEFAULT_CHAT_FRAME`, damit er seinen eigenen Cast auch solo oder ohne isiLive-Peers in der Gruppe sieht.
8. Verarbeitung: `Sync.ProcessAddonMessage` erkennt `BRLUST:` als eigenen Bucket und exponiert `{kind, caster, spellID}` als `result.combatAnnounce`; `HandleChatMsgAddonEvent` ruft `ctx.showCombatAnnounce(...)`, das den lokalisierten Template-Text (`COMBAT_CHAT_BR_USED` / `COMBAT_CHAT_LUST_STARTED`) via `ctx.Print` in den Chat schreibt.
9. Regel: Unbekannte `BRLUST`-Kinds (also alles ausser `"BR"` und `"LUST"`) werden auf Empfaengerseite still verworfen, damit ein zukuenftiger Sender mit neuem Kind keinen Log-Spam produziert.
10. Regel: Nicht-isiLive-Gruppenmitglieder sehen nichts; die Verteilung laeuft ausschliesslich ueber den Addon-Message-Kanal zwischen isiLive-Peers. Bei `N` isiLive-Usern in einer Gruppe meldet jeder Caster seinen eigenen Cast, und alle `N-1` Peers bekommen die Zeile.
11. Realm-Darstellung: Die realm-strippende Display-Logik liegt in `factory/isiLive_factory_combat_announces.lua.FormatDisplayName` und wird sowohl vom Self-Render- als auch vom Peer-Render-Pfad genutzt; Cross-Realm-Namen behalten dabei ihren Realm-Suffix.
12. Erfolgskriterium: Ein BR- oder Lust-Cast im Mythic+ oder verifizierten `trackedPartyRun` erzeugt genau eine sichtbare Chat-Zeile pro isiLive-Empfaenger, der Self-Render beim Sender, keinen `ADDON_ACTION_FORBIDDEN`-Popup und keinen `"table index is secret"`-Fehler; Toggles entfernen die Zeile vollstaendig auf Senderseite, Peers ausserhalb eines aktiven Keys oder verifizierten `trackedPartyRun` sehen keine Zeile.

## UC-24 Gruppensuche- und Roster-Klassenbonus-Hinweise

Ziel: Der Spieler soll in der Blizzard-Gruppensuche und im Roster schnell erkennen, ob eine Gruppe, ein Bewerber oder ein Gruppenmitglied relevante Klassenboni fuer den aktuell eingeloggten Charakter mitbringt.

1. Trigger: Eine LFG-Suchergebniszeile, ein Suchergebnis-Tooltip, eine Bewerberzeile oder eine Roster-Zeile wird aktualisiert.
2. Verarbeitung: Das Addon liest nur die von Blizzard bereitgestellten Klassen-/Spezialisierungsdaten fuer die sichtbare Zeile beziehungsweise den sichtbaren Tooltip oder die verifizierten Roster-Klassen-/Spec-Daten. Nicht aufloesbare Klassen oder Spezialisierungen bleiben unresolved.
3. Verarbeitung: Die Relevanz wird gegen das live aufgeloeste Spielerprofil bewertet. Staerke-, Beweglichkeits- und Intelligenzboni, physischer und magischer Schadensbonus sowie Ausdauer-, Meisterschafts-, Versa- und Schadensreduktionsboni zaehlen nur, wenn sie fuer den lokalen Charakter relevant sind.
4. Regel: Battle Res, Bloodlust, Power Infusion, Devotion Aura, Atrophic Poison und aehnliche Utility-Hinweise duerfen in Tooltip-Details erscheinen, zaehlen aber nicht als kompakte gruene Suchergebnis-Marker.
5. Anzeige: Suchergebniszeilen zeigen bis zu vier gruene Herzmarker rechtsbuendig innerhalb der Blizzard-Zeile und unabhaengig davon, ob ein Drittanbieter-Addon zusaetzliche Klassenbadges zeichnet. Roster-Zeilen zeigen dieselben Marker direkt am Spielernamen, wenn die Roster-Klasse verifiziert ist und eine vorhandene Spec-ID zur Klasse passt. Der Roster-Mouseover zeigt fuer diese Marker die konkrete lokalisierte Bonuszeile, zum Beispiel `+2% Mastery`, und darf BR/BL dort zusaetzlich auffuehren; BR/BL erzeugen weiterhin keine Pluszeichen und erhoehen die Markerzahl nicht. Die Settings-Option `Group Finder: Buff rating plus signs` ist standardmaessig aktiv, kann diese Marker und die zugehoerigen Bonus-Tooltip-Ergaenzungen ausschalten und beschreibt mit untereinander stehenden fix grossen Pluszeichen-Textur-Beispielzeilen, dass 1/2/3/4 Pluszeichen einen, zwei, drei beziehungsweise vier oder mehr relevante Buffs bedeuten.
6. Anzeige: Gleiche nicht stapelnde Boni zaehlen pro Suchergebnis nur einmal, auch wenn mehrere Gruppenmitglieder denselben Buff liefern.
7. Texturvertrag: Kompakte Marker und Settings-Beispiele nutzen die Datei `Interface\AddOns\isiLive\media\plus_bonus_green.tga`; der WoW-API-Pfad darf extensionless `Interface\AddOns\isiLive\media\plus_bonus_green` sein. Instabile Font-Pluszeichen-Glyphen sind fuer dieses Feature nicht zulaessig. Bewerberzeilen platzieren echte Texturmarker rechts neben dem Klassenbadge, damit sie nicht unter Blizzard-Badges verschwinden, und duerfen keinen FontString-Markup-Fallback fuer diese Pluszeichen verwenden.
8. Verarbeitung: Bewerberzeilen duerfen Sprachflaggen nur anzeigen, wenn der Realm aus dem konkreten Bewerber-Mitgliedsnamen oder dem lokalen Realm belastbar aufgeloest werden kann; ohne Realm-/Sprachquelle bleibt die Flagge verborgen.
8. Anzeige: Bewerberzeilen zeigen die Marker neben dem Rollenbadge. Roster-Zeilen zeigen die Marker im Namensfeld vor Portal-, Sync- und Leader-Markern. Suchergebnis-Tooltips ergaenzen passende Mitgliedszeilen mit lokalisierten Bonusdetails; Roster-Mouseover ergaenzen die konkrete Bonuszeile fuer den gehoverten Spieler. Beim Programmieren werden Deutsch und Englisch gepflegt, weitere vorbereitete Locales duerfen bis zur Nachbearbeitung englische Fallback-Texte verwenden oder nachbearbeitete Uebersetzungen tragen.
9. Uebersetzungsregel: Community-PRs fuer vorbereitete Locales werden angenommen, wenn sie mit den aktuellen UI- und Regelvertraegen kompatibel gemacht werden koennen; der einreichende User wird im Changelog bedankt.
10. Ausnahme: Zeilen mit `Beförderung angeboten` beziehungsweise dessen lokalisierter Spielstil-Anzeige zeigen keine kompakten Suchergebnis-Marker.
11. Erfolgskriterium: Relevante nicht-Utility-Boni sind sichtbar und im Roster-Mouseover konkret benannt, irrelevante oder unbekannte Boni bleiben ausgeblendet, doppelte Buffquellen erhoehen die Markerzahl nicht, fehlende Drittanbieter-Badges entfernen die Marker nicht aus der Blizzard-Default-Anzeige, und Roster-Zeilen zeigen keine Marker ohne verifizierte Klasse.

## UC-17 Mob-Tooltip mit Forces-Anteil im Mythic+

Ziel: Hovern ueber einen Mob in einem aktiven M+-Run haengt eine Forces-Zeile an den Blizzard-Tooltip an, damit der Spieler vor dem Pull sieht, wie viel Forces dieser Mob beitraegt.

1. Trigger: Die Blizzard-`TooltipDataProcessor`-Post-Call-Chain feuert fuer `Enum.TooltipDataType.Unit`, waehrend `C_ChallengeMode.GetActiveChallengeMapID()` eine aktive Map-ID liefert.
2. Voraussetzung: `data/isiLive_mplus_forces.lua` ist geladen und stellt `MPlusForces.byNpcId` sowie `MPlusForces.dungeonTotal` bereit. Ohne validen Datensatz wird die Zeile nicht gerendert.
3. Verarbeitung: Der GUID wird entweder direkt aus den Tooltip-Daten oder als Fallback aus `UnitGUID("mouseover")` gezogen; `NpcIdFromGuid` parsed den Blizzard-GUID und akzeptiert nur `Creature` oder `Vehicle`. Spieler-GUIDs werden verworfen.
4. Regel: Der Eintrag wird nur gerendert, wenn die NPC-Map-ID des Datensatzes mit der aktiven Challenge-Map-ID uebereinstimmt; fremde Dungeon-NPCs (zum Beispiel in World-Quests) erhalten keine Zeile.
5. Verarbeitung: Die Zeile wird ueber die lokalisierte Format-Vorlage `L.TOOLTIP_MOB_PROGRESS_LINE` mit `count`, `(count / total) * 100` und `total` formatiert (enUS `+%d progress (%.2f%% of %d)`, deDE `+%d Fortschritt (%.2f%% von %d)`, alle 8 Sprachen synchron) und mit der Farbe `(0.4, 0.8, 1)` via `tooltip:AddLine(...)` angehaengt. Der Locale-Getter wird ueber `MobTooltip.SetLocaleGetter(ctx.GetL)` von der Factory verdrahtet.
6. Regel: Ein `OnTooltipCleared`-Hook auf `GameTooltip` loescht die per-Tooltip-Dedup-Map, damit `TooltipDataProcessor`-Rerenders desselben Mobs keine Doppelzeilen stapeln.
7. Regel: `MobTooltip.SetEnabled(false)` gated das Rendering komplett; bei deaktiviertem Feature wird keine Zeile gerendert, auch wenn alle anderen Voraussetzungen stimmen.
8. Regel: 12.0-Secret-Value-Guards greifen an drei Stellen, bevor ein Wert verglichen oder als Pattern-Match ausgewertet wird: `C_ChallengeMode.GetActiveChallengeMapID()` (secret gemachter Wert zaehlt als kein aktiver Key), `tooltipData.guid` und der Fallback `UnitGUID("mouseover")` (secret gemachte GUID wird verworfen, damit der SetWorldCursor-Tooltip-Pfad keinen `"attempt to compare field 'guid' (a secret string value tainted by 'isiLive')"`-Fehler produziert). Ein secret gemachter Wert an irgendeiner dieser Stellen unterdrueckt das Rendering.
9. Erfolgskriterium: Hovern ueber einen Dungeon-Mob im aktiven Key zeigt eine stabile Forces-Zeile, Hovern ausserhalb eines Keys oder auf fremden Mobs erzeugt keine Zeile, Tooltip-Rerenders duplizieren die Zeile nicht.

## UC-18 Nameplate-Forces-Overlay im Mythic+

Ziel: Eine optionale Live-Anzeige auf jeder feindlichen Namensplakette waehrend eines aktiven M+-Keys zeigt dem Spieler den Forces-Beitrag dieses Mobs ohne Mouseover.

1. Trigger: `NAME_PLATE_UNIT_ADDED` / `NAME_PLATE_UNIT_REMOVED` / `CHALLENGE_MODE_START` / `PLAYER_ENTERING_WORLD` / `SCENARIO_UPDATE` feuern, waehrend `C_ChallengeMode.IsChallengeModeActive()` `true` liefert und der User `mobNameplateEnabled` aktiviert hat.
2. Voraussetzung: `data/isiLive_mplus_forces.lua` ist geladen und liefert `MPlusForces.byNpcId` plus `MPlusForces.dungeonTotal[mapID].total`.
3. Aktivierungs-Gate (alle vier muessen halten): aktiver Key, User-Toggle gesetzt, `UnitReaction(unit,"player") <= 4` (hostile/neutral, friendly Units skipped), `UnitGUID` ist ein nicht-leerer String und kein Secret Value.
4. Verarbeitung: Der GUID wird in eine NpcID umgewandelt (Pattern-Match auf den Blizzard-GUID, akzeptiert nur `Creature` und `Vehicle`), und der `count`-Wert aus `MPlusForces.byNpcId[npcId]` wird durch `MPlusForces.dungeonTotal[mapID].total` geteilt -> `percent = count / total * 100`. Diese DB-basierte Berechnung ist die primaere Quelle und muss auch rendern, wenn `C_ScenarioInfo.GetUnitCriteriaProgressValues` nicht verfuegbar ist; die Blizzard-API wird nur als Fallback genutzt, wenn die DB den NPC nicht kennt (frischer Patch-Mob vor naechstem MDT-Refresh).
5. Regel: `BuildText` rendert `<percent>%` oder versteckt das Frame, wenn der Anteil nicht ermittelbar ist (Secret Value, leerer String, fehlender NPC im DB). Standardmaessig bleibt nur der Mob-Anteil sichtbar. Nur wenn `mobNameplateShowRemaining == true` ist und `KillTrack.GetData()` fuer dieselbe aktive `mapID` einen belastbaren `rawCount`/`total`- oder `percent`/`total`-Stand liefert, wird zusaetzlich `/<remaining>%` angehaengt; ohne passende KillTrack-Daten bleibt nur der Mob-Anteil sichtbar. Nach Combat-Ende muss der Restbedarf mit dem live aktualisierten KillTrack-Gesamtstand konvergieren.
6. Regel: 12.0-Secret-Value-Guards greifen vor jedem `==`/`~=`/`<=`/`<`/Pattern-Match-Operator: `mapID`, `numCriteria`, `quantity`, `totalQuantity`, `unitGUID`, `unitReaction`, `percentString`. Die Reihenfolge ist `type() -> IsSecretValue() -> Comparison`, niemals umgekehrt, da der Comparison-Operator den Stack tainted, bevor der Guard laeuft.
7. Regel: Frame-Pool pro `unit`-Token, sodass `CreateFrame` hoechstens einmal pro gleichzeitig aktivem Nameplate-Slot gerufen wird. `NAME_PLATE_UNIT_REMOVED` versteckt das Frame und entfernt den Pool-Eintrag.
8. Regel: Plater- oder Platynator-Soft-Detect zeigt eine dezente Warnung in den Settings; `mobNameplateEnabled` defaultet auf `true` fuer Frischinstallationen, damit die Forces-Prozentanzeige im Key ohne manuelles Aktivieren sichtbar ist.
9. Verarbeitung: `appearance.fontSize` wird via `ApplyFont(fontString)` als `SetFont(file, size, flags)` mit dem Template `GameFontNormalOutline` und Default-Fallback `Fonts\\FRIZQT__.TTF` / `OUTLINE` auf den FontString uebertragen, sowohl bei Frame-Erstellung als auch bei jedem Refresh, sodass Slider-Aenderungen ohne `/reload` durchschlagen.
10. Positionierung: Wenn Platynator auf dem beobachteten Blizzard-Nameplate-Objekt ein sichtbares Display mit `widgets` und einem Health-Widget `details.kind == "health"` bereitstellt, wird dieses sichtbare Health-Widget als Anchor-Ziel genutzt. Sonst wird Blizzards `UnitFrame.healthBar` genutzt, solange `UnitFrame` an der Namensplatte haengt und sichtbar ist. Hat ein externes Addon es abgehaengt oder versteckt (Plater ruft `ClearAllPoints` + `SetParent(nil)` bzw. `Hide` auf), wird es uebersprungen und Platers bzw. ein kompatibler `unitFrame.healthBar` genutzt; ein spaeteres Abhaengen korrigiert der naechste Sweep. Sonst bleibt das Nameplate-Frame selbst das Anchor-Ziel. Der X/Y-Offset wird auf 8 px Grundabstand addiert, negative Werte ruecken an den Balken heran. Das Overlay-Frame bleibt auf `UIParent`, damit externe Nameplate-Skalierung die konfigurierte Schriftgroesse nicht veraendert. Bei Position `RIGHT` beginnt der Text direkt am rechten Rand des Anchor-Ziels und ist linksbuendig; bei `LEFT` endet der Text direkt am linken Rand und ist rechtsbuendig; `TOP` und `BOTTOM` bleiben zentriert. Dadurch darf die Zahl nicht durch Zentrierung in einem breiten Overlay-Frame sichtbar vom HP-Balken wegrutschen.
11. Erfolgskriterium: Im aktiven Key zeigt jede feindliche Namensplakette eine deterministische, lokalisierungsneutrale Forces-Zahl, die der Mouseover-Tooltip-Zeile entspricht; bei aktivierter Restbedarfs-Option folgt der noch benoetigte Dungeon-Fortschritt im Format `<mob>%/<rest>%`. Ausserhalb eines Keys oder bei nicht-feindlichen Units bleibt das Overlay versteckt.

## UC-20 Clear-Log-Buttons im Settings-Administrativ

Ziel: Den User die beiden On-Reload-Debug-Logs (Queue-Debug, Runtime-Log) per Klick aus dem Settings-Panel leeren lassen, ohne die Slash-Command-Variante kennen zu muessen.

1. Trigger: Klick auf den `Clear Queue Debug Log`- oder `Clear Runtime Log`-Action-Button in der Administrative-Sektion des Blizzard-Settings-Canvas.
2. Verarbeitung: Der Klick ruft `config.onClearQueueDebugLog()` bzw. `config.onClearRuntimeLog()`. Die Factory verdrahtet diese auf `ctx.clearQueueDebugLog` und `ctx.clearRuntimeLog`, dieselben Dispatcher die auch `/isilive qdebug clear` und `/isilive log clear` nutzen.
3. Regel: Beide Buttons zeigen einen lokalisierten Label-Text aus `L.SETTINGS_QUEUE_DEBUG_CLEAR` / `L.SETTINGS_RUNTIME_LOG_CLEAR`; alle 8 Sprachen synchron.
4. Regel: Der Refresh-on-Language-Change-Pfad in `RefreshSettingsControls` zieht die Button-Labels nach Sprachwechsel automatisch nach.
5. Erfolgskriterium: Klick auf einen der beiden Buttons leert sofort den jeweiligen Log-Buffer (verifizierbar via `/isilive log status` oder `/isilive qdebug status`); die Slash-Command-Variante bleibt parallel verfuegbar.

## UC-21 Multi-Kick-Extras im Roster-Tooltip

Ziel: Klassen mit mehreren Interrupt-Spells (Prot Paladin via Avenger's-Shield-Talent, theoretisch auch Demo Warlock Inner Demons) sollen alle ihre aktiven Kick-Cooldowns sichtbar machen, nicht nur den primary. Die Mehrwert-Information bleibt im Hover-Tooltip, damit die `Kick`-Spalte selbst weiterhin kompakt bleibt.

1. Trigger: Der lokale Spieler castet einen Spell, der in der klassen-spezifischen `CLASS_INTERRUPT_LIST` aufgefuehrt ist, aber nicht der aktuell registrierte primary-Slot fuer seine Spec ist. `KickTracker.OnCast(unit, spellID)` erkennt das via zweistufigem Match: erst `GetSpellDataByID(specData, spellID)` (primary), dann `FindExtraKickSpell(spellID)` (extras-Whitelist).
2. Voraussetzung: Die Klasse muss in `CLASS_INTERRUPT_LIST` gelistet sein. Aktuell unterstuetzt: `PALADIN = {96231, 31935}` (Rebuke + Avenger's Shield) und `WARLOCK = {19647, 119914}` (Spell Lock + Axe Toss). Andere Klassen erhalten Spec-Switches via `RefreshSpec` auf `PLAYER_SPECIALIZATION_CHANGED` und brauchen keine dynamische Multi-Kick-Erkennung.
3. Verarbeitung: Bei einem extras-Match wird `extras[spellID] = {cd, cdEnd}` gesetzt, ohne den primary-Cooldown anzuruehren. Die CD kommt aus `EXTRA_KICK_CD` (z.B. `[31935] = 30` fuer Avenger's Shield) oder via Cross-Spec-Lookup in `SPEC_DATA` als Fallback. `Scan()` raeumt expirierte Eintraege automatisch beim 0.5-Sekunden-Ticker auf.
4. Verarbeitung: `GetKickInfo()` liefert jetzt zusaetzlich `extras = {[spellID] = {onCooldown, cooldownRemain, cd}}`. Der Factory-KickTracker reicht das direkt durch zu `Sync.SendKick({extras=...})` und parallel zu `Sync.SetPlayerKickInfo(self, ..., extras)`, sodass die lokale UI die eigenen extras ohne Round-Trip ueber den Addon-Channel sieht.
5. Sync: Der `KICK:`-Payload wird auf `KICK:<state>:<remain>:E:<spellID,remain>;<spellID,remain>` erweitert, wenn extras vorhanden sind; wenn zusaetzlich ein primary `spellID` synchronisiert wird, bleibt `:E:` vor `:S:<spellID>`, damit aeltere isiLive-Peers `parts[4]/parts[5]` weiterhin als Extras lesen koennen. Das `:E:`-Suffix ist optional und backwards-compatible: aeltere isiLive-Peers ignorieren unbekannte spaetere Felder und sehen den primary normal. Empty-Extras-Map fuegt das Suffix nicht an, damit der Common-Single-Kick-Case keine Bytes verschwendet. Sortierung der Pieces via `table.sort` macht das Payload deterministisch fuer die `IsBlockedBySendGate`-Dedup.
6. Receive: `Sync.ProcessAddonMessage` erkennt `parts[4] == "E"` und parsed `parts[5]` via `gmatch("[^;]+")` fuer einzelne `<spellID>,<remain>`-Paare. Sanitize-Logic in `Sync.SetPlayerKickInfo` filtert non-numerische oder negative Werte raus.
7. Peer-Propagation: `KeySync.ApplyKnownKeyToRosterEntry` interpoliert die extras analog zum primary-Remain (subtract elapsed time von `receivedAtGetTime`), filtert expirierte Eintraege raus und persistiert die Map als `info.syncKickExtras` auf dem Roster-Entry. Drift-Detection (Schwellenwert 0.6s) triggert nur dann ein UI-Refresh, wenn sich tatsaechlich was aendert.
8. Render: `ShowRosterInfoTooltip` (Roster-Hover) zeigt direkt nach der Rio-Zeile einen lokalisierten "Extra kicks:"-Header (Locale-Key `TOOLTIP_KICK_EXTRAS_HEADER` in 8 Sprachen) gefolgt von einer eingerueckten Zeile pro extra: `  <SpellName>: <remain>s`. SpellName kommt aus `C_Spell.GetSpellName(spellID)` (pcall-guarded), Fallback auf `Spell <ID>`.
9. Bekannter Constraint: Demonology Warlock Inner Demons (Felguard + Felhunter parallel, beide casten ihren eigenen Interrupt-Spell) wird aktuell **nicht** als Multi-Kick gehandhabt, weil `Spell Lock 19647` in `SPEC_DATA[266].spells` als alternativer Primary fuer den Pet-Switch-Fall (Felhunter ohne Felguard) gelistet ist. Den Array auf einen Spell zu reduzieren wuerde den Pet-Switch-Pfad brechen. Dokumentiert als Future-Work.
10. Erfolgskriterium: Im aktiven Mythic+-Run zeigt der Roster-Hover-Tooltip eines Prot Paladin mit Avenger's-Shield-Talent zwei separate Cooldowns (Rebuke in der `Kick`-Spalte und Avenger's Shield im Tooltip-Extras-Block) ohne dass der primary-Cooldown durch den Avenger's-Shield-Cast gestoert wird; Peers ohne Talent-Kick sehen weder Header noch Extras-Zeilen.

## UC-22 LFG-Invite-Liste entfernt

Ziel: Die verworfene offene Premade-LFG-Invite-Liste ist vollstaendig aus dem Addon entfernt.

1. Settings: Es gibt kein sichtbares Settings-Control fuer eine LFG-Invite-Liste.
2. Persistenz: `inviteListEnabled` ist kein bekanntes SavedVariable-Schemafeld und wird bei frischer DB nicht als Default erzeugt.
3. Module: Es gibt kein `logic/isiLive_invites.lua`, kein `ui/isiLive_invite_list.lua` und keinen TOC-Eintrag fuer diese Dateien.
4. Runtime-Wiring: Die Factory erzeugt keinen Invite-Listen-Controller und kein Invite-Listen-UI-Wiring.
5. Event-Verhalten: `LFG_LIST_APPLICATION_STATUS_UPDATED` wird nicht an einen Invite-Listenpfad weitergeleitet; die bestehende sichtbare LFGDetect-/Queue-Verarbeitung fuer positive Status-Events bleibt aktiv.
6. Hidden-Verhalten: Hidden bleibt `LFG_LIST_APPLICATION_STATUS_UPDATED` fuer Queue- und Invite-Listenverarbeitung blockiert.
7. Erfolgskriterium: User sehen keine experimentelle Extra-Liste, koennen sie nicht aktivieren, und fehlende oder mehrdeutige LFG-Invite-Daten erzeugen keinen neuen UI-Pfad.

## UC-23 Spieler-Stats-Box

Ziel: Eine optionale, eigenstaendige Spieler-Stats-Box zeigt live gelesene Primär- und Sekundaerwerte, ohne vom aktuellen Main-UI-Layout abzuhaengen.

1. Trigger: Das Addon ist geladen und der User aktiviert die Stats-Box in den Settings (`statsBoxEnabled=true`).
2. Voraussetzung: Die Stats-Box startet fuer neue oder sanitizte DBs deaktiviert; ohne explizites Enable bleibt sie unsichtbar.
3. Verarbeitung: Die Box liest Attribute ueber `UnitStat`, Combat-Ratings ueber die verfuegbaren Rating-APIs und Prozentwerte ueber direkt verfuegbare Blizzard-Live-APIs. Fehlende Werte erzeugen keine Zeile.
4. Regel: Secret Values duerfen fuer die Anzeige nur direkt via `string.format` in Text gewandelt werden; Lua-Arithmetik, `tonumber` oder Vergleiche auf diesen Werten sind verboten.
5. Regel: Klassen mit eindeutigem Primärstat nutzen den live gelesenen Klassentoken; Hybridklassen zeigen den Primärstat nur, wenn die Spezialisierungs-ID exakt live gelesen wurde. Ohne belastbare Quelle bleibt die Primärstat-Zeile unsichtbar.
6. Darstellung: Sichtbare Labels sind feste Kurzlabels (`Str`, `Agi`, `Int`, `Stam`, `Crit`, `Haste`, `Mast`, `Vers`, `Leech`, `Speed`, `Dur`, `Avoid`); bei `deDE` werden Beweglichkeit, Krit, Tempo, Meisterschaft, Vielseitigkeit und Haltbarkeit als `Beweg`, `Krit`, `Tempo`, `Meist`, `Versa` und `Haltb` angezeigt. Labels, Werte und Prozentwerte sind rechtsbuendig, die Werte-Spalte behaelt fuer groessere Live-Statwerte einschliesslich Ausdauer-Zeilen ohne Prozentwert eine stabile kompakte Mindestbreite, die Prozent-Spalte bleibt breit genug fuer `(999.99%)`, und alle sichtbaren Texte nutzen feste Blizzard-like Farben sowie einen dunklen Textschatten ohne Outline.
7. Settings: Der User kann die Box ein-/ausschalten, sperren, die Hintergrund-Deckkraft separat setzen, die Schriftgroesse inklusive Box-Geometrie ueber einen relativen Offset von `-3` bis `+3` anpassen, den Zahlenmodus auf Werte+Prozente, nur Werte oder nur Prozente setzen und Leech, Speed, Haltbarkeit, Ausdauer sowie Vermeidung einzeln ausblenden.
8. Position: Die Box speichert ihre Position in `statsBoxPosition` und aendert die Main-UI-Position nicht.
9. Screen-Clamp: Beim Ziehen bleibt die Stats-Box wie Main-UI, Center-Notice und Portal-Navigator am WoW-Sichtbereich geklemmt; der Fensterrand kann nicht ausserhalb des WoW-Fensters verschwinden.
10. Erfolgskriterium: Die Box zeigt nur verifizierte Live-Werte, bleibt layout-unabhaengig bedienbar und kann nicht ausserhalb des WoW-Fensters gezogen werden.

## UC-28 Tank-/Heiler-Todesalarm im M+-Utility-Kontext

Ziel: Der Spieler wird im laufenden M+-Run und in einem verifizierten Non-Challenge-PartyRun-Utility-Kontext sofort und unuebersehbar informiert, wenn Tank oder Heiler stirbt.

1. Trigger: `UNIT_HEALTH` fuer `player` oder `party1`-`party4` waehrend eines aktiven M+-Runs oder eines verifizierten `trackedPartyRun`.
2. Voraussetzung: `deathAlertEnabled` ist aktiv (Default an); ausserhalb eines aktiven Keys oder verifizierten `trackedPartyRun`, im Raidmodus oder bei deaktivierter Option bleibt der Pfad stumm.
3. Verarbeitung: Die Erkennung ist pro GUID edge-getriggert: nur der Uebergang lebendig zu tot loest genau einen Alarm aus; wiederholte Health-Ticks toter Spieler und der Uebergang tot zu Geist bleiben stumm. Eine Wiederbelebung schaltet die Flanke neu scharf; `CHALLENGE_MODE_START/COMPLETED/RESET` setzen Flags, Audio-Burst-Pause und sichtbare Death-Counter zurueck, und `GROUP_ROSTER_UPDATE` verwirft Flags verlassener Spieler.
4. Regel: Die Rolle kommt aus der verifizierten Rollenaufloesung (`Units.GetUnitRole`); nur `TANK` und `HEALER` erzeugen Bildschirmwarnung und WAV-Audio. Schadensausteiler-Tode werden fuer Death-Counter und Tooltips gezaehlt, bleiben aber ohne Bildschirmtext und ohne WAV. Disconnects und unlesbare (Secret-Value-)Zustaende gelten fail-closed als nicht tot.
5. Darstellung: Eine grosse rote rahmenlose Bildschirmwarnung mit lokalisiertem Rollentext in Grossbuchstaben (`TANK DIED` / `HEALER DIED`, auf `deDE` `TANK TOT` / `HEILER TOT`) und Scale-Punch-Animation (uebergross einfliegend, Fade-out nach rund 1,7 Sekunden). Die Audioform ist statisch: Tank-Tode spielen `TankDied.ogg`, Heiler-Tode spielen `HealerDied.ogg`; auf `deDE`-Clients werden stattdessen `TankDied_deDE.ogg` und `HealerDied_deDE.ogg` abgespielt, alle anderen Addon-Sprachen bleiben bei den englischen Dateien. Alle Varianten laufen ueber den konfigurierten isiLive-Soundkanal. Der gezaehlte Gesamtwert erscheint im M+-Timer-Totenkopf und im aktiven M+-Killtracker direkt hinter dem Dungeon-/Keynamen als Totenkopfmarker mit roter Zahl.
6. Native Text-to-Speech-Ausgabe bleibt deaktiviert: Es gibt keinen `C_VoiceChat.SpeakText`-Pfad, keinen TTS-Schalter und keine dynamischen Namen-/Klassenansagen. Der `deathAlertEnabled`-Gate und die Raid-Unterdrueckung bleiben vorgelagert wirksam.
7. Eigener Tod: Stirbt der Spieler selbst als Tank oder Heiler, werden Text und Audio ebenfalls ausgegeben.
8. Settings: `deathAlertEnabled` schaltet die DeathWatch-Erkennung und den Bildschirmtext. Tank- und Heiler-WAV-Ausgaben sind getrennt ueber `soundTankDiedEnabled` und `soundHealerDiedEnabled` schaltbar und laufen weiterhin ueber den global gewaehlt gespeicherten Soundkanal. Eigene Tank- und Heiler-Tode haben zusaetzliche Sound-Gates (`soundOwnTankDiedEnabled`, `soundOwnHealerDiedEnabled`, Default an), die als Child-Option unter dem jeweiligen Tank-/Heiler-Tod-Klanghinweis erscheinen und nur die eigene WAV-Ausgabe unterdruecken; Bildschirmtext, Death-Counter und Sounds fuer andere Gruppenmitglieder bleiben aktiv.
9. Diagnose: Wenn ein Tank-/Heiler-WAV-Start fehlschlaegt, wird Rolle, Fehlergrund, Kanal und Asset-Pfad diagnostizierbar ausgegeben; es gibt keinen TTS-Fallback.
10. Erfolgskriterium: Genau ein Alarm pro Tod; keine Alarme ausserhalb aktiver Keys, fuer DPS-Tode oder fuer Disconnects.

## UC-25 VIP-DK-Hilfen

Stand 12.10.2026: Regel 196 deaktiviert alle vier DK-VIP-Hilfen in isiLive zugunsten von isiBlightfallTracker. Code und gespeicherte Werte bleiben erhalten; seit 22.12.2026 steht statt der vier deaktivierten Schalter eine Hinweiszeile auf isiBlightfallTracker. Der folgende Ablauf beschreibt die erhaltene Implementierung, die weiterhin explizit getestet wird. Der Tracker uebernimmt die Einstellungen und Ghoul-Position einmalig, sofern isiLive geladen ist; bestehende Tracker-Werte haben Vorrang.

Ziel: Optionale VIP-Schalter bieten lokale Unholy-Death-Knight-Hilfen fuer Seelenernter, Putrefy, DK-Pferdeklang und fehlenden Ghoul, ohne auf unverifizierte Daten auszuweichen.

1. Trigger: `UNIT_SPELLCAST_SUCCEEDED` meldet fuer den lokalen Spieler die Spell-ID `1233448` fuer Dark Transformation.
2. Voraussetzung: Mindestens einer der Schalter `vipDkSoulReaperWarningEnabled`, `vipDkPutrefyWarningEnabled`, `vipDkApocalypseHorseSoundMuted` oder `vipDkGhoulReminderEnabled` ist aktiv. Warnungen und Ghoul-Reminder wirken nur, wenn der lokale Spieler verifiziert Death Knight und die aktuelle Spezialisierung verifiziert Unholy ist.
3. Verarbeitung: Nach dem eigenen Dark-Transformation-Cast wird die verifizierte Restcooldownzeit von `1233448` gelesen und daraus ein Timer so gesetzt, dass die anschliessende 15-Sekunden-Warnung genau die letzten 15 Sekunden vor der Wiederverfuegbarkeit abdeckt. Fehlende, maskierte oder unplausible Restzeiten ausserhalb von 5 bis 300 Sekunden fallen auf die feste Verzoegerung von 30 Sekunden zurueck. Danach wird fuer 15 Sekunden eine rote Warnung auf den aktuell eindeutig gefundenen Actionbar-Buttons der aktivierten Optionen angezeigt; entsteht dabei kein einziges Overlay, meldet sich die Warnung nicht als aktiv.
   - Simulator: Das Demo-Simulations-Tablet bietet die Warnung als Aktion `E5` in der Kategorie `alerts` an. Die Vorschau ueberspringt nur die Cooldown-Wartezeit; Klassen-/Spec-Pruefung, VIP-Schalter, Button-Erkennung und Ladungsguard laufen unveraendert, und die Vorschau verschwindet nach denselben 15 Sekunden. Zeigt sie dadurch nichts an, gibt das Tablet die lokalisierte Meldung `SIM_ACTION_E5_SKIPPED` aus.
   - Ladungsguard Putrefy: Die Putrefy-Warnung erscheint nur bei hoechstens 1 verifiziert gelesener Ladung (`C_Spell.GetSpellCharges` mit Struct-Return, Secret-Value-geschuetzt). Putrefy hat laut Tooltip 3 Ladungen mit 30 Sekunden Wiederaufladezeit; ab 2 Ladungen wuerde Aufsparen in die Ladungsgrenze laufen. Nicht lesbare Ladungen behalten das bisherige Warnverhalten. Der Guard wirkt ausschliesslich auf Putrefy, nie auf Soul Reaper.
4. Regel: Soul Reaper wird nur ueber Actionbar-Spell-IDs, Secure-Actionbutton-Attribute oder Macro-Spell-IDs mit Spell-ID `343294` erkannt. Putrefy wird nur ueber Actionbar-Spell-IDs, Secure-Actionbutton-Attribute oder Macro-Spell-IDs mit Spell-ID `1247378` erkannt. Icon-, Textur-, Namens- und Cooldown-Ratefallbacks sind nicht erlaubt.
5. Ghoul-Reminder: Der eingerueckte Schalter `vipDkGhoulReminderEnabled` ist standardmaessig aus, persistiert zusammen mit `vipDkGhoulReminderPosition` und zeigt einen frei verschiebbaren Reminder ueber den Blizzard-State-Driver `[spec:3,nopet,nomounted,novehicleui] show; hide`. Der Text kommt aus der aktiven Addon-Lokalisierung, zum Beispiel `Ghoul beschwören` auf `deDE`; alle acht gepflegten Locale-Tabellen enthalten denselben Key.
6. Event-Pfad: Der Ghoul-Reminder aktualisiert sich ueber Login-/World-/Spec-Refreshes und ueber `UNIT_PET`. Ausserhalb von Raid-Hard-off wird `UNIT_PET` sowohl an den KickTracker als auch an die VIP-DK-Hilfe weitergeleitet; im Raidmodus bleibt die VIP-DK-Verarbeitung unterdrueckt.
7. Pferdeklang-Mute: Der eingerueckte Schalter `vipDkApocalypseHorseSoundMuted` ist standardmaessig aus und mutet ausschliesslich die fest gepflegten DK-Pferde-SoundFile-IDs.
8. Settings: Der DK-Block sitzt im abschliessenden VIP-Settings-Abschnitt nach einer duennen blauen Trennlinie, bleibt auch fuer Nicht-DKs sichtbar und ist standardmaessig aus; Pferdeklang-Mute und Ghoul-Reminder sind eingerueckte DK-Child-Optionen.
9. Stop-Bedingungen: Non-player-Casts, falsche Spell-IDs, deaktivierte VIP-Settings, unverifizierte Klasse/Spezialisierung, Raidmodus-Forwarding und Spec-Wechsel bleiben stumm beziehungsweise stoppen aktive Warnungen. `PLAYER_REGEN_ENABLED` darf sichtbare Warnoverlays schliessen und Ghoul-Reminder-Deferreds anwenden, darf aber einen nach Dark Transformation bereits geplanten Warntimer nicht abbrechen.
10. Erfolgskriterium: Nur ein verifizierter lokaler Unholy-DK mit aktivierter VIP-Option sieht nach eigenem Dark-Transformation-Cast eine 15-Sekunden-Warnung auf eindeutig erkanntem Soul Reaper und/oder Putrefy; der Ghoul-Reminder erscheint nur ohne Pet, ohne Mount und ohne Vehicle-UI und nutzt den aktiven lokalisierten Text.

## UC-26 VIP-Bloodlust-Debuff-Button-Warnung

Ziel: Spieler mit echter Bloodlust-Klassenfaehigkeit sehen direkt auf ihrem Bloodlust-Button, dass sie wegen eines aktiven Erschoepfungs-/Satt-Debuffs nicht sinnvoll casten koennen.

1. Trigger: `UNIT_AURA` fuer `player`, `PLAYER_LOGIN`, `PLAYER_ENTERING_WORLD`, `PLAYER_SPECIALIZATION_CHANGED` oder `PLAYER_REGEN_ENABLED`.
2. Voraussetzung: Der Schalter `vipBloodlustDebuffButtonWarningEnabled` ist explizit aktiv. Neue und sanitizte DBs deaktivieren ihn standardmaessig; der Schalter bleibt im VIP-Settings-Abschnitt immer sichtbar, unabhaengig von der aktuellen Klasse, und steht als normale nicht eingerueckte Option direkt unter dem Gilded-Brutosaur-Mute vor der duennen blauen DK-Trennlinie.
3. Verarbeitung: Der Controller prueft zuerst die verifizierte lokale Klasse ueber `UnitClass("player")`. Nur `SHAMAN`, `MAGE`, `EVOKER` und `HUNTER` duerfen den Anzeige-Pfad oeffnen.
4. Debuff-Quelle: Der Controller scannt nur Harmful-Auren auf `player` und akzeptiert nur gepflegte Erschoepfungs-/Satt-Spell-IDs (`57723`, `57724`, `80354`, `264689`, `390435`, `95809`). Fehlt diese Quelle oder ist die Aura-ID nicht numerisch verifizierbar, bleibt die Warnung aus.
5. Button-Quelle: Markiert werden nur sichtbare Actionbar-Buttons, deren Spell-ID ueber Button-API, Action-Slot, Secure-Actionbutton-Attribut oder Macro-Spell-ID exakt als Bloodlust-Klassen- oder Pet-Spell (`2825`, `32182`, `80353`, `264667`, `390386`, `466904`, `90355`, `160452`) verifiziert ist.
6. Validierungsstand: Mage-Time-Warp-Actionbuttons wurden ingame mit Spell-ID `80353` verifiziert. Externe, nicht ingame bestaetigte Time-Warp-Varianten wie `428941` bleiben ohne Live-Observation unresolved und werden nicht aufgenommen.
7. Regel: Drums zaehlen fuer diese Warnung nicht. Icon-, Textur-, Namens-, Klassenlisten-Ratefallbacks und synthetische Button-Ziele sind verboten.
8. Darstellung: Auf jedem verifizierten sichtbaren Bloodlust-Button wird dasselbe rote Kreuz-Overlay genutzt wie bei den VIP-DK-Buttonwarnungen. Verschwindet Debuff oder Button-Ziel, wird das Overlay wieder verborgen.
9. Raid-Hard-off: Im Raidmodus wird der Eventpfad vorgelagert unterdrueckt, sodass die Warnung keinen Output erzeugt.
10. Erfolgskriterium: Nur ein verifizierter lokaler Bloodlust-Klassencharakter mit aktivem gepflegtem Erschoepfungs-/Satt-Debuff sieht ein rotes Kreuz auf eindeutig erkanntem Bloodlust-Button; Nicht-BL-Klassen, Drums, deaktiviertes Setting und unverifizierte Quellen bleiben stumm.

## UC-27 Versteckter Non-Challenge-PartyRun-Utility-Kontext

Ziel: isiLive bleibt ein M+-Tool, haelt aber ausgewaehlte Utility-Funktionen in verifizierten normalen, heroischen oder sonstigen verfolgten Non-Challenge-Party-Dungeons aktiv.

1. Trigger: `PLAYER_ENTERING_WORLD` oder ein vergleichbarer Instanzwechsel meldet `GetInstanceInfo()` fuer eine Party-Instanz.
2. Voraussetzung: Es liegt kein aktiver Challenge-Kontext vor, `instanceType == "party"`, die Difficulty-ID ist als verfolgte Non-Challenge-Party-Difficulty zugelassen, und `ResolveTrackedMythicZeroMapID()` liefert eine positive numerische `mapID`.
3. Speicherung: `RuntimeState.SetTrackedPartyRunInfo` speichert nur positive numerische `mapID` und Difficulty-ID sowie optional den beobachteten Instanznamen. Ungueltige, fehlende oder mehrdeutige Daten loeschen beziehungsweise verhindern den Zustand.
4. Erlaubte Wirkung: Der Kontext entsteht nur im `KEY`-Profil nach Regel 109, praktisch im M0-Fall (Difficulty-ID 23, Keystein noch nicht eingesetzt). Dort darf er BR-/Bloodlust-Anzeige, BR-/Bloodlust-Combat-Announces, Tank-/Heiler-DeathWatch und den Non-Challenge-DPS-Snapshot oeffnen. Normale, heroische und Zeitwanderungs-Dungeons oeffnen ihn nicht mehr.
4a. Gruppenquelle: Die BR-/Bloodlust-Anzeige darf im `KEY`-Profil entweder eine normale Gruppe oder eine automatische Instanzgruppe ueber `IsInGroup(LE_PARTY_CATEGORY_INSTANCE)` als Gruppenquelle akzeptieren. Wenn beide Gruppenquellen fehlen, bleibt die Anzeige geschlossen.
5. M+-Grenze: M+-Timer, M+-Forces, M+-Killtracker-Prozentdaten, RIO-Delta, Keystone-Level, Portal-Target-Aufloesung sowie Battle-Res-ready- und Bloodlust-ready-Klanghinweise bleiben strikt an echte M+-Runs gebunden.
6. Clear-Pfade: Beim Verlassen der Party-Instanz, beim Raid-Hard-off, beim Start eines echten Challenge-Runs oder bei unvollstaendigen Live-Daten wird `trackedPartyRun` geloescht.
7. No-Guess-Regel: Namen, Zonentexte, LFG-Titel, gespeicherte Target-Dungeons oder heuristische Fallbacks duerfen keinen Non-Challenge-Utility-Kontext erzeugen.
8. Erfolgskriterium: In verifizierten Non-Challenge-Party-Dungeons bleiben die ausdruecklich erlaubten Utility-Pfade aktiv, waehrend alle M+-spezifischen Systeme stumm oder leer bleiben.

## UC-29 Forces-Tempo im M+-Killtracker

Ziel: Der Spieler sieht im laufenden Key, ob die Gruppe fuer den naechsten Boss genug Enemy Forces hat, gemessen an seinen eigenen abgeschlossenen Runs desselben Dungeons und derselben Boss-Killreihenfolge (Regel 145).

1. Trigger: `CHALLENGE_MODE_START`, `SCENARIO_CRITERIA_UPDATE`, der aktive Killtracker-Refresh-Ticker, Kampfbeginn und -ende sowie `CHALLENGE_MODE_COMPLETED` und `CHALLENGE_MODE_RESET`, jeweils ueber `KillTrack`.
2. Verarbeitung: `KillTrack` liest alle Szenario-Kriterien einmal je Refresh, waehlt Enemy Forces ueber die gesperrte `criteriaID` (sonst das einzige beziehungsweise groesste gewichtete Kriterium) und reicht Map, verifizierten Prozentwert und Bossliste an `ForcesPace` weiter. `ForcesPace` haengt neu tote Bosse in Kriterienindex-Reihenfolge mit dem Prozentwert auf eine Nachkommastelle an.
3. Regel: Gelernt wird bei `CHALLENGE_MODE_COMPLETED` nur ein Run, der ab `CHALLENGE_MODE_START` verfolgt wurde, ohne vorab tote Bosse und mit allen Bossen erfasst; je Route bleibt der Run mit der kleinsten Summe der Kill-Prozente, `runs` zaehlt jeden gelernten Run, `tankRuns` die davon als Tank gelaufenen. `CHALLENGE_MODE_RESET` verwirft den Run.
4. Regel: Secret- oder unlesbare Boss-Kriterien erzeugen keinen Killeintrag, eine unaufgeloeste Season verhindert Lernen und Anzeige, beschaedigte gespeicherte Routen werden ignoriert.
5. Output: Solange ein Ziel existiert und `forcesPaceEnabled` an ist (Default), zeigt der Killtracker-Balken einen kuehlen Zielstrich beim Minimum der passenden gelernten Werte fuer den naechsten Abschnitt, bis zu vier gedimmte Striche fuer die spaeteren Abschnitte und das Pull-Textfeld zwischen Pulls `+x,x%`, `-x,x%` oder `0,0%`; der laufende Pull-Text hat Vorrang und wird gruen, sobald das Ziel erreicht ist. Der letzte Abschnitt zielt auf 100 %, auch nach dem letzten Boss, solange die Forces offen sind. Ist der Spieler Tank und passt eine als Tank gelaufene Route, zaehlen nur solche Routen. Ohne passende gelernte Route antworten mitgelieferte Startwerte aus eigenen Runs; ein Run mit unbekannter Killreihenfolge (Reload, Boss bei Start tot) zeigt ein Ziel, wird aber nie gelernt.
6. Erfolgskriterium: Ohne gelernte oder mitgelieferte passende Route, bei vollstaendigen Forces oder bei ausgeschaltetem Setting sieht die Killtracker-Zeile genau wie bisher aus.

## UC-30 Zeit-Tempo im M+-Killtracker

Ziel: Der Spieler sieht im laufenden Key, ob die Gruppe in der Zeit liegt, gemessen an seinem langsamsten getimten Run im selben Dungeon auf derselben Keystufe oder, ohne solchen Run, an einer Prognose der Endzeit (Regel 208).

1. Trigger: dieselben `KillTrack`-Ereignisse wie UC-29; `KillTrack` reicht jeden Snapshot an `TimePace` weiter, verstrichene Zeit, Zeitlimit und Keystufe kommen aus `MplusTimer`.
2. Verarbeitung: Fortschritt = halb Enemy Forces, halb tote Bosse. Ab `CHALLENGE_MODE_START` zeichnet `TimePace` bei jedem Fortschrittszuwachs ein Zeit-/Fortschritts-Sample auf; zusaetzlich haelt es fuer jeden Run, auch nach Reload, einen Verlauf der letzten 240 Sekunden. Die Prognose ohne Referenz ist der Median aus gesamtem Run (Zeit / Fortschritt), Tempo der letzten 240 Sekunden (ab 120 Sekunden Verlauf) und Zeitkurve des Dungeons, soweit vorhanden.
3. Regel: Gespeichert wird bei `CHALLENGE_MODE_COMPLETED` nur ein ab Start verfolgter, getimter Run (`GetChallengeCompletionInfo().onTime`) ohne vorab tote Bosse mit passender Map und Keystufe; je Season, Dungeon und Keystufe bleibt der langsamste. `CHALLENGE_MODE_RESET` verwirft den Run.
4. Output: Rechts auf dem Killtracker-Balken steht eine Badge mit Zustandswort und Abstand der prognostizierten Endzeit zum Zeitlimit ohne Vorzeichen: `IN TIME 1:12` (gruen, im Limit), `KNAPP 0:18` (gelb, bis 30 Sekunden um das Limit) oder `ZU LANGSAM 0:40` (rot, darueber). Im Kampf bleibt die Badge sichtbar und bewegt sich nur bei Kills: Die Zeit des Pulls zaehlt voll, jeder Kill wird im Tempo von vor dem Pull gutgeschrieben; zwischen zwei Kills steht der Wert, auch bei Chainpulls ueber mehrere Minuten. Im laufenden Key steht kein Dungeonname auf dem Balken. Mit Referenz ist die Prognose deren Laufzeit plus der Abstand beim selben Fortschritt, ohne Referenz der Median der Schaetzungen.
5. Erfolgskriterium: Ohne aktiven Run, am Anfang des Keys (unter 5 % Fortschritt oder 60 Sekunden) oder bei ausgeschaltetem `timePaceEnabled` bleibt die Anzeige leer.

## UC-31 Time to Kill des Ziels

Ziel: Der Spieler sieht im Key-Kampf, wie lange sein Ziel noch etwa lebt (Regel 209).

1. Trigger: Kampfbeginn im laufenden Key startet einen 0,5-s-Ticker; Zielwechsel, erster Schaden auf eine Nameplate (`UNIT_HEALTH`), `ENCOUNTER_START`/`_END`, Kampfende und Key-Ende.
2. Verarbeitung: Uhr ab Bosspull (Boss-Ziel), ab dem ersten Schaden auf die Ziel-Nameplate oder ab Kampfbeginn; gemessen wird beim letzten Treffer, dazwischen zaehlt die Anzeige gleichmaessig herunter; die Formel `t * p / (1 - p) - d` geht als Curve an `UnitHealthPercent`, der Secret-Wert direkt an `SetFormattedText`.
3. Output: `18s` ueber der Ziel-Nameplate und `TTK 18s` rechts unter dem Killtracker-Balken; unter drei Sekunden `…` bzw. `TTK …`.
4. Erfolgskriterium: Ausserhalb von Key-Kaempfen, ohne lebendes angreifbares Ziel oder bei ausgeschaltetem `ttkEnabled` ist nichts zu sehen; das M+-Regressionsbudget bleibt unveraendert.

## UC-32 Defensiv-Spalte im laufenden Key

Ziel: Der Spieler sieht im Key, welche Defensives und Externals der Gruppe bereit sind (Regeln 267 bis 269).

Stand 2026-11-22: korrigiert nach Konzept (drei Stufen), nur offline geprueft, im echten Key noch nicht bestaetigt. Seit 2026-12-04 standardmaessig an (einmalige Umstellung aller Nutzer) bei Run-Fokus ist die Spalte ausgeblendet, der Sync laeuft weiter; die What's-new-Karte `defensives_column` stellt die Spalte einmal vor.

1. Trigger: Keystart mit `defensiveTrackerEnabled` (Standard an, `DefensiveStore.IsFeatureEnabled`); Zelle und Schaetzung zusaetzlich nur bei ausgeschaltetem Run-Fokus (`IsDisplayEnabled`); Factory-Takt 1 s, eigene Casts, `DEF`-Sync der isiLive-Nutzer bis zur Chat-Sperre (ab Keystart), Sensor-Takt 0,5 s, `INSPECT_READY` fuer Talente, Keyende.
2. Verarbeitung: eigener Zustand aus den `NeverSecret`-Feldern mit Blizzards Countdown, Sync-Stand bis zum Keystart als Startwert, danach unsichtbare Aura-Container je Slot-Spell (Externals auf allen fuenf Zielen, nur bei genau einem moeglichen Zaubernden), deren secret Antwort ueber `C_CurveUtil.EvaluateColorValueFromBoolean` als Byte in Fuellung und Zahlenstreifen laeuft.
3. Output: 78-px-Zelle statt DPS mit bis zu fuenf Symbolen, Zahlen auf dem Symbol (RIO 46 px ohne "(+N)", Kick unveraendert): bereit hell, CD grau mit weissen Sekunden ("Xm" ab 100 s), aktiv blauer Rahmen mit Alpha-Puls, geschaetzt graublaue Sekunden und Fuellung, unklar "?", ohne Sensor-Client eingefroren gedimmt mit Uhr; Zeilen-Tooltip mit allen Defensives, Quelle und Alter.
4. Erfolgskriterium: Ausserhalb des Keys, im Raid, mit eingeschaltetem Run-Fokus (dann keine Schaetzung, der `DEF`-Sync laeuft weiter; die Checkbox bleibt bedienbar und nennt den Grund) und mit ausgeschaltetem Schalter bleibt die bisherige DPS-Darstellung; kein Sensorwert erreicht Lua-Logik; Container entstehen nur ausserhalb des Kampfs und unter dem Budget von 100; ohne freien Container zeigt nur der betroffene Slot "?".
5. Vorschau (Regel 270): `/isilive testall` bzw. `/isilive sim`, Reiter `Im Key`, Aktion C14 zeigt alle Zustaende samt Tooltip ohne Key und Gruppe aus einer eigenen Demo-Quelle; sie endet mit der Demo und aendert oder sendet nichts.

## Nichtfunktionale Regeln

1. Kein spekulatives Verhalten: unresolved oder mehrdeutiger Map-Kontext bleibt unresolved; kein Name-/Token-Fallback-Guessing.
2. Combat-protected UI-Operationen werden sicher verschoben, waehrend Fensterverschieben moeglich bleibt; Teleport-Action-Buttons duerfen Parent-Frames nicht auf protected promoten.
3. Leader-only-Aktionen bleiben fuer Nicht-Leader deaktiviert.
4. Hidden-Modus soll nicht-essentielle Verarbeitung anhalten, Queue-Scanning und permanentes Polling unterdruecken, Background-Roster- und Addon-Message-Sync aktiv halten, eventgetriebene Pre-Rendered-UI-State-Updates erlauben und nur erforderliche Auto-Open-Transitions aktiv halten; das dedizierte Gruppen-Kick-Keep-Alive bleibt hidden nur fuer verifizierte normale Gruppen oder automatische Instanzgruppen aktiv und bleibt solo idle, hidden Leader-Promotions spielen weiterhin den Transfer-Sound, unterdruecken aber Center-Notice und Chat-Output, und hidden `LFG_LIST_*`-Suppression bedeutet, dass verpasste Queue-Capture spaeter beim Gruppenjoin nicht als Chat nachgereicht wird.
5. Blizzard-CVar-State bleibt autoritativ: `isiLive` spiegelt `advancedCombatLogging` und `damageMeterResetOnNewInstance` nur im Blizzard-Settings-Canvas und schreibt sie nur auf explizite User-Klicks; der Blizzard-Damage-Meter-Reset auf Challenge-Start bleibt aktiv, wenn API-Support existiert.
6. RIO-Delta-Rendering muss deterministisch und nicht-negativ bleiben; nur `(+X)`.
7. UI-Visibility-Toggle ueber `CTRL+F9` muss auch im Combat anforderbar bleiben; wenn Combat-Lockdown `Show` oder `Hide` blockiert, wird der angeforderte Zustand auf `PLAYER_REGEN_ENABLED` wiederholt. `CHALLENGE_MODE_START` auto-hidet das Main-Window nur, wenn `Auto-Close on Key Start / Solo` aktiviert ist.
8. Während Combat ist nicht-essentielle Event-Verarbeitung durch das Runtime-Gate suspendiert; essentielle Events laufen weiter.
9. Re-Sync- und Key-Share-UI-Aktionen muessen Click-Spam-Guards erzwingen.
10. Event-Gate-Dispatch-Fehler muessen ueber Error-Callbacks fuer Diagnostik gemeldet werden, ohne den Gate-Loop zu terminieren.
11. Persistente Stats-Speicherung bleibt begrenzt: keine persistente History fremder Spieler und kein persistenter `Runs together`-Cache.
12. Das Verlassen oder Entferntwerden aus einer normalen Party muss den aktuellen Frame-Visibility-State behalten und ehemalige Mitglieder als Ghost-Zeilen halten, bis ein deterministischer Prune-Pfad eintritt; aktive Mitglieder muessen dabei weiterhin vor persistierten Ghosts sichtbar bleiben. Ghosts sind pro Charakternamen eindeutig, nicht pro Party-Slot, und werden erst ab fuenf aktiven Mitgliedern regulaer geprunet. Damit eine dauerhaft kleine Gruppe beim Durchwechseln von Mitgliedern nicht unbegrenzt waechst, ist die Ghost-Historie zusaetzlich hart begrenzt: es bleiben hoechstens die zehn juengsten Abgaenge erhalten, aeltere werden verworfen. Die Reihenfolge stammt aus einem monoton steigenden Stempel beim Ghost-Werden, nicht aus der Tabellen-Iterationsreihenfolge.
13. Manuelles Markieren, Tank blau und Heiler gruen, ist ueber sichere Rollenicon-Buttons fuer alle Gruppenmitglieder in 5er-Gruppen ohne Leader-Beschraenkung verfuegbar.
14. Roster-Rollen nutzen die vorhandene Gruppenrollenzuweisung nur bis eine verifizierte Inspect-Spezialisierung vorliegt; danach korrigiert `GetSpecializationRoleByID` fuer genau diese Spezialisierung die sichtbare und sortierende Rolle, ohne Namen, Labels oder unvollstaendige Daten zu raten.
15. Raid-Gruppenerkennung bei mehr als 5 Mitgliedern blendet die Addon-UI aus, unterdrueckt Background-Processing einschliesslich hidden Kick-Keep-Alive und delayed Post-Run-Refresh-Ausfuehrung, gibt keine Raid-Transition-Notice aus und blockiert das Zurueckschalten auf M/V, bis die Gruppengroesse wieder Party ist. War die Main-UI direkt vor der Raid-Unterdrueckung sichtbar, wird sie beim Rueckweg aus dem Raid wieder geoeffnet; war sie geschlossen, bleibt sie geschlossen.
16. Die optionalen `Esc`-Tooling-, Travel-, Mounts- und Addons-Strips bleiben lokalisiert, schliessen das Game-Menu vor dem Oeffnen ihrer Ziele und halten `ReloadUI` auf einem Secure-Macro-Pfad (`/click GameMenuButtonContinue` + `/reload`), der `ActionButtonUseKeyDown` spiegelt; blockierte Secure-Refreshes fuer diesen Button und sichere Mount-Macro-Buttons werden auf `PLAYER_REGEN_ENABLED` wiederholt, waehrend die Strips als vorab gemountete `GameMenuFrame`-Kinder keinen deferred Host-Frame-Re-Show-Pfad im Combat ausfuehren. Externe Addon-Shortcuts bleiben an verifizierte Addon-Installation, Aktivierung, optionales Load-on-Demand-Laden, beobachtet geschlossenes `GameMenuFrame` und registrierte Slash-Aliase gebunden, tolerieren eine kurze verzoegerte Registrierung desselben exakten Slash-Alias, fuehren den verifizierten Handler direkt mit `msg, editBox` aus und nutzen keinen Chat-Edit-Fallback; der isiLive-Shortcut oeffnet direkt die Settings.
17. Hidden Legacy-Settings-Controls bleiben aus den Blizzard Settings entfernt und nutzen aktuell feste Runtime-Defaults: `DPS`-Spalte an, Marker fuer alle sichtbar, feste Namenstrunkierung und Legacy-`Travel`-Grid mit 2 Spalten.
18. Ready-Check-Lifecycle-Updates muessen den dedizierten Ready-Check-Refresh-Pfad nutzen, damit Row-Background-State, Waiting-Sandglass-Marker sowie der 20-Sekunden-Hold fuer `ready` und fuer explizit/unbeantwortet `notready` deterministisch zurueckgesetzt werden, ohne Secure-Role-Button-Attribute neu zu schreiben. Der Readycheck-Button bleibt ein Secure-Macro-Button fuer `/readycheck`; Lua-Click-Logging darf diesen Secure-OnClick nicht ersetzen. Wenn exakt fuenf gueltige Ready-Check-Teilnehmer in einem aktiven Ready-Check als bereit markiert sind, spielt der abschaltbare Ready-Check-Komplett-Klang genau einmal.
19. Power Infusion wird ausserhalb des Raids nur aus verifizierten Aura-Daten erkannt. Lokale Chat- und Center-Ausgaben folgen dem PI-Texthinweis-Schalter; der separate PI-Empfangsklang spielt nur fuer den lokalen Empfaenger, nutzt `PowerInfusionReceived.ogg` beziehungsweise auf `deDE` `PowerInfusionReceived_deDE.ogg`, folgt dem gespeicherten Soundkanal und bleibt bei deaktiviertem `soundPowerInfusionReceivedEnabled` stumm. Verifizierte PI-Erkennungen duerfen nur vom lokal verifizierten PI-Caster per isiLive-Addon-Sync (`PI:<caster>:<recipient>:10060`) an Peers verteilt werden; Empfaenger rendern daraus dieselbe lokale PI-Ausgabe, Self-Echo wird nicht doppelt gerendert, und unvollstaendige oder falsche PI-Payloads bleiben stumm.
20. Locale-Tag-zu-Sprachflaggen-Aufloesung muss tooltip-hotpath-sicher aus einer statischen Lookup-Tabelle erfolgen. Ein Tooltip-Hover darf nicht `Languages.SUPPORTED` iterieren oder die Alias-Map lazy neu aufbauen.
21. Roster-Leader-Marker muessen den echten `UnitIsGroupLeader`-State spiegeln; Leader-Zeilen bekommen eine 16x16-Krone, und wenn dieselbe Zeile auch den blauen `isiLive`-Verbindungspfeil hat, bleibt die Reihenfolge `arrow -> crown`.
22. Dieselbe Sounddatei oder derselbe SoundKit-Key darf im selben Ausgabekanal und expliziten Spam-Scope innerhalb von strikt weniger als einer Sekunde nicht erneut abgespielt werden; ab genau einer Sekunde sowie fuer abweichende Kanaele oder Spam-Scopes ist die Wiedergabe wieder zulaessig.
23. Ready-Check-Zeilen zeigen `ready`, `notready` und `waiting` sowohl ueber den Zeilenhintergrund als auch ueber das jeweilige Blizzard-Statussymbol; die 20-Sekunden-Holds behalten Symbol und Hintergrund gemeinsam und laufen danach gemeinsam aus.
24. Meldet der Client per `UI_ERROR_MESSAGE` exakt den lokalisierten Text `ERR_PET_SPELL_NOPATH` ("No path available for your pet"), spielt ausserhalb des Raids sofort die statische Pet-Stuck-Sprachansage `PetStuck.ogg` beziehungsweise auf `deDE` `PetStuck_deDE.ogg` ("Achte auf deinen Begleiter!") ueber den gespeicherten Soundkanal. Weitere Treffer innerhalb von 5 Sekunden, andere Fehlermeldungen, Secret-Value-Payloads, eine fehlende Client-Konstante und ein deaktiviertes `soundPetStuckEnabled` bleiben stumm.
25. Eine eingehende Gruppeneinladung (direkte Einladung ueber `PARTY_INVITE_REQUEST` oder Gruppensuche-Status `invited`) spielt ausserhalb des Raids sofort die statische Sprachansage `GroupInvite.ogg` beziehungsweise auf `deDE` `GroupInvite_deDE.ogg` ("Gruppeneinladung.") ueber den gespeicherten Soundkanal, auch bei versteckter Main-UI und im Kampf, und wiederholt sie alle 5 Sekunden, solange der Blizzard-Einladungsdialog offen ist beziehungsweise die Bewerbung live `invited` ohne `pendingStatus` meldet. Annehmen, Ablehnen, Ablauf, ein deaktiviertes `soundGroupInviteEnabled` oder `soundGroupInviteLoopEnabled` und der Raid beenden die Wiederholung; die versteckte LFG-Queue-Verarbeitung bleibt gesperrt.
26. Im Raid bleibt isiLive standardmaessig hart aus. Nur mit dem jeweiligen Opt-in aus dem Settings-Abschnitt `Raid` spielen dort der Beschwoerungs-Hinweis samt 5-Sekunden-Wiederholung, die Pet-Stuck-Sprachansage oder der Leiterwechsel-Ton; der eigene Sound-Schalter gilt weiter, und ein Raid-Leiterwechsel erreicht nie die M+-Zielpipeline. Meldet der Client `ERR_UNINVITE_YOU`, spielt in Gruppe und Raid ohne Opt-in die Sprachansage `GroupRemoved.ogg` beziehungsweise auf `deDE` `GroupRemoved_deDE.ogg` ("Ihr wurdet aus der Gruppe entfernt!"), abschaltbar ueber `soundGroupRemovedEnabled`.

Das Runtime-Verhalten in diesem Dokument wird von `tools/validate_usecases.lua` validiert.
Aktive Regelvertraege aus `RULES_LOGIC.md` werden von `tools/validate_rules_logic.lua` validiert und ebenfalls waehrend `tools/validate_usecases.lua` erzwungen.
Die aktuelle Szenarioanzahl wird bei jedem Lauf von `lua tools/validate_usecases.lua` ausgegeben; eine fest eingetragene Baseline waere regelmaessig veraltet.

1. UC-01 und UC-02: strikte Queue-Target-Aufloesung und Queue-Highlight-Verhalten ohne spekulativen Fallback; mehrdeutige Single-Struct-`activityIDs` bleiben unresolved.
2. UC-03: Exact-Map-Suppression und Umgang mit Shared-Portcast-Mehrdeutigkeit.
3. UC-04 und UC-05: Cooldown-Erkennung, Formatverhalten und State-Behandlung.
4. Event-Konsistenz: Target-Clear-Verhalten unter API-Shape-Varianten, gruppierte negative Application-Follow-ups und geschuetzte API-Fehler.
5. UC-07: Challenge-Start-Baseline-Capture und `(+X)RIO`-Rendering im Roster inklusive non-negativer Clamp.
6. UC-08: Post-Run-Stats-Snapshot-Capture fuer `M+` und verfolgte Non-Challenge-Party-Exits, begrenzte Persistenz sowie Tooltip- und Roster-Rendering.
7. UC-09: Secure-Button-Konfiguration der manuellen Role-Marker.
8. UC-10: Raid-Size-Zero-Process-Verhalten, hidden UI-Suppression und kein Raid-Notice-Output.
9. UC-11 und UC-12: Secure-World-Marker-Button-Konfiguration fuer M+Marker und Compact-Layout-Visibility-Logik fuer M/V/H.
10. Taint-Hardening: verschobene Secure-Attribute-Writes, verschobene `Esc`-Shortcut-Secure-Button-Refreshes, insecure Teleport-Grid-Aktionen und combat-sicheres Collapse-Handling.
11. UC-13 und UC-14: Game-Menu-Tooling-/Travel-/Mounts-/Addons-Strips mit semantischen sekundaeren Action-Zustaenden, Ruhestein-Auswahl, VIP-Gast-Sound-Schalter, Lokalisierung inklusive ruRU-Font-Override, Close-then-Open-Verhalten, verschobener Secure-Reload-Button-Refresh, sichere Mount-Macro-Shortcuts, Direct-Opener-Fallback-Auswahl, task-orientierte Settings-Reihenfolge mit kuehlen Section-Cards, Settings-Canvas-State-Mirroring, Background-Opacity-Verhalten, Live-BRes-/Bloodlust-/M+-Timer-Rendering, kompakter aktiver Lust-Timer, M+-Killtracker-Live-Refresh mit aktiver Keylevel-Anzeige und gesyncte Interrupt-Cooldown-Anzeige.
12. UC-15: LFG-Detektion ohne Name-Fallbacks, locale-aware Chat-Hinweise, pending-invite Race-Hardening, konkrete lokale LFG-Map-Prioritaet, Highlight-Dispatch und Centerbox-Portalbutton aus verifiziertem Activity-/Map-Kontext.
13. UC-24: Gruppensuche- und Roster-Buff-Rating-Pluszeichen ohne Guessing, mit kompakteren Flaggen und Pluszeichentexturen, Spielerprofil-Relevanz, Utility-Ausschluss fuer kompakte Marker, BR/BL nur in Roster-Mouseover-Bonuszeilen, nicht-stapelnder Buffzaehlung, Blizzard-Default-kompatibler Suchergebnisposition, Bewerber-Pluszeichen rechts neben dem Klassenbadge als echte Texturen, Roster-Pluszeichen direkt am Spielernamen aus verifizierter Klasse und passender Spec-ID, Bewerber-Sprachflaggen aus verifiziertem Realm, default-aktivem Settings-Schalter, `media/plus_bonus_green.tga`-Texturvertrag sowie vorbereiteten Locale-Fallbacks inklusive akzeptierter Community-Uebersetzungen.
14. UC-16: BR-/Lust-Self-Cast-Filter gegen 12.0-Secret-Value-Spam, 3s-`sourceName|spellID`-Dedup aus einem verifizierten Namen, Toggle-Gating, ChatThrottleLib-Routing via `BRLUST`-Addon-Message, Receiver-Dispatch in lokalisierten Template-Zeilen und Drop-On-Unknown-Kind; PI-Erkennung aus verifizierten Aura-Daten, Secret-Value-feste Spell-ID-Pruefung und isiLive-Peer-Sync nur durch den lokal verifizierten PI-Caster.
15. UC-17: Mob-Tooltip-Forces-Rendering in der kuehlen gemeinsamen Textrolle nur bei aktiver Challenge-Map-ID mit passendem NPC-Dataset, Per-Tooltip-Dedup gegen `TooltipDataProcessor`-Rerender und `SetEnabled(false)`-Gate; das Nameplate-Pendant nutzt eine transparente Compact-Overlay-Flaeche.
16. UC-25: VIP-DK-Hilfen mit Default-aus-Settings im durch eine duenne blaue Linie abgetrennten DK-Block, lokalem Dark-Transformation-Cast, verifizierter Unholy-DK-Quelle, eindeutigen Actionbar-Spell-IDs inklusive Secure-Actionbutton-Attributen, eingeruecktem DK-Pferdeklang-Mute, eingeruecktem lokalisiertem verschiebbarem Ghoul-Reminder, `UNIT_PET`-Refresh ausserhalb Raid-Hard-off und Stop-Pfaden ohne Ratefallbacks.
17. UC-26: VIP-Bloodlust-Debuff-Button-Warnung mit default-aus, immer sichtbarem VIP-Schalter, verifizierter lokaler Bloodlust-Klasse, verifizierten Erschoepfungs-/Satt-Auren, exakten Bloodlust-Klassen-/Pet-Spell-IDs, ausdruecklichem Drums-Ausschluss und Stop-Pfaden ohne Ratefallbacks.
18. UC-27: versteckter Non-Challenge-PartyRun-Utility-Kontext aus verifizierten Party-Instanz-, Difficulty- und MapID-Daten, begrenzt auf das `KEY`-Profil und damit praktisch auf den M0-Fall, mit Freigabe fuer BRes-/Bloodlust-Anzeige, Combat-Announces, DeathWatch und DPS-Snapshot ohne Oeffnung von M+-Timer-, Forces-, RIO-, Keylevel- oder Ready-Sound-Pfaden; normale, heroische und Zeitwanderungs-Dungeons erzeugen keinen Kontext, und automatische Dungeonfinder-Instanzgruppen gelten ueber `IsInGroup(LE_PARTY_CATEGORY_INSTANCE)` als belastbare Gruppenquelle.
19. UC-28: edge-getriggerte Tank-/Heiler-Todeswarnung, getrennte Sound-Gates,
    sichtbare Death-Counter und fail-closed Verhalten ausserhalb verifizierter
    Party-Utility-Kontexte.

## UI-Darstellungsvertraege fuer 0.9.363

1. Die Stats Box rendert jede sichtbare Stat-Zeile mit ihrer fest zugeordneten,
   von den anderen Stats unterscheidbaren Farbe fuer Label, Wert, Prozent und
   dezente Zeilentinte. Ihre live Datenquelle und Zeilenstruktur bleiben
   unveraendert.
2. Der Haupttitel der M+-UI rendert keinen `BETA`-Zusatz. Der allgemeine
   Beta-Status und der Beta-Hinweis in Settings bleiben bestehen.
3. Oberer Titeltrenner und Trenner unter den Tabellenueberschriften enden bei
   identischen horizontalen Insets von jeweils 8 px.
4. Im 500 px breiten M+-Layout enden Aktionszeile, Portalreihe, BR-/BL- und
   M+-Timer sowie Killtracker gemeinsam bei x=494. Linke Kanten, Buttonbreiten,
   vertikale Positionen, Datenquellen und Secure-Aktionen bleiben unveraendert.
5. Die kompakten V- und H-Layouts rendern Managementaktionen und M+Marker auf
   einer ununterbrochenen Main-Frame-Flaeche. Zusaetzliche dunkle Innenkarten
   oder innere Flaechentrenner werden nicht erzeugt.
6. Der aktive V-/H-/M+-Layoutschalter nutzt die staerkere primaere Flaeche,
   inaktive Schalter die ruhige Titelflaeche. Die festen V-/H-Masse,
   Buttonpositionen und Secure-Worldmarker bleiben unveraendert.
7. Der sichtbare `isiLive`-Titel behaelt im M+-Layout seinen ganzzahligen
   y-Anker `-8`. Alle 20 px hohen Titelbuttons einschliesslich M+, H, V,
   Utility, Lock, Settings und Schliessen verwenden in allen Layouts den
   gemeinsamen ganzzahligen `TOPRIGHT`-y-Anker `-4`.
8. Main-Frame, Center-Notice, Portal-Navigator und Demo-Simulator verwenden
   dasselbe `UICommon.CreateCloseButton`: kompakter `×`-Text auf ruhiger
   blau/slate Flaeche im Defaultzustand und ein zurueckhaltender roter
   Gefahrzustand nur bei Hover beziehungsweise Press. Die jeweiligen
   Schliessen-Klickpfade bleiben unveraendert.

## UI-Vertrag fuer Notices ab 0.9.403

1. Center-Notices zeigen die semantischen Typen Information (`i`), Warnung (`!`) und Aktion (`>`) durch Marker und schmalen Farbstreifen an. Vorhandene Warnfelder stufen die Notice als Warnung ein; ein verfuegbarer Teleport-Button kennzeichnet eine Aktion. Der Portal-Navigator ist eine Aktion.
2. Die gemeinsamen Notice-Flaechen, kuehlen Raender, dezenten oberen Akzente, goldenen Center-Notice-Ueberschriften und Body-Typografie bleiben erhalten.
3. Center-Notices verwenden beim Einblenden und bei einem Wechsel der Notice-Kategorie einen wiederverwendeten 0,14-Sekunden-Alpha-Uebergang. Der Portal-Navigator verwendet denselben Uebergang beim Einblenden und bei einem Status-Refresh. Die Animation aendert keine Click-Pfade, Secure-Attribute oder Notice-Daten.
4. Deterministische Abdeckung: `UICommon notice kind uses a semantic marker and short reusable transition` und `Center notice rich warning field renders red and blinks`.

## UI-Vertrag fuer reduzierte Bewegung und kompakte M+-Run-Zeile ab 0.9.404

1. `reduceMotion` hat den Schema-Default `false`. Bei `true` werden laufende Center-Notice-Uebergaenge gestoppt und kuenftige Notice-Fades sowie Portal-Zielpulse unterdrueckt; Notice-Inhalt und statische aktive Portal-Zielmarkierung bleiben sichtbar. Der Anzeige-Standardwert-Reset setzt die Option auf `false` und wendet den Wert live an. Die Option ist nicht mehr in den Settings sichtbar; eine Schema-Migration setzt einen gespeicherten Wert `true` auf `false`.
2. Die kompakte M+-Run-Zeile verwendet fuer den Prozentwert 14 px und fuer den Fortschrittsbalken 10 px bei unveraenderter Zeilenhoehe, Datenquelle und Farbsemantik.
3. Deterministische Abdeckung: `UICommon notice kind and reduced motion use semantic markers and brief transitions`, `TeleportUI keeps target refreshes silent and skips pulse when reduced motion is enabled`, `Settings display preview follows live values and reset restores display defaults only`, `DBSchema.Sanitize fills all defaults on an empty db` und `CreateKillTrackRow uses readable section color for its run label`.

## UI-Vertrag fuer Statsbox-Hierarchie und Tooltip-Geometrie ab 0.9.405

1. Statsbox-Zahlen- und Prozentwerte werden mit einer Schriftgroesse von genau `fontSize + 1` gerendert; die Grundzeilenhoehe ist 18 px und wird mit derselben Fontgroessen-Skalierung angepasst. Gepflegte Statfarben, Datenquellen und Anzeigeoptionen bleiben unveraendert.
2. Gemeinsame private Tooltip-Karten verwenden 220 px Mindestbreite, 10 px horizontalen und vertikalen Innenrand sowie 3 px Abstand zwischen Zeilen. Roster-Tooltips behalten ihre variable Breite von 220 bis 280 px bei denselben Innenraendern und Zeilenabstaenden.
3. Deterministische Abdeckung: `StatsBox applies font size offset from settings` und `UICommon.CreatePrivateTooltip + PreparePrivateTooltip + HidePrivateTooltip pipeline renders + hides`.

## Rueckverfolgbarkeit zu Quelldateien

| Thema | Dateien |
|---|---|
| Queue-Erkennung und Target-Capture | `isiLive_queue.lua`, `isiLive_event_handlers_queue.lua` |
| LFG-Detektion, Chat-Hinweise und Highlight-Dispatch | `isiLive_lfg_detect.lua`, `isiLive_factory_lfg_wiring.lua`, `isiLive_factory_notices.lua`, `isiLive_texts.lua`, `isiLive_teleport_ui.lua` |
| Highlight-Aufloesung und Inside-Dungeon-Suppression | `isiLive_highlight.lua` |
| Teleport-Spell-Mapping und Cooldown-Verhalten | `isiLive_teleport.lua`, `isiLive_spell_utils.lua`, `isiLive_teleport_ui.lua` |
| Gruppen-Lifecycle, Leader-State-Mirroring und Roster-Rebuild | `isiLive_group.lua`, `isiLive_roster.lua` |
| RIO-Baseline-Capture und Delta-Preview | `isiLive_event_handlers_challenge.lua`, `isiLive_roster.lua`, `isiLive_test_mode.lua`, `isiLive_runtime_state.lua` |
| Last-Run-DPS-Capture und begrenzte Stats-Persistenz | `isiLive_stats.lua`, `isiLive_event_handlers_challenge.lua`, `isiLive_event_handlers_runtime.lua`, `isiLive_event_handlers_party_run.lua`, `isiLive_roster_panel.lua`, `isiLive_roster_tooltip.lua` |
| Versteckter Non-Challenge-PartyRun-Utility-Kontext | `isiLive_runtime_state.lua`, `isiLive_event_handlers_runtime.lua`, `isiLive_event_handlers_party_run.lua`, `isiLive_event_handlers_challenge.lua`, `isiLive_factory.lua`, `isiLive_factory_cd_tracker.lua`, `isiLive_factory_combat_announces.lua`, `isiLive_factory_death_alert.lua` |
| Combat-Utility-Tracker-Zeile, M+-Killtracker, Kick-State und LibKeystone-Key-Interop | `isiLive_cd_tracker.lua`, `isiLive_mplus_timer.lua`, `isiLive_killtrack.lua`, `isiLive_forces_pace.lua`, `isiLive_time_pace.lua`, `isiLive_ttk.lua`, `isiLive_ttk_nameplate.lua`, `isiLive_kick_tracker.lua`, `isiLive_sync.lua`, `isiLive_keysync.lua`, `isiLive_factory_cd_tracker.lua`, `isiLive_factory_status_helpers.lua`, `isiLive_factory_kick_tracker.lua`, `isiLive_roster_panel.lua`, `isiLive_roster_panel_kill_row.lua`, `isiLive_roster_tooltip.lua`, `isiLive_texts.lua` |
| VIP-DK-Hilfen | `isiLive_vip_dk_assist.lua`, `isiLive_action_button_overlay.lua`, `isiLive_event_handlers_runtime.lua`, `isiLive_controller_wiring.lua`, `isiLive_factory_combat_announces.lua`, `isiLive_settings_sound.lua`, `isiLive_db_schema.lua`, `isiLive_texts.lua` |
| VIP-Bloodlust-Debuff-Button-Warnung | `isiLive_bloodlust_button_warning.lua`, `isiLive_action_button_overlay.lua`, `isiLive_event_handlers_runtime.lua`, `isiLive_controller_wiring.lua`, `isiLive_factory_combat_announces.lua`, `isiLive_settings_sound.lua`, `isiLive_db_schema.lua`, `isiLive_texts.lua` |
| Leader-Transfer-Erkennung und Feedback | `isiLive_leader_watch.lua` |
| UI-Aktionen, Rollen-Buttons, Key-Share-Button | `isiLive_roster_panel.lua` |
| Anzeige-Vorschau, Anzeige-Standardwerte und Aktionszustaende | `isiLive_settings_sections.lua`, `isiLive_ui_common.lua`, `isiLive_roster_panel.lua`, `isiLive_roster_layout.lua`, `isiLive_roster_panel_kill_row.lua` |
| Esc-Tooling-/Travel-/Mounts-/Addons-Strips und Konfigurationsfenster mit Blizzard-Settings-Stub | `isiLive_ui.lua`, `isiLive_settings.lua`, `isiLive_config_window.lua`, `isiLive_factory.lua`, `isiLive_factory_settings_wiring.lua`, `isiLive_texts.lua`, `isiLive_ui_common.lua` |
| Auto-Marker-Logik, entfernt oder ersetzt | `isiLive_group.lua` nach Bereinigung |
| Raid-Size-H-Mode-UI | `isiLive_roster_panel.lua`, `isiLive_group.lua` |
| Event-Routing und Gate | `isiLive_events.lua`, `isiLive_event_handlers.lua`, `isiLive_event_handlers_runtime.lua`, `isiLive_event_handlers_queue.lua`, `isiLive_event_handlers_challenge.lua` |
| BR-/Lust-Combat-Announce, Power-Infusion-Announce und Addon-Message-Routing | `isiLive_combat_events.lua`, `isiLive_pi_tracker.lua`, `isiLive_sync.lua` (`SendCombatAnnounce`, `SendPowerInfusionAnnounce`, `ProcessAddonMessage.BRLUST`, `ProcessAddonMessage.PI`), `isiLive_event_handlers_runtime.lua` (`HandleChatMsgAddonEvent`), `isiLive_factory_combat_announces.lua` (`FormatDisplayName`, `broadcastCombatAnnounce`, `BroadcastPowerInfusionAnnounce`, `ShowPowerInfusionAnnounce`), `isiLive_texts.lua` (`COMBAT_CHAT_BR_USED`, `COMBAT_CHAT_LUST_STARTED`, `POWER_INFUSION_*`, `SETTINGS_SECTION_CHAT`, `SETTINGS_CHAT_BR_ANNOUNCE`, `SETTINGS_CHAT_LUST_ANNOUNCE`, `SETTINGS_CHAT_POWER_INFUSION_TEXT`), `libs/ChatThrottleLib/ChatThrottleLib.lua` |
| Mob-Tooltip-Forces-Anreicherung | `isiLive_mob_tooltip.lua`, `data/isiLive_mplus_forces.lua`, `tools/sync_mdt_forces.lua`, `tools/check_mplus_db_lifetime.lua`, `.github/workflows/sync-mplus-forces.yml` |
| Gruppensuche-Buff-Rating und Sprachflaggen | `isiLive_lfg_flags.lua`, `isiLive_locale.lua`, `isiLive_texts.lua`, `isiLive_settings_sections.lua`, `isiLive_db_schema.lua` |

## Deterministische M+-Belastungsabdeckung

Die Factory-Szenarien in `testmodul/isilive_test_scenarios_mplus_stress.lua`
pruefen den laufenden Key unter Event-Schueben, fuenf Minuten sichtbarem und
verstecktem Timerbetrieb, doppelten und ungueltigen Peer-Paketen sowie
unlesbaren Live-APIs. Completion, Reset und Raid-/Party-/Solo-Wechsel pruefen
auch noch ausstehende CD-Callbacks. Lastumfang und Assertions stehen im
Abschnitt M+-Belastungstests in `docs/WARTUNG.md`; lokale CPU-/Heap-Werte
ersetzen keinen Ingame-Test.

Zusaetzliche Regressionen pruefen lazy Sync-Byte-Dumps bei ausgeschaltetem,
normalem, verworfenem Deep- und ausgefuehrtem Deep-Logging sowie den direkten
Logger. Eine Factory-Regression prueft 20 Raid-/Party-Wechsel mit geplanten
CD-Callbacks: sichtbarer aktiver Key startet ohne Zusatzevent genau einen
CD-Ticker; hidden startet keiner. Show nimmt ihn wieder auf, Hide stoppt ihn
sofort. Die vorhandenen Forces-/Kick-Ticker duerfen sich dabei nicht vermehren.


## Eigene Dungeon-Bestleistung in der Gruppensuche

isiLive zeigt rechts `Du: +N` in Hellblau fuer die beste Stufe des aktuellen Charakters in diesem Dungeon der laufenden Saison. Wie im Blizzard-Mythic+-Reiter zaehlt ein zeitueberschrittener Lauf nur, wenn er mehr Wertung brachte als der Lauf in der Zeit (oder es keinen Lauf in der Zeit gibt); ein abgelaufenes +13 verdeckt also kein getimtes +12. Ohne Bestlauf steht `Du: -`; bei nicht lesbaren oder mehrdeutigen Daten bleibt die Anzeige aus. Sie funktioniert ohne PGF und bei ausgeschalteter PGF-Wertungsanzeige. Mit PGF ersetzt sie nur die Leiter-Stufe; die Gesamtwertung bleibt erhalten. Wiederverwendete Zeilen aktualisieren den Wert ohne Mouseover und erzeugen keine doppelten Labels. Die Dungeonname-Breite wird anhand lesbarer Bildschirmkoordinaten angepasst und bei fehlendem Wert wiederhergestellt; Gruppentitel und Rollenicons bleiben unveraendert.

## Navigation in der Einladungskarte

Die Karte "Einladung angenommen" zeigt unter "Quelle" eine Zeile "Navigation" mit der Zone, in der der Ziel-Dungeon liegt, z. B. `Zuldazar`, ohne Koordinaten. Fuer Saison-Dungeons steht die Zonen-UiMapID im Saison-Manifest (`entrance`); den Zonennamen liefert der Client in seiner Sprache. Andere Dungeons werden ueber die Karten- und Dungeonjournal-API aufgeloest. Hat der Saison-Portalraum ein Portal zu diesem Dungeon, folgt darunter eine zweite Zeile, z. B. `Nutze das Portal in der Jahrhundertschwelle` (in allen fuenf Sprachen lokalisiert); die Karte wird dafuer hoeher. Kann weder Zone noch Portal ermittelt werden, fehlt die Zeile.

Der grosse Teleport-Button der Karte zeigt seit 0.9.452 das Bild des Dungeons aus dem Dungeonjournal (zentriert quadratisch zugeschnitten) statt des vergroesserten, unscharfen Teleport-Icons. Fehlt ein Journal-Bild, bleibt das Teleport-Icon.

## Audiovereinheitlichung 2026-10-20

Die zehn deutschen Sprachansagen verwenden die bestaetigte maennliche Stimme 6 mit kompakten Ogg-Dateien (24 kHz mono, -19,1 LUFS +/-0,25 LU). Die englischen Sprachansagen liegen als kompakte Ogg-Dateien vor; seit 2026-11-21 ebenfalls mit Stimme 6 auf Englisch erzeugt (24 kHz mono, Vorbis, gleiche Dateinamen). Seit 2026-11-21 haben Leiterwechsel, Gruppe voll, Ready-Check komplett, Battle-Res benutzt, Bloodlust, Aggro und verfehlter Kick je eine Option "Sprache statt Effekt" (Default an, Regel 266). Alle sechs bestehenden Effektdateien einschliesslich Battle-Res-Ersatzdatei sind auf dieselbe Lautheit angeglichen; der Ready-Check nutzt jetzt `BttF_Tinkle.ogg`. Zuordnung und Pruefwerte stehen in `docs/AUDIO_ASSETS.json`. Settings, Event-Gates und Wiederholungsintervalle bleiben bestehen.

## UI-Design-Umschalter (Regel 233)

Unter Allgemein steht direkt nach "Standard-Layout beim Oeffnen" der Selektor "Design" mit `Klassisch` und `Modern`; alternativ `/isilive design classic|modern`, `/isilive design` ohne Argument nennt das gespeicherte Design. Die Wahl landet in `IsiLiveDB.uiDesign` (Standard `modern`, unbekannte Werte werden zu `modern`; beim ersten Start nach Schema-Migration 5 wird jeder Speicherstand einmalig auf `modern` gestellt, eine danach gewaehlte `classic` bleibt) und wirkt ausserhalb des Kampfs sofort; im Kampf wird sie gespeichert und wirkt nach `/reload`, eine Chatzeile sagt das. Nach dem Laden wendet `ADDON_LOADED` das gespeicherte Design an: Modern faerbt die Palette um, malt Rahmen, Texte, Buttons und Dekorationen neu und tauscht Komponenten (Timerbox, Readycheck-Zeile) aus.
