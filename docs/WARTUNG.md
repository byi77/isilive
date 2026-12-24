# Wartungsdatei

Diese Datei ist fuer den Fall gedacht, dass das Addon laenger nicht gepflegt wurde und du schnell wieder in einen sicheren Arbeitsmodus kommen musst.

## 1) Erstes Vorgehen nach laengerer Pause

Arbeite immer in dieser Reihenfolge:

1. `CHANGELOG.md` oben lesen:
   - letzte reale Version
   - letzte geplante Version
   - offene Produktentscheidungen
2. `TODO.md` lesen:
   - offene Nachzuegler
   - Doku-/Release-Sync
3. `RULES_LOGIC.md` lesen:
   - aktive Regeln sind harte Runtime-Vertraege
   - besonders wichtig: No Guess, KICK-Hard-off und Rate-Limit-Vertraege niemals nur implizit ableiten
4. `ARCHITECTURE_RULES.md` lesen:
   - aktive Architekturregeln sind ebenfalls Gate-relevant
5. `AGENTS.md` lesen:
   - Workflow-/Gate-Pflichten nicht vergessen
6. `README.md` lesen:
   - aktueller Produkt- und Verhaltensstand fuer Nutzer
7. `RELEASE.md` lesen:
   - offizieller Release-Ablauf und Freigabe-Gates
   - Release-Tag erst nach gruenem `Lua Check` auf `main`
8. `USECASES.md` lesen:
   - deterministische Laufzeit- und Validierungsbasis
9. `ARCHITECTURE.md` lesen:
   - aktueller Struktur- und Wiring-Stand

## 2) Pflicht-Gates vor jeder echten Aenderung

Mindestens das hier laufen lassen:

```powershell
lua tools/validate_usecases.lua
```

Fuer groessere Wartung oder Release-Vorbereitung immer komplett:

```powershell
stylua --check .
powershell -NoProfile -ExecutionPolicy Bypass -File tools/check.ps1
ISILIVE_MAX_FILE_LINES=3200 ISILIVE_MAX_FUNCTION_LINES=420 lua tools/lua_metrics_check.lua
lua tools/validate_rules_logic.lua
lua tools/validate_architecture_rules.lua
lua tools/validate_usecases.lua
lua tools/run_wowsim_scenarios.lua
```

`tools/run_wowsim_scenarios.lua` fuehrt jedes Simulator-Szenario aus `tools/wowsim/scenarios` aus (Regel 263, auch in CI);
ein einzelnes Szenario mit Viewer: `lua tools/wowsim/wowsim.lua <name> [--locale deDE] [--season <id>]`.

Optional, wenn du die aktuelle Coverage-Zahl lokal messen willst (CI macht das automatisch und laedt `luacov.report.out` als Artefakt hoch):

```powershell
luarocks install luacov 0.15.0-1
lua -lluacov tools/validate_usecases.lua
lua $env:APPDATA\luarocks\bin\luacov
lua tools/coverage_summary.lua luacov.report.out
```

In Git Bash / MSYS gibt `luarocks path` cmd-Syntax (`SET X=Y`) statt `export X=Y` aus. `tools/env.sh` uebersetzt die Variablen einmalig fuer die Session; ohne das findet `luacheck` seine eigenen Lua-Module nicht und `lua -lluacov ...` schlaegt an der Modul-Ladephase fehl:

```bash
source tools/env.sh
luacheck --version
lua -lluacov tools/validate_usecases.lua
```

Wenn das nicht gruen ist, nicht "kurz weiterbauen".
Vor jedem Release-Tag gilt zusaetzlich: erst `main` pushen, dann den gruenen `Lua Check` fuer genau diesen Commit abwarten. Lokal entspricht der Einstieg dafuer `tools/check.ps1` bzw. `tools/check.cmd`.

## 2.1) Agenten-Delegation

Wenn Hilfsagenten fuer Recherche, Review, Tests oder kleine Patches genutzt
werden, gelten diese Regeln:
- Agenten bleiben strikt dirigiert und arbeiten nur in klar begrenzten
  Aufgaben.
- Keine Agentenaufgabe darf den No-Guess-Vertrag aufweichen.
- Schreibende Agenten brauchen einen eindeutigen Dateiumfang und duerfen keine
  parallelen Aenderungen an denselben Dateien vornehmen.
- Release-, Commit-, Push-, Tag- und Versionierungsaktionen bleiben
  ausdruecklichen User-Kommandos vorbehalten.
- Nach Agentenarbeit bleibt mindestens `lua tools/validate_usecases.lua`
  Pflicht.

## 3) Die Stellen, die nach WoW-Patches zuerst brechen koennen

### 3.1 WoW-Interface / Addon-Load

Pruefen:
- `isiLive.toc`
  - `## Interface`
  - `## Version`
- ob das Addon nach Login ohne Lua-Fehler laedt

Typische Ursache:
- neuer WoW-Patch, aber `Interface` noch alt

Vorbeugen: `## Interface` darf mehrere kommagetrennte Werte tragen (z.B. `## Interface: 120107, 120200`);
`release.yml` prueft jeden Wert. Sobald der PTR-Build des naechsten Patches bekannt ist, den neuen Wert
zusaetzlich eintragen, dann ist das Addon am Patch-Tag nicht als veraltet markiert. Die Interface-Nummer
wird nur auf ausdruecklichen Auftrag geaendert.

Am Patch-Tag zuerst `/isilive selftest` ausfuehren (Regel 251): Es meldet je benutzter Blizzard-API
`MISSING` oder `ERROR` mit dem betroffenen Feature und zeigt so sofort, welches Feature still ausgefallen
ist (`/isilive selftest all` listet auch alle bestandenen Pruefungen). Neue API-Flaechen eines Features in
`ApiHealth.CHECKS` (`game/isiLive_api_health.lua`) nachtragen.

Vor dem Patch-Tag warnt der Workflow `.github/workflows/patch-watch.yml` (Regel 262, mittwochs 12 Uhr deutscher Zeit):
Issue "Patch Watch: TOC interface", wenn die Interface-Nummer eines neueren Test-Clients in der TOC fehlt
(eintragen nur auf ausdruecklichen Auftrag), und Issue "Patch Watch: API surface", wenn auf dem PTR eine
genutzte Funktion, ein Event oder ein Enum-Wert entfernt oder inkompatibel geaendert wird oder andere Secret-Regeln bekommt (`secret`). Jeden Fund gegen den
lesenden Code pruefen; harmlose Funde mit exaktem Detailtext in `tools/patch_watch_ack.lua` quittieren (eine
Quittierung, die kein Fund mehr braucht, nennt der Bericht zum Entfernen). Lokal:
`lua tools/check_toc_interface.lua --versions=<dir>` bzw. `lua tools/check_api_surface.lua --live=<dir>
--target=<dir>` (Aufruf wie im Workflow).

Derselbe Workflow prueft jede ID aus `data/` gegen die Spieldaten-Tabellen des neuesten Clients und meldet
eine neue Mythic+-Rotation samt Intake-Entwurf (Issue "Patch Watch: game data", Regel 265,
`tools/check_db2.lua`).

Der Selbsttest laeuft zusaetzlich automatisch (Regel 261): einmal pro Client-Build 20 s nach dem Login,
still, mit einer Chatzeile nur bei Problemen; der gepruefte Build steht in `IsiLiveDB.selftestBuild`. Er
prueft auch die Daten: Portal-Spells, Challenge-Maps und LFG-Activities der bedienten Season (mit
Instanz-Abgleich), das Spell-Manifest, die Consumables, die Interrupt-Spells des Kick-Trackers und die
Item-IDs aus `data/isiLive_items.lua` (Keystone). Neue ID-Listen unter `data/` dort in
`ApiHealth.RunDataChecks` aufnehmen. Bringt eine neue Erweiterung ein neues Keystone-Item, nur
`ItemManifest.mythicKeystone` aendern.

Entfernt oder benennt ein Patch ein Event um, bleibt der Rest von isiLive registriert (Regel 258): jede
Registrierung laeuft ueber `EventUtils.SafeRegisterEvent`/`SafeRegisterUnitEvent`, und der Selbsttest meldet
`MISSING event <NAME> - Events`. Neue Registrierungen nie direkt ueber `frame:RegisterEvent` schreiben;
`tools/check_wow_api_compliance.lua` (`raw-event-registration`) laesst das nicht durch.

### 3.2 Dungeon-/Schwierigkeits-Kontext

Pruefen:
- `isiLive_status.lua`
- `isiLive_event_handlers_runtime.lua`
- `isiLive_event_handlers_party_run.lua`

Kritisch:
- `GetInstanceInfo()`
- `difficultyID`-Mapping fuer Normal/Heroic/Mythic: einzige Stelle ist `data/isiLive_difficulties.lua`
  (`DifficultyManifest`, Zugriff ueber `addonTable.Difficulties`), ebenso die Raid-Labels und die
  LFG-`categoryID`-Werte (Dungeons 2, Raids 3)
- `C_Map.GetBestMapForUnit("player")`

Wichtig:
- `M+` wird ueber `CHALLENGE_MODE_COMPLETED/RESET` erkannt
- `M0` wird aktuell ueber `mythic non-challenge dungeon exit` erkannt
- fuer `M0` wird der Gruppen-Roster beim Eintritt eingefroren und spaeter beim Exit verwendet

Wenn Blizzard Difficulty-IDs aendert, nur `data/isiLive_difficulties.lua` anpassen. Der Test "Difficulty manifest owns every literal difficulty and LFG category ID" schlaegt fehl, sobald eine Runtime-Datei wieder eine eigene Literal-ID fuehrt.

### 3.3 Blizzard Damage Meter API

Pruefen:
- `isiLive_stats.lua`
- `isiLive_event_handlers_challenge.lua`

Kritisch:
- `C_DamageMeter`
- `GetCombatSessionFromType`
- Session-Typen `overall/current`
- `combatSources`
- `amountPerSecond`
- `totalAmount`

Wenn Blizzard die Struktur aendert, bricht die DPS-Anzeige.

### 3.4 Season-/Dungeon-Daten

Die vollstaendige oeffentliche TODO-Liste fuer einen Saisonwechsel steht in
`docs/SAISON_WECHSEL.md`. Diese Checkliste ist bei jedem Wechsel abzuarbeiten;
der folgende Abschnitt dokumentiert die technischen Hintergruende und den
aktuellen Projektstand.

Pruefen:
- `data/isiLive_seasons.lua`
- `isiLive_season_data.lua`
- `docs/SEASON_INTAKE.md`
- `docs/SAISON_WECHSEL.md`
- `tools/check_season_intake.lua`

Kritisch:
- `SeasonManifest.activeSeasonID`
- pro Dungeon `mapID`, `activityIDs`, `portalSpellIDs` und `displayOrder`
- pro Dungeon `names`, `shortCodes`, `challengeMapAliases` und optional `minimumPlayerLevel`
- pro Season `autoDetectFromChallengeMaps`, `requiresForces`, `mdtDirectory`, `inactivePortalMessageByLocale` und `portalNavigator`
- pro verifiziertem Dungeon `verification.status`, `verification.verifiedAt` und `verification.source`

`data/isiLive_seasons.lua` ist die einzige manuell gepflegte Runtime-Saisonquelle. `isiLive_season_data.lua` kompiliert daraus die Lookup-Flaechen fuer Teleports, LFG-Activities, Namen, Kurzcodes, Reihenfolge, Stufengates und Portalraum. Keine dieser Zuordnungen parallel in Verbraucherdateien pflegen. Die grosse, generierte und verfallende `data/isiLive_mplus_forces.lua` bleibt separat.

Abgeleitet und beim Saisonwechsel nicht von Hand nachzuziehen:
- Der Demo-Modus leitet sich vollstaendig aus `SeasonData` ab: Dummy-Keys zeigen auf Positionen in `GetOrderedMapIDs()` (mit Umlauf bei weniger Dungeons), Demo-Ziel ist der erste Dungeon der aktiven Season, und der Demo-Portal-Navigator nutzt denselben Layout-Builder wie der echte Navigator (`Status.BuildPortalNavigatorLayout`). Ohne aktive Season bleiben Dummy-Keys und Demo-Ziel leer statt S1-Werte zu zeigen.
- Dungeonnamen: `SeasonData.GetDungeonName` liefert zuerst den Manifest-Namen der angefragten Sprache, dann den client-lokalisierten Blizzard-Namen aus `C_ChallengeMode.GetMapUIInfo` (nur wenn die angefragte Sprache die Client-Sprache ist), zuletzt den englischen Manifest-Namen. Das Manifest braucht deshalb nur `enUS`/`deDE`; `frFR`, `ruRU`, `trTR` und nicht unterstuetzte Clientsprachen bekommen den Blizzard-Namen. Die enUS/deDE-Pflicht in der Readiness bleibt bestehen (Regeln 97/98).

