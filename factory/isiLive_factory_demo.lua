local _, addonTable = ...
addonTable = addonTable or {}

local FI = addonTable._FactoryInternal or {}
addonTable._FactoryInternal = FI

local FactoryDemo = {}
FI.FactoryDemo = FactoryDemo

-- Test harnesses may load this file without Validators; treat nothing as secret there.
local IsSecretValue = addonTable.Validators and addonTable.Validators.IsSecretValue
  or function(_value)
    return false
  end

-- Card triggers with live builders and real player data, see
-- isiLive_factory_demo_cards.lua.
local function Cards()
  return FI.FactoryDemoCards or {}
end

local DEMO_FEATURE_NIL = {}
local DEMO_FEATURE_NON_MYTHIC_NOTICE_DELAY_SECONDS = 8
local DEMO_FEATURE_READY_CHECK_HOLD_SECONDS = 20
-- Simulated M+ run: 13 minutes in; the limit comes from the target dungeon.
local DEMO_TIMER_ELAPSED_SECONDS = 780
local DEMO_TIMER_DEFAULT_LIMIT_SECONDS = 1800
local DEMO_FEATURE_SHARE_KEYS_COOLDOWN_SECONDS = 18
local SIMULATION_TABLET_SHARE_KEYS_COOLDOWN_SECONDS = 30
local DEMO_FEATURE_DB_KEYS = {
  "acceptedInviteNoticeEnabled",
  "groupJoinNoticeEnabled",
  "statsBoxEnabled",
  "statsBoxBgAlpha",
  "statsBoxFontSizeOffset",
  "lfgFlagsEnabled",
  "lfgGroupBonusesEnabled",
  "mobNameplateEnabled",
  "mplusForcesEstimate",
  "mobNameplateShowPercent",
  "mobNameplateShowRemaining",
  "mobNameplateFontSize",
  "mobNameplatePosition",
  "mobNameplateXOffset",
  "mobNameplateYOffset",
  "soundReadyCheckCompleteEnabled",
  "deathAlertEnabled",
  "powerInfusionTextEnabled",
  "timePaceEnabled",
  "instanceResetButtonEnabled",
  -- The demo language choice (section "lang") runs through the real switch.
  "locale",
}

-- Preview target: the player's own keystone, else the active season's first
-- dungeon at +15 (see FactoryDemoCards.ResolveTarget). Returns mapID, name and
-- key level; without an active season the previews render without a dungeon.
local function ResolveDemoTarget(ctx)
  local resolve = Cards().ResolveTarget
  if type(resolve) ~= "function" then
    return nil, nil, 15
  end
  return resolve(ctx)
end

local function CaptureDemoFeatureSnapshot(db)
  local snapshot = {}
  for _, key in ipairs(DEMO_FEATURE_DB_KEYS) do
    local value = db[key]
    if value == nil then
      snapshot[key] = DEMO_FEATURE_NIL
    else
      snapshot[key] = value
    end
  end
  return snapshot
end

local function RestoreDemoFeatureSnapshot(db, snapshot)
  for _, key in ipairs(DEMO_FEATURE_DB_KEYS) do
    local value = snapshot[key]
    if value == DEMO_FEATURE_NIL then
      db[key] = nil
    elseif value ~= nil then
      db[key] = value
    end
  end
end

-- The demo writes its overrides into the saved IsiLiveDB. A /reload, logout
-- or crash during the preview saved them for good: the in-memory snapshot was
-- gone, and the both-on forces flags made ApplyDBSettings migrate the user's
-- nameplate mode to "tooltip" on the next load. The pre-demo values therefore
-- also live in the DB until the preview ends normally.
local DEMO_FEATURE_SNAPSHOT_DB_KEY = "demoFeatureSnapshot"

local function PersistDemoFeatureSnapshot(db, snapshot)
  local values = {}
  local nilKeys = {}
  for _, key in ipairs(DEMO_FEATURE_DB_KEYS) do
    local value = snapshot[key]
    if value == DEMO_FEATURE_NIL then
      nilKeys[key] = true
    elseif value ~= nil then
      values[key] = value
    end
  end
  db[DEMO_FEATURE_SNAPSHOT_DB_KEY] = { values = values, nilKeys = nilKeys }
end

--- Restores pre-demo values a preview left in the saved DB (reload, logout or
--- crash while it ran). Runs on ADDON_LOADED before the schema pass; only the
--- demo-owned keys are written. Returns true when a snapshot was restored.
function FactoryDemo.RestorePersistedDemoSnapshot(db)
  if type(db) ~= "table" then
    return false
  end
  local persisted = db[DEMO_FEATURE_SNAPSHOT_DB_KEY]
  db[DEMO_FEATURE_SNAPSHOT_DB_KEY] = nil
  if type(persisted) ~= "table" then
    return false
  end
  local values = type(persisted.values) == "table" and persisted.values or {}
  local nilKeys = type(persisted.nilKeys) == "table" and persisted.nilKeys or {}
  for _, key in ipairs(DEMO_FEATURE_DB_KEYS) do
    if nilKeys[key] == true then
      db[key] = nil
    elseif values[key] ~= nil then
      db[key] = values[key]
    end
  end
  return true
end

-- Captures (and persists) the pre-demo values once per preview; every demo
-- override of a saved setting goes through here first.
local function EnsureDemoFeatureSnapshot(ctx)
  local db = rawget(_G, "IsiLiveDB")
  if type(db) ~= "table" then
    return nil
  end
  if type(ctx._demoFeatureSnapshot) ~= "table" then
    ctx._demoFeatureSnapshot = CaptureDemoFeatureSnapshot(db)
    PersistDemoFeatureSnapshot(db, ctx._demoFeatureSnapshot)
  end
  return db
end

local function ApplyDemoFeatureDbOverrides(ctx)
  local db = EnsureDemoFeatureSnapshot(ctx)
  if not db then
    return nil
  end

  db.acceptedInviteNoticeEnabled = true
  db.groupJoinNoticeEnabled = true
  db.lfgFlagsEnabled = true
  db.lfgGroupBonusesEnabled = true
  db.mobNameplateEnabled = true
  db.mplusForcesEstimate = true
  db.soundReadyCheckCompleteEnabled = true
  db.deathAlertEnabled = true
  db.powerInfusionTextEnabled = true
  -- The spent-time strip on the forces bar is the only time display left
  -- besides the timer texts, so the preview always shows it.
  db.timePaceEnabled = true
  -- The demo shows the instance reset button (rule 235) even with the
  -- default-off setting; the snapshot brings the user's choice back.
  db.instanceResetButtonEnabled = true

  return db
end

local function InstanceResetModule(ctx)
  local module = ctx.addonTable and ctx.addonTable.InstanceReset
  if type(module) == "table" and type(module.SetDemoActive) == "function" then
    return module
  end
  return nil
end

-- Instance reset button as if the leader just left a season key: the module's
-- demo mark drives its real visibility and M / M+ placement. A click only
-- drops the mark and prints a local notice; ResetInstances() and the party
-- chat are never reached from the demo.
local function ShowDemoInstanceReset(ctx)
  local instanceReset = InstanceResetModule(ctx)
  if not instanceReset then
    return false
  end
  local db = EnsureDemoFeatureSnapshot(ctx)
  if db then
    db.instanceResetButtonEnabled = true
  end
  instanceReset.SetDemoActive(true, function()
    if type(ctx.Print) == "function" then
      local L = ctx.GetL and ctx.GetL() or {}
      ctx.Print(L.SIM_INSTANCE_RESET_DEMO_CLICKED or "Demo: no instance was reset.")
    end
  end)
  return true
end

-- Runs after the snapshot restore, so the button follows the user's own
-- setting again (a real pending mark keeps its button).
local function ClearDemoInstanceReset(ctx)
  local instanceReset = InstanceResetModule(ctx)
  if not instanceReset then
    return
  end
  if instanceReset.SetDemoActive(false) ~= true and type(instanceReset.ApplySettings) == "function" then
    instanceReset.ApplySettings()
  end
end

-- The resize grip (rule 234) hides while the window position is locked, the
-- default. The demo shows it through a session-only override in the grip
-- instead of unlocking the window: the lock setting is never written, so
-- nothing has to be restored after the demo or a reload.
local function SetDemoResizeGripVisible(ctx, visible)
  local mainUI = ctx.mainUI
  if type(mainUI) ~= "table" or type(mainUI.SetResizeGripDemoVisible) ~= "function" then
    return false
  end
  mainUI.SetResizeGripDemoVisible(visible == true)
  ctx._demoResizeGripVisible = visible == true
  return true
end

-- Font preview (tablet action F7): like the resize grip a session-only
-- override in UICommon, so IsiLiveDB.uiFontFamily is never written and a
-- reload, F3 or a real pick in the settings ends it.
local function ApplyDemoFontPreview(ctx, key)
  local common = ctx.addonTable and ctx.addonTable.UICommon
  if type(common) ~= "table" or type(common.SetFontPreviewKey) ~= "function" then
    return false
  end
  local hadPreview = type(common.GetFontPreviewKey) == "function" and common.GetFontPreviewKey() ~= nil
  if key == nil and not hadPreview then
    return false
  end
  if not common.SetFontPreviewKey(key) then
    return false
  end
  -- Pooled rows keep their font until RefreshTrackedFonts walks them.
  if type(common.RefreshTrackedFonts) == "function" then
    common.RefreshTrackedFonts()
  end
  if ctx.rosterPanelController and type(ctx.rosterPanelController.RenderRoster) == "function" then
    ctx.rosterPanelController.RenderRoster(type(ctx.GetRoster) == "function" and ctx.GetRoster() or {})
  end
  return true
