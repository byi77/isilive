# Freigabe-Runbook

Dies ist der verbindliche Release-Ablauf fuer `isiLive` (Repository- und Tag-Praefix bleiben `isiLive_*`).

## 1) Version und Dokus aktualisieren

1. TOC-Version in `isiLive.toc` nur auf ausdrueckliches User-Kommando aktualisieren:
   - `## Version: x.y.z`
   - Wenn der optionale Git-Hook aktiv ist, werden die passenden dokumentierten Baselines und der Titelstring vor dem Commit automatisch aus der TOC-Version synchronisiert.
2. Einen neuen Eintrag oben in `CHANGELOG.md` anlegen.
   - Reine Versions- oder Testbaseline-Verwaltungszeilen wie TOC-/Doku-Bump oder Release-Gate-Szenario-Baseline werden nicht als Changelog-Bullets eingetragen; der Changelog beschreibt nur relevante Nutzer- oder Engineering-Aenderungen.
3. `README.md` fuer user-visible Verhaltens- oder Layoutaenderungen aktualisieren.
   - Der einleitende Satz des Aktuelle-Version-Absatzes (`Version \`x.y.z\` ist ...`) wird **nicht** automatisch synchronisiert und muss von Hand geschrieben werden. `tools/sync_release_baseline.ps1` aktualisiert nur das numerische Badge; wenn der Absatz noch die Vorversion beschreibt, bricht das Skript mit Exit-Code 1 und einer konkreten Anweisung ab, statt der neuen Version die alte Beschreibung unterzuschieben. Der bisherige Satz wandert dabei nach hinten in die Versionshistorie desselben Absatzes.
4. Wenn Season-Daten angefasst wurden, muessen die Dokus die aktive `ACTIVE_SEASON_ID` und den Vorbereitungsstand der naechsten Season explizit nennen (`README.md` und `CHANGELOG.md`).
5. Wenn Runtime-Flow oder UI-Verhalten geaendert wurden, `ARCHITECTURE.md` und `USECASES.md` aktualisieren; wenn kurze Engineering-Regeln oder Wartungserwartungen betroffen sind, auch `RULES.md` und `WARTUNG.md` synchronisieren.
6. Wenn UI-Labels geaendert wurden, pruefen, dass `README.md` und `ARCHITECTURE.md` die aktuellen Buttontexte verwenden.
7. Wenn lokalisierte Texte geaendert wurden, sicherstellen, dass neue produktive Texte mindestens enUS/deDE haben, vorbereitete weitere Locales bewusst englische Fallbacks oder nachbearbeitete Uebersetzungen tragen und externe Uebersetzungshelfer im `CHANGELOG.md` bedankt werden.
8. Bei neuen oder ersetzten Bibliotheken, Sounds oder Texturen
   `docs/ASSET_PROVENANCE.md` mit exakter Quelle, Urheber, Lizenz und
   Pruefstatus aktualisieren. Ungeklaerte Herkunft bleibt `unresolved` und darf
   nicht still als Eigenproduktion oder frei verwendbar bezeichnet werden.
9. Wenn Wartungs- oder Runbook-Erwartungen geaendert wurden, `WARTUNG.md` synchronisieren und die Packaging-Ignores in `.pkgmeta` abgestimmt halten.
   Das vollstaendige `CHANGELOG.md` bleibt aus dem CurseForge-Zip draussen; stattdessen wird der kurze Stub `CHANGELOG_RELEASE.md` verwendet.
10. `CHANGELOG_RELEASE.md` mit einer kurzen user-facing Zusammenfassung der aktuellen Version aktualisieren; der Stub ist die Release-Notiz im Paket und darf nicht nur bei der Versionsnummer stehen bleiben, wenn sichtbare Features geaendert wurden.
    Danach den Marker `<!-- highlights-reviewed-for: X.Y.Z -->` auf die neue Version setzen. Er haelt fest, fuer welche Version die Highlights zuletzt geschrieben wurden; der deterministische Test `Architecture release changelog highlights carry a current review marker` laesst hoechstens fuenf Patchversionen Abstand zur TOC-Version zu und verlangt bei jedem Minor- oder Major-Bump eine neue Durchsicht. Wenn ein Release nichts sichtbar veraendert hat, ist das Verschieben des Markers die vollstaendige Arbeit — die bewusste Entscheidung ist der Zweck. Der Marker steht als HTML-Kommentar und taucht im gerenderten CurseForge-Text nicht auf.
    Der Stub enthaelt drei bis fuenf Top-Level-Highlights (`- `-Zeilen); der deterministische Test `Architecture pkgmeta excludes the full CHANGELOG from release packaging and uses a short link stub` erzwingt diese Spanne (User-Entscheidung vom 2026-10-28, ersetzt die unbegrenzte Anzahl vom 2026-10-25).
