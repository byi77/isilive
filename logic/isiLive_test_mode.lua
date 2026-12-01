local _, addonTable = ...

addonTable = addonTable or {}

local TestMode = {}
addonTable.TestMode = TestMode

local function RequireFunction(value, name)
  return addonTable.Validators.RequireFunction(value, name, "TestMode")
end

local function ApplyDummyRioDeltaPreview(roster)
  if type(roster) ~= "table" then
    return
  end

  local incrementsByUnit = {
    player = 15,
    party1 = 12,
    party2 = 9,
    party3 = 6,
    party4 = 3,
  }

  for unit, increment in pairs(incrementsByUnit) do
    local info = roster[unit]
    local currentRio = info and tonumber(info.rio)
    if currentRio then
      info.rio = math.max(0, math.floor(currentRio) + increment)
    end
  end
end

local function BuildDeps(opts)
  opts = opts or {}
  local deps = {}
  deps.getL = RequireFunction(opts.getL, "getL")
  deps.printFn = opts.printFn or print
  deps.getState = RequireFunction(opts.getState, "getState")
  deps.setState = RequireFunction(opts.setState, "setState")
  deps.buildDummyRoster = RequireFunction(opts.buildDummyRoster, "buildDummyRoster")
  deps.setRoster = RequireFunction(opts.setRoster, "setRoster")
  deps.setMainFrameVisible = RequireFunction(opts.setMainFrameVisible, "setMainFrameVisible")
  deps.updateUI = RequireFunction(opts.updateUI, "updateUI")
  deps.updateLeaderButtons = RequireFunction(opts.updateLeaderButtons, "updateLeaderButtons")
  deps.showCenterNotice = RequireFunction(opts.showCenterNotice, "showCenterNotice")
  deps.resetInspectAll = RequireFunction(opts.resetInspectAll, "resetInspectAll")
  deps.clearLatestQueueState = RequireFunction(opts.clearLatestQueueState, "clearLatestQueueState")
  deps.updateMPlusTeleportButton = RequireFunction(opts.updateMPlusTeleportButton, "updateMPlusTeleportButton")
  deps.setCenterNoticeVisible = RequireFunction(opts.setCenterNoticeVisible, "setCenterNoticeVisible")
  deps.hideInviteHint = RequireFunction(opts.hideInviteHint, "hideInviteHint")
  deps.triggerGroupRosterUpdate = RequireFunction(opts.triggerGroupRosterUpdate, "triggerGroupRosterUpdate")
  deps.captureRioBaselineSnapshot = opts.captureRioBaselineSnapshot or function() end
  deps.clearRioBaselineSnapshot = opts.clearRioBaselineSnapshot or function() end
  deps.enableRioDeltaDisplay = opts.enableRioDeltaDisplay or function() end
  deps.setDemoTimerData = opts.setDemoTimerData or function() end
  deps.clearDemoTimerData = opts.clearDemoTimerData or function() end
  deps.setDemoFeatureData = opts.setDemoFeatureData or function() end
  deps.clearDemoFeatureData = opts.clearDemoFeatureData or function() end

  assert(type(deps.printFn) == "function", "isiLive: TestMode requires printFn")
  assert(type(deps.captureRioBaselineSnapshot) == "function", "isiLive: TestMode requires captureRioBaselineSnapshot")
  assert(type(deps.clearRioBaselineSnapshot) == "function", "isiLive: TestMode requires clearRioBaselineSnapshot")
  assert(type(deps.enableRioDeltaDisplay) == "function", "isiLive: TestMode requires enableRioDeltaDisplay")
  assert(type(deps.setDemoFeatureData) == "function", "isiLive: TestMode requires setDemoFeatureData")
  assert(type(deps.clearDemoFeatureData) == "function", "isiLive: TestMode requires clearDemoFeatureData")
  return deps
end