Aktueller Stand (den Live-Stand liefern `lua tools/inspect_season_readiness.lua` und `lua tools/check_season_intake.lua`; diese Prosa beschreibt nur den letzten Wechsel):
- `midnight_s2` ist seit `2026-09-06` die aktive Runtime-Season (`activeSeasonID`, Commit `f162c6b`, ausgeliefert mit 0.9.383). Die Forces-DB `data/isiLive_mplus_forces.lua` ist fuer `midnight_s2` generiert; der Nachweis steht in `docs/SAISON_WECHSEL.md`.
- Tests laufen nicht auf `data/isiLive_seasons.lua`, sondern auf dem eingefrorenen Referenz-Stand `testmodul/isilive_test_reference_seasons.lua` (Regel 263); ein Saisonwechsel in `data/` bricht deshalb nur die beiden Erinnerungs-Tests (Forces-DB, diese Datei). Die echten Daten pruefen `tools/check_season_intake.lua`, `tools/inspect_season_readiness.lua`, `tools/check_mplus_db_lifetime.lua` und `lua tools/wowsim/wowsim.lua season_smoke [--season <id>]`.
- `midnight_s1` bleibt als historischer Datensatz mit `requiresForces = false` im Manifest und ist ueber die exakte Mapset-Erkennung weiterhin waehlbar. Tests haengen nicht an S1: Tests, die "eine zweite, nicht aktive Season" brauchen, nutzen die synthetische Fixture-Season aus `testmodul/isilive_test_fixture_seasons.lua` (vom echten Compiler kompiliert, `FixtureSeasons.Install` bzw. fuer Tools `FixtureSeasons.MANIFEST_PATH`). Neue Tests dieser Art keine historischen Season-IDs verwenden. Entfernen einer alten Season: `docs/SAISON_WECHSEL.md` Abschnitt 7.
- Der Test "Maintenance doc names only the manifest activeSeasonID as the active season" bricht, sobald dieser Abschnitt eine andere Season als `activeSeasonID` als aktive Runtime-Season nennt.
- Die S2-Portalraum-Belegung ist aktiv: ganz links leer, halb links Koenigsruh, oben Rubinlebensbecken, halb rechts Tempel von Sethraliss, ganz rechts leer.
- Beide Seasons stehen auf `autoDetectFromChallengeMaps = true`; Login und `CHALLENGE_MODE_MAPS_UPDATE` waehlen nur bei einem exakten, eindeutigen Blizzard-Mapset. `activeSeasonID` bleibt der manuelle Fallback.

Wenn eine neue Season startet:
- neue Season und alle Dungeon-Datensaetze ausschliesslich in `data/isiLive_seasons.lua` eintragen und die automatische Auswahl explizit erlauben oder verbieten
- Activity-, Portal-, Namens-, Kurzcode-, Reihenfolge-, Stufengate- und Portalraum-Daten nicht in LFG-, Status-, Demo- oder Tooldateien duplizieren
- Forces-DB getrennt pflegen und nur bei exaktem Match zur aktiven Season an Runtime-Verbraucher ausgeben
- Forces-Daten sind kein Aktivierungskriterium (Regel 97): `GetSeasonReadiness` prueft nur Manifest- und Darstellungsdaten, die automatische Auswahl wechselt auch bei fehlender, fremder oder abgelaufener Forces-DB. `requiresForces = true` erzwingt die passende DB nur als Build-Gate ueber `SeasonData.GetForcesReadiness`
- Eine endgueltige Ablehnung der automatischen Auswahl (kein exakter Satz, mehrdeutig, Season nicht bereit) wird nicht nach jedem Kampfende wiederholt; nur Kampf-Abbruch und eine fehlende oder leere Map-Liste (`retryable`) werden bei `PLAYER_REGEN_ENABLED` nachgeholt
- fuer die neue Season die exakte Mapset-Autoerkennung und `activeSeasonID` als manuellen Fallback beibehalten
- keine halbfertige Season live schalten und kein Datum als Umschaltquelle verwenden

Vor Aktivierung einer neuen Season verifizieren (Checkliste: `docs/SAISON_WECHSEL.md`):
- Challenge-Map-IDs, castbare Portal-Spell-IDs und Mythic+-LFG-Activity-IDs fuer alle Dungeons
- `displayOrder`, englische/deutsche Namen und alle Default-/deDE-Kurzcodes
- Portalraum-Zone und Slots
- optional eine passende Forces-DB aus dem offiziellen MythicDungeonTools-Quellstand; kein Aktivierungsblocker. Fehlt sie, liefert `SeasonData.GetMatchingForcesData()` `nil`; Nameplate-Mobprozente, Mob-Tooltips und MDT-Total-Fallback bleiben unsichtbar, der Blizzard-Scenario-Gesamtfortschritt laeuft weiter.

Bis zur Aktivierung werden verifizierte oder teilweise verifizierte Funde in `docs/SEASON_INTAKE.md` gesammelt. Jede konkrete ID braucht `Source` und `VerifiedAt`; fehlende Werte bleiben `unresolved`. `tools/check_season_intake.lua` validiert die Struktur lokal, in CI und ueber den taeglichen Workflow `.github/workflows/season-intake.yml`. Ohne Argument prueft es jede Season im Intake einzeln (die laufende Season behaelt ihre verifizierten Zeilen und ihren Drift-Abgleich, eine noch nicht im Manifest angelegte Season darf keine `verified`-Zeilen tragen); der Workflow fuehrt pro Season ein eigenes GitHub Issue.

Das optionale Manifest-Feld `upcomingSeasonID` benennt die gerade vorbereitete Season. `SeasonData.GetToolDefaultSeasonID()` liefert sie, sonst `activeSeasonID`; `inspect_mdt_season_preview.lua` und der Preview-Workflow (`--print-default-season`) nutzen diesen Default statt einer festen Season-ID. Eine unbekannte ID ist ein Manifest-Fehler (`SeasonData.MANIFEST_ERRORS`) und laesst das Intake-Gate scheitern. Die Runtime liest das Feld nie. `sync_mdt_forces.lua` schreibt ohne `--season` die `activeSeasonID` (Pflicht) und die `upcomingSeasonID` (sobald MDT sie vollstaendig liefert) als je eigene Sektion in `MPlusForcesBySeason` (Regel 260); die Runtime liest immer die Sektion der bedienten Season, die vorbereitete Season hat ihre Mobprozente damit ab dem Starttag.

### 3.4a Saisonzustand und Saisonpause (Regel 250)

Zwischen zwei Seasons laeuft 1 bis 2 Wochen keine Mythic+-Season; spielbar sind nur N, HC und M0.
`SeasonData` leitet dafuer aus `C_ChallengeMode.GetMapTable()` einen Zustand ab
(`SeasonData.GetBlizzardSeasonState()`):

| Zustand | Ausloeser | Wirkung |
| --- | --- | --- |
| `unknown` | Start, ungueltige/mehrdeutige Liste | wie bisher |
| `active` | exakter Satz einer bereiten Season | wie bisher |
| `offseason` | leere Liste direkt nach `CHALLENGE_MODE_MAPS_UPDATE` | einmal pro Sitzung Chat-Hinweis "Saisonpause", ruhige 30-s-Dungeon-Karte, Heroisch im vollen Profil, Statuszeile `Ziel-Dungeon: - (Saisonpause)` (nur in Layouts mit Statuszeile; im festen M+-Layout verborgen) |
| `unrecognized` | nicht leerer Satz, den keine Season kennt | einmal pro Sitzung Chat-Hinweis "bitte aktualisieren", Zeit-/Forces-Tempo lernen nicht, keine Season-Daten (Regel 259) |

`activeSeasonID` bleibt in allen Faellen der Fallback und aendert sich nie. In der Saisonpause zeigen Portale,
Navigator und LFG-Zuordnung weiter die zuletzt aktive Season. Bei `unrecognized` bedient isiLive dagegen keine
Season (`SeasonData.GetServedSeasonID() == nil`, Regel 259): keine Portale, kein Navigator, keine LFG-Zuordnung
und keine Forces-DB der alten Season, damit Nutzer ohne Update am Tag 0 keine falschen Dungeons sehen. Fuer die
neuen Maps nutzt isiLive nur Blizzard-Daten (Client-Name, Instanz-ID); Kurzcodes und Portale bleiben leer. Die Erkennung der Saisonpause beruht auf der Annahme, dass Blizzard in der Pause
eine leere Map-Liste liefert. Das ist **noch nicht ingame belegt**. In der naechsten Saisonpause pruefen:

1. `/isilive seasondump` ausfuehren und die Zeilen `blizzardSeasonState`, `challengeMapTable`,
   `C_MythicPlus.GetCurrentSeason`, `GetCurrentUIDisplaySeason` und `rewardLevels` sichern.
2. Liefert Blizzard eine leere Liste, muss `blizzardSeasonState=offseason` stehen.
3. Liefert Blizzard noch die alte Liste, bleibt der Zustand `active` und isiLive verhaelt sich wie in der
   Season; liefert es schon die neue, gilt `unrecognized` (neue Season fehlt im Manifest) oder `active`
   (neue Season vorbereitet). In beiden Faellen die Regel 250 und diese Tabelle mit dem Befund
   nachziehen; `GetCurrentSeason` waere dann ein moeglicher zweiter Ausloeser (User-Entscheidung).

Im Runtime-Log (`/isilive log on`) traegt jede `[SEASON] auto_select`-Zeile `state=`. Ohne Spiel pruefen:
`lua tools/wowsim/wowsim.lua offseason` (Saisonpause, unbekannte Season, Rueckkehr; `world.mapTable` ersetzt
dort die Challenge-Map-Liste).

### 3.5 BR-/Bloodlust-Combat-Events und Addon-Message-Transport

Pruefen:
- `data/isiLive_spells.lua` (Spell-IDs, siehe 3.14)
- `game/isiLive_combat_events.lua`
- `logic/isiLive_sync.lua` (`SendCombatAnnounce`, `ProcessAddonMessage.BRLUST`)
- `logic/isiLive_event_handlers_runtime.lua` (`HandleChatMsgAddonEvent`)
- `factory/isiLive_factory_combat_announces.lua` (`FormatDisplayName`, `broadcastCombatAnnounce`)
- `libs/ChatThrottleLib/ChatThrottleLib.lua`

Aktueller Soll-Zustand:
- `UNIT_SPELLCAST_SUCCEEDED` wird **nur** fuer `unit == "player"` verarbeitet. Casts anderer Spieler werden vor jeder Spell-ID-Inspektion verworfen, weil 12.0-Secret-Values sonst `"table index is secret"` werfen.
- Die Gruppen-Verteilung laeuft ueber den Addon-Message-Kanal (`BRLUST:<KIND>:<caster>:<spellID>`, Prioritaet `NORMAL` ueber `DispatchAddonMessage`), **nicht** ueber `SendChatMessage`. Sonst triggert 12.0 den `ADDON_ACTION_FORBIDDEN`-Popup in Protected-Zonen.
- 3-Sekunden-Dedup pro verifiziertem `sourceName|spellID`; unresolved Caster werden nicht gesendet. `CHALLENGE_MODE_START` und `CHALLENGE_MODE_COMPLETED` rufen `Reset()`.
- Empfaenger rendern die lokalisierten Templates `COMBAT_CHAT_BR_USED` und `COMBAT_CHAT_LUST_STARTED`; unbekannte `BRLUST`-Kinds werden still verworfen.
- Toggles `chatAnnounceBR` und `chatAnnounceLust` sind standardmaessig an und leben in der `Chat Announcements`-Sektion der Blizzard-Settings.

Typische Ursachen fuer Brueche:
- Jemand legt `SendChatMessage` zurueck in den Broadcast-Pfad → `ADDON_ACTION_FORBIDDEN`-Popup im Live-Key.
- Der Self-Cast-Filter (`unit == "player"`) wird aufgeweicht → sofortiger Log-Spam aus anderen Spielern in protected Zonen.
- Blizzard erweitert BR- oder Lust-Spell-Liste → Eintrag in `data/isiLive_spells.lua` (`battleRes` / `lustCasts`, Sated-Debuff in `lustSated`) ergaenzen, sonst fehlen Ansagen; siehe 3.14.

