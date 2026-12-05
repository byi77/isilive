local _, addonTable = ...
addonTable = addonTable or {}

-- Debug window (rule 272): /isilive debug on|off (also /il debug). One place
-- for the admin tools that otherwise need chat commands: perf measurement,
-- runtime log, probe mode, queue debug, error log, chat dumps and test modes.
--
-- Every button runs the existing slash command through the command
-- dispatcher (deps.run), so the window adds no second code path and the chat
-- feedback stays the same as when typed.
--
-- Measurements live in memory until they are stored: a perf window by Stop,
-- an auto segment by Snapshot or a runtime-mode change. A /reload or logout
-- before that loses them (user report 2026-12-05). The banner says so while
-- one runs, and "Speichern + Reload" stores both before it reloads.
--
-- Session-only like the other admin tools (runtime log, probe mode, queue
-- debug are reset on every load): the window does not reopen after a reload.
-- Labels are German technical text, like the TTK test panel (admin tool).
local DebugWindow = {}
addonTable.DebugWindow = DebugWindow

local unpack = rawget(_G, "unpack") or (type(table) == "table" and rawget(table, "unpack"))

local WINDOW_NAME = "isiLiveDebugFrame"
local WINDOW_WIDTH = 620
local PADDING = 14
local STATUS_X = 140
local BUTTON_WIDTH = 80
local BUTTON_HEIGHT = 20
local BUTTON_GAP = 4
local TITLE_ROW_HEIGHT = 18
local SECTION_GAP = 8
local HEADER_HEIGHT = 52
local BANNER_HEIGHT = 56
local FOOTER_HEIGHT = 40
local REFRESH_SECONDS = 1
local DEFAULT_PERF_NAME = "test"

DebugWindow.REFRESH_SECONDS = REFRESH_SECONDS
DebugWindow.DEFAULT_PERF_NAME = DEFAULT_PERF_NAME

local frame = nil
local deps = nil
local ticker = nil

local function Colors()
  return addonTable.UICommon and addonTable.UICommon.Colors or {}
end

local function Call(fn, ...)
  if type(fn) ~= "function" then
    return nil
  end
  local ok, value = pcall(fn, ...)
  if ok then
    return value
  end
  return nil
end

local function Dep(name)
  return type(deps) == "table" and deps[name] or nil
end

local function Run(cmd)
  local run = Dep("run")
  if type(run) == "function" and type(cmd) == "string" then
    run(cmd)
  end
end

local function Print(text)
  local printFn = Dep("printNoLogFn") or Dep("printFn")
  if type(printFn) == "function" then
    printFn(text)
  end
end

local function OnOff(value)
  return value and "AN" or "aus" -- i18n-ok: debug window
end

local function Clock(seconds)
  seconds = math.floor(tonumber(seconds) or 0)
  return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function PerfStatus()
  local perfProbe = addonTable.PerfProbe
  if type(perfProbe) ~= "table" or type(perfProbe.GetStatus) ~= "function" then
    return nil
  end
  return Call(perfProbe.GetStatus)
end

local function ProbeEnabled()
  local probeLog = addonTable.ProbeLog
  return type(probeLog) == "table" and Call(probeLog.IsEnabled) == true
end

local function PerfName()
  local box = frame and frame.perfNameBox
  local text = box and type(box.GetText) == "function" and box:GetText() or ""
  text = tostring(text or ""):gsub("%s+", "-")
  return text ~= "" and text or DEFAULT_PERF_NAME
end

local function ToggleAuto()
  local perfProbe = addonTable.PerfProbe
  if type(perfProbe) ~= "table" or type(perfProbe.SetAutoEnabled) ~= "function" then
    return
  end
  local enabled = Call(perfProbe.IsAutoEnabled) ~= true
  perfProbe.SetAutoEnabled(enabled)
  local status = PerfStatus() or {}
  if enabled and not status.autoRunning then
    Print("perf: auto recording ON, starts only with the in-game profiler (C_AddOnProfiler)")
  else
    Print("perf: auto recording " .. (enabled and "ON" or "OFF"))
  end
end