end

-- Advances the preview to the next font and returns the status line text.
-- Demo language (section "lang"): the real language switch, so every surface
-- relabels exactly as with the settings buttons. The saved language sits in
-- the demo snapshot first; the demo end, the reset and a reload bring it back.
local function ApplyDemoLanguage(ctx, tag)
  if type(ctx.SetLanguage) ~= "function" then
    return false
  end
  EnsureDemoFeatureSnapshot(ctx)
  ctx._demoLanguageChanged = true
  ctx.SetLanguage(tag)
  return true
end

-- Runs after the snapshot put the saved value back into IsiLiveDB.locale.
-- An unset language stays unset: the switch writes the resolved tag, which is
-- undone right after so the client language keeps deciding.
local function RestoreDemoLanguage(ctx, db)
  if ctx._demoLanguageChanged ~= true then
    return
  end
  ctx._demoLanguageChanged = false
  if type(ctx.SetLanguage) ~= "function" then
    return
  end
  local saved = type(db) == "table" and db.locale or nil
  ctx.SetLanguage(saved or ctx.locale)
  if type(db) == "table" then
    db.locale = saved
  end
end

local function ApplyDemoStatsBox(ctx)
  -- The box is a saved setting; the snapshot brings the user's choice back.
  local db = EnsureDemoFeatureSnapshot(ctx)
  if db then
    db.statsBoxEnabled = true
    db.statsBoxBgAlpha = 0.35
  end

  local statsBox = ctx.addonTable and ctx.addonTable.StatsBox
  if type(statsBox) ~= "table" then
    return
  end

  -- The loaded character's own stats: no demo values are injected.
  if type(statsBox.ClearDemoData) == "function" then
    statsBox.ClearDemoData()
  end
  if type(statsBox.SetEnabled) == "function" then
    statsBox.SetEnabled(true)
  end
end

local function ApplyDemoLfgFlags(ctx)
  local lfgFlags = ctx.addonTable and ctx.addonTable.LFGFlags
  if type(lfgFlags) ~= "table" then
    return
  end

  if type(lfgFlags.SetEnabled) == "function" then
    lfgFlags.SetEnabled(true)
  end
  if type(lfgFlags.SetGroupBonusesEnabled) == "function" then
    lfgFlags.SetGroupBonusesEnabled(true)
  end
end

local function ApplyDemoMobForces(ctx)
  local mobTooltip = ctx.addonTable and ctx.addonTable.MobTooltip
  if type(mobTooltip) == "table" and type(mobTooltip.SetEnabled) == "function" then
    mobTooltip.SetEnabled(true)
  end

  local mobNameplate = ctx.addonTable and ctx.addonTable.MobNameplate
  if type(mobNameplate) ~= "table" then
    return
  end

  if type(mobNameplate.SetTestMode) == "function" then
    local targetMapID = ResolveDemoTarget(ctx)
    mobNameplate.SetTestMode(true, "12.34", { activeMapID = targetMapID })
  elseif type(mobNameplate.SetEnabled) == "function" then
    mobNameplate.SetEnabled(true)
  end
end

local function ApplyDemoReadyCheckPreview(ctx)
  local getTime = rawget(_G, "GetTime")
  local now = type(getTime) == "function" and tonumber(getTime()) or 0
  local holdUntil = now + DEMO_FEATURE_READY_CHECK_HOLD_SECONDS

  if type(ctx.SetReadyCheckActive) == "function" then
    ctx.SetReadyCheckActive(false)
  end
  if type(ctx.ClearAllReadyCheckReady) == "function" then
    ctx.ClearAllReadyCheckReady()
  end
  if type(ctx.ClearAllReadyCheckDeclined) == "function" then
    ctx.ClearAllReadyCheckDeclined()
  end
  if type(ctx.SetReadyCheckReadyUntil) == "function" then
    ctx.SetReadyCheckReadyUntil("player", holdUntil)
    ctx.SetReadyCheckReadyUntil("party1", holdUntil)
  end
  if type(ctx.SetReadyCheckDeclinedUntil) == "function" then
    ctx.SetReadyCheckDeclinedUntil("party2", holdUntil)
  end
  if type(ctx.RefreshReadyCheckUI) == "function" then
    ctx.RefreshReadyCheckUI()
  end
  ctx._demoReadyCheckMode = "result"
end

local function ClearDemoReadyCheckPreview(ctx)
  ctx._demoReadyCheckMode = nil
  if type(ctx.SetReadyCheckActive) == "function" then
    ctx.SetReadyCheckActive(false)
  end
  if type(ctx.ClearAllReadyCheckReady) == "function" then
    ctx.ClearAllReadyCheckReady()
  end
  if type(ctx.ClearAllReadyCheckDeclined) == "function" then
    ctx.ClearAllReadyCheckDeclined()
  end
  if type(ctx.RefreshReadyCheckUI) == "function" then
    ctx.RefreshReadyCheckUI()
  end
end

local function ApplyDemoShareKeysCooldown(ctx, seconds)
  if type(ctx.TriggerShareKeysCooldown) == "function" then
    ctx.TriggerShareKeysCooldown(seconds or DEMO_FEATURE_SHARE_KEYS_COOLDOWN_SECONDS)
    ctx._demoShareKeysCooldownActive = true
  end
end

local function ClearDemoShareKeysCooldown(ctx)
  ctx._demoShareKeysCooldownActive = false
  if type(ctx.ClearShareKeysCooldown) == "function" then
    ctx.ClearShareKeysCooldown()
  end
end

local function ApplyReadyCheckActivePreview(ctx)
  if type(ctx.SetReadyCheckActive) == "function" then
    ctx.SetReadyCheckActive(true)
  end
  if type(ctx.ClearAllReadyCheckReady) == "function" then
    ctx.ClearAllReadyCheckReady()
  end
  if type(ctx.ClearAllReadyCheckDeclined) == "function" then
    ctx.ClearAllReadyCheckDeclined()
  end
  if type(ctx.RefreshReadyCheckUI) == "function" then
    ctx.RefreshReadyCheckUI()
  end
  ctx._demoReadyCheckMode = "active"
end

local function ApplyDemoAlertAndSoundPreview(ctx, _L)
  if type(ctx.ShowRoleDeathAlert) == "function" then
    ctx.ShowRoleDeathAlert("TANK", "party1")
    ctx.ShowRoleDeathAlert("DAMAGER", "party3")
  end

  if Cards().ShowPowerInfusion then
    Cards().ShowPowerInfusion(ctx)
  end

  local soundUtils = ctx.addonTable and ctx.addonTable.SoundUtils
  if type(soundUtils) ~= "table" then
    return
  end
  if type(soundUtils.PlayReadyCheckComplete) == "function" then
    soundUtils.PlayReadyCheckComplete()
  end
end

-- The demo navigator reuses the live layout builder, so it mirrors the active
-- season's portal-room slots (including unoccupied ones) and fails closed the
-- same way when the season has no complete navigator config.
local function ShowDemoPortalNavigator(ctx, L)
  if type(ctx.ShowPortalNavigatorNotice) ~= "function" then
    return
  end

  local status = ctx.addonTable and ctx.addonTable.Status
  if type(status) ~= "table" or type(status.BuildPortalNavigatorLayout) ~= "function" then
    return
  end

  local teleport = ctx.modules and ctx.modules.teleport
  local layout = status.BuildPortalNavigatorLayout({
    getL = function()
      return L
    end,
    getLocaleTag = function()
      return ctx.GetActiveLocaleTag()
    end,
    getTeleportInfoByMapID = type(teleport) == "table" and teleport.GetTeleportInfoByMapID or nil,
  })
  if type(layout) == "table" then
    ctx.ShowPortalNavigatorNotice(layout)
  end
end

-- Demo start (`/isilive testall`, demo toggle): the dummy group, the timer
-- and the tablet only. Nothing pops up and nothing plays on its own; every
-- preview waits for its tablet action, and B1 still applies them all at once.
-- The setting overrides only arm the features (death alert, Power Infusion
-- text, nameplate forces ...) so their tablet actions work right away.
local function StartDemoFeaturePreview(ctx)
  ctx._demoFeatureActive = true
  ApplyDemoFeatureDbOverrides(ctx)
  if type(ctx.ShowSimulationTablet) == "function" then
    ctx.ShowSimulationTablet()
  end
end

