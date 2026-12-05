local _, addonTable = ...

addonTable = addonTable or {}

local Commands = {}
addonTable.Commands = Commands

local function BuildDeps(opts)
  opts = opts or {}
  local printFn = opts.printFn or print
  return {
    printFn = printFn,
    -- Log/errorlog command output. Must bypass the runtime log, otherwise a
    -- dump re-appends every printed line to the very buffer it reads.
    printNoLogFn = type(opts.printNoLogFn) == "function" and opts.printNoLogFn or printFn,
    getL = opts.getL or function()
      return {}
    end,
    getState = opts.getState or function()
      return {}
    end,
    setState = opts.setState or function(_patch) end,
    triggerGroupRosterUpdate = opts.triggerGroupRosterUpdate or function() end,
    toggleStandardTestMode = opts.toggleStandardTestMode or function() end,
    enterFullDummyPreview = opts.enterFullDummyPreview or function() end,
    toggleSimulationTablet = opts.toggleSimulationTablet or function()
      return false
    end,
    setMainFrameVisible = opts.setMainFrameVisible or function(_visible) end,
    getMainFrameLocked = opts.getMainFrameLocked or function()
      return true
    end,
    setMainFrameLocked = opts.setMainFrameLocked or function(_locked) end,
    resetMainFramePosition = opts.resetMainFramePosition or function() end,
    updateLeaderButtons = opts.updateLeaderButtons or function() end,
    isPlayerLeader = opts.isPlayerLeader or function()
      return false
    end,
    forceTeleportTestTarget = opts.forceTeleportTestTarget or function() end,
    printTeleportDebug = opts.printTeleportDebug or function() end,
    printSeasonDebug = opts.printSeasonDebug or function() end,
    printSelfTest = opts.printSelfTest or function(_verbose) end,
    printHearthstoneDebug = opts.printHearthstoneDebug or function() end,
    printStatsDebug = opts.printStatsDebug or function() end,
    printLustDebug = opts.printLustDebug or function() end,
    setQueueDebugEnabled = opts.setQueueDebugEnabled or function(_enabled) end,
    getQueueDebugEnabled = opts.getQueueDebugEnabled or function()
      return false
    end,
    clearQueueDebugLog = opts.clearQueueDebugLog or function() end,
    getQueueDebugLogCount = opts.getQueueDebugLogCount or function()
      return 0
    end,
    getQueueDebugLogTail = opts.getQueueDebugLogTail or function(_limit)
      return {}
    end,
    setRuntimeLogEnabled = opts.setRuntimeLogEnabled or function(_enabled) end,
    getRuntimeLogEnabled = opts.getRuntimeLogEnabled or function()
      return false
    end,
    setRuntimeLogLevel = opts.setRuntimeLogLevel or function(_level) end,
    getRuntimeLogLevel = opts.getRuntimeLogLevel or function()
      return "normal"
    end,
    clearRuntimeLog = opts.clearRuntimeLog or function() end,
    getRuntimeLogCount = opts.getRuntimeLogCount or function()
      return 0
    end,
    getRuntimeLogTail = opts.getRuntimeLogTail or function(_limit)
      return {}
    end,
    getRuntimeLogTailFiltered = type(opts.getRuntimeLogTailFiltered) == "function" and opts.getRuntimeLogTailFiltered
      or nil,
    setRuntimeLogWatch = type(opts.setRuntimeLogWatch) == "function" and opts.setRuntimeLogWatch or nil,
    getRuntimeLogWatchActive = type(opts.getRuntimeLogWatchActive) == "function" and opts.getRuntimeLogWatchActive
      or nil,
    openTraceChatFrame = type(opts.openTraceChatFrame) == "function" and opts.openTraceChatFrame or nil,
    closeTraceChatFrame = type(opts.closeTraceChatFrame) == "function" and opts.closeTraceChatFrame or nil,
    isTraceChatFrameOpen = type(opts.isTraceChatFrameOpen) == "function" and opts.isTraceChatFrameOpen or nil,
    addTraceChatFrameMessage = type(opts.addTraceChatFrameMessage) == "function" and opts.addTraceChatFrameMessage
      or nil,
    resetDB = opts.resetDB or function() end,
    -- UI design switch (rule 233): the getter returns the stored design, the
    -- setter stores it and returns the design (nil when unknown).
    getUiDesign = type(opts.getUiDesign) == "function" and opts.getUiDesign or function()
      return "classic"
    end,
    setUiDesign = type(opts.setUiDesign) == "function" and opts.setUiDesign or function(_name)
      return nil, false
    end,
    toggleNameplateTestMode = type(opts.toggleNameplateTestMode) == "function" and opts.toggleNameplateTestMode
      or function()
        return false
      end,
    dumpNameplateState = type(opts.dumpNameplateState) == "function" and opts.dumpNameplateState or function() end,
    -- Session-only TTK test mode (game/isiLive_ttk.lua); returns the new state.
    toggleTtkTestMode = type(opts.toggleTtkTestMode) == "function" and opts.toggleTtkTestMode or function()
      local ttk = addonTable.TTK
      if type(ttk) ~= "table" or type(ttk.SetTestMode) ~= "function" then
        return false
      end
      return ttk.SetTestMode(not ttk.IsTestMode())
    end,
    -- Run focus test mode (rule 248, ui/isiLive_run_focus.lua); returns the new state.
    toggleRunFocusTestMode = type(opts.toggleRunFocusTestMode) == "function" and opts.toggleRunFocusTestMode
      or function()
        local runFocus = addonTable.RunFocus
        if type(runFocus) ~= "table" or type(runFocus.ToggleTestMode) ~= "function" then
          return false
        end
        return runFocus.ToggleTestMode()
      end,
    -- Replays the key end banner of the M+ killtracker on the real row.
    previewKeyEndOutcome = type(opts.previewKeyEndOutcome) == "function" and opts.previewKeyEndOutcome
      or function() end,
    openSettings = type(opts.openSettings) == "function" and opts.openSettings or function()
      return false
    end,
    logRuntimeTrace = type(opts.logRuntimeTrace) == "function" and opts.logRuntimeTrace or nil,
    logRuntimeTracef = type(opts.logRuntimeTracef) == "function" and opts.logRuntimeTracef or nil,
    -- Always-on Lua-error capture (see core/isiLive_error_log.lua).
    getErrorLogTail = type(opts.getErrorLogTail) == "function" and opts.getErrorLogTail or function(_limit)
      return {}
    end,
    getErrorLogCount = type(opts.getErrorLogCount) == "function" and opts.getErrorLogCount or function()
      return 0
    end,
    getErrorLogMaxEntries = type(opts.getErrorLogMaxEntries) == "function" and opts.getErrorLogMaxEntries or function()
      return 0
    end,
    getErrorLogInstalled = type(opts.getErrorLogInstalled) == "function" and opts.getErrorLogInstalled or function()
      return false
    end,
    clearErrorLog = type(opts.clearErrorLog) == "function" and opts.clearErrorLog or function() end,
  }
