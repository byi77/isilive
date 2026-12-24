# Regellogik

Diese Datei ist die verbindliche Quelle fuer Usecase- und Runtime-Regeln, die im Gate geprueft werden.

## Schreibformat

1. Oben steht eine nummerierte `Regeluebersicht` mit je einem Kurzsatz pro Regel.
2. Darunter folgt pro Regel ein Detailblock mit Heading `### REGEL-ID` (oder `### RULE-ID`).
3. Erlaubte Statuswerte:
   - `aktiv`: harte Gate-Regel (muss Testzuordnung haben und validieren)
   - `entwurf`: in Arbeit, noch kein Gate-Blocker
   - `veraltet`: dokumentiert, nicht mehr aktiv erzwungen
   - `deaktiviert`: temporaer deaktiviert
4. Pflichtfelder pro Detailblock:
   - `- Regelnummer: ...`
   - `- Status: ...`
   - `- Zusammenfassung: ...`
   - `- Erforderliche Tests:`
5. Unter `Erforderliche Tests` muessen exakte deterministische Testnamen aus `tools/validate_usecases.lua` stehen.
6. Keine Sortierung noetig: neue Regeln immer unten anhaengen (erst in `Regeluebersicht`, dann als neuer Detailblock).
   Die Nummern 218, 219 und 223 bis 228 wurden nie vergeben; Luecken sind kein Fehler, Nummern werden nicht nachbesetzt.
7. Optionales Feld `- Ersetzte Festlegung (Version, Datum): ...` zwischen `Zusammenfassung` und `Erforderliche Tests`. Pflicht, sobald eine bereits gepinnte Formulierung einer aktiven Regel inhaltlich geaendert wird: alter Wortlaut woertlich in Anfuehrungszeichen, danach Grund und Umfang der Ablosung. Wird eine Regel als Ganzes ersetzt, gilt weiterhin `Status: veraltet` mit Verweis auf die Nachfolgeregel.

## Regeluebersicht

1. Queue-Zielaufloesung darf ohne konkreten map/activity-Kontext niemals raten. `activityInfo.mapID` ist eine Instanz-ID (ingame 2026-10-30) und wird nur ueber die Maps der aktiven Season in eine Challenge-Map uebersetzt.
2. Die UI muss per STRG-F9 in allen Nicht-Raid-Zustaenden toggelbar bleiben; im Raid bleibt die Main-UI aus. Blockierte Show/Hide-Wechsel werden im Kampf gependelt (Schliessen blendet dort nur per Alpha aus) und bei `PLAYER_REGEN_ENABLED` angewendet.
3. Negative Queue-Folgeevents duerfen ein bereits gruppiertes Ziel nicht unerwartet loeschen.
4. RIO-Delta darf erst nach erfolgreichem verzoegertem Post-Run-Refresh aktiviert werden.
5. Teleport-Ziel darf ohne Activity-Kontext nicht per Name geraten werden.
6. Identische KEY-Sync-Zustaende duerfen keine unnoetigen Folgeupdates erzeugen.
7. Queue-Capture darf pending/applied Rauschen nicht als neues Ziel behandeln und muss Doppler ignorieren.
8. Highlight-Aufloesung darf nur mit eindeutigem activity/map-Kontext arbeiten und kein Gruppen-freies Fallback nutzen.
9. Der aktive Queue-Join-Runtimepfad muss waehrend aktiver Challenge Queue-Events ignorieren und ausserhalb davon Pending-Queue-Infos fuer den Gruppenbeitritts-Announce deterministisch setzen und wieder leeren; informationslose Folgeevents bewahren einen bereits verifizierten Pending-Kontext, waehrend ein neuer verifizierter Gruppenname ihn vor dem Gruppenbeitritt ersetzt.
10. Secure-Button-Updates duerfen im Kampf nur verzoegert angewendet werden; blockierte Main-UI-Sichtbarkeitswechsel werden ausser im Raid gependelt und bei `PLAYER_REGEN_ENABLED` angewendet.
11. In Raid-Groesse wird die Main-UI sofort ausgeblendet, die Raid-Option wird auf `hide` normalisiert und es laeuft ausser den VIP-Einstellungen weder UI-, Output- noch Hintergrundverarbeitung weiter; wenn die Main-UI vor der Raid-Unterdrueckung sichtbar war, wird sie beim Verlassen des Raids wieder geoeffnet.
12. Locale-Tabellen muessen schluesselsymmetrisch sein; Fallback fuer unbekannte Tags bleibt enUS.
13. Voll-Refresh laeuft nur in erlaubten Zustaenden und muss bei Stop oder aktivem M+ sauber aussetzen.
14. Slash-Commands muessen oeffentliche Hilfe, Admin-Hilfe und die verbleibenden State-Zyklen stabil ausfuehren.
15. Roster-RIO-Delta bleibt nicht-negativ und im Prefix-Format, inklusive unit-basiertem Live-Update.
16. Addon-Sync-Nachrichten muessen rosterrelevante Aenderungen verarbeiten, deduplizieren und refreshen.
17. Die Buttons `Readycheck`, `Countdown10` und `Countdown 0` sind fuer Nicht-Leader deaktiviert und optisch abgedimmt; der Readycheck-Button muss seinen Secure-Macro-OnClick behalten.
18. Voll-Refresh wird waehrend aktivem M+-Run nicht ausgefuehrt.
19. Die Aktionen `Share Keys` und `Refresh` sind gegen Klick-Spam geschuetzt (Debounce/Rate-Limit).
20. In den Gruppenmitglieder-Zeilen ist kein Zeilenumbruch erlaubt.
21. Es gibt kein Dungeon-Portal-Highlight, wenn das Ziel nicht eindeutig aufloesbar ist.
22. Es gibt keinen wiederholten Target-Dungeon-Chatspam; bei identischem erkanntem Ziel reicht eine einmalige Ausgabe.
23. (veraltet — ersetzt durch Regel 54) Resolver sollen keine Ratefallbacks starten, wenn der primaere Resolver bereits unresolved meldet.
24. (veraltet — Duplikat zu Regeln 1 und 5) Keine geratenen, geschaetzten oder synthetischen Laufzeitwerte.
25. (veraltet — Duplikat zu Regel 15) RIO-Delta bleibt immer bei `+0` oder hoeher.
26. (veraltet — Duplikat zu Regel 2) UI-Toggle per STRG+F9 ausserhalb des Raids.
27. Das Schliessen der UI ist jederzeit per modernem gemeinsamem `×`-Control rechts oben oder per STRG+F9 anforderbar; ausser im Raidmodus bleiben blockierte Hide-Wechsel bis `PLAYER_REGEN_ENABLED` gependelt und werden dann nachgezogen.
28. während die ui ausgeblendet ist, laufen roster/addon-sync im hintergrund weiter und dürfen eventgetrieben vor-rendern; queue-scanning und sonstige dauerhafte polling-last stoppen jedoch, der kick-sync bleibt fuer isiLive-gruppenmitglieder einschliesslich verifizierter automatischer instanzgruppen aktiv. Eventgetriebene CD-Refreshes fuer Bloodlust-ready- und Battle-Res-ready-Klanghinweise bleiben hidden erlaubt. `LFG_LIST_APPLICATION_STATUS_UPDATED` bleibt hidden fuer Queue- und Invite-Listenverarbeitung blockiert. Im Raid sind UI und Hintergrund-Sync komplett aus.
29. teleport-eintraege fuer shared spells bleiben deterministisch sortiert und doppelte grid-eintraege werden entfernt.
30. falls ein anderer user entdeckt wird welcher auch "isiLive" benutzt, hängen wir hinter seinen Namen ein Verbindungssymbol (blau) an
31. main ui auto-open bleibt bei gruppenbeitritt erhalten, ausser im Raidmodus; key-ende auto-open ist standardmaessig an, aber abschaltbar; automatisches schliessen bei key start ist standardmaessig aus.
32. verlaesst ein gruppenmitglied die gruppe, bleibt es als "geist" (ausgegraut) in der liste, bis der slot neu besetzt wird oder ein reload erfolgt
33. spieler, die sich bereits im zieldungeon befinden, werden mit einem portal-icon markiert
34. waehrend eines ready-checks bleibt die schrift in der roster-zeile unveraendert; stattdessen markiert ein statusfarbener zeilenhintergrund bereit=gruen, nicht bereit=rot und wartend=gelb. nach `READY_CHECK_FINISHED` bleiben bereit-antworten 20 sekunden gruen und sowohl explizit nicht bereite als auch unbeantwortete spieler 20 sekunden rot; die aktualisierung laeuft ueber einen dedizierten Ready-Check-Refreshpfad ohne Secure-Rollenbutton-Neuschreibung.
35. die kompakten roster-datenspalten behalten ihr festes breitenbudget fuer spec, name, ilvl, key, rio, dps, kick und flagge.
36. roster-kurztexte bleiben kompakt und faktenbasiert: name max 12 zeichen, spec als 12-px-spec-icon im rollen-badge-stil (kurzlabel max 5 zeichen mit hunter-kurzlabels `MM`/`BM` nur noch in den anzeigedaten), sprache nur flagge, key-code max 4 zeichen und kein numerischer mapID-Fallback.
37. die wartungsdatei `WARTUNG.md` darf nicht im curseforge-paket landen.
38. `WARTUNG.md` muss die verpflichtende wartungskette fuer den wiedereinstieg nennen: `CHANGELOG.md`, `TODO.md`, `RULES_LOGIC.md`, `ARCHITECTURE_RULES.md`, `AGENTS.md`, `README.md`, `RELEASE.md`, `USECASES.md`, `ARCHITECTURE.md`.
39. Der Panel-Button `Mark-T/H` markiert per Klick Tank (Blau) und Heiler (Gruen) gemeinsam, Rechtsklick entfernt beide Marker; die Rollensymbole in den Roster-Zeilen sind reine Anzeige.
40. (veraltet — Duplikat zu Regel 11) Raid-Gruppen: UI aus, keine Raid-Notice, keine H-Mode-Erzwingung, kein Hintergrund-Sync.
41. API-Aufrufe mit Unit-Tokens muessen `UnitExists` pruefen, bevor sie aufgerufen werden, um Race-Conditions bei Gruppenaenderungen abzufangen.
42. Die Behavior-Option `Auto-Close bei Key-Start / Solo` ist standardmaessig aus; nur wenn sie aktiv ist, darf die Main-UI bei Key-Start und beim Solo-Uebergang automatisch schliessen.
43. Der aktuelle Gruppenleiter wird im Roster mit einer 16x16-Krone markiert; bei bekannten isiLive-Nutzern bleibt das blaue Verbindungssymbol zusaetzlich sichtbar und steht vor der Krone.
44. Alle Center-Meldungen starten mit derselben Portal-Navigator-Basistypografie fuer Body-Text, Schriftgroesse und Standardfarbe.
45. Beim Login oder UI-Reload wird die Main-UI standardmaessig eingeblendet, ausser im Raidmodus; die Startup-Option kann diesen Auto-Show-Pfad weiterhin abschalten.
46. Manuelle Layout-Umschaltungen der Main-UI duerfen auch im Kampf angefordert werden, ausser im Raidmodus; direkte Mutationen an Secure-Kindern bleiben dabei ausgesetzt und werden spaetestens bei `PLAYER_REGEN_ENABLED` ueber den sichtbaren UI-Refresh nachgezogen.
47. Die ESC-Panel-Overlays muessen im Kampf als bereits gemountete `GameMenuFrame`-Kinder sichtbar bleiben; waehrend Kampf-Lockdown sind an ihnen keine Show/Hide- oder Layout-Mutationen erlaubt, unsichere Shortcuts bleiben sichtbar, duerfen ihre Aktion aber erst ausserhalb des Kampfes ausfuehren, sichere Travel-Toy-Buttons duerfen nur fuer verifiziert besessene Toys sichtbar sein, und sichere Mount-Shortcuts muessen als Secure-Macro-Buttons mit verifiziertem Spellnamen vorkonfiguriert sein; wenn Mount-Daten beim Initialisieren noch nicht verifizierbar sind, bleibt das Mount-Panel als gemountetes Kind vorhanden und aktualisiert seine sichtbaren Shortcuts beim naechsten ESC-Menue-Oeffnen ausserhalb des Kampfes.
48. Der isiLive-Last-Run-Sync transportiert den belastbar verifizierten `DPS`-Wert eines Snapshots und als optionales `KC`-Suffix die eigenen Kick-Casts dieses Runs (Regel 238); das Roster nutzt `syncDps` nur als Fallback, wenn lokal kein Last-Run-DPS vorliegt.
49. Der Kick-Tracker bildet den aktuell verfuegbaren Interrupt der aktuellen Spezialisierung ab; Heal-Specs ohne Interrupt (Holy Paladin, Mistweaver Monk, Restoration Druid, Discipline / Holy Priest) melden `hasKick=false`, Devourer Demon Hunter nutzt `Disrupt`, und verfuegbare pet-basierte Warlock-Interrupts zaehlen als eigener Kick.
50. Die Kicks-Spalte zeigt fuer den lokalen Spieler und fuer isiLive-Gruppenmitglieder den aktuellen Kick-Status an; der kompakte `SYNC_KICK_READY_SHORT`-Marker ist gruen, laufende Cooldowns zeigen rote Restsekunden, `-` steht nur fuer keinen verfuegbaren Kick, `?` fuer unbekannt (kein isiLive, keine frischen Daten), und aktive Kick-Statusaenderungen werden spaetestens einmal pro Sekunde synchronisiert. Ausserhalb eines laufenden Keys zeigt sie nach einem erfassten Run die Run-Kicks aus Regel 238.
51. Bei ausgeblendeter UI bleibt der komplette isiLive-Gruppensync fuer normale Gruppen und verifizierte automatische Instanzgruppen aktiv; nur nicht-sync-bezogenes Polling wie Queue-Scanning bleibt deaktiviert. Im Raid ist diese Hintergrundverarbeitung komplett aus.
52. Hidden-Clients senden weiterhin alle gruppenrelevanten isiLive-Sync-Buckets einschliesslich `KEY`, `STATS`, `DPS`, `LOC`, `TARGET` und `KICK`; sichtbarkeitsabhängige Unterdrückung ist nur ohne explizite Hidden-Freigabe erlaubt. Der `KICK`-Bucket steht zusaetzlich unter dem Laufzeitprofil-Gate aus Regel 109. Verifizierte automatische Instanzgruppen zaehlen fuer diese Hidden-Sync-Buckets als Gruppenkontext. Im Raid ist das deaktiviert.
53. Der Share-Keys-Button ist 30 Sekunden gegen Spam gesperrt; beim eigenen Klick wird der `SHAREKEYS`-Sync vor dem sichtbaren Gruppenchat-Post dispatcht, lokal startet die Sperre nur nach einem wirksamen Klick mit erfolgreichem eigenem Gruppenchat-Post oder erfolgreichem `SHAREKEYS`-Sync, und empfangende isiLive-Clients sperren ihren Button bei jedem eingehenden `SHAREKEYS`-Pfad unabhaengig davon, ob sie dabei einen eigenen Gruppenchat-Post ausloesen koennen. Ein bereits laufender lokaler Cooldown wird dabei nicht zurueckgesetzt.
54. Wenn fuer eine Runtime-Aufloesung keine eindeutige, belastbare Quelle vorliegt, muss das Ergebnis unresolved bleiben; fehlende oder mehrdeutige Laufzeitdaten duerfen nicht durch spekulative Fallbacks, Namens-/Token-Raten, heuristische Standardwerte oder synthetische Zustaende ersetzt werden.
55. Die Main-UI kann ueber `lockMainFramePosition` gesperrt werden; bei aktivem Lock duerfen Frame und Drag-Handle keinen Positions-Drag starten und die gespeicherte Position bleibt unveraendert.
56. Runtime-Log-Eintraege werden nur bei aktivem Runtime-Logging geschrieben; jeder Eintrag traegt eine stabile Sequenznummer und einen praezisen Zeitstempel, `[TAG] action`-Nachrichten werden zu `[TAG] event=action` normalisiert, teure Formatierung und Trace-Builder duerfen bei ausgeschaltetem Log oder deaktivierter Deep-Stufe nicht laufen, der Logspeicher muss seine Tail-Reihenfolge und den 800-Eintraege-Cap auch bei grossen Log-, Sync- und Roster-Bursts behalten, uebergrosse persistierte Ringe beim Start physisch auf die neuesten 800 Eintraege verdichten, und ein gefilterter Tail muss den vollstaendigen noch gespeicherten Ring durchsuchen.
57. Der Ingame-Testmodus muss die aktuellen Demo-Daten fuer M+-Timer, Combat-CDs, den unteren M+-Forces-Tracker, Multi-Kick-Tooltip-Extras, Statsbox, Portal-Navigator, Centerbox-Portal mit Navigationszeile, Non-Mythic-Dungeon-Entry-Centerbox, M+-Forces-Nameplates/-Tooltip, spec-genaue LFG-Bonusmarker, isiLive-Nutzer-Marker im Dummy-Roster, Ready-Check-Hold-Zeilen, Share-Keys-Cooldown, Death-Alert-Preview, Power-Infusion-Preview, Sound-Preview und das verschiebbare Demo-Simulations-Tablet setzen und beim Verlassen wieder bereinigen; das Tablet muss responsiv an der realen Main-UI andocken und seine lokalen Vorschauaktionen kompakt kategorisieren.
58. `CHALLENGE_MODE_COMPLETED` und `CHALLENGE_MODE_RESET` muessen den M+-Timer-Snapshot und die sichtbaren BR-/BL-CD-Timer sofort vollstaendig wegraeumen und die CD-Tracker-Zeile neu rendern; `PLAYER_ENTERING_WORLD` waehrend eines laufenden Keys darf den Timer nicht stoppen.
59. Der untere M+-Killtracker zeigt vor Key-Start verifizierte Ziel-Dungeon-Daten aus der Target-Dungeon-Aufloesung zentriert als Banner im Stil des Key-Ende-Banners (Regel 231) an: eine deckende Flaeche ueber der gesamten Zeile in gedaempftem Gold mit einem langsam darueberlaufenden Lichtstreifen; Label, Balken und Prozent-Platzhalter liegen waehrenddessen darunter; eine Keystufe wird nur bei positiver numerischer Aufloesung ergaenzt. Bis zum Key-Start pulsiert diese Ziel-Anzeige (Name und Keystufe zwischen voller und 35 % Deckkraft, nie ganz ausgeblendet; mit reduzierter Bewegung ruhig). Ab Key-Start fuellt sich der Balken wieder mit dem Fortschritt; Dungeonname und Keystufe bleiben ruhig (ohne Puls) auf dem blauen bzw. gruenen Balken stehen, die Keystufe dann nur aus dem gestarteten M+-Timer.
60. Der M+-Killtracker muss den sichtbaren Gesamtfortschritt am Kampfende und ueber seinen aktiven Refresh-Ticker aus geschuetzt gelesenen Live-Scenario-Daten aktualisieren; fehlerhafte oder unverifizierbare Scenario-Reads und unlesbare aktive Map-IDs behalten den letzten verifizierten Snapshot.
61. Die verworfene LFG-Invite-Liste bleibt entfernt: Es gibt kein Modul, keinen TOC-Eintrag, kein Settings-Control, kein SavedVariable-Feld und kein Runtime-Wiring; `LFG_LIST_APPLICATION_STATUS_UPDATED` darf keine Invite-Listenverarbeitung ausloesen.
62. Addon-eigene sichtbare FontStrings und private Tooltips muessen fuer `ruRU` und konkrete kyrillische Payload-Texte einen kyrillisch-faehigen Font verwenden, unabhaengig vom WoW-Client-Locale.
63. Die M+Marker-Leiste muss native SecureActionButton-Worldmarker-Attribute verwenden, ihre sicheren Klickflaechen ueber konkurrierenden UI-Sibling-Frames halten und darf keine geschuetzten Marker-APIs direkt aufrufen.
64. Ein Reload-Roster-Mirror darf verifizierte Gruppenanzeigedaten und den verifizierten aktuellen Gruppen-Ziel-Key nur wiederherstellen, wenn die aktuelle Gruppensignatur exakt zur gespeicherten Signatur passt; ein erfolgreicher Mirror-Restore ist kein neuer Gruppenbeitritt und darf keine Join-Sideeffects ausloesen; Kick-Zustaende werden daraus nicht wiederhergestellt.
65. Die eigenstaendige Spieler-Stats-Box zeigt den Primärstat klassen- beziehungsweise spezialisierungsgenau, zeigt nur direkt aus Blizzard-Live-APIs gelesene Werte, kann Leech, Speed, Haltbarkeit, Ausdauer und Vermeidung einzeln ein- oder ausblenden, kann Werte und Prozente zusammen oder jeweils einzeln anzeigen, aktiviert Leech und Speed standardmaessig und deaktiviert Haltbarkeit, Ausdauer und Vermeidung standardmaessig, haelt ihre Werte-Spalte auch bei drei-, vier- und fuenfstelligen Zahlen einschliesslich Ausdauer-Zeilen ohne Prozentwert stabil, haelt ihre Prozent-Spalte breit genug fuer `(999.99%)`, bleibt mit unsichtbarer Werte-Prozent-Trennung, Primärstat-Akzent, Hover-Hintergrund und dezenter zeilenweiser Hintergrundtoenung rahmenlos und ohne Titelzeile, ist standardmaessig aus, ueber Settings einschaltbar und gegen Positions-Drag sperrbar, und speichert ihre Position getrennt von der Main-UI.
66. Alle frei verschiebbaren isiLive-Fenster einschliesslich des Demo-Simulators muessen an den WoW-Sichtbereich geklemmt sein, sodass ihre Raender beim Ziehen nicht ausserhalb des WoW-Fensters verschwinden.
67. Das ESC-Addons-Panel darf Shortcut-Buttons fuer Addons anzeigen, die installiert und auf dem aktuellen Charakter aktiviert sind; beim Klick muss ein noch nicht geladenes externes Ziel-Addon verifiziert geladen werden, bevor dessen registrierter Slash-Alias nach beobachtet geschlossenem `GameMenuFrame` mit Blizzard-kompatibler Handler-Signatur ausgefuehrt wird. Der isiLive-eigene Shortcut darf stattdessen direkt die isiLive-Settings oeffnen und darf keinen Self-Load versuchen.
68. Die LFG-Klassenbonus-Pluszeichen zaehlen nur relevante, nicht stapelnde Gruppenboni; Utility-Effekte wie PI, BL, BR, Devotion Aura und Atrophic Poison erzeugen keine Pluszeichen, und Applicant-Zeilen rendern diese Pluszeichen als grüne Texturmarker rechts neben dem Klassenbadge. Roster-Zeilen zeigen dieselben grünen Bonus-Pluszeichen direkt am Spielernamen, wenn die Roster-Klasse und optional die Spec-ID verifiziert vorliegen, und der Roster-Mouseover zeigt die konkreten zugehoerigen Bonusdetails inklusive PI/BR/BL, ohne PI/BR/BL als Pluszeichen zu zaehlen. Applicant-Zeilen zeigen Sprachflaggen nur aus verifizierter Realm-Sprache und muessen den Namensanker beim Ausblenden wiederherstellen. Der Settings-Schalter ist standardmaessig aktiv, kann die Buff-Rating-Pluszeichen ein- und ausschalten und beschreibt mit untereinander stehenden Pluszeichen-Textur-Beispielzeilen, dass 1/2/3/4 Pluszeichen einen, zwei, drei beziehungsweise vier oder mehr relevante Buffs bedeuten. Beim Programmieren werden Deutsch und Englisch gepflegt; weitere vorbereitete Locales duerfen bis zur Nachbearbeitung englischen Fallback verwenden oder nachbearbeitete Uebersetzungen tragen.
69. Wenn nach einem LFG-Gruppenbeitritt kein `inviteaccepted`-Event beim Accepted-Invite-Pfad angekommen ist, darf die Centerbox nur bei aktiviertem Gruppenbeitritts-Zielhinweis aus einem bereits verifizierten lokalen Ziel-Dungeon-Kontext gerendert werden und muss ohne diesen Kontext, bei deaktiviertem Gruppenbeitritts-Zielhinweis oder bei einem Reload-Roster-Mirror-Restore einer bestehenden Gruppe stumm bleiben. Die direkte Accepted-Invite-Notice und der Gruppenbeitritts-Zielhinweis muessen getrennt schaltbar bleiben.
70. Center-Notice- und Portal-Navigator-Ueberschriften muessen mit `isiLive - ` beginnen und den gemeinsamen warmen Goldton verwenden.
71. Der Bloodlust-ready-Klanghinweis darf nur waehrend eines laufenden M+-Timers mit aktiver Gruppe und erst nach einem zuvor beobachteten aktiven Erschoepfungsdebuff abgespielt werden, sobald der beobachtete angezeigte Erschoepfungs-Timer null erreicht oder ein spaeterer natuerlicher Scan keinen aktiven Erschoepfungsdebuff mehr findet; wenn Bloodlust danach unbenutzt verfuegbar bleibt und der Bloodlust-ready-Erinnerungsloop nicht per Settings deaktiviert ist, muss der Klanghinweis alle 60 Sekunden wiederholt werden, bis ein neuer aktiver Erschoepfungsdebuff beobachtet wird; er darf bei Key-Ende-, Key-Abbruch-, Dungeon-Verlassen-, Gruppen-Verlassen- oder sonstigem Nicht-laufend-Refresh nicht ausloesen, muss dabei seinen beobachteten Ready-Zyklus verwerfen, muss UNIT_AURA-Removal-Payloads als moegliches natuerliches Auslaufen scannen, muss die eigenen Settings-Optionen respektieren und nutzt nur fuer `deDE` die deutsche statische Ogg-Datei.
72. Der Battle-Res-ready-Klanghinweis darf nur waehrend eines laufenden M+-Timers mit aktiver Gruppe und erst nach einem zuvor beobachteten Battle-Res-Cooldown oder null verfuegbaren Battle-Res-Aufladungen abgespielt werden, sobald der beobachtete angezeigte Battle-Res-Cooldown null erreicht oder ein spaeterer natuerlicher Scan mindestens eine verfuegbare Aufladung findet; der erste verfuegbare Battle-Res-Zustand direkt nach Key-Start bleibt stumm, danach muss jede weitere beobachtete Wiederverfuegbarkeit angesagt werden; sichtbare UI-Rescans muessen denselben Ready-Transition-Pfad nutzen wie der Factory-CD-Tracker; der Klanghinweis darf bei Key-Ende-, Key-Abbruch-, Dungeon-Verlassen-, Gruppen-Verlassen- oder sonstigem Nicht-laufend-Refresh nicht ausloesen, muss dabei seinen beobachteten Ready-Zyklus verwerfen, muss die eigene Settings-Option respektieren und nutzt nur fuer `deDE` die deutsche statische Ogg-Datei.
73. Der Pre-Accept-LFG-Invite-Hint bleibt entfernt; ein `invited`-Status darf kein oberes Einladungsfenster rendern und es gibt kein Factory-Wiring, kein Settings-Control, kein SavedVariable-Feld und keine Testmodus-Demo dafuer.
74. Queued `INSTANCE_CHAT`-Addon-Sync darf nach dem Verlassen der Instanzgruppe nicht mehr an Blizzard gesendet werden und muss als nicht gesendet gemeldet werden.
75. Die M+-Forces-Namensplakettenanzeige muss mit Blizzard-Namensplaketten, Plater und Platynator funktionieren; die Settings-Vorschau muss denselben Renderer nutzen wie die Runtime.
76. Die Roster-Rolle muss bei vorhandener verifizierter Inspect-Spezialisierung aus Blizzards Spezialisierungsrollen-API korrigiert werden; stale Gruppenrollenzuweisungen duerfen die Spec-Rolle nicht dauerhaft ueberstimmen.
77. CurseForge- und WowUp-Pakete muessen denselben Nutzerinhalt enthalten; jede Paket-Ausschlussaenderung muss beide Paketpfade synchron aktualisieren.
78. Eingebaute Soundausgaben laufen standardmaessig ueber `Master`; `soundOutputChannel` akzeptiert nur `Master`/`SFX` und faellt geschlossen auf `Master` zurueck; dieselbe Sounddatei oder derselbe SoundKit wird im selben Kanal und Spam-Scope innerhalb einer Sekunde nicht erneut gestartet.
79. Nach dem SavedVariables-Restore muss `ADDON_LOADED` gespeicherte Anzeige-Settings erneut ueber den echten `ApplyDBSettings`-Callback anwenden.
80. Der Tank-/Heiler-Todesalarm zeigt nur waehrend eines aktiven M+-Runs beim Uebergang lebendig zu tot einmalig eine grosse rote Bildschirmwarnung mit statischer WAV-Ansage; `deDE` nutzt deutsche statische Ogg-Dateien, alle anderen Addon-Sprachen nutzen englische Ogg-Dateien; derselbe DeathWatch-Pfad zaehlt pro Spieler die beobachteten Key-Tode fuer Roster-Marker, Roster-Tooltip, den M+-Totenkopf-Tooltip; Key-Ende und Key-Abbruch loeschen die sichtbaren Death-Counter zusammen mit den M+- und BR-/BL-Timern; der Death-Alert-Master-Gate schaltet die Erkennung und Bildschirmwarnung gemeinsam, waehrend Tank- und Heiler-WAVs eigene Sound-Schalter haben; fehlgeschlagene Tank-/Heiler-WAV-Starts muessen diagnostizierbar sein.
81. Der Ready-Check-Komplett-Klang spielt `BttF_Tinkle.ogg` genau einmal, wenn exakt fuenf gueltige Ready-Check-Teilnehmer im aktiven Ready-Check als bereit markiert sind, und ist per Settings abschaltbar; mit der Option `soundReadyCheckCompleteVoiceEnabled` (Default an, Regel 266) spielt statt `BttF_Tinkle.ogg` die Sprachansage `ReadyCheckComplete.ogg` (`deDE`: `ReadyCheckComplete_deDE.ogg`).
83. (veraltet — ersetzt durch Regel 84) Gesprochene Text-to-Speech-Ansagen ueber `SoundUtils.SpeakTts` und `C_VoiceChat.SpeakText`.
84. Native WoW-Text-to-Speech-Ausgabe ist deaktiviert; Death-, Ready-, Incoming-Summon- und Power-Infusion-Empfangs-Audio laufen ueber statische Dateien aus der Sound-Registry; `deDE` nutzt deutsche statische Ogg-Dateien, alle anderen Addon-Sprachen nutzen englische beziehungsweise unveraenderte Default-Dateien; die Sprache der Ansage folgt der Addon-Sprache (`IsiLiveDB.locale`, ohne gespeicherte Wahl der Client-Locale) und wechselt ohne Reload; englische und deutsche Sprachansagen liegen ab 2026-11-21 als kurze 24-kHz-Mono-Vorbis-Dateien derselben maennlichen Stimme 6 vor.
85. Raid-LFG-Annahmen rendern keine Accepted-Invite-Centerbox und bleiben ausserhalb der M+-Zielpipeline stumm.
86. Sichtbare UI-Elemente mit dynamischen Texten oder wachsender Aktionszahl muessen ein explizites Layoutbudget haben, damit sie nicht in Toolbar, Framegrenzen oder Bildschirmrand laufen.
87. Eingehende Beschwoerungen wiederholen den Incoming-Summon-Sound bei aktiviertem Loop alle 5 Sekunden, solange der Live-Status fuer `player` verifiziert `Pending` bleibt; `deDE` nutzt die deutsche Ansage `Du wirst beschworen.`, alle anderen Addon-Sprachen behalten `Portal.ogg`.
88. Das kompakte vertikale V-Layout zeigt die M+-Leader-Aktionen eng als `RC`, `CD10` und `CD0`, blendet `Share Keys` sowie die Tool-Ueberschriften aus und ordnet die M+Marker in zwei eng stehenden vertikalen Vierer-Spalten an.
89. Power Infusion wird ausserhalb des Raids nur aus verifizierten Aura-Daten erkannt und vom lokal verifizierten PI-Caster an isiLive-Peers nur mit verifiziertem Priester und Empfaenger synchronisiert; wenn der PI-Texthinweis aktiviert ist, zeigen lokale Chatzeilen verifizierten Priester und Empfaenger, die rote Center-Animation erscheint nur beim lokalen Empfaenger, und der separat schaltbare PI-Empfangsklang spielt nur beim lokalen Empfaenger.
90. Die VIP-DK-Seelenernter-, Putrefy-, Pferdeklang- und Ghoul-Reminder-Optionen sind standardmaessig aus, bleiben in den VIP-Settings immer sichtbar und duerfen nur fuer verifizierte lokale Unholy-Death-Knights, eindeutig gefundene Actionbar-Ziele, fest gepflegte SoundFile-IDs oder den gepflegten Ghoul-Reminder-State-Driver wirken.
91. Die VIP-Bloodlust-Debuff-Button-Warnung ist standardmaessig aus und immer in den VIP-Settings sichtbar, darf aber nur fuer verifizierte lokale Bloodlust-Klassen bei verifiziertem Erschoepfungs-/Satt-Debuff und exakt gepflegten Bloodlust-Klassen- oder Pet-Spell-IDs ein rotes Kreuz auf sichtbare Actionbar-Buttons legen.
92. isiLive bleibt ein M+-Tool; verifizierte Non-Challenge-Party-Dungeons duerfen nur einen versteckten Utility-Kontext fuer ausgewaehlte Nicht-Forces-Funktionen aktivieren, ohne M+-Timer-, Forces-, RIO- oder Keylevel-Logik ausserhalb eines echten M+-Runs zu oeffnen.
93. Dauerhafte Polling- und Frame-Update-Schleifen muessen einen expliziten Besitzer haben und ausserhalb ihres verifizierten aktiven Kontexts stoppen.
94. Eingehende isiLive-Syncdaten duerfen nur ueber die vorgesehenen Gruppenkanäle beziehungsweise den expliziten ACK-Whisperpfad verarbeitet werden; nicht-finite Zahlen und vorgetaeuschte Announce-Absender bleiben wirkungslos.
95. Persistierte Zahlen, Frame-Anker und Reload-Mirror-Werte muessen vor Runtime-Nutzung validiert werden und bei nicht-finiten oder ungueltigen Daten geschlossen auf sichere Defaults beziehungsweise unresolved fallen.
96. Combat-Fade darf nur anhand des aktuell persistierten `rosterLayoutMode` entschieden werden und nicht anhand eines veralteten Layoutfelds.
97. Eine aktive Season darf bei Login und Challenge-Map-Updates nur dann aus einem exakten Blizzard-Mapset automatisch gewaehlt werden, wenn ihr Datensatz die automatische Auswahl explizit erlaubt; `midnight_s2` ist dafuer freigegeben und darf erst beim exakten S2-Mapset automatisch aktiv werden.
98. Midnight S2 verwendet die freigegebenen Namen, Kurzcodes und die aufsteigende Map-ID-Reihenfolge; der MDT-Monitor meldet nur strukturell nutzbare Forces-Kandidaten fuer alle acht Dungeons.
99. Midnight S2 darf beim exakten Blizzard-S2-Mapset automatisch oder ueber den manuellen Fallback ohne passende MDT-Forces-DB aktiviert werden; Blizzard-Gesamtfortschritt bleibt sichtbar, waehrend alle MDT-abhaengigen Mob-Anzeigen und DB-Fallbacks bis zu einem exakten Season-Match geschlossen bleiben; das Ablaufdatum `expiresAt` ist nur ein Build-/CI-Gate.
100. Live bestaetigte Dungeonportal-Freischaltungen werden accountweit persistiert; nur explizit als neue Midnight-Dungeons gepflegte Portale duerfen fuer Charaktere unter Stufe 90 einen Stufenhinweis anzeigen, waehrend alte Dungeons keine Stufe-90-Sperre erben.
101. Saisonbezogene Runtime-Aufloesungen fuer Portale, LFG-Activities, Anzeigeinformationen und Portalraum-Belegung werden ausschliesslich aus dem normalisierten Saisonmanifest erzeugt und bleiben bei fehlenden Daten unresolved.
102. Erfolgreiche Blizzard-API-Aufrufe mit als geheim markierten Rueckgabewerten gelten als unverifiziert und muessen geschlossen bleiben; einzige Ausnahme ist die reine Durchreichung an einen Blizzard-Renderer ohne jede Lua-seitige Auswertung.
103. Sync-Sendecooldowns und Payload-Deduplizierung duerfen erst nach einem erfolgreichen Dispatch fortgeschrieben werden.
104. Die Main-UI nutzt das gemeinsame kuehle isiLive-Designsystem: Readycheck und Countdown sind primaere Aktionen, Share Keys, Refresh und Countdown-Abbruch sekundaere Aktionen; Titel-Chrome und Toolbar-Buttons bleiben blau/slate, und alle addon-eigenen Fenster verwenden dasselbe moderne `×`-Schliessen-Control.
105. Portalreihe, BR-/BL-Zeile, M+-Timer und Killtracker bilden ueber gemeinsame semantische Flaechen eine M+-Run-Zone; Center-Notice und Portal-Navigator verwenden dieselbe moderne Notice-Card-Sprache und zeigen nur verifiziert gelieferte Navigator-Zusatztexte.
106. (veraltet — ersetzt durch Regel 107) Die zwischenzeitlich neutrale Statsbox-Sekundaerhierarchie wurde nach User-Feedback wieder verworfen.
107. Die Statsbox nutzt wieder pro Stat ihre feste unterscheidbare Farbe; der sichtbare BETA-Zusatz entfaellt nur aus der Main-UI-Ueberschrift, und die beiden oberen Trenner sowie alle unteren M+-Blockreihen enden jeweils an einer gemeinsamen rechten Kante.
108. Die kompakten V- und H-Layouts verwenden eine ununterbrochene Hauptflaeche ohne zusaetzliche dunkle Innenkarten; ihre Layoutschalter folgen der gemeinsamen blau/slate Designsprache, ohne feste Groessen-, Positions- oder Secure-Vertraege zu veraendern.
109. isiLive laeuft in genau drei zentral aufgeloesten Laufzeitprofilen: `OFF` im Raid und in jeder Gruppe groesser fuenf, `KEY` im mythischen Party-Dungeon (laufender Keystone oder Difficulty-ID 23; in der Saisonpause nach Regel 250 auch Heroisch) und `IDLE` in allem uebrigen. Im `OFF`-Profil werden die Dispatcher-Events bis auf die beiden Aufweck-Events abgemeldet; im `IDLE`-Profil bleiben nur Gruppenanzeige und Gruppensync aktiv. Difficulty-ID 24 (Zeitwanderung) ist kein mythischer Kontext, und die Kanalaufloesung muss die Instanzgruppen-Kategorie auch ohne `LE_PARTY_CATEGORY_*`-Globals numerisch pruefen.
110. (veraltet — zurueckgenommen in 0.9.381) isiLive registriert keinen Handler in Blizzards ESC-Kette. Blizzard ruft die Kette als `securecallfunction(entry.handler)` in einer einzigen Schleife auf: der Aufruf selbst ist isoliert, die Schleife bleibt aber durch den zuvor gelaufenen Handler getaintet. Ein Addon-Handler vor der Stufe `Casting` (4) laesst deshalb Blizzards eigenen `SpellStopCasting()`-Aufruf mit `ADDON_ACTION_FORBIDDEN` scheitern. Die Prioritaetsstufen unterhalb von `AddOn` (8) gehoeren Blizzards eigenen Systemen; ein Addon kann sich dort nicht ohne Schaden einklinken.
111. Sichere ESC-Panel-Buttons (Travel und Mounts) schliessen das `GameMenuFrame` selbst, sobald ihre Aktion ausgeloest wurde: der Hook haengt an `PostClick`, weil die Buttons Kinder des `GameMenuFrame` sind und dessen Verstecken waehrend der laufenden Klickverarbeitung nicht verlaesslich ist. Damit entfaellt der Grund, ESC zu druecken, und der gestartete Cast ueberlebt. Im Kampf-Lockdown unterbleibt das Schliessen (Regel 47).
112. Die persistierte Schema-Version wird vor jeder Migration validiert; unbrauchbare Werte gelten als unversioniert, neuere bleiben unangetastet.

113. (deaktiviert am 2026-09-09) Mockup-Aenderung auf ausdruecklichen Benutzerwunsch vollstaendig zurueckgenommen.

114. (deaktiviert am 2026-09-09) Mockup-Aenderung auf ausdruecklichen Benutzerwunsch vollstaendig zurueckgenommen.

115. (deaktiviert am 2026-09-09) Mockup-Aenderung auf ausdruecklichen Benutzerwunsch vollstaendig zurueckgenommen.

116. Die waehlbare Oberflaechenschrift wirkt nur dort, wo die Clientsprache keine eigene Schrift verlangt: ein Locale-Font-Override und das zeichenbasierte Kyrillisch-Veto haben immer Vorrang vor der Nutzerauswahl. Ein leerer oder unbekannter Schriftschluessel loest zu keiner Schrift auf, sodass die Blizzard-Vorlagenschrift stehen bleibt. Die Auswahl umfasst ausschliesslich mitgelieferte Clientschriften. Ein Wechsel muss bereits bestehende FontStrings erreichen: die Zuweisungen liegen in der Erzeugung gepoolter Zeilen und Labels, ein blosses Neuzeichnen aendert deshalb keine einzige sichtbare Schrift.

117. Das RIO-Delta bleibt nach dem Verlassen der Gruppe sichtbar: die Ghost-Zeilen behalten es genauso wie Name, iLvl und RIO. Die Baseline wird stattdessen beim Bilden einer neuen Gruppe verworfen; eine Reload-Mirror-Wiederherstellung setzt denselben Run fort und behaelt sie.

118. Die Run-Identitaet am Keyende (Map-ID, Level, Zeit, In-Time-Flag) wird aus `C_ChallengeMode.GetChallengeCompletionInfo()` gelesen; `GetCompletionInfo` ist seit Patch 12.0.0 entfernt und darf nur noch als Fallback fuer aeltere Clients aufgerufen werden. Ohne aufgeloeste Run-Identitaet findet keine DPS-Erfassung statt. Ist der Damage-Meter beim Keyende maskiert, bleibt der Run bis zu 10 Minuten fuer eine spaete Erfassung vorgemerkt, die nur die Overall-Session liest und nur bei aufgehobener Addon-Beschraenkung oder lesbar ausserhalb jeder Instanz laeuft; erfasst eine Erfassung den DPS, aber noch keine vollstaendig lesbare Interrupts-Liste, werden die getroffenen Kicks im selben Fenster auf denselben Ausloesern nachgelesen.

119. Ein abgebrochener Key (verlassen, nicht abgeschlossen) zeichnet den DPS-Snapshot trotzdem auf. Die Run-Identitaet dafuer wird beim `CHALLENGE_MODE_START` aus dem laufenden Keystein gemerkt; ein abgeschlossener Key loescht diesen Merker, damit er nie doppelt aufzeichnet. Ein Reset uebernimmt Completion-Daten nur, wenn zuvor `CHALLENGE_MODE_COMPLETED` desselben Runs ohne Daten lief.

120. Eine Completion-Info mit Map-ID oder Stufe `<= 0` (dokumentierte Null-Defaults) gilt nicht als Abschluss; beim Reset zaehlt sie nur, wenn sie zum gemerkten laufenden Key passt.

121. Die Main-UI ist im Kampf geschuetzt: Drag-Start ist dort ein No-op, Schliessen, Skalierung und Positions-Reset werden gependelt und bei `PLAYER_REGEN_ENABLED` nachgezogen.

122. Ein PI-Empfaengername mit `|`, Steuerzeichen oder mehr als 96 Byte verwirft die gesamte PI-Ansage.

123. Das Mark-T/H-Makro schuetzt jedes Namensziel mit `/cleartarget` und `/tm [exists]`; im Kampf wird der geschuetzte Mark-T/H-Button nicht angefasst.

124. Meldet der Client per `UI_ERROR_MESSAGE` exakt den lokalisierten Text `ERR_PET_SPELL_NOPATH`, spielt ausserhalb des Raids sofort die statische Pet-Stuck-Sprachansage (`deDE` deutsch, sonst englisch), hoechstens einmal pro 5 Sekunden und per Settings abschaltbar (Default an).

125. Dekorative UI-Bewegung nutzt die gemeinsamen Bewegungs-Tokens aus `UICommon`; die Option fuer reduzierte Animationen stoppt alle laufenden Uebergaenge sofort und laesst den Death-/PI-Alert ohne Scale-Punch und Einblendung erscheinen.

126. Die M+-Timerbox traegt keine eigene Zeitleiste (die verbrauchte Zeit zeigt der Killtracker-Balken, Regel 208); die noch erreichbare Truhenstufe bleibt voll deckend, die uebrigen werden abgedunkelt, ohne die Geometrie der Run-Zone zu veraendern.

127. Der Killtracker-Balken ist bei offenem Fortschritt ruhig blau und erst bei 100 % gruen, gleitet bei Aenderungen weich auf den neuen Wert (bei reduzierten Animationen sofort) und zeigt Prozentwerte mit dem Dezimaltrennzeichen der gewaehlten isiLive-Sprache.

128. Eine erscheinende Karte blendet ueber die Karten-Bewegung aus Regel 242 ein (bei reduzierten Animationen sofort sichtbar); pro Frame laeuft hoechstens ein Alpha-Uebergang.

129. Offline-Mitglieder und Ghost-Zeilen werden im Roster als ganze Zeile abgedunkelt (Daten 45 %, Name 75 %) und kehren beim Wiederverbinden auf volle Deckkraft zurueck.

130. Aktions-Sperrzustaende, Notice-Kategorien, der Todeszaehler der M+-Timerbox sowie Schloss und Einstellungen in der Titelleiste verwenden gemeinsame Zustandssymbole aus belegten Client-Texturen statt ASCII-Zeichen oder Buchstaben.

131. Die BR-/BL-Icons zeigen einen Cooldown-Swipe aus der verifizierten Gesamtdauer; ein BR ohne Ladung wird entsaettigt; die reservierten Platzhalter `BR: --` und `BL: --` bleiben unveraendert.

132. Die Weltmarker-Buttons zeigen einen kuehlen Hover-Zustand und im Tooltip die vom Client lokalisierten Markernamen.

133. Settings-Checkboxen und die Systemoptionen der Main-UI verwenden einen flachen isiLive-Checkbox-Stil statt der klassischen Template-Grafik.

134. Der Teleport-Button der Center-Notice zeigt waehrend einer Abklingzeit denselben Cooldown-Swipe wie das Portal-Grid; der Status-Text bleibt darueber lesbar.

135. Die ESC-Panel-Buttons zeigen Hover nur ueber den gemeinsamen Sekundaerbutton-Zustand, ohne zusaetzliche weisse Highlight-Ebene.

136. Jede Roster-Zeile traegt links einen 2 Pixel breiten Streifen in Klassenfarbe (grau fuer inaktive Zeilen), und das Hover-Highlight blendet kurz ein.

137. Die Ready-Check-Toenung einer Roster-Zeile blendet bei einem neuen Status ein, und waehrend des 20-Sekunden-Nachhaltefensters zeigt eine schmale Leiste die verbleibende Zeit bis zum Ende der Markierung.

138. Das Hauptfenster blendet beim Oeffnen ausserhalb des Kampfs kurz ein und beim Schliessen aus (`fast`); bei reduzierten Animationen erscheint und verschwindet es sofort.

139. Aendert sich ein angezeigter Statsbox-Wert, blendet seine Zahl kurz ein; der erste Wert und Aenderungen durch Settings bleiben ruhig.

140. Settings-Slider zeigen den gefuellten Anteil links vom Regler, einen etwas breiteren Regler und einen Hover-Zustand.

141. Das Schrift-Dropdown zeigt jede Schrift in ihrer eigenen Schriftart; Texte mit kyrillischen Zeichen behalten die Grundschrift.

142. Farben, die sich je Kanal um hoechstens 0,05 unterscheiden und dieselbe Bedeutung haben, sind ein einziges `UICommon.Colors`-Token; nur ausdruecklich gelistete Designstufen duerfen so nah beieinander liegen.

143. Eine eingehende Gruppeneinladung (`PARTY_INVITE_REQUEST` oder LFG-Status `invited`) spielt ausserhalb des Raids sofort die statische Sprachansage `Gruppeneinladung.` (`deDE`, sonst englisch) und wiederholt sie alle 5 Sekunden, solange die Einladung live offen ist; per Settings abschaltbar (Default an), die Wiederholung wie bei der Beschwoerung separat ueber `soundGroupInviteLoopEnabled` (Default an). Die Gate-Ausnahme fuer versteckte UI und Kampf gilt fuer diese Ansage und die Dungeon-Erkennung aus Regel 213; die uebrige Queue-Verarbeitung bleibt gesperrt.

144. Der Raid-Hard-off aus Regel 11 bleibt Standard. Die Settings-Sektion `Raid` hebt ihn einzeln und standardmaessig aus fuer drei Klanghinweise auf: eingehende Beschwoerung samt 5-Sekunden-Wiederholung, Pet-Stuck-Sprachansage und Leiterwechsel-Ton; der jeweilige Sound-Schalter gilt weiter. Die Sprachansage `Aus der Gruppe entfernt.` bei `ERR_UNINVITE_YOU` spielt in Gruppe und Raid ohne Raid-Opt-in (Default an).

145. Der M+-Killtracker lernt aus eigenen, ab `CHALLENGE_MODE_START` verfolgten und vollstaendig abgeschlossenen Runs je Season, Dungeon und Boss-Killreihenfolge den Enemy-Forces-Stand bei jedem Bosskill und zeigt im aktiven Run als Ziel fuer den naechsten Abschnitt das Minimum der passenden gelernten Werte als Strich im Balken sowie zwischen Pulls die gerundete Abweichung im Pull-Textfeld (Setting `forcesPaceEnabled`, Default an). Ist der Spieler Tank und passt mindestens eine als Tank gelaufene gelernte Route, zaehlen nur diese. Solange keine gelernte Route passt, gelten mitgelieferte Startwerte (Warcraft-Logs-Mediane getimter +12- bis +18-Keys, `data/isiLive_forces_seed.lua`); der letzte Abschnitt zielt immer auf 100 %, und weitere kommende Abschnitte erscheinen als gedimmte Striche. Enemy Forces ist das gesperrte beziehungsweise einzige gewichtete Kriterium, nie ein Boss-Fortschrittsbalken; ein abgeschlossenes Forces-Kriterium gilt als 100 %. Secret- oder unlesbare Daten, eine unaufgeloeste Season und beschaedigte gespeicherte Routen fuehren fail-closed zu keinem Lernen und keiner Anzeige.

146. Spieler-`UNIT_AURA`-Payloads, die einen Sated-Rescan verlangen, und `SPELL_UPDATE_CHARGES` loesen nie synchron einen CD-Tracker-Durchlauf aus, sondern teilen sich genau einen nachlaufenden Durchlauf pro 0,1-Sekunden-Fenster; ein CD-Tracker-Durchlauf loest das Laufzeitprofil hoechstens einmal auf.

147. Eine Sync-Nachricht, die im Roster ausschliesslich Kick-Felder aendert, aktualisiert nur die Kicks-Spalte und loest weder einen vollstaendigen Roster-Render noch einen Reload-Mirror-Save, ein Statuszeilen- oder ein Teleport-Button-Update aus; das eigene KICK-Echo veraendert den lokalen Kick-Zustand nicht.

148. Mob-Nameplate-Overlays werden ueber einen Pool wiederverwendet statt pro Nameplate-Zyklus neu erzeugt; ein Refresh-Durchlauf liest Challenge-Status, Forces-DB, aktive Map und Rest-Prozent hoechstens einmal und verankert ein Overlay nur neu, wenn sich Ankerziel oder Darstellung geaendert haben.

149. `UNIT_AURA` und `UNIT_HEALTH` werden nur fuer `player` und `party1` bis `party4` zugestellt (Unit-gefilterte Registrierung ueber Dispatcher- und Hilfs-Frames); das Event-Gate prueft seine Erlaubnis-Tabellen vor Kampf- und Sichtbarkeitsabfrage, und DeathWatch ueberspringt die Unit-Abfragen fuer lebende Units, solange kein Tod gespeichert ist.

150. Der Killtracker-Refresh-Ticker liest im Key weiterhin alle 0,5 Sekunden Live-Daten (Regel 60), benachrichtigt die UI aber nur, wenn sich ein angezeigter Wert oder die Forces-Pace-Revision geaendert hat; die Forces-DB wird pro Run und Season einmal aufgeloest, und die Kill-Zeile liest Todeszahl und Keylevel ohne Kopien.

151. Ein Roster-Render schreibt die Secure-Attribute eines Rollen-Buttons nur, wenn sich das Makro gegenueber dem zuletzt geschriebenen geaendert hat; Klassenfarben-Markup, Sortier-Comparator, Schriftaufloesung und Namens-Normalisierung der Stats werden nicht mehr pro Zeile und Render neu erzeugt.

152. Bei ausgeblendeter Main-UI rendert das Roster-Panel nicht, sondern markiert sich als veraltet; das `OnShow` des Hauptfensters holt den Render einmal nach, bevor das Fenster gezeichnet wird. Lesbare Texte setzen Schrift und Text nur, wenn sie sich vom aktuellen Zustand des FontStrings unterscheiden.

153. Der eigene Kick-Tracker loest Basis-Cooldown und Talent-Reduktion einmal pro Spell- oder Talentwechsel auf und behaelt die talentierte Abklingzeit fuer jeden weiteren Kick; ein Spec ohne Interrupt wird nicht bei jedem Cast neu aufgeloest, und der Kick-Poll schreibt den eigenen Zustand nur bei Aenderung, nach Entfernung oder spaetestens alle zehn Sekunden.

154. Key-Ende und Kampfende loesen keine doppelten Roster-Refreshes aus: nach dem Key-Ende laeuft pro Run nur ein verzoegerter Refresh mit Retries und kein Follow-up-Refresh, ein Auto-Open beim Key-Ende ersetzt die zweite Roster-Kette, ein nach dem Kampf nachgeholtes Einblenden ersetzt das Post-Combat-`updateUI`, und `PLAYER_REGEN_ENABLED` holt die Season-Auswertung nur nach, solange sie aussteht.

155. Addon-Nachrichten mit fremdem Praefix werden vor Raid-Pruefung und Spielernamen-Aufloesung verworfen; Sync-Spielerschluessel werden je aufgeloestem Name-Realm-Paar zwischengespeichert, und Sync-, Roster- und Teleport-Traces bauen weder Argumente noch Closures, solange ihre Log-Stufe aus ist.

156. Die VIP-DK-Warnung verwendet je Aktionsbutton ein einziges Overlay fuer die ganze Sitzung, statt bei jeder Warnung neue Frames zu erzeugen.

157. Der Keystone-Taschenscan-Fallback wird bis zur naechsten Owned-Key-Aktualisierung zwischengespeichert, eigene Status-Snapshots werden ohne Sync-Kanal nicht gebaut, und Hintergrund-Snapshots senden nur geaenderte Werte.

158. In einem bereits laufenden Raid verarbeitet `GROUP_ROSTER_UPDATE` nur noch Roster-Ausblendung und Leader-Watch; die Uebergaenge in den Raid und aus ihm laufen vollstaendig.

159. Der Peer-State-Fan-out antwortet auf jedes HELLO eines bisher unbekannten Peers (ohne fruehere HELLO- oder ACK-Nachricht; reine Datenpakete vor dem HELLO zaehlen nicht), aber hoechstens einmal je zehn Sekunden auf HELLOs bekannter Peers und nicht auf ein REQSYNC innerhalb von drei Sekunden nach dem letzten Fan-out; LibKeystone-Anfragen werden hoechstens einmal je zwei Sekunden beantwortet.

160. Das ESC-Mount-Panel liest das Mount-Journal je Aktualisierung in einem einzigen Durchlauf ohne Zwischentabellen, und `LFG_LIST_SEARCH_RESULT_UPDATED` mit numerischer Result-ID endet ohne Capture, Log und Challenge-Pruefung.

161. Der M0-Run aus Regel 92 erreicht den Runtime-State ueber das echte Event-Handler-Wiring, und die BR-/Bloodlust-Ansage loest ihren Key-Kontext nach jedem Zonen- oder Difficulty-Wechsel neu auf.

162. Jedes Event der Hidden-Allowlist in `ConfigBuilders.BuildGateOpts` ist in der Bootstrap-Event-Registry als `hidden = true` eingetragen; die Registry beschreibt das tatsaechliche Gate.

163. Gefittete Flat-Button-Labels kehren nach einem langen Label unter einem Locale- oder eigenen Font auf ihre Basis-Schriftgroesse zurueck; ein Font-Wechsel aktualisiert nur den Font-Pfad der Basis.

164. Wiederkehrende Anzeige-Ticks schreiben nur Geaendertes: die Center-Notice faerbt ihren Text pro Frame nur beim Blinken, der Notice-Teleportknopf setzt seinen Statustext nur bei neuem Wert, und die Stats-Box empfaengt `UNIT_STATS` nur fuer den Spieler.

165. Das HELLO-ACK respektiert die Sync-Einstellung und laeuft ueber denselben gedrosselten Versandweg wie alle anderen isiLive-Nachrichten.

166. Routine-Aktualisierungen der Teleport-Buttons bei geschlossenem Hauptfenster werden bis zum naechsten Oeffnen aufgeschoben; Queue- und Invite-Hervorhebungen laufen sofort.

167. Der Post-Run-Refresh nach Key-Ende behaelt bekannte isiLive-Peers und ihre Sync-Daten; nur der manuelle Refresh und das Aufloesen der Gruppe setzen den Sync-Zustand vollstaendig zurueck.

168. Leerlauf kostet keine Frame- oder Ticker-Arbeit: Die Inspect-Schleife laeuft nur bei offener Inspect-Arbeit, die Systemoption-Haken folgen `CVAR_UPDATE` statt eines Tickers, die Fenstergroesse wird nur bei Aenderung gesetzt, der Teleport-Puls pausiert verdeckt und der Todesalarm-Frame entsteht beim Key-Start statt beim ersten Tod.

169. Settings-Inhalt und Simulations-Tablet entstehen erst beim ersten Oeffnen; das Konfigurationsfenster und die Blizzard-Stub-Kategorie werden weiterhin beim Laden angelegt.
170. Der Fehlerlog-Hook erzeugt fuer Fehler fremder Addons keine Closure pro Fehler; Capture-Rumpf und Stack-Probe laufen als feste Funktionen unter `pcall`.
171. Die Gruppenlogik erkennt einen Raid mit derselben Definition wie Fenster-Sperre und Laufzeitprofil (`IsInRaid()` oder mehr als fuenf Mitglieder); ein auf fuenf oder weniger geschrumpfter Raid bleibt Raid, und die Wiederoeffnung nach Regel 11 greift erst beim echten Verlassen.
172. Manueller Refresh und Post-Run-Refresh verwerfen den zwischengespeicherten Keystone-Taschenscan vor dem Lesen des eigenen Keys.
173. Der verzoegerte Post-Run-Refresh unterliegt nicht der Klick-Entprellung des Refreshs; ein Re-Sync-Klick kurz nach Key-Ende blockiert ihn nicht mehr.
174. Ein Roster-Render unter Kampfsperre hinterlaesst eine Veraltet-Markierung, damit die dabei ausgelassenen Secure-Makros der Rollen-Buttons beim naechsten Render ausserhalb des Kampfes oder beim naechsten Einblenden neu geschrieben werden.
175. Das `IDLE`-Profil schliesst genau die an das volle Profil gebundenen Funktionen; Funktionen ohne Profil-Gate wie Power Infusion, die Bloodlust-Button-Warnung und der Portal-Navigator laufen auch in `IDLE`.
176. Ein REQSYNC eines bekannten Peers, dessen Beitritts- oder Reload-HELLO nach dem letzten Fan-out im Known-Peer-Fenster verworfen wurde und der seit diesem Fan-out vorher nichts gesendet hatte, wird trotz des Drei-Sekunden-Fensters beantwortet.
177. Warten in der Inspect-Retry-Queue nur noch zurueckgestellte Retries, haengt sich die Inspect-Schleife ab; ein einmaliger Timer haengt sie zum fruehesten Retry-Zeitpunkt wieder ein.
178. Der Prozentwert aus `C_ScenarioInfo.GetUnitCriteriaProgressValues` wird im Nameplate-Overlay ohne jede Pruefung, auch ohne `~= nil`, an `BuildText` durchgereicht.
179. Die Slash-Befehle lesen das Settings-Panel bei jedem Aufruf aus dem Factory-Kontext; `/isilive settings` oeffnet das Konfigurationsfenster (Regel 237) und `/isilive resetui` erreicht das Settings-Panel, obwohl das Panel erst nach dem Slash-Kontext entsteht.

195. Die optionale Seelenernter-Warnung gilt sieben Sekunden nach dem DT-Cast und in den letzten sieben Sekunden vor der naechsten DT-Bereitschaft; Putrefy behaelt sein getrenntes 15-Sekunden-Fenster.

196. Alle vier DK-VIP-Hilfen werden in isiLive erhalten, aber zugunsten von isiBlightfallTracker deaktiviert.

197. Re-Sync ist ein kleiner Icon-Button in der Titelleiste zwischen V und Einstellungen, sichtbar nur in M und M+; dort ruecken M+/H/V einen Platz nach links.

198. Nach einem Reload im laufenden Key stellt der M+-Timer seinen Zustand ausschliesslich aus lesbaren Live-APIs wieder her; ein bereits beendeter oder zurueckgesetzter Run bleibt geloescht.

199. Mark-T/H zielt per `/targetexact` auf den vollen Charakternamen und springt je Block per `/targetlasttarget` sofort zum eigenen Ziel zurueck; ein Wechsel auf V oder H im Kampf macht den Secure-Button bis zum Kampfende unsichtbar und unklickbar.

200. Der Testmodus startet im Kampf nicht und endet bei Kampfbeginn (`PLAYER_REGEN_DISABLED`), ohne die Main-UI zu schliessen.

201. Die LFG-Ansichts-Hooks registrieren ihre Events einmalig statisch im Main Chunk; `HookSearchPanel` und der Blizzard_LFGList-Ladepfad registrieren keine Events.

202. Wechselt ein Mitspieler Spec oder Rolle, wird nur er neu inspiziert; die Rolle seiner inspizierten Spec hat Vorrang vor der zugewiesenen Gruppenrolle, auch nach jedem Roster-Neuaufbau.

203. Die Statsbox misst ihre Spalten an der vollen Textbreite und bricht keine Zeile um; Werte wie eine Meisterschaft ueber 100 % verbreitern die Box, statt abgeschnitten zu werden oder zu verrutschen.

204. Die PGF-Leiterbestleistung erhaelt daneben den eigenen Saison-Bestwert desselben eindeutig aufgeloesten Dungeons.

205. Die eigene Dungeon-Bestleistung ersetzt die PGF-Leiterstufe und bleibt ohne PGF oder bei deaktivierter PGF-Wertungsanzeige sichtbar.

206. Passt ein Rostername samt Markern nicht in die Namensspalte, wird der Name gekuerzt; Leiter-, Sync-, Bonus- und Todesmarker bleiben sichtbar statt in "..." zu verschwinden.

207. Die Karte "Einladung angenommen" zeigt unter "Leiter" (ohne Leiter unter "Dungeon") eine Zeile "Navigation" mit der Zone des Ziel-Dungeons ohne Koordinaten und, wenn der Saison-Portalraum ein Portal dorthin hat, darunter den lokalisierten Satz "Nutze das Portal in der <Portalraum>"; die Karte waechst mit der zweiten Zeile, ohne aufgeloeste Daten entfaellt die Zeile.

208. Der M+-Killtracker zeigt im aktiven Key rechts auf dem Balken eine Zeit-Abweichung: Ab 5 % Fortschritt und 60 Sekunden die Abweichung der prognostizierten Endzeit vom Zeitlimit (`-m:ss` gruen = im Limit, `+m:ss` rot = darueber). Gibt es fuer Season, Dungeon und Keystufe einen eigenen getimten Referenz-Run, ist die Prognose dessen Laufzeit plus der Abstand zu ihm beim selben Fortschritt; ein Abstand zu einem Run, der das Limit deutlich unterboten hat, ist also noch nicht rot. Die Prognose ist der Median aus bis zu drei Schaetzungen: gesamter Run, Tempo der letzten 240 Sekunden und Zeitkurve des Dungeons. Fortschritt ist halb Enemy Forces, halb getoetete Bosse. Referenz ist je Keystufe der langsamste getimte Run, weil er das Mindesttempo ist, das noch gereicht hat. Waehrend eines Kampfs im Key bewegt sich die Abweichung nur bei Kills, im Kill-Prozent-Tempo von vor dem Pull, und bleibt zwischen zwei Kills stehen (Setting `timePaceEnabled`, Default an).

209. Im aktiven M+-Key zeigt isiLive waehrend eines Kampfes fuer das aktuelle Ziel eine geschaetzte Restlebensdauer (Time to Kill) an der Ziel-Nameplate und rechts in der Zeile unter dem Killtracker-Balken (Setting `ttkEnabled`, Default an). Die Schaetzung `t * p / (1 - p) - d` (t = Sekunden vom Uhrstart bis zum letzten Treffer, d = Sekunden seit dem letzten Treffer, p = Lebensanteil) laeuft vollstaendig ueber eine Blizzard-Curve; isiLive liest, vergleicht oder verrechnet den Secret-Lebenswert nie.

210. Ist der Teleport-Button der Center-Notice groesser als 64 px (natives Format des Zauber-Icons), zeigt er statt des Teleport-Icons das Dungeonjournal-Bild des Ziel-Dungeons (`EJ_GetInstanceInfo`: zuerst das Lore-Bild, sonst das Dungeon-Button-Bild), als zentriertes Quadrat zugeschnitten; kleinere Buttons und Dungeons ohne Journal-Bild behalten das Zauber-Icon. Klick, Cooldown-Swipe und Status-Text bleiben unveraendert.

211. Das Pace-/TTK-Audit verhindert spaeter erfundene Forces-Checkpoints, kumuliert kleine Zeit-Tempo-Samples und sichert TTK-Wiederanlauf, Settings, Raid-Hard-off und die dauerhafte Schriftvergroesserung.

212. Das Folgeaudit sichert Sync-Enum-Ergebnisse und leere Payload-Felder, Ghost-Keybesitzer, partielle Inspect-Antworten sowie verifiziertes TTK-Leben und Kampfende ab; die Regelvalidierung verlangt Detailbloecke fuer nummerierte Uebersichtseintraege.

213. Ein angenommener LFG-Invite behaelt seinen Ziel-Dungeon ueber den Gruppenbeitritt: Ein Leiterwechsel auf den Listing-Leiter ist keine Uebergabe, Absagen paralleler Bewerbungen loeschen das Ziel nicht, und Invite sowie Annahme werden auch im Kampf und bei versteckter Main-UI erkannt.

214. Ein `/reload`, Logout oder Absturz waehrend der Demo-Vorschau veraendert keine Benutzereinstellung: Die Demo legt die vorherigen Werte zusaetzlich in der DB ab, und `ADDON_LOADED` spielt einen liegengebliebenen Snapshot vor Schema-Pruefung und `ApplyDBSettings` zurueck.

215. Betritt der Spieler in einer Gruppe einen Dungeon der aktiven M+-Saison auf Mythisch-Schwierigkeit, solange kein Key laeuft, zeigt eine Karte sein aktives Talent-Loadout und seine Beutespezialisierung ohne Bewertung; jedes gespeicherte Loadout und jede Beutespezialisierung ist per Klick waehlbar (nur ausserhalb des Kampfes); das aktive Loadout und die aktive Beutespezialisierung sind in jedem Design mit goldenem Rahmen und goldener Schrift hervorgehoben, auch gesperrt im Kampf. `OK` schliesst die Karte. Welches Loadout das richtige ist, entscheidet der Spieler: isiLive prueft keine einzelnen Talentpunkte. Das Merken eines Soll-Stands pro Dungeon und Spec samt Vergleich (gruene Chatzeile bei voller Uebereinstimmung, Haken/Kreuz pro Teil) ist vorerst abgeschaltet (`REMEMBER_TARGETS_DEFAULT = false`); bereits gespeicherte Ziele bleiben in `IsiLiveDB.loadoutCheck` unangetastet. Die Einladungskarte zeigt denselben Ist-Stand in einer Zeile `Loadout:` mit beiden Zusammenfassungen (Talente mit dem Loadout-Namen in Gold, Beute) nebeneinander; weicht eines ab, liegt die Zeile auf dem Warnstreifen. Ein Loadout-Wechsel, dessen Commit noch laeuft (`LoadConfig` = LoadInProgress), gilt erst nach `TRAIT_CONFIG_UPDATED` als ausgewaehlt, auch wenn das Ereignis schon waehrend `LoadConfig` eintrifft; `CONFIG_COMMIT_FAILED` meldet den Abbruch im Chat, ohne Ereignis gilt der Wechsel nach 10 s als erfolgt. Waehrend des Wechsels sind Talent-Buttons und `OK` gesperrt (Setting `loadoutCheckEnabled`, Default an; Abschalten schliesst die offene Karte sofort). Jeder Schritt (Eintritt, Wechsel, Commit-Ergebnis samt Quelle, `OK`) steht als `[LOADOUT]`-Zeile im Runtime-Log.

216. Bei ausgeschalteter Sync-Einstellung beantwortet der Client eingehende Anfragen automatisch weder per Addon-Nachricht noch im Gruppenchat; manuelles Teilen per Button bleibt moeglich und die lokale Button-Sperre bleibt aktiv.

217. Ein Sync-Paket ohne Timestamp bewegt die Wasserstandsmarke eines Peers nie und gilt in Empfangsreihenfolge, auch nach einem gestempelten Loeschen; identische Daten behalten Stempel und Quelle, nur aeltere gestempelte Pakete werden verworfen, gleich alte gelten in Empfangsreihenfolge, und Self-Echos von `KEY` laufen nicht durch dieses Gate.

220. Die Inspect-Warteschlangen halten pro Mitglied hoechstens einen ausstehenden Vorgang ueber Queue, Retry und laufendes Inspect; ein Retry gehoert ueber die GUID zum Mitglied, nicht zum Unit-Token, und endet, sobald der Token frei ist.

221. Die Stats-Migration wartet auf eine vollstaendige eigene Identitaet und die Datenbank: Legacy-Laeufe bleiben bis dahin erhalten, ein zwischenzeitlich erfasster Lauf erreicht danach den Charakter-Schluessel, und ein Name ohne Realm ist keine Identitaet.

222. Kehrt die Gruppe im laufenden Key aus dem Raid zur Party zurueck, wird die eigene Roster-Zeile zusammen mit den Mitgliedern wiederhergestellt und der Client meldet sich mit Hello und Snapshot neu an; normale Mitgliederwechsel erhalten die vorhandenen Daten, eine unveraenderte Gruppe wird nicht neu aufgebaut, ein unlesbarer Name oder Platzhalter ersetzt keine Zeile, und ein unlesbarer Map-Read beendet den Key nicht.

229. Der Reload-Mirror traegt die echte Serverzeit des Speicherns: Ein undatierter oder ueber eine Stunde alter Mirror wird verworfen statt wiederhergestellt, und ein unlesbarer Name loescht den letzten guten Mirror nicht.

230. Beim Roster-Update sendet der Client sein Hello vor dem Key-Snapshot, damit Empfaenger ihn noch als unbekannten Peer beantworten.
234. Der Groessen-Griff unten rechts am Hauptfenster aendert nur `db.uiScale`: Ziehen skaliert live bei fester oberer linker Ecke, Loslassen rundet auf 0,05 und speichert einmal, Doppelklick setzt 1,0; bei Fenstersperre ist er aus, im Kampf startet kein Ziehen und ein laufendes endet bei `PLAYER_REGEN_DISABLED`.

235. Nach einem Key in einem Dungeon der aktiven Saison bekommt der Gruppenleiter draussen bis zu einer Stunde einen Instanz-Reset-Button bei den Leiter-Buttons; erst die Erfolgsmeldung des Clients loescht die Vormerkung.

236. Nach dem eigenen Interrupt wartet isiLive ein kurzes Fenster auf irgendeine gegnerische Unterbrechung; kommt keine, zeigt es bei `missedKickAlertEnabled` im Kampf einen kurzen roten Hinweis "Kick ins Leere" und optional einen Sound. Nur der Zeitpunkt des Events zaehlt, `interruptedBy` wird nie verglichen; eine Unterbrechung aus einem frueheren Frame als der eigene Cast macht den Kick zu spaet und damit verfehlt.
237. isiLive hat ein eigenes, verschiebbares Konfigurationsfenster statt des Blizzard-Settings-Canvas; Blizzards Settings-Kategorie ist ein per Suche auffindbarer Stub, dessen Button das Fenster oeffnet. Jeder Oeffnungsweg laeuft ueber `OpenConfig`, ESC schliesst das Fenster, die Position bleibt gespeichert, und das Fenster oeffnet auch im Kampf.
238. Nach einem Key zeigt die Kick-Spalte die Kicks des Runs: getroffene Kicks aus der Interrupts-Session des Damage-Meters fuer jedes Mitglied, bei isiLive-Nutzern zusaetzlich die eigenen Kick-Casts als `Casts/Getroffen` (z. B. `37/32`); waehrend eines laufenden Keys bleibt der Kick-Cooldown.
239. Der Probe-Modus (`/isilive probe`, Einstellung `probeLogEnabled`, Pattern B) schreibt nur lesende Ingame-API-Pruefungen als `[PROBE] event=...`-Zeilen ins Laufzeit-Log, mit Budget pro Key, ohne Chat-Ausgabe und ohne Kosten im ausgeschalteten Zustand; Secret Values werden nie umgewandelt, sondern nur als `secret` gezaehlt; `/isilive probe report` fasst die Zeilen je Frage zu einem Urteil zusammen. Der Probe-Modus ist ein Admin-Werkzeug: jedes Laden (Reload, Relog) setzt ihn auf aus, er wird pro Sitzung von Hand eingeschaltet; eingeschaltet schaltet er das Laufzeit-Log mit ein und vergroessert den Ring auf 4000 Eintraege; ein `CHALLENGE_MODE_RESET` ohne laufenden Key (feuert vor jedem Key-Start) ist kein Key-Ende.
240. isiLive zaehlt im laufenden Key die eigenen verfehlten Kicks (Urteil aus Regel 236, auch bei ausgeschaltetem Alarm) und zeigt sie nach dem Key im Roster-Tooltip neben gewirkten und getroffenen Kicks (`37 gewirkt, 32 getroffen, 5 verfehlt`), fuer die eigene Zeile und fuer isiLive-Peers ueber das `KM`-Suffix des `DPS`-Pakets; die Kick-Spalte bleibt unveraendert.
241. Das Konfigurationsfenster hat im Titelband ein Suchfeld: Es filtert die Optionen nach Label, Beschreibung, Abschnitt und englischen Stichwoertern (alle Woerter muessen passen, Gross-/Kleinschreibung und Akzente egal), zeigt nur Treffer mit ihrer Abschnittsueberschrift und schliesst die Luecken; ein leeres Feld stellt das urspruengliche Layout exakt wieder her, ESC leert zuerst die Suche und schliesst danach das Fenster, Schliessen leert die Suche.
242. Alle isiLive-Karten (Center-Notice, Portal-Navigator, Talent-/Beute-Check) sind Abschnitte eines Karten-Stapels in der Bildmitte, der wie eine Karte wirkt (ein Rahmen, ein Kopf, ein `×`, eine Breite von 480 px, deckende Flaeche, Haarlinien zwischen den Abschnitten, Reihenfolge nach Prioritaet und Erscheinen, gleiche Art ersetzt in place, Ziehen bewegt den ganzen Stapel); Karten und Fenster erscheinen und verschwinden ueber `UICommon.ShowAnimated`/`HideAnimated` (unterbrechbar, Maus sofort aus, im Kampf bei geschuetzten Frames nur Alpha).
243. Das Hauptfenster ist ein Element von Blizzards Bearbeitungsmodus (eingebettete LibEditMode, Name `isiLive`, Setting `editModeIntegration`, Pattern A): Der Bearbeitungsmodus zeigt es auch ohne Gruppe und im Raid als Platzhalter und schliesst es danach wieder, Ziehen dort gilt trotz Fenstersperre, der Einstell-Dialog bietet Layout, Skalierung, Hintergrund, Sperre und Positions-Reset; jedes Bearbeitungsmodus-Layout behaelt eigene Position, Skalierung und Layout, im Kampf wartet ein Layoutwechsel bis zum Kampfende. Solange Regel 249 das Layout sperrt, ist die Layoutwahl im Dialog deaktiviert.
244. Mit `aggroAlertEnabled` (Pattern B) zeigt isiLive Nicht-Tanks im laufenden Key einen kurzen `AGGRO`-Kurzalarm (optional mit Ton `aggroAlertSound`, Pattern B), wenn `UnitThreatSituation("player")` mindestens eine halbe Sekunde lang 2 oder 3 meldet; hoechstens einmal pro Pull, nie im Raid, nie fuer eine Tank-Spezialisierung, nicht solange der Gruppen-Tank tot ist, und nie ueber einem Tod- oder PI-Alarm.
245. Waehrend eines Keys zeigt der Roster-Tooltip mit `liveRunKicksEnabled` (Pattern A) die getroffenen Kicks jedes Mitglieds im laufenden Key (`Kicks in diesem Key: N getroffen`), gelesen aus der Interrupts-Overall-Session des Damage-Meters bei jedem Pull-Ende und Pull-Start; die Kick-Spalte zeigt im Key weiter den Cooldown.
246. Mit `consumableCheckEnabled` (Pattern B) prueft isiLive beim Betreten eines Dungeons ausserhalb des Kampfs, ausserhalb von Raids und ausserhalb eines laufenden Keys das eigene Waffenoel und die Flask (Essen und Augment-Rune vorbereitet, aber abgeschaltet) und zeigt im Kartenstapel 25 Sekunden lang eine Karte, wenn etwas fehlt oder in weniger als 40 Minuten auslaeuft; maskierte Werte zaehlen nie als fehlend.
247. Mit `versionNoticeEnabled` (Pattern A) meldet isiLive einmal pro Sitzung und Version im Chat, wenn ein Gruppenmitglied (HELLO/ACK) oder ein Gildenmitglied (Gilden-Ping `VER:<version>`) eine neuere isiLive-Version nutzt; der Gilden-Ping geht einmal nach dem Login raus, aeltere Gilden-Pings werden zufaellig verzoegert beantwortet, es sei denn, ein anderer Client mit gleicher oder neuerer Version antwortet zuerst.
248. Mit `runFocusEnabled` (Pattern B) zeigt das M+-Layout waehrend eines Keys nur die Run-Zone (CD-Zeile mit Kampfrez, Kampfrausch, M+-Timer und Toden; Killtracker-Zeile); alles andere faehrt animiert weg, sobald der Key-Countdown 5 zeigt (spaetestens beim Start des M+-Timers), je nach `runFocusAnchor` bleibt der untere (Standard) oder der obere Fensterrand stehen, und es kommt 4 Sekunden nach einem abgeschlossenen Key, sofort nach einem Reset oder beim Verlassen der Instanz zurueck; im Kampf warten Groesse und Anker bis Kampfende.
249. Das Hauptfenster ist fest auf das Layout M+ gestellt (`RI.LAYOUT_LOCKED_TO_MPLUS`): die Modusbuttons M+/H/V erscheinen nicht, gespeicherte V-/H-/M-Werte wirken als M+, die Layoutwahl in den Einstellungen und im Bearbeitungsmodus-Dialog ist gesperrt; der Code der anderen Layouts bleibt und kehrt mit dem Flag zurueck.
250. isiLive leitet aus Blizzards Challenge-Map-Liste einen Saisonzustand ab (`unknown`; `active` bei exaktem, bereitem Satz; `offseason` bei leerer Liste nach `CHALLENGE_MODE_MAPS_UPDATE`; `unrecognized` bei einem Satz, den keine konfigurierte Season kennt): in der Saisonpause meldet isiLive die Pause einmal pro Sitzung im Chat und nennt sie in der Statuszeile, die Dungeon-Karte ist ein ruhiger 30-Sekunden-Hinweis und Heroisch laeuft im vollen Profil; bei unbekannter Season meldet isiLive einmal pro Sitzung im Chat, dass ein Update noetig ist, und Zeit- und Forces-Tempo lernen nicht.
251. `/isilive selftest` prueft fuer den Patch-Tag, ob die Blizzard-APIs, die isiLive liest, noch vorhanden sind und zwei nebenwirkungsfreie Proben (Challenge-Map-Liste, Curve-Objekt) antworten; es listet fehlende APIs und gescheiterte Proben mit dem betroffenen Feature und schliesst mit einer Zusammenfassung, `selftest all` listet jede Pruefung.
252. Eine LFG-Aktivitaet der Kategorie Dungeons (M0, Heroisch, Normal) wird wie eine Mythic+-Aktivitaet ueber ihre Instanz-ID in eine Challenge-Map der aktiven Season aufgeloest; M0- und Heroisch-Gruppen eines Season-Dungeons bekommen so Zieldungeon, Portal-Hervorhebung und Navigation, alle anderen Instanzen und Kategorien bleiben unaufgeloest.
254. `/isilive report` und der Button `Fehlerbericht erstellen` (Einstellungen > Support, letzte Rubrik) packen Fehlerlog und Laufzeit-Log ohne Charakternamen in einen kopierbaren String (`!isiLive:1!` + Base64(Gzip) + `!End:isiLive:1!`) und zeigen ihn mit der Adresse der Bericht-Seite markiert in einem Kopierfenster; nur fuer die Fehlersuche, nichts wird gezaehlt oder aufbewahrt.
255. (veraltet — zurueckgenommen 2026-11-21) Ein Klick auf das Zeit-Pace-Badge postete die Pace-Erwartung in den Gruppenchat; seit 12.0 sperrt Blizzard Addon-Chat im laufenden Key, das Badge ist wieder reine Anzeige.
256. Nach dem Login zeigt isiLive einmalig eine What's-New-Karte (bestehende Center-Notice-Karte) fuer den neuesten Eintrag in `WhatsNew.ENTRIES`; die gesehene ID steht in `IsiLiveDB.whatsNewSeen`, und die Karte kommt erst mit einem neuen Eintrag wieder.
257. Ist das Addon `WagoAnalytics` der Wago App geladen, meldet isiLive beim Login unter seiner `X-Wago-ID` einmal pro Sitzung anonym einen Sitzungszaehler, das aktive Design und ob TTK an ist; ohne das Addon oder die ID passiert nichts, Namen und Lua-Fehler werden nie gemeldet.
258. Jede Event-Registrierung im Produktionscode laeuft ueber `EventUtils.SafeRegisterEvent`/`SafeRegisterUnitEvent`: ein Event, das ein Patch entfernt oder umbenannt hat, wird uebersprungen, alle anderen registrieren weiter, und `/isilive selftest` meldet es als `MISSING event <NAME> - Events`.
259. Liefert Blizzard einen Dungeon-Satz, den keine konfigurierte Season kennt (`unrecognized`), bedient isiLive keine Season: keine Portale, kein Navigator, keine LFG-Zuordnung und keine Forces-DB der vorigen Season; nur Blizzards eigene Namen und Instanz-IDs der neuen Maps werden genutzt, nichts wird geraten.
260. Die generierte Forces-DB fuehrt je Season eine eigene Sektion (`MPlusForcesBySeason`); der Generator schreibt die aktive Season (Pflicht) und die vorbereitete `upcomingSeasonID` (sobald MDT sie vollstaendig liefert), damit die Mobprozente einer vorbereiteten Season ab dem Starttag ohne neuen Release funktionieren.
261. Einmal pro Client-Build laeuft der Selbsttest 20 Sekunden nach dem Login still und schreibt nur bei Problemen eine Chatzeile; zusaetzlich prueft der Selbsttest, ob die mitgelieferten Blizzard-IDs (Portal-Spells, Challenge-Maps und LFG-Activities der bedienten Season, Spell-Manifest, Consumables) im Client noch aufloesen.
262. Ein woechentlicher Patch-Waechter-Workflow (mittwochs 12 Uhr deutscher Zeit) meldet per Issue, wenn die Interface-Nummer eines Test-Clients, der neuer als Live ist, in `isiLive.toc` fehlt, und wenn eine von isiLive genutzte Blizzard-Funktion, ein Event oder ein Enum-Wert auf dem PTR entfernt wurde oder sich inkompatibel aendert; die TOC aendert er nie.
263. Saisonwechsel brechen keine Verhaltenstests: Tests laden ueber den Harness einen eingefrorenen Referenz-Stand der Season-Daten, nur fest gelistete Dateien lesen die echten `data/`-Season-Dateien; die CI prueft jede Season im Simulator (`season_smoke`, inklusive Laufzeit-Umschaltung) und alle 32 Belegungen des Portal-Navigators in allen UI-Sprachen (`navigator_layouts`).
264. Patch- und Erweiterungsdaten stehen nur in `data/`: Interrupt-Spells und -Cooldowns in `data/isiLive_interrupts.lua`, spec-eigene LFG-Boni im Spec-Manifest; der Selbsttest meldet jede Spezialisierung, die der Client kennt und `data/isiLive_specs.lua` fehlt, und `tools/season_doctor.lua` fuehrt alle automatischen Pruefungen einer Season in einem Befehl aus.
265. Der woechentliche Patch-Waechter prueft jede mitgelieferte ID gegen die Spieldaten-Tabellen des neuesten Clients (PTR, wenn neuer als Live) und erkennt eine noch nicht konfigurierte Mythic+-Rotation; dafuer erzeugt er Intake-Zeilen (`candidate`, mit Quelle) und ein Manifest-Geruest, raet aber nie mehrdeutige IDs, Kurzcodes, Reihenfolge oder den Portal-Navigator.
266. Leiterwechsel, Gruppe voll, Ready-Check komplett, Battle-Res benutzt, Bloodlust, Aggro und verfehlter Kick haben je eine Option "Sprache statt Effekt" (Default an, Pattern A): ist sie an, spielt statt des Effekts bzw. SoundKits die Sprachansage aus der Sound-Registry (`deDE` deutsch, sonst englisch), aus spielt der bisherige Effekt; der Hauptschalter jedes Sounds bleibt unveraendert; Sounddateipfade stehen nur in der Sound-Registry, und `tools/check_sound_assets.lua` haelt Registry, `sounds/`, `.gitignore`-Whitelist und `docs/AUDIO_ASSETS.json` deckungsgleich.
267. Mit `defensiveTrackerEnabled` (Pattern C, seit 2026-12-04 Standard an; der Run-Fokus blendet nur Anzeige und Schaetzung aus, Tracker und `DEF`-Sync laufen weiter) liest isiLive im Profil `KEY` die eigenen Defensiv- und External-Cooldowns aus `data/isiLive_defensives.lua` nur vom Live-Client und tauscht sie mit demselben Schalter unter isiLive-Nutzern ueber den Sync-Bucket `DEF` aus; der Stand eines Mitspielers stammt nur aus seinem Sync oder dem eigenen Client, friert bei eigener Chat-Sperre mit sichtbarem Alter ein und laeuft ohne Nachricht nach 60 Sekunden ab; im Raid und ausserhalb des Profils `KEY` ist alles aus.
268. Fuer Mitspieler schaetzt isiLive im Key mit `defensiveTrackerEnabled` (Pattern C, Standard an, bei Run-Fokus aus) Defensives nur fuer die Anzeige: unsichtbare Aura-Container erkennen den Buff-Start secret, der Countdown laeuft mit der Manifest-Abklingzeit nur in Widgets (Fuellbalken, graublaue Sekunden auf dem Symbol), nie in isiLive-Logik; isolierte Ausnahme von den Regeln 23/24 (No-Guess, heute Regel 54).
269. Im laufenden Key ersetzt mit `defensiveTrackerEnabled` eine 78-px-Defensiv-Zelle mit bis zu fuenf Symbolen, die Zahlen auf dem Symbol, die DPS-Spalte (RIO 46 px ohne "(+N)", Kick unveraendert); ausserhalb des Keys bleiben DPS und RIO wie bisher, bei eingeschaltetem Run-Fokus sind Zelle und Schaetzung aus, der `DEF`-Sync laeuft weiter (Benutzerentscheidung 2026-12-04); der Zeilen-Tooltip zeigt alle Defensives mit Quelle und Alter.
270. Die Simulations-Tablet-Aktion C14 `Defensives im Key` zeigt in der Demo ohne Key und Gruppe die Defensiv-Anzeige wie im laufenden Key aus einer eigenen Demo-Quelle: unabhaengig vom Schalter, ohne Setting-, Store- oder Sync-Schreibzugriff, ohne Senden; sie endet mit der Demo und bei echtem Keystart, und die Demo endet beim Dungeon-Eintritt auch ueber das echte Welt-Event und startet auch aus geschlossenem Fenster mit vollem Dummy-Roster.

## Regelbloecke

### RULE-QUEUE-NO-GUESS
- Regelnummer: 1
- Status: aktiv
- Zusammenfassung: Queue-Zielaufloesung darf ohne konkreten map/activity-Kontext niemals raten.
- Erforderliche Tests:
  - Queue does not guess first candidate when no concrete map is available
  - Queue single-struct fallback stays unresolved for ambiguous activityIDs
  - Teleport does not resolve by dungeon name without activityID
  - Teleport does not resolve localized dungeon names without activityID

### RULE-UI-HOTKEY-KAMPF-TOGGLE
- Regelnummer: 2
- Status: aktiv
- Zusammenfassung: Die UI muss per STRG-F9 in allen Nicht-Raid-Zustaenden toggelbar bleiben; im Raid bleibt die Main-UI aus. Wenn Kampf-Lockdown `Show` oder `Hide` blockiert, wird die angeforderte Sichtbarkeit bei `PLAYER_REGEN_ENABLED` deterministisch nachgezogen. Ein Schliessen per Hotkey im Kampf blendet das sichtbare Hauptfenster dabei nur per Alpha aus (Regel 242); ein zweiter Druck im Kampf holt es per Alpha zurueck, und die gependelte Sichtbarkeit folgt dem zuletzt gewuenschten Zustand.
- Erforderliche Tests:
  - UI toggle defers closing frame during combat and applies after regen
  - UI toggle defers opening frame during combat and applies after regen
  - UI main frame fades out on close and a hotkey close in combat only fades

### RULE-QUEUE-NEGATIV-GRUPPE-STABIL
- Regelnummer: 3
- Status: aktiv
- Zusammenfassung: Negative Queue-Folgeevents duerfen ein bereits gruppiertes Ziel nicht unerwartet loeschen.
- Erforderliche Tests:
  - Event handlers keep target on negative updates when group fills to five

### RULE-RIO-DELTA-POSTRUN-AKTIVIERUNG
- Regelnummer: 4
- Status: aktiv
- Zusammenfassung: RIO-Delta darf erst nach erfolgreichem verzoegertem Post-Run-Refresh aktiviert werden.
- Erforderliche Tests:
  - Event handlers enable RIO delta only after delayed post-run refresh
  - Event handlers retry post-run refresh when first delayed attempt is blocked
  - Event handlers keep RIO delta disabled when every post-run refresh fails
  - Event handlers keep RIO delta disabled when the group is gone before the delayed refresh
  - Event handlers defer post-run refresh while raid mode is active and resume after raid exit

### RULE-TELEPORT-KEIN-NAME-GUESSING
- Regelnummer: 5
- Status: aktiv
- Zusammenfassung: Teleport-Ziel darf ohne Activity-Kontext nicht per Name geraten werden.
- Erforderliche Tests:
  - R6 Teleport prefers verified season activity mappings and refreshes portal resolution
  - Teleport does not resolve by dungeon name without activityID
  - Teleport does not resolve localized dungeon names without activityID

### RULE-SYNC-KEY-DEDUP
- Regelnummer: 6
- Status: aktiv
- Zusammenfassung: Identische KEY-Sync-Zustaende duerfen keine unnoetigen Folgeupdates erzeugen.
- Erforderliche Tests:
  - Mplus stress: 10000 real sender key packets converge with one roster update
  - Sync SetPlayerKeyInfo deduplicates identical key updates

### RULE-QUEUE-CAPTURE-PENDING-DEDUP
- Regelnummer: 7
- Status: aktiv
- Zusammenfassung: Queue-Capture darf pending/applied Rauschen nicht als neues Ziel behandeln und muss Doppler ignorieren.
- Erforderliche Tests:
  - Queue capture ignores pending application updates
  - Queue capture deduplicates duplicate apply signatures
  - Queue capture resolves numeric values via search-result info

### RULE-HIGHLIGHT-STRIKTER-MAP-KONTEXT
- Regelnummer: 8
- Status: aktiv
- Zusammenfassung: Highlight-Aufloesung darf nur mit eindeutigem activity/map-Kontext arbeiten und kein Gruppen-freies Fallback nutzen.
- Erforderliche Tests:
  - Highlight joined-key resolver requires activity-based map context
  - Highlight listing resolver requires unique activity map
  - Highlight listing resolver rejects partially unresolved activity maps
  - Highlight queue fallback is disabled while not in group
  - Highlight invite-accepted state survives transient non-group roster updates
  - Highlight invite-accepted state survives late roster false negatives while group members are still present
  - Highlight queue path ignores active challenge map before actual dungeon entry
  - Factory target dungeon clear waits for actual player map entry
  - Factory primary highlight forwards local target map to shared resolver

### RULE-QUEUEFLOW-CHALLENGE-UND-DEDUP
- Regelnummer: 9
- Status: aktiv
- Zusammenfassung: Der aktive Queue-Join-Runtimepfad muss waehrend aktiver Challenge Queue-Events ignorieren und ausserhalb davon Pending-Queue-Infos fuer den Gruppenbeitritts-Announce deterministisch setzen und wieder leeren. Ein informationsloses Queue-Folgeevent ohne verifizierten Gruppennamen darf eine bereits erfasste Pending-Queue-Info nicht loeschen; ein neuer verifizierter Gruppenname ersetzt sie vor dem Gruppenbeitritt deterministisch. Nach bestaetigtem Gruppenbeitritt wird zuerst der bereits erfasste Pending-Kontext angekuendigt und geleert.
- Erforderliche Tests:
  - Factory runtime queue capture ignores queue events while challenge mode is active
  - Factory runtime queue capture stores pending info when not in group
  - Factory runtime queue capture announces immediately when already grouped
  - Factory runtime queue capture preserves verified pending info across informational event noise
  - Factory runtime queue announce prints queue joined message for members and clears pending
  - Factory runtime queue announce clears pending for leaders without printing
  - Architecture queue join callbacks stay wired through runtime setup and controller wiring

### RULE-TELEPORT-SECURE-COMBAT-DEFER
- Regelnummer: 10
- Status: aktiv
- Zusammenfassung: Secure-Button-Updates und Layout-Mutationen an Secure-Buttons duerfen im Kampf nicht direkt ausgefuehrt werden; direkte Main-UI-Sichtbarkeitswechsel werden bei Kampf-Lockdown gependelt und bei `PLAYER_REGEN_ENABLED` angewendet.
- Erforderliche Tests:
  - TAINT: Mark roles layout defers protected mutations and drains the latest mode after combat
  - TestMode exit in combat preserves the entire preview without cleanup callbacks
  - Teleport secure button updates are deferred during combat and applied after regen
  - UI game-menu secure button updates are deferred during combat and applied after regen
  - UI second game-menu hearthstone settings change defers secure attributes during combat
  - UI game-menu hearthstone settings change defers secure attributes during active challenge key
  - Architecture secure button mutation surface is explicitly audited for combat and key safety
  - UI direct SetVisible defers during combat and applies after regen
  - TAINT: M2 roster rerender skips secure tank-helper layout mutations during combat
  - TAINT: Leader button update defers secure ready-check state during combat
  - PLAYER_REGEN_ENABLED applies pending leader button updates

### RULE-GRUPPE-RAID-SICHTBARKEIT
- Regelnummer: 11
- Status: aktiv
- Zusammenfassung: In Raid-Groesse wird die Main-UI sofort ausgeblendet, die Raid-Option wird auf `hide` normalisiert und es laeuft ausser den VIP-Einstellungen weder UI-, Output- noch Hintergrundverarbeitung weiter; sichtbare Hinweise, Chatframe-Ausgaben, Center-Animationen und nicht notwendige Eventverarbeitung muessen im Raid geschlossen bleiben. Wenn die Main-UI direkt vor der Raid-Unterdrueckung sichtbar war, muss sie beim Rueckweg aus dem Raid in Party- oder Solo-Zustand mit `reason = "raid-return"` wieder geoeffnet werden. War sie vor der Raid-Unterdrueckung geschlossen, muss sie beim Rueckweg aus dem Raid geschlossen bleiben. Beim Verlassen einer Kleingruppe bleibt die bisherige Sichtbarkeit standardmaessig erhalten und ehemalige Gruppenmitglieder werden als Geister weiter angezeigt. Nur mit aktivierter Auto-Close-Option darf der Solo-Uebergang die Main-UI ausblenden.
- Erforderliche Tests:
  - TTK raid hard off stops its own frame work and resumes after raid return
  - Mplus stress: queued cooldown bursts stop processing on raid entry
  - Group leave keeps frame state and ghosts former party members
  - Group leave auto-close hides frame when option is enabled
  - Old ghosts are cleared when joining a new group
  - Raid group hides the UI and suppresses background processing
  - Raid return reopens the UI only when it was visible before raid suppression
  - Raid return keeps the UI closed when it was closed before raid suppression
  - Raid disband restores the UI when it was visible before raid suppression
  - UNIT_AURA bails out in raid mode even for player unit
  - Factory raid kick tracker suppresses sync until raid ends and then recovers
  - Frame bridge blocks show requests while raid mode is active
  - Event handlers suppress background processing while raid mode is active
  - Settings panel renders raid behavior as a status note instead of a single-option selector
  - Factory raid behavior resolver defaults to raid off and normalizes legacy values
  - Sync GetAddonSyncChannel returns nil in raid
  - Sync SendShareKeysRequest does not publish in raid

### RULE-LOCALE-SYMMETRIE-FALLBACK
- Regelnummer: 12
- Status: aktiv
- Zusammenfassung: Locale-Tabellen muessen schluesselsymmetrisch sein; Fallback fuer unbekannte Tags bleibt enUS. Die Umwandlung von Locale-Tags in Sprachflaggen-Tags muss tooltip-hotpath-tauglich ueber eine konstante Lookup-Tabelle laufen und darf nicht pro Tooltip-Aufruf die unterstuetzten Sprachen iterieren. Vorbereitete Settings-Locales duerfen nicht unmarkiert auf englische Fallback-Texte zurueckfallen; erlaubt sind nur explizit freigegebene technische Kurzlabels und identische Fachbegriffe. Wo Addon-Code vom WoW-Client gerenderten Text wiedererkennen muss, laeuft der Vergleich ausschliesslich ueber client-lokalisierte Blizzard-Global-Strings; deutsche oder englische Stringliterale sind dafuer verboten, weil sie auf allen uebrigen WoW-Clientsprachen stillschweigend nie greifen (die Addon-UI unterstuetzt seit 2026-10-20 nur noch `enUS`, `deDE`, `frFR`, `ruRU` und `trTR`, der Client kann aber jede Blizzard-Sprache tragen). Format-Platzhalter werden dabei abgeschnitten und nur der Literalpraefix verglichen. Ist der benoetigte Global nicht aufloesbar, gilt fail-closed: die betroffene Erkennung liefert kein Ergebnis, statt auf eine unscharfe Alternativzuordnung auszuweichen. Ruhestein-Toy-Namen in der Settings-Auswahl kommen aus der Blizzard-Item-API (`C_ToyBox.GetToyInfo`, `C_Item.GetItemNameByID`, `GetItemInfo`) nur dann, wenn die Addon-Sprache laut `Languages.IsClientLocale` der Clientsprache entspricht; sonst und bei kaltem Item-Cache (dann mit `RequestLoadItemDataByID`) gilt der verifizierte englische Name aus `data/isiLive_travel_items.lua`. Addon-eigene Texte ueber `UICommon.GetLocalizedText` folgen der Addon-Sprache (`UICommon.ResolveActiveLocale`: `IsiLiveDB.locale`, dann Clientsprache, dann `enUS`), nie allein der Clientsprache; ein Sprachwechsel aktualisiert die Killtracker-Zeile sofort, auch im Demo-Modus. Dungeonnamen und Dungeon-Kuerzel folgen ausschliesslich der Addon-Sprache: `deDE` zeigt die deutschen Manifestnamen und -Kuerzel, jede andere Addon-Sprache die englischen, unabhaengig von der Clientsprache. Der Clientname aus `C_ChallengeMode.GetMapUIInfo` bleibt nur letzter Rueckgriff fuer eine Map ohne Manifestnamen und nur, wenn Addon-Sprache und Clientsprache gleich sind. Ein fehlender Tag bei `Teleport.GetDungeonName` und `Teleport.GetDungeonShortCode` bedeutet Addon-Sprache. Anzeigen speichern die mapID und loesen den Namen beim Lesen auf (Statusziel, Killtracker, Portal-Buttons, Loadout-Karte); die Sperre der Ziel-Chatzeile haengt an der mapID, ein Sprachwechsel ist kein neues Ziel. Zonen- und Portalraum-Namen der Einladungskarte kommen vom Client nur bei gleicher Sprache, sonst aus dem Manifest (Rueckgriff Englisch). Ein Sprachwechsel baut offene Karten sofort neu auf, auch im Demo-Modus: Portal-Navigator (`Relabel`), Mittelkarten ueber `showOptions.rebuild` und `RefreshLocalized`, Loadout-Karte, Roster-Kuerzel. Nur der Client kennt Spec-, Loadout- und Lootspec-Namen sowie Instanznamen ausserhalb der Saison; sie bleiben Clienttext.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-31): zuvor kamen Dungeonnamen fuer Sprachen ohne Manifestnamen aus dem clientlokalisierten `GetMapUIInfo`, wenn der Tag der Clientsprache entsprach (Pflichttests "SeasonData.GetDungeonName uses the client-localized Blizzard name for locales without manifest names" und "SeasonData.GetDungeonName serves unsupported client locales from Blizzard and falls back to English"), ein frFR-Addon auf einem frFR-Client zeigte also franzoesische Namen. Jetzt gilt: deutsche Addon-Sprache deutsch, jede andere Addon-Sprache englisch.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-20): zuvor wurden nur fuer die deutsche Addon-Sprache client-lokalisierte Toy-Namen angezeigt (Pflichttest "Settings hearthstone selector uses client-localized toy names for German addon locale") und fuer alle anderen Addon-Sprachen ausschliesslich der englische Name (Pflichttest "Settings hearthstone selector shows English toy names for non-German addon locales"); ein deutsches Addon auf einem nicht deutschen Client mischte dadurch Clientsprache in die deutsche Auswahl, und franzoesische oder andere Clients bekamen nie ihre Clientnamen.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-20): zuvor "weil sie auf den uebrigen der acht unterstuetzten Clientsprachen stillschweigend nie greifen". Die UI-Sprachen `esES`, `ptBR` und `itIT` wurden auf User-Entscheidung entfernt ("lass uns noch alle sprachen ausser englisch, deutsch, französisch, Russisch und Türkisch entfernen"); Clients und persistierte Addon-Sprachen mit diesen Tags fallen ueber `Languages.ResolveTag` auf `enUS` zurueck. Die Global-String-Pflicht gilt unveraendert fuer alle Clientsprachen.
- Erforderliche Tests:
  - Languages.SUPPORTED lists exactly the five UI languages
  - Removed UI languages resolve to enUS
  - ADDON_LOADED normalizes a persisted removed UI language to enUS
  - Settings language selector lists exactly the five supported languages
  - LFG Augmentation spec text uses the client name on every supported locale and fails closed
  - Settings language refresh reflows existing rows navigation and scroll range without rebuilding
  - All enUS keys exist in deDE locale
  - All deDE keys exist in enUS locale
  - Locale tag resolver returns enUS as default fallback
  - UICommon.GetLocalizedText follows the addon language, not the client locale
  - SeasonData.GetDungeonName returns English for every addon language except German
  - SeasonData.GetDungeonName reads the client name only for a map missing from the manifest
  - SeasonData.GetDungeonName answers unsupported client locales in English
  - Teleport names and short codes without a tag follow the addon language, not the client
  - Dungeon location zone and portal room follow the addon language, not the client
  - Status target chat lock-in survives a language switch of the same map
  - factory split coverage: open invite and raid cards rebuild every addon text in the new language
  - LoadoutCheck open card reads the dungeon name per render
  - factory split coverage: a language switch relabels the open navigator and center cards
  - Locale.LocaleToLanguageTag resolves from static lookup without iterating supported languages
  - Locale tooltip markup caches only known tags per display locale
  - roster_tooltip: key line uses the selected locale format
  - roster_tooltip: missing debug labels render values without format placeholders
  - Settings panel refresh localizes behavior auto and raid notes
  - Locale hearthstone settings strings are localized per supported language
  - Settings hearthstone selector shows English toy names when the addon language differs from the client
  - Settings hearthstone selector uses client toy names when the addon language matches the client
  - Settings hearthstone option builder uses the client toy name for a French addon on a French client
  - German settings stats-box descriptions are localized
  - Settings strings avoid English fallback in prepared locales
  - LI.BuildBonusSuffix localizes class bonuses per locale
  - LI.ApplyGroupBonusTooltipLines resolves the member header on a non-German client
  - LI.ApplyGroupBonusTooltipLines never marks a group title that names a class and spec
  - LI.ApplyGroupBonusTooltipLines writes nothing when no member header global exists
  - LI.UpdateButton hides search-result bonus markers when promotion is offered

### RULE-REFRESH-STATE-GATES
- Regelnummer: 13
- Status: aktiv
- Zusammenfassung: Voll-Refresh laeuft nur in erlaubten Zustaenden und muss bei Stop oder aktivem M+ sauber aussetzen.
- Erforderliche Tests:
  - Refresh RunFullRefresh executes all refresh steps
  - Refresh RunFullRefresh skips when stopped
  - Refresh RunFullRefresh skips during active M+

### RULE-COMMANDS-STATE-ZYKLEN
- Regelnummer: 14
- Status: aktiv
- Zusammenfassung: Slash-Commands muessen die oeffentliche Hilfe und die getrennte Admin-Hilfe stabil ausfuehren. Entfernte Legacy-Commands wie `test`, `pause`, `resume`, `lead`, `stop`, `start` und `lang` duerfen nicht mehr als Spezialbefehle ausgefuehrt werden.
- Erforderliche Tests:
  - Commands help lists only public commands
  - Commands admin input prints admin command list
  - Commands s2d delegates to printSeasonDebug
  - Commands removed legacy commands fall back to public help

### RULE-ROSTER-RIO-DELTA-FORMAT
- Regelnummer: 15
- Status: aktiv
- Zusammenfassung: Roster-RIO-Delta bleibt nicht-negativ und im Prefix-Format, inklusive unit-basiertem Live-Update.
- Erforderliche Tests:
  - Roster display prepends positive RIO delta in parentheses
  - Roster display clamps negative RIO delta to +0
  - Roster display keeps plain RIO text when no baseline delta exists
  - Roster display forwards unit to delta callback and renders live-updated rio

### RULE-EVENT-SYNC-ROSTER-REFRESH
- Regelnummer: 16
- Status: aktiv
- Zusammenfassung: Addon-Sync-Nachrichten muessen rosterrelevante Aenderungen verarbeiten, deduplizieren und refreshen.
- Erforderliche Tests:
  - Mplus stress: 10000 real sender key packets converge with one roster update
  - Mplus stress: 10000 malformed peer packets leave key and roster unresolved
  - Event handlers process addon sync messages and refresh changed roster
  - Event handlers refresh target-dependent UI when addon sync updates exact target only
  - Sync ProcessAddonMessage handles HELLO, REQSYNC, and KEY payloads
  - Sync ProcessAddonMessage stores ACK version as hello info
  - Sync ProcessAddonMessage handles LibKeystone requests and payloads
  - Sync ProcessAddonMessage ignores LibKeystone payloads for kick state
  - Sync ProcessAddonMessage keeps richer isiLive stats when LibKeystone only refreshes rio
  - Sync ProcessAddonMessage parses KICK payloads with no-interrupt state
  - Sync ProcessAddonMessage parses TARGET payload and stores it
  - Sync SetPlayerKeyInfo deduplicates identical key updates
  - KeySync ApplyKnownKeyToRosterEntry preserves synced no-interrupt state
  - KeySync pending forced refresh backfills missing sync fallback fields while inspect is pending

### RULE-LEADER-BUTTONS-SICHTBARKEIT
- Regelnummer: 17
- Status: aktiv
- Zusammenfassung: Die Buttons `Readycheck`, `Countdown10` und `Countdown 0` sind fuer Nicht-Leader deaktiviert und optisch abgedimmt. Der Readycheck-Button muss als Secure-Macro-Button mit `/readycheck` fuer Default-, Links- und Rechtsklick konfiguriert bleiben, Mouse-Up- und Mouse-Down-Klicks registrieren und darf den Secure-Action-OnClick nicht durch einen normalen Lua-Clickhandler ersetzen.
- Erforderliche Tests:
  - Roster panel leader-only buttons disable when player is not leader
  - UICommon action availability keeps locked and cooldown visuals through hover
  - Roster panel ready-check button uses a secure macro action
  - LeaderWatch detects leader gain via PARTY_LEADER_CHANGED
  - LeaderWatch detects leader loss

### RULE-REFRESH-BUTTON-CHALLENGE-SICHTBARKEIT
- Regelnummer: 18
- Status: aktiv
- Zusammenfassung: Voll-Refresh wird waehrend aktivem M+-Run nicht ausgefuehrt.
- Erforderliche Tests:
  - Refresh RunFullRefresh skips during active M+

### RULE-BUTTON-SPAM-GUARD
- Regelnummer: 19
- Status: aktiv
- Zusammenfassung: Die Aktionen `Share Keys` und `Refresh` sind gegen Klick-Spam geschuetzt (Debounce/Rate-Limit).
- Erforderliche Tests:
  - Refresh RunFullRefresh debounces rapid clicks
  - Roster panel share keys button debounces rapid clicks
  - Roster panel share keys button ignores no-op clicks without chat or sync success

### RULE-ROSTER-ZEILENUMBRUCH-VERBOT
- Regelnummer: 20
- Status: aktiv
- Zusammenfassung: In den Gruppenmitglieder-Zeilen ist kein Zeilenumbruch erlaubt.
- Erforderliche Tests:
  - Roster panel rows disable wrapping for all member text columns

### RULE-HIGHLIGHT-NUR-BEI-EINDEUTIGEM-ZIEL
- Regelnummer: 21
- Status: aktiv
- Zusammenfassung: Es gibt kein Dungeon-Portal-Highlight, wenn das Ziel nicht eindeutig aufloesbar ist.
- Erforderliche Tests:
  - Highlight listing resolver requires unique activity map
  - Highlight joined-key resolver requires activity-based map context
  - Highlight queue fallback is disabled while not in group

### RULE-TARGET-DUNGEON-CHAT-DEDUP
- Regelnummer: 22
- Status: aktiv
- Zusammenfassung: Es gibt keinen wiederholten Target-Dungeon-Chatspam; bei identischem erkanntem Ziel reicht eine einmalige Ausgabe. Der resolvergetriebene Announce wartet bis zu drei Sekunden auf die aufgeloeste Keystufe und faellt erst danach auf eine stufenlose Zeile zurueck. Der direkte LFG-Invite-Accept-Announce muss sofort aus demselben verifizierten Accepted-Listing-Payload ausgegeben werden wie die Center Notice, auch wenn `IsInGroup()` im Invite-Accept-Race noch kurz false meldet; spaetere Roster-, Leader- oder Sync-Statusquellen duerfen die bereits akzeptierte Listing-Stufe nicht fuer diese Chatzeile ersetzen. Ein accepted `mapID` darf nicht mit einem veralteten `latestQueueDungeonName` aus einem anderen Queue-/Activity-Kontext kombiniert werden.
- Erforderliche Tests:
  - Status target dungeon chat defers the level-less announce and fires once the level resolves
  - Status target dungeon chat falls back to a level-less announce once the deferred wait elapses
  - Status AnnounceTargetDungeonFromPayload emits exact Blizzard keystone level markup
  - LFGDetect direct-push carries exact Blizzard keystone level markup
  - LFGDetect direct-push uses accepted listing before GROUP_ROSTER_UPDATE when IsInGroup is transient false
  - factory_controllers.status: GetStatusTargetDungeonInfo rejects stale queue name for accepted map
  - LFGDetect GROUP_ROSTER_UPDATE recovery fires target-dungeon-chat callback once

### RULE-UI-STRG-F9-JEDERZEIT
- Regelnummer: 26
- Status: veraltet
- Zusammenfassung: Ersetzt durch Regel 2 (`RULE-UI-HOTKEY-KAMPF-TOGGLE`); der STRG+F9-Toggle und die Kampf-Lockdown-Defer-Logik werden dort verbindlich erzwungen.
- Erforderliche Tests:
  - (siehe Regel 2)

### RULE-UI-SCHLIESSEN-X-ODER-HOTKEY
- Regelnummer: 27
- Status: aktiv
- Zusammenfassung: Das Schliessen der UI ist jederzeit anforderbar, entweder per Klick auf das gemeinsame moderne `×`-Control rechts oben oder per STRG+F9. Alle addon-eigenen Fenster mit sichtbarem Schliessen-Button muessen `UICommon.CreateCloseButton` verwenden: ruhige blau/slate Flaeche und kompakter heller `×`-Text im Defaultzustand, ein zurueckhaltender roter Gefahrzustand nur bei Hover beziehungsweise Press. Blizzard-eigene Fenster und rote Actionbar-Warnkreuze bleiben davon unberuehrt. Ausser im Raidmodus bleibt die UI aus, und falls Kampf-Lockdown das Ausblenden blockiert, wird es bei `PLAYER_REGEN_ENABLED` deterministisch nachgezogen.
- Ersetzte Festlegung (0.9.363, 2026-08-02): zuvor "das schliessen der ui ist jederzeit anforderbar, entweder per klick auf das rote x rechts oben (windows like) oder per STRG+F9". Das rote Windows-artige Schliessen-Icon wurde im Zuge der UI-Modernisierung durch das gemeinsame `×`-Control aus `UICommon.CreateCloseButton` abgeloest; Rot bleibt als Gefahrzustand auf Hover und Press erhalten. Die Hotkey- und Kampf-Lockdown-Festlegungen sind unveraendert.
- Erforderliche Tests:
  - UICommon close button uses compact semantic visual states
  - UI close button hides frame directly
  - UI toggle defers closing frame during combat and applies after regen

### RULE-UI-HIDDEN-SPARFLAMME
- Regelnummer: 28
- Status: aktiv
- Zusammenfassung: waehrend die ui ausgeblendet ist, laeuft der daten-sync (roster/addon-msgs) im hintergrund weiter und darf eventgetrieben ui-zustand vor-rendern; queue-scanning und sonstige dauerhafte polling-last bleiben aus. `LFG_LIST_APPLICATION_STATUS_UPDATED` bleibt hidden fuer Queue- und Invite-Listenverarbeitung blockiert. Eventgetriebene CD-Refreshes duerfen hidden fuer Bloodlust-ready- und Battle-Res-ready-Klanghinweise laufen, ohne den dauerhaften Hidden-CD-Ticker zu aktivieren. Der Kick-Sync fuer isiLive-Gruppenmitglieder bleibt davon ausgenommen und darf weiterlaufen, damit ausgeblendete Clients keine Kick-Nachteile erzeugen. Ein expliziter Refresh-Request darf Hidden-Clients genau eine forciert eventgetriebene Antwort entlocken (alle Sync-Buckets: KEY, STATS, DPS, LOC, TARGET, KICK); gestoppte oder pausierte Runs antworten dabei nicht. Im Raid sind UI und Hintergrund-Sync komplett aus.
- Erforderliche Tests:
  - Mplus stress: five minutes hidden keep kick sync bounded and CD polling stopped
  - Mplus stress: queued cooldown bursts stop processing on raid entry
  - Bootstrap gate allows sync events while frame is hidden if configured
  - Bootstrap gate allows addon sync during combat for in-key BRLUST announces
  - factory composition root: natural in-key spellcast announces BR through runtime gate
  - ConfigBuilders hidden gate keeps LFG status blocked
  - Hidden grouped roster updates keep pre-rendered UI fresh
  - Event handlers pre-render UI for hidden addon sync updates
  - Event handlers process addon sync messages and refresh changed roster
  - Event handlers answer refresh requests while frame is hidden
  - Architecture kick tracker uses lightweight kick-column refresh hooks
  - Sync SendKick encodes no-interrupt state and deduplicates payloads
  - Event handlers send sparse background snapshot on hidden zone changes
  - Event handlers send sparse background snapshot only for player-owned state changes
  - Refresh HandleOwnedKeyRefresh sends force snapshot when key changed
  - Refresh HandleOwnedKeyRefresh sends background snapshot when key unchanged
  - Refresh HandleOwnedKeyRefresh sends force snapshot when post-challenge flag is set
  - KeySync SendOwnBackgroundSnapshot publishes sparse hidden changes without DPS spam
  - KeySync SendIsiLiveHello allows hidden version sync
  - Config builders gate allows sparse local change events while frame is hidden
  - KeySync SendRefreshResponse can answer hidden refresh requests
  - KeySync SendRefreshResponse skips while paused or stopped
  - Bootstrap gate keeps hidden lifecycle triggers for key start/end and summon
  - Bootstrap gate keeps hidden CD refresh triggers for ready sounds
  - Config builders gate allows CD refresh events while frame is hidden
  - INCOMING_SUMMON_CHANGED plays incoming-summon sound for pending player summons
  - INCOMING_SUMMON_CHANGED repeats incoming-summon sound every 5 seconds while pending
  - INCOMING_SUMMON_CHANGED respects disabled incoming-summon sound loop setting
  - INCOMING_SUMMON_CHANGED stops incoming-summon sound loop when setting is disabled during pending
  - INCOMING_SUMMON_CHANGED ignores non-player and non-pending summon updates
  - INCOMING_SUMMON_CHANGED fails closed when pending summon enum is unavailable
  - INCOMING_SUMMON_CHANGED suppresses incoming-summon sound in raid mode
  - Event handlers run regen teleport refresh when frame is visible
  - Factory hidden CD ticker skips polling while frame is hidden
  - Factory hidden explicit CD refresh keeps pre-rendered state current
  - Factory hidden kick ticker keeps syncing while frame is hidden
  - Factory hidden kick ticker accepts verified instance groups
  - Factory kick ticker skips solo polling while frame is hidden
  - Roster panel first visible render rescans cd tracker after hidden mode
  - Roster panel visible render does not rescan cd tracker after an explicit cd refresh

### RULE-PORTAL-ICONS-STABILE-SLOTS
- Regelnummer: 29
- Status: aktiv
- Zusammenfassung: Teleport-Eintraege fuer Shared-Spells bleiben deterministisch sortiert und doppelte Grid-Eintraege werden entfernt.
- Erforderliche Tests:
  - Teleport resolves shared-map spell IDs as deterministic sorted map list
  - Teleport entry builder de-duplicates shared spells for grid rendering

### RULE-SYNC-USER-BLUESHEART-MARKER
- Regelnummer: 30
- Status: aktiv
- Zusammenfassung: Bekannte isiLive-Nutzer erhalten im Roster den blauen Verbindungstexturmarker.
- Ersetzte Festlegung (0.9.440, 2026-10-20): "Bekannte isiLive-Nutzer erhalten im Roster den `<3`-Marker."; auf Benutzerwunsch ersetzen gruene Rauten die Bonus-Herzen und ein blaues Verbindungssymbol das Sync-Herz. Zaehllogik, Sichtbarkeitsregeln und Position vor der Krone bleiben erhalten.
- Erforderliche Tests:
  - Roster utility markers ship transparent plus and connection textures
  - Roster display appends blue-heart marker for synced users
  - Sync MarkUser and IsUserKnown track players
  - Event handlers process addon sync messages and refresh changed roster

### RULE-MAIN-UI-AUTO-OPEN-CLOSE-ZYKLEN
- Regelnummer: 31
- Status: aktiv
- Zusammenfassung: Die Main-UI oeffnet weiterhin automatisch bei Gruppenbeitritt. Bei Key-Ende bleibt Auto-Open standardmaessig aktiv, muss aber ueber die Behavior-Option abschaltbar sein. Bei Key-Start darf sie standardmaessig nicht automatisch schliessen; das alte Auto-Close-Verhalten ist nur ueber die Behavior-Option aktivierbar.
- Erforderliche Tests:
  - Group join builds roster with player and 4 party members
  - Existing grouped roster updates do not re-open a manually hidden frame
  - Event handlers do not auto-hide main frame on challenge start by default
  - Event handlers auto-hide main frame on challenge start when auto-close is enabled
  - DBSchema.Sanitize migrates legacy autoCloseMainFrame into split auto-close fields
  - Event handlers forward challenge start to LFGDetect
  - Event handlers auto-show main frame on challenge completion while grouped
  - Event handlers skip auto-show on challenge completion when key-end setting is disabled
  - Settings panel defaults Login / Reload auto-show and Key-End auto-open to enabled

### RULE-ROSTER-GHOST-MEMBER
- Regelnummer: 32
- Status: aktiv
- Zusammenfassung: verlaesst ein gruppenmitglied die gruppe, bleibt es als "geist" (ausgegraut) in der liste, bis der slot neu besetzt wird oder ein reload erfolgt. Solche Geister duerfen bei der sichtbaren Roster-Sortierung niemals aktive Gruppenmitglieder verdraengen; aktive Eintraege muessen immer vor Geistern gerendert werden.
- Erforderliche Tests:
  - Group member leaving becomes ghost
  - Ghost is removed and data restored when player rejoins
  - Roster panel keeps active members visible ahead of persisted ghosts

### RULE-ROSTER-AT-DUNGEON-MARKER
- Regelnummer: 33
- Status: aktiv
- Zusammenfassung: spieler, die sich bereits im zieldungeon befinden, werden mit einem portal-icon markiert.
- Erforderliche Tests:
  - Roster shows at-dungeon marker when unit map matches target
  - KeySync ApplyKnownKeyToRosterEntry clears stale synced LOC fallback fields when sync data disappears

### RULE-ROSTER-READY-CHECK-INDICATOR
- Regelnummer: 34
- Status: aktiv
- Zusammenfassung: waehrend eines ready-checks bleibt die schrift in der roster-zeile bei ihrer normalen farbe; stattdessen wird der zeilenhintergrund entsprechend dem status (bereit=gruen/nicht bereit=rot/wartend=gelb) eingefaerbt. Diese Statusfarbe muss die gesamte Zeilenbreite bis zum rechten Rahmenrand fuellen und darf nicht an der Kick-Spalte enden, waehrend die Hover- und Klickflaeche der Zeile weiterhin hinter der Kick-Spalte endet, damit die Management-Buttons rechts klickbar bleiben und jeder der drei Zustaende erhaelt zusaetzlich sein Blizzard-Statussymbol vor dem Namen, damit der Zustand nicht allein von Farbe abhaengt. Explizit bereit-antworten bleiben nach `READY_CHECK_FINISHED` noch 20 sekunden gruen mit Bereit-Symbol markiert und sowohl explizit nicht bereite als auch unbeantwortete spieler bleiben noch 20 sekunden rot mit Nicht-bereit-Symbol markiert; danach verschwindet diese sonderdarstellung wieder. Die Events `READY_CHECK`, `READY_CHECK_CONFIRM` und `READY_CHECK_FINISHED` muessen dafuer den dedizierten Ready-Check-Refreshpfad nutzen, ohne den generischen Voll-Renderpfad zu verwenden oder Secure-Rollenbutton-Attribute neu zu schreiben.
- Erforderliche Tests:
  - Roster ready check uses row backgrounds and status icons without recoloring text
  - Roster row ready-check background spans the row up to the frame edge
  - Roster ready check stays green for 20 seconds after finish
  - Roster declined ready check stays red for 20 seconds after finish
  - Ready-check dedicated refresh clears declined row background after hold expiry
  - Event handlers toggle ready check state and refresh UI on ready check events
  - Event handlers write ready check trace entries when runtime logging is available
  - Event handlers keep ready-check rows green for 20 seconds after finish
  - Event handlers keep declined ready-check rows red for 20 seconds after finish
  - Event handlers keep unanswered ready-check rows red for 20 seconds after finish
  - TAINT: Ready-check refresh preserves secure role button attributes
  - Architecture ready check refresh stays wired through runtime setup and controller wiring

### RULE-CODING-KEINE-FALLBACK-KETTEN
- Regelnummer: 23
- Status: veraltet
- Zusammenfassung: Ersetzt durch Regel 54 (`RULE-NO-GUESS-LAUFZEITAUFLOESUNG`); der dortige No-Guess-Vertrag deckt ratebasierte Resolver-Fallback-Ketten mit ab.
- Erforderliche Tests:
  - (siehe Regel 54)

### RULE-CODING-KEIN-RATEN
- Regelnummer: 24
- Status: veraltet
- Zusammenfassung: Ersetzt durch Regeln 1 (`RULE-QUEUE-NO-GUESS`) und 5 (`RULE-TELEPORT-KEIN-NAME-GUESSING`); das generelle No-Guess-Dach liegt heute in Regel 54.
- Erforderliche Tests:
  - (siehe Regel 1 und Regel 5)

### RULE-RIO-DELTA-NIE-NEGATIV
- Regelnummer: 25
- Status: veraltet
- Zusammenfassung: Ersetzt durch Regel 15 (`RULE-ROSTER-RIO-DELTA-FORMAT`); der aktive RIO-Delta-Vertrag deckt non-negative Anzeige mit `(+X)`-Prefix ab.
- Erforderliche Tests:
  - (siehe Regel 15)

### RULE-ROSTER-KOMPAKT-SPALTENBREITEN
- Regelnummer: 35
- Status: aktiv
- Zusammenfassung: Die Roster-Datenspalten behalten ein festes Kompaktlayout mit den Breiten Spec=52, Name=122, iLvl=32, Key=62, Rio=70, DPS=40, Kick=40 und Flagge=18.
- Erforderliche Tests:
  - Roster panel uses compact width budget for primary data columns

### RULE-ROSTER-KOMPAKT-KURZTEXTE
- Regelnummer: 36
- Status: aktiv
- Zusammenfassung: Die Roster-Anzeige bleibt kompakt und faktenbasiert: Name max 12 Zeichen, Spec als Symbol statt Text (User-Entscheidung 2026-11-13): das Blizzard-Spec-Icon aus `GetSpecializationInfoByID`, gefunden ueber Klasse plus lokalisierten oder englischen Spec-Namen (`Specs.GetSpecIcon`), 12 px in der Form der Rollen-Badges (`media/spec_mask`) mit Glanz und Rand in Rollenfarbe (`media/spec_frame_<rolle>`, ohne Rolle neutral); ohne Icon ein graues `-`. Die Spec-Spalte hat keine Ueberschrift; Spec-Icon, Rollen-Badge und Flagge stehen ab 8 px mit je 3 px Abstand, die Namensspalte beginnt bei 56 px und ist 159 px breit, Key und alles rechts davon bleiben unveraendert. Das Kurzlabel bleibt in den Anzeigedaten max 5 Zeichen mit gängigen Kurzlabels (`MM`/`BM`/`UH`/`EH`, deutsches `Verh`; andere Client-Sprachen über `shortLabel` im Spec-Manifest). Sprache nur Flagge, Key-Code max 4 Zeichen und kein numerischer mapID-Fallback.
- Erforderliche Tests:
  - Units GetShortSpecLabel prefers readable five-character labels
  - Roster display truncates names to Blizzard 12-character limit
  - Roster display truncates spec labels to five characters
  - Roster display shows flag only without language letters
  - Roster display clamps key short code to four letters
  - Roster display falls back to '?' for numeric-only key short codes
  - Teleport active Midnight Season 2 exposes the locale-specific short codes
  - Spec icon lookup resolves class plus localized or English spec name
  - Roster spec column shows the spec badge with a role-colored frame

### RULE-WARTUNGSDATEI-NICHT-IM-PAKET
- Regelnummer: 37
- Status: aktiv
- Zusammenfassung: Die Wartungsdatei `WARTUNG.md` darf nicht im CurseForge-Paket landen.
- Erforderliche Tests:
  - Architecture pkgmeta excludes WARTUNG maintenance doc from release package

### RULE-WARTUNGSKETTE-WIEDEREINSTIEG
- Regelnummer: 38
- Status: aktiv
- Zusammenfassung: `WARTUNG.md` muss die verpflichtende Wartungskette fuer den Wiedereinstieg nennen: `CHANGELOG.md`, `TODO.md`, `RULES_LOGIC.md`, `ARCHITECTURE_RULES.md`, `AGENTS.md`, `README.md`, `RELEASE.md`, `USECASES.md`, `ARCHITECTURE.md`.
- Erforderliche Tests:
  - Architecture WARTUNG runbook references the required maintenance document chain

## Hinweise

- Regel-IDs stabil halten (nicht umbenennen, wenn bereits in Doku/Kommunikation verwendet).
- Neue Regel immer in zwei Schritten erfassen: zuerst naechste Nummer in der `Regeluebersicht`, danach neuer Detailblock mit derselben `Regelnummer`.
- Keine Sortierung erzwingen: Reihenfolge entspricht dem Zeitpunkt, wann du die Regel eintraegst.
- Duplikate sind in `entwurf` erstmal ok; wir klaeren/mergen sie spaeter. Exakt gleiche Zusammenfassungen werden im Validator als Warnung ausgegeben.
- Lange Beschreibungen sind ok; fuer das Gate sind `Status` und `Erforderliche Tests` entscheidend.
- Regeln mit `Status: aktiv` brechen den Gate-Lauf, wenn verknuepfte Tests fehlen oder nicht existieren.
### RULE-ROSTER-AUTO-MARKER
- Regelnummer: 39
- Status: aktiv
- Zusammenfassung: Der sichere Panel-Button `Mark-T/H` (frueher Platz des Re-Sync-Buttons, sichtbar in M und M+) markiert per Linksklick den ersten lebenden Tank mit Blauem Quadrat (6) und den ersten lebenden Heiler mit Gruenem Dreieck (4); Rechtsklick entfernt beide Marker (0). Fehlt eine Rolle, entfaellt nur deren Block; ohne Tank und Heiler (oder im Raid) traegt der Button kein Makro. Die Rollensymbole in den Roster-Zeilen sind reine Anzeige ohne Secure-Template und ohne Mausaufnahme, damit Tooltip und Rechtsklick-Fluestern der Zeile greifen.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-15): Das Markieren per Klick auf das Rollensymbol der jeweiligen Zeile entfaellt zugunsten des gemeinsamen Mark-T/H-Buttons.
- Erforderliche Tests:
  - Mark-T/H button is a secure macro action
  - Mark-T/H marks tank and healer by character name (not unit token)
  - Mark-T/H skips a missing role and drops the macro without tank or healer
  - Roster role icons are display-only and take no mouse input

### RULE-ROSTER-RAID-NOTICE
- Regelnummer: 40
- Status: veraltet
- Zusammenfassung: Ersetzt durch Regel 11 (`RULE-GRUPPE-RAID-SICHTBARKEIT`); der Raid-Hard-off-Vertrag (UI aus, keine Notice, kein Hintergrund-Sync) liegt dort.
- Erforderliche Tests:
  - (siehe Regel 11)

### RULE-UNIT-EXISTS-GUARD
- Regelnummer: 41
- Status: aktiv
- Zusammenfassung: API-Aufrufe mit Unit-Tokens muessen `UnitExists` pruefen, bevor sie aufgerufen werden, um Race-Conditions bei Gruppenaenderungen abzufangen.
- Erforderliche Tests:
  - Units GetUnitRole returns NONE for non-existing unit
  - Units GetUnitNameAndRealm returns nil for non-existing unit
  - Validators.IsExistingUnit rejects secret existence values
  - KeySync location snapshot requires existing player and rejects secret map
  - Roster target location requires existing unit and rejects secret map
  - Unit-bound adapters stop before APIs for missing units
  - MobTooltip requires an existing mouseover before UnitGUID fallback

### RULE-MAIN-UI-AUTO-CLOSE-OPTION
- Regelnummer: 42
- Status: aktiv
- Zusammenfassung: Die Behavior-Optionen `Auto-Close bei Key-Start` und `Auto-Close bei Verlassen der Gruppe` sind beide standardmaessig deaktiviert. Sie haben getrennte Persistenz-Felder (`autoCloseOnKeyStart`, `autoCloseOnSoloChange`); jeder Trigger feuert nur, wenn sein eigenes Feld `== true` gesetzt ist.
- Erforderliche Tests:
  - Settings panel defaults Auto-Close on Key Start / Solo to disabled until the user turns it on
  - Factory key-start and solo-change auto-close resolvers default to disabled
  - DBSchema.Sanitize migrates legacy autoCloseMainFrame into split auto-close fields
  - Event handlers auto-hide main frame on challenge start when auto-close is enabled
  - Group leave auto-close hides frame when option is enabled

### RULE-ROSTER-LEADER-CROWN-MARKER
- Regelnummer: 43
- Status: aktiv
- Zusammenfassung: Der Gruppencontroller muss den echten `UnitIsGroupLeader`-Status fuer `player` und `partyN` deterministisch in den Roster-Eintrag spiegeln; die Roster-Anzeige muss fuer genau diese Eintraege eine 16x16-Kronenmarkierung rendern und bei bekannten isiLive-Nutzern das blaue Verbindungssymbol zusaetzlich beibehalten und vor der Krone anordnen.
- Ersetzte Festlegung (0.9.440, 2026-10-20): "das blaue Herz zusaetzlich beibehalten und vor der Krone anordnen"; auf Benutzerwunsch ersetzen gruene Rauten die Bonus-Herzen und ein blaues Verbindungssymbol das Sync-Herz. Zaehllogik, Sichtbarkeitsregeln und Position vor der Krone bleiben erhalten.
- Erforderliche Tests:
  - Roster utility markers ship transparent plus and connection textures
  - Group roster stores current group leader flag for player and party units
  - Roster display appends crown marker for group leader
  - Roster display renders blue-heart marker before crown marker for synced leader
  - Architecture leader marker stays wired through runtime setup and controller wiring

### RULE-CENTER-NOTICE-PORTAL-TYPOGRAFIE
- Regelnummer: 44
- Status: aktiv
- Zusammenfassung: Alle Aufrufe der gemeinsamen `CenterNotice` muessen fuer den Notice-Body denselben Basis-Font wie die Portal-Navigator-Eintraege (`GameFontNormal`) sowie die Standardfarbe `(1, 0.92, 0.7)` verwenden; explizite `fontScale`- und `textColor`-Overrides duerfen nur deterministisch auf dieser Basis aufsetzen.
- Erforderliche Tests:
  - Center notice font scale does not grow across repeated notices
  - Center notice uses portal navigator typography defaults
  - Portal navigator notice lays out the five portal positions in a crescent
  - Architecture center notice and portal entries share the same notice body typography helper
  - Architecture portal navigator notice owns portal construction behind Notice facade

### RULE-MAIN-UI-STARTUP-AUTO-SHOW
- Regelnummer: 45
- Status: aktiv
- Zusammenfassung: Beim `PLAYER_LOGIN` wird die Main-UI standardmaessig eingeblendet, ausser im Raidmodus, damit Login und UI-Reload sichtbar starten; mit deaktivierter Behavior-Option `autoShowMainFrameOnStartup == false` muss dieser Auto-Show-Pfad ausbleiben.
- Erforderliche Tests:
  - Event handlers auto-show main frame on PLAYER_LOGIN for startup login and reload
  - Event handlers skip PLAYER_LOGIN auto-show when startup setting is disabled
  - Settings panel defaults Login / Reload auto-show and Key-End auto-open to enabled

### RULE-MAIN-UI-LAYOUT-SWITCH-IN-COMBAT
- Regelnummer: 46
- Status: aktiv
- Zusammenfassung: Ein manueller Klick auf einen Layout-Button (`M2`, `H`, `V`, `M`) muss den gewuenschten `layoutMode` auch waehrend Kampf-Lockdown sofort uebernehmen duerfen, ausser im Raidmodus. Direkte Show/Hide- oder Layout-Mutationen an Secure-Kindern bleiben im Kampf weiterhin unterbunden; sobald `PLAYER_REGEN_ENABLED` eintritt und die Main-UI sichtbar ist, muss genau ein normaler UI-Refresh laufen, damit die sichtbaren Secure-Kinder den bereits gesetzten `layoutMode` deterministisch nachziehen.
- Erforderliche Tests:
  - TAINT: Mark roles layout defers protected mutations and drains the latest mode after combat
  - TAINT: Collapse click switches layout during combat while secure roster buttons exist
  - TAINT: Horizontal collapse click switches layout during combat while secure roster buttons exist
  - Event handlers rerender visible UI on regen after combat-safe layout changes

### RULE-ESC-PANEL-COMBAT-MOUNT
- Regelnummer: 47
- Status: aktiv
- Zusammenfassung: Die ESC-Panel-Overlays muessen als direkte, vorab erzeugte Kinder von `GameMenuFrame` gemountet bleiben. Waehrend Kampf-Lockdown duerfen weder `OnShow` noch nachgelagerte Callback-Pfade an diesen Overlays `Show`, `Hide`, `ClearAllPoints`, `SetPoint`, `SetSize`, `EnableMouse` oder `SetAlpha` ausfuehren. Unsichere ESC-Shortcuts bleiben sichtbar, duerfen ihre Aktion im Kampf aber nicht ausfuehren; Secure-Button-Refreshes bleiben bis `PLAYER_REGEN_ENABLED` verzoegert. Der Dalaran-Travel-Button darf nur sichtbar sein und `toy:140192` binden, wenn `PlayerHasToy(140192)` verifiziert true meldet; ein fehlender oder kalter Toy-Cache darf keinen geratenen Dalaran-Fallback anzeigen, muss aber nach `TOYS_UPDATED` aktualisieren. Das Mounts-Panel sitzt unter dem Travel-Panel und darf Mount-Aktionen nur als sichere Macro-Buttons fuer verifizierte Favoriten-/Mount-Verfuegbarkeit und verifizierte Spellnamen anzeigen; der Favoriten-Shortcut muss einen konkret verifizierten favorisierten Mount-Spell casten. Wenn Mount-Daten oder Spellnamen beim ersten Initialisieren noch nicht verifizierbar sind, bleibt das Panel als `GameMenuFrame`-Kind gemountet, aber verborgen, und aktualisiert beim naechsten `GameMenuFrame`-`OnShow` ausserhalb des Kampfes seine sichtbaren Shortcuts.
- Erforderliche Tests:
  - UI game-menu panel stays mounted as GameMenuFrame child while reload button remains secure
  - UI game-menu panels rely on parent visibility instead of deferred host callbacks
  - UI game-menu first combat open keeps mounted panel visible while insecure shortcuts are combat-blocked
  - UI second game-menu panel also stays visible during combat
  - UI third game-menu addon panel also stays visible during combat
  - UI mount game-menu panel shows verified mount shortcuts under travel panel
  - UI mount game-menu panel stays hidden when no verified mount shortcut is available
  - UI mount game-menu panel stays hidden when spell names cannot be verified
  - UI mount game-menu panel refreshes mounted shortcuts when verified spell names become available
  - UI mount game-menu panel also stays visible during combat
  - UI game-menu secure button updates are deferred during combat and applied after regen
  - Architecture game menu panel owns generic button construction and layout
  - UI second game-menu Dalaran button binds toy only when owned
  - UI second game-menu Dalaran button appears after TOYS_UPDATED warms the toy cache
  - UI second game-menu hearthstone TOYS_UPDATED rebinds random choices and keeps explicit ones
  - Travel requires blocks keep the covenant gate per toy for active covenant and renown criteria
  - Travel requires blocks keep the Draenic Hologem race gate

### RULE-SYNC-LAST-RUN-METRIKEN
- Regelnummer: 48
- Status: aktiv
- Zusammenfassung: Der Sync-Pfad fuer Last-Run-Metriken nutzt weiterhin den `DPS`-Nachrichtentyp als rueckwaertskompatiblen Transportkanal und transportiert darin den belastbar verifizierten `DPS`-Wert sowie, wenn bekannt, als markiertes Suffix `:KC:<Casts>:<MapID>:<Stufe>` die eigenen Kick-Casts des letzten erfassten Runs (Regel 238). Clients bis 0.9.506 lesen nur die Felder 2 bis 4 und ignorieren das Suffix; eine Protokollversion wird dafuer nicht erhoeht. Unvollstaendige, nicht ganzzahlige oder ausserhalb der Grenzen liegende KC-Werte (Casts 0 bis 1000, Stufe 0 bis 1000, Map-ID positiv) werden verworfen, das Self-Echo des Suffixes wird nicht gespeichert, und `ClearKnownUsers()` loescht die empfangenen Werte. Beim Backfill ins Roster darf nur `syncDps` angezeigt werden, wenn lokal noch kein Last-Run-DPS vorliegt.
- Ersetzte Festlegung (Regel 238, 2026-11-08): "transportiert darin aber nur den belastbar verifizierten `DPS`-Wert". Grund: Benutzerentscheidung, die eigenen Kick-Casts eines Runs nach dem Key wie DPS an isiLive-Peers zu senden; der DPS-Wert selbst und seine Fallback-Regel bleiben unveraendert.
- Erforderliche Tests:
  - Sync ProcessAddonMessage parses DPS payload and stores it
  - Run kicks sync the own cast count to peers from the real sender bytes
  - KeySync ApplyKnownKeyToRosterEntry backfills syncDps and syncLocMapID
  - KeySync ApplyKnownKeyToRosterEntry clears stale synced DPS fallback fields when sync data disappears
  - Stats controller does not use stale local DPS when the fresh run snapshot misses the player
  - Stats controller keeps the last captured run when a later run captures nothing

### RULE-KICKTRACKER-PERSOENLICHER-INTERRUPT
- Regelnummer: 49
- Status: aktiv
- Zusammenfassung: Der Kick-Tracker bildet den aktuell verfuegbaren Interrupt der aktuellen Spezialisierung ab. Heal-Specs ohne Interrupt (Holy Paladin, Mistweaver Monk, Restoration Druid, Discipline/Holy Priest) muessen `hasKick=false` melden; Devourer Demon Hunter muss `Disrupt` aufloesen; Warlock-Spezialisierungen muessen verfuegbare pet-basierte Interrupts als eigenen Kick behandeln; ohne verfuegbaren Pet-Interrupt bleibt kein aufloesbarer Kick uebrig.
- Erforderliche Tests:
  - KickTracker reports no interrupt for Holy Paladin (no Rebuke in Midnight)
  - KickTracker resolves interrupt matrix for all mapped specs
  - KickTracker resolves exact no-kick matrix for supported specs
  - KickTracker resolves Warlock pet-based Spell Lock for Affliction and Destruction
  - KickTracker resolves Demonology Warlock pet interrupt when available
  - KickTracker tracks Demonology Axe Toss cooldown from the pet-cast spell alias
  - KickTracker shows no kick when Warlock pet interrupt is unavailable
  - KickTracker resolves Devourer Demon Hunter to Disrupt

### RULE-KICK-UI-UND-SYNC
- Regelnummer: 50
- Status: aktiv
- Zusammenfassung: Die Kicks-Spalte zeigt fuer den lokalen Spieler und fuer isiLive-Gruppenmitglieder den aktuellen Kick-Status an: benutzbar ergibt den kompakten `SYNC_KICK_READY_SHORT`-Marker in Gruen, laufender Cooldown ergibt rote Restsekunden, ohne verfuegbaren Kick steht `-`, und ohne isiLive-Sync oder ohne frische Daten steht ein gedaempftes `?`. Kick-Statusaenderungen und aktive Cooldowns muessen spaetestens einmal pro Sekunde an isiLive-Gruppenmitglieder synchronisiert werden; wenn ein `ready`-Paket verloren geht, muss der periodische Sync wieder auf den benutzbaren Kick-Zustand konvergieren. Ein laufender Kick-Cooldown darf nur aus beobachtetem Cast oder aus exakten Blizzard-Cooldown-Daten abgeleitet werden; ohne belastbare Live-Daten darf kein Cooldown geraten werden. Malformed KICK-Payloads werden fail-closed verworfen und duerfen keinen synthetischen Kick-Zustand erzeugen. Ein von Peers empfangener Kick-Status wird nach mehr als 45 Sekunden ohne neues KICK-Paket wieder unresolved, weil der Hintergrund-Heartbeat alle 15 Sekunden sendet. Nach Raid-Hard-off bleibt der Kick-Status unresolved und ungesendet, bis exakte Blizzard-Cooldown-Daten, ein danach neu beobachteter Kick-Cast oder ein danach exakt aufgeloester `kein Kick verfuegbar`-Zustand ihn wieder belastbar belegen; beliebige andere Casts duerfen diese Suppression nicht aufheben. `kein Kick verfuegbar` und `unresolved` sind getrennte Zustaende; ein `spellID == nil` darf nur dann als exakter No-Kick-Zustand synchronisiert werden, wenn die Kick-Verfuegbarkeit selbst eindeutig aufgeloest wurde. Nach `ClearKnownUsers()` darf ein identischer lokaler Kick-Status beim naechsten Sendeversuch nicht von altem Dedup- oder Cooldown-Zustand unterdrueckt werden. Ausnahme Anzeige (Regel 238): Ausserhalb eines laufenden Keys zeigt die Kicks-Spalte, solange fuer das Mitglied Run-Kicks des letzten erfassten Runs vorliegen, diese statt des Kick-Status; Sync und Zustand des Kick-Status bleiben davon unberuehrt. `PLAYER_ENTERING_WORLD` und der Peer-State-Fan-out senden den eigenen Kick-Status ueber denselben Pfad (`SendOwnKickState` -> `Sync.SendKick`); die Event-Handler-Konfiguration muss diese Funktion durchreichen, ein stiller No-op-Ersatz ist verboten. Solange `C_ChatInfo.InChatMessagingLockdown()` lesbar `true` meldet (Addon-Chat gesperrt, 12.0), versendet `Sync.SendKick` nichts; der erste Versand danach umgeht das Dedup-Gate einmal, damit Peers sofort wieder konvergieren (fehlende API, Fehler oder secret Antwort gelten als nicht gesperrt). Der Trace `[SYNC] send_kick` wird nur geschrieben, wenn sich `hasKick`, `onCooldown`, laufend/abgelaufen (`remain > 0`), Kanal oder Sendeergebnis (`true`, `false`, `lockdown`) aendern, nicht bei jedem Poll; die geschriebene Zeile nennt mit `repeats` die Zahl der unterdrueckten gleichen Ergebnisse davor.
- Ersetzte Festlegung (Regel 238, 2026-11-08): "Die Kicks-Spalte zeigt fuer den lokalen Spieler und fuer isiLive-Gruppenmitglieder den aktuellen Kick-Status an" galt ohne Ausnahme. Grund: Benutzerentscheidung, nach dem Key (wie DPS) die Kicks des Runs in der Kick-Spalte zu sehen.
- Ersetzte Festlegung (Benutzerauftrag, 2026-12-22): "ohne verfuegbaren Kick oder ohne isiLive-Sync bleibt `-`". Grund: im Key ist der Addon-Chat gesperrt, nach 45 Sekunden verfallen die Kick-Daten der Mitspieler, und ein Tank mit bereitem Kick sah dann aus wie ein Heiler ohne Kick. `-` steht nur noch bei exaktem No-Kick-Zustand, bei einer inspizierten Spec ohne Interrupt laut `InterruptManifest.noInterruptSpecs` und bei Mitspielern, die die Gruppe verlassen haben. Auch ein abgelaufener Cooldown ohne neues Paket ergibt `?`. Der Zeilen-Tooltip erklaert das `?` (`TOOLTIP_KICK_UNKNOWN`), ausser er zeigt die Kicks des beendeten Runs.
- Erforderliche Tests:
  - SetKickCellText renders unknown when no kick state is known
  - SetKickCellText renders unknown when the cooldown ran out without a new packet
  - SetKickCellText keeps the dash for ghosts and inspected specs without an interrupt
  - Architecture kick tracker uses lightweight kick-column refresh hooks
  - Run kicks hide again when the next key starts
  - Kick sync traces send_kick only when its reported state changes
  - Player entering world sends the own kick state through the real wiring
  - Player entering world sends no kick state while addon chat is locked down
  - Kick sync skips sends while addon chat is locked down and resyncs at once after it
  - Kick sync traces a lockdown once across cooldown changes
  - KickTracker scans all talent trees for cooldown reductions
  - KickTracker tracks pet-based Warlock interrupt cooldown from pet casts
  - KickTracker reconstructs active cooldown from Blizzard cooldown data without guessing
  - KickTracker keeps observed active cooldown when Blizzard cooldown fields are unreadable
  - KickTracker refines an observed kick cooldown from exact Blizzard data
  - KickTracker does not clear an observed kick when exact data is not yet active
  - Sync SendKick encodes no-interrupt state and deduplicates payloads
  - Sync SendKick retries identical payload after a rejected dispatch
  - Sync SendKick appends primary spell suffix when spellID is explicit
  - Sync SendKick rejects malformed kick payload inputs without guessing
  - Sync ClearKnownUsers resets kick send cooldowns so next identical payload fires immediately
  - KeySync ApplyKnownKeyToRosterEntry clears peer kick state after stale heartbeat window
  - KeySync ApplyKnownKeyToRosterEntry backfills primary kick spellID when synced
  - Sync ProcessAddonMessage reports kick updates when remaining cooldown changes
  - Sync ProcessAddonMessage rejects malformed KICK payloads without inventing a state
  - Event handlers answer refresh requests while frame is hidden
  - Factory explicit kick sync reply uses recovered cooldown state instead of stale ready state
  - Factory post-raid kick reply stays unresolved until exact recovery succeeds
  - Factory post-raid kick recovery sends exact no-kick state when spell is unavailable
  - Factory post-raid unresolved kick availability does not invent a no-kick state
  - Factory post-raid kick recovery emits exactly one sync after exact cooldown change
  - Factory post-raid unrelated cast keeps kick state unresolved until the tracked kick is observed
  - kick tracker: observed casts schedule a post-cast exact cooldown reconcile
  - SetKickCellText renders compact green ready marker using locale string when available
  - SetKickCellText falls back to compact ready marker when getL returns no string
  - roster_tooltip: ShowRosterInfoTooltip renders multi-kick extras sorted by spellID

### RULE-UI-HIDDEN-VOLLER-GRUPPENSYNC
- Regelnummer: 51
- Status: aktiv
- Zusammenfassung: Wenn die Main-UI ausgeblendet ist, bleibt der komplette isiLive-Gruppensync fuer aktuelle Gruppenmitglieder und verifizierte automatische Instanzgruppen aktiv. Hidden-Clients muessen weiterhin eingehende Sync-Nachrichten empfangen und verarbeiten sowie ausgehende Sync-Zustaende fuer Gruppe und Kick senden duerfen; nur nicht-sync-bezogenes Polling wie Queue-Scanning bleibt deaktiviert. Im Raid ist diese Hintergrundverarbeitung komplett aus.
- Erforderliche Tests:
  - Bootstrap gate allows sync events while frame is hidden if configured
  - Config builders gate allows sparse local change events while frame is hidden
  - Event handlers pre-render UI for hidden addon sync updates
  - Event handlers process addon sync messages and refresh changed roster
  - Event handlers answer LibKeystone requests while frame is hidden
  - Event handlers answer refresh requests while frame is hidden
  - Event handlers send sparse background snapshot on hidden zone changes
  - Event handlers send sparse background snapshot only for player-owned state changes
  - KeySync SendOwnBackgroundSnapshot publishes sparse hidden changes without DPS spam
  - Sync ProcessAddonMessage deep trace exposes raw bucket payloads and sender bytes
  - KeySync SendRefreshResponse can answer hidden refresh requests
  - Architecture kick tracker uses lightweight kick-column refresh hooks
  - Factory hidden kick ticker accepts verified instance groups
  - Factory kick ticker skips solo polling while frame is hidden

### RULE-HIDDEN-SYNC-BUCKETS-VOLLSTAENDIG
- Regelnummer: 52
- Status: aktiv
- Zusammenfassung: Hidden-Clients duerfen sichtbarkeitsabhaengige Sync-Unterdrueckung nur ohne explizite Hidden-Freigabe anwenden. Fuer gruppenrelevante Hidden-Sync-Pfade muessen weiterhin alle Buckets `KEY`, `STATS`, `DPS`, `LOC`, `TARGET` und `KICK` gesendet werden koennen; verifizierte automatische Instanzgruppen zaehlen fuer diese Bucket-Freigabe als Gruppenkontext. Der `KICK`-Bucket steht dabei zusaetzlich unter dem Laufzeitprofil-Gate aus Regel 109 und bleibt im reduzierten `IDLE`-Profil geschlossen; die Sichtbarkeitsfreigabe allein reicht fuer ihn nicht mehr aus. Im Raid ist das deaktiviert.
- Erforderliche Tests:
  - KeySync SendOwnBackgroundSnapshot publishes sparse hidden changes without DPS spam
  - Sync SendTarget respects visibility and deduplicates payloads
  - Event handlers answer refresh requests while frame is hidden
  - Architecture kick tracker uses lightweight kick-column refresh hooks
  - Factory hidden kick ticker accepts verified instance groups
  - Sync GetAddonSyncChannel returns INSTANCE_CHAT for an instance group without home party
  - Sync GetAddonSyncChannel fails closed without verified party or instance group

### RULE-SHAREKEYS-SPAMSCHUTZ
- Regelnummer: 53
- Status: aktiv
- Zusammenfassung: Der Share-Keys-Button ist 30 Sekunden gegen Spam gesperrt. Beim eigenen Klick wird der `SHAREKEYS`-Sync vor dem sichtbaren Gruppenchat-Post dispatcht; verifizierte Instanzgruppen nutzen `INSTANCE_CHAT`, verifizierte normale Gruppen nutzen `PARTY`, und ohne verifizierten Gruppenchat-Kanal bleibt der sichtbare Post geschlossen. Die Sperre wird lokal nur nach einem wirksamen eigenen Klick gesetzt, also wenn dabei entweder der eigene Key erfolgreich im Gruppenchat angekuendigt oder ein erfolgreicher `SHAREKEYS`-Sync ausgeloest wurde; ein lokaler Print-Fallback zaehlt dafuer nicht als Chat-Share. Empfangende isiLive-Clients sperren ihren Button bei jedem eingehenden `SHAREKEYS`-Pfad, auch wenn sie keinen eigenen Gruppenchat-Post ausloesen koennen. Das gilt auch bei ausgeschalteter Sync-Einstellung, die nur die automatische Antwort unterdrueckt (Regel 216). Ein bereits laufender lokaler Cooldown wird dabei nicht zurueckgesetzt. Waehrend einer laufenden Sperre muss der Button die Restzeit als Cooldown-Text stabil anzeigen; Lokalisierungs- oder Layout-Refreshes duerfen ihn nicht auf den nackten Buttontext zuruecksetzen. Im Hello-Ack-/REQSYNC-Fan-out spiegelt jeder Client eine laufende Button-Sperre als `SKCD:<rest>`-Payload an neue Gruppenmitglieder; der Empfaenger uebernimmt die Restzeit per Max-Merge (verlaengern ja, verkuerzen nie) und klemmt sie auf das lokale 30s-Fenster. Gespiegelt wird ausschliesslich eine lokal entstandene Sperre (eigener wirksamer Klick oder empfangenes `SHAREKEYS`); eine Sperre, die selbst durch einen empfangenen `SKCD`-Mirror gesetzt oder verlaengert wurde, verliert die lokale Ownership und darf nicht erneut gebroadcastet werden, damit der Cooldown nicht endlos zwischen den Clients reflektiert. Die Button-Sperre wirkt zusaetzlich als gemeinsames Ruhefenster fuer den Antwortpfad: solange sie laeuft, wird auf eingehende `SHAREKEYS` kein eigener Key erneut in den Chat gepostet (der eigene Klick schreibt den Antwort-Zeitstempel nicht, die Button-Sperre schliesst diese Luecke).
- Erforderliche Tests:
  - Roster panel share keys button debounces rapid clicks
  - Roster panel share keys button dispatches SHAREKEYS before party chat
  - context_helpers: BuildKeystoneChatLink accepts verified keystone item hyperlinks
  - Roster panel share keys button drives full sender receiver chat chain
  - Roster panel share keys button does not treat the local print fallback as a successful party share
  - Roster panel share keys button ignores no-op clicks without chat or sync success
  - Roster panel share keys button locks on remote SHAREKEYS signal
  - Roster panel share keys cooldown text survives localization and layout refresh
  - Roster panel share keys button mirrors a partial remote cooldown with max-merge
  - Roster panel share keys button reports only locally owned locks for SKCD mirroring
  - context_helpers: ResolveGroupChatChannel returns INSTANCE_CHAT for an instance group without home party
  - context_helpers: SendPartyChatMessage returns false without a verified group channel
  - ControllerWiring sendShareKeysCooldownState mirrors only the locally owned cooldown
  - Share keys SKCD reflection dies after one hop across real wiring and buttons
  - Share keys cooldown mirror drives full sender receiver SKCD chain
  - Sync SendShareKeysRequest returns false without an addon sync channel
  - Sync SendShareKeysRequest returns false when addon message dispatch fails
  - Sync SendShareKeysCooldown publishes SKCD with ceiled and clamped remain
  - Sync SendShareKeysCooldown returns false for invalid remain or missing channel
  - Sync routes send through ChatThrottleLib with correct priority per message type
  - Sync ProcessAddonMessage handles SHAREKEYS payloads
  - Sync ProcessAddonMessage handles SHAREKEYS from UTF-8 sender names
  - Sync ProcessAddonMessage suppresses SHAREKEYS self-echo for UTF-8 names
  - Sync ProcessAddonMessage mirrors SKCD payloads with clamping
  - Sync ProcessAddonMessage suppresses SKCD self-echo
  - ControllerWiring sendOwnKeystoneToChat uses ContextHelpers loaded after wiring
  - ControllerWiring SHAREKEYS send and receive paths use the same real payload
  - sendOwnKeystoneToChat aborts while the share-keys button cooldown is active
  - sendOwnKeystoneToChat proceeds when the share-keys button cooldown is idle
  - Event handlers answer SHAREKEYS requests while frame is hidden
  - Event handlers process SHAREKEYS through the real sync parser and trigger cooldown
  - Event handlers trigger SHAREKEYS cooldown even when no own key chat share was posted
  - CHAT_MSG_ADDON mirrors a peer SKCD lock via triggerShareKeysCooldown
  - CHAT_MSG_ADDON ignores invalid SKCD remain values
  - CHAT_MSG_ADDON hello-ack fan-out includes the share-keys cooldown state
  - CHAT_MSG_ADDON reqsync fan-out includes the share-keys cooldown state

### RULE-NO-GUESS-LAUFZEITAUFLOESUNG
- Regelnummer: 54
- Status: aktiv
- Zusammenfassung: Wenn fuer eine Runtime-Aufloesung keine eindeutige, belastbare Quelle vorliegt, muss das Ergebnis unresolved bleiben. Fehlende oder mehrdeutige Laufzeitdaten duerfen nicht durch spekulative Fallbacks, Namens-/Token-Raten, heuristische Standardwerte oder synthetische Cooldown-/Map-Zustaende ersetzt werden. Eindeutige Aufloesungen duerfen nur aus beobachteten Live-Daten, explizit persistierten verifizierten Daten oder eindeutig bestimmten Runtime-Zusammenhaengen entstehen. Explizit persistierte Season-Mappings muessen die vom User freigegebenen ChallengeMapID-zu-castbarer-PortalSpellID-Zuordnungen exakt bewahren. Eine automatische Season-Auswahl darf nur bei exakter Mengengleichheit zwischen dem von Blizzard gelieferten Challenge-Mapset und genau einem explizit dafuer freigegebenen Season-Datensatz aufloesen; Teilmengen, Duplikate, unbekannte oder mehrfach passende Sets bleiben unresolved. Opaque Blizzard-Keystone-Markup darf nur dann als Target-Level-Text weitergegeben werden, wenn es exakt dem verifizierten `|Kk<number>|k`-Format entspricht; freier Titeltext ohne eindeutig geparstes `+N` bleibt unresolved. Ein eindeutig geparstes `+N` im LFG-Gruppentitel gilt als belastbare Listing-Quelle fuer die Keystufe. Ruhestein-Toy-Namen in der Settings-Auswahl kommen aus der Blizzard-Item-API (`C_ToyBox.GetToyInfo`, `C_Item.GetItemNameByID`, `GetItemInfo`) nur dann, wenn die Addon-Sprache laut `Languages.IsClientLocale` der Clientsprache entspricht; sonst und bei kaltem Item-Cache (dann mit `RequestLoadItemDataByID`) gilt der verifizierte englische Name aus `data/isiLive_travel_items.lua`.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-20): zuvor wurden nur fuer die deutsche Addon-Sprache client-lokalisierte Toy-Namen angezeigt (Pflichttest "Settings hearthstone selector uses client-localized toy names for German addon locale") und fuer alle anderen Addon-Sprachen ausschliesslich der englische Name (Pflichttest "Settings hearthstone selector shows English toy names for non-German addon locales"); ein deutsches Addon auf einem nicht deutschen Client mischte dadurch Clientsprache in die deutsche Auswahl, und franzoesische oder andere Clients bekamen nie ihre Clientnamen.
- Erforderliche Tests:
  - KeySync ghost owner hint never selects a ghost or another holder
  - LFG personal best leaves unavailable ambiguous and secret data unresolved
  - R6 Lust unknown scans never manufacture ready sounds or display
  - R6 Teleport prefers verified season activity mappings and refreshes portal resolution
  - Travel items gate cross-checks verified data entries against verified intake rows
  - Spec coverage gate rejects a spec without interrupt decision or required fields
  - Factory target dungeon stays unresolved without queue or joined-key map context
  - Factory target dungeon resolves from synced exact target context
  - Factory target dungeon stays unresolved on conflicting synced exact targets
  - Teleport does not resolve by dungeon name without activityID
  - Teleport keeps activity unresolved when mapID is missing and retries unresolved lookups
  - Teleport short-code resolver keeps unknown maps unresolved instead of showing map ids
  - LFGDetect keeps unknown invite activity unresolved instead of guessing from dungeon name
  - LFGDetect keeps conflicting invite activity maps unresolved
  - LFGDetect keeps partially unresolved invite activity maps unresolved
  - LFGDetect active listing stays unresolved when only dungeon name text is available
  - LFGDetect exact invite stays pending until inviteaccepted and then highlights without sound
  - LFGDetect resolves Temple of Sethraliss after accepted invite
  - LFGDetect inviteaccepted refreshes incomplete invited listing before direct-push
  - LFGDetect direct-push carries exact Blizzard keystone level markup
  - LFGDetect ResolveEntryTitleLevel recovers level from groupName when titleLevel is nil
  - LFGDetect ParseTitleKeyLevel resolves 'N+' trailing-plus form via OnInvited title
  - LFGDetect ParseTitleKeyLevel picks the highest level when multiple +N tags appear
  - Architecture LFG entry resolver owns verified listing normalization behind LFGDetect facade
  - factory_controllers.status: GetStatusTargetDungeonInfo carries LFG level markup when numeric level is unresolved
  - factory_controllers.status: SendOwnTargetSnapshot carries LFG level markup when numeric level is unresolved
  - CombatEvents keeps caster unresolved when all name APIs fail
  - context_helpers: BuildKeystoneChatLink ignores removed GetOwnedKeystoneLink and uses bag scan
  - UI third game-menu addon shortcut fails closed without a registered slash alias
  - Settings hearthstone selector shows English toy names when the addon language differs from the client
  - Settings hearthstone selector uses client toy names when the addon language matches the client
  - Settings hearthstone option builder uses the client toy name for a French addon on a French client
  - KeySync rejects unverified same-realm sender aliases
  - KeySync rejects ambiguous and unresolved owner hints
  - Active M+ key tracks party replacement and preserves other members
  - SeasonData Midnight Season 2 maps verified challenge IDs to castable portal spells
  - SeasonData auto-selects only an exact Blizzard challenge-map set with complete ready data
  - SpellUtils.GetTeleportCooldownRemaining normalizes wrapped portal cooldown start times
  - TeleportUI applies visible cooldown frame from normalized remaining time
  - factory_controllers: RenderAcceptedInviteNotice uses verified mapID when activityID is missing
  - AcceptedInviteNotice does not replay after challenge start
  - AcceptedInviteNotice does not replay via GROUP_ROSTER_UPDATE recovery after ClearAllState
  - LI.BuildSearchResultMemberBonuses resolves German Verstärkung only for Evoker
  - SeasonDebug dump fails closed when Blizzard season APIs are unavailable
  - HearthstoneDebug dump fails closed when toy APIs are unavailable
  - LI.BuildApplicantBonusBadge treats Devotion Aura and Atrophic Poison as utility
  - LI.BuildSearchResultBonusBadge accepts tuple spec IDs only for their matching class
  - LI.BuildSearchResultBonusBadge counts relevant non-utility bonuses as markers
  - LI.BuildSearchResultBonusBadge counts each non-stacking bonus only once
  - LI.UpdateButton renders search-result bonus markers as one right-aligned stack below the badge area
  - LI.ApplyApplicantBonusToMemberFrame writes applicant bonus markers next to the class badge and clears them
  - LI.BuildApplicantBonusMarkerBadge ignores applicant utility bonuses

### RULE-MAIN-UI-POSITION-LOCK
- Regelnummer: 55
- Status: aktiv
- Zusammenfassung: Die Main-UI kann ueber `lockMainFramePosition` oder die Slash-Commands `/isilive lock`, `/isilive unlock` und `/isilive resetui` gesperrt, entsperrt oder wieder auf die Bildschirmmitte zentriert werden; `resetui` setzt zusaetzlich die UI-Skalierung und die Hintergrund-Deckkraft auf ihre Default-Werte zurueck, zeigt den Default-Hinweis als separate Textzeile unter dem Button und fragt die Aktion vor dem Reset noch einmal bestaetigend ab. Bei aktivem Lock duerfen Frame und Drag-Handle keinen Positions-Drag starten und die gespeicherte Position bleibt unveraendert. Eine Aenderung der UI-Skalierung darf die Main-UI nicht auf dem Bildschirm verschieben: da `SetPoint`-Offsets in der Skalierung des Frames gemessen werden, muessen die gespeicherten Offsets beim Skalenwechsel mit `alteSkalierung / neueSkalierung` umgerechnet, sofort persistiert und die angedockten Begleitfenster benachrichtigt werden.
- Erforderliche Tests:
  - Settings panel defaults main frame position lock to enabled and persists unlocks
  - UI main frame drag lock blocks accidental movement until unlocked
  - UI main frame lock button toggles the drag lock state
  - Commands lock and unlock update main frame lock state
  - Commands resetui restores main frame defaults
  - ControllerWiring event handlers resolve main frame from mainUI fallback
  - UI scale change keeps the main frame at the same on-screen spot
  - Resize grip is hidden while the window position is locked

### RULE-RUNTIME-LOG-TRACE-DIAGNOSE
- Regelnummer: 56
- Status: aktiv
- Zusammenfassung: Runtime-Log-Eintraege werden nur bei aktivem Runtime-Logging geschrieben; jeder Eintrag traegt eine Sequenznummer, die auch ueber `/reload` hinweg monoton weiterzaehlt, und einen praezisen Zeitstempel, `[TAG] action`-Nachrichten werden zu `[TAG] event=action` normalisiert, teure Formatierung, Trace-Builder und die Aufloesung von Trace-Werten duerfen bei ausgeschaltetem Log oder deaktivierter Deep-Stufe nicht laufen (ein verdrahteter Logger ist kein aktiver Logger: Hot Paths pruefen `IsLevelEnabled` vorher), und der Logspeicher muss seine Tail-Reihenfolge und den festen Cap von 1500 Eintraegen auch bei grossen Log-, Sync- und Roster-Bursts behalten. Beim Start muessen uebergrosse persistierte oder mit einem alten Cap rotierte Ringe physisch auf die neuesten Eintraege verdichtet werden. Gefilterte Tails muessen alle noch im Ring gespeicherten Eintraege durchsuchen und duerfen aeltere Treffer nicht durch ein kleineres internes Suchfenster unterschlagen. Die Ausgabe von `log`/`qdebug`/`errorlog` darf nicht zurueck in den Runtime-Log fliessen (pro Befehl bleibt nur die `[CMD]`-Zeile), QDBG-Zeilen landen genau einmal im Runtime-Log, gespeicherte Texte behalten gueltiges UTF-8 (Spieler-/Realmnamen), ersetzen nur kaputte Bytefolgen durch `?` und entfernen WoW-Farb-/Link-/Textur-Markup sowie Zeilenumbrueche. Aktivierung und Stufe werden beim Laden immer auf aus/`normal` zurueckgesetzt; der `session_start`-Header traegt Version, Stufe, Cap und die relevanten Settings. Jeder `log*`-Handle, den die Factory an einen Controller uebergibt, muss von diesem auch gelesen werden. Wiederholte Sync-/LibKeystone-Nachrichten ohne Zustandsaenderung und Schritt-fuer-Schritt-Traces (Teleport-Button, Highlight) gehoeren auf die Deep-Stufe. Ein KillTrack-Driftbericht, den der ausgeschaltete Log verwirft, bleibt offen, bis er tatsaechlich geloggt wurde.
- Erforderliche Tests:
  - Sync deep payload formatting waits for consumed trace builders
  - Runtime log controller appends entries only when enabled
  - Runtime log controller prefixes entries with sequence and timestamp
  - Runtime log controller normalizes tag action messages to event field
  - Runtime log controller uses precise GetTime timestamp by default
  - Runtime log controller formats lazily only when enabled
  - Runtime log controller trace builder runs only when enabled
  - Runtime log controller writes session header only when enabling
  - Runtime log controller filters deep trace unless deep level is enabled
  - Runtime log controller preserves tail order across ring overwrite
  - Runtime log controller keeps cap and tail stable across 2000 entry burst
  - LogBuffer Normalize compacts an oversized rotated ring to newest entries
  - Runtime log controller normalizes persisted oversized storage to max entries
  - Architecture runtime log factory keeps the documented 1500 entry cap
  - Runtime log filtered tail searches the complete retained ring
  - Sync runtime logger keeps capped trace across 2000 message burst
  - Sync runtime trace logger passes a lazy builder to runtime logging
  - LFGDetect runtime trace logger passes a lazy builder to runtime logging
  - Group roster runtime logger stays capped across 2000 roster burst
  - Event handlers write ready check trace entries when runtime logging is available
  - Runtime log controller keeps UTF-8, drops broken bytes, UI markup and line breaks
  - Runtime log controller continues the sequence after a reload
  - factory composition root: log and errorlog dumps do not feed back into the runtime log
  - factory composition root: QDBG lines reach the runtime log exactly once
  - factory composition root: group roster trace skips resolution while the runtime log is off
  - factory composition root: LFGDetect builds no trace line while the runtime log is off
  - factory composition root: session_start header carries the settings snapshot
  - factory composition root: every log handle passed to a controller is read by it
  - factory composition root: roster panel actions are wired into the runtime log
  - KillTrack keeps a drift report pending while the runtime log drops it

### RULE-TESTMODE-DEMO-MODULE-VOLLSTAENDIG
- Regelnummer: 57
- Status: aktiv
- Zusammenfassung: Der Ingame-Testmodus muss beim Aktivieren die Demo-Daten fuer M+-Timer, Combat-CDs, den unteren M+-Forces-Tracker, Statsbox, Portal-Navigator, Centerbox-Portal mit Navigationszeile, Non-Mythic-Dungeon-Entry-Centerbox, M+-Forces-Nameplates/-Tooltip, spec-genaue LFG-Bonusmarker, isiLive-Nutzer-Marker im Dummy-Roster, Ready-Check-Hold-Zeilen, Share-Keys-Cooldown, Death-Alert-Preview, Power-Infusion-Preview, Sound-Preview und das verschiebbare Demo-Simulations-Tablet setzen, beim Deaktivieren wieder loeschen und im Dummy-Roster Multi-Kick-Extras fuer den Tooltip-Preview bereitstellen. Das Tablet muss auch ueber `/isilive sim` umschaltbar sein, darf nur lokale Vorschau-Hooks ausfuehren, muss nicht mehr vorhandene oder regelblockierte Pre-Accept-Invite-Simulationen sichtbar rot und textuell blockieren und darf keine echten Chatposts oder Gruppenaktionen senden. Seine Aktionsoberflaeche muss eine dauerhaft sichtbare Vollvorschau, kompakte Kategorien und einen getrennten Reset anbieten. Beim initialen und erneuten Andocken muss das Tablet aus den tatsaechlichen physischen Frame- und Sichtbereichsgrenzen zuerst die rechte Seite der Main-UI waehlen, bei dort fehlendem Platz links, danach unterhalb oder oberhalb ausweichen und an der Main-UI verankert bleiben. Solange es sichtbar und angedockt ist, muss dieselbe Platzpruefung nach einer geaenderten Main-UI-Position oder -Groesse, einer geaenderten Main-UI-Skalierung sowie einer geaenderten Sichtbereichsgroesse erneut laufen. Der Abstand zur Main-UI und die Korrektur, mit der das Tablet in den Sichtbereich geschoben wird, werden als `SetPoint`-Offsets am Tablet gesetzt und muessen deshalb ueber die Skalierung des Tablets umgerechnet werden, nicht ueber die des Ankers. Manuelles Ziehen muss diese Verankerung fuer die laufende Sitzung loesen und weitere automatische Neuberechnungen unterdruecken; die explizite Dock-Aktion muss sie mit derselben Platzpruefung wiederherstellen. Demo-Feature-Schalter duerfen nur temporaer fuer die Vorschau gesetzt werden und muessen die vorherigen User-Settings danach wiederherstellen. Die Nameplate-Demo darf die Nutzer-Settings fuer Prozentformat, Position, Schriftgroesse und Offsets nicht ueberschreiben. Wenn die Centerbox einen verifizierten mapID-Kontext und einen Activity-Kontext erhaelt, muss der Portalbutton den mapID-Kontext priorisieren. Die Centerbox-Portal- und Non-Mythic-Dungeon-Entry-Demos muessen im Demomodus parallel sichtbar sein und duerfen sich nicht gegenseitig verdraengen.
- Praezisierung (2026-11-04, Audit-Runde 7, F-1/F-4): Das per `/isilive sim` ohne Testmodus geoeffnete Tablet raeumt alles, was seine Aktionen gesetzt haben (Demo-Timer, Killtrack-, CD- und Feature-Daten, Nameplate-Testmodus, Settings-Overrides, Queue-Ziel), mit F3 und beim Schliessen ausserhalb des Test-/Demomodus wieder ab; ein ueberschriebenes echtes Queue-Ziel wird wiederhergestellt. Ein echtes `CHALLENGE_MODE_START` verwirft verbliebene Demo-Timer-Daten. Die verzoegerte Demo-CD-Vorschau wird nur geschrieben, solange ihre Demo-Generation aktuell ist.
- Erforderliche Tests:
  - TestMode exit in combat preserves the entire preview without cleanup callbacks
  - Factory test mode populates timer, cooldown and kill-track demo data
  - BuildDummyRoster dummies carry manifest spec IDs and isiLive markers
  - Factory demo simulation tablet builds safe actions and runs preview hooks
  - R7 F-1 closing the simulation tablet outside test mode restores the live state
  - R7 F-1 the tablet reset clears every tablet action and keeps the tablet open
  - R7 F-1 a real key start is not masked by a tablet's demo timer
  - R7 F-4 ending the demo timer before the deferred demo cooldowns land leaves none behind
  - Factory demo cleanup stops active preview sounds
  - Simulation tablet renders actions and runs only executable buttons
  - Simulation tablet toggles, hides stale buttons, and handles tooltip paths
  - Simulation tablet hover uses private tooltip without mutating buttons
  - Simulation tablet docks beside the live main frame with resolution-aware fallbacks
  - Simulation tablet category tabs keep the control surface compact
  - Simulation tablet drag detaches and Dock restores the responsive anchor
  - Simulation tablet reflows dock after anchor and viewport changes
  - Commands sim toggles the simulation tablet
  - Factory test mode shows portal navigator demo with matching header texts
  - MobNameplate.SetTestMode can render remaining percent from explicit demo map context
  - BuildDummyRoster keys follow the active season dungeon order
  - BuildDummyRoster drops dummy keys when the active season has no dungeons
  - Factory test mode does not resize the stats box font setting
  - Factory test mode temporarily enables notice demo settings
  - Demo dummy roster exposes multi-kick extras for tooltip preview
  - StatsBox uses explicit demo rows only while demo data is set
  - Center notice teleport button resolves directly from verified mapID
  - Center notice teleport button prioritizes verified mapID over unresolved activityID
  - factory_frame_bridge: Initialize forwards map teleport resolver to center notice

### RULE-MPLUS-TIMER-PEW-RESET
- Regelnummer: 58
- Status: aktiv
- Zusammenfassung: `CHALLENGE_MODE_COMPLETED` und `CHALLENGE_MODE_RESET` muessen den M+-Timer-Snapshot sofort vollstaendig wegraeumen (`completed=false`, `timer=0`, `timeLimit=0`, `keyLevel=0`, `deaths=0`) und die CD-Tracker-Zeile neu rendern, damit die Timer-Box nach abgeschlossenem oder abgebrochenem Key nicht mit veralteten Werten stehen bleibt. Derselbe Lifecycle-Refresh muss die sichtbaren Battle-Res- und Bloodlust-CD-Timer aus dem CD-Tracker-Runtimezustand loeschen; solange kein M+-Timer laeuft oder keine aktive Gruppe vorhanden ist, duerfen sichtbare CD-Tracker-Rescans diese BR-/BL-Timer nicht aus Live-API-Daten wiederherstellen. `PLAYER_ENTERING_WORLD` waehrend eines aktiv laufenden Keys (`running=true`) darf den Timer nicht stoppen und keine Zeitstaende zuruecksetzen; ein spaeteres `PLAYER_ENTERING_WORLD` nach bereits geloeschtem Snapshot bleibt wirkungslos. Ein `PLAYER_ENTERING_WORLD`-Uebergang von ausserhalb in eine Party-Instanz ohne aktiven Challenge-Kontext muss stale Challenge-, Battle-Res- und Bloodlust-Timer mit unterdrueckten Ready-Klaengen wegraeumen; derselbe Uebergang mit aktivem Challenge-Kontext darf keinen Reset synthetisieren.
- Erforderliche Tests:
  - mplus_timer: world entry never resurrects a completed or reset run from stale APIs
  - Mplus stress: pending cooldown burst stays cleared after key reset and group exit
  - Mplus stress: pending cooldown burst stays cleared after key completion and group exit
  - mplus_timer: CHALLENGE_MODE_COMPLETED wipes timer, deaths, and time limits
  - mplus_timer: PLAYER_ENTERING_WORLD stays cleared after completed key reset
  - mplus_timer: PLAYER_ENTERING_WORLD is a no-op while the key is still running
  - mplus_timer: PLAYER_ENTERING_WORLD before any key is a no-op
  - mplus_timer: CHALLENGE_MODE_RESET wipes timer, deaths, and time limits
  - Event handlers refresh CD tracker on challenge completion and reset
  - PLAYER_ENTERING_WORLD resets stale challenge timers on inactive instance entry
  - PLAYER_ENTERING_WORLD keeps active challenge instance entry from resetting timers
  - PLAYER_ENTERING_WORLD keeps repeated in-instance CD refresh unsuppressed
  - CdTracker ClearRuntimeData wipes Battle Res and Bloodlust state
  - Factory CD refresh resets visible Battle Res and Bloodlust timers when key ends

### RULE-MPLUS-KILLTRACKER-PREKEY-ZIEL
- Regelnummer: 59
- Status: aktiv
- Zusammenfassung: Der untere M+-Killtracker darf vor Key-Start einen verifizierten Dungeon zentriert als Banner ueber der gesamten Zeile anzeigen (Outline-Schrift 11 pt auf einem Overlay-Frame ueber dem Banner, Keystufe 4 Pixel hinter dem Namen; ein laufender Key zeigt keinen Namen auf dem Balken), sobald die Target-Dungeon-Aufloesung einen konkreten Namen liefert; die Keystufe darf nur als farbiger Zusatz erscheinen, wenn sie positiv verifiziert als ganze Zahl vorliegt. Rohe Titel-Strings des Gruppen-Erstellers oder unverarbeitetes Blizzard-Keystone-Markup duerfen nicht in das Keystufe-Feld geschrieben werden. Die Vor-Key-Anzeige bleibt auch nach dem Einsetzen des Keystones (Challenge-Modus aktiv) samt Keystufe, Puls und Goldflaeche stehen, bis aktive Prozentdaten vorliegen; ab dem Einsetzen hat die Keystufe aus dem M+-Timer Vorrang vor der Target-Keystufe. Der Killtracker liest sein Ziel ueber `GetKillTrackTargetDungeonInfo`: zuerst die aktive Challenge-Map, dann das Status-Ziel, dann das beim Betreten des Ziel-Dungeons gemerkte Ziel (Name und Keystufe, gemerkt in `CheckIfEnteredTargetDungeon` bevor LFG- und Queue-Ziel geloescht werden), solange der Spieler in dieser Instanz ist. Sobald fuer eine Challenge-Map Prozentdaten aktiv waren, entfaellt das gemerkte Ziel; der laufende Key (Name und Timer-Keystufe) wird gemerkt und bleibt nach Abschluss oder Abbruch ruhig auf dem Balken stehen (`finished`: ohne Goldflaeche, Lichtstreifen und Puls), bis der Spieler die Instanz verlaesst (wowsim-Szenario `killtrack_dungeon_entry`). Das Merken des laufenden Keys haengt nicht am Rendern des Balkens, der bei aktiven Prozentdaten kein Ziel liest: jede KillTrack-Aktualisierung merkt den laufenden Key, auch bei geschlossenem Fenster (wowsim-Szenario `language_dungeon_names`). Solange die Vor-Key-Anzeige sichtbar ist, pulsieren Name und Keystufe gemeinsam ueber einen eigenen Frame (Alpha 1 bis 0,35, BOUNCE, 0,8 Sekunden); der Puls laeuft nur, solange der Frame sichtbar ist (Regel 168), und bleibt bei reduzierter Bewegung aus. Solange das Ziel vor Key-Start angezeigt wird, liegt ueber dem leeren Balken eine Goldflaeche in voller Breite (`MPLUS_PREKEY_READY_FILL`) und ein 36 Pixel breiter Lichtstreifen mit weichen Kanten (`MPLUS_PREKEY_SHIMMER`, additiv) laeuft in 2,4 Sekunden einmal ueber den Balken und wiederholt sich; der Streifen ist ein Kind des clippenden Balken-Containers, laeuft nur bei sichtbarem Frame (Regel 168) und entfaellt bei reduzierter Bewegung. Ohne Ziel bleibt der Balken schlicht dunkel. Sobald aktive Prozentdaten vorliegen, verschwinden Goldflaeche und Lichtstreifen, der Puls stoppt und die Anzeige ist wieder voll deckend. Bei aktiven Prozentdaten zeigt der Balken weder Dungeonname noch Keystufe, damit Forces und Zeit-Tempo-Badge den ganzen Balken haben (User-Entscheidung 2026-11-06). Die Demo zeigt nur den laufenden Key (blauer Balken ohne Name); die Simulations-Tablet-Aktion C5 (`SIM_ACTION_C5_TITLE`, M+-Reiter) zeigt den Zustand vor Key-Start, indem sie das Demo-Ziel samt Demo-Keystufe (+15, `ctx._demoTargetKey`) setzt, die M+-Timer-Demo leert und den Killtracker auf inaktiv stellt; `GetStatusTargetDungeonInfo` nutzt die Demo-Keystufe nur als letzten Fallback und nur fuer dieselbe mapID, jede echte Quelle hat Vorrang, und das Verlassen der Vorschau loescht sie; C1 stellt den laufenden Key wieder her.
- Erforderliche Tests:
  - UpdateKillTrackRow renders verified target key on the bar before challenge start
  - UpdateKillTrackRow renders literal pipe characters in verified pre-key dungeon names
  - UpdateKillTrackRow renders verified pre-key dungeon when level is unresolved
  - UpdateKillTrackRow drops raw level text when no numeric level resolves
  - factory_controllers.status: GetStatusTargetDungeonInfo carries LFG level markup when numeric level is unresolved
  - factory_controllers: direct-push persists accepted target for killtracker refresh
  - UpdateKillTrackRow keeps the target key after challenge start until percent data is active
  - UpdateKillTrackRow prefers the inserted key level over the target level before start
  - UpdateKillTrackRow keeps a finished key steady on the plain bar
  - UpdateKillTrackRow fills the bar after the pre-key target display
  - CreateKillTrackRow groups the pre-key target under one pulse frame
  - UpdateKillTrackRow clears the dungeon from the bar once the key runs
  - UpdateKillTrackRow glows the empty bar gold with a light sweep until the key starts
  - Simulation tablet before-key-start action idles the timer and keeps the demo target
  - factory_controllers.status: GetStatusTargetDungeonInfo uses the demo target level only as last fallback
  - UpdateKillTrackRow shows no dungeon name on the bar during a running key
  - UpdateKillTrackRow keeps the pre-key target steady with reduced motion
  - Killtracker keeps the finished key's dungeon and level although the bar skipped it during the key

### RULE-MPLUS-KILLTRACKER-LIVE-FORCES-REFRESH
- Regelnummer: 60
- Status: aktiv
- Zusammenfassung: Der M+-Killtracker muss nach `PLAYER_REGEN_ENABLED` die Live-Scenario-Daten erneut lesen, den sichtbaren Gesamtfortschritt sofort aktualisieren und die aktualisierte Rohmenge als Basis fuer den naechsten Pull verwenden. Solange der Key aktiv ist, muss auch der Killtracker-Refresh-Ticker Live-Scenario-Daten neu lesen, bevor er die UI benachrichtigt. Zugriffe auf `C_ScenarioInfo` muessen ueber den geschuetzten optionalen Globalzugriff und `pcall` laufen; fehlende, fehlerhafte, ungueltige oder geheime Step-/Criteria-Daten bleiben unresolved und duerfen den letzten verifizierten Killtracker-Snapshot weder loeschen noch durch synthetische Nullwerte ersetzen. Das gilt ausdruecklich auch, wenn `quantityString` und `quantity` gleichzeitig unlesbar sind: dann bleibt der vollstaendige vorherige Snapshot stehen, einschliesslich des bereits gelesenen Gesamtwerts: Rohmenge, Gesamtwert und Prozentwert werden nur gemeinsam fortgeschrieben, damit kein in sich widerspruechlicher Zwischenstand entsteht. Dasselbe gilt fuer `C_ChallengeMode.GetActiveChallengeMapID`: Nur eine saubere Antwort ohne positive Map-ID bestaetigt, dass kein Key laeuft; fehlende API, Fehler, secret oder ein unerwarteter Typ lassen Snapshot und Ticker unveraendert, bis ein gueltiger Read gelingt oder `CHALLENGE_MODE_COMPLETED`/`CHALLENGE_MODE_RESET` den Lauf beenden. `CHALLENGE_MODE_START` verwirft einen vorherigen Snapshot immer, bevor gelesen wird. Die verzoegerte Nachanzeige nach Kampfende darf ausschliesslich das Zeitfenster beenden, fuer das sie selbst geplant wurde; ein erneuter Pull innerhalb des Fensters uebernimmt die Anzeige, und der aeltere Callback muss wirkungslos bleiben.
- Erforderliche Tests:
  - Mplus stress: 10000 unavailable scenario reads preserve the verified key snapshot
  - Mplus stress: visible five minute key refreshes forces without full roster renders
  - PLAYER_REGEN_ENABLED refreshes live forces before the next pull starts
  - refresh ticker callback reads live forces and notifies subscribers while state is active
  - KillTrack preserves verified live forces when scenario step reads fail
  - KillTrack preserves verified live forces when scenario criteria are unreadable
  - KillTrack keeps the verified count when both quantity sources are secret
  - KillTrack keeps the whole snapshot when a masked update carries a new total
  - KillTrack keeps the verified run through an unreadable challenge map and recovers
  - KillTrack run end clears the snapshot and the ticker while the map is unreadable
  - KillTrack start does not carry an old snapshot into a run with an unreadable map
  - KillTrack keeps the new pull visible when the previous grace callback fires
  - Architecture combat utility refresh keeps hidden Mythic+ pre-render without visible full render

### RULE-LFG-INVITE-LISTE-KEIN-GUESSING
- Regelnummer: 61
- Status: aktiv
- Zusammenfassung: Die verworfene LFG-Invite-Liste bleibt entfernt. Es gibt kein Invite-Listen-Modul, keinen TOC-Eintrag, kein Settings-Control, kein SavedVariable-Feld und kein Runtime-Wiring. `LFG_LIST_APPLICATION_STATUS_UPDATED` darf keine Invite-Listenverarbeitung ausloesen; die bestehende LFGDetect-/Queue-Verarbeitung fuer sichtbare, positive Status-Events bleibt davon unberuehrt.
- Erforderliche Tests:
  - DBSchema.Sanitize fills all defaults on an empty db
  - DBSchema.GetKnownFieldNames includes core persistent fields
  - Settings panel keeps the removed LFG invite list out of the UI
  - Architecture removed LFG invite list modules stay absent from TOC and harness
  - ConfigBuilders hidden gate keeps LFG status blocked
  - APPLICATION_STATUS_UPDATED does not forward removed invite-list handling

### RULE-RURU-KYRILLISCHER-UI-FONT
- Regelnummer: 62
- Status: aktiv
- Zusammenfassung: Bei aktivierter Addon-Sprache `ruRU` muessen lokalisierte Hauptfenster-Texte und gefittete Button-Labels einen kyrillisch-faehigen WoW-Font verwenden. Addon-eigene sichtbare FontStrings und private isiLive-Tooltips, die lokalisierte Strings, Blizzard-API-Daten, Spieler-/Realmnamen, Dungeon-/Mapnamen oder andere konkrete UI-Payload-Strings mit kyrillischen UTF-8-Zeichen rendern, muessen vor dem Schreiben des Textes auf einen kyrillisch-faehigen Font wechseln, damit russische Strings auch auf nicht-russischen Clients nicht als Platzhalterkaestchen gerendert werden. Blizzard-eigene Fenster werden von dieser Regel nicht umgebaut. Nicht ueberschriebene Locales und nicht-kyrillische Payload-Texte duerfen ihren bestehenden Font unveraendert behalten beziehungsweise nach einem vorherigen kyrillischen Payload wiederherstellen. Eine vom Nutzer gewaehlte, als kyrillisch-faehig markierte Schrift (Roboto, Arial Narrow) erfuellt diese Anforderung selbst und wird weder durch das Locale-Override noch durch das Kyrillisch-Veto ersetzt.
- Erforderliche Tests:
  - UICommon.GetPreferredFontPath keeps a Cyrillic-capable pick under ruRU
  - UICommon.ApplyReadableFontForText keeps Roboto for Cyrillic text
  - UICommon.ApplyReadableFontForText still vetoes the template font for Cyrillic text
  - UICommon.ApplyLocaleFont uses Cyrillic-capable font for ruRU addon locale
  - UICommon.ApplyLocaleFont leaves non-overridden locales unchanged
  - UICommon.ApplyReadableFontForText uses Cyrillic-capable font for Cyrillic payload text
  - UICommon.ApplyReadableFontForText restores the baseline font after Cyrillic payload text clears
  - UICommon.SetReadableText applies Cyrillic-capable font before writing Cyrillic text
  - UICommon private tooltip lines use Cyrillic-capable font for Cyrillic payload text
  - Center notice rich field values use Cyrillic-capable font for Cyrillic leader names
  - Roster render uses Cyrillic-capable font for Cyrillic player names
  - UpdateKillTrackRow uses Cyrillic-capable font for verified Cyrillic dungeon names
  - RosterLayout SetFlatButtonText uses ruRU font override before fitting Cyrillic labels
  - RosterLayout SetPanelHeaderText fits ruRU headers to fixed roster columns

### RULE-MPLUS-MARKER-SECURE-WORLDMARKER
- Regelnummer: 63
- Status: aktiv
- Zusammenfassung: Die M+Marker-Leiste muss ihre Buttons als `SecureActionButtonTemplate` mit nativen Worldmarker-Attributen konfigurieren: `type="worldmarker"` und `marker=<id>` muessen auf dem Button selbst gesetzt sein, `action1="set"` setzt per Linksklick und `action2="clear"` loescht per Rechtsklick. Die sicheren Klickflaechen muessen per Frame-Level ueber konkurrierenden UI-Sibling-Frames liegen. Die Runtime darf dafuer keine geschuetzten Marker-APIs direkt aufrufen.
- Erforderliche Tests:
  - M+Marker buttons use native world-marker secure attributes
  - TAINT: M+Marker buttons stay secure world-marker buttons and touch no protected globals

### RULE-RELOAD-ROSTER-MIRROR-SIGNATUR
- Regelnummer: 64
- Status: aktiv
- Zusammenfassung: Der Reload-Roster-Mirror darf verifizierte Gruppenanzeigedaten nach `/reload` nur dann in den Runtime-Roster vorbefuellen, wenn die aktuelle Gruppensignatur aus den konkret lesbaren `player`/`partyN`-Mitgliedern exakt der gespeicherten Signatur entspricht. Der verifizierte aktuelle Gruppen-Ziel-Key mit Dungeon-mapID, Dungeonname und optionaler positiver numerischer Keystufe oder exaktem Leveltext darf nur mit derselben Signatur gespeichert und wiederhergestellt werden. Bei fehlender, unvollstaendiger oder abweichender Signatur muss der gespeicherte Mirror verworfen werden. Ein erfolgreicher Mirror-Restore einer bestehenden Gruppe darf keine Queue-Capture-, Queue-Announce-, Auto-Open- oder Group-Join-Notice-Sideeffects ausloesen. Kick-Zustaende duerfen nicht aus dem Reload-Roster-Mirror wiederhergestellt werden. Nach einer erfolgreichen Vorbefuellung muss der normale Live-Sync-Refresh weiter angefordert werden.
- Erforderliche Tests:
  - Reload roster mirror restores verified data when group signature matches
  - Reload roster mirror restores verified target key when group signature matches
  - Reload roster mirror suppresses group-join side effects outside active key
  - Reload roster mirror is discarded when group signature differs
  - factory_controllers.status: reload roster target snapshot restores target level before roster owner
  - DBSchema.Sanitize gives each db an isolated reload roster mirror

### RULE-STATS-BOX-LIVE-QUELLE
- Regelnummer: 65
- Status: aktiv
- Zusammenfassung: Die eigenstaendige Spieler-Stats-Box darf Attribute, Combat-Ratings und Prozentwerte ausserhalb des expliziten Ingame-Demomodus nur anzeigen, wenn der jeweilige Wert direkt aus einer erfolgreichen Blizzard-Live-API-Lesung stammt; fehlende API-Werte bleiben unsichtbar und werden nicht durch Default-, Cache- oder Guess-Werte ersetzt. Der Ingame-Demomodus darf ausdruecklich markierte Demo-Zeilen anzeigen, muss diese beim Verlassen wieder entfernen und danach zur Live-API-Sammlung zurueckkehren. Als Secret Value markierte API-Werte duerfen fuer die Anzeige nur direkt per `string.format` in Text gewandelt werden; Lua-Arithmetik, `tonumber` oder Vergleiche auf diesen Secret Values sind verboten. Bei Klassen mit eindeutigem Primärstat wird dieser ueber den live gelesenen Klassentoken bestimmt; bei Hybridklassen wird der Primärstat nur bei exakt gelesener Spezialisierungs-ID angezeigt. Sichtbare Stat-Labels bleiben feste Kurzlabels und werden ausschliesslich aus den gemeinsamen Locale-Tabellen (`STATS_LABEL_*` in `locale/isiLive_texts_<tag>.lua`) bezogen, nicht aus modul-lokalen Sprachtabellen; die aktive Locale wird dabei ueber die gemeinsame Aufloesungskette `UICommon.ResolveActiveLocale` bestimmt und pro Sammellauf genau einmal aufgeloest statt pro Zeile. Fehlen die Locale-Tabellen, faellt die Anzeige auf die festen englischen Kurzlabels zurueck statt auf den Rohschluessel. Bei explizitem Addon- oder Test-Locale `deDE` muessen Beweglichkeit `Beweg`, Krit `Krit`, Tempo `Tempo`, Meisterschaft `Meist`, Vielseitigkeit `Versa` und Haltbarkeit `Haltb` anzeigen, waehrend alle anderen Labels und Locales ihre bisherigen Kurzformen behalten. Leech, Speed, Haltbarkeit, Ausdauer und Vermeidung sind einzeln per Settings abschaltbar; Leech und Speed sind standardmaessig aktiv, Haltbarkeit, Ausdauer und Vermeidung sind standardmaessig deaktiviert. Abgeschaltete optionale Zeilen duerfen keine zugehoerigen Live-APIs lesen und bleiben unsichtbar. Der Anzeige-Modus `both` zeigt Werte und Prozente, `value` zeigt nur Werte, und `percent` zeigt nur Prozente; im Prozent-Modus muessen Zeilen ohne direkt gelesenen Prozentwert unsichtbar bleiben, statt einen Prozentwert zu raten. Stat-Labels, Werte und Prozentwerte stehen rechtsbuendig, sichtbare Stats nutzen eine feste Blizzard-like Farbpalette, sichtbare Zeilen nutzen eine dezente Hintergrundtoenung aus derselben festen Palette, Primärstat-Zeilen nutzen dabei eine staerkere Toennung als Sekundaerzeilen, und die Werte-Prozent-Trennlinie muss unsichtbar bleiben. Entsperrte Stats-Boxen duerfen auf Hover ihre Hintergrunddeckkraft bis zu einer niedrigen Mindestdeckkraft anheben, die Box darf keine Titelzeile rendern, alle sichtbaren Texte nutzen einen kontrastreichen dunklen Schatten ohne Outline, und die Werte-Spalte darf bei drei-, vier- und fuenfstelligen direkt gelesenen Zahlen nicht unter ihre kompakte Mindestbreite schrumpfen; Ausdauer-Zeilen ohne Prozentwert muessen ihren vollstaendigen Wert in derselben Werte-Spalte zeigen, und die Prozent-Spalte darf dadurch fuer nachfolgende Prozentzeilen nicht zeilenweise verschoben werden. Die Prozent-Spalte darf nicht unter ihre kompakte Mindestbreite fuer `(999.99%)` schrumpfen, damit Prozentwerte ueber `100.00%` keinen Zeilenumbruch erzeugen. Die Box ist rahmenlos, standardmaessig aus, nur bei `statsBoxEnabled=true` sichtbar, ueber `statsBoxLocked` gegen Positions-Drag sperrbar, ihre Hintergrund-Deckkraft ist ueber `statsBoxBgAlpha` separat steuerbar, ihre Schriftgroesse und Box-Geometrie sind ueber `statsBoxFontSizeOffset` von `-3` bis `+3` relativ zum Default `0` gemeinsam steuerbar, ihr Hintergrund passt sich an die tatsaechlich gerenderten sichtbaren Textgrenzen an, als Secret Value maskierte FontString-Breitenmessungen duerfen nicht ausgewertet werden und nutzen stattdessen die letzte verifizierte Messung oder kompakte feste Spaltenbreiten, und ihre gespeicherte Position liegt in `statsBoxPosition` ohne die Main-UI-Position zu veraendern.
- Ersetzte Festlegung (0.9.363, 2026-08-02): zuvor "Sichtbare Stat-Labels sind feste englische Kurzlabels ohne Locale-Varianten." Auf ausdruecklichen User-Wunsch zeigt `deDE` jetzt eigene Kurzformen; die Labels wurden dabei aus dem UI-Modul in die gemeinsamen Locale-Tabellen verschoben, damit Locale-Drift- und Dead-Key-Gate sie sehen und der dokumentierte Sprach-Workflow sie erfasst. Alle uebrigen Locales behalten die bisherigen Kurzformen.
- Erforderliche Tests:
  - StatsBox disabled event bursts collect no stats and player updates avoid forced layout
  - StatsBox renders class primary stat and directly observed secondary values
  - StatsBox resolves hybrid primary stat only from exact specialization
  - StatsBox resolves the primary stat of every manifest spec exactly like the former tables
  - Spec coverage gate passes on the shipped data, kick tracker and runtime modules
  - Spec coverage gate flags a literal spec-ID table outside data/ but not other number keys
  - StatsBox uses requested German short labels and fixed fallback labels
  - StatsBox short labels resolve the shared locale chain once per collect pass
  - StatsBox short labels fail closed when locale tables are unavailable
  - StatsBox restores and saves its own position independently
  - StatsBox lock blocks dragging without changing its saved position
  - Settings panel exposes stats box position lock toggle
  - StatsBox applies enabled toggle and background opacity without a border
  - StatsBox renders distinct stat row tints without a border
  - StatsBox keeps value-percent separator hidden while preserving row highlight and hover affordance
  - StatsBox applies font size offset from settings
  - roster_tooltip: private tooltip batches layout once with a linear measurement budget
  - StatsBox applies high contrast text shadow
  - StatsBox renders labels and values right-aligned
  - StatsBox keeps value column stable for four-digit stats
  - StatsBox keeps stamina value column stable without percent text
  - StatsBox keeps percent column stable for 999.99 percent
  - StatsBox fits background to rendered text bounds
  - StatsBox ignores secret text width measurements
  - StatsBox reads haste percent from player spell haste
  - StatsBox renders stamina durability and avoidance from direct APIs
  - StatsBox optional row toggles suppress configured rows
  - StatsBox optional row defaults show leech and speed only
  - StatsBox display mode renders values only or percentages only
  - Settings panel exposes stats box detail checkboxes and display mode
  - StatsBox applies distinct fixed stat colors
  - StatsBox formats secret API values without arithmetic
  - StatsBox uses explicit demo rows only while demo data is set

### RULE-MOVABLE-UI-SCREEN-CLAMP
- Regelnummer: 66
- Status: aktiv
- Zusammenfassung: Alle frei verschiebbaren isiLive-Fenster muessen per Screen-Clamp an den WoW-Sichtbereich gebunden sein; beim Ziehen duerfen die Fensterraender nicht ausserhalb des WoW-Fensters verschwinden. Dies gilt fuer Main-UI, Stats-Box, den Karten-Stapel (Regel 242; Center-Notice, Portal-Navigator und Talent-/Beute-Check werden darin als ein Stapel gezogen und geklemmt) und Demo-Simulator; der Minimap-Button bleibt an seine eigene Minimap-Kreis-Draglogik gebunden.
- Ersetzte Festlegung (Benutzerentscheidung 2026-11-12, Regel 242): "Dies gilt fuer Main-UI, Stats-Box, Center-Notice, Portal-Navigator und Demo-Simulator". Die Karten werden nicht mehr einzeln, sondern als ein Stapel gezogen; der Stapel ist geklemmt.
- Erforderliche Tests:
  - UI main frame is clamped to the WoW screen while movable
  - StatsBox clamps its movable frame to the screen
  - Notice movable frames are clamped to the WoW screen
  - Card stack drag moves the whole stack and every card keeps its slot
  - Architecture portal navigator notice owns portal construction behind Notice facade
  - Simulation tablet reapplies screen clamp after dynamic height changes
  - Simulation tablet drag detaches and Dock restores the responsive anchor

### RULE-ESC-ADDON-PANEL-NUR-AKTIVIERTE-ADDONS
- Regelnummer: 67
- Status: aktiv
- Zusammenfassung: Das ESC-Addons-Panel darf einen Shortcut-Button anzeigen, wenn das Ziel-Addon installiert und auf dem aktuellen Charakter aktiviert ist. Laesst sich der aktuelle Charaktername nicht aufloesen, etwa weil WoW 12.0 die Unit-Lesungen im geschuetzten ESC-Kontext maskiert, gilt auch die globale Enable-State-Rueckgabe `Some` als aktivierter Zustand; der Shortcut bleibt sichtbar und der Klickpfad loest den Enable-State erneut auf und faellt dort geschlossen aus. Ist ein externes Ziel-Addon beim Klick noch nicht geladen, muss der Klickpfad das Addon verifiziert laden und erst danach dessen registrierten Slash-Alias ausfuehren. Der externe Slash-Dispatch darf erst laufen, nachdem `GameMenuFrame` als geschlossen beobachtet wurde, und muss den registrierten `SlashCmdList`-Handler in Blizzard-kompatibler Form mit Argumentstring und Standard-Chat-EditBox aufrufen. Wenn der registrierte Slash-Alias unmittelbar nach einem verifiziert geladenen Ziel-Addon noch fehlt, darf der Klickpfad eine kurze begrenzte Retry-Kette nur fuer denselben exakten Slash-Alias starten. Wenn das Laden fehlschlaegt, nach den begrenzten Retries kein registrierter Slash-Alias existiert oder ein registrierter Handler fehlschlaegt, bleibt der Klick wirkungslos. Der isiLive-eigene Shortcut darf stattdessen direkt die isiLive-Settings oeffnen und darf keinen Self-Load versuchen.
- Ersetzte Festlegung (0.9.365, 2026-08-02): zuvor "Eine globale Enable-State-Rueckgabe `Some` reicht ohne konkrete aktuelle Charakterzuordnung nicht als aktivierter Zustand." Diese Verengung liess in WoW 12.0 das komplette ESC-Addons-Panel verschwinden: sobald `UnitExists` beziehungsweise `UnitName` maskiert oder nicht verfuegbar zurueckkamen, meldete jedes charakterbezogen aktivierte Addon `Some`, die Eintragsliste wurde leer und das Panel wurde gar nicht erst gebaut. Der Sichtbarkeitsfilter darf nur grosszuegig sein; die verbindliche Pruefung bleibt im Klickpfad.
- Erforderliche Tests:
  - UI third game-menu addon panel shows installed and enabled addon shortcuts
  - UI third game-menu addon panel survives an unresolvable current character
  - UI third game-menu addon shortcut loads enabled addon before running slash
  - UI third game-menu addon shortcut uses current-character enable state
  - UI third game-menu addon shortcut accepts character-scoped enabled state
  - UI third game-menu addon panel hides addons enabled only on another character
  - UI third game-menu isiLive shortcut can use direct settings action without self-load
  - UI third game-menu addon shortcuts resolve registered slash aliases and arguments
  - UI third game-menu addon shortcut repeatedly invokes the verified slash handler
  - UI third game-menu addon shortcut retries briefly when loaded addon registers slash late
  - UI third game-menu addon shortcut retry path is shared by supported external addons
  - UI third game-menu addon shortcut waits until the game menu is closed before slash dispatch
  - UI third game-menu addon close-before-slash path is shared by supported external addons
  - UI third game-menu addon shortcut passes the default chat edit box to slash handlers
  - UI third game-menu addon shortcut does not fall back to chat edit when handler fails
  - Commands settings opens the settings panel
  - UI third game-menu addon panel stays hidden when no supported addon is enabled
  - Architecture game menu panel owns generic button construction and layout

### RULE-LFG-KLASSENBONUS-HERZCHEN-NICHT-STAPELND
- Regelnummer: 68
- Status: aktiv
- Zusammenfassung: Die LFG-Klassenbonus-Pluszeichen duerfen nur relevante nicht-Utility-Gruppenboni zaehlen, die fuer den eingeloggten Spieler wirksam sind. Gleiche nicht stapelnde Buffs zaehlen pro Suchergebnis nur einmal, auch wenn mehrere Gruppenmitglieder denselben Buff liefern. Utility-Effekte wie PI, BL, BR, Devotion Aura und Atrophic Poison duerfen in Tooltips sichtbar bleiben, erzeugen aber keine Pluszeichen. Applicant-Zeilen muessen relevante Pluszeichen als grüne Texturmarker direkt rechts neben dem Klassenbadge rendern und dafuer echte Texturen aus der Datei `Interface\AddOns\isiLive\media\plus_bonus_green.tga` verwenden; der WoW-API-Pfad darf extensionless `Interface\AddOns\isiLive\media\plus_bonus_green` sein, aber FontString-Markup oder Font-Glyphen sind fuer Applicant-Zeilen verboten. Roster-Zeilen muessen dieselben relevanten grünen Bonus-Pluszeichen direkt am Spielernamen rendern, wenn die Roster-Klasse aus einem verifizierten Klassen-Token oder Blizzard-Klassennamen aufgeloest wurde; eine Spec-ID darf nur beruecksichtigt werden, wenn sie zur verifizierten Klasse passt. Der Roster-Mouseover muss fuer dieselbe verifizierte Roster-Klasse und dieselbe passende Spec-ID die konkreten gruenen Pluszeichen-Boni plus PI/BR/BL als lokalisierte Bonuszeile anzeigen, darf PI/BR/BL aber nicht als Pluszeichen zaehlen und muss durch denselben Buff-Rating-Schalter deaktiviert werden. Boni, die jede Spezialisierung einer Klasse liefert, gehoeren ins Klassenprofil, nicht an Spec-IDs, weil Suchergebnisse und Roster-Zeilen vor dem Inspect oft keine Spec-ID tragen; deshalb steht Hunter-BL (0.9.510) auf Klassenebene und nur Augmentation (Ebon Might) behaelt einen Spec-Bonus. Applicant-Zeilen duerfen Sprachflaggen nur anzeigen, wenn die Sprache aus dem konkreten Bewerber-Realm oder dem lokalen Realm verifiziert aufgeloest wurde; beim Ausblenden oder bei wiederverwendeten Blizzard-Bewerberzeilen muss der urspruengliche Namensanker wiederhergestellt werden. Der Settings-Schalter fuer die Buff-Rating-Pluszeichen ist standardmaessig aktiv, kann die Anzeige ein- und ausschalten und muss lokalisiert mit untereinander stehenden fix grossen Pluszeichen-Textur-Beispielzeilen erklaeren, dass 1/2/3/4 Pluszeichen einen, zwei, drei beziehungsweise vier oder mehr relevante Buffs bedeuten. Beim Programmieren werden Deutsch und Englisch gepflegt; weitere vorbereitete Locales duerfen bis zur Nachbearbeitung englischen Fallback verwenden oder nachbearbeitete Uebersetzungen tragen. Jede Locale-Beschreibung muss die Datei `media/plus_bonus_green.tga` als Textur verwenden und darf keine instabilen Font-Pluszeichen-Glyphen verwenden.
- Ersetzte Festlegung (0.9.440, 2026-10-20): "Die LFG-Klassenbonus-Rauten"; auf erneuten Benutzerwunsch werden die Rauten durch gruene Pluszeichen mit heller Glanzkante und weichem Leuchthof in derselben Markerflaeche ersetzt. Das blaue Verbindungssymbol bleibt unveraendert.
- Ersetzte Festlegung (0.9.440, 2026-10-20): "Die LFG-Klassenbonus-Herzchen duerfen nur relevante nicht-Utility-Gruppenboni zaehlen"; auf Benutzerwunsch ersetzen gruene Rauten die Bonus-Herzen und ein blaues Verbindungssymbol das Sync-Herz. Zaehllogik, Sichtbarkeitsregeln und Position vor der Krone bleiben erhalten.
- Erforderliche Tests:
  - Roster utility markers ship transparent plus and connection textures
  - LFG bonuses refresh changed search results and the player spec without flushing flags
  - LFG applicant row rendering reads each member once and skips unowned tooltips
  - LFG Augmentation spec text uses the client name on every supported locale and fails closed
  - Architecture LFG bonus model owns guarded bonus classification behind LFGFlags facade
  - Architecture LFG view hooks own Blizzard frame lifecycle behind LFGFlags facade
  - LFG view hooks wire recycled applicant frames and Blizzard viewer callbacks
  - LI applicant helper fallbacks resolve nested ids anchors texture owners and marker cleanup
  - LFG bonus profile classifies every manifest spec exactly like the former lists
  - LFG spec bonus class gate stays limited to the specs with spec-level bonuses
  - LI.HideApplicantProvingGroundTooltipLines hides the localized title and following score
  - LI.BuildApplicantBonusBadge treats Devotion Aura and Atrophic Poison as utility
  - LI.BuildSearchResultBonusBadge counts relevant non-utility bonuses as markers
  - LI.BuildSearchResultBonusBadge counts each non-stacking bonus only once
  - LI.ApplyApplicantBonusToMemberFrame writes applicant bonus markers next to the class badge and clears them
  - LI.HookApplicantButton applies bonus markers to visible applicant member frames
  - LI.ApplyApplicantBonusToMemberFrame anchors applicant markers to the visible name when no class icon exists
  - LI.ApplyApplicantBonusToMemberFrame resolves localized applicant class names through Blizzard tables
  - LI.ApplyApplicantBonusToMemberFrame creates applicant marker textures on parent when member cannot
  - LI.ApplyApplicantFlagToMemberFrame renders applicant language flag beside the name
  - LI.ApplyApplicantFlagToMemberFrame creates applicant flag texture on parent when member cannot
  - LI.BuildApplicantBonusMarkerBadge ignores applicant utility bonuses
  - LI.BuildRosterBonusTooltipLine lists green-heart buffs plus BL, BR, and PI
  - LI.BuildRosterBonusTooltipLine respects disabled group-bonus setting
  - Roster render appends green bonus-heart marker for relevant roster class buffs
  - Roster render hides green bonus-heart marker when group-bonus setting is disabled
  - roster_tooltip: ShowRosterInfoTooltip renders green-heart class buff details
  - Settings LFG group-bonus checkbox persists and invokes live toggle callback
  - Settings display checkboxes render descriptions below options and refresh localized text
  - Locale LFG group-bonus settings strings support prepared fallbacks and post-edited translations

### RULE-LFG-GRUPPENBEITRITT-CENTERBOX-VERIFIZIERT
- Regelnummer: 69
- Status: aktiv
- Zusammenfassung: Nach einem LFG-Gruppenbeitritt darf die Accepted-Invite-Fallback-Centerbox mit Portalbutton auch dann erscheinen, wenn kein `LFG_LIST_APPLICATION_STATUS_UPDATED=inviteaccepted` beim Accepted-Invite-Pfad angekommen ist, aber bereits ein verifizierter lokaler Ziel-Dungeon-Kontext (`ResolveLocalStatusTargetMapID` plus Status-Dungeon-Info) vorliegt und `groupJoinNoticeEnabled` nicht deaktiviert ist. Die Fallback-Centerbox darf keinen Dungeon, keine Keystufe, keinen Gruppentitel und keinen Portalbutton raten; eine Keystufe darf nur aus `Status-Dungeon-Info` oder aus einem konkret verifizierten `+N` im LFG-Gruppentitel der angenommenen Gruppe uebernommen werden. Ohne verifizierte lokale Ziel-Map, bei deaktiviertem Gruppenbeitritts-Zielhinweis oder bei einem erfolgreichen Reload-Roster-Mirror-Restore einer bereits bestehenden Gruppe bleibt sie stumm. `acceptedInviteNoticeEnabled` darf diesen Fallback nicht deaktivieren, weil direkte Accepted-Invite-Notice und Gruppenbeitritts-Zielhinweis getrennte Settings sind. Wenn die direkte Accepted-Invite-Centerbox bereits aus dem `inviteaccepted`-Pfad gerendert wurde, darf der Gruppenbeitritt keine zweite Centerbox fuer denselben Join erzeugen.
- Erforderliche Tests:
  - ControllerWiring CreateGroupControllerFromContext forwards group-joined callback
  - factory_controllers: ShowJoinedTargetNotice renders from verified local target when accept event is missing
  - factory_controllers: ShowJoinedTargetNotice derives notice dungeon level from verified LFG group title
  - factory_controllers: ShowJoinedTargetNotice stays silent without verified local target
  - factory_controllers: ShowJoinedTargetNotice ignores accepted invite notice setting
  - factory_controllers: ShowJoinedTargetNotice respects group join notice setting
  - factory_controllers: ShowJoinedTargetNotice suppresses duplicate after direct accepted notice
  - Reload roster mirror suppresses group-join side effects outside active key

### RULE-NOTICE-TITEL-BRAND-GOLD
- Regelnummer: 70
- Status: aktiv
- Zusammenfassung: Alle Center-Notice- und Portal-Navigator-Ueberschriften muessen im Locale-Text mit `isiLive - ` beginnen. Rich-Center-Notice und Portal-Navigator teilen sich denselben Kartenkopf und zeigen diesen Praefix nicht in der Headline: Das Kopfband traegt links einen Kategorie-Chip (Zustandssymbol plus Eyebrow in der Kategoriefarbe), rechts die Marke `isiLive` in der unterstuetzenden Textfarbe, darunter die Headline ohne `isiLive - ` im gemeinsamen Ueberschriftston `TEXT_HEADING` und schliesst mit einer Haarlinie ueber die volle Kartenbreite ab. Im Karten-Stapel (Regel 242) zeigt nur der oberste Abschnitt Marke und Kopfband-Flaeche; weitere Abschnitte behalten Chip und Headline. Der Portal-Navigator ist eine Aktionskarte (Eyebrow `Portal - Navigation` in Aktionsgruen, Headline z. B. `Midnight Season Two M+ Navigator`); seine Portal-Halbkreis-Positionen beginnen unterhalb des Kopfbands. Der reine Addon-Name `TITLE = "isiLive"` sowie Tooltip- oder Feldtitel sind davon nicht betroffen. Seit 2026-11-12 nutzt auch die Talent-/Beute-Check-Karte (Regel 215) diesen Kartenkopf: Chip mit dem Dungeonnamen als Eyebrow, Headline `Talents & loot check` in derselben Groesse, Marke nur als oberster Abschnitt des Stapels.
- Ersetzte Festlegung (Benutzerfreigabe, 2026-10-29): "Alle Center-Notice- und Portal-Navigator-Ueberschriften, die als Fenstertitel oder Headline gerendert werden, muessen textlich mit `isiLive - ` beginnen und im gemeinsamen warmen Goldton `1, 0.9, 0.45` angezeigt werden. Der Portal-Navigator muss seinen Header optisch an die Rich-Center-Notice-Header angleichen: cyanfarbene Eyebrow-Zeile `Portal - Navigation`, linksbuendige goldene Headline `isiLive - Midnight Season One M+ Navigator` in derselben Headline-Schriftgroesse und blaue Trennlinie unterhalb der vollstaendigen Headline. Der reine Addon-Name `TITLE = "isiLive"` sowie Tooltip- oder Feldtitel sind davon nicht betroffen.". Center-Notice-Karten und Portal-Navigator wurden auf Kopfband mit Kategorie-Chip und Marke umgestellt.
- Erforderliche Tests:
  - Locale center-notice titles use isiLive prefix in every locale
  - Center notice headline titles use the shared heading color
  - Center notice rich Show renders title, separator, field rows, teleport header
  - Portal navigator notice lays out the five portal positions in a crescent
  - Architecture portal navigator notice owns portal construction behind Notice facade
  - Card stack reads as one card with one header and hairlines between sections
  - LoadoutCheckCard opens with the shared card header and the field grid of the invite card

### RULE-BLOODLUST-READY-KLANGHINWEIS
- Regelnummer: 71
- Status: aktiv
- Zusammenfassung: Der Bloodlust-ready-Klanghinweis wird nur waehrend eines laufenden M+-Timers mit aktiver Gruppe und erst abgespielt, nachdem die CD-Tracker-Anzeige zuvor einen aktiven Bloodlust-/Heroism-/Time-Warp-Erschoepfungs-Timer angezeigt hat und ein spaeterer natuerlicher Scan fuer denselben Anzeigezyklus keinen positiven Timer mehr liefert. Ein inaktiver Initialscan darf keinen Ready-Klang ausloesen. Wenn Bloodlust nach dieser ersten Ready-Ansage unbenutzt verfuegbar bleibt und `soundBloodlustReadyReminderEnabled` nicht deaktiviert ist, muss der Klanghinweis nach 60 Sekunden erneut abgespielt werden und danach in weiteren 60-Sekunden-Abstaenden wiederholen, bis ein neuer aktiver Erschoepfungs-Timer angezeigt wird. Wenn `soundBloodlustReadyReminderEnabled` deaktiviert ist, bleibt die erste Bloodlust-ready-Ansage erlaubt, aber der 60-Sekunden-Erinnerungsloop muss stumm bleiben. Ein spaeterer neuer Bloodlust-Zyklus darf wieder eine neue Ready-Ansage mit eigener 60-Sekunden-Erinnerung starten, sofern der Erinnerungsloop nicht deaktiviert ist. Die UI muss waehrend laufendem Key und aktiver Gruppe nach dem Ready-Uebergang `00:00` anzeigen; `BL: --` ist fuer fehlenden BL-Kontext wie kein laufender Key, keine Gruppe oder explizit verworfene Reset-/Key-Ende-Zyklen reserviert. UNIT_AURA-Removal- und Aura-Instance-Update-Payloads muessen einen CD-Scan ausloesen, weil Aura-Entfernungen und Instanz-Updates beim natuerlichen Auslaufen keine belastbare `spellId` mehr liefern muessen. Wenn eine bereits beobachtete Aura im Scan noch vorhanden ist, ihr Timer aber abgelaufen ist, muss der CD-Tracker den angezeigten Nullpunkt als `remain=0` liefern, damit der Factory-Pfad die Ready-Ansage waehrend des Keys ausloesen kann. Refreshes fuer Key-Ende, Key-Abbruch, Dungeon-Eintritt, Dungeon-Verlassen, Gruppen-Verlassen oder sonstige Scans mit nicht laufendem M+-Timer oder fehlender aktiver Gruppe duerfen keinen Ready-Klang und keine 60-Sekunden-Erinnerung ausloesen und muessen den beobachteten Ready-Zyklus verwerfen, weil die Aura dabei nicht als natuerlich ausgelaufen gilt und ein spaeterer Welt-/Zonen-Refresh keine nachtraegliche Ready-Ansage erzeugen darf. Ein `PLAYER_ENTERING_WORLD`-Uebergang in eine Party-Instanz mit aktivem Challenge-Kontext darf keinen Reset synthetisieren, muss aber Bloodlust-ready und Battle-Res-ready fuer diesen Eintrittsrefresh unterdruecken. Rueckfallstrategie, falls diese Anzeigenstrategie zurueckgebaut werden muss: Der alte Vertrag war aura-event-zentriert und wertete den Uebergang von `lastLustActive == true` zu `lustActive == false` ohne dauerhaften `00:00`-Anzeigezustand aus. Wenn `soundBloodlustReadyEnabled` deaktiviert ist, muss der WAV-Klang stumm bleiben. Fuer `deDE` muss `BloodlustReady_deDE.ogg` abgespielt werden; alle anderen Addon-Sprachen verwenden weiter `BloodlustReady.ogg`. Zehn Sekunden vor Ablauf des beobachteten Erschoepfungs-Timers muss pro Zyklus genau einmal die Vorwarnung `bloodlust_soon` (`BloodlustSoon_deDE.ogg` fuer `deDE`, sonst `BloodlustSoon.ogg`) abgespielt werden, sofern `soundBloodlustSoonEnabled` nicht deaktiviert ist; sie unterliegt denselben Kontext- und Unterdrueckungsregeln wie die Ready-Ansage. Vorwarnung, Ready-Uebergang und 60-Sekunden-Erinnerung muessen auch bei verstecktem Hauptfenster puenktlich kommen; dafuer plant der Factory-Pfad genau einen `C_Timer.After`-Weckpunkt auf den naechsten faelligen Zeitpunkt statt den 1-Sekunden-Ticker zu starten. Sated/Exhaustion steht auf Blizzards Never-Secret-Aura-Liste: Nach bestaetigter Bereitschaft (lesbares Listenende oder abgelaufener verifizierter Ablaufzeitpunkt) bleibt ein unentschiedener Scan bereit, weil ein unlesbarer Slot kein neuer Sated sein kann; erst ein lesbar erkannter neuer Sated beendet die Bereitschaft und den Erinnerungsloop. Der Lust-Scan fragt die gepflegten Sated-IDs zuerst ueber `C_UnitAuras.GetPlayerAuraBySpellID` ab; diese Abfrage benoetigt fuer nicht geheime Auren keinen allgemeinen Unit-Aura-Zugriff. Nur wenn dieser Weg fehlt oder unentschieden bleibt, werden `GetUnitAuras("player", "HARMFUL")` und danach der Index-Weg versucht; beide Listenwege benoetigen Unit-Aura-Zugriff und koennen im eingeschraenkten Kontext werfen. Nur vollstaendig lesbare direkte Abfragen ohne Treffer bestaetigen die Abwesenheit; Fehler und maskierte Ablaufzeiten bleiben unentschieden. `/isilive bldump` gibt Key-Kontext, direkte Spell-ID-Abfragen und beide Listen-Sichten, Ansage-Zustand, Settings und das letzte Wiedergabe-Ergebnis im Chat aus.
- Ersetzte Festlegung (2026-11-02): "Der Bloodlust-ready-Klanghinweis wird nur waehrend eines laufenden M+-Timers mit aktiver Gruppe und erst abgespielt, nachdem die CD-Tracker-Anzeige zuvor einen aktiven Bloodlust-/Heroism-/Time-Warp-Erschoepfungs-Timer angezeigt hat und ein spaeterer natuerlicher Scan fuer denselben Anzeigezyklus keinen positiven Timer mehr liefert. Ein inaktiver Initialscan darf keinen Ready-Klang ausloesen. Wenn Bloodlust nach dieser ersten Ready-Ansage unbenutzt verfuegbar bleibt und `soundBloodlustReadyReminderEnabled` nicht deaktiviert ist, muss der Klanghinweis nach 60 Sekunden erneut abgespielt werden und danach in weiteren 60-Sekunden-Abstaenden wiederholen, bis ein neuer aktiver Erschoepfungs-Timer angezeigt wird. Wenn `soundBloodlustReadyReminderEnabled` deaktiviert ist, bleibt die erste Bloodlust-ready-Ansage erlaubt, aber der 60-Sekunden-Erinnerungsloop muss stumm bleiben. Ein spaeterer neuer Bloodlust-Zyklus darf wieder eine neue Ready-Ansage mit eigener 60-Sekunden-Erinnerung starten, sofern der Erinnerungsloop nicht deaktiviert ist. Die UI muss waehrend laufendem Key und aktiver Gruppe nach dem Ready-Uebergang `00:00` anzeigen; `BL: --` ist fuer fehlenden BL-Kontext wie kein laufender Key, keine Gruppe oder explizit verworfene Reset-/Key-Ende-Zyklen reserviert. UNIT_AURA-Removal- und Aura-Instance-Update-Payloads muessen einen CD-Scan ausloesen, weil Aura-Entfernungen und Instanz-Updates beim natuerlichen Auslaufen keine belastbare `spellId` mehr liefern muessen. Wenn eine bereits beobachtete Aura im Scan noch vorhanden ist, ihr Timer aber abgelaufen ist, muss der CD-Tracker den angezeigten Nullpunkt als `remain=0` liefern, damit der Factory-Pfad die Ready-Ansage waehrend des Keys ausloesen kann. Refreshes fuer Key-Ende, Key-Abbruch, Dungeon-Eintritt, Dungeon-Verlassen, Gruppen-Verlassen oder sonstige Scans mit nicht laufendem M+-Timer oder fehlender aktiver Gruppe duerfen keinen Ready-Klang und keine 60-Sekunden-Erinnerung ausloesen und muessen den beobachteten Ready-Zyklus verwerfen, weil die Aura dabei nicht als natuerlich ausgelaufen gilt und ein spaeterer Welt-/Zonen-Refresh keine nachtraegliche Ready-Ansage erzeugen darf. Ein `PLAYER_ENTERING_WORLD`-Uebergang in eine Party-Instanz mit aktivem Challenge-Kontext darf keinen Reset synthetisieren, muss aber Bloodlust-ready und Battle-Res-ready fuer diesen Eintrittsrefresh unterdruecken. Rueckfallstrategie, falls diese Anzeigenstrategie zurueckgebaut werden muss: Der alte Vertrag war aura-event-zentriert und wertete den Uebergang von `lastLustActive == true` zu `lustActive == false` ohne dauerhaften `00:00`-Anzeigezustand aus. Wenn `soundBloodlustReadyEnabled` deaktiviert ist, muss der WAV-Klang stumm bleiben. Fuer `deDE` muss `BloodlustReady_deDE.ogg` abgespielt werden; alle anderen Client-Locales verwenden weiter `BloodlustReady.wav`. Zehn Sekunden vor Ablauf des beobachteten Erschoepfungs-Timers muss pro Zyklus genau einmal die Vorwarnung `bloodlust_soon` (`BloodlustSoon_deDE.ogg` fuer `deDE`, sonst `BloodlustSoon.wav`) abgespielt werden, sofern `soundBloodlustSoonEnabled` nicht deaktiviert ist; sie unterliegt denselben Kontext- und Unterdrueckungsregeln wie die Ready-Ansage. Vorwarnung, Ready-Uebergang und 60-Sekunden-Erinnerung muessen auch bei verstecktem Hauptfenster puenktlich kommen; dafuer plant der Factory-Pfad genau einen `C_Timer.After`-Weckpunkt auf den naechsten faelligen Zeitpunkt statt den 1-Sekunden-Ticker zu starten. Sated/Exhaustion steht auf Blizzards Never-Secret-Aura-Liste: Nach bestaetigter Bereitschaft (lesbares Listenende oder abgelaufener verifizierter Ablaufzeitpunkt) bleibt ein unentschiedener Scan bereit, weil ein unlesbarer Slot kein neuer Sated sein kann; erst ein lesbar erkannter neuer Sated beendet die Bereitschaft und den Erinnerungsloop. Der Lust-Scan fragt die gepflegten Sated-IDs zuerst ueber `C_UnitAuras.GetPlayerAuraBySpellID` ab; diese Abfrage benoetigt fuer nicht geheime Auren keinen allgemeinen Unit-Aura-Zugriff. Nur wenn dieser Weg fehlt oder unentschieden bleibt, werden `GetUnitAuras(\"player\", \"HARMFUL\")` und danach der Index-Weg versucht; beide Listenwege benoetigen Unit-Aura-Zugriff und koennen im eingeschraenkten Kontext werfen. Nur vollstaendig lesbare direkte Abfragen ohne Treffer bestaetigen die Abwesenheit; Fehler und maskierte Ablaufzeiten bleiben unentschieden. `/isilive bldump` gibt Key-Kontext, direkte Spell-ID-Abfragen und beide Listen-Sichten, Ansage-Zustand, Settings und das letzte Wiedergabe-Ergebnis im Chat aus." — die englischen Sprachansagen liegen jetzt als Ogg-Vorbis-Dateien vor, und die Sprache der Ansage folgt der Addon-Sprache statt der Client-Locale.
- Ersetzte Festlegung (Benutzerfreigabe, 2026-10-20): "Der Bloodlust-ready-Klanghinweis wird nur waehrend eines laufenden M+-Timers mit aktiver Gruppe und erst abgespielt, nachdem die CD-Tracker-Anzeige zuvor einen aktiven Bloodlust-/Heroism-/Time-Warp-Erschoepfungs-Timer angezeigt hat und ein spaeterer natuerlicher Scan fuer denselben Anzeigezyklus keinen positiven Timer mehr liefert. Ein inaktiver Initialscan darf keinen Ready-Klang ausloesen. Wenn Bloodlust nach dieser ersten Ready-Ansage unbenutzt verfuegbar bleibt und `soundBloodlustReadyReminderEnabled` nicht deaktiviert ist, muss der Klanghinweis nach 60 Sekunden erneut abgespielt werden und danach in weiteren 60-Sekunden-Abstaenden wiederholen, bis ein neuer aktiver Erschoepfungs-Timer angezeigt wird. Wenn `soundBloodlustReadyReminderEnabled` deaktiviert ist, bleibt die erste Bloodlust-ready-Ansage erlaubt, aber der 60-Sekunden-Erinnerungsloop muss stumm bleiben. Ein spaeterer neuer Bloodlust-Zyklus darf wieder eine neue Ready-Ansage mit eigener 60-Sekunden-Erinnerung starten, sofern der Erinnerungsloop nicht deaktiviert ist. Die UI muss waehrend laufendem Key und aktiver Gruppe nach dem Ready-Uebergang `00:00` anzeigen; `BL: --` ist fuer fehlenden BL-Kontext wie kein laufender Key, keine Gruppe oder explizit verworfene Reset-/Key-Ende-Zyklen reserviert. UNIT_AURA-Removal- und Aura-Instance-Update-Payloads muessen einen CD-Scan ausloesen, weil Aura-Entfernungen und Instanz-Updates beim natuerlichen Auslaufen keine belastbare `spellId` mehr liefern muessen. Wenn eine bereits beobachtete Aura im Scan noch vorhanden ist, ihr Timer aber abgelaufen ist, muss der CD-Tracker den angezeigten Nullpunkt als `remain=0` liefern, damit der Factory-Pfad die Ready-Ansage waehrend des Keys ausloesen kann. Refreshes fuer Key-Ende, Key-Abbruch, Dungeon-Eintritt, Dungeon-Verlassen, Gruppen-Verlassen oder sonstige Scans mit nicht laufendem M+-Timer oder fehlender aktiver Gruppe duerfen keinen Ready-Klang und keine 60-Sekunden-Erinnerung ausloesen und muessen den beobachteten Ready-Zyklus verwerfen, weil die Aura dabei nicht als natuerlich ausgelaufen gilt und ein spaeterer Welt-/Zonen-Refresh keine nachtraegliche Ready-Ansage erzeugen darf. Ein `PLAYER_ENTERING_WORLD`-Uebergang in eine Party-Instanz mit aktivem Challenge-Kontext darf keinen Reset synthetisieren, muss aber Bloodlust-ready und Battle-Res-ready fuer diesen Eintrittsrefresh unterdruecken. Rueckfallstrategie, falls diese Anzeigenstrategie zurueckgebaut werden muss: Der alte Vertrag war aura-event-zentriert und wertete den Uebergang von `lastLustActive == true` zu `lustActive == false` ohne dauerhaften `00:00`-Anzeigezustand aus. Wenn `soundBloodlustReadyEnabled` deaktiviert ist, muss der WAV-Klang stumm bleiben. Fuer `deDE` muss `BloodlustReady_deDE.wav` abgespielt werden; alle anderen Client-Locales verwenden weiter `BloodlustReady.wav`. Zehn Sekunden vor Ablauf des beobachteten Erschoepfungs-Timers muss pro Zyklus genau einmal die Vorwarnung `bloodlust_soon` (`BloodlustSoon_deDE.wav` fuer `deDE`, sonst `BloodlustSoon.wav`) abgespielt werden, sofern `soundBloodlustSoonEnabled` nicht deaktiviert ist; sie unterliegt denselben Kontext- und Unterdrueckungsregeln wie die Ready-Ansage. Vorwarnung, Ready-Uebergang und 60-Sekunden-Erinnerung muessen auch bei verstecktem Hauptfenster puenktlich kommen; dafuer plant der Factory-Pfad genau einen `C_Timer.After`-Weckpunkt auf den naechsten faelligen Zeitpunkt statt den 1-Sekunden-Ticker zu starten. Sated/Exhaustion steht auf Blizzards Never-Secret-Aura-Liste: Nach bestaetigter Bereitschaft (lesbares Listenende oder abgelaufener verifizierter Ablaufzeitpunkt) bleibt ein unentschiedener Scan bereit, weil ein unlesbarer Slot kein neuer Sated sein kann; erst ein lesbar erkannter neuer Sated beendet die Bereitschaft und den Erinnerungsloop. Der Lust-Scan fragt die gepflegten Sated-IDs zuerst ueber `C_UnitAuras.GetPlayerAuraBySpellID` ab; diese Abfrage benoetigt fuer nicht geheime Auren keinen allgemeinen Unit-Aura-Zugriff. Nur wenn dieser Weg fehlt oder unentschieden bleibt, werden `GetUnitAuras("player", "HARMFUL")` und danach der Index-Weg versucht; beide Listenwege benoetigen Unit-Aura-Zugriff und koennen im eingeschraenkten Kontext werfen. Nur vollstaendig lesbare direkte Abfragen ohne Treffer bestaetigen die Abwesenheit; Fehler und maskierte Ablaufzeiten bleiben unentschieden. `/isilive bldump` gibt Key-Kontext, direkte Spell-ID-Abfragen und beide Listen-Sichten, Ansage-Zustand, Settings und das letzte Wiedergabe-Ergebnis im Chat aus.". Die bestaetigte deutsche Gesamthoerprobe ersetzt Dateiformat, Stimme und genannte Kurztexte; Event-Gates und englische Ansagen bleiben bestehen.
- Ersetzte Festlegung (2026-10-20): "Der Lust-Scan liest die Spieler-Debuffs zuerst ueber `C_UnitAuras.GetUnitAuras(\"player\", \"HARMFUL\")`"; ersetzt durch direkte Spell-ID-Abfragen, weil auch der Listenweg Unit-Aura-Zugriff benoetigt.
- Erforderliche Tests:
  - SoundUtils approved German Ogg package stays compact and single-announcement length
  - Bloodlust alerts survive blocked aura lists through direct Sated lookup
  - CdTracker direct Sated lookups reject secret values and errors without inventing readiness
  - R6 Lust unknown scans never manufacture ready sounds or display
  - CdTracker Lust scan stops at the first plain empty slot and keeps unresolved slots distinct
  - Factory CD refresh plays Bloodlust-ready sound and repeats while unused every 60 seconds
  - Factory CD refresh respects disabled Bloodlust-ready reminder loop setting
  - Factory CD refresh exposes BL: -- when ready display context is inactive
  - UpdateCdTrackerRow renders BL ready as 00:00 when cooldown reached zero
  - UpdateCdTrackerRow restores default BL icon and renders BL: -- when no BL context exists
  - CdTracker reports zero Lust remain when an observed aura timer expires
  - CdTracker resolves Lust ready from a passed verified expiry when secret slots block absence
  - Bloodlust alerts: 10-second warning, ready and 60-second reminder run inside a key
  - Event handlers call updateCdTracker on UNIT_AURA aura removals
  - Event handlers call updateCdTracker on UNIT_AURA aura instance updates
  - Factory CD refresh suppresses Bloodlust-ready sound on key reset refresh
  - Factory CD refresh suppresses Bloodlust-ready sound on stale timer after challenge abort
  - Factory CD refresh suppresses Bloodlust-ready sound on dungeon-entry refresh
  - Factory CD refresh clears Bloodlust-ready cycle when key ends during exhaustion
  - Factory CD refresh stops Bloodlust-ready reminders after key end or dungeon leave
  - Factory CD refresh suppresses Bloodlust-ready reminders after group leave with stale timer
  - PLAYER_ENTERING_WORLD resets stale challenge timers on inactive instance entry
  - PLAYER_ENTERING_WORLD resets stale challenge timers on party instance exit
  - PLAYER_ENTERING_WORLD keeps active challenge instance entry from resetting timers
  - PLAYER_ENTERING_WORLD keeps repeated in-instance CD refresh unsuppressed
  - factory_frame_bridge: CreateFactoryContext exposes live IsInGroup for ready sound gates
  - Bootstrap gate keeps hidden CD refresh triggers for ready sounds
  - Config builders gate allows CD refresh events while frame is hidden
  - SoundUtils Bloodlust-ready setting disables WAV playback
  - SoundUtils resolves German spoken Ogg assets only for deDE
  - Settings panel exposes sound toggles with the intended defaults

### RULE-BATTLE-RES-READY-KLANGHINWEIS
- Regelnummer: 72
- Status: aktiv
- Zusammenfassung: Der Battle-Res-ready-Klanghinweis wird nur waehrend eines laufenden M+-Timers mit aktiver Gruppe und erst abgespielt, nachdem der CD-Tracker zuvor aus direkt gelesenen Battle-Res-Daten entweder null verfuegbare Aufladungen oder einen positiven angezeigten Cooldown beobachtet hat und ein spaeterer natuerlicher Scan entweder den angezeigten Cooldown bei null sieht oder mindestens eine verfuegbare Aufladung findet. Ein unbekannter Initialscan oder ein bereits verfuegbarer Initialscan darf keinen Ready-Klang ausloesen. Der erste verfuegbare Battle-Res-Zustand direkt nach Key-Start bleibt stumm, damit der Startzustand des Keys keine Ansage erzeugt; danach muss jeder neue Cooldown-zu-null- oder Null-zu-verfuegbar-Zyklus genau einen weiteren Ready-Klang ausloesen. Sichtbare UI-Rescans duerfen die Battle-Res-Anzeige nicht direkt am Factory-Ready-Zustand vorbei aktualisieren; sie muessen ueber denselben CD-Tracker-Transition-Pfad laufen, damit der angezeigte Nullpunkt den Ready-Klang waehrend des Keys ausloesen kann, ohne einen rekursiven Vollrender zu starten. Refreshes fuer Key-Ende, Key-Abbruch, Dungeon-Verlassen, Gruppen-Verlassen oder sonstige Scans mit nicht laufendem M+-Timer oder fehlender aktiver Gruppe duerfen keinen Ready-Klang ausloesen und muessen den beobachteten Ready-Zyklus verwerfen, weil die Aufladung dabei nicht als natuerlich wieder verfuegbar gilt und ein spaeterer Welt-/Zonen-Refresh keine nachtraegliche Ansage erzeugen darf. Wenn `soundBattleResReadyEnabled` deaktiviert ist, muss der WAV-Klang stumm bleiben. Fuer `deDE` muss `BattleRezReady_deDE.ogg` abgespielt werden; alle anderen Addon-Sprachen verwenden weiter `BattleRezReady.ogg`.
- Ersetzte Festlegung (2026-11-02): "Der Battle-Res-ready-Klanghinweis wird nur waehrend eines laufenden M+-Timers mit aktiver Gruppe und erst abgespielt, nachdem der CD-Tracker zuvor aus direkt gelesenen Battle-Res-Daten entweder null verfuegbare Aufladungen oder einen positiven angezeigten Cooldown beobachtet hat und ein spaeterer natuerlicher Scan entweder den angezeigten Cooldown bei null sieht oder mindestens eine verfuegbare Aufladung findet. Ein unbekannter Initialscan oder ein bereits verfuegbarer Initialscan darf keinen Ready-Klang ausloesen. Der erste verfuegbare Battle-Res-Zustand direkt nach Key-Start bleibt stumm, damit der Startzustand des Keys keine Ansage erzeugt; danach muss jeder neue Cooldown-zu-null- oder Null-zu-verfuegbar-Zyklus genau einen weiteren Ready-Klang ausloesen. Sichtbare UI-Rescans duerfen die Battle-Res-Anzeige nicht direkt am Factory-Ready-Zustand vorbei aktualisieren; sie muessen ueber denselben CD-Tracker-Transition-Pfad laufen, damit der angezeigte Nullpunkt den Ready-Klang waehrend des Keys ausloesen kann, ohne einen rekursiven Vollrender zu starten. Refreshes fuer Key-Ende, Key-Abbruch, Dungeon-Verlassen, Gruppen-Verlassen oder sonstige Scans mit nicht laufendem M+-Timer oder fehlender aktiver Gruppe duerfen keinen Ready-Klang ausloesen und muessen den beobachteten Ready-Zyklus verwerfen, weil die Aufladung dabei nicht als natuerlich wieder verfuegbar gilt und ein spaeterer Welt-/Zonen-Refresh keine nachtraegliche Ansage erzeugen darf. Wenn `soundBattleResReadyEnabled` deaktiviert ist, muss der WAV-Klang stumm bleiben. Fuer `deDE` muss `BattleRezReady_deDE.ogg` abgespielt werden; alle anderen Client-Locales verwenden weiter `BattleRezReady.wav`." — die englischen Sprachansagen liegen jetzt als Ogg-Vorbis-Dateien vor, und die Sprache der Ansage folgt der Addon-Sprache statt der Client-Locale.
- Ersetzte Festlegung (Benutzerfreigabe, 2026-10-20): "Der Battle-Res-ready-Klanghinweis wird nur waehrend eines laufenden M+-Timers mit aktiver Gruppe und erst abgespielt, nachdem der CD-Tracker zuvor aus direkt gelesenen Battle-Res-Daten entweder null verfuegbare Aufladungen oder einen positiven angezeigten Cooldown beobachtet hat und ein spaeterer natuerlicher Scan entweder den angezeigten Cooldown bei null sieht oder mindestens eine verfuegbare Aufladung findet. Ein unbekannter Initialscan oder ein bereits verfuegbarer Initialscan darf keinen Ready-Klang ausloesen. Der erste verfuegbare Battle-Res-Zustand direkt nach Key-Start bleibt stumm, damit der Startzustand des Keys keine Ansage erzeugt; danach muss jeder neue Cooldown-zu-null- oder Null-zu-verfuegbar-Zyklus genau einen weiteren Ready-Klang ausloesen. Sichtbare UI-Rescans duerfen die Battle-Res-Anzeige nicht direkt am Factory-Ready-Zustand vorbei aktualisieren; sie muessen ueber denselben CD-Tracker-Transition-Pfad laufen, damit der angezeigte Nullpunkt den Ready-Klang waehrend des Keys ausloesen kann, ohne einen rekursiven Vollrender zu starten. Refreshes fuer Key-Ende, Key-Abbruch, Dungeon-Verlassen, Gruppen-Verlassen oder sonstige Scans mit nicht laufendem M+-Timer oder fehlender aktiver Gruppe duerfen keinen Ready-Klang ausloesen und muessen den beobachteten Ready-Zyklus verwerfen, weil die Aufladung dabei nicht als natuerlich wieder verfuegbar gilt und ein spaeterer Welt-/Zonen-Refresh keine nachtraegliche Ansage erzeugen darf. Wenn `soundBattleResReadyEnabled` deaktiviert ist, muss der WAV-Klang stumm bleiben. Fuer `deDE` muss `BattleRezReady_deDE.wav` abgespielt werden; alle anderen Client-Locales verwenden weiter `BattleRezReady.wav`.". Die bestaetigte deutsche Gesamthoerprobe ersetzt Dateiformat, Stimme und genannte Kurztexte; Event-Gates und englische Ansagen bleiben bestehen.
- Erforderliche Tests:
  - SoundUtils approved German Ogg package stays compact and single-announcement length
  - Factory CD refresh plays Battle Res-ready sound once when cooldown reaches zero or charges recover
  - Factory CD refresh suppresses the first Battle Res-ready state after key start only
  - Factory visible CD rescan routes Battle Res-ready sound through the displayed timer path
  - Factory CD refresh suppresses Battle Res-ready sound on key reset refresh
  - Factory CD refresh clears Battle Res-ready cycle when key ends during cooldown
  - PLAYER_ENTERING_WORLD resets stale challenge timers on inactive instance entry
  - PLAYER_ENTERING_WORLD keeps active challenge instance entry from resetting timers
  - CdTracker scans later known Battle Res spell when Rebirth charges are unavailable
  - factory_frame_bridge: CreateFactoryContext exposes live IsInGroup for ready sound gates
  - Bootstrap gate keeps hidden CD refresh triggers for ready sounds
  - Config builders gate allows CD refresh events while frame is hidden
  - SoundUtils Battle Res-ready setting disables WAV playback
  - SoundUtils resolves German spoken Ogg assets only for deDE

### RULE-LFG-PREACCEPT-INVITE-HINT-ENTFERNT
- Regelnummer: 73
- Status: aktiv
- Zusammenfassung: Der Pre-Accept-LFG-Invite-Hint ist entfernt. Ein `LFG_LIST_APPLICATION_STATUS_UPDATED`-Status `invited` darf kein oberes isiLive-Einladungsfenster rendern, auch wenn alte Invite-Hint-Callbacks noch gesetzt werden. Die Factory darf die entfernten Pre-Accept-Invite-Hint-Callbacks nicht mehr verdrahten. Es gibt kein Settings-Control `SETTINGS_INVITE_HINT_ENABLED`, kein SavedVariable-Feld `inviteHintEnabled` und keine Ingame-Testmodus-Demo fuer diesen entfernten Hint. Die Accepted-Invite-Centerbox und der Gruppenbeitritts-Zielhinweis bleiben davon unberuehrt.
- Erforderliche Tests:
  - LFGDetect.OnInvited keeps pre-accept invite hint removed
  - LFGDetect.OnInvited ignores removed pre-accept invite hint callbacks
  - Factory LFG wiring does not wire removed pre-accept invite hint callbacks
  - DBSchema.Sanitize does not create removed invite hint default
  - Settings panel keeps removed LFG invite hint out of the UI
  - Factory test mode does not show removed pre-accept invite hint demo

### RULE-SYNC-INSTANCECHAT-LEAVE-FAIL-CLOSED
- Regelnummer: 74
- Status: aktiv
- Zusammenfassung: Queued `INSTANCE_CHAT`-Addon-Sync darf nach dem Verlassen der Instanzgruppe nicht mehr an Blizzard gesendet werden. Der Throttle-Callback muss diesen spaeten Drop als `didSend == false` melden, damit keine lokale Erfolgsannahme aus einem verworfenen Send entsteht.
- Erforderliche Tests:
  - ChatThrottleLib drops queued INSTANCE_CHAT addon messages after instance group leave

### RULE-MPLUS-NAMEPLATE-KOMPATIBLE-VORSCHAU
- Regelnummer: 75
- Status: aktiv
- Zusammenfassung: Die M+-Forces-Namensplakettenanzeige muss nach expliziter Aktivierung unabhaengig davon rendern, ob kein externes Namensplaketten-Addon, Plater oder Platynator geladen ist. Externe Namensplaketten-Addons duerfen hoechstens eine Settings-Warnung ausloesen, aber den Runtime-Renderer nicht deaktivieren. Die Settings-Vorschau muss unabhaengig vom aktuell gewaehlten Live-Anzeigemodus `Aus`, `Tooltip` oder `Namensplakette` sichtbar bleiben und denselben Text-, Groessen-, Font- und Ankerpfad wie der Runtime-Renderer verwenden, damit Prozentanzeige, Restbedarf, Position, Schriftgroesse und Offsets nicht auseinanderlaufen; die Fake-Namensplatte der Vorschau muss dafuer einen `UnitFrame.healthBar`-Anker bereitstellen und die Prozentanzeige daran ankern. Wenn Plater auf der Namensplatte einen `unitFrame.healthBar` bereitstellt, muss dieser Healthbar-Frame als Runtime-Anker genutzt werden. Ein Blizzard-`UnitFrame`, das ein externes Namensplaketten-Addon abgehaengt (Parent ist nicht mehr die Namensplatte, z. B. Plater `SetParent(nil)`) oder versteckt hat, darf nie Anker sein, auch wenn es noch auf der Namensplatte liegt; ein angehaengtes, sichtbares Blizzard-`UnitFrame` bleibt Anker. Der X/Y-Offset wird auf den festen Abstand von 8 px addiert (Offset 0 = 8 px Abstand, negative Werte ruecken an den Balken heran); gespeicherte Offsets aus der frueheren Mindestabstand-Klemme werden einmalig per Schema-Migration 6 umgerechnet, sodass die sichtbare Position gleich bleibt. Wenn Platynator auf der Blizzard-Namensplatte ein sichtbares Display mit `widgets` und einem Health-Widget `details.kind == "health"` bereitstellt, muss dieses sichtbare Health-Widget den Runtime-Anker bilden und vor einem versteckten Blizzard-`UnitFrame.healthBar` Vorrang haben. Das Runtime-Overlay muss die Strata der Namensplatte uebernehmen und darf nicht pauschal auf eine globale Top-Ebene wie `TOOLTIP` erzwingen; eine hoeherliegende Sortierung ist nur ueber das FrameLevel innerhalb derselben Strata erlaubt.
- Erforderliche Tests:
  - MobNameplate font-size pipeline is unaffected by Plater being loaded
  - MobNameplate overlay renders when Platynator is loaded
  - MobNameplate ApplyPosition keeps default offsets clear of the plate edge
  - MobNameplate ApplyPosition anchors to the observed healthbar child when available
  - MobNameplate ApplyPosition anchors to the Plater unitFrame healthBar when available
  - MobNameplate skips Blizzard's UnitFrame when Plater detached it
  - MobNameplate skips Blizzard's UnitFrame when Plater only hid it
  - MobNameplate keeps Blizzard's UnitFrame while it is attached and shown
  - MobNameplate re-anchors to Plater once Blizzard's UnitFrame is detached after the first update
  - MobNameplate adds the offset to the anchor gap in every direction
  - DBSchema migration keeps the visible nameplate offset when the gap becomes additive
  - MobNameplate ApplyPosition anchors to the Platynator display health widget when available
  - MobNameplate ApplyPreview uses the runtime text, size and healthbar anchor path
  - Settings nameplate preview uses the shared MobNameplate renderer
  - Settings nameplate preview remains visible independent of live display mode

### RULE-ROSTER-ROLLE-AUS-INSPECT-SPEZIALISIERUNG
- Regelnummer: 76
- Status: aktiv
- Zusammenfassung: Sobald fuer eine Roster-Zeile eine verifizierte Inspect-Spezialisierung vorliegt, muss die angezeigte und sortierende Roster-Rolle aus Blizzards `GetSpecializationRoleByID` fuer genau diese Inspect-Spezialisierung korrigiert werden. Das gilt insbesondere fuer Spec-Wechsel wie Vergeltung-Paladin zu `DAMAGER` und Blut-Todesritter zu `TANK`, wenn `UnitGroupRolesAssigned` noch einen stale Wert liefert. Ohne verifizierte Inspect-Spezialisierung bleibt die bestehende Rollenquelle unveraendert; es darf keine Ableitung aus Namen, Textheuristiken oder unvollstaendigen Daten erfolgen.
- Erforderliche Tests:
  - Units GetInspectSpecRole resolves role from inspected specialization id
  - Inspect OnInspectReady updates roster role from inspected specialization role

### RULE-PAKETE-CURSEFORGE-WOWUP-GLEICH
- Regelnummer: 77
- Status: aktiv
- Zusammenfassung: CurseForge- und WowUp-Pakete muessen denselben Nutzerinhalt enthalten. Jede Aenderung an Paket-Ausschluessen fuer CurseForge muss im selben Change die GitHub/WowUp-Zip-Ausschlussliste im Stable-`Release`-Workflow gleichwertig aktualisieren, und jede Aenderung an der GitHub/WowUp-Zip-Ausschlussliste muss im selben Change die CurseForge-`.pkgmeta`-Ausschlussliste gleichwertig aktualisieren. Root-Wartungsdateien wie `TODO.md` duerfen in keinem Nutzerpaket landen. Technische Workflow-Metadaten, die nur fuer den Buildprozess gebraucht werden und nicht Teil eines Nutzerpakets sind, duerfen separat behandelt werden, solange der ausgelieferte Addon-Inhalt identisch bleibt.
- Erforderliche Tests:
  - Architecture pkgmeta excludes root screenshot assets from release package
  - Architecture release workflow excludes root screenshot assets from WowUp package
  - Architecture release package ignore lists stay identical for CurseForge and WowUp
  - Architecture release packages exclude root maintenance TODO
  - Architecture gitignore keeps packaged sound assets trackable

### RULE-SOUNDKANAL-WAEHLBAR
- Regelnummer: 78
- Status: aktiv
- Zusammenfassung: Eingebaute isiLive-Soundausgaben muessen ohne gespeicherte Nutzerentscheidung ueber `Master` abgespielt werden. Die gespeicherte Option `soundOutputChannel` darf nur die Werte `Master` und `SFX` akzeptieren; ungueltige Werte fallen geschlossen auf `Master` zurueck. Wenn `soundOutputChannel = "SFX"` gespeichert ist, muessen Runtime-Playback und Preview-Playback der eingebauten Sound-Registry `SFX` verwenden, waehrend die einzelnen Sound-Enable-Toggles unveraendert pro Sound greifen. Dieselbe Sounddatei oder derselbe SoundKit darf im selben Kanal und mit demselben Spam-Scope innerhalb von strikt weniger als einer Sekunde nicht erneut gestartet werden; ab genau einer Sekunde ist die Wiedergabe wieder erlaubt. Unterschiedliche Sounddateien, SoundKits, Kanaele oder explizite Spam-Scopes bleiben voneinander unabhaengig. Die Settings-UI muss die Kanalwahl in der Sound-Sektion anbieten und den Default nicht schon beim Oeffnen persistieren.
- Erforderliche Tests:
  - SoundUtils uses Master by default and SFX when configured
  - SoundUtils suppresses identical sound keys for one second
  - Settings panel exposes sound toggles with the intended defaults
  - Locale sound-channel settings strings support prepared translations
  - DBSchema.Sanitize fills all defaults on an empty db
  - DBSchema.Sanitize resets invalid soundOutputChannel to Master and preserves SFX

### RULE-SAVEDVARIABLES-SETTINGS-REAPPLY
- Regelnummer: 79
- Status: aktiv
- Zusammenfassung: Settings-Werte, die beim Laden von Live-Modulen angewendet werden muessen, duerfen nicht dauerhaft am File-Load-Default haengen bleiben, wenn `IsiLiveDB` waehrend der Lua-Dateiladung noch nicht wiederhergestellt ist. Der `ADDON_LOADED`-Pfad muss nach dem SavedVariables-Restore die gespeicherten Werte erneut ueber den echten `ApplyDBSettings`-Callback auf MobNameplate, MobTooltip, LFGFlags, Gruppenbonus-Flags, Tooltip-Flags und StatsBox anwenden. Fehlt der Callback waehrend frueher Initialisierung noch, darf der spaetere Eventpfad nicht auf einen dauerhaft eingefrorenen No-Op zeigen.
- Erforderliche Tests:
  - factory composition root: ADDON_LOADED reapplies saved display settings after SavedVariables restore

### RULE-DEATH-ALERT-MPLUS
- Regelnummer: 80
- Status: aktiv
- Zusammenfassung: Der Todesalarm rendert nur waehrend eines aktiven M+-Runs eine grosse rote rahmenlose Bildschirmwarnung mit Scale-Punch-Animation; bei reduzierten Animationen erscheint sie ohne Scale-Punch und Einblendung (Regel 125). Diese Bildschirmwarnung ist strikt auf Tank und Heiler begrenzt und zeigt ausschliesslich den lokalisierten rollenbasierten Text ohne Namen in Grossbuchstaben; `enUS` und alle nicht separat lokalisierten Client-Locales zeigen `TANK DIED` / `HEALER DIED`, `deDE` zeigt `TANK TOT` / `HEILER TOT`. Die Erkennung laeuft edge-getriggert ueber `UNIT_HEALTH` pro GUID fuer `player` und `party1`-`party4` und feuert fuer Tank, Heiler und Schadensausteiler: nur der Uebergang lebendig zu tot loest genau einen Alarm aus, eine Wiederbelebung schaltet die Flanke neu scharf, Challenge-Start, Challenge-Ende und Challenge-Abbruch setzen die Death-Edge-Flags und die sichtbaren Death-Counter zurueck, und Roster-Updates verwerfen Flags verlassener Spieler. Da der `UNIT_HEALTH`-Strom fuer den lokalen Spieler weder im Totfenster noch am Ende eines Geisterlaufs eine garantierte Stichprobe liefert, muessen `PLAYER_DEAD`, `PLAYER_ALIVE` und `PLAYER_UNGHOST` dieselbe Auswertung fuer `player` zusaetzlich ausloesen: `PLAYER_DEAD` gilt auch dann als Tod, wenn der Zustandslesevorgang maskiert ist, waehrend `PLAYER_ALIVE` und `PLAYER_UNGHOST` nur neu auswerten und die Flanke niemals blind zuruecksetzen duerfen. `CHALLENGE_MODE_DEATH_COUNT_UPDATED` muss zusaetzlich zum M+-Timer alle fuenf Slots in fester Reihenfolge neu abtasten, damit Tode ohne Health-Stichprobe nicht verloren gehen. Aus denselben beobachteten DeathWatch-Flanken muss pro Spieler ein Death-Counter gefuehrt werden; dieser Counter muss auch fuer Schadensausteiler-Tode inkrementieren, deren Audio-Event nach totem Tank plus totem Heiler unterdrueckt wird. Es gibt keine Death-Audio-Burst-Pause mehr: jeder Tank- und Heiler-Tod wird angesagt, pro Spieler genau einmal je Todesflanke; kurz aufeinanderfolgende Ansagen spielen nacheinander im Abstand von 1,25 Sekunden statt sich zu ueberlagern (User-Entscheidung, 2026-10-17). Die Roster-Zeile muss fuer Spieler mit mindestens einem gezaehlten Tod einen Totenkopfmarker am Namen mit der gezaehlten Todesanzahl als roter Zahl anzeigen, bereits ab dem ersten Tod; der Roster-Mouseover muss die genaue Todesanzahl anzeigen. Die M+-Timer-Zeile darf neben dem Totenkopf nur die gezaehlte Gesamttodesanzahl sichtbar anzeigen, nicht die Zeitstrafe. Der Mouseover ueber dem Totenkopf in der M+-Timer-Zeile muss die gezaehlten Spieler-Tode als alphabetisch nach Spielernamen sortierte Liste `Name Anzahl` anzeigen und eine positive M+-Todeszeitstrafe als eigene Tooltip-Zeile anzeigen. Im aktiven M+-Killtracker muss derselbe gezaehlte Gesamtwert als Totenkopfmarker mit roter Zahl direkt hinter dem aktiven Dungeon-/Keynamen erscheinen. Diese Death-Counter-Anzeigen werden bei Key-Abschluss, Key-Abbruch und stale Challenge-Reset zusammen mit dem M+-Timer sowie den Battle-Res- und Bloodlust-Timern geloescht; Gruppenverlassen ohne Challenge-Ende darf keine neuen Werte erfinden. Wenn nach den aktuellen DeathWatch-Flags bereits mindestens ein Tank und mindestens ein Heiler tot sind, darf ein danach sterbender Schadensausteiler kein Rollen-Todesevent mehr fuer die Audio-Ausgabe ausloesen. Wenn zwei unterschiedliche Spieler in direkt aufeinanderfolgenden DeathWatch-Todesflanken sterben, muss die zweite Flanke sofort eine 30-Sekunden-Pause fuer Death-Audio starten und selbst als audio-unterdrueckt markiert werden; weitere Death-Audio-Ausgaben bleiben bis zum Ablauf dieser festen Pause stumm, die Pause wird durch weitere Tode waehrenddessen nicht verlaengert, und die naechste Todesflanke nach Ablauf darf wieder Audio erlauben. Der eigene Tod alarmiert ebenfalls; Disconnects und Zustaende ausserhalb eines aktiven Keys bleiben stumm. Statische Death-WAV-Dateien existieren nur fuer Tank und Heiler und muessen ueber `TankDied.ogg` beziehungsweise `HealerDied.ogg` aus der Sound-Registry abgespielt werden; fuer `deDE` muessen stattdessen `TankDied_deDE.ogg` beziehungsweise `HealerDied_deDE.ogg` abgespielt werden, waehrend alle anderen Addon-Sprachen die englischen Dateien verwenden. Ein fehlgeschlagener Tank-/Heiler-WAV-Start muss eine Diagnose mit Rolle, Fehlergrund, Kanal und Asset-Pfad ausgeben, ohne auf native TTS zurueckzufallen. Ein Schadensausteiler-Tod erzeugt keinen Bildschirmtext und mangels statischer WAV-Datei keine Audioausgabe, bleibt aber fuer Death-Counter und Tooltips gezaehlt. Der Settings-Schalter (`deathAlertEnabled`, Default an) ist der Master-Gate fuer DeathWatch-Erkennung und Bildschirmwarnung; Tank- und Heiler-WAV-Ausgaben werden separat ueber `soundTankDiedEnabled` und `soundHealerDiedEnabled` geschaltet. Stirbt der lokale Spieler selbst als Tank oder Heiler, duerfen die zusaetzlichen Settings-Schalter `soundOwnTankDiedEnabled` und `soundOwnHealerDiedEnabled` als Child-Optionen unter den jeweiligen Tank-/Heiler-WAV-Schaltern nur die eigene WAV-Ausgabe stummschalten; Bildschirmwarnung, Death-Counter und Tank-/Heiler-WAVs fuer andere Gruppenmitglieder bleiben unveraendert. Im Raid bleibt der Pfad ueber die Raid-Unterdrueckung des Event-Dispatches aus. Die freigegebenen deutschen Ansagen verwenden ab 2026-10-20 kompakte Ogg-Vorbis-Dateien mit derselben maennlichen Stimme 6, 24 kHz mono und -19,1 LUFS (+/-0,25 LU); die englischen Dateien bleiben 44,1-kHz-Mono-Vorbis-Dateien.
- Ersetzte Festlegung (2026-11-02): "Der Todesalarm rendert nur waehrend eines aktiven M+-Runs eine grosse rote rahmenlose Bildschirmwarnung mit Scale-Punch-Animation; bei reduzierten Animationen erscheint sie ohne Scale-Punch und Einblendung (Regel 125). Diese Bildschirmwarnung ist strikt auf Tank und Heiler begrenzt und zeigt ausschliesslich den lokalisierten rollenbasierten Text ohne Namen in Grossbuchstaben; `enUS` und alle nicht separat lokalisierten Client-Locales zeigen `TANK DIED` / `HEALER DIED`, `deDE` zeigt `TANK TOT` / `HEILER TOT`. Die Erkennung laeuft edge-getriggert ueber `UNIT_HEALTH` pro GUID fuer `player` und `party1`-`party4` und feuert fuer Tank, Heiler und Schadensausteiler: nur der Uebergang lebendig zu tot loest genau einen Alarm aus, eine Wiederbelebung schaltet die Flanke neu scharf, Challenge-Start, Challenge-Ende und Challenge-Abbruch setzen die Death-Edge-Flags und die sichtbaren Death-Counter zurueck, und Roster-Updates verwerfen Flags verlassener Spieler. Da der `UNIT_HEALTH`-Strom fuer den lokalen Spieler weder im Totfenster noch am Ende eines Geisterlaufs eine garantierte Stichprobe liefert, muessen `PLAYER_DEAD`, `PLAYER_ALIVE` und `PLAYER_UNGHOST` dieselbe Auswertung fuer `player` zusaetzlich ausloesen: `PLAYER_DEAD` gilt auch dann als Tod, wenn der Zustandslesevorgang maskiert ist, waehrend `PLAYER_ALIVE` und `PLAYER_UNGHOST` nur neu auswerten und die Flanke niemals blind zuruecksetzen duerfen. `CHALLENGE_MODE_DEATH_COUNT_UPDATED` muss zusaetzlich zum M+-Timer alle fuenf Slots in fester Reihenfolge neu abtasten, damit Tode ohne Health-Stichprobe nicht verloren gehen. Aus denselben beobachteten DeathWatch-Flanken muss pro Spieler ein Death-Counter gefuehrt werden; dieser Counter muss auch fuer Schadensausteiler-Tode inkrementieren, deren Audio-Event nach totem Tank plus totem Heiler unterdrueckt wird. Es gibt keine Death-Audio-Burst-Pause mehr: jeder Tank- und Heiler-Tod wird angesagt, pro Spieler genau einmal je Todesflanke; kurz aufeinanderfolgende Ansagen spielen nacheinander im Abstand von 1,25 Sekunden statt sich zu ueberlagern (User-Entscheidung, 2026-10-17). Die Roster-Zeile muss fuer Spieler mit mindestens einem gezaehlten Tod einen Totenkopfmarker am Namen mit der gezaehlten Todesanzahl als roter Zahl anzeigen, bereits ab dem ersten Tod; der Roster-Mouseover muss die genaue Todesanzahl anzeigen. Die M+-Timer-Zeile darf neben dem Totenkopf nur die gezaehlte Gesamttodesanzahl sichtbar anzeigen, nicht die Zeitstrafe. Der Mouseover ueber dem Totenkopf in der M+-Timer-Zeile muss die gezaehlten Spieler-Tode als alphabetisch nach Spielernamen sortierte Liste `Name Anzahl` anzeigen und eine positive M+-Todeszeitstrafe als eigene Tooltip-Zeile anzeigen. Im aktiven M+-Killtracker muss derselbe gezaehlte Gesamtwert als Totenkopfmarker mit roter Zahl direkt hinter dem aktiven Dungeon-/Keynamen erscheinen. Diese Death-Counter-Anzeigen werden bei Key-Abschluss, Key-Abbruch und stale Challenge-Reset zusammen mit dem M+-Timer sowie den Battle-Res- und Bloodlust-Timern geloescht; Gruppenverlassen ohne Challenge-Ende darf keine neuen Werte erfinden. Wenn nach den aktuellen DeathWatch-Flags bereits mindestens ein Tank und mindestens ein Heiler tot sind, darf ein danach sterbender Schadensausteiler kein Rollen-Todesevent mehr fuer die Audio-Ausgabe ausloesen. Wenn zwei unterschiedliche Spieler in direkt aufeinanderfolgenden DeathWatch-Todesflanken sterben, muss die zweite Flanke sofort eine 30-Sekunden-Pause fuer Death-Audio starten und selbst als audio-unterdrueckt markiert werden; weitere Death-Audio-Ausgaben bleiben bis zum Ablauf dieser festen Pause stumm, die Pause wird durch weitere Tode waehrenddessen nicht verlaengert, und die naechste Todesflanke nach Ablauf darf wieder Audio erlauben. Der eigene Tod alarmiert ebenfalls; Disconnects und Zustaende ausserhalb eines aktiven Keys bleiben stumm. Statische Death-WAV-Dateien existieren nur fuer Tank und Heiler und muessen ueber `TankDied.wav` beziehungsweise `HealerDied.wav` aus der Sound-Registry abgespielt werden; fuer `deDE` muessen stattdessen `TankDied_deDE.ogg` beziehungsweise `HealerDied_deDE.ogg` abgespielt werden, waehrend alle anderen Client-Locales die englischen Dateien verwenden. Ein fehlgeschlagener Tank-/Heiler-WAV-Start muss eine Diagnose mit Rolle, Fehlergrund, Kanal und Asset-Pfad ausgeben, ohne auf native TTS zurueckzufallen. Ein Schadensausteiler-Tod erzeugt keinen Bildschirmtext und mangels statischer WAV-Datei keine Audioausgabe, bleibt aber fuer Death-Counter und Tooltips gezaehlt. Der Settings-Schalter (`deathAlertEnabled`, Default an) ist der Master-Gate fuer DeathWatch-Erkennung und Bildschirmwarnung; Tank- und Heiler-WAV-Ausgaben werden separat ueber `soundTankDiedEnabled` und `soundHealerDiedEnabled` geschaltet. Stirbt der lokale Spieler selbst als Tank oder Heiler, duerfen die zusaetzlichen Settings-Schalter `soundOwnTankDiedEnabled` und `soundOwnHealerDiedEnabled` als Child-Optionen unter den jeweiligen Tank-/Heiler-WAV-Schaltern nur die eigene WAV-Ausgabe stummschalten; Bildschirmwarnung, Death-Counter und Tank-/Heiler-WAVs fuer andere Gruppenmitglieder bleiben unveraendert. Im Raid bleibt der Pfad ueber die Raid-Unterdrueckung des Event-Dispatches aus. Die freigegebenen deutschen Ansagen verwenden ab 2026-10-20 kompakte Ogg-Vorbis-Dateien mit derselben maennlichen Stimme 6, 24 kHz mono und -19,1 LUFS (+/-0,25 LU); die bisherigen PCM-/WAV-Vorgaben gelten nur noch fuer die unveraenderten englischen Dateien." — die englischen Sprachansagen liegen jetzt als Ogg-Vorbis-Dateien vor, und die Sprache der Ansage folgt der Addon-Sprache statt der Client-Locale.
- Ersetzte Festlegung (Benutzerfreigabe, 2026-10-20): "Der Todesalarm rendert nur waehrend eines aktiven M+-Runs eine grosse rote rahmenlose Bildschirmwarnung mit Scale-Punch-Animation; bei reduzierten Animationen erscheint sie ohne Scale-Punch und Einblendung (Regel 125). Diese Bildschirmwarnung ist strikt auf Tank und Heiler begrenzt und zeigt ausschliesslich den lokalisierten rollenbasierten Text ohne Namen in Grossbuchstaben; `enUS` und alle nicht separat lokalisierten Client-Locales zeigen `TANK DIED` / `HEALER DIED`, `deDE` zeigt `TANK TOT` / `HEILER TOT`. Die Erkennung laeuft edge-getriggert ueber `UNIT_HEALTH` pro GUID fuer `player` und `party1`-`party4` und feuert fuer Tank, Heiler und Schadensausteiler: nur der Uebergang lebendig zu tot loest genau einen Alarm aus, eine Wiederbelebung schaltet die Flanke neu scharf, Challenge-Start, Challenge-Ende und Challenge-Abbruch setzen die Death-Edge-Flags und die sichtbaren Death-Counter zurueck, und Roster-Updates verwerfen Flags verlassener Spieler. Da der `UNIT_HEALTH`-Strom fuer den lokalen Spieler weder im Totfenster noch am Ende eines Geisterlaufs eine garantierte Stichprobe liefert, muessen `PLAYER_DEAD`, `PLAYER_ALIVE` und `PLAYER_UNGHOST` dieselbe Auswertung fuer `player` zusaetzlich ausloesen: `PLAYER_DEAD` gilt auch dann als Tod, wenn der Zustandslesevorgang maskiert ist, waehrend `PLAYER_ALIVE` und `PLAYER_UNGHOST` nur neu auswerten und die Flanke niemals blind zuruecksetzen duerfen. `CHALLENGE_MODE_DEATH_COUNT_UPDATED` muss zusaetzlich zum M+-Timer alle fuenf Slots in fester Reihenfolge neu abtasten, damit Tode ohne Health-Stichprobe nicht verloren gehen. Aus denselben beobachteten DeathWatch-Flanken muss pro Spieler ein Death-Counter gefuehrt werden; dieser Counter muss auch fuer Schadensausteiler-Tode inkrementieren, deren Audio-Event nach totem Tank plus totem Heiler unterdrueckt wird. Es gibt keine Death-Audio-Burst-Pause mehr: jeder Tank- und Heiler-Tod wird angesagt, pro Spieler genau einmal je Todesflanke; kurz aufeinanderfolgende Ansagen spielen nacheinander im Abstand von 1,25 Sekunden statt sich zu ueberlagern (User-Entscheidung, 2026-10-17). Die Roster-Zeile muss fuer Spieler mit mindestens einem gezaehlten Tod einen Totenkopfmarker am Namen mit der gezaehlten Todesanzahl als roter Zahl anzeigen, bereits ab dem ersten Tod; der Roster-Mouseover muss die genaue Todesanzahl anzeigen. Die M+-Timer-Zeile darf neben dem Totenkopf nur die gezaehlte Gesamttodesanzahl sichtbar anzeigen, nicht die Zeitstrafe. Der Mouseover ueber dem Totenkopf in der M+-Timer-Zeile muss die gezaehlten Spieler-Tode als alphabetisch nach Spielernamen sortierte Liste `Name Anzahl` anzeigen und eine positive M+-Todeszeitstrafe als eigene Tooltip-Zeile anzeigen. Im aktiven M+-Killtracker muss derselbe gezaehlte Gesamtwert als Totenkopfmarker mit roter Zahl direkt hinter dem aktiven Dungeon-/Keynamen erscheinen. Diese Death-Counter-Anzeigen werden bei Key-Abschluss, Key-Abbruch und stale Challenge-Reset zusammen mit dem M+-Timer sowie den Battle-Res- und Bloodlust-Timern geloescht; Gruppenverlassen ohne Challenge-Ende darf keine neuen Werte erfinden. Wenn nach den aktuellen DeathWatch-Flags bereits mindestens ein Tank und mindestens ein Heiler tot sind, darf ein danach sterbender Schadensausteiler kein Rollen-Todesevent mehr fuer die Audio-Ausgabe ausloesen. Wenn zwei unterschiedliche Spieler in direkt aufeinanderfolgenden DeathWatch-Todesflanken sterben, muss die zweite Flanke sofort eine 30-Sekunden-Pause fuer Death-Audio starten und selbst als audio-unterdrueckt markiert werden; weitere Death-Audio-Ausgaben bleiben bis zum Ablauf dieser festen Pause stumm, die Pause wird durch weitere Tode waehrenddessen nicht verlaengert, und die naechste Todesflanke nach Ablauf darf wieder Audio erlauben. Der eigene Tod alarmiert ebenfalls; Disconnects und Zustaende ausserhalb eines aktiven Keys bleiben stumm. Statische Death-WAV-Dateien existieren nur fuer Tank und Heiler und muessen ueber `TankDied.wav` beziehungsweise `HealerDied.wav` aus der Sound-Registry abgespielt werden; fuer `deDE` muessen stattdessen `TankDied_deDE.wav` beziehungsweise `HealerDied_deDE.wav` abgespielt werden, waehrend alle anderen Client-Locales die englischen Dateien verwenden. Ein fehlgeschlagener Tank-/Heiler-WAV-Start muss eine Diagnose mit Rolle, Fehlergrund, Kanal und Asset-Pfad ausgeben, ohne auf native TTS zurueckzufallen. Ein Schadensausteiler-Tod erzeugt keinen Bildschirmtext und mangels statischer WAV-Datei keine Audioausgabe, bleibt aber fuer Death-Counter und Tooltips gezaehlt. Der Settings-Schalter (`deathAlertEnabled`, Default an) ist der Master-Gate fuer DeathWatch-Erkennung und Bildschirmwarnung; Tank- und Heiler-WAV-Ausgaben werden separat ueber `soundTankDiedEnabled` und `soundHealerDiedEnabled` geschaltet. Stirbt der lokale Spieler selbst als Tank oder Heiler, duerfen die zusaetzlichen Settings-Schalter `soundOwnTankDiedEnabled` und `soundOwnHealerDiedEnabled` als Child-Optionen unter den jeweiligen Tank-/Heiler-WAV-Schaltern nur die eigene WAV-Ausgabe stummschalten; Bildschirmwarnung, Death-Counter und Tank-/Heiler-WAVs fuer andere Gruppenmitglieder bleiben unveraendert. Im Raid bleibt der Pfad ueber die Raid-Unterdrueckung des Event-Dispatches aus.". Die bestaetigte deutsche Gesamthoerprobe ersetzt Dateiformat, Stimme und genannte Kurztexte; Event-Gates und englische Ansagen bleiben bestehen.
- Erforderliche Tests:
  - SoundUtils approved German Ogg package stays compact and single-announcement length
  - DeathWatch fires tank death alert once per active-key death
  - DeathWatch fires healer death alert with role resolved at death time
  - DeathWatch stays silent outside an active M+ key
  - DeathWatch stays silent when the death alert setting is disabled
  - DeathWatch fires again after revive and renewed death
  - DeathWatch fires for damage-dealer deaths so they can be tracked
  - DeathWatch suppresses damage-dealer death-audio event after tank and healer are dead
  - DeathWatch announces every different player death once, however close together
  - DeathWatch ignores disconnected units
  - DeathWatch alerts for the local player's own death
  - DeathWatch counts repeated own deaths through PLAYER_DEAD and PLAYER_UNGHOST
  - DeathWatch treats PLAYER_DEAD as dead when the state read is unreadable
  - DeathWatch re-samples every party slot on CHALLENGE_MODE_DEATH_COUNT_UPDATED
  - DeathWatch resets dead flags on challenge lifecycle events
  - DeathWatch clears per-player death counts on challenge end and reset
  - PLAYER_ENTERING_WORLD resets stale challenge death counters with visible UI
  - DeathWatch keeps counting damage-dealer deaths even when audio is suppressed
  - DeathWatch roster update drops dead flags of departed players
  - DeathAlert renders big red death text and restarts animation on repeated show
  - DeathAlert drops the scale punch and fade-in when reduced motion is enabled
  - DeathAlert uses German role death text for deDE locale
  - Factory death alert wiring routes role deaths to alert and static WAV sound
  - Factory death alert keeps the on-screen warning to tank and healer
  - Factory death alert can suppress only the local player's own tank and healer death WAVs
  - Factory death alert drops immediate duplicate tank and healer role announcements
  - Factory death alert plays a healer death right after a tank death without overlap
  - Factory death alert reports failed static WAV playback without TTS fallback
  - Roster display appends skull marker and death count from the first death on
  - Roster row tooltip shows tracked Mythic+ death count
  - BuildDeathSummaryTooltipLines sorts tracked Mythic+ deaths by player name
  - BuildDeathTimeLostTooltipLine moves death penalty into the skull tooltip
  - SoundUtils registry gates tank and healer death WAV files behind separate settings
  - SoundUtils tank and healer death settings disable only their own WAV playback
  - SoundUtils death Ogg assets stay single-announcement length
  - SoundUtils resolves German spoken Ogg assets only for deDE
  - Settings panel exposes separate tank and healer death sound toggles

### RULE-READYCHECK-KOMPLETT-KLANG
- Regelnummer: 81
- Status: aktiv
- Zusammenfassung: Der Ready-Check-Komplett-Klang nutzt `Interface\AddOns\isiLive\sounds\BttF_Tinkle.ogg`, bei eingeschalteter Option `soundReadyCheckCompleteVoiceEnabled` (Default an, Regel 266) stattdessen die Sprachansage `ReadyCheckComplete.ogg` bzw. fuer `deDE` `ReadyCheckComplete_deDE.ogg`, und darf pro Ready-Check-Zyklus genau einmal abgespielt werden, sobald waehrend eines aktiven Ready-Checks exakt fuenf gueltige Roster-Units (`player` und `party1`-`party4`, keine Geister) als bereit markiert sind. Vor dem fuenften bereiten Spieler, bei weniger als fuenf gueltigen Teilnehmern, bei Geister-Zeilen, nach beendetem Ready-Check oder wenn `soundReadyCheckCompleteEnabled` deaktiviert ist, bleibt der Klang stumm. Der Klang muss in der Sound-Registry und in den Settings mit Preview-Schalter verfuegbar sein und dieselbe `soundOutputChannel`-Ausgabe wie andere eingebaute Sounds verwenden. Der vorhandene Effekt bleibt inhaltlich erhalten und ist auf -19,1 LUFS angeglichen.
- Ersetzte Festlegung (Benutzerentscheidung, 2026-11-21): "Der Ready-Check-Komplett-Klang nutzt `Interface\AddOns\isiLive\sounds\BttF_Tinkle.ogg` und darf pro Ready-Check-Zyklus genau einmal abgespielt werden, sobald waehrend eines aktiven Ready-Checks exakt fuenf gueltige Roster-Units (`player` und `party1`-`party4`, keine Geister) als bereit markiert sind. Vor dem fuenften bereiten Spieler, bei weniger als fuenf gueltigen Teilnehmern, bei Geister-Zeilen, nach beendetem Ready-Check oder wenn `soundReadyCheckCompleteEnabled` deaktiviert ist, bleibt der Klang stumm. Der Klang muss in der Sound-Registry und in den Settings mit Preview-Schalter verfuegbar sein und dieselbe `soundOutputChannel`-Ausgabe wie andere eingebaute Sounds verwenden. Der vorhandene Effekt bleibt inhaltlich erhalten und ist auf -19,1 LUFS angeglichen." — die Sprachansage ersetzt standardmaessig den Effekt; mit ausgeschalteter Option bleibt `BttF_Tinkle.ogg`.
- Ersetzte Festlegung (Benutzerfreigabe, 2026-10-20): "Der Ready-Check-Komplett-Klang nutzt `Interface\AddOns\isiLive\sounds\BttF_Tinkle.wav` und darf pro Ready-Check-Zyklus genau einmal abgespielt werden, sobald waehrend eines aktiven Ready-Checks exakt fuenf gueltige Roster-Units (`player` und `party1`-`party4`, keine Geister) als bereit markiert sind. Vor dem fuenften bereiten Spieler, bei weniger als fuenf gueltigen Teilnehmern, bei Geister-Zeilen, nach beendetem Ready-Check oder wenn `soundReadyCheckCompleteEnabled` deaktiviert ist, bleibt der Klang stumm. Der Klang muss in der Sound-Registry und in den Settings mit Preview-Schalter verfuegbar sein und dieselbe `soundOutputChannel`-Ausgabe wie andere eingebaute Sounds verwenden.". Die bestaetigte deutsche Gesamthoerprobe ersetzt Dateiformat, Stimme und genannte Kurztexte; Event-Gates und englische Ansagen bleiben bestehen.
- Erforderliche Tests:
  - SoundUtils voice option plays the localized voice line, the effect when off and the voice by default
  - SoundUtils approved German Ogg package stays compact and single-announcement length
  - Event handlers play ready-check complete sound once when all five players are ready
  - Event handlers keep ready-check complete sound silent unless exactly five players are ready
  - Architecture ready check refresh stays wired through runtime setup and controller wiring
  - SoundUtils ready-check-complete setting disables BttF playback
  - Settings panel exposes ready-check-complete sound toggle and preview

### RULE-SYNC-HELLO-ACK-LOOP-BREAKER
- Regelnummer: 82
- Status: aktiv
- Zusammenfassung: Ein eingehendes `HELLO` loest den vollen Peer-State-Fan-out (hello-ack) nur aus, wenn es ein initiales HELLO ist (Source `local`, `group`, `refresh` oder legacy ohne Source-Feld). HELLOs mit Source `hello-ack` oder `reqsync-ack` sind selbst Fan-out-Antworten und duerfen keinen weiteren Ack-Fan-out ausloesen. Ohne diesen Loop-Breaker beantworten sich zwei Clients endlos gegenseitig (der Fan-out-Hello wird mit force am 8s-Hello-Rate-Limit vorbei gesendet), die Dauerflut staut die ChatThrottleLib-Sendequeue um ~30 Sekunden auf und gespiegelte `SKCD`-Sperren reflektieren endlos zwischen den Peers, sodass der Share-Keys-Button nie wieder frei wird.
- Erforderliche Tests:
  - Sync ProcessAddonMessage does not ack hello-ack or reqsync-ack fan-out hellos
  - Sync ProcessAddonMessage handles HELLO, REQSYNC, and KEY payloads
  - ControllerWiring sendShareKeysCooldownState mirrors only the locally owned cooldown
  - Roster panel share keys button reports only locally owned locks for SKCD mirroring
  - Share keys SKCD reflection dies after one hop across real wiring and buttons

### RULE-TTS-ANSAGEN
- Regelnummer: 83
- Status: veraltet
- Zusammenfassung: Gesprochene Text-to-Speech-Ansagen laufen ueber `SoundUtils.SpeakTts` mit der WoW-12.0-Signatur `C_VoiceChat.SpeakText(voiceID, text, rate, volume[, overlap])` (das `destination`-Argument wurde in 12.0 entfernt). Das Feature ist opt-in ueber `ttsAnnouncementsEnabled` (Default aus). `SpeakTts` ist fail-closed: ohne `C_VoiceChat.GetTtsVoices`/`SpeakText`, ohne verfuegbare Stimme oder bei leerem Text wird nichts gesprochen und `false` zurueckgegeben. Die Stimme ist die per `ttsVoiceID` gewaehlte, sofern sie in der Live-Stimmenliste existiert, sonst die erste Systemstimme; die Sprechgeschwindigkeit kommt aus `C_TTSSettings.GetSpeechRate()` (Fallback 0), die Lautstaerke aus `ttsVolume` (0..100, Default 100). TTS umgeht bewusst die Master/SFX-Soundkanaele (genehmigte Ausnahme der Sound-Channel-Policy). Es gilt dasselbe 1-Sekunden-Spam-Fenster wie bei `Play`. Der gesprochene Todes-Text wird aus zwei Templates und einem Deskriptor gebaut: `ttsAnnounceName` (Default aus) bestimmt, ob der Spielername genannt wird (`TTS_NAMED_DIED_FMT` mit Name plus Deskriptor) oder nur der Deskriptor (`TTS_DIED_FMT`). `ttsAnnounceName` und `ttsAnnounceClass` duerfen nicht gleichzeitig aktiv sein; die Settings-UI muss beim Aktivieren eines Schalters den jeweils anderen ausschalten, und wenn alte SavedVariables beide Werte auf `true` enthalten, muss der Klassenmodus gewinnen und die Namensansage runtime-seitig als aus gelten. `ttsAnnounceClass` (Default aus) bestimmt den Tank-/Heiler-Deskriptor: bei an der lokalisierte Klassenname via `UnitClass` (Secret-Value-guarded), sonst das lokalisierte Rollenwort (`TTS_ROLE_TANK` / `TTS_ROLE_HEALER`). Schadensausteiler-Tode muessen unabhaengig vom `ttsAnnounceClass`-Schalter zuerst die lokalisierte Klasse via `UnitClass` als Deskriptor sprechen, zum Beispiel `Hunter died`; ist die Klasse nicht lesbar, faellt der Deskriptor auf das Rollenwort (`TTS_ROLE_DAMAGER`) zurueck. Ist der Name nicht aufloesbar (Secret-Value, leer), wird die namenlose Form gesprochen. Der lokale eigene Tod darf keine gesprochene TTS-Ansage erzeugen. Gesprochene Ansagen decken Tank, Heiler und Schadensausteiler ab; Schadensausteiler werden jedoch nicht mehr angesagt, wenn nach den DeathWatch-Flags bereits Tank und Heiler tot sind oder wenn DeathWatch wegen zwei direkt aufeinanderfolgenden Todesflanken unterschiedlicher Spieler eine 30-Sekunden-Death-TTS-Burst-Pause markiert. Schlaegt der TTS-Pfad fehl oder ist er deaktiviert, spielt der Death-Alert die WAV-Datei nur fuer Tank/Heiler; fuer Schadensausteiler gibt es keine WAV, ein DPS-Tod bleibt ohne TTS also stumm. Ist TTS aktiviert und eine Death-TTS-Burst-Pause markiert, darf kein WAV-Fallback anstelle der unterdrueckten gesprochenen Ansage abgespielt werden; die rote Tank-/Heiler-Bildschirmwarnung bleibt davon unberuehrt. Der `deathAlertEnabled`-Schalter und die Raid-Unterdrueckung bleiben vorgelagert wirksam; die TTS-Schalter waehlen nur die Klangform und den Wortlaut.
- Erforderliche Tests:
  - SoundUtils SpeakTts fails closed without the voice-chat API
  - SoundUtils SpeakTts fails closed when no system voice is available
  - SoundUtils SpeakTts speaks with the 12.0 argument order and honours the spam window
  - SoundUtils SpeakTts prefers the configured voice id and clamps the volume
  - SoundUtils IsTtsEnabled defaults to off and follows the setting
  - SoundUtils ShouldAnnounceName defaults off and class mode wins stale conflicts
  - SoundUtils ShouldAnnounceClass defaults off and follows the setting
  - Factory death alert speaks the player name when TTS is enabled
  - Factory death alert announces the role word when names are off
  - Factory death alert announces the class when class mode is on
  - Factory death alert announces a damage-dealer death via class TTS only
  - Factory death alert suppresses TTS for the local player's own death
  - DeathWatch suppresses damage-dealer TTS event after tank and healer are dead
  - DeathWatch pauses death TTS for 30 seconds after two consecutive player deaths
  - Factory death alert suppresses paused death TTS without hiding tank or healer warnings
  - Factory death alert keeps recorded wav fallback when TTS is disabled during a burst pause
  - Factory death alert falls back to a nameless announcement for a secret or missing name
  - Factory death alert falls back to the recorded wav when TTS is disabled or unavailable
  - Settings panel exposes the spoken-alert toggle and TTS preview
  - Settings panel exposes the TTS name and class toggles

### RULE-STATISCHE-WAV-STATT-NATIVE-TTS
- Regelnummer: 84
- Status: aktiv
- Zusammenfassung: Native WoW-Text-to-Speech-Ausgabe ist fuer isiLive deaktiviert. `SoundUtils` darf keinen `SpeakTts`-Wrapper, keinen `C_VoiceChat.SpeakText`-Aufruf und keine TTS-Konfigurationshelfer fuer Name, Klasse, Stimme, Lautstaerke oder Systemstimme bereitstellen. Die entfernten SavedVariable-Felder `ttsAnnouncementsEnabled`, `ttsAnnounceName`, `ttsAnnounceClass`, `ttsVoiceID` und `ttsVolume` duerfen beim Sanitize nicht als bekannte Defaults erzeugt werden, und die Sound-Settings duerfen die entfernten TTS-Schalter nicht rendern oder persistieren. Death-Audio verwendet ausschliesslich statische WAV-Dateien aus der Sound-Registry: `TankDied.ogg` fuer Tank-Tode und `HealerDied.ogg` fuer Heiler-Tode; fuer `deDE` verwendet dieselbe Registry `TankDied_deDE.ogg` und `HealerDied_deDE.ogg`, alle anderen Addon-Sprachen bleiben beim englischen Default. Tank- und Heiler-Death-WAVs muessen in den Sound-Settings als getrennte Ausgaben mit eigenen Schaltern sichtbar sein und als kurze 24-kHz-Mono-Vorbis-Dateien vorliegen. Zusaetzliche Sound-Settings muessen die eigene Tank- beziehungsweise Heiler-Tod-WAV-Ausgabe als eingerueckte Child-Option direkt unter dem jeweiligen Tank-/Heiler-Tod-Klanghinweis separat abschaltbar machen, ohne die globalen Tank-/Heiler-WAVs oder die Bildschirmwarnung zu deaktivieren. Schadensausteiler-Tode bleiben fuer DeathWatch, Roster-Marker und Tooltips gezaehlt, erzeugen aber mangels statischer WAV-Datei keine Audioausgabe. Die Ready-Hinweise fuer Battle-Res und Bloodlust bleiben statische WAV-Dateien (`BattleRezReady.ogg` und `BloodlustReady.ogg`); fuer `deDE` verwendet die Registry `BattleRezReady_deDE.ogg` und `BloodlustReady_deDE.ogg`, alle anderen Addon-Sprachen bleiben beim englischen Default. Der Power-Infusion-Empfangsklang bleibt ebenfalls eine statische WAV-Datei (`PowerInfusionReceived.ogg`); fuer `deDE` verwendet die Registry `PowerInfusionReceived_deDE.ogg`, alle anderen Addon-Sprachen bleiben beim englischen Default. Der Incoming-Summon-Klang bleibt fuer alle Nicht-`deDE`-Locales `Portal.ogg`; fuer `deDE` verwendet die Registry `Portal_deDE.ogg` mit der gesprochenen Ansage `Du wirst beschworen.`. Alle diese Dateien folgen weiterhin `soundOutputChannel` sowie ihren eigenen Sound-Settings. Die freigegebenen deutschen Ansagen verwenden ab 2026-10-20 kompakte Ogg-Vorbis-Dateien mit derselben maennlichen Stimme 6, 24 kHz mono und -19,1 LUFS (+/-0,25 LU); ab 2026-11-21 sind auch die englischen Ansagen lokal mit derselben Stimme 6 auf Englisch erzeugt (24 kHz mono, -19,1 LUFS); die Dateinamen bleiben unveraendert. Neue Sprachansagen fuer Effekte regelt Regel 266.
- Ersetzte Festlegung (Benutzerentscheidung, 2026-11-21): "Native WoW-Text-to-Speech-Ausgabe ist fuer isiLive deaktiviert. `SoundUtils` darf keinen `SpeakTts`-Wrapper, keinen `C_VoiceChat.SpeakText`-Aufruf und keine TTS-Konfigurationshelfer fuer Name, Klasse, Stimme, Lautstaerke oder Systemstimme bereitstellen. Die entfernten SavedVariable-Felder `ttsAnnouncementsEnabled`, `ttsAnnounceName`, `ttsAnnounceClass`, `ttsVoiceID` und `ttsVolume` duerfen beim Sanitize nicht als bekannte Defaults erzeugt werden, und die Sound-Settings duerfen die entfernten TTS-Schalter nicht rendern oder persistieren. Death-Audio verwendet ausschliesslich statische WAV-Dateien aus der Sound-Registry: `TankDied.ogg` fuer Tank-Tode und `HealerDied.ogg` fuer Heiler-Tode; fuer `deDE` verwendet dieselbe Registry `TankDied_deDE.ogg` und `HealerDied_deDE.ogg`, alle anderen Addon-Sprachen bleiben beim englischen Default. Tank- und Heiler-Death-WAVs muessen in den Sound-Settings als getrennte Ausgaben mit eigenen Schaltern sichtbar sein und als kurze 44,1-kHz-Mono-Vorbis-Dateien vorliegen. Zusaetzliche Sound-Settings muessen die eigene Tank- beziehungsweise Heiler-Tod-WAV-Ausgabe als eingerueckte Child-Option direkt unter dem jeweiligen Tank-/Heiler-Tod-Klanghinweis separat abschaltbar machen, ohne die globalen Tank-/Heiler-WAVs oder die Bildschirmwarnung zu deaktivieren. Schadensausteiler-Tode bleiben fuer DeathWatch, Roster-Marker und Tooltips gezaehlt, erzeugen aber mangels statischer WAV-Datei keine Audioausgabe. Die Ready-Hinweise fuer Battle-Res und Bloodlust bleiben statische WAV-Dateien (`BattleRezReady.ogg` und `BloodlustReady.ogg`); fuer `deDE` verwendet die Registry `BattleRezReady_deDE.ogg` und `BloodlustReady_deDE.ogg`, alle anderen Addon-Sprachen bleiben beim englischen Default. Der Power-Infusion-Empfangsklang bleibt ebenfalls eine statische WAV-Datei (`PowerInfusionReceived.ogg`); fuer `deDE` verwendet die Registry `PowerInfusionReceived_deDE.ogg`, alle anderen Addon-Sprachen bleiben beim englischen Default. Der Incoming-Summon-Klang bleibt fuer alle Nicht-`deDE`-Locales `Portal.ogg`; fuer `deDE` verwendet die Registry `Portal_deDE.ogg` mit der gesprochenen Ansage `Du wirst beschworen.`. Alle diese Dateien folgen weiterhin `soundOutputChannel` sowie ihren eigenen Sound-Settings. Die freigegebenen deutschen Ansagen verwenden ab 2026-10-20 kompakte Ogg-Vorbis-Dateien mit derselben maennlichen Stimme 6, 24 kHz mono und -19,1 LUFS (+/-0,25 LU); die englischen Dateien bleiben 44,1-kHz-Mono-Vorbis-Dateien." — die englischen Sprachansagen sind jetzt mit Stimme 6 auf Englisch erzeugt und liegen wie die deutschen als 24-kHz-Dateien vor.
- Ersetzte Festlegung (2026-11-02): "Native WoW-Text-to-Speech-Ausgabe ist fuer isiLive deaktiviert. `SoundUtils` darf keinen `SpeakTts`-Wrapper, keinen `C_VoiceChat.SpeakText`-Aufruf und keine TTS-Konfigurationshelfer fuer Name, Klasse, Stimme, Lautstaerke oder Systemstimme bereitstellen. Die entfernten SavedVariable-Felder `ttsAnnouncementsEnabled`, `ttsAnnounceName`, `ttsAnnounceClass`, `ttsVoiceID` und `ttsVolume` duerfen beim Sanitize nicht als bekannte Defaults erzeugt werden, und die Sound-Settings duerfen die entfernten TTS-Schalter nicht rendern oder persistieren. Death-Audio verwendet ausschliesslich statische WAV-Dateien aus der Sound-Registry: `TankDied.wav` fuer Tank-Tode und `HealerDied.wav` fuer Heiler-Tode; fuer `deDE` verwendet dieselbe Registry `TankDied_deDE.ogg` und `HealerDied_deDE.ogg`, alle anderen Client-Locales bleiben beim englischen Default. Tank- und Heiler-Death-WAVs muessen in den Sound-Settings als getrennte Ausgaben mit eigenen Schaltern sichtbar sein und als kurze, normalisierte 44,1-kHz-16-bit-PCM-Dateien mit kanonischem `fmt`-Chunk vorliegen. Zusaetzliche Sound-Settings muessen die eigene Tank- beziehungsweise Heiler-Tod-WAV-Ausgabe als eingerueckte Child-Option direkt unter dem jeweiligen Tank-/Heiler-Tod-Klanghinweis separat abschaltbar machen, ohne die globalen Tank-/Heiler-WAVs oder die Bildschirmwarnung zu deaktivieren. Schadensausteiler-Tode bleiben fuer DeathWatch, Roster-Marker und Tooltips gezaehlt, erzeugen aber mangels statischer WAV-Datei keine Audioausgabe. Die Ready-Hinweise fuer Battle-Res und Bloodlust bleiben statische WAV-Dateien (`BattleRezReady.wav` und `BloodlustReady.wav`); fuer `deDE` verwendet die Registry `BattleRezReady_deDE.ogg` und `BloodlustReady_deDE.ogg`, alle anderen Client-Locales bleiben beim englischen Default. Der Power-Infusion-Empfangsklang bleibt ebenfalls eine statische WAV-Datei (`PowerInfusionReceived.wav`); fuer `deDE` verwendet die Registry `PowerInfusionReceived_deDE.ogg`, alle anderen Client-Locales bleiben beim englischen Default. Der Incoming-Summon-Klang bleibt fuer alle Nicht-`deDE`-Locales `Portal.ogg`; fuer `deDE` verwendet die Registry `Portal_deDE.ogg` mit der gesprochenen Ansage `Du wirst beschworen.`. Alle diese Dateien folgen weiterhin `soundOutputChannel` sowie ihren eigenen Sound-Settings. Die freigegebenen deutschen Ansagen verwenden ab 2026-10-20 kompakte Ogg-Vorbis-Dateien mit derselben maennlichen Stimme 6, 24 kHz mono und -19,1 LUFS (+/-0,25 LU); die bisherigen PCM-/WAV-Vorgaben gelten nur noch fuer die unveraenderten englischen Dateien." — die englischen Sprachansagen liegen jetzt als Ogg-Vorbis-Dateien vor, und die Sprache der Ansage folgt der Addon-Sprache statt der Client-Locale.
- Ersetzte Festlegung (Benutzerfreigabe, 2026-10-20): "Native WoW-Text-to-Speech-Ausgabe ist fuer isiLive deaktiviert. `SoundUtils` darf keinen `SpeakTts`-Wrapper, keinen `C_VoiceChat.SpeakText`-Aufruf und keine TTS-Konfigurationshelfer fuer Name, Klasse, Stimme, Lautstaerke oder Systemstimme bereitstellen. Die entfernten SavedVariable-Felder `ttsAnnouncementsEnabled`, `ttsAnnounceName`, `ttsAnnounceClass`, `ttsVoiceID` und `ttsVolume` duerfen beim Sanitize nicht als bekannte Defaults erzeugt werden, und die Sound-Settings duerfen die entfernten TTS-Schalter nicht rendern oder persistieren. Death-Audio verwendet ausschliesslich statische WAV-Dateien aus der Sound-Registry: `TankDied.wav` fuer Tank-Tode und `HealerDied.wav` fuer Heiler-Tode; fuer `deDE` verwendet dieselbe Registry `TankDied_deDE.wav` und `HealerDied_deDE.wav`, alle anderen Client-Locales bleiben beim englischen Default. Tank- und Heiler-Death-WAVs muessen in den Sound-Settings als getrennte Ausgaben mit eigenen Schaltern sichtbar sein und als kurze, normalisierte 44,1-kHz-16-bit-PCM-Dateien mit kanonischem `fmt`-Chunk vorliegen. Zusaetzliche Sound-Settings muessen die eigene Tank- beziehungsweise Heiler-Tod-WAV-Ausgabe als eingerueckte Child-Option direkt unter dem jeweiligen Tank-/Heiler-Tod-Klanghinweis separat abschaltbar machen, ohne die globalen Tank-/Heiler-WAVs oder die Bildschirmwarnung zu deaktivieren. Schadensausteiler-Tode bleiben fuer DeathWatch, Roster-Marker und Tooltips gezaehlt, erzeugen aber mangels statischer WAV-Datei keine Audioausgabe. Die Ready-Hinweise fuer Battle-Res und Bloodlust bleiben statische WAV-Dateien (`BattleRezReady.wav` und `BloodlustReady.wav`); fuer `deDE` verwendet die Registry `BattleRezReady_deDE.wav` und `BloodlustReady_deDE.wav`, alle anderen Client-Locales bleiben beim englischen Default. Der Power-Infusion-Empfangsklang bleibt ebenfalls eine statische WAV-Datei (`PowerInfusionReceived.wav`); fuer `deDE` verwendet die Registry `PowerInfusionReceived_deDE.wav`, alle anderen Client-Locales bleiben beim englischen Default. Der Incoming-Summon-Klang bleibt fuer alle Nicht-`deDE`-Locales `Portal.ogg`; fuer `deDE` verwendet die Registry `Portal_deDE.wav` mit der gesprochenen Ansage `Beschwoerung aktiv`. Alle diese Dateien folgen weiterhin `soundOutputChannel` sowie ihren eigenen Sound-Settings.". Die bestaetigte deutsche Gesamthoerprobe ersetzt Dateiformat, Stimme und genannte Kurztexte; Event-Gates und englische Ansagen bleiben bestehen.
- Erforderliche Tests:
  - SoundUtils voice-instead-of-effect Ogg lines stay compact
  - SoundUtils approved German Ogg package stays compact and single-announcement length
  - SoundUtils keeps native SpeakText TTS disabled
  - Factory death alert uses only bundled tank and healer death WAVs
  - Factory death alert drops immediate duplicate tank and healer role announcements
  - Factory death alert plays a healer death right after a tank death without overlap
  - Settings panel keeps removed spoken TTS controls out of the sound UI
  - DBSchema.Sanitize does not create removed native TTS defaults
  - SoundUtils registry gates tank and healer death WAV files behind separate settings
  - SoundUtils tank and healer death settings disable only their own WAV playback
  - SoundUtils voice announcements follow the addon language over the client locale
  - SoundUtils death Ogg assets stay single-announcement length
  - SoundUtils resolves German spoken Ogg assets only for deDE
  - Settings panel exposes separate tank and healer death sound toggles
  - Factory death alert can suppress only the local player's own tank and healer death WAVs
  - SoundUtils Bloodlust-ready setting disables WAV playback
  - SoundUtils Battle Res-ready setting disables WAV playback
  - SoundUtils Power Infusion received setting disables WAV playback
  - Architecture gitignore keeps packaged sound assets trackable

### RULE-RAID-LFG-ACCEPT-STUMM
- Regelnummer: 85
- Status: aktiv
- Zusammenfassung: Eine angenommene Raid-LFG-Anmeldung darf keine isiLive Accepted-Invite-Centerbox rendern, auch wenn veraltete Raid-Accept-Callback-Setter noch aufgerufen werden. Der Raid-LFG-Accept-Pfad darf die M+-Zielpipeline nicht beruehren: kein `detectedMapID`, kein `activeInviteLeader`, kein `activeInviteTitleLevel`, kein Highlight-Callback und kein Target-Dungeon-Chatannounce. Wenn ein Raid-LFG-Accept eindeutig als Raid erkannt wird, darf nur der interne pending-Invite-Eintrag verbraucht werden.
- Erforderliche Tests:
  - AcceptedRaidInviteNotice stays silent for a Raid LFG listing with categoryID=3
  - AcceptedRaidInviteNotice remains silent even when the legacy enabled gate returns true
  - AcceptedRaidInviteNotice stays silent when the callback was never registered
  - Factory notices does not wire removed Raid accepted-invite callbacks

### RULE-UI-LAYOUT-BUDGETS
- Regelnummer: 86
- Status: aktiv
- Zusammenfassung: Sichtbare UI-Elemente mit dynamischen Texten oder wachsender Aktionszahl muessen ein explizites Layoutbudget haben. Rich-Center-Notices muessen ihre Hoehe ueber die Standardhoehe und ueber ein zu kleines explizites `maxHeight` hinaus erweitern, wenn verifizierte gewrappte Feldwerte sonst abgeschnitten wuerden. Die Main-Frame-Titelleiste muss Platz fuer die rechten Toolbar-Buttons reservieren; der fruehere optionale Titel-Hint bleibt gemaess Regel 107 in allen Layouts dauerhaft ausgeblendet. Das Demo-Simulations-Tablet muss seine Aktionen in einer zweispaltigen, kategorisierten Ansicht budgetieren, seine Frame-Hoehe mit der Anzahl der in der aktiven Kategorie sichtbaren Aktionsbuttons erweitern und nach dynamischen Hoehenaenderungen am Bildschirm geklemmt bleiben. Death-Alert-Text muss ein begrenztes zentriertes Textbudget nutzen und lange lokalisierte Texte wrappen koennen. Sound-Preview-Buttons muessen als Play-Aktion mit fontunabhaengigem Texture-Icon erkennbar sein und beim Hover einen kurzen Tooltip anzeigen.
- Erforderliche Tests:
  - Center notice rich layout expands height for long wrapped fields
  - Center notice rich layout ignores too-small explicit maxHeight for required content
  - Architecture main-frame title bar applies a toolbar-safe text budget
  - Horizontal mini mode arranges management buttons and helper icons in slim rows
  - Architecture M+ title omits beta label while settings retain beta status
  - Simulation tablet expands frame height for larger action grids
  - Simulation tablet reapplies screen clamp after dynamic height changes
  - Simulation tablet category tabs keep the control surface compact
  - DeathAlert renders big red death text and restarts animation on repeated show
  - Settings panel exposes ready-check-complete sound toggle and preview
  - Settings section navigation keeps a fixed-width tab per section and jumps within the scroll frame
  - Settings panel exposes sound toggles with the intended defaults
  - Settings display preview follows live values and reset restores display defaults only

### RULE-INCOMING-SUMMON-SOUND-LOOP
- Regelnummer: 87
- Status: aktiv
- Zusammenfassung: Wenn fuer den lokalen Spieler eine eingehende Beschwoerung verifiziert als `Enum.SummonStatus.Pending` beobachtet wird, spielt der bestehende Incoming-Summon-Klang sofort und bei aktivierter Option `soundIncomingSummonLoopEnabled` anschliessend alle 5 Sekunden erneut. Fuer `deDE` muss `Portal_deDE.ogg` mit der Ansage `Du wirst beschworen.` abgespielt werden; alle anderen Addon-Sprachen verwenden weiter `Portal.ogg`. Der Loop ist standardmaessig aktiv, ueber die Sound-Settings abschaltbar und darf nur weiterlaufen, solange ein Live-Status fuer `player` weiterhin verifiziert `Pending` meldet. Sobald der Status fuer `player` nicht mehr `Pending` ist, die Pending-Quelle fehlt, der Loop-Schalter aus ist oder Raidmodus aktiv wird, muss der Loop geschlossen stoppen; ein einzelner `CONFIRM_SUMMON`-Klang ohne verifizierbaren Pending-Status darf keinen geratenen Endlosloop starten.
- Ersetzte Festlegung (2026-11-02): "Wenn fuer den lokalen Spieler eine eingehende Beschwoerung verifiziert als `Enum.SummonStatus.Pending` beobachtet wird, spielt der bestehende Incoming-Summon-Klang sofort und bei aktivierter Option `soundIncomingSummonLoopEnabled` anschliessend alle 5 Sekunden erneut. Fuer `deDE` muss `Portal_deDE.ogg` mit der Ansage `Du wirst beschworen.` abgespielt werden; alle anderen Client-Locales verwenden weiter `Portal.ogg`. Der Loop ist standardmaessig aktiv, ueber die Sound-Settings abschaltbar und darf nur weiterlaufen, solange ein Live-Status fuer `player` weiterhin verifiziert `Pending` meldet. Sobald der Status fuer `player` nicht mehr `Pending` ist, die Pending-Quelle fehlt, der Loop-Schalter aus ist oder Raidmodus aktiv wird, muss der Loop geschlossen stoppen; ein einzelner `CONFIRM_SUMMON`-Klang ohne verifizierbaren Pending-Status darf keinen geratenen Endlosloop starten." — die englischen Sprachansagen liegen jetzt als Ogg-Vorbis-Dateien vor, und die Sprache der Ansage folgt der Addon-Sprache statt der Client-Locale.
- Ersetzte Festlegung (Benutzerfreigabe, 2026-10-20): "Wenn fuer den lokalen Spieler eine eingehende Beschwoerung verifiziert als `Enum.SummonStatus.Pending` beobachtet wird, spielt der bestehende Incoming-Summon-Klang sofort und bei aktivierter Option `soundIncomingSummonLoopEnabled` anschliessend alle 5 Sekunden erneut. Fuer `deDE` muss `Portal_deDE.wav` mit der Ansage `Beschwoerung aktiv` abgespielt werden; alle anderen Client-Locales verwenden weiter `Portal.ogg`. Der Loop ist standardmaessig aktiv, ueber die Sound-Settings abschaltbar und darf nur weiterlaufen, solange ein Live-Status fuer `player` weiterhin verifiziert `Pending` meldet. Sobald der Status fuer `player` nicht mehr `Pending` ist, die Pending-Quelle fehlt, der Loop-Schalter aus ist oder Raidmodus aktiv wird, muss der Loop geschlossen stoppen; ein einzelner `CONFIRM_SUMMON`-Klang ohne verifizierbaren Pending-Status darf keinen geratenen Endlosloop starten.". Die bestaetigte deutsche Gesamthoerprobe ersetzt Dateiformat, Stimme und genannte Kurztexte; Event-Gates und englische Ansagen bleiben bestehen.
- Erforderliche Tests:
  - SoundUtils approved German Ogg package stays compact and single-announcement length
  - INCOMING_SUMMON_CHANGED plays incoming-summon sound for pending player summons
  - INCOMING_SUMMON_CHANGED repeats incoming-summon sound every 5 seconds while pending
  - INCOMING_SUMMON_CHANGED respects disabled incoming-summon sound loop setting
  - INCOMING_SUMMON_CHANGED stops incoming-summon sound loop when setting is disabled during pending
  - INCOMING_SUMMON_CHANGED ignores non-player and non-pending summon updates
  - INCOMING_SUMMON_CHANGED fails closed when pending summon enum is unavailable
  - INCOMING_SUMMON_CHANGED suppresses incoming-summon sound in raid mode
  - SoundUtils resolves German spoken Ogg assets only for deDE
  - Settings panel exposes sound toggles with the intended defaults
  - DBSchema.Sanitize fills all defaults on an empty db

### RULE-V-LAYOUT-KURZLABELS-OHNE-SHAREKEYS
- Regelnummer: 88
- Status: aktiv
- Zusammenfassung: Im kompakten vertikalen `V`-Layout muessen die sichtbaren M+-Leader-Aktionsbuttons dieselben Kurzlabels wie im `H`-Layout verwenden: `RC` fuer Readycheck, `CD10` fuer den 10-Sekunden-Countdown und `CD0` fuer Countdown-Abbruch. Diese Aktionsbuttons muessen im `V`-Layout in einer engen linken Spalte mit reduziertem Button-Footprint stehen. Die Tool-Ueberschriften `M+Management` und `Marker` sowie der `Share Keys`-Button muessen im `V`-Layout ausgeblendet sein, und der durch entfernte Ueberschriften frei gewordene obere Raum muss fuer den kompakten Inhalt genutzt werden. Die acht M+Marker muessen im `V`-Layout als zwei eng stehende vertikale Spalten mit je vier Markern angeordnet sein und nahe am rechten Rand stehen. Das V-Frame muss ein eigenes kompaktes Breiten- und Hoehenbudget mit kleiner unterer Reserve nutzen. `Share Keys` bleibt in den nicht vertikalen Layouts unveraendert verfuegbar.
- Erforderliche Tests:
  - Mini frame width accommodates tank helper buttons without clipping

### RULE-POWER-INFUSION-EMPFANGS-MELDUNG
- Regelnummer: 89
- Status: aktiv
- Zusammenfassung: Power Infusion darf ausserhalb des Raids nur aus verifizierten `UNIT_AURA`-Daten fuer `player` oder `party1` bis `party4` erkannt werden, wenn die Aura Spell-ID `10060` traegt und die Auraquelle als Priester-Unit verifiziert ist. Im Raid darf der PI-Pfad nicht verarbeitet werden und muss ohne Output geschlossen bleiben. Ohne verifizierte Priesterquelle oder ohne verifizierte Namen fuer Priester und Empfaenger bleibt der PI-Pfad stumm; Cast-Events, aktuelle Targets, Klassenlisten, Unit-Token oder sonstige Ratefallbacks duerfen keinen PI-Caster oder Empfaenger synthetisieren. Wenn `powerInfusionTextEnabled` nicht explizit `false` ist, wird fuer jede frisch erkannte PI-Aura lokal dieselbe weisse Chatframe-Ausgabe wie bei BR-/Bloodlust-Announces gerendert: Priester und Empfaenger werden aus verifizierten Unit-Namen formatiert. Verifiziert erkannte PI-Auras duerfen als isiLive-Addon-Sync nur vom lokal verifizierten PI-Caster und nur mit verifiziertem Priester, verifiziertem Empfaenger und Spell-ID `10060` gesendet werden; Empfaenger duerfen daraus dieselbe lokale PI-Ausgabe rendern, Self-Echo darf nicht doppelt rendern, und falsche oder unvollstaendige PI-Sync-Payloads bleiben stumm. Die rote mittige animierte Warnung verwendet denselben DeathAlert-Stil wie Tank-/Heiler-Tod und erscheint ausschliesslich, wenn der lokale Spieler selbst der PI-Empfaenger ist. Wenn `powerInfusionTextEnabled` explizit `false` ist, muss der PI-Ausgabepfad sowohl die lokale Chatzeile als auch die rote Center-Animation unterdruecken, ohne dadurch die verifizierte Aura-Erkennung auf Ratefallbacks zu oeffnen. Wenn der lokale Spieler selbst PI-Empfaenger ist und `soundPowerInfusionReceivedEnabled` nicht explizit `false` ist, muss zusaetzlich der statische PI-Empfangsklang abgespielt werden; bei Empfaengern ausserhalb des lokalen Spielers oder bei deaktiviertem PI-Empfangsklang bleibt dieser Klang stumm, ohne Chatzeile oder Center-Animation zu beeinflussen. Wiederholte Aura-Updates fuer dieselbe PI-Aura muessen dedupliziert werden. Die Deduplizierung muss zusaetzlich pfaduebergreifend greifen: Erkennt der Empfaenger dieselbe Infusion lokal und erhaelt er sie zusaetzlich als Peer-Sync, wird genau einmal ausgegeben. Sie darf dabei nicht daran scheitern, dass ein Pfad den Caster nicht aufloesen konnte oder ihn mit abweichendem Realm-Format liefert, und sie darf gleichnamige Priester verschiedener Realms nicht zusammenfassen. Ohne verwertbare Zeitquelle wird nicht dedupliziert, sondern ausgegeben.
- Erforderliche Tests:
  - PiTracker announces verified Power Infusion on player from UNIT_AURA addedAuras
  - PiTracker marks local Power Infusion caster from verified player source
  - PiTracker announces verified Power Infusion on party recipient without local flag
  - PiTracker does not guess Power Infusion caster when aura source is missing or not priest
  - PiTracker ignores protected Power Infusion spell ids without dispatch failure
  - PiTracker stays silent when caster or recipient name is unresolved
  - PiTracker scans full aura updates for verified Power Infusion
  - PiTracker deduplicates repeated Power Infusion aura updates
  - Sync SendPowerInfusionAnnounce sends verified PI payload
  - Sync ProcessAddonMessage handles Power Infusion payloads
  - CHAT_MSG_ADDON forwards powerInfusionAnnounce payload to showPowerInfusionAnnounce
  - factory split coverage: Power Infusion announces once across the local and sync paths
  - factory split coverage: Power Infusion dedupe handles unknown casters, reordering, and realms
  - factory split coverage: Power Infusion announce falls open without a usable clock
  - PiTracker default WoW adapters read time aura names and priest class token
  - PiTracker default WoW name adapter fails closed when names are unavailable
  - PiTracker controller fails closed for unsupported units partial updates and reset
  - PiTracker module event wrapper installs dependencies handles aura and reset events
  - PiTracker treats a masked UNIT_AURA full-update flag as a full update
  - PiTracker skips the full scan when a masked flag arrives next to a delta list
  - PiTracker survives a UNIT_AURA payload whose field reads raise
  - PiTracker keeps masked aura fields out of the announce path
  - Event handlers resolve a masked UNIT_AURA full-update flag from the payload shape
  - UNIT_AURA refreshes cd tracker only for player unit outside raid
  - UNIT_AURA bails out in raid mode even for player unit
  - factory split coverage: combat announce callbacks render, sound, and broadcast
  - factory split coverage: Power Infusion text setting suppresses chat and center alert
  - factory split coverage: Power Infusion sound setting suppresses only local PI sound
  - DeathAlert renders Power Infusion alert with the death-alert animation style
  - SoundUtils Power Infusion received setting disables WAV playback
  - SoundUtils resolves German spoken Ogg assets only for deDE
  - Settings panel exposes sound toggles with the intended defaults
  - Settings Refresh resyncs chatAnnounce checkboxes from DB after a reset
  - DBSchema.Sanitize fills all defaults on an empty db
  - Factory demo simulation tablet builds safe actions and runs preview hooks

### RULE-VIP-DK-SEELENERNTER-WARNUNG
- Regelnummer: 90
- Status: aktiv
- Zusammenfassung: Die VIP-DK-Seelenernter- und Putrefy-Warnungen sind standardmaessig aus und werden getrennt ueber die VIP-Settings-Schalter `vipDkSoulReaperWarningEnabled` und `vipDkPutrefyWarningEnabled` aktiviert. Beide Settings-Schalter muessen im VIP-Settings-Abschnitt immer sichtbar bleiben, auch wenn der lokale Spieler kein Death Knight ist, und stehen im DK-Settings-Block nach der duennen blauen VIP-Trennlinie. Der VIP-DK-Pferdeklang-Schalter `vipDkApocalypseHorseSoundMuted` ist als eingerueckter Child-Schalter im DK-Settings-Block sichtbar, ist standardmaessig aus und darf nur die fest gepflegten DK-Pferde-SoundFile-IDs `987917`, `987919` und `987921` per `MuteSoundFile`/`UnmuteSoundFile` umschalten. Der VIP-DK-Ghoul-Reminder-Schalter `vipDkGhoulReminderEnabled` ist als eingerueckter Child-Schalter im DK-Settings-Block sichtbar, ist standardmaessig aus und darf nur bei verifiziertem lokalen Unholy-Death-Knight eine verschiebbare, bildschirmgeklemmte Warnung anzeigen; die Sichtbarkeit der Warnung muss ueber den State Driver `[spec:3,nopet,nomounted,novehicleui] show; hide` laufen, State-Driver-Aenderungen muessen im Kampf bis `PLAYER_REGEN_ENABLED` gependelt werden, die eigene Position wird getrennt in `vipDkGhoulReminderPosition` gespeichert, und der sichtbare Text muss ueber den aktiven Addon-Locale-Getter aus `VIP_DK_GHOUL_REMINDER_TEXT` kommen. Fuer `deDE` muss dieser Text `Ghoul beschwören` sein; alle gepflegten Locale-Tabellen muessen denselben Key enthalten. Ausserhalb von Raid-Hard-off muss `UNIT_PET` sowohl an den KickTracker als auch an die VIP-DK-Hilfe weitergeleitet werden, damit der Ghoul-Reminder auf Pet-Aenderungen reagiert; im Raidmodus muss die VIP-DK-Verarbeitung unterdrueckt bleiben. Wenn der lokale Spieler verifiziert Death Knight mit Unholy-Spezialisierung ist und der lokale `UNIT_SPELLCAST_SUCCEEDED`-Cast die Spell-ID `1233448` fuer Dark Transformation meldet, wird fuer 15 Sekunden eine rote Warnung auf den fuer die aktivierten Optionen eindeutig gefundenen Actionbar-Buttons angezeigt. Das Warnfenster muss die letzten 15 Sekunden vor der tatsaechlichen Wiederverfuegbarkeit von Dark Transformation abdecken und dafuer die verifizierte Restcooldownzeit der Spell-ID `1233448` lesen; nur wenn diese Restzeit fehlt, maskiert ist oder ausserhalb des vertrauenswuerdigen Bandes von 5 bis 300 Sekunden liegt, gilt die feste Ersatzverzoegerung von 30 Sekunden. Die Putrefy-Warnung darf zusaetzlich nur erscheinen, wenn die verifiziert gelesene Anzahl der Putrefy-Ladungen hoechstens 1 betraegt, weil Putrefy laut Tooltip 3 Ladungen mit 30 Sekunden Wiederaufladezeit hat und ab 2 Ladungen in die Ladungsgrenze laeuft; sind die Ladungen nicht lesbar oder maskiert, bleibt das bisherige Warnverhalten erhalten. Der Ladungsguard darf ausschliesslich die Putrefy-Warnung unterdruecken und die Seelenernter-Warnung nicht beeinflussen. Eine Warnung ohne mindestens ein erzeugtes Overlay darf sich nicht als aktiv melden. Die Vorschau `VipDkAssist.ShowWarningPreview` darf ausschliesslich die Cooldown-Wartezeit ueberspringen und muss alle uebrigen Pruefungen (verifizierte Klasse und Spezialisierung, aktivierter VIP-Schalter, eindeutig gefundene Actionbar-Buttons, Putrefy-Ladungsguard) unveraendert durchlaufen sowie nach denselben 15 Sekunden wieder verschwinden. Seit dem Umzug der DK-Hilfe nach isiBlightfallTracker (v0.9.430) bietet das Demo-Simulations-Tablet keine VIP-DK-Aktion `E5` mehr an. Soul Reaper darf nur ueber verifizierte Actionbar-Spell-IDs, Secure-Actionbutton-Attribute oder Macro-Spell-IDs mit Spell-ID `343294` erkannt werden; Putrefy darf nur ueber verifizierte Actionbar-Spell-IDs, Secure-Actionbutton-Attribute oder Macro-Spell-IDs mit Spell-ID `1247378` erkannt werden; Icon-, Textur-, Namens- oder Cooldown-Ratefallbacks sind nicht erlaubt. Non-player-Casts, falsche Spell-IDs, deaktivierte VIP-Settings, unverifizierte Klasse/Spezialisierung, Raidmodus-Forwarding und Spec-Wechsel muessen geschlossen stumm bleiben beziehungsweise aktive Warnungen stoppen. `PLAYER_REGEN_ENABLED` darf sichtbare Warnoverlays schliessen und Ghoul-Reminder-Deferreds anwenden, darf aber einen nach Dark Transformation bereits geplanten Warntimer nicht abbrechen.
- Erforderliche Tests:
  - VipDkAssist starts Soul Reaper warning after Dark Transformation
  - VipDkAssist starts Putrefy warning after Dark Transformation
  - VipDkAssist can warn Soul Reaper and Putrefy together
  - VipDkAssist suppresses the Putrefy warning while 2 or more charges are banked
  - VipDkAssist warns Putrefy while a single charge is left
  - VipDkAssist keeps the Putrefy warning when charges are unreadable
  - VipDkAssist charge guard leaves the Soul Reaper warning untouched
  - VipDkAssist holds Soul Reaper for seven seconds before DT and keeps Putrefy at fifteen
  - VipDkAssist replaces the opening hold on recast and preserves an overlapping cooldown warning
  - VipDkAssist default charge reader unpacks the GetSpellCharges struct return
  - VipDkAssist anchors the warning window to the live Dark Transformation cooldown
  - VipDkAssist falls back to the fixed delay for untrusted cooldown reads
  - VipDkAssist preview shows the warning without waiting for the cooldown
  - VipDkAssist preview keeps every guard that the real warning has
  - VipDkAssist preview replaces a pending warning instead of stacking it
  - VipDkAssist module-level preview needs a wired controller
  - Factory demo simulation tablet no longer offers the moved VIP DK action
  - VipDkAssist default spell resolver reads secure action button attributes
  - VipDkAssist ignores non-player and unrelated casts
  - VipDkAssist respects disabled VIP setting
  - VipDkAssist fails closed when player is not verified Unholy Death Knight
  - VipDkAssist applies missing-ghoul reminder only for enabled Unholy DK
  - VipDkAssist defers ghoul reminder state-driver changes during combat
  - VipDkAssist ghoul reminder frame restores and saves its own position
  - UNIT_PET forwards to kick tracker and VIP DK assist outside raid
  - VipDkAssist SetDependencies exposes central HandleEvent path
  - VipDkAssist keeps pending warning timer across regen and stops on spec change
  - factory split coverage: VIP DK assist receives localized ghoul reminder text
  - Settings panel exposes VIP guest sound toggle and applies astral aurochs muting
  - Settings panel orders controls by thematic sections
  - Architecture group-join sound hook stays local to controller wiring
  - DBSchema.Sanitize fills all defaults on an empty db
  - DBSchema.GetKnownFieldNames includes core persistent fields

### RULE-VIP-BLOODLUST-DEBUFF-BUTTON-WARNUNG
- Regelnummer: 91
- Status: aktiv
- Zusammenfassung: Die VIP-Bloodlust-Debuff-Button-Warnung persistiert als `vipBloodlustDebuffButtonWarningEnabled`, ist fuer neue oder sanitizte DBs standardmaessig aus und bleibt als normale, nicht eingerueckte Option direkt unter dem Gilded-Brutosaur-Mute im VIP-Settings-Abschnitt immer sichtbar, unabhaengig von der aktuell gespielten Klasse; erst danach trennt eine duenne blaue Linie den folgenden DK-Settings-Block ab. Zur Laufzeit darf die Warnung nur ausserhalb von Raid-Hard-off wirken, wenn der Schalter explizit aktiv ist, der lokale Spieler ueber `UnitClass("player")` als eine Bloodlust-Klasse `SHAMAN`, `MAGE`, `EVOKER` oder `HUNTER` verifiziert ist, ein verifizierter Harmful-Aura-Read auf `player` (zuerst `GetPlayerAuraBySpellID` wie beim CD-Tracker, weil die Aura-Liste im Key blockiert sein kann, danach die Liste) eine gepflegte Erschoepfungs-/Satt-Spell-ID (`57723`, `57724`, `80354`, `264689`, `390435`, `95809`) meldet und ein sichtbarer Actionbar-Button eindeutig eine der gepflegten Bloodlust-Klassen- oder Pet-Spell-IDs (`2825`, `32182`, `80353`, `264667`, `390386`, `466904`, `90355`, `160452`) traegt. Drums-Spell-IDs zaehlen fuer diese Warnung nicht. Icon-, Textur-, Namens-, Klassenlisten-Ratefallbacks oder synthetische Button-Ziele sind nicht erlaubt. Wenn Setting, Klasse, Debuff oder Button-Ziel nicht verifiziert sind, muss die Warnung geschlossen unsichtbar bleiben; ein nicht lesbarer Debuff-Zustand aendert eine bereits sichtbare Warnung nicht, bis eine lesbare Antwort vorliegt; wenn der Debuff ablaeuft, ein Button verschwindet, die Spezialisierung wechselt oder `PLAYER_REGEN_ENABLED` eine zuvor blockierte Anzeige ermoeglicht, muss der Zustand ueber den zentralen Eventpfad neu gelesen werden.
- Erforderliche Tests:
  - BloodlustButtonWarning shows a cross on a Bloodlust button while debuffed when enabled
  - BloodlustButtonWarning hides when the setting is missing disabled or the class is not verified
  - BloodlustButtonWarning hides an existing overlay when the debuff expires
  - BloodlustButtonWarning central event path ignores non-player UNIT_AURA and refreshes player events
  - BloodlustButtonWarning default dependencies use exact Bloodlust spells and ignore drums
  - BloodlustButtonWarning reads Sated by spell ID while the aura list is blocked
  - BloodlustButtonWarning keeps the cross while the debuff cannot be read
  - SpellManifest keeps the former Battle Res, Lust, Sated and PI ID sets
  - CombatEvents announces every manifest Battle Res and Lust cast through the real controller
  - CdTracker reports every manifest Sated debuff as active Lust lockout
  - UNIT_AURA refreshes cd tracker only for player unit outside raid
  - UNIT_AURA bails out in raid mode even for player unit
  - PLAYER_SPECIALIZATION_CHANGED also refreshes player role from spec
  - PLAYER_REGEN_ENABLED applies pending leader button updates
  - factory split coverage: Bloodlust button warning receives DB dependency
  - Settings panel exposes VIP guest sound toggle and applies astral aurochs muting
  - Settings panel orders controls by thematic sections
  - DBSchema.Sanitize fills all defaults on an empty db
  - DBSchema.GetKnownFieldNames includes core persistent fields

### RULE-NON-CHALLENGE-PARTY-UTILITY-KONTEXT
- Regelnummer: 92
- Status: aktiv
- Zusammenfassung: isiLive bleibt ein WoW-Mythic+-Gruppenhelfer und darf normale, heroische oder sonstige verfolgte Non-Challenge-Party-Dungeons nicht als M+-Runs behandeln. Ein versteckter `trackedPartyRun`-Utility-Kontext darf nur aus verifizierten `GetInstanceInfo()`-Daten entstehen, wenn `instanceType == "party"`, kein aktiver Challenge-Kontext vorliegt, die Difficulty-ID explizit als verfolgte Non-Challenge-Party-Difficulty zugelassen ist und eine positive numerische `mapID` verifiziert wurde. Namen, Zonentexte, LFG-Titel, gespeicherte Targets oder andere Heuristiken duerfen keinen `trackedPartyRun` synthetisieren. Der Kontext muss beim Verlassen der Party-Instanz, beim Raid-Hard-off, beim Start eines echten Challenge-Runs oder bei fehlenden beziehungsweise mehrdeutigen Live-Daten geschlossen geloescht werden. Der Kontext entsteht ausschliesslich im `KEY`-Profil nach Regel 109, praktisch also im M0-Fall: mythischer Party-Dungeon mit Difficulty-ID 23 und noch nicht eingesetztem Keystein. Als zugelassene Difficulty-Menge gilt genau die Full-Profile-Tabelle aus `core/isiLive_runtime_mode.lua`; normale, heroische und Zeitwanderungs-Dungeons oeffnen keinen `trackedPartyRun` mehr und erzeugen damit auch keinen DPS-Snapshot. BR-/Bloodlust-Anzeige, BR-/Bloodlust-Combat-Announces, Tank-/Heiler-DeathWatch und der Non-Challenge-DPS-Snapshot laufen alle nur in diesem Kontext; dort darf die BR-/Bloodlust-Anzeige sowohl eine normale Gruppe als auch eine verifizierte automatische Instanzgruppe ueber `IsInGroup(LE_PARTY_CATEGORY_INSTANCE)` als Gruppenquelle akzeptieren, und wenn beide Gruppenquellen fehlen, bleibt die Anzeige geschlossen. M+-Timer, M+-Forces, M+-Killtracker-Prozentdaten, RIO-Delta, Keystone-Level, Portal-Target-Aufloesung und die Battle-Res-ready- beziehungsweise Bloodlust-ready-Klanghinweise bleiben strikt an einen laufenden echten M+-Timer beziehungsweise die bestehenden M+-Vertraege gebunden.
- Ersetzte Festlegung (0.9.369, 2026-08-04): "Verwenden duerfen diesen Kontext nur die ausgewaehlten Utility-Pfade fuer BR-/Bloodlust-Anzeige, BR-/Bloodlust-Combat-Announces, Tank-/Heiler-DeathWatch und Non-Challenge-DPS-Snapshot. Die BR-/Bloodlust-Anzeige darf in diesem Kontext sowohl eine normale Gruppe als auch eine verifizierte automatische Instanzgruppe ueber `IsInGroup(LE_PARTY_CATEGORY_INSTANCE)` als Gruppenquelle akzeptieren; wenn beide Gruppenquellen fehlen, bleibt die Anzeige geschlossen." Grund: Benutzerentscheidung vom 2026-08-04, dass Normal, Heroisch, Zeitwanderung, Delves, Torghast und Anhaengerdungeons auf das `IDLE`-Profil reduziert werden und dort nur noch Gruppenanzeige und Gruppensync laufen; auf Nachfrage wurde am selben Tag auch der DPS-Snapshot auf M0 und M+ begrenzt. Umfang: Die Freigabe von BR-/Bloodlust-Anzeige, Combat-Announces, DeathWatch und DPS-Snapshot fuer normale, heroische und Zeitwanderungs-Party-Runs entfaellt vollstaendig; die Herkunftsregeln des verifizierten `trackedPartyRun`-Kontexts (nur aus `GetInstanceInfo()`, keine Heuristik, fail-closed, Clear-Pfade) bleiben unveraendert und gelten nun fuer die verengte Difficulty-Menge.
- Praezisierung (2026-09-13): Difficulty-ID 8 (eingesetzter Keystein) oeffnet niemals einen `trackedPartyRun`, auch nicht ohne aktiven Challenge-Kontext. `C_ChallengeMode.GetActiveChallengeMapID()` wird beim Keyende sofort `nil`, waehrend die Instanz bis zum Verlassen weiter Difficulty-ID 8 meldet; ohne diesen Ausschluss oeffnete jeder beendete Key im schon abgeschlossenen Dungeon einen Phantom-M0-Run, der beim Gruppen- oder Instanzverlassen den DPS-Snapshot des Keys ueberschrieb. Die zugelassene Difficulty-Menge bleibt damit praktisch die im Regeltext genannte M0-Difficulty-ID 23.
- Praezisierung (2026-11-14): Wird der Dungeon eines laufenden `trackedPartyRun` zum Key (aktiver Challenge-Kontext oder `instanceType == "party"` mit Difficulty-ID 8, die der Client schon beim `CHALLENGE_MODE_RESET` vor `CHALLENGE_MODE_START` meldet), wird der M0-Run ohne DPS-Erfassung geschlossen. Der Vorlauf zum Key ist kein eigener Run; ohne diese Regel feuerte jeder Key-Start ein `record_run` mit Stufe 0 samt Wiederholungen und konnte mit vor dem Key gezogenem Trash den Snapshot des vorigen Keys ueberschreiben (Log 2026-11-14).
- Erforderliche Tests:
  - RuntimeState stores verified tracked party-run context and fails closed for invalid data
  - Event handlers record run when leaving a mythic zero dungeon
  - Event handlers record no run for reduced-profile dungeons
  - Event handlers record no run for a finished keystone dungeon
  - Event handlers drop the M0 run without a capture when the dungeon becomes a key
  - factory split coverage: CD tracker UI gate accepts verified tracked party-run context
  - factory split coverage: CD tracker UI gate accepts verified tracked party-run instance group context
  - factory split coverage: combat announce gate accepts verified tracked party-run context
  - Factory death alert treats verified party-run context as death-watch context

### RULE-RUNTIME-POLLING-LIFECYCLE
- Regelnummer: 93
- Status: aktiv
- Zusammenfassung: Der Binding-Watchdog muss sein Ticker-Handle explizit abbrechen und danach sauber neu starten koennen. Kick-Polling darf nur in einer verifizierten normalen Gruppe oder automatischen Instanzgruppe laufen, bleibt dort auch bei ausgeblendeter Main-UI fuer den Hidden-Sync aktiv und muss beim Solo- oder Raid-Uebergang abbrechen. CD-Polling darf nur fuer eine sichtbare Main-UI mit aktivem Battle-Res-, Bloodlust- oder Ready-Timer-Kontext laufen und muss bei ausgeblendeter UI oder inaktivem Kontext abbrechen. Sein sichtbarer Sekundentakt darf nur die betroffenen CD-, Ready- und M+-Zeilen aktualisieren und keinen vollstaendigen Roster- oder Layout-Render ausloesen; der vollstaendige M+-Pre-Render bleibt ausschliesslich fuer ausgeblendete, eventgetriebene Refreshes erlaubt. Der M+-Timer darf keinen eigenen Frame-`OnUpdate`-Poller betreiben; waehrend eines laufenden Keys muss jeder produktive `GetTimerData()`-Read Blizzards verifizierte World-Elapsed-Zeit geschuetzt neu einlesen, und fehlende oder fehlerhafte API-Daten muessen den letzten belastbaren Timerwert unveraendert lassen. Der periodische Killtracker-Refresh darf nur bereits entdeckte aktive Nameplate-Overlays aktualisieren und keinen erneuten Scan aller moeglichen Nameplate-Unit-Tokens ausloesen. Center-Notice, Teleport-Cooldowntext und Statsbox duerfen nur im sichtbaren beziehungsweise aktivierten Zustand einen `OnUpdate`-Handler besitzen und muessen ihn beim Ausblenden entfernen; die Statsbox darf bei unveraenderter Zeilenstruktur im Sekundentakt kein erneutes Layout anwenden. Der Systemoption-Watcher des Rosters darf keinen permanenten `OnUpdate`-Handler besitzen, sondern nur bei sichtbarer Main-UI einen eigenen Fuenf-Sekunden-Ticker halten und muss diesen beim Ausblenden abbrechen. Der Minimap-Button darf seinen `OnUpdate`-Handler nur waehrend eines aktiven Drags installieren und muss ihn bei Drag-Ende entfernen. Geschuetzter Event-Dispatch muss pro Reentrancy-Tiefe wiederverwendbare Argument-Slots und stabile Callbacks nutzen; pro akzeptiertem Event duerfen weder eine Argumenttabelle noch Dispatch-Closures neu erzeugt werden.
- Erforderliche Tests:
  - R5 regression: visible integrated pull stays within work and lifecycle budgets
  - R5 regression: hidden integrated pull stays within work and lifecycle budgets
  - Mplus stress: twenty raid returns resume exactly one visible CD ticker
  - Mplus stress: 20000 cooldown events coalesce without full roster renders
  - Mplus stress: 30000 irrelevant combat events avoid CD scans and announces
  - Mplus stress: five minutes hidden keep kick sync bounded and CD polling stopped
  - Mplus stress: queued cooldown bursts stop processing on raid entry
  - Mplus stress: visible five minute key refreshes forces without full roster renders
  - Mplus stress: 10000 unavailable scenario reads preserve the verified key snapshot
  - factory composition root: solo inspection sleeps and group transitions wake it
  - Settings item event bursts skip hidden panels and coalesce visible toy updates
  - StatsBox disabled event bursts collect no stats and player updates avoid forced layout
  - bindings: StopBindingWatchdog cancels ownership and allows a clean restart
  - Factory kick polling starts on group entry and cancels on solo transition
  - Factory CD polling starts only for visible utility context and cancels when hidden
  - Factory visible CD polling refreshes timer row without full roster render
  - mplus_timer: GetTimerData samples elapsed time from GetWorldElapsedTime on demand
  - mplus_timer: running timer creates no polling frame or OnUpdate handler
  - mplus_timer: on-demand sample is a no-op when GetWorldElapsedTime raises
  - mplus_timer: on-demand sample rejects protected and non-finite elapsed values
  - Factory kill-track updates refresh the kill row and active nameplates
  - Center notice removes hidden OnUpdate polling and restores it when shown
  - Center notice teleport button owns OnUpdate only while visible
  - StatsBox removes hidden OnUpdate polling and restores it when enabled
  - StatsBox periodic refresh skips unchanged layout mutations
  - RosterLayout system option watcher owns ticker only while main frame is visible
  - Events gate preserves outer arguments across re-entrant protected dispatch
  - Events gate keeps restricted LFG group text out of reusable dispatch slots
  - Architecture event gate reuses protected dispatch slots without per-event closure tables
  - factory_minimap: OnUpdate exists only during an active drag

### RULE-SYNC-EINGANG-VERTRAUENSGRENZE
- Regelnummer: 94
- Status: aktiv
- Zusammenfassung: `ISILIVE`-State-, Request- und Announce-Nachrichten duerfen nur auf `PARTY` oder `INSTANCE_CHAT` verarbeitet werden; nur ein explizites `ACK:` darf zusaetzlich per `WHISPER` eintreffen. Fehlende Channel-Metadaten bleiben fuer den internen Legacy-/Testadapter kompatibel. BR-/Bloodlust- und Power-Infusion-Announces duerfen nur wirken, wenn der normalisierte Caster exakt dem von Blizzard gelieferten Sender entspricht. Nicht-finite oder ausserhalb des sicher ganzzahlig darstellbaren Bereichs liegende numerische Payloadfelder bleiben unresolved und duerfen weder einen Dispatch-Fehler noch einen State-Write ausloesen.
- Erforderliche Tests:
  - Sync ProcessAddonMessage rejects untrusted ISILIVE receive channels
  - Sync ProcessAddonMessage rejects spoofed announce casters
  - Sync ProcessAddonMessage rejects non-finite numeric payloads without dispatch errors
  - Sync malformed and unknown isiLive payloads do not establish peer trust

### RULE-PERSISTENZ-VALIDIERTE-LAUFZEITWERTE
- Regelnummer: 95
- Status: aktiv
- Zusammenfassung: Der SavedVariables-Sanitizer muss `NaN`, positive und negative Unendlichkeit bei allen gepflegten Zahlenfeldern auf den jeweiligen sicheren Default zuruecksetzen. Persistierte Frame-Anker duerfen nur die neun gueltigen WoW-Ankerpunkte enthalten. Reload-Roster-Mirror duerfen nicht-finite Zahlen nicht in den wiederhergestellten Runtime-State kopieren; ein nicht-finiter Ziel-Mapwert bleibt unresolved und stellt kein Ziel wieder her.
- Erforderliche Tests:
  - DBSchema.Sanitize resets non-finite numbers to safe defaults
  - DBSchema.Sanitize rejects invalid persisted frame anchors
  - Reload roster mirror drops non-finite persisted values

### RULE-COMBAT-FADE-AKTUELLES-LAYOUT
- Regelnummer: 96
- Status: aktiv
- Zusammenfassung: Die Combat-Fade-Entscheidung liest ausschliesslich das aktuelle persistierte `rosterLayoutMode`; Fade ist nur fuer `compact_main_horizontal` und `expanded` erlaubt. Fehlt das aktuelle Feld, gilt `compact_main_horizontal` als bestehender sicherer Default. Das veraltete Feld `defaultLayoutMode` darf den Fade-Pfad nicht beeinflussen.
- Erforderliche Tests:
  - PLAYER_REGEN_DISABLED skips combat fade when layout is neither compact_main_horizontal nor expanded
  - PLAYER_REGEN_DISABLED installs a fade ticker that walks alpha from 1.0 down to 0

### RULE-AUTOMATISCHE-SEASON-AUSWAHL
- Regelnummer: 97
- Status: aktiv
- Zusammenfassung: Beim `PLAYER_LOGIN` und bei `CHALLENGE_MODE_MAPS_UPDATE` darf isiLive den von `C_ChallengeMode.GetMapTable()` gelieferten Challenge-Map-Satz nur fuer Season-Datensaetze mit `autoDetectFromChallengeMaps=true` auswerten. Nur wenn dieser Satz exakt und eindeutig zu einem solchen Datensatz passt, dessen `GetSeasonReadiness` ohne Fehler und Warnungen gruen ist, darf `ACTIVE_SEASON_ID` automatisch wechseln. Eine wegen Kampf-Lockdown abgebrochene Pruefung muss ausserhalb des Raid-Hard-offs bei `PLAYER_REGEN_ENABLED` erneut versucht werden. M+-Forces-Daten sind kein Kriterium der Season-Aktivierung: eine fehlende, fremde oder strukturell unvollstaendige Forces-DB schliesst ausschliesslich die MDT-abhaengigen Anzeigen ueber `GetMatchingForcesData` (RULE-MIDNIGHT-S2-OPTIONALE-FORCES); eine nur abgelaufene DB der aktiven Season bleibt zur Laufzeit offen. `requiresForces=true` wird als Build-/CI-Gate ueber `SeasonData.GetForcesReadiness` (`tools/check_mplus_db_lifetime.lua`, `tools/inspect_season_readiness.lua`) erzwungen, nicht zur Laufzeit. Eine endgueltige Ablehnung (kein exakter oder ein mehrdeutiger Satz, nicht bereite Season) bleibt bis zum naechsten Login oder `CHALLENGE_MODE_MAPS_UPDATE` bestehen und wird nicht nach jedem Kampfende wiederholt; nur ein Kampf-Abbruch oder eine noch fehlende beziehungsweise leere Map-Liste wird bei `PLAYER_REGEN_ENABLED` nachgeholt. `midnight_s1` und `midnight_s2` tragen `autoDetectFromChallengeMaps=true`; jede der beiden darf ausschliesslich dann automatisch aktiv werden, wenn Blizzard exakt ihren Challenge-Map-Satz liefert. Die automatische Auswahl wirkt nur zur Laufzeit und darf `activeSeasonID` in `data/isiLive_seasons.lua` nicht veraendern; das manuelle Umstellen von `activeSeasonID` bleibt der Fallback, wenn kein Satz exakt passt. Nach einem erlaubten automatischen Wechsel muessen die Legacy-Season-Aliase und die Teleportbuttons neu aufgebaut sowie die UI aktualisiert werden. Fehlende API-Daten, leere oder teilweise Mapsets, Duplikate, Mehrdeutigkeit, unbekannte Sets, deaktivierte automatische Auswahl, unvollstaendige Darstellungsdaten lassen die aktive Season unveraendert; ein Datum allein darf keinen Wechsel ausloesen.
- Ersetzte Festlegung (Benutzerentscheidung, 2026-11-14): "eine fehlende, fremde, strukturell unvollstaendige oder abgelaufene Forces-DB schliesst ausschliesslich die MDT-abhaengigen Anzeigen ueber `GetMatchingForcesData`". Seit RULE-MIDNIGHT-S2-OPTIONALE-FORCES das Ablaufdatum nur noch als Build-Gate fuehrt, schliesst eine abgelaufene DB der aktiven Season keine Anzeige mehr.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-20): zuvor "dessen `GetSeasonReadiness` ohne Fehler und Warnungen gruen ist und dessen M+-Forces-Daten dieselbe Season, positive Dungeon-Gesamtwerte fuer exakt alle Season-Maps, fuer jede Season-Map mindestens einen positiven NPC-Eintrag, ausschliesslich positive ganzzahlige NPC-IDs und Counts, keine fremden NPC-Map-IDs sowie ein nicht abgelaufenes `expiresAt` tragen, darf `ACTIVE_SEASON_ID` automatisch wechseln.", "Die Forces-Pruefung gilt nur fuer Season-Datensaetze mit `requiresForces=true`; ein Datensatz mit `requiresForces=false` ueberspringt sie und darf trotz fehlender oder fremder Forces-DB bereit sein, weil die Laufzeit ueber `GetMatchingForcesData` ohnehin fail-closed bleibt." sowie "unvollstaendige Darstellungsdaten sowie fehlende, falsche, strukturell unvollstaendige oder abgelaufene Forces-Daten lassen die aktive Season unveraendert;" Die Kopplung an die Forces-Daten liess einen Client, der nicht innerhalb der 15-taegigen Forces-Lebensdauer aktualisiert wurde, nach einem Saisonstart auf den Portalen und der LFG-Zuordnung der Vorsaison zurueck, und eine vorbereitete Season mit `requiresForces=true` konnte vor dem Erzeugen ihrer eigenen Forces-DB nicht automatisch aktiv werden. Die Fail-closed-Regeln fuer die MDT-Anzeigen und die 15-taegige Laufzeit-Lebensdauer in `GetMatchingForcesData` sind unveraendert.
- Ersetzte Festlegung (Audit S6, User-Anordnung 2026-10-20): zuvor "`midnight_s2` traegt `autoDetectFromChallengeMaps=true` und darf ausschliesslich dann automatisch aktiv werden, wenn Blizzard exakt den S2-Challenge-Map-Satz liefert; solange der S1-Satz geliefert wird, bleibt `midnight_s1` aktiv." Reine Zustandsaussage aus der Zeit vor dem S2-Start (2026-09-06); `midnight_s2` ist seither `activeSeasonID`. Die Auswahlsemantik (exakter, eindeutiger Satz je Datensatz mit `autoDetectFromChallengeMaps=true`) ist unveraendert.
- Erforderliche Tests:
  - SeasonData auto-selects only an exact Blizzard challenge-map set with complete ready data
  - SeasonData auto-selection ignores missing stale or mismatched forces data
  - SeasonData forces readiness rejects missing stale or mismatched forces data
  - mplus_db_lifetime: structure gate enforces requiresForces through SeasonData
  - Event handlers refresh automatic season selection on login and challenge-map updates
  - Event handlers retry automatic season selection after combat
  - ControllerWiring season refresh at combat end only catches up a pending evaluation
  - SeasonData auto-selection marks only a missing or empty map list as retryable
  - Architecture automatic season wiring uses Blizzard map table and rebuilds teleport buttons
  - SeasonData.GetSeasonReadiness flags missing English and German dungeon names
  - SeasonData.GetSeasonReadiness warns when the deDE short-code table is missing
  - SeasonData auto-selects Midnight Season 2 only once Blizzard ships the S2 map set
  - SeasonData forces readiness rejects invalid NPC entries and maps without NPC coverage

### RULE-MIDNIGHT-S2-DARSTELLUNG-UND-FORCES-MONITOR
- Regelnummer: 98
- Status: aktiv
- Zusammenfassung: Der Datensatz `midnight_s2` muss fuer die Challenge-Map-IDs `249`, `250`, `399`, `584`, `585`, `586`, `587` und `588` eine explizite aufsteigende `displayOrder` nach Map-ID tragen. Fuer alle Nicht-deDE-Sprachen gelten die Kurzcodes `KR`, `TOS`, `RLP`, `TBV`, `VA`, `DON`, `MR`, `AOF`; fuer deDE gelten in derselben Map-ID-Reihenfolge `KR`, `TVS`, `RLB`, `DBT`, `ADL`, `NB`, `MG`, `ADF`. Die englischen Namen muessen `King's Rest`, `Temple of Sethraliss`, `Ruby Life Pools`, `The Blinding Vale`, `Voidscar Arena`, `Den of Nalorakk`, `Murder Row` und `Altar of Fangs` lauten; die deutschen Namen muessen `Königsruh`, `Tempel von Sethraliss`, `Rubinlebensbecken`, `Das blendende Tal`, `Arena der Leerennarbe`, `Nalorakks Bau`, `Mördergasse` und `Der Altar der Fänge` lauten. Der taegliche MDT-Season-Preview-Workflow darf strukturell nutzbare S2-Forces-Quellen nur dann per stabilem GitHub Issue melden, wenn fuer alle acht konfigurierten Dungeons ein ausfuehrbarer Dungeon-Datensatz mit exakt passender Map-ID, positivem normalen Dungeon-Gesamtwert und mindestens einem positiven NPC-Forces-Eintrag vorliegt. Das ist ein Verfuegbarkeitssignal und kein unbelegter Beweis, dass upstream bereits jeden beabsichtigten NPC enthaelt. Der Inspector muss nach einem ungueltigen Texttreffer weitere Kandidatendateien pruefen. Reine Texttreffer, Locale-/Moduldateien, fehlende Dungeons oder Platzhalter-Map-IDs duerfen keine Bereitschaft melden. Das Issue muss ueber seinen stabilen Marker seitenuebergreifend auch im geschlossenen Zustand gefunden, aktualisiert und bei erneuter Verfuegbarkeit wieder geoeffnet werden, statt Duplikate zu erzeugen.
- Ersetzte Festlegung (Audit S6, User-Anordnung 2026-10-20): zuvor "Der vorbereitete Datensatz `midnight_s2` muss ...". `midnight_s2` ist seit 2026-09-06 aktiv; nur die Zustandsbeschreibung "vorbereitet" entfaellt, die Anforderungen an Reihenfolge, Namen, Kurzcodes und den Preview-Workflow sind unveraendert.
- Erforderliche Tests:
  - SeasonData Midnight Season 2 exposes approved English and German display metadata
  - MDT season preview lists textual candidates from a cloned MDT tree
  - MDT season preview rejects textual stubs with the wrong map id
  - MDT season preview continues past an invalid textual candidate to a usable dungeon file
  - Architecture season inspect workflows avoid content writes and keep artifact reports

### RULE-MIDNIGHT-S2-OPTIONALE-FORCES
- Regelnummer: 99
- Status: aktiv
- Zusammenfassung: `midnight_s2` traegt `autoDetectFromChallengeMaps=true`, `requiresForces=true` und `mdtDirectory="Midnight"`. S2 wird beim exakten, eindeutigen Blizzard-S2-Mapset automatisch aktiv und bleibt zugleich ueber `activeSeasonID` manuell aktivierbar. Jede Season bleibt auch ohne passende MDT-Forces-DB nutzbar. Eine fehlende, strukturell ungueltige oder fuer eine andere Season erzeugte `MPlusForces`-DB darf keine Fehlermeldung und keine MDT-abhaengige Anzeige erzeugen: Mob-Forces auf Nameplates, Mob-Forces im Tooltip und der MDT-Dungeon-Gesamtwert-Fallback des Killtrackers bleiben geschlossen. Der direkt aus verifizierten Blizzard-Scenario-Daten gelesene laufende Dungeon-Gesamtfortschritt des Killtrackers bleibt davon unabhaengig sichtbar. MDT-Daten duerfen fuer Runtime-Anzeigen erst verwendet werden, wenn `MPlusForces.season` exakt der aktiven `SeasonData.ACTIVE_SEASON_ID` entspricht und `dungeonTotal` sowie `byNpcId` Tabellen sind. `expiresAt` wird zur Laufzeit nicht gelesen (Benutzerentscheidung vom 2026-11-14); es bleibt das Frische-Gate fuer Build und CI (`SeasonData.GetForcesReadiness`, `tools/check_mplus_db_lifetime.lua`).
- Ersetzte Festlegung (Benutzerentscheidung, 2026-11-14): "Eine fehlende, strukturell ungueltige, abgelaufene oder fuer eine andere Season erzeugte `MPlusForces`-DB darf keine Fehlermeldung und keine MDT-abhaengige Anzeige erzeugen" sowie "und das kalendarisch gueltige `expiresAt` am verifizierbaren aktuellen Datum noch nicht ueberschritten ist. Ist das aktuelle Datum nicht verifizierbar, bleibt der MDT-Datensatz fail-closed." Der Laufzeit-Ablauf schaltete die MDT-Mobprozente in jedem Client ab, der 15 Tage lang keinen Release installierte, auch mitten in der Season bei unveraenderten Daten. Die Laufzeit prueft seither nur Season-Match und Tabellenform; das Ablaufdatum bleibt Build-Gate.
- Ersetzte Festlegung (0.9.383, 2026-09-06): "`midnight_s2` muss `autoDetectFromChallengeMaps=true` und `requiresForces=false` tragen ... auch wenn noch keine passende MDT-Forces-DB vorliegt." Midnight Season 2 ging am 2026-09-06 live, und MDT 6.2.15 liefert die S2-Dungeons im Verzeichnis `Midnight`. Damit ist `requiresForces=false` gegenstandslos: die Forces-DB wird fuer S2 erzeugt und geprueft. Der Fail-closed-Teil der Regel bleibt unveraendert gueltig.
- Erforderliche Tests:
  - MobTooltip rejects non-NPC and masked GUIDs before resolving the Forces DB
  - SeasonData auto-selects Midnight Season 2 only once Blizzard ships the S2 map set
  - SeasonData keeps a non-active season manually activatable
  - SeasonData.GetMatchingForcesData exposes only the active season DB
  - SeasonData.GetMatchingForcesData ignores expiresAt at runtime and keeps the build gate
  - MobNameplate hides MDT and API mob percentages when the active season has no matching Forces DB
  - MobTooltip hides a Forces DB that does not match the active season
  - KillTrack keeps Blizzard progress but ignores a Forces DB from another season

### RULE-DUNGEONPORTAL-ACCOUNTWEIT-UND-STUFENGATE
- Regelnummer: 100
- Status: aktiv
- Zusammenfassung: Die Verfuegbarkeitsanzeige der Dungeonportal-Buttons muss `C_SpellBook.IsSpellInSpellBook` sowie die weiteren bestehenden Spellbook-Known-APIs als belastbare charakterlokale Live-Quellen auswerten. Liefert eine dieser Spellbook-Quellen fuer einen im Season-Datensatz konfigurierten Portalzauber explizit `true`, muss isiLive diese Freischaltung in `verifiedAccountTeleportSpells` accountweit persistieren. Ein spaeteres explizites `false` auf einem anderen Charakter darf diesen verifizierten Zustand nicht loeschen; der Portalzauber gilt dort weiterhin als accountweit freigeschaltet und darf nicht erneut einen lokalen M+10-Abschluss verlangen. Nicht konfigurierte Zauber sowie reine Cooldown-Beobachtungen duerfen den Account-Speicher nicht befuellen. Ohne positive Live- oder persistierte verifizierte Quelle bleibt ein Portal gesperrt und der Tooltip muss die M+10-Freischaltung ausdruecklich als accountweit beschreiben. Eine explizite Stufensperre bleibt unabhaengig vom Account-Speicher wirksam: Sie darf nur angezeigt werden, wenn der aktuelle Charakter unter Stufe 90 liegt und der konkrete Dungeon im aktiven Season-Datensatz explizit ueber `minimumPlayerLevelByMapID[mapID] = 90` als neuer Midnight-Dungeon gepflegt ist; alte beziehungsweise zurueckkehrende Dungeons besitzen keinen solchen Eintrag und duerfen deshalb keinen Stufe-90-Hinweis erben.
- Erforderliche Tests:
  - SpellUtils persists only live-confirmed configured portals for account-wide alt reuse
  - DBSchema.Sanitize fills all defaults on an empty db
  - SeasonData marks only Midnight native dungeons with level 90 portal gates
  - TeleportUI distinguishes account-wide portal unlocks from new-dungeon level gates

### RULE-SEASON-MANIFEST-RUNTIME-AUFLOESUNG
- Regelnummer: 101
- Status: aktiv
- Zusammenfassung: Die aktive Saison-ID sowie Challenge-Map-IDs, Portal-Spell-IDs, LFG-Activity-IDs, Anzeigenamen, Kurzcodes, Reihenfolge, explizite Stufengates, Portalraum-Slots und die Portalraum-Zone (Map-IDs und Zonennamen des Hubs) werden pro Dungeon beziehungsweise pro Season ausschliesslich in `data/isiLive_seasons.lua` gepflegt. Eine Season ohne Portalraum-Zone ist nicht bereit; die UI-Schicht darf keine eigene Zonenliste vorhalten. `SeasonData` erzeugt daraus deterministische, saisongebundene Runtime-Indizes. LFG-Erkennung und Portal-Navigator duerfen keine davon abweichenden saisonalen Tabellen oder geratenen Ersatzwerte verwenden. Ein explizit leerer Portalraum-Slot bleibt leer; fehlende oder ungueltige Manifestdaten bleiben unresolved beziehungsweise machen die Season nicht bereit. Der generierte MDT-Forces-Datensatz bleibt getrennt und wird weiterhin nur bei exaktem Season-Match freigeschaltet. Klarstellung (User-Entscheidung, 2026-10-20): Der von Blizzard live gelieferte Dungeonname (`C_ChallengeMode.GetMapUIInfo`) ist ein beobachteter Live-Wert und keine gepflegte saisonale Tabelle; `SeasonData.GetDungeonName` darf ihn nur verwenden, wenn die Map im fuer die Sprache massgeblichen Manifest-Namen (Deutsch fuer `deDE`, sonst Englisch) fehlt und die angefragte Sprache laut `Languages.IsClientLocale` die Clientsprache ist, und faellt sonst auf den englischen Manifest-Namen zurueck (Fassung vom 2026-10-31, siehe Regel 12).
- Erforderliche Tests:
  - Season manifest compiles dungeon records into all runtime indexes
  - Season intake check rejects IDs that diverge from the season manifest
  - Season intake check validates every intake season on its own
  - Season intake check rejects verified rows for a season missing from the manifest
  - Architecture season manifest is the only manually maintained runtime season source
  - Architecture LFG entry resolver owns verified listing normalization behind LFGDetect facade
  - LFGDetect resolves mapID from static ACTIVITY_TO_MAP on invite
  - Portal navigator shows the five portal positions only in the Timeways room
  - SeasonData compiles the portal-room zone into normalized lookup sets
  - SeasonData zone lookup drops invalid entries and fails closed on a missing zone
  - Season manifest rejects a portal navigator without a hub zone
  - SeasonData.GetDungeonName returns English for every addon language except German
  - SeasonData.GetDungeonName keeps manifest names ahead of the Blizzard name
  - SeasonData.GetDungeonName uses the Blizzard name only for the client locale
  - SeasonData.GetDungeonName answers unsupported client locales in English

### RULE-BLIZZARD-SECRET-VALUES-FAIL-CLOSED
- Regelnummer: 102
- Status: aktiv
- Zusammenfassung: Jeder Rueckgabewert einer Blizzard-API muss nach einem erfolgreichen geschuetzten Aufruf zusaetzlich mit `issecretvalue` geprueft werden, sofern die API Secret Values liefern kann. Ein als geheim markierter Wert gilt unabhaengig von seinem Lua-Typ und seiner Truthiness als unverifiziert und darf weder als Unit-Existenz, Identitaet, Klasse, Spezialisierung, Rollen-, Karten-, Status- noch Zahlenwert in Runtime-State, UI oder Sync uebernommen werden. Fehlt `issecretvalue`, bleibt ein normal typisierter Rueckgabewert nach den uebrigen aktiven Validierungsregeln auswertbar. Einzige Ausnahme ist die Durchreichung an einen Blizzard-Renderer, wenn das Verwerfen die betroffene Anzeige ersatzlos leeren wuerde. Erlaubt sind dabei genau zwei Operationen: erstens die Verkettung in genau die Zeichenkette, die an die Ausgabe uebergeben wird, mit Trennern und mit anderweitig geguardeten Bestandteilen; zweitens ein pcall-geschuetzter Vergleich des Wertes ausschliesslich mit sich selbst oder mit seiner eigenen zuletzt gerenderten Kopie, allein um ein identisches Neuzeichnen zu sparen, samt pcall-geschuetztem Schreiben und Leeren dieses Render-Caches. Jede Verletzung dieser Guards muss zum Rendern fuehren und den Cache leeren, niemals zum Ausblenden oder zu einem ersetzten Inhalt. Verboten bleibt jede inhaltliche Auswertung: Parsen, Zahlenumwandlung, Mustersuche, wertabhaengige Formatierung, Vergleich mit fremden Werten, Uebernahme in sonstigen Runtime-State, Sync sowie jede daraus abgeleitete Aussage. Strukturelle Pruefungen auf Typ und Vorhandensein des Ergebnisses bleiben zulaessig. Die Ausnahme ist an der Aufrufstelle zu kommentieren und durch deterministische Tests zu pinnen, die sowohl die unveraenderte Durchreichung als auch das Rendern bei fehlgeschlagenem Guard fordern.
- Erforderliche Tests:
  - CdTracker Lust scan stops at the first plain empty slot and keeps unresolved slots distinct
  - MobTooltip rejects non-NPC and masked GUIDs before resolving the Forces DB
  - Architecture LFG bonus model owns guarded bonus classification behind LFGFlags facade
  - Validators.IsExistingUnit rejects secret existence values
  - DeathWatch default API readers reject successful secret-value returns
  - SpellUtils.GetSpellCooldownSafe replaces secret values for enabled, start, duration
  - Demo default adapters reject successful secret unit and item-level values
  - KeySync ResolveAverageItemLevel rejects successful secret values
  - KickTracker keeps specialization unresolved when its index is secret
  - Secret value checker rejects method aliases and late guards
  - Units reject secret specialization and inspect values
  - KeySync location snapshot requires existing player and rejects secret map
  - Inspect rejects secret item level
  - MplusTimer and KillTrack reject secret challenge values
  - Roster target location requires existing unit and rejects secret map
  - VIP DK assist rejects secret specialization index
  - Status portal lookup rejects secret player map
  - Validators.GetInstanceInfoSafe preserves clean instance metadata
  - Validators.GetInstanceInfoSafe rejects missing, failing, or secret instance metadata
  - RuntimeMode rejects secret instance metadata
  - Status rejects secret instance metadata
  - KeySync location snapshot rejects secret instance metadata
  - SeasonDebug dump hides secret instance metadata
  - MobNameplate renders Secret-Valued percentString through to the FontString
  - MobNameplate falls back to API path when UnitGUID is a Secret Value
  - MobNameplate hands the Secret percent to the FontString unchanged apart from the rendered suffix
  - MobNameplate repaints and drops its cache when the Secret dirty-check raises

### RULE-SYNC-SENDESTATUS-TRANSAKTIONAL
- Regelnummer: 103
- Status: aktiv
- Zusammenfassung: Ein isiLive-Sync-Payload gilt nur dann als gesendet, wenn der Aufruf von ChatThrottleLib oder `C_ChatInfo.SendAddonMessage` ohne Fehler zurueckkehrt und der rohe Blizzard-Pfad nicht explizit `false` meldet. Nur nach diesem erfolgreichen Dispatch duerfen der zugehoerige letzte Payload, Sendezeitpunkt, Cooldown oder Dedupe-Zustand fortgeschrieben werden. Ein Fehler oder eine explizite Ablehnung muss ohne Lua-Fehler bis zum Eventpfad abgefangen werden und denselben Payload ohne Zeitfortschritt sofort erneut sendbar lassen.
- Erforderliche Tests:
  - Sync enum send rejection preserves dedupe for recovery
  - Sync raw dispatch failure is contained and does not consume payload dedupe
  - Sync CTL dispatch failure does not consume payload dedupe

### RULE-MAIN-UI-SEMANTISCHE-HIERARCHIE
- Regelnummer: 104
- Status: aktiv
- Zusammenfassung: Die Main-UI verwendet die zentralen semantischen Theme-, Flaechen-, Text-, Border- und Abstandsrollen aus `UICommon`. Readycheck und der 10-Sekunden-Countdown werden als primaere Aktionen gerendert; Share Keys, Refresh und Countdown-Abbruch werden als sekundaere Aktionen gerendert. Titelflaeche, Spaltenueberschriften sowie Lock-/Settings-Toolbar nutzen die ruhige blau/slate Designsprache. Main-Frame, Center-Notice, Portal-Navigator und Demo-Simulator muessen ihr sichtbares Schliessen-Control aus `UICommon.CreateCloseButton` beziehen; es rendert im Defaultzustand eine ruhige blau/slate Flaeche mit kompaktem `×` und zeigt Rot nur bei Hover beziehungsweise Press. Die Titelflaeche muss den gespeicherten und live geaenderten globalen `bgAlpha`-Wert als Strukturtinte mit exakt `bgAlpha * 0,24` anwenden, damit sie den transparenten Main-Backdrop nicht durch eine fast deckende zweite Schicht verdunkelt. Saemtliche 20 Pixel hohen Titelbuttons einschliesslich M+-, H-, V-, Utility-, Lock-, Settings- und Schliessen-Button muessen in allen Layouts mit ganzzahligem `TOPRIGHT`-y-Anker `-4` vertikal in der 27 Pixel hohen Titelflaeche zentriert sein; der sichtbare `isiLive`-Titel behaelt im M+-Layout seinen `TOPLEFT`-Anker bei y=-8. Die visuelle Modernisierung darf weder feste Roster- und Layoutbudgets noch Secure-Attribute, Klickpfade oder Leader-Berechtigungen veraendern.
- Ersetzte Festlegung (0.9.363, 2026-08-02): zuvor "Titelflaeche, Spaltenueberschriften sowie Lock-/Settings-Toolbar nutzen die ruhige blau/slate Designsprache, der Windows-artige rote Schliessen-Button bleibt unveraendert erhalten." Der ausdrueckliche Bestandsschutz fuer den roten Schliessen-Button entfaellt; das Schliessen-Control folgt jetzt Regel 27 und stammt aus `UICommon.CreateCloseButton`. Die blau/slate Designsprache fuer Titelflaeche, Spaltenueberschriften und Toolbar bleibt unveraendert.
- Erforderliche Tests:
  - UICommon semantic design system exposes shared modern surface and spacing roles
  - UICommon action button switches deterministic primary visual states
  - UICommon action availability keeps locked and cooldown visuals through hover
  - RosterLayout header band belongs only to full roster layouts
  - UICommon panel chrome creates a bounded title surface and separator
  - UICommon close button uses compact semantic visual states
  - UICommon background opacity repaints semantic title and run surfaces
  - Architecture main-frame action hierarchy uses shared semantic button roles
  - Architecture main-frame title bar applies a toolbar-safe text budget
  - Horizontal mini mode arranges management buttons and helper icons in slim rows
  - Architecture secure button mutation surface is explicitly audited for combat and key safety
  - UICommon notice kind and reduced motion use semantic markers and brief transitions
  - TeleportUI keeps target refreshes silent and skips pulse when reduced motion is enabled
  - Center notice rich warning field renders red and blinks
  - UI close button hides frame directly

### RULE-MPLUS-RUN-ZONE-UND-NOTICE-CARDS
- Regelnummer: 105
- Status: aktiv
- Zusammenfassung: Die Dungeonportal-Buttons, die Battle-Res-/Bloodlust-Anzeige, der M+-Timer und der M+-Killtracker muessen ihre ruhige blau/slate Flaeche und ihren Border aus der gemeinsamen semantischen M+-Run-Rolle in `UICommon` beziehen. Diese Run-Flaechen muessen den gespeicherten und live geaenderten globalen `bgAlpha`-Wert als Strukturtinte mit exakt `bgAlpha * 0,24` anwenden; ihre Border bleiben davon unberuehrt. Center-Notice und Portal-Navigator muessen dieselbe semantische Notice-Flaeche, denselben kuehlen Border und denselben dezenten oberen Akzent verwenden; seit Regel 242 malt der gemeinsame Karten-Stapel diese eine Flaeche samt Border, die Karten selbst nur ihren oberen Akzent; die bestehenden warm-goldenen `isiLive - `-Ueberschriften und die gemeinsame Body-Typografie bleiben erhalten. Der Portal-Navigator darf die bereits vom Status-Renderer verifiziert und lokalisiert gelieferten Richtungs- und Leerplatz-Detailtexte anzeigen, muss fehlende Zusatztexte aber leer lassen. Diese visuelle Vereinheitlichung darf keine Layoutbudgets, Secure-Attribute, Portal-Klickpfade sowie M+-Timer-, Cooldown- oder Killtracker-Datenlogik veraendern.
- Erforderliche Tests:
  - UICommon semantic design system exposes shared modern surface and spacing roles
  - UICommon background opacity repaints semantic title and run surfaces
  - UICommon notice chrome creates a shared top accent and semantic role
  - Center notice close button fades the card out and then hides it
  - Card stack reads as one card with one header and hairlines between sections
  - CreateCdTrackerRow renders M+ grade badges and wide timer fields
  - CreateKillTrackRow uses readable section color for its run label
  - TeleportUI keeps target refreshes silent and skips pulse when reduced motion is enabled
  - RosterLayout M+ action portal timer and kill rows share one right edge
  - TeleportUI tooltip shows English dungeon name below the localized title
  - Portal navigator notice lays out the five portal positions in a crescent
  - Architecture secure button mutation surface is explicitly audited for combat and key safety
  - UICommon notice kind and reduced motion use semantic markers and brief transitions
  - Center notice rich warning field renders red and blinks

### RULE-SEKUNDAERE-UI-RUHIGE-HIERARCHIE
- Regelnummer: 106
- Status: veraltet
- Zusammenfassung: Ersetzt durch Regel 107. Die dort zwischenzeitlich festgelegte neutrale Statsbox-Sekundaerhierarchie wurde auf ausdrueckliches User-Feedback verworfen; die weiterhin gewuenschten Settings-, ESC-, LFG-, Nameplate-, Tooltip- und Death-Alert-Vertraege wurden in Regel 107 uebernommen.
- Erforderliche Tests:
  - StatsBox renders calm hierarchical row tints without a border
  - StatsBox uses one primary accent and neutral secondary text hierarchy
  - Settings display section separates child groups with quiet and cool hierarchy lines
  - Settings section headers use cool section-card styling
  - Settings panel orders controls by thematic sections
  - UI game-menu panels rely on parent visibility instead of deferred host callbacks
  - LI.EnsureFlagTexture creates the texture once and caches it on the button
  - LI.UpdateButton renders search-result bonus markers as one right-aligned stack below the badge area
  - LI.ApplyApplicantBonusToMemberFrame writes applicant bonus markers next to the class badge and clears them
  - MobNameplate renders percent text for an eligible hostile unit in an active key
  - UICommon private tooltip uses the shared notice surface
  - roster_tooltip: private tooltip batches layout once with a linear measurement budget
  - roster_tooltip: existing units still render through the private tooltip without SetUnit
  - MobTooltip appends forces line for matching creature in active M+ key
  - DeathAlert renders big red death text and restarts animation on repeated show

### RULE-UI-DESIGNBUG-KORREKTUREN
- Regelnummer: 107
- Status: aktiv
- Zusammenfassung: Die Statsbox muss fuer Primaerstat, Ausdauer, Krit, Tempo, Meisterschaft, Vielseitigkeit, Lebensraub, Geschwindigkeit, Haltbarkeit und Vermeidung wieder die jeweils fest gepflegte unterscheidbare Statfarbe auf Label, Wert, Prozent und dezenter Zeilentoenung verwenden; feste Spaltenstruktur, Anzeigeoptionen und Blizzard-Live-Datenquellen bleiben unveraendert. Statsbox-Zahlen- und Prozentwerte werden exakt 1 px groesser als Labels gerendert; die Zeilen-Grundhoehe betraegt 18 px und skaliert mit derselben Schriftoption. Gemeinsame private Tooltips verwenden 220 px Mindestbreite, 10 px Innenrand und 3 px Zeilenabstand; Roster-Tooltips behalten 220 bis 280 px variable Breite bei denselben Abstaenden. Der sichtbare `BETA`-Zusatz muss aus der Main-UI-Ueberschrift in allen Layouts entfernt bleiben, waehrend der allgemeine Beta-Status und der Beta-Hinweis in den Settings erhalten bleiben. Die blaue Trennlinie unter der Titelflaeche und die blaue Trennlinie unter den Tabellenueberschriften muessen beide links und rechts exakt 8 Pixel eingerueckt enden. In der 500 Pixel breiten M+-Ansicht muessen Aktionsreihe, Dungeonportalreihe, kombinierte BR-/BL- und M+-Timerreihe sowie M+-Killtrackerreihe an derselben rechten Kante bei x=494 enden; Buttonbreiten, linke Kanten, vertikale Abstaende, Secure-Attribute und Datenlogik duerfen dadurch nicht veraendert werden. Die Settings behalten ihre task-orientierte Reihenfolge und kuehlen Section-Cards, ESC-Shortcuts ihre semantischen sekundaeren Zustaende, LFG-Flaggen und -Pluszeichen ihre kompakte Darstellung sowie Nameplates, Tooltips und Death-Alerts ihre zuletzt festgelegten semantischen Rollen.
- Erforderliche Tests:
  - Settings language refresh reflows existing rows navigation and scroll range without rebuilding
  - StatsBox renders distinct stat row tints without a border
  - StatsBox applies distinct fixed stat colors
  - StatsBox applies font size offset from settings
  - Architecture M+ title omits beta label while settings retain beta status
  - Architecture M+ title and table separators share horizontal bounds
  - Architecture release baseline synchronizer targets beta-free M+ title
  - RosterLayout M+ action portal timer and kill rows share one right edge
  - CreateCdTrackerRow renders M+ grade badges and wide timer fields
  - CreateKillTrackRow puts the time pace text on an overlay above the bar
  - Settings display section separates child groups with quiet and cool hierarchy lines
  - Settings section headers use cool section-card styling
  - Settings panel orders controls by thematic sections
  - UI game-menu panels rely on parent visibility instead of deferred host callbacks
  - LI.EnsureFlagTexture creates the texture once and caches it on the button
  - LI.ApplyApplicantBonusToMemberFrame writes applicant bonus markers next to the class badge and clears them
  - MobNameplate renders percent text for an eligible hostile unit in an active key
  - UICommon private tooltip uses the shared notice surface
  - UICommon.CreatePrivateTooltip + PreparePrivateTooltip + HidePrivateTooltip pipeline renders + hides
  - MobTooltip appends forces line for matching creature in active M+ key
  - DeathAlert renders big red death text and restarts animation on repeated show

### RULE-KOMPAKTE-VH-DESIGNSPRACHE
- Regelnummer: 108
- Status: aktiv
- Zusammenfassung: Die kompakten V- und H-Layouts muessen Managementaktionen und M+Marker direkt auf der ununterbrochenen Main-Frame-Flaeche rendern; zusaetzliche dunkle Innenkarten oder innere Flaechentrenner duerfen diese Inhalte nicht einklemmen. Der aktive Layout-Umschalter muss die primaere semantische Aktionsflaeche verwenden; inaktive V-, H- und M+-Umschalter muessen die ruhige Titelflaeche verwenden. Die festen V- und H-Framegroessen, Buttonbreiten, Buttonpositionen, Worldmarker-Attribute, Klickpfade und Combat-Sicherheit bleiben unveraendert.
- Erforderliche Tests:
  - Horizontal mini mode arranges management buttons and helper icons in slim rows
  - Architecture secure button mutation surface is explicitly audited for combat and key safety

### RULE-LAUFZEITPROFIL-OFF-IDLE-KEY
- Regelnummer: 109
- Status: aktiv
- Zusammenfassung: isiLive ist ein Mythic+-Begleiter und laeuft in genau drei zentral aufgeloesten Laufzeitprofilen. `OFF` gilt im Raid und in jeder Gruppe groesser fuenf: zusaetzlich zu den bestehenden Handler-Sperren aus Regel 11 werden die Dispatcher-Events abgemeldet, damit die ungefilterten Hochfrequenz-Events `UNIT_HEALTH` und `UNIT_AURA` im Raid gar nicht erst zugestellt werden; `GROUP_ROSTER_UPDATE` und `PLAYER_ENTERING_WORLD` bleiben als einzige Aufweck-Events registriert, weil das Addon sonst das Raid-Ende nie erfaehrt. Das Wiederanmelden muss aus dem ausloesenden Dispatch-Stack heraus verzoegert werden, weil `RegisterEvent` aus geschuetztem Dispatch in Patch 12.0 verboten ist. `KEY` gilt im mythischen Party-Dungeon: entweder laeuft ein Keystone, oder `GetInstanceInfo()` meldet `instanceType == "party"` mit Difficulty-ID 23. Difficulty-ID 23 deckt sowohl einen echten M0-Run als auch einen Keydungeon vor dem Einsetzen des Keysteins ab; die API kann beide nicht trennen, und der Vorlauf zum Key ist der wichtigere Fall. `IDLE` gilt in allem uebrigen — Aussenwelt, Normal, Heroisch, Zeitwanderung, Delves, Torghast, Anhaengerdungeons: Gruppenanzeige und Gruppensync bleiben aktiv, Kick-Sync und CD-Tracker bleiben geschlossen. Ausnahme (Regel 250): solange Blizzard keine Mythic+-Season liefert (`SeasonData.IsOffSeason()`), gilt Heroisch als `KEY`. Difficulty-ID 24 (Zeitwanderung) darf nicht als mythischer Kontext behandelt werden und bekommt ein eigenes Difficulty-Label. M+-Timer, M+-Forces und Killtracker-Prozente bleiben unveraendert an einen echten laufenden Keystone gebunden und gelten nicht schon bei Difficulty-ID 23. Die Aufloesung des Gruppenchat- und Addon-Sync-Kanals muss die Instanzgruppen-Kategorie auch dann numerisch pruefen, wenn die `LE_PARTY_CATEGORY_*`-Globals fehlen: ohne diese Pruefung faellt der Resolver auf `PARTY` durch, Blizzard lehnt den Versand in einer automatischen Instanzgruppe mit `ERR_NOT_IN_GROUP` ab, und der Spieler sieht eine Fehlermeldung im Chat.
- Ersetzte Festlegung (Benutzerentscheidung, 2026-11-14): "`IDLE` gilt in allem uebrigen — Aussenwelt, Normal, Heroisch, Zeitwanderung, Delves, Torghast, Anhaengerdungeons" galt ohne Ausnahme. In der Saisonpause sind Heroisch und M0 der Hauptinhalt; Heroisch bekommt dort das volle Profil (Regel 250). Ausserhalb der Saisonpause bleibt Heroisch `IDLE`.
- Erforderliche Tests:
  - RuntimeMode resolves OFF in a raid
  - RuntimeMode resolves OFF for any group larger than five
  - RuntimeMode resolves KEY for a running keystone
  - RuntimeMode resolves KEY for mythic difficulty without an inserted keystone
  - RuntimeMode resolves KEY for heroic dungeons only during the off season
  - RuntimeMode resolves IDLE for timewalking, normal and heroic dungeons
  - RuntimeMode resolves IDLE outside instances and in non-party instances
  - RuntimeMode separates an active challenge from the wider full profile
  - RuntimeMode fails closed when instance data is unavailable
  - RuntimeMode keeps timewalking out of the full-profile difficulty table
  - Sync channel resolution survives a missing party-category constant
  - Sync channel resolution still answers PARTY for a verified home party
  - Raid suppression unregisters dispatcher events but keeps the wake-up events
  - Raid suppression restores every event when the raid ends
  - Raid suppression is idempotent
  - Status labels timewalking dungeons as timewalking and not as mythic
  - kick tracker: reduced profile keeps polling and sync closed

### RULE-ESC-MENUE-CAST-SCHUTZ
- Regelnummer: 110
- Status: veraltet
- Zusammenfassung: isiLive registriert keinen Handler in Blizzards ESC-Kette. Blizzard ruft die Kette als `securecallfunction(entry.handler)` in einer einzigen Schleife auf: der Aufruf selbst ist isoliert, die Schleife bleibt aber durch den zuvor gelaufenen Handler getaintet. Ein Addon-Handler vor der Stufe `Casting` (4) laesst deshalb Blizzards eigenen `SpellStopCasting()`-Aufruf mit `ADDON_ACTION_FORBIDDEN` scheitern. Die Prioritaetsstufen unterhalb von `AddOn` (8) gehoeren Blizzards eigenen Systemen; ein Addon kann sich dort nicht ohne Schaden einklinken.
- Ersetzte Festlegung (0.9.381, 2026-09-06): "Solange das `GameMenuFrame` offen ist und ein Cast oder Channel laeuft, beansprucht isiLive die ESC-Taste ueber einen eigenen Handler auf `GameMenuEscPriority.Menu` und schliesst ausschliesslich das Menue; Blizzards `Casting`-Handler kommt dann nicht mehr zum Zug, sodass ein aus dem ESC-Panel gestarteter Ruhestein- oder Mount-Cast nicht abgebrochen wird." Diese Festlegung war in 0.9.379 aktiv und in 0.9.380 gehaertet worden; beide Fassungen tainteten die ESC-Kette und wurden vollstaendig zurueckgenommen. Das urspruengliche Ziel — ESC bricht einen aus dem ESC-Panel gestarteten Cast nicht ab — bleibt damit unerfuellt.
- Erforderliche Tests:
  - ESC panel registers no handler in Blizzard's ESC chain

### RULE-ESC-PANEL-AUTOCLOSE
- Regelnummer: 111
- Status: aktiv
- Zusammenfassung: Sichere ESC-Panel-Buttons (Travel und Mounts) schliessen das `GameMenuFrame` selbst, sobald ihre Aktion ausgeloest wurde: der Hook haengt an `PostClick`, weil die Buttons Kinder des `GameMenuFrame` sind und dessen Verstecken waehrend der laufenden Klickverarbeitung nicht verlaesslich ist. Damit entfaellt der Grund, ESC zu druecken, und der gestartete Cast ueberlebt. Im Kampf-Lockdown unterbleibt das Schliessen (Regel 47).
- Erforderliche Tests:
  - secure travel button closes the game menu after its action fired
  - secure panel button leaves the game menu alone in combat

### RULE-DB-SCHEMAVERSION-VALIDIERUNG
- Regelnummer: 112
- Status: aktiv
- Zusammenfassung: Die in `IsiLiveDB.__schemaVersion` gespeicherte Version ist unvertrauenswuerdige Eingabe und muss vor jeder Migration validiert werden. Nur eine ganze Zahl groesser oder gleich null darf als Ausgangsversion uebernommen werden; fehlende, negative, gebrochene, nicht numerische und sonstige unbrauchbare Werte gelten als unversioniert, werden auf null zurueckgesetzt und als Korrektur protokolliert. Insbesondere darf kein gespeicherter Wert die Migrationsschleife ueber die Anzahl bekannter Schemaversionen hinaus verlaengern. Eine Version oberhalb der aktuell bekannten stammt aus einem neueren Client und bleibt unveraendert: sie loest keine Migration aus und wird nicht heruntergestuft.
- Erforderliche Tests:
  - DBSchema.Sanitize resets an unusable stored schema version instead of looping
  - DBSchema.Sanitize leaves a newer stored schema version alone

### RULE-MPLUS-MOCKUP-UMSETZUNG
- Regelnummer: 113
- Status: deaktiviert
- Ruecknahme: Am 2026-09-09 auf ausdruecklichen Benutzerwunsch zurueckgenommen; der UI-Stand vor Commit 9c491c3 gilt wieder.
- Zusammenfassung: Die Main-UI uebernimmt die Navy-/Blau-/Slate-Palette aus dem freigegebenen Mockup ueber UICommon. Der Titel nutzt 13 Pixel, die dynamische Addon-Version 9 Pixel und alle Roster-Datenfelder 11 Pixel bei erhaltener nativer beziehungsweise locale-faehiger WoW-Schrift. RIO-Delta und RIO-Wert bleiben zusammen in einem FontString im Format `(+X)RIO`. Die Dungeonportale behalten ihre echten Zaubericons und mittigen weissen Saison-Kuerzel. Der M+-Timer behaelt +3, +2, +1 und den Todeszaehler; zwischen dem M+-Labelrahmen und +3 liegen exakt 2 Pixel, zwischen jedem Stufenbadge und seiner Zeit 6 Pixel. Zusaetzlicher horizontaler Platz wird bei Groessenaenderungen zwischen den Stufengruppen und dem Todeszaehler verteilt; die 48 Pixel breiten Timerfelder bleiben erhalten. BR/BL behalten ihren 170 Pixel breiten Rahmen, ihre 16 Pixel grossen Icons und ihre 12 Pixel grosse Schrift. Die bestehenden Deckkraft-, Locale-, Daten-, Layoutbudget- und Secure-Vertraege bleiben erhalten; die Titellinie folgt der aktualisierten Regel 107.
- Erforderliche Tests:
  - UICommon semantic design system applies the approved mockup palette and spacing roles
  - Architecture main-frame title bar applies a toolbar-safe text budget
  - Roster panel uses compact width budget for primary data columns
  - CreateCdTrackerRow preserves cooldown sizes and fits responsive mockup timer groups
  - Architecture M+ title separator spans the interior while table bounds stay inset
  - UICommon background opacity repaints semantic title and run surfaces
  - TeleportUI keeps M2 short-code overlay visible during global cooldown

### RULE-MPLUS-LIVE-BILDABGLEICH
- Regelnummer: 114
- Status: deaktiviert
- Ruecknahme: Am 2026-09-09 auf ausdruecklichen Benutzerwunsch zurueckgenommen; der UI-Stand vor Commit 9c491c3 gilt wieder.
- Zusammenfassung: Wenn die native Textbreite verifiziert messbar ist, wird die Titel- und Versionsbreite ohne zusaetzliche Mindestbreite gesetzt; der Versionsanker bleibt 5 Pixel rechts vom Titel. Spaltenueberschriften starten mit 9 Pixeln und behalten ihre vorhandene Locale-Anpassung. Das M+Killtracker-Label verwendet 9 Pixel und die kuehle Farbe RGB(140,162,186); der Fortschrittsbalken ist 5 Pixel hoch. Der aktive Dungeontext bleibt auf seinem separaten Overlay oberhalb des Balkens. Gespeicherte Deckkraft und datenabhaengige Anzeigen bleiben unveraendert.
- Erforderliche Tests:
  - Architecture main-frame title bar applies a toolbar-safe text budget
  - Roster panel uses compact width budget for primary data columns
  - RosterLayout SetPanelHeaderText fits ruRU headers to fixed roster columns
  - CreateKillTrackRow uses quiet typography and anchors dungeon text above the slim bar
  - UICommon background opacity repaints semantic title and run surfaces

### RULE-MPLUS-SPRACHBUCHSTABEN-UND-VERSION
- Regelnummer: 115
- Status: deaktiviert
- Ruecknahme: Am 2026-09-09 auf ausdruecklichen Benutzerwunsch zurueckgenommen; der UI-Stand vor Commit 9c491c3 gilt wieder.
- Zusammenfassung: Die Sprachspalte im Roster zeigt den vorhandenen zweibuchstabigen Sprachcode wie DE, FR oder EN als 8 Pixel grossen Text in RGB(155,174,191), ohne Flaggen-Textur; fehlende Sprache bleibt `??`. Diese Schriftgroesse ersetzt fuer die Sprachspalte die 11-Pixel-Festlegung aus Regel 113. Alle anderen Roster-Datenfelder bleiben bei 11 Pixeln. Der Versions-FontString reserviert mindestens 92 Pixel, auch wenn seine gemessene Breite kleiner ist; der Titel behaelt seine gemessene Breite und den 5-Pixel-Abstand zur Version. Dies ersetzt ausschliesslich die Mindestbreiten-Festlegung fuer die Version aus Regel 114 und verhindert das beobachtete Abschneiden von `v0.9.388`. Die Version bleibt dynamisch aus Addon-Metadaten. Aktive Layoutlabels und das gesperrte Lock-Control verwenden TEXT_HEADING, inaktive Layoutlabels und das entsperrte Lock-Control TEXT_SECTION, auch nach Statusaktualisierungen.
- Erforderliche Tests:
  - Roster display shows language letters without flag textures
  - Roster panel uses compact width budget for primary data columns
  - Architecture main-frame title bar applies a toolbar-safe text budget
  - Architecture main title controls retain cool text after state refresh
  - Horizontal mini mode arranges management buttons and helper icons in slim rows

### RULE-UI-SCHRIFTWAHL-LOCALE-VORRANG
- Regelnummer: 116
- Status: aktiv
- Zusammenfassung: Die waehlbare Oberflaechenschrift (`IsiLiveDB.uiFontFamily`) wird in `ui/isiLive_ui_fonts.lua` aufgeloest und ueber `UICommon.ApplyLocaleFont` angewendet. Ein Locale-Font-Override (ruRU) gewinnt gegen eine reine Lateinschrift, und das zeichenbasierte Kyrillisch-Veto in `ApplyReadableFontForText` gewinnt gegen beide -- ein kyrillischer Spielername bleibt auch unter einer reinen Lateinschrift lesbar. Eine als `cyrillic = true` markierte Auswahl (Roboto, Arial Narrow) erfuellt beide Anforderungen selbst und bleibt stehen (`UICommon.GetRequiredFontPath`). Leere und unbekannte Schluessel loesen zu keiner Schrift auf; die Vorlagenschrift bleibt unangetastet. Die Auswahl bleibt auf die Clientschriften plus einzelne von isiLive selbst mitgelieferte Schriften begrenzt (seit 2026-11-30 Roboto in `media/fonts/`, SIL OFL 1.1); ein gemeinsamer Medienpool wurde am 2026-09-13 verworfen: mit geladenem Pool wuchs die Liste auf Dutzende Eintraege, und der Settings-Dropdown rendert jede Option als Button ohne Scrollen. `UICommon.ApplyLocaleFont` verzeichnet jeden besuchten FontString in einer schwach referenzierten Tabelle -- auch wenn keine Schrift gesetzt wird --, und `UICommon.RefreshTrackedFonts` wendet die aktuelle Entscheidung darauf erneut an. Die Schrift-Buttons des Demo-Reiters `Sprache` (Regel 271) setzen ueber `UICommon.SetFontPreviewKey` eine reine Laufzeit-Vorschau; sie schreibt `IsiLiveDB.uiFontFamily` nie und endet mit F3, einem Reload oder einer echten Auswahl in den Einstellungen. Ohne diesen Schritt bliebe ein Schriftwechsel wirkungslos, weil die Zuweisungen in der Erzeugung gepoolter Roster-Zeilen stehen.
- Erforderliche Tests:
  - UICommon.GetPreferredFontPath lets the locale override win over the user font
  - UICommon.ApplyReadableFontForText keeps Cyrillic text readable under a Latin-only pick
  - UICommon.ResolveFontPathByKey returns nil for empty and unknown keys
  - UICommon.GetFontChoices lists the client fonts plus the bundled Roboto
  - UICommon.ApplyLocaleFont keeps the template font when no font is selected
  - UICommon.RefreshTrackedFonts re-applies a changed selection to existing FontStrings
  - UICommon.RefreshTrackedFonts keeps the Cyrillic veto for text-carrying strings
  - UICommon.RefreshTrackedFonts restores the template font when the selection is cleared
  - UICommon.ResolveFontPathByKey maps roboto to the bundled font file
  - UICommon.ApplyLocaleFont sets the Roboto path when roboto is selected
  - UICommon.GetRequiredFontPath is nil where the locale has no font requirement
  - the bundled Roboto file and its license are part of the addon
  - UICommon.SetFontPreviewKey masks the saved font without writing it
  - Simulation tablet font buttons preview each font without writing the saved font
  - A real font pick in the settings ends the demo font preview

### RULE-RIO-DELTA-UEBERLEBT-GRUPPENAUSTRITT
- Regelnummer: 117
- Status: aktiv
- Zusammenfassung: Das RIO-Delta bleibt nach dem Verlassen der Gruppe sichtbar. Die zurueckbleibenden Ghost-Zeilen beschreiben weiterhin den gelaufenen Key und behalten Name, iLvl und RIO; das Delta darf dort nicht als einzige Spalte verschwinden. Der Solo-Uebergang loescht die RIO-Baseline deshalb nicht mehr. Verworfen wird sie erst beim Bilden einer neuen Gruppe (`joinedNow` ohne Reload-Mirror-Wiederherstellung), weil eine Reload-Mirror-Wiederherstellung denselben Run fortsetzt. Jeder `CHALLENGE_MODE_START` nimmt die Baseline ohnehin neu auf und deaktiviert die Anzeige bis zum erfolgreichen Post-Run-Refresh nach Regel 4; der Raid-Uebergang loescht sie weiterhin.
- Erforderliche Tests:
  - Group leave keeps frame state and ghosts former party members
  - Joining a new group clears the RIO delta baseline
  - Reload roster mirror suppresses group-join side effects outside active key

### RULE-KEYENDE-RUN-IDENTITAET
- Regelnummer: 118
- Status: aktiv
- Zusammenfassung: Die Run-Identitaet am Keyende wird aus `C_ChallengeMode.GetChallengeCompletionInfo()` gelesen, das eine `ChallengeCompletionInfo`-Tabelle liefert; die Felder werden ueber die Plain-Reader gelesen, damit maskierte Werte geschlossen ausfallen. `C_ChallengeMode.GetCompletionInfo` wurde in 11.0.5 deprecated und in 12.0.0 entfernt -- der Aufruf laeuft in "attempt to call a nil value" -- und bleibt nur als Fallback fuer Clients, die die Tupelform noch tragen. Ohne aufgeloeste Map-ID und Level findet keine Erfassung statt: der Last-Run-DPS-Snapshot haengt an dieser Aufloesung, weshalb ihr stilles Scheitern die gesamte DPS-Spalte auf dem letzten erfolgreichen Stand einfriert. Spaete Erfassung (Benutzerentscheidung 2026-11-08, Release 0.9.506 zeigte sechs maskierte Versuche bis ca. 5 s nach `CHALLENGE_MODE_COMPLETED`): Liefert der Damage-Meter beim Keyende nur Secret Values oder keine Quellen, laufen die fuenf 1-s-Retries unveraendert weiter, und zusaetzlich wird der Run genau einmal je Run-Signatur als spaete Erfassung vorgemerkt. Die Vormerkung haelt nur Name und Realm der Gruppe beim Keyende fest, gilt hoechstens 600 Sekunden (`GetTime`) und hoechstens 20 Versuche und wird ausschliesslich von zwei Ausloesern versucht: `ADDON_RESTRICTION_STATE_CHANGED` (seit 12.0.0, statisch in der Event-Registry mit combat=true und hidden=true) mit `state == Enum.AddOnRestrictionState.Inactive`, wobei das Enum zur Laufzeit gelesen wird und ein fehlendes Enum oder ein secret `state` nichts ausloest, sowie `PLAYER_ENTERING_WORLD` und `ZONE_CHANGED_NEW_AREA`, wenn `IsInInstance()` lesbar `false` liefert. Ohne lesbare Uhr oder ohne Gruppe entsteht keine Vormerkung. Die spaete Erfassung liest nur die Overall-Session, die seit `CHALLENGE_MODE_START` (`ResetAllCombatSessions`) genau den Run umfasst, nie die Current-Session, und matcht gegen die festgehaltene Gruppe, damit ein Gruppenwechsel nach dem Key nichts verschiebt. `CHALLENGE_MODE_START` (der neue Key setzt den Meter zurueck) und `PLAYER_REGEN_DISABLED` (neuer Kampf wuerde die Overall-Session ueber den Run hinaus erweitern) verwerfen die Vormerkung, ebenso Fensterablauf, Versuchslimit und eine erfolgreiche regulaere Erfassung. Bleibt der Meter maskiert, wird nichts geschaetzt: der Run bleibt unerfasst und der zuletzt erfasste Run unveraendert. Nach einer spaeten Erfassung wird das UI aktualisiert und der eigene Snapshot mit Quelle `late-run` forciert an die Peers gesendet; bei `PLAYER_ENTERING_WORLD` uebernimmt das der unmittelbar folgende `world`-Snapshot. Der `[STATS]`-Trace zeigt jeden Versuch als `record_run` mit `phase=initial|retry|late`, `trigger` und `sessionType` sowie die Vormerkung als `late_capture state=armed|captured|cancel`. Nachlesen der Kicks (Benutzerentscheidung 2026-11-21 nach zwei Probe-Keys mit 0.9.550: bei der spaeten Erfassung war DamageDone vollstaendig lesbar, in der Interrupts-Liste aber noch ein Pet-Name secret, wenige Sekunden spaeter war die Liste vollstaendig lesbar): Erfasst eine Erfassung (Keyende, Retry oder spaete Erfassung) den DPS, meldet fuer die getroffenen Kicks aber `kicks=unreadable`, bleibt fuer genau diese Erfassung ein Nur-Kicks-Nachlesen offen. Es laeuft nur auf denselben Ausloesern wie die spaete Erfassung, endet mit deren Fenster (nach einer spaeten Erfassung deren Frist ab Keyende, sonst 600 Sekunden ab der Erfassung), hat hoechstens 20 Versuche und wird von `CHALLENGE_MODE_START`, `PLAYER_REGEN_DISABLED` und jeder neueren Erfassung oder dem Beginn eines verfolgten M0-Runs verworfen. Es liest nur die Interrupts-Overall-Session (`Stats.RecordRun` mit `kicksOnly`); nur eine vollstaendig lesbare Liste traegt `kicksLanded` in die gespeicherten Eintraege der Run-Mitglieder mit erfasstem DPS ein (ein Mitglied, das in ihr fehlt, hat nur dann 0, wenn die Liste das belegt, Regel 238; sonst keinen Wert), eine Teil-Uebernahme lesbarer Eintraege gibt es nicht, und eine weiter unlesbare Liste aendert nichts. Danach wird das UI aktualisiert und der eigene Snapshot mit Quelle `late-run-kicks` forciert an die Peers gesendet; bei `PLAYER_ENTERING_WORLD` uebernimmt das der unmittelbar folgende `world`-Snapshot. Der `[STATS]`-Trace zeigt das Fenster als `late_kicks state=armed|captured|cancel` und jeden Versuch als `run_kicks_fill trigger=<Ausloeser> kicks=read|unreadable|none`. Ist die Liste schon bei der Erfassung vollstaendig lesbar, oeffnet sich kein Nachlesen.
- Erforderliche Tests:
  - Run kicks fill later when the late capture met one masked Interrupts name
  - Run kicks stay empty without errors when the late kicks window runs out
  - Run kicks late read is cancelled by a new key start
  - Run kicks late read covers a key-end capture that met one masked Interrupts name
  - Run kicks late read stays off when the late capture reads everything
  - Event handlers retry completed-run capture when damage meter snapshot is delayed
  - Late run capture fills the DPS after leaving the instance when the key end was masked
  - Late run capture retries when an addon restriction is lifted inside the instance
  - Late run capture stays empty when the meter stays masked
  - Late run capture is cancelled by a new key start
  - Late run capture is cancelled by new combat after the key
  - Late run capture reads only the Overall session
  - Event handlers resolve completed-run info from the pre-12.0 completion tuple
  - Event handlers record no run when the removed completion API is all the client offers
  - Event handlers record completed run only once across completion and reset events
  - Stats controller traces the capture stage that failed

### RULE-ABGEBROCHENER-KEY-DPS-SNAPSHOT
- Regelnummer: 119
- Status: aktiv
- Zusammenfassung: Ein Key, der ohne Abschluss endet -- verlassen, abgebrochen oder mitten im Lauf die Gruppe verlassen --, zeichnet den Last-Run-DPS-Snapshot trotzdem auf. Weil dafuer keine Completion-Info existiert, wird die Run-Identitaet (Map-ID und Keysteinstufe) bei `CHALLENGE_MODE_START` aus `C_ChallengeMode.GetActiveChallengeMapID()` und `GetActiveKeystoneInfo()` gemerkt; beide Reads fallen bei fehlender API oder maskierten Werten geschlossen aus, und ohne verifizierte Map-ID entsteht kein Merker. Der Snapshot traegt `onTime=false`. Ausgeloest wird er bei `CHALLENGE_MODE_RESET` und beim Instanz- beziehungsweise Gruppenwechsel nach `PLAYER_ENTERING_WORLD`, weil ein Gruppenaustritt mitten im Key kein Reset-Event erzeugt; der Damage-Meter haelt seine Session ueber diesen Moment hinaus. Eine Completion-Info, die bei `CHALLENGE_MODE_COMPLETED` dem gemerkten Key in Map oder Stufe widerspricht, gehoert zum vorigen Key und zaehlt wie fehlende Daten. Sobald `CHALLENGE_MODE_COMPLETED` eine gueltige Completion-Info liefert, gehoert der Run dem Completion-Pfad und der Merker wird sofort geloescht, auch wenn die erste Aufzeichnung noch auf einen Retry wartet; so wird ein durchgelaufener Key nie zusaetzlich als abgebrochener Run aufgezeichnet. `CHALLENGE_MODE_RESET` traegt keine eigene Completion und die API behaelt den letzten abgeschlossenen Key; gleiche Map und Stufe belegen deshalb keine Zugehoerigkeit zum aktuellen Run. Ein Reset wertet Completion-Daten nur aus, wenn `CHALLENGE_MODE_COMPLETED` in diesem Run ohne Daten lief und die Daten dem gemerkten Key nicht widersprechen; sonst bleibt es beim Abbruch-Pfad, und ohne bekannten Run wird nichts aufgezeichnet. Benutzerentscheidung vom 2026-09-17. Ist der Damage-Meter beim Aufzeichnen des abgebrochenen Keys maskiert, gilt die spaete Erfassung aus Regel 118 mit der Abbruch-Signatur; jeder `CHALLENGE_MODE_START` oeffnet dafuer ein neues Fenster, weil sich Abbruch-Signaturen bei gleicher Map und Stufe wiederholen.
- Ersetzte Festlegung (Audit, 2026-09-22): zuvor "Eine erfolgreiche Aufzeichnung eines abgeschlossenen Runs loescht den Merker, sodass ein durchgelaufener Key nie zusaetzlich als abgebrochener Run aufgezeichnet wird." Geloescht wurde der Merker nur bei erfolgreicher Aufzeichnung; schlug die erste Erfassung fehl und lieferte der folgende Reset keine Completion-Info mehr, wurde derselbe abgeschlossene Key zusaetzlich als abgebrochener Run mit `onTime=false` erfasst. Die Absicht der Regel bleibt unveraendert, nur der Loeschzeitpunkt wird vorgezogen.
- Ersetzte Festlegung (Audit, 2026-10-30): zuvor verwarf ein Reset Completion-Daten nur bei abweichender Map oder Stufe. Ein ohne `CHALLENGE_MODE_COMPLETED` abgebrochener Key uebernahm dadurch den alten Erfolg desselben Keys mit `onTime=true`.
- Erforderliche Tests:
  - Event handlers record an abandoned key from the identity stashed at start
  - Event handlers do not record an abandoned run for a key that completed
  - Event handlers do not record a completed key as abandoned while its capture retry is pending
  - Event handlers keep an abandoned key abandoned when stale completion info names the same key
  - Event handlers accept completion info that arrives after the completed event by reset
  - Event handlers do not add an abandoned run when delayed completion info awaits its capture
  - Event handlers rule out delayed completion info naming another key
  - Event handlers record nothing on a reset without any known run
  - Event handlers do not take completion info naming another key at the completed event
  - Event handlers accept the real completion after a contradicting struct at the completed event
  - Event handlers keep completion info at the completed event without a stashed run
  - Event handlers do not hand a pending capture retry to the next key
  - Late run capture fills an abandoned key that was masked when it was left

### RULE-COMPLETION-INFO-NULLDEFAULTS
- Regelnummer: 120
- Status: aktiv
- Zusammenfassung: `ChallengeCompletionInfo` dokumentiert fuer alle numerischen Felder den Default `0`. Eine Completion-Info mit `mapChallengeModeID <= 0` oder `level <= 0` gilt nicht als abgeschlossener Run und fuehrt zu keiner Aufzeichnung. Bei `CHALLENGE_MODE_RESET` wird eine Completion-Info zusaetzlich nur verwendet, wenn Map-ID und (sofern bekannt) Stufe zum bei `CHALLENGE_MODE_START` gemerkten laufenden Key passen; eine abweichende Info stammt von einem frueheren Run und darf den abgebrochenen Key weder umbenennen noch dessen Merker verbrauchen.
- Erforderliche Tests:
  - Event handlers treat a zero-default completion struct as no completion
  - Event handlers ignore completion info left over from an earlier key on reset

### RULE-MAIN-UI-KAMPF-GEOMETRIE
- Regelnummer: 121
- Status: aktiv
- Zusammenfassung: Die Main-UI ist Parent sicherer Buttons und damit im Kampf-Lockdown selbst geschuetzt; `StartMoving`, `Show`/`Hide`, `SetScale` und Re-Anchoring aus Addon-Code werden dort blockiert (`ADDON_ACTION_BLOCKED`). Ein Drag-Start im Kampf ist daher ein No-op. Ein Klick auf das `×`-Control im Kampf ruft kein `Hide` auf, sondern wird ueber den Sichtbarkeits-Controller gependelt und bei `PLAYER_REGEN_ENABLED` angewendet (vgl. Regel 27); bis dahin blendet das Fenster nur per Alpha aus und ein einfacher Blocker-Frame faengt die Klicks auf seine unsichtbaren Secure-Buttons ab (Regel 242). Skalierungswechsel und Positions-Reset (Settings-Slider, `/isilive resetui`) werden im Kampf gependelt und bei `PLAYER_REGEN_ENABLED` in der Reihenfolge Skalierung vor Reset genau einmal nachgezogen.
- Erforderliche Tests:
  - UI drag start is skipped and geometry changes are queued during combat
  - UI close button defers hiding during combat and applies after regen
  - Protected frames only fade in combat and get their real hide after regen
  - PLAYER_REGEN_ENABLED applies pending main-frame scale and position
  - Resize grip does not start a drag during combat lockdown
  - Resize grip drag running into combat ends on PLAYER_REGEN_DISABLED and applies after combat

### RULE-SYNC-PI-EMPFAENGER-KLARTEXT
- Regelnummer: 122
- Status: aktiv
- Zusammenfassung: Der Empfaengername einer eingehenden `PI`-Sync-Nachricht wird nicht gegen den authentifizierten Sender geprueft und landet im lokalen Chat, der `|`-Escapes interpretiert. Enthaelt er ein `|`, ein Steuerzeichen oder mehr als 96 Byte, wird die gesamte PI-Ansage verworfen statt bereinigt; UTF-8-Namen bleiben byte-identisch erhalten.
- Erforderliche Tests:
  - Sync ProcessAddonMessage rejects PI recipients carrying chat markup

### RULE-ROLLEN-MARKER-MAKRO-SCHUTZ
- Regelnummer: 123
- Status: aktiv
- Zusammenfassung: Das Mark-T/H-Makro zielt per Charaktername und schuetzt jedes Ziel einzeln, Tank-Block vor Heiler-Block: `/cleartarget`, `/targetexact <Name[-Realm]>`, `/tm [exists] <n>`, `/targetlasttarget`. `/tm [exists]` ersetzt das fruehere `/stopmacro [noexists]`, damit ein fehlender Tank den Heiler-Block nicht abbricht. Weil der geschuetzte Button im Kampf-Lockdown nicht umgeschrieben werden kann, kann er bis Kampfende ein Makro fuer einen Spieler tragen, der die Gruppe verlassen hat; der Schutz sorgt dafuer, dass ein fehlschlagendes `/targetexact` dann kein anderes Ziel markiert. Der Renderer ruft im Kampf kein `SetAttribute` am Mark-T/H-Button auf; das naechste Rendern ausserhalb des Kampfes schreibt ein veraltetes Makro neu.
- Erforderliche Tests:
  - Mark-T/H marks tank and healer by character name (not unit token)
  - Mark-T/H skips a missing role and drops the macro without tank or healer

### RULE-PET-STUCK-SPRACHANSAGE
- Regelnummer: 124
- Status: aktiv
- Zusammenfassung: Die rote Blizzard-Fehlermeldung "No path available for your pet" (`ERR_PET_SPELL_NOPATH`) ist im Stress leicht zu uebersehen. isiLive registriert `UI_ERROR_MESSAGE` statisch (kampf- und sichtbarkeitsunabhaengig) und vergleicht den Meldungstext ausschliesslich mit der clientseitig lokalisierten Konstante `ERR_PET_SPELL_NOPATH`; es gibt keinen hart kodierten Fallback-Text. Ein Secret-Value-Payload, ein fehlender oder leerer Konstantenwert oder eine andere Meldung bleibt stumm. Bei Treffer spielt sofort `PetStuck.ogg` beziehungsweise auf `deDE` `PetStuck_deDE.wav` ueber die Sound-Registry (`pet_stuck`, Setting `soundPetStuckEnabled`, Default an); weitere Treffer innerhalb von 5 Sekunden bleiben stumm. Im Raid-Laufzeitprofil `OFF` bleibt die Ansage aus.
- Ersetzte Festlegung (2026-11-02): "Die rote Blizzard-Fehlermeldung \"No path available for your pet\" (`ERR_PET_SPELL_NOPATH`) ist im Stress leicht zu uebersehen. isiLive registriert `UI_ERROR_MESSAGE` statisch (kampf- und sichtbarkeitsunabhaengig) und vergleicht den Meldungstext ausschliesslich mit der clientseitig lokalisierten Konstante `ERR_PET_SPELL_NOPATH`; es gibt keinen hart kodierten Fallback-Text. Ein Secret-Value-Payload, ein fehlender oder leerer Konstantenwert oder eine andere Meldung bleibt stumm. Bei Treffer spielt sofort `PetStuck.wav` beziehungsweise auf `deDE` `PetStuck_deDE.wav` ueber die Sound-Registry (`pet_stuck`, Setting `soundPetStuckEnabled`, Default an); weitere Treffer innerhalb von 5 Sekunden bleiben stumm. Im Raid-Laufzeitprofil `OFF` bleibt die Ansage aus." — die englischen Sprachansagen liegen jetzt als Ogg-Vorbis-Dateien vor, und die Sprache der Ansage folgt der Addon-Sprache statt der Client-Locale.
- Erforderliche Tests:
  - UI_ERROR_MESSAGE plays pet-stuck sound for the pet no-path error
  - UI_ERROR_MESSAGE ignores unrelated error messages
  - UI_ERROR_MESSAGE throttles repeated pet no-path errors
  - UI_ERROR_MESSAGE stays silent in raid mode
  - UI_ERROR_MESSAGE fails closed on secret or missing error text
  - SoundUtils pet stuck Ogg assets stay short

### RULE-UI-BEWEGUNG-TOKENS-UND-REDUZIERTE-ANIMATION
- Regelnummer: 125
- Status: aktiv
- Zusammenfassung: Dekorative UI-Bewegung bezieht Dauer und Easing aus `UICommon.Motion` (`fast` = 0,14 s, `normal` = 0,2 s, `slow` = 0,35 s; Easing `OUT` beim Erscheinen, `IN` beim Verschwinden). Alpha-Uebergaenge laufen ueber `UICommon.PlayAlphaTransition`, das die Animationsgruppe pro Frame und Schluessel genau einmal baut, bei erneutem Aufruf neu startet und den Frame danach auf seinem Ruhe-Alpha belaesst. Ist `reduceMotion` aktiv, startet kein dekorativer Uebergang und es wird keine Animationsgruppe gebaut; das Einschalten der Option stoppt alle gerade laufenden registrierten Uebergaenge sofort und setzt deren Frames auf ihr Ruhe-Alpha zurueck; ein ruhender Uebergang laesst die aktuelle Deckkraft seines Frames unveraendert, damit etwa der Kampf-Fade des Hauptfensters nicht ueberschrieben wird. Der Refresh-Uebergang einer bereits sichtbaren Center-Notice bei einem Kategoriewechsel bleibt in Staerke und Dauer unveraendert (0,86 auf 1 ueber `fast`); das erste Erscheinen einer Notice regelt Regel 128. Der Death-/PI-Alert erscheint bei aktiver Option in voller Groesse und Deckkraft ohne Scale-Punch und ohne Einblendung, bleibt genauso lange sichtbar wie in der vollen Variante und blendet dann aus; Text, Farbe und Ausloeser bleiben unveraendert, und ein Umschalten der Option wirkt ab dem naechsten Alert ohne Reload. Die Option ist nicht mehr in den Settings angeboten (Default aus); Schema-Migration 4 setzt einen gespeicherten Wert `true` einmalig auf `false`, die Laufzeitpfade bleiben unveraendert. Ein- und Ausblenden von Karten und Fenstern laeuft ueber `UICommon.ShowAnimated`/`HideAnimated` (Regel 242); das Einschalten der Option bringt auch diese laufenden Bewegungen sofort an ihr Ende. Ein dekorativer Alpha-Uebergang startet nicht, solange auf seinem Frame ein Ein- oder Ausblenden laeuft. Die Ausblendwerte des Death-/PI-/Kick-Alerts (Punch) bleiben unveraendert.
- Erforderliche Tests:
  - UICommon motion tokens resolve shared durations and easing
  - UICommon alpha transition builds once, restarts and settles at the resting alpha
  - UICommon reduced motion stops every registered transition and skips new ones
  - UICommon notice kind and reduced motion use semantic markers and brief transitions
  - DeathAlert renders big red death text and restarts animation on repeated show
  - DeathAlert drops the scale punch and fade-in when reduced motion is enabled
  - DBSchema migration resets a stored reduced-motion preference
  - Reduced motion shows and hides cards and windows at once

### RULE-MPLUS-TIMER-ZEITLEISTE-UND-STUFENFOKUS
- Regelnummer: 126
- Status: aktiv
- Zusammenfassung: Die M+-Timerbox zeichnet keine eigene Zeitleiste; die verbrauchte Zeit steht als Streifen am Killtracker-Balken. Zeilenhoehe, Boxbreiten, die 48 Pixel breiten Timerfelder, Badges, Todeszaehler und die gemeinsame rechte Kante aus Regel 107 bleiben unveraendert. Die aktive Stufe ist die hoechste noch erreichbare (+3, sonst +2, sonst +1) beziehungsweise Ueberzeit, sobald auch die +1-Grenze vorbei ist; `UpdateCdTrackerRow` gibt sie zusammen mit dem gelesenen Snapshot an den Killtracker weiter, der sie ueber die UICommon-Tokens `MPLUS_GRADE3_FILL`, `MPLUS_GRADE2_FILL`, `MPLUS_GRADE1_FILL` und `MPLUS_OVERTIME_FILL` einfaerbt. Badge und Zeit der aktiven Stufe bleiben voll deckend, alle anderen Stufen werden auf 50 % Deckkraft abgedunkelt; in Ueberzeit bleibt die rote +1-Ueberschreitung hervorgehoben. Wechselt die aktive Stufe nach dem ersten Rendern, blendet die Zeit der neuen Stufe einmal ueber `UICommon.PlayAlphaTransition` (0,35 auf 1, Token `slow`) auf; bei reduzierten Animationen entfaellt nur dieses Aufblenden (Regel 125). Ohne aktiven Key sind alle Stufen voll deckend. Timer-, Tode- und Killtracker-Datenlogik bleiben unveraendert.
- Erforderliche Tests:
  - CreateCdTrackerRow keeps the M+ timer box free of a timeline
  - UpdateCdTrackerRow emphasizes the reachable grade
  - UpdateCdTrackerRow grade change skips the fade when reduced motion is enabled
  - CreateCdTrackerRow renders M+ grade badges and wide timer fields
  - UICommon.Colors has no two keys sharing the exact same value tuple

### RULE-MPLUS-KILLTRACKER-FARBE-BEWEGUNG-ZAHLENFORMAT
- Regelnummer: 127
- Status: aktiv
- Zusammenfassung: Der Fuellbalken des M+-Killtrackers verwendet bei aktivem Fortschritt unter 100 % die ruhige Fortschrittsfarbe `MPLUS_FORCES_PROGRESS_FILL` und fuer den Prozenttext `LIGHT_BLUE_LEVEL_TEXT`; erst ab 100 % wechseln Balken und Text auf `SUCCESS_GREEN_BAR` beziehungsweise `GREEN_HINT_TEXT`. Die frueheren Warnfarben Gelb ab 80 % und Rot ab 95 % entfallen. Die erste Breite eines sichtbar werdenden Balkens wird direkt gesetzt; jede weitere Breitenaenderung gleitet mit Ease-out ueber die gemeinsame Dauer `normal` (0,2 s) aus Regel 125 auf den Zielwert und gibt ihr `OnUpdate`-Skript danach wieder frei. Bei reduzierten Animationen wird jede Breite sofort gesetzt. Beim Ausblenden des Balkens stoppt eine laufende Bewegung. Der Pull-Balken wird gegen die Zielbreite des Fuellbalkens begrenzt, nicht gegen die gerade sichtbare Zwischenbreite. Erreicht der Fortschritt waehrend eines sichtbaren Runs 100 %, blendet der Fuellbalken einmal ueber `UICommon.PlayAlphaTransition` (0,35 auf 1, Token `slow`) auf; ein erster Render, der bereits 100 % zeigt, und weitere Renders bei 100 % bleiben ruhig, und bei reduzierten Animationen entfaellt das Aufblenden. Prozent-, Pull- und Platzhaltertexte (`--,--` beziehungsweise `--.--`) verwenden das Dezimaltrennzeichen der aktiven isiLive-Sprache ueber `UICommon.FormatDecimal`: Komma fuer `deDE`, `frFR`, `ruRU` und `trTR`, sonst Punkt. Balkenhoehe, Zeilengeometrie, Vor-Key-Anzeige und Killtracker-Datenlogik bleiben unveraendert.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-20): zuvor "Komma fuer `deDE`, `frFR`, `esES`, `esMX`, `ptBR`, `itIT`, `ruRU` und `trTR`, sonst Punkt". `esES`, `ptBR` und `itIT` sind keine UI-Sprachen mehr; die Addon-Sprache loest fuer sie auf `enUS` auf, deshalb entfallen ihre Komma-Eintraege.
- Erforderliche Tests:
  - UpdateKillTrackRow renders open forces in calm blue and full forces in green
  - UpdateKillTrackRow formats percentages with the addon language decimal separator
  - UpdateKillTrackRow eases a changed fill width over the shared motion duration
  - UpdateKillTrackRow applies fill width directly when reduced motion is enabled
  - UpdateKillTrackRow flashes the fill once when forces reach 100 percent
  - UpdateKillTrackRow keeps a large pull inside the fill width
  - UICommon decimal format follows the addon language and fails closed

### RULE-NOTICE-EINBLENDUNG
- Regelnummer: 128
- Status: aktiv
- Zusammenfassung: Wird eine zuvor verborgene Karte (Center-Notice, Portal-Navigator, Talent-/Beute-Check) sichtbar, erscheint sie ueber die Karten-Bewegung aus Regel 242: Ist der Karten-Stapel leer, blendet der Stapel von Alpha 0 auf 1 ueber `normal` (0,2 s, Easing `OUT`) ein und rutscht dabei 7 px von oben an seinen Platz; kommt die Karte zu einem sichtbaren Stapel hinzu, tut der neue Abschnitt dasselbe. Eine bereits sichtbare Center-Notice nutzt bei einem Kategoriewechsel weiter den kurzen Refresh-Uebergang aus Regel 125, ein bereits sichtbarer Portal-Navigator bei einer Aktualisierung ebenso; ein erneutes Sichtbarschalten einer schon sichtbaren Karte startet keine Einblendung. Auf einem Frame laeuft hoechstens ein Alpha-Uebergang gleichzeitig: ein neu gestarteter Uebergang stoppt einen noch laufenden anderen Uebergang desselben Frames, und ein Ein- oder Ausblenden hat Vorrang vor einem dekorativen Uebergang. Bei reduzierten Animationen erscheint die Karte sofort voll sichtbar und es wird keine Animationsgruppe gebaut. Schliessen, Rechtsklick und Auto-Hide blenden die Karte ueber `fast` aus (Maus sofort aus), erst danach wird sie verborgen; bei reduzierten Animationen sofort.
- Ersetzte Festlegung (Benutzerentscheidung 2026-11-12, Regel 242): "blendet die Karte ueber `UICommon.PlayNoticeEntrance` von Alpha 0 auf 1 ueber die gemeinsame Dauer `normal` (0,2 s) mit Easing `OUT` ein; die Karte bewegt sich dabei nicht" und "Das Ausblenden bleibt sofort, damit Schliessen, Rechtsklick und Auto-Hide die Karte weiterhin direkt verbergen." Karten erscheinen jetzt mit kurzem Versatz von oben und blenden beim Schliessen aus.
- Erforderliche Tests:
  - UICommon notice entrance fades a hidden card fully in and yields to a refresh
  - Center notice rich warning field renders red and blinks
  - PortalNavigator fades in with the card stack and stays quiet while already visible
  - ShowAnimated and HideAnimated reverse from the current alpha without flicker
  - PortalNavigator hides itself when right-clicked
  - Center notice close button fades the card out and then hides it

### RULE-ROSTER-INAKTIVE-ZEILEN-ABGEDUNKELT
- Regelnummer: 129
- Status: aktiv
- Zusammenfassung: `Roster.BuildDisplayData` markiert eine Zeile als inaktiv, wenn sie eine Ghost-Zeile eines Spielers ist, der die Gruppe verlassen hat, oder wenn `UnitIsConnected` fuer ein existierendes Mitglied verifiziert `false` liefert; ein nicht lesbarer oder maskierter Verbindungswert zaehlt wie bisher als verbunden. Der Roster-Renderer setzt fuer inaktive Zeilen Spec, Rollenbadge, Sprache, Key, iLvl, RIO, DPS und Kick auf 45 % Deckkraft und den Namen, der zusaetzlich grau bleibt, auf 75 %; aktive Zeilen und geleerte Zeilenplaetze stehen auf voller Deckkraft. Die Deckkraft wird bei jedem Roster-Render und bei jedem Ready-Check-Refresh neu gesetzt, sodass ein wieder verbundenes Mitglied sofort auf volle Deckkraft zurueckkehrt. Ghost-Zeilen behalten ihr Rollenbadge sichtbar, da es eine reine Anzeige-Textur ist; nur Mark-T/H ueberspringt Ghosts. Inhalte der Zeilen, Sortierung, Tooltips und Ghost-Zeilen-Vertraege bleiben unveraendert.
- Ersetzte Festlegung (0.9.457, 2026-10-25): zuvor "Der geschuetzte Rollen-Button wird dafuer nicht angefasst." und Ghost-Zeilen blendeten das Rollen-Icon aus. Das Icon ist seit 0.9.432 kein klickbarer Secure-Button mehr (Markieren laeuft ueber Mark-T/H); das Ausblenden war ein Ueberbleibsel und liess Ex-Mitspielern nach dem Verlassen der Gruppe ohne Rolle stehen.
- Erforderliche Tests:
  - Roster render fades offline and ghost rows and restores them when the member is back
  - Roster renders ghost member name in grey
  - Roster renders offline member name in grey

### RULE-UI-ZUSTANDSSYMBOLE
- Regelnummer: 130
- Status: aktiv
- Zusammenfassung: `UICommon.StateIcons` ist die einzige Quelle fuer semantische Zustandssymbole; jeder Eintrag verweist auf eine Client-Textur, die andere gepflegte Addons nachweislich laden. `UICommon.ApplyStateIcon` setzt Textur und Ausschnitt (Item-Icons mit dem ueblichen 0,08-Randabschnitt, `SkullBones` mit dem Totenkopf-Ausschnitt 0,046875/0,453125/0,046875/0,46875), zeigt die Textur an und haelt den Schluessel in `_isiLiveStateIcon` fest; ein fehlender Schluessel blendet das Symbol aus, ein unbekannter scheitert geschlossen. Aktionsbuttons zeigen ihren Sperrzustand als 12-Pixel-Symbol links im Button: Abklingzeit als Sanduhr (`INV_Relics_Hourglass_02`), Kampfsperre als Warnsymbol (`UI-Dialog-Icon-AlertNew`), nicht verfuegbar als `ReadyCheck-NotReady`; verfuegbare Aktionen und die Leader-Sperre zeigen kein Symbol, leader-gesperrte Buttons sind nur gedaempft und nicht klickbar (Nutzerentscheidung 2026-09-29, zuvor Schloss `PetBattle-LockIcon`). Rahmenfarbe, gedaempfte Flaeche und 72-%-Deckkraft der Sperrzustaende bleiben unveraendert. Center-Notice und Portal-Navigator zeigen ihre Kategorie als 16-Pixel-Symbol oben links (Information `help-i`, Warnung `UI-Dialog-Icon-AlertNew`, Aktion `UI-SpellbookIcon-NextPage-Up`), Farbstreifen und Kategorielogik bleiben. Der Todeszaehler in der M+-Timerbox verwendet das Tode-Symbol `SkullBones` statt des Raid-Totenkopfs der Weltmarker; Todesanzahl, Tooltip und die Totenkopfmarker in Roster und Killtracker bleiben unveraendert. Der Lock-Button der Titelleiste zeigt das Schloss-Symbol, voll farbig bei gesperrter und entsaettigt mit 50 % Deckkraft bei entsperrter Position; der Einstellungsbutton zeigt das Zahnrad `GEAR_64GREY` in der kuehlen Abschnittsfarbe. Klickpfade, Tooltips und die Titelleisten-Geometrie bleiben unveraendert.
- Erforderliche Tests:
  - UICommon state icons map semantic keys to client textures and clear on nil
  - UICommon action availability keeps locked and cooldown visuals through hover
  - UICommon notice kind and reduced motion use semantic markers and brief transitions
  - Center notice rich warning field renders red and blinks
  - UpdateCdTrackerRow draws BR and BL cooldown swipes and greys out an empty BR
  - UI main frame lock button toggles the drag lock state

### RULE-BR-BL-COOLDOWN-SWIPE
- Regelnummer: 131
- Status: aktiv
- Zusammenfassung: Der CD-Tracker liefert zusaetzlich zur Restzeit die Gesamtdauer: fuer einen aufladenden Battle-Res `cooldownDuration` aus denselben Ladungsdaten, fuer das beobachtete Sated-/Exhaustion-Debuff `duration` aus dem Aura-Feld ueber den geschuetzten Plain-Reader; ohne laufende Aufladung, ohne lesbaren Wert oder nach `ClearRuntimeData` ist die Dauer `nil`. Ueber BR- und BL-Icon liegt je ein `CooldownFrameTemplate`-Swipe ohne Kante und ohne eigene Countdown-Zahlen. Ist die Restzeit groesser 0 und die Gesamtdauer mindestens so gross wie die Restzeit, zeigt der Swipe `SetCooldown(jetzt + Rest - Dauer, Dauer)`; er wird nur neu gesetzt, wenn sich das Ende um mehr als 0,5 Sekunden verschiebt. Fehlen diese Werte, wird ein zuvor gezeigter Swipe genau einmal mit `SetCooldown(0, 0)` geloescht. Ein BR mit lesbar 0 Ladungen wird entsaettigt, sonst farbig dargestellt; eine maskierte Ladungszahl wird nicht verglichen. Texte, Formate und die in Regel 71 reservierten Platzhalter `BR: --` und `BL: --` bleiben unveraendert; die Demo-Simulation liefert fuer beide eine Gesamtdauer von 600 Sekunden.
- Erforderliche Tests:
  - CdTracker exposes recharge and Sated durations for the cooldown swipe
  - UpdateCdTrackerRow draws BR and BL cooldown swipes and greys out an empty BR
  - UpdateCdTrackerRow renders BR placeholder when controller has no BR info
  - UpdateCdTrackerRow restores default BL icon and renders BL: -- when no BL context exists

### RULE-WELTMARKER-HOVER-UND-NAMEN
- Regelnummer: 132
- Status: aktiv
- Zusammenfassung: Die acht M+Marker-Buttons erhalten bei ihrer Erzeugung eine Hover-Textur mit dem kuehlen, durchscheinenden Token `BLUE_HOVER_GLOW` in `ADD`-Blending; sie wird ausschliesslich bei der Erzeugung gesetzt, sodass im Kampf keine geschuetzte Methode aufgerufen wird. Der Tooltip-Titel nennt den Marker ueber den vom Client lokalisierten String `RAID_TARGET_<n>`, wobei `n` der Index des verwendeten `UI-RaidTargetingIcon_<n>` ist; fehlt der String, gilt der bisherige englische Name. Icons, Secure-Attribute, Klickpfade und Reihenfolge der Marker bleiben unveraendert.
- Erforderliche Tests:
  - CreateTankHelperButtons uses client marker names and a cool hover highlight
  - CreateTankHelperButtons attaches hover tooltips that render marker name and click hints
  - M+Marker buttons use native world-marker secure attributes

### RULE-FLACHE-CHECKBOXEN
- Regelnummer: 133
- Status: aktiv
- Zusammenfassung: `UICommon.ApplyFlatCheckboxStyle` ersetzt die Grafik einer `UICheckButtonTemplate`-Checkbox durch den flachen isiLive-Stil und laesst Klickverhalten, Checked-Zustand und Groesse unveraendert: ein Umriss in `BORDER_ACTION_PRIMARY` auf der Ebene `BACKGROUND`, eine dunkle Fuellung als Normal-Textur auf `ARTWORK`, die Checked-Markierung als gefuelltes Quadrat in `ACCENT_BLUE` auf `OVERLAY`, eine additive Hover-Textur in `HOVER_HIGHLIGHT` und eine graue deaktivierte Markierung. Ab 22 Pixeln Breite liegen Umriss, Fuellung und Markierung 3, 4 und 7 Pixel innen, darunter 2, 3 und 5 Pixel. Ein erneuter Aufruf erzeugt keinen zweiten Umriss. Alle Settings-Checkboxen und die beiden Systemoptionen der Main-UI verwenden diesen Stil.
- Erforderliche Tests:
  - UICommon flat checkbox style replaces template art with layered flat textures
  - Settings panel exposes stats box detail checkboxes and display mode

### RULE-NOTICE-TELEPORT-SWIPE
- Regelnummer: 134
- Status: aktiv
- Zusammenfassung: Der Teleport-Button der Center-Notice traegt ueber seinem Icon einen `CooldownFrameTemplate`-Swipe ohne Kante und ohne eigene Countdown-Zahlen; der Status-Text (Restzeit beziehungsweise Portal-bereit) liegt auf einer eigenen Ebene oberhalb des Swipes. Die Notice erhaelt dafuer optional dieselben Helfer wie das Portal-Grid, `getCooldownFrameStartForRemaining` und `applyCooldownFrameSafe`; fehlen sie, bleibt es bei der reinen Textanzeige. Solange `getTeleportCooldownRemaining` einen Rest groesser 0 liefert, wird der Swipe mit Start und Dauer aus `getCooldownFrameStartForRemaining(Rest)` gesetzt, aber nur neu, wenn sich das Ende um mehr als 0,5 Sekunden verschiebt; ohne Rest, ohne Zauber, bei verborgenem Button oder beim Ausblenden wird ein gezeigter Swipe genau einmal geloescht. Secure-Attribute, Klickpfad, Text-Refresh im 0,1-Sekunden-Takt und Tooltip bleiben unveraendert.
- Erforderliche Tests:
  - Center notice teleport button draws a cooldown swipe that follows the remaining time

### RULE-ESC-PANEL-EIN-HOVER
- Regelnummer: 135
- Status: aktiv
- Zusammenfassung: Buttons aus `UIGameMenuPanel.CreateButton` erzeugen keine zusaetzliche `HIGHLIGHT`-Textur mehr; ihr Hover-, Druck- und Grundzustand kommt ausschliesslich aus `UICommon.ApplyActionButtonVisual` mit der Rolle `secondary`. Icons, Beschriftung, Klickregistrierung und Secure-Templates der Buttons bleiben unveraendert.
- Erforderliche Tests:
  - UI game-menu panel buttons use one hover state without an extra highlight layer

### RULE-ROSTER-KLASSENAKZENT-UND-HOVER
- Regelnummer: 136
- Status: aktiv
- Zusammenfassung: `Roster.BuildDisplayData` liefert `accentColor`: fuer aktive Zeilen die RGB-Werte aus `RAID_CLASS_COLORS` der Klasse, fuer Offline- und Ghost-Zeilen Grau (0,5/0,5/0,5), und `nil`, wenn fuer die Klasse keine Farbe bekannt ist. Jede Roster-Zeile traegt am linken Rand ihrer Hover-Flaeche einen 2 Pixel breiten Streifen in dieser Farbe mit voller Deckkraft; ohne Farbe und in geleerten Zeilenplaetzen ist er verborgen, in kompakten Layouts verschwindet er mit der Hover-Flaeche. Beim Betreten der Zeile blendet das bestehende blaue Zeilen-Highlight ueber `UICommon.PlayAlphaTransition` von 0 auf 1 ueber die Dauer `fast` ein; bei reduzierten Animationen erscheint es sofort. Das Verlassen blendet sofort aus. Zeilengeometrie, Namensfarbe, Tooltips, Rechtsklick-Fluestern und der geschuetzte Rollen-Button bleiben unveraendert.
- Erforderliche Tests:
  - Roster render adds class accents, fades ready-check tints in and counts down the hold window
  - Roster render fades offline and ghost rows and restores them when the member is back

### RULE-ROSTER-READY-CHECK-EINBLENDUNG-UND-RESTZEIT
- Regelnummer: 137
- Status: aktiv
- Zusammenfassung: Wechselt die Ready-Check-Toenung einer Roster-Zeile auf eine andere Statusfarbe oder erscheint sie neu, blendet sie ueber `UICommon.PlayAlphaTransition` von 0 auf 1 ueber die Dauer `normal` ein; erneutes Rendern derselben Statusfarbe blendet nicht erneut ein, und bei reduzierten Animationen erscheint sie sofort. `Roster.BuildDisplayData` liefert fuer eine Zeile im Nachhaltefenster aus Regel 34 `readyCheckHoldUntil` (Ende des Fensters) und `readyCheckHoldRemaining` (verbleibende Sekunden). Solange beides vorliegt und die Restzeit groesser 0 ist, zeigt eine 2 Pixel hohe Leiste am unteren Zeilenrand ueber dieselbe Breite wie die Toenung die Statusfarbe mit 90 % Deckkraft; sie schrumpft ueber eine `Scale`-Animation mit Ursprung links von voller Breite auf 0, genau bis zum Ende des Fensters, und verbirgt sich danach. Ein neues Fenster startet die Leiste neu, erneutes Rendern desselben Fensters laesst sie weiterlaufen, und ohne Fenster oder in geleerten Zeilenplaetzen wird sie gestoppt und verborgen. Die Leiste ist ein Countdown und bleibt deshalb auch bei reduzierten Animationen aktiv. Farben, Statussymbole, die 20-Sekunden-Dauer und der dedizierte Ready-Check-Refreshpfad aus Regel 34 bleiben unveraendert.
- Erforderliche Tests:
  - Roster render adds class accents, fades ready-check tints in and counts down the hold window
  - Roster ready check stays green for 20 seconds after finish
  - Roster declined ready check stays red for 20 seconds after finish
  - Ready-check dedicated refresh clears declined row background after hold expiry

### RULE-HAUPTFENSTER-EINBLENDUNG
- Regelnummer: 138
- Status: aktiv
- Zusammenfassung: Zeigt der Sichtbarkeits-Controller das zuvor verborgene Hauptfenster an, blendet es ueber `UICommon.ShowAnimated(frame, "window")` von 0 auf 1 ueber die Dauer `fast` ein (Regel 242). Das geschieht nur auf dem Pfad ausserhalb des Kampfs, weil ein Sichtbarkeitswunsch fuer ein verborgenes Fenster im Kampf weiterhin gependelt und erst bei `PLAYER_REGEN_ENABLED` angewendet wird (Regel 121); ein bereits sichtbares Fenster startet keine Einblendung, und bei reduzierten Animationen erscheint es sofort ohne Animationsgruppe. Beim Schliessen blendet das Fenster ueber `fast` aus und wird erst danach verborgen; ein Oeffnen waehrend des Ausblendens kehrt die Blende vom aktuellen Alpha aus um, und ein ausblendendes Fenster gilt als geschlossen. Kampf-Fade, Skalierung und Position bleiben unveraendert.
- Ersetzte Festlegung (Benutzerentscheidung 2026-11-12, Regel 242): "blendet es ueber `UICommon.PlayAlphaTransition` (Schluessel `mainFrameEntrance`) von 0 auf 1 ueber die Dauer `normal` ein" und "Ausblenden, Kampf-Fade, Skalierung und Position bleiben unveraendert." Fenster blenden jetzt ueber `fast` ein und beim Schliessen aus.
- Erforderliche Tests:
  - UI main frame fades in when opened and skips the fade with reduced motion
  - UICommon reduced motion stops every registered transition and skips new ones
  - UI close button defers hiding during combat and applies after regen
  - UI main frame fades out on close and a hotkey close in combat only fades
  - Windows fade in and out over fast without sliding

### RULE-STATSBOX-WERTWECHSEL-EINBLENDUNG
- Regelnummer: 139
- Status: aktiv
- Zusammenfassung: Die Statsbox merkt sich pro Stat den zuletzt angezeigten formatierten Wert- und Prozenttext. Aendert er sich bei einem Refresh, blenden Wert und Prozent dieser Zeile ueber `UICommon.PlayAlphaTransition` von 0,35 auf 1 ueber die Dauer `slow` ein. Der erste angezeigte Wert eines Stats bleibt ruhig, und jedes Anwenden der Settings (Anzeigemodus, optionale Zeilen, Schriftgroesse, Sperre, Deckkraft) setzt den Vergleich zurueck, sodass nur echte Statwechsel aufblenden. Das Formatieren eines Secret Value liefert einen geheimen Text; ist Wert- oder Prozenttext eines Stats geheim, wird fuer diesen Stat weder verglichen noch verkettet noch etwas gemerkt, und er blendet nie auf, waehrend lesbare Stats daneben weiter aufblenden. Bei reduzierten Animationen entfaellt das Aufblenden. Werte, Farben, Layout und der 1-Sekunden-Refresh bleiben unveraendert.
- Erforderliche Tests:
  - StatsBox fades changed stat values in but stays still on settings changes
  - StatsBox change flash never compares or stores a secret stat text
  - StatsBox display mode renders values only or percentages only

### RULE-SETTINGS-SLIDER-FUELLUNG-UND-HOVER
- Regelnummer: 140
- Status: aktiv
- Zusammenfassung: Jeder Settings-Slider zeigt links vom Regler eine Fuellung in `ACCENT_BLUE` mit 35 % Deckkraft. Ihre Breite ergibt sich aus dem Wert: halbe Reglerbreite plus der Wertanteil am Bereich mal der Laufstrecke (Sliderbreite minus Reglerbreite), bei 180 Pixeln Slider und 12 Pixeln Regler also 6 Pixel am Minimum und 174 Pixel am Maximum; sie folgt jeder Wertaenderung, auch der stillen Initialisierung. Der Regler ist 12 Pixel breit und ruht mit 80 % Deckkraft; beim Hover wird er voll deckend und der Rahmen nimmt die Akzentfarbe an, beim Verlassen kehren beide zurueck. Wertebereiche, Schritte, Setter und Wertanzeigen bleiben unveraendert.
- Erforderliche Tests:
  - Settings sliders show a filled share and a hover state, and the font menu previews each font
  - Settings panel background opacity keeps 50 percent default until user changes it

### RULE-SCHRIFT-DROPDOWN-VORSCHAU
- Regelnummer: 141
- Status: aktiv
- Zusammenfassung: Optionen des Settings-Dropdowns duerfen einen `previewFontPath` tragen; die Optionen des Schrift-Selektors setzen ihn auf den Pfad der jeweiligen Clientschrift, die Default-Option setzt keinen. Menueeintraege und die Anzeige der aktuellen Auswahl werden dann in dieser Schrift mit unveraenderter Groesse und unveraenderten Flags gerendert; ohne Vorschaupfad, fuer die Default-Option und fuer jeden Text mit kyrillischen Zeichen gilt die urspruengliche Schrift des Eintrags. Auswahl, gespeicherter Wert und der Vorrang der Locale-Schrift aus Regel 116 bleiben unveraendert.
- Erforderliche Tests:
  - Settings sliders show a filled share and a hover state, and the font menu previews each font

### RULE-FARBPALETTE-KONSOLIDIERT
- Regelnummer: 142
- Status: aktiv
- Zusammenfassung: Zwei `UICommon.Colors`-Eintraege, deren RGB-Kanaele sich jeweils um hoechstens 0,05 und deren Alpha sich um hoechstens 0,05 unterscheiden, muessen ein einziges Token sein, es sei denn, das Paar ist als bewusste, eigenstaendig benannte Designstufe im Test gelistet: die semantischen Flaechenstufen (`SURFACE_*`), Notice-Akzent gegenueber primaerem Button-Rahmen, Notice-Fallbackkarte gegenueber kompaktem Overlay und der Killtracker-Level-Text gegenueber der Abschnittsfarbe. Bei der Konsolidierung vom 27.09.2026 wurden zusammengelegt: `ACCENT_GOLD` und `GOLD_TITLE_OPAQUE` in `GOLD_TITLE`, `WHITE_OPAQUE` in `WHITE_RGB`, `LIGHT_BLUE_PULL_TEXT` in `LIGHT_BLUE_LEVEL_TEXT`, `PALE_BLUE_SUBTITLE` in `TEXT_HEADING`, `SLATE_DETAIL_TEXT` in `TEXT_SUPPORTING`, `BLACK_OVERLAY_62` in `BLACK_OVERLAY_60`, `NEAR_BLACK_BACKDROP` in `BLACK_OVERLAY_50`, `DEEP_BLUE_ICON_BG` in `BLUE_ACTION_BG`, `BORDER_DEFAULT` in `BORDER_ACTION_SECONDARY` und `BG_NOTICE_CARD_BASE` in `SURFACE_MAIN_FRAME`; die ungenutzten `GOLD_MAINFRAME_LABEL`, `LIGHT_GOLD_LABEL`, `AMBER_BETA_LABEL` und `LIGHT_BLUE_MAINFRAME_LABEL` entfallen. Die sichtbare Aenderung liegt je Kanal bei hoechstens 0,05. Fallback-Literale an den Verwendungsstellen tragen die Werte des verbleibenden Tokens, und die Center-Notice-Feldbeschriftungen und -werte beziehen ihre Farbe aus `TEXT_SUPPORTING` und `TEXT_HEADING`. Die Warnfarbe der Notice-Felder, alle semantischen Tokens und die Regeln 34, 105, 107, 126 und 127 bleiben unveraendert.
- Erforderliche Tests:
  - UICommon.Colors keeps near-identical colors as one token unless deliberately distinct
  - UICommon.Colors has no two keys sharing the exact same value tuple
  - UICommon.Colors entries are well-formed RGB or RGBA tuples with values in [0, 1]
  - Settings display section separates child groups with quiet and cool hierarchy lines
  - UpdateKillTrackRow shows pull overlay during combat with pullPercent > 0

### RULE-GRUPPENEINLADUNG-SPRACHANSAGE
- Regelnummer: 143
- Status: aktiv
- Zusammenfassung: Eine eingehende Gruppeneinladung ist leicht zu verpassen, wenn das Spiel im Hintergrund laeuft oder der Spieler gerade kaempft. isiLive registriert `PARTY_INVITE_REQUEST` und `PARTY_INVITE_CANCEL` statisch (kampf- und sichtbarkeitsunabhaengig) und reagiert zusaetzlich auf `LFG_LIST_APPLICATION_STATUS_UPDATED` mit dem Status `invited`. Bei einer Einladung spielt ausserhalb des Raids sofort `GroupInvite.ogg` beziehungsweise auf `deDE` `GroupInvite_deDE.ogg` (`Gruppeneinladung.`) ueber die Sound-Registry (`group_invite`, Setting `soundGroupInviteEnabled`, Default an). Ein 5-Sekunden-Ticker wiederholt die Ansage, solange die Einladung live offen ist und die direkt unter dem Einladungs-Schalter angezeigte Unteroption `soundGroupInviteLoopEnabled` (Default an) aktiv ist; ohne sie bleibt es bei der sofortigen Ansage, und ein Ausschalten waehrend einer offenen Einladung beendet die Wiederholung beim naechsten Tick: Blizzards `PARTY_INVITE`-Dialog oder `LFGInvitePopup` ist sichtbar, oder eine Bewerbung aus `C_LFGList.GetApplications()` meldet per `C_LFGList.GetApplicationInfo` den Status `invited` ohne `pendingStatus` (dieselbe Pruefung wie Blizzards `LFGListInviteDialog`). Der Ticker startet ohne Vorabpruefung, weil isiLive und Blizzards eigener Handler dasselbe Event in unbestimmter Reihenfolge erhalten; jeder Tick prueft den Live-Zustand vor dem Abspielen und stoppt bei beantworteter oder abgelaufener Einladung, deaktiviertem Setting oder Raid. `PARTY_INVITE_CANCEL` stoppt den Ticker sofort, sofern keine LFG-Einladung offen ist. Secret-Value-Status und fehlende APIs gelten als nicht offen. Damit die LFG-Einladung auch bei versteckter Main-UI und im Kampf ankommt, laesst das Event-Gate ueber `shouldAllowWhenHidden` und `shouldAllowInCombat` ausschliesslich `LFG_LIST_APPLICATION_STATUS_UPDATED` mit Klartext-Status `invited` oder `inviteaccepted` durch; alle anderen Status bleiben gesperrt. Fuer diese beiden Status laufen bei versteckter Main-UI oder im Kampf nur die Ansage, die LFGDetect-Dungeon-Erkennung und die Statuszeile (Regel 213); die uebrige Queue-Verarbeitung laeuft weiterhin nur bei sichtbarer Main-UI ausserhalb des Kampfs (Regel 61 bleibt unberuehrt).
- Ersetzte Festlegung (2026-11-02): "Eine eingehende Gruppeneinladung ist leicht zu verpassen, wenn das Spiel im Hintergrund laeuft oder der Spieler gerade kaempft. isiLive registriert `PARTY_INVITE_REQUEST` und `PARTY_INVITE_CANCEL` statisch (kampf- und sichtbarkeitsunabhaengig) und reagiert zusaetzlich auf `LFG_LIST_APPLICATION_STATUS_UPDATED` mit dem Status `invited`. Bei einer Einladung spielt ausserhalb des Raids sofort `GroupInvite.wav` beziehungsweise auf `deDE` `GroupInvite_deDE.ogg` (`Gruppeneinladung.`) ueber die Sound-Registry (`group_invite`, Setting `soundGroupInviteEnabled`, Default an). Ein 5-Sekunden-Ticker wiederholt die Ansage, solange die Einladung live offen ist und die direkt unter dem Einladungs-Schalter angezeigte Unteroption `soundGroupInviteLoopEnabled` (Default an) aktiv ist; ohne sie bleibt es bei der sofortigen Ansage, und ein Ausschalten waehrend einer offenen Einladung beendet die Wiederholung beim naechsten Tick: Blizzards `PARTY_INVITE`-Dialog oder `LFGInvitePopup` ist sichtbar, oder eine Bewerbung aus `C_LFGList.GetApplications()` meldet per `C_LFGList.GetApplicationInfo` den Status `invited` ohne `pendingStatus` (dieselbe Pruefung wie Blizzards `LFGListInviteDialog`). Der Ticker startet ohne Vorabpruefung, weil isiLive und Blizzards eigener Handler dasselbe Event in unbestimmter Reihenfolge erhalten; jeder Tick prueft den Live-Zustand vor dem Abspielen und stoppt bei beantworteter oder abgelaufener Einladung, deaktiviertem Setting oder Raid. `PARTY_INVITE_CANCEL` stoppt den Ticker sofort, sofern keine LFG-Einladung offen ist. Secret-Value-Status und fehlende APIs gelten als nicht offen. Damit die LFG-Einladung auch bei versteckter Main-UI und im Kampf ankommt, laesst das Event-Gate ueber `shouldAllowWhenHidden` und `shouldAllowInCombat` ausschliesslich `LFG_LIST_APPLICATION_STATUS_UPDATED` mit Klartext-Status `invited` oder `inviteaccepted` durch; alle anderen Status bleiben gesperrt. Fuer diese beiden Status laufen bei versteckter Main-UI oder im Kampf nur die Ansage, die LFGDetect-Dungeon-Erkennung und die Statuszeile (Regel 213); die uebrige Queue-Verarbeitung laeuft weiterhin nur bei sichtbarer Main-UI ausserhalb des Kampfs (Regel 61 bleibt unberuehrt)." — die englischen Sprachansagen liegen jetzt als Ogg-Vorbis-Dateien vor, und die Sprache der Ansage folgt der Addon-Sprache statt der Client-Locale.
- Ersetzte Festlegung (Benutzerfreigabe, 2026-10-25): "Damit die LFG-Einladung auch bei versteckter Main-UI und im Kampf ankommt, laesst das Event-Gate ueber `shouldAllowWhenHidden` und `shouldAllowInCombat` ausschliesslich `LFG_LIST_APPLICATION_STATUS_UPDATED` mit Klartext-Status `invited` durch; alle anderen Status bleiben gesperrt, und die LFGDetect-/Queue-Verarbeitung laeuft fuer solche Events weiterhin nur bei sichtbarer Main-UI ausserhalb des Kampfs (Regel 61 bleibt unberuehrt)." Ein im Kampf angenommener LFG-Invite ging dadurch komplett verloren (keine Notice, kein Ziel-Dungeon, kein Highlight); Regel 213 oeffnet das Gate fuer `inviteaccepted` und fuehrt beide Status in die Dungeon-Erkennung.
- Ersetzte Festlegung (Benutzerfreigabe, 2026-10-20): "Eine eingehende Gruppeneinladung ist leicht zu verpassen, wenn das Spiel im Hintergrund laeuft oder der Spieler gerade kaempft. isiLive registriert `PARTY_INVITE_REQUEST` und `PARTY_INVITE_CANCEL` statisch (kampf- und sichtbarkeitsunabhaengig) und reagiert zusaetzlich auf `LFG_LIST_APPLICATION_STATUS_UPDATED` mit dem Status `invited`. Bei einer Einladung spielt ausserhalb des Raids sofort `GroupInvite.wav` beziehungsweise auf `deDE` `GroupInvite_deDE.wav` (`Gruppeneinladung aktiv`) ueber die Sound-Registry (`group_invite`, Setting `soundGroupInviteEnabled`, Default an). Ein 5-Sekunden-Ticker wiederholt die Ansage, solange die Einladung live offen ist und die direkt unter dem Einladungs-Schalter angezeigte Unteroption `soundGroupInviteLoopEnabled` (Default an) aktiv ist; ohne sie bleibt es bei der sofortigen Ansage, und ein Ausschalten waehrend einer offenen Einladung beendet die Wiederholung beim naechsten Tick: Blizzards `PARTY_INVITE`-Dialog oder `LFGInvitePopup` ist sichtbar, oder eine Bewerbung aus `C_LFGList.GetApplications()` meldet per `C_LFGList.GetApplicationInfo` den Status `invited` ohne `pendingStatus` (dieselbe Pruefung wie Blizzards `LFGListInviteDialog`). Der Ticker startet ohne Vorabpruefung, weil isiLive und Blizzards eigener Handler dasselbe Event in unbestimmter Reihenfolge erhalten; jeder Tick prueft den Live-Zustand vor dem Abspielen und stoppt bei beantworteter oder abgelaufener Einladung, deaktiviertem Setting oder Raid. `PARTY_INVITE_CANCEL` stoppt den Ticker sofort, sofern keine LFG-Einladung offen ist. Secret-Value-Status und fehlende APIs gelten als nicht offen. Damit die LFG-Einladung auch bei versteckter Main-UI und im Kampf ankommt, laesst das Event-Gate ueber `shouldAllowWhenHidden` und `shouldAllowInCombat` ausschliesslich `LFG_LIST_APPLICATION_STATUS_UPDATED` mit Klartext-Status `invited` durch; alle anderen Status bleiben gesperrt, und die LFGDetect-/Queue-Verarbeitung laeuft fuer solche Events weiterhin nur bei sichtbarer Main-UI ausserhalb des Kampfs (Regel 61 bleibt unberuehrt).". Die bestaetigte deutsche Gesamthoerprobe ersetzt Dateiformat, Stimme und genannte Kurztexte; Event-Gates und englische Ansagen bleiben bestehen.
- Erforderliche Tests:
  - SoundUtils approved German Ogg package stays compact and single-announcement length
  - Group invite plays the voice alert and repeats it every 5 seconds while the invite dialog is open
  - Group invite loop stops immediately when the invite is declined
  - Group invite from the group finder plays the voice alert while the main frame is hidden
  - Group invite keeps the visible LFG queue pipeline unchanged
  - Group invite alert stays silent when disabled or in raid mode
  - Group invite loop fails closed on secret LFG application data
  - Group invite repeat follows its own setting like the summon repeat
  - Settings group-invite repeat sits directly below the group-invite alert and persists
  - ConfigBuilders hidden gate keeps LFG status blocked
  - SoundUtils group invite Ogg assets stay short

### RULE-RAID-KLANGHINWEISE-UND-GRUPPENENTFERNUNG
- Regelnummer: 144
- Status: aktiv
- Zusammenfassung: Der Raid-Hard-off aus Regel 11 und Regel 109 bleibt der Standard. Die Settings-Sektion `Raid` (eigener Navigations-Tab direkt nach `Sounds`) bietet drei standardmaessig ausgeschaltete Opt-ins, die den Hard-off jeweils fuer genau einen Klanghinweis aufheben: `raidIncomingSummonSoundEnabled` fuer den Beschwoerungs-Hinweis samt 5-Sekunden-Wiederholung, `raidPetStuckSoundEnabled` fuer die Pet-Stuck-Sprachansage und `raidLeaderTransferSoundEnabled` fuer den Leiterwechsel-Ton. Der eigene Sound-Schalter des Hinweises (`soundPortalAvailableEnabled`, `soundIncomingSummonLoopEnabled`, `soundPetStuckEnabled`, `soundLeadEnabled`) gilt im Raid weiter. Damit die Hinweise im Raid ankommen, bleiben `CONFIRM_SUMMON`, `INCOMING_SUMMON_CHANGED`, `UI_ERROR_MESSAGE`, `PARTY_LEADER_CHANGED` und `CHAT_MSG_SYSTEM` neben den Aufweck-Events `GROUP_ROSTER_UPDATE` und `PLAYER_ENTERING_WORLD` auch bei aktiver Raid-Event-Unterdrueckung registriert; sie feuern selten, und jeder Handler prueft seine Einstellung, bevor er etwas abspielt. `PARTY_LEADER_CHANGED` passiert das Event-Gate bei versteckter Main-UI und im Kampf nur im Raid mit aktivem Leiterwechsel-Opt-in und erreicht dort ausschliesslich den LeaderWatch, nie die M+-Zielpipeline in LFGDetect; ausserhalb des Raids bleiben die bisherigen Gates unveraendert. Der LeaderWatch sperrt den Ton im Raid ohne Opt-in auch auf dem `GROUP_ROSTER_UPDATE`-Pfad und fuehrt den Leiterstatus dabei still nach. Unabhaengig vom Raid meldet der Client die Entfernung aus der Gruppe nur als lokalisierte Systemnachricht `ERR_UNINVITE_YOU`; isiLive registriert dafuer `CHAT_MSG_SYSTEM` statisch (kampf- und sichtbarkeitsunabhaengig), vergleicht den Text ausschliesslich mit der Client-Konstante und spielt bei Treffer `GroupRemoved.ogg` (`You have been removed from the group!`) beziehungsweise auf `deDE` `GroupRemoved_deDE.ogg` (`Aus der Gruppe entfernt.`) ueber die Sound-Registry (`group_removed`, Setting `soundGroupRemovedEnabled`, Default an), in Gruppe und Raid gleichermassen. Secret-Value-Nachrichten, eine fehlende Client-Konstante und andere Systemnachrichten bleiben stumm.
- Ersetzte Festlegung (2026-11-02): "Der Raid-Hard-off aus Regel 11 und Regel 109 bleibt der Standard. Die Settings-Sektion `Raid` (eigener Navigations-Tab direkt nach `Sounds`) bietet drei standardmaessig ausgeschaltete Opt-ins, die den Hard-off jeweils fuer genau einen Klanghinweis aufheben: `raidIncomingSummonSoundEnabled` fuer den Beschwoerungs-Hinweis samt 5-Sekunden-Wiederholung, `raidPetStuckSoundEnabled` fuer die Pet-Stuck-Sprachansage und `raidLeaderTransferSoundEnabled` fuer den Leiterwechsel-Ton. Der eigene Sound-Schalter des Hinweises (`soundPortalAvailableEnabled`, `soundIncomingSummonLoopEnabled`, `soundPetStuckEnabled`, `soundLeadEnabled`) gilt im Raid weiter. Damit die Hinweise im Raid ankommen, bleiben `CONFIRM_SUMMON`, `INCOMING_SUMMON_CHANGED`, `UI_ERROR_MESSAGE`, `PARTY_LEADER_CHANGED` und `CHAT_MSG_SYSTEM` neben den Aufweck-Events `GROUP_ROSTER_UPDATE` und `PLAYER_ENTERING_WORLD` auch bei aktiver Raid-Event-Unterdrueckung registriert; sie feuern selten, und jeder Handler prueft seine Einstellung, bevor er etwas abspielt. `PARTY_LEADER_CHANGED` passiert das Event-Gate bei versteckter Main-UI und im Kampf nur im Raid mit aktivem Leiterwechsel-Opt-in und erreicht dort ausschliesslich den LeaderWatch, nie die M+-Zielpipeline in LFGDetect; ausserhalb des Raids bleiben die bisherigen Gates unveraendert. Der LeaderWatch sperrt den Ton im Raid ohne Opt-in auch auf dem `GROUP_ROSTER_UPDATE`-Pfad und fuehrt den Leiterstatus dabei still nach. Unabhaengig vom Raid meldet der Client die Entfernung aus der Gruppe nur als lokalisierte Systemnachricht `ERR_UNINVITE_YOU`; isiLive registriert dafuer `CHAT_MSG_SYSTEM` statisch (kampf- und sichtbarkeitsunabhaengig), vergleicht den Text ausschliesslich mit der Client-Konstante und spielt bei Treffer `GroupRemoved.wav` (`You have been removed from the group!`) beziehungsweise auf `deDE` `GroupRemoved_deDE.ogg` (`Aus der Gruppe entfernt.`) ueber die Sound-Registry (`group_removed`, Setting `soundGroupRemovedEnabled`, Default an), in Gruppe und Raid gleichermassen. Secret-Value-Nachrichten, eine fehlende Client-Konstante und andere Systemnachrichten bleiben stumm." — die englischen Sprachansagen liegen jetzt als Ogg-Vorbis-Dateien vor, und die Sprache der Ansage folgt der Addon-Sprache statt der Client-Locale.
- Ersetzte Festlegung (Benutzerfreigabe, 2026-10-20): "Der Raid-Hard-off aus Regel 11 und Regel 109 bleibt der Standard. Die Settings-Sektion `Raid` (eigener Navigations-Tab direkt nach `Sounds`) bietet drei standardmaessig ausgeschaltete Opt-ins, die den Hard-off jeweils fuer genau einen Klanghinweis aufheben: `raidIncomingSummonSoundEnabled` fuer den Beschwoerungs-Hinweis samt 5-Sekunden-Wiederholung, `raidPetStuckSoundEnabled` fuer die Pet-Stuck-Sprachansage und `raidLeaderTransferSoundEnabled` fuer den Leiterwechsel-Ton. Der eigene Sound-Schalter des Hinweises (`soundPortalAvailableEnabled`, `soundIncomingSummonLoopEnabled`, `soundPetStuckEnabled`, `soundLeadEnabled`) gilt im Raid weiter. Damit die Hinweise im Raid ankommen, bleiben `CONFIRM_SUMMON`, `INCOMING_SUMMON_CHANGED`, `UI_ERROR_MESSAGE`, `PARTY_LEADER_CHANGED` und `CHAT_MSG_SYSTEM` neben den Aufweck-Events `GROUP_ROSTER_UPDATE` und `PLAYER_ENTERING_WORLD` auch bei aktiver Raid-Event-Unterdrueckung registriert; sie feuern selten, und jeder Handler prueft seine Einstellung, bevor er etwas abspielt. `PARTY_LEADER_CHANGED` passiert das Event-Gate bei versteckter Main-UI und im Kampf nur im Raid mit aktivem Leiterwechsel-Opt-in und erreicht dort ausschliesslich den LeaderWatch, nie die M+-Zielpipeline in LFGDetect; ausserhalb des Raids bleiben die bisherigen Gates unveraendert. Der LeaderWatch sperrt den Ton im Raid ohne Opt-in auch auf dem `GROUP_ROSTER_UPDATE`-Pfad und fuehrt den Leiterstatus dabei still nach. Unabhaengig vom Raid meldet der Client die Entfernung aus der Gruppe nur als lokalisierte Systemnachricht `ERR_UNINVITE_YOU`; isiLive registriert dafuer `CHAT_MSG_SYSTEM` statisch (kampf- und sichtbarkeitsunabhaengig), vergleicht den Text ausschliesslich mit der Client-Konstante und spielt bei Treffer `GroupRemoved.wav` (`You have been removed from the group!`) beziehungsweise auf `deDE` `GroupRemoved_deDE.wav` (`Ihr wurdet aus der Gruppe entfernt!`) ueber die Sound-Registry (`group_removed`, Setting `soundGroupRemovedEnabled`, Default an), in Gruppe und Raid gleichermassen. Secret-Value-Nachrichten, eine fehlende Client-Konstante und andere Systemnachrichten bleiben stumm.". Die bestaetigte deutsche Gesamthoerprobe ersetzt Dateiformat, Stimme und genannte Kurztexte; Event-Gates und englische Ansagen bleiben bestehen.
- Erforderliche Tests:
  - SoundUtils approved German Ogg package stays compact and single-announcement length
  - Removed-from-group voice alert plays in parties and raids
  - Removed-from-group alert fails closed on secret or missing message text
  - Raid keeps the incoming-summon alert off unless it is opted in
  - Raid keeps the pet-stuck alert off unless it is opted in
  - Raid lead-transfer alert reaches the leader watch through the hidden gate only when opted in
  - Raid suppression keeps the raid sound events registered
  - Settings raid section offers default-off sound opt-ins that persist
  - SoundUtils group removed Ogg assets stay short

### RULE-MPLUS-KILLTRACKER-FORCES-PACE
- Regelnummer: 145
- Status: aktiv
- Zusammenfassung: Der M+-Killtracker zeigt, ob die Gruppe fuer den naechsten Boss genug Enemy Forces hat, gemessen an den eigenen bisherigen Runs. Datenquelle sind ausschliesslich die Szenario-Kriterien, die `KillTrack` liest (`C_ScenarioInfo.GetScenarioStepInfo().numCriteria`, `C_ScenarioInfo.GetCriteriaInfo(i)`); jedes gelesene Feld laeuft durch `Validators.IsSecretValue`, und das neue Modul `game/isiLive_forces_pace.lua` (`ForcesPace`) erhaelt nur bereits gepruefte Snapshots und ruft selbst keine Szenario-API auf. Gewichtete Kriterien (`isWeightedProgress == true`) sind Fortschrittsbalken, jedes nicht gewichtete Kriterium ist ein Boss, `completed == true` heisst tot, und der Kriterienindex ist die stabile Boss-Identitaet je Dungeon. Auswahl des Enemy-Forces-Kriteriums: Ist bei vollstaendig lesbarem Schritt genau ein gewichtetes Kriterium vorhanden, ist es Enemy Forces und seine `criteriaID` wird gesperrt; danach gewinnt das Kriterium mit der gesperrten ID, sodass ein zusaetzlicher Boss-Fortschrittsbalken Prozent und Total nicht uebernimmt. Ohne passende Sperre gewinnt bei vollstaendig lesbarem Schritt das gewichtete Kriterium mit dem groessten lesbaren `totalQuantity` (bei Gleichstand der kleinste Index); ist ein Kriterium nicht klassifizierbar und greift keine Sperre, bleibt die Forces-Lesung unaufgeloest und der letzte verifizierte Stand bleibt stehen (Regel 60 bleibt unveraendert). Die Sperre wird bei `CHALLENGE_MODE_START`, `CHALLENGE_MODE_RESET` und `CHALLENGE_MODE_COMPLETED` geloescht. Ein Enemy-Forces-Kriterium mit `completed == true` gilt als 100 %, weil das Spiel den Wert danach nicht mehr aktualisiert. Lernen: `CHALLENGE_MODE_START` beginnt einen neuen Run. Die erste aufgeloeste Bossliste mit mindestens einem Boss markiert bereits tote Bosse als gesehen; ist dabei ein Boss schon tot, wird der Run nicht gelernt, zeigt aber ein Ziel, sobald eine Route dieselben toten Bosse zuerst nennt. Ein Run, der ohne `CHALLENGE_MODE_START` in dieser Sitzung aufgenommen wurde (Reload, spaeter Start, anderer Dungeon), wird nie gelernt. Bei jedem Refresh werden neu tote Bosse in Kriterienindex-Reihenfolge an die Killreihenfolge angehaengt, jeweils mit dem verifizierten Forces-Prozent desselben Lesevorgangs auf eine Nachkommastelle gerundet; ohne verifizierten Prozentwert oder bei secret, unlesbarem oder nicht-booleschem `completed` eines Bosses entsteht kein Killeintrag. Die Bossanzahl wird waehrend des Runs erfasst, weil das Szenario bei `CHALLENGE_MODE_COMPLETED` bereits abgebaut sein kann. Bei `CHALLENGE_MODE_COMPLETED` liest `KillTrack` ein letztes Mal und ruft dann `ForcesPace.CommitRun` auf: gelernt wird nur, wenn der Run ab Start verfolgt wurde, kein Boss vorab tot war, die Killreihenfolge genau so lang wie die erfasste Bossanzahl (> 0) ist und jede Position einen Prozentwert hat. Routenschluessel ist die Killreihenfolge der Kriterienindizes mit `-` verbunden, der Lean-Score die Summe der Kill-Prozente. Eine Route wird gespeichert, wenn sie fehlt, beschaedigt ist oder der neue Score kleiner ist; `runs` steigt bei jedem gelernten Run, `tankRuns` zaehlt davon die Runs, in denen der Spieler Tank war, `lastSeen` kommt aus `time()`. Die Rolle liest `ForcesPace` im laufenden Run aus `UnitGroupRolesAssigned("player")` (ueber `rawget`, `pcall` und `IsSecretValue` geschuetzt), weil sie beim Abschluss schon weg sein kann; nur `TANK`, `HEALER` und `DAMAGER` gelten als gelesen, sonst folgt der Versuch beim naechsten Snapshot, und ein Run ohne lesbare Rolle zaehlt nicht als Tank-Run. `CHALLENGE_MODE_RESET` verwirft den Run. Speicher: `IsiLiveDB.forcesPace[seasonID][mapID].routes[routeKey] = { order, checkpoints, leanScore, runs, tankRuns, lastSeen }`; `tankRuns` fehlt bei aelteren Routen und macht sie nicht ungueltig, im Schema als Tabelle mit Default `{}` und einer Obergrenze von 20 Season-Eintraegen; je Dungeon bleiben hoechstens 24 Routen, beim Ueberlauf faellt zuerst eine beschaedigte, sonst die am laengsten nicht gesehene Route. `seasonID` kommt aus `SeasonData.GetActiveSeasonID()`; ohne aufgeloeste Season wird weder gelernt noch angezeigt. Jede gespeicherte Route wird beim Lesen geprueft (Tabelle, 1 bis 32 eindeutige positive ganzzahlige Indizes, gleich viele Checkpoints als Zahlen von 0 bis 100, Schluessel gleich der Reihenfolge, numerischer Lean-Score); ungueltige Eintraege werden ignoriert, und ein beschaedigter Speicherpfad liest sich als keine Daten und wird beim naechsten Lernen neu angelegt. Anzeige: Kandidaten sind die gueltigen Routen der aktuellen Season und Map mit der vollen Bossanzahl. Hat mindestens eine passende gelernte Route `tankRuns > 0` und ist der Spieler aktuell Tank (bei maskiertem Rollenwert gilt die Rolle dieses Runs), zaehlen nur solche Routen, sonst alle passenden gelernten Routen; die Startwerte sind davon nicht betroffen. Ist die Killreihenfolge bekannt, beginnt die Reihenfolge der Route mit ihr (Praefix); ist sie unbekannt (Reload mitten im Run, Boss bei Start schon tot, Kill ohne Forces-Lesung), muss die Route dieselben toten Bosse zuerst nennen. Solche Runs zeigen ein Ziel, werden aber weiterhin nie gelernt. Das Ziel ist das Minimum der Checkpoints der Kandidaten an Position Kills + 1. Passt keine gelernte Route, antworten die mitgelieferten Startwerte aus `data/isiLive_forces_seed.lua` (`addonTable.ForcesSeed[seasonID][mapID].routes`, gleiche Form und gleiche Pruefung wie gespeicherte Routen, nur aus eigenen gemessenen Runs; fuer King's Rest (249) gibt es keine). Der letzte Abschnitt zielt immer auf 100 %, auch nachdem alle Bosse tot sind, solange die Forces offen sind, und auch ohne gespeicherte Route; der gespeicherte letzte Checkpoint wird dafuer nicht benutzt. `ForcesPace.GetLaterTargets(mapID)` beziehungsweise `KillTrack.GetData().paceLaterTargets` liefert die Ziele nach dem naechsten Abschnitt aus der passenden Route mit dem kleinsten Lean-Score, aufsteigend und unter 100. Ohne Ziel, bei ausgeschaltetem Setting oder ohne aktiven Run verhaelt sich der Balken wie bisher. Sonst zeigt der Balken einen 2 Pixel breiten und 10 Pixel hohen Strich in `MPLUS_TIMELINE_TICK` an der Zielposition sowie bis zu 4 gedimmte Striche (Alpha 0,45, `killTrackLaterTicks`) fuer die spaeteren Abschnitte, nie einen Strich bei 100; bei vollstaendigen Forces (Prozent >= 100) entfallen Strich und Abweichung. Das Pull-Textfeld zeigt ausserhalb eines sichtbaren Pulls die Abweichung aktueller Prozentwert minus Ziel, vor der Vorzeichenentscheidung auf eine Nachkommastelle gerundet und mit dem Dezimaltrennzeichen der isiLive-Sprache: `+x,x%` in `GREEN_HINT_TEXT` bei Vorsprung, `-x,x%` in `TEXT_ALERT_DANGER` bei Rueckstand und `0,0%` ohne Vorzeichen in `GREEN_HINT_TEXT`, wenn die gerundete Abweichung 0 ist. Der laufende Pull-Text aus Regel 127 hat Vorrang, der Strich bleibt dabei sichtbar; er ist `LIGHT_BLUE_LEVEL_TEXT` und wechselt auf `GREEN_HINT_TEXT`, sobald der Prozentwert das naechste Ziel erreicht. Die Demo zeigt einen Beispiel-Strich und einen gedimmten Strich (`paceLaterTargets = { 72.4 }`). Setting: `forcesPaceEnabled` in der Display-Sektion direkt nach dem Zeitwege-Navigator, Muster A (Lesen `db.forcesPaceEnabled ~= false`, Schreiben `db.forcesPaceEnabled = checked`, Schema-Default an), wirkt sofort ueber eine Aktualisierung der Killtracker-Zeile und wird von `Restore display defaults` zurueckgesetzt; es schaltet nur die Anzeige, gelernt wird weiter. Label und Beschreibung liegen uebersetzt in allen acht Sprachdateien. Links neben dem TTK-Text steht in der Zeile unter dem Balken im selben 10-Punkt-Stil `FORCES_SECTION_MISSING_FMT` (`Benoetigt noch x,xx% in diesem Abschnitt`) mit den noch fehlenden Prozenten bis zum naechsten Ziel; der Text bleibt auch im Pull sichtbar und ist leer, sobald das Ziel erreicht ist, ohne Ziel und bei ausgeschaltetem Setting.
- Erforderliche Tests:
  - ForcesPace never learns a later forces value for a kill observed without a checkpoint
  - ForcesPace records boss kill order and forces percent at each kill
  - ForcesPace commits only a complete run tracked from the start
  - ForcesPace keeps the leaner run per route and counts every run
  - ForcesPace counts tanked runs per route, also when the role is gone at completion
  - ForcesPace reads the tank role until it is readable and never counts a secret role
  - ForcesPace keeps old routes learnable without a tank counter
  - ForcesPace uses only fitting tank routes while the player is a tank
  - ForcesPace tank preference leaves the start values alone
  - ForcesPace discards the run on CHALLENGE_MODE_RESET
  - ForcesPace paces but never learns a run already in progress when tracking began
  - ForcesPace neither learns nor shows a target when the season is unresolved
  - ForcesPace bounds the stored routes per dungeon by evicting the least recently seen
  - ForcesPace target is the minimum next checkpoint across routes matching the kill prefix
  - ForcesPace start values answer until a learned route fits and every shipped route is valid
  - ForcesPace later targets come from the leanest fitting route, ascending and below 100
  - ForcesPace ignores corrupt persisted routes without failing
  - ForcesPace secret or unreadable boss criteria never create a kill entry
  - KillTrack keeps enemy forces when a boss fight adds its own weighted bar
  - KillTrack picks the weighted criterion with the largest total when no forces ID is locked
  - KillTrack reads completed enemy forces as 100 percent
  - UpdateKillTrackRow places the pace tick at the learned target and shows the signed delta
  - UpdateKillTrackRow keeps the live pull text ahead of the pace delta
  - UpdateKillTrackRow hides the pace tick and delta when disabled or without a target
  - UpdateKillTrackRow keeps the pull text blue below the section and hides the 100 percent tick
  - UpdateKillTrackRow draws dimmed ticks for the later sections
  - UpdateKillTrackRow shows the forces missing for the next section, also during a pull
  - CreateKillTrackRow creates a hidden cool pace tick inside the bar
  - Settings forces-pace toggle is default-on, persists and refreshes the kill row
  - Settings panel hides disabled legacy display and behavior controls

### RULE-CD-TRACKER-AURA-BUENDELUNG
- Regelnummer: 146
- Status: aktiv
- Zusammenfassung: Ein Spieler-`UNIT_AURA`, dessen Payload nach `UnitAuraUpdateRequiresCdScan` einen Sated-Rescan verlangt, und ein `SPELL_UPDATE_CHARGES` rufen `updateCdTracker` nicht synchron auf. Beide setzen denselben ausstehenden CD-Tracker-Durchlauf, der genau einmal per `C_Timer.After(0.1, ...)` geplant wird; weitere Ausloeser im selben Fenster planen keinen zweiten Timer. Hat mindestens ein Spieler-`UNIT_AURA` zum Fenster beigetragen, laeuft der Durchlauf mit `playLustSoundOnStart = true` und aktualisiert vorher die Bloodlust-Button-Warnung ueber `handleBloodlustButtonWarningEvent("UNIT_AURA", "player")`; sonst laeuft er ohne Optionen. Der Durchlauf prueft den Raid-Hard-off beim Ausfuehren erneut und bricht im Raid ohne CD-Tracker-Aufruf ab. Ohne `C_Timer.After` laeuft der Durchlauf sofort. Innerhalb eines `UpdateCdTracker`-Durchlaufs (einschliesslich reentranter Aufrufe aus dem dabei ausgeloesten Roster-Render) wird der Combat-Utility-Kontext und damit das Laufzeitprofil hoechstens einmal aufgeloest; das Ergebnis lebt nur, solange der Durchlauf laeuft, und wird nie ueber Events hinweg wiederverwendet. `MplusTimer.IsRunning()` liefert den Laufzustand des Key-Timers ohne `GetWorldElapsedTime`-Abfrage und ohne Snapshot-Tabelle und beruecksichtigt gesetzte Demo-Daten.
- Erforderliche Tests:
  - Mplus stress: 1000 hidden player aura updates coalesce into one CD pass
  - Mplus stress: player aura updates outside a running key resolve the runtime profile once
  - Mplus stress: 20000 cooldown events coalesce without full roster renders
  - UNIT_AURA refreshes cd tracker only for player unit outside raid
  - UNIT_AURA bails out in raid mode even for player unit
  - mplus_timer: IsRunning follows the key lifecycle without sampling the elapsed time
  - mplus_timer: IsRunning answers from demo data while a demo snapshot is set

### RULE-KICK-SYNC-NUR-KICKSPALTE
- Regelnummer: 147
- Status: aktiv
- Zusammenfassung: `ApplyKnownKeyToRosterEntry` liefert zwei Werte: ob irgendein Sync-Feld des Roster-Eintrags geaendert wurde und ob davon ein Nicht-Kick-Feld (Key, Stats, DPS, Location) betroffen ist. Der `CHAT_MSG_ADDON`-Handler fuehrt den vollstaendigen Refresh (`updateStatusLine`, `updateMPlusTeleportButton`, `saveReloadRosterMirror`, `updateUI`) genau dann aus, wenn die Nachricht ein Target aktualisiert, ein Roster-Eintrag neu als isiLive-Nutzer markiert wird, ein Nicht-Kick-Feld geaendert wurde oder der Nicht-Kick-Wert fehlt. Aendern sich ausschliesslich Kick-Felder (eingehendes `kickUpdated` oder Kick-Backfill), ruft der Handler nur `refreshKickColumn` auf; meldet dieser nicht `true`, faellt der Handler auf den vollstaendigen Refresh zurueck. Die Kicks-Spalte fuellt dabei nur Kick-Felder nach (`ApplyKnownKickToRosterEntry`). Ein KICK-Paket, dessen Absender dem lokalen Spieler entspricht, gilt als gueltig, schreibt aber keinen Kick-Zustand und meldet kein `kickUpdated`. Die Sendeseite aus Regel 50 (Kick-Sync spaetestens einmal pro Sekunde) bleibt unveraendert.
- Erforderliche Tests:
  - Mplus stress: peer kick cooldown packets refresh only the kick column
  - Sync ProcessAddonMessage reports kick updates when remaining cooldown changes
  - Event handlers process addon sync messages and refresh changed roster
  - Event handlers pre-render UI for hidden addon sync updates
  - Architecture kick tracker uses lightweight kick-column refresh hooks

### RULE-MOB-NAMEPLATE-POOL-UND-SWEEP-MEMO
- Regelnummer: 148
- Status: aktiv
- Zusammenfassung: `NAME_PLATE_UNIT_REMOVED` und `HideAll` entfernen das Overlay der Unit aus der aktiven Overlay-Tabelle, verstecken es und legen es in einen Pool; `CreateOrGetFrame` nimmt ein gepooltes Overlay, bevor es `CreateFrame` aufruft. Die aktive Overlay-Tabelle enthaelt nur aktive Units, und zwei aktive Units teilen nie ein Overlay. `RefreshAll` und `RefreshActive` loesen pro Durchlauf Challenge-Status, Forces-DB (`SeasonData.GetMatchingForcesData`), aktive Challenge-Map und KillTrack-Rest-Prozent hoechstens einmal auf; Einzel-Updates ueber `NAME_PLATE_UNIT_ADDED` lesen immer live und schliessen ein offenes Durchlauf-Memo. Die Forces-DB-Pruefung laeuft erst nach `IsEligibleUnit`. `ApplyPosition` setzt Parent, Strata, Level und Ankerpunkte nur, wenn sich das aufgeloeste Ankerziel oder die Darstellungsversion (erhoeht durch `SetAppearance`) gegenueber der letzten Verankerung geaendert hat, nach `NAME_PLATE_UNIT_ADDED` oder wenn die Settings-Vorschau es erzwingt.
- Erforderliche Tests:
  - R5 regression: visible integrated pull stays within work and lifecycle budgets
  - R5 regression: hidden integrated pull stays within work and lifecycle budgets
  - MobNameplate reuses overlay frames across nameplate add/remove churn
  - MobNameplate sweeps re-anchor only when the anchor or appearance changes
  - MobNameplate resolves the season forces DB once per sweep, not per unit token
  - MobNameplate NAME_PLATE_UNIT_REMOVED OnEvent hides frame and clears pool entry
  - MobNameplate hides MDT and API mob percentages when the active season has no matching Forces DB
  - MobNameplate ApplyPosition anchors to the Platynator display health widget when available
  - MobNameplate ApplyPreview uses the runtime text, size and healthbar anchor path

### RULE-PARTY-UNIT-EVENTS-GEFILTERT
- Regelnummer: 149
- Status: aktiv
- Zusammenfassung: `UNIT_AURA` und `UNIT_HEALTH` tragen im Event-Registry die Unit-Liste `player`, `party1`, `party2`, `party3`, `party4`. Weil `RegisterUnitEvent` hoechstens zwei Units je Frame annimmt und ein erneuter Aufruf den Filter ersetzt, registriert der Dispatcher-Frame `player`/`party1`, ein erster Hilfs-Frame `party2`/`party3` und ein zweiter Hilfs-Frame `party4`; die Hilfs-Frames reichen jedes Event mit unveraenderten Argumenten an das `OnEvent`-Skript des Dispatcher-Frames weiter, sodass derselbe Gate- und Dispatch-Pfad gilt. Ist ein Hilfs-Frame nicht erzeugbar, wird das Event ungefiltert am Dispatcher-Frame registriert. Der Raid-Hard-off aus Regel 109 meldet diese Events auch an den Hilfs-Frames ab; die verzoegerte Wiederherstellung registriert sie wieder geteilt und verwendet dieselben Hilfs-Frames. Das Event-Gate liest `InCombatLockdown` nur fuer Events ohne Kampf-Freigabe und die Sichtbarkeit nur fuer Events ohne Hidden-Freigabe; das Ergebnis des Gates bleibt dabei unveraendert. `DeathWatch.HandleUnitHealth` kehrt fuer eine beobachtete Unit ohne Abfrage von Setting, Existenz, Verbindung und GUID zurueck, wenn kein Tod gespeichert ist und `UnitIsDeadOrGhost` lesbar `false` liefert; tote, unlesbare oder bereits gespeicherte Faelle laufen durch die volle Auswertung. Die PI-Erkennung vergleicht die bereits als Klartext gelesene Spell-ID direkt.
- Erforderliche Tests:
  - Party aura and health events are unit-filtered across the dispatcher and auxiliary frames
  - Raid suppression unregisters dispatcher events but keeps the wake-up events
  - Raid suppression restores every event when the raid ends
  - Raid suppression survives a raid-party-raid cycle inside one frame
  - DeathWatch health ticks of living units skip the unit reads while nobody is dead
  - DeathWatch fires again after revive and renewed death
  - Mplus stress: 30000 irrelevant combat events avoid CD scans and announces

### RULE-KILLTRACK-TICKER-NUR-BEI-AENDERUNG
- Regelnummer: 150
- Status: aktiv
- Zusammenfassung: Der Killtracker-Refresh-Ticker liest bei jedem Tick die Live-Scenario-Daten (Regel 60) und ruft `NotifyUpdate` nur auf, wenn sich gegenueber dem zuletzt gemeldeten Zustand `active`, `percent`, `rawCount`, `total`, `mapID`, die Pull-Anzeige, der angezeigte Pull-Prozentwert oder `ForcesPace.GetRunRevision()` geaendert hat; jedes `NotifyUpdate` merkt sich den gemeldeten Zustand. Ereignisgetriebene Benachrichtigungen (Key-Start, -Ende, -Reset, Kampfbeginn, Kampfende, Scenario-Updates, Demo-Daten) bleiben unbedingt. `ForcesPace` erhoeht seine Run-Revision bei Run-Start, Verwerfen, Commit, neuem oder neu gesaetem Run, geaenderter Bosszahl und jedem neuen Bosskill, nicht aber bei reinen Trash-Forces. KillTrack loest `SeasonData.GetMatchingForcesData` je Run einmal auf, auch bei einem Fehltreffer, und erneut nach einem Wechsel von `SeasonData.ACTIVE_SEASON_ID` sowie bei `CHALLENGE_MODE_START`, `CHALLENGE_MODE_COMPLETED` und `CHALLENGE_MODE_RESET`. Die Kill-Zeile liest die Todeszahl ueber `DeathWatch.GetTotalDeathCount()` (Summe der Todeszusammenfassungen ohne Kopie und Sortierung) und das Keylevel ueber `MplusTimer.GetKeyLevel()`; den Pace-Strich verankert sie nur neu, wenn sich seine Position oder sein Ankerframe aendert.
- Erforderliche Tests:
  - Mplus stress: an idle minute in a key reads forces but repaints nothing unchanged
  - Mplus stress: visible five minute key refreshes forces without full roster renders
  - refresh ticker callback reads live forces and notifies subscribers while state is active
  - ForcesPace run revision moves with boss kills but not with trash forces
  - KillTrack resolves the Forces DB once per run and again after a season switch
  - DeathWatch total death count matches the per-player summaries
  - mplus_timer: GetKeyLevel matches the snapshot key level without sampling the timer
  - UpdateKillTrackRow places the pace tick at the learned target and shows the signed delta

### RULE-ROSTER-RENDER-WIEDERVERWENDUNG
- Regelnummer: 151
- Status: aktiv
- Zusammenfassung: Ausserhalb von Combat-Lockdown setzt der Roster-Render `type1`, `type2`, `macrotext1` und `macrotext2` eines Rollen-Buttons nur, wenn noch nie geschrieben wurde oder eines der beiden Makros vom zuletzt tatsaechlich geschriebenen Wert abweicht; ein im Kampf veraltetes Makro wird dadurch beim naechsten Render ausserhalb des Kampfs neu geschrieben, und die Zielregeln des Rollen-Marker-Makros (Charaktername, `/cleartarget`-Schutz, kein Unit-Token) bleiben unveraendert. `Roster.BuildDisplayData` erzeugt Farb-Markup und Akzentfarbe je Klassenfarbe einmal und baut sie neu, sobald sich ein Farbkanal aendert; eine unbekannte Klasse behaelt das weisse Markup ohne Akzentstreifen. `Roster.BuildOrderedRoster` sortiert mit einem einzigen wiederverwendeten Comparator. `UICommon.ResolveFontPathByKey` liest die feste Schriftliste ohne Kopie. Die Namens-Normalisierung der Stats wird je aufgeloestem Name-Realm-Paar zwischengespeichert, begrenzt auf 200 Eintraege.
- Erforderliche Tests:
  - Roster display builds the class color markup once per class color
  - UICommon.GetFontChoices lists the client fonts plus the bundled Roboto
  - Architecture secure button mutation surface is explicitly audited for combat and key safety

### RULE-ROSTER-RENDER-ERST-BEI-SICHTBARKEIT
- Regelnummer: 152
- Status: aktiv
- Zusammenfassung: Solange die Main-UI ausgeblendet ist, fuehren `RenderRoster`, `RefreshReadyCheckState`, `RefreshKickColumn` und `RefreshKillTrackRow` des Roster-Panels keine Zeilen-, Ready-Check-, Kick- oder Killtracker-Darstellung aus, sondern setzen eine Veraltet-Markierung und markieren den CD-Tracker fuer einen sichtbaren Rescan. Das `OnShow`-Skript des Hauptfensters ruft als Erstes `FlushHiddenRender` auf, das bei gesetzter Markierung und sichtbarem Fenster genau einen vollstaendigen Render mit dem aktuellen Roster ausfuehrt und die Markierung loescht; das gilt fuer jeden Oeffnungsweg, auch fuer Einblendungen mit `skipShowCallbacks` (Queue-Beitritt, Raid-Rueckkehr, LFG-Highlight). Die Datenpfade (Sync, Roster, CD-Tracker, Klanghinweise) laufen bei ausgeblendeter UI unveraendert weiter; die Erlaubnis zum Vor-Rendern aus Regel 28 und der Hidden-Pre-Render aus Regel 93 werden damit als aufgeschobener Render beim Einblenden umgesetzt. `UICommon.ApplyFontPath` ruft `SetFont` nur, wenn `GetFont()` einen anderen Pfad meldet, und `UICommon.SetReadableText` ruft `SetText` nur, wenn `GetText()` einen anderen Text liefert; verglichen wird jeweils mit dem tatsaechlichen Zustand des FontStrings, sodass von anderer Stelle gesetzte Schriften oder Texte weiterhin korrigiert werden, und die Kyrillisch-Regel sowie die Schriftwahl-Vorrangregel bleiben unveraendert.
- Erforderliche Tests:
  - Mplus stress: hidden roster renders are deferred until the window is shown
  - Mplus stress: 1000 hidden player aura updates coalesce into one CD pass
  - Roster panel first visible render rescans cd tracker after hidden mode
  - UICommon.SetReadableText skips repaints that would not change the font or the text
  - UICommon.SetReadableText applies Cyrillic-capable font before writing Cyrillic text
  - UICommon.RefreshTrackedFonts re-applies a changed selection to existing FontStrings
  - Roster row tooltip shows last run DPS when available

### RULE-KICKTRACKER-AUFLOESUNG-UND-EIGENER-SYNC
- Regelnummer: 153
- Status: aktiv
- Zusammenfassung: `KickTracker.ResolveKickState` (ausgeloest durch `SPELLS_CHANGED`, `PLAYER_SPECIALIZATION_CHANGED` und `UNIT_PET`) liest nach der Spec-Aufloesung bei gesetzter Talent-Markierung den Basis-Cooldown und wendet die Talent-Reduktionen an, sodass der erste Kick eines Pulls keinen Talentbaum mehr durchlaeuft. `OnCast` liest Basis-Cooldown und Talente nur, solange die Talent-Markierung gesetzt ist, und setzt sie fuer einen anderen als den bisher beobachteten Kick-Spell neu; die einmal angewendete Talent-Reduktion bleibt dadurch fuer jeden weiteren Kick erhalten und wird nicht durch den Basiswert ersetzt. Ist kein Kick-Spell beobachtet, loesen `OnCast` und `Scan` den Spec nur dann erneut auf, wenn er nicht bereits exakt als Spec ohne Interrupt aufgeloest ist; pet-gebundene Kicks werden weiterhin bei jedem Cast und Poll erneut aufgeloest, weil `UNIT_PET` und `SPELLS_CHANGED` im Kampf vom Gate verworfen werden. Der Kick-Poll schreibt den eigenen Zustand per `SetPlayerKickInfo` nur, wenn er sich in Kick-Verfuegbarkeit, Cooldown-Status, Spell-ID oder Cooldown-Ende (mehr als 0,1 Sekunden) aendert, Extras traegt, ein erzwungener Sync laeuft, `Sync.GetKickInfoGeneration()` sich seit dem letzten Schreiben geaendert hat (Eintrag durch `ClearKnownUsers` oder `ClearPlayerKickInfo` entfernt) oder seit dem letzten Schreiben mindestens zehn Sekunden vergangen sind; der 45-Sekunden-Stale-Vertrag aus Regel 50 bleibt damit eingehalten, und Sende-Takt und Payload des KICK-Syncs bleiben unveraendert.
- Erforderliche Tests:
  - KickTracker keeps the talent-reduced cooldown on every kick, not just the first
  - KickTracker resolves talents when the kick state resolves, not on the first kick
  - KickTracker does not re-resolve a spec without an interrupt on every cast
  - KickTracker scans all talent trees for cooldown reductions
  - KickTracker resolves Demonology Warlock pet interrupt when available
  - kick tracker: poll rewrites the own kick state only on change, removal or heartbeat

### RULE-KEYENDE-KAMPFENDE-OHNE-DOPPEL-REFRESH
- Regelnummer: 154
- Status: aktiv
- Zusammenfassung: Pro Run laeuft genau eine Post-Run-Kette: `CHALLENGE_MODE_COMPLETED` und `CHALLENGE_MODE_RESET` teilen sich einen verzoegerten Refresh mit Retries, das spaetere der beiden Events schliesst sich der Kette an oder entfaellt nach deren Erfolg, und `CHALLENGE_MODE_START` entwertet alle noch geplante Arbeit. Ein Run endet mit hoechstens je einem der beiden Events; ein wiederholtes Event gehoert deshalb zu einem anderen Run, auch ohne gesehenes `CHALLENGE_MODE_START` (Ersatzspieler), und startet eine neue Kette. Bleibt die Kette ohne Erfolg oder ist die Gruppe weg, darf ein spaeteres Key-Ende-Event desselben Runs neu ansetzen. Ein erfolgreicher Refresh plant keinen Follow-up-Refresh mehr ein, die Regel-4-Freigabe des RIO-Deltas bleibt unveraendert, und ein im Raid zurueckgestellter Refresh behaelt nur seine verbleibenden Retries und die Zugehoerigkeit zu seiner Kette. Oeffnet `CHALLENGE_MODE_COMPLETED` die Main-UI in der Gruppe per Auto-Open tatsaechlich (`setMainFrameVisible(true)` meldet `true`), entfaellt die anschliessende zweite Roster-Kette, weil der Show-Callback sie bereits ausgefuehrt hat. Fuehrt `PLAYER_REGEN_ENABLED` ein im Kampf zurueckgestelltes Einblenden in der Gruppe tatsaechlich aus, entfaellt das nachfolgende `updateUI`; ohne dieses Einblenden laeuft es weiterhin und schreibt im Kampf veraltete Rollen-Marker-Makros neu. `refreshActiveSeasonFromBlizzard("PLAYER_REGEN_ENABLED")` wertet die Season nur aus, solange eine Auswertung aussteht (anfangs, nach einer im Kampf uebersprungenen oder ohne Map-Tabelle gebliebenen Auswertung oder nach einer nicht schluessigen Auswahl); `PLAYER_LOGIN` und `CHALLENGE_MODE_MAPS_UPDATE` werten wie in Regel 97 immer aus.
- Ersetzte Festlegung (0.9.417, 2026-10-07): zuvor "Ein Post-Run-Follow-up-Refresh, dessen `runFullRefresh` abgewiesen wird (der Refresh-Debounce ist laenger als die Follow-up-Verzoegerung), kehrt ohne Roster-Kette, ohne RIO-Delta-Aenderung und ohne weiteren Follow-up zurueck; der erste verzoegerte Refresh mit Retries und die Regel-4-Freigabe des RIO-Deltas bleiben unveraendert, und ein im Raid zurueckgestellter Follow-up behaelt diese Eigenschaft." Die zwei Follow-up-Refreshes (je 6 s nach einem erfolgreichen Refresh) liefen immer in den 10-s-Refresh-Debounce und aktualisierten nichts; auf User-Entscheidung wurden sie ganz entfernt. Die uebrigen Festlegungen der Regel sind unveraendert.
- Ersetzte Festlegung (Audit, 2026-10-30): zuvor "Nach `CHALLENGE_MODE_COMPLETED` laeuft genau ein verzoegerter Post-Run-Refresh mit Retries". `CHALLENGE_MODE_RESET` startete daneben eine eigene Kette, sodass ein normales Key-Ende zwei Vollrefreshes ausloeste.
- Erforderliche Tests:
  - Event handlers schedule no post-run follow-up after a successful delayed refresh
  - Event handlers run one post-run refresh for completed and reset of the same key
  - Event handlers skip the post-run refresh on a reset after the refresh already succeeded
  - Event handlers run the post-run refresh for a reset alone
  - Event handlers discard a scheduled post-run refresh when the next key starts
  - Event handlers discard a pending post-run retry when the next key starts
  - Event handlers share one post-run chain across retries and a following reset
  - Event handlers let a reset try again after the post-run chain ran out of retries
  - Event handlers run the post-run refresh of a completed key whose start was never seen
  - Event handlers run the post-run refresh of an abandoned key whose start was never seen
  - Event handlers keep a raid-deferred post-run refresh in the chain of its key
  - Event handlers refresh the roster once when the key end auto-opens the window
  - Event handlers do not repeat the post-combat render after a deferred show
  - ControllerWiring season refresh at combat end only catches up a pending evaluation
  - Event handlers enable RIO delta only after delayed post-run refresh

### RULE-SYNC-EMPFANG-UND-TRACE-OHNE-LEERLAUFKOSTEN
- Regelnummer: 155
- Status: aktiv
- Zusammenfassung: Der `CHAT_MSG_ADDON`-Handler verwirft Nachrichten, deren Praefix laut `Sync.IsSyncPrefix` weder `ISILIVE` noch `LibKS` ist, vor der Raid-Pruefung und bevor Name und Realm des Spielers aufgeloest werden; ohne verdrahtetes Praedikat wird jede Nachricht wie bisher an `processAddonMessage` gereicht. `Sync.NormalizePlayerKey` speichert den normalisierten Schluessel je aufgeloestem Name-Realm-Paar (nach Aufteilung eines Name-Realm-Strings und Ersatz eines leeren Realms durch den aktuellen Heimatrealm) zwischen, begrenzt auf 256 Eintraege. `Sync.SetTraceLogger` und `Sync.SetDeepTraceLogger` nehmen eine optionale Aktiv-Pruefung entgegen; meldet sie `false`, baut `SyncLog` beziehungsweise `SyncLogDeep` weder Argumenttabelle noch Builder, und der Empfangspfad wertet die `tostring`-Argumente seiner Logzeilen nicht aus. Die Factory verbindet sie mit `IsLevelEnabled("normal")` und `IsLevelEnabled("deep")` des Runtime-Logs. Bei aktivem Log entstehen dieselben Zeilen wie zuvor. Der Roster-Render-Trace nutzt einen festen Builder statt einer Closure je Render, und das Teleport-Button-Update ruft Deep-Trace und Deep-Logf nur auf, wenn die Deep-Stufe aktiv ist.
- Erforderliche Tests:
  - Mplus stress: 10000 foreign addon messages are dropped before any sync work
  - Sync NormalizePlayerKey normalizes each resolved name and realm once
  - Sync trace logging builds nothing while the paired level check is off
  - Sync NormalizePlayerKey extracts name and realm correctly

### RULE-VIP-DK-OVERLAY-WIEDERVERWENDUNG
- Regelnummer: 156
- Status: aktiv
- Zusammenfassung: Die VIP-DK-Warnung erzeugt fuer jeden gefundenen Aktionsbutton hoechstens ein Overlay und verwendet es bei jeder weiteren Warnung erneut; neu gefundene Buttons erhalten ihr eigenes Overlay, und die Anzeige- und Ausblendlogik aus Regel 90 bleibt unveraendert.
- Erforderliche Tests:
  - VipDkAssist reuses one overlay per action button across Dark Transformations
  - VipDkAssist holds Soul Reaper for seven seconds before DT and keeps Putrefy at fifteen
  - VipDkAssist starts Soul Reaper warning after Dark Transformation

### RULE-KEYSTONE-SCAN-CACHE-UND-SPARSAME-SNAPSHOTS
- Regelnummer: 157
- Status: aktiv
- Zusammenfassung: Liefert `C_MythicPlus` keinen eigenen Schluessel, wird das Ergebnis des Taschenscans (einschliesslich "kein Schluessel") zwischengespeichert, bis `RefreshLocalPlayerKey` es verwirft; `RefreshLocalPlayerKey` (Owned-Key-Refresh, unter anderem durch `BAG_UPDATE_DELAYED`) verwirft es vor jedem Lesen und scannt neu. `SendOwnStateSnapshot` bricht vor dem Bau von Key-, Stats-, Rating-, DPS- und Location-Snapshot ab, wenn `Sync.GetAddonSyncChannel()` keinen Kanal liefert. `SendOwnBackgroundSnapshot` sendet unabhaengig von der Sichtbarkeit nur geaenderte Payloads (`onlyIfChanged = true`); HELLO-, REQSYNC- und explizite Refresh-Antworten senden weiterhin den vollen Zustand.
- Erforderliche Tests:
  - KeySync keeps the bag-scan answer until the owned-key refresh drops it
  - KeySync GetOwnedKeystoneSnapshot falls back to bag scan when C_MythicPlus returns nil
  - KeySync SendOwnBackgroundSnapshot publishes sparse hidden changes without DPS spam

### RULE-RAID-ROSTER-UPDATES-NUR-UEBERGAENGE
- Regelnummer: 158
- Status: aktiv
- Zusammenfassung: Meldet `GROUP_ROSTER_UPDATE` einen Raid und meldete schon das vorherige `GROUP_ROSTER_UPDATE` einen Raid, fuehrt der Handler nach Raid-Event-Suppression und Testmodus-Pruefung nur `handleGroupRosterUpdate` und den Leader-Watch aus (Raid-Lead-Hinweis aus Regel 144) und ueberspringt Spec-Backfill, LFGDetect, DeathWatch, Kick-Tracker, Statuszeile, aufgeschobenen Post-Run-Refresh und M0-Roster-Snapshot; der Factory-Nachlauf ueberspringt in diesem Fall Killtrack-Polling-, Verarbeitungs- und CD-Polling-Umschaltung. Der Uebergang in den Raid und aus dem Raid sowie `PLAYER_ENTERING_WORLD` laufen vollstaendig.
- Erforderliche Tests:
  - Mplus stress: roster churn inside a running raid skips the party-only handlers
  - Raid suppression unregisters dispatcher events but keeps the wake-up events
  - Raid lead-transfer alert reaches the leader watch through the hidden gate only when opted in

### RULE-PEER-FANOUT-DROSSELUNG
- Regelnummer: 159
- Status: aktiv
- Zusammenfassung: Ein initiales HELLO (Regel 82) wird weiterhin mit `ACK` beantwortet. Der volle Peer-State-Fan-out folgt immer, wenn der Absender vor dieser Nachricht nicht als isiLive-Nutzer bekannt war; bei bekanntem Absender nur, wenn dieser Client in den letzten zehn Sekunden keinen Fan-out gesendet hat. Ein REQSYNC loest den Fan-out nur aus, wenn der letzte Fan-out mindestens drei Sekunden zurueckliegt. Ohne Zeitquelle wird jede Anfrage beantwortet. Eine LibKeystone-Anfrage `R` wird hoechstens einmal je zwei Sekunden beantwortet, weil die Antwort als Gruppen-Broadcast alle Anfragenden bedient.
- Erforderliche Tests:
  - Sync HELLO after an earlier KEY still reaches the fan-out as an unknown peer
  - Mplus stress: peer state fan-outs answer new peers but not every repeated hello
  - Sync ProcessAddonMessage does not ack hello-ack or reqsync-ack fan-out hellos
  - Sync ProcessAddonMessage handles HELLO, REQSYNC, and KEY payloads

### RULE-ESC-MOUNTS-UND-LFG-SUCHERGEBNIS-SPARSAM
- Regelnummer: 160
- Status: aktiv
- Zusammenfassung: `ResolveVisibleMountPanelEntries` ermittelt in einem einzigen Durchlauf ueber `C_MountJournal.GetMountIDs()`, ob ein gesammelter, nicht verborgener Favorit existiert und welche Favoriten gerade benutzbar sind, und liest dabei je Journal-Eintrag `GetMountInfoByID` genau einmal ohne Zwischentabelle; Sichtbarkeit und Zufallsauswahl des Favoriten-Shortcuts bleiben unveraendert. Der Handler fuer `LFG_LIST_SEARCH_RESULT_UPDATED` kehrt bei einem Payload, der weder String noch Tabelle ist (die vom Client gesendete numerische Result-ID), ohne Log, Challenge-Pruefung und Queue-Capture zurueck; String- und Tabellen-Payloads werden wie bisher verarbeitet.
- Erforderliche Tests:
  - UI mount panel reads each journal entry once per refresh
  - UI mount game-menu panel shows verified mount shortcuts under travel panel
  - SEARCH_RESULT_UPDATED drops the numeric result id the client sends without any work
  - SEARCH_RESULT_UPDATED captures candidate in normal mode

### RULE-M0-RUN-WIRING-UND-ANSAGE-KONTEXT
- Regelnummer: 161
- Status: aktiv
- Zusammenfassung: `ControllerWiring` reicht `setTrackedPartyRunInfo`, `clearTrackedPartyRunInfo` und `isTrackedPartyRunActive` aus dem Factory-Event-Handler-Kontext an die Event-Handler durch, sodass ein nach Regel 92 erkannter M0-Run (Party-Instanz, Difficulty-ID 23, kein Keystein) den `trackedPartyRun` im Runtime-State der Factory oeffnet und beim Verlassen schliesst; ohne diese Durchreichung blieben CD-Tracker, DeathWatch und BR-/Bloodlust-Ansagen im M0-Fall entgegen Regel 92 geschlossen (seit 0.9.340). Die Event-Handler fallen ohne die drei Funktionen weiterhin auf No-ops zurueck. `CombatEvents` verwirft seinen zwischengespeicherten Key-Kontext bei `INSTANCE_CONTEXT_CHANGED`, das der Runtime-Handler fuer `ZONE_CHANGED`, `ZONE_CHANGED_INDOORS`, `ZONE_CHANGED_NEW_AREA`, `PLAYER_DIFFICULTY_CHANGED` und `UPDATE_INSTANCE_INFO` vor der Raid-Pruefung weitergibt; das Dedup-Fenster je Caster bleibt dabei erhalten. `CHALLENGE_MODE_START`, `CHALLENGE_MODE_COMPLETED` und `CHALLENGE_MODE_RESET` setzen wie bisher Cache und Dedup-Fenster zurueck.
- Erforderliche Tests:
  - Mplus stress: an M0 dungeon entry opens the tracked party run through the real wiring
  - Mplus stress: Bloodlust announce follows the instance after a zone change without a key event
  - CombatEvents broadcasts own Bloodlust cast when in key

### RULE-GATE-REGISTRY-OHNE-STILLEN-OVERRIDE
- Regelnummer: 162
- Status: aktiv
- Zusammenfassung: Die Hidden-Spalte der `EVENT_REGISTRY` in `core/isiLive_bootstrap.lua` und die Hidden-Allowlist aus `ConfigBuilders.BuildGateOpts` widersprechen sich nicht: Jedes Event der Allowlist ist registriert und in der Registry als `hidden = true` gefuehrt. `CHAT_MSG_ADDON` und `GROUP_ROSTER_UPDATE` stehen deshalb in der Registry auf `hidden = true`; das ist das Gate, das schon vorher galt, weil die Allowlist die Registry-Werte `false` beziehungsweise `"cond"` still ueberschrieb. Das Laufzeitverhalten aendert sich nicht. `"cond"` bleibt Ereignissen vorbehalten, die nur ueber `shouldAllowWhenHidden` passieren.
- Erforderliche Tests:
  - ConfigBuilders hidden allowlist agrees with the bootstrap event registry
  - ConfigBuilders BuildGateOpts passes fields and includes allowWhenHidden

### RULE-FLAT-BUTTON-BASISGROESSE-OHNE-RATSCHE
- Regelnummer: 163
- Status: aktiv
- Zusammenfassung: `SetFlatButtonText` behaelt die einmal erfasste Basis-Schriftgroesse eines Flat-Button-Labels bei. Wendet `UICommon.ApplyLocaleFont` einen Locale- oder eigenen Font an (etwa unter `ruRU` oder nach Wahl einer eigenen Schrift), uebernimmt die Basis nur den neuen Font-Pfad aus `GetFont()`; die von einem vorherigen Fit verkleinerte aktuelle Groesse wird nicht als neue Basis uebernommen. Ein kurzes Label nach einem langen kehrt damit auf die Basisgroesse zurueck, und wiederholte lange Labels senken sie nicht schrittweise ab. Die Fit-Schritte aus Regel 62 und die Mindestgroesse bleiben unveraendert.
- Erforderliche Tests:
  - RosterLayout SetFlatButtonText restores the base size after a long label under a locale font
  - RosterLayout SetFlatButtonText resets a previously shrunken label before refitting
  - RosterLayout SetFlatButtonText uses ruRU font override before fitting Cyrillic labels

### RULE-ANZEIGE-TICKS-OHNE-LEERSCHREIBEN
- Regelnummer: 164
- Status: aktiv
- Zusammenfassung: Das `OnUpdate` der Center-Notice setzt die Textfarbe nur, solange die Notice blinkt; `ShowCenterNotice` setzt die Grundfarbe ausdruecklich mit Alpha 1 und beendet damit auch ein vorheriges Blinken. Der Notice-Teleportknopf schreibt seinen Statustext (Restzeit oder Portal-Label) im 0,1-s-Takt nur, wenn sich der angezeigte Text aendert. Die Stats-Box registriert `UNIT_STATS` per `RegisterUnitEvent` nur fuer `player`; ohne diese API faellt sie auf `RegisterEvent` mit der bestehenden Unit-Pruefung zurueck.
- Erforderliche Tests:
  - Center notice repaints the text color per frame only while blinking
  - Center notice teleport button rewrites its status text only when it changes
  - StatsBox receives UNIT_STATS only for the player unit

### RULE-HELLO-ACK-SYNC-EINSTELLUNG-UND-DROSSELUNG
- Regelnummer: 165
- Status: aktiv
- Zusammenfassung: Das ACK auf ein eingehendes HELLO wird ueber `Sync.SendAck` versendet. Es geht nur raus, wenn die Sync-Einstellung (`IsiLiveDB.syncEnabled`) nicht ausgeschaltet ist, und es laeuft wie jede andere isiLive-Nachricht ueber `DispatchAddonMessage` (ChatThrottleLib, sonst `C_ChatInfo.SendAddonMessage`), jetzt mit Whisper-Ziel. Vorher fluesterte `ControllerWiring` das ACK direkt an der Sync-Einstellung und an ChatThrottleLib vorbei. Payload `ACK:<Version>`, Kanal `WHISPER` und Ziel (der HELLO-Absender) bleiben unveraendert; der Loop-Breaker aus Regel 82 und die Fan-out-Drosselung aus Regel 159 bleiben unberuehrt.
- Erforderliche Tests:
  - Mplus stress: the hello acknowledgement honors the sync setting
  - ControllerWiring CreateEventHandlersController sendAck includes addon version in payload
  - Architecture C_ChatInfo senders route through rawget(_G) cache

### RULE-TELEPORT-BUTTONS-HIDDEN-AUFSCHIEBEN
- Regelnummer: 166
- Status: aktiv
- Zusammenfassung: `UpdateMPlusTeleportButton` ohne Sound-Kontext (Sync-Daten, Key-Start, Cooldown-Tick, Gruppenwechsel) baut die Teleport-Buttons bei geschlossenem Hauptfenster nicht neu auf, sondern merkt die Aktualisierung vor; das `OnShow` des Hauptfensters holt sie einmal nach, auch bei Einblendungen ohne Show-Callbacks. Aufrufe mit Sound-Kontext (`queue`, `invite`) laufen unabhaengig von der Sichtbarkeit sofort, weil sie das Fenster fuer die LFG-Hervorhebung selbst oeffnen. Ohne vorgemerkte Aktualisierung loest ein Oeffnen keinen zusaetzlichen Neuaufbau aus.
- Erforderliche Tests:
  - Mplus stress: hidden teleport button updates are deferred until the window is shown

### RULE-POSTRUN-REFRESH-BEHAELT-PEERS
- Regelnummer: 167
- Status: aktiv
- Zusammenfassung: Der verzoegerte Post-Run-Refresh nach `CHALLENGE_MODE_COMPLETED` ruft `RunFullRefresh({ keepKnownPeers = true })` auf. `ForceRefreshSyncState` loescht dabei weder bekannte Peers (`ClearKnownUsers`) noch deren Key-, Stats-, DPS- und Loc-Daten oder die isiLive-Markierung im Roster; es markiert nur den eigenen Spieler und liest den eigenen Keystein neu ein. HELLO, Key-Snapshot und REQSYNC des Refreshs gehen unveraendert raus; neue Keys der Peers ersetzen die alten ueber ihren `capturedAt`-Stempel. Die Post-Run-HELLOs bekannter Peers fallen damit unter das Known-Peer-Fenster aus Regel 159 statt je Peer einen vollen Fan-out auszuloesen. Der manuelle Refresh (Button) und das Aufloesen der Gruppe setzen den Sync-Zustand weiterhin vollstaendig zurueck. Regel 4 (RIO-Delta erst nach erfolgreichem verzoegertem Refresh) und Verzoegerung, Retries und Raid-Aufschub des Post-Run-Refreshs bleiben unveraendert; die Kick-Daten behaltener Peers verfallen nach Regel 50 weiterhin nach 45 Sekunden ohne neues Paket.
- Erforderliche Tests:
  - Sync rejects older timestamped snapshots
  - Mplus stress: the post-run refresh keeps known peers and answers their hellos once
  - Event handlers enable RIO delta only after delayed post-run refresh
  - Event handlers retry post-run refresh when first delayed attempt is blocked

### RULE-LEERLAUF-OHNE-FRAME-UND-TICKER-ARBEIT
- Regelnummer: 168
- Status: aktiv
- Zusammenfassung: (1) `SetProcessingActive` haengt die Inspect-Schleife (`ctx.InspectLoop`) nur noch als `OnUpdate` des Hauptfensters ein, wenn die Verarbeitung erlaubt ist (sichtbar, Gruppe oder verifizierte Instanzgruppe, kein Raid) und der Inspect-Controller Arbeit haelt (`HasPendingWork`: Einheit in der Queue, laufendes Inspect oder Retry-Eintrag). Ist die Queue leer, haengt sich die Schleife beim naechsten gedrosselten Tick selbst ab; `EnqueueInspect` haengt sie ueber `onWorkQueued` wieder ein. Inspect-Timeout und Retry, die Kampfpause, das Stoppen samt Queue-Reset bei Solo, Raid oder ausgeblendetem Fenster und das Befuellen nach einem Reload mitten im Key bleiben unveraendert. (2) Die Systemoption-Haken (`advancedCombatLogging`, `damageMeterResetOnNewInstance`) lesen die CVars nicht mehr per Fuenf-Sekunden-Ticker, sondern reagieren auf `CVAR_UPDATE(cvarName, value)` (verifiziert in `ConsoleDocumentation.lua` von wow-ui-source; Blizzards `CVarCallbackRegistry` nutzt dasselbe Event). Das Event wird einmal bei der Panel-Erstellung im Main-Chunk registriert, nie aus Show/Hide; bei ausgeblendetem Fenster wird es ignoriert, das `OnShow` des Hauptfensters aktualisiert die Haken einmal. Der Fuenf-Sekunden-Ticker aus Regel 93 entfaellt damit. (3) `SetHeightSafe`/`SetWidthSafe` setzen Hoehe beziehungsweise Breite ausserhalb des Kampfes nur, wenn sie von der aktuellen Frame-Groesse (`GetHeight`/`GetWidth`, Toleranz 0.01) abweichen; verglichen wird mit der Live-Groesse statt mit einem gemerkten Lua-Wert, weil andere Pfade die Groesse direkt setzen. Im Kampf wird wie bisher nur vorgemerkt. (4) Der BOUNCE-Puls des aktiven Teleport-Ziels stoppt im `OnHide` seines Rahmens (auch beim Ausblenden eines Elternframes) und laeuft im `OnShow` nur wieder an, wenn der Button weiterhin verfuegbares aktives Ziel ist und reduzierte Bewegung aus ist. (5) Bei `CHALLENGE_MODE_START` mit eingeschalteten Todesalarmen (`deathAlertEnabled ~= false`) baut ein Timer eine Sekunde spaeter den Todesalarm-Frame vor, ausserhalb des geschuetzten Dispatchs und nur ausserhalb des Kampfes; der verzoegerte Aufbau beim ersten Alarm bleibt als Rueckfallweg erhalten. (6) Ein- und Ausblenden von Karten und Fenstern (Regel 242) und das Nachrutschen im Karten-Stapel laufen ausschliesslich ueber `AnimationGroup`s ohne `OnUpdate`-Skript; ohne laufende Bewegung entsteht keine Frame-Arbeit.
- Erforderliche Tests:
  - Mplus stress: the inspect loop detaches once its queue drains and wakes on new work
  - factory composition root: solo inspection sleeps and group transitions wake it
  - Mplus stress: the system option toggles follow CVAR_UPDATE without a polling ticker
  - RosterLayout system option watcher owns ticker only while main frame is visible
  - Mplus stress: visible roster renders resize the main frame only when its size changes
  - MainFrame.SetHeightSafe / SetWidthSafe defer when in combat
  - TeleportUI pauses the active target pulse while hidden and resumes it on show
  - TeleportUI keeps target refreshes silent and skips pulse when reduced motion is enabled
  - Mplus stress: the key start pre-builds the death alert so the first death creates no frame

### RULE-SETTINGS-UND-TABLET-ERST-BEIM-OEFFNEN
- Regelnummer: 169
- Status: aktiv
- Zusammenfassung: Die Composition Root ruft `SettingsPanel.Create` mit `deferBuild = true` auf. `Create` erzeugt nur das geschlossene Konfigurationsfenster (Regel 237) mit Titelband-Ziehgriff, Suchfeld (Regel 241) und Schliessen-Button, Canvas, Scroll- und Content-Frame sowie den Item-Event-Frame und registriert die Blizzard-Stub-Kategorie sofort. Navigation und alle Abschnitte werden genau einmal gebaut, beim ersten `Open()` des Konfigurationsfensters (oder einem expliziten `EnsureBuilt()`); jedes weitere `Open()` baut nichts neu. `Refresh` (Sprache, Schrift, Transparenz, Reset) tut vor dem ersten Bau nichts; der spaetere Bau liest die aktuellen Texte und DB-Werte selbst. Ohne `deferBuild` baut `Create` wie bisher sofort. Der Simulations-Tablet-Controller entsteht erst beim ersten `ShowSimulationTablet` oder `ToggleSimulationTablet`; Dock-Refresh und `HideSimulationTablet` tun vorher nichts. `TOYS_UPDATED` und `GET_ITEM_INFO_RECEIVED` bleiben dauerhaft registriert und enden bei geschlossenem Konfigurationsfenster sofort; die Events werden nie dynamisch beim Oeffnen registriert.
- Ersetzte Festlegung (Regel 237, 2026-11-08): "Die Composition Root ruft `SettingsPanel.Create` mit `deferBuild = true` auf. `Create` erzeugt nur Canvas, Scroll- und Content-Frame sowie den Item-Event-Frame, registriert die Settings-Kategorie sofort (damit Oeffnen per Befehl, Minimap und ESC-Menue unveraendert funktionieren) und laesst den Canvas versteckt starten. Navigation und alle Abschnitte werden genau einmal gebaut, wenn der Canvas angezeigt wird: ueber das `OnShow`, das Blizzards `SettingsPanelMixin:DisplayLayout` mit `frame:Show()` ausloest, oder ueber `OnRefresh`, das Blizzard danach aufruft, sofern der Canvas sichtbar ist." sowie "`TOYS_UPDATED` und `GET_ITEM_INFO_RECEIVED` bleiben dauerhaft registriert und enden bei verstecktem Canvas sofort, weil ein `RegisterEvent` aus dem von Blizzard ausgeloesten `OnShow` dem Verbot dynamischer Registrierung aus geschuetztem Code widerspraeche." Grund: Der Canvas haengt nicht mehr in Blizzards Settings-Panel, sondern im eigenen Konfigurationsfenster; Blizzards `DisplayLayout`/`OnRefresh` loest den Bau nicht mehr aus, sondern `Open()`.
- Ersetzte Festlegung (Regel 241, 2026-11-09): "`Create` erzeugt nur das geschlossene Konfigurationsfenster (Regel 237) mit Titelband-Ziehgriff und Schliessen-Button, Canvas, Scroll- und Content-Frame sowie den Item-Event-Frame". Grund: Das Suchfeld im Titelband (Regel 241) entsteht mit dem Fenster; es baut keine Abschnitte und liest beim Laden kein zusaetzliches Label.
- Erforderliche Tests:
  - Architecture settings general module owns the General and ESC-menu sections
  - Settings language refresh reflows existing rows navigation and scroll range without rebuilding
  - SettingsPanel deferBuild registers the category but builds no section before the first display
  - SettingsPanel deferBuild builds every section once on the first display
  - Factory demo simulation tablet is created on the first open, not at initialization
  - factory composition root: settings content and simulation tablet build on first open
  - Settings item event bursts skip hidden panels and coalesce visible toy updates

### RULE-FEHLERLOG-OHNE-CLOSURE-PRO-FREMDFEHLER
- Regelnummer: 170
- Status: aktiv
- Zusammenfassung: `ErrorLog.Install` haengt sich in die globale Fehlerkette und bekommt damit jeden Fehler jedes Addons. `ErrorLog.Capture` ruft seinen Rumpf als feste Chunk-Funktion `CaptureUnprotected` ueber `pcall(CaptureUnprotected, message, stack, source)` auf, und `StackMentionsIsiLive` ruft die Stack-Probe als feste Chunk-Funktion `ProbeStackForIsiLive` ueber `pcall(ProbeStackForIsiLive, getinfo)` auf. Beide waren vorher Inline-Closures, also zwei neue Funktionsobjekte pro Fehler, auch fuer jeden abgewiesenen Fremdfehler. Verhalten bleibt gleich: der vorherige Handler wird zuerst aufgerufen, Filter (Nachricht, sonst Stack-Probe ohne eigene Frames), Dedup, Ringpuffer und Fehlerbehandlung des Loggers sind unveraendert; die Probe-Ebenen beziehen sich weiter auf die Probe-Funktion selbst.
- Erforderliche Tests:
  - ErrorLog installed handler allocates no per-error closure for foreign errors
  - ErrorLog.Capture rejects a foreign error raised from a non-isiLive frame (stack=nil)
  - ErrorLog.Capture accepts a foreign message raised from an isiLive frame (stack=nil)
  - ErrorLog.Capture does not treat its own module frames as an isiLive match

### RULE-RAID-DEFINITION-GRUPPENLOGIK
- Regelnummer: 171
- Status: aktiv
- Zusammenfassung: `Group.HandleRosterUpdate` erkennt einen Raid ueber die `isRaidGroup`-Abhaengigkeit, die die Factory mit `ctx.IsRaidGroup` belegt (`IsInRaid()` oder Gruppe mit mehr als fuenf Mitgliedern) und die damit derselben Definition folgt wie die Fenster-Sperre in `SetMainFrameVisible`, der Steady-Raid-Pfad aus Regel 158 und `RuntimeMode.IsRaidContext` (Regel 109). Vorher pruefte die Gruppenlogik nur die Mitgliederzahl: ein Raid, der auf fuenf oder weniger Mitglieder schrumpfte, lief den Party-Zweig, loeschte den Raid-Merker und die bekannten isiLive-Nutzer und verbrauchte die Wiederoeffnung aus Regel 11 gegen die Fenster-Sperre, sodass die Main-UI beim spaeteren echten Verlassen geschlossen blieb. Jetzt bleibt ein solcher Raid im Raid-Zweig (Main-UI zu, kein Roster-Neuaufbau, kein HELLO, kein Snapshot), und erst die Umwandlung in eine Party oder das Verlassen oeffnet die Main-UI wieder, wenn sie vor dem Raid sichtbar war. Ohne `isRaidGroup` (eigenstaendige Controller in Tests) bleibt die Pruefung auf mehr als fuenf Mitglieder.
- Erforderliche Tests:
  - Mplus stress: a raid shrinking to five members stays a raid until it really ends
  - Raid return reopens the UI only when it was visible before raid suppression
  - Raid disband restores the UI when it was visible before raid suppression

### RULE-REFRESH-VERWIRFT-TASCHENSCAN
- Regelnummer: 172
- Status: aktiv
- Zusammenfassung: `RefreshOwnKeyEntry` (eigener Key im manuellen Refresh ueber den Refresh-Button und im Post-Run-Refresh nach Regel 167) verwirft den zwischengespeicherten Taschenscan aus Regel 157 vor dem Lesen, genau wie `RefreshLocalPlayerKey`. Weil das Gate `BAG_UPDATE_DELAYED` im Kampf verwirft und der Owned-Key-Handler im Raid sofort endet, blieb ein dort getauschter Keystein im Cache stehen und ueberlebte auch einen ausdruecklichen Refresh, sobald `C_MythicPlus` keinen eigenen Key lieferte. Die uebrigen Lesepfade (Status-Snapshots, LibKeystone-Antwort, Roster-Abfragen) nutzen den Cache unveraendert.
- Ersetzte Festlegung (Audit, 2026-10-07): Regel 157 "wird das Ergebnis des Taschenscans (einschliesslich "kein Schluessel") zwischengespeichert, bis `RefreshLocalPlayerKey` es verwirft". Zusaetzlich verwirft jetzt `RefreshOwnKeyEntry` den Cache; der Detailblock von Regel 157 bleibt append-only unveraendert und wird durch diese Regel ergaenzt.
- Erforderliche Tests:
  - Mplus stress: the manual refresh rescans the bags for a key swapped in combat
  - KeySync keeps the bag-scan answer until the owned-key refresh drops it

### RULE-POSTRUN-REFRESH-OHNE-KLICK-ENTPRELLUNG
- Regelnummer: 173
- Status: aktiv
- Zusammenfassung: `RunDelayedPostChallengeRefresh` ruft `RunFullRefresh` mit `ignoreDebounce = true` (neben `keepKnownPeers` aus Regel 167); `RunFullRefresh` ueberspringt dann nur die 10-s-Entprellung ueber `lastRefreshAt`, nicht die Sperren fuer Stop, Pause und aktiven Keystone aus Regel 13, und setzt `lastRefreshAt` weiterhin. Vorher teilten Re-Sync-Button und Post-Run-Refresh dieselbe Entprellung: ein Klick 0 bis 5 s nach Key-Ende lag vor dem ersten verzoegerten Versuch (5 s) und sperrte ihn samt allen fuenf Retries (je 1 s) mit `reason=debounce`, sodass Regel 4 das RIO-Delta fuer die ganze Sitzung aus liess. Der fruehe manuelle Refresh zaehlt bewusst nicht als Post-Run-Refresh: Regel 4 bindet das Delta an den verzoegerten Refresh, und der Klick kann vor der Verfuegbarkeit der Post-Run-Wertung liegen. Die Klick-Entprellung aus Regel 19 bleibt fuer Button-Klicks unveraendert.
- Erforderliche Tests:
  - Mplus stress: a re-sync click right after the key ends does not block the post-run refresh
  - Refresh RunFullRefresh debounces rapid clicks
  - Event handlers enable RIO delta only after delayed post-run refresh

### RULE-ROSTER-KAMPF-RENDER-VERALTET
- Regelnummer: 174
- Status: aktiv
- Zusammenfassung: `RenderRoster` des Roster-Panels setzt nach einem Render unter Kampfsperre (`InCombatLockdown()`) dieselbe Veraltet-Markierung wie ein Render bei ausgeblendeter Main-UI (Regel 152). Im Kampf schreibt der Render die Secure-Attribute der Rollen-Buttons nicht (CLAUDE.md, Rollenmarker); verschiebt sich das Roster im Kampf und wird das Fenster im Kampf geschlossen, blendet `PLAYER_REGEN_ENABLED` es nur aus und rendert nicht. Ein spaeteres Einblenden mit `skipShowCallbacks` (LFG-Highlight, Queue, Raid-Rueckkehr) fuehrt dann ueber `FlushHiddenRender` im `OnShow` einen Render ausserhalb des Kampfes aus und schreibt das Makro des aktuellen Zeileninhabers; bisher verhinderte das nur zufaellig der Killtracker-Repaint bei Kampfende. Bleibt das Fenster offen, loescht der Post-Combat-Render (Regel 154) die Markierung. Im Kampf wird weiterhin kein `SetAttribute`, `Show` oder `Hide` auf Secure-Frames ausgefuehrt.
- Erforderliche Tests:
  - Mplus stress: a role macro left stale in combat is rewritten when a closed window reopens
  - Mplus stress: hidden roster renders are deferred until the window is shown

### RULE-IDLE-PROFIL-UMFANG
- Regelnummer: 175
- Status: aktiv
- Zusammenfassung: Das `IDLE`-Profil ist keine abschliessende Positivliste. Es schliesst genau die Funktionen, die ueber `RuntimeMode.IsFullProfileContext` (bzw. einen laufenden Keystone) gegatet sind: Kick-Tracker und Kick-Sync (`factory/isiLive_factory_kick_tracker.lua` `IsKickProfileActive`), CD-Tracker (`factory/isiLive_factory_cd_tracker.lua`), BR-/Lust-Ansagen (`game/isiLive_combat_events.lua` `DefaultIsInKey`) und Todeshinweise (`game/isiLive_death_watch.lua` `DefaultIsInKey`); M+-Timer, M+-Forces und Killtracker-Prozente bleiben nach Regel 109 an einen laufenden Keystone gebunden. Funktionen ohne Profil-Gate laufen auch in `IDLE` weiter, insbesondere die Power-Infusion-Erkennung (Regel 89, nur raid-gesperrt in `HandleUnitAuraEvent`), die VIP-Bloodlust-Button-Warnung (Regel 91, `BloodlustButtonWarning.HandleEvent` ohne Profil-Pruefung) und der Portal-Navigator (zonenbasiert in `ui/isiLive_status.lua` `MaybeShowPortalNavigatorNotice`).
- Ersetzte Festlegung (Audit, 2026-10-07): Regel 109 "im `IDLE`-Profil bleiben nur Gruppenanzeige und Gruppensync aktiv". Die Formulierung widersprach den Regeln 89 und 91 und dem Portal-Navigator, die auch in `IDLE` laufen; sie wird auf die tatsaechlich profilgebundenen Funktionen eingegrenzt. Der Detailblock von Regel 109 bleibt append-only unveraendert.
- Erforderliche Tests:
  - RuntimeMode resolves IDLE outside instances and in non-party instances
  - kick tracker: reduced profile keeps polling and sync closed
  - DeathWatch stays silent outside an active M+ key
  - PiTracker announces verified Power Infusion on player from UNIT_AURA addedAuras
  - BloodlustButtonWarning shows a cross on a Bloodlust button while debuffed when enabled
  - Portal navigator shows the five portal positions only in the Timeways room

### RULE-PEER-FANOUT-VERPASST-NACH-RELOAD
- Regelnummer: 176
- Status: aktiv
- Zusammenfassung: Das Fan-out-Fenster aus Regel 159 ist global: ein Fan-out, den der Beitritt eines anderen Peers ausloest, sperrt auch die Anfrage eines Peers, der ihn gar nicht empfangen konnte. Laedt Peer B neu, waehrend dieser Client einen Fan-out sendet, faellt Bs Reload-HELLO (Quelle `group`, B bleibt bekannt) ins Zehn-Sekunden-Fenster und Bs REQSYNC 0,5 s spaeter ins Drei-Sekunden-Fenster; B erhielt Ziel, Kick, SKCD und DPS dann erst mit der naechsten Aenderung. Jetzt merkt sich der Empfaenger je Absender die Ankunftszeit der letzten isiLive-Nachricht. Wird ein HELLO mit Quelle `group` eines bekannten Peers im Fenster verworfen und kam von diesem Peer seit dem letzten Fan-out vorher keine Nachricht (oder noch nie eine), umgeht sein naechstes REQSYNC das Drei-Sekunden-Fenster einmal. Jeder gesendete Fan-out loescht diese Ausnahme fuer alle Peers, weil ihn jeder online befindliche Peer empfaengt; ein HELLO mit anderer Quelle (z. B. `refresh` des Post-Run-Refreshs aus Regel 167) loescht sie fuer seinen Absender. Der Post-Run-Sturm (HELLO `refresh` plus REQSYNC je Peer) zieht damit weiterhin hoechstens einen Fan-out nach sich; Known-Peer-Fenster, LibKeystone-Drossel und die Antwort ohne Zeitquelle bleiben unveraendert.
- Ersetzte Festlegung (Audit, 2026-10-08): Regel 159 "Ein REQSYNC loest den Fan-out nur aus, wenn der letzte Fan-out mindestens drei Sekunden zurueckliegt." Ausgenommen ist jetzt das REQSYNC eines Peers, der den letzten Fan-out wegen eines Reloads oder Ladebildschirms verpasst haben kann; der Detailblock von Regel 159 bleibt append-only unveraendert.
- Erforderliche Tests:
  - Mplus stress: a peer reloading through another peer's fan-out still gets the state on its REQSYNC
  - Mplus stress: the post-run refresh keeps known peers and answers their hellos once
  - Mplus stress: peer state fan-outs answer new peers but not every repeated hello

### RULE-INSPECT-RETRY-OHNE-FRAME-ARBEIT
- Regelnummer: 177
- Status: aktiv
- Zusammenfassung: Retry-Eintraege der Inspect-Queue (Mitglied offline, ausser Reichweite oder ohne INSPECT_READY) werden nie verworfen, sondern nur um `retryInterval` (5 s) verschoben; weil `HasPendingWork` sie mitzaehlt, blieb der `OnUpdate` aus Regel 168 dauerhaft eingehaengt, solange ein Mitglied nicht inspizierbar war. Jetzt fragt `RefreshInspectLoop` zusaetzlich `HasDueWork` des Inspect-Controllers ab (Einheit in der Queue, laufendes Inspect oder Retry, dessen Zeitpunkt mit 0,05 s Toleranz erreicht ist). Haelt der Controller nur zurueckgestellte Retries, wird der `OnUpdate` abgehaengt und ein einmaliger `C_Timer.NewTimer` (Rueckfall `C_Timer.After` mit Generationszaehler) zum fruehesten Retry-Zeitpunkt (`GetNextRetryDelay`) haengt ihn wieder ein; ein frueherer Zeitpunkt ersetzt einen spaeteren Timer, `SetProcessingActive(false)` bricht ihn ab. Die Retry-Pruefung selbst (`ProcessRetryQueue`: inspizierbar wird vorne eingereiht, sonst um 5 s verschoben), Timeout, Inspect-Abstand, Kampfpause und `HasPendingWork` bleiben unveraendert; ein Mitglied, das wieder in Reichweite kommt, wird beim naechsten faelligen Retry inspiziert. Ohne Timer-API bleibt die Schleife wie bisher eingehaengt, solange Retries warten.
- Ersetzte Festlegung (Audit, 2026-10-08): Regel 168 "wenn die Verarbeitung erlaubt ist (...) und der Inspect-Controller Arbeit haelt (`HasPendingWork`: Einheit in der Queue, laufendes Inspect oder Retry-Eintrag)". Ein noch nicht faelliger Retry-Eintrag haelt die Schleife nicht mehr eingehaengt; der Detailblock von Regel 168 bleibt append-only unveraendert.
- Erforderliche Tests:
  - Mplus stress: deferred inspect retries detach the loop and still reach a returning member
  - Mplus stress: the inspect loop detaches once its queue drains and wakes on new work

### RULE-NAMEPLATE-API-PROZENT-UNGEPRUEFT
- Regelnummer: 178
- Status: aktiv
- Zusammenfassung: `UpdateNameplate` in `ui/isiLive_mob_nameplate.lua` weist den dritten Rueckgabewert von `C_ScenarioInfo.GetUnitCriteriaProgressValues` (im M+-Kontext moeglicherweise ein Secret Value) ohne Bedingung `percentString` zu, wenn die Forces-DB keinen Beitrag liefert. Die fruehere Abfrage `apiPercent ~= nil` ausserhalb von `pcall` war eine Operation auf dem moeglichen Secret Value, deren Zulaessigkeit nicht belegt ist; sie war zudem ueberfluessig, weil `percentString` an dieser Stelle bereits leer ist und `BuildText` nur `type()` des Wertes prueft und ihn unter `pcall` verkettet. Damit gilt die Render-Ausnahme aus Regel 102 auch fuer diesen Zwischenschritt: zwischen API-Aufruf und `BuildText` wird der Wert nur zugewiesen, nie verglichen, negiert, auf Wahrheit geprueft oder verrechnet. Darstellung und Ausblenden ohne API-Wert bleiben unveraendert.
- Erforderliche Tests:
  - MobNameplate never compares the API percent before handing it to the renderer
  - MobNameplate renders Secret-Valued percentString through to the FontString
  - MobNameplate hands the Secret percent to the FontString unchanged apart from the rendered suffix

### RULE-SLASH-SETTINGS-PANEL-SPAET-AUFGELOEST
- Regelnummer: 179
- Status: aktiv
- Zusammenfassung: `BuildRuntimeSetupSlashCommandsContext` in `factory/isiLive_factory.lua` kopierte `ctx.settingsPanel` in den Slash-Kontext, bevor `FinalizeFactorySettings` das Panel erzeugt; der Kontext hielt deshalb `nil`, `/isilive settings` blieb ohne Wirkung und `/isilive resetui` erreichte weder Hintergrundfarbe noch `Refresh` des Settings-Canvas. Der Slash-Kontext traegt jetzt `getSettingsPanel`, das `ctx.settingsPanel` bei jedem Aufruf liest; `ConfigBuilders.BuildSlashCommandsOpts` loest das Panel ueber `ResolveSettingsPanel` auf (ein direkt gesetztes `settingsPanel` hat Vorrang). Die Reihenfolge der Factory-Initialisierung, die verzoegerte Erstellung aus Regel 169 und die uebrigen Oeffnungswege (Main-Frame-Button, Minimap-Rechtsklick, ESC-Panel), die `ctx.settingsPanel` bereits zur Aufrufzeit lesen, bleiben unveraendert. Seit Regel 237 oeffnet `/isilive settings` das eigene Konfigurationsfenster (`settingsPanel.Open()`) statt `Settings.OpenToCategory`.
- Ersetzte Festlegung (Regel 237, 2026-11-08): Kurzsatz "`/isilive settings` oeffnet die Kategorie und `/isilive resetui` erreicht den Settings-Canvas". Grund: Blizzards Settings-Kategorie ist nur noch ein Stub; alle Oeffnungswege fuehren in das eigene Fenster.
- Erforderliche Tests:
  - factory composition root: every settings open path builds the deferred panel on its first display
  - factory composition root: settings content and simulation tablet build on first open

### RULE-SLASH-ESC-PANEL-SPAET-AUFGELOEST
- Regelnummer: 180
- Status: aktiv
- Zusammenfassung: Ergaenzung zu Regel 179 fuer das ESC-Panel. `BuildRuntimeSetupSlashCommandsContext` in `factory/isiLive_factory.lua` kopierte auch `ctx.panelUI` in den Slash-Kontext, obwohl `ApplyLocalizationToUI` das Panel erst im `ADDON_LOADED`-Handler erzeugt, also nach dem Bau des Kontexts; der Kontext hielt deshalb `nil`, und `/isilive resetui` setzte die Hintergrundfarbe des ESC-Panel-Frames (`panelFrame:SetBackdropColor`) nie zurueck. Der Slash-Kontext traegt jetzt zusaetzlich `getPanelUI`, das `ctx.panelUI` bei jedem Aufruf liest; `ConfigBuilders.BuildSlashCommandsOpts` loest das Panel ueber `ResolvePanelUI` auf (ein direkt gesetztes `panelUI` hat Vorrang). Das Feld `panelUI` bleibt erhalten; Erstellungsreihenfolge und uebrige Nutzer von `ctx.panelUI` (Aufrufzeit-Lesezugriffe) bleiben unveraendert.
- Erforderliche Tests:
  - factory composition root: /isilive resetui repaints the ESC panel created after the slash context

### RULE-SECRET-GUARD-VOR-JEDER-OPERATION
- Regelnummer: 181
- Status: aktiv
- Zusammenfassung: Ein moeglicher Secret Value (Rueckgabe einer Blizzard-API, Event-Argument oder Feld einer Blizzard-Struktur) wird mit `Validators.IsSecretValue` bzw. `Validators.ReadPlain*` verworfen, bevor irgendeine andere Operation auf ihm laeuft: kein `==`/`~=` (auch nicht gegen `nil`), kein Ordnungsvergleich, keine Arithmetik, kein Tabellenindex, kein Wahrheitstest, kein `tonumber`/`tostring` und keine Verkettung; `type()` und reine Zuweisung bleiben zulaessig. Umgesetzt fuer: (1) `CdTracker` liest `C_Spell.GetSpellCharges` (Tupel und `ChargeInfo`-Struktur) nur noch geguardet; maskierte Ladungszahl oder Maximum lassen die BR-Anzeige fail-closed auf `BR: --` (Regel 54, keine erfundene Zahl), eine maskierte Wiederaufladezeit zeigt die Klartext-Ladungen ohne Countdown; `VipDkAssist` liest die Putrefy-Ladungen ebenso. (2) Die `UNIT_SPELLCAST_SUCCEEDED`-Handler von `KickTracker.OnCast`, `CombatEvents` und `VipDkAssist` verwerfen eine maskierte Spell-ID als erste Anweisung, fuer jede Unit; weil der Forwarder den KickTracker zuerst aufruft, kann ein Fehler dort CombatEvents und VipDkAssist nicht mehr dasselbe Event kosten. (3) `KillTrack` prueft `numCriteria`, die Kriterien-Zahlen, `totalQuantity`, `quantityString` und `quantity` vor dem nil- bzw. Wahrheitstest auf Secret und liest `isWeightedProgress` per reiner Zuweisung. (4) Der Roster-Tooltip liest `isPlayer` und `dataInstanceID` ueber `ReadPlainField`; ein maskiertes `isPlayer` gilt wie `nil` als unbekannt, die Klartext-GUID-Pruefung entscheidet weiter. Das statische Gate `tools/check_secret_value_guards.lua` ueberwacht `GetSpellCharges` und erkennt auch von StyLua umbrochene `pcall`-Zuweisungen (`local a, b =` mit `pcall(...)` in der Folgezeile). Wo ein Lua-Stub den Fehler nicht ausloesen kann (`== nil`, Tabellenschluessel, Wahrheitstest, `tonumber`), pinnen Quelltextpruefungen die Reihenfolge.
- Erforderliche Tests:
  - CdTracker Lust scan stops at the first plain empty slot and keeps unresolved slots distinct
  - LFG Augmentation spec text uses the client name on every supported locale and fails closed
  - CdTracker fails closed on masked Battle Res charge counts
  - CdTracker shows plain charges without a countdown when the recharge timing is masked
  - Secret value checker rejects method aliases and late guards
  - UNIT_SPELLCAST_SUCCEEDED handlers reject a masked spell ID first
  - Mplus stress: masked pet and player cast spell IDs are dropped by every cast handler
  - Masked-capable struct fields are rejected as secret before their first use

### RULE-TODESALARM-MASKIERTER-STATUS-SCHNELLPFAD
- Regelnummer: 182
- Status: aktiv
- Zusammenfassung: `DeathWatch.HandleUnitHealth` liest `UnitIsDeadOrGhost` fuer eine beobachtete Unit im Key einmal vorab. Ist der Wert unlesbar (maskiert oder API fehlt, der Leser liefert `nil`), kehrt der Handler sofort zurueck, ohne Setting, Existenz, Verbindung und GUID abzufragen; die volle Auswertung hatte in diesem Fall ohne Rueckfallwert (`deadFallback = nil`) ebenfalls ohne Zustandsaenderung geendet, kostete aber in Restricted-Keys drei Unit-Abfragen pro Lebenspunkte-Tick. Lebende Units ohne gespeicherten Tod kehren wie bisher frueh zurueck; tote Units und lebende Units mit gespeichertem Tod laufen durch die volle Auswertung. Ein gespeicherter Tod bleibt bei maskierten Ticks unveraendert und wird beim naechsten lesbaren Wiederbeleben geloescht. `PLAYER_DEAD` mit Rueckfallwert und die Alive-Events laufen unveraendert ueber die volle Auswertung.
- Ersetzte Festlegung (Audit, 2026-10-08): Regel 149 "tote, unlesbare oder bereits gespeicherte Faelle laufen durch die volle Auswertung". Unlesbare Faelle enden jetzt im Schnellpfad; der Detailblock von Regel 149 bleibt append-only unveraendert.
- Erforderliche Tests:
  - DeathWatch health ticks with a masked dead state skip the unit reads
  - DeathWatch health ticks of living units skip the unit reads while nobody is dead
  - DeathWatch fires again after revive and renewed death

### RULE-STATS-BOX-IM-RAID-AUSNAHME
- Regelnummer: 183
- Status: aktiv
- Zusammenfassung: Die Spieler-Stats-Box (`ui/isiLive_stats_box.lua`, Opt-in ueber `statsBoxEnabled`) bleibt im Raid eingeblendet und sammelt dort weiter die eigenen Werte. Sie besitzt einen eigenen Event-Frame (Spieler-Stat-Events, `UNIT_STATS` nur fuer `player`), den der Raid-Hard-off des Dispatchers nicht abmeldet, und zeigt ausschliesslich Werte des eigenen Charakters. Begruendung: User-Entscheidung (2026-10-08), Opt-in-Overlay fuer eigene Werte. Alle uebrigen Festlegungen aus Regel 11 (Main-UI zu, keine Hinweise, Chatausgaben, Center-Animationen und keine sonstige Hintergrundverarbeitung im Raid) bleiben unveraendert.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-08): Regel 11 "es laeuft ausser den VIP-Einstellungen weder UI-, Output- noch Hintergrundverarbeitung weiter". Ausgenommen ist zusaetzlich die aktivierte Stats-Box; der Detailblock von Regel 11 bleibt append-only unveraendert.
- Erforderliche Tests:
  - StatsBox stays shown and keeps collecting in a raid group
  - StatsBox receives UNIT_STATS only for the player unit
  - StatsBox disabled event bursts collect no stats and player updates avoid forced layout

### RULE-STATS-BOX-DAEMONENJAEGER-HYBRID
- Regelnummer: 184
- Status: aktiv
- Zusammenfassung: Der Daemonenjaeger ist seit Midnight mit der Spezialisierung Verschlinger (Devourer) eine Hybridklasse fuer den Primaerstat der Stats-Box und steht nicht mehr in der Klassentabelle `PRIMARY_BY_CLASS`. Die Spezialisierungstabelle fuehrt Verwuestung (577) und Rachsucht (581) als Beweglichkeit und Verschlinger (1480) als Intelligenz; ohne exakt gelesene Spezialisierungs-ID zeigt ein Daemonenjaeger keine Primaerstat-Zeile (Regel 65, Hybridklassen). Quellen: warcraft.wiki.gg/wiki/SpecializationID (577 Havoc, 581 Vengeance, 1480 Devourer), warcraft.wiki.gg/wiki/Agility (Daemonenjaeger: Havoc und Vengeance), warcraft.wiki.gg/wiki/Demon_hunter (Primaerattribut "Agility or Intellect"); Blizzards UI-Quelltext fuehrt 1480 als Devourer (`Blizzard_CooldownBroadcaster/TrackedCooldowns.lua`, `Blizzard_ClassSpecializationsFrame.lua`).
- Erforderliche Tests:
  - StatsBox resolves the Demon Hunter primary stat per specialization
  - StatsBox resolves hybrid primary stat only from exact specialization

### RULE-STATS-BOX-CHARAKTERBOGEN-PROZENTE
- Regelnummer: 185
- Status: aktiv
- Zusammenfassung: Die Prozentwerte der Stats-Box folgen den Formeln des Blizzard-Charakterbogens (`Blizzard_UIPanels_Game/Mainline/PaperDollFrame.lua`, Branch live). Krit = Minimum von `GetSpellCritChance(2..7)` (Schule 1, physisch, wird uebersprungen), davon das Maximum mit `GetRangedCritChance()` und `GetCritChance()` (`PaperDollFrame_SetCritChance`). Vielseitigkeit = `GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_DONE) + GetVersatilityBonus(CR_VERSATILITY_DAMAGE_DONE)` (`PaperDollFrame_SetVersatility`). Lebensraub, Tempo-Bewegung (Speed) und Vermeidung kommen aus `GetLifesteal()`, `GetSpeed()` und `GetAvoidance()` statt aus `GetCombatRatingBonus`. Minimum, Maximum und Summe werden nur aus Klartextzahlen gebildet: ist eine Quelle maskiert (Secret Value), fehlt oder wirft sie, bleibt der Prozentwert der Zeile unsichtbar, statt ein Teilmaximum oder eine halbe Summe zu zeigen; die Rating-Zeile selbst bleibt sichtbar. Einzelwert-Prozente (Lebensraub, Speed, Vermeidung, Meisterschaft, Tempo) werden wie bisher maskiert nur per `string.format` dargestellt (Regel 65). Tempo bleibt bei `UnitSpellHaste("player")`, weil Regel 65 diese Quelle per Pflichttest festlegt; der Charakterbogen nutzt `GetHaste()`.
- Erforderliche Tests:
  - StatsBox crit percent follows the character sheet formula
  - StatsBox versatility percent sums rating and flat bonus only when both are plain
  - StatsBox leech and speed percentages come from the character sheet APIs
  - StatsBox renders stamina durability and avoidance from direct APIs
  - StatsBox formats secret API values without arithmetic

### RULE-STATS-BOX-EVENTS-UEBER-TAKT
- Regelnummer: 186
- Status: aktiv
- Zusammenfassung: Stat-Events der aktivierten Stats-Box (`UNIT_STATS`, `COMBAT_RATING_UPDATE`, `PLAYER_EQUIPMENT_CHANGED`, `ACTIVE_TALENT_GROUP_CHANGED`, `PLAYER_SPECIALIZATION_CHANGED`) sammeln und rendern nicht mehr synchron, sondern setzen nur den 1-s-Takt faellig (`state.elapsed = UPDATE_INTERVAL`); der naechste `OnUpdate` sammelt und rendert genau einmal, egal wie viele Events im selben Frame ankamen. `PLAYER_LOGIN`/`PLAYER_ENTERING_WORLD` wenden die Settings weiter sofort an. `PLAYER_SPECIALIZATION_CHANGED` wird wie `UNIT_STATS` per `RegisterUnitEvent(..., "player")` registriert, statisch beim Laden der Datei (nie aus einem protected Dispatch); ohne `RegisterUnitEvent` verwirft der Handler fremde und maskierte Units vor jedem Vergleich. Eine deaktivierte Box ignoriert die Events weiter vollstaendig. Regel 139 (Einblenden bei Wertwechsel) bleibt unveraendert, sie verlangt keine Reaktion im selben Frame.
- Erforderliche Tests:
  - StatsBox coalesces a stat event burst into one collect on the next tick
  - StatsBox listens to specialization changes of the player only
  - StatsBox disabled event bursts collect no stats and player updates avoid forced layout
  - StatsBox stays shown and keeps collecting in a raid group

### RULE-STATS-BOX-MASKIERT-EINZELWERT-FALLBACK
- Regelnummer: 187
- Status: aktiv
- Zusammenfassung: Kann die Charakterbogen-Formel aus Regel 185 fuer Krit oder Vielseitigkeit nicht laufen, weil eine ihrer Quellen maskiert (Secret Value), fehlend oder unlesbar ist, zeigt die Stats-Box wie bis 0.9.422 den Einzelwert: Krit faellt auf `GetCritChance()` zurueck, Vielseitigkeit auf `GetCombatRatingBonus(CR_VERSATILITY_DAMAGE_DONE)`. Dieser Einzelwert wird bei Maskierung unveraendert durchgereicht und nur per `string.format` dargestellt (Regel 65). Ob alle Quellen plain sind, entscheidet ausschliesslich `Validators.IsSecretValue` ueber `ReadPlainNumber`, bevor irgendeine Operation auf einem Rueckgabewert laeuft (Regel 181); Minimum, Maximum und Summe entstehen nur aus Klartextzahlen. Ausserhalb von Restriktionen bleibt die Anzeige exakt beim Charakterbogen. Ziel: In Keys und Bosskaempfen bleiben Krit- und Vielseitigkeits-Prozent sichtbar. Begruendung: User-Entscheidung (2026-10-08).
- Ersetzte Festlegung (User-Entscheidung, 2026-10-08): Regel 185 "ist eine Quelle maskiert (Secret Value), fehlt oder wirft sie, bleibt der Prozentwert der Zeile unsichtbar, statt ein Teilmaximum oder eine halbe Summe zu zeigen". Fuer Krit und Vielseitigkeit greift jetzt der Einzelwert-Fallback; der Detailblock von Regel 185 bleibt append-only unveraendert.
- Erforderliche Tests:
  - StatsBox crit percent follows the character sheet formula
  - StatsBox versatility percent sums rating and flat bonus only when both are plain

### RULE-ROSTER-TOOLTIP-POSTCALL-OHNE-SHOW
- Regelnummer: 188
- Status: aktiv
- Zusammenfassung: Die Sprachzeile, die `ui/isiLive_roster_tooltip.lua` ueber `TooltipDataProcessor.AddTooltipPostCall(Enum.TooltipDataType.Unit, ...)` an den Blizzard-Unit-Tooltip haengt, ruft nach `AddLine` kein `tooltip:Show()` mehr auf. Blizzards `TooltipDataHandlerMixin:InternalProcessInfo` (`Blizzard_SharedXMLGame/Tooltip/TooltipDataHandler.lua`, Gethe/wow-ui-source Branch live, 12.1.0.69933) ruft `ProcessTooltipPostCalls(tooltipType, self, tooltipData)` und unmittelbar danach `self:Show()` auf; ein zusaetzliches `Show()` aus dem Post-Call loeste bei jedem Neuaufbau ein doppeltes Layout aus. Nur der Fallback ueber `hooksecurefunc(GameTooltip, "SetUnit", ...)`, der ohne `TooltipDataProcessor` greift, ruft `Show()` weiter selbst auf.
- Erforderliche Tests:
  - Blizzard GameTooltip post-call leaves Show to the tooltip data handler
  - Blizzard GameTooltip shows server language name via TooltipDataProcessor for GUID hovers

### RULE-ROSTER-TOOLTIP-UNBEKANNTE-SPRACHE-KEINE-ZEILE
- Regelnummer: 189
- Status: aktiv
- Zusammenfassung: `Locale.GetUnitServerLanguage` und `Locale.LocaleToLanguageTag` liefern `"??"`, wenn Realm oder Realm-Locale unbekannt sind (etwa ohne Eintrag in den statischen Realmdaten und ohne LibRealmInfo). Der Blizzard-Unit-Tooltip behandelt `"??"` wie die LFG-Flaggen (Regel 68) als "kein Sprach-Tag": Der GUID-Pfad verwirft es, der Unit-Pfad haengt keine Zeile an und speichert keinen Dedup-Schluessel; statt "?? ??" erscheint keine Sprachzeile.
- Erforderliche Tests:
  - Blizzard GameTooltip post-call appends no line for an unknown realm language
  - Blizzard GameTooltip post-call skips UnitGUID without a usable realm library
  - Blizzard GameTooltip post-call resolves UnitGUID with a usable realm library
  - Blizzard GameTooltip caches verified GUID languages and retries unresolved reads

### RULE-LFG-FLAGGE-NUR-STABILE-ERGEBNISSE-CACHEN
- Regelnummer: 190
- Status: aktiv
- Zusammenfassung: Der Flaggen-Cache der LFG-Suchergebnisse (`resultTagCache` in `ui/isiLive_lfg_flags.lua`) speichert nur stabile Antworten: ein aufgeloestes Sprach-Tag oder `false`, wenn der Leiter-Realm bekannt ist, aber keine Sprache liefert (`"??"`, leer oder kein String). Transiente Fehlschlaege werden nicht gecacht und beim naechsten Render erneut gelesen: fehlgeschlagener oder leerer `C_LFGList.GetSearchResultInfo`-Aufruf, maskierte Info (Secret Value), fehlender `leaderName`, nicht ermittelbarer Realm, fehlender Sprach-Resolver oder ein werfender Sprach-Resolver. Zusaetzlich verwirft der Hook auf `LFGListUtil_SetSearchEntryTooltip` den Cache-Eintrag des betroffenen Ergebnisses, bevor er Flagge und Bonus-Badge neu anwendet; `LFGListSearchPanel_DoSearch` leert den Cache weiter vollstaendig.
- Erforderliche Tests:
  - LFG search-result flag appears once a missing leaderName arrives
  - LFG search-entry tooltip hook re-resolves the cached result flag
  - LI.GetTagForResult uses cached value on repeated lookups

### RULE-SETTINGS-DROPDOWN-ZEILEN-POOL
- Regelnummer: 191
- Status: aktiv
- Zusammenfassung: Das Settings-Dropdown (`SettingsControls.CreateSettingsDropdownSelector`) haelt seine Menuezeilen in einem Pool: `ShowMenu` erzeugt nur Zeilen fuer Indizes, die noch nie existiert haben, zeigt die benoetigten und versteckt ueberzaehlige; `UpdateOptions` verwirft den Pool nicht mehr. `UpdateOptions` schliesst ein offenes Menue nur, wenn sich die Optionsliste tatsaechlich geaendert hat (Laenge oder `value`, `labelKey`, `fallback`, `previewFontPath` einer Zeile); ein Item-Event-Neuaufbau mit unveraenderter Ruhestein-Liste laesst das offene Menue offen.
- Erforderliche Tests:
  - Settings dropdown pools option rows and keeps an open menu across unchanged refreshes
  - Settings item event bursts skip hidden panels and coalesce visible toy updates

### RULE-SETTINGS-DROPDOWN-SCHLIESST-BEIM-AUSBLENDEN
- Regelnummer: 192
- Status: aktiv
- Zusammenfassung: Menue-Frame und Vollbild-Klickfaenger des Settings-Dropdowns haengen an `UIParent` und werden daher nicht mit dem Settings-Canvas versteckt. Der Dropdown-Button haengt per `HookScript("OnHide", ...)` das Schliessen des Menues an; `OnHide` feuert laut warcraft.wiki.gg (UIHANDLER_OnHide) auch, wenn ein Elternframe versteckt wird. Nach ESC bzw. dem Schliessen der Settings sind Menue und Klickfaenger versteckt, sodass der naechste Weltklick nicht verschluckt wird.
- Erforderliche Tests:
  - Settings dropdown menu and click catcher close when the dropdown is hidden

### RULE-ZIELDUNGEON-UEBER-INSTANZ-ID
- Regelnummer: 193
- Status: aktiv
- Zusammenfassung: Ob der Spieler im Zieldungeon steht, wird ausschliesslich ueber Instanz-IDs entschieden: `ctx.CheckIfEnteredTargetDungeon` (`factory/isiLive_factory_secondary_runtime.lua`) und die Teleport-Highlight-Unterdrueckung in `logic/isiLive_highlight.lua` rufen beide `Validators.IsPlayerInChallengeMapInstance` (`core/isiLive_validation_helpers.lua`) auf. Die aktuelle Instanz-ID ist die 8. Rueckgabe von `GetInstanceInfo` ueber `Validators.GetInstanceInfoSafe` und zaehlt nur bei `instanceType == "party"`; die Ziel-Instanz-ID ist die 6. Rueckgabe von `C_ChallengeMode.GetMapUIInfo(<Challenge-Map-ID>)` (rawget, Typpruefung, pcall, Secret-Pruefung vor jeder Operation nach Regel 181) und wird pro Challenge-Map-ID gecacht, Fehlschlaege nicht. Die UiMapID aus `C_Map.GetBestMapForUnit` ist ein dritter ID-Raum und entscheidet nicht mehr. Fehlt eine API, wirft sie oder ist ein Wert maskiert, nil oder nicht positiv, gilt der Spieler als nicht im Zieldungeon (kein Clear, Highlight bleibt). Ingame-Beleg 2026-10-08, Moerdergasse: Challenge-Map-ID 587, `select(8, GetInstanceInfo())` = 2813 = `select(6, C_ChallengeMode.GetMapUIInfo(587))`, `C_Map.GetBestMapForUnit("player")` = 2433; der fruehere Vergleich UiMapID gegen Challenge-Map-ID traf daher nie.
- Erforderliche Tests:
  - Factory target dungeon clear waits for actual player map entry
  - Factory target dungeon clear fires on PLAYER_ENTERING_WORLD and CHALLENGE_MODE_START inside the dungeon
  - Factory target dungeon check ignores a UiMapID that collides with the challenge map ID
  - Factory target dungeon check requires a party instance
  - Factory target dungeon check fails closed when the instance APIs are missing or masked
  - Highlight suppresses the Murder Row teleport only inside instance 2813
  - Highlight ignores a player UiMapID that collides with the target challenge map ID
  - Highlight keeps the teleport when the instance APIs are missing or masked
  - Highlight never reads the player UiMapID

### RULE-LOC-SYNC-INSTANZ-ID
- Regelnummer: 194
- Status: aktiv
- Zusammenfassung: Der `LOC`-Sync-Bucket transportiert die Instanz-ID des Senders als getaggtes Zusatzfeld: `LOC:<UiMapID>:<capturedAt>:<source>[:IN:<Instanz-ID>]`. Feld 2 bleibt die UiMapID aus `C_Map.GetBestMapForUnit("player")` (0 ausserhalb einer Party-Instanz), damit Clients bis 0.9.423 sich unveraendert verhalten; das Suffix `IN:<Instanz-ID>` traegt die 8. Rueckgabe von `GetInstanceInfo` ueber `Validators.GetCurrentPartyInstanceID` und fehlt ausserhalb einer Party-Instanz. Jede LOC-faehige Version (0.9.178 bis 0.9.423) zerlegt die Nachricht per `SplitPayload` in hoechstens 10 Felder und liest nur die Felder 2 bis 4; das Suffix wird dort ignoriert (gleiches Erweiterungsmuster wie das `LT`-Suffix von `TARGET` seit 0.9.249). Die Sende-Deduplizierung beruecksichtigt UiMapID und Instanz-ID. Der Empfaenger speichert die Instanz-ID nur aus einem gueltigen `IN`-Suffix (endliche positive Zahl); ein fehlendes oder fehlerhaftes Suffix speichert keine Instanz-ID, ohne die Nachricht zu verwerfen. Der Roster-Eintrag erhaelt sie als `syncLocInstanceID`. Die Zieldungeon-Markierung (`IsEntryAtTargetDungeon`, `ui/isiLive_roster_panel_render.lua`) vergleicht ausschliesslich Instanz-IDs: die eigene Zeile ueber `Validators.IsPlayerInChallengeMapInstance`, fremde Zeilen ueber `syncLocInstanceID` gegen `Validators.ResolveChallengeMapInstanceID(<Challenge-Map-ID>)`. Weder `C_Map.GetBestMapForUnit(<Einheit>)` noch das Legacy-Feld `syncLocMapID` entscheiden; ein Legacy-Payload ohne `IN`-Suffix markiert niemanden. Mitglieder ohne aktuellen isiLive-Client bleiben daher unmarkiert. Maskierte, fehlende oder nicht positive Werte bleiben unmarkiert (fail-closed). Ingame-Beleg der ID-Raeume siehe Regel 193 (Moerdergasse: Challenge 587, Instanz 2813, UiMapID 2433).
- Ersetzte Festlegung (User-Entscheidung, 2026-10-08): Regel 33 "spieler, die sich bereits im zieldungeon befinden, werden mit einem portal-icon markiert" wurde bisher ueber den Vergleich der UiMapID (`C_Map.GetBestMapForUnit` bzw. LOC-Feld 2) mit der Challenge-Map-ID umgesetzt, der nie korrekt traf. Die Erkennung laeuft jetzt ausschliesslich ueber Instanz-IDs; der Detailblock von Regel 33 bleibt append-only unveraendert.
- Erforderliche Tests:
  - LOC roundtrip marks a member who stands in the target dungeon instance
  - LOC roundtrip leaves a member in another instance unmarked
  - LOC roundtrip ignores a legacy payload without instance ID
  - LOC roundtrip marks the own row only inside the target dungeon instance
  - LOC sender omits the IN suffix outside a party instance
  - LOC IN suffix keeps the legacy fields that older parsers read
  - LOC receiver ignores a malformed IN suffix
  - Roster target location requires existing unit and rejects secret map

### RULE-VIP-DK-SEELENERNTER-SIEBEN-SEKUNDEN
- Regelnummer: 195
- Status: aktiv
- Zusammenfassung: Bei aktivierter Seelenernter-VIP-Option und verifiziertem lokalen Unholy-DK-Cast von DT (1233448) zeigt der Seelenernter-Button direkt nach dem Cast fuer sieben Sekunden ein Kreuz. Seine Warnung vor der naechsten DT-Bereitschaft beginnt sieben Sekunden vor dieser Bereitschaft statt bisher 15 Sekunden; bei lesbarer Restcooldownzeit wird die Verzoegerung als Maximum von 0 und Restzeit minus 7 berechnet, bei dem bereits festgelegten unlesbaren beziehungsweise ungueltigen Cooldown gilt der 45-Sekunden-Ersatzzyklus mit 38 Sekunden Verzoegerung. Putrefy behaelt seinen getrennten 15-Sekunden-Zyklus und Ladungsguard. Die beiden Seelenernter-Phasen und Putrefy besitzen unabhaengige Endtimer; endet eine Phase, bleibt das Kreuz fuer andere aktive Phasen erhalten. Ein neuer DT-Cast ersetzt alle alten Warntimer; abgebrochene alte Callbacks veraendern keinen neuen Warnzustand. Settings-Refreshs aktualisieren die Overlays, ohne Warnfristen zu verschieben. Die bereits bestehenden Klassen-, Spec-, Options-, Button- und Raid-Gates, Overlay-Wiederverwendung, das Schliessen sichtbarer Warnungen bei Kampfende und die 15-Sekunden-Demovorschau bleiben erhalten.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-10): Regel 90 "Beide Warnfenster sind die letzten 15 Sekunden vor DT" gilt nur noch fuer Putrefy; Seelenernter verwendet die zwei beschriebenen Sieben-Sekunden-Phasen. Regel 156 verweist fuer Anzeige und Ausblenden nun auch auf Regel 195. Die alten Detailbloecke bleiben append-only erhalten.
- Erforderliche Tests:
  - VipDkAssist starts Soul Reaper warning after Dark Transformation
  - VipDkAssist holds Soul Reaper for seven seconds before DT and keeps Putrefy at fifteen
  - VipDkAssist replaces the opening hold on recast and preserves an overlapping cooldown warning
  - VipDkAssist reuses one overlay per action button across Dark Transformations
  - VipDkAssist keeps pending warning timer across regen and stops on spec change
  - VipDkAssist preview shows the warning without waiting for the cooldown


### RULE-DK-VIP-MIGRATION-BLIGHTFALL-TRACKER
- Regelnummer: 196
- Status: aktiv
- Zusammenfassung: Die Seelenernter- und Putrefy-Kreuzwarnungen, die DK-Pferdeklang-Stummschaltung und der Ghoul-Reminder werden in isiLive nicht geloescht, sondern mit einem Umzugskommentar deaktiviert. Auch bei gespeicherten aktiven Optionen erzeugt isiLive dafuer keine Timer, Overlays, Ghoul-Frames, Vorschau oder Sound-Mute-/Unmute-Aufrufe. Die bisherigen vier Einstellungen und gespeicherten Werte bleiben fuer die einmalige Uebernahme durch isiBlightfallTracker erhalten; ihre isiLive-Controls sind deaktiviert und zeigen den neuen Einstellungsort an. Nicht-DK-VIP-Funktionen bleiben unveraendert. Die erhaltene DK-Implementierung bleibt explizit durch Regressionstests pruefbar.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-12): Die aktive Runtime-Zustaendigkeit von isiLive aus Regeln 90, 156 und 195 wird durch isiBlightfallTracker abgeloest; die dort dokumentierten Fachregeln und der Code bleiben erhalten.
- Ersetzte Festlegung (Benutzerauftrag, 2026-12-22): "Die bisherigen vier Einstellungen ... bleiben" sichtbar und deaktiviert. Die vier ausgegrauten Checkboxen sind entfernt; an ihrer Stelle steht eine Hinweiszeile (`SETTINGS_VIP_DK_MOVED`), die die vier Hilfen und isiBlightfallTracker nennt. Gespeicherte Werte und der Code der Hilfen bleiben erhalten.
- Erforderliche Tests:
  - VipDkAssist migration disables all DK VIP helpers without deleting them
  - VipDkAssist starts Soul Reaper warning after Dark Transformation
  - VipDkAssist holds Soul Reaper for seven seconds before DT and keeps Putrefy at fifteen
  - Settings panel exposes VIP guest sound toggle and applies astral aurochs muting

### RULE-RESYNC-TITELLEISTE
- Regelnummer: 197
- Status: aktiv
- Zusammenfassung: Re-Sync ist ein 20-Pixel-Icon-Button (`UI-RefreshButton`) in der Titelleiste direkt links neben dem Einstellungsbutton (x = -68). Er ist nur in M und M+ sichtbar; dort ruecken die Modus-Buttons M+/H/V um 22 Pixel nach links (-134/-112/-90). In H und V bleibt er ausgeblendet und die Modus-Buttons behalten ihre Plaetze (-112/-90/-68), weil die V-Breite von 150 Pixeln keinen weiteren Titel-Button traegt. Waehrend der 10-Sekunden-Sperre zeigt der Button die Restsekunden anstelle des Icons. Das Titel-Textbudget reserviert 182 statt 160 Pixel fuer die rechten Titel-Buttons.
- Erforderliche Tests:
  - Horizontal mini mode arranges management buttons and helper icons in slim rows
  - Architecture main-frame title bar applies a toolbar-safe text budget

### RULE-MPLUS-TIMER-RELOAD-RECOVERY
- Regelnummer: 198
- Status: aktiv
- Zusammenfassung: Ein frisch geladener M+-Timer prueft bei `PLAYER_ENTERING_WORLD` die aktive ChallengeMapID ueber die Live-API. Nur eine lesbare positive ganzzahlige MapID startet die Wiederherstellung von Keylevel, Zeitlimit, verstrichener Zeit und Todesdaten aus den jeweiligen Live-APIs. Fehlende, fehlerhafte, maskierte oder ungueltige Daten bleiben unresolved; eine spaetere Weltbetretung darf die Map-Aufloesung erneut versuchen. Ein bereits laufender Timer wird dabei nicht neu gestartet. Nach `CHALLENGE_MODE_COMPLETED` oder `CHALLENGE_MODE_RESET` bleibt die Wiederherstellung fuer die laufende Sitzung gesperrt; ein neues `CHALLENGE_MODE_START` startet weiterhin einen neuen Run.
- Praezisierung (2026-11-04, Audit-Runde 7, G-1): Der synthetische Reset beim Verlassen der Party-Instanz (`CHALLENGE_MODE_RESET` mit Grund `PARTY_INSTANCE_EXIT`) raeumt die Timer-Anzeige weg, sperrt die Wiederherstellung aber nicht, wenn der Run beim Verlassen noch lief: Beim Wiederbetreten des laufenden Keys stellt das naechste `PLAYER_ENTERING_WORLD` den Timer ueber die Live-APIs wieder her, da `CHALLENGE_MODE_START` nicht erneut feuert. Ein echtes `CHALLENGE_MODE_RESET`, `CHALLENGE_MODE_COMPLETED` oder das Betreten einer Instanz ohne aktiven Key sperren die Wiederherstellung weiterhin. Die Todesuebersicht wird beim Verlassen weiter zurueckgesetzt (keine Rekonstruktion pro Spieler moeglich).
- Erforderliche Tests:
  - R7 G-1 the M+ timer comes back when the player walks back into a running key
  - R7 G-1 a real reset or completion after walking out still clears the run for good
  - mplus_timer: reload restores an active key from live APIs without a start event
  - mplus_timer: reload recovery rejects unresolved active maps and retries on later world entry
  - mplus_timer: reload recovery keeps masked and invalid timer fields unresolved
  - mplus_timer: world entry never resurrects a completed or reset run from stale APIs
  - mplus_timer: PLAYER_ENTERING_WORLD is a no-op while the key is still running
  - mplus_timer: IsRunning follows the key lifecycle without sampling the elapsed time
  - mplus_timer: reload recovery skips a finished run that still reports its map

### RULE-MARK-ROLES-TARGETEXACT-KAMPF-LAYOUT
- Regelnummer: 199
- Status: aktiv
- Zusammenfassung: Das Mark-T/H-Makro verwendet je Rolle `/cleartarget`, `/targetexact <name[-realm]>`, `/tm [exists] <n>` und `/targetlasttarget`. `/targetexact` verhindert, dass ein im Kampf veraltetes Makro einen anderen Spieler mit gleichem Namensanfang trifft; `/targetlasttarget` stellt nach jedem Block sofort das eigene Ziel wieder her. Links- und Rechtsklick-Makro entstehen in einem Durchlauf. Wird im Kampf auf V oder H umgeschaltet, setzt `SetCombatShrouded` den Secure-Button auf Alpha 0 und legt einen mausaktiven, nicht geschuetzten Blocker darueber; der Layout-Replay nach dem Kampf blendet den Button regulaer aus und entfernt Blocker und Alpha-Abdeckung. Im Raid bleibt die Main-UI aus (Regel 11); der Raid-Render leert nur Zeilen und Makro.
- Ersetzte Festlegung (User-Entscheidung, 2026-10-17): `/target <name>` aus CLAUDE.md ("Role-marker click feature") wird durch `/targetexact <name>` ersetzt.
- Erforderliche Tests:
  - Mark-T/H marks tank and healer by character name (not unit token)
  - Mark-T/H skips a missing role and drops the macro without tank or healer
  - TAINT: Mark roles layout defers protected mutations and drains the latest mode after combat

### RULE-TESTMODUS-KAMPF
- Regelnummer: 200
- Status: aktiv
- Zusammenfassung: `EnterFullDummyPreview`, der Standard-Testmodus-Schalter und der Demo-Schalter lehnen den Start waehrend Kampf-Lockdown mit der lokalisierten Meldung `ERR_COMBAT_TEST` ab und bauen kein Dummy-Roster. `PLAYER_REGEN_DISABLED` beendet einen aktiven Testmodus ueber `ExitTestModeForCombat`: das Event feuert unmittelbar vor dem Lockdown, die Vorschau wird vollstaendig bereinigt, die Main-UI bleibt offen und zeigt wieder das echte Roster. Eine Exit-Anfrage waehrend des Lockdowns bleibt wirkungslos (Regel 57).
- Erforderliche Tests:
  - TestMode refuses to start any preview during combat lockdown
  - TestMode combat-start exit cleans up the preview but keeps the main frame open
  - PLAYER_REGEN_DISABLED ends an active test mode through the combat exit only
  - TestMode exit in combat preserves the entire preview without cleanup callbacks

### RULE-LFG-HOOKS-STATISCHE-EVENTS
- Regelnummer: 201
- Status: aktiv
- Zusammenfassung: `ui/isiLive_lfg_view_hooks.lua` registriert `ADDON_LOADED`, `LFG_LIST_SEARCH_RESULT_UPDATED`, `PLAYER_SPECIALIZATION_CHANGED` und `LFG_LIST_SEARCH_RESULTS_RECEIVED` einmalig im Main Chunk auf einem Frame. Die Zweige bleiben wirkungslos, bis `HookSearchPanel` gelaufen ist; `HookSearchPanel` ist idempotent und registriert keine Events, und `RegisterWhenAvailable` merkt sich den Hook nur fuer das Blizzard_LFGList-`ADDON_LOADED` vor.
- Erforderliche Tests:
  - Inspect partial replies preserve known stats and retry until complete including zero score
  - LFG view hooks register every event statically at load and never again on hook
  - LFGFlags.Register defers HookSearchPanel until Blizzard_LFGList loads

### RULE-MITSPIELER-SPEC-ROLLENWECHSEL
- Regelnummer: 202
- Status: aktiv
- Zusammenfassung: `PLAYER_SPECIALIZATION_CHANGED` fuer `party1` bis `party4` verwirft den Spec- und Spec-Rollen-Cache dieses Mitspielers (`Inspect.InvalidateMember`) und inspiziert nur ihn erneut; andere Unit-Tokens loesen nichts aus. Die Rolle aus der zuletzt inspizierten Spec wird pro GUID gecacht und hat Vorrang vor `UnitGroupRolesAssigned`: Der Roster-Neuaufbau bei `GROUP_ROSTER_UPDATE` und `PLAYER_ROLES_ASSIGNED`/`ROLE_CHANGED_INFORM` behalten sie, damit ein Heiler, der ohne neue Gruppenrolle in eine Schadens-Spec wechselt, als DD gilt und Mark-T/H ihn nicht als Heiler markiert. Ohne inspizierte Spec gilt die zugewiesene Gruppenrolle; aendert sie sich, wird der Mitspieler neu inspiziert. Fuer den lokalen Spieler bleibt die eigene Spec-Rolle massgeblich.
- Erforderliche Tests:
  - Inspect re-inspects a party member whose spec changed instead of reusing the cached spec
  - Party role and spec switches re-inspect only the affected member

### RULE-STATSBOX-SPALTEN-VOLLE-TEXTBREITE
- Regelnummer: 203
- Status: aktiv
- Zusammenfassung: Die inhaltsangepasste Statsbox-Breite misst Label-, Wert- und Prozentspalte mit `GetUnboundedStringWidth`, weil `GetStringWidth` bei gesetzter Spaltenbreite nur die abgeschnittene Breite liefert und die Spalte so nie wachsen koennte; ohne diese API bleibt `GetStringWidth` der Fallback. Alle Statsbox-Texte sind einzeilig (`SetWordWrap(false)`), damit ein langer Wert die Zeile nicht nach oben verschiebt. Eine Meisterschaft von `(122.23%)` erscheint vollstaendig, und die Box wird entsprechend breiter. In restricted Content (laufender Key) gibt die Statsbox maskierte Stat-Werte unveraendert zur Anzeige weiter; deren Textbreite ist dann ebenfalls maskiert und nicht messbar. Fuer eine solche Wert- oder Prozentspalte reserviert die Box die Breite einer Klartext-Vorlage (`88888` bzw. `(888.88%)`), gemessen an einem unsichtbaren FontString im selben Font, statt auf die alte Spaltenbreite zurueckzufallen.
- Erforderliche Tests:
  - StatsBox widens the percent column for a mastery above 100 percent instead of clipping it
  - StatsBox reserves the template width when a secret percent text cannot be measured


### RULE-LFG-EIGENE-SAISON-BESTLEISTUNG
- Regelnummer: 204
- Status: veraltet
- Zusammenfassung: Neben der Leiterbestleistung von Premade Groups Filter zeigt isiLive hellblau `Du: +N` fuer die hoechste abgeschlossene Stufe des aktuellen Charakters im selben Dungeon der laufenden Saison; Quelle ist `C_MythicPlus.GetSeasonBestForMap` mit eindeutig ueber Activity-IDs aufgeloester Challenge-Map-ID. Zeitueberschrittene Abschluesse zaehlen mit. Zwei leere Bestlauf-Ergebnisse erscheinen als `Du: -`; fehlende, maskierte, fehlerhafte oder mehrdeutige Daten erzeugen keinen Zusatz. Wiederverwendete PGF-Zeilen behalten genau einen Zusatz ohne anwachsende Breite; die Rollensymbole behalten ihren Platz. Ohne verifizierte PGF-Ratingzeile bleibt die Erweiterung aus.
- Abgeloest durch Regel 205 auf Benutzerwunsch: eigene Anzeige statt Leitervergleich.
- Erforderliche Tests:
  - LFG personal best uses the highest completed current-season dungeon level
  - LFG personal best leaves unavailable ambiguous and secret data unresolved
  - LFG personal best replaces only the PGF leader level and survives disabled rating info


### RULE-LFG-EIGENE-BESTLEISTUNG-OHNE-PGF
- Regelnummer: 205
- Status: aktiv
- Zusammenfassung: isiLive zeigt in jeder eindeutig aufgeloesten M+-Suchzeile die eigene beste Dungeon-Stufe der laufenden Saison als hellblaues `Du: +N` in einer eigenen rechtsbuendigen Region. Die Anzeige funktioniert ohne PGF und bei ausgeschalteter PGF-Wertungsanzeige. Bei aktivem PGF wird nur dessen Leiter-Stufenzeile ausgeblendet; seine Gesamtwertung bleibt unveraendert. Die Datenquelle und Auswertung entsprechen Regel 204: aktueller Charakter; liegen ein Lauf in der Zeit und ein zeitueberschrittener Lauf vor, gilt wie im Blizzard-Mythic+-Reiter der mit der hoeheren `dungeonScore` (ohne lesbare Wertung der Lauf in der Zeit), ein zeitueberschrittener Lauf allein zaehlt mit; kein Bestlauf erscheint als `Du: -`, unbekannte oder mehrdeutige Daten bleiben unsichtbar. Wiederverwendete Suchzeilen aktualisieren die eigene Anzeige auch ohne Mouseover, erzeugen keine doppelten Regionen und stellen bei fehlenden Daten die Dungeonname-Breite wieder her; Gruppentitel und Rollensymbole bleiben unveraendert.
- Erforderliche Tests:
  - LFG personal best uses the best-scoring current-season run like the Blizzard M+ tab
  - LFG personal best leaves unavailable ambiguous and secret data unresolved
  - LFG personal best renders without PGF and clears recycled unresolved rows
  - LFG personal best replaces only the PGF leader level and survives disabled rating info
  - LFG personal best refreshes recycled Blizzard rows without PGF or mouseover


### RULE-ROSTER-NAME-MARKER-PASSEN
- Regelnummer: 206
- Status: aktiv
- Zusammenfassung: Die Namenszelle misst ihre volle Textbreite (`GetUnboundedStringWidth`, sonst `GetStringWidth`). Ueberschreiten Name und Marker die Namensspalte, kuerzt isiLive den Namen zeichenweise (UTF-8-sicher), bis alles passt; die Marker bleiben vollstaendig sichtbar und die FontString-Abschneidung mit "..." tritt nicht mehr auf. Unveraenderte Zeilen verwenden den gekuerzten Text ohne erneute Messung; ohne messbare Breite bleibt der volle Text stehen.
- Erforderliche Tests:
  - Roster name shortens a long name so its markers fit the name column


### RULE-EINLADUNG-NAVIGATION-ZONE
- Regelnummer: 207
- Status: aktiv
- Zusammenfassung: Die Karte "Einladung angenommen" haengt unter der Zeile "Leiter" (ohne Leiter unter "Dungeon") eine Zeile "Navigation" an. Ihr Wert ist die vom Client gelieferte, bereits lokalisierte Zone des Ziel-Dungeons, ohne Eingangskoordinaten. Quelle ist zuerst der gepflegte `entrance`-Eintrag des Saison-Manifests (UiMapID, Koordinaten, Ersatznamen `zoneNames` je Sprache, enUS Pflicht); der angezeigte Zonenname kommt dabei aus `C_Map.GetMapInfo(uiMapID)` in Clientsprache. Nur Dungeons ohne Manifest-Eintrag nutzen die API-Kette: Challenge-Map-ID -> Instanz-ID (`C_ChallengeMode.GetMapUIInfo`) -> Journal-Instanz (`C_EncounterJournal.GetInstanceForGameMap`) -> zuerst Elternzone der `dungeonAreaMapID` aus `EJ_GetInstanceInfo`, sonst Suche des Eingangspins (`C_EncounterJournal.GetDungeonEntrancesForMap`) ueber alle Zonen unter Azeroth (946). Ungueltige `entrance`-Eintraege sind Manifest-Fehler. Aufgeloeste Zuordnungen werden zwischengespeichert, fehlgeschlagene nicht. Belegt der Dungeon einen Slot des Saison-Portalnavigators, folgt in einer eigenen Zeile der lokalisierte Satz `INVITE_ACCEPTED_NOTICE_NAVIGATION_PORTAL_FMT` (deDE "Nutze das Portal in der %s", enUS "Use the portal in %s", frFR/ruRU/trTR artikelneutral) mit dem Portalraum (Name aus `C_Map.GetMapInfo` der Hub-Zone ohne fuehrendes "Die ", sonst erster Manifest-Zonenname); ohne Slot entfaellt der Hinweis. Die Feldzeile bricht um, und Kartenhoehe sowie Teleport-Button wachsen mit der zusaetzlichen Zeile. Fehlende, maskierte oder fehlerhafte Daten blenden die Zeile aus; die Karte bleibt sonst unveraendert.
- Erforderliche Tests:
  - Dungeon location scans zone entrances when the journal has no dungeon area map
  - Dungeon location uses the parent zone of the dungeon area map first
  - Dungeon location keeps the parent zone without coordinates when no entrance pin exists
  - Dungeon location stays unresolved for unknown, masked or failing data
  - factory_controllers: RenderAcceptedInviteNotice adds the dungeon zone as navigation row below the dungeon
  - Dungeon location uses the curated season entrance with the client zone name
  - Dungeon location has a valid curated entrance for every active season dungeon
  - Dungeon location mentions the season portal room only for dungeons with a portal there
  - Center notice rich layout grows the card for a two-line navigation value

### RULE-MPLUS-KILLTRACKER-TIME-PACE
- Regelnummer: 208
- Status: aktiv
- Zusammenfassung: Der M+-Killtracker zeigt, ob der aktive Key in der Zeit liegt. Das Modul `game/isiLive_time_pace.lua` (`TimePace`) bekommt dieselben geprueften Szenario-Snapshots wie `ForcesPace` von `KillTrack` (`Observe`, sowie `BeginRun`/`CommitRun`/`DiscardRun` ueber denselben Lebenszyklus) und liest verstrichene Zeit, Zeitlimit und Keystufe aus `MplusTimer`; die einzige eigene Blizzard-Abfrage ist `C_ChallengeMode.GetChallengeCompletionInfo()` beim Commit, jedes Feld ueber `ReadPlainNumber`/`ReadPlainBoolean`. Fortschritt ist eine Zahl von 0 bis 1: `0,5 * Forces-Prozent/100 + 0,5 * tote Bosse/Bossanzahl`; er haengt nicht von der Killreihenfolge ab, daher wird auch ein nach Reload aufgenommener Run verglichen. Lernen: Ab `CHALLENGE_MODE_START` wird bei jedem Fortschrittszuwachs von mindestens 0,002 oder einem neuen Bosskill ein Sample (ganze Sekunden, Fortschritt auf vier Nachkommastellen, beide Reihen monoton, hoechstens 600) aufgezeichnet. Bei `CHALLENGE_MODE_COMPLETED` wird nur gespeichert, wenn der Run ab Start verfolgt wurde, beim ersten aufgeloesten Bossstand kein Boss tot war, Season, Map und Keystufe aufgeloest sind und die Completion-Info `onTime == true`, eine positive Zeit sowie dieselbe Map und Keystufe meldet; das letzte Sample ist die Completion-Zeit in Sekunden mit Fortschritt 1. Je Season, Dungeon und Keystufe bleibt der langsamste getimte Run (laengste Dauer), ein schnellerer aktualisiert nur `lastSeen`. `CHALLENGE_MODE_RESET` verwirft den Run, ein Run ohne Start in dieser Sitzung wird nie gelernt. Speicher: `IsiLiveDB.timePace[seasonID][mapID][keyLevel] = { duration, times, progress, lastSeen }`, im Schema Tabelle mit Default `{}` und hoechstens 20 Seasons; je Dungeon hoechstens 30 Keystufen, beim Ueberlauf faellt die am laengsten nicht gesehene. Eintraege werden beim Lesen geprueft (positive Dauer, 2 bis 601 gepaarte Samples, Zeit nicht fallend, Fortschritt streng steigend und hoechstens 1); ungueltige werden ignoriert. Anzeige: Mit gueltiger Referenz fuer die laufende Keystufe ist das Ergebnis verstrichene Zeit minus Referenzzeit beim aktuellen Fortschritt (linear zwischen den umgebenden Samples interpoliert); die Anzeige zeigt die Prognose minus Zeitlimit als Badge (siehe unten). Ohne Referenz, ab 5 % Fortschritt und 60 Sekunden, zeigt dieselbe Badge die Prognose minus Zeitlimit (Modus `projection`). Die Prognose ist der Median der vorhandenen Endzeit-Schaetzungen, bei gerader Anzahl der Mittelwert der beiden mittleren: (1) gesamter Run: verstrichene Zeit / Fortschritt; (2) rollendes Tempo: verstrichene Zeit + (1 - Fortschritt) * dt / dp ueber die letzten 240 Sekunden, ab dem aeltesten Punkt im Fenster, nur mit mindestens 120 Sekunden abgedecktem Verlauf und dp > 0; (3) Zeitkurve: verstrichene Zeit / Kurvenanteil beim aktuellen Fortschritt, aus `data/isiLive_time_seed.lua` (Median knapp getimter Keys als Anteil der Laufzeit je Fortschrittsstufe), nur mit gueltiger Kurve und Anteil > 0. Der Verlauf fuer das rollende Tempo (verstrichene Zeit, Fortschritt) entsteht in `Observe` bei jedem Fortschrittszuwachs von mindestens 0,002 oder einem neuen Bosskill, fuer jeden Run einschliesslich nach Reload aufgenommener, liegt nur im Speicher, faellt nach 240 Sekunden heraus und umfasst hoechstens 600 Punkte. Bei Fortschritt 0 oder 1, ohne laufenden Timer, ohne aktiven Run oder bei ausgeschaltetem Setting bleibt die Anzeige leer. Kampf: Im Pull laeuft die Zeit weiter, der Fortschritt steigt aber erst mit den Kills; die Live-Antwort wuerde Richtung rot laufen und zurueckspringen (WCL-Nachrechnung von 216 getimten Keys +12 bis +20, 24 je Stufe, alle acht Dungeons, 2026-11-13: im Median +260 Sekunden Drift ueber einen Pull ab 3 Minuten, maximal ueber 34 Minuten; Pulls ab 3 Minuten: 72 bei +12-14, 124 bei +15-17, 196 bei +18-20). Deshalb uebernimmt `KillTrack` bei `PLAYER_REGEN_DISABLED` im aktiven Key die Antwort beim Pull (`TimePace.PauseStatus`, Status mit `paused = true`; ohne Antwort beim Pull bleibt die Anzeige leer, bis der erste Kill eine Antwort liefert, die dann Basis wird) und gibt erst nach dem 2-Sekunden-Nachlauf nach `PLAYER_REGEN_ENABLED` wieder die Live-Antwort frei (`TimePace.ResumeStatus`), weil das letzte Kriterien-Update oft verspaetet kommt; ohne `C_Timer` sofort bei Kampfende. Waehrend des Kampfs bewegt sich die Antwort nur bei einem Fortschrittszuwachs (Kill-Prozent-Tempo, User-Entscheidung 2026-11-13): Prognose = Prognose beim Pull + Kampfzeit bis zu diesem Kill - Fortschrittszuwachs im Kampf * Zeit je Fortschritt beim Pull ((Prognose beim Pull - Zeit beim Pull) / (1 - Fortschritt beim Pull)); in Referenz-Modus wird `delta`, sonst `projected` um diesen Betrag verschoben. Zwischen zwei Kills bleibt sie stehen. In derselben Nachrechnung: mittlerer Fehler zur echten Endzeit 97 Sekunden (eingefroren 98, live mitlaufend 161), in Pulls ab 3 Minuten 87 (eingefroren 92; +12-14: 61 zu 74, +15-17: 78 zu 86, +18-20: 100 zu 100), Schieflage +6 Sekunden, Drift ueber einen langen Pull im Median +23 Sekunden. Ein Pull innerhalb des Nachlaufs startet mit dem neuen Stand erneut, ein aelterer Nachlauf beendet den Kampfzustand eines neueren Pulls nicht. `BeginRun`, `CommitRun` und `DiscardRun` heben ihn auf. Die Badge sieht im Kampf aus wie ausserhalb (Zustandsfarbe, weisser Text); das graue Pause-Zeichen vom 2026-11-06 entfaellt, weil der Wert nicht mehr eingefroren ist. Die Setting-Beschreibung beschreibt das Kill-Tempo in allen fuenf Sprachen. Das Lernen nutzt im Kampf unveraendert die echte Timer-Zeit. Ein Kampf, der schon vor einem Reload lief, wird nicht als Kampf behandelt. Die Demo zeigt `IN TIME 1:12` (enUS `ON TIME 1:12`). Der Demo-Modus schaltet `timePaceEnabled` fuer die Dauer der Vorschau ein und stellt den vorherigen Wert beim Verlassen wieder her, damit Zeitstreifen und Zeit-Abweichung immer sichtbar sind. Zusaetzlich legt die Kill-Zeile die verbrauchte Zeit auf den Forces-Balken: ein 3 Pixel hoher Streifen am unteren Balkenrand zeigt den verbrauchten Anteil des Zeitlimits in der Farbe der erreichbaren Truhenstufe aus dem Timer-Block (`MPLUS_GRADE3_FILL`/`2`/`1`, Ueberzeit `MPLUS_OVERTIME_FILL`), und der Bereich zwischen Forces-Ende und Zeit-Ende ist volle Hoehe getoent, `MPLUS_PACE_AHEAD_GAP` (gruen) wenn die Forces vorne liegen, `MPLUS_PACE_BEHIND_GAP` (rot) wenn die Zeit vorne liegt; unter 1 Pixel Differenz entfaellt die Toenung. Die Werte kommen aus dem Timer-Snapshot, den der Timer-Block ohnehin einmal pro Sekunde liest (`UpdateCdTrackerRow` gibt ihn zurueck, `UpdateKillTrackTimeOverlay` uebernimmt ihn), es gibt keine zweite Timer-Abfrage. Ohne laufenden Key, ohne aktiven Killtracker oder bei ausgeschaltetem `timePaceEnabled` ist der Overlay verborgen. Badge: ein 14 Pixel hoher Frame rechtsbuendig auf dem Overlay-Frame ueber dem Balken (eine Frame-Ebene darueber, unter dem Key-Ende-Banner) und damit ueber Fuellung, Toenung und Zeitstreifen, Breite aus Textbreite plus 4 Pixel Rand je Seite. Der Text ist 11-Punkt-Outline ohne Vorzeichen: Zustandswort plus Abstand in ganzen Sekunden (`m:ss`). Liegt der gerundete Abstand bei hoechstens 30 Sekunden (beide Richtungen), ist der Zustand `tight` (`TIME_PACE_TIGHT_FMT`, deDE `KNAPP %s`, gelb `MPLUS_TIME_PACE_TIGHT_BG`), sonst vor dem Limit `ontime` (`TIME_PACE_ONTIME_FMT`, deDE `IN TIME %s`, gruen `MPLUS_TIME_PACE_ONTIME_BG`) und dahinter `late` (`TIME_PACE_LATE_FMT`, deDE `ZU LANGSAM %s`, rot `MPLUS_TIME_PACE_LATE_BG`); live ist der Text weiss (`WHITE_RGB`), ohne Antwort ist die Badge verborgen; die Box-Geometrie bleibt unveraendert. Der Refresh-Ticker (Regel 150) meldet zusaetzlich, wenn sich der angezeigte Wert in ganzen Sekunden aendert, und prueft das erst, wenn sich sonst nichts geaendert hat; `TimePace.GetStatus` und `MplusTimer.GetTimerData` werden dafuer ohne zusaetzliches `pcall` aufgerufen. Setting: `timePaceEnabled` in der Display-Sektion direkt nach dem Forces-Tempo, Muster A, wirkt sofort ueber dieselbe Killtracker-Aktualisierung wie `forcesPaceEnabled` und wird von `Restore display defaults` zurueckgesetzt; gelernt wird weiter. Label und Beschreibung liegen in allen fuenf Sprachdateien. Die Einteilung des Badges (`ontime`/`tight`/`late`, knapp bis 30 Sekunden auf ganze Sekunden gerundet) liegt als `TimePace.ClassifyDelta` im Modul; die Anzeige ruft sie auf und zeigt ohne sie nichts. Bei eingeschaltetem Runtime-Log (Stufe normal, `TimePace.SetTraceLogger` aus der Factory) schreibt `TimePace` Zeilen `[TIMEPACE] reason=... mode=... verdict=... gap=... forecast=... limit=... elapsed=... progress=... forces=... bosses=k/n whole=... rolling=... curve=... paused=... key=... learn=...` bei Pull-Start (vor dem Einfrieren), Pull-Ende (nach dem Freigeben), Bosskill (auch im Pull, dann `paused=true`) und Wechsel des angezeigten Urteils, nie pro Tick; alle drei Schaetzungen stehen in beiden Modi in der Zeile (`nil`, wenn eine fehlt). Run-Start, Reset und Run-Ende schreiben je eine Zeile `reason=run_start|run_discard|run_end` mit Karte, Keystufe, Lernzustand, Sample-Zahl und dem Lernergebnis `stored`. Der Trace liest nur; die Antwort ist mit und ohne Log dieselbe. Glaettung des Worts (C3, Benutzerentscheidung 2026-11-12: stabil vor schnell; kalibriert am geloggten +14 vom selben Tag, dessen Prognose sich zwischen zwei Pulls um bis zu ~230 Sekunden bewegte): `TimePace` fuehrt das gezeigte Urteil (`status.verdict`, `ontime`/`tight`/`late`) als Zustand; die Anzeige uebernimmt es und klassifiziert nur einen Status ohne Urteil (Demo) selbst. Die erste Antwort eines Runs setzt es; danach aendert es sich nur an einem Kontrollpunkt -- Pull-Ende (`ResumeStatus`), Bosskill und, in einem Kampf ab 90 Sekunden (`COMBAT_CHECKPOINT_AFTER`), jeder Kill -- und nur, wenn die Prognose 30 Sekunden ueber die ueberquerte Grenze hinaus liegt (`VERDICT_HYSTERESIS`): von on time nach knapp erst ab 0 Sekunden, nach zu langsam erst ab +60, zurueck nach on time erst ab -60 und von zu langsam nach knapp erst ab 0; ein Sprung ueber zwei Stufen braucht dieselben +60/-60. Zwischen den Kontrollpunkten bewegt sich nur die Sekundenzahl. Die Kill-Kontrollpunkte im Kampf erhoehen die Wortwechsel in der WCL-Nachrechnung (216 Keys) von 1,40 auf 1,91 je Key und senken die Zeit mit falschem Wort von 39,8 auf 38,0 % (Schwelle 60 s: 2,14 / 37,6 %, 120 s: 1,82 / 38,2 %); ein Kill-Kontrollpunkt im Kampf schreibt hoechstens alle 15 Sekunden eine `[TIMEPACE]`-Zeile `reason=pull_kill`. Sind die Forces bei 100 % und nur noch der letzte Boss uebrig, aendert sich das Wort bis zu dessen Kill nicht (dort steht der Fortschritt still und die Prognose driftete im Log um fast drei Minuten). Die `[TIMEPACE]`-Zeile traegt zusaetzlich `shown=` (gezeigtes Urteil) neben `verdict=` (Rohwert) und `shownGap=` (Abstand der im Kampf gezeigten Antwort, sonst `nil`).
- Erforderliche Tests:
  - TimePace accumulates small forces steps and compares an identical replay without false delay
  - TimePace stores a timed run as the reference for its dungeon and key level
  - TimePace keeps the slowest timed run per level and ignores untimed runs
  - TimePace does not learn a reset, mismatched or already started run
  - TimePace ignores a corrupt stored reference and falls back to the projection
  - TimePace projects the finish time from forces and bosses without a reference
  - TimePace moves the shown pace during a fight only on kills, at the pull's kill tempo
  - TimePace chain pull: fast kills lower the forecast, kills change the word only after 90 s
  - TimePace fight that starts before the first answer takes its base from the first kill
  - TimePace refreezes a chained pull and drops the pause with the run
  - TimePace compares against the reference at the same progress
  - TimePace stays on time behind a faster reference that leaves room to the limit
  - TimePace gives no reference answer before the first kills count
  - TimePace counts the dungeon's time curve into the forecast until a reference exists
  - TimePace forecasts the median of whole run, rolling tempo and curve
  - TimePace leaves the rolling tempo out until it covers two minutes
  - TimePace keeps the rolling tempo for a run picked up after a reload
  - TimePace median keeps one wild estimate out of the forecast
  - TimePace uses the projection for a key level without a reference
  - TimePace compares a run picked up after a reload but does not learn it
  - UpdateKillTrackRow shows the reference forecast as an on time / close / too slow badge
  - UpdateKillTrackRow shows the forecast delta, and clears it outside a run or when off
  - Kill row overlays spent time on the forces bar and tints the gap by who leads
  - Kill row time overlay hides without a running key or with time pace off
  - Settings time-pace toggle is default-on, persists and refreshes the kill row
  - Factory test mode populates timer, cooldown and kill-track demo data
  - Settings panel hides disabled legacy display and behavior controls
  - TimePace traces pulls, boss kills, verdict changes and run ends, never per tick
  - TimePace writes no trace and shows the same answer while the runtime log is off
  - TimePace verdict changes only at checkpoints, past the hysteresis, and holds for the last boss

### RULE-MPLUS-TTK-ZIEL
- Regelnummer: 209
- Status: aktiv
- Zusammenfassung: Gegnerleben ist im Key ein Secret Value; Lua darf es weder vergleichen noch verrechnen (auch `== nil` nicht). `game/isiLive_ttk.lua` (`TTK`) schaetzt die Restlebensdauer des Ziels deshalb mit `t * p / (1 - p) - d` (auf 0 bis 999 s begrenzt), wobei t die lesbare Zeit vom Uhrstart des Ziels bis zu seinem letzten Treffer, d die Zeit seit diesem Treffer und p der Secret-Lebensanteil ist. Der Lebensanteil aendert sich nur bei Treffern; gemessen wird das Tempo daher beim letzten Treffer (letztes `UNIT_HEALTH` der Ziel-Nameplate oder der Einheit `target`), dazwischen zaehlt die Anzeige gleichmaessig herunter statt bis zum naechsten Treffer anzusteigen (Saegezahn). Die Formel wird bei jedem Update aus den lesbaren t und d als Curve mit festen Stuetzstellen (p = 0 bis 0,98, dicht bei 1; 0,99 und 1 auf 999 s gedeckelt) gefuellt, `UnitHealthPercent("target", false, curve)` wertet sie im Client mit dem nicht vorhergesagten Secret-Lebensanteil aus (er aendert sich genau mit den `UNIT_HEALTH`-Events), und das Ergebnis geht unveraendert an `FontString:SetFormattedText`. Erfolg und Wert werden getrennt zurueckgegeben, damit kein Vergleich auf dem Secret noetig ist. Uhren (alle aus `GetTime()`): Ist das Ziel `boss1` bis `boss5` (lesbares `UnitIsUnit`) und laeuft ein Encounter, zaehlt ab `ENCOUNTER_START`; sonst ab dem ersten `UNIT_HEALTH` der Ziel-Nameplate im Kampf (erster Schaden auf genau diesen Mob, Token zuerst ueber `C_NamePlate.GetNamePlateForUnit("target").namePlateUnitToken`; liefert das im Key nichts, wird unter den ueber `NAME_PLATE_UNIT_ADDED`/`_REMOVED` gefuehrten sichtbaren Nameplates die gesucht, fuer die das lesbare `UnitIsUnit("target", token)` wahr ist, und ohne Treffer werden wie beim Vollscan der Forces-Overlays die festen Tokens `nameplate1` bis `nameplate40` geprueft, neu aufgeloest nur nach Ziel- oder Nameplate-Wechsel), `NAME_PLATE_UNIT_ADDED`/`_REMOVED` loeschen die Uhr eines wiederverwendeten Tokens; ohne eigene Uhr zaehlt ab `PLAYER_REGEN_DISABLED`. Liegen weniger als drei Sekunden zwischen Uhrstart und letztem Treffer, zeigt die Anzeige einen Platzhalter. Angezeigt wird nur im Kampf, in einem laufenden Key (`MplusTimer.IsRunning()`), bei eingeschaltetem Setting und fuer ein existierendes, angreifbares, lebendes Ziel (lesbare `UnitExists`/`UnitCanAttack`/`UnitIsDead`), und mit dem Setting `ttkImportantOnly` (Muster A, Default an, direkt unter `ttkEnabled`) nur fuer wichtige Gegner aus Spieldaten statt Nameplate-Farben: Bosseinheit, `worldboss` oder effektives Level -1; sonst nur Elite (`elite`/`rareelite`) mit effektivem Level ueber dem des Spielers, `UnitIsLieutenant` oder Mana (`UnitHasPowerType(..., Mana)`); der Testmodus ignoriert diesen Filter; sonst werden alle Anzeigen einmal geleert. Ein Ticker aktualisiert zweimal pro Sekunde (alle 0,5 s) nur waehrend eines Key-Kampfes; die Curve wird einmal pro Update gefuellt und ausgewertet und nur das Setzen pro Anzeige geschuetzt; die festen Unit-Abfragen laufen ohne `pcall`, damit das M+-Regressionsbudget unveraendert bleibt. `TTK` hat ein eigenes Event-Frame, das `TTK.Install()` aus der Factory beim Laden anlegt (nie aus einem geschuetzten Dispatch); `UNIT_HEALTH` wird nur waehrend eines Key-Kampfes registriert und nach dem Kampf wieder abgemeldet. Anzeigen: `ui/isiLive_ttk_nameplate.lua` setzt den Text `<n>s` zentriert in die Lebensleiste der Ziel-Nameplate, auf eine dunkle, halbtransparente Plakette (Alpha 0,65), deren Groesse nur aus der Schriftgroesse folgt (die Textbreite eines Secret-Werts ist nicht messbar), in der Forces-Overlay-Schrift plus 2 Punkte; aufsteigende Schadenszahlen ueber der Nameplate verdecken ihn so nicht, und der isiLive-Forces-Text neben der Leiste bleibt unberuehrt (`MobNameplate.ResolveTtkAnchor(token)`, gleiche Leisten-Erkennung wie die Forces inklusive Platynator), mit der Schrift der Forces-Overlays (`MobNameplate.ApplyOverlayFont`) in `LIGHT_BLUE_LEVEL_TEXT`; ohne Anker bleibt er verborgen. Die Killtracker-Zeile traegt rechts in der Zeile unter dem Balken (10-Punkt-Text im unteren Rand) einen 76 Pixel breiten, rechtsbuendigen Text `TTK_WINDOW_FMT` (Platzhalter `TTK_WINDOW_PENDING`). Setting: `ttkEnabled` in der Display-Sektion direkt nach dem Zeit-Tempo, Muster A, wirkt beim naechsten Update und wird von `Restore display defaults` zurueckgesetzt. Label, Beschreibung und beide Texte liegen in allen fuenf Sprachdateien. Nur bei eingeschaltetem Runtime-Log (Stufe normal; das Log ist nach jedem Laden aus) fuehrt `TTK` in `IsiLiveDB.ttkDebug` (vom Schema nicht entfernt) die letzten 60 Diagnosezeilen; bei ausgeschaltetem Log wird keine Zeile gebaut oder gespeichert: Installation, Kampfstart mit Key-, Testmodus-, Setting- und Ticker-Zustand, Kampfende mit Update- und Eventzaehlern, jeden Zustandswechsel und einmal pro Kampf den ersten fehlgeschlagenen Schritt der Curve-Auswertung (anlegen, fuellen, auswerten). Das von `C_CurveUtil.CreateCurve` gelieferte Objekt ist im Client Userdata und wird ohne Typpruefung verwendet. Bei eingeschaltetem Runtime-Log (Stufe normal) schreibt `TTK` pro Kampf hoechstens 12 Zeilen `[TTK] reason=... token=... plates=... clock=... displays=... evaluated=...`, jeweils nur wenn sich Grund, Token oder Anzeigezustand aendern. `/isilive ttktest` (in der normalen Hilfe) schaltet fuer die laufende Sitzung einen Testmodus ein und aus, in dem der TTK in jedem Kampf statt nur im Key laeuft (z. B. an der Trainingspuppe) und ausserhalb des Kampfes fuer jedes vorhandene Ziel einen festen Beispielwert von 12 Sekunden ueber dessen Nameplate und im Fenster zeigt, damit Position und Aussehen ohne Kampf pruefbar sind; zusaetzlich zeigt `ui/isiLive_ttk_test_panel.lua` nur im Testmodus in der Bildschirmmitte den TTK-Wert des Ziels sowie Uhr (Boss, Nameplate, Kampf), Trefferzeit, Zeit seit dem letzten Treffer, Ziel-Token, Zustand und ob die Auswertung gelang (Status ueber `TTK.SetStatusListener`, nur im Testmodus gefuettert); er wird nie gespeichert, das Ausschalten ausserhalb eines Keys leert die Anzeigen und stoppt den Ticker. Die Schaetzung setzt gleichmaessigen Schaden seit Uhrstart voraus und ist bewusst ungefaehr.
- Erforderliche Tests:
  - TTK requires a verified living target
  - TTK world refresh clears a combat end missed by events
  - TTK resumes a verified ongoing fight after reload regardless of timer event order
  - TTK leaves a masked startup combat state unresolved
  - TTK settings wake an ongoing fight and display defaults restart it
  - TTK raid hard off stops its own frame work and resumes after raid return
  - TTK excluded fights never scan nameplates through diagnostics
  - TTKNameplate keeps the real overlay font bonus across updates and font size changes
  - TTK curve points follow t * p / (1 - p) and cap near full health
  - TTK uses the nameplate clock from the mob's first damage
  - TTK finds the target's nameplate through UnitIsUnit when the target lookup is empty
  - TTK finds a target plate that was visible before its frame existed
  - TTK falls back to the combat clock and restarts recycled nameplate tokens
  - TTK uses the encounter clock for a boss target
  - TTK shows nothing outside combat, outside a key, when off or for a dead target
  - TTK test mode previews above the target and runs outside a key until turned off
  - TTK listens to UNIT_HEALTH only during a key fight
  - CreateKillTrackRow registers a right-aligned TTK text in the pace line
  - TTKNameplate sits centred in the resolved health bar on a dark plate and hides without one
  - TTK test panel shows value and state only while the test mode is on
  - TTK shows only for bosses, minibosses and casters by default, from game data
  - TTK test mode ignores the important-target filter
  - TTK diagnostics follow the runtime log and stay off by default
  - Settings TTK toggle is default-on and persists
  - Settings panel hides disabled legacy display and behavior controls
- Ersetzte Festlegung (2026-12-05): "Unabhaengig vom Runtime-Log fuehrt `TTK` in `IsiLiveDB.ttkDebug` (vom Schema nicht entfernt) die letzten 60 Diagnosezeilen". Ersetzt durch die Benutzerentscheidung vom 2026-12-05: die Diagnose war nur fuer die Testphase gedacht, wird von keinem Teil des Addons gelesen und lief bei jedem Spieler mit; sie haengt jetzt am Runtime-Log.

### RULE-AUDIT-PACE-TTK-LEBENSZYKLUS
- Regelnummer: 211
- Status: aktiv
- Zusammenfassung: Praezisierung der Regeln 11, 145, 208 und 209 zum Fix-Auftrag vom 2026-10-25: Wird ein neuer Bosskill mit unaufgeloestem Forces-Prozent beobachtet, wird dieser Run weder als Forces-Route gelernt noch fuer ein Forces-Tempoziel verwendet; ein spaeterer Prozentwert darf den fehlenden Checkpoint nicht ersetzen, vorhandene Referenzen bleiben erhalten und der naechste Run beginnt wieder mit leerem Lernzustand. TimePace misst den Mindestzuwachs von 0,002 gegen den zuletzt erfolgreich aufgezeichneten Fortschritt, sodass kleinere beobachtete Schritte kumulieren; aktuelle Fortschrittsanzeige, Boss-Samples und Speichergrenzen bleiben erhalten. Das eigene TTK-Frame beobachtet Weltbetreten und Gruppenwechsel; ein verifiziertes laufendes Spielergefecht darf nach Reload ohne neues Combat-Start-Event mit der neuen Beobachtungszeit als Uhrstart aufgenommen werden, eine unbekannte fruehere Kampfzeit wird nicht rekonstruiert und ein maskierter Kampfstatus startet keine Verarbeitung. Die Wiederaufnahme nach Weltbetreten wird nach den anderen Event-Frames erneut geprueft, damit die Wiederherstellung des M+-Timers nicht von deren Dispatch-Reihenfolge abhaengt. TTK-Einschalten und das Wiederherstellen der Anzeige-Defaults starten im laufenden Key-Kampf genau einen Ticker und die Health-Beobachtung; Ausschalten beendet beide und leert die Anzeigen. Raid-Eintritt beendet TTK-Ticker und Health-Beobachtung und leert die Anzeigen; waehrend Raid-Hard-off erzeugen Kampf-, Ziel-, Nameplate- und Health-Events weder Unit-Matching noch Nameplate-Abfragen oder Diagnoseeintraege, auch im TTK-Testmodus. Nach Raid-Ende darf ein verifizierter laufender Key-Kampf wieder aufgenommen werden. Ausgeschaltetes TTK und Nicht-Key-Kaempfe loesen durch den Diagnosepfad keine Nameplate-Scans aus. Die TTK-Nameplate behaelt bei jedem Update und nach Aenderung der Overlay-Schriftgroesse den Zuschlag von zwei Punkten; die gemeinsame Font-Anwendung setzt Schriftgroesse und Texthoehe zusammen.
- Erforderliche Tests:
  - TTK world refresh clears a combat end missed by events
  - ForcesPace never learns a later forces value for a kill observed without a checkpoint
  - TimePace accumulates small forces steps and compares an identical replay without false delay
  - TTK resumes a verified ongoing fight after reload regardless of timer event order
  - TTK leaves a masked startup combat state unresolved
  - TTK settings wake an ongoing fight and display defaults restart it
  - TTK raid hard off stops its own frame work and resumes after raid return
  - TTK excluded fights never scan nameplates through diagnostics
  - TTKNameplate keeps the real overlay font bonus across updates and font size changes

### RULE-CENTER-NOTICE-DUNGEON-ARTWORK
- Regelnummer: 210
- Status: aktiv
- Zusammenfassung: Ist der Teleport-Button der Center-Notice groesser als 64 px (natives Format des Zauber-Icons), zeigt er statt des Teleport-Icons das Dungeonjournal-Bild des Ziel-Dungeons (`EJ_GetInstanceInfo`: zuerst das Lore-Bild, sonst das Dungeon-Button-Bild), als zentriertes Quadrat zugeschnitten; kleinere Buttons und Dungeons ohne Journal-Bild behalten das Zauber-Icon. Klick, Cooldown-Swipe und Status-Text bleiben unveraendert.
- Erforderliche Tests:
  - Dungeon artwork prefers the journal lore image cropped to a square
  - Center notice uses journal artwork only above the native icon size and falls back without artwork

### RULE-AUDIT-SYNC-INSPECT-TTK
- Regelnummer: 212
- Status: aktiv
- Zusammenfassung: Das Folgeaudit sichert Sync-Enum-Ergebnisse und leere Payload-Felder, Ghost-Keybesitzer, partielle Inspect-Antworten sowie verifiziertes TTK-Leben und Kampfende ab; die Regelvalidierung verlangt Detailbloecke fuer nummerierte Uebersichtseintraege. Ein numerisches SendAddonMessage-Ergebnis ist nur bei 0 erfolgreich; Ablehnung verbraucht keine Payload-Deduplizierung. Leere Felder behalten ihre Position, HELLO ohne Version wird verworfen und version-only Legacy-HELLO bleibt erlaubt. Ein Ghost-Hinweis darf weder einen Ghost noch ersatzweise einen anderen Keybesitzer auswaehlen. Fehlende Inspect-Werte behalten die letzten bekannten Daten und bleiben bis zum vollstaendigen Retry offen; ein verifizierter RIO-Wert von 0 wird gespeichert. TTK verlangt explizit lesbares UnitIsDead=false; ein bei Runtime-Refresh verifiziertes Kampfende loescht alte Uhren und beendet Ticker und Health-Beobachtung.
- Erforderliche Tests:
  - Sync enum send rejection preserves dedupe for recovery
  - Sync malformed and unknown isiLive payloads do not establish peer trust
  - KeySync ghost owner hint never selects a ghost or another holder
  - Inspect partial replies preserve known stats and retry until complete including zero score
  - TTK requires a verified living target
  - TTK world refresh clears a combat end missed by events
  - Rule validator rejects overview entries without detail blocks

### RULE-LFG-INVITE-ZIEL-ERHALT
- Regelnummer: 213
- Status: aktiv
- Zusammenfassung: Ein angenommener LFG-Invite behaelt seinen Ziel-Dungeon ueber den Gruppenbeitritt, damit Center Notice, `Ziel-Dungeon`-Chatzeile, Statuszeile und Teleport-Highlight nicht zufaellig ausfallen (Audit 2026-10-25, etwa 2 von 10 Invites ohne Anzeige). Drei Festlegungen: (1) WoW feuert beim Beitritt in eine gelistete Gruppe `PARTY_LEADER_CHANGED` vor oder nach dem ersten `GROUP_ROSTER_UPDATE`. LFGDetect behandelt einen Leiterwechsel nach etabliertem Roster nur dann als Uebergabe, wenn der aktuelle Gruppenleiter (`UnitIsGroupLeader` + `UnitFullName`) nicht der `leaderName` des angenommenen Listings ist; Namen muessen gleich sein, und eine Seite ohne Realm steht fuer den lokalen Realm (`GetRealmName`), der dann mit dem Realm der anderen Seite verglichen wird (Leerzeichen und Satzzeichen ignoriert). Tragen beide Seiten keinen Realm, gilt die Identitaet als gleich. Ist der noetige lokale Realm nicht lesbar, gilt der Wechsel als Uebergabe. Ist der Leiter nicht bestimmbar oder ein Wert secret, gilt der Wechsel wie bisher als Uebergabe. Derselbe Vergleich schuetzt die Beitritts-Recovery: Ein einzelner offener Invite gilt beim `GROUP_ROSTER_UPDATE` nicht als angenommen, wenn ein lesbarer Gruppenleiter nicht sein Listing-Leiter ist; das explizite `inviteaccepted` loest eine echte Annahme weiterhin auf und setzt nach der Recovery keinen neuen Annahme-Schutz, damit ein spaeterer Gruppenaustritt den Zustand raeumt. Wechselt die aktive Listung der Gruppe auf einen anderen Dungeon, entfallen Titel-Level, Leiter, Gruppenname und `acceptedInviteSearchResultID` des angenommenen Listings; eine noch aktive Listung wird nach geloeschtem Ziel erneut erkannt. (2) Die Annahme eines Invites laesst Blizzard die uebrigen Bewerbungen im selben Frame als `cancelled` melden, bevor `IsInGroup()` wahr ist. Solange LFGDetect eine angenommene Einladung haelt (`GetAcceptedInviteSearchResultID() ~= nil`), loescht ein negativer Bewerbungsstatus das letzte Queue-Ziel nicht. (3) Das Event-Gate laesst `LFG_LIST_APPLICATION_STATUS_UPDATED` mit `invited` und `inviteaccepted` auch im Kampf und bei versteckter Main-UI durch; in diesem Zustand laufen nur die Gruppeneinladungs-Ansage (Regel 143), `LFGDetect.HandleEvent` und fuer `inviteaccepted` die Statuszeilen-Aktualisierung. Frame-Anzeige und sichere Teleport-Attribute stellen sich im Kampf selbst zurueck; Test-Mode-Abbruch und Queue-Join-Erfassung bleiben gesperrt.
- Ersetzte Festlegung (Audit-Finding 06, 2026-10-30): zuvor "Namen muessen gleich sein, Realms nur, wenn beide Seiten einen tragen (Leerzeichen und Bindestriche ignoriert)". Damit blieb die Bindung an `Alex-Ravencrest` bestehen, wenn ein gleichnamiger Leiter vom lokalen Realm uebernahm. Namensgleichheit allein belegt keine Identitaet; abgeloest wird nur der Realm-Vergleich aus Festlegung (1).
- Erforderliche Tests:
  - RuntimeMode keeps a verified key through an unreadable map read
  - LFGDetect PARTY_LEADER_CHANGED after the roster update keeps the identity while the listing leader leads
  - LFGDetect PARTY_LEADER_CHANGED after the roster update clears the identity for a different leader
  - LFGDetect PARTY_LEADER_CHANGED clears a bare listing when the leader carries a foreign or unknown realm
  - LFGDetect relisting on another dungeon drops the accepted listing identity
  - LFGDetect finds the own listing again after the run cleared the identity
  - LFGDetect does not take the single pending invite for a group led by someone else
  - LFGDetect recovers the single pending invite for a group led by its listing leader
  - LFGDetect clears the target on leaving when inviteaccepted followed the roster recovery
  - negative status keeps target while an accepted LFG invite is active
  - LFG invite and accept reach the dungeon detection in combat and while hidden
  - ConfigBuilders hidden gate keeps LFG status blocked

### RULE-DEMO-EINSTELLUNGEN-RELOAD-SICHER
- Regelnummer: 214
- Status: aktiv
- Zusammenfassung: Die Demo-Vorschau (`/isilive testall`, Simulations-Tablet) schreibt ihre Vorschauwerte direkt in die gespeicherte `IsiLiveDB`, darunter `mobNameplateEnabled = true` und `mplusForcesEstimate = true`. Damit ein `/reload`, Logout oder Absturz waehrend der Vorschau keine Benutzereinstellung veraendert (Audit 2026-10-26: der M+-Forces-Anzeigemodus sprang ohne Zutun von `Namensplakette` auf `Kurzinfo`, weil `ApplyDBSettings` beide Flags als Altbestand las), legt die Demo beim Start die vorherigen Werte aller Demo-Schluessel zusaetzlich unter `IsiLiveDB.demoFeatureSnapshot` ab (`values` plus `nilKeys` fuer zuvor ungesetzte Schluessel). Ein regulaeres Demo-Ende stellt die Werte wie bisher wieder her und entfernt den Snapshot. `ADDON_LOADED` spielt einen liegengebliebenen Snapshot vor `DBSchema.Sanitize` und vor `ApplyDBSettings` zurueck und entfernt ihn; dabei werden ausschliesslich die Demo-Schluessel geschrieben, und ein fehlerhafter Snapshot wird verworfen. Bereits zuvor verstellte Werte repariert die Regel nicht, weil eine bewusste Wahl nicht von einer Demo-Folge zu unterscheiden ist.
- Erforderliche Tests:
  - Factory demo keeps the user's settings in the saved DB until the preview ends
  - Factory demo snapshot left by a reload restores the user's settings on load
  - ADDON_LOADED restores a demo snapshot before the DB settings are applied

### RULE-LOADOUT-CHECK-VOR-KEYSTART

- Regelnummer: 215
- Status: aktiv
- Zusammenfassung: Nach `PLAYER_ENTERING_WORLD` prueft `game/isiLive_loadout_check.lua` nach 2 Sekunden, ob der Spieler in einer Gruppe (nicht im Raid) in einer Party-Instanz mit `difficultyID` 23 (Mythisch, Key noch nicht gestartet) steht, deren Instanz-ID ueber `C_ChallengeMode.GetMapUIInfo` zu einem Dungeon der aktiven Saison gehoert, und ob kein Key laeuft. Nur dann zeigt eine eigene Karte das aktive Talent-Loadout (`C_ClassTalents.GetLastSelectedSavedConfigID`, Starter-Build zaehlt als kein Loadout) und die Beutespezialisierung (`GetLootSpecialization`). Sollwert ist ausschliesslich der vom Spieler zuletzt bestaetigte Stand unter `IsiLiveDB.loadoutCheck[Charakter-GUID][SpecID][ChallengeMapID]`; ohne gespeicherten Stand wird nichts als richtig oder falsch bewertet (No-Guess), die Karte zeigt nur den Ist-Stand und bietet das Merken an. Beutespezialisierung 0 (aktuelle Spec) und die explizit gewaehlte aktuelle Spec gelten als dieselbe Beute. Jedes gespeicherte Loadout der aktuellen Spec (`C_ClassTalents.LoadConfig` mit sofortigem Anwenden, danach `UpdateLastSelectedSavedConfigID`) und jede Spec der Klasse sowie "aktuelle Spec" (`SetLootSpecialization`) sind per Klick waehlbar; im Kampf werden beide Wechsel mit Chat-Hinweis abgelehnt, ein fehlgeschlagenes `LoadConfig` meldet sich im Chat. Bestaetigen speichert den aktuellen Stand als neuen Sollwert und schliesst die Karte; Schliessen per `×` speichert nichts. Stimmen Talente und Beutespezialisierung beide mit einem gemerkten Stand ueberein, erscheint keine Karte, sondern genau eine gruene Chatzeile mit Loadout, Beutespezialisierung und Dungeon. Die Karte "Einladung angenommen" zeigt als letzte Zeile `Loadout:` den Stand gegen den fuer diesen Dungeon und die aktuelle Spec gemerkten Sollwert (`Talente OK` bzw. `Talente: <Soll> erwartet`, ebenso fuer Beute; nicht bewertbare Teile entfallen). Fehlt fuer diesen Dungeon ein gemerkter Stand, nimmt die Zeile auf ausdrueckliche Benutzerentscheidung vom 2026-10-28 den zuletzt bestaetigten Stand derselben Spec aus einem anderen Dungeon als Vorschlag und haengt `(wie <Dungeon>)` an; massgeblich ist der beim Bestaetigen gespeicherte Zeitstempel `confirmedAt`, Eintraege ohne Zeitstempel gelten als aelteste, bei Gleichstand gewinnt die kleinere Map-ID. Gibt es fuer die Spec gar keinen gemerkten Stand, zeigt die Zeile den Ist-Stand ohne Bewertung (`<Loadout> · Beute: <Spec> (fuer diesen Dungeon noch nicht gemerkt)`). Die Karte beim Betreten bewertet ausschliesslich gegen den Sollwert des eigenen Dungeons. Bei deaktiviertem Setting oder einem Fehler entfaellt die Zeile. Die Karte erscheint je Instanzbetritt einmal, schliesst bei `CHALLENGE_MODE_START` und `GROUP_LEFT`, und ein erneuter Betritt nach Verlassen prueft wieder. Ist beim Betreten keine Spec lesbar, gilt die Instanz nicht als behandelt: Die Auswertung laeuft bis zu dreimal per Timer und danach bei jedem Spec-, Talent-, Beute- oder Kampf-Event erneut, bis die Karte erscheint oder die Instanz verlassen wird; als Retry zaehlt nur ein abgelaufener Timer, und dasselbe gilt, wenn eine offene Karte ihre Spec spaeter voruebergehend nicht lesen kann. Ein laufender Talentwechsel endet nicht durch `TRAIT_CONFIG_UPDATED` einer lesbar anderen Config als der aktiven. Eine bestaetigte oder geschlossene Karte oeffnet sich im selben Instanzbesuch nicht wieder. Das Abschalten des Settings schliesst eine offene Karte sofort, verwirft geplante Auswertungen und laesst veraltete Klicks auf Loadout, Beute und `OK` wirkungslos; ein bereits laufender Talent-Commit meldet weiterhin sein echtes Ergebnis. Einschalten oeffnet die Karte nicht selbst, sondern wirkt ab der naechsten Auswertung (naechstes `PLAYER_ENTERING_WORLD`). Das Modul registriert seine Events statisch ueber einen eigenen Event-Frame beim Laden (Setting `loadoutCheckEnabled`, Default an, Pattern A).
- Erforderliche Tests:
  - LoadoutCheck shows the current state without a target and remembers it on confirm
  - LoadoutCheck flags a different loadout and loot spec and switches both with one click
  - LoadoutCheck rejects unknown loadouts and loot specs and refuses switches in combat
  - LoadoutCheck treats loot spec 0 and the explicit current spec as the same loot
  - LoadoutCheck stays silent outside a season dungeon, in a key, in a raid, solo or when disabled
  - LoadoutCheck shows once per instance entry, hides on key start and checks again after re-entry
  - LoadoutCheck ignores a stale entry timer and party spec changes
  - LoadoutCheck default dungeon resolver matches the season instance only on Mythic difficulty
  - LoadoutCheck default talent and loot adapters load, sync the selection and fail closed
  - LoadoutCheck prints one green chat line instead of the card when everything matches
  - LoadoutCheck summary for the accepted-invite card reports only judged parts
  - LoadoutCheck invite summary shows the unjudged state without any target for the spec
  - LoadoutCheck invite summary suggests the latest target of the same spec from another dungeon
  - LoadoutCheck entry card ignores targets confirmed in other dungeons and stamps the confirm time
  - LoadoutCheck shows the card in the same instance once a missing spec resolves
  - LoadoutCheck retries a missing spec a bounded number of times without any event
  - LoadoutCheck keeps a closed card closed until the next instance entry
  - LoadoutCheck stops retrying a missing spec after leaving the dungeon
  - LoadoutCheck brings an open card back after the spec was unreadable for one refresh
  - LoadoutCheck spends its retries on timers and not on event bursts
  - LoadoutCheck ignores a config update of another config while a talent switch runs
  - LoadoutCheck hides an open card and blocks its actions once switched off
  - LoadoutCheck hides the card on the next refresh when the setting is off
  - LoadoutCheck switch-off cancels a scheduled evaluation and re-enabling waits for the next one
  - LoadoutCheck finishes a running talent switch after being switched off
  - Settings loadout check checkbox hides the open card at once
  - factory_controllers: RenderAcceptedInviteNotice adds the loadout check summary as last row

### RULE-SYNC-AUS-KEINE-AUTOMATISCHE-ANTWORT
- Regelnummer: 216
- Status: aktiv
- Zusammenfassung: Ist `IsiLiveDB.syncEnabled` ausgeschaltet, loest eine eingehende Anfrage keine automatische Veroeffentlichung aus. `SHAREKEYS` postet den eigenen Key nicht in den Gruppenchat: `ProcessAddonMessage` meldet `shareKeysReplySuppressed`, und `HandleShareKeysRequest` ruft den Antwortpfad dann nicht auf. HELLO-ACK, Peer-State-Fan-out, REQSYNC-Antwort, LibKeystone-Antwort und SKCD-Spiegelung bleiben durch die Sendeguards von `Sync` geschlossen. Die lokale Button-Sperre aus Regel 53 laeuft weiter, weil sie nichts veroeffentlicht. Der ausdrueckliche Klick auf den Share-Keys-Button bleibt moeglich und postet den eigenen Key, sendet aber kein `SHAREKEYS`. Empfang und Anzeige fremder Daten aendern sich nicht.
- Erforderliche Tests:
  - ControllerWiring disabled sync posts no automatic SHAREKEYS reply but keeps the button lock
  - ControllerWiring disabled sync answers no peer request on any automatic path
  - ControllerWiring raid suppresses the SHAREKEYS reply while sync stays enabled
  - ControllerWiring enabled sync answers one SHAREKEYS with chat and honors the reply cooldown
  - Roster panel share keys button still posts the own key manually while sync is disabled

### RULE-SYNC-WASSERSTAND-UNGESTEMPELTE-DATEN
- Regelnummer: 217
- Status: aktiv
- Zusammenfassung: Die Wasserstandsmarke je Peer und Datenart (Key, Stats, DPS, Ort, Ziel) steigt nur durch explizite positive Peer-Timestamps; aeltere gestempelte Pakete werden verworfen, gleich alte gelten in Empfangsreihenfolge, weil die Stempel nur Sekunden aufloesen. Ungestempelte Pakete (LibKeystone, alte isiLive-Versionen) bewegen die Marke nie. Identische ungestempelte Daten erneuern nur `receivedAt` und behalten `capturedAt`, Quelle und Sync-Intervall. Geaenderte ungestempelte Daten gelten in Empfangsreihenfolge, auch nach einem gestempelten Loeschen, weil ein isiLive-Peer mit gesperrtem Versand ueber LibKeystone echte Daten liefert. Self-Echos von `KEY` laufen nicht durch das Gate, denn der lokale Spieler schreibt seinen Eintrag selbst. Eine Marke belegt zugleich, dass der Peer diesen Bereich in der Sitzung gemeldet hat: Erst danach loescht ein leerer Sync-Cache die aus dem Reload-Mirror wiederhergestellten Key-, DPS- und Ortswerte; Ghost-Zeilen behalten ihren Key.
- Ersetzte Festlegung (Audit, 2026-10-30): Regel 217 "ein gestempeltes Loeschen kann es nicht wiederbeleben". Dieser Tombstone verwarf echte LibKeystone-Keys und blockte die lokalen Schreibwege des eigenen Keys; nur der Stempelvergleich bleibt.
- Erforderliche Tests:
  - Sync rejects older timestamped snapshots
  - Sync unchanged LibKeystone key keeps the watermark against older stamped keys
  - Sync unchanged LibKeystone stats keep the watermark against older stamped stats
  - Sync changed legacy data applies in arrival order without lowering the watermark
  - Sync stamped clear blocks older stamped data and accepts unstamped data in arrival order
  - Sync ClearKnownUsers resets watermarks for the next session
  - Sync ignores the own KEY echo so local key writes stay authoritative
  - Sync identical legacy data keeps the sync interval of the stamped entry
  - Sync ACK does not report a zero interval for a stamped hello
  - Sync LibKeystone zero rating reports no rating and keeps the known one
  - KeySync keeps mirrored values until the peer reports its own state
  - KeySync keeps the key of a ghost row without sync data

### RULE-INSPECT-EIN-VORGANG-PRO-MITGLIED
- Regelnummer: 220
- Status: aktiv
- Zusammenfassung: Pro Mitglied steht hoechstens ein ausstehender Vorgang ueber `inspectQueue`, `retryQueue` und das laufende Inspect. `ScheduleRetry` ist der einzige Weg in die Retry-Queue (ein Eintrag pro Unit, keiner solange die Unit in der Queue steht); Retry-Eintraege und das laufende Inspect merken sich die GUID. Ein wiederholtes Enqueue desselben Mitglieds bleibt wirkungslos, solange ein Retry oder das laufende Inspect es abdeckt. Ein neuer Besitzer des Unit-Tokens ersetzt den fremden Retry und wird sofort eingereiht; ein Mitglied, das den Slot wechselt, nimmt seinen Vorgang mit. Ein erzwungener Refresh ersetzt einen wartenden Retry und bleibt neben einem laufenden Inspect als eigene Arbeit in der Queue, weil dessen Antwort aelter sein kann. Ein faelliger Retry fuer einen freien Unit-Token endet; offline Mitglieder behalten ihren Token und damit den Retry.
- Ersetzte Festlegung (Audit, 2026-10-30): Regel 177 "Retry-Eintraege der Inspect-Queue (...) werden nie verworfen". Ein Retry fuer einen freien Unit-Token wird jetzt verworfen, das naechste Roster-Update reiht den neuen Besitzer ein; der Detailblock von Regel 177 bleibt append-only unveraendert.
- Erforderliche Tests:
  - Inspect retry holds one entry per unreachable member and dispatches once on recovery
  - Inspect timeout does not add a second retry for a queued or waiting member
  - Inspect retry yields to a forced refresh without duplicating the member
  - Inspect retry of a former member gives way to the new owner of the unit token
  - Inspect moves a waiting member's retry along when the member changes slot
  - Inspect drops the retry of a member who left the group
  - Inspect incomplete reply keeps its retry delay across roster updates
  - Inspect slot change keeps one running inspect and accepts its reply
  - Inspect reply of a member who left releases the dispatcher
  - Inspect timeout follows a member who changed slot

### RULE-STATS-IDENTITAET-VOR-MIGRATION
- Regelnummer: 221
- Status: aktiv
- Zusammenfassung: `EnsureInitialized` versucht Identitaet und Datenbank getrennt erneut, bis beide bereit sind, und die Migration laeuft genau einmal. Bis dahin bleiben `playerLastRuns` und die uebrigen Legacy-Tabellen unangetastet. Ein Lauf, der ohne Identitaet erfasst wurde, bleibt im Sitzungs-Snapshot und wird nach der Aufloesung unter dem Charakter-Schluessel gespeichert. Ein Name ohne aufloesbaren Realm ergibt keinen Schluessel; es wird kein Charakter-Schluessel geraten.
- Erforderliche Tests:
  - Stats stores the own run under the character key once an unknown identity resolves
  - Stats persists a run captured before the identity resolved once it is known
  - Stats keeps legacy runs until the identity resolves and migrates them exactly once
  - Stats does not derive a character key from a name without a resolvable realm
  - Stats does not take the unknown placeholder for a character

### RULE-ROSTER-RAID-RUECKKEHR-IM-KEY
- Regelnummer: 222
- Status: aktiv
- Zusammenfassung: Der Eintritt in den Raid leert das Roster samt eigener Zeile. Der aktive Challenge-Zweig von `HandleGroupRosterUpdate` stellt bei der Rueckkehr zur Party deshalb die eigene Zeile vor den Mitgliedern wieder her, obwohl `joinedNow` dort false ist. Normale Mitgliederwechsel im Key lassen die eigene Zeile unberuehrt und erhalten die verifizierten Mitgliedsdaten.
- Erforderliche Tests:
  - Group does not take a masked realm read for the local realm
  - Active key restores own and party rows after party to raid to party
  - Active key member update keeps the verified own and party data
  - Active key keeps a member through an unreadable or placeholder name
  - Active key keeps the realm of a member whose realm read fell back
  - Active key raid return announces the client like the party path
  - Active key leaves the rows alone while the group stays the same
  - factory_controllers: GetActiveChallengeMapID keeps a verified run through unreadable reads

### RULE-ROSTER-MIRROR-FRISCH
- Regelnummer: 229
- Status: aktiv
- Zusammenfassung: `SaveReloadRosterMirror` schreibt `savedAt` aus `GetServerTime`. `TryRestoreReloadRosterMirror` verwirft einen Mirror ohne Zeitstempel, aus der Zukunft oder aelter als eine Stunde, denn er stammt dann aus einer beendeten Sitzung; alte Mirrors ohne `savedAt` zaehlen fail-closed als veraltet. Ein unlesbarer Mitgliedsname liest die Gruppe nicht, deshalb bleibt der letzte gute Mirror beim Speichern und Wiederherstellen erhalten.
- Erforderliche Tests:
  - Reload mirror survives an unreadable member name
  - Reload mirror restores only a dated and recent snapshot
  - Reload mirror records the server time of the save

### RULE-GRUPPE-HELLO-VOR-SNAPSHOT
- Regelnummer: 230
- Status: aktiv
- Zusammenfassung: Der Party-Pfad von `HandleGroupRosterUpdate` sendet `HELLO` vor dem Key-Snapshot. Empfaenger antworten einem unbekannten Absender mit dem Fan-out, und jedes fruehere Paket haette diesen Client bereits bekannt gemacht.
- Erforderliche Tests:
  - Group announces the client before the key snapshot

### RULE-KEY-ENDE-BANNER
- Regelnummer: 231
- Status: aktiv
- Zusammenfassung: Am Key-Ende legt sich ein Banner ueber die gesamte Killtracker-Zeile und nennt das verifizierte Ergebnis: in der Zeit (gruen, Lichtstreifen), ueber der Zeit (rot, Alpha-Puls), abgebrochen und Gruppe verlassen (grau, die Farbe laeuft aus). `timed` und `late` stammen nur aus einem lesbaren booleschen `onTime` der Completion-Daten; ohne lesbares `onTime` erscheint kein Banner. `abandoned` stammt nur aus `CHALLENGE_MODE_RESET` eines laufenden Runs, fuer den kein `CHALLENGE_MODE_COMPLETED` gefeuert hat. `left` erscheint einmal, sobald eine Gruppe eines in der Gruppe gestarteten Keys weg ist, auch wenn die Challenge-Map noch aktiv ist; ein solo gestarteter Key und ein Verlassen der Instanz bei bestehender Gruppe zeigen kein Banner, denn der Key laeuft dort weiter. Das Banner loopt und endet spaetestens 60 Sekunden nach dem Erscheinen, unabhaengig von Ergebnis und Ausloeser, auch als Vorschau und in der Demo. Frueher endet es beim naechsten Key-Start, sofort beim Betreten einer Gruppe und durch Reload oder Ein-/Ausloggen, weil es nur im Speicher der Sitzung lebt. Ein Instanzwechsel oder das blosse Verlassen der Gruppe beenden es nicht vorzeitig. Das `OnUpdate` ist auf 30 Hz begrenzt und nur gesetzt, solange das Banner steht; ein geschlossenes Fenster oder ein anderes Layout pausiert die Animation ohne Arbeit, die 60 Sekunden laufen dabei weiter. Bei reduzierten Animationen (Regel 125) bleibt das Banner ohne Einblendung, Lichtstreifen, Puls und Auslaufen lesbar stehen; das Umschalten waehrend der Anzeige greift im naechsten Tick. `/isilive keyend timed|late|abandoned|left` zeigt das Banner als Vorschau, `/isilive keyend off` beendet es. Ergebnis-Banner und Vor-Key-Banner verwenden weisse Schrift. Ein Sprachwechsel beschriftet ein stehendes Banner sofort in der neuen Addon-Sprache. Das Demo-Tablet bietet im Reiter `Key-Ende` je einen Knopf pro Ergebnis; ein zweiter Klick auf das gezeigte Ergebnis beendet das Banner (Regel 271), ebenso die Demo-Aktionen fuer laufenden Key und Vor-Key-Zustand, `Alles zuruecksetzen` und das Verlassen der Demo.
- Erforderliche Tests:
  - Key end banner names a timed key from verified completion info
  - Key end banner names a key over time from verified completion info
  - Key end banner stays away when onTime is unreadable
  - Key end banner does not call a completed key without data abandoned
  - Key end banner uses completion data that arrives with the reset
  - Key end banner shows once when a reset follows a completed key
  - Key end banner names an abandoned key on reset
  - Key end banner stays away when the player walks out while the group stays
  - Key end banner shows the left group once at the roster update
  - Key end banner does not report a left group for a key started solo
  - Simulation tablet key end buttons show every banner and end it
  - Key end banner and pre-key target use white text
  - Key end banner stands through zoning and ends with the next key
  - Key end banner ends on its own 60 seconds after it appeared
  - Key end banner ends at once when a new group is joined
  - Key end banner of a solo key ends when a group is joined
  - Key end banner loops until it is cleared and then removes its OnUpdate
  - Key end banner waits in a hidden row and is cleared without a fade
  - Key end banner ignores an unknown outcome
  - Key end banner with reduced motion stays readable without fade or sweep
  - Key end banner settles at once when reduced motion is switched on
  - Key end banner follows a language switch while it is shown

### RULE-KILLTRACK-PULL-IM-BALKEN
- Regelnummer: 232
- Status: aktiv
- Zusammenfassung: Die Fuellung des Killtracker-Balkens zeigt immer die echten Forces und enthaelt die Kills des laufenden Pulls bereits. Der Pull-Anteil wird deshalb innerhalb der Fuellung an ihrem rechten Ende eingefaerbt und nie rechts angehaengt; er ist hoechstens so breit wie die Zielbreite der Fuellung. Der Balken laeuft damit nie ueber die Forces hinaus und springt am Ende der Pull-Anzeige nicht zurueck.
- Erforderliche Tests:
  - UpdateKillTrackRow draws the pull inside the fill so the bar never overshoots
  - CreateKillTrackRow anchors the pull to the right end of the fill

### RULE-UI-DESIGN-UMSCHALTER
- Regelnummer: 233
- Status: aktiv
- Zusammenfassung: `IsiLiveDB.uiDesign` waehlt das Design der isiLive-UI aus `modern` (Standard seit 2026-11-03, `UICommon.DEFAULT_DESIGN`) und `classic`; der Schema-Sanitizer setzt fehlende, fremde oder nicht-String-Werte auf `modern`, eine gespeicherte Wahl `classic` bleibt erhalten. Schema-Migration 5 stellt jeden vorhandenen Speicherstand einmalig auf `modern` um (auch eine gespeicherte Wahl `classic`); eine danach getroffene Wahl `classic` bleibt, weil der Schritt nie erneut laeuft. `UICommon.BASE_DESIGN` (`classic`) ist die in `ui/isiLive_ui_common.lua` definierte Palette, in der alle Rahmen beim Laden der Dateien gebaut werden; jedes andere Design liegt als Overlay darueber. `UICommon.ApplyDesign` schreibt die Farb-Overrides eines Designs (`UICommon.ThemeOverrides`) in die bestehenden Farbarrays von `UICommon.Colors`, ersetzt nie eine Tabelle, stellt beim Wechsel die zuletzt ueberschriebenen Tokens exakt aus dem beim Laden erfassten Classic-Snapshot wieder her und ist idempotent; ein unbekannter Name gilt als `classic`. Laufzeitwerte, die kein Design ueberschreibt (z. B. die Hintergrund-Deckkraft in `BG_PRIMARY`), bleiben unberuehrt. Angewendet wird das gespeicherte Design im ADDON_LOADED-Durchlauf von `ctx.ApplyDBSettings`; aendert sich dabei eine Farbe, malt der Hintergrund-Deckkraft-Pfad (`RestoreBgAlpha`) Main-Frame, Panels und registrierte Flaechen mit der gespeicherten Deckkraft neu. Ein Wechsel ueber den Design-Selektor im Abschnitt Allgemein oder `/isilive design classic|modern` speichert das Design und wendet es ausserhalb des Kampfs sofort an (`ApplyStoredUiDesign`, danach Neu-Render von Roster, CD-Zeile und Killtracker) und bestaetigt es im Chat; waehrend `InCombatLockdown` wird nichts neu gemalt, das Design wirkt dann nach `/reload` und der Chat-Hinweis sagt das; `/isilive design` ohne Argument nennt das gespeicherte Design und die Syntax, ein unbekanntes Argument speichert nichts. Das Design `modern` (`ui/isiLive_ui_design.lua`) liefert Farb-Overrides nur fuer bestehende Tokens, Feld-Patches fuer `BACKDROP_PRESETS` (`UICommon.DesignBackdropPresets`) und Dekorationen pro Preset (`UICommon.DesignDecorators`: Schatten, Akzentlinie und Glanz am Hauptfenster, Akzentstreifen an den Run-Karten, Glanz auf Buttons). `UICommon.ApplyBackdrop` merkt sich jede Flaeche, `UICommon.PaintToken` jede einmalig beim Bau gefaerbte Region, `ApplyActionButtonVisual` jeden Aktionsbutton; `ApplyDesign` ruft danach `UICommon.RepaintDesign` auf, das diese Flaechen mit dem aktiven Design neu malt, Dekorationen des aktiven Designs zeigt und die anderer Designs versteckt. Nach dem Wechsel gebaute Flaechen erhalten das aktive Design direkt. Flaechen ohne Backdrop (Portal-Kacheln) registrieren sich ueber `UICommon.RegisterDesignSurface`. Komponenten-Varianten liefert ein Design ueber `UICommon.DesignComponents` (`GetDesignComponent`); die M+-Timerbox uebergibt nach dem Classic-Render an die Variante `MPLUS_TIMER` und holt die Classic-Elemente ueber deren `Release` zurueck, sobald das aktive Design keine Variante hat. Modern zeigt dort die verstrichene Zeit vor dem Zeitlimit, eine kurze Zeitleiste mit +3/+2-Markern und nur die noch erreichbare Truhenstufe mit Restzeit (Ueberzeit: rotes +1 mit negativer Zeit); Tode, Symbol und Tooltip bleiben am Classic-Platz. Die Readycheck-Zeile uebergibt an `READY_CHECK_ROW`: Modern versteckt die Vollton-Toenung und zeigt nur eine halb so kraeftige Vollflaeche ohne eigenen Statusstreifen (neben dem Klassenstreifen wirkte ein zweiter Farbstreifen zu bunt, User-Entscheidung 2026-11-02) (`SetColorTexture`, kein Verlauf: ein Verlauf auf diesem Render-Pfad erschien im Client deckend weiss); Einblenden und Nachhalte-Leiste bleiben. Text-Rollen (`UICommon.RegisterDesignText`, `UICommon.DesignTextRoles`) faerben registrierte Texte nur im Design mit Rolle und stellen beim Wechsel die vorherige Farbe wieder her; Modern faerbt BR/BL-Werte (`RUN_VALUE`) kuehl-weiss statt Gold. Die BR/BL-Icons der Run-Karte (`RUN_ICONS`) werden in Modern rund (Portraet-Kreismaske des Clients), bekommen einen feinen hellen Ring und einen runden Cooldown-Swipe; Classic entfernt Maske und Ring und setzt den eckigen Swipe zurueck. Modern zeichnet Primaer-Buttons wie Sekundaer-Buttons (`UICommon.DesignButtonRoles`, User-Entscheidung 2026-11-02); die semantische Rolle am Button bleibt. Modern zeichnet Hauptfenster und Run-Karten mit abgerundeten Ecken aus Einzelteilen (Viertelkreis-Texturen plus Flaechen); deren quadratischer Backdrop bleibt bestehen, aber transparent, und `ApplyBgAlpha` faerbt einen Rahmen mit `_isiLiveRoundedFill` nicht mehr ein, die Deckkraft erreicht die runde Flaeche ueber die Flaechen-Registry. Buttons faerben ihren Zustand ueber `PaintButtonSurface`: Hat das aktive Design eine Button-Form (`UICommon.DesignButtonShapes`, Modern: runde Flaeche), bleibt der Backdrop transparent und die Form traegt die Farbe; ohne Form wird sie wie bisher auf den Backdrop gemalt. Gesperrte Buttons (Leader, nicht verfuegbar) tragen in Modern die ruhige Sekundaer-Haarlinie (`UICommon.DesignAvailabilityBorders`). Classic bleibt unveraendert: kein Classic-Token, -Preset oder -Bauteil wird von `modern` geaendert.
- Erforderliche Tests:
  - UI design defaults to modern and unknown values sanitize to modern
  - DBSchema migration moves every user to the modern design once
  - UI design modern ships a palette of known tokens and classic restores every token
  - UI design repaints built surfaces and token paints and toggles modern decorations
  - UI design modern M+ timer leads with elapsed time and shows only the reachable grade
  - UI design modern ready-check row uses a light wash instead of a full tint and no status stripe
  - UI design text roles recolor registered texts in modern and restore their own color in classic
  - UI design modern run icons get a round mask, a ring and a circular swipe that classic removes
  - UI design ApplyDesign mutates color arrays in place and restores classic exactly
  - UI design ADDON_LOADED applies the stored design and repaints the main frame
  - UI design settings selector stores and applies the design at once outside combat
  - UI design slash command reports, stores and validates the design

### RULE-MAIN-UI-GROESSEN-GRIFF
- Regelnummer: 234
- Status: aktiv
- Zusammenfassung: Unten rechts am Hauptfenster sitzt ein 12-px-Griff (Blizzard-Textur `UI-ChatIM-SizeGrabber`), der die Fensterskalierung `db.uiScale` aendert, nicht Breite oder Hoehe. Beim Ziehen gilt neue Skala = Startskala x (Startbreite + Mausweg) / Startbreite; der Mausweg kommt aus `GetCursorPosition()` geteilt durch die effektive Skalierung des Parents (`UIParent`), die Startbreite ist die Bildschirmbreite des Fensters in denselben Einheiten. Die Skala wird auf 0,5 bis 2,0 begrenzt und live per `SetScale` angezeigt; vor der ersten Aenderung wird das Fenster ohne Sprung auf `TOPLEFT` umgeankert, damit die obere linke Ecke stehen bleibt. Waehrend des Ziehens werden keine SavedVariables geschrieben; erst das Loslassen rundet auf 0,05, schreibt `db.uiScale` und die Position je einmal, wendet den Wert ueber `ApplyScale` an und aktualisiert den Settings-Slider. Ein Klick ohne Mausweg schreibt nichts und behaelt den Anker. Doppelklick setzt die Skalierung bei fester oberer linker Ecke auf 1,0. Bei gesetzter Fenstersperre (`lockMainFramePosition`, Regel 55) ist der Griff ausgeblendet, und ein laufendes Ziehen endet mit seinem Wert. Im Kampf-Lockdown (Regel 121) starten weder Ziehen noch Doppelklick-Reset; ein laufendes Ziehen endet bei `PLAYER_REGEN_DISABLED`, sein gerundeter Wert wird sofort gespeichert und, falls der Lockdown schon greift, ueber die bestehende `ApplyPendingGeometry`-Warteschlange bei `PLAYER_REGEN_ENABLED` angewendet. Waehrend des Lockdowns ruft der Griff kein `SetScale` auf. Die Simulations-Tablet-Aktion F4 (Reiter `Oberflaeche`, Umschalter; seit Regel 271 nicht mehr automatisch beim Demo-Start) zeigt den Griff trotz Fenstersperre ueber einen sitzungsgebundenen Override (`mainUI.SetResizeGripDemoVisible`), der `lockMainFramePosition` nie schreibt; das Fenster bleibt gesperrt, der Griff laesst sich ausprobieren, und eine dabei gewaehlte Skalierung ist eine echte Aenderung von `db.uiScale`. Demo-Ende, F3 und das Schliessen des Tablets nehmen den Override zurueck (waehrend des Kampf-Lockdowns erst beim Kampfende ueber `ApplyPendingGeometry`); nach einem Reload ist er weg.
- Erforderliche Tests:
  - Resize grip sits in the bottom-right corner above the content
  - Resize grip drag right scales live, rounds on release and keeps the top-left corner
  - Resize grip drag left shrinks and clamps to the 50 % minimum
  - Resize grip drag right clamps to the 200 % maximum
  - Resize grip click without mouse travel writes nothing and keeps the anchor
  - Resize grip double-click resets to 100 % and keeps the top-left corner
  - Resize grip is hidden while the window position is locked
  - Resize grip does not start a drag during combat lockdown
  - Resize grip drag running into combat ends on PLAYER_REGEN_DISABLED and applies after combat
  - Resize grip drag still runs at PLAYER_REGEN_DISABLED before lockdown applies at once
  - UI.RoundUiScale rounds to the slider step and clamps
  - Demo shows the resize grip while the window stays locked and hides it on demo end
  - Demo grip on an unlocked window stays after the demo and a combat close waits for combat end
  - Demo reload with a persisted snapshot restores the reset setting and keeps the window lock
  - Frame bridge forwards settings opener to the main frame
### RULE-INSTANZ-RESET-NACH-KEY
- Regelnummer: 235
- Status: aktiv
- Zusammenfassung: `logic/isiLive_instance_reset.lua` merkt sich ein Key-Ende (`CHALLENGE_MODE_COMPLETED`, oder `CHALLENGE_MODE_RESET` eines zuvor per `CHALLENGE_MODE_START` bzw. aktiver Challenge-Map beim `PLAYER_ENTERING_WORLD` gesehenen Runs) nur, wenn die Challenge-Map ueber `SeasonData` zu einem Dungeon der aktiven Saison gehoert; ein Key ausserhalb der Saison oder ohne lesbare Map merkt nichts. Sobald danach `PLAYER_ENTERING_WORLD` oder `ZONE_CHANGED_NEW_AREA` den Spieler lesbar ausserhalb jeder Instanz zeigt (`IsInInstance()` = false), gilt ein Reset fuer eine Stunde (`GetTime`) als offen; ein Timer blendet den Button nach Ablauf aus. Die Vormerkung lebt nur im Speicher der Sitzung (Instanz-Sperren sind charaktergebunden, `IsiLiveDB` ist accountweit); nach einem Reload ist sie weg. Der Button zeigt sich nur bei `instanceResetButtonEnabled == true` (Pattern B, Default aus), offener Vormerkung, lesbar ausserhalb einer Instanz, in einer Gruppe, nicht im Raid und mit `UnitIsGroupLeader("player") == true`; jeder unlesbare oder secret Wert verbirgt ihn. Er ist ein normaler Button (kein Secure-Template) bei den Leiter-Buttons des Hauptfensters: im Layout M in der Leiter-Spalte unter Mark-T/H (`TOPRIGHT -145/-210`, 120x24), im Layout M+ als sechster Button der Toolbar-Zeile, die ihre 484 px dann gleichmaessig auf sechs Buttons verteilt (Kurztext `BTN_INSTANCE_RESET_SHORT`) und nach dem Ausblenden wieder fuenf 92-px-Buttons zeigt; in H und V bleibt er wie Keys teilen und Mark-T/H verborgen. Die Sichtbarkeit wird bei jedem `UpdateLeaderButtons` neu bewertet; das Modul loest diesen Durchlauf bei eigenen Zustandswechseln, Instanzwechseln mit offener Vormerkung und beim Umschalten des Settings aus. Ein Klick prueft alle Bedingungen erneut und ruft `ResetInstances()` per Typpruefung und `pcall`; der Klick allein loescht nichts. Erst eine `CHAT_MSG_SYSTEM`-Meldung, die auf das aus `INSTANCE_RESET_SUCCESS` gebaute, verankerte Muster passt (Magic-Zeichen maskiert, `%s` bzw. `%1$s` als Capture), loescht die Vormerkung; `INSTANCE_RESET_FAILED` und `INSTANCE_RESET_FAILED_OFFLINE` lassen sie fuer einen weiteren Versuch stehen, secret Meldungen werden ignoriert. Mit `instanceResetAnnounce == true` (Pattern B, Default aus) nennt isiLive den zurueckgesetzten Dungeon einmal im Gruppenchat (`ContextHelpers.SendPartyChatMessage`, ohne Farbcodes), aber nur wenn die Erfolgsmeldung binnen 10 Sekunden nach dem eigenen Klick kommt. Die Events laufen ueber den statisch registrierten Haupt-Dispatcher (`ChallengeLifecycle.WithInstanceResetTap` nach dem jeweiligen Handler); es kommen keine neuen Events hinzu. Die Simulations-Tablet-Aktion C12 (Reiter `Key-Ende`, Umschalter; seit Regel 271 nicht mehr automatisch beim Demo-Start) setzt eine sitzungsgebundene Demo-Markierung (`InstanceReset.SetDemoActive`), die Vormerkung, Instanz-, Gruppen- und Leiterbedingung ersetzt, und schaltet `instanceResetButtonEnabled` ueber den Demo-Snapshot temporaer ein (auch persistiert, damit ein Reload die Wahl des Users zurueckholt); der Button laeuft durch denselben Sichtbarkeits- und Platzierungspfad (M und M+). Ein Demo-Klick ruft nie `ResetInstances()` und sendet keinen Chat: er loescht nur die Demo-Markierung und gibt einen lokalen Hinweis aus. Demo-Ende, F3 und das Schliessen des Tablets entfernen die Markierung und stellen das Setting wieder her; eine echte Vormerkung bleibt davon unberuehrt.
- Erforderliche Tests:
  - Instance reset button shows for the leader outside after a season key and clears on the reset message
  - Instance reset button counts an abandoned season key
  - Instance reset button stays hidden for a non-leader and a secret leader value
  - Instance reset button stays hidden with the setting off and follows the toggle
  - Instance reset pending mark expires after one hour
  - Instance reset ignores keys outside the active season
  - Instance reset failure keeps the mark and a foreign reset is not announced
  - Instance reset announce stays silent with the announce setting off
  - Instance reset button hides again when the leader re-enters an instance
  - Instance reset button splits the M+ toolbar row without overlap
  - Instance reset button takes the next leader slot in the M layout
  - Instance reset system message pattern escapes magic characters and positional placeholders
  - Demo shows the instance reset button in the M+ layout and a demo click never resets
  - Demo shows the instance reset button in the M layout and the demo end hides it
  - Simulation tablet C12 toggles the demo reset button and F3 and closing remove it
  - Demo reload with a persisted snapshot restores the reset setting and keeps the window lock

### RULE-KICK-INS-LEERE
- Regelnummer: 236
- Status: aktiv
- Zusammenfassung: Erkennt `controller.OnCast` in `game/isiLive_kick_tracker.lua` einen eigenen Interrupt (Primaerpfad ueber `GetSpellDataByID` oder Extras-Pfad), merkt sich der Controller Zeitpunkt (`GetTime`) und Fenster des Kicks; ein neuer Kick ersetzt den alten. Fenster (im Code als `CALIBRATE IN-GAME` markiert): 0,03 Sekunden (kalibriert an den Probe-Logs 2026-11-12 bis 2026-11-14), Pet-Kicks (noch Startwert) (`castUnit == "pet"`) 0,6 Sekunden, Solar Beam (78675) 0,6 Sekunden; eine Unterbrechung vor dem eigenen Cast-Event zaehlt nur, wenn sie denselben `GetTime`-Zeitstempel traegt (derselbe Frame, dessen Event-Reihenfolge nicht dokumentiert ist); jede Unterbrechung aus einem frueheren Frame gehoert einem schnelleren Mitspieler, der eigene Kick kam zu spaet und zaehlt als "Kick ins Leere" (Toleranz 0, Benutzerentscheidung 2026-11-08: im Combat-Log eines +17 kamen 4 von 37 eigenen Kicks 32 bis 231 ms nach dem Interrupt eines Mitspielers, eigene Treffer folgten dem Cast in 32 Faellen nach 2 bis 4 ms). Ausgenommen sind Kicks, die auch ohne gegnerischen Zauber wirken: Avenger's Shield (31935) sowie Axe Toss (119914, Pet-Cast 89766); diese Liste ist ingame zu verifizieren. Gegnerische Unterbrechungen kommen ueber `UNIT_SPELLCAST_INTERRUPTED` und `UNIT_SPELLCAST_CHANNEL_STOP` (Signatur seit 12.0.0 `unitTarget, castGUID, spellID, interruptedBy, castBarID`, laut warcraft.wiki.gg `SecretWhenUnitSpellCastRestricted`). Beide Events sind statisch und ohne Unit-Filter in der Event-Registry (`core/isiLive_bootstrap.lua`) eingetragen, mit `combat=true` und `hidden=true`, und fallen unter den Raid-Hard-off (Regel 11); der Handler liest zuerst `missedKickAlertEnabled` und, nur wenn der Alarm aus ist, ob ein Run-Zaehler aus Regel 240 laeuft; ist beides nicht der Fall (und der Probe-Modus aus), kehrt er sofort zurueck. Gezaehlt werden nur die Unit-Tokens `target`, `focus`, `nameplateN` und `bossN`, wenn `UnitCanAttack("player", unit)` nicht lesbar `false` liefert; ein secret Unit-Token oder ein secret bzw. fehlerhaftes `UnitCanAttack` zaehlt als Unterbrechung, weil das nur einen Hinweis unterdruecken kann. Bei `UNIT_SPELLCAST_CHANNEL_STOP` zaehlt nur ein vorhandenes `interruptedBy` (secret oder nicht-leerer String); ein Kanal ohne `interruptedBy` endete regulaer. Fuer `interruptedBy` gilt: nur `Validators.IsSecretValue` und bei nicht-secret Werten `type` duerfen es beruehren; es wird nie verglichen, konvertiert oder als Schluessel benutzt, und wer unterbrochen hat, spielt keine Rolle. Nach Ablauf des Fensters (`C_Timer.After`) gilt der Kick als getroffen, wenn die zuletzt gezaehlte Unterbrechung im Fenster lag, auch wenn ein Mitspieler im selben Frame oder innerhalb des Fensters unterbrochen hat; sonst als "Kick ins Leere". Der Hinweis erscheint nur bei `missedKickAlertEnabled == true` (Pattern B, Default aus), ausserhalb des Raids, bei `InCombatLockdown() == true` sowohl beim Kick als auch beim Urteil und, solange `missedKickOnlyInKey ~= false` gilt (Pattern A, Default an), nur mit aktiver Challenge-Map. Er nutzt den kurzen roten Bildschirmtext der Todeswarnung (`ui/isiLive_death_alert.lua`, Text `MISSED_KICK_ALERT`) und ersetzt keine noch sichtbare Tod- oder PI-Warnung. Mit `missedKickSound == true` (Pattern B, Default aus) spielt zusaetzlich der Registry-Eintrag `missed_kick` (SoundKit `RAID_WARNING`) ueber `SoundUtils` auf `soundOutputChannel`. Die drei Schalter stehen im Anzeige-Abschnitt der Einstellungen nach dem Instanz-Reset-Schalter und werden von "Anzeige zuruecksetzen" mit zurueckgesetzt. Die Simulations-Tablet-Aktion E6 (Kategorie Alerts; E5 bleibt stillgelegt) zeigt den Hinweis ohne Key, Kampf oder Kick und spielt die Sound-Vorschau unabhaengig von `missedKickSound`; sie veraendert keine Einstellung.
- Ersetzte Festlegung (Regel 240, 2026-11-09): "der Handler liest zuerst nur `missedKickAlertEnabled` und kehrt bei aus sofort zurueck". Grund: Benutzerentscheidung, verfehlte eigene Kicks im Key auch bei ausgeschaltetem Alarm zu zaehlen; dafuer braucht jeder eigene Kick im laufenden Key ein Urteil.
- Ersetzte Festlegung (2026-11-08): "eine Unterbrechung bis 0,1 Sekunden vor dem eigenen Cast-Event zaehlt ebenfalls, weil die Event-Reihenfolge innerhalb eines Server-Updates nicht dokumentiert ist" sowie "wenn irgendeine gezaehlte Unterbrechung im Fenster lag, auch wenn ein Mitspieler gleichzeitig unterbrochen hat (ein verpasster Hinweis ist besser als ein falscher)". Grund: Benutzerentscheidung, dass ein zu spaeter Kick nach dem Interrupt eines Mitspielers als verfehlt zaehlt; die 0,1-Sekunden-Toleranz wertete genau diese Faelle als Treffer. Die Fenster nach dem Cast (0,25 s / 0,6 s) bleiben unveraendert.
- Ersetzte Festlegung (2026-11-14): Standardfenster "0,25 Sekunden". Grund: Benutzerentscheidung nach den Probe-Logs 2026-11-12 bis 2026-11-14 (Kick 1766, rund 160 Kicks): echte Treffer kamen im selben Frame (0 ms), zweimal einen Frame spaeter (13 und 16 ms); ein Interrupt eines Mitspielers 39 ms nach dem eigenen Kick, den der Damage-Meter nicht als eigenen zaehlte, galt mit 0,25 s als Treffer. Pet-Kicks und Solar Beam bleiben bei 0,6 Sekunden.
- Erforderliche Tests:
  - Missed kick alert shows after an own kick without any hostile interrupt
  - Missed kick alert plays its sound on the configured channel when enabled
  - Missed kick alert stays silent when a hostile interrupt lands inside the window
  - Missed kick alert counts a teammate interrupt inside the window as landed
  - Missed kick alert counts a late kick after a teammate interrupt as missed
  - Missed kick alert ignores friendly interrupts and naturally ended channels
  - Missed kick alert treats a secret interruptedBy as an interrupt without touching it
  - Missed kick alert stays off with the setting off
  - Missed kick alert stays off outside combat
  - Missed kick alert only-in-key option limits the alert to running keys
  - Missed kick alert skips excluded kicks that work without a target cast
  - Missed kick alert does not replace a death alert still on screen
  - Simulation tablet E6 previews the missed-kick notice and sound without a key
### RULE-EIGENES-KONFIGURATIONSFENSTER
- Regelnummer: 237
- Status: aktiv
- Zusammenfassung: Blizzards Settings-Suche findet keine Optionen einer Canvas-Kategorie, weil `SettingsPanelMixin:FindInitializersMatchingSearchText` (12.1.5) nur die Initializer von Vertical-Layout-Kategorien durchsucht (User-Entscheidung 2026-11-07: eigenes Fenster mit eigener Suche wie WeakAuras/Details/DBM/Plater). `ui/isiLive_config_window.lua` (`ConfigWindow`) erzeugt das Fenster `isiLiveConfigWindow` (780x640, Strata `HIGH` ueber dem Hauptfenster in `MEDIUM`, `SetToplevel`, am Bildschirm geklemmt, startet geschlossen); `SettingsPanel.Create` dockt den unveraenderten Settings-Canvas (Navigation, Abschnitte, `deferBuild` nach Regel 169) unter dem 27-px-Titelband an und registriert keine Canvas-Kategorie mehr. Das Fenster traegt den `MAIN_FRAME`-Backdrop samt Titelband (`UICommon.CreatePanelChrome`) und folgt damit dem Design-Umschalter (Regel 233, Modern: runde Fensterform) und der Hintergrund-Deckkraft (`ApplyBgAlpha` mit `settingsWindow`); der Canvas darunter traegt das Preset `CONFIG_CANVAS` mit fester Deckkraft `UICommon.CONFIG_CANVAS_ALPHA` (0,85), damit die Optionen bei jeder Deckkraft lesbar bleiben. Nur das Titelband verschiebt das Fenster; das Loslassen speichert Anker, Bezugspunkt und Versatz in `IsiLiveDB.configWindowPosition` (Schema-Eintrag, Default `CENTER` 0/0), und jedes `Open()` setzt das Fenster an die gespeicherte Stelle; ein ungueltiger Anker oeffnet zentriert. Der Fenstername steht einmal in `UISpecialFrames`, ESC schliesst es. Der Schliessen-Button oben rechts schliesst es ebenfalls. `Open`, `Close`, `Toggle` und `IsOpen` liegen am Settings-Panel; `CreateFactoryContext` legt `ctx.OpenConfig`, `ctx.CloseConfig` und `ctx.ToggleConfig` an, die das Panel bei jedem Aufruf lesen. `/isilive settings`, der Einstellungs-Button im Titelband des Hauptfensters, der Minimap-Rechtsklick, der AddonCompartment-Rechtsklick und die isiLive-Aktion im ESC-Panel oeffnen das Fenster; keiner ruft `Settings.OpenToCategory`. Jedes `Open()` baut beim ersten Mal und malt danach Texte und DB-Werte neu (`Refresh`); Sprachwechsel, Design-Wechsel und Deckkraft wirken bei offenem Fenster sofort, Titel und Stub-Texte folgen der Sprache auch vor dem ersten Bau. Das Fenster und der Settings-Baum enthalten kein Secure-Template: Oeffnen, Schliessen und Verschieben sind auch waehrend `InCombatLockdown` erlaubt; Optionen, die geschuetzte Frames beruehren, behalten ihre bestehende Kampf-Verzoegerung (z. B. Skalierung und Position des Hauptfensters). In Blizzards Settings bleibt eine Vertical-Layout-Kategorie (`Settings.RegisterVerticalLayoutCategory`) mit Kopfzeile (Logo plus Kurzhinweis `SETTINGS_STUB_HINT`) und einem Button-Initializer (`CreateSettingsButtonInitializer` mit `addSearchTags = true`, Label `SETTINGS_STUB_LABEL`, Button `BTN_OPEN_CONFIG`) plus den Klartext-Tags `isiLive` und `isi Live`, damit Blizzards Suche isiLive in jeder Sprache findet; ein Sprachwechsel aktualisiert die Initializer-Daten und taggt die neuen Woerter. Der Stub-Button schliesst ausserhalb des Kampfs Blizzards Settings-Panel per `HideUIPanel(SettingsPanel)` und oeffnet dann das Fenster; im Kampf ruft er `HideUIPanel` nicht auf (Blizzards `CheckProtectedFunctionsAllowed` lehnt es fuer Addon-Code ab), sondern oeffnet das Fenster und hebt es ueber das Settings-Panel. Ohne die 12.x-Vertical-Layout-API gibt es keinen Stub; das Fenster funktioniert trotzdem. Die eigene Suche im Fenster (Stufe 2) regelt Regel 241; ihre Quelle `settingsPanel.GetSearchEntries()` liefert nach dem Bau jedes beschriftete Control mit Schluessel, aktuellem Label, Beschreibung und Label-Region, dazu die Sound-Checkboxen aus `controls.soundChecks` als `soundChecks.<key>`, nach Schluessel sortiert; vor dem Bau ist die Liste leer.
- Ersetzte Festlegung (Regel 241, 2026-11-09): "Fuer die spaetere eigene Suche (Stufe 2) liefert `settingsPanel.GetSearchEntries()` nach dem Bau jedes beschriftete Control mit Schluessel, aktuellem Label, Beschreibung und Label-Region, nach Schluessel sortiert; vor dem Bau ist die Liste leer." Grund: Die Suche ist umgesetzt (Regel 241), und die Sound-Checkboxen in der verschachtelten Tabelle `controls.soundChecks` fehlten in der Liste.
- Erforderliche Tests:
  - Config window opens builds and closes without touching Blizzard settings
  - Config window registers with UISpecialFrames so ESC closes it
  - Config window stores the dragged position and reopens there after a reload
  - Config window Blizzard stub is searchable and its button opens the window
  - Config window stub button in combat keeps the Blizzard panel and still opens
  - Config window opens and closes in combat without protected calls
  - Config window relabels title and stub on a language switch while open
  - Config window follows the design switch and the background opacity
  - Settings panel exposes labelled search entries for the config window search
  - DBSchema fills the config window position default and repairs a broken anchor
  - factory composition root: every settings open path builds the deferred panel on its first display
  - factory_minimap: right-click opens the isiLive config window
  - factory_minimap: AddonCompartment entry shares the minimap launcher behaviour
  - factory split coverage: localization panel callbacks and center teleport refresh execute

### RULE-RUN-KICKS-KICKSPALTE
- Regelnummer: 238
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-08: Nach einem Key zeigt die Kick-Spalte (`row.kick`) wie die DPS-Spalte den letzten Run. Getroffene Kicks je Mitglied stammen aus der Interrupts-Session des Damage-Meters (`C_DamageMeter.GetCombatSessionFromType(<Sessiontyp der DPS-Erfassung>, Enum.DamageMeterType.Interrupts)`; der Enum-Wert wird zur Laufzeit gelesen, fehlt er oder ist er secret, gibt es keine Werte) und werden im selben Erfassungsdurchgang, mit derselben Namensnormalisierung und derselben spaeten Erfassung wie DPS (Regel 118) gelesen, nur fuer Mitglieder mit erfasstem DPS-Eintrag. Die Liste zaehlt nur, wenn Sessiontabelle und jede Quelle lesbar sind (Name und `totalAmount` als Plain-Werte, nicht negativ); ein Mitglied des Runs, das in ihr fehlt, gilt nur dann als 0 getroffen, wenn jeder Kick der Liste einem Mitglied des Runs gehoert. Steht ein Kick unter einem Begleiter oder einem anderen Namen (`sourceCreatureID` > 0 oder kein Mitglied des Runs), ist sein Besitzer unbekannt (das Meter nennt ihn nicht): fehlende Mitglieder haben dann keinen Wert statt 0, gelistete behalten ihren Meterwert (ohne Begleiter-Kicks). Praezisierung vom 2026-11-22 (Key-Logs Map 249 und 250 vom 2026-11-21: Begleiter-Kicks unter eigenem Namen, je zwei unbelegte Nullen); ersetzt "dann gilt ein Mitglied des Runs, das in ihr fehlt, als 0 getroffen". Ist eine Quelle maskiert oder die Liste unlesbar, hat kein Mitglied einen Wert, bis das Nachlesen der Kicks aus Regel 118 im Fenster der Erfassung eine vollstaendig lesbare Liste findet. Versuche (Casts) zaehlt nur der eigene Client: jeder vom Kick-Tracker in `controller.OnCast` erkannte eigene Interrupt (Primaer- und Extras-Pfad, Pet-Kicks eingeschlossen) zaehlt einmal; die Ausnahmen aus Regel 236 (Avenger's Shield 31935, Axe Toss 119914/89766) zaehlen nicht, weil sie auch ohne Ziel-Cast wirken und meist fuer Schaden oder Stun gewirkt werden. Der Zaehler beginnt bei `CHALLENGE_MODE_START` bei 0 und ist vorher unbekannt (Reload mitten im Key = unbekannt); ein Cast der beobachteten Unit mit maskierter Spell-ID macht ihn fuer den Run unbekannt. Der Wert wird bei `CHALLENGE_MODE_COMPLETED` beziehungsweise beim Aufzeichnen eines abgebrochenen Keys gelesen und an der Run-Identitaet mitgefuehrt, auch in die spaete Erfassung. Liegt die Cast-Zahl unter der getroffenen Zahl, ist sie nachweislich unvollstaendig und entfaellt. Die eigene Cast-Zahl des letzten erfassten Runs geht als `KC`-Suffix des `DPS`-Pakets mit Map-ID und Stufe an isiLive-Peers (Regel 48); ein Empfaenger paart sie nur mit seinem eigenen Snapshot desselben Runs (gleiche Map-ID und Stufe), getroffen bleibt immer sein eigener Meterwert. Anzeige: `Casts/Getroffen` (z. B. `37/32`), wenn beide bekannt sind und das Paar hoechstens fuenf Zeichen hat (die Spalte ist 32 px breit), sonst nur die getroffene Zahl; ohne getroffenen Wert bleibt die bisherige Kick-Anzeige aus Regel 50. Waehrend eines laufenden Keys (aktive Challenge-Map) bleibt die Kick-Cooldown-Anzeige; `CHALLENGE_MODE_START` und der Beginn eines verfolgten M0-Runs (`trackedPartyRun`) blenden die Run-Kicks des vorigen Runs aus, bis der neue Run erfasst ist; der M0-Beginn setzt den Cast-Zaehler nicht zurueck, ein M0-Run hat daher nur getroffene Kicks. Die Lebensdauer folgt sonst dem DPS-Wert: Session-Snapshot bis zur naechsten Erfassung, der eigene Eintrag zusaetzlich persistiert in `IsiLiveDB.stats.playerLastRunByCharacter` (Felder `kicksLanded`, `kicksCast`, ohne Migration, beim Lesen auf ganze Zahlen >= 0 geprueft). Der Key-Zustand wird je Render beziehungsweise Kick-Spalten-Refresh hoechstens einmal gelesen und gar nicht, solange keine Run-Kicks vorliegen. Die Spalte ist nur in den Layouts M und M+ sichtbar; H und V zeigen keine Roster-Zeilen. Der Roster-Tooltip zeigt `TOOLTIP_LAST_RUN_KICKS` ("Kicks last run: %d cast, %d landed") beziehungsweise `TOOLTIP_LAST_RUN_KICKS_LANDED` in allen fuenf Sprachen. Der `[STATS]`-Trace nennt je Versuch `kicks=read|unreadable|none` und `kicksCast`. Die Kick-Spalte ist 44 px breit (endet im M+-Layout bündig am rechten Inhaltsrand bei 492 px), damit das Paar `gewirkt/getroffen` ungekuerzt passt; 32 px schnitten es im Spiel zu `24...` ab. Meldet die Zelle trotzdem einen abgeschnittenen Text (`IsTruncated`, z. B. bei groesserer Schrift), zeigt sie nur die getroffenen Kicks statt eines Paars mit Auslassungspunkten.
- Erforderliche Tests:
  - Run kicks show cast and landed for the own row and landed for members without isiLive
  - Run kicks give no zero while a pet kick has no known owner
  - Run kicks sync the own cast count to peers from the real sender bytes
  - Run kicks hide again when the next key starts
  - Run kicks hide when a Mythic 0 run starts
  - Run kicks fill late after leaving the instance when the key end was masked
  - Run kicks stay empty when the meter stays masked or only the Interrupts list is masked
  - Run kicks fill later when the late capture met one masked Interrupts name
  - Run kicks late read covers a key-end capture that met one masked Interrupts name
  - Run kicks drop the cast count after a masked own cast
  - Run kicks drop a cast count below the landed count
  - Roster tooltip shows the run kicks of the last key as cast and landed

### RULE-PROBE-MODUS-LAUFZEITLOG
- Regelnummer: 239
- Status: aktiv
- Zusammenfassung: Benutzeranfrage vom 2026-11-08: Statt `/run`-Zeilen ingame zu tippen, zeichnet ein Probe-Modus die Antworten der Ingame-APIs automatisch im vorhandenen Laufzeit-Log-Ring (`IsiLiveDB.runtimeLog`, 1500 Eintraege) auf. Modul `logic/isiLive_probe_log.lua` (`ProbeLog`); die Senke ist `runtimeLogController.AppendLog`, angebunden in `factory/isiLive_factory_frame_bridge.lua`. Schalter: `IsiLiveDB.probeLogEnabled` nach Pattern B (Standard aus, im DB-Schema als Boolean mit Standard `false`), wie `runtimeLogEnabled` ein Admin-Werkzeug, das jedes Laden (Reload, neuer Login) per `ADDON_LOADED` wieder ausschaltet; `/isilive probe on|off|status` (ohne Argument umschalten) mit lokalisierter Bestaetigung in allen fuenf Sprachen sowie Checkbox im Abschnitt Administrativ. Probe-Zeilen umgehen die `runtimeLogEnabled`-Sperre (der Schalter wird bei jedem `ADDON_LOADED` zurueckgesetzt) und veraendern den Laufzeit-Log-Schalter nicht; ist das Laufzeit-Log aus, weist die Bestaetigung darauf hin, dass nur `[PROBE]`-Zeilen aufgezeichnet werden. Die erste Probe-Zeile einer Sitzung ist `event=probe_session` mit Version und Laufzeit-Log-Zustand. Proben (alle nur lesend, `pcall`, Enum-Werte zur Laufzeit gelesen): (1) `event=meter` liest `C_DamageMeter.GetCombatSessionFromType` fuer `Enum.DamageMeterSessionType` Overall/Current x `Enum.DamageMeterType` DamageDone/Interrupts und schreibt Anwesenheit, Quellenanzahl, Anzahl secret Eintraege, Namen und `totalAmount` sowie lesbare `Name:Wert`-Paare (hoechstens acht); Zeitpunkte: `PLAYER_REGEN_ENABLED` im laufenden Key (`between_pulls`), `CHALLENGE_MODE_COMPLETED`/`CHALLENGE_MODE_RESET` und fuenf Sekunden danach, nach dem Key innerhalb von 900 Sekunden bei lesbar "nicht in einer Instanz" (`PLAYER_ENTERING_WORLD`/`ZONE_CHANGED_NEW_AREA`) und bei einer auf `Inactive` gefallenen Einschraenkung (je hoechstens drei); (2) `event=threat` zwei Sekunden nach `PLAYER_REGEN_DISABLED` im laufenden Key: `nameplate1..40`, `UnitCanAttack` (secret gezaehlt und wie feindlich behandelt), Verteilung von `UnitThreatSituation("player", unit)` auf 0/1/2/3/nil/secret; (3) `event=own_cast` beim eigenen `UNIT_SPELLCAST_SUCCEEDED` (im vorhandenen Kick-Tracker-Pfad, keine zweite Registrierung): ob Spell-ID und castGUID secret oder lesbar sind, einmal pro Zauber und Key; (4) `event=kick` fuer jeden eigenen Kick auch bei ausgeschaltetem Kick-ins-Leere-Alarm: Fenster aus dem scharf gestellten Kick des Trackers, Urteil (`landed`, wenn die erste feindliche Unterbrechung im selben Frame oder innerhalb des Fensters liegt, sonst `missed`; ausgenommene Kicks `excluded`), Millisekunden bis zur ersten feindlichen Unterbrechung innerhalb einer Sekunde (sonst `none`) und eine Unterbrechung bis zwei Sekunden vor dem Cast; die feindlichen Unterbrechungen laufen durch denselben Filter wie Regel 236; (5) `event=chat_lockdown`: Wechsel von `C_ChatInfo.InChatMessagingLockdown()` (seit 12.0.5 ohne Grund-Rueckgabe) bei Key-Start/-Ende, Kampfbeginn/-ende und Einschraenkungswechsel; (6) `event=restriction`: jedes `ADDON_RESTRICTION_STATE_CHANGED` mit zur Laufzeit aufgeloesten Namen aus `Enum.AddOnRestrictionType`/`Enum.AddOnRestrictionState`. Der Key-Autostart (K1) wird nicht geprueft, weil die Probe den Key starten wuerde; `CHALLENGE_MODE_KEYSTONE_SLOTTED` und `START_PLAYER_COUNTDOWN` sind nicht registriert, protokolliert wird nur `event=key_start`. Budgets pro Key-Segment (beginnt bei `CHALLENGE_MODE_START` oder beim Laden): Meter hoechstens einmal pro Phase alle 10 Sekunden und hoechstens 30 Schnappschuesse (je vier Zeilen), 60 Bedrohungsproben, 40 Zauber, 80 Kicks, 80 Einschraenkungszeilen, 40 Chat-Sperr-Zeilen; das erste abgewiesene Budget schreibt einmal `event=cap_reached`. Jeder Wert aus dem Client wird vor Vergleich, Arithmetik oder Stringumwandlung mit `IsSecretValue` geprueft und nur als Wort `secret` protokolliert. Ausgeschaltet kostet jeder Hook eine Tabellenlesung und eine Boolean-Pruefung, es wird kein Timer gestartet und keine Probe-API gelesen. Im Raid laeuft keine Probe (Regel 11). Probes senden nie Chat- oder Addon-Nachrichten und registrieren keine Events. Erweiterung vom 2026-11-12 (Vorab-Fragen K4 und K6): Die Threat-Zeile traegt zusaetzlich `self=` mit dem Ein-Argument-Aufruf `UnitThreatSituation("player")` (hoechster eigener Status ueber alle Gegner; Zahl, `nil`, `secret` oder `error`). `READY_CHECK` (nicht im Raid-Modus) schreibt hoechstens 20 Zeilen pro Run-Segment `event=ready_check inKey=... inInstance=... inCombat=...` mit der Lesbarkeit der eigenen Buffs ueber `C_UnitAuras.GetAuraDataByIndex("player", i, "HELPFUL")` (hoechstens 40: Anzahl, maskierte Auren, maskierte `spellId`, maskierte `expirationTime`, Fehler), ob `C_UnitAuras.GetPlayerAuraBySpellID` fuer die erste lesbare Spell-ID lesbar antwortet (`readable`/`nil`/`secret`/`error`/`no_candidate`/`api_missing`) und `GetWeaponEnchantInfo()` je Haupt- und Nebenhand (vorhanden, Restminuten, Enchant-ID; maskierte Werte als `secret`). Es werden nur Zaehler und Zahlen geschrieben, keine Aurennamen. Erweiterung vom 2026-11-12 (Bericht): `/isilive probe report` liest alle `[PROBE] event=...`-Zeilen des ganzen Laufzeit-Log-Rings (`runtimeLogController.GetLinesContaining`, ueber `ProbeLog.Attach` als `readLog` angebunden; auch bei ausgeschaltetem Probe-Modus, ohne ihn einzuschalten) und gibt mit `printNoLogFn` je Frage genau eine lokalisierte Zeile aus (Modul `logic/isiLive_probe_report.lua`, `ProbeReport`; Schluessel `PROBE_REPORT_*` in allen fuenf Sprachen); der Bericht selbst landet nie im Ring. Ohne Probe-Zeile erscheint nur `PROBE_REPORT_EMPTY`. Urteile kommen ausschliesslich aus geloggten Feldern: `ja`, wenn nur lesbare Antworten vorliegen, `nein`, wenn nur maskierte, `teilweise` bei beiden, sonst `unbekannt`. Ein Meter-Schnappschuss ist eine Folge aufeinanderfolgender `event=meter`-Zeilen derselben Phase, die mit Overall x DamageDone (oder einer `api=`-Zeile) beginnt; er ist secret, wenn eine Zeile `present=secret`, `sources=secret` oder einen secret Zaehler > 0 traegt, und lesbar, wenn keine Zeile secret ist und eine Zeile `present=yes` mit mindestens einer Quelle meldet. K9 wertet `between_pulls`, K11 am Key-Ende `key_completed`/`key_reset` samt `+5s` und spaeter `post_key_outside_instance`/`post_key_restriction_lifted`. K6 wertet nur `event=threat`-Zeilen mit `inKey=yes` und `plates=`: lesbar sind `threat0..3`, secret ist `threatSecret`; die eigene Bedrohung zaehlt `self=` als Zahl lesbar oder `secret` (aeltere Zeilen ohne `self=` zaehlen nicht); dazu die Summe `hostileSecret`. K4 je `event=ready_check`: Buffs secret bei maskierten Auren, Spell-IDs oder Ablaufzeiten oder `bySpellID=secret`, lesbar bei mindestens einer Aura ohne Maskierung; Waffe secret bei einem `secret`-Feld, lesbar bei einem Slot `yes` mit lesbaren Minuten und Enchant-ID. Eigene Unterbrechungs-Spell-IDs: `ja` bei einer `own_cast`-Zeile mit `kick=yes` und `spellIDSecret=no`; `nein` nur, wenn alle geloggten eigenen Casts eine secret Spell-ID haben; sonst `unbekannt`. Chat-Sperre im Key: `ja` bei einer `inKey=yes`-Zeile mit `value=yes`, `nein` bei nur `value=no`, sonst `unbekannt` (secret wird gezaehlt). K3: Anzahl der `event=kick`-Zeilen, `landed`/`missed`/`excluded` und min/Median/max von `firstInterruptAfterMs` ueber die geloggten Zahlen (bei gerader Anzahl der untere mittlere Wert, damit jede Zahl geloggt ist); ohne Kick-Zeile `unbekannt`. Einschraenkungswechsel: Anzahl, secret Anzahl und Typnamen in Reihenfolge des ersten Auftretens, `ja` ab einer Zeile, sonst `unbekannt`. `event=cap_reached` erscheint als eigene Zeile mit Probe-Namen und Anzahl. Fehlende Felder, Zeilen ohne `event=` und aeltere Formate werden toleriert und zaehlen nicht als Beleg. Ein abgeschlossener Key hebt die ChallengeMode-Sperre im selben Frame auf, in dem `CHALLENGE_MODE_COMPLETED` kommt (Probe-Log vom 2026-11-14); die Zeile `key_end trigger=restriction_lifted kind=left` wartet deshalb einen Frame (`C_Timer.After(0)`) und entfaellt, wenn der Abschluss den Key inzwischen beendet hat. Das Fenster nach dem Key und dessen Meter-Lesung beginnen weiter sofort. Erweiterung vom 2026-11-21 (Vorhaben Defensiv-/External-Cooldowns der Gruppe): zwei Proben klaeren, ob Mitspieler-Casts und Mitspieler-Auren im Key und zum Vergleich ausserhalb fuer Addons lesbar oder secret sind. (7) `event=party_cast` fuer `UNIT_SPELLCAST_SUCCEEDED` von `party1` bis `party4`. Die Party-Proben liegen im eigenen Modul `logic/isiLive_probe_party.lua` (`ProbeParty`, in der TOC direkt nach `ProbeLog`), das Senke, Budget und Phasenleser ueber `ProbeLog.Internal` nutzt und von `ProbeLog` an jeder Segmentgrenze und vor dem Bericht aufgerufen wird. Ausnahme von "registrieren keine Events": `logic/isiLive_probe_party.lua` registriert das Event einmal im Hauptchunk ueber `EventUtils.SafeRegisterUnitEvent` (Regel 258) auf zwei eigenen Frames (`party1`/`party2` und `party3`/`party4`, weil `RegisterUnitEvent` hoechstens zwei Units je Frame annimmt, Regel 149); nur wenn ein Frame nicht erzeugbar ist oder `RegisterUnitEvent` fehlt, registriert ein einzelner Frame das Event ungefiltert ueber `EventUtils.SafeRegisterEvent`, und der Handler verwirft jede Unit ausser `party1` bis `party4`. Der Dispatcher behaelt seinen Filter `player`/`pet`, kein vorhandener Handler sieht einen Party-Cast. Ausgeschaltet kostet ein Party-Cast eine Tabellenlesung und eine Boolean-Pruefung. Bei lesbarem `IsInRaid() == true` wird nichts protokolliert. Die Zeile traegt `unit`, `phase`, `inKey`, `inCombat`, `spellIDSecret`, `spellID` (die Zahl nur bei lesbarer Spell-ID, sonst `secret`), `castGUIDSecret` sowie `unitGUID`/`unitName` als `readable`/`secret`/`nil`/`error`/`api_missing`. (8) `event=party_aura` im vorhandenen `UNIT_AURA`-Dispatcherpfad (nach der Raid-Pruefung, nur `party1` bis `party4`): `info` (`table`/`nil`/`secret`/`not_a_table`), `fullUpdate`, `added` (Anzahl der hinzugefuegten Auren, hoechstens 40 gelesen, `+` bei mehr, oder `secret`/`error`/`none`) und fuer die erste hinzugefuegte Aura die Zustaende von `spellId`, `auraInstanceID`, `expirationTime`, `duration`, `sourceUnit`, `isHelpful` (`readable`/`secret`/`nil`/`error`, ohne Aura `n/a`); `byInstanceID` ruft `C_UnitAuras.GetAuraDataByAuraInstanceID(unit, id)` nur mit lesbarer Instanz-ID (`readable`/`fields_secret`/`secret`/`nil`/`error`/`api_missing`, ohne lesbare ID `no_id`). Einmal je Segment (ein Segment endet an jeder Kampfkante, am Key-Start und am Key-Ende) schreibt das erste Party-`UNIT_AURA` zusaetzlich `event=party_aura_scan` mit `C_UnitAuras.GetAuraDataByIndex(unit, i, "HELPFUL")` fuer `i` = 1 bis 8: Anzahl, secret Auren, vollstaendig lesbare Auren, secret Anzahl je Feld und Fehler (`error=call`/`field_read`). Felder und Listen werden nur ueber `rawget` unter `pcall` gelesen; ein Fehler wird als `error=` protokolliert und nie geworfen. Phasen: `pull` (Key, `InCombatLockdown` lesbar wahr), `between` (Key, lesbar falsch), `unknown` (Key, Kampfzustand unlesbar), `outside` (kein Key). Budgets je Run-Segment: 40 Cast- und 40 Aura-Zeilen je Phase, dazu hoechstens 8 Zeilen je Art zwischen zwei Segmentgrenzen, 40 Scans und 120 Zaehlerzeilen; Cap-Zeilen `party_cast_<phase>`, `party_aura_<phase>`, `party_aura_scan`, `party_tally`. Jeder Party-Cast und jede gepruefte Aura (hoechstens fuenf hinzugefuegte je Ereignis plus die Scan-Auren) zaehlt unabhaengig vom Zeilenbudget in einen Phasenzaehler, der an der naechsten Segmentgrenze (beim Key-Start vor dem Budget-Reset) und vor `/isilive probe report` als `event=party_tally at=<Anlass> phase=<Phase> inKey=<yes|no> casts castSpellSecret castSpellReadable castGuidSecret auraEvents auras auraSecret auraReadable auraErrors` geschrieben wird; Zaehler ohne Ereignis werden nicht geschrieben. Eine Aura zaehlt als secret, wenn sie selbst oder eines der sechs Felder secret ist, sonst als lesbar; Lesefehler zaehlen getrennt. Der Bericht summiert die `party_tally`-Zeilen getrennt nach `inKey=yes` und `inKey=no` und gibt je eine Zeile `PROBE_REPORT_PARTY_CASTS` (Urteil aus `castSpellReadable`/`castSpellSecret`, `n=` Summe `casts`, `secret=` Summe `castSpellSecret`) und `PROBE_REPORT_PARTY_AURAS` (Urteil aus `auraReadable`/`auraSecret`, `n=` Summe `auras`, `secret=` Summe `auraSecret`, dazu die Summe `auraErrors` als Lesefehler) in allen fuenf Sprachen aus. `C_UnitAuras.GetAuraDataByAuraInstanceID` steht in `ApiHealth.CHECKS` (Regel 251). Korrektur vom 2026-11-21 (Probe-Log Key Map 250, 0.9.550): `castGuidSecret` in `event=party_tally` zaehlt jeden Party-Cast mit maskierter castGUID des Events, also dieselbe Groesse, die die Zeile als `castGUIDSecret=yes` schreibt; bis dahin zaehlte der Zaehler eine maskierte `UnitGUID` und blieb 0, obwohl jede Zeile `castGUIDSecret=yes` trug. Erweiterung vom 2026-11-21 (Benutzerentscheidung Sensor-Ansatz fuer Mitspieler ohne isiLive, Vorhaben Defensiv-/External-Cooldowns der Gruppe): Modul `logic/isiLive_probe_auracontainer.lua` (`ProbeAuraContainer`, in der TOC direkt nach `ProbeParty`) prueft, ob Blizzards `AuraContainer` (`CreateFrame("AuraContainer", nil, parent, "CustomAuraContainerTemplate")`) Mitspieler-Defensives im Key ueber Secret Values bis in eine Anzeige tragen kann. Die Aura-IDs (Buff-ID, abweichende Cast-ID als `cast`) stehen seit 2026-11-22 nur in `DefensiveManifest` in `data/isiLive_defensives.lua` (Eintraege mit `probe = true`, Regel 267), Forbearance als `DefensiveManifest.forbearance`; `tools/check_db2.lua` prueft beide gegen die DB2-Tabellen. Frames entstehen nur bei eingeschaltetem Probe-Modus, nur bei lesbar "nicht im Kampf" und nie im Raid; Ausloeser sind `/isilive probe on` (auch ueber die Einstellung), Kampfende, Key-Ende, Zonenwechsel, `GROUP_ROSTER_UPDATE` (ausserhalb eines stabilen Raids) und ein Party-`UNIT_AURA`, nie der Key-Start; im Kampf schreibt der Versuch `event=ac_setup unit=frame status=deferred_in_combat`. Jeder Container-Aufruf laeuft unter `pcall`; das Modul registriert keine Events. (P1) Ein sichtbarer, verschiebbarer Rahmen mit Titel `PROBE_AC_TITLE` und je einer Zeile fuer `party1` bis `party4` (Unit und lesbarer Name) zeigt je Zeile drei Container mit hoechstens vier Symbolen: `HELPFUL` mit `candidateFilters.includeSpellIDs` aus dem Manifest, `HELPFUL|EXTERNAL_DEFENSIVE` und `HELPFUL|BIG_DEFENSIVE`; ein Filter, den `AuraUtil.IsValidFilterString` ablehnt, entfaellt als `skipped_filter_<Zustand>`. Protokolliert wird nur die eigene Konfiguration (`event=ac_config` mit Vorlage laut `C_XMLUtil.GetTemplateInfo`, Anzahl und Liste der Aura-IDs, Filterzustaenden, Sensor-Geometrie) und je Zeile `event=ac_setup` mit dem Ergebnis von Erzeugung, `AddAuraGroup`, `SetUnit` und `SetEnabled(true)` je Spalte (`ok`, `create_error`, `group_error`, `unit_error`, `enable_error`, `..._api_missing`) und dem ersten Fehlertext ohne Pfad. (P2) Je Party-Unit ein unsichtbarer Sensor-Container (Elternframe `UIParent`, Alpha 0, 1x1 an `TOPLEFT` mit x = -16) mit derselben ID-Liste, `maxFrameCount = 1` und `elementWidth = 60000`; gelesen wird `IsMouseOver(100000, -100000, 0, 0)`, danach `C_CurveUtil.EvaluateColorValueFromBoolean(Ergebnis, 1, 0)` und `StatusBar:SetValue(Wert)` auf dem Sensorbalken der Zeile, dazu `GetWidth()` und der Mauszeiger. Gelesen wird 0,1 Sekunden nach einem Party-`UNIT_AURA` (nur als Ausloeser, Payload ungelesen, hoechstens eine offene Lesung je Unit) und im Kampf alle 0,5 Sekunden fuer alle vier Units (hoechstens 4000 Takte je Run-Segment, Cap `ac_tick`); der Takt startet beim Kampfbeginn und endet am Kampfende, im Raid und bei ausgeschaltetem Modus. Eine Zeile `event=ac_sensor` (Unit, Ausloeser, Phase, `over` als `true`/`false`/`secret`/`error`, `curve`, `curveSecret`, `bar`, `width`, `cursor`, `change`) entsteht fuer die erste Lesung einer Unit je Segment und fuer jede Aenderung einer lesbaren Antwort, hoechstens 8 je Segment und 40 je Phase (Cap `ac_sensor_<Phase>`); jede Lesung zaehlt unabhaengig davon in `event=ac_tally at phase inKey reads overTrue overFalse overSecret overError overOther curveOk curveSecret curveError barOk barError cursorIn cursorOut cursorReadable cursorSecret cursorUnknown`, geschrieben an jeder Segmentgrenze und vor dem Bericht (hoechstens 120 je Run-Segment). (P3) Einmal je Run-Segment, eine Sekunde nach einem Kampfbeginn und nur bei lesbar "im Kampf": `SetUnit` (gleiches Token), `SetEnabled(false)`, `SetEnabled(true)`, `Hide`, `Show` auf einem eigenen Test-Container zwischen `event=ac_combat_ops stage=begin` und `stage=end` (Status je Aufruf, `shownAfter`); `ADDON_ACTION_BLOCKED` erscheint ueber das vorhandene `event=action_blocked`. (P4) Einmal ausserhalb eines Keys und einmal im Key je Run-Segment (bei Probe ein, Kampfbeginn, Kampfende, Key-Ende): `event=ac_secrets` mit `C_Secrets.ShouldAurasBeSecret`, `ShouldCooldownsBeSecret`, `HasSecretRestrictions` und `event=ac_secrecy` in Teilen zu zehn IDs: `GetSpellAuraSecrecy` fuer die Aura-IDs und Forbearance, `GetSpellCooldownSecrecy` plus `ShouldSpellCooldownBeSecret` fuer die Cast-IDs; Stufennamen kommen zur Laufzeit aus `Enum.SecrecyLevel`, maskierte Antworten stehen als `secret`. (P5) Jede Sensor-Lesung haelt fest, ob `GetCursorPosition` lesbar ist und innerhalb von `UIParent` liegt (`in`/`out`/`readable`/`secret`/`error`/`api_missing`). Probe aus oder Raid: Rahmen verbergen und jeden Container mit `SetEnabled(false)` stilllegen (`event=ac_suspended reason=probe_off|raid`, im Kampf alle zwei Sekunden neu versucht); zurueck in der Gruppe bzw. wieder eingeschaltet weckt `event=ac_resumed` dieselben Container (Container sind nicht zerstoerbar und werden nie neu gebaut). `/isilive probe report` gibt dazu je eine Zeile P1 bis P5 in allen fuenf Sprachen aus: `PROBE_REPORT_AC_VISIBLE` (Urteil aus erfolgreichen und gescheiterten Setup-Schritten, Hinweis auf die Screenshots), `PROBE_REPORT_AC_SENSOR` (im Key `ja`, wenn jede Lesung ohne Fehler lief, `nein`, wenn jede scheiterte, sonst `teilweise`; ausserhalb Urteil aus lesbaren gegen secret Antworten, dazu Anzahl aktiv), `PROBE_REPORT_AC_COMBAT` (`ja` ohne gescheiterten und ohne blockierten Aufruf, `nein` sonst, `unbekannt` ohne Test; blockiert zaehlen `action_blocked`-Zeilen zwischen den Markern und direkt nach `stage=end`), `PROBE_REPORT_AC_SECRETS` (letzter `aurasSecret` je Seite, Stufen je ID gezaehlt, Cooldowns secret im Key) und `PROBE_REPORT_AC_CURSOR`. Rahmentexte `PROBE_AC_*` in allen fuenf Sprachen. `C_CurveUtil.EvaluateColorValueFromBoolean`, `AuraUtil.IsValidFilterString`, `GetCursorPosition` und die vier `C_Secrets`-Funktionen stehen in `ApiHealth.CHECKS` (Regel 251).
- Erforderliche Tests:
  - Probe mode widens the ring and is switched off again by every load
  - Probe mode logs a completed key once when the restriction lifts in the same frame
  - Probe report gives yes verdicts from readable probe lines
  - Probe report gives no verdicts from masked probe lines
  - Probe report says unknown without probe data
  - Probe report mixes readable and masked answers and tolerates broken lines
  - Probe mode off writes no probe lines and reads no probe API
  - Probe mode logs readable damage meter sessions between pulls and at the key end
  - Probe mode logs masked damage meter sessions as secret without converting them
  - Probe mode logs a missing damage meter API
  - Probe mode samples nameplate threat two seconds into a key pull
  - Probe mode logs own cast readability once per spell and run
  - Probe mode logs kick calibration timings with the missed-kick alert off
  - Probe mode logs chat lockdown transitions and restriction changes with enum names
  - Probe mode reads the damage meter after a key outside the instance and on a lifted restriction
  - Probe mode throttles meter snapshots and caps every probe per run
  - Probe slash command toggles persists and reports status
  - DBSchema declares probeLogEnabled as a default-off boolean
  - Probe mode logs the one-argument own threat as secret without converting it
  - Probe mode logs own buff and weapon enchant readability on a ready check
  - Probe mode logs party cast readability per phase on unit-filtered frames
  - Probe mode caps party lines per segment and phase and still tallies every cast
  - Probe mode logs party aura readability, instance lookups and one scan per segment
  - Probe mode off ignores party casts and party auras
  - Probe mode tallies masked party castGUIDs, not masked unit GUIDs
  - Probe aura containers are not built without probe mode
  - Probe aura containers build out of combat with the configured filters and log the setup
  - Probe aura sensors read readable answers outside a key on UNIT_AURA and drive the bar
  - Probe aura sensors tick in a key pull and pass secret answers through the curve into the bar
  - Probe aura containers log a refused aura group and skip a filter the client rejects
  - Probe aura containers wait for the combat end, stay off in a raid and hide with probe mode off
  - Probe aura sensors cap lines per segment and phase and still tally every read
  - Probe aura container combat test counts failed and blocked calls

### RULE-RUN-KICKS-VERFEHLT
- Regelnummer: 240
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-09 (K3 optional freigegeben): isiLive zaehlt die eigenen verfehlten Kicks eines Keys. Der Zaehler lebt neben dem Cast-Zaehler aus Regel 238 im Kick-Tracker (`GetRunKickMissed`), beginnt bei `CHALLENGE_MODE_START` bei 0 und ist vorher unbekannt (Reload mitten im Key = unbekannt). Gezaehlt wird jedes Urteil `missed` aus `ResolveMissedKick` (Fenster, Toleranz 0 und Ausnahmen aus Regel 236); ausgenommene Kicks (Avenger's Shield, Axe Toss) zaehlen weder als Cast noch als verfehlt. Damit jeder eigene Kick eines laufenden Keys ein Urteil bekommt, plant die Factory den Urteils-Timer auch bei ausgeschaltetem Alarm, solange der Run-Zaehler aktiv und bekannt ist und eine Challenge-Map aktiv ist; gegnerische Unterbrechungen werden in diesem Fall ebenfalls aufgezeichnet (gleicher Filter wie Regel 236, unlesbare Daten zaehlen als Unterbrechung, der Zaehler ist dann hoechstens zu niedrig, nie zu hoch). Der Alarm selbst bleibt unveraendert: er erscheint nur, wenn sein Kontext beim Kick und beim Urteil aktiv war. Unbekannt wird der Zaehler fuer den Run, wenn ein noch wartendes Urteil verloren geht (ein neuer oder ausgenommener eigener Kick ersetzt den wartenden vor dem Urteil, oder es gibt kein `C_Timer.After`), und mit dem Cast-Zaehler bei einem maskierten eigenen Cast. Der Wert wird wie der Cast-Zaehler bei `CHALLENGE_MODE_COMPLETED` beziehungsweise beim Aufzeichnen eines abgebrochenen Keys gelesen, an der Run-Identitaet mitgefuehrt (auch in die spaete Erfassung) und im eigenen Eintrag als `kicksMissed` gespeichert (Session-Snapshot und `IsiLiveDB.stats.playerLastRunByCharacter`, ohne Migration); er gilt nur neben einer bekannten Cast-Zahl und nie ueber ihr. An isiLive-Peers geht er als `:KM:<verfehlt>` direkt nach dem `KC`-Suffix des `DPS`-Pakets (Felder 9 und 10 innerhalb der 10-Feld-Aufteilung); Clients bis 0.9.508 lesen nur die Felder 5 bis 8 und ignorieren ihn. Ein Empfaenger speichert ihn nur zusammen mit gueltigem `KC` und nur als ganze Zahl von 0 bis zur Cast-Zahl, sonst als unbekannt; gepaart wird er wie die Cast-Zahl nur mit dem eigenen Snapshot desselben Runs. Anzeige: Der Roster-Tooltip zeigt fuer die eigene Zeile und fuer isiLive-Peers mit bekannter Cast- und Verfehlt-Zahl `TOOLTIP_LAST_RUN_KICKS_MISSED` ("Kicks last run: %d cast, %d landed, %d missed") in allen fuenf Sprachen, sonst die Zeilen aus Regel 238. Die 32 px breite Kick-Spalte bleibt `Casts/Getroffen`; Statsbox und Key-Ende-Banner zeigen keine Kick-Zahlen (die Statsbox zeigt Charakterwerte, das Banner nur das Ergebnis). Der `[STATS]`-Trace nennt `kicksMissed`.
- Erforderliche Tests:
  - Missed kicks count own kicks without a hostile interrupt while the alert is off
  - Missed kicks sync to peers as the KM suffix from the real sender bytes
  - Missed kicks turn unknown when a kick's verdict is lost
  - Missed kicks start from zero at the next key start
  - Roster tooltip adds the missed kicks of the last key
  - Run kicks sync the own cast count to peers from the real sender bytes
  - Missed kick alert stays off with the setting off

### RULE-KONFIGURATIONSFENSTER-SUCHE
- Regelnummer: 241
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung (TODO Stufe 2 von Regel 237): Suche im eigenen Konfigurationsfenster. `ui/isiLive_config_window.lua` legt im Titelband links neben dem Schliessen-Button ein Suchfeld an (EditBox ohne Template, Backdrop-Preset `FLAT_BUTTON`, folgt damit Modern/Classic; Platzhalter `CONFIG_SEARCH_PLACEHOLDER`, Tooltip `CONFIG_SEARCH_TOOLTIP_TITLE`/`CONFIG_SEARCH_TOOLTIP_BODY`, hoechstens 64 Zeichen, liegt ueber dem Ziehgriff). Es nimmt nie selbst den Fokus (kein Auto-Fokus beim Oeffnen, kein Strg+F), weil ein fokussiertes Feld die Bewegungstasten schluckt. Jede Textaenderung startet eine Verzoegerung von 0,15 s (`C_Timer.After`); nur der letzte Tastendruck filtert, und bei geschlossenem Fenster laeuft kein Filterlauf. Enter filtert sofort und gibt den Fokus ab. ESC im fokussierten Feld leert eine nicht leere Suche sofort und laesst das Fenster offen; ESC im leeren Feld gibt den Fokus ab und schliesst das Fenster. Ohne Fokus erreicht ESC `UISpecialFrames` und schliesst das Fenster direkt. Jedes Schliessen (`OnHide`: Button, ESC, Befehl) leert die Suche und stellt alles wieder her; der Suchtext bleibt nicht ueber Schliessen/Oeffnen erhalten. `ui/isiLive_settings_layout.lua`: `RegisterLayout` ordnet jeder Zeile die Kind-Frames und Regionen des Content-Frames zu, die seit der vorigen Zeile entstanden sind (`GetChildren`/`GetRegions`), und nimmt optional eine Zeilenart auf (`header` mit Text, `separator`, `preview` mit optionalem `previewFor`). `ui/isiLive_settings_search.lua` (`SettingsSearch`) baut daraus beim ersten Suchen ein Modell: Ein Objekt, das an ein anderes Objekt einer Zeile verankert ist (Label an der Checkbox, Sound-Vorschau-Button, Reset-UI-Hinweis), gehoert zu dessen Zeile. Ein Control trifft, wenn jedes Wort der Anfrage in Label, Beschreibung, Abschnittsueberschrift, Navigationslabel oder den englischen Stichwoertern (`CONTROL_TAGS` je Control-Schluessel, `SECTION_TAGS` je Navigationsabschnitt) vorkommt; englische Stichwoerter wirken in jeder Sprache (z. B. `interrupt`/`kick`, `hearthstone`, `teleport`, `nameplate`, `sound`). `SettingsSearch.Normalize` entfernt Farbcodes und Texturen, setzt ASCII klein und faltet ganze UTF-8-Sequenzen ueber eine Tabelle (Latin-1 samt Akzenten, `ss` fuer `ß`, tuerkisch `ğ ş ı İ`, franzoesisch `œ`, Kyrillisch U+0400-U+045F klein, `ё` zu `е`); andere Schriften werden Byte fuer Byte und damit gross-/kleinschreibungsabhaengig verglichen, ohne Mehrbyte-Zeichen zu zerlegen. Sichtbar bleiben: treffende Control-Zeilen, die Ueberschrift jedes Blocks mit Treffer, der ganze Block, wenn seine Ueberschrift samt Navigationslabel und Abschnitts-Stichwoertern alle Woerter enthaelt, Vorschau-Zeilen bei einem Treffer ihrer `previewFor`-Controls (Anzeige-Vorschau: `uiScale`, `bgAlpha`) beziehungsweise ohne Liste bei einem Treffer im Block (Namensplaketten-Vorschau), und Abstandszeilen ohne eigene Objekte zusammen mit der Zeile davor. Alles andere (Titel, Intro, Beta-Links, Hinweise, Trenner, uebrige Controls) wird versteckt; versteckt wird nur, was sichtbar war, und `Restore` zeigt genau diese Objekte wieder. `Relayout` ueberspringt versteckte Zeilen samt dem Abstand davor und setzt die erste sichtbare Zeile oben an (`topY`); ohne versteckte Zeilen liegt jede Zeile exakt an der urspruenglichen Stelle. Die Ergebnisse beginnen oben, das Leeren kehrt zur Scrollposition vor der Suche zurueck. Navigationsbuttons von Abschnitten ohne Treffer sind deaktiviert und abgedunkelt (Alpha 0,35) und scrollen nicht; die Hervorhebung springt nur zwischen Abschnitten mit Treffer, ohne Treffer ist keiner hervorgehoben. Ohne Treffer erscheint `CONFIG_SEARCH_NO_MATCHES` mit der Anfrage. `Refresh` (Sprache, Schrift, Reset) nimmt eine aktive Suche vor dem Neuzeichnen zurueck und filtert danach mit den neuen Labels erneut. Sonderflaechen: Das Overlay der Namensplaketten-Vorschau ist ein Kind des Vorschau-Frames, damit es beim Verstecken der Zeile mit verschwindet; ein versteckter Dropdown-Button schliesst sein Menue ueber sein `OnHide`. Fenster und Suche enthalten kein Secure-Template; Suchen ist auch im Kampf erlaubt. Kann der Content-Frame seine Kinder nicht auflisten, filtert die Suche nichts.
- Erforderliche Tests:
  - SettingsSearch normalizes case accents and color codes UTF-8 safe
  - Config search shows matching controls with their section heading only
  - Config search needs every word and shows a hint without matches
  - Config search finds English tags on every client language
  - Config search filters again with the new labels after a language switch
  - Clearing the config search restores the original layout exactly
  - Config search keeps previews dropdowns VIP and reset rows intact
  - Config search box debounces, ESC clears first and closes second, closing clears
  - Config search works in combat without protected calls
  - Settings panel exposes labelled search entries for the config window search

### RULE-KARTEN-STAPEL-UND-BEWEGUNG
- Regelnummer: 242
- Status: aktiv
- Zusammenfassung: Benutzerentscheidungen vom 2026-11-12 (Karten vereinheitlichen, Animationen). (1) Karten-Stapel: `ui/isiLive_card_stack.lua` (`CardStack`) fuehrt einen gemeinsamen Stapel `isiLiveCardStack` (Strata `HIGH`, ueber dem Hauptfenster und unter dem Simulator-Tablet), dessen obere Kante 200 px ueber der Bildmitte haengt (`TOP` an `UIParent` `CENTER`). Karten sind die Center-Notice (Art `notice`, die Demo-Karten `demoNoticeTarget`/`demoNoticeDifficulty`), der Portal-Navigator (`portal`) und die Talent-/Beute-Check-Karte (`loadout`); keine Karten sind Kurzalarme (Tod, PI, Kick ins Leere; ihr Punch bleibt), Statsbox und VIP-DK-Ghoul-Reminder. Jede Karte wird beim Bau einmal unter ihrer Art registriert: Sie wird Kind des Stapels, wechselt samt allen Kindern, die auf ihrer alten Strata lagen, auf die Strata des Stapels und liegt samt Kindern (um denselben Betrag angehoben) ueber dem Stapel-Hintergrund. Der Stapel malt die eine deckende CARD_STACK-Flaeche (`SURFACE_CARD_STACK`, Alpha 1) samt `BORDER_NOTICE` fuer Modern und Classic, damit nichts hinter einer Karte durchscheint; Karten malen keine eigene Flaeche. Der oberste Abschnitt zeigt den Kartenkopf (oberer Akzent, Kopfband-Flaeche, Marke `isiLive`); jeder weitere Abschnitt zeigt statt Akzent eine 1-px-Haarlinie in `BORDER_NOTICE` und behaelt nur Chip und Headline. Die eigenen `×` der Karten bleiben verborgen; der Stapel hat ein einziges `×` oben rechts, das jede sichtbare Karte ueber ihren eigenen Schliessweg schliesst (`CardStack.CloseAll`; der Talent-/Beute-Check merkt sich das Schliessen wie bisher). Reihenfolge: aufsteigend nach Prioritaet (`notice` 10, `demoNoticeTarget` 11, `demoNoticeDifficulty` 12, `loadout` 20, `portal` 30), bei gleicher Prioritaet nach Erscheinen; eine erneut gezeigte Karte derselben Art ersetzt ihren Inhalt an ihrem Platz ohne neue Einblendung. Alle Abschnitte haben dieselbe Breite `CardStack.CARD_WIDTH` = 480 px (vorher 680/760/444 px); nur eine Karte, deren Inhalt mehr braucht (Talent-/Beute-Check mit langen Labels, `SetMinWidth`), verbreitert den ganzen Stapel, und `frameWidth` der Center-Notice entfaellt. Aendert sich die Breite, legt jede Karte ihren Inhalt fuer die neue Breite neu an (ohne Einblendung, ohne Timer-Reset, ohne Teleport-Neukonfiguration). Abschnitte haengen ohne Luecke untereinander, der Stapel ist genau so hoch wie sie. Inhalte (freigegeben 2026-11-13, weitere Reduktion nur nach Freigabe): Die Einladungskarte zeigt Dungeon mit Stufe, Leiter, Navigation und Loadout in einer Zeile (Gruppentitel und Quelle entfallen); die Eintrittskarte fuer Dungeon und Raid zeigt `Name · Schwierigkeit` in einer Zeile und beim Dungeon den Hinweis (Quelle und eigene Schwierigkeitszeile entfallen); die Simulator-Karte "Gruppe voll" verliert ihre Quellenzeile. Alle Headlines nutzen `GameFontNormalLarge` +6 (`NoticeRichLayout.TITLE_FONT_DELTA`), die Label-Spalte ist 108 px breit, die Portal-Kachel der Einladung 112 px breit und mindestens 84 px hoch; die fuenf Ziele des Portal-Navigators stehen bei 10/30/50/70/90 % der Kartenbreite, lange Ziele brechen in eine zweite Zeile um. Ziehen an einer beliebigen Karte bewegt den ganzen Stapel (`StartMoving` am Stapel, nie an der Karte), der Stapel ist an den Bildschirm geklemmt (Regel 66); die Position wird nicht gespeichert, ein leerer Stapel erscheint beim naechsten Mal wieder an seinem Standardplatz. Eine Karte, die anderer Code direkt verbirgt, verlaesst den Stapel sofort; ein leerer Stapel verbirgt sich. (2) Bewegung: `ui/isiLive_ui_motion.lua` bietet `UICommon.ShowAnimated(frame, kind, opts)` und `UICommon.HideAnimated(frame, kind, opts)` mit den Arten `card` (Einblenden ueber `normal` mit 7 px Versatz von oben, Ausblenden ueber `fast` ohne Versatz) und `window` (nur Blende, `fast` ein und aus). Jeder Aufruf animiert vom aktuellen Alpha und Versatz zum neuen Ziel; die Dauer folgt dem noch offenen Alpha-Weg (halber Weg, halbe Zeit), ein reines Rutschen dauert `normal`. Ein Ausblenden schaltet die Maus des Frames sofort ab und ruft `Hide()` erst am Ende; danach bekommt der Frame Alpha 1 und seine Maus zurueck. Ein wiederholtes Ausblenden laeuft nur einmal, ein Einblenden waehrend des Ausblendens kehrt um, ohne dass der Frame verborgen wird. `UICommon.IsHiding(frame)` meldet ein laufendes Ausblenden; ein ausblendendes Fenster oder eine ausblendende Karte gilt fuer Abfragen (`IsOpen`, `IsShown` der Controller, `IsMainFrameVisible`) als geschlossen. Eine Karte, die einen Stapel betritt, der schon sichtbar ist, blendet als Abschnitt ein; die erste Karte erscheint sofort und der Stapel blendet ein; die letzte Karte verlaesst den Stapel mit dessen Ausblenden. Verlaesst eine Karte einen Stapel mit weiteren Karten, behaelt sie ihren Platz bis zum Ende ihres Ausblendens; danach rutschen die verbleibenden Karten ueber `UICommon.PlaySlide` von ihrem alten an ihren neuen Platz (`normal`). Bei reduzierten Animationen geschieht alles sofort ohne Animationsgruppe, und das Einschalten der Option beendet laufende Bewegungen sofort (Regel 125). Nur `AnimationGroup`s, keine `OnUpdate`-Schleifen (Regel 168). (3) Kampf: Fuer einen geschuetzten Frame (`IsProtected()`) oder einen vom Besitzer als geschuetzt gemeldeten Frame (`opts.protected`, Hauptfenster mit Secure-Buttons) ruft die Bewegung im Kampf nie `Show`, `Hide`, `EnableMouse`, `SetPoint` oder eine Translation auf: Ausblenden setzt nur Alpha auf 0, legt einen einfachen Blocker-Frame mit Maus ueber ihn und merkt das echte `Hide()` vor; ein verborgener geschuetzter Frame wird im Kampf nicht gezeigt, sondern vorgemerkt. Bei `PLAYER_REGEN_ENABLED` ruft die Laufzeit `UICommon.ApplyDeferredShowHide` auf und holt beides nach. (4) Fenster: Hauptfenster, Konfigurationsfenster und Simulator-Tablet blenden ueber `window` ein und aus; das Hauptfenster blendet beim Schliessen aus (Button, Hotkey, Befehl). Im Kampf blendet ein Schliessen des Hauptfensters nur per Alpha aus (Regeln 2, 121); ein zweiter Hotkey-Druck im Kampf holt es per Alpha zurueck. Das ESC-Panel blendet ausserhalb des Kampfs mit dem Spielmenue ueber `fast` ein und verschwindet mit Blizzards Menue sofort; ESC ueber `UISpecialFrames` verbirgt das Konfigurationsfenster sofort. (5) Simulator-Tablet: Aktion F5 (Karten-Stapel) zeigt Einladungskarte, Talent-/Beute-Check und Portal-Navigator gleichzeitig; Aktion F6 (Animationen abspielen) zeigt die Karten im Abstand von 0,9 s nacheinander, laesst die mittlere und dann die uebrigen Karten gehen und blendet das Hauptfenster ausserhalb des Kampfs aus und wieder ein. Bildschirmrand: Waere der Stapel an seinem Standardplatz unten abgeschnitten (bei 1920x1080 schon mit Einladung, Talent-/Beute-Check und Portal-Navigator), rueckt er weich nach oben, bis sein unterer Rand 16 px (`CardStack.SCREEN_MARGIN`) Abstand zum Bildschirmrand hat, hoechstens bis seine Oberkante 16 px unter dem oberen Rand liegt. Solange er sichtbar ist, rueckt er nur nach oben (eine verschwindende Karte laesst ihn nicht nach unten springen); ein geleerter Stapel beginnt wieder am Standardplatz, ein gezogener Stapel bleibt, wo der Spieler ihn abgelegt hat. Gemeinsamer Baustein (2026-11-12): Alle drei Karten bauen ihren Kopf ueber `NoticeRichLayout.CreateHeaderElements`/`ApplyHeader`/`ApplyHeaderRole`. Die Talent-/Beute-Karte nutzt dazu das Label/Wert-Raster der Einladungskarte (Label-Spalte mindestens 108 px, waechst mit dem laengsten Label der Sprache; Auswahl-Buttons 104 px breit; Label und Status in der Feldgroesse der Einladung, Haarlinie zwischen Talenten und Beute, Auswahl-Buttons in der Wertespalte); ihre Kategorie ist `info`, bei einer Abweichung `warning` (Chip, Seitenleiste und oberer Akzent werden rot). Button-Beschriftungen stehen in `GameFontHighlight` und fallen auf die kleine Schrift zurueck, wenn sie im Button abgeschnitten wuerden.
- Erforderliche Tests:
  - Card stack orders cards by priority and arrival and replaces the same kind in place
  - Card stack reads as one card with one header and hairlines between sections
  - Card stack lets the remaining cards slide up after a card faded out
  - Card stack drag moves the whole stack and every card keeps its slot
  - Card stack in combat shows and hides cards without protected calls
  - Cards move with their children onto the card stack strata
  - Center notice close button fades the card out and then hides it
  - Center notice drag moves the card stack and resets to center on next open
  - ShowAnimated and HideAnimated reverse from the current alpha without flicker
  - Windows fade in and out over fast without sliding
  - Reduced motion shows and hides cards and windows at once
  - Protected frames only fade in combat and get their real hide after regen
  - UI main frame fades out on close and a hotkey close in combat only fades
  - Config window and simulation tablet fade in and out and count as closed while fading
  - Factory demo simulation tablet builds safe actions and runs preview hooks
  - Card stack moves up to keep a tall stack on screen and never jumps back down
  - LoadoutCheckCard opens with the shared card header and the field grid of the invite card

### RULE-BEARBEITUNGSMODUS-HAUPTFENSTER
- Regelnummer: 243
- Status: aktiv
- Zusammenfassung: Benutzerentscheidungen vom 2026-11-07, 2026-11-11 und 2026-11-12 (A7, Stufe 1: nur das Hauptfenster; Standard an; im Raid als Platzhalter). LibEditMode (p3lim, Release 19) ist unveraendert in der Namespace-Variante unter `libs/LibEditMode/` eingebettet (`namespaced.lua` vor den Lib-Dateien in der Reihenfolge ihrer `embed.xml`, kein LibStub); die Lizenz verlangt Unveraendertheit (`docs/ASSET_PROVENANCE.md`). `ui/isiLive_edit_mode.lua` (`EditMode.Install`) registriert das Hauptfenster ueber `LibEditMode:AddFrame` unter dem Namen `isiLive` (Standardposition Bildmitte), den Einstell-Dialog ueber `AddFrameSettings` (Dropdown Layout M+/M/H/V, Slider UI-Skalierung 50-200 % in 5-%-Schritten, Slider Hintergrund-Deckkraft, Checkbox Fenstersperre) und `AddFrameSettingsButtons` (Position zuruecksetzen) sowie die Callbacks `enter`, `exit`, `layout`, `rename` und `delete`; `factory/isiLive_factory_edit_mode.lua` verdrahtet dieselben Setter wie Settings-Panel und Titelleiste (`mainUI.ApplyScale`, `UICommon.ApplyBgAlpha`, `mainUI.SetDragLocked`, `mainUI.ResetPosition`, `controller.SetLayoutMode` des Roster-Panels, das ueber `RI.ApplyLayoutMode` denselben Weg wie die Layout-Buttons samt Raid-Sperre nimmt) und aktualisiert danach das Settings-Panel. Datenhaltung: `db.position`, `db.uiScale` und `db.rosterLayoutMode` bleiben die aktiven Werte, die alle anderen Stellen lesen und schreiben; `db.editModeLayouts[layoutName]` haelt je Bearbeitungsmodus-Layout eine Momentaufnahme dieser drei Werte, `db.editModeActiveLayout` das Layout, zu dem die aktiven Werte gehoeren (`""` = noch keins). Beim Callback `layout` werden die aktiven Werte unter dem bisherigen Layout gesichert; hat das neue Layout eine Momentaufnahme, wird sie aktiv: zuerst die Skalierung (`ApplyScale`), dann exakt die gespeicherte Position (`ApplyStoredPosition`), dann das Layout; ohne Momentaufnahme gelten die aktuellen Werte weiter (Rueckfall). Im Kampf wird die Momentaufnahme nicht angewendet, sondern bei `PLAYER_REGEN_ENABLED` (eigenes Event-Frame, nur solange etwas wartet). Ziehen im Bearbeitungsmodus (LibEditMode verschiebt das Fenster selbst, mit eigenen Kampfsperren) schreibt `db.position` mit `relativePoint = point`. `rename` verschiebt die Momentaufnahme auf den neuen Namen (auch das aktive Layout), `delete` entfernt sie. LibEditMode liefert nur Layoutnamen: ein Account- und ein Charakter-Layout mit gleichem Namen teilen sich eine Momentaufnahme. Beim Betreten des Bearbeitungsmodus wird ein geschlossenes Hauptfenster ausserhalb des Kampfs ueber `mainUI.SetVisible(true, { ignoreRaid = true })` gezeigt (die Option gibt es nur dafuer; im Raid ist es so ein Platzhalter) und beim Verlassen wieder geschlossen; ein offenes Fenster bleibt unberuehrt. `editModeIntegration ~= false` (Pattern A, Schema-Standard `true`, Behavior-Abschnitt direkt nach der Fenstersperre) wirkt sofort: aus = kein Profilwechsel, keine Positionsuebernahme, kein erzwungenes Fenster, und die isiLive-Auswahl im Bearbeitungsmodus wird beim Betreten versteckt. Ohne LibEditMode oder ohne Hauptfenster installiert sich nichts. Die Karten folgen als eigenes Element (Stufe 2).
- Erforderliche Tests:
  - Edit Mode registers the main window with its dialog settings and every layout callback
  - Edit Mode keeps position scale and layout per Edit Mode layout and applies scale before position
  - Edit Mode defers a layout profile in combat until PLAYER_REGEN_ENABLED
  - Edit Mode follows renamed and deleted layouts
  - Edit Mode shows a hidden main window as a raid-safe placeholder and hides it again on exit
  - Edit Mode integration switched off keeps isiLive as before

### RULE-AGGRO-WARNUNG-NICHT-TANKS
- Regelnummer: 244
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-12 (K6/C2 nach dem Probe-Key vom selben Tag: `UnitThreatSituation` und `UnitCanAttack` im Key nie secret, der Ein-Argument-Aufruf `UnitThreatSituation("player")` liefert 0 bis 3). `game/isiLive_aggro_alert.lua` (`AggroAlert`) hat ein eigenes Event-Frame, das die Factory beim Laden ueber `AggroAlert.Install` anlegt (nie aus einem geschuetzten Dispatch); statisch registriert sind `PLAYER_ENTERING_WORLD`, `CHALLENGE_MODE_START`, `CHALLENGE_MODE_COMPLETED`, `CHALLENGE_MODE_RESET` und `PLAYER_REGEN_DISABLED`, `UNIT_THREAT_SITUATION_UPDATE` nur fuer `player` (`RegisterUnitEvent`) und nur solange ein Key laeuft (`C_ChallengeMode.GetActiveChallengeMapID` lesbar und > 0), kein Raid aktiv ist und `aggroAlertEnabled == true` (Pattern B, Display-Abschnitt nach den Kick-ins-Leere-Schaltern); geprueft wird das bei jedem dieser statischen Events, ein umgeschaltetes Setting wirkt also spaetestens beim naechsten Pull. Meldet der Ein-Argument-Aufruf 2 (Gegner greift an, ohne dass der Spieler die hoechste Bedrohung hat) oder 3 (sicher getankt), wird nach 0,5 Sekunden erneut geprueft; nur wenn der Status dann noch mindestens 2 ist, erscheint der Kurzalarm `AGGRO` (`AGGRO_ALERT`, `DeathAlert.ShowAggro`, Factory `ctx.ShowAggroAlert`) und mit `aggroAlertSound == true` (Pattern B) der Ton `aggro` (SoundKit `ALARM_CLOCK_WARNING_3`, Kanal wie die uebrigen Alarme). Kein Alarm, wenn die eigene aktive Spezialisierung (`GetSpecializationRole`) eine Tank-Rolle hat, wenn ein Gruppenmitglied mit Rolle Tank tot oder Geist ist (`UnitIsDeadOrGhost`), und hoechstens einmal pro Pull (`PLAYER_REGEN_DISABLED` und Keystart setzen zurueck). Maskierte oder fehlende Werte loesen nie aus. Der Kurzalarm hat eine Rangfolge: Tod und PI vor `AGGRO` vor Kick ins Leere; ein niedrigerer Rang ersetzt nie einen hoeheren, der noch sichtbar ist.
- Erforderliche Tests:
  - Aggro alert shows once per pull after half a second of aggro for a non-tank in a key
  - Aggro alert stays quiet for a short tap, for tanks, while the tank is dead and when off
  - Aggro alert never replaces a death alert that is still on screen

### RULE-LIVE-KICKS-IM-KEY
- Regelnummer: 245
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-12 (K9 nach dem Probe-Key vom selben Tag: die Interrupts-Session des Damage-Meters ist im laufenden Key zwischen den Pulls mit Namen und Werten lesbar). `factory/isiLive_factory_live_kicks.lua` (`FactoryLiveKicks.Install`, aus `FactoryEditMode.InstallLate` nach allen Fenstern) legt ein eigenes Event-Frame fuer `PLAYER_REGEN_ENABLED` und `PLAYER_REGEN_DISABLED` an; laeuft ein Key (`GetActiveChallengeMapID` lesbar und > 0) und ist `liveRunKicksEnabled ~= false` (Pattern A, Display-Abschnitt bei den Kurzalarmen), ruft es `Stats.CaptureLiveKicks` ohne Timer auf. Das liest mit demselben Leser wie Regel 238 (`ReadLandedInterrupts`) die Overall-Session, die beim Keystart zurueckgesetzt wird, und nur nach `MarkRunStarted`; eine maskierte oder unlesbare Liste behaelt den letzten Stand, der Keystart loescht ihn. `GetPlayerLastRunKicks` liefert waehrend des Keys statt `nil` `{ landed = n, live = true }` (ein Mitglied, das in einer lesbaren Liste fehlt, hat nur dann 0, wenn die Liste das nach Regel 238 fuer das aktuelle Roster belegt, sonst `nil`), solange ein Stand gelesen ist und das Setting an ist; der Roster-Tooltip zeigt dafuer `TOOLTIP_LIVE_KICKS_LANDED` (`Kicks in diesem Key: %d getroffen`) statt der Zeilen des letzten Runs. Die Kick-Spalte bleibt im Key beim Cooldown (Regel 238, `AreRunKicksBlocked`); nach dem Key ersetzt die Erfassung des Runs den Live-Stand.
- Erforderliche Tests:
  - Live kicks read the running key's landed kicks after every pull
  - Live kicks give no zero while a pet kick has no known owner
  - Live kicks stay off when the setting is off
  - Roster tooltip adds the missed kicks of the last key

### RULE-VERBRAUCHSGUETER-BEIM-READY-CHECK
- Regelnummer: 246
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-12 (K4 Stufe 1: nur Anzeige, ohne Klick-zum-Benutzen; Probe-Key vom selben Tag: eigene Auren, Spell-IDs, Ablaufzeiten und `GetWeaponEnchantInfo` beim Ready-Check im Dungeon vor dem Keystart lesbar). `game/isiLive_consumable_check.lua` (`ConsumableCheck`) hat ein eigenes Event-Frame fuer `PLAYER_ENTERING_WORLD`, angelegt in `FactoryEditMode.InstallLate`. Ausloeser ist der Schritt in eine Gruppen-Instanz (`IsInInstance()` mit Typ `party`; Benutzerentscheidung 2026-11-12: Betreten des Dungeons statt Ready-Check; Login oder `/reload` im Dungeon zaehlen ebenfalls als Betreten); 2 Sekunden spaeter, wenn der Spieler noch im Dungeon ist, bei `consumableCheckEnabled == true` (Pattern B, Display-Abschnitt bei den Kurzalarmen), ausserhalb des Kampfs (`InCombatLockdown`), ausserhalb von Raids und ausserhalb eines laufenden Keys (ein Wiedereintritt nach einem Wipe ist kein frisches Betreten) prueft es: Waffenoel der Haupthand ueber `GetWeaponEnchantInfo` (vorhanden, Restminuten), die Nebenhand nur, wenn sie ein Enchant traegt (ein Schild oder Nebenhand-Gegenstand ohne Oel ist kein Befund), und je Kategorie Essen, Flask, Augment-Rune die Aura-IDs der aktiven Season aus `data/isiLive_consumables.lua` ueber `C_UnitAuras.GetPlayerAuraBySpellID` (eine Kategorie mit leerer Liste oder einem Eintrag in `disabled` des Satzes wird nicht geprueft; Essen und Augment-Rune sind seit 2026-11-12 abgeschaltet (Benutzerentscheidung), weil jedes Midnight-Gericht einen eigenen Buff mit eigener ID hat und Essen deshalb einen Abgleich ueber den Buff-Namen braucht, dessen Text zur Laufzeit aus `C_Spell.GetSpellInfo` einer Referenz-ID kommt (noch nicht gebaut); die Listen liegen je Erweiterung in `sets` (Essen ueber die allgemeinen "Well Fed"-Buffs, Flask ueber einen Buff je Wert, dazu die Augment-Rune), eine Season findet ihren Satz ueber `ConsumableData.ResolveSet` am Namen (`midnight_s2` -> `midnight`, Ausnahmen in `seasonSets`), eine neue Season derselben Erweiterung braucht also keinen Eintrag und ein Test verlangt fuer jede Season des Manifests einen Satz; Pflege und Pruefung im Live-Client siehe `docs/SAISON_WECHSEL.md` Abschnitt 3b). Ergebnis je Eintrag: fehlt, unter 40 Minuten (knapp; Benutzerentscheidung 2026-11-12, damit vor dem Key noch Zeit zum Erneuern bleibt) oder aktiv; maskierte oder unlesbare Werte lassen den Eintrag weg und zaehlen nie als fehlend. Ist mindestens ein Eintrag fehlend oder knapp, erscheint ueber `ctx.ShowCenterNotice` fuer 25 Sekunden eine Rich-Karte im Kartenstapel (Regel 242) mit dem Dungeonnamen aus `GetInstanceInfo` als Eyebrow (sonst `CONSUMABLE_CHECK_EYEBROW`), Titel `CONSUMABLE_CHECK_TITLE` und einer Zeile je geprueftem Eintrag (fehlend/knapp als Warnzeile). Der Probe-Modus schreibt beim Ready-Check zusaetzlich die lesbaren Spell-IDs der eigenen Buffs (`spellIDs=`), aus denen die Season-Daten entstehen.
- Erforderliche Tests:
  - Consumable check shows a card on dungeon entry when weapon oil is missing or ends soon
  - Consumable check uses the season's buff IDs and stays quiet in combat, in a key or when off
  - Consumable check finds a buff set for every season of the manifest
  - Probe mode logs own buff and weapon enchant readability on a ready check

### RULE-UPDATE-HINWEIS
- Regelnummer: 247
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-13 (Update-Hinweis wie bei anderen Addons, Gruppen- und Gildensync, Download-Quelle CurseForge). `logic/isiLive_version_notice.lua` (`VersionNotice`) vergleicht Versionen als 1 bis 4 punktgetrennte Ganzzahlen (fehlende Teile zaehlen als 0); alles andere ist keine Version und loest nie etwas aus. Quelle sind die Version aus HELLO und ACK der Gruppe (Regel 159) und der Gilden-Ping `VER:<version>`, den `Sync.SendGuildVersion` mit Praefix `ISILIVE` auf `GUILD` (Prioritaet `BULK`) sendet, nur bei `syncEnabled ~= false`, mit Gilde (`IsInGuild`) und ausserhalb der Addon-Chat-Sperre (`C_ChatInfo.InChatMessagingLockdown`). Auf `GUILD` nimmt der Empfang nur `VER:` an; die Gilden-Nachricht beruehrt keine Peer-Tabelle (kein `MarkUser`, keine Roster-Aenderung), das eigene Echo wird ignoriert, und im Raid faellt sie wie jede Addon-Nachricht weg. Ist die Peer-Version neuer als die eigene TOC-Version und neuer als die in dieser Sitzung zuletzt gemeldete, schreibt isiLive bei `versionNoticeEnabled ~= false` (Pattern A, Display-Abschnitt nach dem Gruppenbeitritts-Zielhinweis) `VERSION_NOTICE_NEWER` (`isiLive %s ist auf CurseForge verfuegbar - du hast %s.`) in den Chat. Der Gilden-Ping geht einmal pro Sitzung 15 Sekunden nach `PLAYER_LOGIN` raus. Sieht ein Client einen aelteren Gilden-Ping, antwortet er nach 2 bis 12 Sekunden Zufallsverzoegerung mit dem eigenen Ping, hoechstens einmal je 5 Minuten; kommt vorher ein Gilden-Ping mit gleicher oder neuerer Version, entfaellt die Antwort.
- Erforderliche Tests:
  - Version notice compares dotted release versions part by part
  - Version notice prints once per newer group peer version
  - Version notice stays quiet when the setting is off
  - Version notice answers an older guild ping unless someone else answered first
  - Version notice keeps the guild channel closed to everything but VER
  - Version notice sends no guild ping without a guild or with sync off

### RULE-RUN-FOKUS
- Regelnummer: 248
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-14 (Run-Fokus: irrelevant im laufenden Key sind Spielername, Key, iLvl, RIO, DPS, Kick, Readycheck, CD10, CD0, Keys teilen, Mark-T/H und alle Portalbuttons; relevant sind BR, BL, M+-Tracker, Pace und M+-Timer; Einfahren als Animation, Benutzerentscheidung vom selben Tag: erst wenn der Key-Countdown 5 zeigt, Ausfahren einige Sekunden nach dem Key-Ende; Standard aus; Testschalter im Demo-Modus). `ui/isiLive_run_focus.lua` (`RunFocus`) wird in `FactoryEditMode.InstallLate` ueber `RunFocus.Install` mit dem Roster-Panel (`AttachRunFocus`) und dem Hauptfenster verdrahtet und legt dort, beim Laden und nie aus einem Event-Handler, ein eigenes Event-Frame fuer `CHALLENGE_MODE_START`, `START_TIMER`, `WORLD_STATE_TIMER_START`, `CHALLENGE_MODE_COMPLETED`, `CHALLENGE_MODE_RESET`, `PLAYER_ENTERING_WORLD`, `ZONE_CHANGED_NEW_AREA` und `PLAYER_REGEN_ENABLED` an. Aktiv ist der Run-Fokus nur im Layout M+ (`compact_main_horizontal`), nie im Raid, bei `runFocusEnabled == true` (Pattern B, Abschnitt Verhalten nach dem Auto-Schliessen beim Keystart) und waehrend ein Key laeuft; der Testmodus (`/isilive runfocus`, Demo-Aktion C13 im Reiter `Im Key`, `RunFocus.SetTestMode`) gilt unabhaengig vom Setting, das Ende der Demo schaltet ihn wieder ab. Sichtbar bleiben `cdTrackerRow`, `killTrackRow`, der Resize-Griff und der Fensterrahmen; versteckt werden alle uebrigen Kind-Frames des Hauptfensters, die Regionen des Panels (`UI_VISIBILITY_RULES`, Spaltenhilfslinien, Zellen der Roster-Zeilen) und das Titelband des Fensterdekors (`_isiLiveTitleBandRegions`). Der Versteck-Durchlauf ist der letzte Schreiber: `UpdateCollapseState` endet in `RI.RunFocusPass`, `RenderRoster` und `RefreshReadyCheckState` sind umhuellt, und jedes versteckte Kind-Frame bekommt einen `OnShow`-Hook. Secure-Frames werden im Kampf nie versteckt, sondern ueber `SetCombatShrouded` verhuellt. `CHALLENGE_MODE_START` schaltet den Run-Fokus nur scharf. Ingame-Probe vom 2026-11-14 (0.9.518, +16): der Client startet den Key-Countdown (`START_TIMER` Typ 1) 2 bis 3 Sekunden vor `CHALLENGE_MODE_START` und feuert ~0,25 Sekunden vor dem Keystart ein `CHALLENGE_MODE_RESET` ohne laufenden Key; deshalb wird jeder Key-Countdown mit `GetTime()` und `timeRemaining` auch ohne Scharfschaltung gemerkt, und `CHALLENGE_MODE_START` plant bei einem hoechstens 12 Sekunden alten Countdown das Einfahren fuer `timeRemaining - Alter - 5` Sekunden (bei hoechstens 5 sofort). Der gemerkte Countdown ueberlebt dieses Reset, verfaellt nach 12 Sekunden und endet beim Abschluss, beim Verlassen der Instanz und beim Ausschalten des Settings. `START_TIMER` mit Typ `Enum.StartTimerType.ChallengeModeCountdown` (geschuetzt ueber `rawget` gelesen, sonst 1; Typ 2 `PlayerCountdown`, der Pull-Timer des Leiters, zaehlt nie) plant das Einfahren per `C_Timer.After` fuer `timeRemaining - 5` Sekunden, bei `timeRemaining <= 5` sofort; ein maskierter oder nicht numerischer Wert wartet auf den Rueckfall. Rueckfall: `WORLD_STATE_TIMER_START` faehrt einen scharfen, noch nicht eingefahrenen Run-Fokus sofort ein. Ein Reset, ein Abschluss, das Verlassen der Instanz oder das Ausschalten des Settings erhoehen einen Generationszaehler, sodass ein noch geplantes Einfahren nichts mehr tut. Einfahren: Anker bei gleichem Bildschirm-Rechteck auf `BOTTOMLEFT` (`runFocusAnchor = "bottom"`, Standard: die Run-Zone bleibt stehen, das Fenster klappt nach unten) oder `TOPLEFT` (`"top"`, Benutzerentscheidung vom 2026-11-14: die Run-Zone rueckt mit dem unteren Rand an die Stelle der Titelleiste; jeder andere Wert gilt als `"bottom"`, Auswahl im Abschnitt Verhalten direkt unter dem Run-Fokus). Die Animation dauert 0,45 s in zwei Phasen, damit die Run-Zone nie ueber halb ausgeblendete Inhalte faehrt: die zu versteckenden Elemente blenden in den ersten 35 % aus, die Hoehe faellt in den letzten 70 % mit Ease-out auf `CD_TRACKER_ROW_BOTTOM_OFFSET + CD_TRACKER_ROW_HEIGHT + 8` (72); `SetClipsChildren` nur waehrend der Animation, ein eigenes Treiber-Frame mit `OnUpdate` nur waehrend der Animation. Ein Hoehenfilter am Hoehen-Controller des Hauptfensters (`SetHeightFilter`, `GetRequestedHeight`) macht aus jeder Hoehenanfrage die eingefahrene oder animierte Hoehe. `CHALLENGE_MODE_COMPLETED` haelt die Run-Zone 4 Sekunden (nur wenn sie eingefahren ist), `CHALLENGE_MODE_RESET` und ein Zonenwechsel ohne laufenden Key (`C_ChallengeMode.IsChallengeModeActive`, geschuetzt gelesen) fahren sofort aus (0,5 s: erst die Hoehe in den ersten 70 %, dann Einblenden in den letzten 35 %); danach stellen Layout, Roster-Render, Teleport-Reihe und Leiter-Buttons die eigene Sichtbarkeit wieder her, und das Fenster kehrt auf seinen urspruenglichen Ankerpunkt zurueck. Login oder `/reload` im laufenden Key fahren ohne Animation ein. Wechselt `runFocusAnchor`, waehrend das Fenster eingefahren ist, faehrt es sofort ohne Animation aus und an der neuen Kante wieder ein; im Kampf erst bei `PLAYER_REGEN_ENABLED`. Testmodus und Demo-Aktion C13 nutzen dieselbe Kante. Mit `runFocusExpandOutOfCombat` (Pattern B, Benutzerentscheidung vom 2026-11-14, Abschnitt Verhalten unter der Kanten-Auswahl) oeffnet sich im laufenden Key nach dem Countdown-Einfahren das volle Fenster 1,5 Sekunden nach `PLAYER_REGEN_ENABLED` animiert (ein neuer Kampf in diesen 1,5 Sekunden bricht ab, damit Kettenpulls nicht flattern) und faehrt in `PLAYER_REGEN_DISABLED` ohne Animation wieder ein; dieses Event kommt, bevor `InCombatLockdown()` wahr wird, deshalb darf das geschuetzte Hauptfenster dort noch verankert und verkleinert werden (sonst greift die Verhuellung mit nachgeholter Geometrie). Testmodus, Halten nach dem Abschluss und die uebrigen Ausloeser bleiben unveraendert, ein Key-Ende beendet den geoeffneten Zustand. Mit Laufzeitlog oder Probe-Modus schreibt der Run-Fokus `[RUNFOCUS]`-Zeilen in den Ring: `event=start_timer type= remaining= total= armed=`, `event=armed pendingCountdown=yes|no remainingNow=`, `event=collapse trigger=countdown|fallback|reload|test|combat|setting|anchor|layout anchor= inCombat=`, `event=expand trigger=completed|reset|left|setting|out_of_combat|test|anchor|layout` und `event=deferred reason=combat action=`; maskierte Werte erscheinen als `secret`. Ein 20-px-Titelbutton (`ui/isiLive_run_focus_title.lua`, Sanduhr-Symbol, aktiv in der Primaerflaeche und voll farbig, aus ausgegraut, Tooltip in allen fuenf Sprachen) zwischen dem V-Modusbutton und Re-Sync schaltet `runFocusEnabled` um wie die Checkbox (das Einstellungsfenster folgt); er erscheint nur im Layout M+, wo die Modusbuttons einen Platz weiter nach links ruecken, und verschwindet mit der Titelleiste, solange das Fenster eingefahren ist. Ausschalten im eingefahrenen Zustand faehrt aus (im Kampf nach Kampfende), Einschalten im laufenden Key nach dem Countdown faehrt ein. Im Kampf verschwinden die Inhalte sofort, Anker, Groesse und Clipping des geschuetzten Hauptfensters warten auf `PLAYER_REGEN_ENABLED`; ein Ausfahren im Kampf wartet ebenso.
- Erforderliche Tests:
  - Run focus collapses the M+ window to the run zone at countdown 5 and keeps the run rows
  - Run focus ignores a pull timer, falls back to the timer start and cancels on a reset
  - Run focus pins the chosen edge and re-applies an anchor change while collapsed
  - Run focus opens out of combat after a debounce and folds at once on the next pull
  - Run focus title switch toggles the setting and sits next to Re-Sync in M+ only
  - Run focus uses a key countdown that started before the key start
  - Run focus stays off without the setting and ignores the setting in test mode
  - Run focus waits for combat to end before the window shrinks or expands
  - Run focus expands 4 seconds after a completed key and at once after a reset

### RULE-LAYOUT-FEST-MPLUS
- Regelnummer: 249
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-14 (Modusbuttons M+, H und V aus der Titelleiste entfernen, Layout fest auf M+, Code nicht loeschen). Ein einziges Flag `RI.LAYOUT_LOCKED_TO_MPLUS = true` in `ui/isiLive_roster_panel_helpers.lua` (`RI.IsLayoutLocked`, `RI.LockLayoutMode`) sperrt das Layout: `UpdateCollapseState` und `ApplyLayoutMode` loesen jedes Ziel ueber `RI.LockLayoutMode` auf `compact_main_horizontal` auf, sodass gespeicherte V-, H- oder M-Werte (`rosterLayoutMode`, `rosterDefaultLayoutMode`, Bearbeitungsmodus-Profile) als M+ wirken, ohne dass die gespeicherten Werte geloescht werden. Die drei Modusbuttons werden weiter erzeugt, aber vom Titel-Layout des Run-Fokus (`ui/isiLive_run_focus_title.lua`) nach jedem Layout-Durchlauf versteckt; der Run-Fokus-Schalter (Regel 248) sitzt dann links neben Re-Sync. Die Auswahl *Standard-UI beim Oeffnen* zeigt M+ ausgewaehlt, ist nicht klickbar und erklaert die Sperre (`SETTINGS_LAYOUT_LOCKED_DESC`); die Layoutwahl im Bearbeitungsmodus-Dialog (Regel 243) ist ueber `disabled` von LibEditMode deaktiviert. Es gibt keinen Slash-Befehl, der das Layout aendert. Im Raid bleibt das Hauptfenster wie bisher aus; der Raid-Pfad, der nur H zulaesst, lehnt das gesperrte Ziel M+ ohne Fehler und ohne Wechsel ab. Wird das Flag auf `false` gesetzt, sind Modusbuttons, Einstellungsauswahl und Dialog wieder aktiv; die Tests der anderen Layouts heben die Sperre dafuer gezielt auf.
- Erforderliche Tests:
  - Layout lock keeps the main window in M+ and hides the mode buttons

### RULE-SAISONZUSTAND-UND-SAISONPAUSE
- Regelnummer: 250
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-14 (Wartbarkeits-Audit: Saisonpause zwischen zwei Seasons, in der nur N, HC und M0 moeglich sind; Hinweiskarte ruhig statt Warnung; Heroisch in der Pause im vollen Profil). `SeasonData` fuehrt einen Blizzard-Saisonzustand (`GetBlizzardSeasonState`, `IsOffSeason`, `IsSeasonUnrecognized`), den nur `TryAutoSelectSeasonFromChallengeMapIDs` aus der Auswertung der Liste von `C_ChallengeMode.GetMapTable()` setzt; er wird nie aus einem Datum abgeleitet und aendert `ACTIVE_SEASON_ID` nie. Werte: `unknown` (Start, und nach einer ungueltigen, doppelten oder mehrdeutigen Liste oder einem passenden, aber nicht bereiten Datensatz), `active` (exakter Satz einer bereiten Season), `offseason` (leere Liste, aber nur mit `serverConfirmed = true`, also gelesen direkt nach `CHALLENGE_MODE_MAPS_UPDATE`; eine leere Liste beim Login oder beim Nachholen nach Kampfende gilt als noch nicht geliefert) und `unrecognized` (nicht leerer Satz, den keine Season mit `autoDetectFromChallengeMaps=true` exakt kennt). Eine fehlende Liste und eine unbestaetigte leere Liste lassen den Zustand unveraendert. `ResolveSeasonIDFromChallengeMapIDs` liefert dafuer als vierten Wert einen Fehlercode (`unavailable`, `invalid`, `duplicate`, `empty`, `ambiguous`, `no_match`). Die Season-Auswertung in `factory/isiLive_controller_wiring.lua` ruft beim ersten `PLAYER_LOGIN` einer Sitzung einmal `C_MythicPlus.RequestMapInfo` (geschuetzt), damit die Server-Antwort `CHALLENGE_MODE_MAPS_UPDATE` sicher kommt, uebergibt `serverConfirmed` nur fuer dieses Event, schreibt den Zustand in die `[SEASON] auto_select`-Zeile (`state=`) und aktualisiert die UI einmal, wenn sich der Zustand aendert. Wechselt der Zustand auf `unrecognized`, schreibt isiLive hoechstens einmal pro Sitzung `SEASON_UNRECOGNIZED_NOTICE` (`isiLive kennt die aktuelle Mythic+-Season nicht - bitte isiLive aktualisieren.`) in den Chat. Folgen der Saisonpause: Beim Wechsel auf `offseason` schreibt isiLive hoechstens einmal pro Sitzung `SEASON_BREAK_NOTICE` (`isiLive: Saisonpause - keine Mythic+-Season aktiv, nur Normal, Heroisch und Mythisch 0.`) in den Chat; das ist das sichtbare Signal, weil die Statuszeile im festen M+-Layout (Regel 249) verborgen ist. Ohne Zieldungeon zeigt die Statuszeile `STATUS_TARGET_DUNGEON_OFFSEASON` (`Ziel-Dungeon: - (Saisonpause)`), sobald ein Layout mit Statuszeile aktiv ist. Die Eintrittskarte fuer einen Party-Dungeon ohne laufenden Key zeigt statt der blinkenden Warnzeile `NON_MYTHIC_NOTICE_HINT_NON_MYTHIC` die ruhige Zeile `NON_MYTHIC_NOTICE_HINT_OFFSEASON` (`Saisonpause - kein M+ moeglich`, ohne `warning` und ohne `blink`) und bleibt 30 statt 120 Sekunden; Raid-Karten bleiben unveraendert. `RuntimeMode` gibt Heroisch (Difficulty-Gruppe `heroic` aus `data/isiLive_difficulties.lua`) waehrend der Saisonpause das volle Profil `KEY`; `RuntimeMode.IsFullProfileDifficulty` (Run-Tracking, Statuslabel) und `IsActiveChallenge` bleiben unveraendert. Folgen einer unbekannten Season: Zeit-Tempo (Regel 208) und Forces-Tempo (Regel 145) loesen keine `seasonID` auf, lernen nichts und vergleichen gegen nichts, damit die Runs der neuen Season nicht unter der veralteten aktiven Season landen. `/isilive seasondump` schreibt zusaetzlich `blizzardSeasonState`, die Challenge-Map-Liste mit Anzahl, `C_MythicPlus.GetCurrentSeason`, `C_MythicPlus.GetCurrentUIDisplaySeason` und die Belohnungsstufen fuer +2, +6 und +10; diese Werte dienen der Ingame-Pruefung in der naechsten Saisonpause und steuern nichts.
- Erforderliche Tests:
  - SeasonData Blizzard season state follows the challenge map list
  - ControllerWiring season refresh marks the off season only after a server map update
  - ControllerWiring season refresh prints the unknown-season notice once per session
  - Status dungeon entry card turns calm during the off season
  - Status line names the season break when Blizzard runs no Mythic+ season
  - RuntimeMode resolves KEY for heroic dungeons only during the off season
  - TimePace and ForcesPace learn nothing while the running season is unrecognized
  - SeasonDebug dump prints the Blizzard season probe for the off-season check

### RULE-PATCHTAG-SELBSTTEST
- Regelnummer: 251
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-14 (Wartbarkeits-Audit, Befund P4: nach einem Patch fallen fail-closed gebaute Features still aus). `game/isiLive_api_health.lua` (`ApiHealth`) fuehrt in `ApiHealth.CHECKS` je Eintrag Feature, Namespace (oder `nil` fuer eine globale Funktion) und Funktionsname der Blizzard-APIs, die docs/WARTUNG.md Abschnitt 3 als zuerst brechende Stellen nennt. `ApiHealth.Run` prueft je Eintrag nur, ob die Funktion existiert (`rawget`, kein Aufruf); ein Eintrag darf als vierten Wert die Ausweich-API nennen, die auch die Laufzeit nutzt (`C_Item.GetAverageItemLevel` -> globales `GetAverageItemLevel`), dann gilt er als `ok` mit Detail `via <API>`, sobald eine der beiden existiert; einzig `C_ChallengeMode.GetMapTable` (Tabelle erwartet, Detail `<n> maps`) und `C_CurveUtil.CreateCurve` (jeder Rueckgabewert ausser `nil` gilt, im Client ist das Curve-Objekt Userdata) werden unter `pcall` als nebenwirkungsfreie Probe aufgerufen. Status je Zeile: `ok`, `missing` (Funktion fehlt) oder `error` (Probe wirft oder liefert nichts Verwertbares; maskierte Werte zaehlen als nicht verwertbar). `/isilive selftest` (Admin-Hilfe `HELP_SELFTEST`, in allen fuenf Sprachen) schreibt zuerst die fehlenden, dann die gescheiterten Pruefungen als `[SELFTEST] MISSING|ERROR <API> - <Feature> (<Detail>)` und zum Schluss `[SELFTEST] <ok> ok, <missing> missing, <error> error of <n> Blizzard APIs`; `/isilive selftest all` listet zusaetzlich jede bestandene Pruefung als `[SELFTEST] ok ...`. Der Selbsttest aendert keinen Zustand; nur der Patch-Waechter (Regel 261) speichert den geprueften Client-Build in `IsiLiveDB.selftestBuild` und startet ihn einmal pro Build automatisch.
- Ersetzte Festlegung (unveroeffentlicht nach 0.9.524, 2026-11-20): "Der Selbsttest aendert keinen Zustand und laeuft nie automatisch." Ersetzt durch die Benutzerentscheidung vom 2026-11-20 (Wartbarkeits-Analyse, Paket 2 F): ein Patch soll nicht erst auffallen, wenn jemand `/isilive selftest` eintippt. Der manuelle Befehl bleibt unveraendert; die automatische Ausfuehrung regelt Regel 261.
- Erforderliche Tests:
  - ApiHealth reports a clean client with every Blizzard API present
  - ApiHealth lists missing APIs and failed probes first and every check in verbose mode
  - Commands selftest delegates to printSelfTest with optional verbose mode
  - Slash commands selftest and errorlog reach the real modules after login
  - ApiHealth accepts the fallback API the runtime uses when the first one is missing

### RULE-LFG-DUNGEON-KATEGORIE-ZIEL
- Regelnummer: 252
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-14 (Wartbarkeits-Audit: in der Saisonpause und fuer M0-Wochengruppen bekam eine Dungeon-Gruppe kein Ziel). `LFGEntryResolver.MapIDFromActivityID` loest eine Aktivitaet, die nicht im statischen Season-Manifest steht, ueber `C_LFGList.GetActivityInfoTable` auf, wenn `isMythicPlusActivity == true` gilt oder `categoryID` die Dungeon-Kategorie aus `data/isiLive_difficulties.lua` ist (`lfgCategory.dungeons`, 2). In beiden Faellen ist `mapID` der Aktivitaet eine Instanz-ID (Regel 1), die nur ueber `SeasonData.GetMapIDByInstanceID` gegen die Maps der aktiven Season in eine Challenge-Map uebersetzt wird; eine Instanz ausserhalb der aktiven Season (Anhaengerdungeon, alter Dungeon) und jede andere Kategorie bleiben unaufgeloest. Raid-Aktivitaeten (Kategorie 3) bleiben unveraendert ausserhalb der Zielpipeline (Regel 85).
- Erforderliche Tests:
  - LFGDetect resolves an M0 or heroic dungeon listing of the active season
  - AcceptedRaidInviteNotice stays silent for a Raid LFG listing with categoryID=3

### RULE-CHAT-VERLAUF
- Regelnummer: 253
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-18 (Chat-Verlauf mit den Pfeiltasten, uebernommen aus isiStatsForever; Standard an; auch `/console`-Befehle). `game/isiLive_chat_history.lua` (`ChatHistory`) setzt beim `PLAYER_LOGIN` (eigener Login-Frame wie beim Minimap-Button) fuer jedes Chat-Eingabefeld `ChatFrame<n>EditBox` die Verlaufslaenge auf `ChatHistory.MAX_LINES` (100), fuellt die gespeicherten Zeilen aus `IsiLiveDB.chatHistoryLines` (aelteste zuerst, damit Pfeil hoch mit der neuesten beginnt) wieder in den Verlauf des Spiels und schaltet `SetAltArrowKeyMode(false)`, damit Pfeil hoch / runter ohne Alt durch den Verlauf blaettern. Jede Zeile, die das Spiel ueber `AddHistoryLine` in den Verlauf schreibt (per `hooksecurefunc`, nichts wird ersetzt), wird getrimmt gespeichert; eine Wiederholung rueckt ans Ende, die Liste haelt hoechstens 100 Zeilen und verwirft die aelteste. Slash-Befehle, die das Spiel ohne Verlaufszeile ausfuehrt (z. B. `/console`), werden aus dem zuletzt nicht leeren Text des Eingabefelds beim Enter-Druck uebernommen (`HookScript` auf `OnTextChanged`, `OnEditFocusGained`, `OnEnterPressed`); hat das Spiel die Zeile schon selbst eingetragen, wird sie nicht doppelt eingetragen, und ein von Hand geloeschter Text wird nicht gespeichert. Pfeil hoch / runter blaettern zusaetzlich selbst durch `IsiLiveDB.chatHistoryLines` (`ChatHistory.Step` an `OnArrowPressed` und, falls vorhanden, `OnKeyDown`; Pfeil hoch beginnt mit der neuesten Zeile, Pfeil runter ueber die neueste hinaus leert das Feld, links / rechts bleiben beim Cursor), weil ein Client den Pfeiltasten-Modus zuruecksetzen oder seinen Verlauf nicht durchblaettern kann (in WoW Forever beobachtet am 2026-11-18); ein Tastendruck, der in demselben Frame (`GetTime`) doppelt gemeldet wird, blaettert nur einmal, und `OnEditFocusGained` setzt den Pfeiltasten-Modus jedes Mal neu. Maskierte Werte werden nie gespeichert. Die Einstellung `chatHistoryEnabled` (Pattern A, Standard an; Einstellungen > Anzeige > Chat-Verlauf, Texte in allen fuenf Sprachen) schaltet alles: aus = nichts wird gespeichert oder wiederhergestellt und der Alt-Modus des Spiels bleibt; das Umschalten wirkt sofort auf den Pfeiltasten-Modus.
- Erforderliche Tests:
  - ChatHistory saves sent lines, moves repeats to the end and caps the list
  - ChatHistory restores saved lines and walks them without Alt
  - ChatHistory keeps slash commands the game sends without a history line
  - ChatHistory walks the saved lines with Up and Down itself
  - ChatHistory steps once when one key press is reported twice
  - ChatHistory saves nothing and keeps Alt mode with the setting off

### RULE-FEHLERBERICHT-EXPORT
- Regelnummer: 254
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-18 (Export wie bei QuestieTrace; Logs nur fuer Bugfixing, keinerlei Statistik oder Buchfuehrung; Webseite mit Einfuegen- und Senden-Button, Versand per E-Mail). `logic/isiLive_bug_report.lua` (`BugReport`) baut auf `/isilive report` (Alias `bugreport`) oder den Button `Fehlerbericht erstellen` in der Rubrik `Support`, der letzten Rubrik der Einstellungen (mit eigenem Navigationsknopf und Hinweistext) einen Klartextbericht: Kopfzeilen (Addon-Version, Client-Version und Build, Locale, Zeitpunkt, Laufzeit-Log an/aus und Stufe), das Fehlerlog (`ErrorLog.GetTail`, hoechstens 100 Eintraege, mit Wiederholungszahl und Stack) und den Laufzeit-Log-Ring (`GetLinesContaining("")`). Der Bericht bleibt unter `BugReport.MAX_TEXT_BYTES` (120000 Byte); dafuer fallen die aeltesten Laufzeitzeilen weg, Kopf und Fehler bleiben immer, die behaltenen Zeilen bleiben in Log-Reihenfolge. Charakternamen werden vor dem Kodieren ersetzt: der eigene Charakter wird `SELF`, jeder andere `P1`, `P2`, ... in der Reihenfolge des ersten Auftretens; Namen stammen aus der aktuellen Gruppe (`UnitName`, Realm-Suffix) und aus den Logfeldern `sender=`, `leader=` sowie `name=` in `[ROSTER]`- und `[DPS]`-Zeilen; jedes Token, das einem solchen Namen entspricht (blank oder `Name-Realm`), wird ueberall ersetzt, auch im Fehlerlog; der eigene Realm wird `REALM`; Platzhalter (`nil`, `none`, `unknown`, ...) und andere `name=`-Werte (Dungeon, Spielzeug, Button) bleiben. Maskierte Werte werden nie gelesen. Der Bericht wird mit `C_EncodingUtil.CompressString` (Methode `Enum.CompressionMethod.Gzip`) und `C_EncodingUtil.EncodeBase64` kodiert und zwischen `!isiLive:1!` und `!End:isiLive:1!` gesetzt; fehlt die API oder das Enum, entsteht kein String und der Chat meldet das (fail-closed, kein Klartext-Ersatz). `ui/isiLive_bug_report_window.lua` zeigt ein verschiebbares, mit Escape schliessbares Fenster mit der Adresse `BugReport.REPORT_URL` und dem String in schreibgeschuetzten Feldern; das String-Feld ist fokussiert und komplett markiert, sodass Strg+C reicht; darunter stehen Fehlerzahl, behaltene und gesamte Logzeilen und bei ausgeschaltetem Laufzeit-Log der Hinweis auf `/isilive log on`. Es wird nichts gesendet, gespeichert, gezaehlt oder geloescht; die Bericht-Seite dekodiert den String im Browser und sendet ihn erst auf Klick. Texte in allen fuenf Sprachen.
- Erforderliche Tests:
  - BugReport replaces character names with SELF and P pseudonyms
  - BugReport keeps errors and drops the oldest runtime lines past the size cap
  - BugReport encodes gzip and Base64 between prefix and suffix and fails closed
  - BugReport /isilive report opens the copy window with URL and selected string

### RULE-PACE-ANNOUNCE
- Regelnummer: 255
- Status: veraltet
- Zusammenfassung: Benutzerentscheidung vom 2026-11-21: Funktion entfernt. Seit Patch 12.0 sperrt der Client Addon-Chat, solange ein Key laeuft (`C_ChatInfo.InChatMessagingLockdown`); `SendChatMessage` loeste dort bei jedem Klick `ADDON_ACTION_BLOCKED` aus (von `pcall` nicht abgefangen), und ausserhalb eines Keys gab es nichts zu posten. `game/isiLive_time_pace_announce.lua`, Klick, Hover und Tooltip am Zeit-Pace-Badge, die `TIME_PACE_ANNOUNCE_*`-Texte und der What's-New-Eintrag `time_pace_announce` sind entfernt; das Badge (Regel 208) ist wieder reine Anzeige. Unabhaengig davon sendet `ContextHelpers.SendPartyChatMessage` waehrend dieser Sperre generell nicht.
- Ersetzte Festlegung (0.9.522, 2026-11-19): "Benutzerentscheidung vom 2026-11-18 (Button zum Status-Announce fuer den M+-Pace; Platz: Klick auf das Zeit-Pace-Badge; Begruendung kurz und knackig; Post in allen Sprachen auf Englisch; nur in die Gruppe; auch im Kampf; isiLive als Absender erwaehnen). Das Zeit-Pace-Badge (Regel 208, `ui/isiLive_roster_panel_kill_row_time_pace.lua`) nimmt Maus-Eingaben an und merkt sich den Status, den es gerade zeigt (`row.killTrackTimePaceStatus`); ohne angezeigtes Badge gibt es nichts zu klicken. Hover zeigt eine ruhige blaue ADD-Flaeche ueber der Pille und einen Tooltip (`TIME_PACE_ANNOUNCE_TOOLTIP_TITLE`, `TIME_PACE_ANNOUNCE_TOOLTIP_HINT`, darunter grau die Zeile, die gepostet wuerde). Ein Linksklick ruft `TimePaceAnnounce.Announce` (`game/isiLive_time_pace_announce.lua`). `TimePaceAnnounce.BuildLine` baut die Zeile immer auf Englisch, unabhaengig von der UI-Sprache: `<Kuerzel> +<Stufe> expected: <Erwartung> - <m:ss> <spare|over>. <Zuruf> (via isiLive M+Addon)`; der feste Zuruf je Ergebnis ist `Go for it!` (INTIME), `Push it!` (INTIME (close)), `Every second counts!` (OUT-OF-TIME (close)) und `Sorry boys and girls.` (OUT-OF-TIME). Die Erwartung folgt dem Urteil des Badges: `ontime` = `INTIME`, `late` = `OUT-OF-TIME`, `tight` = je nach Vorzeichen der Prognose `INTIME (close)` (Prognose <= Timer) oder `OUT-OF-TIME (close)`; ohne Urteil wird der Abstand mit `TimePace.ClassifyDelta` eingestuft. Der Abstand ist Prognose minus Timer in ganzen Sekunden ohne Vorzeichen, `spare` bei <= 0, sonst `over`. Kuerzel (englisch, `Teleport.GetDungeonShortCode(mapID, 'enUS')`) und Stufe kommen aus `C_ChallengeMode.GetActiveChallengeMapID` und `GetActiveKeystoneInfo`; fehlt das Kuerzel, beginnt die Zeile mit `Key`. Maskierte oder fehlende Werte zaehlen als kein laufender Key: dann wird nichts gesendet und die Zeile nur lokal als Vorschau ausgegeben (`TIME_PACE_ANNOUNCE_PREVIEW_FMT`, z. B. im Demo-Modus). Gesendet wird nur ueber `ContextHelpers.SendPartyChatMessage` (`INSTANCE_CHAT` oder `PARTY`, nie Sagen, Gilde oder Fluestern); ausserhalb einer Gruppe wird nichts gesendet und lokal `TIME_PACE_ANNOUNCE_NO_GROUP` ausgegeben. Der Klick ist ein Hardware-Event auf einem nicht geschuetzten Frame und wird im Kampf nicht gesperrt. Innerhalb von `TimePaceAnnounce.COOLDOWN_SECONDS` (10) nach einem gesendeten Post wird ein weiterer Klick still verworfen. Texte in allen fuenf Sprachen; die gepostete Zeile selbst ist nicht lokalisiert."
- Erforderliche Tests:
  - context_helpers: SendPartyChatMessage sends nothing during the addon chat lockdown

### RULE-WHATS-NEW
- Regelnummer: 256
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-18 (What's-New-Meldung, wenn ein neues Feature dazukommt: direkt am Anfang einmalig, dann nicht mehr bis zum naechsten neuen Feature; Design wie die bestehenden Karten). `logic/isiLive_whats_new.lua` (`WhatsNew`) fuehrt die Liste `WhatsNew.ENTRIES` (je Eintrag eindeutige `id`, Titel-Schluessel und Feldzeilen mit Label- und Wert-Schluessel); gezeigt wird nur der letzte Eintrag. `PLAYER_LOGIN` ruft `OnLogin` (hoechstens einmal pro Sitzung), das die Karte nach `WhatsNew.LOGIN_DELAY_SECONDS` (8) zeigt, wenn `IsiLiveDB.whatsNewSeen` nicht die ID des letzten Eintrags ist; danach wird die ID gespeichert, sodass die Karte erst mit einem neuen Eintrag wiederkommt. Frische Installationen sehen die Karte ebenfalls. Die Karte ist die bestehende Center-Notice-Karte (Kategorie `info`) im Kachel-Look (Benutzerentscheidung 2026-12-07, Vorbild eine Neuigkeiten-Karte eines anderen Addons, in isiLive-Farben): Eyebrow `WHATS_NEW_EYEBROW` mit angehaengter isiLive-Version (` · 0.9.x`, entfaellt ohne lesbare TOC-Version), daneben die Brand-Marke; darunter das Eintrags-Icon (`icon`, 42 px, 1 px blauer Rahmen) links neben der Headline aus dem Titel-Schluessel und dem Untertitel `WHATS_NEW_SUBTITLE`; dann je Feldzeile eine Kachel (`ui/isiLive_notice_feature_tiles.lua`, `NoticeFeatureTiles`, hoechstens 6): dunkle Flaeche mit 1 px Rahmen und blauem Akzentstreifen links, Icon des Felds (`icon`, sonst das Eintrags-Icon, 34 px), Label als hellblauer Kacheltitel und Wert als umbrechende Beschreibung eine Schriftstufe kleiner; zuletzt der primaere Button `WHATS_NEW_CONFIRM`, der die Karte wie das Schliessen-Kreuz schliesst (`state.requestClose`). Die Nutzlast dafuer ist `heroIcon`, `subtitle`, `features` (`{ icon, title, text }`) und `confirmLabel`; andere Karten nutzen sie nicht, und `HideRichCenterNoticeElements` blendet die Kachel-Elemente fuer jede andere Karte aus. Ein Feld ohne Wert-Schluessel zeigt seinen festen Text unuebersetzt (die englische Beispielzeile). Die Karte bleibt `WhatsNew.DURATION_SECONDS` (60) und wird bei einem Sprachwechsel neu aufgebaut. Zeigt die Center-Notice oder der Karten-Stapel gerade einen anderen Hinweis, laeuft die Demo oder ein Key, wartet die Karte (Benutzerentscheidung 2026-11-23): sie fragt alle `WhatsNew.RETRY_SECONDS` (30) erneut, hoechstens `WhatsNew.RETRY_LIMIT` (40) Mal je Sitzung, und bleibt ungesehen, wenn sie keinen freien Moment bekommt. Erster Eintrag war `time_pace_announce` (Regel 255); er ist mit der Funktion am 2026-11-21 entfallen, ohne Eintrag erscheint keine Karte. Seit 2026-11-22 (Benutzerentscheidung) war `voice_announcements` der neueste Eintrag (Sprachansagen statt Effekte, Regel 266); seit 2026-12-04 (Benutzerentscheidung) ist es `defensives_column` (Defensiv-Spalte standardmaessig an, Regeln 267 bis 269: was sie zeigt, wie man sie liest, aus bei Run-Fokus, wo man sie schaltet). Ein neuer Eintrag bringt seine Texte in allen fuenf Sprachen mit. Zum Testen zeigt die Simulator-Aktion F8 (`What's-new-Karte`, Reiter `ui`, `FactoryDemoCards.ToggleWhatsNew`) den neuesten Eintrag ueber dieselbe `WhatsNew.BuildCard` wie nach dem Login, ohne `IsiLiveDB.whatsNewSeen` zu aendern; ein zweiter Klick bei offener Karte schliesst sie.
- Erforderliche Tests:
  - WhatsNew shows the newest feature card once after login and marks it seen
  - WhatsNew card shows hero, feature tiles and a confirm button that closes it
  - Simulation tablet F8 shows the what's new card without marking it seen and closes it again
  - WhatsNew shows no card while the entry list is empty
  - WhatsNew stays silent after login when the newest card was seen
  - WhatsNew ships the defensives column card in five languages
  - WhatsNew waits while another notice holds the card and shows afterwards
  - WhatsNew stays pending during a running key
  - WhatsNew shows again only for a newer entry

### RULE-WAGO-STATISTIK
- Regelnummer: 257
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-19 (Nutzungsstatistik ueber Wago Analytics; nur Statistik, keine Nutzerdaten; Wago-Projekt-ID `rN4r1zKD`). `isiLive.toc` traegt `## X-Wago-ID: rN4r1zKD` und `## OptionalDependencies: WagoAnalytics`. `game/isiLive_wago_stats.lua` (`WagoStats`) registriert isiLive beim `PLAYER_LOGIN` (eigener Login-Frame wie beim Chat-Verlauf) ueber das globale `WagoAnalytics:Register(<X-Wago-ID>, { reportErrors = false })`; die ID wird aus den TOC-Metadaten gelesen (`C_AddOns.GetAddOnMetadata`). Fehlt das Addon `WagoAnalytics` (es kommt mit der Wago App, nicht mit isiLive) oder die ID, passiert nichts (fail-closed, kein Ersatz). Pro Sitzung meldet isiLive einmal: Zaehler `sessions` +1, Schalter `design_modern` / `design_classic` nach `IsiLiveDB.uiDesign` (Standard modern) und `ttk_enabled` nach `IsiLiveDB.ttkEnabled` (Pattern A). isiLive meldet keine Namen und keine Lua-Fehler; alle Aufrufe laufen ueber `pcall`, ein Fehler der Bibliothek beruehrt isiLive nicht. Die Daten speichert und uebertraegt die Wago App; das Abschalten liegt dort beim Nutzer.
- Erforderliche Tests:
  - WagoStats reports one session, the design and TTK under the TOC Wago ID
  - WagoStats defaults to modern design and TTK on for a fresh database
  - WagoStats does nothing without the Wago addon or the Wago ID

### RULE-PATCHSICHERE-EVENT-REGISTRIERUNG
- Regelnummer: 258
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-20 (Wartbarkeits-Analyse Saisonwechsel/Patch, Paket 1 C). `Frame:RegisterEvent` wirft bei einem Event, das Blizzard entfernt oder umbenannt hat, einen Lua-Fehler; ungeschuetzt brach das die Registrierungsschleife des Dispatchers (47 Events) ab, und alle spaeteren Events fehlten. `core/isiLive_event_utils.lua` stellt `EventUtils.SafeRegisterEvent(frame, event)`, `EventUtils.SafeRegisterUnitEvent(frame, event, ...)` und `EventUtils.SafeRegisterEvents(frame, events)` bereit: meldet `C_EventUtils.IsEventValid` das Event als ungueltig, wird `RegisterEvent` gar nicht aufgerufen; sonst laeuft der Aufruf unter `pcall`. Ein Fehlschlag gibt `false` zurueck, wirft nie und wird mit Grund in `EventUtils.GetRegistrationFailures()` (Reihenfolge des ersten Auftretens, je Event einmal) festgehalten. `Bootstrap.RegisterDispatcherEvents` und jede andere Registrierung in `core`, `factory`, `game`, `logic` und `ui` nutzen diese Helfer; `tools/check_wow_api_compliance.lua` (Regel `raw-event-registration`) verbietet direkte `:RegisterEvent(`/`:RegisterUnitEvent(`-Aufrufe und die `pcall(frame.RegisterEvent, ...)`-Form. `ApiHealth` prueft zusaetzlich `C_EventUtils.IsEventValid` und haengt jede abgelehnte Registrierung als Zeile `MISSING event <NAME> - Events (<Grund>)` an den Selbsttest (Regel 251) an. Der Test-Harness laedt `isiLive_event_utils.lua` als universelle Abhaengigkeit immer vor allen anderen Modulen.
- Erforderliche Tests:
  - EventUtils skips a removed event and keeps registering the rest
  - EventUtils skips events the client reports invalid without calling RegisterEvent
  - Bootstrap registers every dispatcher event after a removed one
  - ApiHealth reports a refused event registration as missing

### RULE-UNBEKANNTE-SEASON-OHNE-ALTDATEN
- Regelnummer: 259
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-20 (Wartbarkeits-Analyse Saisonwechsel/Patch, Paket 1 A: am Tag 0 duerfen Nutzer ohne Update keine Portale und LFG-Zuordnung der vorigen Season als aktuell sehen). `SeasonData.GetServedSeasonID()` liefert `ACTIVE_SEASON_ID`, ausser der Blizzard-Saisonzustand (Regel 250) ist `unrecognized`: dann `nil`. Jede Laufzeit-Abfrage ohne ausdrueckliche `seasonID` (`GetSeasonConfig`, und damit Portale, Reihenfolge, Kurzcodes, Namen, Navigator, Activity-Zuordnung, Mindeststufe, Eingang) sowie `GetMatchingForcesData` lesen die bediente Season; Abfragen mit ausdruecklicher `seasonID` (Tools, Tests) bleiben unveraendert. `ACTIVE_SEASON_ID` aendert sich dabei nie (Regel 250) und wird wieder bedient, sobald ein bekannter Satz kommt. Die Map-IDs des unbekannten Satzes haelt `SeasonData.GetUnrecognizedMapIDs()` (sortiert) fest, solange der Zustand `unrecognized` gilt; fuer sie nutzt isiLive nur Blizzard-Daten: `GetMapIDByInstanceID` ohne `seasonID` loest eine Instanz-ID ueber `C_ChallengeMode.GetMapUIInfo` auf eine dieser Maps auf, `GetDungeonName` ohne `seasonID` liefert fuer sie den Client-Namen nur in der Clientsprache. Kurzcodes, Portale und Navigator bleiben leer (kein Raten). Wechselt die bediente Season, werden die Legacy-Aliase (`MAP_TO_TELEPORT`, `MAP_SHORT_CODES`) neu gesetzt, die Season-Auswertung baut die Portal-Buttons neu und aktualisiert die UI; der Activity-Cache des Teleports und der Forces-Cache des Killtrackers sind auf die bediente Season geschluesselt.
- Erforderliche Tests:
  - SeasonData serves no season data while the running season is unrecognized
  - SeasonData names and instances of an unrecognized season come from Blizzard only
  - ControllerWiring season refresh rebuilds the portals when the season becomes unrecognized

### RULE-FORCES-DB-JE-SEASON
- Regelnummer: 260
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-20 (Wartbarkeits-Analyse Saisonwechsel/Patch, Paket 2 B: an Tag 0 fehlten die MDT-Mobprozente, weil die Forces-DB nur eine Season fasste). `data/isiLive_mplus_forces.lua` setzt `addonTable.MPlusForcesBySeason = { [seasonID] = { season, mdtVersion, sourceCommit, generatedAt, expiresAt, dungeonCount, npcCount, dungeonTotal, byNpcId } }` und `addonTable.MPlusForces` als Alias auf die Sektion der aktiven Season. `tools/sync_mdt_forces.lua` schreibt ohne `--season` die `activeSeasonID` (Pflicht: jede Luecke bricht wie bisher ab) und, falls gesetzt und verschieden, die `upcomingSeasonID` (bestmoeglich: fehlt `mdtDirectory` oder liefert MDT nicht alle Dungeons, wird sie mit Hinweis weggelassen und blockiert nichts); `--season=<id>` schreibt genau diese eine Season. Jede Sektion enthaelt nur die Maps ihrer Season. `SeasonData.GetMatchingForcesData(seasonID)` liest die Sektion der angefragten bzw. bedienten Season (Regel 259) und faellt nur auf den Einzel-Datensatz `MPlusForces` zurueck, wenn dessen `season` passt; eine Sektion, deren `season`-Feld nicht zur Season passt, bleibt geschlossen. `GetForcesReadiness` prueft dieselbe Sektion. `tools/check_mplus_db_lifetime.lua` prueft zusaetzlich (`CheckSeasonSections`): `MPlusForces` muss die Sektion der aktiven Season sein, jede weitere Sektion muss eine konfigurierte Season nennen, einen exakten MDT-Commit tragen, unabgelaufen sein (gleiche Ausnahme `ISILIVE_ALLOW_STALE_MPLUS_DB=1`) und die Struktur ihrer Season erfuellen. `/isilive seasondump` und `tools/inspect_season_readiness.lua` zeigen jede Sektion.
- Erforderliche Tests:
  - SeasonData serves each season its own forces section and switches with the season
  - MDT forces sync writes one section per season and aliases the first
  - MDT forces sync writes a prepared season once MDT ships it and leaves it out before
  - mplus_db_lifetime: per-season sections pass when every section is fresh and complete
  - mplus_db_lifetime: per-season sections fail on an expired, unsourced or incomplete section
  - mplus_db_lifetime: per-season sections reject a foreign section or a wrong alias
  - mplus_db_lifetime: shipped DB passes the per-season section gate

### RULE-PATCH-WAECHTER-UND-DATENPRUEFUNG
- Regelnummer: 261
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-20 (Wartbarkeits-Analyse Saisonwechsel/Patch, Paket 2 F). Datenpruefung: `ApiHealth.RunDataChecks()` prueft ohne Seiteneffekte (je Aufruf unter `pcall`, maskierte Werte gelten als nicht aufgeloest), ob die mitgelieferten IDs im Client aufloesen: fuer die bediente Season (Regel 259) jede Challenge-Map ueber `C_ChallengeMode.GetMapUIInfo`, jeden Portal-Spell ueber `C_Spell.GetSpellName` und jede LFG-Activity ueber `C_LFGList.GetActivityInfoTable`, wobei eine Activity, deren Instanz nicht zur Instanz ihrer Challenge-Map passt, als `ERROR` zaehlt; dazu alle IDs aus `SpellManifest` (Battle-Res, Lust, Sated, Icons, Power Infusion), die Buff-IDs des Consumable-Satzes der aktiven Season, alle Interrupt-Spells des Kick-Trackers (`KickTracker.GetInterruptSpellIDs()`: Spec-Primaerspells, Klassen-Alternativen, Extras) und jede Item-ID aus `ItemManifest` (`data/isiLive_items.lua`, derzeit der Mythic Keystone) ueber `C_Item.GetItemInfoInstant`. Die Keystone-Item-ID steht nur noch in `ItemManifest.mythicKeystone`; keine Laufzeitdatei ausserhalb von `data/` wiederholt sie. Fehlt die API einer Pruefung, entfaellt sie (die API-Zeile meldet das bereits); ohne bediente Season meldet sie `ERROR served season`. `/isilive selftest` haengt die Datenzeilen nach der API-Zusammenfassung an und schliesst sie mit `[SELFTEST] <ok> ok, <missing> missing, <error> error of <n> data IDs`; ohne geladene Daten entfaellt der Block. Patch-Waechter: `ApiHealth.CreatePatchWatch` wird ueber die Event-Handler beim `PLAYER_LOGIN` gestartet (einmal pro Sitzung) und prueft nach `ApiHealth.PATCH_WATCH_DELAY_SECONDS` (20 s), ob die Build-Nummer aus `GetBuildInfo()` (zweiter Wert) von `IsiLiveDB.selftestBuild` abweicht. Nur dann laeuft der volle Selbsttest still, der Build wird gespeichert, und nur bei mindestens einem `MISSING` oder `ERROR` (API, Events oder Daten) schreibt isiLive eine Chatzeile `SELFTEST_PATCH_NOTICE` mit Build und Anzahl (alle fuenf Sprachen), die auf `/isilive selftest` verweist. Ein unveraenderter Build prueft und schreibt nichts.
- Erforderliche Tests:
  - ApiHealth data checks report season IDs the client no longer resolves
  - ApiHealth patch watch stays silent for a clean client and runs once per build
  - ApiHealth data checks cover interrupt spells and the keystone item
  - Item manifest owns the keystone item ID
  - Patch watch runs the self test once after login when the client build changed
  - Patch watch stays silent after login when the build was already checked

### RULE-PATCH-VORSCHAU-WORKFLOW
- Regelnummer: 262
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-20 (Wartbarkeits-Analyse, Paket 3 D und E; Takt woechentlich mittwochs). `.github/workflows/patch-watch.yml` laeuft mittwochs 11:00 UTC (12:00 MEZ, 13:00 MESZ) und manuell. TOC-Interface (D): Der Workflow laedt die Versionstabellen von `http://us.patch.battle.net:1119/<produkt>/versions` fuer `wow`, `wowt`, `wowxptr` und `wow_beta`; `tools/check_toc_interface.lua` liest je Produkt die `us`-Zeile (sonst die erste) aus `VersionsName`, bildet die Interface-Nummer MAJOR*10000+MINOR*100+PATCH und verlangt sie in `## Interface:` fuer Live und jedes Produkt, das neuer als Live ist; aeltere Produkte (veraltete Beta, xPTR) zaehlen nicht. Exit 0 ok, 1 fehlende Nummer, 2 ohne Live-Version oder TOC-Zeile. Die TOC wird nie geaendert. API-Abgleich (E): Der Workflow holt per Sparse-Clone `Interface/AddOns/Blizzard_APIDocumentationGenerated` der Branches `live`, `ptr`, `ptr2` und `beta` von `github.com/Gethe/wow-ui-source`; `tools/check_api_surface.lua` laedt die Dokudateien in einer leeren Umgebung (nur `APIDocumentation:AddDocumentationTable` und Platzhalter fuer `Enum`/`Constants`, Bytecode und Dateien ueber 2 MiB abgelehnt), sammelt aus den Produktionsdateien der TOC (ohne `libs/`) die Kandidaten `C_X.Fn` (direkt, ueber `rawget(_G, "C_X")`-Alias oder als String-Paar), globale Funktionen, Event-Literale und `Enum.X[.Y]` und vergleicht nur, was die Live-Dokumentation kennt: entfernte Funktion, entferntes Event, entferntes Enum oder Enum-Feld heisst `removed`; eine geaenderte Signatur `changed`, ausser die neuen Felder haengen hinten an (Rueckgaben und Event-Payload immer, Argumente nur wenn nilable), dann `extended`. Geaenderte Secret-Regeln (`Secret*`-Felder an Funktion, Argument oder Rueckgabe; Benutzerentscheidung vom 2026-12-24) heissen `secret`, auch bei Widget-Methoden (`obj:Methode(` oder `"Methode"`, nach Namen ueber alle Widget-Typen). Ein Ziel, dessen Version nicht neuer als Live ist, wird uebersprungen. In `tools/patch_watch_ack.lua` quittierte Funde (exakter Detailtext plus Begruendung) erscheinen als `acknowledged`; eine Quittierung, die kein Fund mehr braucht, nennt der Bericht als Hinweis zum Entfernen, ohne den Abgleich scheitern zu lassen. Exit 1 nur bei mindestens einem `removed`, `changed` oder `secret`. Je Bericht fuehrt der Workflow ein Issue mit festem Marker (`<!-- isiLive:patch-watch:toc-interface -->`, `...:api-surface -->`): bei Befund anlegen oder aktualisieren und oeffnen, bei sauberem Bericht schliessen. Nur unaufloesbare Eingaben (Exit 2) lassen den Workflow scheitern.
- Ersetzte Festlegung (0.9.531, 2026-11-21): "laeuft mittwochs 05:00 UTC" und in der Uebersicht "(mittwochs morgens)". Ersetzt durch die Benutzerentscheidung vom 2026-11-21: Patches gehen in der EU meist erst gegen 6 bis 7 Uhr live und koennen sich verzoegern, deshalb 12 Uhr deutscher Zeit (11:00 UTC).
- Erforderliche Tests:
  - TOC interface check reports a missing interface of a client newer than live
  - API surface check reports removed and changed surface isiLive uses
  - API surface check reports changed secret value rules of functions and widget methods

### RULE-SAISONFESTE-TESTS-UND-SIMULATOR
- Regelnummer: 263
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-20 (Wartbarkeits-Analyse, Paket 4 G, H und I). Referenz (I): Der Test-Harness laedt fuer `isiLive_seasons.lua` den eingefrorenen Stand `testmodul/isilive_test_reference_seasons.lua` (Kopie von `data/isiLive_seasons.lua` vom 2026-11-20); Tests mit aufgezeichneter Forces-DB lesen `testmodul/isilive_test_reference_forces.lua`. Beide werden bei einem Saisonwechsel nicht angepasst. `FixtureSeasons.ReferenceActiveSeasonID()` liefert die aktive Season der Referenz, `FixtureSeasons.ShippedActiveSeasonID()` die der ausgelieferten Daten; Tests nennen die aktive Season ueber diese Funktionen. Echte `data/`-Season-Dateien (`isiLive_seasons.lua`, `isiLive_mplus_forces.lua`) per `loadfile`, `dofile`, `io.open` oder `ReadFile` lesen nur `testmodul/isilive_test_fixture_seasons.lua`, `testmodul/isilive_test_fixture_seasons_manifest.lua`, `testmodul/isilive_test_scenarios_mplus_db_lifetime.lua` und `testmodul/isilive_test_scenarios_season_workflows.lua`. Probe am 2026-11-20 (`activeSeasonID` testweise auf eine andere Season): 2 statt vorher 105 fehlschlagende Tests, beide gewollte Erinnerungen (Forces-DB passt nicht zur neuen aktiven Season; `docs/WARTUNG.md` nennt die alte). Simulator (H): `tools/wowsim/wowsim.lua` nimmt `--season <id>` (Blizzard fuehrt diese Season, ihre Dungeons bilden die Challenge-Map-Liste und die Forces-Sektion; Standard: `season` des Szenarios, sonst `activeSeasonID`) und `--param key=value` (`sim.Param`). Das Szenario `season_smoke` laeuft standardmaessig mit `upcomingSeasonID`, sonst `activeSeasonID`, verlangt die Laufzeit-Umschaltung auf diese Season und prueft Portal-Buttons, Gruppensuche je Dungeon und Navigator; Challenge-Map, Portal-Spell, LFG-Activity und englischer Name kommen aus den `verified`-Zeilen von `docs/SEASON_INTAKE.md`. Layouts (G): Das Szenario `navigator_layouts` rendert alle 32 Belegungen der fuenf Navigator-Slots mit den laengsten Dungeonnamen der Season und verlangt, dass jeder Text in der Karte liegt, sich keine zwei Texte ueberlappen und kein einzeiliger Text abgeschnitten ist; wowsim schaetzt dafuer Zeilenumbrueche an Leerzeichen bei gesetzter Breite. Die GitHub-CI und `tools/validate_ci_local.ps1` fuehren `season_smoke` in enUS und deDE und `navigator_layouts` in allen fuenf UI-Sprachen aus, dazu `tools/run_wowsim_scenarios.lua`, das jedes Szenario in `tools/wowsim/scenarios` ausfuehrt (neue Szenarien automatisch) und bei einem Fehlschlag mit Exit 1 endet.
- Erforderliche Tests:
  - Behavior tests read the frozen season reference, not the shipped season data
  - Architecture GitHub Lua Check workflow keeps CI validation steps wired
  - Architecture local CI preflight mirrors the GitHub Lua Check workflow

### RULE-PATCHDATEN-IN-DATA-UND-SEASON-DOKTOR
- Regelnummer: 264
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-20 (Wartbarkeits-Analyse, Paket 5 J, K, N, O). J: `data/isiLive_interrupts.lua` (`addonTable.InterruptManifest` mit `noInterruptSpecs`, `specs`, `classAlternatives`, `extraCooldowns`) ist die einzige Quelle der Interrupt-Daten; `game/isiLive_kick_tracker.lua` liest sie beim Laden und fuehrt keine eigene Spell- oder Spec-Tabelle mehr. `tools/check_spec_coverage.lua` prueft die Interrupt-Entscheidung je Spec in dieser Datei. Spec-eigene LFG-Boni stehen als `lfgSpecBonuses` am Spec-Datensatz (`Specs.BuildLfgSpecBonuses`); `ui/isiLive_lfg_bonus_model.lua` nennt keine Spec-ID und loest Spec-Namen fuer alle Specs mit eigenem Bonus und passender Klasse auf. Bewusst nicht verschoben: die Spell-IDs des stillgelegten DK-Assists (`game/isiLive_vip_dk_assist.lua`, laeuft nicht, Besitzer ist isiBlightfallTracker) und Map 2662 des Debug-Befehls in `ui/isiLive_teleport_debug.lua`. K (User-Entscheidung 2026-11-20): LFG-Activity-IDs und deutsche Dungeonnamen bleiben Pflichtfelder des Manifests. O: Die Datenpruefung des Selbsttests (Regel 261) liest ueber `GetNumClasses`, `GetNumSpecializationsForClassID` und `GetSpecializationInfoForClassID` jede Spezialisierung des Clients und meldet jede ohne Datensatz in `data/isiLive_specs.lua` als `MISSING spec <id> - Specs (<Name> not in data/isiLive_specs.lua)`; der Patch-Waechter meldet damit eine neue Spec am Patch-Tag. N: `tools/season_doctor.lua [--season=<id>] [--no-sim] [--versions=<dir>]` (Standard `upcomingSeasonID`, sonst `activeSeasonID`) prueft Manifest, Readiness, `autoDetectFromChallengeMaps`, `upcomingSeasonID` (fuer eine nicht aktive Season), Intake, Forces-Abschnitt (Ablauf und Struktur, bei `requiresForces`), Consumable-Satz, optional die TOC-Interface-Nummer und `season_smoke` in enUS und deDE, listet die verbleibenden Ingame-Schritte und endet mit Exit 0 (alles gruen), 1 (offene Pruefung) oder 2 (unbekannte Season).
- Erforderliche Tests:
  - Spec coverage gate passes on the shipped data, kick tracker and runtime modules
  - LFG spec bonuses come from the spec manifest, not from a spec ID in the model
  - ApiHealth data checks report a client specialization missing from the spec manifest
  - Season doctor passes the shipped active season and lists open steps for another season

### RULE-SPIELDATEN-ABGLEICH-UND-SEASON-ENTWURF
- Regelnummer: 265
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-20 (Wartbarkeits-Analyse, Paket 6 L und M). Quelle: die CSV-Exporte der Client-Tabellen (DB2) von wago.tools (`/db2/<Tabelle>/csv?version=<Version>`, Builds ueber `/api/builds/<Produkt>/latest`); deren `robots.txt` und `llms.txt` erlauben genau diese Routen und verlangen eine exakte Version, die der Bericht nennt. `.github/workflows/patch-watch.yml` waehlt den neuesten `wowt`-Build, wenn er neuer als `wow` ist, sonst `wow`, laedt `SpellName`, `Spell`, `SpellFlyoutItem`, `Item`, `MapChallengeMode` (enUS und deDE), `GroupFinderActivity`, `ChrSpecialization` und `MythicPlusSeasonTrackedMap` und fuehrt `tools/check_db2.lua --db2=<dir> --version=<build>` aus. M: Jede Spell-ID aus Spell-Manifest, Interrupt-Manifest (inklusive `castSpellIDs`, Klassen-Alternativen, Extras), Consumable-Saetzen und den Portalen der aktiven und der vorbereiteten Season muss in `SpellName` stehen, jedes Item aus `ItemManifest` in `Item`, jede Challenge-Map dieser Seasons in `MapChallengeMode`; jede LFG-Activity muss in `GroupFinderActivity` existieren, zur Instanz ihrer Challenge-Map gehoeren und `DifficultyID` 8 (Keystone) tragen. Spezialisierungen: jede regulaere Spec (`OrderIndex` 0 bis 3) der spielbaren Klassen 1 bis 13 braucht einen Datensatz in `data/isiLive_specs.lua`, und jede Manifest-Spec muss im Client stehen; Starter-Specs und Sonderklassen zaehlen nicht. L: Die Rotation mit der hoechsten `DisplaySeasonID` in `MythicPlusSeasonTrackedMap` wird mit den Map-Saetzen aller Manifest-Seasons verglichen; ist sie keiner zugeordnet, entsteht je Dungeon eine Intake-Zeile mit Status `candidate`, Quelle (wago.tools DB2 plus Version und Tabellen) und Datum, mit dem Portal-Spell genau dann, wenn genau ein Hero's-Path-Flyout-Spell (`SpellFlyoutItem`) als `NameSubtext` den Dungeonnamen traegt, und der Activity genau dann, wenn genau eine Keystone-Activity zur Instanz gehoert; sonst bleibt der Wert `unresolved` und die Notiz nennt alle Kandidaten. Die Notiz nennt deutschen Namen, Instanz und Timer. Dazu ein Manifest-Geruest mit `autoDetectFromChallengeMaps = false`, ohne Kurzcodes, ohne Anzeigereihenfolge und ohne Portal-Navigator. Exit 0 nur, wenn alle IDs stimmen und die Rotation konfiguriert ist; der Workflow fuehrt dafuer das Issue "Patch Watch: game data" (Marker `<!-- isiLive:patch-watch:game-data -->`). Gegenprobe 2026-11-20 gegen 12.1.7 (70986): mit S2 aus dem Manifest entfernt erkennt das Werkzeug S2 als neue Season und trifft fuer 7 von 8 Dungeons die verifizierten Portal- und Activity-IDs; bei King's Rest bleiben die zwei Keystone-Activities 514 und 661 offen. Der Ingame-Entwurf ueber `/isilive seasondump draft` entfaellt damit; `/isilive seasondump` und `/isilive selftest` bleiben die Bestaetigung im Client.
- Erforderliche Tests:
  - Game data check finds every shipped ID and accepts a configured rotation
  - Game data check drafts an unknown rotation without guessing ambiguous IDs
  - Game data CSV reader keeps quoted commas, doubled quotes and multi-line fields

### RULE-SPRACHE-STATT-EFFEKT
- Regelnummer: 266
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-21. Sieben Klanghinweise erhalten in der Sound-Registry (`core/isiLive_sound_registry.lua`) einen Teil `voice` mit Sprachansage und eigenem Schalter "Sprache statt Effekt" (Pattern A, `db.X ~= false`, Default an, Schema-Default `true`): `leader_transfer` (`soundLeadVoiceEnabled`, `LeaderTransfer.ogg` "You are the leader." / `LeaderTransfer_deDE.ogg` "Du bist Leader."), `group_join` (`soundGroupJoinVoiceEnabled`, `GroupFull.ogg` "Group full." / "Gruppe voll."), `ready_check_complete` (`soundReadyCheckCompleteVoiceEnabled`, `ReadyCheckComplete.ogg` "Everyone ready." / "Alle bereit."), `battle_res` (`soundBattleResVoiceEnabled`, `BattleResUsed.ogg` "Battle res used." / "Kampfwiederbelebung benutzt."), `bloodlust` (`soundBloodlustVoiceEnabled`, `BloodlustUsed.ogg` "Bloodlust!" / "Kampfrausch!"), `aggro` (`aggroAlertVoiceEnabled`, `Aggro.ogg` "You have aggro." / "Du hast Aggro.") und `missed_kick` (`missedKickVoiceEnabled`, `MissedKick.ogg` "Kick missed." / "Kick verfehlt."); die deutschen Dateien heissen jeweils `<Name>_deDE.ogg`. `SoundUtils.PlayKey` und `SoundUtils.PlayPreviewKey` spielen bei eingeschalteter Option die Sprachansage, aufgeloest wie jede Registry-Datei (Addon-Sprache `deDE` deutsch, alle anderen Addon-Sprachen englisch), sonst den bisherigen Effekt (`file`/`fallbackFile`) bzw. das Blizzard-SoundKit. Lehnt der Client die Sprachdatei ab (`play_rejected`/`play_error`), spielt einmalig der Effekt; das Ein-Sekunden-Spam-Fenster haelt beide zurueck. Die Hauptschalter bleiben unveraendert (`aggroAlertSound` und `missedKickSound` bleiben Pattern B, Default aus); Raid-Gates, Kanal (`soundOutputChannel`) und Event-Gates gelten unveraendert. Die Option steht eingerueckt direkt unter dem jeweiligen Sound-Schalter (Sounds-Sektion bzw. Anzeige-Sektion fuer Aggro und verfehlten Kick), in allen fuenf UI-Sprachen beschriftet und ueber die Settings-Suche auffindbar. Ausserhalb der Sound-Registry darf kein Produktionscode einen Pfad `Interface\AddOns\isiLive\sounds\` enthalten; LeaderWatch und der Gruppe-voll-Hook spielen nur ueber `SoundUtils.PlayKey`. `tools/check_sound_assets.lua` (lokale CI und GitHub-Workflow) prueft, dass jede in der Registry referenzierte Datei (`file`, `fallbackFile`, `localizedFiles`, `voice.*`) in `sounds/` liegt, in der `.gitignore`-Whitelist und in `docs/AUDIO_ASSETS.json` steht, dass jede Datei in `sounds/` referenziert ist und dass keine Literal-Pfade ausserhalb der Registry stehen. `tools/check_settings_default_pattern.lua` prueft zusaetzlich jeden Registry-`settingKey` und `voice.settingKey`: `defaultEnabled` true verlangt ausschliesslich Pattern-A-Lesestellen, false ausschliesslich Pattern B, der Schema-Default muss passen und eine Schreibstelle (auch die generischen `db[settingKey]`-Writer der Sound-Settings) muss existieren. `docs/AUDIO_ASSETS.json` (Schema 2: `generators` und `files`) wird mit `tools/update_audio_assets.py` deterministisch aus dem Erzeugungsmanifest fortgeschrieben.
- Erforderliche Tests:
  - SoundUtils voice option plays the localized voice line, the effect when off and the voice by default
  - SoundUtils voice option keeps the main sound switch and the opt-in alerts off
  - SoundUtils falls back to the effect when the client rejects the voice line
  - Group-full voice line follows locale and option through the real roster dispatch
  - Leader-transfer voice line follows locale and option through the real leader dispatch
  - Settings panel shows an indented voice option under each voice alert, default on
  - Aggro and missed-kick alerts play the voice line once their sound is on
  - Aggro alert speaks the voice line by default when its sound is on (rule 266)
  - SoundUtils voice-instead-of-effect Ogg lines stay compact
  - Architecture GitHub Lua Check workflow keeps CI validation steps wired
  - Architecture local CI preflight mirrors the GitHub Lua Check workflow

### RULE-DEFENSIV-SYNC
- Regelnummer: 267
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-21 (Vorhaben V1, Stufe 1: Daten, Sync und Store; Schaetzung und Anzeige regeln 268 und 269). Korrektur 2026-11-22 (Benutzerfreigabe des Konzepts, Stufe 1): laut beiden Key-Logs vom 2026-11-21 ist der Addon-Chat ab Keystart gesperrt, im Key sind alle 37 geprueften Defensiv-Cooldowns secret und nach Keyende koennen sie es bei freiem Chat noch sein. Ein maskierter Cooldown behaelt deshalb seinen Zustand aus den `NeverSecret`-Feldern `isActive`, `isEnabled` und `isOnGCD` (`hidden`, ohne Zahl; die Zelle uebergibt das Duration-Objekt von `C_Spell.GetSpellCooldownDuration(id, true)` unveraendert an ein Cooldown-Widget, das die Sekunden zeichnet), und `DEF` geht nur als vollstaendige Liste mit lesbaren Zahlen raus: `DEF:-` heisst ausschliesslich "kein Spell bekannt", nie "maskiert". Manifest: `data/isiLive_defensives.lua` (`DefensiveManifest`) ist die einzige Quelle der Defensiv-IDs; `spells[castID] = { aura, name, kind = "external"|"raid"|"personal", class, specs, cooldown }`, dazu die geordnete Liste `list` und `forbearance`. Externals, schadensmindernde Gruppen-Cooldowns und mindestens ein persoenliches Defensive je Klasse. `specs` nennt nur Spec-IDs aus `data/isiLive_specs.lua` der eigenen Klasse und nur, wenn die Client-Tabellen den Spell auf diese Specs beschraenken; `cooldown` steht nur, wenn er aus den Client-Tabellen (DB2 `SpellCooldowns`/`SpellCategories`/`SpellCategory`, Build 12.1.5.70961 per wago.tools-CSV) belegt ist, sonst `nil`; Zahlen aus Fremd-Addons oder Fremd-Datenbanken sind verboten. Die Eintraege mit `probe = true` sind die frueher in `SpellManifest.defensiveProbe` gefuehrte Liste der Aura-Container-Probe (Regel 239), die sie unveraendert in gleicher Reihenfolge liest. `tools/check_db2.lua` prueft jede Cast- und Aura-ID, die Spec-Zuordnung und, wenn die drei Cooldown-Tabellen vorliegen (der Patch-Waechter laedt sie), jeden `cooldown` gegen DB2 (`ChargeRecoveryTime` der `ChargeCategory`, sonst das groessere von `RecoveryTime` und `CategoryRecoveryTime`, `DifficultyID` 0); `ApiHealth` prueft die IDs im Client und die neuen APIs (`C_Spell.GetSpellCharges`, `C_Spell.GetSpellCooldownDuration`, `C_SpellBook.IsSpellKnown` mit Rueckfall `IsPlayerSpell`). Eigener Stand: `game/isiLive_defensive_tracker.lua` verfolgt nur Manifest-Spells der eigenen Klasse, die der Client als bekannt meldet, und liest Cooldown (`C_Spell.GetSpellCooldown`, ohne diese API das Duration-Objekt von `C_Spell.GetSpellCooldownDuration`), Aufladungen (`C_Spell.GetSpellCharges`) und den eigenen laufenden Buff (`C_UnitAuras.GetPlayerAuraBySpellID`, nur mit Quelle Spieler oder Begleiter); meldet `C_Secrets.ShouldSpellCooldownBeSecret` den Cooldown als geheim oder ist ein benoetigtes Feld maskiert, bleibt nur der Zustand aus den `NeverSecret`-Feldern, ohne diese Felder faellt der Spell weg (kein Schaetzen, kein Altwert), ein maskierter Buff nimmt nur den Zustand "aktiv" weg. Eigene Casts (`UNIT_SPELLCAST_SUCCEEDED` player/pet, Geheimpruefung zuerst) loesen nach 0,2 Sekunden ein Nachlesen aus; die Events kommen ueber den Ereignisstrom des Kick-Trackers (keine eigene Registrierung, Regel 258). Sync: `DEF:<sid>,<st>,<rem>[,<ch>][;...]` oder `DEF:-`, `st` 0 = Cooldown, 1 = bereit, 2 = aktiv, `rem` ganze Sekunden bis bereit (aufgerundet, 0 bis 3600; bei Aufladungen bis zur naechsten), `ch` verfuegbare Aufladungen 0 bis 9 nur bei mehr als einer Aufladung, hoechstens 8 Eintraege numerisch sortiert, hoechstens 140 Byte, nur Cast-IDs des Manifests; der Empfaenger verwirft eine fehlerhafte, unsortierte, doppelte, zu lange oder fremde Nachricht als Ganzes und ignoriert das eigene Echo. `Sync.SendDef` sendet bei geaendertem Stand (Spell, Zustand, Aufladungen; die Restsekunden allein sind keine Aenderung) hoechstens einmal pro Sekunde, sonst alle 15 Sekunden als Heartbeat, mit Prioritaet `NORMAL`; waehrend `C_ChatInfo.InChatMessagingLockdown` sendet es nichts, der erste Send danach ist erzwungen. Der Stand geht auch mit dem eigenen Kick-Stand bei `PLAYER_ENTERING_WORLD` und im HELLO-/REQSYNC-Fan-out raus. Store: `logic/isiLive_defensive_store.lua` (`DefensiveStore`) haelt nur den eigenen Stand (`SetOwn`) und empfangene Sync-Staende (`SetPeer`, nur mit dem Hauptschalter, im Profil `KEY` und ausserhalb eines Raids); `GetForPlayer(playerKey, now)` liefert `source` (`own`, `sync`, `none`), `frozenAt`, `ageSeconds` und die Eintraege (`spellID`, `kind`, `state`, `remain`, `charges`, sortiert external vor raid vor personal, dann Spell-ID) und zaehlt `remain` lokal ab Empfang herunter (abgelaufen = bereit). Bei eigener Chat-Sperre friert der Store die Sync-Staende ein (kein Countdown, Alter laeuft weiter sichtbar), bei ihrem Ende taut er auf und isiLive sendet ein `REQSYNC`; ausserhalb des Einfrierens laeuft jeder Stand nach 60 Sekunden ohne Nachricht ab und gilt als `none`. Im Raid antwortet der Store fuer jeden `none` (Regel 11), ausserhalb des Profils `KEY` oder mit ausgeschaltetem Feature stoppt der 1-Sekunden-Takt und der Store wird geleert (Regel 109); `Sync.ClearKnownUsers` leert die Sync-Staende. Settings: ein Hauptschalter `defensiveTrackerEnabled` fuer Spalte, Sync und Schaetzung, Pattern B mit Schema-Default `false` (Benutzerentscheidung 2026-11-22; ersetzt die Einzelschalter fuer Sync und Schaetzung).
- Erforderliche Tests:
  - Defensive manifest covers every class with a personal defensive and only manifest spec IDs
  - Defensive manifest keeps the former probe aura list for the aura container probe
  - Game data check verifies defensive cooldowns and specs against DB2
  - Defensive codec encodes sorted entries and drops an unusable one as a whole
  - Defensive tracker switched off: nothing is tracked, stored or sent
  - Defensives column switches on once for legacy users, then the choice holds
  - Defensive sync follows the main switch
  - Run focus hides the defensives column but the DEF sync keeps running
  - Defensive sync carries the own state from sender to receiver through the real wire bytes
  - Defensive receiver drops broken, oversized and foreign payloads as a whole
  - Defensive sync sends nothing in the chat lockdown and forces the first send after it
  - Defensive store freezes peers in the own lockdown, shows their age and thaws with a REQSYNC
  - Defensive peer records expire 60 s without a heartbeat
  - Defensive tracker stays off in a raid and drops what it held
  - Defensive tracker runs only in the KEY profile
  - Defensive tracker reads cooldown, charges and the own buff from the live client
  - Defensive tracker leaves a spell out when the client masks its cooldown
  - Defensive tracker keeps ready and cooldown of a masked cooldown from the NeverSecret fields
  - Defensive sync never replaces a good state with a masked, empty or partial one
  - Defensive cell draws a masked own cooldown through the duration object
  - Defensive tracker falls back to the duration object and fails closed on an unreadable one
  - Defensive tracker reads empty charges as cooldown and drops states without a known remain
  - Defensive tracker fails closed when the client cannot answer class, spellbook or secrecy

### RULE-DEFENSIV-SCHAETZUNG
- Regelnummer: 268
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-21 (Vorhaben V1, Stufe 2, Freigabe nach Mockup, Markierung Variante A "~"). Isolierte Ausnahme von den Regeln 23/24 (No-Guess-Vertrag, heute Regel 54), ausschliesslich fuer die Anzeige: `game/isiLive_defensive_sensors.lua` (`DefensiveSensors`) schaetzt Defensives von Mitspielern, fuer die der Store (Regel 267) keinen laufenden Sync-Stand hat. Gate: `defensiveTrackerEnabled` (Pattern B, Schema-Default `false`), Profil `KEY`, nie im Raid (Regel 11), nur `party1` bis `party4`. Auswahl je Mitspieler: hoechstens fuenf Manifest-Spells (`LIMITS.slotsPerUnit`, so viele wie die Zelle zeigt; Benutzerentscheidung 2026-11-23, vorher zwei) mit belegtem `cooldown` aus `data/isiLive_defensives.lua`, gefiltert nach Klasse (`UnitClass`) und inspizierter Spec (`GetInspectSpecialization`; ohne lesbare Spec nur Spells ohne `specs`), Reihenfolge external vor raid vor personal, dann Manifest-Reihenfolge; ein Mitspieler mit maskiertem Namen behaelt seine bisherige Zuordnung. Korrektur 2026-11-22 (Benutzerfreigabe des Konzepts, Stufe 2): persoenliche Spells beobachtet je ein unsichtbarer Sensor-Container (`CreateFrame("AuraContainer", ..., "CustomAuraContainerTemplate")`, Gruppe `HELPFUL` mit `candidateFilters.includeSpellIDs` = Manifest-Aura, ein Element 60000 px breit, Alpha 0, 16 px links vom Bildschirm) auf dem Zaubernden, Externals und Gruppen-Cooldowns je einer auf allen fuenf moeglichen Zielen (`player`, `party1` bis `party4`), und nur solange genau ein Gruppenmitglied den Spell haben kann (Sync- bzw. eigene Liste, sonst Klasse und Spec; unbekannt zaehlt als moeglich); bei mehreren zeigt der Slot "?" ohne Sensor. Mitspieler mit Sync-Stand werden mit ihrer Sync-Liste geschaetzt; solange der Sync laeuft, setzt sein lesbarer Cooldown den Zeitwert, bei Chat-Sperre (ab Keystart) uebernimmt die Schaetzung. Budget 100 Container (Benutzerentscheidung 2026-11-23, vorher 56): `Blizzard_CustomAuraContainer.lua` kennt keine Grenze fuer die Zahl der Container, nur `maxFrameCount` je Container; schlimmster Fall 4 Mitspieler x (3 Gruppen-Spells x 5 Ziele + 2 persoenliche) = 68 Sensoren plus 5 Zeilen x 5 Zellen-Slots = 93. Reicht das Budget fuer einen Spell nicht, zeigt nur dieser Slot "?" (`untracked`, Tooltip "nicht verfolgt"); die Schaetzung bleibt fuer alle anderen an und es entsteht kein Einrichtungsfehler. Erzeugen, `AddAuraGroup` und `SetAuraGroupCandidateFilters` laufen nur ausserhalb des Kampfs (`InCombatLockdown`, unlesbar gilt als Kampf); im Kampf schaltet ein geaenderter Mitspieler nur ab (`SetEnabled(false)`, `Hide`, beide im Kampf erlaubt laut Probe P3). Lesen im 0,5-s-Takt mit `IsMouseOver(100000, -100000, 0, 0)` (Antwort im Key secret), nur bei lesbarem Cursor innerhalb des Bildschirms (Probe P5); sonst bleibt der Zustand (ein Buff, der nur waehrend eines Cursors ausserhalb des Spielfensters lief, wird verpasst). Zeit: `C_CurveUtil.EvaluateColorValueFromBoolean` arbeitet mit Farbwerten und rundet auf 1/255 (API-Doku und Client-Recherche, nicht ingame gemessen). Je Spell ein Byte: Buff-Start in Stufen von `ceil(cooldown / 125)` Sekunden ab Fensterbeginn, 0 = kein Einsatz; zwei um 127 Stufen versetzte Fenster werden beide beschrieben, angezeigt wird das aeltere. Die steigende Flanke auf irgendeinem Ziel waehlt den in Klartext berechneten Code dieses Takts; Lua vergleicht, rechnet oder prueft keinen Sensorwert (Regel 181). Anzeige: `StatusBar:SetMinMaxValues` mit Klartext-Grenzen, `SetValue` mit dem secret Byte, auf eine Stufe genau; im Slot steht die Fuellung, die Sekunden (Stufe 3) sind ein auf die Symbolflaeche beschnittener Streifen vorbereiteter Zahlen (graublau, Umrissschrift `GameFontHighlightSmallOutline`) an der Kante einer zweiten StatusBar mit demselben Byte, Lua kennt die Zahl nicht (Darstellung ingame ungeprueft). Seit 2026-11-23 (Benutzerentscheidung) ohne "~": die graublaue Farbe und der Tooltip kennzeichnen die Schaetzung. Talente (Stufe 3): `game/isiLive_defensive_talents.lua` liest beim `INSPECT_READY` der vorhandenen Inspect-Queue die Trait-Daten (`INSPECT_TRAIT_CONFIG_ID`, kein eigener Inspect); ein nicht gewaehltes Talent (`talent = true` im Manifest, aus DB2 `TraitDefinition`) entfaellt und zaehlt nicht als moeglicher Zaubernder, ein unlesbares zeigt "?" ohne Sensor. Grenzen: Cooldown-Verkuerzungen und Zusatz-Ladungen unsichtbar, ein erneut betretener Zonen-Buff startet die Schaetzung neu. Laeuft der Buff, zeigt der sichtbare Container ihn wie Blizzard: Aura-Icon, Blizzard-Restdauer (`SetDurationText`, mittig auf dem Icon) und kuehler blauer Rahmen (`media/defensive_border`, ADD) mit Alpha-Puls 0,55 bis 1,0, 1,2 s BOUNCE, den Blizzard beim Zeigen spielt (`AddAuraShownAnimation`). Die Schaetzung geht nie in isiLive-Logik, Ansagen, Sortierung, Sync oder Store; der Tooltip nennt fuer geschaetzte Spells nur "geschaetzt, siehe Symbol" und fuer nicht gemessene Spells "nicht verfolgt". Fail-closed: fehlt `CreateFrame`, `GetCursorPosition`, `C_CurveUtil.EvaluateColorValueFromBoolean`, `C_XMLUtil.GetTemplateInfo` oder das Template, kennt der Client Secret Capabilities (`hasallsecretcaps`, ab WoW 12.2.0; Benutzerentscheidung vom 2026-12-24, siehe `docs/PATCH_12_2_0.md`), oder verweigert der Client einen Container-Schritt (Erzeugen, Gruppe, Einheit, Filter), bleibt die Schaetzung fuer die Sitzung aus (ein erschoepftes Budget zaehlt nicht dazu, siehe oben); `ApiHealth` fuehrt diese APIs unter "Defensive estimate", prueft das Template per Probe und haengt eine verweigerte Einrichtung als Zeile `ERROR AuraContainer setup - Defensive estimate (<Schritt>)` und die Sperre durch Secret Capabilities als Zeile `ERROR Secret capabilities - Defensive estimate` an den Selbsttest (Regel 251). Abbau bei Raid, Profilwechsel, ausgeschaltetem Schalter und Gruppenwechsel (`GROUP_ROSTER_UPDATE` ueber den Ereignisstrom des Kick-Trackers, keine eigene Registrierung, Regel 258).
- Erforderliche Tests:
  - Defensive estimate builds sensors only out of combat, within the budget and by the synced list
  - Defensive estimate stays off by default, without the client template and in a raid
  - Defensive estimate passes secret sensor answers through the curve into the bar
  - Defensive estimate counts the manifest cooldown down from the detected buff start
  - Defensive estimate credits an external on any member to its one possible caster
  - Defensive estimate says unclear with two possible casters of an external
  - Defensive estimate carries the shared state of an isiLive user into the key
  - Defensive estimate starts a shared spell with a free charge as ready
  - Defensive estimate stays within a step through the window changes of a long key
  - Defensive estimate keeps running when the container budget runs out
  - Defensive manifest fits the five cell slots and the container budget
  - Defensive estimate shows a question mark for a talent it cannot read
  - Defensive estimate leaves out a talent the inspect shows as not taken
  - Defensive estimate moves the number column only with plain steps
  - Defensive talents read the taken manifest talents and keep nothing unreadable
  - Defensive estimate switches off and reports a refused container setup in the selftest
  - Defensive estimate stays off on a client with secret capabilities and names it in the selftest
  - Defensives settings default on (Pattern C) and re-apply the runtime on every switch
  - ApiHealth reports a clean client with every Blizzard API present

### RULE-DEFENSIV-ANZEIGE
- Regelnummer: 269
- Status: aktiv
- Zusammenfassung: Benutzerentscheidung vom 2026-11-21 (Vorhaben V1, Stufe 2, Freigabe nach Mockup: Def ersetzt DPS nur im laufenden Key, RIO 84 auf 54 px ohne "(+N)", Def-Zelle 70 px mit 2 Symbolen, Kick unveraendert, Run-Fokus bleibt wie er ist). Geaendert 2026-11-23 (Benutzerentscheidung nach Ansicht der Demo C14): die Zahlen stehen auf dem Symbol, bis zu fuenf Symbole, Def-Zelle 78 px, RIO 46 px. `ui/isiLive_roster_defensive_cell.lua` (`RosterDefensiveCell`) zeichnet die Zelle aus dem Roster-Render (`ui/isiLive_roster_panel_render.lua`): aktiv nur mit `defensiveTrackerEnabled` (Pattern B), laufendem Key (`RuntimeMode.IsActiveChallenge`), ausserhalb eines Raids und wenn die DPS-Spalte sichtbar ist (nicht in den kompakten Layouts V und H). Dann ersetzt eine 78-px-Zelle (fuenf Slots zu 14 px, je nur das Icon, Abstand 2; Ende 2 px vor der Kick-Spalte) die DPS-Spalte, die Kopfzeile zeigt `COL_DEF`, die RIO-Spalte schrumpft auf 46 px und verliert den "(+N)"-Vorsatz des letzten Runs; Kick bleibt unveraendert. Ausserhalb des Keys, mit ausgeschaltetem Schalter und in den kompakten Layouts bleiben DPS und RIO (84 px) wie bisher. Die Zelle ist ein Kind des Hauptfensters; der Run-Fokus (Regel 248) versteckt sie mit den uebrigen Zellen, ohne geaendert zu werden. Inhalt je Zeile: der eigene Stand oder der Sync-Stand aus `DefensiveStore` (Regel 267, die ersten fuenf Eintraege, external vor raid vor personal), ab der Chat-Sperre und fuer alle uebrigen die geschaetzten Slots (Regel 268, "?" bei mehreren moeglichen Zaubernden, unbekanntem Talent oder ohne freien Container), sonst der eingefrorene Stand, sonst leer; die Symbole stehen rechtsbuendig. Alle Zahlen und das "?" stehen mittig auf dem Symbol (Umrissschrift `GameFontHighlightSmallOutline`, eine Ebene ueber der Fuellung), auch Blizzards Countdown der eigenen Zelle und die Restdauer des laufenden Buffs; fehlt das Schriftobjekt nach einem Patch, nimmt die Zelle `GameFontHighlightSmall` und der Selbsttest (Regel 251) meldet `MISSING GameFontHighlightSmallOutline - Defensives`. Wartbarkeit: Zellbreite (`MAX_SLOTS`) und Sensor-Slots (`LIMITS.slotsPerUnit`) muessen gleich sein, und das Manifest darf je Spec nicht mehr Defensives und nicht mehr Container im schlimmsten Fall haben, als Zelle und Budget fassen; beides prueft ein Test statt einer Handrechnung. Zustaende: bereit hell ohne Text; Abklingzeit exakt (eigen oder Sync) graues Icon mit weissen Sekunden, ab 100 Sekunden als "Xm" (aufgerundet); aktiv (eigen oder Sync) kuehler blauer Rahmen mit Alpha-Puls 0,55 bis 1,0, 1,2 s BOUNCE, ADD, kein Gold, mit Sekunden in Blau; Sync eingefroren (`DefensiveStore.IsFrozen`, eigene Chat-Sperre) gedimmt mit kleinem Uhr-Symbol (`media/defensive_clock`) in der Icon-Ecke statt Sekunden; geschaetzt graublaue Sekunden (Regel 268). Der Factory-Takt (1 s) malt sichtbare Zellen aus Store und Sensoren neu; wechselt die Phase (Keystart, Keyende, Schalter), loest er einen vollstaendigen Roster-Render aus. Der Zeilen-Tooltip (`ui/isiLive_roster_tooltip.lua`) haengt waehrend der aktiven Zelle einen Block "Defensive / Externals" an: je Defensive Icon, Name aus `C_Spell.GetSpellName` (Client-Sprache), Art (External, Gruppe, persoenlich) und Status (bereit, CD m:ss, aktiv noch m:ss, Aufladungen), danach die Quelle (eigener Client; isiLive-Sync "vor m:ss", eingefroren mit Zusatz; geschaetzt); fuer Nicht-Nutzer alle zu Klasse und Spec passenden Manifest-Defensives, geschaetzte mit "geschaetzt, siehe Symbol", die uebrigen mit "nicht verfolgt"; eine secret Restzeit erscheint nie als Zahl. Einstellungen: im Abschnitt Anzeige nach den Aggro-Optionen der eine Schalter `defensiveTrackerEnabled` (Pattern B), ueber die Settings-Suche auffindbar (defensive, external, cooldown, sync, estimate), vom Anzeige-Reset auf `false` gesetzt; jeder Schalter ruft `DefensiveRuntime.ApplySettings` (`ctx.RefreshDefensiveTracker`, ein Durchlauf, Roster-Render). Texte in allen fuenf UI-Sprachen. Uhr-Symbol und Rahmen erzeugt `tools/generate_utility_markers.py`. Das wowsim-Szenario `defensives_key` zeigt die Zelle als Regression (Regel 263).
- Praezisierung (2026-11-22, Regel 270): Solange die Demo-Quelle der Tablet-Aktion C14 gesetzt ist, ist die Zelle auch ohne `defensiveTrackerEnabled` und ohne laufenden Key aktiv und liest ausschliesslich diese Quelle, nie `DefensiveStore` oder die Sensoren.
- Aenderung (2026-12-04, Benutzerentscheidung): `defensiveTrackerEnabled` ist Standard an (Schema-Default `true`, Lesestellen Pattern A `~= false`; einmalige Umstellung aller Nutzer auf an ueber `defensiveTrackerDefaultOnMigrated` in `MigrateDBSettings`, weil der Schema-Durchlauf seit 0.9.551 bei jedem Nutzer `false` gespeichert hatte; danach gilt die Wahl des Spielers). Zwei Schalter-Sichten in `DefensiveStore`: `IsFeatureEnabled` (Einstellung; eigener Tracker, Store und `DEF`-Sync) und `IsDisplayEnabled` (Einstellung und `runFocusEnabled` aus; Zelle und Schaetzung). Solange der Run-Fokus an ist (er blendet das Roster im Key aus), sind Zelle und Sensoren aus, eigener Stand und `DEF`-Sync laufen weiter, damit isiLive-Mitspieler die Werte behalten. Die Checkbox behaelt die gespeicherte Wahl, bleibt bedienbar (sie schaltet weiter den Sync) und ihre Beschreibung nennt dann den Grund (`SETTINGS_DEFENSIVE_TRACKER_RUN_FOCUS`). Beide Run-Fokus-Schalter (Einstellung und Titelleiste) wenden die Defensiv-Laufzeit sofort neu an (`SettingsDefensives.OnRunFocusChanged`).
- Aenderung (2026-12-22, Benutzerauftrag): Jeder geschaetzte Slot traegt oben links dauerhaft ein kleines helles Quadrat mit dunklem Rand, auch wenn er "bereit" zeigt; bisher sah ein geschaetztes Bereit aus wie ein exaktes. `?`-Slots und exakte Slots tragen es nicht. Der Zeilen-Tooltip nennt das Zeichen (`DEF_SOURCE_ESTIMATED`).
- Erforderliche Tests:
  - Defensive estimate counts the manifest cooldown down from the detected buff start
  - Defensive estimate shows a question mark for a talent it cannot read
  - Defensives cell replaces the DPS column only in a running key (Modern)
  - Defensives cell replaces the DPS column only in a running key (Classic)
  - Defensives cell stays away with the tracker off
  - Defensives cell shows own, sync and frozen sync states with the clock glyph
  - Defensives cell shows up to five icons right-aligned with the numbers on the icons
  - ApiHealth reports a missing defensive icon font as MISSING
  - Defensives tooltip lists every defensive with kind, state and the source age
  - Settings panel shows the one defensives switch, Pattern A, and applies the runtime
  - Run focus hides the defensives column and the settings say why
  - Defensives texts exist in all five languages

### RULE-DEFENSIV-DEMO
- Regelnummer: 270
- Status: aktiv
- Zusammenfassung: Benutzerauftrag vom 2026-11-22. Die Simulations-Tablet-Aktion C14 (`SIM_ACTION_C14_TITLE`, Reiter `Im Key`, Umschalter) zeigt die Defensiv-Anzeige aus Regel 269 ohne Key und Gruppe. Laeuft keine Demo, startet sie diese ueber `ToggleDemoMode` (deren Stopp-, Pause- und Kampfsperre sowie Leerlauf-Ende gelten; ohne Demo zeigt sie nichts), setzt den Demo-Zustand des laufenden Keys (wie C1), klappt eine Run-Fokus-Vorschau aus, blendet die Demo-Karten und den Portal-Navigator aus (sie liegen ueber dem Fenster; A1 und C3 zeigen sie wieder) und setzt die Demo-Quelle `RosterDefensiveCell.SetDemoProvider`. Dann ersetzt Def die DPS-Spalte und RIO ist 46 px breit, unabhaengig von `defensiveTrackerEnabled`, `defensiveSyncEnabled` und `defensiveEstimateEnabled`, nie im Raid. Es wird kein Key-Zustand und kein Event gefaelscht (`RuntimeMode.IsActiveChallenge` bleibt echt). Die Quelle fuellt die vier aktiven Zeilen des Dummy-Rosters (die Ghost-Zeile bleibt leer) mit Manifest-Spells: der Spieler die seiner Client-Spec, die Dummys alle ihrer Klasse ohne Spec-Filter (bis fuenf, damit die Vorschau eine volle Zelle zeigt; die Dummy-Specs haben hoechstens drei): Spieler eigener Stand (bereit und CD in Sekunden; mit nur einem Defensive 12 s CD im Wechsel mit 8 s bereit), ein isiLive-Dummy mit zwei Defensives Sync mit Alter (aktiv mit Restdauer und CD als "Xm"), der Dummy ohne isiLive, sonst ein uebriger Dummy, geschaetzt (graublaue Sekunden und Fuellung aus normalen Lua-Werten, kein Sensor, kein Secret), der verbleibende Sync eingefroren (gedimmt, Uhr, Alter laeuft). Ein eigener 1-s-Takt laesst Countdown und Fuellung sichtbar ablaufen und wiederholen. Icons kommen aus `C_Spell.GetSpellTexture` der Manifest-IDs; der Zeilen-Tooltip nennt je Zeile Defensives und Quelle aus derselben Demo-Quelle. Die Aktion schreibt keine Einstellung (nur der Demo-Start selbst nutzt seinen bestehenden, reloadfesten Snapshot), schreibt weder `DefensiveStore` noch Sync-Daten und sendet nichts. Sie endet mit erneutem C14, C5, F3, jedem Demo-Ende (Umschalter, Schliessen, Kampfbeginn, Dungeon-Eintritt oder -Austritt, fuenf Minuten ohne Eingabe, Queue) und `CHALLENGE_MODE_START`, raeumt Quelle und Takt ab und rendert DPS und RIO wieder wie zuvor; sie lebt nur im Speicher, ein Reload hinterlaesst nichts. Damit die Demo diese Bedingungen traegt: Sie oeffnet das Hauptfenster nach dem Testmodus-Zustand und vor dem Dummy-Roster (der Show-Callback baut solo das echte Roster; in einer Gruppe haelt das Event-Gate das nachgespielte `GROUP_ROSTER_UPDATE` zurueck), und das Event-Gate laesst im Testmodus `PLAYER_ENTERING_WORLD` genau dann durch (`shouldAllowInTestMode`), wenn der Spieler nicht im Kampf ist und in einer Party-Instanz ist oder beim zuletzt verarbeiteten Welt-Eintritt in einer war (Austritt, `WasInPartyInstance`): der regulaere Handler beendet dort zuerst die Demo und laeuft dann vollstaendig mit den echten Daten (Sync-Snapshots, Hinweise, Merker des Ein- oder Austritts). Bei Ladebildschirmen innerhalb der offenen Welt und im Kampf bleibt das Event im Testmodus zurueckgehalten, damit der Handler nie auf dem Dummy-Roster laeuft.
- Ersetzte Festlegung (2026-11-22): "und ihr eigener Watcher-Frame beendet sie bei `PLAYER_ENTERING_WORLD` in einer Party-Instanz, weil das Haupt-Event-Gate dieses Event im Testmodus zurueckhaelt." Ersetzt durch die Benutzerentscheidung vom 2026-11-22 (Event-Gate anpassen): mit dem Watcher endete die Demo, der Eintritts-Handler lief fuer diesen Eintritt aber nicht.
- Erforderliche Tests:
  - Simulation tablet C14 shows every defensives state of a running key without a key or group
  - Defensives demo counts down and fills the estimate with plain values
  - Defensives demo tooltip names own, sync age, frozen and estimated sources
  - Defensives demo shows all states for every class and spec of the player
  - Defensives demo writes no setting and sends nothing, whatever the three switches say
  - Defensives demo click sends no addon message
  - Defensives demo leaves the real store and sync state untouched
  - Defensives demo ends with every demo end and gives the DPS column back
  - Simulation tablet C14 starts the demo itself and respects its gates
  - Defensives demo works from a hidden main window, solo and in a group
  - Demo ends on a dungeon entry through the real world-entry event
  - Dungeon entry from the demo runs the whole world-entry handler
  - Demo lets no world entry through in the open world or in combat
  - Leaving a dungeon ends the demo and the next entry counts as new
  - PLAYER_ENTERING_WORLD forces the demo off on a dungeon entry or exit only
  - Defensives demo leaves nothing behind after a reload
  - Defensives demo tablet texts exist in all five languages

### RULE-DEMO-RUHIGER-START-UND-REITER
- Regelnummer: 271
- Status: aktiv
- Zusammenfassung: Benutzerauftrag vom 2026-12-01 (Demo aufraeumen, neu sortieren, kein automatisches Abspielen beim Start, alles weiter testbar). (1) Ruhiger Start: `/isilive testall`, Strg+Alt+F9 und jeder andere Einstieg in die Demo zeigen nur das Fenster mit Dummy-Gruppe, die Demo-Daten von Timer, Combat-CDs und Killtracker sowie das Simulations-Tablet. `StartDemoFeaturePreview` schaltet nur die Demo-Settings ueber den Snapshot scharf (Death-Alert, PI-Text, Nameplate-Kraefte, Zeitstreifen, Reset-Button-Setting ...), damit jede Tablett-Aktion sofort wirkt; es erscheint keine Karte, kein Navigator, keine Warnung, kein Leitungs-Hinweis, keine Stats-Box, kein Readycheck-, Share-Keys-, Reset- oder Griff-Zustand und es spielt kein Sound. `Komplette Vorschau` (B1, `FactoryDemo.ApplyFullPreview`) zeigt weiterhin alles gesammelt; die Stats-Box-Settings setzt erst ihre Aktion. (2) Reiter: `DEMO_TABLET_SECTIONS` in `factory/isiLive_factory_demo.lua` legt als einzige Stelle Reiter und Reihenfolge fest -- `group`, `prekey`, `inkey`, `keyend`, `alerts`, `ui` -- und eine dort fehlende Aktion landet am Ende von `ui`, damit nichts verschwindet. Jeder Reiter zeigt eine Beschreibungszeile; der aktive Reiter traegt eine blaue Unterkante (UI-Highlight-Stil). (3) Buttons zeigen nur ihren Titel; Aktionscode und Status stehen im Tooltip, der farbige Rand bleibt. (4) Der gesperrte Platzhalter A0 und die separaten Leeren-Buttons B4, D2 und C11 entfallen: B2, B3, D1 und C7-C10 sind Umschalter, ein zweiter Klick beendet die eigene Vorschau. `Alles zuruecksetzen` (F3) raeumt weiterhin alles ab. (5) Benutzerauftrag vom 2026-12-01: Der siebte Reiter `lang` bietet je einen Button pro Sprache aus `Languages.SETTINGS_SUPPORTED` (L1..) und pro Schrift aus `UICommon.GetFontChoices` (S1..); der Durchschalt-Button F7 entfaellt. Die aktuelle Wahl traegt `isActive` und wird blau markiert. Die Sprache laeuft ueber den echten `ctx.SetLanguage`; `IsiLiveDB.locale` steht vorher im Demo-Snapshot, Demo-Ende, F3 und ein Reload stellen sie wieder her, eine ungesetzte Sprache bleibt ungesetzt. Die Schrift bleibt eine reine Laufzeit-Vorschau (Regel 116).
- Erforderliche Tests:
  - Factory test mode populates timer, cooldown and kill-track demo data
  - TestMode toggle enters and exits test mode
  - Factory demo simulation tablet builds safe actions and runs preview hooks
  - Simulation tablet category tabs keep the control surface compact
  - Simulation tablet key end buttons show every banner and end it
  - Demo shows the instance reset button in the M+ layout and a demo click never resets
  - Demo shows the resize grip while the window stays locked and hides it on demo end
  - Simulation tablet toggles ready check and Share Keys previews with a second click
  - Simulation tablet language buttons switch the interface and the demo end restores the saved language
  - A demo language choice leaves an unset language unset
  - Simulation tablet font buttons preview each font without writing the saved font

### RULE-DEBUG-FENSTER
- Regelnummer: 272
- Status: aktiv
- Zusammenfassung: Benutzerauftrag vom 2026-12-05, nachdem eine Perf-Messung verloren ging, weil der `/reload` vor `/isilive perf stop` kam. `/isilive debug on` (auch `/il debug on`) oeffnet das Debug-Fenster `ui/isiLive_debug_window.lua` (`DebugWindow`), `debug off` schliesst es, `debug` ohne Zusatz schaltet um; die Themen `debug runtime|queue|errors|teleport|season|hearthstone` bleiben unveraendert. Das Fenster buendelt die Admin-Werkzeuge als Buttons, je Abschnitt mit einer Statuszeile: Perf-Messung (Start, Stop, Mark, Snapshot, Auto an/aus, Liste, Leeren; Start und Mark benennen den Eintrag nach der Ortszeit `MM-TT_hh:mm:ss`, Benutzerentscheidung vom 2026-12-05, Dungeon und Key stehen ohnehin im Eintrag; Status laufendes Fenster mit Laufzeit, Auto, Zahl der gespeicherten Eintraege), Laufzeit-Log (An/Aus, Stufe normal/deep, Letzte 20, Live, Leeren), Probe-Modus (An/Aus, Report), Queue-Debug (An/Aus, Letzte 20, Leeren), Fehler-Log (Anzeigen, Leeren, Bug-Report), Diagnose im Chat (Selftest, Season, Teleport, Ruhestein, DPS, BL, Bindings) und Testmodi (TTK, Run-Fokus, Nameplate, Simulation, Vorschau). Jeder Button fuehrt den bestehenden Slash-Befehl ueber den echten Dispatcher aus (`deps.run`), es gibt keinen zweiten Codepfad und die Chat-Rueckmeldung bleibt dieselbe; nur Auto an/aus ruft `PerfProbe.SetAutoEnabled`. Oben steht Version, Laufzeitmodus, Gruppengroesse und Kampf, darunter ein Hinweisbalken: solange ein Perf-Fenster laeuft (orange) "Messung 'x' laeuft seit m:ss: vor /reload oder Logout Stop druecken, sonst ist sie verloren", solange die Auto-Aufzeichnung laeuft "das Segment speichert erst beim Moduswechsel, vor /reload Snapshot druecken"; sonst (grau), dass Laufzeit-Log, Probe und Queue-Debug bei jedem Reload ausgehen. `Speichern + Reload` stoppt und speichert ein laufendes Perf-Fenster, sichert ein laufendes Auto-Segment als Snapshot und laedt dann neu (`C_UI.Reload`, sonst `ReloadUI`). `PerfProbe.GetStatus` liefert dafuer den Stand; der Startbefehl nennt im Chat ebenfalls, dass vor `/reload` oder Logout gestoppt werden muss. Das Fenster aktualisiert sich nur, solange es offen ist (1-s-Ticker, beim Schliessen beendet), ist verschiebbar, schliesst mit Esc und bleibt wie die uebrigen Admin-Werkzeuge nur fuer die Sitzung offen (kein gespeicherter Zustand). Texte deutsch als Admin-Werkzeug wie das TTK-Testpanel; der Hilfetext `HELP_DEBUG_WINDOW` steht in allen fuenf Sprachen in der Admin-Hilfe. Das wowsim-Szenario `debug_window` zeigt Warnung und Speichern als Regression.
- Erforderliche Tests:
  - Debug window opens with /isilive debug on and its perf buttons warn until Stop
  - Debug window Speichern + Reload stores the running window before it reloads
  - Debug window log button switches the runtime log through the command
  - Debug window debug off and bare debug close it and stop its refresh ticker
  - Debug window warns about a running auto segment
  - Commands bare debug without the debug window says so and prints the usage line

### RULE-LESBARE-TEXTFARBEN
- Regelnummer: 273
- Status: aktiv
- Zusammenfassung: Benutzerauftrag vom 2026-12-22. Klassen-, Item-Level- und Score-Textfarben des Rosters bekommen eine Mindesthelligkeit (relative Leuchtdichte 0,25): dunklere Farben (Todesritter-Rot, Selten-Blau, Episch-Lila) mischt `Roster.ReadableTextColor` mit Weiss, der Farbton bleibt erkennbar; hellere Farben bleiben exakt. Der Streifen links an der Zeile zeigt weiter die exakte Klassenfarbe (Regel 136). Hinter jeder Roster-Zeile liegt zusaetzlich eine schwache dunkle Flaeche (Schwarz, Alpha 0,28); sie bleibt bewusst schwach, damit die Hintergrund-Deckkraft des Nutzers wirksam bleibt.
- Erforderliche Tests:
  - Roster text colours keep a minimum brightness and the exact class accent