local function ApplyDemoFeatureData(ctx)
  ctx._demoFeatureActive = true
  ApplyDemoFeatureDbOverrides(ctx)
  ApplyDemoStatsBox(ctx)
  ApplyDemoLfgFlags(ctx)
  ApplyDemoMobForces(ctx)
  ApplyDemoReadyCheckPreview(ctx)
  ApplyDemoShareKeysCooldown(ctx)
  ShowDemoInstanceReset(ctx)
  SetDemoResizeGripVisible(ctx, true)

  local L = ctx.GetL and ctx.GetL() or {}
  ApplyDemoAlertAndSoundPreview(ctx, L)
  ShowDemoPortalNavigator(ctx, L)
  -- All cards share one stack (rule 242); the talent & loot check stays
  -- behind tablet actions C6 / F5 so the full preview fits the screen. The
  -- invite card below still carries its live "Loadout" row.
  local cards = Cards()
  if type(ctx.ShowDemoCenterNotices) == "function" and cards.BuildAcceptedInviteNotice then
    ctx.ShowDemoCenterNotices({
      cards.BuildAcceptedInviteNotice(ctx, false),
      cards.BuildInstanceEntryNotice(ctx, "party"),
    })
  elseif cards.ShowAcceptedInvite then
    cards.ShowAcceptedInvite(ctx)
    local timer = rawget(_G, "C_Timer")
    if type(timer) == "table" and type(timer.After) == "function" then
      timer.After(DEMO_FEATURE_NON_MYTHIC_NOTICE_DELAY_SECONDS, function()
        if ctx._demoFeatureActive == true then
          cards.ShowInstanceEntry(ctx, "party")
        end
      end)
    else
      cards.ShowInstanceEntry(ctx, "party")
    end
  end
end

--- B1 "full preview": every feature preview at once. B1 runs this from the
--- open tablet; tests call it through here to exercise the same path.
FactoryDemo.ApplyFullPreview = ApplyDemoFeatureData

local function RestoreDemoStatsBox(ctx)
  local statsBox = ctx.addonTable and ctx.addonTable.StatsBox
  if type(statsBox) ~= "table" then
    return
  end

  if type(statsBox.ClearDemoData) == "function" then
    statsBox.ClearDemoData()
  end
  if type(statsBox.ApplySettings) == "function" then
    statsBox.ApplySettings()
  end
end

local function RestoreDemoMobForces(ctx, db)
  local mobTooltip = ctx.addonTable and ctx.addonTable.MobTooltip
  if type(mobTooltip) == "table" and type(mobTooltip.SetEnabled) == "function" then
    mobTooltip.SetEnabled(type(db) == "table" and db.mplusForcesEstimate == true)
  end

  local mobNameplate = ctx.addonTable and ctx.addonTable.MobNameplate
  if type(mobNameplate) ~= "table" then
    return
  end

  if type(mobNameplate.SetTestMode) == "function" then
    mobNameplate.SetTestMode(false)
  end
  if type(mobNameplate.SetFormat) == "function" then
    mobNameplate.SetFormat({
      showPercent = type(db) ~= "table" or db.mobNameplateShowPercent ~= false,
      showRemaining = type(db) == "table" and db.mobNameplateShowRemaining == true,
    })
  end
  if type(mobNameplate.SetAppearance) == "function" then
    mobNameplate.SetAppearance({
      fontSize = type(db) == "table" and tonumber(db.mobNameplateFontSize) or 14,
      position = type(db) == "table" and db.mobNameplatePosition or "RIGHT",
      xOffset = type(db) == "table" and tonumber(db.mobNameplateXOffset) or 0,
      yOffset = type(db) == "table" and tonumber(db.mobNameplateYOffset) or 0,
    })
  end
  if type(mobNameplate.SetEnabled) == "function" then
    mobNameplate.SetEnabled(type(db) == "table" and db.mobNameplateEnabled == true)
  end
end

local function RestoreDemoLfgFlags(ctx, db)
  local lfgFlags = ctx.addonTable and ctx.addonTable.LFGFlags
  if type(lfgFlags) ~= "table" then
    return
  end

  if type(lfgFlags.SetEnabled) == "function" then
    lfgFlags.SetEnabled(type(db) ~= "table" or db.lfgFlagsEnabled ~= false)
  end
  if type(lfgFlags.SetGroupBonusesEnabled) == "function" then
    lfgFlags.SetGroupBonusesEnabled(type(db) ~= "table" or db.lfgGroupBonusesEnabled ~= false)
  end
end

-- Run focus preview (rule 248, demo action C13): the real collapse and expand
-- of the M+ window, independent of the runFocusEnabled setting.
local function SetDemoRunFocus(ctx, active)
  local runFocus = ctx.runFocusController
  if type(runFocus) ~= "table" or type(runFocus.SetTestMode) ~= "function" then
    return false
  end
  ctx._demoRunFocusActive = active == true
  return runFocus.SetTestMode(active == true)
end

local function ClearDemoFeatureData(ctx)
  ctx._demoFeatureActive = false
  local soundUtils = ctx.addonTable and ctx.addonTable.SoundUtils
  if type(soundUtils) == "table" and type(soundUtils.StopAllActiveSounds) == "function" then
    soundUtils.StopAllActiveSounds()
  end
  if type(ctx.HideSimulationTablet) == "function" then
    -- This hide is part of a cleanup already; the tablet's own hide cleanup
    -- must not run it a second time from inside.
    ctx._demoFeatureClearing = true
    local ok, err = pcall(ctx.HideSimulationTablet)
    ctx._demoFeatureClearing = false
    if not ok then
      error(err, 0)
    end
  end
  if type(ctx.SetDemoCenterNoticesVisible) == "function" then
    ctx.SetDemoCenterNoticesVisible(false)
  end
  if Cards().HideLoadoutCheck then
    Cards().HideLoadoutCheck(ctx)
  end
  local db = rawget(_G, "IsiLiveDB")
  local snapshot = ctx._demoFeatureSnapshot
  if type(db) == "table" and type(snapshot) == "table" then
    RestoreDemoFeatureSnapshot(db, snapshot)
  end
  if type(db) == "table" then
    db[DEMO_FEATURE_SNAPSHOT_DB_KEY] = nil
  end
  ctx._demoFeatureSnapshot = nil
  RestoreDemoLanguage(ctx, db)

  RestoreDemoStatsBox(ctx)
  ClearDemoInstanceReset(ctx)
  SetDemoResizeGripVisible(ctx, false)
  ApplyDemoFontPreview(ctx, nil)
  if ctx._demoRunFocusActive == true then
    SetDemoRunFocus(ctx, false)
  end
  RestoreDemoLfgFlags(ctx, db)
  RestoreDemoMobForces(ctx, db)
  ClearDemoReadyCheckPreview(ctx)
  ClearDemoShareKeysCooldown(ctx)

  if type(ctx.SetPortalNavigatorVisible) == "function" then
    ctx.SetPortalNavigatorVisible(false)
  end
end

-- Time limit of the target dungeon from the game; 30 minutes without one.
local function ResolveDemoTimeLimit(mapID)
  local challengeMode = rawget(_G, "C_ChallengeMode")
  local getMapUIInfo = type(challengeMode) == "table" and challengeMode.GetMapUIInfo or nil
  if mapID and type(getMapUIInfo) == "function" then
    local ok, _, _, timeLimit = pcall(getMapUIInfo, mapID)
    if ok and not IsSecretValue(timeLimit) and type(timeLimit) == "number" and timeLimit > 0 then
      return timeLimit
    end
  end
  return DEMO_TIMER_DEFAULT_LIMIT_SECONDS
end

local function ClearDemoKeyEndBanner(ctx)
  ctx._demoKeyEndOutcome = nil
  local panel = ctx.rosterPanelController
  if panel and type(panel.ClearKillTrackRunEnd) == "function" then
    panel.ClearKillTrackRunEnd()
  end
end

-- The previews point the queue target at the demo dungeon. The real target is
-- kept aside on the first overwrite and comes back when the preview ends, as
-- long as nothing real replaced the demo target in the meantime.
local function ApplyDemoQueueTarget(ctx, runtimeState, targetName, targetMapID)
  if not targetMapID or type(runtimeState.SetLatestQueueState) ~= "function" then
    return
  end
  if ctx._demoQueueSnapshot == nil and type(runtimeState.GetLatestQueueState) == "function" then
    local name, activityID, teleportSpellID, mapID = runtimeState.GetLatestQueueState()
    ctx._demoQueueSnapshot = {
      runtimeState = runtimeState,
      name = name,
      activityID = activityID,
      teleportSpellID = teleportSpellID,
      mapID = mapID,
    }
  end
  runtimeState.SetLatestQueueState(targetName, nil, nil, targetMapID)
  ctx._demoQueueTarget = { name = targetName, mapID = targetMapID }
end

local function RestoreDemoQueueTarget(ctx)
  local snapshot = ctx._demoQueueSnapshot
  local demoTarget = ctx._demoQueueTarget
  ctx._demoQueueSnapshot = nil
  ctx._demoQueueTarget = nil
  if type(snapshot) ~= "table" or type(demoTarget) ~= "table" then
    return
  end
  local runtimeState = snapshot.runtimeState
  if type(runtimeState) ~= "table" or type(runtimeState.GetLatestQueueState) ~= "function" then
    return
  end
  local name, activityID, teleportSpellID, mapID = runtimeState.GetLatestQueueState()
  local stillDemo = name == demoTarget.name
    and activityID == nil
    and teleportSpellID == nil
    and mapID == demoTarget.mapID
  if not stillDemo then
    return
  end
  if snapshot.name == nil and snapshot.activityID == nil and snapshot.mapID == nil then
    if type(runtimeState.ClearLatestQueueTarget) == "function" then
      runtimeState.ClearLatestQueueTarget({ keepActiveJoinedKey = true })
    end
  elseif type(runtimeState.SetLatestQueueState) == "function" then
    runtimeState.SetLatestQueueState(snapshot.name, snapshot.activityID, snapshot.teleportSpellID, snapshot.mapID)
  end
  if type(ctx.UpdateStatusLine) == "function" then
    ctx.UpdateStatusLine()
  end
end