11. Sprachregel fuer Dokus einhalten:
   - `README.md` und die Changelog-Dateien bleiben Englisch.
   - Alle anderen gepflegten Projektdokumente bleiben Deutsch.

## 2) Lokales Quality Gate

Vor dem Commit ausfuehren:

```powershell
stylua --check .
powershell -NoProfile -ExecutionPolicy Bypass -File tools/check.ps1
ISILIVE_MAX_FILE_LINES=3200 ISILIVE_MAX_FUNCTION_LINES=420 lua tools/lua_metrics_check.lua
lua tools/validate_rules_logic.lua
lua tools/validate_architecture_rules.lua
lua tools/validate_usecases.lua
```

Erwartung: Lint, Style, Metrics, Usecase- und Rule-Checks sind gruen.

Der bevorzugte vollstaendige lokale CI-Preflight ist:

```powershell
powershell -ExecutionPolicy Bypass -File tools\validate_ci_local.ps1
```

Der Wrapper fuehrt Style-, Lint-, Syntax-, Metrics-, Locale-, Secret-Value-, Sound-, API-, Simulator-Coverage-, Regel-, Usecase- und anschliessend die GitHub-identischen Coverage-Gates aus. Vor dem Coverage-Lauf entfernt er lokale Coverage-Artefakte, damit alte Treffer das Ergebnis nicht verfaelscht. Letzter voller lokaler CI-Stand vom 2026-08-04 bei TOC `0.9.369`: `Local CI preflight passed`, `2328 passed, 0 failed`, Coverage rund `92.5%` und keine Produktionsdatei unter `80.00%`. Bewusst ohne exakte Zeilenzahl -- siehe die Begruendung in `ARCHITECTURE.md`.

Die Wrapper `tools/check.ps1` und `tools/check.cmd` fuehren den statischen lokalen Preflight ueber den repo-lokalen `luacheck.cmd`-Shim aus und vermeiden so den Windows-App-Auswahldialog, der beim direkten Aufruf des LuaRocks-`luacheck`-Scripts auftaucht.

`tools/validate_release_trigger.ps1` prueft die Release- und Pre-Release-Triggerlogik lokal. Fuer einen Dry-Run ohne GitHub-API-Check `CHECK_TAG_EXISTS=false` setzen und die passenden `EVENT_NAME`- und `REF`-Variablen uebergeben.
Die GitHub-Workflows checken das Repository vor der Trigger-Pruefung aus, damit `tools/validate_release_trigger.ps1` und die lokalen Release-Checks im Workflow-Kontext auf die echten Dateien zugreifen koennen.

`tools/validate_rules_logic.lua` validiert aktive Vertraege aus `RULES_LOGIC.md` gegen deterministische Testnamen.
`tools/validate_architecture_rules.lua` validiert aktive Architekturvertraege aus `ARCHITECTURE_RULES.md` gegen deterministische Testnamen.
`tools/validate_usecases.lua` ist Pflicht fuer das Release-Gate, fuehrt beide Regelvalidatoren zuerst aus und validiert danach die aktuell registrierten Szenarien ueber `tools/usecase_scenarios.lua` (die aktuelle Anzahl wird bei jedem Lauf ausgegeben). Die Regelvalidatoren indizieren die entsprechenden deterministischen Tests.