-- Stores what a reload would lose, then reloads.
local function SaveAndReload()
  local status = PerfStatus() or {}
  if status.manualName then
    Run("perf stop")
  end
  if status.autoRunning then
    Run("perf auto")
  end
  local cUI = rawget(_G, "C_UI")
  local reload = type(cUI) == "table" and cUI.Reload or rawget(_G, "ReloadUI")
  if type(reload) == "function" then
    reload()
  end
end

-- Section table: title, a status line and a row of buttons. A button runs
-- `cmd` (string or function returning the string) or calls `action`.
local SECTIONS = {
  {
    key = "perf",
    title = "Perf-Messung", -- i18n-ok: debug window
    nameBox = true,
    status = function()
      local status = PerfStatus()
      if not status then
        return "nicht geladen" -- i18n-ok: debug window
      end
      local window = status.manualName and string.format("'%s' %s", status.manualName, Clock(status.manualElapsed))
        or "steht" -- i18n-ok: debug window
      return string.format(
        "%s | Auto %s | %d gespeichert%s", -- i18n-ok: debug window
        window,
        OnOff(status.autoEnabled),
        status.marks or 0,
        status.profiler and "" or " | ohne Profiler" -- i18n-ok: debug window
      )
    end,
    buttons = {
      {
        label = "Start",
        cmd = function()
          return "perf start " .. PerfName()
        end,
      },
      { label = "Stop", cmd = "perf stop" },
      {
        label = "Mark",
        cmd = function()
          return "perf mark " .. PerfName()
        end,
      },
      { label = "Snapshot", cmd = "perf auto" },
      { label = "Auto an/aus", action = ToggleAuto }, -- i18n-ok: debug window
      { label = "Liste", cmd = "perf list" }, -- i18n-ok: debug window
      { label = "Leeren", cmd = "perf reset" }, -- i18n-ok: debug window
    },
  },
  {
    key = "log",
    title = "Laufzeit-Log", -- i18n-ok: debug window
    status = function()
      return string.format(
        "%s | Stufe %s | %d Einträge | Live %s", -- i18n-ok: debug window
        OnOff(Call(Dep("getRuntimeLogEnabled")) == true),
        tostring(Call(Dep("getRuntimeLogLevel")) or "normal"),
        tonumber(Call(Dep("getRuntimeLogCount"))) or 0,
        OnOff(Call(Dep("getRuntimeLogWatchActive")) == true)
      )
    end,
    buttons = {
      {
        label = "An/Aus", -- i18n-ok: debug window
        cmd = function()
          return Call(Dep("getRuntimeLogEnabled")) == true and "log off" or "log on"
        end,
      },
      {
        label = "Stufe", -- i18n-ok: debug window
        cmd = function()
          return Call(Dep("getRuntimeLogLevel")) == "deep" and "log level normal" or "log level deep"
        end,
      },
      { label = "Letzte 20", cmd = "log tail 20" }, -- i18n-ok: debug window
      { label = "Live", cmd = "log watch" },
      { label = "Leeren", cmd = "log clear" }, -- i18n-ok: debug window
    },
  },
  {
    key = "probe",
    title = "Probe-Modus", -- i18n-ok: debug window
    status = function()
      return OnOff(ProbeEnabled()) .. " | schreibt ins Laufzeit-Log" -- i18n-ok: debug window
    end,
    buttons = {
      {
        label = "An/Aus", -- i18n-ok: debug window
        cmd = function()
          return ProbeEnabled() and "probe off" or "probe on"
        end,
      },
      { label = "Report", cmd = "probe report" },
    },
  },
  {
    key = "queue",
    title = "Queue-Debug",
    status = function()
      return string.format(
        "%s | %d Einträge", -- i18n-ok: debug window
        OnOff(Call(Dep("getQueueDebugEnabled")) == true),
        tonumber(Call(Dep("getQueueDebugLogCount"))) or 0
      )
    end,
    buttons = {
      {
        label = "An/Aus", -- i18n-ok: debug window
        cmd = function()
          return Call(Dep("getQueueDebugEnabled")) == true and "qdebug off" or "qdebug on"
        end,
      },
      { label = "Letzte 20", cmd = "qdebug tail 20" }, -- i18n-ok: debug window
      { label = "Leeren", cmd = "qdebug clear" }, -- i18n-ok: debug window
    },
  },
  {
    key = "errors",
    title = "Fehler-Log", -- i18n-ok: debug window
    status = function()
      return string.format("%d Einträge (immer an)", tonumber(Call(Dep("getErrorLogCount"))) or 0)
    end,
    buttons = {
      { label = "Anzeigen", cmd = "errorlog 10" }, -- i18n-ok: debug window
      { label = "Leeren", cmd = "errorlog clear" }, -- i18n-ok: debug window
      { label = "Bug-Report", cmd = "report" },
    },
  },
  {
    key = "dumps",
    title = "Diagnose", -- i18n-ok: debug window
    status = function()
      return "Ausgabe im Chat" -- i18n-ok: debug window
    end,
    buttons = {
      { label = "Selftest", cmd = "selftest" },
      { label = "Season", cmd = "seasondump" },
      { label = "Teleport", cmd = "tpdebug" },
      { label = "Ruhestein", cmd = "hearthdump" }, -- i18n-ok: debug window
      { label = "DPS", cmd = "dpsdump" },
      { label = "BL", cmd = "bldump" },
      { label = "Bindings", cmd = "bindcheck" },
    },
  },
  {
    key = "tests",
    title = "Testmodi", -- i18n-ok: debug window
    status = function()
      return "an/aus je Klick, nur diese Sitzung" -- i18n-ok: debug window
    end,
    buttons = {
      { label = "TTK", cmd = "ttktest" },
      { label = "Run-Fokus", cmd = "runfocus" }, -- i18n-ok: debug window
      { label = "Nameplate", cmd = "nptest" },
      { label = "Simulation", cmd = "sim" },
      { label = "Vorschau", cmd = "testall" }, -- i18n-ok: debug window
    },
  },
}
DebugWindow.SECTIONS = SECTIONS

