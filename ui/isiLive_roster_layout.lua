local _, addonTable = ...

addonTable = addonTable or {}

-- Lua 5.1 (WoW client) exposes global `unpack`; Lua 5.4 (local tooling) only
-- has `table.unpack`. Bridge locally so this file works under both without
-- depending on the entrypoint script to have set up a global compat shim.
local unpack = rawget(_G, "unpack") or (type(table) == "table" and rawget(table, "unpack"))

local RI = addonTable._RosterInternal or {}
addonTable._RosterInternal = RI
local RosterUI = addonTable.RosterUI or {}
addonTable.RosterUI = RosterUI
local UICommon = addonTable.UICommon or {}

local IsSecretValue = addonTable.Validators.IsSecretValue

local function MeasureFontStringWidthSafeFallback(fontString)
  if type(fontString) ~= "table" or type(fontString.GetStringWidth) ~= "function" then
    return nil
  end

  local ok, width = pcall(fontString.GetStringWidth, fontString)
  if not ok or IsSecretValue(width) or width == nil then
    return nil
  end

  local numberOk, numericWidth = pcall(tonumber, width)
  if not numberOk or IsSecretValue(numericWidth) or numericWidth == nil then
    return nil
  end

  local positiveOk, isPositive = pcall(function()
    return numericWidth > 0
  end)
  if not positiveOk or not isPositive then
    return nil
  end

  local ceilOk, ceiledWidth = pcall(math.ceil, numericWidth)
  if ceilOk and type(ceiledWidth) == "number" then
    return ceiledWidth
  end
  return nil
end

local MeasureFontStringWidthSafe = type(UICommon.MeasureFontStringWidthSafe) == "function"
    and UICommon.MeasureFontStringWidthSafe
  or MeasureFontStringWidthSafeFallback
local ApplyBackdrop = type(UICommon.ApplyBackdrop) == "function" and UICommon.ApplyBackdrop or nil
local ApplyActionButtonVisual = type(UICommon.ApplyActionButtonVisual) == "function"
    and UICommon.ApplyActionButtonVisual
  or nil

-- Layout Konstanten
local LAYOUT_MODE_EXPANDED = "expanded"
local LAYOUT_MODE_COMPACT_VERTICAL = "compact_vertical"
local LAYOUT_MODE_COMPACT_HORIZONTAL = "compact_horizontal"
local LAYOUT_MODE_COMPACT_MAIN_HORIZONTAL = "compact_main_horizontal"
local LAYOUT_MODE_COMPACT_HORIZONTAL_2_LEGACY = "compact_horizontal_2"
local FULL_FRAME_WIDTH = 755
local MINI_FRAME_WIDTH = 150
local MINI_VERTICAL_FRAME_HEIGHT = 128
local MINI_HORIZONTAL_FRAME_WIDTH = 212
local MINI_MAIN_HORIZONTAL_FRAME_WIDTH = 500
local MANAGEMENT_COLUMN_X = -145
-- Title-bar button slots, right to left from the first slot left of the
-- settings button (-46): V, H, M+. The Re-Sync button takes the first slot,
-- and the mode buttons shift one slot left while it shows.
local TITLE_BUTTON_FIRST_SLOT_X = -74
local TITLE_BUTTON_SLOT_WIDTH = 22
-- Title text and title buttons keep the same 8 px inset from the frame edge.
local TITLE_TEXT_LEFT = 8
local TITLE_RESYNC_X = TITLE_BUTTON_FIRST_SLOT_X
local TITLE_RESYNC_SHIFT = -TITLE_BUTTON_SLOT_WIDTH
local MANAGEMENT_COLUMN_X_MINI = -70
local MANAGEMENT_COLUMN_X_VERTICAL_MINI = -82
local HELPER_COLUMN_X = -111
local HELPER_COLUMN_X_MINI = -37
local MINI_VERTICAL_MANAGEMENT_ROW_Y = -34
local MINI_VERTICAL_MANAGEMENT_BTN_WIDTH = 52
local MINI_VERTICAL_MANAGEMENT_BTN_HEIGHT = 20
local MINI_VERTICAL_MANAGEMENT_BTN_GAP = 1
local MINI_HORIZONTAL_FRAME_HEIGHT = 94
local MINI_MAIN_HORIZONTAL_EXTRA_HEIGHT = 8
local MINI_HORIZONTAL_MANAGEMENT_ROW_Y = -28
local MINI_HORIZONTAL_HELPER_ROW_Y = -64
local MINI_HORIZONTAL_MANAGEMENT_BTN_WIDTH = 60
local MINI_HORIZONTAL_MANAGEMENT_BTN_HEIGHT = 22
local MINI_HORIZONTAL_MANAGEMENT_BTN_GAP = 6
local HELPER_BUTTON_SIZE = 18
local MINI_HORIZONTAL_HELPER_BUTTON_SIZE = HELPER_BUTTON_SIZE
local MINI_HORIZONTAL_HELPER_GAP = 2
local MINI_VERTICAL_HELPER_RIGHT = -24
local MINI_VERTICAL_HELPER_ROW_Y = -34
local MINI_VERTICAL_HELPER_ROWS = 4
local MINI_VERTICAL_HELPER_GAP = 2
local DEFAULT_MIN_FRAME_HEIGHT = 236
local MINI_MAIN_HORIZONTAL_MIN_HEIGHT = DEFAULT_MIN_FRAME_HEIGHT + MINI_MAIN_HORIZONTAL_EXTRA_HEIGHT
-- M+ grid (2026-11-02): 8 px content margin on both sides of the 500 px
-- frame (toolbar, portal row and run rows are 484 px wide) and a uniform
-- 4 px gap between roster, toolbar, portal row, run row and killtracker.
local M2_ROW_LEFT_MARGIN = 8
local M2_MANAGEMENT_ROW_Y = 104
local M2_TELEPORT_ROW_Y = 68
local M2_HELPER_ROW_Y = 14
local M2_TOOLBAR_BUTTON_WIDTH = 92
local M2_TOOLBAR_BUTTON_HEIGHT = 22
local M2_TOOLBAR_BUTTON_GAP = 6
-- The M2 portal row is meant to line up with the 5 management buttons above it.
local M2_TELEPORT_BUTTON_WIDTH = 57
local M2_TELEPORT_BUTTON_HEIGHT = 32
local M2_TELEPORT_BUTTON_GAP = 4
local M2_RUN_ROW_RIGHT_MARGIN = 8
local M2_HELPER_BUTTON_SIZE = 22
local M2_HELPER_BUTTON_GAP = 6

local SYSTEM_OPTION_TOGGLE_LEFT_MARGIN = 10
local SYSTEM_OPTION_TOGGLE_BOTTOM_OFFSET = 24
local SYSTEM_OPTION_TOGGLE_GAP = 18
local CD_TRACKER_ROW_HEIGHT = 24
local CD_TRACKER_ROW_BOTTOM_OFFSET = 40

