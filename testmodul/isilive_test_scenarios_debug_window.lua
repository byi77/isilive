---@diagnostic disable: undefined-global

-- Debug window (rule 272, ui/isiLive_debug_window.lua): /isilive debug on|off
-- opens the window through the real slash dispatcher, every button runs the
-- real command, and the banner warns while a measurement would be lost by a
-- reload.

return function(test, ctx)
  local Assert = ctx.assert
  local LoadAddonModules = ctx.load_modules
  local WithGlobals = ctx.with_globals

  local function NewRegion()
    local region = { points = {}, scripts = {}, shown = false }
    local function noop() end
    setmetatable(region, {
      __index = function()
        return noop
      end,
    })
    function region.SetText(self, text)
      self.text = text
    end
    function region.GetText(self)
      return self.text
    end
    function region.SetTextColor(self, ...)
      self.color = { ... }
    end
    function region.CreateFontString()
      return NewRegion()
    end
    function region.CreateTexture()
      return NewRegion()
    end
    function region.SetScript(self, name, fn)
      self.scripts[name] = fn
    end
    function region.Show(self)
      self.shown = true
    end
    function region.Hide(self)
      self.shown = false
    end
    function region.IsShown(self)
      return self.shown
    end
    return region
  end

  -- Builds the client stubs: a clock, a ticker log, a profiler and a reload
  -- counter. Returns the stubs and the shared session table.
  local function BuildClient()
    local session = { now = 100, tickers = {}, reloads = 0, frames = {}, dateFormats = {} }
    local stubs = {
      SlashCmdList = {},
      UIParent = NewRegion(),
      UISpecialFrames = {},
      IsiLiveDB = {},
      CreateFrame = function()
        local frame = NewRegion()
        session.frames[#session.frames + 1] = frame
        return frame
      end,
      GetTime = function()
        return session.now
      end,
      date = function(format)
        session.dateFormats[format] = true
        return "12-05_14:03:22"
      end,
      GetNumGroupMembers = function()
        return 5
      end,
      InCombatLockdown = function()
        return false
      end,
      C_Timer = {
        NewTicker = function(interval, fn)
          local timer = { interval = interval, fn = fn }
          function timer.Cancel(self)
            self.cancelled = true
          end
          session.tickers[#session.tickers + 1] = timer
          return timer
        end,
        After = function() end,
      },
      C_AddOnProfiler = {
        GetAddOnMetric = function()
          return 0.5
        end,
      },
      Enum = { AddOnProfilerMetric = { RecentAverageTime = 1, PeakTime = 2, CountTimeOver5Ms = 3 } },
      C_UI = {
        Reload = function()
          session.reloads = session.reloads + 1
        end,
      },
    }
    return stubs, session
  end

  local function Register(addon, session)
    session.prints = {}
    session.runtimeLog = false
    addon.Commands.RegisterSlashCommands({
      printFn = function(line)
        session.prints[#session.prints + 1] = tostring(line)
      end,
      getRuntimeLogEnabled = function()
        return session.runtimeLog
      end,
      setRuntimeLogEnabled = function(enabled)
        session.runtimeLog = enabled == true
      end,
    })
  end

  local function FindButton(window, sectionKey, label)
    for _, button in ipairs(window.sections[sectionKey].buttons) do
      if button.label == label then
        return button
      end
    end
    return nil
  end

  local function Click(button)
    button.scripts.OnClick(button)
  end

  test("Debug window opens with /isilive debug on and its perf buttons warn until Stop", function()
    local stubs, session = BuildClient()
    WithGlobals(stubs, function()
      local addon = LoadAddonModules({ "isiLive_commands.lua", "isiLive_debug_window.lua" })
      Register(addon, session)
      SlashCmdList["ISILIVE"]("debug on")
      local window = addon.DebugWindow.GetFrame()
      Assert.NotNil(window, "debug on creates the window")
      Assert.True(window.shown, "debug on shows the window")
      Assert.True(window.banner.text:find("Keine Messung", 1, true) ~= nil, "idle banner says nothing runs")
      for _, section in ipairs(addon.DebugWindow.SECTIONS) do
        Assert.NotNil(window.sections[section.key], "section " .. section.key .. " is built")
      end

      Click(FindButton(window, "perf", "Start"))
      session.now = 175
      addon.DebugWindow.Refresh()
      Assert.True(window.banner.text:find("Messung '12-05_14:03:22' läuft seit 1:15", 1, true) ~= nil, "banner warns")
      Assert.True(window.banner.text:find("Stop drücken", 1, true) ~= nil, "banner says to press Stop first")
      Assert.Equal(window.warningCount, 1, "one running measurement is one warning")

      Click(FindButton(window, "perf", "Stop"))
      local marks = _G.IsiLiveDB.perfMarks
      Assert.Equal(#marks, 1, "Stop stores the window through the real perf command")
      Assert.Equal(marks[1].name, "12-05_14:03:22", "the window is named by its start time")
      Assert.True(session.dateFormats["%m-%d_%H:%M:%S"], "month, day and time to the second")
      Assert.Equal(window.warningCount, 0, "after Stop nothing would be lost")
      Assert.True(window.sections.perf.status.text:find("1 gespeichert", 1, true) ~= nil, "status counts it")
    end)
  end)

  test("Debug window Speichern + Reload stores the running window before it reloads", function()
    local stubs, session = BuildClient()
    WithGlobals(stubs, function()
      local addon = LoadAddonModules({ "isiLive_commands.lua", "isiLive_debug_window.lua" })
      Register(addon, session)
      SlashCmdList["ISILIVE"]("debug on")
      local window = addon.DebugWindow.GetFrame()
      Click(FindButton(window, "perf", "Start"))
      session.now = 130
      Click(window.saveReloadButton)
      Assert.Equal(#_G.IsiLiveDB.perfMarks, 1, "the running window is stored first")
      Assert.Equal(_G.IsiLiveDB.perfMarks[1].name, "12-05_14:03:22", "the stored window carries the timestamp")
      Assert.Equal(_G.IsiLiveDB.perfMarks[1].duration, 30, "the stored window covers the run")
      Assert.Equal(session.reloads, 1, "then the UI reloads")
    end)
  end)

  test("Debug window log button switches the runtime log through the command", function()
    local stubs, session = BuildClient()
    WithGlobals(stubs, function()
      local addon = LoadAddonModules({ "isiLive_commands.lua", "isiLive_debug_window.lua" })
      Register(addon, session)
      SlashCmdList["ISILIVE"]("debug on")
      local window = addon.DebugWindow.GetFrame()
      local toggle = FindButton(window, "log", "An/Aus")
      Click(toggle)
      Assert.True(session.runtimeLog, "first click switches the runtime log on")
      Assert.True(window.sections.log.status.text:find("^AN") ~= nil, "status shows it on")
      Click(toggle)
      Assert.False(session.runtimeLog, "second click switches it off")
    end)
  end)

  test("Debug window debug off and bare debug close it and stop its refresh ticker", function()
    local stubs, session = BuildClient()
    WithGlobals(stubs, function()
      local addon = LoadAddonModules({ "isiLive_commands.lua", "isiLive_debug_window.lua" })
      Register(addon, session)
      SlashCmdList["ISILIVE"]("debug on")
      local refresh
      for _, timer in ipairs(session.tickers) do
        if timer.fn == addon.DebugWindow.Refresh then
          refresh = timer
        end
      end
      Assert.NotNil(refresh, "an open window refreshes itself")
      Assert.Equal(refresh.interval, addon.DebugWindow.REFRESH_SECONDS, "once per second")
      SlashCmdList["ISILIVE"]("debug off")
      Assert.False(addon.DebugWindow.IsShown(), "debug off closes the window")
      Assert.True(refresh.cancelled, "a closed window stops refreshing")
      SlashCmdList["ISILIVE"]("debug")
      Assert.True(addon.DebugWindow.IsShown(), "bare debug toggles it open")
      SlashCmdList["ISILIVE"]("debug")
      Assert.False(addon.DebugWindow.IsShown(), "and closed again")
    end)
  end)

  test("Debug window warns about a running auto segment", function()
    local DebugWindow = LoadAddonModules({ "isiLive_debug_window.lua" }).DebugWindow
    local lines = DebugWindow.BuildWarnings({ autoRunning = true, autoMode = "KEY", autoElapsed = 61 })
    Assert.Equal(#lines, 1, "one warning for the auto segment")
    Assert.True(lines[1]:find("Auto-Aufzeichnung (KEY) läuft seit 1:01", 1, true) ~= nil, "names mode and time")
    Assert.Equal(#DebugWindow.BuildWarnings(nil), 0, "nothing runs, nothing to warn")
  end)
end