### 3.6 UNIT_AURA-Payload und Secret-Value-Felder (ab 12.1)

Pruefen:
- `core/isiLive_validation_helpers.lua` (`ReadPlainField`/`ReadPlainBoolean`/`ReadPlainNumber`/`ReadPlainString`, `IsSecretField`)
- `game/isiLive_pi_tracker.lua` (`ResolveFullUpdate`)
- `logic/isiLive_event_handlers_cd_coalescer.lua` (`UnitAuraUpdateRequiresCdScan`), `logic/isiLive_event_handlers_runtime.lua` (`HandleUnitAuraEvent`)
- `game/isiLive_cd_tracker.lua` (`ScanLust`), `game/isiLive_bloodlust_button_warning.lua`
- `tools/check_secret_value_guards.lua` (`WATCHED_PAYLOAD_FIELDS`), `tools/simulate_secret_value_pipeline.lua` (Szenario 5)

Aktueller Soll-Zustand:
- Kein Feld einer Blizzard-Tabelle wird direkt verglichen, konkateniert, verrechnet, laengengelesen oder als Table-Key benutzt. Jeder Zugriff laeuft ueber `Validators.ReadPlain*`; `type()` allein ist **kein** Schutz, weil es bei Secret Values luegt.
- `isFullUpdate` maskiert → Payload-Form entscheidet: keine Delta-Liste ⇒ Full Update. `isFullUpdate` fehlt ⇒ Verhalten wie vor 12.1 (kein Full Update).
- `HandleUnitAuraEvent` ruft PiTracker **vor** CD-Tracker und Bloodlust-Warnung. Ein Fehler im PiTracker-Pfad nimmt also beide mit — Fehler dort sind nie nur kosmetisch.
- Identische Dispatch-Fehler werden hoechstens einmal pro Minute geprintet.

Typische Ursachen fuer Brueche:
- Ein neues Blizzard-Feld wird direkt gelesen → Crash pro Event, Chat-Wall, und alles hinter dem Handler-Aufruf faellt still aus. Feldname in `WATCHED_PAYLOAD_FIELDS` ergaenzen, damit der Gate ihn sieht.
- Jemand ersetzt die strukturelle Ableitung durch „immer scannen“ → 40-Slot-Aura-Scan pro Unit mehrfach pro Sekunde genau im Key.

### 3.6a Deprecated-Shims und Secret-Return-Annotationen (Stand 12.1.5)

Pruefen:
- `core/isiLive_validation_helpers.lua` (`ResolveApiFunction`, `ResolveWeaponEnchantReader`, `ReadNonEmptyString`)
- `game/isiLive_api_health.lua` (`CHECKS`: Spec, Inspect-Spec, Waffenoel, Party-Chat)
- `tools/check_secret_value_guards.lua` (`WATCHED_APIS`)

Aktueller Soll-Zustand:
- `GetSpecialization`, `GetSpecializationInfo`, `GetInspectSpecialization`, `GetWeaponEnchantInfo` und `SendChatMessage` existieren in Retail 12.1.5 nur als `Blizzard_Deprecated*`-Shims. Diese laden nur bei aktiver CVar `loadDeprecationFallbacks` und sind fuer die naechste Erweiterung zur Entfernung angekuendigt. isiLive liest zuerst `C_SpecializationInfo.*`, `C_PaperDollInfo.GetTemporaryEnchantmentInfo` und `C_ChatInfo.SendChatMessage`; die globalen Namen bleiben nur Fallback.
- `C_LFGList`-Suchergebnis-, Bewerber- und Active-Entry-Strukturen sind `SecretInChatMessagingLockdown`; nur `activityIDs` und `partyGUID` sind `NeverSecret`. Alle anderen Felder laufen ueber `Validators.ReadPlainField` / `ReadNonEmptyString`.
- `WATCHED_APIS` enthaelt jede API, die isiLive aufruft und deren Retail-Deklaration `SecretReturns`, `SecretWhen*` oder `SecretIn*` traegt (56 Stand 2026-11-25, abgeleitet aus Gethe/wow-ui-source `297d7aaa`).

Nach jedem WoW-Patch:
- `Interface/AddOns/Blizzard_Deprecated*/` im neuen Client-Stand nach Namen durchsuchen, die isiLive noch global liest; gefundene Stellen auf `ResolveApiFunction` umstellen und in `ApiHealth.CHECKS` aufnehmen.
- Die Secret-Return-Annotationen der genutzten APIs neu ableiten und `WATCHED_APIS` ergaenzen; neue Treffer des Gates einzeln pruefen und entweder haerten oder mit Begruendung `-- secret-value-ok:` markieren.

### 3.6 ChatThrottleLib und Addon-Message-Prioritaeten

Pruefen:
- `libs/ChatThrottleLib/ChatThrottleLib.lua` (vendored, v24)
- `logic/isiLive_sync.lua` (`DispatchAddonMessage`, `Sync.ProcessAddonMessage`, `Sync.NormalizePlayerKey`)
- `isiLive.toc` — muss `libs/ChatThrottleLib/ChatThrottleLib.lua` vor allen isiLive-Modulen laden
- E2E-Simulatoren fuer den SHAREKEYS-Pfad und die Wire-Format-Toleranz:
  - `tools/simulate_sender_receiver.lua roundtrip` — Sender->Wire->Receiver-Handoff fuer SHAREKEYS (1 Sender + 1 Receiver), pinnt Channel-Resolve und 30s-Cooldown.
  - `tools/simulate_multi_peer_convergence.lua` — 1 Sender + 4 unabhaengige Receiver, pinnt Konvergenz und Cooldown-Isolation pro Peer.
  - `tools/simulate_cross_realm_realm_suffix.lua` — `NormalizePlayerKey` ueber Cross-Realm-Formate (Spaces, Apostrophe, Dashes); pinnt Self-Echo auch bei serverseitig gestripptem Sender-Suffix.
  - `tools/simulate_version_skew.lua` — HELLO/ACK-Parser-Toleranz ueber Versionsgrenzen, Mixed-Version-Group-State, `SplitPayload`-Empty-Field-Collapsing als bewusste Toleranz gepinnt.
  - `tools/simulate_hello_handshake.lua` — vollstaendiger HELLO/ACK/REQSYNC-Fan-Out (8 Messages: 1 ACK whisper + 7 Group-Broadcasts).

Aktueller Soll-Zustand:
- Alle Addon-Message-Sends laufen ueber `DispatchAddonMessage(prefix, payload, channel, priority)`.
- Wenn ChatThrottleLib geladen ist, wird `ChatThrottleLib:SendAddonMessage(priority, prefix, text, chattype)` verwendet; andernfalls Fallback auf raw `C_ChatInfo.SendAddonMessage`.
- Prioritaets-Schema:
  - `ALERT` → `KICK`, `REQSYNC`, `SHAREKEYS` (zeitkritische Coordination und schneller User-Fanout)
  - `NORMAL` → `HELLO`, `KEY`, `TARGET`, `BRLUST`, LibKeystone-Party-/Request-Envelopes
  - `BULK` → `STATS`, `DPS`, `LOC` (Metriken, duerfen unter Last zurueckstehen)
- Jeder Send loggt `sent=true|false` in den SyncLog-Trace; ChatThrottleLib-Drops werden dort sichtbar.
- `Sync.SendShareKeysRequest()` darf nur `true` zurueckgeben, wenn `DispatchAddonMessage()` den `SHAREKEYS`-Payload tatsaechlich erfolgreich angenommen hat; ein vorhandener Kanal allein reicht nicht als Erfolg.

Typische Ursachen fuer Brueche:
- `.luacheckrc` oder `.stylua`-Ausnahmen fuer `libs/` werden entfernt → StyLua- oder Luacheck-Diagnose bricht auf der vendored Lib.
- Jemand sendet wieder raw `C_ChatInfo.SendAddonMessage` direkt → unter Last droppt die Nachricht ohne Trace.
- Ein SHAREKEYS-Caller ignoriert den Rueckgabewert von `DispatchAddonMessage` → der Button kann faelschlich sperren, obwohl kein Peer die Anfrage erhalten hat.

### 3.7 Mob-Tooltip mit Forces-Anteil

Pruefen:
- `ui/isiLive_mob_tooltip.lua`
- `data/isiLive_mplus_forces.lua`
- `tools/sync_mdt_forces.lua`
- `tools/check_mplus_db_lifetime.lua`
- `.github/workflows/sync-mplus-forces.yml`

Aktueller Soll-Zustand:
- Der geplante Forces-Workflow darf die frisch geklonten MDT-Dungeondateien nicht mit einem `_G`-Fallback laden. `tools/sync_mdt_forces.lua` stellt nur `MDT` und `ipairs` bereit, lehnt Bytecode und Quellen oberhalb von 8 MiB ab und bricht eine Quelle nach einer Million Instruktionen ab.
- Externe Actions in allen Workflows tragen einen vollstaendigen Commit-SHA plus lesbaren Major-Kommentar. `.github/dependabot.yml` pflegt diese Pins woechentlich; bewegliche `@vN`-Referenzen duerfen nicht direkt zurueckkehren.
- Registrierung laeuft ueber `TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, ...)`. Fehlen dieser APIs = Feature bleibt still inaktiv.
- Die Forces-Zeile wird nur gerendert, wenn `C_ChallengeMode.GetActiveChallengeMapID()` eine aktive Map meldet und die NPC-Map-ID aus dem Datensatz damit uebereinstimmt.
- `OnTooltipCleared`-Hook verhindert Doppelzeilen auf `TooltipDataProcessor`-Rerender.
- `MobTooltip.SetEnabled(false)` gated das Rendering komplett.
- 12.0-Secret-Value-Guards an drei Stellen: `C_ChallengeMode.GetActiveChallengeMapID()`, `tooltipData.guid` und der Fallback `UnitGUID("mouseover")`. Ohne diesen Guard wirft der SetWorldCursor-Tooltip-Pfad `"attempt to compare field 'guid' (a secret string value tainted by 'isiLive')"`, sobald ein Mob-GUID als Secret-String zurueckkommt.

Typische Ursachen fuer Brueche:
- Blizzard aendert die `TooltipDataProcessor`-API oder `Enum.TooltipDataType.Unit` → Feature registriert sich nicht mehr.
- `data/isiLive_mplus_forces.lua` laeuft ueber `expiresAt` → CI-Lifetime-Gate blockiert den Release; der wochenweise MDT-Refresh-Workflow regeneriert normalerweise rechtzeitig, manueller Retrigger ueber `workflow_dispatch` falls der Donnerstag-Run gescheitert ist.

### 3.8 Mob-Nameplate-Forces-Anker

Pruefen:
- `ui/isiLive_mob_nameplate.lua`
- `ui/isiLive_settings_nameplates.lua`
- `factory/isiLive_config_builders.lua` (`/il npstate`)
- `testmodul/isilive_test_scenarios_mob_nameplate.lua`
- `testmodul/isilive_test_scenarios_ui_settings_nameplate.lua`
- `docs/RULES_LOGIC.md` Regel 75
- `docs/USECASES.md` UC-18

Aktueller Soll-Zustand:
- Settings-Preview und Runtime nutzen denselben Renderer (`MobNameplate.ApplyPreview` / `ApplyPosition`) fuer Text, Fontgroesse, Position und Offsets. Wenn die Preview sichtbar anders ist als live, ist die Preview selbst verdaechtig, nicht der User-Offset.
- Der Live-Anker ist eine verifizierbare Frame-Kette, kein Kalibrierwert:
  - Platynator: sichtbares Display-Kind der Blizzard-Namensplatte mit `widgets`; das Widget mit `details.kind == "health"` gewinnt vor Blizzard-`UnitFrame.healthBar`, weil Platynator den originalen Blizzard-UnitFrame verstecken kann.
  - Plater: `nameplate.unitFrame.healthBar`, passend zum Plater-`unitFrame.healthBar`-Pfad.
  - Blizzard/default: `nameplate.UnitFrame.healthBar`.
  - Fallback nur wenn kein Healthbar-Anker existiert: Nameplate-Root-Frame.