RI.LAYOUT_MODE_EXPANDED = LAYOUT_MODE_EXPANDED
RI.LAYOUT_MODE_COMPACT_VERTICAL = LAYOUT_MODE_COMPACT_VERTICAL
RI.LAYOUT_MODE_COMPACT_HORIZONTAL = LAYOUT_MODE_COMPACT_HORIZONTAL
RI.LAYOUT_MODE_COMPACT_MAIN_HORIZONTAL = LAYOUT_MODE_COMPACT_MAIN_HORIZONTAL
RI.FULL_FRAME_WIDTH = FULL_FRAME_WIDTH
RI.MINI_FRAME_WIDTH = MINI_FRAME_WIDTH
RI.MINI_VERTICAL_FRAME_HEIGHT = MINI_VERTICAL_FRAME_HEIGHT
RI.MINI_HORIZONTAL_FRAME_WIDTH = MINI_HORIZONTAL_FRAME_WIDTH
RI.MINI_MAIN_HORIZONTAL_FRAME_WIDTH = MINI_MAIN_HORIZONTAL_FRAME_WIDTH
RI.MINI_HORIZONTAL_FRAME_HEIGHT = MINI_HORIZONTAL_FRAME_HEIGHT
RI.MINI_MAIN_HORIZONTAL_EXTRA_HEIGHT = MINI_MAIN_HORIZONTAL_EXTRA_HEIGHT
RI.MINI_MAIN_HORIZONTAL_MIN_HEIGHT = MINI_MAIN_HORIZONTAL_MIN_HEIGHT
RI.DEFAULT_MIN_FRAME_HEIGHT = DEFAULT_MIN_FRAME_HEIGHT
RI.MINI_HORIZONTAL_MANAGEMENT_ROW_Y = MINI_HORIZONTAL_MANAGEMENT_ROW_Y
RI.MINI_HORIZONTAL_HELPER_ROW_Y = MINI_HORIZONTAL_HELPER_ROW_Y
RI.MINI_HORIZONTAL_MANAGEMENT_BTN_WIDTH = MINI_HORIZONTAL_MANAGEMENT_BTN_WIDTH
RI.MINI_HORIZONTAL_MANAGEMENT_BTN_HEIGHT = MINI_HORIZONTAL_MANAGEMENT_BTN_HEIGHT
RI.MINI_HORIZONTAL_MANAGEMENT_BTN_GAP = MINI_HORIZONTAL_MANAGEMENT_BTN_GAP
RI.MINI_VERTICAL_MANAGEMENT_ROW_Y = MINI_VERTICAL_MANAGEMENT_ROW_Y
RI.MINI_VERTICAL_MANAGEMENT_BTN_WIDTH = MINI_VERTICAL_MANAGEMENT_BTN_WIDTH
RI.MINI_VERTICAL_MANAGEMENT_BTN_HEIGHT = MINI_VERTICAL_MANAGEMENT_BTN_HEIGHT
RI.MINI_VERTICAL_MANAGEMENT_BTN_GAP = MINI_VERTICAL_MANAGEMENT_BTN_GAP
RI.HELPER_BUTTON_SIZE = HELPER_BUTTON_SIZE
RI.MINI_HORIZONTAL_HELPER_BUTTON_SIZE = MINI_HORIZONTAL_HELPER_BUTTON_SIZE
RI.MINI_HORIZONTAL_HELPER_GAP = MINI_HORIZONTAL_HELPER_GAP
RI.MANAGEMENT_COLUMN_X = MANAGEMENT_COLUMN_X
RI.MANAGEMENT_COLUMN_X_MINI = MANAGEMENT_COLUMN_X_MINI
RI.MANAGEMENT_COLUMN_X_VERTICAL_MINI = MANAGEMENT_COLUMN_X_VERTICAL_MINI
RI.HELPER_COLUMN_X = HELPER_COLUMN_X
RI.HELPER_COLUMN_X_MINI = HELPER_COLUMN_X_MINI
RI.MINI_VERTICAL_HELPER_RIGHT = MINI_VERTICAL_HELPER_RIGHT
RI.MINI_VERTICAL_HELPER_ROW_Y = MINI_VERTICAL_HELPER_ROW_Y
RI.MINI_VERTICAL_HELPER_ROWS = MINI_VERTICAL_HELPER_ROWS
RI.MINI_VERTICAL_HELPER_GAP = MINI_VERTICAL_HELPER_GAP
RI.M2_ROW_LEFT_MARGIN = M2_ROW_LEFT_MARGIN
RI.M2_MANAGEMENT_ROW_Y = M2_MANAGEMENT_ROW_Y
RI.M2_TELEPORT_ROW_Y = M2_TELEPORT_ROW_Y
RI.M2_HELPER_ROW_Y = M2_HELPER_ROW_Y
RI.M2_TOOLBAR_BUTTON_WIDTH = M2_TOOLBAR_BUTTON_WIDTH
RI.M2_TOOLBAR_BUTTON_HEIGHT = M2_TOOLBAR_BUTTON_HEIGHT
RI.M2_TOOLBAR_BUTTON_GAP = M2_TOOLBAR_BUTTON_GAP
RI.M2_TELEPORT_BUTTON_WIDTH = M2_TELEPORT_BUTTON_WIDTH
RI.M2_TELEPORT_BUTTON_HEIGHT = M2_TELEPORT_BUTTON_HEIGHT
RI.M2_TELEPORT_BUTTON_SIZE = M2_TELEPORT_BUTTON_WIDTH
RI.M2_TELEPORT_BUTTON_GAP = M2_TELEPORT_BUTTON_GAP
RI.M2_RUN_ROW_RIGHT_MARGIN = M2_RUN_ROW_RIGHT_MARGIN
RI.M2_HELPER_BUTTON_SIZE = M2_HELPER_BUTTON_SIZE
RI.M2_HELPER_BUTTON_GAP = M2_HELPER_BUTTON_GAP
RI.SYSTEM_OPTION_TOGGLE_LEFT_MARGIN = SYSTEM_OPTION_TOGGLE_LEFT_MARGIN
RI.SYSTEM_OPTION_TOGGLE_BOTTOM_OFFSET = SYSTEM_OPTION_TOGGLE_BOTTOM_OFFSET
RI.SYSTEM_OPTION_TOGGLE_GAP = SYSTEM_OPTION_TOGGLE_GAP
RI.CD_TRACKER_ROW_HEIGHT = CD_TRACKER_ROW_HEIGHT
RI.CD_TRACKER_ROW_BOTTOM_OFFSET = CD_TRACKER_ROW_BOTTOM_OFFSET
RI.TITLE_BUTTON_FIRST_SLOT_X = TITLE_BUTTON_FIRST_SLOT_X
RI.TITLE_BUTTON_SLOT_WIDTH = TITLE_BUTTON_SLOT_WIDTH
RI.TITLE_TEXT_LEFT = TITLE_TEXT_LEFT

-- Descriptor per layout mode: width and label for the mode button
local LAYOUT_MODE_CONFIG = {
  [LAYOUT_MODE_EXPANDED] = { width = FULL_FRAME_WIDTH, label = "M" },
  [LAYOUT_MODE_COMPACT_VERTICAL] = { width = MINI_FRAME_WIDTH, label = "V" },
  [LAYOUT_MODE_COMPACT_HORIZONTAL] = { width = MINI_HORIZONTAL_FRAME_WIDTH, label = "H" },
  [LAYOUT_MODE_COMPACT_MAIN_HORIZONTAL] = { width = MINI_MAIN_HORIZONTAL_FRAME_WIDTH, label = "M+" },
}
RI.LAYOUT_MODE_CONFIG = LAYOUT_MODE_CONFIG

