# isiLive Release Changelog

Full changelog in the repository:
https://github.com/byi77/isilive/blob/main/docs/CHANGELOG.md

Current version: `0.9.562`.

Version 0.9.562: for WoW patch 12.1.7, no visible changes; the addon lists
only the current Retail patch, 12.1.5 is no longer listed.

Version 0.9.561: the Kick column shows "?" when a player's kick is unknown, "-"
only means no interrupt; estimated defensives carry a small corner square;
dark class, item level and score colours are easier to read; stats box
settings are translated and French and Turkish texts use their special
characters; one line replaces the four greyed-out Death Knight switches;
the What's new card has a clearer layout.

Version 0.9.560: maintenance with no visible changes; the TTK diagnostics
are saved only while the runtime log is on instead of in every fight, and a
debug window bundles the admin tools.

Version 0.9.559: the defensives column is on by default (still experimental,
not yet verified in a real key); a one-time card after login explains how to
read it. With run focus on, the column is hidden but your defensives are
still shared with isiLive users. The demo opens quietly and its tablet is
sorted into sections, with buttons for every language and font. Less work
per second for the defensives column.

Version 0.9.558: Roboto is a new optional interface font (Settings >
Display > Font) with digits of even width; it covers all five languages,
and in Russian it stays in place instead of switching to Arial Narrow.

Version 0.9.557: maintenance with no visible changes; isiLive moved off old
game function names Blizzard keeps only until the next expansion (kick
tracker, stats box, key sync and weapon oil check would otherwise stop), and
an LFG invite during a key or boss fight no longer risks an error.

Version 0.9.556: maintenance with no visible changes; the checks catch a
patch that gives a specialization more defensives than the column shows, and
the self test reports a missing icon font.

Version 0.9.555: the experimental defensives column (off by default) puts
the numbers on the icons, so each player shows up to five defensives;
estimated times are blue-grey instead of marked with "~", and demo action
C14 shows a full row. Not yet verified in a real key.

Version 0.9.554: the one-time What's new card waits until no other notice,
demo or key is running instead of replacing another hint.

Version 0.9.553: rework of the experimental defensives column, still off by
default and so far tested offline only, not yet verified in a real key. The
game draws your own cooldowns inside a key, the estimate for the others
catches externals cast on group members, shows approximate seconds (~) and a
"?" instead of guessing, and one switch controls the column, sharing and the
estimate. Also: the demo simulator tablet has its background back, and a
one-time card announces the voice alerts.

Version 0.9.552: kick statistics fix. A player no longer shows a 0 when a
pet kick without a known owner makes that 0 unproven. The known limits of
the experimental defensives column are documented.

Version 0.9.551: demo fixes at dungeon borders. Entering a dungeon from the
demo now runs the complete entry logic (sync, entry notices, window), and
leaving a dungeon ends a demo that was started inside it, so the next entry
counts as new again.

Version 0.9.550: voice announcements in one voice, and a defensives column.
The English alerts now use the same calm male voice as the German ones. Lead
transfer, group full, ready check complete, battle res used, Bloodlust, aggro
and missed kick speak a short line instead of their sound effect; on by
default, and "Voice instead of effect" under each sound toggle brings the
effect back. Aggro and missed-kick sounds stay off until you switch them on.
New, experimental and off by default (Settings > Display > M+: Defensives
column): a column for the group's defensives in place of DPS during a key. It
does not work reliably inside keys yet (the game hides the cooldowns there,
estimates can be wrong), so leave it off for real runs. Demo action C14
previews the column. Fixed: the kick column showed "-" after a key, the demo
started from a hidden window showed only you, and entering a dungeon did not
end the demo.

Version 0.9.531: the portal navigator shows its empty slots translated in
French, Russian and Turkish. Internally the automatic checks now run every
simulator scenario.