- Das Overlay bleibt auf `UIParent`, damit externe Nameplate-Skalierung nicht die isiLive-Schriftgroesse veraendert. Die Strata kommt von der Root-Namensplatte; das FrameLevel wird relativ zum beobachteten Healthbar-Anker erhoeht.
- Position `RIGHT`/`LEFT` muss die Textkante an die Healthbar-Kante haengen, nicht den Text in einem breiten Overlay zentrieren. `Y-Offset = 0` bedeutet vertikale Mitte des gewaehlten Ankers.
- `/il npstate [unit]` muss bei betroffenen Plates `anchorSource` ausgeben. Erwartete Werte sind z. B. `platynator-health-widget`, `unitFrame.healthBar`, `UnitFrame.healthBar` oder `nameplate-root`.

Learnings:
- Offsets duerfen einen falschen Anker nicht kaschieren. Wenn erst extreme X/Y-Offsets "mittig" wirken, haengt der Text sehr wahrscheinlich an der falschen Platte oder am falschen Root-Frame.
- Bei externen Nameplate-Addons reicht "Addon geladen" nicht als Quelle. Belastbar ist nur die tatsaechlich am Nameplate vorhandene Frame-Struktur.
- Platynator und Plater sind unterschiedlich: Platynator baut eigene Display-Widgets auf die Blizzard-Nameplate; Plater arbeitet mit einem Plater-`unitFrame` und dessen `healthBar`.
- Eine Settings-Vorschau ist nur nuetzlich, wenn sie denselben Ankerpfad simuliert wie die Runtime. Fake-Previews muessen daher mindestens einen `UnitFrame.healthBar` bereitstellen und ueber den Shared-Renderer laufen.
- Neue Nameplate-Addon-Kompatibilitaet immer mit einem konkreten Anker-Test pinnen, nicht nur mit "Addon geladen -> Overlay rendert".

Typische Ursachen fuer Brueche:
- Ein externer Nameplate-Addon-Update benennt seine sichtbare Healthbar-Struktur um → `anchorSource` faellt auf `nameplate-root` oder einen versteckten Blizzard-Frame zurueck.
- Das Overlay wird wieder direkt auf ein extern skaliertes Nameplate-Child geparentet → Fontgroesse driftet gegenueber dem Settings-Wert.
- Die Preview baut ein eigenes SetPoint-Verhalten statt `MobNameplate.ApplyPreview` zu nutzen → Preview und Liveposition laufen auseinander.
- Jemand erzwingt wieder globale Top-Strata wie `TOOLTIP` → Anzeige liegt ueber UI-Panels statt auf Nameplate-Ebene.

### 3.9 M+ Forces DB / MDT-Sync

Pruefen:
- `data/isiLive_mplus_forces.lua` (generierter Datensatz, niemals von Hand editieren)
- `tools/sync_mdt_forces.lua` (Generator, liest MDT und erzeugt den Datensatz)
- `tools/check_mplus_db_lifetime.lua` (Lifetime-Gate in CI)
- `.github/workflows/sync-mplus-forces.yml` (wochenweiser Auto-Refresh)
- `.github/workflows/season-readiness.yml` (taeglicher Readiness-Report ohne Schreibrechte)
- `.github/workflows/inspect-mplus-season-preview.yml` (taeglicher MDT-Forces-Verfuegbarkeitsreport mit stabilem Issue bei strukturell nutzbaren Quellen)
- `.github/workflows/season-intake.yml` (taeglicher Intake-Status mit Issue-Update)

Aktueller Soll-Zustand:
- Die DB fuehrt je Season eine Sektion (`MPlusForcesBySeason`, Regel 260); `MPlusForces` ist der Alias auf die aktive Season. Der Generator schreibt die aktive Season (Pflicht) und die `upcomingSeasonID` (bestmoeglich); jede Sektion hat eigene Metadaten und eigenes `expiresAt`.
- Der Auto-Refresh laeuft donnerstags 06:00 UTC nach dem MDT-Release-Fenster (US Tuesday Patch + EU Wednesday Reset). Manuell ausloesbar ueber `workflow_dispatch`.
- Der Workflow klont MDT, erfasst den exakten Checkout per `git rev-parse HEAD`, schreibt diesen vollstaendig als `sourceCommit`, regeneriert den Datensatz, laeuft den vollen CI-Preflight (stylua, luacheck, syntax, metrics, locale drift, lifetime, usecases) und committet nur bei echtem Diff direkt nach `main`.
- `expiresAt` ist `generatedAt + 15 Tage`. Das Lifetime-Gate blockiert jeden Release mit abgelaufenem DB-File; Override ausschliesslich ueber `ISILIVE_ALLOW_STALE_MPLUS_DB=1`.
- Die Runtime liest `expiresAt` nicht (Benutzerentscheidung 2026-11-14): `SeasonData.GetMatchingForcesData` prueft nur Season-Match und Tabellenform. Eine abgelaufene DB der aktiven Season bleibt im Client offen, damit Nutzer ohne neuen Release die Mobprozente nicht nach 15 Tagen verlieren; eine DB einer anderen Season bleibt geschlossen. `expiresAt` ist nur das Frische-Gate fuer Build und CI.
- Saisonpause und MDT-Umbau: Scheitert der Sync, weil MDT sein Verzeichnis umbaut, blockiert das Lifetime-Gate auch Hotfix-Releases. Dann bewusst mit `ISILIVE_ALLOW_STALE_MPLUS_DB=1` releasen; die Mobprozente im Client bleiben davon unberuehrt.
- Der Generator schreibt Single-Space-Key-Format (`season = %q,`), damit StyLua den regenerierten Datensatz akzeptiert.
- `tools/check_mplus_db_lifetime.lua` prueft nach dem Ablaufdatum zusaetzlich die Struktur ueber `SeasonData.GetForcesReadiness` (Season-Match, positiver Gesamtwert und NPC-Abdeckung je Map der `activeSeasonID`, keine fremden Maps); bei `requiresForces = false` wird dieser Schritt uebersprungen. Das ist das einzige Gate fuer `requiresForces` — die Season-Aktivierung zur Laufzeit liest keine Forces-Daten.
- Der Season-Readiness-Workflow fuehrt `tools/inspect_season_readiness.lua` aus, berichtet aktive/vorbereitete Seasons, Readiness-Fehler, getrennt davon die Spalte `Forces` (`yes`/`no`/`skipped`) mit dem Abschnitt `M+ Forces gate` sowie den Abgleich zwischen aktiver Season und Forces-DB als Summary/Artifact und committet nichts.
- Der M+-Season-Preview-Workflow klont MDT taeglich und fuehrt `tools/inspect_mdt_season_preview.lua` fuer die angefragte Season aus. Ein stabiles GitHub Issue wird erst erstellt oder wieder geoeffnet, wenn alle Dungeons der Season als ausfuehrbare Datensaetze mit exakt passender Map-ID, positivem normalem Dungeon-Gesamtwert und mindestens einem positiven NPC-Forces-Eintrag strukturell nutzbar sind. Der Inspector prueft nach ungueltigen Texttreffern weitere Dateien. Das Signal beweist nicht, dass upstream bereits jeden beabsichtigten NPC enthaelt; die generierte Runtime-DB bleibt separat zu validieren. Locale-/Moduldateien und Platzhalter wie `mapID = 12345` erzeugen keinen Alarm. Das Issue wird seitenuebergreifend anhand seines Markers gefunden, damit geschlossene Issues nicht dupliziert werden.

Typische Ursachen fuer Brueche:
- MDT aendert die Struktur von `dungeonEnemies` / `dungeonTotalCount` / `mapInfo` → `sync_mdt_forces.lua` anpassen, lokal per `lua tools/sync_mdt_forces.lua` gegen einen frischen `tools/cache/mdt`-Clone testen.
- MDT-Clone schlaegt im Workflow fehl → Auto-Refresh bleibt still, Lifetime-Gate wird irgendwann rot.
- Season-Wechsel → `activeSeasonID` und bei verifizierter MDT-Struktur `mdtDirectory` im Manifest pflegen; `sync_mdt_forces.lua` liest beide Werte daraus.

### 3.10 Gruppensuche-Buff-Rating-Pluszeichen

Pruefen:
- `ui/isiLive_lfg_flags.lua`
- `ui/isiLive_settings_sections.lua`
- `locale/isiLive_texts.lua`
- `core/isiLive_db_schema.lua`
- `testmodul/isilive_test_scenarios_lfg_flags*.lua`
- `testmodul/isilive_test_scenarios_ui_settings*.lua`
- `testmodul/isilive_test_scenarios_locale.lua`

Aktueller Soll-Zustand:
- `lfgGroupBonusesEnabled` ist ein SavedVariable-Schemafeld mit Default `true`.
- Suchergebniszeilen und Bewerberzeilen zeigen nur relevante, nicht stapelnde Nicht-Utility-Boni als gruene Marker.
- Battle Res, Bloodlust, Power Infusion, Devotion Aura, Atrophic Poison und vergleichbare Utility-Hinweise duerfen im Tooltip erscheinen, zaehlen aber nicht fuer die kompakten Marker.
- Settings-Beschreibung und sichtbare Marker verwenden `Interface\AddOns\isiLive\media\plus_bonus_green.tga`; Font-Pluszeichen-Glyphen sind fuer dieses Feature nicht stabil genug.
- Die Settings-Beschreibung erklaert untereinander 1/2/3/4 Herzchen als einen, zwei, drei beziehungsweise vier oder mehr relevante Buffs.
- `SetGroupBonusesEnabled(false)` leert Suchergebnis-Caches und sichtbare Bewerbermarker.

Typische Ursachen fuer Brueche:
- Ein neuer Bonus wird als Utility oder als stapelnder Gruppenbuff falsch einsortiert → Markerzahl wird irrefuehrend.
- Eine Locale-Beschreibung nutzt ein rohes Pluszeichenzeichen statt `plus_bonus_green.tga` → Darstellung driftet zwischen Fonts/Clients.
- Ein Settings-Schalter schreibt nur DB, ruft aber nicht den Live-Callback → Anzeige aendert sich erst nach Reload.

### 3.11 Lokalisierung und Uebersetzungs-PRs

Pruefen:
- `locale/isiLive_languages.lua`
- `locale/isiLive_locale.lua`
- `locale/isiLive_texts.lua`
- `tools/check_locale_drift.lua`
- `testmodul/isilive_test_scenarios_locale.lua`
- `docs/CHANGELOG.md`

Aktueller Soll-Zustand:
- Beim Programmieren werden neue Texte mindestens in Englisch und Deutsch gepflegt.
- Weitere vorbereitete Locales duerfen bewusst englischen Fallback behalten, bis sie nachbearbeitet werden.
- Settings-Texte sind fuer `frFR`, `ruRU` und `trTR` nachbearbeitet (`esES`, `ptBR` und `itIT` sind seit 2026-10-20 keine UI-Sprachen mehr); andere vorbereitete Locale-Bereiche duerfen weiterhin englische Fallbacks tragen. Neue Settings-Texte duerfen diesen Stand nicht wieder auf englische Fallbacks zuruecksetzen.
- Hilfreiche Uebersetzungs-PRs werden angenommen, wenn sie technisch zum aktuellen UI- und Regelvertrag passen; der User wird im Changelog bedankt.
- `Locale.LocaleToLanguageTag` ist tooltip-hotpath-sicher: statischer Lookup, kein Iterieren ueber `Languages.SUPPORTED` beim Hover.
- `koKR`, `zhCN` und `zhTW` bleiben display-only Flag-Tags ohne vollstaendige UI-Sprache.

Typische Ursachen fuer Brueche:
- Ein PR uebersetzt eine vorbereitete Locale, aber die aktuellen UI-Begriffe oder Texturvertraege werden nicht angepasst → Uebersetzung erst kompatibel machen, dann uebernehmen.
- Neue Keys werden nur in enUS gesetzt → Locale-Drift-Gate wird rot.
- Locale-Flag-Aufloesung wird wieder lazy aus der Sprachliste gebaut → Tooltip-Hover kann erneut `script ran too long` ausloesen.

### 3.12 Asset-Herkunft und oeffentliche Mockups

Pruefen:

- `docs/ASSET_PROVENANCE.md`
- `media/`
- `sounds/`
- `tools/mockups/README.md`
- `.pkgmeta` und `.github/workflows/release.yml`

Aktueller Soll-Zustand:

- Der Quellcode steht unter unveraenderter Standard-MIT-Lizenz.
- ChatThrottleLib dokumentiert seinen Public-Domain-Status im Dateikopf.
- Die genaue Zuordnung der Sounddateien zu Eigenproduktion oder frueheren
  externen Quellen, darunter ein moegliches WeakAuras-Soundpaket, bleibt bis zu
  einem belastbaren Einzelnachweis `unresolved`.