function TestMode.CreateController(opts)
  local deps = BuildDeps(opts)
  local controller = {}

  local function ApplyDummyPreviewState(statePatch, shouldPrintChat, previewVariant)
    local L = deps.getL()
    if type(statePatch) == "table" then
      deps.setState(statePatch)
    end
    -- Show before the dummy roster: opening a hidden window rebuilds the solo
    -- roster. After the state: in a group it replays GROUP_ROSTER_UPDATE,
    -- which the event gate holds back only while the test mode runs.
    deps.setMainFrameVisible(true)
    local dummyRoster = deps.buildDummyRoster({
      previewVariant = previewVariant,
      includeGhostMember = true,
    })
    deps.setRoster(dummyRoster)
    deps.captureRioBaselineSnapshot()
    ApplyDummyRioDeltaPreview(dummyRoster)
    deps.enableRioDeltaDisplay()
    deps.setDemoTimerData()
    deps.setDemoFeatureData()
    deps.updateUI()
    deps.updateLeaderButtons()

    if shouldPrintChat then
      deps.printFn(L.CHAT_QUEUE_PREFIX .. " | " .. L.TESTALL_CHAT_ACTIVE)
    end
  end

  -- The preview rewrites the roster, secure buttons and frame visibility, so it
  -- is never started during combat lockdown (and ends when combat begins, see
  -- ExitTestModeForCombat).
  local function RejectInCombat()
    local inCombat = rawget(_G, "InCombatLockdown")
    if type(inCombat) == "function" and inCombat() then
      deps.printFn(deps.getL().ERR_COMBAT_TEST)
      return true
    end
    return false
  end

  function controller.EnterFullDummyPreview()
    if RejectInCombat() then
      return false
    end
    -- The demo opens quietly: no lead-transfer notice, no alert, no card.
    -- Every notice waits for its tablet action (A8 shows this one).
    ApplyDummyPreviewState({
      isTestMode = true,
      isTestAllMode = true,
    }, true, "full")
    return true
  end

  function controller.RefreshActivePreview()
    local state = deps.getState()
    if not state.isTestMode and not state.isTestAllMode then
      return false
    end

    ApplyDummyPreviewState(nil, false, state.isTestAllMode and "full" or "standard")
    return true
  end

  -- keepVisible: the combat-start exit leaves the main frame open and only
  -- swaps the dummy roster for the real one.
  local function ExitPreview(keepVisible)
    local inCombat = rawget(_G, "InCombatLockdown")
    if type(inCombat) == "function" and inCombat() then
      return false
    end
    local state = deps.getState()
    if not state.isTestMode and not state.isTestAllMode then
      return false
    end

    local L = deps.getL()
    deps.setState({
      isTestMode = false,
      isTestAllMode = false,
    })
    deps.printFn(L.TEST_DISABLED)
    deps.clearRioBaselineSnapshot()
    deps.clearDemoTimerData()
    deps.clearDemoFeatureData()
    deps.setRoster({})
    deps.resetInspectAll()
    deps.clearLatestQueueState()
    deps.updateUI()
    deps.updateMPlusTeleportButton()
    deps.updateLeaderButtons()
    deps.setCenterNoticeVisible(false)
    deps.hideInviteHint()
    if not keepVisible then
      deps.setMainFrameVisible(false)
    end
    deps.triggerGroupRosterUpdate()
    return true
  end

  function controller.ExitTestMode()
    return ExitPreview(false)
  end

  -- Called from PLAYER_REGEN_DISABLED, which fires just before combat
  -- lockdown starts, so the cleanup can still touch secure frames.
  function controller.ExitTestModeForCombat()
    return ExitPreview(true)
  end

  function controller.ToggleStandardTestMode()
    local state = deps.getState()
    local L = deps.getL()
    if state.isStopped then
      deps.printFn(L.ERR_STOPPED_TEST)
      return
    end
    if state.isPaused then
      deps.printFn(L.ERR_PAUSED_TEST)
      return
    end

    if state.isTestMode then
      controller.ExitTestMode()
      return
    end

    if RejectInCombat() then
      return
    end
    deps.printFn(L.TEST_ENABLED)
    controller.EnterFullDummyPreview()
  end

  -- Toggles demo mode without closing the visualisation. Unlike ExitTestMode
  -- this path keeps the main frame visible and skips the trailing
  -- triggerGroupRosterUpdate / updateUI / setMainFrameVisible(false) — the
  -- caller in factory_controllers wires the real-group restore separately so
  -- it can SetWasInGroup(true) first and rebuild the solo-player entry on
  -- HandleNoGroup.
  function controller.ToggleDemoMode()
    local state = deps.getState()
    local L = deps.getL()
    if state.isStopped then
      deps.printFn(L.ERR_STOPPED_TEST)
      return
    end
    if state.isPaused then
      deps.printFn(L.ERR_PAUSED_TEST)
      return
    end

    if state.isTestMode or state.isTestAllMode then
      deps.setState({ isTestMode = false, isTestAllMode = false })
      deps.printFn(L.TEST_DISABLED)
      deps.clearRioBaselineSnapshot()
      deps.clearDemoTimerData()
      deps.clearDemoFeatureData()
      deps.setRoster({})
      deps.resetInspectAll()
      deps.clearLatestQueueState()
      deps.updateLeaderButtons()
      deps.setCenterNoticeVisible(false)
      deps.hideInviteHint()
      return
    end

    if RejectInCombat() then
      return
    end
    deps.printFn(L.TEST_ENABLED)
    controller.EnterFullDummyPreview()
  end

  return controller
end

-- Idle auto-exit: the demo ends after IDLE_SECONDS without input. "Input" is
-- a moved cursor or a moving character, sampled every CHECK_SECONDS while
-- the demo runs; the ticker stops itself once the demo is off.
TestMode.IDLE_SECONDS = 300
TestMode.IDLE_CHECK_SECONDS = 10

function TestMode.CreateIdleWatch(opts)
  local isActive = RequireFunction(opts.isActive, "isActive")
  local exit = RequireFunction(opts.exit, "exit")
  local newTicker = RequireFunction(opts.newTicker, "newTicker")
  local getTime = RequireFunction(opts.getTime, "getTime")
  local getCursor = opts.getCursor or function()
    return nil
  end
  local isMoving = opts.isMoving or function()
    return false
  end
  local idleSeconds = opts.idleSeconds or TestMode.IDLE_SECONDS
  local watch = {}
  local ticker, lastX, lastY, lastInputAt = nil, nil, nil, 0

  local function Stop()
    if ticker and type(ticker.Cancel) == "function" then
      ticker:Cancel()
    end
    ticker = nil
  end

  local function SampleInput()
    local x, y = getCursor()
    local moved = isMoving() == true or x ~= lastX or y ~= lastY
    lastX, lastY = x, y
    return moved
  end

  local function Check()
    if not isActive() then
      Stop()
      return
    end
    if SampleInput() then
      lastInputAt = getTime()
    elseif getTime() - lastInputAt >= idleSeconds then
      exit()
      -- A refused exit (combat lockdown) keeps the watch for the next sample.
      if not isActive() then
        Stop()
      end
    end
  end

  --- Arms the watch (idempotent); call whenever the demo turns on.
  function watch.Start()
    if not isActive() then
      return
    end
    lastX, lastY = getCursor()
    lastInputAt = getTime()
    if ticker == nil then
      ticker = newTicker(opts.checkSeconds or TestMode.IDLE_CHECK_SECONDS, Check)
    end
  end

  watch.Check = Check
  function watch.IsArmed()
    return ticker ~= nil
  end

  return watch
end