-- Sichtbarkeitsregeln pro Layout-Modus: { ui-Key, M, V, H, M2 }
-- M = EXPANDED, V = COMPACT_VERTICAL, H = COMPACT_HORIZONTAL, M2 = COMPACT_MAIN_HORIZONTAL
local UI_VISIBILITY_RULES = {
  { "title", true, false, false, true },
  { "titleVersion", true, false, false, true },
  { "titleHint", false, false, false, false },
  { "headerBand", true, false, false, true },
  { "headerSepLeft", true, false, false, true },
  { "headerSepRight", true, false, false, true },
  { "versionLine", true, false, false, true },
  { "specHeader", true, false, false, true },
  { "nameHeader", true, false, false, true },
  { "ilvlHeader", true, false, false, true },
  { "serverHeader", true, false, false, true },
  { "keyHeader", true, false, false, true },
  { "rioHeader", true, false, false, true },
  { "dpsHeader", true, false, false, true },
  { "kickHeader", true, false, false, true },
  { "cdTrackerRow", false, false, false, true },
  { "killTrackRow", false, false, false, true },
  { "statusLine", true, false, false, false },
  { "mplusManagementHeader", true, false, false, false },
  { "shareKeysButton", true, false, false, true },
  { "markRolesButton", true, false, false, true },
  { "refreshButton", true, false, false, true },
  { "leadOptionsHeader", true, false, false, false },
  { "tankHeader", true, false, false, false },
}
RI.UI_VISIBILITY_RULES = UI_VISIBILITY_RULES

local function IsCombatLockdownActive()
  local inCombatFn = rawget(_G, "InCombatLockdown")
  return type(inCombatFn) == "function" and inCombatFn() == true
end
RI.IsCombatLockdownActive = IsCombatLockdownActive

local function NormalizeLayoutMode(layoutMode)
  if layoutMode == LAYOUT_MODE_COMPACT_VERTICAL then
    return LAYOUT_MODE_COMPACT_VERTICAL
  end
  if layoutMode == LAYOUT_MODE_COMPACT_HORIZONTAL then
    return LAYOUT_MODE_COMPACT_HORIZONTAL
  end
  if layoutMode == LAYOUT_MODE_COMPACT_MAIN_HORIZONTAL or layoutMode == LAYOUT_MODE_COMPACT_HORIZONTAL_2_LEGACY then
    return LAYOUT_MODE_COMPACT_MAIN_HORIZONTAL
  end
  return LAYOUT_MODE_EXPANDED
end
RI.NormalizeLayoutMode = NormalizeLayoutMode

local function IsCompactLayoutMode(layoutMode)
  local normalized = NormalizeLayoutMode(layoutMode)
  return normalized == LAYOUT_MODE_COMPACT_VERTICAL or normalized == LAYOUT_MODE_COMPACT_HORIZONTAL
end
RI.IsCompactLayoutMode = IsCompactLayoutMode
RosterUI.IsCompactLayoutMode = IsCompactLayoutMode

local function IsHorizontalCompactLayoutMode(layoutMode)
  return NormalizeLayoutMode(layoutMode) == LAYOUT_MODE_COMPACT_HORIZONTAL
end
RI.IsHorizontalCompactLayoutMode = IsHorizontalCompactLayoutMode

local function IsHorizontalToolbarLayoutMode(layoutMode)
  local normalized = NormalizeLayoutMode(layoutMode)
  return normalized == LAYOUT_MODE_COMPACT_HORIZONTAL or normalized == LAYOUT_MODE_COMPACT_MAIN_HORIZONTAL
end
RI.IsHorizontalToolbarLayoutMode = IsHorizontalToolbarLayoutMode

local function IsMainHorizontalLayoutMode(layoutMode)
  return NormalizeLayoutMode(layoutMode) == LAYOUT_MODE_COMPACT_MAIN_HORIZONTAL
end
RI.IsMainHorizontalLayoutMode = IsMainHorizontalLayoutMode
RI.IsStackedModernLayoutMode = IsMainHorizontalLayoutMode

local function GetFrameWidthForLayoutMode(layoutMode)
  local cfg = LAYOUT_MODE_CONFIG[NormalizeLayoutMode(layoutMode)]
  return cfg and cfg.width or FULL_FRAME_WIDTH
end
RI.GetFrameWidthForLayoutMode = GetFrameWidthForLayoutMode

local function GetFrameHeightForLayoutMode(layoutMode, minFrameHeight)
  if NormalizeLayoutMode(layoutMode) == LAYOUT_MODE_COMPACT_VERTICAL then
    return MINI_VERTICAL_FRAME_HEIGHT
  end
  if NormalizeLayoutMode(layoutMode) == LAYOUT_MODE_COMPACT_HORIZONTAL then
    return MINI_HORIZONTAL_FRAME_HEIGHT
  end
  if NormalizeLayoutMode(layoutMode) == LAYOUT_MODE_COMPACT_MAIN_HORIZONTAL then
    return math.max(tonumber(minFrameHeight) or DEFAULT_MIN_FRAME_HEIGHT, MINI_MAIN_HORIZONTAL_MIN_HEIGHT) + 28
  end
  return tonumber(minFrameHeight) or DEFAULT_MIN_FRAME_HEIGHT
end
RI.GetFrameHeightForLayoutMode = GetFrameHeightForLayoutMode

local DisableFontStringWrapping = RI.DisableFontStringWrapping or function(_fs) end

-- CVar helpers

local function ResolveGetCVar()
  local cvarAPI = rawget(_G, "C_CVar")
  if type(cvarAPI) == "table" and type(cvarAPI.GetCVar) == "function" then
    return cvarAPI.GetCVar
  end
  if type(_G.GetCVar) == "function" then
    return _G.GetCVar
  end
  return nil
end

local function ResolveSetCVar()
  local cvarAPI = rawget(_G, "C_CVar")
  if type(cvarAPI) == "table" and type(cvarAPI.SetCVar) == "function" then
    return cvarAPI.SetCVar
  end
  if type(_G.SetCVar) == "function" then
    return _G.SetCVar
  end
  return nil
end

local function ReadCVarEnabled(cvarName)
  if type(cvarName) ~= "string" or cvarName == "" then
    return false
  end
  local getCVar = ResolveGetCVar()
  if not getCVar then
    return false
  end
  local ok, value = pcall(getCVar, cvarName)
  if not ok then
    return false
  end
  return tostring(value or "") == "1"
end

local function WriteCVarEnabled(cvarName, enabled)
  if type(cvarName) ~= "string" or cvarName == "" then
    return false
  end
  local setCVar = ResolveSetCVar()
  if not setCVar then
    return false
  end
  local ok = pcall(setCVar, cvarName, enabled and "1" or "0")
  return ok
end

local function RefreshSystemOptionToggle(button)
  if type(button) ~= "table" or type(button._cvarName) ~= "string" then
    return false
  end
  local enabled = ReadCVarEnabled(button._cvarName)
  if button.SetChecked then
    button:SetChecked(enabled)
  end
  return enabled
end