- Texturherkunft und -lizenz bleiben ebenfalls pro Datei `unresolved`, solange
  kein belastbarer Nachweis vorliegt.
- `media/arrow_bonus_green.tga` bleibt auf ausdrueckliche User-Entscheidung im
  Repository, obwohl es aktuell keine Runtime-Referenz besitzt.
- Das Center-Notice-Mockup bleibt als oeffentliche Entwicklungsunterlage unter
  `tools/mockups/`; `isiLive_M_ui.png` ist seine dokumentierte
  Hintergrundabhaengigkeit. Beides bleibt aus dem Nutzerpaket ausgeschlossen.

Typische Ursachen fuer Brueche:

- Eine gemischte Asset-Sammlung wird pauschal als selbst erstellt oder frei
  lizenziert bezeichnet, obwohl die Einzelzuordnung fehlt.
- Ein neues Sound-/Texturasset wird committed, ohne Herkunft und Lizenzstatus
  in `docs/ASSET_PROVENANCE.md` nachzuziehen.
- Eine neue oder ersetzte Sounddatei: Pfad nur in
  `core/isiLive_sound_registry.lua`, Datei in `sounds/`, Eintrag
  `!sounds/<Name>` in `.gitignore`, Pruefwerte in `docs/AUDIO_ASSETS.json` per
  `python tools/update_audio_assets.py --manifest <manifest.json> ...`;
  `lua tools/check_sound_assets.lua` (Regel 266) meldet jede fehlende Stelle.
- Ein Mockup-Asset landet durch eine abweichende Ausschlussliste im
  CurseForge-/WowUp-Paket.

### 3.13 Ruhesteine, Mounts und Reise-Items pflegen

Pruefen:
- `data/isiLive_travel_items.lua` (einzige Datenquelle: Ruhestein-Toy-Pool, Standard-Ruhestein, Dalaran-Ruhestein, Arcantina-Schluessel, Mount-Spells)
- `docs/TRAVEL_INTAKE.md`
- `tools/check_travel_items.lua`

Neuer Ruhestein-Toy:
- Zeile in `docs/TRAVEL_INTAKE.md` (`Ruhestein-Intake`) mit ToyID, `Source`, `VerifiedAt`, `Status = verified` und `Patch`.
- Eine Zeile in `hearthstoneToys` mit `id`, `englishName` und `verification = { status = "verified", source, verifiedAt }`.
- Bedingte Toys bekommen `requires = { covenantID, renownCriteria }` oder `requires = { raceIDs = { ... } }`; neuer Code ist dafuer nicht noetig. Ein neuer Bedingungstyp braucht einen Zweig in `MeetsRequirements` in `ui/isiLive_ui_game_menu_travel.lua` und im Gate.
- `lua tools/check_travel_items.lua` und `lua tools/validate_usecases.lua` ausfuehren.

Was kaputtgehen kann:
- Eine `verified`-Zeile ohne passenden Datensatz oder ein `verified`-Datensatz ohne Intake-Zeile laesst das Gate fehlschlagen.
- `legacy` markiert den Bestand vor 2026-10-20 ohne dokumentierte Herkunft; diese Eintraege werden nicht nachtraeglich mit Quellen versehen.
- Die Settings-Werte `random`, `item:6948` und `toy:<id>` sind persistierte Werte in `IsiLiveDB.hearthstoneChoice` und bleiben stabil, auch wenn sich die Datenquelle aendert.
- Der Arcantina-Button nutzt `/use item:253629`; die Bestaetigung im Spiel auf allen Clientsprachen steht noch aus.

### 3.14 Nach einem WoW-Patch: neue Spells und Specs

Jede Datenart hat genau eine Stelle; Verbraucher leiten ihre Lookup-Tabellen daraus ab und pflegen keine eigenen Kopien.

| Datenart | Einzige Stelle | Gate |
| --- | --- | --- |
| Battle-Res-, Bloodlust-Cast-, Sated-Debuff-IDs, Power Infusion, CD-Zeilen-Icons | `data/isiLive_spells.lua` (`SpellManifest`) | `lua tools/validate_usecases.lua` (Snapshot- und End-to-end-Tests) |
| Spec-IDs mit Klasse, Name, LFG-Bonusprofil (`lfg`), Stats-Box-Primaerstat (`primaryStat`) | `data/isiLive_specs.lua` (`SpecManifest`) | `lua tools/check_spec_coverage.lua` |
| Instanz-Schwierigkeitsgrade (Party, Raid-Labels) und LFG-Kategorien | `data/isiLive_difficulties.lua` (`DifficultyManifest`) | Test "Difficulty manifest owns every literal difficulty and LFG category ID" |
| Interrupt-Spell und Cooldown pro Spec | `data/isiLive_interrupts.lua` (`InterruptManifest`: `SPEC_DATA` / `NO_INTERRUPT_SPEC_IDS`, Klassen-Alternativen, Extras) | Skill `interrupt-audit`, `check_spec_coverage.lua` (Abdeckung je Spec), Selbsttest (Spell-IDs) |
| Spec-eigene LFG-Boni (Ebon Might) | `data/isiLive_specs.lua` (`lfgSpecBonuses`) | `check_spec_coverage.lua`, Test "LFG spec bonuses come from the spec manifest ..." |
| Mythic-Keystone-Item | `data/isiLive_items.lua` (`ItemManifest`) | Selbsttest, Test "Item manifest owns the keystone item ID" |

Neuer Bloodlust-artiger Spell:
- Eintrag in `lustCasts`; `actionButton = true` nur fuer Klassen- oder Pet-Spells, die auf der Aktionsleiste liegen koennen (Drums bleiben aus der Button-Warnung). Der zugehoerige Sated-Debuff gehoert getrennt nach `lustSated`.
- Regel `RULE-VIP-BLOODLUST-DEBUFF-BUTTON-WARNUNG` zaehlt die IDs ausdruecklich auf; eine neue ID braucht dort eine User-Freigabe der Regelaenderung.

Neue Spezialisierung:
- Datensatz in `data/isiLive_specs.lua` mit `class`, `name` und allen vier `lfg`-Flags als explizite Booleans; `primaryStat` nur, wenn die Spec vom Klassen-Default der Stats-Box abweicht.
- Interrupt-Entscheidung in `data/isiLive_interrupts.lua` (`SPEC_DATA` oder `NO_INTERRUPT_SPEC_IDS`), Cooldown aus dem Tooltip.
- Fehlt eine Spec, die der Client kennt, meldet der Selbsttest bzw. der Patch-Waechter `MISSING spec <id> - Specs` (Regel 264).
- `check_spec_coverage.lua` meldet fehlende Pflichtfelder, fehlende Interrupt-Entscheidungen und neue Literal-Tabellen mit Spec-ID-Schluesseln ausserhalb von `data/`.

Bekannte, bewusst nicht entschiedene Datenlage (Stand 2026-10-20):
- Devourer (1480) zaehlt seit 2026-10-30 auch im LFG-Bonusprofil als Intelligenz-Nutzer mit magischem Schaden, passend zur Stats-Box. Quellen: Icy-Veins- und Method-Guides (Intellekt, Void-/Cosmic-Schaden); Ingame-Pruefung steht aus.
- `390435` heisst laut Wowhead `Exhaustion`; der ausloesende Spell ist dort nicht genannt und bleibt im Manifest offen.

### 3.15 Time to Kill (TTK) und Zeit-Tempo

Der TTK (Regel 209, `game/isiLive_ttk.lua`) hat keine Saisondaten, haengt aber vollstaendig an Blizzards Secret-Value-Regeln im Key. Nach jedem WoW-Patch sind das die Stellen, die zuerst brechen koennen:

- **Curve-Auswertung:** `C_CurveUtil.CreateCurve`, `Curve:ClearPoints`/`AddPoint` und `UnitHealthPercent(unit, usePredicted, curve)`. Das Curve-Objekt ist im Client Userdata, nie auf `table` pruefen (genau das hat den TTK schon einmal unsichtbar gemacht). Aendert Blizzard Signatur oder Rueckgabe, bleibt die Zahl leer, ohne Lua-Fehler.
- **Lesbare Felder im Key:** Ziel-Erkennung und Filter setzen voraus, dass `UnitIsUnit("target", nameplateN)`, `UnitClassification`, `UnitEffectiveLevel`, `UnitIsLieutenant`, `UnitHasPowerType`, `UnitExists`, `UnitCanAttack` und `UnitIsDead` lesbar bleiben und die Encounter-ID bei `ENCOUNTER_START` nicht secret ist. Werden sie secret, behandelt der TTK sie fail-closed als „nein“: Er verschwindet bzw. faellt auf die Kampf-Uhr zurueck.
- **Ziel-Nameplate:** `C_NamePlate.GetNamePlateForUnit("target")` kann im Key leer sein; deshalb gibt es die Suche ueber die sichtbaren Tokens und die festen Tokens `nameplate1` bis `nameplate40`. Den Anker (Lebensleiste, Platynator-Widget) liefert dieselbe Erkennung wie fuer die Forces-Overlays (3.8): bricht dort etwas, bricht auch die TTK-Position.
- **Wichtige Gegner:** Miniboss heisst „Elite ueber dem Spielerlevel oder Lieutenant“, Boss „Bosseinheit, Weltboss oder Level -1“, Caster „Elite mit Mana“. Diese Annahmen nach einem Addon-/Erweiterungswechsel mit neuen Levelgrenzen an echten Packs pruefen; die Regel vergleicht relativ zum Spielerlevel und braucht keine festen Zahlen.

Pruefen ohne Key, an der Trainingspuppe:

1. `/isilive ttktest` einschalten. Ohne Kampf muss in der Lebensleiste des Ziels ein Beispielwert stehen, im Kampf die Schaetzung; das Testpanel in der Bildschirmmitte zeigt Uhr, Trefferzeit, Ziel-Token, Zustand und ob die Auswertung gelang.
2. Steht im Panel „Auswertung: nein“ oder bleibt die Zahl leer: vorher `/isilive log on`, dann `IsiLiveDB.ttkDebug` in den SavedVariables lesen. Das Protokoll laeuft nur bei eingeschaltetem Runtime-Log (nach jedem Laden aus), haelt die letzten 60 Zustandswechsel und nennt einmal pro Kampf den fehlgeschlagenen Schritt der Curve-Auswertung (anlegen, fuellen, auswerten).
3. Danach einen Key mit `/isilive log on`: `[TTK]`-Zeilen im Runtime-Log bzw. `ttkDebug` muessen `evaluated=true` zeigen.

Springt das Zeit-Tempo-Badge im Key, mit `/isilive log on` einen Key aufnehmen und die `[TIMEPACE]`-Zeilen lesen: `whole`, `rolling` und `curve` zeigen, welche Schaetzung springt, `mode` ob die eigene Referenz (ohne Daempfung) oder der Median gilt, `reason=verdict` jeden Wechsel des angezeigten Worts.

Zeit-Tempo (Regel 208) und Forces-Tempo (Regel 145) lernen je `seasonID`. In einer neuen Season starten beide automatisch leer: das Zeit-Tempo zeigt bis zum ersten getimten Run je Dungeon und Keystufe die Prognose, das Forces-Tempo zeigt bis zum ersten vollstaendigen Run keinen Zielstrich. Es ist nichts manuell zu migrieren oder zu loeschen; alte Seasons bleiben bis zur Obergrenze von 20 Season-Eintraegen im Speicher und werden nicht mehr gelesen.

## 4) Dinge, die bewusst so gebaut sind und nicht versehentlich rueckgaengig gemacht werden duerfen

### 4.1 Kein Raten

Das Projekt folgt strikt:
- keine guessed dungeon names
- keine guessed activity/map fallbacks
- keine guessed DPS-Zuordnung

Wenn etwas nicht eindeutig ist, bleibt es ungelost.

### 4.2 Speicher darf nicht explodieren

Aktueller Soll-Zustand:
- keine persistente Fremdspieler-Historie
- keine persistente `Runs together`-Historie
- fremde Last-Run-DPS nur session-only
- persistent bleibt nur der eigene letzte Run-DPS

Wenn du hier wieder Fremdspieler persistierst, baust du wieder unbounded Wachstum ein.

