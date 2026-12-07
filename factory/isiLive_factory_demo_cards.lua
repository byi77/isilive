local _, addonTable = ...
addonTable = addonTable or {}

local FI = addonTable._FactoryInternal or {}
addonTable._FactoryInternal = FI

-- Card triggers of the simulation tablet. Every card goes through the live
-- builder or renderer with the loaded player's real data; only what cannot
-- exist without a group is simulated (the invite itself, its leader and
-- title, a raid outside a raid). Without an own keystone the target is the
-- active season's first dungeon at +15.
local FactoryDemoCards = {}
FI.FactoryDemoCards = FactoryDemoCards

-- Test harnesses may load this file without Validators; treat nothing as secret there.
local IsSecretValue = addonTable.Validators and addonTable.Validators.IsSecretValue
  or function(_value)
    return false
  end

local DEMO_TARGET_KEY_LEVEL = 15
local DEMO_PI_CASTER_NAME = "Velindra-Hyjal"
local DEMO_INVITE_LEADER_NAME = "isiLive-Demo"
local DEMO_RAID_GROUP_NAME = "isiLive Raid Demo"

local function PlainCall(fn, ...)
  if type(fn) ~= "function" then
    return nil
  end
  local ok, a, b, c, d = pcall(fn, ...)
  if not ok or IsSecretValue(a) or IsSecretValue(b) or IsSecretValue(c) or IsSecretValue(d) then
    return nil
  end
  return a, b, c, d
end

local function GetL(ctx)
  return ctx.GetL and ctx.GetL() or {}
end

local function GetSeasonData(ctx)
  return (ctx.modules and ctx.modules.seasonData) or (ctx.addonTable and ctx.addonTable.SeasonData)
end

-- Addon language, resolved per call: the cards are rebuilt on a language switch.
local function ResolveSeasonDungeonName(ctx, mapID)
  local name = type(ctx.GetDungeonName) == "function" and ctx.GetDungeonName(mapID) or nil
  return type(name) == "string" and name ~= "" and name or nil
end

local function ReadOwnedKeystone()
  local mythicPlus = rawget(_G, "C_MythicPlus")
  if type(mythicPlus) ~= "table" then
    return nil, nil
  end
  local mapID = PlainCall(mythicPlus.GetOwnedKeystoneChallengeMapID)
  local level = PlainCall(mythicPlus.GetOwnedKeystoneLevel)
  if type(mapID) ~= "number" or mapID <= 0 or type(level) ~= "number" or level <= 0 then
    return nil, nil
  end
  return mapID, level
end

--- Target of the previews: the player's own keystone (map and level), else
--- the active season's first dungeon at +15. Without an active season there
--- is no verified target and the previews render without a dungeon.
--- @return number|nil mapID, string|nil name, number level
function FactoryDemoCards.ResolveTarget(ctx)
  local ownMapID, ownLevel = ReadOwnedKeystone()
  local ownName = ownMapID and ResolveSeasonDungeonName(ctx, ownMapID) or nil
  if ownName then
    return ownMapID, ownName, ownLevel
  end
  local seasonData = GetSeasonData(ctx)
  if type(seasonData) ~= "table" or type(seasonData.GetOrderedMapIDs) ~= "function" then
    return nil, nil, DEMO_TARGET_KEY_LEVEL
  end
  local orderedMapIDs = seasonData.GetOrderedMapIDs()
  local mapID = type(orderedMapIDs) == "table" and orderedMapIDs[1] or nil
  local name = type(mapID) == "number" and ResolveSeasonDungeonName(ctx, mapID) or nil
  if not name then
    return nil, nil, DEMO_TARGET_KEY_LEVEL
  end
  return mapID, name, DEMO_TARGET_KEY_LEVEL
end

local function ReadPlayerFullName()
  local name, realm = PlainCall(rawget(_G, "UnitFullName"), "player")
  if type(name) ~= "string" or name == "" then
    return nil
  end
  if type(realm) ~= "string" or realm == "" then
    realm = PlainCall(rawget(_G, "GetNormalizedRealmName"))
  end
  if type(realm) == "string" and realm ~= "" then
    return name .. "-" .. realm
  end
  return name
end