Version 0.9.530: the pace announce is gone. Since patch 12.0 the game blocks
addon chat while a key runs, so a click on the time pace badge could never post
its line; the badge itself stays. isiLive no longer tries to write to the group
chat while that block is active.

Version 0.9.529: maintenance release without visible changes. The self test
also reports a specialization isiLive does not know yet, so a new spec shows up
on patch day.

Version 0.9.528: maintenance release without visible changes. The automatic
checks now run every season through a simulated launch day and render every
layout of the portal navigator in all five languages.

Version 0.9.527: maintenance release without visible changes. A weekly check
now warns ahead of every WoW patch when isiLive needs a new interface number or
when a game function it uses changes on the test realm.

Version 0.9.526: /isilive selftest and /isilive errorlog work again (they
printed nothing or an empty log). The self test also checks interrupt spells
and the keystone item. The title band of the Modern design now reaches the top
edge of the window.

Version 0.9.525: ready for patch day and season start. If a patch removes an
event isiLive listens to, the rest of the addon keeps working. If Blizzard
starts a season isiLive does not know yet, the portals of the previous season
are no longer shown. A prepared season gets its mob percentages from launch
day. After every client update isiLive checks itself once and writes one chat
line only if something broke (details: /isilive selftest).

Version 0.9.522: tell your group the pace with one click: click the time pace
badge on the killtracker bar and isiLive posts one short English line to the
group chat, e.g. "KR +15 expected: INTIME - 1:12 spare. Go for it!", also in
combat. A what's new card after login introduces each new feature once.

Version 0.9.521: send a bug report in a few clicks: /isilive report (or
Settings > Support > Create bug report) shows the report page address and the
report text, ready to copy; paste it on the page and click Send. Character
names are replaced in game. Up / Down in the chat input now step through the
lines you sent, also after a reload. M0 and heroic groups of current-season
dungeons get the target dungeon and portal highlight, the season break is
shown calmly, and the addon is ready for patch 12.1.7.

Version 0.9.520: run focus now folds the window when the key countdown shows
5, as intended; before, it only folded at the very end of the countdown.

Version 0.9.519: run focus can fold up or down (Settings > Behavior > Run
focus edge) and can open the full window between pulls (Run focus: open out
of combat). An hourglass button in the title bar switches run focus on and
off. The window now always uses the M+ layout; the M+, H and V buttons are
gone.

Version 0.9.518: new run focus (Settings > Behavior, off by default). While a
key runs, the M+ window slides down to Battle Res, Bloodlust, the M+ timer and
the killtracker when the key countdown shows 5, and comes back after the key.
Try it without a key with demo action C13 or /isilive runfocus.

Version 0.9.517: isiLive tells you in chat when a group or guild member runs
a newer version, so you know an update is waiting on CurseForge (Settings >
Display > Update notice). The instance reset button now also appears after a
key the group walked out of.

Version 0.9.516: the time pace badge keeps moving during fights. It updates
on every kill at the pull's kill tempo instead of standing still until the
pull ends, so long chain pulls show the pace too.

Version 0.9.515: the roster shows each member's specialization as an icon
next to the role badge, in the same badge style with a rim in the role color.
The whole row moved left, so the name column is wider.

Version 0.9.513: all isiLive cards look alike: one width, one close button
for the whole stack, an opaque background and fewer rows (the invite card
shows dungeon, leader, way there and loadout). The demo mode shows DEMOMODE in
the title bar and ends by itself when you enter a dungeon or after five idle
minutes.

Version 0.9.512: the time pace badge is calm: ON TIME, CLOSE and TOO SLOW
only change after a pull or a boss kill and only with a clear margin, and the
word holds during the last boss. The consumable check now runs when you enter a dungeon
(not on the ready check) and checks your flask as well as your weapon oil. It
also warns about anything that ends within 40 minutes, so you can still renew
it before the key. Food and augment rune follow later. Off by default:
Settings > Display > Dungeon entry: consumable check.