end

-- Ordered list mirrors the command handlers in TryHandle*Commands below.
local KEY_END_OUTCOMES = { timed = true, late = true, abandoned = true, left = true, off = true }

-- Keep in sync when adding a new slash command.
local HELP_KEYS = {
  "HELP_HEADER",
  "HELP_HELP",
  "HELP_LOCK",
  "HELP_UNLOCK",
  "HELP_RESETUI",
  "HELP_SETTINGS",
  "HELP_DESIGN",
  "HELP_TTKTEST",
  "HELP_RUNFOCUS",
  "HELP_KEYEND",
  "HELP_REPORT",
  "HELP_ADMIN",
}

local ADMIN_HELP_KEYS = {
  "ADMIN_HEADER",
  "HELP_TESTALL",
  "HELP_SIM",
  "HELP_DEBUG_WINDOW",
  "HELP_DEBUG_NAMESPACE",
  "HELP_LOG",
  "HELP_QDEBUG",
  "HELP_ERRORLOG",
  "HELP_BINDCHECK",
  "HELP_PERF",
  "HELP_PROBE",
  "HELP_TPTEST",
  "HELP_TPDEBUG",
  "HELP_SEASONDUMP",
  "HELP_SELFTEST",
  "HELP_HEARTHDUMP",
  "HELP_NPTEST",
  "HELP_NPSTATE",
  "HELP_RESET",
}

local function PrintHelpByKeys(printFn, L, keys)
  for _, key in ipairs(keys) do
    local line = L[key]
    if type(line) == "string" and line ~= "" then
      printFn(line)
    end
  end
end

local function PrintHelp(printFn, L)
  PrintHelpByKeys(printFn, L, HELP_KEYS)
