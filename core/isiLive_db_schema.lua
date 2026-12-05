local _, addonTable = ...

addonTable = addonTable or {}

-- Centralized schema + migration framework for IsiLiveDB.
--
-- Two orthogonal concerns:
--   1. SCHEMA describes the CURRENT shape of IsiLiveDB. Sanitize() validates
--      every read-relevant field, fills missing defaults, repairs wrong types,
--      clamps out-of-range numbers, resets invalid enums.
--   2. MIGRATIONS holds versioned step functions that transform older shapes
--      into the current shape (renames, removals, type changes, splits).
--      Stamped via db.__schemaVersion; each step runs at most once per user.
--
-- Lifecycle: called once from HandleAddonLoadedEvent in
-- logic/isiLive_event_handlers_runtime.lua, AFTER WoW restored IsiLiveDB but
-- BEFORE any live module reads from it. This is the only legitimate
-- mutation-on-load entry point; per-field defensive defaults at read sites
-- can be removed (see logic/isiLive_event_handlers_runtime.lua position +
-- uiScale fallbacks for the canonical examples).
--
-- IMPORTANT: the sanitizer NEVER deletes unknown fields. Old versions or
-- manual user edits may leave fields the current schema does not know about;
-- preserving them across a /reload prevents data loss when a future schema
-- bump migrates them. Removals always go through MIGRATIONS, never via
-- silent drop.
local DBSchema = {}
addonTable.DBSchema = DBSchema

-- Bump every time MIGRATIONS gains a new step.
local LATEST_SCHEMA_VERSION = 6
-- Distance of the nameplate forces text from the bar at offset 0. Must match
-- ANCHOR_GAP in ui/isiLive_mob_nameplate.lua (used by migration 6).
local NAMEPLATE_ANCHOR_GAP = 8
local FRAME_ANCHOR_POINTS = {
  "TOPLEFT",
  "TOP",
  "TOPRIGHT",
  "LEFT",
  "CENTER",
  "RIGHT",
  "BOTTOMLEFT",
  "BOTTOM",
  "BOTTOMRIGHT",
}

-- Migrations transform db FROM version (key-1) TO version (key). Only steps
-- with key > db.__schemaVersion run. Each step is responsible for ONE atomic
-- transition (e.g. "renamed showDpsColumn -> showDpsBar in v0.9.211").
--
-- New steps go at the bottom; never re-key an existing step (would cause
-- duplicate migration on already-upgraded users).
--
-- Step signature:
--   function(db, log)
--     -- mutate db; call log("...message...") for each correction.
--     -- return true when the migration changed the db.
--   end
local MIGRATIONS = {
  -- [2] = function(db, log)
  --   if db.showDpsColumn ~= nil then
  --     db.showDpsBar = db.showDpsColumn == true
  --     db.showDpsColumn = nil
  --     log("migrated showDpsColumn -> showDpsBar")
  --     return true
  --   end
  -- end,
  [2] = function(db, log)
    if
      db.autoCloseMainFrame == true
      and rawget(db, "autoCloseOnKeyStart") == nil
      and rawget(db, "autoCloseOnSoloChange") == nil
    then
      db.autoCloseOnKeyStart = true
      db.autoCloseOnSoloChange = true
      db.autoCloseMainFrame = false
      log("migrated autoCloseMainFrame -> autoCloseOnKeyStart/autoCloseOnSoloChange")
      return true
    end
    return false
  end,
  [3] = function(db, log)
    if rawget(db, "vipAstralAurochsSoundEnabled") == nil then
      return false
    end
    if rawget(db, "vipAstralAurochsSoundMuted") == nil then
      db.vipAstralAurochsSoundMuted = db.vipAstralAurochsSoundEnabled == false
    end
    db.vipAstralAurochsSoundEnabled = nil
    log("migrated vipAstralAurochsSoundEnabled -> vipAstralAurochsSoundMuted")
    return true
  end,
  -- The reduced-motion checkbox left the settings; a stored `true` would
  -- otherwise stay on with no way to switch it off.
  [4] = function(db, log)
    if rawget(db, "reduceMotion") ~= true then
      return false
    end
    db.reduceMotion = false
    log("reset reduceMotion: setting no longer offered")
    return true
  end,
  -- Modern became the default design (2026-11-03, rule 233); every user is
  -- moved to it once, also with a stored Classic choice. A later switch back
  -- to Classic is kept, because this step never runs again.
  [5] = function(db, log)
    -- Nothing stored yet: the schema default (Modern) fills it in.
    local stored = rawget(db, "uiDesign")
    if stored == nil or stored == "modern" then
      return false
    end
    db.uiDesign = "modern"
    log("migrated uiDesign -> modern (one-time switch to the new default design)")
    return true
  end,
  -- The nameplate forces text used to clamp its offset to at least the 8 px
  -- gap on the side it sits (RIGHT: x >= 8, LEFT: x <= -8, TOP: y >= 8,
  -- BOTTOM: y <= -8), so offsets towards the bar had no effect. Since
  -- 2026-11-07 the gap is the distance at offset 0 and the offset is added on
  -- top. This step rewrites stored offsets so every save keeps exactly the
  -- position it showed before.
  [6] = function(db, log)
    local position = rawget(db, "mobNameplatePosition")
    if position == nil then
      position = "RIGHT"
    end
    local field, sign
    if position == "RIGHT" then
      field, sign = "mobNameplateXOffset", 1
    elseif position == "LEFT" then
      field, sign = "mobNameplateXOffset", -1
    elseif position == "TOP" then
      field, sign = "mobNameplateYOffset", 1
    elseif position == "BOTTOM" then
      field, sign = "mobNameplateYOffset", -1
    else
      return false
    end
    local stored = rawget(db, field)
    if type(stored) ~= "number" then
      return false
    end
    local converted
    if sign > 0 then
      converted = math.max(stored, NAMEPLATE_ANCHOR_GAP) - NAMEPLATE_ANCHOR_GAP
    else
      converted = math.min(stored, -NAMEPLATE_ANCHOR_GAP) + NAMEPLATE_ANCHOR_GAP
    end
    if converted == stored then
      return false
    end
    db[field] = converted
    log(
      string.format(
        "migrated %s %s -> %s (nameplate gap now added to the offset)",
        field,
        tostring(stored),
        tostring(converted)
      )
    )
    return true
  end,
}