-- Warning lines for the banner: what a reload right now would lose. Empty
-- when nothing runs.
function DebugWindow.BuildWarnings(status)
  status = type(status) == "table" and status or {}
  local lines = {}
  if status.manualName then
    lines[#lines + 1] = string.format(
      "Messung '%s' läuft seit %s: vor /reload oder Logout Stop drücken, sonst ist sie verloren.",
      status.manualName,
      Clock(status.manualElapsed)
    )
  end
  if status.autoRunning then
    lines[#lines + 1] = string.format(
      "Auto-Aufzeichnung (%s) läuft seit %s: das Segment speichert erst beim Moduswechsel, "
        .. "vor /reload Snapshot drücken.",
      tostring(status.autoMode or "?"),
      Clock(status.autoElapsed)
    )
  end
  return lines
end

local IDLE_HINT = "Keine Messung läuft. Laufzeit-Log, Probe und Queue-Debug gehen bei jedem Reload aus."

local function HeaderLine()
  local version = "?"
  local cAddOns = rawget(_G, "C_AddOns")
  if type(cAddOns) == "table" then
    version = tostring(Call(cAddOns.GetAddOnMetadata, "isiLive", "Version") or "?")
  end
  local runtimeMode = addonTable.RuntimeMode
  local mode = type(runtimeMode) == "table" and Call(runtimeMode.Resolve) or nil
  local inCombat = Call(rawget(_G, "InCombatLockdown")) == true
  return string.format(
    "Version %s | Modus %s | Gruppe %d | Kampf %s", -- i18n-ok: debug window
    version,
    tostring(mode or "?"),
    tonumber(Call(rawget(_G, "GetNumGroupMembers"))) or 0,
    inCombat and "ja" or "nein" -- i18n-ok: debug window
  )
end

function DebugWindow.Refresh()
  if not frame then
    return
  end
  frame.header:SetText(HeaderLine())
  local warnings = DebugWindow.BuildWarnings(PerfStatus())
  if #warnings > 0 then
    frame.banner:SetText(table.concat(warnings, "\n"))
    frame.banner:SetTextColor(unpack(Colors().ORANGE_WARNING_LABEL or { 1, 0.55, 0.2, 1 }))
  else
    frame.banner:SetText(IDLE_HINT)
    frame.banner:SetTextColor(unpack(Colors().TEXT_DIM or { 0.5, 0.5, 0.6 }))
  end
  frame.warningCount = #warnings
  for _, section in ipairs(SECTIONS) do
    local row = frame.sections[section.key]
    if row then
      row.status:SetText(tostring(Call(section.status) or ""))
    end
  end