-- Simulated M+ invite for the live accepted-invite card. `ownListing` turns
-- it into the joined-own-listing variant (the player leads the search).
local function BuildInvitePayload(ctx, ownListing)
  local L = GetL(ctx)
  local mapID, name, level = FactoryDemoCards.ResolveTarget(ctx)
  local payload = {
    mapID = mapID,
    level = level,
    leaderName = DEMO_INVITE_LEADER_NAME,
    groupName = name and string.format("+%d %s", level, name) or nil,
  }
  if ownListing then
    payload.leaderName = ReadPlayerFullName() or DEMO_INVITE_LEADER_NAME
    payload.title = L.INVITE_ACCEPTED_NOTICE_TITLE_OWN_LFG_LISTING or "isiLive - LFG key search"
  end
  return payload
end

--- Center-notice payload of the accepted-invite card for the stacked full
--- preview: { message, durationSeconds, dungeonName, activityID, showOptions }.
function FactoryDemoCards.BuildAcceptedInviteNotice(ctx, ownListing)
  local build = FI.BuildAcceptedInviteNoticeArgs
  if type(build) ~= "function" then
    return nil
  end
  local args = build(ctx, ctx.modules or {}, BuildInvitePayload(ctx, ownListing))
  -- The simulated group title carries the dungeon name, so the whole payload
  -- is rebuilt on a language switch.
  args.options.rebuild = function()
    return FactoryDemoCards.BuildAcceptedInviteNotice(ctx, ownListing)
  end
  return {
    message = nil,
    durationSeconds = nil,
    dungeonName = args.dungeonName,
    activityID = args.activityID,
    showOptions = args.options,
  }
end

local function ShowNotice(ctx, notice)
  if notice and type(ctx.ShowCenterNotice) == "function" then
    ctx.ShowCenterNotice(
      notice.message,
      notice.durationSeconds,
      notice.dungeonName,
      notice.activityID,
      notice.showOptions
    )
  end
end

function FactoryDemoCards.ShowAcceptedInvite(ctx)
  ShowNotice(ctx, FactoryDemoCards.BuildAcceptedInviteNotice(ctx, false))
end

function FactoryDemoCards.ShowJoinedOwnListing(ctx)
  ShowNotice(ctx, FactoryDemoCards.BuildAcceptedInviteNotice(ctx, true))
end

-- Raid invite: the raid and its title are simulated, the role is the
-- player's own.
function FactoryDemoCards.ShowAcceptedRaidInvite(ctx)
  local render = FI.RenderAcceptedRaidInviteNotice
  if type(render) ~= "function" then
    return
  end
  render(ctx, ctx.modules or {}, {
    mapNameKey = "SIM_RAID_NAME",
    mapName = "Raid (simulated)",
    groupName = DEMO_RAID_GROUP_NAME,
  }, false)
end

local function ReadCurrentInstance()
  local name, instanceType, difficultyID = PlainCall(rawget(_G, "GetInstanceInfo"))
  if type(name) ~= "string" or name == "" then
    return nil
  end
  return { name = name, instanceType = instanceType, difficultyID = difficultyID }
end

--- Center-notice payload of the instance-entry card ("party" or "raid"),
--- built by the live Status builder. Inside a matching instance it names that
--- instance; otherwise the dungeon is the preview target on Normal and the raid
--- is simulated.
function FactoryDemoCards.BuildInstanceEntryNotice(ctx, instanceType)
  local status = ctx.addonTable and ctx.addonTable.Status
  if type(status) ~= "table" or type(status.BuildInstanceEntryNotice) ~= "function" then
    return nil
  end
  local L = GetL(ctx)
  local current = ReadCurrentInstance()
  local name, difficultyText
  if current and current.instanceType == instanceType then
    name = status.ResolveInstanceDisplayName(current.name)
    local raidKey = instanceType == "raid" and addonTable.Difficulties.GetRaidLabelKey(current.difficultyID) or nil
    difficultyText = raidKey and L[raidKey] or nil
  end
  if instanceType == "raid" then
    name = name or L.SIM_RAID_NAME or "Raid (simulated)"
    difficultyText = difficultyText or L.DUNGEON_DIFF_RAID_HEROIC or "Heroic"
  else
    name = name or select(2, FactoryDemoCards.ResolveTarget(ctx))
    difficultyText = difficultyText or L.DUNGEON_DIFF_NORMAL or "Normal"
  end
  local template, showOptions = status.BuildInstanceEntryNotice(L, instanceType, difficultyText, name)
  showOptions.rebuild = function()
    return FactoryDemoCards.BuildInstanceEntryNotice(ctx, instanceType)
  end
  return {
    message = string.format(template, difficultyText),
    durationSeconds = 120,
    dungeonName = nil,
    activityID = nil,
    showOptions = showOptions,
  }
end

function FactoryDemoCards.ShowInstanceEntry(ctx, instanceType)
  ShowNotice(ctx, FactoryDemoCards.BuildInstanceEntryNotice(ctx, instanceType))