Alle externen Actions in `.github/workflows/` werden auf vollstaendige Commit-SHAs gepinnt und behalten den Major-Tag als Kommentar. `.github/dependabot.yml` prueft diese `github-actions`-Pins woechentlich auf Updates. Der geplante MDT-Forces-Refresh darf fremde Dungeonquellen nur in der globalfreien, groessen- und instruktionsbegrenzten Generator-Sandbox verarbeiten und muss den exakten 40-stelligen MDT-Checkout-Commit im generierten Snapshot persistieren. Coverage-Reports mit einer LuaCov-Meldung ueber nicht lesbare Quelldateien gelten lokal und in GitHub als fehlgeschlagen.

Windows-Hinweis: Wenn Metrics mit fehlenden LuaRocks-Modulen (`lfs`, `luacheck.decoder`, `luacheck.parser`) scheitern, `LUA_PATH` und `LUA_CPATH` auf die LuaRocks-Pfade `share/lua/5.4` und `lib/lua/5.4` setzen, bevor der Metrics-Check laeuft. Lokal gelten dieselben Release-Schwellen wie in CI: `ISILIVE_MAX_FILE_LINES=3200` und `ISILIVE_MAX_FUNCTION_LINES=420`.

## 3) Commit und Push

```powershell
git add -A
git commit -m "Bump version to x.y.z"
git push origin main
```

## 4) Auf gruene Main-CI warten

Kein Release-Tag erstellen, solange der gepushte `main`-Commit in GitHub Actions noch pending oder rot ist.

Pflicht:

1. Den `Lua Check`-Run fuer genau den gepushten `main`-Commit oeffnen.
2. Warten, bis er gruen ist.
3. Erst dann mit Stable- oder Pre-Release-Tagging weitermachen.

Diese Reihenfolge ist nach dem archivierten versehentlichen `0.9.70`-Release-Paket verbindlich.

## 5) Release-Tag erstellen

Stable-Tag-Format fuer den `Release`-Workflow:

```powershell
git tag isiLive_release_X.Y.Z
git push origin isiLive_release_X.Y.Z
```

Derselbe Code wird nie doppelt geprueft (User-Entscheidung 2026-11-13): Der Pre-Push-Hook (`.githooks/pre-push`) ueberspringt die lokale CI fuer einen Tag, dessen Commit schon auf einem Remote-Branch liegt, fuer Refs, die der Remote schon auf diesem Commit hat, und fuer einen Tree, der das Gate schon bestanden hat (`<git-dir>/isilive-ci-passed`). Der `Release`-Workflow ueberspringt sein Quality Gate (Job `prior-ci`), wenn `Lua Check` fuer genau den getaggten Commit schon erfolgreich war; sonst laeuft das Gate wie bisher vor dem Veroeffentlichen. Innerhalb eines Gates (Pre-Push und `Lua Check`) laeuft die Usecase-Suite nur einmal: im Coverage-Lauf, der bei jedem roten Test fehlschlaegt.

Pre-Release-Tag-Formate fuer den Workflow `Pre-Release (Alpha/Beta)`:

```powershell
git tag isiLive_alpha_X.Y.Z
git push origin isiLive_alpha_X.Y.Z
git tag isiLive_beta_X.Y.Z
git push origin isiLive_beta_X.Y.Z
```

Beispiel:

```powershell
git tag isiLive_release_0.9.117
git push origin isiLive_release_0.9.117
```

Der manuelle `workflow_dispatch`-Pfad von `Pre-Release (Alpha/Beta)` reicht das
eingegebene `release_tag` als `ref` an `Lua Check` weiter. Das Quality Gate
checkt damit genau den Stand aus, der anschliessend paketiert wird, und nicht
den im Actions-UI gewaehlten Branch. Existiert der Tag nicht, faellt der
Checkout aus und der Trigger wird nicht ausgefuehrt.

## 6) GitHub Actions pruefen

Im Actions-Tab pruefen:

1. `Lua Check` als Quality Gate muss erfolgreich sein.
2. Der `Release`-Workflow darf nur fuer `isiLive_release_*` triggern.
3. `Pre-Release (Alpha/Beta)` darf nur fuer `isiLive_alpha_*` und `isiLive_beta_*` triggern.
4. Der Stable-`Release`-Workflow muss neben CurseForge auch den GitHub-Release-Asset-Upload fuer WowUp erfolgreich abschliessen.

## 7) CurseForge-Paket pruefen