end

local function StopTicker()
  if ticker and type(ticker.Cancel) == "function" then
    ticker:Cancel()
  end
  ticker = nil
end

local function StartTicker()
  StopTicker()
  local timer = rawget(_G, "C_Timer")
  if type(timer) == "table" and type(timer.NewTicker) == "function" then
    ticker = timer.NewTicker(REFRESH_SECONDS, DebugWindow.Refresh)
  end
end

local function ResolveCommand(button)
  if type(button.cmd) == "function" then
    return button.cmd()
  end
  return button.cmd
end

local function CreateButton(parent, label, onClick, role)
  local uiCommon = addonTable.UICommon
  local button
  if uiCommon and type(uiCommon.CreateActionButton) == "function" then
    button = uiCommon.CreateActionButton(parent, { width = BUTTON_WIDTH, height = BUTTON_HEIGHT, role = role })
  else
    button = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    button:SetSize(BUTTON_WIDTH, BUTTON_HEIGHT)
  end
  local labelRegion = button._flatLabel
  if type(labelRegion) == "table" and type(labelRegion.SetText) == "function" then
    labelRegion:SetText(label)
  elseif type(button.SetText) == "function" then
    button:SetText(label)
  end
  button.label = label
  button:SetScript("OnClick", function()
    onClick()
    DebugWindow.Refresh()
  end)
  return button
end

-- Name of the next perf window or mark, at the right end of the title row.
local function CreateNameBox(parent, top)
  local caption = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  caption:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -(PADDING + 118), -top - 2)
  caption:SetText("Name:") -- i18n-ok: debug window
  local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
  box:SetSize(110, 18)
  box:SetAutoFocus(false)
  box:SetPoint("LEFT", caption, "RIGHT", 8, 0)
  box:SetText(DEFAULT_PERF_NAME)
  box:SetScript("OnEscapePressed", function(self)
    self:ClearFocus()
  end)
  box:SetScript("OnEnterPressed", function(self)
    self:ClearFocus()
  end)
  return box
end

local function CreateSection(window, section, top)
  local row = {}
  local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormal")
  title:SetPoint("TOPLEFT", window, "TOPLEFT", PADDING, -top)
  title:SetWidth(STATUS_X - PADDING - 6)
  title:SetJustifyH("LEFT")
  if type(title.SetWordWrap) == "function" then
    title:SetWordWrap(false)
  end
  title:SetText(section.title)
  row.title = title

  local status = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  status:SetPoint("TOPLEFT", window, "TOPLEFT", STATUS_X, -top - 2)
  status:SetJustifyH("LEFT")
  row.status = status

  if section.nameBox then
    window.perfNameBox = CreateNameBox(window, top)
  end

  row.buttons = {}
  for index, spec in ipairs(section.buttons) do
    local button = CreateButton(window, spec.label, function()
      if type(spec.action) == "function" then
        spec.action()
      else
        Run(ResolveCommand(spec))
      end
    end)
    button:SetPoint(
      "TOPLEFT",
      window,
      "TOPLEFT",
      PADDING + (index - 1) * (BUTTON_WIDTH + BUTTON_GAP),
      -(top + TITLE_ROW_HEIGHT + 2)
    )
    row.buttons[index] = button
  end
  return row
end

local function SectionHeight()
  return TITLE_ROW_HEIGHT + 2 + BUTTON_HEIGHT + SECTION_GAP
end