end

-- Same call as the live leader watch.
function FactoryDemoCards.ShowLeadTransferred(ctx)
  local function Build()
    return { message = GetL(ctx).LEAD_TRANSFERRED_CENTER, durationSeconds = 20, showOptions = { rebuild = Build } }
  end
  ShowNotice(ctx, Build())
end

-- Has no live counterpart: the tablet's own group-full card.
local function BuildGroupFullOptions(ctx)
  local L = GetL(ctx)
  return {
    eyebrow = L.SIM_GROUP_FULL_EYEBROW or "LFG simulation",
    title = L.SIM_GROUP_FULL_TITLE or "isiLive - Group is full",
    fields = {
      { label = L.SIM_NOTICE_LABEL_STATE or "State:", value = L.SIM_GROUP_FULL_VALUE or "Group full" },
      {
        label = L.SIM_NOTICE_LABEL_HINT or "Hint:",
        value = L.SIM_GROUP_FULL_HINT or "No group action and no chat post were sent.",
        warning = true,
      },
    },
    persistent = true,
    rebuild = function()
      return { durationSeconds = 120, showOptions = BuildGroupFullOptions(ctx) }
    end,
  }
end

function FactoryDemoCards.ShowGroupFull(ctx)
  if type(ctx.ShowCenterNotice) == "function" then
    ctx.ShowCenterNotice(nil, 120, nil, nil, BuildGroupFullOptions(ctx))
  end
end

--- The real talent & loot check for the preview target: the player's own
--- loadouts and loot spec; its buttons really switch (out of combat).
function FactoryDemoCards.ShowLoadoutCheck(ctx)
  local loadoutCheck = ctx.addonTable and ctx.addonTable.LoadoutCheck
  if type(loadoutCheck) ~= "table" or type(loadoutCheck.ShowPreview) ~= "function" then
    return false
  end
  local mapID, name = FactoryDemoCards.ResolveTarget(ctx)
  return loadoutCheck.ShowPreview(mapID, name)
end

function FactoryDemoCards.HideLoadoutCheck(ctx)
  local loadoutCheck = ctx.addonTable and ctx.addonTable.LoadoutCheck
  if type(loadoutCheck) == "table" and type(loadoutCheck.HidePreview) == "function" then
    loadoutCheck.HidePreview()
  end
end

-- Card stack previews (rule 242). `helpers.showPortalNavigator()` shows the
-- demo portal navigator (owned by factory/isiLive_factory_demo.lua).
local MOTION_TOUR_STEP_SECONDS = 0.9

local function HideTourCards(ctx)
  if type(ctx.SetCenterNoticeVisible) == "function" then
    ctx.SetCenterNoticeVisible(false)
  end
  FactoryDemoCards.HideLoadoutCheck(ctx)
  if type(ctx.SetPortalNavigatorVisible) == "function" then
    ctx.SetPortalNavigatorVisible(false)
  end
end

--- Three different cards at once: accepted invite, talent & loot check and
--- portal navigator, stacked as one card.
function FactoryDemoCards.ShowCardStack(ctx, helpers)
  FactoryDemoCards.ShowAcceptedInvite(ctx)
  FactoryDemoCards.ShowLoadoutCheck(ctx)
  if type(helpers) == "table" and type(helpers.showPortalNavigator) == "function" then
    helpers.showPortalNavigator()
  end
end

local function IsInCombat()
  local inCombat = rawget(_G, "InCombatLockdown")
  return type(inCombat) == "function" and inCombat() == true
end