Der Stable-`Release`-Workflow baut zuerst das gemeinsame Release-ZIP `isiLive-X.Y.Z.zip`, haengt es an das GitHub Release fuer WowUp und laedt dasselbe ZIP danach mit `CF_API_KEY` direkt ueber `https://wow.curseforge.com/api/projects/{id}/upload-file` auf CurseForge hoch. Die CurseForge-Metadata setzt `gameVersionNames` aus den kommagetrennten TOC-Interface-Versionen. Der fruehere Website-Auto-Packager-Trigger und der BigWigs-Packager werden fuer den Stable-Release nicht mehr verwendet, weil beide vor dem Upload an externen CurseForge-Web/API-Versionsabfragen scheitern koennen.

Nach erfolgreichem `Release` auf CurseForge pruefen:

1. Eine neue Datei fuer den Release-Tag ist vorhanden.
2. Die angezeigte Version entspricht der TOC-Version.
3. Changelog und Release Notes sehen korrekt aus.
4. Wenn der Release ein Fehler war, das CurseForge-Artefakt dort explizit archivieren oder entfernen; Git-Tag-Cleanup allein reicht nicht.

## 8) Einen versehentlichen Release zurueckrollen

Wenn ein Stable- oder Pre-Release-Tag zu frueh gepusht wurde:

1. Das erzeugte Paket auf CurseForge archivieren oder entfernen.
2. Den lokalen Git-Tag loeschen.
3. Den Remote-Git-Tag loeschen.
4. Das zugrunde liegende Problem auf `main` beheben.
5. Auf einen grünen `Lua Check` fuer den korrigierten `main`-Commit warten, bevor ein neuer Release-Tag erstellt wird.

Beispiel fuer das Loeschen eines Remote-Tags:

```powershell
git tag -d isiLive_release_X.Y.Z
git push origin :refs/tags/isiLive_release_X.Y.Z
```

## 9) Wago-Publish

- In diesem Repository ist kein automatischer Wago-Publish-Workflow konfiguriert.
- Auf Wago manuell veroeffentlichen oder aktualisieren, nachdem CurseForge/GitHub-Release bestaetigt ist.

## 10) WowUp-Hub-Publish

- WowUp wird ueber das GitHub Release bedient.
- Der Stable-`Release`-Workflow baut aus den getrackten Addon-Dateien ein ZIP und haengt es als `isiLive-X.Y.Z.zip` an das GitHub Release.
- Der Workflow prueft vor dem Upload, dass das ZIP am Root die Addon-Mappe `isiLive/` mit `isiLive/isiLive.toc` enthaelt. Diese Struktur ist fuer WowUp Hub erforderlich.
- Nach erfolgreichem Release in WowUp Hub pruefen, dass das neue GitHub-Release-Asset erkannt wird und die Version der TOC-Version entspricht.

## Hinweise

- Release-Tagging ist absichtlich vom normalen `main`-Push getrennt, damit CI noch sicher fehlschlagen kann, bevor CurseForge-Pakete gebaut werden.
- Ein TOC-/Doku-Bump auf `main` ist noch kein CurseForge-Release. CurseForge wird erst durch einen passenden Release- oder Pre-Release-Tag hochgeladen.
- CI schliesst `.luarocks/` bereits aus Lint- und Syntax-Checks aus.
- Packaging ignoriert Nicht-Nutzer-Dateien ueber `.pkgmeta` und die GitHub/WowUp-Zip-Ausschlussliste im Stable-`Release`-Workflow, einschliesslich `.github/`, `.claude/`, dem kompletten `docs/`-Ordner (mit Architektur-, Regel-, Usecase-, Wartungs-, Saison-, Asset-, Release- und Changelog-Dokumenten), den Root-Dateien `README.md`, `AGENTS.md`, `CLAUDE.md`, `TODO.md`, den Dev-only-Ordnern `tools/` und `testmodul/` sowie PNG-Screenshots und Mockup-Assets. Die CurseForge-Dateinotizen verwenden den kurzen Stub `CHANGELOG_RELEASE.md`, nicht das volle Repository-Changelog.
- Wenn VS-Code-Diagnostics veraltet wirken, ausfuehren:
  - `Developer: Reload Window`
  - `Lua: Restart Language Server`