**Zusaetzliches Sicherheitsnetz seit dem Schema-Sanitizer ([core/isiLive_db_schema.lua](../core/isiLive_db_schema.lua)):** Map-typed Felder mit `maxMapEntries`-Property werden bei Cap-Ueberschreitung automatisch beim ADDON_LOADED beschnitten. Aktuelle Caps:
- `errorLog` ≤ 200 (ErrorLog-Modul cappt selbst auf 100; Schema ist Sicherheitsnetz)
- `rioBaseline` ≤ 5000 (lifetime cross-realm players)
- `stats.playerLastRunByCharacter` ≤ 5000 (per-character Run-Stats)
- `runtimeLog` ≤ 1500 (LogBuffer-Ring, schon vorher)
- `queueDebugLog` ≤ 400 (LogBuffer-Ring, schon vorher)

Beim Laden beziehungsweise ersten Diagnosezugriff verdichtet `RuntimeLog` alte uebergrosse oder mit einem frueheren Cap rotierte Ringe physisch auf die neuesten 1500 Eintraege. Gefilterte Tails durchsuchen alle 1500 behaltenen Eintraege; ein internes 500er-Suchfenster darf nicht wieder eingefuehrt werden.

Realistische User sollten diese Caps nie erreichen. Wenn doch, surfaced der Trim einen echten Bug upstream (infinite append in einer Schleife) und haelt die SavedVariables-Datei unter ~3MB statt sie auf Gigabyte-Skala wachsen zu lassen. Jede Trim-Aktion wird via `[DBSCHEMA] trimmed ...` geloggt.

Wenn du ein neues map-typed Feld in IsiLiveDB einfuehrst (z.B. ein per-Player-Cache), MUSS es im Schema mit `maxMapEntries` deklariert werden. Sonst waechst es ungebunden.

### 4.2a Runtime-Hotpaths bleiben gezielt

Aktueller Soll-Zustand:
- `logic/isiLive_events.lua` verwendet fuer geschuetzten Dispatch wiederverwendbare, reentrancy-sichere Argument-Slots und stabile Callbacks; keine Argumenttabelle oder Dispatch-Closure pro akzeptiertem Event. Eingeschraenkte LFG-Gruppennamen aus `LFG_LIST_APPLICATION_STATUS_UPDATED` duerfen nicht in diesen langlebigen Slots gespeichert werden; der Runtime-Pfad uebergibt dort nur `searchResultID` und `newStatus` und liest Listingdetails anhand der ID.
- `game/isiLive_mplus_timer.lua` besitzt keinen eigenen `OnUpdate`-Frame. Laufende Zeit wird bei `GetTimerData()` aus `GetWorldElapsedTime` gelesen; API-Fehler, Secret Values und nicht-finite Werte erhalten den letzten belastbaren Snapshot.
- Der sichtbare CD-Sekundenticker aktualisiert nur CD-, Ready- und M+-Zeilen. Ein vollstaendiger M+-Pre-Render ist nur fuer ausgeblendete eventgetriebene Refreshes erlaubt.
- Killtracker-Periodik aktualisiert nur bereits entdeckte Nameplate-Overlays. Ein Vollscan der Unit-Tokens ist auf Aktivierung, Start und Einstellungswechsel beschraenkt.
- Statsbox, Roster-Collapse und Systemoption-Watcher duerfen unveraenderte Layouts nicht sekundenweise neu anwenden; der Systemoption-Watcher besitzt nur bei sichtbarer Main-UI einen abbrechbaren Fuenf-Sekunden-Ticker.
- Deaktivierte Runtime-Logs duerfen auf Roster-Hotpaths keine Trace-Strings vorab formatieren und keine Trace-Werte aufloesen (z. B. `[LFG_GROUP5]` pro `GROUP_ROSTER_UPDATE`). Die Praesenz eines Logger-Handles ist kein Gate; `IsLevelEnabled` bzw. ein `isActive`-Probe ist es.
- Neue Logzeilen: Zustandswechsel und Nutzeraktionen auf `normal`, Wiederholungen ohne Aenderung und Schritt-fuer-Schritt-Traces auf `deep`; mehrere Felder eines Zustandswechsels in eine Zeile. Ausgaben von Log-Befehlen gehen ueber `printNoLogFn`.

Bei Aenderungen mindestens die zugehoerigen Regel-93-Szenarien, `tools/simulate_mplus_timer_lifecycle.lua`, den Event-Dispatch-Benchmark und den vollen lokalen Preflight erneut ausfuehren.

### 4.2b Always-on Lua-Error-Erfassung

Pruefen:
- [core/isiLive_error_log.lua](../core/isiLive_error_log.lua)
- `IsiLiveDB.errorLog` (Ring-Buffer, persistent)
- Slash: `/isilive errorlog [N|status|clear]`

Aktueller Soll-Zustand:
- `geterrorhandler/seterrorhandler`-Hook bei `ADDON_LOADED`, **immer aktiv** (unabhaengig von `runtimeLogEnabled`)
- Chain-of-responsibility: BugSack/`!BugGrabber`/Blizzard-Default kriegen Errors immer ZUERST, bevor wir capturen
- Filter auf `isiLive`-mention in Message ODER Stack-Frame; Plater/WeakAuras/Blizzard-UI-Errors werden bewusst gedroppt
- Dedup via `count++` auf gleichem `fullText`; Combat-Storm = 1 Eintrag mit `count=N`, nicht N Duplikate
- Hard-Cap 100 Eintraege; oldest-by-`lastSeen` evicted bei Ueberlauf
- Defensive: jeder interner Schritt `pcall`-wrapped; Error im Error-Logger selbst loest keinen Sekundaer-Cascade aus

Wenn du den Filter aufweichst (alle Errors statt nur isiLive-Errors), wird der Buffer von Fremd-Addon-Errors zugemuellt. Wenn du den Chain-of-responsibility brichst (eigenen Handler statt previous-call-first), zerstoerst du BugSack-Workflow fuer alle isiLive-User.

### 4.3 Roster-Layout ist absichtlich eng

Pruefen:
- `isiLive_roster.lua`
- `isiLive_roster_panel.lua`
- `RULES_LOGIC.md` Regeln 35 und 36

Aktueller Soll-Zustand:
- Name max 12 Zeichen
- Spec max 5 Zeichen
- Sprache nur Flagge
- Key-Code max 4 Zeichen
- kein numerischer `mapID`-Fallback im Key
- feste Kompaktbreiten fuer Spec/Name/iLvl/Key/Rio/DPS/Flagge

Nicht "nur mal eben breiter" machen, ohne Tests und Regeln mitzuziehen.

### 4.4 Hidden-Mode ist nicht mehr "UI komplett schlafen legen"

Pruefen:
- `isiLive_events.lua`
- `isiLive_bootstrap.lua`
- `isiLive_config_builders.lua`
- `isiLive_event_handlers_runtime.lua`
- `isiLive_event_handlers_challenge.lua`
- `isiLive_factory_status.lua`
- `isiLive_factory_secondary_runtime.lua`
- `isiLive_factory_cd_tracker.lua`
- `isiLive_factory_kick_tracker.lua`
- `isiLive_roster_panel.lua`
- `isiLive_leader_watch.lua`

Aktueller Soll-Zustand:
- Hidden stoppt Queue-Scanning und dauerhafte Polling-Last
- `CHAT_MSG_ADDON` und `GROUP_ROSTER_UPDATE` duerfen weiterlaufen
- eventgetriebenes Vor-Rendern der UI ist erlaubt
- der dedizierte Kick-Keep-Alive darf hidden fuer normale Gruppen und verifizierte automatische Instanzgruppen weiterlaufen, darf solo aber nicht scannen oder senden
- der Utility/CD-Poller darf hidden nicht dauerhaft laufen; beim erneuten Anzeigen markiert die Show-Logik den Tracker dirty, und der erste sichtbare Render zieht genau einen frischen CD-Scan
- Leader-State wird hidden still synchronisiert
- hidden gibt es keine Notice-/Chat-Ausgabe fuer Leader-Transfers
- verzoegerter Post-Run-Refresh darf im Raid nicht laufen; er muss nach Raid-Ende sauber wieder aufgenommen werden
- lokale LuaLS-/VS-Code-Konfiguration wie `.luarc.json` bleibt developer-spezifisch, kann absolute Pfade enthalten und gehoert nicht ins Repo; falls die Datei existiert, muss sie in `.gitignore` stehen

Nicht versehentlich zurueckbauen auf:
- "alles hidden komplett aus"
- oder das Gegenteil: permanente Hidden-CPU-Last / Polling
- oder solo laufender Kick-Heartbeat ohne verifizierte normale Gruppe oder automatische Instanzgruppe
- oder "Raid verhaelt sich nur wie Hidden" statt echtem Hard-Off

## 5) Wenn UI oder Runtime geaendert wurde, diese Dateien mitziehen

Pflicht nachziehen je nach Aenderung:
- `CHANGELOG.md`
- `USECASES.md`
- `README.md`
- `RELEASE.md`
- `TODO.md`
- `RULES_LOGIC.md` nur wenn echte Runtime-Regel geaendert/neu ist
- `ARCHITECTURE_RULES.md` nur wenn echte Strukturregel geaendert/neu ist

Wichtig:
- `RULES_LOGIC.md` ist append-only
- bei neuen aktiven Regeln immer Testnamen im selben Change ergaenzen
- ein geloeschter Git-Tag loescht kein bereits erzeugtes CurseForge-Paket; das muss dort separat archiviert/entfernt werden
- `.pkgmeta` und die GitHub/WowUp-Ausschlussliste halten PNG-Screenshots, Logo-Dateien, die grosse `CHANGELOG.md`, `TODO.md` und die `.claude/`-Helper aus Nutzerpaketen raus; der Paritaetstest muss bei jeder Aenderung beider Listen gruen bleiben. Die Release-Notiz nutzt stattdessen `CHANGELOG_RELEASE.md` als kurzen Link-Hinweis auf das Repo.
- `CHANGELOG_RELEASE.md` beschreibt relevante Release-Highlights; es sind drei bis fuenf Top-Level-Highlights, vom Release-Gate erzwungen (User-Entscheidung vom 2026-10-28, ersetzt die unbegrenzte Anzahl vom 2026-10-25).

## 6) Wenn die Season gewechselt oder Dungeon-Daten angefasst wurden

Dann die vollstaendige und einzige Saisonwechsel-TODO in
`docs/SAISON_WECHSEL.md` abarbeiten. In dieser Wartungsdatei wird keine zweite
Kurzfassung parallel gepflegt.

## 7) Ingame-Smoke nach groesseren Aenderungen

Mindestens das testen:

1. Addon laedt ohne Fehler
2. UI oeffnen/schliessen
3. Gruppeneintritt / Gruppenaustritt
4. Demo-Modus + Refresh; direkt nach Reload muessen erster und zweiter Demo-Start dieselbe M+-Framehoehe behalten. Der Simulator muss rechts an der realen Main-UI andocken, bei fehlendem Platz auf eine freie Seite ausweichen, sichtbar angedockt auf Main-UI-Drag, Layout-/Scale-Wechsel und Sichtbereichsaenderung reagieren und nach manuellem Drag erst ueber `Andocken` wieder automatisch relativ zur aktuellen Main-UI positioniert werden.
5. M+-Run Ende -> DPS sichtbar
6. M0 betreten, Gruppe teilweise aufloesen, Dungeon verlassen -> DPS bleibt ueber frozen roster matchbar
7. Key-Anzeige zeigt echte Shortcodes, keine `228`/`277`-Zahlen
8. Tooltip zeigt `Level`, `Lang`, `Last run DPS`
9. LFG-Suchergebnis und Bewerberzeile zeigen Buff-Rating-Pluszeichen nur, wenn der Settings-Schalter aktiv ist
10. Settings-Beschreibung fuer `Group Finder: Buff rating plus signs` nutzt gruene Texturbeispiele untereinander
11. Readycheck-Button funktioniert als Leader und bleibt fuer Nicht-Leader optisch deaktiviert
12. Ready-Check-Zeilen zeigen Ready, Not-ready und Waiting jeweils mit Hintergrundfarbe und passendem Blizzard-Symbol; die Resultat-Holds behalten beides und entfernen beides nach Ablauf
13. `Background Opacity` live von 30% ueber 50% bis 100% bewegen; Main-Backdrop, Titelflaeche, Portaltiles, BR-/BL-/M+-Timer und Killtracker muessen gemeinsam reagieren, ohne dass Titel oder untere Run-Bloecke fast deckend dunkel bleiben
14. M+, H und V durchschalten; alle 20-px-Titelcontrols muessen vertikal ruhig auf derselben Linie stehen, der sichtbare M+-Titel muss optisch mittig bleiben und H/V duerfen keine dunklen Innenkarten zeigen
15. Main-Frame, Center-Notice, Portal-Navigator und Demo-Simulator oeffnen; jedes addon-eigene `×` muss im Default slate bleiben, erst bei Hover/Press rot reagieren und weiterhin exakt sein eigenes Fenster schliessen
16. Stats Box auf Deutsch mit Beweglichkeitsklasse sowie sichtbaren Sekundaerwerten pruefen; erwartet werden `Beweg`, `Krit`, `Tempo`, `Meist`, `Versa` und bei aktivierter Haltbarkeit `Haltb`
17. `/isilive ttktest` an der Trainingspuppe: Zahl in der Lebensleiste des Ziels auf dunkler Plakette, Testpanel meldet `Auswertung: ok`; erneut `/isilive ttktest` blendet Panel und Beispielwert wieder aus (Details: 3.15)

