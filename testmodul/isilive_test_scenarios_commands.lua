---@diagnostic disable: undefined-global, duplicate-set-field

local function BuildCommandLocale()
  return {
    HELP_HEADER = "Commands:",
    HELP_HELP = "/isilive help",
    HELP_ADMIN = "/isilive admin",
    ADMIN_HEADER = "Admin commands:",
    HELP_TESTALL = "/isilive testall",
    HELP_SIM = "/isilive sim",
    HELP_DEBUG_WINDOW = "/isilive debug on|off",
    HELP_DEBUG_NAMESPACE = "/isilive debug <topic>",
    HELP_TPTEST = "/isilive tptest",
    HELP_TPDEBUG = "/isilive tpdebug",
    HELP_SEASONDUMP = "/isilive seasondump (/isilive s2d)",
    HELP_HEARTHDUMP = "/isilive hearthdump",
    HELP_LOG = "/isilive log",
    HELP_QDEBUG = "/isilive qdebug",
    HELP_ERRORLOG = "/isilive errorlog",
    HELP_LOCK = "/isilive lock",
    HELP_UNLOCK = "/isilive unlock",
    HELP_RESETUI = "/isilive resetui",
    HELP_SETTINGS = "/isilive settings",
    HELP_BINDCHECK = "/isilive bindcheck",
    HELP_PERF = "/isilive perf",
    HELP_NPTEST = "/isilive nptest",
    HELP_NPSTATE = "/isilive npstate",
    HELP_RESET = "/isilive reset",
    ERR_STOPPED_TEST = "Addon is stopped.",
    ERR_PAUSED_TEST = "Addon is paused.",
    LOCKED = "Main frame position locked.",
    UNLOCKED = "Main frame position unlocked.",
    RESETUI_DONE = "Main frame reset to defaults and centered.",
  }
end

local function BuildCommandState(overrides)
  return {
    prints = {},
    isStopped = false,
    isPaused = false,
    isTestMode = false,
    isTestAllMode = false,
    testToggles = 0,
    fullPreviews = 0,
    mainFrameVisible = true,
    languageSet = nil,
    rosterUpdates = 0,
    runtimeLogEnabled = false,
    runtimeLogLevel = overrides and overrides.runtimeLogLevel or "normal",
    runtimeLogs = {},
    lockMainFramePosition = true,
    uiScale = 1.25,
    bgAlpha = 0.73,
    resetMainFramePositionCalls = 0,
    openSettingsCalls = 0,
    tpTestCalls = 0,
    tpDebugCalls = 0,
    seasonDumpCalls = 0,
    hearthDumpCalls = 0,
    dpsDumpCalls = 0,
    simToggleCalls = 0,
    _overrides = overrides or {},
  }
end