local function CreateWindow()
  local uiCommon = addonTable.UICommon
  local window = CreateFrame("Frame", WINDOW_NAME, rawget(_G, "UIParent"), "BackdropTemplate")
  local height = HEADER_HEIGHT + BANNER_HEIGHT + (#SECTIONS * SectionHeight()) + FOOTER_HEIGHT
  window:SetSize(WINDOW_WIDTH, height)
  window:SetPoint("CENTER")
  window:SetFrameStrata("DIALOG")
  window:SetClampedToScreen(true)
  window:EnableMouse(true)
  window:SetMovable(true)
  window:RegisterForDrag("LeftButton")
  window:SetScript("OnDragStart", window.StartMoving)
  window:SetScript("OnDragStop", window.StopMovingOrSizing)
  window:SetScript("OnHide", StopTicker)
  if uiCommon and type(uiCommon.ApplyBackdrop) == "function" then
    -- Fixed opacity: the window often sits over the main frame and must stay
    -- readable at any background opacity setting.
    uiCommon.ApplyBackdrop(window, "NOTICE")
  end
  local specialFrames = rawget(_G, "UISpecialFrames")
  if type(specialFrames) == "table" then
    specialFrames[#specialFrames + 1] = WINDOW_NAME
  end

  local title = window:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", window, "TOPLEFT", PADDING, -12)
  title:SetText("isiLive Debug") -- i18n-ok: debug window
  window.title = title

  local header = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  header:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
  header:SetJustifyH("LEFT")
  window.header = header

  if uiCommon and type(uiCommon.CreateCloseButton) == "function" then
    window.closeButton = uiCommon.CreateCloseButton(window, {
      point = { "TOPRIGHT", window, "TOPRIGHT", -6, -6 },
    })
    window.closeButton:SetScript("OnClick", function()
      DebugWindow.Hide()
    end)
  end

  local banner = window:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  banner:SetPoint("TOPLEFT", window, "TOPLEFT", PADDING, -HEADER_HEIGHT)
  banner:SetWidth(WINDOW_WIDTH - (PADDING * 2))
  banner:SetJustifyH("LEFT")
  if type(banner.SetWordWrap) == "function" then
    banner:SetWordWrap(true)
  end
  window.banner = banner

  window.sections = {}
  local top = HEADER_HEIGHT + BANNER_HEIGHT
  for _, section in ipairs(SECTIONS) do
    window.sections[section.key] = CreateSection(window, section, top)
    top = top + SectionHeight()
  end

  local saveLabel = "Speichern + Reload" -- i18n-ok: debug window
  window.saveReloadButton = CreateButton(window, saveLabel, SaveAndReload, "primary")
  window.saveReloadButton:SetSize(BUTTON_WIDTH * 2, BUTTON_HEIGHT + 4)
  window.saveReloadButton:SetPoint("BOTTOMLEFT", window, "BOTTOMLEFT", PADDING, PADDING)

  local footer = window:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
  footer:SetPoint("LEFT", window.saveReloadButton, "RIGHT", 10, 0)
  footer:SetWidth(WINDOW_WIDTH - (PADDING * 2) - (BUTTON_WIDTH * 2) - 10)
  footer:SetJustifyH("LEFT")
  footer:SetText("stoppt laufende Messungen, speichert sie und lädt dann neu") -- i18n-ok: debug window
  footer:SetTextColor(unpack(Colors().TEXT_DIM or { 0.5, 0.5, 0.6 }))
  window.footer = footer

  window:Hide()
  return window
end

--- Opens the window. newDeps: the command context plus run(cmd), which
-- executes a slash command through the dispatcher.
function DebugWindow.Show(newDeps)
  if type(newDeps) == "table" then
    deps = newDeps
  end
  if not frame then
    frame = CreateWindow()
  end
  frame:Show()
  DebugWindow.Refresh()
  StartTicker()
  return frame
end

function DebugWindow.Hide()
  StopTicker()
  if frame then
    frame:Hide()
  end
end

function DebugWindow.IsShown()
  return frame ~= nil and frame:IsShown() == true
end

--- Toggles the window; returns true when it is open afterwards.
function DebugWindow.Toggle(newDeps)
  if DebugWindow.IsShown() then
    DebugWindow.Hide()
    return false
  end
  DebugWindow.Show(newDeps)
  return true
end

-- Test surface: the window frame once created (nil before the first Show).
function DebugWindow.GetFrame()
  return frame
end

DebugWindow._SaveAndReload = SaveAndReload

return DebugWindow