## 8) Wenn du nur 20 Minuten hast

Dann genau das:

1. `CHANGELOG.md` oben lesen
2. `TODO.md` lesen
3. `lua tools/validate_usecases.lua`
4. `data/isiLive_seasons.lua` auf aktive Season und vollstaendige Dungeon-Datensaetze pruefen
5. `isiLive.toc` auf aktuelle WoW-Interface-Version pruefen

Wenn einer dieser Punkte rot ist, nicht blind releasen.

## 3.7 Manueller WoW-Ingame-Smoke-Test

Nach strukturellen Aenderungen an Sync, Event-Gate oder Secure-UI ergaenzt dieser kurze Lauf die deterministischen Lua-Szenarien. Er benoetigt zwei isiLive-Clients in einer normalen Gruppe; Aussagen ueber Peer-Zustaende sind nur zu notieren, wenn sie in der aktuellen Client-Version direkt beobachtet werden koennen.

1. **Login und Reload:** Solo einloggen und `/reload` ausfuehren. Die Main-UI muss gemaess Startup-Option erscheinen; unbekannte oder nicht verfuegbare Daten duerfen keine erfundenen Anzeigen erzeugen.
2. **Hidden Sync:** In einer normalen Gruppe die UI mit `CTRL+F9` schliessen. Gruppen- und Addon-Sync muessen weiterlaufen; Queue-Scanning und nicht-sync-bezogenes dauerhaftes Polling bleiben aus. Die UI erneut oeffnen und pruefen, dass das Roster den aktuellen Gruppenstand zeigt.
3. **Secure-Aktionen im Kampf:** Im Kampf Sichtbarkeit und Layout anfordern. Kein geschuetzter Button darf sofort umgeschrieben werden; ausstehende UI-Aenderungen muessen nach Kampfende konsistent nachgezogen werden.
4. **M+-Lifecycle:** Einen echten Challenge-Run starten, Timer/Forces beobachten und den Run beenden oder zuruecksetzen. Timer- und CD-Zustaende muessen beim Ende sofort verschwinden; waehrend eines aktiven Runs darf Voll-Refresh nicht starten.
5. **Raid-Hard-off:** Vor dem Raid UI-Sichtbarkeit merken, in Raid-Groesse wechseln und wieder herauswechseln. Im Raid bleibt die Main-UI aus und die Hintergrundverarbeitung still; beim Verlassen wird nur eine zuvor sichtbare UI wiederhergestellt.
6. **Zwei-Client-Sync:** In einer normalen Party eine Key-/Roster-Aenderung und eine manuelle Sync-Aktion ausloesen. Auf beiden Clients nur die tatsaechlich verifizierten Werte vergleichen; wiederholte identische Updates duerfen keine sichtbaren Folgeaenderungen erzeugen.

Bei einem Fehler Version, Locale, Gruppenart (Party/Instance/Raid), UI-Sichtbarkeit, Kampfstatus, genaue Aktion und beobachtetes Ergebnis notieren. Keine unbekannten Blizzard- oder Peer-Werte aus Log-Ausgaben ableiten.

## Solo-Performance-Audit (2026-10-05)

Der Benutzer meldete fuer 0.9.412 zwei Stadt-Ruckler, eine Spitze von 945 ms,
40 % des gesamten Frames und 28,6 MB Speicherbelegung in diesem Frame.
Der Report nennt unter anderem 43 `CURRENT_SPELL_CAST_CHANGED`, 28
`UNIT_SPELLCAST_SUCCEEDED`, 23 `QUEST_DATA_LOAD_RESULT`, neun
`COMBAT_TEXT_UPDATE`, fuenf `UPDATE_UI_WIDGET` und 9689 weitere Events ohne
Aufschluesselung. Das ist Benutzer-Telemetrie, kein Funktionsprofil und keine
verifizierte Zuordnung der gesamten Spitze zu einem bestimmten Handler.

Im Code nachgewiesen und korrigiert:

- Der Settings-Item-Eventframe rief vorher bei jedem globalen
  `GET_ITEM_INFO_RECEIVED`/`TOYS_UPDATED` den kompletten Settings-Refresh auf,
  auch unsichtbar. Jetzt: hidden keine Scans/Callbacks; sichtbar ein gebuendelter
  Refresh nur der Ruhestein-Auswahl. Show aktualisiert ausgelassene Aenderungen.
- Die Statsbox sammelte und renderte zuvor bei `ApplySettings()` auch
  deaktiviert Live-Werte; jedes Stat-Event erzwingte den Settings-/Layoutpfad.
  Jetzt: deaktiviert keine Sammlung, fremde `UNIT_STATS` ignoriert,
  eigene Stat-Events ohne erzwungenes Layout.
- Die sichtbare Solo-Main-UI hielt zuvor dauerhaft den Inspect-`OnUpdate`
  mit Viertelsekundentakt. Jetzt: nur sichtbare verifizierte Gruppen;
  Gruppenwechsel ziehen Start/Stop und Queue-Leerung nach.

Maschinenpruefbare Intentionen der neuen Testzuordnungen in Regeln 65 und 93:
10.000 Item-Events hidden ergeben null Toy-Scans und null geplante Callbacks;
10.000 sichtbare Item-Events ergeben einen Callback und einen Toy-Scan;
Schliessen vor Callback verhindert den Scan. 10.000 Stat-Event-Paare bei
deaktivierter Statsbox ergeben null Sammlungen; ein fremdes `UNIT_STATS`
bleibt wirkungslos. Solo besitzt die sichtbare Main-UI keinen Inspect-`OnUpdate`;
normale und verifizierte automatische Instanzgruppen aktivieren ihn wieder.

Fuer die Ingame-Nachpruefung `/reload` ausfuehren und denselben Stadt-/Solo-Fall
mit geschlossenen Settings und deaktivierter Statsbox wiederholen. UI sowohl
sichtbar als auch ausgeblendet pruefen und neue Frame-Zeit-/Speicherwerte
erheben. Bei erneuter Spitze vollstaendige Eventliste und, falls verfuegbar,
Funktionsprofil sichern. Die vier anderen oben genannten Eventtypen sind
im eigenen isiLive-Code nicht registriert; `UNIT_SPELLCAST_SUCCEEDED` wird
auf `player`/`pet` gefiltert. Handler-Sperren im `IDLE`-Profil sind kein
Beleg fuer komplett abgemeldete Events; Binding-/Systemoption-Watcher und
die eigenstaendigen Tooltip-/LFG-/ESC-Hooks getrennt betrachten.
Ohne neue Live-Messung bleibt die genaue Ursache der 945-ms-Spitze unresolved.

Regressionsnachweis: Die drei neuen Szenarien wurden isoliert mit den vier
unveraenderten Produktionsdateien aus `HEAD` geladen; alle drei schlagen dort
an ihren jeweiligen Leerlauf-Assertions fehl. Der urspruengliche Settings-Pfad
fuehrt bei 10.000 Item-Events plus einem Toy-Event 10.001 zusaetzliche Toy-Scans
aus, obwohl das Canvas ausgeblendet ist. Mit dem Patch bestehen alle drei
Szenarien; derselbe Hidden-Burst verursacht null Toy-Scans und null Callbacks.
Dieser Vergleich veraendert keine Produktionsdateien im Checkout und misst
keine Ingame-Millisekunden.

## M+-Belastungstests (2026-10-05)

`testmodul/isilive_test_scenarios_mplus_stress.lua` registriert zehn Szenarien
ueber den Factory-Kompositionstest. Sie laden die Produktionsmodule, starten
den Key ueber den echten geschuetzten Event-Dispatcher und treiben echte
Produktionscallbacks mit einer deterministischen Uhr fuer `C_Timer`.
Blizzard-API-Werte sind explizite Testfixtures; es wurde kein echter WoW-Key
waehrend dieser Pruefung beobachtet.

Gepruefte Lasten und maschinenpruefbare Intentionen:

- 20.000 Cooldown-/Charges-Events: genau zwei nachlaufende Callbacks, kein
  synchroner Aura-Scan und kein vollstaendiger Roster-Render.
- 30.000 irrelevante Kampf-Aura-/Cast-/Health-Events: keine zusaetzlichen
  CD-Aura-Scans, Sync-Ansagen oder vollstaendigen Roster-Render.
- Je 300 Sekunden Key-Zeit sichtbar und hidden: aktualisierte Live-Forces
  sichtbar, laufender Timer in beiden Zustaenden, keine Roster-Vollrenders;
  hidden kein CD-Ticker und nur die sparsamen KICK-Heartbeats.
- 10.000 identische KEY-Pakete aus dem echten Sender: exakt ein
  Roster-Vollrender und die unveraenderten Map-/Level-Werte im Empfaenger.
- 10.000 malformed KEY-Pakete: keine Key-Daten und keine Roster-Vollrenders.
- 10.000 fehlerhafte Szenario-/Elapsed-Lesungen: der letzte verifizierte
  Forces-Snapshot und Timerwert bleiben erhalten, ohne Dispatch-Fehler.
- Je 10.000 Charges-Events vor Reset und Completion: spaete Callbacks
  reaktivieren keine Timer oder BR-/BL-Werte; anschliessend solo keine
  Kick-/Forces-/CD-Ticker und kein Inspect-OnUpdate.
- 20.000 CD-Events vor Raid-Eintritt: keine weiteren Szenario-/CD-Reads oder
  Sync-Sends, keine zugehoerigen Ticker oder Inspect-OnUpdate; Party-Rueckkehr
  nimmt Forces-Lesungen wieder auf.

Der Raid-Test deckte zwei reale Probleme auf: Der Killtracker hielt seinen
0,5-Sekunden-Ticker nach dem Raid-Eintritt, und das erneute Aktivieren der
Verarbeitung konnte Inspect-OnUpdate trotz Raid wieder installieren. Jetzt
besitzt KillTrack eine explizite Polling-Sperre, die bei Gruppen-/Weltwechseln
mit dem verifizierten Raid-Zustand gesetzt wird; verifizierte Run-Daten bleiben
erhalten. Inspect-Aktivierung prueft zusaetzlich den Raid-Zustand.

`[STRESS]` berichtet lokale Lua-CPU-Zeit, Heap-Zuwachs bei pausiertem GC und
nach GC verbleibenden Speicher. CPU und Heap sind Diagnosewerte ohne feste
Zeitbudgets und keine WoW-Frametimes. In einem Lauf benoetigten 10.000
identische KEY-Pakete rund 699 ms und 31.826 KiB temporaeren Heap, bei nur
0,7 KiB verbleibendem Zuwachs; malformed Pakete lagen aehnlich. Das weist auf
Kosten im Empfangspfad hin, ohne einen Solo-Ruckler dadurch zu beweisen.
`SyncReceive` wertet unter anderem `FormatBytes(sender)` fuer Deep-Logging
bereits vor dem Logger-Aufruf aus. Die genaue Aufteilung der Gesamtkosten
wurde nicht profiliert; aus diesen Messungen folgt keine Zuordnung der
benutzerseitigen 945-ms-Spitze.

Isolierter Regressionsnachweis: Mit ausschliesslich `game/isiLive_killtrack.lua`
aus `HEAD` und den uebrigen aktuellen Dateien scheitert der neue Raid-Test:
60 Sekunden Raid-Zeit verursachen 120 weitere Szenario-Lesungen. Mit dem
gepatchten Modul entstehen null weitere Lesungen, und derselbe Test besteht.
Die Vergleichsdateien liegen ausserhalb des Checkouts im Temp-Verzeichnis.