local function CreateSystemOptionToggle(mainFrame, cvarName)
  local button = CreateFrame("CheckButton", nil, mainFrame, "UICheckButtonTemplate")
  button:SetSize(18, 18)
  if type(UICommon.ApplyFlatCheckboxStyle) == "function" then
    UICommon.ApplyFlatCheckboxStyle(button)
  end
  button._cvarName = cvarName

  local label = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
  label:SetPoint("LEFT", button, "RIGHT", 4, 0)
  label:SetJustifyH("LEFT")
  DisableFontStringWrapping(label)
  button.label = label

  button:SetScript("OnClick", function(self)
    local enabled = self.GetChecked and self:GetChecked() or false
    WriteCVarEnabled(self._cvarName, enabled)
    RefreshSystemOptionToggle(self)
  end)

  RefreshSystemOptionToggle(button)
  return button
end

local function LayoutSystemOptionToggles(ui)
  if type(ui) ~= "table" then
    return
  end

  local advancedCombatLoggingToggle = ui.advancedCombatLoggingToggle
  local damageMeterResetToggle = ui.damageMeterResetToggle

  if advancedCombatLoggingToggle and advancedCombatLoggingToggle.SetPoint then
    if advancedCombatLoggingToggle.ClearAllPoints then
      advancedCombatLoggingToggle:ClearAllPoints()
    end
    advancedCombatLoggingToggle:SetPoint(
      "BOTTOMLEFT",
      SYSTEM_OPTION_TOGGLE_LEFT_MARGIN,
      SYSTEM_OPTION_TOGGLE_BOTTOM_OFFSET
    )
  end

  if damageMeterResetToggle and damageMeterResetToggle.SetPoint then
    if damageMeterResetToggle.ClearAllPoints then
      damageMeterResetToggle:ClearAllPoints()
    end
    damageMeterResetToggle:SetPoint(
      "LEFT",
      advancedCombatLoggingToggle and advancedCombatLoggingToggle.label or nil,
      "RIGHT",
      SYSTEM_OPTION_TOGGLE_GAP,
      0
    )
  end
end

local function CreateSystemOptionToggles(mainFrame)
  local ui = {
    advancedCombatLoggingToggle = CreateSystemOptionToggle(mainFrame, "advancedCombatLogging"),
    damageMeterResetToggle = CreateSystemOptionToggle(mainFrame, "damageMeterResetOnNewInstance"),
  }

  LayoutSystemOptionToggles(ui)
  return ui
end
RI.CreateSystemOptionToggles = CreateSystemOptionToggles
RI.LayoutSystemOptionToggles = LayoutSystemOptionToggles

local function RefreshSystemOptionToggles(ui)
  if type(ui) ~= "table" then
    return
  end
  RefreshSystemOptionToggle(ui.advancedCombatLoggingToggle)
  RefreshSystemOptionToggle(ui.damageMeterResetToggle)
end
RI.RefreshSystemOptionToggles = RefreshSystemOptionToggles

local function IsWatchedSystemOptionCVar(ui, cvarName)
  if type(cvarName) ~= "string" or cvarName == "" then
    return false
  end
  local wanted = string.lower(cvarName)
  for _, key in ipairs({ "advancedCombatLoggingToggle", "damageMeterResetToggle" }) do
    local button = ui[key]
    if type(button) == "table" and type(button._cvarName) == "string" and string.lower(button._cvarName) == wanted then
      return true
    end
  end
  return false
end

-- Rule 168: the toggles follow CVar changes through CVAR_UPDATE(cvarName,
-- value) (ConsoleDocumentation, SynchronousEvent; Blizzard's own
-- CVarCallbackRegistry relies on it) instead of a 5 s GetCVar ticker. The
-- event is registered once here, at panel creation in the main chunk -- never
-- from show/hide, which can run inside a protected-dispatch handler. A hidden
-- window ignores the event; the main frame's OnShow refreshes the toggles once.
local function AttachSystemOptionToggleWatcher(mainFrame, ui)
  local watcher = CreateFrame("Frame", nil, mainFrame)

  watcher:SetScript("OnEvent", function(_self, event, cvarName)
    if event ~= "CVAR_UPDATE" then
      return
    end
    if not (type(mainFrame.IsShown) == "function" and mainFrame:IsShown() == true) then
      return
    end
    if IsWatchedSystemOptionCVar(ui, cvarName) then
      RefreshSystemOptionToggles(ui)
    end
  end)
  if type(watcher.RegisterEvent) == "function" then
    addonTable.EventUtils.SafeRegisterEvent(watcher, "CVAR_UPDATE")
  end

  ui.systemOptionWatcher = watcher
end
RI.AttachSystemOptionToggleWatcher = AttachSystemOptionToggleWatcher

local FLAT_BUTTON_LABEL_HORIZONTAL_PADDING = 4
local FLAT_BUTTON_LABEL_MIN_FONT_SIZE = 8

local function GetFlatButtonLabelWidth(btn)
  if type(btn) ~= "table" or type(btn.GetWidth) ~= "function" then
    return nil
  end
  local width = tonumber(btn:GetWidth())
  local inset = type(UICommon.GetActionButtonLabelInset) == "function" and UICommon.GetActionButtonLabelInset(btn) or 0
  if not width or width <= FLAT_BUTTON_LABEL_HORIZONTAL_PADDING + inset then
    return nil
  end
  return width - FLAT_BUTTON_LABEL_HORIZONTAL_PADDING - inset
end

local function CaptureFlatButtonBaseFont(label)
  if type(label) ~= "table" or type(label.GetFont) ~= "function" then
    return nil
  end
  if type(label._isiLiveFlatButtonBaseFont) == "table" then
    return label._isiLiveFlatButtonBaseFont
  end

  local fontPath, fontSize, fontFlags = label:GetFont()
  if type(fontPath) ~= "string" or fontPath == "" or type(fontSize) ~= "number" then
    return nil
  end
  local requiredFontPath = UICommon.GetRequiredFontPath or UICommon.GetLocaleFontPath
  local localeFontPath = type(requiredFontPath) == "function" and requiredFontPath() or nil
  if type(localeFontPath) == "string" and localeFontPath ~= "" then
    fontPath = localeFontPath
  end

  label._isiLiveFlatButtonBaseFont = {
    path = fontPath,
    size = fontSize,
    flags = fontFlags,
  }
  return label._isiLiveFlatButtonBaseFont
end

local function SetFlatButtonLabelFont(label, baseFont, size)
  if type(label) ~= "table" or type(label.SetFont) ~= "function" or type(baseFont) ~= "table" then
    return
  end
  if type(baseFont.path) ~= "string" or baseFont.path == "" then
    return
  end
  local nextSize = tonumber(size)
  if not nextSize then
    return
  end
  label:SetFont(baseFont.path, nextSize, baseFont.flags)
end

local function FitFlatButtonLabel(btn, label)
  if type(label) ~= "table" or type(label.GetStringWidth) ~= "function" then
    return
  end

  local targetWidth = GetFlatButtonLabelWidth(btn)
  local baseFont = CaptureFlatButtonBaseFont(label)
  if not targetWidth or not baseFont then
    return
  end

  local baseSize = math.floor(tonumber(baseFont.size) or 0)
  if baseSize <= 0 then
    return
  end

  local minSize = math.min(baseSize, FLAT_BUTTON_LABEL_MIN_FONT_SIZE)
  for size = baseSize, minSize, -1 do
    SetFlatButtonLabelFont(label, baseFont, size)
    local stringWidth = type(MeasureFontStringWidthSafe) == "function" and MeasureFontStringWidthSafe(label) or nil
    if not stringWidth or stringWidth <= targetWidth then
      return
    end
  end