-- Defensives in the key (rule 270, demo action C14). A demo source in the
-- roster cell, separate from DefensiveStore and the sensors: it never writes
-- the store, a setting or the sync and sends nothing. The full preview has
-- four live rows, so each carries one scenario: the player its own state, one
-- isiLive user an active buff and a minute cooldown, one the frozen sync and
-- the member without isiLive the estimate (the departed ghost row stays
-- empty). The values count down in plain Lua and loop. It ends with the demo
-- timer data (demo end, F3, C5, a real key start).
local DEMO_DEFENSIVES_TICK_SECONDS = 1
local DEMO_PARTY_UNITS = { "party1", "party2", "party3", "party4" }
-- Slot: state, remain (seconds at the start of a loop), cycle (seconds per
-- loop; none = no countdown; remain <= 0 reads as ready) or share (estimate
-- fill at the start of a loop; the seconds are share x cycle). Five slots
-- each, as many as the cell shows; a member uses as many as its spec has.
-- `single` replaces the slots of a member with just one defensive.
local DEMO_DEFENSIVE_SCENARIOS = {
  own = {
    mode = "own",
    slots = {
      { state = "ready" },
      { state = "cd", remain = 45, cycle = 60 },
      { state = "cd", remain = 20, cycle = 30 },
      { state = "ready" },
      { state = "cd", remain = 150, cycle = 90 },
    },
    -- One icon has to show both exact states: 12 s cooldown, then 8 s ready.
    single = { { state = "cd", remain = 12, cycle = 20 } },
  },
  sync = {
    mode = "sync",
    age = 15,
    -- The minute cooldown restarts above 100 s, so "Xm" is always on screen.
    slots = {
      { state = "active", remain = 12, cycle = 12 },
      { state = "cd", remain = 170, cycle = 60 },
      { state = "ready" },
      { state = "cd", remain = 35, cycle = 40 },
      { state = "ready" },
    },
  },
  estimate = {
    mode = "estimate",
    slots = {
      { share = 0.85, cycle = 90 },
      { share = 0.4, cycle = 60 },
      { share = 0.6, cycle = 120 },
      { share = 0.3, cycle = 45 },
      { share = 0.5, cycle = 80 },
    },
  },
  frozen = {
    mode = "sync",
    frozen = true,
    frozenAge = 20,
    slots = {
      { state = "cd", remain = 75 },
      { state = "ready" },
      { state = "cd", remain = 30 },
      { state = "ready" },
      { state = "ready" },
    },
  },
}

local function DemoNow()
  local getTime = rawget(_G, "GetTime")
  local ok, value = false, nil
  if type(getTime) == "function" then
    ok, value = pcall(getTime)
  end
  if ok and not IsSecretValue(value) and type(value) == "number" then
    return value
  end
  return 0
end