Bei aktivem LuaCov bleibt die Garbage Collection eingeschaltet, und der
Messhelfer unterdrueckt CPU-/Heap-Diagnosewerte; die deterministischen
Lastschleifen und Assertions laufen unveraendert. So werden Kosten der
Coverage-Instrumentierung nicht als Addon-Messwerte ausgegeben.

Validierung: `lua tools/validate_usecases.lua` besteht mit 2526 Tests und null
Fehlern. Der komplette `tools/check.ps1`-Preflight besteht einschliesslich
Coverage (93,00 % gesamt, keine Produktionsdatei unter 80 %). `stylua --check .`,
Lua-Metrics und Syntax-Parse aller 339 Lua-Dateien bestehen. Der spaeter
angepasste Messhelfer wurde nochmals regulaer sowie isoliert unter echter
LuaCov-Instrumentierung geprueft; dabei bleiben alle Last-Assertions aktiv,
und die CPU-/Heap-Ausgabe wird im instrumentierten Lauf unterdrueckt.
Die Regeltexte bleiben unveraendert; neue Testzuordnungen bilden die oben
beschriebenen eindeutigen Assertions ab.

## Sechsfach-Audit und anschliessende Korrekturen (2026-10-05)

Ein internes Audit dokumentiert sechs vollstaendige Testlaeufe
auf 0.9.413 sowie zwei durch gezielte Zusatzproben nachgewiesene Luecken.
Die anschliessend ergaenzten Regressionen scheitern am bisherigen Code mit
100.000 Byte-Formatierungen bei ausgeschaltetem Logging beziehungsweise
keinem CD-Ticker nach sichtbarer Raid-Rueckkehr. Mit dem Patch bestehen beide.

Maschinenpruefbare Intention der neuen Regel-56-Zuordnung: jeweils 10.000
Pakete bei Logging aus, normalem Trace und verworfenem Deep-Builder erzeugen
null `%02X`-Formatierungen. Erst ein konsumierter Payload-Builder formatiert
die zehn Bytes von `Peer-Realm`; direkter Legacy-Logger und Unicode-Bytes
bleiben korrekt. Die Regel-93-Zuordnung verlangt nach jedem von 20 sichtbaren
Raid-Rueckwegen genau einen CD-Ticker ohne manuellen Refresh. Im Raid und
hidden bleiben es null; Show startet genau einen, Hide stoppt sofort.

Die noch vergleichsweise hohen gesamten Sync-Allokationen sind damit nicht
vollstaendig erklaert oder beseitigt. Die Lua-Proben belegen diese konkreten
Korrekturen, keine Ursache oder Behebung der gemeldeten 945-ms-Ingame-Spitze.

Validierung des anschliessenden Patches: 2528 Tests, null Fehler;
vollstaendiger `tools/check.ps1`-Preflight gruen, Coverage 93,00 % gesamt,
keine Produktionsdatei unter 80 %. Die Auditdatei samt Reproduktionsartefakten
und Regressionslogs ist im verbindlichen privaten Workspace gespiegelt.

## Performance-Audit M+-Stress und On-Hold, Pakete 1-5 (2026-10-06)

Ein Audit in zwei Runden (Runden 3-6 bewusst zurueckgestellt) hat die
Laufzeitkosten im Key und im On-Hold-Zustand (OFF/IDLE) untersucht; Befunde,
Paketplan und offene Punkte stehen in der privaten Workspace-`TODO.md`. 0.9.415
setzt die P1-Pakete 1-5 um und haelt sie in den Regeln 146-149 fest.

Messungen am Lua-Mock (vorher/nachher, durch neue Regressionen belegt):

- CD-Tracker ausserhalb eines laufenden Keys: 4,00 -> 1,00 `GetInstanceInfo`-
  Reads pro Spieler-Aura-Update.
- 1000 Spieler-Aura-Updates im Key bei ausgeblendeter UI: 40.000 Aura-Slot-
  Reads, 352 ms, 16,9 MB Heap -> ein Scan, 6 ms, 0,2 KB.
- 15 Peer-Kick-Pakete im Sekundentakt: 15 volle Roster-Renders -> 0.
- Nameplates: 500 Add/Remove-Zyklen 1000 -> 0 neue Frames; 200 unveraenderte
  Durchlaeufe 200 -> 0 Neu-Verankerungen; Forces-DB-Reads je 40er-Durchlauf
  42 -> 1.
- DeathWatch: 2000 Health-Ticks lebender Units 6000 -> 0 Unit-Abfragen.

Bewusste Abweichungen vom Paketplan: kein globaler, event-invalidierter
Profil-Cache (Event-Reihenfolge zwischen Frames ist nicht garantiert; stattdessen
Memo je CD-Durchlauf); kein Abbruch der Aura-Slot-Schleife beim ersten `nil`
(nicht belegt, dass 12.x maskierte Auras nicht als Luecke liefert); das
Hidden-Pre-Render der Regeln 28/93 bleibt, gedrosselt durch die Buendelung; die
Kick-Sendeseite (Regel 50) bleibt unveraendert. `ui/isiLive_mob_nameplate.lua`
steht deshalb jetzt auf der Grossmodul-Watchlist.

Offen und nur ingame pruefbar: Zustellung von Death-Alert, PI-Meldung und
Bloodlust-Warnung fuer party2-4 ueber die Hilfs-Frames sowie die tatsaechliche
Entlastung durch den Client-seitigen Unit-Filter (`/etrace`,
`C_AddOnProfiler`).

## Performance-Audit, Pakete 6-17 (2026-10-07)

0.9.416 setzt die Pakete 6-8 (P2 aus dem ersten Block) und die P2-Pakete 9-17
um; Regeln 150-160. Messungen am Lua-Mock, jeweils gegen den alten Code
gegengeprueft:

- Killtracker: eine Minute im Key ohne Aenderung 120 -> 0 Zeilen-Refreshes und
  120 -> 0 Forces-DB-Reads (die 120 Live-Reads aus Regel 60 bleiben).
- Hidden-Render: 100 Peer-Key-Aenderungen bei ausgeblendeter UI 500 -> 0
  gerenderte Zeilen, ein Render beim Einblenden.
- `SetReadableText`: 50 unveraenderte Aufrufe 50 -> 1 `SetFont`/`SetText`;
  Rollen-Button 50 unveraenderte Renders 400 -> 0 `SetAttribute`.
- Kick-Tracker: Heiler 500 Casts + 500 Polls 1000 -> 0 Spec-Abfragen; der
  talentierte Kick-CD blieb vorher nie erhalten (Bug, Regel 153).
- Raid: 100 Roster-Updates 500 -> 0 GUID-Reads; 10.000 fremde Addon-Nachrichten
  0 Raid-Checks und 0 Namensreads.
- ESC-Mounts: 1500 -> 1000 Journal-Reads bei 1000 Mounts, keine Zwischentabellen.

Bewusst nicht umgesetzt (Begruendung in der Workspace-`TODO.md`): Post-Challenge-
Jitter und Known-Users-Erhalt, `ZONE_CHANGED*`-Fan-out, GRU-Coalescer ausserhalb
des Raids, Mount-Favoriten-Cache, LFG-Scroll-Zeilen (ingame zu belegen), seltene
Log-Stellen, Bloodlust-Button-Warnung. Offene User-Entscheidung: die
Post-Run-Follow-ups (6 s) laufen immer in den 10-s-Debounce und sind funktional
wirkungslos.

Offen und nur ingame pruefbar: Oeffnen der UI nach Key-Ende, Raid-Rueckkehr und
Queue-Beitritt (aufgeschobener Render), party2-4-Hinweise ueber die Hilfs-Frames,
talentierter Kick-CD, Raid-Lead-Hinweis im laufenden Raid.

## Korrektheit und P3-Pakete (2026-10-07)

0.9.417, Regeln 161-166. Jeder Fix mit Test, der ohne Fix rot ist:

- M0-Wiring (Regel 161): `ControllerWiring` reichte `setTrackedPartyRunInfo`,
  `clearTrackedPartyRunInfo` und `isTrackedPartyRunActive` seit 0.9.340 nicht an
  die Event-Handler durch. Der `trackedPartyRun` entstand nie; CD-Tracker,
  DeathWatch und BR/BL-Ansagen blieben in M0 entgegen Regel 92 aus. Lehre: ein
  neues Feld im Factory-Kontext braucht auch einen Eintrag in
  `BuildEventHandlersDepsFromContext`, sonst greift still der No-op-Default.
- `CombatEvents`-Cache verfaellt bei `INSTANCE_CONTEXT_CHANGED` (Regel 161).
- HELLO-ACK ueber `Sync.SendAck` mit Sync-Pruefung und ChatThrottleLib (Regel 165).
- Flat-Button-Basisgroesse ohne Ratsche (Regel 163); Registry = Hidden-Allowlist
  (Regel 162).
- Leerlauf (Regeln 164/166): Notice-Farbe 600 Frames 600 -> 0, Teleport-Text
  100 Ticks 100 -> 1, Timeline 60 s 120 -> 2 Re-Anker, hidden Teleport-Buttons
  50 Sync-Pakete 50 -> 0 Neuaufbauten.
- Post-Run-Follow-ups entfernt (Regel 154, ersetzte Festlegung).
- Kein Bug: `GetActionInfo` ist in 12.1 weiter global; `C_ActionBar.GetActionInfo`
  existiert nicht (APIDoc 12.1.0.69933).

Offen: Sprachflagge im Raid (User-Entscheidung, Regel 11), Binding-Watchdog
(haengt an Ingame-Frage zu `UPDATE_BINDINGS`), N8-Messung, Lazy-Settings.

## Leerlauf, Lazy-Settings und Modul-Splits (2026-10-07)

0.9.419, Regeln 168-170. Messungen am Lua-Mock, jeweils gegen den alten Code
gegengeprueft: InspectLoop 600 -> 0 OnUpdates in 600 Leerlauf-Frames,
Systemoption-Haken 24 -> 0 CVar-Reads pro Minute, `SetHeight` 100 -> 0 bei
unveraenderter Groesse, Fehlerlog 4 -> 0 Closures bei drei Fremdfehlern.
Settings-Inhalt und Simulations-Tablet entstehen erst beim ersten Oeffnen
(Blizzard `DisplayLayout`: `frame:Show()`, dann `OnRefresh`).
`GET_ITEM_INFO_RECEIVED` bleibt registriert, weil ein `RegisterEvent` aus dem
von Blizzard ausgeloesten `OnShow` nicht als zulaessig belegt ist.

Watchlist-Splits ohne Verhaltensaenderung (Fassade bleibt `addonTable.X`, neues
Modul laedt vorher, Harness-`IMPLICIT_DEPENDENCIES`): mob_nameplate_diagnostics,
notice_rich_layout, ui_motion, ui_private_tooltip, event_handlers_party_run,
event_handlers_cd_coalescer, settings_general. Gesperrt bleiben `sync` und
`lfg_flags`. Ingame offen: `/reload` mit neuer TOC-Reihenfolge, Settings
oeffnen, `/isilive sim`.

## Post-Run-Refresh und Forces-Refresh (2026-10-07)

0.9.418, Regel 167. Der Post-Run-Refresh ruft `RunFullRefresh({ keepKnownPeers = true })`;
`ForceRefreshSyncState` loescht dann keine Peers mehr und liest nur den eigenen
Keystein. Vorher loeschte jeder Client nach dem Key alle Peers, jedes Post-Run-HELLO
kam von einem "Unbekannten" und loeste je Peer einen vollen Fan-out aus (Regel 159
greift nur fuer bekannte Peers). Test: 4 Post-Run-HELLOs -> hoechstens 1 Fan-out.
Zeitliche Streuung (Jitter) wurde verworfen. Manueller Refresh und Gruppenende
loeschen weiter vollstaendig.

Forces-DB: der Generator vergibt 15 Tage Laufzeit fuer das CI-Gate, Refresh daher etwa alle zwei
Wochen (`tools/sync_mdt_forces.ps1` ohne `-Season` erzeugt fuer `activeSeasonID` und `upcomingSeasonID`, dann Release). Seit
2026-11-14 laeuft die DB im Client nicht mehr ab. Der
MDT-Cache unter `tools/cache/mdt` haelt sein Git-Verzeichnis ausserhalb des
WoW-Ordners (`--separate-git-dir`); ein echter `.git`-Ordner dort fuehrt zur
Battle.net-Update-Schleife (error 2118).