end

-- Shared small utility also used by UpdateCollapseState
local function SetFlatButtonText(btn, text)
  if type(btn) == "table" and btn._flatLabel and btn._flatLabel.SetText then
    local label = btn._flatLabel
    label:SetText(tostring(text or ""))
    -- Clamp the label to the button width so long translations never overflow.
    if type(btn.GetWidth) == "function" and type(label.SetWidth) == "function" then
      -- A shown availability icon keeps its own slot on the left.
      local inset = type(UICommon.GetActionButtonLabelInset) == "function" and UICommon.GetActionButtonLabelInset(btn)
        or 0
      local w = btn:GetWidth()
      if w and w > 4 + inset then
        label:SetWidth(w - 4 - inset)
      end
    end
    if type(label.SetWordWrap) == "function" then
      label:SetWordWrap(false)
    end
    if type(label.SetNonSpaceWrap) == "function" then
      label:SetNonSpaceWrap(false)
    end
    if type(UICommon.ApplyLocaleFont) == "function" and UICommon.ApplyLocaleFont(label) then
      -- Follow a language or font switch, but keep the captured base size:
      -- GetFont() now reports the size the previous fit shrank to, and
      -- re-capturing it would ratchet every later label down to that size.
      local baseFont = label._isiLiveFlatButtonBaseFont
      local fontPath = type(label.GetFont) == "function" and label:GetFont() or nil
      if type(baseFont) == "table" and type(fontPath) == "string" and fontPath ~= "" then
        baseFont.path = fontPath
      end
    end
    FitFlatButtonLabel(btn, label)
  end
  if type(btn) == "table" and type(btn.SetText) == "function" then
    btn:SetText(tostring(text or ""))
  end
end
RI.SetFlatButtonText = SetFlatButtonText
RosterUI.SetFlatButtonText = SetFlatButtonText

local function RefreshButtonDisplayText(btn, text)
  if type(btn) == "table" and type(btn.RefreshDisplayText) == "function" then
    btn.RefreshDisplayText()
    return
  end
  SetFlatButtonText(btn, text)
end

local function GetCompactManagementButtonText(btn)
  if type(btn) ~= "table" then
    return ""
  end
  local shortText = btn._hModeText
  if type(shortText) ~= "string" or shortText == "" then
    shortText = btn._compactFallbackText
  end
  if type(shortText) ~= "string" or shortText == "" then
    shortText = btn._fullText
  end
  return shortText or ""
end

local function GetHorizontalHelperButtonX(markerIndex)
  local helperRowWidth = (8 * MINI_HORIZONTAL_HELPER_BUTTON_SIZE) + (7 * MINI_HORIZONTAL_HELPER_GAP)
  local leftInset = math.floor((MINI_HORIZONTAL_FRAME_WIDTH - helperRowWidth) / 2)
  local rightEdge = leftInset
    + MINI_HORIZONTAL_HELPER_BUTTON_SIZE
    + ((markerIndex - 1) * (MINI_HORIZONTAL_HELPER_BUTTON_SIZE + MINI_HORIZONTAL_HELPER_GAP))
  return rightEdge - MINI_HORIZONTAL_FRAME_WIDTH
end
RI.GetHorizontalHelperButtonX = GetHorizontalHelperButtonX

local function GetVerticalHelperButtonPoint(markerIndex)
  markerIndex = math.max(1, tonumber(markerIndex) or 1)
  local zeroBased = markerIndex - 1
  local col = math.floor(zeroBased / MINI_VERTICAL_HELPER_ROWS)
  local row = zeroBased % MINI_VERTICAL_HELPER_ROWS
  local step = MINI_HORIZONTAL_HELPER_BUTTON_SIZE + MINI_VERTICAL_HELPER_GAP
  local x = MINI_VERTICAL_HELPER_RIGHT - ((1 - col) * step)
  local y = MINI_VERTICAL_HELPER_ROW_Y - (row * step)
  return x, y
end
RI.GetVerticalHelperButtonPoint = GetVerticalHelperButtonPoint

local function IsProtectedFrame(frame)
  local isProtected = false
  if type(frame.IsProtected) == "function" then
    local okProtected, protected = pcall(frame.IsProtected, frame)
    isProtected = okProtected and protected == true
  elseif type(frame._template) == "string" then
    isProtected = frame._template:find("SecureActionButtonTemplate", 1, true) ~= nil
  end
  return isProtected
end

local function ReanchorFrame(frame, point, x, y)
  if not (frame and frame.SetPoint) then
    return
  end
  if IsCombatLockdownActive() and IsProtectedFrame(frame) then
    return
  end
  if frame.ClearAllPoints then
    frame:ClearAllPoints()
  end
  frame:SetPoint(point, x, y)
end

local function SetFrameSizeSafe(frame, width, height)
  if not (frame and frame.SetSize) then
    return
  end
  if IsCombatLockdownActive() and IsProtectedFrame(frame) then
    return
  end
  frame:SetSize(width, height)
end

-- Shared with ui/isiLive_roster_panel_instance_reset.lua.
RI.RefreshButtonDisplayText = RefreshButtonDisplayText
RI.ReanchorFrame = ReanchorFrame
RI.SetFrameSizeSafe = SetFrameSizeSafe