--- Plays every show/hide motion once, one step per MOTION_TOUR_STEP_SECONDS:
--- the cards slide in one after the other, the middle card leaves (the one
--- below slides up), then the rest; finally the main window fades out and in
--- (out of combat). A newer tour cancels a running one.
function FactoryDemoCards.PlayMotionTour(ctx, helpers)
  local timer = rawget(_G, "C_Timer")
  if type(timer) ~= "table" or type(timer.After) ~= "function" then
    FactoryDemoCards.ShowCardStack(ctx, helpers)
    return false
  end
  local showPortal = type(helpers) == "table" and helpers.showPortalNavigator or function() end
  local mainWasVisible = type(ctx.IsMainFrameVisible) == "function" and ctx.IsMainFrameVisible() == true
  local function SetMainVisible(visible)
    if mainWasVisible and not IsInCombat() and type(ctx.SetMainFrameVisible) == "function" then
      ctx.SetMainFrameVisible(visible, { reason = "simulation", skipShowCallbacks = true })
    end
  end
  local steps = {
    function()
      FactoryDemoCards.ShowAcceptedInvite(ctx)
    end,
    function()
      FactoryDemoCards.ShowLoadoutCheck(ctx)
    end,
    showPortal,
    function()
      FactoryDemoCards.HideLoadoutCheck(ctx)
    end,
    function()
      if type(ctx.SetCenterNoticeVisible) == "function" then
        ctx.SetCenterNoticeVisible(false)
      end
    end,
    function()
      if type(ctx.SetPortalNavigatorVisible) == "function" then
        ctx.SetPortalNavigatorVisible(false)
      end
    end,
    function()
      SetMainVisible(false)
    end,
    function()
      SetMainVisible(true)
    end,
  }
  ctx._motionTourToken = (ctx._motionTourToken or 0) + 1
  local token = ctx._motionTourToken
  HideTourCards(ctx)
  for index, step in ipairs(steps) do
    timer.After(index * MOTION_TOUR_STEP_SECONDS, function()
      if ctx._motionTourToken == token then
        step()
      end
    end)
  end
  return true
end

-- What's new card (rule 256, tablet action F8): the newest entry exactly as
-- after login, without touching IsiLiveDB.whatsNewSeen. A second click while
-- it is open closes it.
local function IsCenterNoticeActive(ctx)
  local notice = ctx.centerNotice
  return type(notice) == "table" and type(notice.IsActive) == "function" and notice.IsActive() == true
end

function FactoryDemoCards.ToggleWhatsNew(ctx)
  if ctx._demoWhatsNewShown == true and IsCenterNoticeActive(ctx) then
    ctx._demoWhatsNewShown = false
    if type(ctx.SetCenterNoticeVisible) == "function" then
      ctx.SetCenterNoticeVisible(false)
    end
    return false
  end
  local whatsNew = ctx.addonTable and ctx.addonTable.WhatsNew
  local entry = type(whatsNew) == "table" and type(whatsNew.GetLatest) == "function" and whatsNew.GetLatest() or nil
  if type(entry) ~= "table" or type(whatsNew.BuildCard) ~= "function" or type(ctx.ShowCenterNotice) ~= "function" then
    return false
  end
  ctx.ShowCenterNotice(
    nil,
    whatsNew.DURATION_SECONDS,
    nil,
    nil,
    whatsNew.BuildCard(entry, function()
      return GetL(ctx)
    end)
  )
  ctx._demoWhatsNewShown = true
  return true
end

--- Tablet actions F5 (card stack), F6 (motion tour) and F8 (what's new
--- card), appended to `actions`.
function FactoryDemoCards.AppendCardMotionActions(ctx, actions, helpers)
  local function Done()
    local locale = GetL(ctx)
    return locale.SIM_ACTION_DONE or "Simulation applied."
  end
  table.insert(actions, {
    id = "F5",
    category = "extras",
    status = "green",
    titleKey = "SIM_ACTION_F5_TITLE",
    descKey = "SIM_ACTION_F5_DESC",
    title = "Card stack",
    description = "Shows three cards at once: invite, talent & loot check and portal navigator as one card.",
    run = function()
      FactoryDemoCards.ShowCardStack(ctx, helpers)
      return Done()
    end,
  })
  table.insert(actions, {
    id = "F6",
    category = "extras",
    status = "green",
    titleKey = "SIM_ACTION_F6_TITLE",
    descKey = "SIM_ACTION_F6_DESC",
    title = "Play animations",
    description = "Plays every card and window animation once: cards slide in and out, the main window fades.",
    run = function()
      FactoryDemoCards.PlayMotionTour(ctx, helpers)
      return Done()
    end,
  })
  table.insert(actions, {
    id = "F8",
    category = "extras",
    status = "green",
    titleKey = "SIM_ACTION_F8_TITLE",
    descKey = "SIM_ACTION_F8_DESC",
    title = "What's new card",
    description = "Shows the newest What's new card as after login; it stays unseen. Click again to close it.",
    run = function()
      FactoryDemoCards.ToggleWhatsNew(ctx)
      return Done()
    end,
  })
  return actions
end

-- Power Infusion on the loaded player from a simulated party priest. The
-- preview bypasses the duplicate latch so it renders on every replay.
function FactoryDemoCards.ShowPowerInfusion(ctx)
  if type(ctx.ShowPowerInfusionAnnounce) == "function" then
    ctx.ShowPowerInfusionAnnounce(DEMO_PI_CASTER_NAME, ReadPlayerFullName() or "Player", true, true)
  end
end

return FactoryDemoCards