-- ----------------------------------------------------------------------
-- Schema definition.
--
-- Field shape:
--   { type = "boolean" | "number" | "string" | "table",
--     default = <value> | function() return <value> end,
--     min = <number>,            -- for type="number"; clamped (not reset)
--     max = <number>,            -- for type="number"; clamped
--     wrap = <number>,           -- for type="number"; folded into [0, wrap)
--                                -- before min/max apply (angles)
--     enum = { "a", "b", ... },  -- for type="string"; reset on mismatch
--     fields = { ... }           -- for type="table"; recursive sub-schema
--   }
--
-- Defaults that are tables MUST be functions (otherwise every fresh-install
-- user shares the same mutable reference, which causes random churn).
-- ----------------------------------------------------------------------
local SCHEMA = {
  -- Frame anchor + size persistence.
  position = {
    type = "table",
    default = function()
      return { point = "CENTER", relativePoint = "CENTER", x = 0, y = 0 }
    end,
    fields = {
      point = { type = "string", default = "CENTER", enum = FRAME_ANCHOR_POINTS },
      relativePoint = { type = "string", default = "CENTER", enum = FRAME_ANCHOR_POINTS },
      x = { type = "number", default = 0 },
      y = { type = "number", default = 0 },
    },
  },
  statsBoxPosition = {
    type = "table",
    default = function()
      return { point = "CENTER", relativePoint = "CENTER", x = 320, y = 120 }
    end,
    fields = {
      point = { type = "string", default = "CENTER", enum = FRAME_ANCHOR_POINTS },
      relativePoint = { type = "string", default = "CENTER", enum = FRAME_ANCHOR_POINTS },
      x = { type = "number", default = 320 },
      y = { type = "number", default = 120 },
    },
  },
  -- Own config window (ui/isiLive_config_window.lua, rule 237).
  configWindowPosition = {
    type = "table",
    default = function()
      return { point = "CENTER", relativePoint = "CENTER", x = 0, y = 0 }
    end,
    fields = {
      point = { type = "string", default = "CENTER", enum = FRAME_ANCHOR_POINTS },
      relativePoint = { type = "string", default = "CENTER", enum = FRAME_ANCHOR_POINTS },
      x = { type = "number", default = 0 },
      y = { type = "number", default = 0 },
    },
  },
  uiScale = { type = "number", default = 1.0, min = 0.5, max = 2.0 },
  -- Blizzard Edit Mode (rule 243): integration switch (Pattern A), one
  -- snapshot of position / uiScale / rosterLayoutMode per Edit Mode layout
  -- name (validated again on read by ui/isiLive_edit_mode.lua) and the layout
  -- the live values belong to ("" = none yet).
  editModeIntegration = { type = "boolean", default = true },
  editModeLayouts = {
    type = "table",
    default = function()
      return {}
    end,
    maxMapEntries = 100,
  },
  editModeActiveLayout = { type = "string", default = "" },
  -- Selected UI font family. Free-form on purpose: the value is a key from
  -- UICommon.GetFontChoices(), which grows with whatever font pool the client
  -- has loaded, so an enum here would reject valid picks. An unknown key
  -- resolves to nil at render time and falls back to the template font.
  uiFontFamily = { type = "string", default = "" },
  bgAlpha = { type = "number", default = 0.5, min = 0.0, max = 1.0 },
  reduceMotion = { type = "boolean", default = false },
  lockMainFramePosition = { type = "boolean", default = true },
  statsBoxEnabled = { type = "boolean", default = false },
  statsBoxLocked = { type = "boolean", default = false },
  statsBoxBgAlpha = { type = "number", default = 0.0, min = 0.0, max = 1.0 },
  statsBoxFontSizeOffset = { type = "number", default = 0, min = -3, max = 3 },
  statsBoxDisplayMode = { type = "string", default = "both", enum = { "both", "value", "percent" } },
  statsBoxShowLeech = { type = "boolean", default = true },
  statsBoxShowSpeed = { type = "boolean", default = true },
  statsBoxShowDurability = { type = "boolean", default = false },
  statsBoxShowStamina = { type = "boolean", default = false },
  statsBoxShowAvoidance = { type = "boolean", default = false },

  -- Locale + addon-level toggles.
  -- A fresh install follows the client language. Sanitize runs before
  -- ADDON_LOADED resolves the stored tag, so a fixed "enUS" here used to win
  -- over the client locale for every new user; ADDON_LOADED maps clients
  -- without an isiLive translation (esES, ptBR, itIT, ...) to enUS.
  locale = {
    type = "string",
    default = function()
      local getLocale = rawget(_G, "GetLocale")
      if type(getLocale) == "function" then
        local ok, clientLocale = pcall(getLocale)
        if ok and type(clientLocale) == "string" and clientLocale ~= "" then
          return clientLocale
        end
      end
      return "enUS"
    end,
  },
  syncEnabled = { type = "boolean", default = true },

  -- Auto-show / auto-close behaviour.
  autoShowMainFrameOnStartup = { type = "boolean", default = true },
  -- Legacy single-toggle; superseded by the two split fields below. Kept in
  -- the schema so versioned migrations can detect and clear old saves.
  autoCloseMainFrame = { type = "boolean", default = false },
  autoCloseOnKeyStart = { type = "boolean", default = false },
  autoCloseOnSoloChange = { type = "boolean", default = false },
  autoOpenMainFrameOnKeyEnd = { type = "boolean", default = true },
  autoOpenOnQueue = { type = "boolean", default = true },

  -- Combat behaviour.
  combatFadeMM = { type = "boolean", default = false },
  raidTransitionBehavior = { type = "string", default = "hide", enum = { "hide" } },

  -- Roster layout / appearance.
  rosterLayoutMode = {
    type = "string",
    default = "compact_main_horizontal",
    enum = { "expanded", "compact_vertical", "compact_horizontal", "compact_main_horizontal" },
  },
  rosterDefaultLayoutMode = {
    type = "string",
    default = "compact_main_horizontal",
    enum = { "last_used", "expanded", "compact_vertical", "compact_horizontal", "compact_main_horizontal" },
  },
  -- Visual design of the isiLive UI (ui/isiLive_ui_common.lua DESIGNS).
  -- Applied after ADDON_LOADED; a change applies at once outside combat.
  -- Migration step 5 moves every user to Modern once.
  uiDesign = { type = "string", default = "modern", enum = { "classic", "modern" } },
  nameMaxChars = { type = "number", default = 10, min = 5, max = 20 },
  teleportColumns = { type = "number", default = 4, min = 2, max = 6 },

  -- ESC menu strips.
  showEscPanel = { type = "boolean", default = true },
  showPortalNavigator = { type = "boolean", default = true },
  hearthstoneChoice = { type = "string", default = "random" },

  -- Minimap button.
  showMinimapButton = { type = "boolean", default = false },
  -- The drag handler stores atan2 degrees (-180..180). Wrapping keeps an angle
  -- saved below the minimap's horizontal axis instead of clamping it to 0.
  minimapAngle = { type = "number", default = 225, min = 0, max = 360, wrap = 360 },

  -- LFG flags + tooltip flags.
  lfgFlagsEnabled = { type = "boolean", default = true },
  lfgGroupBonusesEnabled = { type = "boolean", default = true },
  tooltipFlagsEnabled = { type = "boolean", default = true },
  acceptedInviteNoticeEnabled = { type = "boolean", default = true },
  groupJoinNoticeEnabled = { type = "boolean", default = true },
  versionNoticeEnabled = { type = "boolean", default = true },
  -- What's new (rule 256): ID of the last feature card shown; "" until the
  -- first card. Not a setting, never reset by the user.
  whatsNewSeen = { type = "string", default = "" },
  -- Rule 261: client build the patch-watch self test last ran for.
  selftestBuild = { type = "string", default = "" },
  -- Chat history (rule 253): Up / Down walk the sent lines; the last lines
  -- (oldest first) survive reloads. The module caps the list at 100.
  chatHistoryEnabled = { type = "boolean", default = true },
  chatHistoryLines = {
    type = "table",
    default = function()
      return {}
    end,
    maxMapEntries = 200,
  },
  runFocusEnabled = { type = "boolean", default = false },
  runFocusAnchor = { type = "string", default = "bottom", enum = { "bottom", "top" } },
  runFocusExpandOutOfCombat = { type = "boolean", default = false },

  -- Mob nameplate / forces overlay.
  mobNameplateEnabled = { type = "boolean", default = true },
  mplusForcesEstimate = { type = "boolean", default = false },
  mobNameplateShowPercent = { type = "boolean", default = true },
  mobNameplateShowRemaining = { type = "boolean", default = false },
  mobNameplateRemainingDefaultMigrated = { type = "boolean", default = false },
  mobNameplateFontSize = { type = "number", default = 14, min = 8, max = 28 },
  mobNameplatePosition = {
    type = "string",
    default = "RIGHT",
    enum = { "LEFT", "RIGHT", "TOP", "BOTTOM" },
  },
  mobNameplateXOffset = { type = "number", default = 0, min = -200, max = 200 },
  mobNameplateYOffset = { type = "number", default = 0, min = -200, max = 200 },

  -- M+ killtracker forces pace (learned per-boss forces targets).
  forcesPaceEnabled = { type = "boolean", default = true },
  timePaceEnabled = { type = "boolean", default = true },
  ttkEnabled = { type = "boolean", default = true },
  ttkImportantOnly = { type = "boolean", default = true },

  -- Pre-key talent / loot spec check (game/isiLive_loadout_check.lua).
  loadoutCheckEnabled = { type = "boolean", default = true },

  -- Instance reset button after a key (logic/isiLive_instance_reset.lua).
  instanceResetButtonEnabled = { type = "boolean", default = false },
  instanceResetAnnounce = { type = "boolean", default = false },

  -- Missed-kick alert (game/isiLive_kick_tracker.lua, rule 236). The alert and
  -- its sound are opt-in (Pattern B); "only in a key" is Pattern A.
  missedKickAlertEnabled = { type = "boolean", default = false },
  missedKickOnlyInKey = { type = "boolean", default = true },
  missedKickSound = { type = "boolean", default = false },
  -- Aggro alert for non-tanks (rule 244), both Pattern B.
  aggroAlertEnabled = { type = "boolean", default = false },
  aggroAlertSound = { type = "boolean", default = false },
  -- Spoken line instead of the SoundKit once the sound is on (rule 266), Pattern A.
  missedKickVoiceEnabled = { type = "boolean", default = true },
  aggroAlertVoiceEnabled = { type = "boolean", default = true },
  -- Live kicks of the running key in the roster tooltip (rule 245), Pattern A.
  liveRunKicksEnabled = { type = "boolean", default = true },
  -- Ready-check consumable check (rule 246), Pattern B.
  consumableCheckEnabled = { type = "boolean", default = false },
  -- Defensive / external cooldowns of the group (rules 267-269), Pattern C:
  -- one switch for the column, the DEF sync and the estimate (user 2026-11-22),
  -- default on since 2026-12-04 (one-time switch below); effectively off while
  -- runFocusEnabled is on (DefensiveStore.IsFeatureEnabled).
  defensiveTrackerEnabled = { type = "boolean", default = true },
  -- One-time switch of defensiveTrackerEnabled to on (MigrateDBSettings).
  defensiveTrackerDefaultOnMigrated = { type = "boolean", default = false },

  -- Probe mode (logic/isiLive_probe_log.lua, rule 239): opt-in (Pattern B) and,
  -- like runtimeLogEnabled, reset to off on every load (ADDON_LOADED).
  probeLogEnabled = { type = "boolean", default = false },

  -- Sound cues.
  soundOutputChannel = { type = "string", default = "Master", enum = { "Master", "SFX" } }, -- sound-ok
  soundBattleResEnabled = { type = "boolean", default = true },
  soundBattleResReadyEnabled = { type = "boolean", default = true },
  soundBloodlustEnabled = { type = "boolean", default = true },
  soundBloodlustSoonEnabled = { type = "boolean", default = true },
  soundBloodlustReadyEnabled = { type = "boolean", default = true },
  soundBloodlustReadyReminderEnabled = { type = "boolean", default = true },
  soundPowerInfusionReceivedEnabled = { type = "boolean", default = true },
  soundPetStuckEnabled = { type = "boolean", default = true },
  soundGroupJoinEnabled = { type = "boolean", default = true },
  soundLeadEnabled = { type = "boolean", default = true },
  soundPortalAvailableEnabled = { type = "boolean", default = true },
  soundIncomingSummonLoopEnabled = { type = "boolean", default = true },
  soundGroupInviteEnabled = { type = "boolean", default = true },
  soundGroupInviteLoopEnabled = { type = "boolean", default = true },
  soundGroupRemovedEnabled = { type = "boolean", default = true },
  raidIncomingSummonSoundEnabled = { type = "boolean", default = false },
  raidPetStuckSoundEnabled = { type = "boolean", default = false },
  raidLeaderTransferSoundEnabled = { type = "boolean", default = false },
  soundReadyCheckCompleteEnabled = { type = "boolean", default = true },
  soundTankDiedEnabled = { type = "boolean", default = true },
  soundHealerDiedEnabled = { type = "boolean", default = true },
  soundOwnTankDiedEnabled = { type = "boolean", default = true },
  soundOwnHealerDiedEnabled = { type = "boolean", default = true },
  -- Spoken line instead of the effect (rule 266), Pattern A; keyed in the
  -- `voice` part of the sound registry entries.
  soundLeadVoiceEnabled = { type = "boolean", default = true },
  soundGroupJoinVoiceEnabled = { type = "boolean", default = true },
  soundReadyCheckCompleteVoiceEnabled = { type = "boolean", default = true },
  soundBattleResVoiceEnabled = { type = "boolean", default = true },
  soundBloodlustVoiceEnabled = { type = "boolean", default = true },
  deathAlertEnabled = { type = "boolean", default = true },
  vipAstralAurochsSoundMuted = { type = "boolean", default = false },
  vipGrandExpeditionYakSoundMuted = { type = "boolean", default = false },
  vipGrandExpeditionYakVendorSoundMuted = { type = "boolean", default = false },
  vipGildedBrutosaurSoundMuted = { type = "boolean", default = false },
  vipDkApocalypseHorseSoundMuted = { type = "boolean", default = false },
  vipDkSoulReaperWarningEnabled = { type = "boolean", default = false },
  vipDkPutrefyWarningEnabled = { type = "boolean", default = false },
  vipBloodlustDebuffButtonWarningEnabled = { type = "boolean", default = false },
  vipDkGhoulReminderEnabled = { type = "boolean", default = false },
  vipDkGhoulReminderPosition = {
    type = "table",
    default = function()
      return { point = "CENTER", relativePoint = "CENTER", x = 0, y = 200 }
    end,
    fields = {
      point = { type = "string", default = "CENTER", enum = FRAME_ANCHOR_POINTS },
      relativePoint = { type = "string", default = "CENTER", enum = FRAME_ANCHOR_POINTS },
      x = { type = "number", default = 0 },
      y = { type = "number", default = 200 },
    },
  },

  -- Combat-event chat announces.
  chatAnnounceBR = { type = "boolean", default = true },
  chatAnnounceLust = { type = "boolean", default = true },
  powerInfusionTextEnabled = { type = "boolean", default = true },

  -- Persistent runtime caches (open-shape tables: per-player keys -> values).
  -- maxMapEntries caps unbounded growth: when the count exceeds the cap, the
  -- sanitizer drops oldest-first by random eviction (see TrimMap). This is
  -- a panic-mode size guard, not a normal eviction policy. Realistic users
  -- should never hit these caps; if they do, something is wrong upstream
  -- and the trim event is logged loudly.
  rioBaseline = {
    type = "table",
    default = function()
      return {}
    end,
    maxMapEntries = 5000,
  },
  stats = {
    type = "table",
    default = function()
      return {}
    end,
    fields = {
      playerLastRunByCharacter = {
        type = "table",
        default = function()
          return {}
        end,
        maxMapEntries = 5000,
      },
    },
  },
  reloadRosterMirror = {
    type = "table",
    default = function()
      return {}
    end,
    maxMapEntries = 5000,
  },
  -- Learned forces-pace routes: forcesPace[seasonID][mapID].routes[routeKey].
  -- Keyed by season first, so the cap bounds the number of seasons kept; the
  -- per-dungeon route count is bounded by game/isiLive_forces_pace.lua, which
  -- also validates every route on read.
  forcesPace = {
    type = "table",
    default = function()
      return {}
    end,
    maxMapEntries = 20,
  },
  -- Slowest timed reference run per dungeon and key level:
  -- timePace[seasonID][mapID][keyLevel]. Keyed by season first like
  -- forcesPace; game/isiLive_time_pace.lua bounds the levels per dungeon and
  -- validates every entry on read.
  timePace = {
    type = "table",
    default = function()
      return {}
    end,
    maxMapEntries = 20,
  },
  -- Confirmed pre-key loadouts: loadoutCheck[characterGUID][specID][mapID] =
  -- { configID, configName, lootSpecID }. Keyed by character first; the module
  -- validates every entry on read.
  loadoutCheck = {
    type = "table",
    default = function()
      return {}
    end,
    maxMapEntries = 200,
  },
  verifiedAccountTeleportSpells = {
    type = "table",
    default = function()
      return {}
    end,
    maxMapEntries = 200,
  },

  -- Error-log ring buffer (always-on, capped by ErrorLog module's hard
  -- limit). Schema declaration ensures the field exists with a table
  -- default; the actual ring management lives in core/isiLive_error_log.lua.
  --
  -- arrayShaped matters here: core/isiLive_error_log.lua reads this field via
  -- ipairs / # / table.remove, so the generic pairs()-based map trim would
  -- punch holes and make the whole log invisible instead of bounding it.
  errorLog = {
    type = "table",
    default = function()
      return {}
    end,
    arrayShaped = true,
    maxMapEntries = 200, -- defensive: ErrorLog enforces 100; schema is the safety net
  },
}