local function UpdateColumnPositions(ui, layoutMode)
  layoutMode = NormalizeLayoutMode(layoutMode)
  local isCollapsed = IsCompactLayoutMode(layoutMode)
  local isHorizontal = IsHorizontalCompactLayoutMode(layoutMode)
  local isMainHorizontal = IsMainHorizontalLayoutMode(layoutMode)
  local isVerticalMini = isCollapsed and not isHorizontal
  local tankX = isCollapsed and HELPER_COLUMN_X_MINI or HELPER_COLUMN_X
  local leadX = isVerticalMini and MANAGEMENT_COLUMN_X_VERTICAL_MINI
    or (isCollapsed and MANAGEMENT_COLUMN_X_MINI or MANAGEMENT_COLUMN_X)
  local managementButtons = ui.managementButtons or {}

  if ui.tankButtons then
    for _, btn in ipairs(ui.tankButtons) do
      if isMainHorizontal then
        local markerIndex = tonumber(btn._markerIndex) or 1
        local x = M2_ROW_LEFT_MARGIN + ((markerIndex - 1) * (M2_HELPER_BUTTON_SIZE + M2_HELPER_BUTTON_GAP))
        SetFrameSizeSafe(btn, M2_HELPER_BUTTON_SIZE, M2_HELPER_BUTTON_SIZE)
        ReanchorFrame(btn, "BOTTOMLEFT", x, M2_HELPER_ROW_Y)
      elseif isHorizontal then
        local markerIndex = tonumber(btn._markerIndex) or 1
        local x = GetHorizontalHelperButtonX(markerIndex)
        ReanchorFrame(btn, "TOPRIGHT", x, MINI_HORIZONTAL_HELPER_ROW_Y)
      elseif isVerticalMini then
        local markerIndex = tonumber(btn._markerIndex) or 1
        local x, y = GetVerticalHelperButtonPoint(markerIndex)
        ReanchorFrame(btn, "TOPRIGHT", x, y)
      else
        local y = tonumber(btn._verticalY) or 0
        ReanchorFrame(btn, "TOPRIGHT", tankX, y)
      end
    end
  end

  if ui.tankHeader then
    if isHorizontal then
      ReanchorFrame(ui.tankHeader, "TOPRIGHT", -10, -34)
    elseif not isMainHorizontal and ui.tankHeader.GetPoint then
      local _, _, _, _, y = ui.tankHeader:GetPoint()
      local headerXOffset = isCollapsed and 30 or 18
      ReanchorFrame(ui.tankHeader, "TOPRIGHT", tankX + headerXOffset, y or 0)
    end
  end

  -- In H mode: all management buttons side by side (right to left)
  -- In M2 mode: management/toolbar row bottom-left, portal and marker rows below
  -- In M/V mode: each button at its vertical position in the column
  if isMainHorizontal then
    for index, btn in ipairs(ui.toolbarButtons or managementButtons) do
      if btn and btn.GetPoint then
        local x = M2_ROW_LEFT_MARGIN + ((index - 1) * (M2_TOOLBAR_BUTTON_WIDTH + M2_TOOLBAR_BUTTON_GAP))
        ReanchorFrame(btn, "BOTTOMLEFT", x, M2_MANAGEMENT_ROW_Y)
      end
    end
  else
    for index, btn in ipairs(managementButtons) do
      if btn and btn.GetPoint then
        if isHorizontal then
          local x = -(10 + (index - 1) * (MINI_HORIZONTAL_MANAGEMENT_BTN_WIDTH + MINI_HORIZONTAL_MANAGEMENT_BTN_GAP))
          ReanchorFrame(btn, "TOPRIGHT", x, MINI_HORIZONTAL_MANAGEMENT_ROW_Y)
        elseif isVerticalMini then
          local y = MINI_VERTICAL_MANAGEMENT_ROW_Y
            - ((index - 1) * (MINI_VERTICAL_MANAGEMENT_BTN_HEIGHT + MINI_VERTICAL_MANAGEMENT_BTN_GAP))
          ReanchorFrame(btn, "TOPRIGHT", leadX, y)
        else
          local y = tonumber(btn._verticalY) or 0
          ReanchorFrame(btn, "TOPRIGHT", leadX, y)
        end
      end
    end

    for _, btn in ipairs(ui.columnButtons or {}) do
      if btn and btn.GetPoint then
        local y = tonumber(btn._verticalY) or 0
        ReanchorFrame(btn, "TOPRIGHT", leadX, y)
      end
    end
  end

  if ui.leadOptionsHeader and ui.leadOptionsHeader.GetPoint then
    if isHorizontal then
      ReanchorFrame(ui.leadOptionsHeader, "TOPRIGHT", -10, -34)
    elseif not isMainHorizontal then
      local _, _, _, _, y = ui.leadOptionsHeader:GetPoint()
      ReanchorFrame(ui.leadOptionsHeader, "TOPRIGHT", leadX, y)
    end
  end
end

-- A secure frame cannot be hidden during combat lockdown. Until the
-- post-combat replay hides it for real, it is made invisible (SetAlpha is not
-- protected) and covered by a plain mouse-enabled frame, so a layout switch
-- to V/H in combat leaves no visible or clickable Mark-T/H behind.
local function SetCombatShrouded(frame, shrouded)
  if type(frame) ~= "table" then
    return
  end
  local blocker = frame._isiLiveCombatBlocker
  if shrouded then
    if frame._isiLiveShroudAlpha == nil then
      frame._isiLiveShroudAlpha = type(frame.GetAlpha) == "function" and tonumber(frame:GetAlpha()) or 1
    end
    if type(frame.SetAlpha) == "function" then
      frame:SetAlpha(0)
    end
    local createFrame = rawget(_G, "CreateFrame")
    if not blocker and type(createFrame) == "function" and type(frame.GetParent) == "function" then
      blocker = createFrame("Frame", nil, frame:GetParent())
      if blocker.SetAllPoints then
        blocker:SetAllPoints(frame)
      end
      if blocker.EnableMouse then
        blocker:EnableMouse(true)
      end
      frame._isiLiveCombatBlocker = blocker
      blocker._isiLiveIsCombatBlocker = true
    end
    if blocker then
      if blocker.SetFrameLevel and type(frame.GetFrameLevel) == "function" then
        blocker:SetFrameLevel((tonumber(frame:GetFrameLevel()) or 0) + 10)
      end
      blocker:Show()
    end
    return
  end
  if frame._isiLiveShroudAlpha ~= nil then
    if type(frame.SetAlpha) == "function" then
      frame:SetAlpha(frame._isiLiveShroudAlpha)
    end
    frame._isiLiveShroudAlpha = nil
  end
  if blocker then
    blocker:Hide()
  end
end
RI.SetCombatShrouded = SetCombatShrouded