local function BuildRuntimeLogTail(state, limit)
  local count = tonumber(limit) or 20
  if count < 1 then
    count = 1
  elseif count > 100 then
    count = 100
  end
  local startIndex = #state.runtimeLogs - count + 1
  if startIndex < 1 then
    startIndex = 1
  end
  local out = {}
  for i = startIndex, #state.runtimeLogs do
    out[#out + 1] = state.runtimeLogs[i]
  end
  return out
end

local function BuildCommandDeps(state, L)
  local overrides = state._overrides or {}
  return {
    printFn = function(msg)
      table.insert(state.prints, tostring(msg))
    end,
    getL = function()
      return L
    end,
    getState = function()
      return state
    end,
    setState = function(patch)
      for k, v in pairs(patch) do
        state[k] = v
      end
    end,
    triggerGroupRosterUpdate = function()
      state.rosterUpdates = state.rosterUpdates + 1
    end,
    toggleStandardTestMode = function()
      state.testToggles = state.testToggles + 1
    end,
    enterFullDummyPreview = function()
      state.fullPreviews = state.fullPreviews + 1
    end,
    toggleSimulationTablet = function()
      state.simToggleCalls = state.simToggleCalls + 1
      return true
    end,
    setMainFrameVisible = function(visible)
      state.mainFrameVisible = visible
    end,
    getMainFrameLocked = function()
      return state.lockMainFramePosition ~= false
    end,
    setMainFrameLocked = function(locked)
      state.lockMainFramePosition = locked == true
    end,
    resetMainFramePosition = function()
      state.resetMainFramePositionCalls = state.resetMainFramePositionCalls + 1
      state.uiScale = 1.0
      state.bgAlpha = 0.50
    end,
    updateLeaderButtons = function() end,
    isPlayerLeader = overrides.isPlayerLeader or function()
      return false
    end,
    setLanguage = function(lang)
      state.languageSet = lang
    end,
    forceTeleportTestTarget = function()
      state.tpTestCalls = state.tpTestCalls + 1
    end,
    printTeleportDebug = function()
      state.tpDebugCalls = state.tpDebugCalls + 1
    end,
    printSeasonDebug = function()
      state.seasonDumpCalls = state.seasonDumpCalls + 1
    end,
    printSelfTest = function(verbose)
      state.selfTestCalls = (state.selfTestCalls or 0) + 1
      state.selfTestVerbose = verbose
    end,
    printHearthstoneDebug = function()
      state.hearthDumpCalls = state.hearthDumpCalls + 1
    end,
    printStatsDebug = function()
      state.dpsDumpCalls = state.dpsDumpCalls + 1
    end,
    setQueueDebugEnabled = function() end,
    getQueueDebugEnabled = function()
      return false
    end,
    clearQueueDebugLog = function() end,
    getQueueDebugLogCount = function()
      return 0
    end,
    getQueueDebugLogTail = function()
      return {}
    end,
    setRuntimeLogEnabled = function(enabled)
      state.runtimeLogEnabled = enabled == true
    end,
    getRuntimeLogEnabled = function()
      return state.runtimeLogEnabled
    end,
    setRuntimeLogLevel = function(level)
      state.runtimeLogLevel = level
    end,
    getRuntimeLogLevel = function()
      return state.runtimeLogLevel
    end,
    clearRuntimeLog = function()
      state.runtimeLogs = {}
    end,
    getRuntimeLogCount = function()
      return #state.runtimeLogs
    end,
    getRuntimeLogTail = function(limit)
      return BuildRuntimeLogTail(state, limit)
    end,
    -- Error-log mocks for /isilive errorlog tests.
    getErrorLogTail = function(limit)
      local out = {}
      local count = math.min(tonumber(limit) or 10, #(state.errorLogEntries or {}))
      for i = 1, count do
        out[i] = (state.errorLogEntries or {})[i]
      end
      return out
    end,
    getErrorLogCount = function()
      return #(state.errorLogEntries or {})
    end,
    getErrorLogMaxEntries = function()
      return state.errorLogMaxEntries or 100
    end,
    getErrorLogInstalled = function()
      return state.errorLogInstalled == true
    end,
    clearErrorLog = function()
      state.errorLogEntries = {}
      state.errorLogClearCalls = (state.errorLogClearCalls or 0) + 1
    end,
    openSettings = function()
      state.openSettingsCalls = state.openSettingsCalls + 1
      return true
    end,
  }
end

local function BuildCommandExecutor(WithGlobals, LoadAddonModules, overrides)
  local state = BuildCommandState(overrides)
  local L = BuildCommandLocale()
  local executor = nil

  WithGlobals({
    strtrim = function(s)
      return s:match("^%s*(.-)%s*$")
    end,
    SLASH_ISILIVE1 = nil,
    SlashCmdList = SlashCmdList or {},
    GetBindingAction = function(_binding, _mode)
      return nil
    end,
  }, function()
    local addon = LoadAddonModules({ "isiLive_commands.lua" })
    addon.Commands.RegisterSlashCommands(BuildCommandDeps(state, L))
    executor = SlashCmdList["ISILIVE"]
  end)

  state._execute = function(msg)
    local oldStrtrim = rawget(_G, "strtrim")
    local oldGetBinding = rawget(_G, "GetBindingAction")
    _G.strtrim = function(s)
      return s:match("^%s*(.-)%s*$")
    end
    _G.GetBindingAction = function(_binding, _mode)
      return nil
    end
    if type(executor) ~= "function" then
      return
    end
    executor(msg)
    if oldStrtrim then
      _G.strtrim = oldStrtrim
    else
      _G.strtrim = nil
    end
    if oldGetBinding then
      _G.GetBindingAction = oldGetBinding
    else
      _G.GetBindingAction = nil
    end
  end

  state._overrides = nil
  return state
end

local function RegisterCommandCoreTests(test, Assert, WithGlobals, LoadAddonModules) end

local function RegisterCommandRuntimeLogTests(test, Assert, WithGlobals, LoadAddonModules)
  test("Commands runtime log toggle and status output work", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)

    state._execute("log status")
    Assert.True(state.prints[#state.prints]:find("Runtime log: OFF") ~= nil, "status should report runtime log OFF")

    state._execute("log start")
    Assert.True(state.runtimeLogEnabled, "log start must enable runtime log")

    state._execute("log stop")
    Assert.False(state.runtimeLogEnabled, "log stop must disable runtime log")

    state._execute("log on")
    Assert.True(state.runtimeLogEnabled, "log on alias must enable runtime log")

    state._execute("log off")
    Assert.False(state.runtimeLogEnabled, "log off alias must disable runtime log")
  end)

  test("Commands runtime log tail and clear work", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state.runtimeLogs = {
      "10:00:00 first",
      "10:00:01 second",
      "10:00:02 third",
    }

    state._execute("log tail 2")
    Assert.True(state.prints[#state.prints - 1]:find("10:00:01 second") ~= nil, "tail must include second newest entry")
    Assert.True(state.prints[#state.prints]:find("10:00:02 third") ~= nil, "tail must include newest entry")

    state._execute("log clear")
    Assert.Equal(#state.runtimeLogs, 0, "log clear must wipe runtime log storage")
  end)

  test("Commands runtime log level command switches normal and deep", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)

    state._execute("log level")
    Assert.True(
      state.prints[#state.prints]:find("Runtime log level: normal", 1, true) ~= nil,
      "level must default to normal"
    )

    state._execute("log level deep")
    Assert.Equal(state.runtimeLogLevel, "deep", "log level deep must set deep tracing")
    Assert.True(
      state.prints[#state.prints]:find("Runtime log level: deep", 1, true) ~= nil,
      "level output must report deep"
    )

    state._execute("log normal")
    Assert.Equal(state.runtimeLogLevel, "normal", "log normal shortcut must set normal tracing")
  end)
end

local function RegisterCommandExtendedTests(test, Assert, WithGlobals, LoadAddonModules)
  test("Commands testall blocked when stopped prints error", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state.isStopped = true
    state._execute("testall")
    Assert.Equal(state.fullPreviews, 0, "testall must not fire when stopped")
    Assert.True(#state.prints > 0, "must print error message")
  end)

  test("Commands testall blocked when paused prints error", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state.isPaused = true
    state._execute("testall")
    Assert.Equal(state.fullPreviews, 0, "testall must not fire when paused")
    Assert.True(#state.prints > 0, "must print error message")
  end)

  test("Commands testall delegates when running", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("testall")
    Assert.Equal(state.fullPreviews, 1, "testall must call enterFullDummyPreview")
  end)

  test("Commands sim toggles the simulation tablet", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("sim")
    Assert.Equal(state.simToggleCalls, 1, "sim must call toggleSimulationTablet")
  end)

  test("Commands tptest delegates to forceTeleportTestTarget", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("tptest")
    Assert.Equal(state.tpTestCalls, 1, "tptest must call forceTeleportTestTarget")
  end)

  test("Commands tpdebug delegates to printTeleportDebug", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("tpdebug")
    Assert.Equal(state.tpDebugCalls, 1, "tpdebug must call printTeleportDebug")
  end)

  test("Commands seasondump delegates to printSeasonDebug", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("seasondump")
    Assert.Equal(state.seasonDumpCalls, 1, "seasondump must call printSeasonDebug")
  end)

  test("Commands selftest delegates to printSelfTest with optional verbose mode", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("selftest")
    Assert.Equal(state.selfTestCalls, 1, "selftest must call printSelfTest")
    Assert.False(state.selfTestVerbose, "plain selftest lists only failures")
    state._execute("SelfTest All")
    Assert.Equal(state.selfTestCalls, 2, "selftest all must call printSelfTest again")
    Assert.True(state.selfTestVerbose, "selftest all lists every check")
  end)

  test("Commands s2d delegates to printSeasonDebug", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("s2d")
    Assert.Equal(state.seasonDumpCalls, 1, "s2d must call printSeasonDebug")
  end)

  test("Commands hearthdump delegates to printHearthstoneDebug", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("hearthdump")
    Assert.Equal(state.hearthDumpCalls, 1, "hearthdump must call printHearthstoneDebug")
  end)

  test("Commands dpsdump delegates to printStatsDebug", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("dpsdump")
    Assert.Equal(state.dpsDumpCalls, 1, "dpsdump must call printStatsDebug")
  end)

  test("Commands bindcheck prints binding info", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("bindcheck")
    local foundCtrlF9 = false
    for _, msg in ipairs(state.prints) do
      if msg:find("CTRL%-F9") then
        foundCtrlF9 = true
      end
    end
    Assert.True(foundCtrlF9, "bindcheck must print CTRL-F9 binding info")
  end)

  test("Commands perf mark and window store profiler metrics in IsiLiveDB.perfMarks", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    local metricIds = { RecentAverageTime = 1, PeakTime = 2, CountTimeOver5Ms = 3 }
    local values = { 0.25, 4.0, 7 }
    local now = 100
    local tick = nil
    local cancelled = false
    WithGlobals({
      IsiLiveDB = {},
      Enum = { AddOnProfilerMetric = metricIds },
      C_AddOnProfiler = {
        GetAddOnMetric = function(addonName, metric)
          Assert.Equal(addonName, "isiLive", "perf must query the isiLive addon")
          return values[metric]
        end,
      },
      C_Timer = {
        NewTicker = function(_interval, fn)
          tick = fn
          return {
            Cancel = function()
              cancelled = true
            end,
          }
        end,
      },
      GetTime = function()
        return now
      end,
      GetNumGroupMembers = function()
        return 20
      end,
    }, function()
      state._execute("perf mark raid-idle")
      local marks = _G.IsiLiveDB.perfMarks
      Assert.Equal(#marks, 1, "mark must store one entry")
      Assert.Equal(marks[1].name, "raid-idle", "mark keeps its name")
      Assert.Equal(marks[1].avg, 0.25, "mark stores RecentAverageTime")
      Assert.Equal(marks[1].peak, 4.0, "mark stores PeakTime")
      Assert.Equal(marks[1].groupSize, 20, "mark stores the group size")

      state._execute("perf start hover")
      Assert.True(type(tick) == "function", "start must schedule a sampling ticker")
      values[1] = 0.5
      tick()
      values[1] = 1.5
      tick()
      values[3] = 10
      now = 130
      state._execute("perf stop")
      Assert.True(cancelled, "stop must cancel the ticker")
      local window = marks[2]
      Assert.Equal(window.kind, "window", "stop stores a window entry")
      Assert.Equal(window.avg, 1.0, "window avg is the mean of its samples")
      Assert.Equal(window.windowMax, 1.5, "window keeps its max sample")
      Assert.Equal(window.over5, 3, "window counts only frames over 5 ms inside the window")
      Assert.Equal(window.duration, 30, "window stores its duration")

      state._execute("perf reset")
      Assert.Equal(#_G.IsiLiveDB.perfMarks, 0, "reset clears stored entries")
    end)
  end)

  test("Commands perf auto records one window per runtime mode segment", function()
    local tickers = {}
    local mode = "IDLE"
    local db = { perfAutoEnabled = true }
    WithGlobals({
      IsiLiveDB = db,
      SlashCmdList = {},
      Enum = { AddOnProfilerMetric = { RecentAverageTime = 1, PeakTime = 2, CountTimeOver5Ms = 3 } },
      C_AddOnProfiler = {
        GetAddOnMetric = function(_addonName, metric)
          return ({ 0.2, 3.0, 0 })[metric]
        end,
      },
      C_Timer = {
        NewTicker = function(interval, fn)
          local ticker = {
            interval = interval,
            fn = fn,
            Cancel = function(self)
              self.cancelled = true
            end,
          }
          tickers[#tickers + 1] = ticker
          return ticker
        end,
      },
    }, function()
      local addon = LoadAddonModules({ "isiLive_commands.lua" })
      addon.RuntimeMode = {
        Resolve = function()
          return mode
        end,
      }
      local prints = {}
      addon.Commands.RegisterSlashCommands({
        printFn = function(msg)
          prints[#prints + 1] = msg
        end,
      })
      Assert.Equal(#tickers, 1, "auto recording starts one ticker when the profiler exists")
      local tick = tickers[1].fn
      tick()
      tick()
      Assert.True(db.perfMarks == nil or #db.perfMarks == 0, "no entry while the mode is unchanged")
      mode = "OFF"
      tick()
      Assert.Equal(#db.perfMarks, 1, "a mode change stores the finished segment")
      Assert.Equal(db.perfMarks[1].name, "auto-IDLE", "segment is named after its mode")
      Assert.Equal(db.perfMarks[1].samples, 2, "segment keeps its own samples")
      Assert.Equal(#prints, 0, "segment changes are stored silently")

      SlashCmdList["ISILIVE"]("perf auto")
      Assert.Equal(db.perfMarks[2].kind, "auto-snapshot", "perf auto snapshots the running segment")
      SlashCmdList["ISILIVE"]("perf auto off")
      Assert.True(tickers[1].cancelled, "perf auto off cancels the ticker")
      Assert.Equal(db.perfMarks[3].name, "auto-OFF", "perf auto off stores the last segment")
    end)
  end)

  test("PerfProbe auto recording stays off by default without the developer opt-in", function()
    local tickers = 0
    WithGlobals({
      IsiLiveDB = {},
      Enum = { AddOnProfilerMetric = { RecentAverageTime = 1 } },
      C_AddOnProfiler = {
        GetAddOnMetric = function()
          return 0
        end,
      },
      C_Timer = {
        NewTicker = function()
          tickers = tickers + 1
          return {}
        end,
      },
    }, function()
      local addon = LoadAddonModules({ "isiLive_perf_probe.lua" })
      Assert.False(addon.PerfProbe.AUTO_DEFAULT, "release default must be off")
      Assert.False(addon.PerfProbe.StartAuto(), "no opt-in means no auto recording")
    end)
    Assert.Equal(tickers, 0, "no ticker without the opt-in")
  end)

  test("Commands perf auto stays off without the profiler", function()
    local tickers = 0
    WithGlobals({
      SlashCmdList = {},
      C_AddOnProfiler = nil,
      C_Timer = {
        NewTicker = function()
          tickers = tickers + 1
          return {}
        end,
      },
    }, function()
      local addon = LoadAddonModules({ "isiLive_commands.lua" })
      addon.Commands.RegisterSlashCommands({ printFn = function() end })
    end)
    Assert.Equal(tickers, 0, "no profiler means no auto ticker (tests and old clients)")
  end)

  test("PerfProbe counts bindings per segment and records the key-end sync window", function()
    local frame = { registered = {} }
    function frame:RegisterEvent(event)
      self.registered[event] = true
    end
    function frame:UnregisterEvent(event)
      self.registered[event] = nil
    end
    function frame:UnregisterAllEvents()
      self.registered = {}
    end
    function frame:SetScript(_name, fn)
      self.onEvent = fn
    end
    local hooked = nil
    local after = nil
    local mode = "IDLE"
    local db = { perfAutoEnabled = true }
    WithGlobals({
      IsiLiveDB = db,
      Enum = { AddOnProfilerMetric = { RecentAverageTime = 1, PeakTime = 2, CountTimeOver5Ms = 3 } },
      C_AddOnProfiler = {
        GetAddOnMetric = function(_addonName, metric)
          return ({ 0.1, 2.0, 4 })[metric]
        end,
      },
      C_Timer = {
        NewTicker = function(_interval, fn)
          return { fn = fn, Cancel = function() end }
        end,
        After = function(_delay, fn)
          after = fn
        end,
      },
      CreateFrame = function()
        return frame
      end,
      SetOverrideBindingClick = function() end,
      hooksecurefunc = function(name, fn)
        Assert.Equal(name, "SetOverrideBindingClick", "probe hooks only the override binding call")
        hooked = fn
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_perf_probe.lua" })
      addon.RuntimeMode = {
        Resolve = function()
          return mode
        end,
      }
      local probe = addon.PerfProbe
      Assert.True(probe.StartAuto(), "auto starts with profiler, timer and frame")
      Assert.True(frame.registered.UPDATE_BINDINGS, "UPDATE_BINDINGS is counted")
      Assert.True(frame.registered.CHAT_MSG_ADDON == nil, "addon messages are not counted outside KEY")

      frame.onEvent(frame, "UPDATE_BINDINGS")
      frame.onEvent(frame, "UPDATE_BINDINGS")
      hooked()
      probe.SetAutoEnabled(false)
      Assert.Equal(db.perfAutoEnabled, false, "toggle persists the choice")
      Assert.False(probe.IsAutoRunning(), "toggle off stops recording")
      local idle = db.perfMarks[#db.perfMarks]
      Assert.Equal(idle.counts.updateBindings, 2, "segment counts UPDATE_BINDINGS")
      Assert.Equal(idle.counts.setOverrideBindingClick, 1, "segment counts override binding calls")

      mode = "KEY"
      probe.SetAutoEnabled(true)
      Assert.True(frame.registered.CHAT_MSG_ADDON, "KEY counts addon messages")
      frame.onEvent(frame, "CHALLENGE_MODE_COMPLETED")
      Assert.Equal(db.perfMarks[#db.perfMarks].name, "key-end", "completion stores key-end")
      frame.onEvent(frame, "CHAT_MSG_ADDON", "ISILIVE")
      frame.onEvent(frame, "CHAT_MSG_ADDON", "BigWigs")
      Assert.True(type(after) == "function", "key-end schedules the 15 s follow-up")
      after()
      local keyEnd = db.perfMarks[#db.perfMarks]
      Assert.Equal(keyEnd.name, "key-end+15s", "follow-up mark is stored")
      Assert.Equal(keyEnd.addonMessages, 2, "follow-up counts all addon messages in the window")
      Assert.Equal(keyEnd.isiLiveMessages, 1, "follow-up counts isiLive sync messages separately")
    end)
  end)

  test("PerfProbe dev toggle gates the settings checkbox flag", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    WithGlobals({ IsiLiveDB = {} }, function()
      state._execute("perf dev")
      Assert.True(_G.IsiLiveDB.devTools, "perf dev enables the developer flag")
      state._execute("perf dev")
      Assert.False(_G.IsiLiveDB.devTools, "perf dev toggles it off again")
    end)
  end)

  test("Commands perf degrades without profiler and prints usage for unknown verbs", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    WithGlobals({ IsiLiveDB = {}, C_AddOnProfiler = nil, C_Timer = nil }, function()
      state._execute("perf mark x")
      Assert.Equal(_G.IsiLiveDB.perfMarks[1].avg, nil, "missing profiler yields no metric")
      state._execute("perf stop")
      state._execute("perf")
    end)
    local foundUsage, foundNoWindow = false, false
    for _, msg in ipairs(state.prints) do
      foundUsage = foundUsage or msg:find("Usage: /isilive perf", 1, true) ~= nil
      foundNoWindow = foundNoWindow or msg:find("no window running", 1, true) ~= nil
    end
    Assert.True(foundUsage, "bare perf must print usage")
    Assert.True(foundNoWindow, "stop without start must say so")
  end)

  test("Commands unknown input prints help", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("xyzgarbage")
    local foundHeader = false
    for _, msg in ipairs(state.prints) do
      if msg:find("Commands:") then
        foundHeader = true
      end
    end
    Assert.True(foundHeader, "unknown command must print help header")
  end)

  test("Commands help lists only public commands", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("")

    local expected = {
      "Commands:",
      "/isilive help",
      "/isilive lock",
      "/isilive unlock",
      "/isilive resetui",
      "/isilive settings",
      "/isilive admin",
    }

    Assert.Equal(#state.prints, #expected, "help must only print the public command list")
    for index, line in ipairs(expected) do
      Assert.True(state.prints[index] == line, "help line " .. tostring(index) .. " must match the public list")
    end
  end)

  test("Commands empty input prints help", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("")
    local foundHeader = false
    for _, msg in ipairs(state.prints) do
      if msg:find("Commands:") then
        foundHeader = true
      end
    end
    Assert.True(foundHeader, "empty command must print help header")
  end)

  test("Commands help input prints help", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("help")
    local foundHeader = false
    for _, msg in ipairs(state.prints) do
      if msg:find("Commands:") then
        foundHeader = true
      end
    end
    Assert.True(foundHeader, "help command must print help header")
  end)

  test("Commands admin input prints admin command list", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("admin")

    local expected = {
      "Admin commands:",
      "/isilive testall",
      "/isilive sim",
      "/isilive debug on|off",
      "/isilive debug <topic>",
      "/isilive log",
      "/isilive qdebug",
      "/isilive errorlog",
      "/isilive bindcheck",
      "/isilive perf",
      "/isilive tptest",
      "/isilive tpdebug",
      "/isilive seasondump (/isilive s2d)",
      "/isilive hearthdump",
      "/isilive nptest",
      "/isilive npstate",
      "/isilive reset",
    }

    Assert.Equal(#state.prints, #expected, "admin help must print only the admin command list")
    for index, line in ipairs(expected) do
      Assert.True(state.prints[index] == line, "admin help line " .. tostring(index) .. " must match")
    end
  end)

  test("Commands removed legacy commands fall back to public help", function()
    local removed = { "test", "pause", "resume", "lead", "stop", "start", "lang", "lang de" }
    for _, cmd in ipairs(removed) do
      local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
      state._execute(cmd)
      Assert.Equal(state.prints[1], "Commands:", "removed command " .. cmd .. " must print public help")
      Assert.Equal(state.testToggles, 0, "removed test command must not toggle test mode")
      Assert.False(state.isPaused, "removed pause command must not set paused state")
      Assert.Equal(state.rosterUpdates, 0, "removed command " .. cmd .. " must not trigger roster updates")
    end
  end)

  test("Commands settings opens the settings panel", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("settings")
    Assert.Equal(state.openSettingsCalls, 1, "settings command must call the settings opener")
  end)

  test("Commands lock and unlock update main frame lock state", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)

    state.lockMainFramePosition = false
    state._execute("lock")
    Assert.True(state.lockMainFramePosition, "lock must enable the main frame position lock")
    Assert.True(state.prints[#state.prints]:find("locked") ~= nil, "lock must print locked feedback")

    state._execute("unlock")
    Assert.False(state.lockMainFramePosition, "unlock must disable the main frame position lock")
    Assert.True(state.prints[#state.prints]:find("unlocked") ~= nil, "unlock must print unlocked feedback")
  end)

  test("Commands resetui restores main frame defaults", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)

    state._execute("resetui")
    Assert.Equal(state.resetMainFramePositionCalls, 1, "resetui must call the main frame reset helper")
    Assert.Equal(state.uiScale, 1.0, "resetui must restore the UI scale default")
    Assert.Equal(state.bgAlpha, 0.50, "resetui must restore the background opacity default")
    Assert.True(state.prints[#state.prints]:find("defaults") ~= nil, "resetui must print a defaults confirmation")
    Assert.True(state.prints[#state.prints]:find("center") ~= nil, "resetui must print a center confirmation")
  end)

  -- /isilive errorlog [N|status|clear] -------------------------------------

  test("Commands errorlog status prints install state and counts", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state.errorLogInstalled = true
    state.errorLogEntries = { { message = "isiLive: foo" } }
    state.errorLogMaxEntries = 100
    state._execute("errorlog status")
    local statusLine = state.prints[#state.prints]
    Assert.True(statusLine:find("installed") ~= nil, "status must print install state")
    Assert.True(statusLine:find("1") ~= nil, "status must print entry count")
    Assert.True(statusLine:find("100") ~= nil, "status must print cap")
  end)

  test("Commands errorlog clear empties the buffer", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state.errorLogEntries = { { message = "isiLive: foo" }, { message = "isiLive: bar" } }
    state._execute("errorlog clear")
    Assert.Equal(state.errorLogClearCalls, 1, "clear must call clearErrorLog once")
    Assert.True(state.prints[#state.prints]:find("cleared") ~= nil, "clear must print confirmation")
  end)

  test("Commands errorlog tail prints recent entries", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state.errorLogEntries = {
      {
        message = "isiLive: error A",
        fullText = "isiLive: error A\nstack frame 1",
        count = 1,
        firstSeenDisplay = "12:00:00",
        lastSeenDisplay = "12:00:00",
      },
      {
        message = "isiLive: error B",
        fullText = "isiLive: error B",
        count = 5,
        firstSeenDisplay = "12:01:00",
        lastSeenDisplay = "12:01:30",
      },
    }
    state._execute("errorlog 5")
    local found = {}
    for _, msg in ipairs(state.prints) do
      if msg:find("isiLive: error A", 1, true) then
        found.errorA = true
      end
      if msg:find("isiLive: error B", 1, true) then
        found.errorB = true
      end
      if msg:find("x5", 1, true) then
        found.dedupCount = true
      end
    end
    Assert.True(found.errorA, "errorlog tail must include error A")
    Assert.True(found.errorB, "errorlog tail must include error B")
    Assert.True(found.dedupCount, "errorlog tail must include the (xN) dedup suffix")
  end)

  test("Commands errorlog with empty buffer prints no-entries message", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state.errorLogEntries = {}
    state._execute("errorlog")
    local lastMessage = state.prints[#state.prints]
    Assert.True(lastMessage:find("no entries") ~= nil, "errorlog with empty buffer must say no entries")
  end)

  test("Commands errorlog defaults to tail with 10 entries when no arg given", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state.errorLogEntries = {}
    for i = 1, 25 do
      state.errorLogEntries[i] = { message = "isiLive: err " .. i, count = 1 }
    end
    state._execute("errorlog")
    local headerFound = false
    for _, msg in ipairs(state.prints) do
      if msg:find("Error log tail:") then
        headerFound = true
        break
      end
    end
    Assert.True(headerFound, "errorlog must print tail header by default")
  end)
end

-- Branch-coverage tests targeting the rarely-exercised command handlers:
-- /isilive log watch (with and without trace-chat-frame integration), filtered
-- tail, qdebug-watch-removal, /isilive reset, /isilive nptest, /isilive
-- npstate, log-tail clamp boundaries, and the logRuntimeTracef trace hook.
local function RegisterCommandBranchCoverageTests(test, Assert, WithGlobals, LoadAddonModules)
  -- Variant of BuildCommandExecutor that lets tests inject extra deps (watch
  -- callbacks, resetDB, nameplate hooks, trace hook) on top of the standard set.
  local function BuildExecutorWithExtras(extras)
    local state = BuildCommandState(nil)
    local L = BuildCommandLocale()
    local executor = nil

    WithGlobals({
      strtrim = function(s)
        return s:match("^%s*(.-)%s*$")
      end,
      SLASH_ISILIVE1 = nil,
      SlashCmdList = SlashCmdList or {},
      GetBindingAction = function(_binding, _mode)
        return nil
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_commands.lua" })
      local deps = BuildCommandDeps(state, L)
      for k, v in pairs(extras or {}) do
        deps[k] = v
      end
      addon.Commands.RegisterSlashCommands(deps)
      executor = SlashCmdList["ISILIVE"]
    end)

    state._execute = function(msg)
      _G.strtrim = function(s)
        return s:match("^%s*(.-)%s*$")
      end
      _G.GetBindingAction = function(_binding, _mode)
        return nil
      end
      if type(executor) == "function" then
        executor(msg)
      end
    end

    return state
  end

  local function findPrint(state, needle)
    for _, msg in ipairs(state.prints) do
      if msg:find(needle, 1, true) then
        return msg
      end
    end
    return nil
  end

  test("Commands log watch toggles ON via raw print sink when no trace chat frame is wired", function()
    local watchActive = false
    local installedSink = nil
    local state = BuildExecutorWithExtras({
      setRuntimeLogWatch = function(fn)
        installedSink = fn
        watchActive = fn ~= nil
      end,
      getRuntimeLogWatchActive = function()
        return watchActive
      end,
    })
    state._execute("log watch")
    Assert.True(watchActive, "watch must be installed")
    Assert.NotNil(findPrint(state, "watch ON"), "watch ON message must be printed")
    Assert.True(type(installedSink) == "function", "sink callback must be installed")
  end)

  test("Commands log watch streams entries to trace chat frame when the hooks are provided", function()
    local watchActive = false
    local openCalls = 0
    local sinkMessages = {}
    local state = BuildExecutorWithExtras({
      setRuntimeLogWatch = function(fn)
        watchActive = fn ~= nil
      end,
      getRuntimeLogWatchActive = function()
        return watchActive
      end,
      openTraceChatFrame = function()
        openCalls = openCalls + 1
      end,
      addTraceChatFrameMessage = function(entry)
        table.insert(sinkMessages, entry)
      end,
    })
    state._execute("log watch")
    Assert.Equal(openCalls, 1, "trace chat frame must be opened on watch ON")
    Assert.NotNil(findPrint(state, "trace chat tab"), "trace-chat ON message must be printed")
  end)

  test("Commands log watch turns OFF when already active and closes the trace chat frame", function()
    local watchActive = true
    local clearedSink = false
    local closeCalls = 0
    local state = BuildExecutorWithExtras({
      setRuntimeLogWatch = function(fn)
        if fn == nil then
          clearedSink = true
          watchActive = false
        end
      end,
      getRuntimeLogWatchActive = function()
        return watchActive
      end,
      closeTraceChatFrame = function()
        closeCalls = closeCalls + 1
      end,
    })
    state._execute("log watch")
    Assert.True(clearedSink, "watch must be cleared")
    Assert.Equal(closeCalls, 1, "trace chat frame must be closed on watch OFF")
    Assert.NotNil(findPrint(state, "watch OFF"), "watch OFF message must be printed")
  end)

  test("Commands qdebug watch is no longer accepted as a special subcommand", function()
    local state = BuildExecutorWithExtras({})
    state._execute("qdebug watch")
    Assert.NotNil(findPrint(state, "Usage: /isilive qdebug"), "qdebug watch must fall back to the qdebug usage line")
  end)

  test("Commands log tail with tag filter delegates to getFilteredTail and renders filter header", function()
    local capturedLimit, capturedTag
    local state = BuildExecutorWithExtras({
      getRuntimeLogTailFiltered = function(limit, tag)
        capturedLimit = limit
        capturedTag = tag
        return { "[CMD] foo", "[CMD] bar" }, 17
      end,
    })
    state._execute("log tail 5 CMD")
    Assert.Equal(capturedLimit, 5, "filtered-tail must receive numeric limit")
    Assert.Equal(capturedTag, "cmd", "filtered-tail must receive tag (input is lowercased before dispatch)")
    Assert.NotNil(findPrint(state, "(filter=cmd)"), "header must mention the filter")
    Assert.NotNil(findPrint(state, "[CMD] foo"), "filtered entries must be printed")
  end)

  test("Commands log tail clamps negative or zero limit to 1", function()
    local capturedLimit
    local state = BuildExecutorWithExtras({
      getRuntimeLogTail = function(limit)
        capturedLimit = limit
        return {}
      end,
    })
    state._execute("log tail 0")
    Assert.Equal(capturedLimit, 1, "limit < 1 must be clamped to 1")
  end)

  test("Commands log tail clamps oversized limit to 100", function()
    local capturedLimit
    local state = BuildExecutorWithExtras({
      getRuntimeLogTail = function(limit)
        capturedLimit = limit
        return {}
      end,
    })
    state._execute("log tail 9999")
    Assert.Equal(capturedLimit, 100, "limit > 100 must be clamped to 100")
  end)

  test("Commands reset routes /isilive reset to ctx.resetDB", function()
    local resetCalls = 0
    local state = BuildExecutorWithExtras({
      resetDB = function()
        resetCalls = resetCalls + 1
      end,
    })
    state._execute("reset")
    Assert.Equal(resetCalls, 1, "/isilive reset must call ctx.resetDB exactly once")
  end)

  test("Commands nptest without arg toggles nameplate test mode and prints ON banner", function()
    local capturedArg = "<unset>"
    local state = BuildExecutorWithExtras({
      toggleNameplateTestMode = function(arg)
        capturedArg = arg
        return true
      end,
    })
    state._execute("nptest")
    Assert.Equal(capturedArg, nil, "nptest without arg must pass nil")
    Assert.NotNil(findPrint(state, "Nameplate test mode ON"), "ON banner must be printed")
  end)

  test(
    "Commands nptest with arg parses arg after whitespace and prints OFF banner when toggle returns false",
    function()
      local capturedArg
      local state = BuildExecutorWithExtras({
        toggleNameplateTestMode = function(arg)
          capturedArg = arg
          return false
        end,
      })
      state._execute("nptest 50")
      Assert.Equal(capturedArg, "50", "nptest must forward the trimmed arg string")
      Assert.NotNil(findPrint(state, "Nameplate test mode OFF"), "OFF banner must be printed")
    end
  )

  test("Commands npstate forwards arg to dumpNameplateState", function()
    local capturedArg
    local state = BuildExecutorWithExtras({
      dumpNameplateState = function(arg)
        capturedArg = arg
      end,
    })
    state._execute("npstate target")
    Assert.Equal(capturedArg, "target", "npstate must forward the parsed arg")
  end)

  test("Commands ExecuteSlashCommand emits trace via logRuntimeTracef when provided", function()
    local traces = {}
    local state = BuildExecutorWithExtras({
      logRuntimeTracef = function(fmt, ...)
        table.insert(traces, string.format(fmt, ...))
      end,
    })
    state._execute("help")
    local found = false
    for _, line in ipairs(traces) do
      if line:find("[CMD] execute cmd=help", 1, true) then
        found = true
        break
      end
    end
    Assert.True(found, "logRuntimeTracef must receive an [CMD] execute trace line")
  end)
end

-- /isilive debug <topic> [verb ...] -------------------------------------
-- The namespace is pure routing over the pre-existing aliases (log/qdebug/
-- errorlog/tpdebug/seasondump/hearthdump), so every case below proves parity
-- against the matching legacy alias rather than re-asserting the underlying
-- behavior (already covered above and in the runtime-log tests).
local function RegisterCommandDebugNamespaceTests(test, Assert, WithGlobals, LoadAddonModules)
  test("Commands debug runtime matches log for on/status/tail", function()
    local legacy = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    local namespaced = BuildCommandExecutor(WithGlobals, LoadAddonModules)

    legacy._execute("log on")
    namespaced._execute("debug runtime on")
    Assert.Equal(
      namespaced.runtimeLogEnabled,
      legacy.runtimeLogEnabled,
      "debug runtime on must enable the runtime log like log on"
    )
    Assert.Equal(
      namespaced.prints[#namespaced.prints],
      legacy.prints[#legacy.prints],
      "debug runtime on must print the same confirmation as log on"
    )

    legacy._execute("log status")
    namespaced._execute("debug runtime status")
    Assert.Equal(
      namespaced.prints[#namespaced.prints],
      legacy.prints[#legacy.prints],
      "debug runtime status must match log status output"
    )

    legacy._execute("log tail 2")
    namespaced._execute("debug runtime tail 2")
    Assert.Equal(
      namespaced.prints[#namespaced.prints],
      legacy.prints[#legacy.prints],
      "debug runtime tail must match log tail output"
    )
  end)

  test("Commands debug runtime with no verb defaults to status like bare log", function()
    local legacy = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    local namespaced = BuildCommandExecutor(WithGlobals, LoadAddonModules)

    legacy._execute("log")
    namespaced._execute("debug runtime")
    Assert.Equal(
      namespaced.prints[#namespaced.prints],
      legacy.prints[#legacy.prints],
      "debug runtime with no verb must match bare log output"
    )
  end)

  test("Commands debug queue matches qdebug for on/status", function()
    local legacy = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    local namespaced = BuildCommandExecutor(WithGlobals, LoadAddonModules)

    legacy._execute("qdebug on")
    namespaced._execute("debug queue on")
    Assert.Equal(
      namespaced.prints[#namespaced.prints],
      legacy.prints[#legacy.prints],
      "debug queue on must match qdebug on output"
    )

    legacy._execute("qdebug status")
    namespaced._execute("debug queue status")
    Assert.Equal(
      namespaced.prints[#namespaced.prints],
      legacy.prints[#legacy.prints],
      "debug queue status must match qdebug status output"
    )
  end)

  test("Commands debug errors matches errorlog for status/clear", function()
    local legacy = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    local namespaced = BuildCommandExecutor(WithGlobals, LoadAddonModules)

    legacy._execute("errorlog status")
    namespaced._execute("debug errors status")
    Assert.Equal(
      namespaced.prints[#namespaced.prints],
      legacy.prints[#legacy.prints],
      "debug errors status must match errorlog status output"
    )

    legacy._execute("errorlog clear")
    namespaced._execute("debug errors clear")
    Assert.Equal(
      namespaced.prints[#namespaced.prints],
      legacy.prints[#legacy.prints],
      "debug errors clear must match errorlog clear output"
    )
  end)

  test("Commands debug teleport delegates to printTeleportDebug like tpdebug", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("debug teleport")
    Assert.Equal(state.tpDebugCalls, 1, "debug teleport must call printTeleportDebug exactly once")
  end)

  test("Commands debug season delegates to printSeasonDebug like seasondump", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("debug season")
    Assert.Equal(state.seasonDumpCalls, 1, "debug season must call printSeasonDebug exactly once")
  end)

  test("Commands debug hearthstone delegates to printHearthstoneDebug like hearthdump", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("debug hearthstone")
    Assert.Equal(state.hearthDumpCalls, 1, "debug hearthstone must call printHearthstoneDebug exactly once")
  end)

  test("Commands debug with unknown topic prints an error and the usage line", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("debug bogus")
    local foundUnknown, foundUsage = false, false
    for _, msg in ipairs(state.prints) do
      if msg:find("Unknown debug topic", 1, true) then
        foundUnknown = true
      end
      if msg:find("Usage: /isilive debug", 1, true) then
        foundUsage = true
      end
    end
    Assert.True(foundUnknown, "unknown topic must print an error")
    Assert.True(foundUsage, "unknown topic must also print the usage line")
  end)

  test("Commands bare debug without the debug window says so and prints the usage line", function()
    local state = BuildCommandExecutor(WithGlobals, LoadAddonModules)
    state._execute("debug")
    local unavailable = false
    for _, msg in ipairs(state.prints) do
      unavailable = unavailable or msg:find("Debug window unavailable", 1, true) ~= nil
    end
    Assert.True(unavailable, "bare debug toggles the window, here it is missing")
    Assert.NotNil(
      state.prints[#state.prints]:find("Usage: /isilive debug", 1, true),
      "bare debug must print the usage line"
    )
  end)
end

return function(test, ctx)
  local Assert = ctx.assert
  local WithGlobals = ctx.with_globals
  local LoadAddonModules = ctx.load_modules

  RegisterCommandCoreTests(test, Assert, WithGlobals, LoadAddonModules)
  RegisterCommandRuntimeLogTests(test, Assert, WithGlobals, LoadAddonModules)
  RegisterCommandExtendedTests(test, Assert, WithGlobals, LoadAddonModules)
  RegisterCommandBranchCoverageTests(test, Assert, WithGlobals, LoadAddonModules)
  RegisterCommandDebugNamespaceTests(test, Assert, WithGlobals, LoadAddonModules)
end