-- Persisted runtime-debug fields are intentionally NOT in the schema:
--   queueDebug, runtimeLogEnabled, runtimeLogLevel
-- All three are reset (false / false / "normal") in HandleAddonLoaded
-- regardless of the saved value (logic/isiLive_event_handlers_runtime.lua).
-- Adding them here would just create churn since they get overwritten ms
-- later; the runtime-log module owns the level validation.
--
-- rosterCollapsed is a legacy key and must stay out of the schema: it is only
-- read (never written) in ui/isiLive_roster_panel.lua to derive savedLayoutMode
-- for databases written before the layout-mode rewrite. Adding it here would
-- resurrect it with a default on every repair pass. Note this is a different
-- pattern from the showDpsColumn -> showDpsBar rename, which uses a real
-- __schemaVersion migration step; a migration would be the cleaner home for
-- this fallback if it ever needs to do more than one boolean lookup.

local function ResolveDefault(schema)
  if type(schema.default) == "function" then
    return schema.default()
  end
  return schema.default
end

-- Bounds an ARRAY-shaped field (ring buffer) without breaking its contiguity.
--
-- The generic map trim below drops arbitrary pairs() keys, which is fine for
-- string-keyed maps but fatal for a list: dropping index 1 leaves a hole, and
-- every consumer that walks the field with ipairs() then sees zero entries
-- while # still reports the old length. core/isiLive_error_log.lua does
-- exactly that (ipairs + # + table.remove), so its whole ring would silently
-- disappear in the very corruption case this cap exists for.
--
-- Instead: collect the numeric indices in ascending order, drop the oldest
-- (lowest index = earliest appended) until the cap holds, and write the
-- survivors back as a dense 1..n list. Non-numeric keys are left untouched,
-- consistent with the "never delete unknown data" rule above. Holes that a
-- previous version already punched are repaired by the same pass.
local function CompactAndTrimArrayField(value, cap)
  local indices = {}
  for key in pairs(value) do
    if type(key) == "number" then
      indices[#indices + 1] = key
    end
  end
  table.sort(indices)

  local count = #indices
  local contiguous = true
  for i = 1, count do
    if indices[i] ~= i then
      contiguous = false
      break
    end
  end

  local removed = count > cap and (count - cap) or 0
  if removed == 0 and contiguous then
    return 0, count, false
  end

  local ordered = {}
  for i = 1, count do
    ordered[i] = value[indices[i]]
  end
  for i = 1, count do
    value[indices[i]] = nil
  end
  for i = removed + 1, count do
    value[i - removed] = ordered[i]
  end

  return removed, count, not contiguous
end

-- Recursively validates a single field. Self-heals via:
--   missing      -> default
--   wrong type   -> default + log
--   out-of-range -> clamp + log
--   bad enum     -> default + log
--   nested table -> recurse into fields sub-schema
local function ValidateField(parent, key, schema, log, path)
  local fullPath = path and (path .. "." .. key) or key
  local value = parent[key]

  -- Step 1: ensure the slot holds a value of the correct type.
  if value == nil then
    parent[key] = ResolveDefault(schema)
    log(string.format("filled missing %s with default", fullPath))
    value = parent[key]
  elseif type(value) ~= schema.type then
    log(string.format("reset %s: expected %s, got %s", fullPath, schema.type, type(value)))
    parent[key] = ResolveDefault(schema)
    value = parent[key]
  end

  -- Step 2: type-specific constraints.
  if schema.type == "number" then
    if value ~= value or value == math.huge or value == -math.huge then
      parent[key] = ResolveDefault(schema)
      log(string.format("reset %s: non-finite number", fullPath))
      value = parent[key]
    end
    if schema.wrap ~= nil then
      local wrapped = value % schema.wrap
      if wrapped ~= value then
        parent[key] = wrapped
        log(string.format("wrapped %s from %s to %s", fullPath, tostring(value), tostring(wrapped)))
        value = wrapped
      end
    end
    if schema.min ~= nil and value < schema.min then
      parent[key] = schema.min
      log(string.format("clamped %s from %s to min %s", fullPath, tostring(value), tostring(schema.min)))
    elseif schema.max ~= nil and value > schema.max then
      parent[key] = schema.max
      log(string.format("clamped %s from %s to max %s", fullPath, tostring(value), tostring(schema.max)))
    end
    return
  end

  if schema.type == "string" and schema.enum then
    local found = false
    for _, allowed in ipairs(schema.enum) do
      if value == allowed then
        found = true
        break
      end
    end
    if not found then
      parent[key] = ResolveDefault(schema)
      log(string.format("reset %s: %q not in enum", fullPath, tostring(value)))
    end
    return
  end

  -- Step 3a: enforce the size cap (panic-mode guard against unbounded
  -- growth). Two shapes, two eviction strategies:
  --   * arrayShaped -> CompactAndTrimArrayField keeps 1..n dense so ipairs /
  --     # consumers survive; drops the lowest indices (oldest appended).
  --   * everything else -> string-keyed map; counted via pairs() since
  --     ipairs() does not see string keys, and drops first-fit entries until
  --     at cap. Eviction order is intentionally arbitrary there (we just need
  --     to bound size, not preserve a specific ordering policy).
  if schema.type == "table" and schema.maxMapEntries and schema.arrayShaped then
    local removed, count, repaired = CompactAndTrimArrayField(value, schema.maxMapEntries)
    if removed > 0 then
      log(
        string.format("trimmed %s: removed %d entries (was %d, cap %d)", fullPath, removed, count, schema.maxMapEntries)
      )
    elseif repaired then
      log(string.format("compacted %s: reindexed %d entries after a sparse write", fullPath, count))
    end
  elseif schema.type == "table" and schema.maxMapEntries then
    local count = 0
    for _ in pairs(value) do
      count = count + 1
    end
    if count > schema.maxMapEntries then
      local toRemove = count - schema.maxMapEntries
      local removed = 0
      for k in pairs(value) do
        if removed >= toRemove then
          break
        end
        value[k] = nil
        removed = removed + 1
      end
      log(
        string.format("trimmed %s: removed %d entries (was %d, cap %d)", fullPath, removed, count, schema.maxMapEntries)
      )
    end
  end

  -- Step 3b: recurse into nested fields. Runs both for already-existing
  -- table values AND for tables that were just defaulted in step 1, so
  -- nested subfields get filled in a single pass.
  if schema.type == "table" and schema.fields then
    for fieldName, fieldSchema in pairs(schema.fields) do
      ValidateField(value, fieldName, fieldSchema, log, fullPath)
    end
  end
end

-- SavedVariables are attacker-adjacent in the sense that matters here: any
-- addon, any manual edit, any half-written file can leave a value of the wrong
-- shape behind. `tonumber` alone accepts negatives, fractions and infinities,
-- and the migration loop below counts up from whatever it gets -- a persisted
-- -1000000000 turns the next login into a billion iterations before the UI
-- appears. Anything that is not a whole number inside the known version range
-- is treated as "unversioned" and migrated from scratch, which is the correct
-- reading of a corrupted stamp anyway.
--
-- Values above the latest known version stay untouched on purpose: that is a
-- database written by a newer client, and the caller's own early return leaves
-- it alone rather than migrating it backwards.
local function ResolveStoredSchemaVersion(db, log)
  local raw = tonumber(db.__schemaVersion)
  if raw and raw == math.floor(raw) and raw >= 0 then
    return raw
  end
  if db.__schemaVersion ~= nil then
    log(string.format("reset unusable __schemaVersion %s to 0", tostring(db.__schemaVersion)))
  end
  return 0
end

local function ApplyMigrations(db, log)
  local from = ResolveStoredSchemaVersion(db, log)
  if from >= LATEST_SCHEMA_VERSION then
    return 0
  end
  local applied = 0
  for v = from + 1, LATEST_SCHEMA_VERSION do
    local migration = MIGRATIONS[v]
    if type(migration) == "function" then
      if migration(db, log) == true then
        applied = applied + 1
      end
    end
  end
  db.__schemaVersion = LATEST_SCHEMA_VERSION
  return applied
end

--- Sanitizes the IsiLiveDB table in-place.
---@param db table The IsiLiveDB SavedVariables table (must be a table).
---@param logFn? fun(message: string) Optional callback for each correction message.
---@return integer corrections
---@return integer migrationsApplied
function DBSchema.Sanitize(db, logFn)
  if type(db) ~= "table" then
    return 0, 0
  end

  local corrections = 0
  local log = function(message)
    corrections = corrections + 1
    if type(logFn) == "function" then
      logFn(message)
    end
  end

  local migrationsApplied = ApplyMigrations(db, log)

  for fieldName, fieldSchema in pairs(SCHEMA) do
    ValidateField(db, fieldName, fieldSchema, log, nil)
  end

  return corrections, migrationsApplied
end

--- Returns the latest schema version stamped by Sanitize.
---@return integer
function DBSchema.GetSchemaVersion()
  return LATEST_SCHEMA_VERSION
end

--- Returns the field names known to the current schema (for static gates).
---@return table<string, true>
function DBSchema.GetKnownFieldNames()
  local names = {}
  for fieldName in pairs(SCHEMA) do
    names[fieldName] = true
  end
  return names
end

return DBSchema