local function UpdateCollapseState(ui, layoutMode, mainFrame)
  layoutMode = (RI.LockLayoutMode or NormalizeLayoutMode)(NormalizeLayoutMode(layoutMode or (ui and ui.layoutMode)))
  local isCollapsed = IsCompactLayoutMode(layoutMode)
  local isHorizontal = IsHorizontalCompactLayoutMode(layoutMode)
  local isMainHorizontal = IsMainHorizontalLayoutMode(layoutMode)
  local isVerticalMini = isCollapsed and not isHorizontal

  if type(ui) == "table" then
    ui.layoutMode = layoutMode
    ui.isCollapsed = isCollapsed
    -- The visible post-combat render (or the next OnShow while hidden) must
    -- replay size, anchors and visibility skipped for secure children.
    ui.pendingSecureLayout = IsCombatLockdownActive()
  end

  if type(ui) == "table" and type(ui.setMainFrameWidthSafe) == "function" then
    ui.setMainFrameWidthSafe(GetFrameWidthForLayoutMode(layoutMode))
  elseif mainFrame.SetWidth then
    mainFrame:SetWidth(GetFrameWidthForLayoutMode(layoutMode))
  end
  if type(ui) == "table" and type(ui.setMainFrameHeightSafe) == "function" then
    ui.setMainFrameHeightSafe(GetFrameHeightForLayoutMode(layoutMode, ui.minFrameHeight))
  end

  -- Center every 20 px title control within the shared 27 px title chrome.
  -- Use an integer anchor so UI scaling cannot rasterize a half pixel.
  local titleButtonY = -4
  local function ReanchorTitleButton(button)
    if not (button and button.GetPoint and button.SetPoint) then
      return
    end
    local point, relativeTo, relativePoint, x = button:GetPoint()
    if button.ClearAllPoints then
      button:ClearAllPoints()
    end
    button:SetPoint(point or "TOPRIGHT", relativeTo or mainFrame, relativePoint or "TOPRIGHT", x or 0, titleButtonY)
  end

  -- The title-bar Re-Sync button sits where the V button used to be; while
  -- it is visible (M / M+) the mode buttons move one slot to the left.
  -- isCollapsed covers only V / H, so M and M+ both land here.
  local modeButtonShift = not isCollapsed and ui.refreshButton and TITLE_RESYNC_SHIFT or 0
  for _, btn in ipairs(ui.modeButtons or {}) do
    if tonumber(btn._titleBaseX) and btn.ClearAllPoints and btn.SetPoint then
      btn:ClearAllPoints()
      btn:SetPoint("TOPRIGHT", mainFrame, "TOPRIGHT", btn._titleBaseX + modeButtonShift, titleButtonY)
    else
      ReanchorTitleButton(btn)
    end
  end
  ReanchorTitleButton(ui.refreshButton)
  for _, btn in ipairs(mainFrame._isiLiveTitleBarButtons or {}) do
    ReanchorTitleButton(btn)
  end
  if ui.title then
    ReanchorFrame(ui.title, "TOPLEFT", TITLE_TEXT_LEFT, isMainHorizontal and -8 or -7)
  end

  -- Mode buttons share the title-bar language; the active layout receives the
  -- stronger primary surface while the labels retain their compact state cue.
  for _, btn in ipairs(ui.modeButtons or {}) do
    local isActive = btn._modeTarget == layoutMode
    btn._activeLayoutMode = layoutMode
    if ApplyActionButtonVisual then
      ApplyActionButtonVisual(btn, isActive and "primary" or "title", "default")
    end
    if btn.label and btn.label.SetTextColor then
      if isActive then
        btn.label:SetTextColor(unpack((UICommon.Colors and UICommon.Colors.GOLD_TITLE) or { 1, 0.85, 0 }))
      else
        btn.label:SetTextColor(unpack((UICommon.Colors and UICommon.Colors.GRAY_INACTIVE) or { 0.5, 0.5, 0.5 }))
      end
    end
  end

  -- Shrink management buttons in H mode and arrange M2 toolbar compactly side by side
  if isMainHorizontal then
    for _, btn in ipairs(ui.toolbarButtons or {}) do
      SetFrameSizeSafe(btn, M2_TOOLBAR_BUTTON_WIDTH, M2_TOOLBAR_BUTTON_HEIGHT)
      if btn and btn._fullText then
        RefreshButtonDisplayText(btn, btn._fullText)
      end
    end
  else
    for _, btn in ipairs(ui.managementButtons or {}) do
      if btn then
        if isVerticalMini then
          SetFrameSizeSafe(btn, MINI_VERTICAL_MANAGEMENT_BTN_WIDTH, MINI_VERTICAL_MANAGEMENT_BTN_HEIGHT)
          RefreshButtonDisplayText(btn, GetCompactManagementButtonText(btn))
        elseif isHorizontal then
          SetFrameSizeSafe(btn, MINI_HORIZONTAL_MANAGEMENT_BTN_WIDTH, MINI_HORIZONTAL_MANAGEMENT_BTN_HEIGHT)
          RefreshButtonDisplayText(btn, GetCompactManagementButtonText(btn))
        else
          SetFrameSizeSafe(btn, 120, 24)
          if btn._fullText then
            RefreshButtonDisplayText(btn, btn._fullText)
          end
        end
      end
    end

    for _, btn in ipairs(ui.columnButtons or {}) do
      if btn then
        SetFrameSizeSafe(btn, 120, 24)
        if btn._fullText then
          RefreshButtonDisplayText(btn, btn._fullText)
        end
      end
    end
  end

  UpdateColumnPositions(ui, layoutMode)

  if ui.tankButtons and not IsCombatLockdownActive() then
    local showMarkers = not isMainHorizontal
    for _, btn in ipairs(ui.tankButtons) do
      if showMarkers then
        if btn.Show then
          btn:Show()
        elseif btn.SetShown then
          btn:SetShown(true)
        end
      else
        if btn.Hide then
          btn:Hide()
        elseif btn.SetShown then
          btn:SetShown(false)
        end
      end
    end
  end

  local function SetVisible(obj, show)
    if obj and IsCombatLockdownActive() and IsProtectedFrame(obj) then
      SetCombatShrouded(obj, not show)
      return
    end
    SetCombatShrouded(obj, false)
    if obj and obj.SetShown then
      obj:SetShown(show)
    elseif obj and show and obj.Show then
      obj:Show()
    elseif obj and not show and obj.Hide then
      obj:Hide()
    end
  end

  -- Sichtbarkeit nach deklarativer Tabelle: Spalten 2/3/4/5 = M/V/H/M2
  local modeCol = isMainHorizontal and 5 or (isHorizontal and 4 or (isCollapsed and 3 or 2))
  for _, rule in ipairs(UI_VISIBILITY_RULES) do
    SetVisible(ui[rule[1]], rule[modeCol])
  end

  -- Instance reset button (rule 235): visibility, slot and the M+ row split.
  if type(RI.ApplyInstanceResetLayout) == "function" then
    RI.ApplyInstanceResetLayout(ui)
  end

  if ui.m2ColumnGuides then
    for _, guide in ipairs(ui.m2ColumnGuides) do
      SetVisible(guide, false)
    end
  end

  local show = not isCollapsed
  local showSystemOptionToggles = false
  if ui.advancedCombatLoggingToggle then
    SetVisible(ui.advancedCombatLoggingToggle, showSystemOptionToggles)
    SetVisible(ui.advancedCombatLoggingToggle.label, showSystemOptionToggles)
  end
  if ui.damageMeterResetToggle then
    SetVisible(ui.damageMeterResetToggle, showSystemOptionToggles)
    SetVisible(ui.damageMeterResetToggle.label, showSystemOptionToggles)
  end

  if ui.memberRows then
    for _, row in pairs(ui.memberRows) do
      SetVisible(row.spec, show)
      SetVisible(row.name, show)
      SetVisible(row.ilvl, show)
      SetVisible(row.key, show)
      SetVisible(row.rio, show)
      SetVisible(row.dps, show)
      SetVisible(row.kick, show)
      SetVisible(row.realm, show)
      if row.roleIcon then
        SetVisible(row.roleIcon, show and row.unit ~= nil and row.roleIcon._roleVisible ~= false)
      end
      if row.specIcon then
        SetVisible(row.specIcon, show and row.unit ~= nil and row.specIcon._specVisible == true)
      end
      if row.hoverFrame then
        if row.hoverFrame.EnableMouse then
          row.hoverFrame:EnableMouse(show)
        end
        -- The hoverFrame hosts the readyCheckBackground texture plus the
        -- alternating-row tint and the hover highlight. In H / V layout the
        -- FontStrings above are already hidden, but the hoverFrame subtree was
        -- previously left visible — so a READY_CHECK hold during or right
        -- after a check rendered its colored background through what should
        -- be an empty toolbar-only surface. Toggle visibility here so the
        -- background subtree follows the row visibility.
        SetVisible(row.hoverFrame, show)
      end
    end
  end
  if RI.RunFocusPass then
    RI.RunFocusPass(ui) -- rule 248: the run focus hides last, after every owner
  end
end
RI.UpdateCollapseState = UpdateCollapseState

local function NotifyCollapseChanged(ui, isCollapsed)
  if type(ui) == "table" and type(ui.onCollapseChanged) == "function" then
    ui.onCollapseChanged(isCollapsed)
  end
end
RI.NotifyCollapseChanged = NotifyCollapseChanged

local function NotifyLayoutChanged(ui, layoutMode)
  if type(ui) == "table" and type(ui.onLayoutChanged) == "function" then
    ui.onLayoutChanged(layoutMode or ui.layoutMode)
  end
end
RI.NotifyLayoutChanged = NotifyLayoutChanged