-- Manifest defensives of a class (and spec, when the member carries one),
-- externals before group cooldowns before personal ones, then list order.
-- `allSpecs` takes every spec of the class: the dummy specs carry at most
-- three defensives, so only this way the preview shows a full cell of five.
local function DemoCandidateSpells(manifest, classToken, specID, allSpecs)
  local out = {}
  for index, record in ipairs(manifest.list) do
    local specMatch = record.specs == nil or allSpecs == true
    for _, id in ipairs(record.specs or {}) do
      specMatch = specMatch or id == specID
    end
    if record.class == classToken and specMatch then
      out[#out + 1] = { spellID = record.cast, kind = record.kind, order = index }
    end
  end
  table.sort(out, function(a, b)
    local rankA, rankB = manifest.kindOrder[a.kind] or 99, manifest.kindOrder[b.kind] or 99
    if rankA ~= rankB then
      return rankA < rankB
    end
    return a.order < b.order
  end)
  return out
end

local function DemoDefensiveEntry(candidate, slot, elapsed)
  if slot.share ~= nil then
    local t = elapsed % slot.cycle
    local share = math.max(0, slot.share - t / slot.cycle)
    return { spellID = candidate.spellID, kind = candidate.kind, share = share, remain = share * slot.cycle }
  end
  local remain = slot.remain or 0
  if slot.cycle then
    remain = remain - (elapsed % slot.cycle)
  end
  local state = slot.state
  if remain <= 0 then
    remain = 0
    state = "ready"
  end
  return { spellID = candidate.spellID, kind = candidate.kind, state = state, remain = remain }
end

-- One resolved cell view (RosterDefensiveCell.ResolvePlayer) at `now`.
local function BuildDemoDefensiveView(assignment, now)
  local scenario = assignment.scenario
  local elapsed = math.max(0, now - assignment.startedAt)
  local slots = #assignment.spells == 1 and scenario.single or scenario.slots
  local entries = {}
  for index, candidate in ipairs(assignment.spells) do
    if slots[index] then
      entries[index] = DemoDefensiveEntry(candidate, slots[index], elapsed)
    end
  end
  local view = { mode = scenario.mode, entries = entries }
  if scenario.frozen then
    view.frozen = true
    view.ageSeconds = scenario.frozenAge + elapsed
  elseif scenario.age then
    view.ageSeconds = elapsed % scenario.age
  end
  if scenario.mode == "estimate" then
    view.unseen = {}
    for index = #entries + 1, #assignment.spells do
      view.unseen[#view.unseen + 1] = assignment.spells[index]
    end
  end
  return view
end

-- The dummy roster carries no spec for the player; read it from the client.
local function DemoPlayerSpecID()
  local resolveApi = addonTable.Validators and addonTable.Validators.ResolveApiFunction
  local getIndex = resolveApi and resolveApi("C_SpecializationInfo", "GetSpecialization", "GetSpecialization")
    or rawget(_G, "GetSpecialization")
  local getInfo = resolveApi and resolveApi("C_SpecializationInfo", "GetSpecializationInfo", "GetSpecializationInfo")
    or rawget(_G, "GetSpecializationInfo")
  if type(getIndex) ~= "function" or type(getInfo) ~= "function" then
    return nil
  end
  local okIndex, specIndex = pcall(getIndex)
  if not okIndex or IsSecretValue(specIndex) or type(specIndex) ~= "number" or specIndex <= 0 then
    return nil
  end
  local okInfo, specID = pcall(getInfo, specIndex)
  if not okInfo or IsSecretValue(specID) or type(specID) ~= "number" then
    return nil
  end
  return specID
end

-- Scenario per live row of the dummy roster, keyed like the cell
-- (Sync.NormalizePlayerKey). The active / minute pair needs two icons, so it
-- goes to an isiLive user with two defensives.
local function BuildDemoDefensiveAssignments(ctx, startedAt)
  local manifest = ctx.addonTable and ctx.addonTable.DefensiveManifest
  local sync = ctx.addonTable and ctx.addonTable.Sync
  local roster = type(ctx.GetRoster) == "function" and ctx.GetRoster() or nil
  local assignments = {}
  if type(manifest) ~= "table" or type(manifest.list) ~= "table" or type(roster) ~= "table" then
    return assignments
  end
  if type(sync) ~= "table" or type(sync.NormalizePlayerKey) ~= "function" then
    return assignments
  end

  -- The player keeps its real spec; the dummies show their whole class.
  local function Member(info, specID, allSpecs)
    if type(info) ~= "table" or info.isGhost == true or type(info.name) ~= "string" or info.name == "" then
      return nil
    end
    return {
      key = sync.NormalizePlayerKey(info.name, info.realm),
      hasIsiLive = info.hasIsiLive == true,
      spells = DemoCandidateSpells(manifest, info.class, specID or info.specID, allSpecs),
    }
  end
  local function Assign(member, scenario)
    if member and member.key and #member.spells > 0 then
      assignments[member.key] = { scenario = scenario, spells = member.spells, startedAt = startedAt }
    end
  end

  Assign(Member(roster.player, DemoPlayerSpecID()), DEMO_DEFENSIVE_SCENARIOS.own)
  local others = {}
  local syncMember, estimateMember
  for _, unit in ipairs(DEMO_PARTY_UNITS) do
    local member = Member(roster[unit], nil, true)
    if member then
      others[#others + 1] = member
      if not member.hasIsiLive then
        estimateMember = estimateMember or member
      elseif #member.spells >= 2 then
        syncMember = syncMember or member
      end
    end
  end
  -- Every dummy runs isiLive when the player is the healer.
  for _, member in ipairs(others) do
    if not estimateMember and member ~= syncMember then
      estimateMember = member
    end
  end
  for _, member in ipairs(others) do
    if member == syncMember then
      Assign(member, DEMO_DEFENSIVE_SCENARIOS.sync)
    elseif member == estimateMember then
      Assign(member, DEMO_DEFENSIVE_SCENARIOS.estimate)
    else
      Assign(member, DEMO_DEFENSIVE_SCENARIOS.frozen)
    end
  end
  return assignments
end

local function DemoDefensiveCell(ctx)
  local cell = ctx.addonTable and ctx.addonTable.RosterDefensiveCell
  if type(cell) == "table" and type(cell.SetDemoProvider) == "function" then
    return cell
  end
  return nil
end

local function RenderDemoDefensives(ctx)
  if type(ctx.UpdateUI) == "function" then
    pcall(ctx.UpdateUI)
  end
end

local function ClearDemoDefensives(ctx)
  local ticker = ctx._demoDefensivesTicker
  ctx._demoDefensivesTicker = nil
  if ticker and type(ticker.Cancel) == "function" then
    ticker:Cancel()
  end
  if ctx._demoDefensivesActive ~= true then
    return
  end
  ctx._demoDefensivesActive = false
  local cell = DemoDefensiveCell(ctx)
  if cell then
    cell.SetDemoProvider(nil)
  end
  RenderDemoDefensives(ctx)
end

local function ShowDemoDefensives(ctx)
  local cell = DemoDefensiveCell(ctx)
  if not cell then
    return false
  end
  local assignments = BuildDemoDefensiveAssignments(ctx, DemoNow())
  cell.SetDemoProvider(function(playerKey, now)
    local assignment = type(playerKey) == "string" and assignments[playerKey] or nil
    if not assignment then
      return nil
    end
    return BuildDemoDefensiveView(assignment, type(now) == "number" and now or DemoNow())
  end)
  ctx._demoDefensivesActive = true
  RenderDemoDefensives(ctx)
  local timerApi = rawget(_G, "C_Timer")
  if ctx._demoDefensivesTicker == nil and type(timerApi) == "table" and type(timerApi.NewTicker) == "function" then
    ctx._demoDefensivesTicker = timerApi.NewTicker(DEMO_DEFENSIVES_TICK_SECONDS, function()
      if ctx._demoDefensivesActive == true then
        cell.RefreshAll()
      end
    end)
  end
  return true
end

-- Bumped on every demo timer set and clear. The deferred cooldown-tracker
-- write below only lands while its own preview is still the current one, so
-- leaving the preview within the delay cannot leave fake BR / Lust behind.
local function NextDemoTimerGeneration(ctx)
  ctx._demoTimerGeneration = (tonumber(ctx._demoTimerGeneration) or 0) + 1
  return ctx._demoTimerGeneration
end

local ClearDemoTimerData

-- A real key start must never be hidden behind demo timer data that a tablet
-- action left behind outside the test mode (the timer reports demo data first).
local function EnsureDemoKeyStartWatcher(ctx)
  if ctx._demoKeyStartWatcher ~= nil then
    return
  end
  local createFrame = rawget(_G, "CreateFrame")
  if type(createFrame) ~= "function" then
    return
  end
  local watcher = createFrame("Frame")
  ctx._demoKeyStartWatcher = watcher
  if type(watcher) ~= "table" or type(watcher.RegisterEvent) ~= "function" then
    return
  end
  addonTable.EventUtils.SafeRegisterEvent(watcher, "CHALLENGE_MODE_START")
  watcher:SetScript("OnEvent", function()
    -- A real key shows its own defensives, also while the preview still runs.
    ClearDemoDefensives(ctx)
    if ctx._demoTimerDataActive == true and not FactoryDemo.IsPreviewModeActive(ctx) then
      ClearDemoTimerData(ctx)
    end
  end)
end

--- True while the test or demo mode owns the preview state.
function FactoryDemo.IsPreviewModeActive(ctx)
  local runtimeState = type(ctx) == "table" and ctx._demoRuntimeState or nil
  if type(runtimeState) ~= "table" then
    return false
  end
  local isTestMode = runtimeState.IsTestMode
  local isTestAllMode = runtimeState.IsTestAllMode
  return (type(isTestMode) == "function" and isTestMode() == true)
    or (type(isTestAllMode) == "function" and isTestAllMode() == true)
end

local function SetDemoTimerData(ctx, runtimeState)
  ClearDemoKeyEndBanner(ctx)
  local generation = NextDemoTimerGeneration(ctx)
  ctx._demoTimerDataActive = true
  EnsureDemoKeyStartWatcher(ctx)
  local targetMapID, targetName, targetLevel = ResolveDemoTarget(ctx)
  local MplusTimer = ctx.addonTable and ctx.addonTable.MplusTimer
  if type(MplusTimer) == "table" and type(MplusTimer.SetDemoData) == "function" then
    -- Simulated run state (elapsed time, deaths) on the target's real time
    -- limit; the chest thresholds follow it (+2 at 80 %, +3 at 60 %).
    local timeLimit = ResolveDemoTimeLimit(targetMapID)
    local elapsed = DEMO_TIMER_ELAPSED_SECONDS
    MplusTimer.SetDemoData({
      running = true,
      completed = false,
      timer = elapsed,
      timeLimit = timeLimit,
      keyLevel = targetLevel,
      timeRemaining1 = timeLimit - elapsed,
      timeRemaining2 = math.floor(timeLimit * 0.8) - elapsed,
      timeRemaining3 = math.floor(timeLimit * 0.6) - elapsed,
      deaths = 2,
      deathTimeLost = 8,
    })
  end
  ApplyDemoQueueTarget(ctx, runtimeState, targetName, targetMapID)
  local KillTrack = ctx.addonTable and ctx.addonTable.KillTrack
  if type(KillTrack) == "table" and type(KillTrack.SetDemoData) == "function" then
    KillTrack.SetDemoData({
      active = true,
      percent = 47.34,
      rawCount = 204,
      total = 431,
      mapID = targetMapID,
      inCombat = true,
      pullPercent = 3.21,
      -- Forces target for the next boss above the demo percent: shows the pace
      -- tick and the missing forces next to the TTK. The
      -- live pull keeps the text slot, as it does in a real run.
      paceTarget = 52.5,
      paceLaterTargets = { 72.4 },
      -- Time pace delta on the bar: ahead of the slowest timed +12.
      timePace = { mode = "reference", delta = -72, keyLevel = 12 },
    })
  end
  if ctx.rosterPanelController and type(ctx.rosterPanelController.RefreshKillTrackRow) == "function" then
    ctx.rosterPanelController.RefreshKillTrackRow()
  end
  -- cdTrackerController is created after testModeController, so always defer.
  local C_Timer_ref = rawget(_G, "C_Timer")
  if type(C_Timer_ref) == "table" and type(C_Timer_ref.After) == "function" then
    C_Timer_ref.After(0.2, function()
      if ctx._demoTimerGeneration ~= generation then
        return
      end
      if ctx.cdTrackerController and type(ctx.cdTrackerController.SetDemoData) == "function" then
        ctx.cdTrackerController.SetDemoData({
          bres = { charges = 0, maxCharges = 1, cooldownRemain = 112, cooldownDuration = 600 },
          lust = { remain = 23, duration = 600, icon = nil },
        })
      end
      if ctx.rosterPanelController and type(ctx.rosterPanelController.RefreshCdTracker) == "function" then
        ctx.rosterPanelController.RefreshCdTracker()
      end
    end)
  end
end

-- Killtracker before the key starts: the demo target stays set, the M+ timer
-- and forces go idle, so the row shows the gold empty bar with the light
-- sweep and the pulsing target. C1 brings the running key back.
local function SetDemoPreKeyData(ctx, runtimeState)
  ClearDemoKeyEndBanner(ctx)
  -- Before the key start the DPS column is back: no defensives demo.
  ClearDemoDefensives(ctx)
  -- Cancels a pending C1 cooldown write: the pre-key state shows no run.
  NextDemoTimerGeneration(ctx)
  ctx._demoTimerDataActive = true
  EnsureDemoKeyStartWatcher(ctx)
  local targetMapID, targetName, targetLevel = ResolveDemoTarget(ctx)
  ApplyDemoQueueTarget(ctx, runtimeState, targetName, targetMapID)
  ctx._demoTargetKey = targetMapID and { mapID = targetMapID, level = targetLevel } or nil
  local MplusTimer = ctx.addonTable and ctx.addonTable.MplusTimer
  if type(MplusTimer) == "table" and type(MplusTimer.ClearDemoData) == "function" then
    MplusTimer.ClearDemoData()
  end
  local KillTrack = ctx.addonTable and ctx.addonTable.KillTrack
  if type(KillTrack) == "table" and type(KillTrack.SetDemoData) == "function" then
    KillTrack.SetDemoData({ active = false, percent = 0, mapID = targetMapID })
  end
  if ctx.rosterPanelController and type(ctx.rosterPanelController.RefreshKillTrackRow) == "function" then
    ctx.rosterPanelController.RefreshKillTrackRow()
  end
  if ctx.rosterPanelController and type(ctx.rosterPanelController.RefreshCdTracker) == "function" then
    ctx.rosterPanelController.RefreshCdTracker()
  end
end

ClearDemoTimerData = function(ctx)
  ClearDemoKeyEndBanner(ctx)
  ClearDemoDefensives(ctx)
  NextDemoTimerGeneration(ctx)
  ctx._demoTimerDataActive = false
  ctx._demoTargetKey = nil
  local MplusTimer = ctx.addonTable and ctx.addonTable.MplusTimer
  if type(MplusTimer) == "table" and type(MplusTimer.ClearDemoData) == "function" then
    MplusTimer.ClearDemoData()
  end
  local KillTrack = ctx.addonTable and ctx.addonTable.KillTrack
  if type(KillTrack) == "table" and type(KillTrack.ClearDemoData) == "function" then
    KillTrack.ClearDemoData()
  end
  if ctx.cdTrackerController and type(ctx.cdTrackerController.ClearDemoData) == "function" then
    ctx.cdTrackerController.ClearDemoData()
  end
  if ctx.rosterPanelController and type(ctx.rosterPanelController.RefreshCdTracker) == "function" then
    ctx.rosterPanelController.RefreshCdTracker()
  end
  RestoreDemoQueueTarget(ctx)
end

-- One button per key end outcome (rule 231). The banner loops, so a second
-- click on the shown outcome ends it; the running-key and pre-key actions and
-- F3 end it as well.
local DEMO_KEY_END_ACTIONS = {
  { id = "C7", outcome = "timed", titleKey = "KEY_END_TIMED", title = "Key timed" },
  { id = "C8", outcome = "late", titleKey = "KEY_END_LATE", title = "Key over time" },
  { id = "C9", outcome = "abandoned", titleKey = "KEY_END_ABANDONED", title = "Key abandoned" },
  { id = "C10", outcome = "left", titleKey = "KEY_END_LEFT_GROUP", title = "Left the group" },
}

local function AppendDemoKeyEndActions(ctx, actions)
  local function L()
    return ctx.GetL and ctx.GetL() or {}
  end
  for _, entry in ipairs(DEMO_KEY_END_ACTIONS) do
    table.insert(actions, {
      id = entry.id,
      category = "mplus",
      status = "green",
      titleKey = entry.titleKey,
      descKey = "SIM_ACTION_KEY_END_DESC",
      title = entry.title,
      description = "Shows the looping key end banner on the killtracker row (M+ layout).",
      run = function()
        if ctx._demoKeyEndOutcome == entry.outcome then
          ClearDemoKeyEndBanner(ctx)
          return L().SIM_ACTION_CLEARED or "Preview ended."
        end
        local panel = ctx.rosterPanelController
        if panel and type(panel.PlayKillTrackRunEnd) == "function" then
          panel.PlayKillTrackRunEnd(entry.outcome)
          ctx._demoKeyEndOutcome = entry.outcome
        end
        return L().SIM_ACTION_KEY_END_DONE or "Banner shown."
      end,
    })
  end
  return actions
end

-- Demo toggles for the instance reset button (rule 235, M+ tab), the run
-- focus (rule 248, M+ tab), the defensives in the key (rule 270, M+ tab) and
-- the resize grip (rule 234, extras tab). Kept apart from the main palette builder
-- so it stays within the function size gate.
local function AppendDemoToggleActions(ctx, actions)
  local function done()
    local locale = ctx.GetL and ctx.GetL() or {}
    return locale.SIM_ACTION_DONE or "Simulation applied."
  end
  for _, action in ipairs({
    {
      id = "C12",
      category = "mplus",
      status = "green",
      titleKey = "SIM_ACTION_C12_TITLE",
      descKey = "SIM_ACTION_C12_DESC",
      title = "Instance reset button",
      description = "Toggles the reset button as after a season key; a click never resets.",
      run = function()
        local instanceReset = InstanceResetModule(ctx)
        if instanceReset and type(instanceReset.IsDemoActive) == "function" and instanceReset.IsDemoActive() then
          ClearDemoInstanceReset(ctx)
        else
          ShowDemoInstanceReset(ctx)
        end
        return done()
      end,
    },
    {
      id = "C13",
      category = "mplus",
      status = "green",
      titleKey = "SIM_ACTION_C13_TITLE",
      descKey = "SIM_ACTION_C13_DESC",
      title = "Run focus",
      description = "Collapses or expands the M+ window to its run zone with the real animation.",
      run = function()
        SetDemoRunFocus(ctx, ctx._demoRunFocusActive ~= true)
        return done()
      end,
    },
    {
      id = "C14",
      category = "mplus",
      status = "green",
      titleKey = "SIM_ACTION_C14_TITLE",
      descKey = "SIM_ACTION_C14_DESC",
      title = "Defensives in key",
      description = "Toggles the defensives column of a running key for the demo members; settings stay untouched.",
      run = function()
        if ctx._demoDefensivesActive == true then
          ClearDemoDefensives(ctx)
          return done()
        end
        -- The key state comes from the demo itself (dummy roster, running
        -- key timer). Without one the action starts it like the demo toggle,
        -- which owns the stop, pause and combat gates and the idle end.
        if not FactoryDemo.IsPreviewModeActive(ctx) and type(ctx.ToggleDemoMode) == "function" then
          ctx.ToggleDemoMode()
        end
        if not FactoryDemo.IsPreviewModeActive(ctx) then
          local locale = ctx.GetL and ctx.GetL() or {}
          return locale.SIM_ACTION_BLOCKED or "Blocked by active rule."
        end
        SetDemoTimerData(ctx, ctx._demoRuntimeState or {})
        -- The collapsed run focus hides every roster cell.
        if ctx._demoRunFocusActive == true then
          SetDemoRunFocus(ctx, false)
        end
        -- The demo cards stack over the window; A1 and C3 bring them back.
        if type(ctx.SetDemoCenterNoticesVisible) == "function" then
          ctx.SetDemoCenterNoticesVisible(false)
        end
        if type(ctx.SetPortalNavigatorVisible) == "function" then
          ctx.SetPortalNavigatorVisible(false)
        end
        ShowDemoDefensives(ctx)
        return done()
      end,
    },
    {
      id = "F4",
      category = "extras",
      status = "green",
      titleKey = "SIM_ACTION_F4_TITLE",
      descKey = "SIM_ACTION_F4_DESC",
      title = "Resize grip",
      description = "Toggles the resize grip in the window corner; the window lock stays as it is.",
      run = function()
        SetDemoResizeGripVisible(ctx, ctx._demoResizeGripVisible ~= true)
        return done()
      end,
    },
  }) do
    table.insert(actions, action)
  end
  return actions
end

-- Section "lang": one button per selectable language (L1..) and per font
-- (S1..), built from the same lists as the settings, so a new language or font
-- shows up here without a change. The current choice carries `isActive`.
local function AppendDemoLanguageFontActions(ctx, actions)
  local function L()
    return ctx.GetL and ctx.GetL() or {}
  end
  local languages = ctx.addonTable and ctx.addonTable.Languages
  for index, lang in ipairs(type(languages) == "table" and languages.SETTINGS_SUPPORTED or {}) do
    table.insert(actions, {
      id = "L" .. index,
      category = "lang",
      status = "green",
      title = lang.buttonLabel or lang.tag,
      descKey = "SIM_ACTION_LANGUAGE_DESC",
      description = "Shows the whole interface in this language; your saved language comes back when the demo ends.",
      isActive = function()
        return type(ctx.GetActiveLocaleTag) == "function" and ctx.GetActiveLocaleTag() == lang.tag
      end,
      run = function()
        ApplyDemoLanguage(ctx, lang.tag)
        return string.format(L().SIM_ACTION_LANGUAGE_DONE or "Language: %s", lang.buttonLabel or lang.tag)
      end,
    })
  end
  local common = ctx.addonTable and ctx.addonTable.UICommon
  local choices = type(common) == "table" and type(common.GetFontChoices) == "function" and common.GetFontChoices()
    or {}
  for index, choice in ipairs(choices) do
    local isDefault = choice.key == ""
    table.insert(actions, {
      id = "S" .. index,
      category = "lang",
      -- The fonts start a row of their own below the languages.
      groupStart = index == 1,
      status = "green",
      title = choice.label or "Default",
      titleKey = isDefault and "SIM_ACTION_FONT_DEFAULT_TITLE" or nil,
      descKey = "SIM_ACTION_FONT_DESC",
      description = "Shows the whole interface in this font; your saved font stays.",
      isActive = function()
        return type(common.GetActiveFontKey) == "function" and common.GetActiveFontKey() == choice.key
      end,
      run = function()
        ApplyDemoFontPreview(ctx, choice.key)
        local label = choice.label or L().SIM_ACTION_FONT_DEFAULT_TITLE or "Game font"
        return string.format(L().SIM_ACTION_FONT_DONE or "Font: %s", label)
      end,
    })
  end
  return actions
end

-- F5 / F6: card stack and motion previews (rule 242).
local function AppendCardMotionActions(ctx, actions)
  local cards = Cards()
  if type(cards.AppendCardMotionActions) ~= "function" then
    return actions
  end
  return cards.AppendCardMotionActions(ctx, actions, {
    showPortalNavigator = function()
      ShowDemoPortalNavigator(ctx, ctx.GetL and ctx.GetL() or {})
    end,
  })
end

local function BuildSimulationTabletActions(ctx)
  local function L()
    return ctx.GetL and ctx.GetL() or {}
  end
  local function done(key)
    local locale = L()
    return locale[key] or locale.SIM_ACTION_DONE or "Simulation applied."
  end

  return {
    {
      id = "A1",
      category = "group",
      status = "green",
      titleKey = "SIM_ACTION_A1_TITLE",
      descKey = "SIM_ACTION_A1_DESC",
      title = "Accepted invite notice",
      description = "Live accepted-invite card for a simulated invite to your own key or the season target.",
      run = function()
        Cards().ShowAcceptedInvite(ctx)
        return done("SIM_ACTION_A1_DONE")
      end,
    },
    {
      id = "A2",
      category = "group",
      status = "yellow",
      titleKey = "SIM_ACTION_A2_TITLE",
      descKey = "SIM_ACTION_A2_DESC",
      title = "Group is full",
      description = "Shows a synthetic group-full notice without sending chat or group actions.",
      run = function()
        Cards().ShowGroupFull(ctx)
        return done("SIM_ACTION_A2_DONE")
      end,
    },
    {
      id = "A3",
      category = "group",
      status = "green",
      titleKey = "SIM_ACTION_A3_TITLE",
      descKey = "SIM_ACTION_A3_DESC",
      title = "Joined own key search",
      description = "Live card for joining your own LFG key search, with you as the leader.",
      run = function()
        Cards().ShowJoinedOwnListing(ctx)
        return done("SIM_ACTION_A3_DONE")
      end,
    },
    {
      id = "A4",
      category = "group",
      status = "green",
      titleKey = "SIM_ACTION_A4_TITLE",
      descKey = "SIM_ACTION_A4_DESC",
      title = "Non-Mythic dungeon warning",
      description = "Live dungeon-entry card: your current dungeon, else the target dungeon on Normal.",
      run = function()
        Cards().ShowInstanceEntry(ctx, "party")
        return done("SIM_ACTION_A4_DONE")
      end,
    },
    {
      id = "A6",
      category = "group",
      status = "green",
      titleKey = "SIM_ACTION_A6_TITLE",
      descKey = "SIM_ACTION_A6_DESC",
      title = "Raid invite",
      description = "Live raid-invite card for a simulated raid group, with your own role.",
      run = function()
        Cards().ShowAcceptedRaidInvite(ctx)
        return done("SIM_ACTION_A6_DONE")
      end,
    },
    {
      id = "A7",
      category = "group",
      status = "green",
      titleKey = "SIM_ACTION_A7_TITLE",
      descKey = "SIM_ACTION_A7_DESC",
      title = "Raid entered",
      description = "Live raid-entry card: your current raid, else a simulated raid on Heroic.",
      run = function()
        Cards().ShowInstanceEntry(ctx, "raid")
        return done("SIM_ACTION_A7_DONE")
      end,
    },
    {
      id = "A8",
      category = "group",
      status = "green",
      titleKey = "SIM_ACTION_A8_TITLE",
      descKey = "SIM_ACTION_A8_DESC",
      title = "Lead transferred",
      description = "Live notice shown when group lead passes to you.",
      run = function()
        Cards().ShowLeadTransferred(ctx)
        return done("SIM_ACTION_A8_DONE")
      end,
    },
    {
      id = "A5",
      category = "group",
      status = "green",
      titleKey = "SIM_ACTION_A5_TITLE",
      descKey = "SIM_ACTION_A5_DESC",
      title = "Incoming summon sound",
      description = "Plays the local incoming-summon preview sound only; no summon event is faked.",
      run = function()
        local soundUtils = ctx.addonTable and ctx.addonTable.SoundUtils
        if type(soundUtils) == "table" and type(soundUtils.PlayIncomingSummon) == "function" then
          soundUtils.PlayIncomingSummon()
        end
        return done("SIM_ACTION_A5_DONE")
      end,
    },
    {
      id = "B1",
      kind = "primary",
      status = "green",
      titleKey = "SIM_ACTION_B1_TITLE",
      descKey = "SIM_ACTION_B1_DESC",
      title = "Full feature preview",
      description = "Re-applies all demo feature data: stats, flags, nameplates, alerts, cooldowns and notices.",
      run = function()
        FactoryDemo.ApplyFullPreview(ctx)
        return done("SIM_ACTION_B1_DONE")
      end,
    },
    {
      id = "B2",
      category = "group",
      status = "green",
      titleKey = "SIM_ACTION_B2_TITLE",
      descKey = "SIM_ACTION_B2_DESC",
      title = "Ready-check active",
      description = "Simulates an active ready-check waiting state in the roster UI.",
      run = function()
        if ctx._demoReadyCheckMode == "active" then
          ClearDemoReadyCheckPreview(ctx)
          return done("SIM_ACTION_CLEARED")
        end
        ApplyReadyCheckActivePreview(ctx)
        return done("SIM_ACTION_B2_DONE")
      end,
    },
    {
      id = "B3",
      category = "group",
      status = "green",
      titleKey = "SIM_ACTION_B3_TITLE",
      descKey = "SIM_ACTION_B3_DESC",
      title = "Ready-check result hold",
      description = "Simulates held ready and declined markers after a ready-check finishes.",
      run = function()
        if ctx._demoReadyCheckMode == "result" then
          ClearDemoReadyCheckPreview(ctx)
          return done("SIM_ACTION_CLEARED")
        end
        ApplyDemoReadyCheckPreview(ctx)
        return done("SIM_ACTION_B3_DONE")
      end,
    },
    {
      id = "C1",
      category = "mplus",
      status = "green",
      titleKey = "SIM_ACTION_C1_TITLE",
      descKey = "SIM_ACTION_C1_DESC",
      title = "M+ timer and pull",
      description = "Simulates the M+ timer, death time and kill-count pull row.",
      run = function()
        SetDemoTimerData(ctx, ctx._demoRuntimeState or {})
        return done("SIM_ACTION_C1_DONE")
      end,
    },
    {
      id = "C5",
      category = "mplus",
      status = "green",
      titleKey = "SIM_ACTION_C5_TITLE",
      descKey = "SIM_ACTION_C5_DESC",
      title = "Before key start",
      description = "Shows the killtracker before the key starts: gold bar, light sweep, pulsing target.",
      run = function()
        SetDemoPreKeyData(ctx, ctx._demoRuntimeState or {})
        return done("SIM_ACTION_C5_DONE")
      end,
    },
    {
      id = "C6",
      category = "mplus",
      status = "green",
      titleKey = "SIM_ACTION_C6_TITLE",
      descKey = "SIM_ACTION_C6_DESC",
      title = "Talents & loot check",
      description = "Real talent and loot check for the target dungeon; its buttons really switch.",
      run = function()
        Cards().ShowLoadoutCheck(ctx)
        return done("SIM_ACTION_C6_DONE")
      end,
    },
    {
      id = "C2",
      category = "mplus",
      status = "green",
      titleKey = "SIM_ACTION_C2_TITLE",
      descKey = "SIM_ACTION_C2_DESC",
      title = "Combat cooldown tracker",
      description = "Simulates battle resurrection and lust cooldown tracker states.",
      run = function()
        if ctx.cdTrackerController and type(ctx.cdTrackerController.SetDemoData) == "function" then
          ctx.cdTrackerController.SetDemoData({
            bres = { charges = 0, maxCharges = 1, cooldownRemain = 112, cooldownDuration = 600 },
            lust = { remain = 23, duration = 600, icon = nil },
          })
        end
        if ctx.rosterPanelController and type(ctx.rosterPanelController.RefreshCdTracker) == "function" then
          ctx.rosterPanelController.RefreshCdTracker()
        end
        return done("SIM_ACTION_C2_DONE")
      end,
    },
    {
      id = "C3",
      category = "mplus",
      status = "green",
      titleKey = "SIM_ACTION_C3_TITLE",
      descKey = "SIM_ACTION_C3_DESC",
      title = "Portal navigator",
      description = "Shows the Timeways portal navigator preview with demo map slots.",
      run = function()
        ShowDemoPortalNavigator(ctx, L())
        return done("SIM_ACTION_C3_DONE")
      end,
    },
    {
      id = "C4",
      category = "mplus",
      status = "green",
      titleKey = "SIM_ACTION_C4_TITLE",
      descKey = "SIM_ACTION_C4_DESC",
      title = "Nameplate and tooltip forces",
      description = "Enables the M+ mob forces tooltip/nameplate test values.",
      run = function()
        ApplyDemoMobForces(ctx)
        return done("SIM_ACTION_C4_DONE")
      end,
    },
    {
      id = "D1",
      category = "group",
      status = "green",
      titleKey = "SIM_ACTION_D1_TITLE",
      descKey = "SIM_ACTION_D1_DESC",
      title = "Share Keys cooldown",
      description = "Starts the local Share Keys cooldown preview.",
      run = function()
        if ctx._demoShareKeysCooldownActive == true then
          ClearDemoShareKeysCooldown(ctx)
          return done("SIM_ACTION_CLEARED")
        end
        ApplyDemoShareKeysCooldown(ctx, SIMULATION_TABLET_SHARE_KEYS_COOLDOWN_SECONDS)
        return done("SIM_ACTION_D1_DONE")
      end,
    },
    {
      id = "E1",
      category = "alerts",
      status = "green",
      titleKey = "SIM_ACTION_E1_TITLE",
      descKey = "SIM_ACTION_E1_DESC",
      title = "Tank death alert",
      description = "Shows the tank death alert preview.",
      run = function()
        if type(ctx.ShowRoleDeathAlert) == "function" then
          ctx.ShowRoleDeathAlert("TANK", "party1")
        end
        return done("SIM_ACTION_E1_DONE")
      end,
    },
    {
      id = "E2",
      category = "alerts",
      status = "green",
      titleKey = "SIM_ACTION_E2_TITLE",
      descKey = "SIM_ACTION_E2_DESC",
      title = "Healer death alert",
      description = "Shows the healer death alert preview.",
      run = function()
        if type(ctx.ShowRoleDeathAlert) == "function" then
          ctx.ShowRoleDeathAlert("HEALER", "party2")
        end
        return done("SIM_ACTION_E2_DONE")
      end,
    },
    {
      id = "E3",
      category = "alerts",
      status = "green",
      titleKey = "SIM_ACTION_E3_TITLE",
      descKey = "SIM_ACTION_E3_DESC",
      title = "Power Infusion alert",
      description = "Power Infusion on you from a simulated party priest: chat and center alert.",
      run = function()
        Cards().ShowPowerInfusion(ctx)
        return done("SIM_ACTION_E3_DONE")
      end,
    },
    {
      id = "E4",
      category = "alerts",
      status = "green",
      titleKey = "SIM_ACTION_E4_TITLE",
      descKey = "SIM_ACTION_E4_DESC",
      title = "Sound preview",
      description = "Runs the ready-check sound preview hook.",
      run = function()
        ApplyDemoAlertAndSoundPreview(ctx, L())
        return done("SIM_ACTION_E4_DONE")
      end,
    },
    -- E5 stays retired (the VIP DK preview moved to isiBlightfallTracker).
    {
      id = "E6",
      category = "alerts",
      status = "green",
      titleKey = "SIM_ACTION_E6_TITLE",
      descKey = "SIM_ACTION_E6_DESC",
      title = "Missed kick",
      description = "Shows the missed-kick notice and plays its sound preview.",
      run = function()
        -- Preview only: no kick, no key and no combat needed, and the alert
        -- settings stay untouched (rule 236).
        if type(ctx.ShowMissedKickAlert) == "function" then
          ctx.ShowMissedKickAlert({ preview = true })
        end
        return done("SIM_ACTION_E6_DONE")
      end,
    },
    {
      id = "F1",
      category = "extras",
      status = "green",
      titleKey = "SIM_ACTION_F1_TITLE",
      descKey = "SIM_ACTION_F1_DESC",
      title = "Stats box preview",
      description = "Shows the movable stats box with your character's own stats.",
      run = function()
        ApplyDemoStatsBox(ctx)
        return done("SIM_ACTION_F1_DONE")
      end,
    },
    {
      id = "F2",
      category = "extras",
      status = "green",
      titleKey = "SIM_ACTION_F2_TITLE",
      descKey = "SIM_ACTION_F2_DESC",
      title = "LFG flags and bonus markers",
      description = "Enables LFG flags and class bonus marker previews.",
      run = function()
        ApplyDemoLfgFlags(ctx)
        return done("SIM_ACTION_F2_DONE")
      end,
    },
    {
      id = "F3",
      kind = "reset",
      status = "green",
      titleKey = "SIM_ACTION_F3_TITLE",
      descKey = "SIM_ACTION_F3_DESC",
      title = "Clear simulation state",
      description = "Clears timer and feature preview state, then keeps the tablet open.",
      run = function()
        FactoryDemo.ClearSimulationTabletState(ctx)
        if type(ctx.ShowSimulationTablet) == "function" then
          ctx.ShowSimulationTablet()
        end
        return done("SIM_ACTION_F3_DONE")
      end,
    },
  }
end

--- Clears everything the tablet actions can set: demo timer, kill-track and
--- cooldown data, the demo queue target (the real one comes back), the
--- feature previews including the nameplate test mode, and the B1 settings
--- overrides (restored from their snapshot). Used by F3 and by closing a
--- tablet that was used outside the test / demo mode.
function FactoryDemo.ClearSimulationTabletState(ctx)
  if ctx._simulationTabletClearing == true then
    return
  end
  ctx._simulationTabletClearing = true
  local ok, err = pcall(function()
    ClearDemoTimerData(ctx)
    ClearDemoFeatureData(ctx)
    if ctx.rosterPanelController and type(ctx.rosterPanelController.RefreshKillTrackRow) == "function" then
      ctx.rosterPanelController.RefreshKillTrackRow()
    end
  end)
  ctx._simulationTabletDirty = false
  ctx._simulationTabletClearing = false
  if not ok then
    error(err, 0)
  end
end

-- Every executable action marks the tablet dirty, so closing it only cleans
-- up after previews it really started; an untouched tablet leaves live state
-- (ready check, Share Keys cooldown) alone.
local function TrackTabletActions(ctx, actions)
  for _, action in ipairs(actions) do
    local run = action.run
    if type(run) == "function" then
      action.run = function(...)
        ctx._simulationTabletDirty = true
        return run(...)
      end
    end
  end
  return actions
end

-- Outside the test / demo mode nothing else ends the previews: closing the
-- tablet (close button, `/isilive sim`, ESC) restores the live state. Inside
-- those modes their own exit owns the cleanup.
local function HandleSimulationTabletHidden(ctx)
  if ctx._demoFeatureClearing == true or ctx._simulationTabletClearing == true then
    return
  end
  if ctx._simulationTabletDirty ~= true or FactoryDemo.IsPreviewModeActive(ctx) then
    return
  end
  FactoryDemo.ClearSimulationTabletState(ctx)
end

-- Tablet sections in the order of a real evening: group, before the key, in
-- the key, key end, alerts, interface. This list is the single place that
-- decides where an action sits and in which order; an action missing here
-- lands at the end of "ui" so nothing new can vanish from the tablet.
local DEMO_TABLET_SECTIONS = {
  { key = "group", ids = { "A1", "A3", "A2", "A8", "A6", "A7", "A4", "F2" } },
  { key = "prekey", ids = { "C3", "C6", "B2", "B3", "D1", "C5" } },
  { key = "inkey", ids = { "C1", "C2", "C4", "C14", "C13" } },
  { key = "keyend", ids = { "C7", "C8", "C9", "C10", "C12" } },
  { key = "alerts", ids = { "E1", "E2", "E3", "E6", "E4", "A5" } },
  { key = "ui", ids = { "F1", "F5", "F6", "F8", "F4" } },
  -- Built from the language and font lists, so its ids are not listed here.
  { key = "lang", ids = {} },
}
FactoryDemo.TABLET_SECTIONS = DEMO_TABLET_SECTIONS

local function ApplyTabletSections(actions)
  local placement = {}
  for sectionIndex, section in ipairs(DEMO_TABLET_SECTIONS) do
    for position, id in ipairs(section.ids) do
      placement[id] = { category = section.key, rank = sectionIndex * 100 + position }
    end
  end
  local sectionIndexByKey = {}
  for sectionIndex, section in ipairs(DEMO_TABLET_SECTIONS) do
    sectionIndexByKey[section.key] = sectionIndex
  end
  local uiIndex = sectionIndexByKey.ui
  for index, action in ipairs(actions) do
    local place = placement[action.id]
    if action.kind == "primary" or action.kind == "reset" then
      action._rank = index
    elseif place then
      action.category = place.category
      action._rank = place.rank
    elseif sectionIndexByKey[action.category] then
      -- Generated actions keep their own section, in build order.
      action._rank = sectionIndexByKey[action.category] * 100 + 50 + index / 1000
    else
      action.category = "ui"
      action._rank = uiIndex * 100 + 50 + index / 1000
    end
  end
  table.sort(actions, function(a, b)
    return a._rank < b._rank
  end)
  return actions
end

-- The tablet frame is only reachable through `/isilive sim` and the demo
-- preview, so the controller (frame, buttons, action palette) is created on
-- the first Show/Toggle instead of during addon initialization.
function FactoryDemo.InitializeSimulationTablet(ctx)
  local module = ctx.addonTable and ctx.addonTable.SimulationTablet
  if type(module) ~= "table" or type(module.CreateController) ~= "function" then
    return
  end

  local controller = nil
  local function EnsureController()
    if controller == nil then
      controller = module.CreateController({
        anchorFrame = ctx.mainFrame,
        getL = ctx.GetL,
        getActions = function()
          if type(ctx._simulationTabletActions) ~= "table" then
            ctx._simulationTabletActions = ApplyTabletSections(
              TrackTabletActions(
                ctx,
                AppendDemoLanguageFontActions(
                  ctx,
                  AppendCardMotionActions(
                    ctx,
                    AppendDemoToggleActions(ctx, AppendDemoKeyEndActions(ctx, BuildSimulationTabletActions(ctx)))
                  )
                )
              )
            )
          end
          return ctx._simulationTabletActions
        end,
      })
      ctx.simulationTabletController = controller
      local frame = type(controller) == "table" and controller.frame or nil
      if type(frame) == "table" and type(frame.HookScript) == "function" then
        frame:HookScript("OnHide", function()
          HandleSimulationTabletHidden(ctx)
        end)
      end
    end
    return controller
  end

  -- Docking only matters for a tablet that exists; before the first open
  -- there is nothing to anchor.
  ctx.RefreshSimulationTabletDock = function()
    if controller and type(controller.RefreshDock) == "function" then
      controller.RefreshDock()
    end
  end
  if ctx.mainUI and type(ctx.mainUI.SetPositionChangedHandler) == "function" then
    ctx.mainUI.SetPositionChangedHandler(ctx.RefreshSimulationTabletDock)
  end

  ctx.ShowSimulationTablet = function()
    local current = EnsureController()
    if current and type(current.Show) == "function" then
      current.Show()
    end
  end
  ctx.HideSimulationTablet = function()
    if controller and type(controller.Hide) == "function" then
      controller.Hide()
    end
  end
  ctx.ToggleSimulationTablet = function()
    local current = EnsureController()
    if current and type(current.Toggle) == "function" then
      current.Toggle()
      return true
    end
    return false
  end
end

function FactoryDemo.BuildTestModeControllerCallbacks(ctx, runtimeState)
  ctx._demoRuntimeState = runtimeState
  return {
    setDemoTimerData = function()
      SetDemoTimerData(ctx, runtimeState)
    end,
    clearDemoTimerData = function()
      ClearDemoTimerData(ctx)
    end,
    setDemoFeatureData = function()
      StartDemoFeaturePreview(ctx)
    end,
    clearDemoFeatureData = function()
      ClearDemoFeatureData(ctx)
      -- The test mode exit has cleared timer and feature previews, so a later
      -- tablet close has nothing left to restore.
      ctx._simulationTabletDirty = false
    end,
  }
end

return FactoryDemo