Version 0.9.511: isiLive's main window is part of Blizzard's Edit Mode (Esc >
Edit Mode): move it there, change layout, scale and opacity in its dialog, and
every Edit Mode layout keeps its own position. All isiLive cards now stack at
the screen center as one card with one header and fade in and out; windows
fade too. New optional helpers: an AGGRO alert for non-tanks in a key, live
kick counts of the running key in the roster tooltip (on by default) and a
consumable check on ready checks (weapon oil). The kick column no longer cuts
`24/21` to `24...`, and a /reload inside a key fills the roster again.

Version 0.9.510: Hunters show their Bloodlust (BL) again in the LFG group
bonus and the roster tooltip, also when their specialization is not known yet
(search results, roster before inspect).

Version 0.9.509: the settings window has a search box: type a word and only
the matching options stay visible (English terms like "interrupt" work in every
language). After a key the roster tooltip also shows your missed kicks ("37 cast,
32 landed, 5 missed"). A finished key keeps its dungeon and level on the
killtracker bar again, the key end banner follows a language switch, and your
kick state reaches group members after a reload again.

Version 0.9.508: a new probe mode for diagnostics. `/isilive probe` (or
Settings > Administrative > Probe mode) makes isiLive write in-game API checks
during a key into its runtime log: damage meter readability, threat, own
interrupt spells, chat and addon restrictions and kick timing. Off by default.

Version 0.9.507: after a key the roster shows each member's kicks in the kick
column, like the DPS: `37/32` means 37 kicks cast and 32 that landed (group
members without isiLive show the landed number). The last-run DPS is filled in
again: isiLive now reads it once you are outside, because the game still hides
the values right at the key end. The missed kick warning now also counts a kick
that came after a teammate had already interrupted the cast.

Version 0.9.506: isiLive has its own settings window (`/isilive settings`,
the gear button or a right-click on the minimap button); typing "isiLive"
into Blizzard's settings search now finds it. A resize grip in the bottom-right
corner of the unlocked main window scales it, double-click returns to 100 %.
Two new optional helpers, both off by default: an instance reset button for
the group leader after a key, and a short MISSED KICK warning when your
interrupt hit nothing. The demo shows all of it.

Version 0.9.505: with Plater the enemy forces percentage sits right next to
the health bar again instead of offset to the top left, and it stays there
after you change its position in the settings. The X and Y offsets now also
move the text towards the bar; your current position is kept. The time pace
badge is half transparent, so the forces fill shows through.

Version 0.9.504: the killtracker shows at a glance whether the key makes it:
a badge reads ON TIME (green), CLOSE (yellow) or TOO SLOW (red) with the
margin to the time limit. During a fight it turns grey with a pause sign, so
you see the value is frozen until the pull's kills are counted. A running key
no longer shows the dungeon name on the bar.

Version 0.9.503: the forces and time forecast in a key start from fresh values
for all eight season dungeons, until your own learned routes and runs take
over.

Version 0.9.502: the talent and loot check card highlights your active
loadout and loot spec again (gold frame and label, in both designs), and the
reset confirmation no longer leaves its style on other game dialogs after a
design switch.

Version 0.9.501: bug fixes from an audit. Power Infusion calls from group
members no longer cause an error, the M+ timer comes back after you walk out of
a running key and back in, the minimap button keeps its position after a
reload, the window lock is restored on login, and the simulation tablet no
longer leaves demo data behind in real play.

Version 0.9.500: isiLive is now also listed in the addon menu behind the
minimap's addon button: left click opens or closes the window, right click
opens the settings. This release ships everything since 0.9.477, including
the new Modern design.

Version 0.9.479: Modern is now the isiLive design for everyone. Every user is
switched to it once on the next start; you can still go back under Settings >
General > Design or with `/isilive design classic`, and the switch now applies
at once (during combat after `/reload`). Modern gets rounded windows, cards and
buttons with a soft shadow, round Battle Res and Bloodlust icons, a calmer
ready check and a symmetric layout. The window now keeps the same margin on
both sides and even gaps between its blocks, in Classic as well.

Version 0.9.478: a new optional Modern design for the isiLive window, chosen
under Settings > General > Design or with `/isilive design modern` (takes
effect after `/reload`). It brings calm graphite surfaces, borderless buttons,
portal tiles with readable short codes, a timer that leads with the elapsed
time and shows only the chest level still in reach, and a glassy forces bar.
Classic stayed exactly as before.

Version 0.9.477: voice announcements follow the isiLive language instead of the
game client, and switching the language takes effect at once without a reload.
The download is much smaller: documentation screenshots are no longer packed
and the English announcements ship as compact Ogg files.

Version 0.9.476: the killtracker bar no longer runs ahead during a pull and falls
back afterwards; the pull is now coloured inside the real forces. The time pace
turns red only when the forecast finish is past the time limit. Banner text is
white, and the row label reads `M+Tracker`.

Version 0.9.475: the M+ killtracker shows how a key ended as a banner over the
whole row: timed, over time, abandoned or group left, for up to 60 seconds. The
pre-key dungeon and key level use the same banner style, in gold. The demo has
a button for every banner.

Version 0.9.474: isiLive texts, dungeon names and abbreviations follow the
isiLive language instead of the game client: German in German, English in every
other language. Open cards switch at once, also in the demo.

Version 0.9.473: the time forecast now combines the whole run and the last four
minutes, so one big pull no longer swings it. If you tank, your own tanked runs
set the forces targets.

Version 0.9.472: forces targets start with measured values on seven of the eight
season dungeons, until you have runs of your own.

Version 0.9.471: the killtracker shows how much enemy forces are still needed
before the next boss ("Needs x% more in this section", next to the TTK), also
during a pull. Start values work before you have runs of your own, the last
section always targets 100%, ticks mark all coming sections, and the display
survives a reload.

Version 0.9.470: audit fixes across sync, roster, key history, inspect, talent
and loot check and LFG targets. With sync off, isiLive no longer posts your key
when a group member asks for it. Devourer counts as Intellect and magic damage
in the LFG bonus check.

Version 0.9.469: the talent and loot check writes its steps (dungeon entry,
switches, commit result, OK) into the runtime log.

Version 0.9.468: the talent and loot check shows your active loadout and
loot spec without a verdict; which saved loadout is right is your call. The
accepted-invite card lists Talents and Loot under Loadout, the loadout name in
gold.

Version 0.9.467: the talent and loot check reads at a glance (one line per check
with a tick or cross on the accepted-invite card), counts a talent switch only
once it has gone through and flags unsaved talent changes; the portal hint is
shorter, and the simulation tablet shows every card with your real data.

Version 0.9.466: redesigned center notice cards. A header band with a
coloured category chip and the isiLive mark, quieter field rows, a calm
pulsing warning strip and a framed portal tile; the portal navigator uses the
same header.

Version 0.9.465: item level and Mythic+ rating in the roster are coloured by
season tier; item levels arrive faster (other addons' inspects are reused,
Details! users are read via LibOpenRaid), and isiLive no longer inspects while
your own inspect window is open.

Version 0.9.464: new talent and loot check before the key. Entering a
season dungeon in a group shows your talent loadout and loot spec next to
what you confirmed for that dungeon and spec, with one-click switches; a
full match is a green chat line, and the accepted-invite card gets a
"Loadout" row.

Version 0.9.463: the killtracker keeps the dungeon and key level on its bar
after you enter the dungeon, while the key runs and after it ends, until you
leave the dungeon.

Version 0.9.462: the paused time pace keeps its green or red colour from before
the pull instead of turning grey.

Version 0.9.461: the paused time pace reads "Pause" in front of the value,
and the setting description explains the fight pause.

Version 0.9.460: the killtracker time pace holds its value during a fight,
dimmed grey, and updates once the pull's kills are counted.

Version 0.9.459: an accepted LFG invite keeps its dungeon in the window and
the chat line, also with several open applications or when accepted in combat;
a /reload during the demo no longer switches the nameplate forces display.

Version 0.9.458: before the key the killtracker bar glows gold with a light
sweep and the pulsing target dungeon and key level; during the key the
dungeon stays on the progress bar.

Version 0.9.457: the killtracker shows `100%` cleanly, time pace sits on
the bar as a +/- delta, and the target dungeon pulses until the key starts.

Version 0.9.456: safer sync retries and payload validation, reliable key-owner
selection, inspect retries without lost stats, and stricter TTK combat/target state.

Version 0.9.455: reliable forces/time pace learning, TTK recovery
after reload or enabling during a fight, raid suppression, and stable larger
TTK nameplate text.

Version 0.9.454: Battle res, Bloodlust and Power Infusion calls from group
members on another realm reach you again; a fresh install starts in your game
language. The source code is no longer open source (free to use, not to copy).

Version 0.9.453: spent time and the forces/time gap on the killtracker bar;
time to kill inside the target's health bar, for important enemies only.

Version 0.9.452: the invite card shows a sharp dungeon picture from the
Adventure Guide instead of the blurry, enlarged teleport icon.

Version 0.9.451: time to kill for your target above its nameplate and in the
killtracker line, plus a time-pace line that tells you whether the key is on
time.

Version 0.9.450: the "Target dungeon" chat line no longer repeats when you
enter the dungeon.

Version 0.9.449: sharper, modern language flags and new
role badges (tank, healer, damage) that match the isiLive look.

Version 0.9.448: the invite navigation shows only the zone and, when the
portal room has a portal there, a second line to use it.

Version 0.9.447: the navigation row of the accepted-invite card is visible
again; center cards show up to six rows.

Version 0.9.446: the 60-second Bloodlust-ready reminder gets a sound preview
in the settings; the demo mode shows the invite navigation row, isiLive
markers on group members and spec-accurate bonus markers.

Version 0.9.445: the accepted-invite card shows where the dungeon is (zone,
entrance coordinates, portal room hint); Group Finder best matches the Blizzard
Mythic+ tab; long roster names keep their markers visible.

Version 0.9.444: ten German voice alerts now share one clear male voice and
consistent loudness; existing effects have matching loudness. Compact Ogg
files replace the German WAV recordings. English voice recordings are unchanged.

Version 0.9.443: clearer, consistent spec short labels in the roster.

Version 0.9.442: leaner, more useful diagnostic logs for bug reports; logging
off costs no extra work.

Version 0.9.441: your own dungeon best in Group Finder, new bonus and isiLive
markers, and a Bloodlust lockout follow-up.

Version 0.9.440: the Bloodlust timer and all Bloodlust alerts work inside keys again.

<!-- highlights-reviewed-for: 0.9.562 -->

Highlights:
- **Easier to read.** The Kick column shows "?" when a kick is unknown, "-"
  only means no interrupt. Dark class, item level and score colours are
  lighter. French and Turkish texts use their special characters.
- **Defensives column, now on by default (experimental).** While a key runs
  the Def column replaces DPS: up to five defensives and externals per
  player, bright = ready, grey with seconds = cooldown, blue frame = active,
  blue-grey and a small corner square = estimate for players without
  isiLive. Run focus hides it but
  keeps sharing yours. Not yet verified in real keys; demo action C14 previews
  it, Display > M+: Defensives column switches it.
- **Roboto interface font.** Optional font with digits of even width, for
  all five languages including Russian.
- **Voice announcements in one voice.** English and German alerts share
  one calm male voice and speak a short line instead of an effect (on by
  default, "Voice instead of effect" brings the effect back).
- **Ready for patch day and season start.** After every client update
  isiLive checks itself once and tells you in chat only if something broke
  (details: /isilive selftest).
