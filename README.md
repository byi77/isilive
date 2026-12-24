# isiLive

**The colorful Mythic+ command center for World of Warcraft.** isiLive turns group prep, LFG decisions, dungeon portals, enemy forces, cooldowns, death tracking, and key sharing into one compact window.

![WoW 12.1.7 Midnight Retail](https://img.shields.io/badge/WoW-12.1.7%20Midnight%20Retail-00A2FF?style=for-the-badge)
![isiLive 0.9.562](https://img.shields.io/badge/isiLive-0.9.562-1E90FF?style=for-the-badge)
![Mythic Plus command center](https://img.shields.io/badge/Mythic%2B-Command%20Center-22C55E?style=for-the-badge)
![No setup required](https://img.shields.io/badge/Setup-Automatic-F59E0B?style=for-the-badge)

![isiLive M+ roster, cooldowns, portals, and forces tools](https://raw.githubusercontent.com/byi77/isilive/main/isiLive_MPlus_ui.png)

**Built for:** Mythic+ players, premade groups, and LFG runs

Bloodlust lockout timers query Sated-class debuffs directly by spell ID, so
blocked aura-list access does not prevent countdowns or ready alerts.

Pace learning keeps small forces gains and never replaces a missing boss
checkpoint with a later forces value. TTK resumes after a reload during a
fight and when enabled mid-fight, stops during raid suppression, and keeps
its larger nameplate font across updates.

Audit round 4 updates: LFG bonus plus signs update when a search
result or your specialization changes. Augmentation recognition follows the
client's localized specialization name. Settings reflow their existing rows
and navigation when the addon language changes.
Sound cue labels and descriptions reserve space for their preview buttons
throughout settings reflow; the scrollbar follows wheel scrolling and section jumps.
The four DK VIP helpers now live in isiBlightfallTracker: Soul Reaper and
Putrefy button crosses, Riders of the Apocalypse horse-sound muting, and the
missing-ghoul reminder. Their isiLive implementations and saved settings are
retained but disabled; the settings show one line pointing to isiBlightfallTracker
instead of four greyed-out switches.

Demo exit preserves the preview during combat lockdown. Bloodlust aura scans
stop at the first confirmed empty slot, and mob tooltips skip Forces database
lookups for hovers without a verified Creature or Vehicle GUID.

Solo idle performance: the main window suspends inspection outside a group,
closed Settings ignore item-cache refresh work, and the disabled Stats Box
does not collect live stats. Visible Settings coalesce item-event bursts into
one Hearthstone-selector update.

The forces tracker cancels polling on raid entry and resumes on party return.
CD polling also resumes for visible active keys after raid return or reopening
the main window, and stops immediately when hidden. Deep sync byte dumps are
formatted only when their log output is consumed.

Version `0.9.562` is a patch release for WoW 12.1.7 with no visible changes: the addon lists only the current Retail patch (TOC interface `120107`), 12.1.5 is no longer listed. Version `0.9.561` is a readability release: the What's new card has a tile layout (feature icon beside the headline, one framed tile per point, a "Got it!" button), and the demo simulator has an action (F8) to preview it. The Kick column shows `?` instead of `-` when the state is unknown, estimated defensives carry a small corner square, dark class, item level and score colours are lighter and sit on a slightly darker row, the stats box settings are translated into all five languages, French and Turkish texts use their special characters, and one line replaces the four greyed-out Death Knight switches. Version `0.9.560` is a maintenance release with no visible changes for players: the TTK diagnostics are written only while the runtime log is on instead of in every fight, and `/isilive debug on` opens a debug window with all admin tools as buttons. Version `0.9.559` is a defensives release: the defensives column is on by default (still experimental, not yet verified in a real key); while a key runs it replaces DPS with up to five defensives and externals per player, a one-time card after login explains how to read it, and with run focus on the column is hidden while your defensives are still shared with isiLive users; the column also does less work per second. The demo now opens quietly with a tablet sorted into sections and buttons for every language and font. Version `0.9.558` is a font release: Roboto is a new optional interface font (Settings > Display > Font) with digits of even width so numbers line up; it covers all five languages, including Russian, where it now stays in place instead of switching to Arial Narrow. Version `0.9.557` is a maintenance release with no visible changes: isiLive switched from old game function names that Blizzard keeps only until the next expansion to the current ones (kick tracker, stats box, key sync, weapon oil check), and an LFG invite during a key or boss fight no longer risks an error from masked group names. Version `0.9.556` is a maintenance release with no visible changes: the checks now catch a patch that gives a specialization more defensives than the column can show, and the self test reports a missing icon font. Version `0.9.555` is a layout rework of the experimental defensives column: the numbers sit on the icons, so each player shows up to five defensives, estimated times are blue-grey instead of marked with `~`, and demo action C14 shows a full row (still off by default, not yet verified in a real key). Version `0.9.554` is a small fix: the one-time What's new card waits until no other notice, demo or key is running instead of replacing another hint. Version `0.9.553` is a rework of the experimental defensives column and a set of small fixes: in a key the game now draws your own cooldowns, the estimate for the others keeps time in 1 to 3 second steps, catches externals cast on group members and says `?` instead of guessing, and one switch controls it all (still off by default, tested offline only, not yet verified in a real key); the demo simulator tablet has its background back, and a one-time card announces the voice alerts. Version `0.9.552` is a kick statistics fix: a player no longer shows a 0 in the kick column or tooltip when a pet kick without a known owner makes that 0 unproven, and the known limits of the experimental defensives column are documented. Version `0.9.551` is a demo fix for dungeon borders: entering a dungeon from the demo runs the complete entry logic (sync, entry notices, window), and leaving a dungeon ends a demo that was started inside it, so the next entry counts as new again. Version `0.9.550` is about voice announcements: the English alerts now use the same calm male voice as the German ones, and lead transfer, group full, ready check complete, battle res used, Bloodlust, aggro and missed kick speak a short line instead of their effect (on by default, "Voice instead of effect" under each sound toggle; aggro and missed-kick sounds stay opt-in); it also adds an experimental defensives column that replaces DPS while a key runs (off by default and not working reliably inside keys yet, see "Defensives column"; demo action C14 previews it), fixes the kick column that showed `-` after a key, and lets the demo start correctly from a hidden window and end on dungeon entry. Version `0.9.531` translates the empty slots of the portal navigator for French, Russian and Turkish and runs every simulator scenario in the automatic checks. Version `0.9.530` removes the pace announce: since patch 12.0 the game blocks addon chat while a key runs, so a click on the time pace badge could never post its line; the badge itself stays. Group chat messages of isiLive are no longer attempted during that block. Version `0.9.529` is a maintenance release with no visible changes: the self test now also reports a new specialization the addon does not know yet, and interrupt data moved into one data file. Version `0.9.528` is a maintenance release with no visible changes: the automatic checks now run every season through a simulated launch day and render every layout of the portal navigator in all five languages. Version `0.9.527` is a maintenance release with no visible changes: a weekly check now warns ahead of every WoW patch when the addon needs a new interface number or when a game function it uses changes on the test realm. Version `0.9.526` fixes `/isilive selftest` and `/isilive errorlog`, which printed nothing or an empty log, extends the self test to interrupt spells and the keystone item, and lets the title band of the Modern design reach the top edge of the window. Version `0.9.525` is about patch day and season start: an event a patch removed no longer switches off the rest of isiLive, a season isiLive does not know yet no longer shows the previous season's portals, the mob percentages of a prepared season work from launch day, and after every client update isiLive checks itself once and tells you in chat only if something broke (active season `midnight_s2`, no next season prepared yet). Version `0.9.524` is an internal cleanup of the addon's wiring and sync code with no visible changes. Version `0.9.523` is an internal audit with no visible changes. Version `0.9.522` is about telling your group the pace: click the time pace badge on the killtracker bar and isiLive posts one short English line to the group chat, e.g. `KR +15 expected: INTIME - 1:12 spare. Go for it! (via isiLive M+Addon)`, also in combat; a what's new card after login introduces new features once. Version `0.9.521` is about bug reports and chat history: `/isilive report` (or Settings → Support) shows the report page address and the report text with character names already replaced, ready to copy, paste and send; Up / Down in the chat input step through the lines you sent, also after a reload; M0 and heroic groups of current-season dungeons get a target dungeon, the season break is shown calmly, and the addon is ready for patch 12.1.7. Version `0.9.520` is a run focus fix: the window now folds when the key countdown shows 5 instead of at its very end. Version `0.9.519` is about run focus options and a fixed M+ layout: run focus can fold up or down, can open the full window between pulls, and an hourglass title-bar button switches it on and off; the M+, H and V buttons are gone. Version `0.9.518` is about run focus: while a key runs, the M+ window can slide down to Battle Res, Bloodlust, the M+ timer and the killtracker when the key countdown shows 5 (off by default, under Behavior; test it with demo action C13). Version `0.9.517` is about an update notice: the chat tells you once per session when a group or guild member runs a newer isiLive (switchable under Display), and the instance reset button now also appears after a key the group walked out of. Version `0.9.516` is about the time pace badge, which now keeps moving during fights on every kill instead of standing still until the pull ends. Version `0.9.515` is about spec icons: it shows each roster member's specialization as an icon in the role badge style and widens the name column. Version `0.9.514` is about the admin probe mode, which now records everything the open in-game checks need and switches itself off after every reload or relog. Version `0.9.513` is about unified cards (one width, one close button for the whole card stack, an opaque background and fewer rows) and a demo mode that shows DEMOMODE in the title bar and ends by itself on dungeon entry or after five idle minutes. Version `0.9.512` is about a calmer time pace badge (the word only changes after a pull or boss kill, with a 60-second buffer) and a consumable check on dungeon entry (flask and weapon oil, with a warning 40 minutes before one ends). Version `0.9.511` is about isiLive in Blizzard's Edit Mode (position, scale and layout per Edit Mode layout), one shared card stack with fade animations, an optional aggro alert for non-tanks, live kick counts of the running key in the roster tooltip, a consumable check on ready checks, and fixes for the cut-off kick column and the roster refresh after a reload inside a key. Version `0.9.510` is a fix for the missing Hunter Bloodlust (BL) in the LFG group bonus and roster tooltip when the specialization is unknown. Version `0.9.509` is about a search box in the settings window, missed kicks in the roster tooltip after a key, and fixes for the finished-key bar, the key end banner language and the kick state after a reload. Version `0.9.508` is about a probe mode for diagnostics (`/isilive probe`) that writes in-game API checks into the runtime log. Version `0.9.507` is about kicks and DPS after a key: the kick column shows cast/landed kicks (e.g. `37/32`), the last-run DPS is read again once you are outside, and a late kick counts as missed. Version `0.9.506` is about an own settings window (found by Blizzard's settings search), a resize grip on the unlocked main window, and two optional helpers: an instance reset button for the leader after a key and a missed kick warning. Version `0.9.505` is about Plater compatibility: the enemy forces percentage sits next to the Plater health bar again, the X/Y offsets move it in both directions, and the time pace badge is half transparent. Version `0.9.504` is about a clear on-time display: a badge on the killtracker bar reads ON TIME, CLOSE or TOO SLOW with the margin, and turns grey with a pause sign during a fight. Version `0.9.503` is about fresh forces and time forecast start values for all eight season dungeons. Version `0.9.502` is about the talent and loot check card: your active loadout and loot spec are highlighted again in both designs. Version `0.9.501` is about audit bug fixes: Power Infusion calls from group members no longer cause an error, the M+ timer returns after walking out of a running key and back in, and the minimap button position and window lock survive a reload. Version `0.9.500` is about an isiLive entry in the addon menu behind the minimap's addon button (left click toggles the window, right click opens the settings) and ships everything since 0.9.477. Version `0.9.479` is about Modern as the new default design: rounded windows, cards and buttons with a soft shadow, round Battle Res and Bloodlust icons, a calmer ready check and a symmetric layout; every user is switched to Modern once, Classic stays available under Settings > General > Design and the switch applies at once outside combat. Version `0.9.478` is about the first, optional Modern design: calm graphite surfaces, borderless buttons, readable portal tiles, a timer that leads with the elapsed time and a glassy forces bar. Version `0.9.477` is about voice announcements in your isiLive language: spoken alerts follow the isiLive language instead of the game client and switch at once without a reload, and the download is several megabytes smaller.

Version `0.9.476` is about a truthful killtracker: the bar shows the real forces during a pull and no longer falls back afterwards, and the time pace turns red only when the forecast finish is past the time limit. Banner text is white and the row label reads `M+Tracker`.

Version `0.9.475` covers how a key ended: a banner over the whole killtracker row says timed, over time, abandoned or group left, for up to 60 seconds, and ends earlier on a new key or a new group. The dungeon and key level before a key use the same banner style, in gold.

Version `0.9.474` is about language: texts, dungeon names and abbreviations now follow the isiLive language instead of the game client, German in German and English in every other language. Open cards switch at once, also in the demo. Names only the game knows, such as specs, stay in the client language.

Version `0.9.473` covers steadier forecasts: the time pace combines the whole run and the last four minutes, so one big pull no longer swings it, and if you tank, your own tanked runs set the forces targets.

Version `0.9.472` covers better starting data: forces targets start with measured values on seven of the eight season dungeons. Your own runs always take priority.

Version `0.9.471` covers reaching the forces before the next boss. Under the killtracker bar, next to the time to kill, isiLive shows how much is still needed ("Needs x% more in this section"), also during a pull. Start values work before you have runs of your own, your learned runs replace them, the last section always targets 100%, ticks on the bar mark all coming sections, and the display survives a reload.

Version `0.9.470` fixes the findings of the October audit: sync no longer answers key requests while disabled, abandoned keys no longer inherit an old success, the own roster row returns after a raid in a running key, and stale sync data, reload snapshots, inspect retries and post-run refreshes are handled once and correctly. Devourer now counts as an Intellect magic-damage spec in the LFG bonus check. Version `0.9.469` writes the talent and loot check into the runtime log (`[LOADOUT]` lines for the dungeon entry, talent and loot switches, the commit result and OK), so a key can be checked afterwards. Version `0.9.468` simplifies the talent and loot check: it shows your active talent loadout and loot spec without judging them (which saved loadout is right is your call), the card closes with OK and remembers nothing for now, talents are no longer compared point by point, and on the accepted-invite card `Talents` and `Loot` sit under `Loadout` in the label column with the loadout name in gold. Version `0.9.467` makes the talent and loot check readable at a glance and reliable: the accepted-invite card shows one line per check with a green tick, red cross or hourglass, a mismatch marks only its own row, a talent switch counts only once it has really gone through (an interrupted switch is reported), and talents changed without saving no longer pass as the remembered loadout; the portal hint reads `Portal <hub>`, and the simulation tablet triggers every card with your character's real data (own keystone, stats, talents) and only simulates the invite itself. Version `0.9.466` is a center notice redesign: a header band with a coloured category chip and the isiLive mark, hairline-separated field rows, a calmly pulsing warning strip (steady with reduced motion) and a framed portal tile; the portal navigator shares the same header. Version `0.9.465` is a roster colour release: item levels are coloured by this season's Mythic+ reward tiers and Mythic+ ratings by Blizzard's score colour; item levels also arrive faster, because other addons' inspects are reused and group members running Details! report theirs via LibOpenRaid, and isiLive no longer inspects while your own inspect window is open. Version `0.9.464` is a new talent and loot check before the key: entering a season dungeon in a group shows your talent loadout and loot specialization next to what you confirmed for that dungeon and spec, with one-click switches; a full match is a green chat line, and the accepted-invite card gets a "Loadout" row. Version `0.9.463` is a killtracker fix: the target dungeon and key level stay on the bar after you enter the dungeon, while the key runs and after it ends, until you leave the dungeon. Version `0.9.462` keeps the paused delta in its green or red colour from before the pull. Version `0.9.461` labels that pause: the frozen delta reads `Pause +m:ss` in every UI language, and the time-pace setting explains it. Version `0.9.460` steadies the killtracker time pace: during a fight in the key the +/- delta holds its value from the pull, dimmed grey, and updates once the pull's kills are counted, instead of drifting late and snapping back. Version `0.9.459` is a reliability fix: an accepted LFG invite keeps its dungeon in the window and the target-dungeon chat line, also with several open applications or when accepted in combat, and a /reload during the demo preview no longer switches the nameplate forces display to tooltip. Version `0.9.458` is a killtracker follow-up: before the key the empty bar glows gold with a light sweep and shows the pulsing target dungeon and key level, during the key the dungeon stays on the progress bar, and the simulation tablet previews the pre-key state. Version `0.9.457` is a killtracker polish release: complete forces read `100%` instead of a truncated number, time pace sits on the right end of the bar as a +/- delta, and the target dungeon pulses until the key starts; the reduced-motion option is no longer offered. Version `0.9.456` is a correctness release: rejected sync sends remain retryable, malformed empty fields cannot establish peer trust, departed members cannot own the active key, partial inspect replies preserve known stats and retry, and TTK clears stale combat state and requires a verified living target. Version `0.9.455` is a pace and TTK correctness release: small forces gains accumulate into time-pace samples, missing boss checkpoints are never filled with later forces values, and TTK resumes after reload or enabling during combat, respects raid suppression and keeps its larger nameplate font. Version `0.9.454` is a fix release: battle res, Bloodlust and Power Infusion announcements from isiLive users on another realm reach the group again, a fresh install starts in the game client's language instead of English, and the source code moves from MIT to a source-available license (free to use, not to copy). Version `0.9.448` simplifies the invite navigation: the accepted-invite card names only the dungeon zone, without coordinates, and adds a second line such as `Use the portal in Millennia's Threshold` when the season portal room has a portal there, in all five UI languages. Version `0.9.447` is a fix: the navigation row of the accepted-invite card is visible again, because center cards now show up to six rows instead of four. Version `0.9.446` is a settings and demo follow-up: the 60-second Bloodlust-ready reminder has its own sound preview in the settings, and the demo mode shows the invite navigation row, the blue isiLive arrow on group members and spec-accurate bonus markers. Version `0.9.445` is the invite navigation update: the accepted-invite card names the dungeon zone with entrance coordinates and a portal room hint, the Group Finder `You: +N` matches the Blizzard Mythic+ tab, and long roster names keep their markers visible. Version `0.9.444` is the German audio refresh: ten concise alerts share one clear male voice and consistent loudness, with compact Ogg recordings and matching loudness for existing effects. English recordings are unchanged. Version `0.9.443` is the spec short label cleanup: readable roster labels like `Prot`, `Arc`, `EH`, the German `Verh` for Devastation, and English labels for all other client languages. Version `0.9.442` is a diagnostics release: leaner runtime logs that no longer copy their own dumps, keep UTF-8 names readable and cost nothing while logging is off. Version `0.9.441` is a Group Finder and Bloodlust follow-up release: Group Finder shows your own seasonal dungeon best as `You: +14` (with or without PGF), green plus signs replace the bonus hearts and a blue connection arrow marks other isiLive users, Bloodlust lockouts are queried directly by spell ID when aura lists are blocked, and the UI languages are reduced to English, German, French, Russian and Turkish. Version `0.9.440` is a Bloodlust fix: the Sated/Exhaustion debuff is read the way WoW 12.x still allows inside a key, so the BL timer, the 10-second warning and the ready alerts work there again, and `/isilive bldump` shows what the tracker sees. Version `0.9.439` is a Bloodlust alert release: it adds a voice alert 10 seconds before Bloodlust is ready, keeps the Bloodlust-ready alert and its 60-second reminder running inside keys (also with the window closed) and adds a mute for the Grand Expedition Yak vendors. Version `0.9.438` is a Bloodlust-ready fix: the ready alert plays again inside a running key once Sated runs out, even while other debuffs cannot be read. Version `0.9.437` is a stats-box fix: long values such as a mastery above 100% also fit inside a running key, where the stat texts cannot be measured. Version `0.9.436` is a death-announcement and stats-box fix: it announces a healer death right after a tank death instead of muting it, and the stats box fits values like a mastery above 100%. Version `0.9.435` is a roster accuracy release: a party member's spec switch is re-inspected at once, and the role of the spec they play wins over a stale group role, so Mark-T/H follows the real tank and healer. Version `0.9.434` is an exact-name marking and combat-safety release: Mark-T/H targets players by exact name, hides Mark-T/H at once on a V/H switch in combat, and keeps test mode out of combat. Version `0.9.433` is a combat-layout and timer recovery fix: secure Mark-T/H changes wait until combat ends, and reloading during a key restores the M+ timer from verified live data. Version `0.9.432` is the Mark-T/H release: a new button (one click marks tank and healer, right-click clears both), moves Re-Sync to a small title-bar icon between V and settings, and makes the roster role icons display-only. Version `0.9.431` is the compatibility metadata update for the declared WoW Retail patch to 12.1.5 (TOC interface `120105`). Version `0.9.430` is the DK helper migration: Soul Reaper and Putrefy crosses, horse-sound muting, and the ghoul reminder now run in isiBlightfallTracker; their isiLive code and settings remain retained but disabled. Version `0.9.429` is a Soul Reaper timing fix: its optional red cross lasts seven seconds after Dark Transformation and returns only seven seconds before the next DT is ready. Putrefy keeps its separate 15-second warning, and refreshes preserve both deadlines. Version `0.9.428` is a settings display fix: sound cue labels and descriptions reserve space for preview buttons after reflow and language changes, and the scrollbar follows wheel scrolling and section jumps. Version `0.9.427` is an audit correctness release: unreadable exhaustion data no longer triggers Bloodlust-ready sounds or reminders, and portals use verified season activity mappings even when live LFG data is unavailable. Integrated Mythic+ regression workloads now enforce work and memory budgets. Version `0.9.426` is an LFG and settings correctness release: bonus hearts refresh with search and specialization changes, applicant rows reuse verified member data, Augmentation follows the client language, and settings reflow existing controls after language changes. Demo exit preserves the preview during combat; exhaustion scans stop at confirmed empty slots and non-NPC tooltips skip Forces lookups. Version `0.9.425` is a roster-tooltip performance and localization release: completed private tooltips lay out once, verified language lookups are cached, key details follow the selected UI language, and missing debug labels remain clean. Version `0.9.424` is a target-dungeon detection fix: the entered-target check, the teleport highlight and the roster portal marker now compare instance IDs instead of a UiMapID against a challenge-map ID, and the LOC sync carries the instance ID in a backward-compatible suffix. Version `0.9.423` is a stats-box and UI correctness release: the stats box follows the character sheet (Devourer shows Intellect, masked values fall back to the previous single value), player tooltips drop the "?? ??" line and the extra `Show()`, LFG flags no longer cache transient misses, and settings dropdowns stop leaking frames. Version `0.9.422` is a secret-value hardening release: battle-res charges, cast spell IDs, killtrack criteria and tooltip fields are checked for masked values before any other operation, so restricted keys no longer raise errors and the BR row fails closed to "BR: --". Version `0.9.421` is a follow-up fix release: it repairs `/isilive settings` and `/isilive resetui`, which reached panels captured before they existed, answers a reloading peer that missed a fan-out, detaches the inspect loop while only deferred retries wait, and never compares the scenario percent before rendering it. Version `0.9.420` is a correctness release from the third performance-audit round: a raid that shrinks to five players still counts as a raid so the window reopens after leaving it, Refresh re-reads a key swapped mid-fight, an early Re-Sync no longer hides the post-key RIO change, and role-marker macros written stale in combat are rewritten on the next open. Version `0.9.419` is an idle-cost and structure release: isiLive stops per-frame and timer work while nothing is pending, Settings and the simulation tablet build on first open, and large modules are split without behavior changes. Version `0.9.418` is a sync and data refresh: known group members survive the post-key refresh, so they no longer flash as "no isiLive" and the key end draws far fewer sync messages; the enemy-forces database is refreshed. Version `0.9.417` is a correctness and idle fix: Mythic 0 BR/Bloodlust display, death alerts and announces work again, the HELLO acknowledgement honors the sync switch, flat buttons keep their font size, and a closed window defers teleport button refreshes. Version `0.9.416` is an idle-cost and kick fix: the talented kick cooldown now stays applied, a closed main window no longer rebuilds the roster, group sync answers repeated hellos and foreign addon traffic far less often, and raid roster churn skips party-only work. Version `0.9.415` is a combat-load fix: player aura and charge updates share one cooldown-tracker pass per 0.1 seconds, peer kick packets refresh only the kick column, mob nameplate overlays are pooled and refreshed from one forces read per sweep, and only player and party aura and health events reach the addon. Version `0.9.414` is an audit follow-up: deep sync byte dumps format only when consumed, and visible active keys resume CD polling after raid return or reopening the window. Hiding stops that ticker immediately, with regression coverage for logging modes and 20 repeated raid/party cycles. Version `0.9.413` is a performance fix: closed Settings skip item-cache work, the disabled Stats Box stops collecting live values, solo inspection sleeps, and raid transitions stop forces polling and inspection. Ten additional M+ stress scenarios cover event bursts, hidden sync, key end and group transitions. Version `0.9.412` is a forces-pace release: the killtracker learns from your own completed keys how much enemy forces you need before each boss and shows live whether you are ahead or short, the last-run DPS fallback reads the current session again, and the forces database is refreshed. Version `0.9.411` is a small follow-up release: the group-invite alert gets its own 5-second repeat toggle like the summon alert, and leader-only buttons drop their lock icon. Version `0.9.410` is a raid-alert release: a new Raid settings section keeps the incoming-summon, stuck-pet and lead-transfer alerts in raids on request, and a voice alert tells you when you are removed from the group. Version `0.9.409` is a voice-alert release: it adds a spoken cue for incoming group invites (direct and group finder) that repeats every 5 seconds until you answer, even while isiLive is hidden or you are in combat. Version `0.9.408` is a polish release: the main window fades in when opened, changed Stats Box values briefly light up (masked values excluded), Settings sliders show their filled share, the font menu previews each font, and the color palette is consolidated into one consistent set. Version `0.9.407` is a roster polish release: every row shows a thin class-color stripe (grey for offline or departed players), row highlights fade in on hover, ready-check colors fade in, and a slim bar counts down the 20 seconds until ready-check markings clear. Version `0.9.406` is a UI modernization release: the M+ timer gains a timeline with the reachable chest highlighted, the killtracker bar stays calm blue until 100%, eases to new values and uses the decimal separator of your language, battle res and Bloodlust icons show cooldown swipes, state markers become real icons, notices fade in visibly, offline and departed players are dimmed as whole rows, world markers get a hover highlight and localized names, Settings use flat checkboxes, and reduced motion also calms the death alert. Version `0.9.405` gives Stats Box values and percentages clearer emphasis and aligns private tooltip sizing with roster tooltips. Version `0.9.404` adds an opt-in setting to reduce decorative fades and portal pulses, and improves compact M+ progress readability. Version `0.9.403` gives information, warning, and portal-action notices distinct markers and a short fade transition when they appear or change status. Version `0.9.402` is a UI update with fixed Settings section navigation, a live scale and opacity preview, display-only defaults, and clearer roster, M+ run, and action-state visuals. Small-scale Settings and nameplate/LFG views still await in-game screenshots; combat-lock visuals need an action-specific source before they can be displayed. Version `0.9.401` is a maintenance release: incoming sync-message handling is isolated behind the same public API, and the sync regression scenarios are organized by responsibility without changing runtime behavior. Version `0.9.400` is the pet-stuck voice alert: the moment the game shows the red "No path available for your pet" error, isiLive says "Check your pet!" (German clients: "Achte auf deinen Begleiter!"), in every client language, at most every 5 seconds and outside raids, with its own default-on sound toggle. Version `0.9.399` is an audit release: the main window and the tank/healer marker icons no longer trigger "Interface action failed" in combat -- dragging waits for combat to end, while closing, UI-scale changes and `/isilive resetui` are applied once it does -- a marker icon whose player left mid-fight can no longer mark your current target, an abandoned key is recorded under its own dungeon and level, and a malformed Power Infusion sync message can no longer inject markup into your chat. Version `0.9.398` is a refreshed enemy-forces snapshot: same per-mob counts, new source revision and a recorded lifetime running to 2026-10-02, which is what keeps the database-backed forces displays open. It also marks the last-run DPS work of the previous three releases as confirmed in a live key -- the completion handler records the run itself, with the timed flag and the real keystone level, and every group member resolves. Version `0.9.397` is the last piece of the last-run DPS story, and the one only a live log could show: as a key ends, the game hands out the damage numbers in a protected form. Reading such a value is allowed, comparing it is not -- and the capture compared one, which aborted the whole key-completion handler before a single number was recorded. The log of a key that finished in time shows the completion arriving and the dispatch failing in the very next line; the run was then saved half a minute later by the abandoned-key path, once the numbers were ordinary again outside the instance. Every damage-meter field is now read the protected-safe way, and a value that stays masked is skipped rather than compared. Version `0.9.396` is the other half of the last-run DPS fix: it records a key that ends without being completed -- abandoned, depleted and left, or left mid-run -- is recorded as well. Such a key reports no completion information at all, so the run had nothing to be filed under and the entire group's damage was discarded, even though the damage meter still held every member of the group that had just broken up. The map and keystone level are now remembered when the key starts, and recording a finished key clears that note so a completed run can never be written twice. Version `0.9.395` is the release that actually fixes the last-run DPS column, and it corrects what 0.9.393 claimed to have fixed. The column showed a stale number for you and a dash for everyone else because no completed key had ever been recorded: the call that reads a finished key's map and level was deprecated in 11.0.5 and removed in patch 12.0, and a removed member of a `C_` namespace reads as nothing rather than failing loudly -- the guarded call simply reported "unavailable" and the run never reached the damage meter. It is replaced by the table-returning call Blizzard kept. Two things around it are fixed as well: a dungeon still reports the keystone difficulty after the timer stops, so every finished key opened a second, phantom run that was written over the key's own result on the way out; and a capture that found nothing used to erase the previous one and mark every member as missing, which emptied the whole column for the rest of the session. The per-run RIO delta now survives leaving the group, the way the name, item level and rating on those rows already did. For the next time something goes quiet, `/isilive dpsdump` prints what the capture sees at each stage, and the runtime log no longer loses a key's entries to the group finder, whose search results had been filling the entire log buffer within seconds. Version `0.9.394` is the release that lets you pick the interface font. The Display settings now offer the fonts the WoW client ships -- Friz Quadrata, Arial Narrow, Morpheus and Skurri -- so isiLive can sit inside a UI that has been styled elsewhere. Two things stay above that choice: a language that ships its own font keeps it, and a Cyrillic player name switches to a Cyrillic-capable font even under a Latin-only pick -- otherwise a russian realm name would render as boxes. The default is the font every previous version used, so an existing install looks unchanged until it picks something, and a selection whose font disappeared falls back to that default instead of erroring. Switching takes effect immediately, without a reload. Version `0.9.393` is the fix for the DPS column emptying itself after a key. Finishing a key and then leaving the group left a single dash in every row, the player's own included. Two things had to meet for that: a dungeon keeps reporting the keystone difficulty after the timer stops, while the active-key lookup goes empty the moment the key ends, so the tracker for keyless mythic runs treated the finished dungeon as a fresh run of its own -- and closing that phantom run on the way out recorded it over the key's numbers with whatever the damage meter still had, which outside the instance is nothing. A run that captures nothing now leaves the last captured run alone, and an inserted keystone no longer opens a keyless run at all. Version `0.9.392` is a fix release for three visible problems. Your own deaths were undercounted in the roster: the skull marker beside your name stayed at a single death for a whole key, because `UNIT_HEALTH` was the only signal the death watch had and it carries no guaranteed sample while you are dead or running back as a ghost -- a missed sample either dropped the death or left the dead flag latched, and every further own death was then swallowed. The own-death edges now come from `PLAYER_DEAD` and `PLAYER_UNGHOST` as well, every party slot is re-checked whenever the game itself registers a death, and the count is shown from the first death on instead of only from the second. The ready-check row color stopped behind the Kick column, because the tint was pinned to the row's hover area, which deliberately ends there so the management buttons on the right stay clickable; the color now fills the row to the frame edge while the click area is unchanged. And moving the UI-scale slider shifted the whole window, since anchor offsets are measured in the frame's own scale -- they are converted along with the scale now, and the demo simulator tablet docks correctly at scales other than 100% as well. Version `0.9.391` is the second audit follow-up and is localization polish throughout. German was the only language in the addon still written with the ASCII substitutes for its umlauts -- "verfuegbar", "zuruecksetzen", "Schriftgroesse", "Gegnerkraefte" -- across settings labels, the slash-command help and the reset dialogs; 110 strings are corrected, and words that merely look transliterated (Auerochse, Abschluss, Klasse) keep their spelling. The shared LFG group-bonus description had the same problem in five languages at once, worst in Turkish, where the dotted and dotless i are separate letters and "yararli sinif bufflari icin yesil" was simply misspelled. Alongside that, the button-length gate now also covers the demo simulator's action titles, which had never been checked and had let a 25-character Italian label through. Version `0.9.390` is an audit follow-up with no new features. Six languages were still showing English text in around 105 places each -- the whole demo simulator, the `/isilive` help output, the dungeon- and raid-entered notices, the accepted-invite notices, the teleport tooltips and the LFG group-bonus labels -- because the build gate compares locale key sets and format placeholders but never the text itself, so an untranslated copy of the English string passes it unnoticed; French, Spanish, Portuguese, Italian, Russian and Turkish are translated now, with dungeon names, the season title and the spell name Power Infusion deliberately left in English. Two roster role-icon problems are fixed alongside it: a damage dealer's role icon carried no marker macro yet still sat above its row and swallowed every click in its own corner, which is where the right-click whisper that works everywhere else in the row went; and a group member who died mid-fight kept a clickable role button, because secure attributes cannot be rewritten during combat and the only check was on the macro text, which stays identical when the player behind it has not changed. Version `0.9.389` is the rollback of the M+ mockup redesign. It restores the previous UI colors, typography, language flags and timer layout, and removes the development mockup. The independent VIP Unholy DK fixes from 0.9.388 remain in place. Version `0.9.388` is the release that brings the VIP Unholy Death Knight helper in line with patch 12.1. Soul Reaper no longer consumes Putrefy charges, so the two buttons the feature warns about stopped sharing a resource — which was the assumption the Putrefy warning rested on. That warning now reads its own charges and stays quiet while you hold two or more, where banking one would only run the 30-second recharge into its cap. The warning window itself was a fixed 30-second wait that only lined up while Dark Transformation sat at exactly 45 seconds; it now follows the live cooldown and always covers the last 15 seconds before it returns. The demo simulator gained a VIP DK warning action that skips the cooldown wait and nothing else — every guard still runs — so the feature can be checked outside a real fight. Version `0.9.387` is a fix release for seven findings from two audit rounds. Power Infusion is announced exactly once when you receive it: your own client sees the buff and the casting priest's addon message arrives moments later, and only the local paths knew about each other, so the line, the sound and the center alert came twice. Matching those two reports is harder than it sounds, because 12.1 hides the caster from your client inside instances and the two sides spell names differently — the fix keeps priests from different realms apart while still recognising the same cast under two different names, and announces rather than staying silent when it cannot tell. The per-run RIO delta now appears only when the refresh behind it actually delivered, instead of also after every attempt failed or after you left the group. The enemy-forces tracker no longer replaces a confirmed percentage with a synthetic 0% when 12.1 masks the count, keeps its count, total and percentage consistent with each other, and a quick second pull keeps its own numbers instead of being cleared by the previous pull's timer. A corrupted saved-settings version stamp can no longer stall the login with a near-endless migration loop. And a release tag that names a different version than the addon it packages is now refused before anything is built. Version `0.9.386` is a fix release for two holes that never show on screen: one in the raid transition, one in the release gate. Leaving a raid lifts the reduced raid profile immediately but defers the event re-registration by one tick, because the client forbids it inside a protected dispatch — so a raid re-entered within the same burst of roster updates re-armed exactly the per-member event traffic that profile exists to remove. Separately, a manually dispatched pre-release ran its quality gate against the branch selected in the Actions interface instead of the tag it was about to package, so a green gate did not prove the shipped commit green. The release notes that go to CurseForge had been carried forward by version number alone since 0.9.373 and now describe what actually shipped. Version `0.9.385` is the fix for the isiLive shortcuts disappearing from the ESC menu after a reload inside a Mythic+ key, until the client was restarted. Secure buttons cannot be changed during combat, nor while a key is running -- so a reload in a dungeon always built that panel in a blocked state. The refresh was scheduled for later but discarded twice: once by the drain that removed it before trying, once by the forced apply that cleared the retry its own inner calls had just re-armed. The scheduled refresh now survives until it actually runs, and the shortcuts return by themselves the next time nothing blocks them. Version `0.9.384` is a fix release for four things. Power Infusion is announced again when you receive it: the tracker depended on two aura fields that WoW 12.1 masks inside instances, and now asks Blizzard directly whether you carry the buff instead. The portal navigator no longer clips its outer slots, whose labels fell outside the bottom border once Season 2 left those positions empty. The enemy-forces nameplate lost its background plate and shows the percentage directly on the nameplate. And the per-mob refresh in a key is coalesced, because the masked mob GUID forces every nameplate through the more expensive progress API on every scenario tick. Version `0.9.383` is the release that activates Midnight Season 2 and drops WoW 12.0.7. Blizzard shipped Season 2 and the runtime had already switched to it, but the manifest still named Season 1 as active — which is what the build gates and the fallback read, so the enemy-forces database stayed pinned to a season nobody plays. That also explains why mob percentages had vanished on S2 keys: the S2 entry declared no MDT directory and no forces requirement, so the generator skipped the season entirely. MDT 6.2.15 ships the S2 dungeons in the same directory as the S1 ones; that is recorded now, and the database is generated from it with all eight dungeons. Season 1 remains fully usable as the manual fallback, without MDT mob percentages. The addon now declares WoW 12.1.0 only. Version `0.9.382` is the release that finally solves what three earlier attempts could not: the ESC menu now closes itself after you click a travel or mount shortcut, so the cast keeps running and there is no ESC press left to cancel it. Blizzard's ESC chain cannot be intervened in from an addon without breaking its own protected calls, so the reason to press the key is removed instead. The hook runs after the click rather than before it, because these buttons live inside the game menu and pulling that frame away mid-click is not safe. During combat the menu stays open, where hiding it is not permitted. Version `0.9.381` is the release that withdraws the ESC cast guard for good and takes a per-mouse-move cost out of the unit tooltip. The guard could not work: WoW walks its ESC handlers inside one loop, and while each call is isolated the loop stays tainted by whatever ran in it before — so a handler placed ahead of the cast-cancel step made WoW's own cast cancellation fail with a forbidden-action error on every ESC press. It is removed, along with its tests, and a test now keeps isiLive out of that chain. In practice this means ESC once again cancels a hearthstone or mount cast started from the ESC panel; the original request is unfulfilled rather than fixed. Separately, the server-language flag in the unit tooltip ran a realm lookup for every NPC the mouse crossed, because the world-cursor tooltip refreshes continuously and creatures pass the player check — enough of them at once and the client aborted with "script ran too long". Non-player GUIDs are now rejected before any work happens. Version `0.9.380` is a hotfix for the ESC key, which 0.9.379 could disable completely. The cast guard added in that release could raise instead of answering, and WoW runs its ESC handlers in a plain loop that does not catch errors — so a raising handler aborted the whole chain, and ESC stopped opening the game menu and stopped closing any open window, for every addon. The guard compared two values before checking whether they were masked, which is why this appeared in combat and inside instances and stayed invisible outside. Both reads are now checked first, and the handler can no longer let an error escape at all. What 0.9.379 intended is unchanged: with the game menu open and a cast in flight, ESC closes only the menu. Version `0.9.379` is a fix release for four visible problems. The roster's RIO column clipped four-digit scores to `(+168)13…` because it was one digit too narrow; it is wider now, and the space comes from the oversized Kick column so no other column moves. The card shown after an accepted invite read "Unknown dungeon" whenever that dungeon had no teleport of its own — and for every raid invite, which never has one — because the name was taken from the teleport lookup alone; it now falls back to the season data. Pressing ESC to close the game menu after starting a hearthstone or a mount from the ESC panel cancelled the cast: WoW reordered its ESC handling so cast cancellation runs before open panels are closed, and isiLive now claims the key back for exactly that case and closes only the menu. And the server-language flag in the unit tooltip kept its state on Blizzard's own tooltip frame, which tainted it and produced "attempt to compare a secret number value" errors reported from unrelated addons; that state now lives outside the frame. Version `0.9.378` fixes a WoW 12.1 regression that spammed the chat with error lines inside Mythic+ keys and raids. Patch 12.1 started masking an aura-update flag as a protected value; reading it crashed the aura handler on every update, and because the Power Infusion tracker runs first in that handler, the crash also silently disabled the Bloodlust/Sated countdown and the Bloodlust button warning for the whole run. All three are restored, and repeated dispatch errors can no longer flood the chat. Version `0.9.377` is a build-gate performance fix; nothing changes on screen. The check that proves every English locale key is still referenced in production code scanned the entire codebase once per key, taking around 33 seconds; it now builds a single lookup index and answers in about 0.2 seconds with an identical result.

**Active season:** `midnight_s2` with 8 supported dungeons: `KR`, `TOS`, `RLP`, `TBV`, `VA`, `DON`, `MR`, `AOF` (the German client abbreviates six of them differently: `TVS`, `RLB`, `DBT`, `ADL`, `NB`, `MG`, `ADF`)

**Previous season:** `midnight_s1` stays fully recorded and manually selectable as the fallback when Blizzard's challenge-map table and the manifest ever disagree. It declares no forces requirement, because the generated MDT database tracks whichever season is active; S1 therefore works completely except for MDT mob percentages. Season selection remains an exact match against Blizzard's challenge-map table at runtime.

Season maintenance is driven by one normalized manifest. Portal, LFG activity, display, level-gate, and portal-room indexes are derived from the same per-dungeon records; the generated MDT forces snapshot remains separate, records the exact upstream commit, and is hidden at runtime as soon as its verified expiry date passes.

The current development build introduces a shared cool blue/slate UI system for the main window. Its title chrome, column headers, toolbar controls, action surfaces, hover states, and pressed states now use one semantic component set. Ready Check and Countdown are visually primary actions; Share Keys, Refresh, and Countdown Cancel remain quieter secondary actions. Existing layouts, secure actions, and button sizes are unchanged. Every isiLive-owned window now uses the same quiet slate close control with a compact `×`; its restrained red danger state appears only on hover or press.

The same visual language now groups the dungeon portals, Battle Res/Bloodlust status, M+ timer, and enemy-forces tracker into one coherent run zone. Center notices and the Portal Navigator share a modern card surface and top accent; the navigator also renders the verified localized direction labels and empty-slot detail already supplied by its status model.

The supporting surfaces now complete that hierarchy: the Stats Box restores its established distinct color for every stat, Settings use cool topic cards and a task-oriented order, ESC shortcuts share consistent secondary action states, and LFG flags/plus signs occupy less row space. Enemy-forces nameplates, private tooltips, forces tooltip lines, and death alerts use matching compact surface, text, and contrast roles without changing their data or actions.

The main M+ title no longer repeats the `BETA` label, while the Settings beta notice remains. Both blue header separators now share the same 8 px horizontal bounds, and the action, portal, timer, and enemy-forces blocks terminate on one common right edge.

The compact V and H views keep one uninterrupted main background without dark inner cards crowding their actions and world markers. The V/H/M+ selectors use quiet blue/slate title controls with a stronger active state; compact dimensions, button positions, and secure marker actions remain unchanged.

The visible M+ title keeps its integer optical correction, while every 20 px title-bar control — including M+, H, V, utility, lock, settings, and close — now shares the vertically centered `y=-4` anchor in every layout.

Background Opacity once again governs the complete main UI. The title chrome, portal tiles, BR/BL and M+ timer block, and enemy-forces tracker retain only a subtle semantic tint that scales live with the selected opacity instead of stacking an almost opaque dark layer over the main background.

Version `0.9.453` makes the Mythic+ helpers easier to read at a glance. The killtracker bar now also shows the spent time as a strip in the timer's colour, and the gap between forces and time is tinted green while forces lead and red while the clock leads, so you see whether the key is on pace without reading numbers. The time to kill moved into the target's health bar on a dark plate, where floating damage numbers no longer hide it, and by default only shows for bosses, minibosses and casters, recognised from game data so it works with any nameplate addon. Version `0.9.452` sharpens the dungeon picture on the "Invite accepted" card: the large teleport button shows the dungeon's Adventure Guide artwork, cut to a centered square, instead of the 64-pixel teleport spell icon stretched far beyond its size. Small teleport buttons keep the spell icon, and clicking, the cooldown swipe and the "Portal" label are unchanged.

Version `0.9.451` adds two new Mythic+ helpers to the killtracker. Time to kill shows, during a key fight, roughly how many seconds your current target has left: above its nameplate and in the killtracker line. It helps you judge whether a cooldown, a stop or a target swap is still worth it and when to start your burst. Time pace shows under the killtracker bar whether the key is on time, compared with your own slowest timed run on the same dungeon and key level, or as a finish forecast when you have not timed it yet. Both can be switched off in Display settings; `/isilive ttktest` previews the time to kill on a training dummy. Version `0.9.450` stops the "Target dungeon" chat line from repeating: entering the dungeon could briefly clear the target info, and every such flicker re-posted the same line. The line now only re-arms after you leave the group. Version `0.9.449` is a visual refresh of two small roster graphics: the language flags are redrawn as sharp, rounded badges with corrected designs, and the role icons are isiLive's own subtle tank, healer and damage badges, sized like the flag and centered between spec and flag. Version `0.9.375` is a memory fix for the roster ghost history; nothing changes on screen. The roster kept a greyed-out ghost row for every player who ever left a group that stayed below five members — the normal shape of filling a key via LFG — because those rows are keyed per character and the regular cleanup only runs at five active members. Thirty departures left thirty entries, all of them walked and sorted on every roster update. The history is now capped at the ten most recent departures. Version `0.9.374` is a determinism fix for the season readiness check; nothing changes on screen. When a season cannot be used, the addon names the first problem it found as the reason. Those problems were collected in an undefined order, so with several present the reported reason could differ between two runs over identical data — which makes a support report impossible to reproduce. The list is now sorted before it is reported. Version `0.9.373` is a hardening patch for the group sync; nothing changes on screen. Numbers received from other players are range-checked so a broken or hostile group member cannot publish a value that renders into everyone's roster and breaks the column layout. That check already covered keystones and player stats, but the target keystone level and the DPS value had been missed and accepted anything at all. Both are now bounded, and out-of-range values are dropped rather than trimmed to the limit, so nothing invented is ever displayed. Version `0.9.372` is the fix release for the tank/healer role markers in the roster, which could mark the wrong player during combat. Clicking a role icon marks that player by name, and the underlying macro can only be rewritten outside combat. When a row changed occupant mid-fight — someone dies and the rows re-sort, a member swaps role, a player leaves the group — the button kept pointing at whoever used to be in that row and stayed clickable for the rest of the pull. The marker now disappears instead of marking the wrong player, and returns as soon as combat ends. World markers are unaffected. Version `0.9.371` repairs the enemy-forces database, which shipped a second season's dungeons: the upstream source now publishes two seasons in one folder and the generator was not filtering by season, so the previous release carried a 16-dungeon database stamped as Season 1. The generator now filters by season and refuses to write an incomplete database; every Season 1 mob value is unchanged, and automatic Season 2 selection was never affected. Nothing changes on screen. Version `0.9.370` is a maintenance patch from a full code audit; nothing changes on screen. The repair pass that bounds the saved error log could make a damaged log unreadable instead of trimming it, a hearthstone click could freeze the client whenever the owned-toy list held the same entry twice, the status line formatted an unrounded key level where the chat announce rounds it, and a dead handle on a protected raid-marker call was still being captured at startup. The enemy-forces database was refreshed, and the generator behind it was repaired after an upstream source change stopped it loading any dungeon data at all. Version `0.9.369` focuses the addon on the content it is built for: it now resolves exactly three runtime profiles from one place. In a raid or any group larger than five it switches off completely and unregisters its events instead of merely discarding them; in the open world, normal, heroic, timewalking, delves, torghast, and follower dungeons it keeps the group display and group sync but stops the kick sync, the cooldown tracker, and the last-run DPS snapshot; and mythic dungeons — including a key dungeon before the keystone goes in — keep the full feature set. The same release fixes timewalking dungeons being labelled "Mythic" in the status line, and a "you are not in a group" chat error that could appear inside an automatic instance group. Version `0.9.368` is a maintenance patch that closes a blind spot in the build gates: twelve deterministic simulators existed without any pipeline running them, five of which had been failing unnoticed, and a new gate now enforces that every simulator is executed by both CI paths. Nothing changes on screen. Version `0.9.367` is a maintenance patch from a second code audit: the VIP Death Knight helper is now covered by the startup module guards instead of failing silently, peer-supplied version strings are stripped of UI markup before they reach the roster tooltip, and the enemy-forces database was refreshed. Nothing changes on screen. Version `0.9.366` is a maintenance patch from a full code audit: every WoW 12.0 Secret-Value check now runs through one shared guarded helper instead of thirteen private copies, and the build gate protecting it now also guards that helper. Nothing changes on screen. Version `0.9.365` is the fix release for the ESC menu addon shortcuts, which could disappear entirely on WoW 12.0 when the current character name was unavailable. Version `0.9.364` is a maintenance patch from a code audit: the Stats Box short labels and the close-button danger colors moved into the shared locale and color tables, with nothing changing on screen. Version `0.9.363` is the UI-modernization patch that introduces the shared semantic hierarchy across the main window, M+ run surfaces, notices, Stats Box, Settings, ESC shortcuts, compact LFG markers, nameplates, tooltips, and death alerts. Version `0.9.362` separated LFG resolution, bonus evaluation, Blizzard Group Finder view hooks, Portal Navigator notices, and ESC-menu panel rendering into focused modules with deterministic architecture coverage. Automatic Season 2 selection remains unchanged: the switch happens only once Blizzard ships the exact recorded dungeon set.

**Setup:** install, join a 5-player group, and the window opens automatically.

---

## Why isiLive?

### GREEN PLUS SIGNS: better LFG decisions

Instantly see useful, non-stacking group buffs in Blizzard LFG search results, applicant rows, and your active roster.

![isiLive green buff-rating plus signs in Blizzard Group Finder](https://raw.githubusercontent.com/byi77/isilive/main/isiLive_LFGBuffRating.png)

### ONE WINDOW: group, keys, cooldowns, forces, portals

Spec, role, language, key, iLvl, Raider.IO, last-run DPS, interrupt state, leader marker, isiLive peer marker, group-bonus plus signs, and ghost rows after leavers.

### LIVE FORCES: pull planning while the key is running

Track enemy forces, pull prediction, nameplate percentages, tooltip percentages, and combat-end refresh from the bundled MDT-synced database.

### PORTAL GRID: current season travel in one place

The matching season portal highlights from verified LFG or listing context, with cooldowns visible at a glance.

![isiLive season portal navigator](https://raw.githubusercontent.com/byi77/isilive/main/isiLive_PortalNavigator.png)

### RED ALERTS: deaths and run utility

Tank and healer deaths during active Mythic+ keys trigger a large on-screen warning and bundled audio. German announcements use one clear male voice with concise wording and consistent loudness, including “Tank tot” and “PI erhalten” pronounced “PiAy erhalten”. English announcements use the same male voice in English (German with the isiLive language German, English otherwise). Lead transfer, full group, ready-check complete, Battle Res used, Bloodlust, aggro and missed kick speak a short line too (“You are the leader.”, “Everyone ready.”, “Kick missed.” …); “Voice instead of effect” under each of these sound toggles is on by default and brings back the previous effect when turned off. All voice lines are compact Ogg files at matching loudness. Battle Res, Bloodlust, ready sounds, and death counts stay visible where you need them.

---

## Feature highlights

### Group Finder clarity

**GREEN PLUS SIGNS** show when an applicant, search-result group, or roster member adds useful class-bonus coverage for your current character. Utility such as Battle Res and Bloodlust can still appear in tooltips, but it does not inflate the plus score.

**LANGUAGE FLAGS** help you scan LFG and roster rows faster. Dynamic isiLive-owned text uses Cyrillic-capable rendering for Russian names and payloads.

**VERIFIED TARGET HINTS** keep portal highlighting and pre-key dungeon labels tied to observed Blizzard LFG context instead of guessed names.

Verified pending Queue-join context also survives unrelated LFG refresh noise until the group join or an explicit Queue lifecycle transition consumes it; after the join, late event text cannot replace the already captured group.

### One-window Mythic+ control

**ROSTER:** spec, role, key, iLvl, Raider.IO, DPS, interrupt status, leader crown, isiLive peer marker, green group-bonus plus signs, and right-click whisper.

**ENEMY FORCES:** bottom killtracker, pull prediction, nameplate percentages, mob tooltip percentages, and immediate combat-end refresh.

**PORTALS:** all current season dungeon teleports in one grid with cooldowns, ready states, and target highlight.

**RUN ALERTS:** Battle Res charges, Bloodlust cooldown, ready sounds, BR/Lust group announcements, tank/healer death warning, and tracked per-player death counts.

### Sync without chat spam

isiLive users in the same group automatically exchange useful state through AddOn messages: keys, stats, DPS fallback data, target dungeon, interrupt readiness, cooldown locks, and peer detection. Key sharing posts your key first, then asks other isiLive peers to post theirs through the fastest AddOn-message priority path. Verified dungeon-finder instance groups, such as timewalking runs, use the instance chat channel instead of pretending to be a normal party.

---

## Screenshots

| M+ roster and tools | Group Finder buff plus signs |
|---|---|
| ![isiLive M+ layout](isiLive_MPlus_ui.png) | ![isiLive LFG buff rating](isiLive_LFGBuffRating.png) |

| Portal navigator | Player stats box |
|---|---|
| ![isiLive Portal Navigator](isiLive_PortalNavigator.png) | ![isiLive Stats Box](isiLive_Statsbox.png) |

---

## What it does

When you join a group, isiLive gives you a colorful, compact overview of the things that matter before and during a key:

- Choose better groups and applicants with green class-bonus plus signs.
- See every group member's spec, item level, Raider.IO score, key, last-run DPS, role, language, and interrupt status.
- Share keystones between isiLive users without manual copy/paste.
- Jump to the right season portal from one grid with cooldown and target highlighting.
- Track enemy forces through a bottom progress bar, live pull prediction, nameplates, and mob tooltips.
- Watch Battle Res, Bloodlust, M+ timer cutoffs, and death counts without opening extra panels.
- Get clear red tank/healer death alerts during active keys, with separate sound toggles.
- Hear a voice alert the moment the game reports that your pet has no path to follow you, so a stuck pet no longer costs you damage unnoticed.
- Hear a voice alert on every incoming group invite, repeated every 5 seconds until you answer it (the repeat has its own toggle, like the summon alert), even while isiLive is hidden or you are in combat.
- Hear a voice alert the moment you are removed from the group, in parties and raids alike.
- Keep selected alerts in raids: the new Raid settings section turns the incoming-summon, pet-stuck and lead-transfer alerts on for raid groups one by one, while isiLive otherwise stays off in raids.
- Use optional VIP helpers: a default-off Bloodlust button debuff warning for verified BL class and pet buttons, including ingame-validated Mage Time Warp `80353` and Marksmanship Hunter Harrier's Cry `466904`. The four Death Knight helpers moved to isiBlightfallTracker.
- Keep departed players as ghost rows so post-wipe or post-reset context does not vanish immediately.
- Use optional support tools: ESC-menu shortcuts, Hearthstone and Dalaran travel shortcuts, player stats box, nameplate controls, safe position lock, runtime logs, and a responsive demo simulator with local-only preview categories.

Everything syncs automatically between group members who run isiLive. No manual import. No guessed dungeon targets. No `/say` spam.

---

## License

isiLive is free to download and use as a World of Warcraft addon. The source
code is **not** open source: copying, reusing or redistributing it (modified or
not) requires written permission. See [LICENSE](LICENSE) for the full terms.
Versions before 0.9.454 remain under the MIT License they were released with.
Third-party libraries and bundled media retain their own documented status; see
[`docs/ASSET_PROVENANCE.md`](docs/ASSET_PROVENANCE.md) for the current provenance record.

## Install

1. Download from **CurseForge** or **Wago**, or drop the folder `isiLive/` into `World of Warcraft/_retail_/Interface/AddOns/`.
2. Start the game. The window opens automatically the next time you join a 5-player group.

No setup required. Open the settings via **Escape → AddOns → isiLive** if you want to change language, sounds, or auto-open behavior.

The optional Escape-menu Addons panel shows shortcuts only for supported addons that are installed and enabled. External shortcuts first close the Game Menu, wait until it is observed closed, then use the target addon's registered slash handler directly after any verified load-on-demand load. They do not write slash text into chat.

---

## Main window

The window opens automatically when you join a group and closes when you leave. You can also open or close it yourself:

- **`Ctrl + F9`** — toggle the window
- **× button** in the top-right corner — close it
- **Lock icon** in the top-right — prevents dragging so the window doesn't move by accident
- Drag the title bar to move the window. The position is remembered, and the window stops at the WoW screen edge instead of being draggable outside the game view.
- **Resize grip** in the bottom-right corner — drag it to make the whole window bigger or smaller (50-200 %, the same value as the "UI scale" setting); the top-left corner stays where it is. Double-click the grip to go back to 100 %. The grip only shows while the window is unlocked and does nothing in combat. The full preview (`/isilive testall`) and the demo simulator (action F4) show it on a locked window too, so it can be tried; the lock setting stays as it is.

### Layouts

The main window is fixed to the **M+** layout: the title bar has no layout buttons, and saved H / V / M choices open as M+ (the layout choices in the settings and in Edit Mode are greyed out). The other layouts below stay in the code and may come back later:

| Button | Layout | What you get |
|---|---|---|
| **M+** | Compact main | Full roster + all M+ tools stacked (default) |
| **M** | Main | Roster + tools in a classic stacked view |
| **H** | Horizontal | Slim tool strip — just the essentials |
| **V** | Vertical | Small palette with short `RC` / `CD10` / `CD0` leader buttons and two compact marker columns |


### Run focus

Optional, off by default: *Settings -> Behavior -> Run focus during a key*. While a key runs, the **M+** layout keeps only its run zone -- Battle Res, Bloodlust, the M+ timer with deaths, and the killtracker with pace and section target. Title bar, roster, leader buttons, Share Keys, Mark-T/H and the portal grid slide away when the key countdown shows 5 (at the latest when the M+ timer starts; the leader's pull timer does not count); by default the window keeps its bottom edge, so the run zone does not move; with *Run focus edge: Top* (right below the switch) the window keeps its top edge instead and the run zone moves up to where the title bar was. They slide back 4 seconds after a completed key, and at once after an abandoned key or when you leave the dungeon. A `/reload` inside a key starts in the run zone. In combat the content disappears at once and the window shrinks or grows when combat ends. The other layouts are not affected. With *Run focus: open out of combat* (off by default) the full window opens 1.5 seconds after a fight inside the key and folds back the moment the next fight starts. In the **M+** layout a small hourglass button next to Re-Sync switches run focus on and off (highlighted = on, grey = off); it hides with the title bar while the window is folded, so use it while the window is open. To try it without a key: `/isilive runfocus`, or the demo simulator (action C13, M+ tab); both work with the setting off.

### Blizzard Edit Mode

isiLive's main window is an element of Blizzard's Edit Mode (*Esc -> Edit Mode*): it shows up there as **isiLive** -- also when you are not in a group, and in a raid as a placeholder -- and you move it like any Blizzard frame, the window lock does not apply there. Click it for its settings: layout (shown as M+ and greyed out while the window is fixed to M+), UI scale, background opacity, the window lock and *Reset position*.

Each Edit Mode layout keeps its own position, UI scale and layout. Switch to another Edit Mode layout (by hand or with a specialization-bound layout) and isiLive moves to the place you gave it there; a layout you never set up for isiLive keeps the current values. Edit Mode layouts are told apart by name, so an account layout and a character layout with the same name share one set of values. In combat the change waits until combat ends. *Settings -> Behavior -> Show in Blizzard's Edit Mode* (on by default) switches all of this off.

---

## The roster

Tooltip fixes in 0.9.425: key details use the selected UI language, missing
sync-debug labels display clean text, and repeated player-language hovers reuse
verified lookups while preserving translated names after a language change.
Completed private tooltip contents are measured and positioned once before display.

Columns in order: **Spec · Name · Lang · Key · iLvl · RIO · DPS · Kick**

- **Spec** — role-sorted: tanks first, then healers, then DPS. Once a player's inspected specialization is verified, isiLive corrects stale group-role assignments through Blizzard's specialization role API.
- **Lang** — spoken-language flag for the player
- **Key** — keystone and level, short code (e.g. `MT +14`, `DAWN+12`). Red if this player owns the key you joined for.
- **iLvl** — equipped item level
- **RIO** — current Raider.IO score. After a run, a green `(+X)` shows the gain: `(+12)3521`
- **DPS** — overall DPS from the last dungeon, read from Blizzard's in-game damage meter (if the meter is still hidden at the key end, isiLive reads it again once you leave the dungeon)
- **Kick** — green `ready`, red seconds on cooldown, `-` if the spec has no interrupt, or `?` if isiLive does not know: the player has no isiLive, or no fresh data arrives because the game locks addon chat during a key. Heal specs without interrupt (Holy Paladin, Mistweaver Monk, Restoration Druid, Discipline / Holy Priest) correctly show `-` instead of a stale cooldown. **Hover** over the cell to see extra interrupts the player has via talents (e.g. Protection Paladin's Avenger's Shield) — synced live across the group through isiLive.
  After a key (like DPS) the cell shows the kicks of the run instead: `37/32` means 37 interrupt casts, 32 of them landed. Landed kicks come from Blizzard's damage meter (Interrupts) for every member, `0` for a member the meter lists no interrupt for; the cast count is your own client's count and is synced to group members with isiLive, so their rows show `cast/landed` too, everybody else shows the landed count. Avenger's Shield and Axe Toss are not counted as casts. While the next key runs, the cooldown display is back; the row tooltip shows `Kicks last run: 37 cast, 32 landed, 5 missed`. Missed kicks are your own kicks of the key that hit nothing (the same check as the missed kick alert below, counted even with the alert off); group members with isiLive send theirs along, so their tooltip shows it too. The count starts at the key start; after a reload mid-key, or when a kick could not be judged, the missed part is left out.

### Markers next to names

- **Blue connection arrow** — this player also runs isiLive
- **Glossy green plus** — this class/spec provides a useful non-stacking buff for your current character
- **Crown** — this player is the group leader
- **Ghost row** (greyed out) — a player who left the group. Kept visible until the group dissolves or you reload, so you can still see who was there after a wipe or dungeon reset.
- **Right-click a row** to whisper that player

### Ready check

During a ready check, the row background changes color: **green** for ready, **red** for declined or no answer, and **yellow** for still waiting. Blizzard's ready, not-ready, and waiting icons repeat the same state without relying on color alone. After the ready check ends, ready/declined colors and icons stay visible for 20 seconds so you can glance at who responded how.

---

## Tools in the main window

### M+ Utility Row

The compactly stacked M+ layout keeps the full five-player roster clear of the leader-action row without increasing the window height. The portal grid sits 3 px above the BR/Lust and M+ timer row. Starting the demo for the first time after a reload keeps this same normal window height while the missing preview rows are created.

- **BR** — Battle Res charges and cooldown with icon, plus optional ready WAV when a charge returns
- **Lust** — Bloodlust/Heroism cooldown with icon and remaining time
- **M+ Timer** — `+3 / +2 / +1` cutoffs counting down live, plus death penalty; resets immediately when the key completes or is aborted

### Killtracker (Enemy Forces)

A bottom bar that shows your kill-count percentage:

- Calm **blue** while forces are open, **green** once 100% is reached; changes glide smoothly to the new value
- After a verified LFG invite target announce, a soft gold banner with a slow light sweep covers the row and shows the target dungeon and key level in the middle until the key starts; during the key they stay on the progress bar with the started key level
- **Key end banner:** when a key ends, a banner over the row says **timed** (green), **over time** (red), **abandoned** or **left the group** (grey). It ends after 60 seconds at the latest, earlier on a new key or a new group. `/isilive keyend timed|late|abandoned|left|off` previews it, and the demo tablet has a button for each banner
- During a pull, a light-blue section at the end of the fill shows **how much the current pull has added** (`+X.XX%`) — so you can see mid-pull whether it's enough
- When combat ends, the tracker refreshes Blizzard's live scenario progress immediately, so the last pull is counted before the next pull or boss engagement
- **Forces pace:** isiLive learns from your own completed keys how much enemy forces you had when each boss died (per season, dungeon, and boss kill order; the leanest run per route is kept). During the next key a thin tick on the bar marks the target for the next boss, and between pulls the pull text shows how far ahead (`+1.5%`) or short (`-3.2%`) you are. Can be turned off in **Display** settings
- **Time pace:** a badge on the right end of the killtracker bar says in one word whether the key makes it: `ON TIME 1:12` in green (the forecast finish is that far inside the time limit), `CLOSE 0:18` in yellow (within 30 seconds of the limit, either side) or `TOO SLOW 0:40` in red (past it). When you have already timed this dungeon on the same key level, the forecast comes from your gap to your slowest timed run there; without such a run from enemy forces and killed bosses. During a fight the value only moves on kills: the pull's time counts in full and every kill is credited at the tempo before the pull, so the badge keeps moving in long chain pulls without drifting. While a key runs, the bar shows no dungeon name, so forces and the badge have the whole bar. Can be turned off in **Display** settings
- **Time overlay on the forces bar:** a strip along the bottom of the killtracker bar shows the spent share of the time limit in the timer's colour; the gap to the forces fill is tinted green while forces lead and red while the clock leads. Follows the **Time pace** setting
- **Time to kill:** during a key fight your target shows roughly how long it will still live, in its nameplate health bar and as `TTK 18s` in the killtracker line. It is estimated from how fast the mob has lost health so far (bosses from the pull, other mobs from their first damage), measured at the last hit and counted down evenly in between, twice per second. It is an approximation; the settings entry explains the calculation. Can be turned off in **Display** settings

### Teleport Grid

All 8 season dungeon portals in one place:

- **Icon + short code** when ready (e.g. `MT`, `DAWN`)
- **Cooldown timer** when on cooldown, normalized to the current portal cooldown cycle
- **Account-wide unlock memory** from live-confirmed Blizzard spellbook results; after isiLive has observed a portal on one character, alts reuse that verified unlock. Returning dungeons have no level-90 gate, while explicitly marked new Midnight dungeons show the level requirement below 90
- **Highlight** when a portal becomes available
- **Highlight + gold border** on the right portal when you accept an LFG invite or create your own LFG listing for a dungeon

### Markers (for everyone)

Eight world-marker buttons: **Square, Triangle, Diamond, Cross, Star, Circle, Moon, Skull**. Anyone in the group can use them — not just the leader.

### Role icons = one-click marks

Click the **tank icon** in a roster row to put a **blue square** on that player. Click the **healer icon** for a **green triangle**. Works for everyone, not only the leader.

### Group leader buttons

Only enabled when you are the leader:
- **Ready Check**
- **Countdown 10s / Countdown 0s** (pull timers)
- **Reset Dungeons** (optional, off by default: Settings → Display → `M+: Reset button after a key`) — after a completed or abandoned key in a dungeon of the current season, the leader gets this button once outside the dungeon, for up to one hour. It resets all instances; it disappears as soon as the game confirms the reset (a failed reset, e.g. someone still inside, keeps it for a retry). In the **M** layout it sits below Mark-T/H, in **M+** it joins the toolbar row as a sixth (shorter) button; **H** and **V** do not show it. It is gone after a reload. Optionally isiLive names the reset dungeon in party chat (Chat Announcements → `Chat: Announce instance reset`, off by default). The full preview (`/isilive testall`) and the demo simulator (Key end tab) show the button without a key or group; a click there only prints a local notice and never resets anything.

### Share Keys

Posts everyone's keystone in group chat — yours first, then other isiLive users reply with their own. Your own post keeps the keystone clickable when Blizzard exposes a real `|Hkeystone:...|h` link or the verified keystone item hyperlink for item `180653`; if no real link exists, isiLive posts plain uncolored text instead of fabricating a chat link. The button has a 30-second cooldown after a real local share or successful peer request and keeps the remaining seconds visible during that lock; receiving clients also lock their button for 30 seconds whenever a valid peer request arrives, even if they have no key to post.

### Re-Sync

Forces a fresh sync round. Use it if someone's iLvl or key looks stuck. Asks compatible LibKeystone addons for their keys too. 10-second cooldown. Hidden in the compact vertical **V** layout.

---

## Mythic+ features

### Forces on mob tooltips

When you hover a mob during a key, the tooltip gains a line:

```
+3 progress (1.25% of 240)
```

That tells you how much that mob is worth and what fraction of the dungeon-total it represents — handy to decide whether a pull gets you over a threshold. Localized in all 5 supported languages (DE: `+3 Fortschritt (1,25% von 240)`).

The percent is computed from the bundled MDT-synced forces DB, **not** from Blizzard's `GetUnitCriteriaProgressValues` API directly. That API in 12.0+ protected contexts can return cumulative dungeon progress instead of the per-mob contribution; reading from the DB is deterministic and immune to that drift.

### Forces overlay on enemy nameplates

Default-on text over every hostile unit's nameplate during a key; Settings -> Nameplates can disable it or hide the remaining-needed suffix.

```
1.16%
```

Configurable: percent toggle, font size 8-24, position around the nameplate (LEFT/RIGHT/TOP/BOTTOM). Same DB-based source as the tooltip — deterministic mob contribution, never the cumulative progress.

The Settings preview uses the same formatter and anchor semantics as the live overlay. With Platynator, isiLive anchors to Platynator's visible health widget when that frame is present; otherwise it falls back to Blizzard-style healthbar anchors.

### Player stats box

An optional standalone stats box can be enabled in Settings. It is independent from the M+, H, and V layouts and can be moved separately.

- Shows the class-appropriate primary stat (`Str`, `Agi`, or `Int`) plus `Crit`, `Haste`, `Mast`, `Vers`, `Leech`, and `Speed` when Blizzard's live APIs provide those values; German uses the compact labels `Beweg`, `Krit`, `Tempo`, `Meist`, `Versa`, and `Haltb` for agility, critical strike, haste, mastery, versatility, and durability
- Uses short English labels only
- Uses the established fixed per-stat color palette for labels, values, percentages, and subtle row tints
- Values and percentages are right-aligned for compact scanning; the value column keeps a stable compact width for larger live stat values, including Stamina rows without a percent value, and the percent column fits values up to `(999.99%)`
- Can be locked, hidden, moved, and configured with separate background opacity and relative font size
- Starts disabled by default

Plater / Platynator users: a soft warning is shown in Settings if either is loaded. isiLive still renders when enabled and does not hard-disable itself; you can turn the overlay off there if you prefer an external addon script to own M+ forces text.

### Battle Res / Bloodlust chat announce

During an active key, every time someone in the group casts a Battle Res or starts Bloodlust, isiLive posts a short line:

```
Alice used BR
Bob started Bloodlust
```

You can turn either announce off in the settings. Non-isiLive group members won't see the message — it's shared only between isiLive users.

### Missed kick alert

Optional (off by default: **Display -> Kick: Missed kick alert**). When your own interrupt goes into the void, isiLive shows a short red **MISSED KICK** notice in the death-alert style. After your interrupt cast it waits briefly (0.03 s, pet kicks and Solar Beam 0.6 s) for any hostile cast on a nameplate, your target, focus or a boss to be interrupted; if none is, the kick counts as missed. Only that moment counts: who interrupted is not read (it is a protected value inside keys), so a teammate's kick at the same moment counts as a hit. A kick that comes after a teammate already interrupted the cast (an earlier frame than your cast) came too late and counts as missed. Only in combat and, by default, only in a running key (**Missed kick: only in a key**); never in raids. Kicks that still do something without a cast (Avenger's Shield, Axe Toss) never alert. **Missed kick: play a sound** adds a short sound on the selected sound channel. The simulation tablet (`/isilive sim`, action E6) previews the notice and sound without a key. The windows are start values and still need in-game calibration.

### Defensives column

One switch, on by default: **Display -> M+: Defensives column**. While a key runs, a compact cell with up to five defensives per player (externals first, then group cooldowns, then personal ones) takes the place of the DPS column; RIO gets a little narrower, the kick column stays. Outside a key you see DPS as before.

How to read it: a bright icon is ready, a grey icon with the seconds on it is on cooldown, a calm blue pulsing border marks a running buff (with its remaining time). Blue-grey seconds and a dark fill are an estimate for players without a live isiLive sync; a small light square in the top left corner marks every estimated icon, also a ready one. `?` means isiLive does not guess: two players could have cast it, or the talent could not be read. A small clock means the values are from before the key started and no longer update. Hover a row for the tooltip: every defensive of the player with its state and where the information comes from (own client, isiLive sync with its age, or estimated).

Where the values come from: your own cooldowns are drawn by the game. The game blocks addon chat from the key start, so nobody can share exact cooldowns inside a key: isiLive users share their defensives until then, and from there everybody else is an estimate from the buff start (1 to 3 seconds resolution). Limits of the estimate: cooldown reductions, resets and extra charges of other players are invisible, walking back into a ground effect restarts it, and a buff that runs only while the mouse is outside the game window is missed. The estimate is never used for anything but the display.

**Run focus:** while **Behavior -> Run focus during a key** is on, the defensives column and the estimate are hidden, because the run focus hides the roster in a key. Your own defensives are still shared with isiLive users in your group. The settings checkbox stays usable (it still switches the sharing) and its description tells you the column is hidden; turn the run focus off and the column is back at once. Nothing changes in raids. Existing installs are switched on once with this update (the column was off by default before); after that your choice holds. Demo action C14 (`/isilive sim`) previews a full row. **Experimental: not yet verified in a real key.**

### Pre-key group view

When you accept a Mythic+ LFG invite, the matching portal highlights and the center notice includes a clickable portal button from the verified listing activity. The accepted-invite notice shows dungeon, title, leader, and source rows. The dungeon row includes the key level when the level is available from the accepted context or as an exact `+N` in the verified LFG group title. The chat tells you which dungeon and level you joined, and the bottom M+ killtracker mirrors that verified target as a right-aligned dungeon + key-level label until the key starts. Raid LFG accepts stay silent because they are outside the Mythic+ target pipeline.

### Group Finder class-bonus hints

Optional Group Finder hints help you scan applicant and search-result rows for useful class buffs before you join a group or accept someone into your own listing. The goal is to answer one question quickly: **what does this group add for my current character that is actually useful and not already duplicated?**

- **Search result rows** show compact green plus texture markers directly inside the Blizzard row, independent of third-party class-badge addons.
- **Applicant rows** show language flags beside the applicant name and the same plus markers to the right of the class badge when that applicant offers a relevant non-utility group bonus.
- **Roster rows** show the same compact green plus markers directly next to the member name when the verified class/spec offers a relevant non-utility group bonus.
- **Tooltips** add localized bonus text per listed class/spec, so you can see which buffs created the marker score.
- **Relevance is player-aware:** physical, magic, intellect, attack-power, stamina, mastery, versatility, enemy-damage and universal damage bonuses are counted only when they matter for your current character profile.
- **Non-stacking bonuses are deduplicated:** two players with the same class buff count once per search result, so the marker score reflects coverage instead of duplicate noise.
- **Utility stays separate:** Battle Res, Bloodlust, PI, Devotion Aura, Atrophic Poison, Healthstone and similar utility notes may appear in tooltips, but they do not inflate the compact green plus score.
- **Plus scale:** 1 plus means one useful non-stacking buff, 2 plus signs mean two, 3 plus signs mean three, and 4 plus signs mean four or more.
- **Default-on setting:** **Display -> Group Finder: Buff rating plus signs**. The settings description shows the same fixed-size glossy green plus texture examples using `media/plus_bonus_green.tga`.

### Ghost rows after wipes / reloads

If the group breaks up or someone disconnects, their data stays visible as a greyed-out row. You can still see what spec/key they had. Joining a new group clears the old ghosts.

---

## Cards

isiLive's cards -- the accepted-invite and dungeon-entry cards, the portal navigator and the talent & loot check -- appear at the screen center as one stack that reads as a single card: one frame, one header with the isiLive mark, and a thin line between the sections. A new card slides in as a further section (group news on top, the talent & loot check below, the portal navigator at the bottom); showing the same card again just updates it in place. Closing a card fades it out and the cards below slide up into its place. Drag any card to move the whole stack; it returns to the center the next time a card appears.

Cards slide in from just above and fade out; the main window, the settings window and the simulation tablet fade in and out. Closing the main window in combat only fades it out -- it hides for real when combat ends, and its buttons cannot be clicked in between. The short death / Power Infusion / missed kick alerts keep their own punch effect. The simulation tablet shows all cards at once (Extras: *Card stack*) and plays every animation once (Extras: *Play animations*).

---

## Hotkeys

| Key | Action |
|---|---|
| `Ctrl + F9` | Toggle the main window |
| `Ctrl + Alt + F9` | Toggle demo mode (for testing without a group) |

Demo mode opens quietly: the window with a dummy group (including a ghost row),
the M+ timer and the demo simulator next to it. Nothing pops up and nothing
plays on its own. The simulator sorts every preview into six tabs in the order
of a real evening -- **Group**, **Before key**, **In key**, **Key end**,
**Alerts** and **Interface** -- plus a **Language** tab with one button per
language and per font (the current choice is marked blue; your saved language
and font come back when the demo ends). Every tab has a one-line description; hover a
button for what it does and its code. **Run full preview** at the top shows
everything at once, **Reset everything** at the bottom clears all previews.
Switches (ready check, Share Keys cooldown, key end banner, reset button,
resize grip, run focus, defensives) end with a second click. Nothing is sent to
chat or the group, and your saved settings come back when the demo ends.

## Slash commands

```
/isilive help         — show normal user commands
/isilive admin        — show administrative / support commands
/isilive settings     — open the isiLive configuration window
/isilive lock         — lock window position
/isilive unlock       — unlock window position
/isilive resetui      — recenter window and reset scale + opacity (asks for confirmation)
/isilive report       — create a bug report to send on the report page
```

### Bug reports

`/isilive report` (or **Settings → Support → Create bug report**) opens a
small window with the address of the report page
(https://byi77.github.io/isilive-report/) and the report text, already
selected: press Ctrl+C, open the page, paste and click **Send**. The report
contains the Lua error log and the runtime log, with every character name
replaced in game (`SELF` for you, `P1`, `P2`, ... for everyone else, `REALM`
for your realm). The page unpacks the text in your browser, shows exactly what
will be sent and mails it to the developer. Reports are only used to fix bugs;
nothing is counted or kept after the fix. For a useful runtime log, turn it on
with `/isilive log on` before reproducing the bug.

Administrative commands shown by `/isilive admin` include the full preview mode,
runtime / queue / Lua error logs, teleport, season (`/isilive s2d`),
Hearthstone toy, nameplate diagnostics, and binding checks. They are
intentionally kept out of the normal help list. Runtime-log capture starts
disabled at the `normal` level each session; retained diagnostics are capped
at 1500 entries, keep readable UTF-8 player and realm names, and filtered
tails search the complete retained buffer. Dumping a log with `tail` does not
write the dump back into the log.

### Debug window

`/isilive debug on` (or `/il debug on`) opens a debug window with the
administrative tools as buttons; `/isilive debug off` closes it and
`/isilive debug` toggles it. Each section shows its current state: perf
measurement (start, stop, mark, snapshot, automatic recording on/off, list,
clear; entries are named by their start time), runtime log (on/off, level, last 20, live, clear), probe mode,
queue debug, the Lua error log with the bug report, chat dumps (self test,
season, teleport, Hearthstone, DPS, Bloodlust, bindings) and the test modes.
Every button runs the same slash command you could type. A perf measurement
is only stored on Stop (the automatic recording on Snapshot or a mode change):
while one runs, the window warns that a `/reload` or logout loses it, and
**Speichern + Reload** stores it first and then reloads. The window is
labelled in German and, like the logs, is closed again after a reload.

### Probe mode (diagnostics)

`/isilive probe` (or `on` / `off` / `status`; without an argument it toggles)
switches on an opt-in probe mode that records read-only in-game API checks
into the runtime log, so nothing has to be typed as `/run` lines. The switch
is also in the configuration window under **Administrative → Probe mode**. It
is off by default and, like the runtime log, is switched off again on every
login and reload, so turn it on for each session you want to record.

Probe lines start with `[PROBE] event=...` and land in the same ring buffer as
the runtime log (`IsiLiveDB.runtimeLog` in
`WTF/Account/<account>/SavedVariables/isiLive.lua`, written on logout or
`/reload`). They are written even while the runtime log itself is off; turn on
`/isilive log on` as well if you also want the surrounding context lines.
`/isilive log tail 50 PROBE` shows the newest probe lines in chat.

What is recorded (never sent to chat or to other players):

- `event=meter` — damage meter readability (Overall and Current sessions,
  damage done and interrupts): between pulls in a key, at the key end and
  5 s later, and after the key once outside the instance or when a
  restriction lifts. Only counts and readable names/values; protected values
  are written as `secret`.
- `event=threat` — 2 s into each key pull: how many hostile nameplates
  answer `UnitThreatSituation` readably, per threat level, nil or secret, plus
  your own overall threat status (`self=`).
- `event=ready_check` — on each ready check: how many of your own buffs, their
  spell IDs or expiration times are masked, and both weapon enchant slots.
- `event=own_cast` — whether the spell ID and cast GUID of your own casts are
  readable (once per spell per key).
- `event=kick` — for every own interrupt: the missed-kick verdict, the time to
  the first hostile interrupt (or `none` within 1 s) and an interrupt seen
  shortly before your cast, also while the missed-kick alert is off.
- `event=chat_lockdown` — changes of the chat messaging lockdown at key
  start/end and combat edges.
- `event=restriction` — every addon restriction change with its type and state
  names.

Each probe has a per-key line budget (for example 30 meter snapshots,
60 threat samples, 80 kicks) and the meter is read at most once per 10 s per
moment; a reached budget writes one `event=cap_reached` line. With probe mode
off nothing is read and no timer is started.

`/isilive probe report` reads every `[PROBE]` line still in the runtime log
and prints one verdict per open question into your chat window (only for you,
also while probe mode is off): damage meter between pulls (K9), at the key end
and later after leaving (K11), nameplate and own threat in the key plus masked
`UnitCanAttack` answers (K6), own buffs and weapon enchant at the ready check
(K4), whether your interrupt spell IDs are readable, whether the chat lockdown
was seen in a key, kick timing with landed/missed counts and min/median/max ms
to the first hostile interrupt (K3), and the restriction changes seen. Each
verdict is `yes` (only readable answers), `no` (only masked answers),
`partly` (both) or `unknown` (no data), with the counts behind it, for example:

```
K9 damage meter between pulls readable: partly (3 snapshots, 1 secret)
K3 kick timing: 4 kicks, 1 landed, 2 missed, 0 excluded; ms to the first hostile interrupt min/median/max 100/100/400 (2 timed)
```

## Settings

isiLive has its own configuration window. Open it with `/isilive settings`,
the gear button in the main window's title bar, a right-click on the minimap
button or on the isiLive entry in the addon menu, or the isiLive button in the
ESC panel. In **Escape → Options → AddOns → isiLive** (also found by typing
"isiLive" into Blizzard's settings search) a button opens the same window.
Drag the window by its title bar; the position is saved. ESC or the × closes
it, and it also opens during combat. Everything takes effect immediately.
The fixed three-row section navigation stays visible while you scroll; select a
section to jump directly to its settings. The active section follows manual scrolling.

The search box in the title bar filters the window as you type: only the
matching options stay, each under its section heading, and the gaps close up.
It looks at option names, descriptions and English keywords, so `interrupt`,
`hearthstone` or `teleport` work in every language; several words must all
match, and case and accents do not matter. Sections without a hit are greyed
out in the navigation, and "No options match" tells you when nothing fits.
ESC in the search box clears the search, a second ESC closes the window;
closing the window always clears the search.

- **Beta** — current beta notice plus GitHub issue and CurseForge comment links
- **General** — language and default layout when opening isiLive
- **ESC Menu** — ESC shortcut panel toggle, Hearthstone travel shortcut selection, and verified Dalaran Hearthstone travel button
- **Display** — UI scale and background opacity with a live preview, the interface font (default, the client fonts, or the bundled Roboto with even-width digits that also covers Russian; the demo simulator (Language tab) previews every font and language with one click, without saving it), a display-only defaults action, player stats box controls, minimap button, Portal Navigator, killtracker forces pace, time pace and time to kill, the optional instance reset button after a key, the optional missed-kick alert (only in a key, sound), the defensives column (one switch for column, sync and estimate; on by default; the run focus hides only the column, sharing keeps running), Group Finder language flags and class-bonus hints
- **Behavior** — addon sync, lock main frame position, fade in combat, auto-show/hide triggers (show on login, auto-open on M+ queue, auto-open on key end, auto-close on key start, auto-close on leaving the group), run focus during a key, raid behavior status
- **Nameplates** — enable forces overlay, font size, position, percent toggle
- **Sounds** — lead transfer, full group, ready-check complete, incoming summon, Battle Res, Battle Res Ready, Bloodlust, Bloodlust Ready, Power Infusion received, pet stuck voice alert, group invite voice alert, removed-from-group voice alert, and tank/healer death alert; lead transfer, full group, ready-check complete, Battle Res, Bloodlust, aggro and missed kick each have a “Voice instead of effect” option (on by default); these alerts use bundled sound assets, the selected sound channel, and one-second protection against immediate identical repeats
- **Raid** — optional raid opt-ins for the incoming-summon alert (with its 5-second repeat), the pet-stuck voice alert, and the lead-transfer sound; all off by default, isiLive otherwise stays off in raids
- **Chat Announcements** — announce Battle Res / announce Bloodlust / announce an instance reset done through the isiLive button
- **Administrative** — Advanced Combat Logging, Blizzard Damage Meter reset, queue debug log, runtime log (capture toggles reset on reload while capped support logs remain available), probe mode (persistent, see [Probe mode](#probe-mode-diagnostics)), plus dedicated **Clear Queue Debug Log** / **Clear Runtime Log** buttons and reset actions
- **VIP Guest Settings** — mount sound mute toggles for Astral Aurochs, Grand Expedition Yak (mount and, separately, its two vendor voices), and Trader's Gilded Brutosaur, a default-off Bloodlust button debuff warning for verified BL class and pet buttons, then one line saying that the four Death Knight helpers are now in isiBlightfallTracker
- **Support** — create a bug report (copy window for the report page, same as `/isilive report`)

### Languages and translations

- User-facing text is localized through the locale tables.
- New built-in text is maintained in English and German first.
- Other prepared locales may temporarily use English fallback text outside the Settings panel until a translator updates them.
- Supported UI languages are English, German, French, Russian, and Turkish (Spanish, Portuguese, and Italian were removed; those clients fall back to English).
- Settings labels and descriptions are post-edited for the French, Russian, and Turkish locale tables; deterministic coverage prevents unmarked English fallback text in prepared Settings locales.
- Community translation pull requests are welcome; accepted translators are credited in the changelog.

### Auto-open defaults

- Open on joining a group — **on**
- Open when a key ends — **on**
- Close automatically when the key starts — **off** (separate toggle)
- Close automatically when leaving the group — **off** (separate toggle)
- Show on login/reload — **on** (except in raid groups)
- Raid groups hide the window completely and pause all background processing; if the window was open before raid mode, it reopens when the group returns to party size

---

## FAQ

**Why don't I see DPS after a run?**
DPS is read from Blizzard's own damage meter. If Blizzard hasn't finalized the session yet, isiLive briefly retries. Right after a key ends the client often still hides the meter values from addons; isiLive then keeps the run pending for up to 10 minutes and reads it again as soon as the addon restriction lifts or you are outside the dungeon (only the meter's Overall session, and only until you start a new key or enter combat again). Group members with isiLive get the late value automatically. If the damage meter has no data for a player (e.g. late joiner) or stays hidden, the DPS column stays empty rather than showing a guess.

**Why is the Key column empty for another player?**
They either don't have a keystone, or they don't have isiLive or a LibKeystone-compatible addon to share it.

**Why did my portal highlight disappear?**
You're already inside the dungeon, or the LFG queue was cancelled, or the group dissolved — any of those clears the highlight.

**Why is the main window gone in a raid?**
Raid groups (6+ members) are a hard-off state: UI hidden, background sync off. If the window was open before raid mode hid it, it comes back when the group drops to party size; if you had it closed, it stays closed.

**Why did the chat announce not fire?**
BR/Lust announce only fires during an active M+ key. Also check the Chat Announcements toggles in the settings.

---

## Links

- **Source code:** [github.com/byi77/isilive](https://github.com/byi77/isilive)
- **Bug reports / feature requests:** GitHub issues
- **Technical documentation:** [`docs/`](docs/)
- **Public season-change checklist:** [`docs/SAISON_WECHSEL.md`](docs/SAISON_WECHSEL.md)
- **Bundled asset provenance:** [`docs/ASSET_PROVENANCE.md`](docs/ASSET_PROVENANCE.md)

Also published on CurseForge and Wago — search for *isiLive*.