end

local function PrintAdminHelp(printFn, L)
  PrintHelpByKeys(printFn, L, ADMIN_HELP_KEYS)
end

local ARG_ON = { on = true, ["1"] = true, ["true"] = true }
local ARG_OFF = { off = true, ["0"] = true, ["false"] = true }

-- Tiny shim so the slash-command parser can run in unit-test contexts that
-- only stub _G and don't bring the Blizzard `strtrim` global with them. Falls
-- back to a pure-Lua trim when WoW's helper is missing.
local function TrimWhitespace(text)
  local strtrimFn = rawget(_G, "strtrim")
  if type(strtrimFn) == "function" then
    return strtrimFn(text or "")
  end
  return tostring(text or ""):match("^%s*(.-)%s*$") or ""
end

-- Generic handler for debug log sub-commands (shared by "log" and "qdebug").
-- cfg fields: prefix, label, extraOn (table), extraOff (table),
--             getEnabled, setEnabled, getLevel, setLevel, clearLog, getCount,
--             getTail, usageStr
local function HandleDebugLogCommand(ctx, cmd, cfg)
  -- The prefix is literal text, not pattern syntax. Escaping it keeps a future
  -- prefix containing a magic character ("log-x", "cd.debug") from silently
  -- changing what the pattern means: `-` would turn into a lazy quantifier and
  -- `.` into a wildcard, and the command would just stop matching correctly
  -- without raising anything.
  local escapedPrefix = tostring(cfg.prefix or ""):gsub("(%W)", "%%%1")
  local arg, restText = cmd:match("^" .. escapedPrefix .. "%s+(%S+)%s*(.-)%s*$")
  if not arg or arg == "status" then
    local levelText = cfg.getLevel and (" | level: " .. tostring(cfg.getLevel())) or ""
    ctx.printNoLogFn(
      cfg.label
        .. ": "
        .. (cfg.getEnabled() and "ON" or "OFF")
        .. levelText
        .. " | entries: "
        .. tostring(cfg.getCount())
    )
    return
  end

  if cfg.setLevel and cfg.getLevel and (arg == "level" or arg == "normal" or arg == "deep") then
    local requestedLevel = arg == "level" and tostring(restText or "") or arg
    if requestedLevel == "normal" or requestedLevel == "deep" then
      cfg.setLevel(requestedLevel)
      ctx.printNoLogFn(cfg.label .. " level: " .. tostring(cfg.getLevel()))
      return
    end
    ctx.printNoLogFn(cfg.label .. " level: " .. tostring(cfg.getLevel()))
    return
  end

  if ARG_ON[arg] or (cfg.extraOn and cfg.extraOn[arg]) then
    cfg.setEnabled(true)
    ctx.printNoLogFn(cfg.label .. ": ON")
    return
  end
  if ARG_OFF[arg] or (cfg.extraOff and cfg.extraOff[arg]) then
    cfg.setEnabled(false)
    ctx.printNoLogFn(cfg.label .. ": OFF")
    return
  end
  if arg == "clear" then
    cfg.clearLog()
    ctx.printNoLogFn(cfg.label .. ": cleared")
    return
  end

  if arg == "tail" or arg == "dump" then
    local limitStr, tagFilter = (restText or ""):match("^(%S*)%s*(.-)%s*$")
    local limit = tonumber(limitStr) or 20
    if limit < 1 then
      limit = 1
    elseif limit > 100 then
      limit = 100
    end
    local lines, totalFiltered
    if cfg.getFilteredTail and tagFilter and tagFilter ~= "" then
      lines, totalFiltered = cfg.getFilteredTail(limit, tagFilter)
    else
      lines = cfg.getTail(limit)
    end
    local header = cfg.label .. " tail: " .. tostring(#lines)
    if totalFiltered then
      header = header .. "/" .. tostring(totalFiltered) .. " (filter=" .. tagFilter .. ")"
    else
      header = header .. "/" .. tostring(cfg.getCount()) .. " entries"
    end
    ctx.printNoLogFn(header)
    for _, line in ipairs(lines) do
      ctx.printNoLogFn(tostring(line))
    end
    return
  end

  if arg == "watch" and cfg.setWatchFn then
    if cfg.getWatchActive and cfg.getWatchActive() then
      cfg.setWatchFn(nil)
      if cfg.closeTraceChatFrame then
        cfg.closeTraceChatFrame()
      end
      ctx.printNoLogFn(cfg.label .. ": watch OFF")
    else
      local inWatch = false
      local rawPrint = rawget(_G, "print") or print
      local sink
      if cfg.openTraceChatFrame and cfg.addTraceChatFrameMessage then
        cfg.openTraceChatFrame()
        sink = cfg.addTraceChatFrameMessage
        ctx.printNoLogFn(cfg.label .. ": watch ON (entries stream to trace chat tab)")
      else
        sink = function(entry)
          rawPrint("[watch] " .. tostring(entry))
        end
        ctx.printNoLogFn(cfg.label .. ": watch ON (new entries will be printed live)")
      end
      cfg.setWatchFn(function(entry)
        if inWatch then
          return
        end
        inWatch = true
        local ok, err = pcall(sink, entry)
        inWatch = false
        if not ok then
          rawPrint("isiLive watch sink error: " .. tostring(err))
        end
      end)
    end
    return
  end

  ctx.printNoLogFn(cfg.usageStr)
end

local function HandleLogCommand(ctx, cmd)
  HandleDebugLogCommand(ctx, cmd, {
    prefix = "log",
    label = "Runtime log",
    extraOn = { start = true },
    extraOff = { stop = true },
    getEnabled = ctx.getRuntimeLogEnabled,
    setEnabled = ctx.setRuntimeLogEnabled,
    getLevel = ctx.getRuntimeLogLevel,
    setLevel = ctx.setRuntimeLogLevel,
    clearLog = ctx.clearRuntimeLog,
    getCount = ctx.getRuntimeLogCount,
    getTail = ctx.getRuntimeLogTail,
    getFilteredTail = ctx.getRuntimeLogTailFiltered,
    setWatchFn = ctx.setRuntimeLogWatch,
    getWatchActive = ctx.getRuntimeLogWatchActive,
    openTraceChatFrame = ctx.openTraceChatFrame,
    closeTraceChatFrame = ctx.closeTraceChatFrame,
    addTraceChatFrameMessage = ctx.addTraceChatFrameMessage,
    usageStr = "Usage: /isilive log [on|off|start|stop|status|level normal|deep|clear|tail [n [TAG]]|watch]",
  })
end

local function HandleQDebugCommand(ctx, cmd)
  HandleDebugLogCommand(ctx, cmd, {
    prefix = "qdebug",
    label = "Queue debug",
    getEnabled = ctx.getQueueDebugEnabled,
    setEnabled = ctx.setQueueDebugEnabled,
    clearLog = ctx.clearQueueDebugLog,
    getCount = ctx.getQueueDebugLogCount,
    getTail = ctx.getQueueDebugLogTail,
    usageStr = "Usage: /isilive qdebug [on|off|status|clear|tail [n]]",
  })
end

-- /isilive errorlog [N|clear|status]
-- Always-on Lua-error capture (see core/isiLive_error_log.lua). Entries are
-- structured tables (message, fullText, count, firstSeen, lastSeen) so we
-- format them differently from the flat-string runtime/queue logs.
local function HandleErrorLogCommand(ctx, cmd)
  local arg = cmd:match("^errorlog%s+(%S+)") or "tail"

  if arg == "status" then
    local count = ctx.getErrorLogCount and ctx.getErrorLogCount() or 0
    local cap = ctx.getErrorLogMaxEntries and ctx.getErrorLogMaxEntries() or 100
    local installed = ctx.getErrorLogInstalled and ctx.getErrorLogInstalled() or false
    ctx.printNoLogFn(
      string.format("Error log: %s | entries: %d / %d", installed and "installed" or "NOT installed", count, cap)
    )
    return
  end

  if arg == "clear" then
    if ctx.clearErrorLog then
      ctx.clearErrorLog()
      ctx.printNoLogFn("Error log: cleared")
    end
    return
  end

  -- "tail" or numeric arg: show last N entries (default 10).
  local limit = tonumber(arg) or 10
  if limit < 1 then
    limit = 1
  elseif limit > 100 then
    limit = 100
  end

  local entries = ctx.getErrorLogTail and ctx.getErrorLogTail(limit) or {}
  if #entries == 0 then
    ctx.printNoLogFn("Error log: no entries.")
    return
  end

  ctx.printNoLogFn(string.format("Error log tail: %d entries", #entries))
  for _, entry in ipairs(entries) do
    if type(entry) == "table" then
      local countSuffix = entry.count and entry.count > 1 and string.format(" (x%d)", entry.count) or ""
      local firstStamp = entry.firstSeenDisplay or tostring(entry.firstSeen or "?")
      local lastStamp = entry.lastSeenDisplay or tostring(entry.lastSeen or "?")
      ctx.printNoLogFn(
        string.format("[%s..%s%s] %s", firstStamp, lastStamp, countSuffix, tostring(entry.message or ""))
      )
      if type(entry.fullText) == "string" and entry.fullText ~= entry.message then
        ctx.printNoLogFn("    " .. entry.fullText)
      end
    end
  end
end

-- /isilive debug <topic> [verb ...] -----------------------------------------
-- Routing-only layer over the pre-existing debug sub-commands. Each topic
-- forwards to the same handler the matching legacy alias already uses, so
-- behavior and locale strings stay identical; this just gives every debug
-- surface one consistent namespace to remember instead of six unrelated
-- top-level words. Legacy aliases (log/qdebug/errorlog/tpdebug/seasondump/
-- s2d/hearthdump) keep working unchanged.
local DEBUG_TOPIC_ALIAS = {
  runtime = "log",
  queue = "qdebug",
  errors = "errorlog",
  teleport = "tpdebug",
  season = "seasondump",
  hearthstone = "hearthdump",
}

local DEBUG_NAMESPACE_USAGE =
  "Usage: /isilive debug [on|off] | debug <runtime|queue|errors|teleport|season|hearthstone> [verb ...]"

-- Forward declaration: the debug window runs its buttons through the
-- dispatcher defined further down.
local ExecuteSlashCommand

-- /isilive debug [on|off] (rule 272): opens, closes or toggles the debug
-- window (ui/isiLive_debug_window.lua).
local DEBUG_WINDOW_VERBS = { [""] = "toggle", on = "show", off = "hide", window = "toggle" }

local function HandleDebugWindowCommand(ctx, verb)
  local debugWindow = addonTable.DebugWindow
  if type(debugWindow) ~= "table" then
    ctx.printFn("Debug window unavailable.")
    ctx.printFn(DEBUG_NAMESPACE_USAGE)
    return
  end
  local windowDeps = setmetatable({
    run = function(command)
      ExecuteSlashCommand(ctx, command)
    end,
  }, { __index = ctx })
  if verb == "hide" then
    debugWindow.Hide()
  elseif verb == "show" then
    debugWindow.Show(windowDeps)
  else
    debugWindow.Toggle(windowDeps)
  end
end

local function HandleDebugNamespaceCommand(ctx, cmd)
  local windowVerb = DEBUG_WINDOW_VERBS[TrimWhitespace(cmd:sub(#"debug" + 1))]
  if windowVerb then
    HandleDebugWindowCommand(ctx, windowVerb)
    return
  end
  local topic, rest = cmd:match("^debug%s+(%S+)%s*(.-)%s*$")
  if not topic then
    ctx.printFn(DEBUG_NAMESPACE_USAGE)
    return
  end

  local legacyPrefix = DEBUG_TOPIC_ALIAS[topic]
  if not legacyPrefix then
    ctx.printFn("Unknown debug topic: " .. topic)
    ctx.printFn(DEBUG_NAMESPACE_USAGE)
    return
  end

  local suffix = (rest and rest ~= "") and (" " .. rest) or ""

  if legacyPrefix == "log" then
    HandleLogCommand(ctx, "log" .. suffix)
  elseif legacyPrefix == "qdebug" then
    HandleQDebugCommand(ctx, "qdebug" .. suffix)
  elseif legacyPrefix == "errorlog" then
    HandleErrorLogCommand(ctx, "errorlog" .. suffix)
  elseif legacyPrefix == "tpdebug" then
    ctx.printTeleportDebug()
  elseif legacyPrefix == "seasondump" then
    ctx.printSeasonDebug()
  elseif legacyPrefix == "hearthdump" then
    ctx.printHearthstoneDebug()
  end
end

local function HandleBindCheck(printFn)
  local getBindingAction = rawget(_G, "GetBindingAction")
  if type(getBindingAction) ~= "function" then
    printFn("GetBindingAction is unavailable; cannot inspect override bindings.")
    return
  end
  local action1 = getBindingAction("CTRL-F9", true)
  local action2 = getBindingAction("CTRL-ALT-F9", true)
  local action3 = getBindingAction("ALT-CTRL-F9", true)
  printFn("CTRL-F9 => " .. (action1 and action1 ~= "" and action1 or "<none>"))
  printFn("CTRL-ALT-F9 => " .. (action2 and action2 ~= "" and action2 or "<none>"))
  printFn("ALT-CTRL-F9 => " .. (action3 and action3 ~= "" and action3 or "<none>"))
end

local function TryHandleTestCommands(ctx, L, state, cmd)
  if cmd == "testall" then
    if state.isStopped then
      ctx.printFn(L.ERR_STOPPED_TEST)
      return true
    end
    if state.isPaused then
      ctx.printFn(L.ERR_PAUSED_TEST)
      return true
    end
    ctx.enterFullDummyPreview()
    return true
  end

  return false
end

local function TryHandleLockCommands(ctx, L, cmd)
  if cmd == "lock" then
    ctx.setMainFrameLocked(true)
    ctx.printFn(L.LOCKED)
    return true
  end

  if cmd == "unlock" then
    ctx.setMainFrameLocked(false)
    ctx.printFn(L.UNLOCKED)
    return true
  end

  if cmd == "resetui" then
    ctx.resetMainFramePosition()
    ctx.printFn(L.RESETUI_DONE)
    return true
  end

  return false
end

local function TryHandleInfoCommands(_ctx, _L, _cmd)
  return false
end

local DESIGN_LABEL_KEYS = {
  classic = "SETTINGS_UI_DESIGN_CLASSIC",
  modern = "SETTINGS_UI_DESIGN_MODERN",
}

-- /isilive design [classic|modern]. Without an argument it prints the stored
-- design and the usage; the setter prints the reload hint itself.
local function HandleDesignCommand(ctx, cmd)
  local L = type(ctx.getL) == "function" and ctx.getL() or {}
  local usage = L.HELP_DESIGN or "  /isilive design classic|modern - Switch the UI design (takes effect after /reload)"
  local arg = TrimWhitespace(cmd:sub(#"design" + 1))
  if arg == "" then
    local current = ctx.getUiDesign()
    local label = L[DESIGN_LABEL_KEYS[current] or ""] or tostring(current)
    ctx.printFn(string.format(L.UI_DESIGN_CURRENT or "UI design: %s", label))
    ctx.printFn(usage)
    return
  end
  local design, needsReload = ctx.setUiDesign(arg)
  if not design then
    ctx.printFn(usage)
  elseif not needsReload then
    local label = L[DESIGN_LABEL_KEYS[design] or ""] or design
    ctx.printFn(string.format(L.UI_DESIGN_CURRENT or "UI design: %s", label))
  end
end

local function TryHandleUtilityCommands(ctx, cmd)
  if cmd == "design" or cmd:find("^design%s+") == 1 then
    HandleDesignCommand(ctx, cmd)
    return true
  end

  if cmd == "settings" then
    ctx.openSettings()
    return true
  end

  if cmd == "sim" then
    ctx.toggleSimulationTablet()
    return true
  end

  if cmd == "tptest" then
    ctx.forceTeleportTestTarget()
    return true
  end

  if cmd == "tpdebug" then
    ctx.printTeleportDebug()
    return true
  end

  if cmd == "seasondump" or cmd == "s2d" then
    ctx.printSeasonDebug()
    return true
  end

  -- Rule 251: patch-day check of the Blizzard APIs isiLive reads.
  if cmd == "selftest" or cmd == "selftest all" then
    ctx.printSelfTest(cmd == "selftest all")
    return true
  end

  if cmd == "hearthdump" then
    ctx.printHearthstoneDebug()
    return true
  end

  if cmd == "dpsdump" then
    ctx.printStatsDebug()
    return true
  end

  if cmd == "bldump" then
    ctx.printLustDebug()
    return true
  end

  if cmd == "debug" or cmd:find("^debug%s+") == 1 then
    HandleDebugNamespaceCommand(ctx, cmd)
    return true
  end

  if cmd == "log" or cmd:find("^log%s+") == 1 then
    HandleLogCommand(ctx, cmd)
    return true
  end

  if cmd == "qdebug" or cmd:find("^qdebug%s+") == 1 then
    HandleQDebugCommand(ctx, cmd)
    return true
  end

  if cmd == "errorlog" or cmd:find("^errorlog%s+") == 1 then
    HandleErrorLogCommand(ctx, cmd)
    return true
  end

  if cmd == "perf" or cmd:find("^perf%s+") == 1 then
    local perfProbe = addonTable.PerfProbe
    if type(perfProbe) == "table" then
      perfProbe.HandleCommand(ctx, cmd)
    end
    return true
  end

  -- Rule 254: bug report export (copy window for the report page).
  if cmd == "report" or cmd == "bugreport" then
    local bugReport = addonTable.BugReport
    if type(bugReport) == "table" then
      bugReport.HandleCommand(ctx)
    end
    return true
  end

  if cmd == "probe" or cmd:find("^probe%s+") == 1 then
    local probeLog = addonTable.ProbeLog
    if type(probeLog) == "table" then
      probeLog.HandleCommand(ctx, cmd)
    end
    return true
  end

  if cmd == "bindcheck" then
    HandleBindCheck(ctx.printFn)
    return true
  end

  if cmd == "reset" then
    ctx.resetDB()
    return true
  end

  if cmd == "nptest" or cmd:find("^nptest%s+") == 1 then
    local arg = nil
    local space = cmd:find("%s+")
    if space then
      arg = TrimWhitespace(cmd:sub(space + 1))
    end
    local active = ctx.toggleNameplateTestMode(arg)
    if active then
      ctx.printFn("Nameplate test mode ON — target/mouseover any hostile mob to see the fake percent.")
    else
      ctx.printFn("Nameplate test mode OFF.")
    end
    return true
  end

  if cmd == "ttktest" then
    local L = type(ctx.getL) == "function" and ctx.getL() or {}
    local active = ctx.toggleTtkTestMode()
    ctx.printFn(active and (L.TTK_TEST_ON or "TTK test mode ON") or (L.TTK_TEST_OFF or "TTK test mode OFF"))
    return true
  end

  if cmd == "runfocus" then
    local L = type(ctx.getL) == "function" and ctx.getL() or {}
    local active = ctx.toggleRunFocusTestMode()
    ctx.printFn(
      active and (L.RUN_FOCUS_TEST_ON or "Run focus test ON") or (L.RUN_FOCUS_TEST_OFF or "Run focus test OFF")
    )
    return true
  end

  if cmd == "keyend" or cmd:find("^keyend%s+") == 1 then
    local outcome = TrimWhitespace(cmd:sub(#"keyend" + 1))
    if KEY_END_OUTCOMES[outcome] then
      ctx.previewKeyEndOutcome(outcome)
    else
      local L = type(ctx.getL) == "function" and ctx.getL() or {}
      ctx.printFn(L.HELP_KEYEND or "  /isilive keyend timed|late|abandoned|left|off - Preview the key end banner")
    end
    return true
  end

  if cmd == "npstate" or cmd:find("^npstate%s+") == 1 then
    local arg = nil
    local space = cmd:find("%s+")
    if space then
      arg = TrimWhitespace(cmd:sub(space + 1))
    end
    ctx.dumpNameplateState(arg)
    return true
  end

  return false
end

function ExecuteSlashCommand(ctx, msg)
  local L = ctx.getL() or {}
  local state = ctx.getState() or {}
  local cmd = string.lower(TrimWhitespace(msg))
  if ctx.logRuntimeTracef then
    ctx.logRuntimeTracef("[CMD] execute cmd=%s", tostring(cmd))
  end

  if cmd == "" or cmd == "help" then
    PrintHelp(ctx.printFn, L)
    return
  end

  if cmd == "admin" then
    PrintAdminHelp(ctx.printFn, L)
    return
  end

  if TryHandleTestCommands(ctx, L, state, cmd) then
    return
  end
  if TryHandleLockCommands(ctx, L, cmd) then
    return
  end
  if TryHandleInfoCommands(ctx, L, cmd) then
    return
  end
  if TryHandleUtilityCommands(ctx, cmd) then
    return
  end

  PrintHelp(ctx.printFn, L)
end

function Commands.RegisterSlashCommands(opts)
  local deps = BuildDeps(opts)

  SLASH_ISILIVE1 = "/isilive"
  SLASH_ISILIVE2 = "/il"
  SlashCmdList["ISILIVE"] = function(msg)
    ExecuteSlashCommand(deps, msg)
  end
  if type(addonTable.PerfProbe) == "table" then
    addonTable.PerfProbe.StartAuto()
  end
end