-- One path for the title-bar mode buttons and the Edit Mode dialog (rule
-- 243): in a raid only the compact horizontal layout is allowed. `trace`
-- receives the runtime-log line, or is nil while the log is off.
local function ApplyLayoutMode(ui, target, mainFrame, isRaidGroup, trace)
  target = RI.LockLayoutMode and RI.LockLayoutMode(target) or target -- rule 249
  if target ~= "compact_horizontal" and type(isRaidGroup) == "function" and isRaidGroup() then
    return false
  end
  if type(trace) == "function" then
    trace(string.format("layout_mode_changed target=%s", tostring(target)))
  end
  ui.layoutMode = target
  local db = rawget(_G, "IsiLiveDB")
  if type(db) == "table" then
    db.rosterLayoutMode = target
  end
  UpdateCollapseState(ui, target, mainFrame)
  NotifyCollapseChanged(ui, ui.isCollapsed)
  NotifyLayoutChanged(ui, ui.layoutMode)
  return true
end
RI.ApplyLayoutMode = ApplyLayoutMode

-- Shared frame setup of the title-bar buttons (mode buttons and Re-Sync).
local function CreateTitleBarButton(mainFrame, xOffset, buttonWidth)
  local btn = CreateFrame("Button", nil, mainFrame, "BackdropTemplate")
  btn:SetSize(tonumber(buttonWidth) or 20, 20)
  btn:SetPoint("TOPRIGHT", xOffset, -2)
  -- DragHandle sits at mainFrame:GetFrameLevel() + 100; button must be above it.
  if btn.SetFrameLevel and mainFrame.GetFrameLevel then
    btn:SetFrameLevel(mainFrame:GetFrameLevel() + 102)
  end
  if ApplyBackdrop then
    ApplyBackdrop(btn, "TITLE_BUTTON")
  end
  return btn
end

-- Creates one of the four static mode buttons.
-- _modeTarget and _collapseLayoutMode identify the button for tests.
-- Active/inactive state is set via text color in UpdateCollapseState.
local function CreateModeButton(mainFrame, xOffset, modeLabel, modeTarget, onClick, buttonWidth)
  local btn = CreateTitleBarButton(mainFrame, xOffset, buttonWidth)
  btn._titleBaseX = xOffset
  if btn.SetHighlightTexture then
    btn:SetHighlightTexture("Interface\\Buttons\\UI-Panel-MinimizeButton-Highlight")
  end
  if type(btn.CreateFontString) == "function" then
    local label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("CENTER", 0, 0)
    if label.GetFont and label.SetFont then
      local fontPath, fontSize, fontFlags = label:GetFont()
      if fontPath and fontSize then
        label:SetFont(fontPath, math.max(fontSize + 2, 10), fontFlags)
      end
    end
    if label.SetTextColor then
      -- startet grau; UpdateCollapseState hebt aktiven hervor
      label:SetTextColor(unpack((UICommon.Colors and UICommon.Colors.GRAY_INACTIVE) or { 0.5, 0.5, 0.5 }))
    end
    if label.SetShadowOffset then
      label:SetShadowOffset(1, -1)
    end
    if label.SetText then
      label:SetText(modeLabel)
    end
    btn.label = label
    btn._flatLabel = label
  end
  btn._modeTarget = modeTarget
  btn._modeLabel = modeLabel
  btn._collapseButtonLabel = modeLabel -- static; for test compatibility
  btn._collapseLayoutMode = modeTarget -- for FindFrameByProperty in tests
  btn:SetScript("OnClick", onClick)
  return btn
end
RI.CreateModeButton = CreateModeButton

-- Small 20 px Re-Sync icon button for the title bar, between the V mode
-- button and the settings button. During the Re-Sync cooldown the icon gives
-- way to the remaining seconds (ShowCooldownRemaining, driven by
-- isiLive_factory_refresh.lua).
local function CreateTitleResyncButton(mainFrame)
  local btn = CreateTitleBarButton(mainFrame, TITLE_RESYNC_X)
  if ApplyActionButtonVisual then
    ApplyActionButtonVisual(btn, "title", "default")
  end
  if type(btn.CreateTexture) == "function" then
    local icon = btn:CreateTexture(nil, "OVERLAY")
    SetFrameSizeSafe(icon, 14, 14)
    if type(icon.SetPoint) == "function" then
      icon:SetPoint("CENTER", btn, "CENTER", 0, 0)
    end
    local appliedStateIcon = type(UICommon.ApplyStateIcon) == "function" and UICommon.ApplyStateIcon(icon, "refresh")
    if not appliedStateIcon and type(icon.SetTexture) == "function" then
      icon:SetTexture("Interface\\Buttons\\UI-RefreshButton")
    end
    btn.icon = icon
  end
  if type(btn.CreateFontString) == "function" then
    local label = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    label:SetPoint("CENTER", 0, 0)
    if label.SetTextColor then
      label:SetTextColor(unpack((UICommon.Colors and UICommon.Colors.MUTED_GOLD_PCT_TEXT) or { 0.85, 0.7, 0.3 }))
    end
    if label.SetShadowOffset then
      label:SetShadowOffset(1, -1)
    end
    label:Hide()
    btn.label = label
  end

  -- remaining > 0 shows the seconds instead of the icon; nil / 0 restores it.
  function btn.ShowCooldownRemaining(remaining)
    local seconds = tonumber(remaining)
    local onCooldown = seconds ~= nil and seconds > 0
    if btn.label then
      if onCooldown then
        btn.label:SetText(tostring(seconds))
        btn.label:Show()
      else
        btn.label:SetText("")
        btn.label:Hide()
      end
    end
    if btn.icon then
      if onCooldown then
        btn.icon:Hide()
      else
        btn.icon:Show()
      end
    end
    -- The click that starts the cooldown happens while hovered; drop the hover
    -- surface with it, and bring it back if the cooldown ends under the cursor.
    -- The ticker calls this every second; only a cooldown start or end changes
    -- the surface.
    if ApplyActionButtonVisual and btn._cooldownVisualOn ~= onCooldown then
      btn._cooldownVisualOn = onCooldown
      -- IsMouseOver tests geometry only, so a button hidden in V / H would
      -- otherwise keep a stale hover surface for the next M / M+ switch.
      local visible = type(btn.IsVisible) ~= "function" or btn:IsVisible()
      local hovered = not onCooldown and visible and type(btn.IsMouseOver) == "function" and btn:IsMouseOver()
      ApplyActionButtonVisual(btn, "title", hovered and "hover" or "default")
    end
  end

  -- Tooltip helpers replace OnEnter/OnLeave via SetScript, so the title-bar
  -- hover surface is hooked on after the tooltip is attached.
  function btn.HookTitleHoverVisual()
    if type(btn.HookScript) ~= "function" or not ApplyActionButtonVisual then
      return
    end
    btn:HookScript("OnEnter", function(self)
      -- No hover surface while the Re-Sync cooldown keeps the button disabled.
      local enabled = type(self.IsEnabled) ~= "function" or self:IsEnabled()
      ApplyActionButtonVisual(self, "title", enabled and "hover" or "default")
    end)
    btn:HookScript("OnLeave", function(self)
      ApplyActionButtonVisual(self, "title", "default")
    end)
  end

  return btn
end
RI.CreateTitleResyncButton = CreateTitleResyncButton
