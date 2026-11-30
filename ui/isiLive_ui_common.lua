local _, addonTable = ...

addonTable = addonTable or {}

local UICommon = {}
addonTable.UICommon = UICommon

UICommon.DEFAULT_BG_ALPHA = 0.50
UICommon.STRUCTURAL_TINT_ALPHA_FACTOR = 0.24
UICommon.CYRILLIC_FONT_PATH = "Fonts\\ARIALN.TTF"
UICommon.LOCALE_FONT_OVERRIDES = {
  ruRU = UICommon.CYRILLIC_FONT_PATH,
}

UICommon.Colors = {
  BG_PRIMARY = { 0.08, 0.08, 0.12, UICommon.DEFAULT_BG_ALPHA },
  BG_SECONDARY = { 0.12, 0.12, 0.18, 0.7 },
  ACCENT_BLUE = { 0.3, 0.65, 1 },
  TEXT_NORMAL = { 0.85, 0.85, 0.9 },
  TEXT_DIM = { 0.5, 0.5, 0.6 },
  HOVER_HIGHLIGHT = { 1, 1, 1, 0.10 },
  ROW_ALT = { 1, 1, 1, 0.03 },

  -- Extracted 2026-07-22 from ui/*.lua literal SetTextColor/SetVertexColor/
  -- SetColorTexture call sites (UI modernization pass). Each entry preserves
  -- the exact original arity (3 = RGB, alpha left untouched by the widget
  -- API; 4 = RGBA) so migrating a call site to `unpack(...)` is behavior-
  -- neutral.
  --
  -- Consolidated 2026-09-27 (rule 142): a compatibility color that matched
  -- another token of the same meaning within 0.05 per channel was folded into
  -- it, preferring the semantic token below, and unused colors were dropped.
  -- New colors reuse an existing token when one is within that tolerance.
  WHITE_RGB = { 1, 1, 1 },
  GOLD_TITLE = { 1, 0.85, 0 },
  GOLD_LABEL_ALT = { 1, 0.82, 0.18 },
  GOLD_TARGET_TEXT = { 1.0, 0.84, 0.35 },
  MUTED_GOLD_PCT_TEXT = { 0.9, 0.82, 0.45 },
  AMBER_SUPPORT_NOTICE = { 1, 0.75, 0.2, 1 },
  ORANGE_WARNING_LABEL = { 1, 0.55, 0.2, 1 },
  WARM_WHITE_TEXT = { 1, 0.92, 0.7 },
  BLUE_VERSION_TEXT = { 0.55, 0.75, 1.0 },
  LIGHT_BLUE_LEVEL_TEXT = { 0.65, 0.85, 1.0 },
  CYAN_EYEBROW = { 0.46, 0.94, 1 },
  CYAN_DIRECTION = { 0.38, 0.92, 1 },
  CYAN_GUIDE_LINE = { 0.2, 0.8, 1, 0.28 },
  BLUE_SEPARATOR = { 0.36, 0.71, 1, 0.55 },
  BLUE_ICON_CORE = { 0.1, 0.45, 1, 0.92 },
  BLUE_ACTION_BG = { 0.04, 0.18, 0.32, 0.62 },
  BLUE_HOVER_GLOW = { 0.3, 0.65, 1, 0.2 },
  BLUE_ROW_HIGHLIGHT = { 0.3, 0.65, 1, 0.08 },
  BLUE_PULL_BAR = { 0.62, 0.85, 1.0, 0.85 },
  STEEL_BLUE_OVERLAY = { 0.15, 0.35, 0.55, 0.25 },
  DARK_SLATE_ICON_BG = { 0.13, 0.15, 0.18, 0.55 },
  GREEN_HINT_TEXT = { 0.45, 0.85, 0.45 },
  SUCCESS_GREEN_BAR = { 0.2, 0.75, 0.35 },
  GRAY_INACTIVE = { 0.5, 0.5, 0.5 },
  GRAY_SUBLINE = { 0.7, 0.7, 0.7 },
  GRAY_MUTED_PCT = { 0.4, 0.4, 0.5 },
  LIGHT_GRAY_ARROW = { 0.8, 0.8, 0.8 },
  DARK_GRAY_BAR_BG = { 0.12, 0.12, 0.12 },
  RED_DANGER_OVERLAY = { 0.4, 0.05, 0.05, 0.55 },
  TRANSPARENT = { 0, 0, 0, 0 },
  BLACK_OVERLAY_28 = { 0, 0, 0, 0.28 },
  BLACK_OVERLAY_35 = { 0, 0, 0, 0.35 },
  BLACK_OVERLAY_50 = { 0, 0, 0, 0.5 },
  BLACK_OVERLAY_60 = { 0, 0, 0, 0.6 },
  TOOLTIP_BG_BLACK = { 0, 0, 0, 0.92 },
  BG_NOTICE_CARD = { 0.05, 0.05, 0.08, 0.75 },

  -- Deliberate semantic design tokens. Unlike the compatibility colors above,
  -- these values define the shared modern isiLive visual language and may be
  -- consumed by new reusable components across UI surfaces.
  SURFACE_MAIN_FRAME = { 0.035, 0.045, 0.065 },
  SURFACE_TITLE_BAR = { 0.025, 0.055, 0.085, 0.82 },
  SURFACE_ACTION_PRIMARY = { 0.035, 0.16, 0.27, 0.92 },
  SURFACE_ACTION_PRIMARY_HOVER = { 0.055, 0.24, 0.39, 0.96 },
  SURFACE_ACTION_PRIMARY_PRESSED = { 0.025, 0.11, 0.19, 0.98 },
  SURFACE_ACTION_SECONDARY = { 0.065, 0.075, 0.11, 0.88 },
  SURFACE_ACTION_SECONDARY_HOVER = { 0.10, 0.13, 0.19, 0.94 },
  SURFACE_ACTION_SECONDARY_PRESSED = { 0.04, 0.05, 0.08, 0.98 },
  BORDER_ACTION_PRIMARY = { 0.28, 0.68, 1, 0.72 },
  BORDER_ACTION_SECONDARY = { 0.32, 0.40, 0.52, 0.62 },
  -- The chosen option of a choice row (e.g. the active loadout); gold like
  -- GOLD_TARGET_TEXT so it reads the same in every design.
  BORDER_ACTION_SELECTED = { 1.0, 0.84, 0.35, 0.9 },
  BORDER_TITLE_BAR = { 0.26, 0.62, 0.92, 0.38 },
  TEXT_HEADING = { 0.93, 0.96, 1 },
  TEXT_SECTION = { 0.64, 0.80, 0.96 },
  TEXT_SUPPORTING = { 0.58, 0.65, 0.74 },
  SURFACE_RUN_ZONE = { 0.035, 0.055, 0.085, 0.86 },
  BORDER_RUN_ZONE = { 0.22, 0.48, 0.72, 0.54 },
  SURFACE_NOTICE = { 0.035, 0.05, 0.075, 0.90 },
  -- The card stack (rule 242): opaque, so nothing behind any card
  -- section shows through.
  SURFACE_CARD_STACK = { 0.035, 0.05, 0.075, 1 },
  BORDER_NOTICE = { 0.24, 0.55, 0.82, 0.58 },
  ACCENT_NOTICE_TOP = { 0.24, 0.72, 1, 0.72 },
  -- Notice card rows: hairline between field rows, tinted strip behind a
  -- warning row (the row text keeps the warning red).
  NOTICE_ROW_DIVIDER = { 0.58, 0.65, 0.74, 0.14 },
  NOTICE_WARNING_ROW_BG = { 1, 0.16, 0.12, 0.13 },
  SURFACE_COMPACT_OVERLAY = { 0.025, 0.04, 0.06, 0.78 },
  TEXT_ALERT_DANGER = { 1, 0.14, 0.16 },

  -- M+ time strip on the killtracker bar: quiet marker ticks, fill in the
  -- color of the chest grade that is still reachable.
  MPLUS_TIMELINE_TICK = { 0.9, 0.95, 1, 0.6 },
  MPLUS_GRADE3_FILL = { 0.3, 0.85, 0.4, 0.9 },
  MPLUS_GRADE2_FILL = { 1, 0.82, 0.2, 0.9 },
  MPLUS_GRADE1_FILL = { 0.85, 0.88, 0.95, 0.85 },
  MPLUS_OVERTIME_FILL = { 1, 0.3, 0.3, 0.9 },
  -- M+ killtracker: calm blue while forces are open, the shared success green
  -- (SUCCESS_GREEN_BAR) once 100% is reached.
  MPLUS_FORCES_PROGRESS_FILL = { 0.26, 0.56, 0.9 },
  -- Before the key starts the empty bar glows in a muted target gold with a
  -- slow light sweep, so the waiting key reads as ready, not as progress.
  MPLUS_PREKEY_READY_FILL = { 1.0, 0.84, 0.35, 0.55 },
  MPLUS_PREKEY_SHIMMER = { 1.0, 0.95, 0.75, 0.55 },
  -- Time overlay on the forces bar: the gap between forces and spent time,
  -- green while forces lead, red while the clock leads.
  MPLUS_PACE_AHEAD_GAP = { 0.3, 0.85, 0.4, 0.4 },
  MPLUS_PACE_BEHIND_GAP = { 1, 0.25, 0.25, 0.45 },
  -- Time pace badge on the forces bar, half transparent so the forces fill
  -- below stays visible: on time / tight / late behind white
  -- text, grey while a fight freezes the value (the text then keeps the
  -- state colour).
  MPLUS_TIME_PACE_ONTIME_BG = { 0.1, 0.5, 0.2, 0.5 },
  MPLUS_TIME_PACE_TIGHT_BG = { 0.72, 0.5, 0.04, 0.5 },
  MPLUS_TIME_PACE_LATE_BG = { 0.72, 0.1, 0.1, 0.5 },

  -- Restrained danger states for the shared close control. Only hover and
  -- press expose red; the default state uses the quiet secondary surface.
  SURFACE_CLOSE_DANGER_HOVER = { 0.22, 0.045, 0.06, 0.96 },
  BORDER_CLOSE_DANGER_HOVER = { 1, 0.32, 0.36, 0.86 },
  SURFACE_CLOSE_DANGER_PRESSED = { 0.12, 0.02, 0.03, 0.98 },
  BORDER_CLOSE_DANGER_PRESSED = { 0.92, 0.22, 0.28, 0.92 },
  TEXT_CLOSE_DANGER_PRESSED = { 1, 0.62, 0.66, 1 },
}

UICommon.Theme = {
  spacing = {
    xs = 4,
    sm = 8,
    md = 12,
    lg = 16,
  },
  typography = {
    title = "GameFontNormalLarge",
    body = "GameFontNormalSmall",
    data = "GameFontHighlightSmall",
  },
  color = {
    surface = {
      main = UICommon.Colors.SURFACE_MAIN_FRAME,
      title = UICommon.Colors.SURFACE_TITLE_BAR,
      raised = UICommon.Colors.BG_SECONDARY,
      run = UICommon.Colors.SURFACE_RUN_ZONE,
      notice = UICommon.Colors.SURFACE_NOTICE,
    },
    text = {
      primary = UICommon.Colors.TEXT_HEADING,
      secondary = UICommon.Colors.TEXT_SECTION,
      supporting = UICommon.Colors.TEXT_SUPPORTING,
    },
    accent = UICommon.Colors.ACCENT_BLUE,
  },
}

-- Selectable UI designs. "classic" is the palette above; every other design
-- is an overlay on top of it, filled in by ui/isiLive_ui_design.lua:
--   ThemeOverrides[design]        color-token overrides ({ TOKEN = { r, g, b[, a] } })
--   DesignBackdropPresets[design] field patches for BACKDROP_PRESETS entries
--   DesignDecorators[design]      per-preset functions(frame, active) that add or
--                                 hide design-only regions on a backdrop surface
--   DesignAvailabilityBorders[design]  action-button border per availability
--                                 state ({ leader = token, ... }), replacing the
--                                 classic state colors for the listed states
-- BASE_DESIGN is the palette defined in this file and the state every frame
-- is built in at file load; DEFAULT_DESIGN is what a fresh install and an
-- unknown stored value get (user decision 2026-11-03: Modern).
UICommon.BASE_DESIGN = "classic"
---@alias IsiLiveDesign "classic"|"modern"
---@alias IsiLiveColor number[] { r, g, b[, a] } in 0..1

---@class IsiLiveDesignComponent
---@field Update? fun(row: table, data: table|nil, activeGrade: integer|nil)
---@field Apply? fun(row: table, color: IsiLiveColor|nil)
---@field Release fun(row: table)

---@class IsiLiveButtonShape
---@field Paint fun(button: table, color: IsiLiveColor): boolean
---@field Release fun(button: table)

UICommon.DEFAULT_DESIGN = "modern"
UICommon.DESIGNS = { "classic", "modern" }
UICommon.ThemeOverrides = {
  modern = {},
}
UICommon.DesignBackdropPresets = {}
UICommon.DesignDecorators = {}
UICommon.DesignAvailabilityBorders = {}
-- Action-button roles a design draws with another role's style ({ primary = "secondary" }).
UICommon.DesignButtonRoles = {}
-- Design-owned component variants ({ [componentName] = { Update, Release } }).
-- A module asks GetDesignComponent for its variant on every update and falls
-- back to its own classic rendering when the active design has none.
UICommon.DesignComponents = {}
-- Text roles a design may recolor ({ [role] = token }). Classic has none:
-- a registered text keeps whatever color its font object or module gave it.
UICommon.DesignTextRoles = {}
-- Button surface shape of a design ({ Paint(button, color), Release(button) }).
-- With a shape the button's backdrop stays transparent and the shape draws
-- the state color (default / hover / pressed / locked).
UICommon.DesignButtonShapes = {}

-- Classic values of every token, captured once at file load. Many modules
-- cache `UICommon.Colors` or one of its inner arrays at their own file load,
-- so ApplyDesign never replaces a table: it writes values into the existing
-- arrays and restores them from this snapshot.
local classicColorSnapshot = {}
for token, color in pairs(UICommon.Colors) do
  if type(color) == "table" then
    local copy = {}
    for index = 1, #color do
      copy[index] = color[index]
    end
    classicColorSnapshot[token] = copy
  end
end

local activeDesign = UICommon.BASE_DESIGN
-- Tokens the active design has overridden; only these are restored on the next
-- switch, so runtime-owned values such as the BG_PRIMARY alpha (ApplyBgAlpha)
-- stay untouched when classic is applied again.
local overriddenTokens = {}

-- Returns the design name when it is a known design, otherwise nil.
---@param name any
---@return IsiLiveDesign|nil
function UICommon.NormalizeDesign(name)
  for _, design in ipairs(UICommon.DESIGNS) do
    if name == design then
      return design
    end
  end
  return nil
end

---@return IsiLiveDesign
function UICommon.GetActiveDesign()
  return activeDesign
end

---@param componentName string e.g. "MPLUS_TIMER", "READY_CHECK_ROW"
---@return IsiLiveDesignComponent|nil
function UICommon.GetDesignComponent(componentName)
  local components = UICommon.DesignComponents[activeDesign]
  local component = type(components) == "table" and components[componentName] or nil
  return type(component) == "table" and component or nil
end

local function WriteColorInPlace(target, source)
  local changed = false
  for index = 1, #source do
    if target[index] ~= source[index] then
      target[index] = source[index]
      changed = true
    end
  end
  for index = #source + 1, #target do
    target[index] = nil
    changed = true
  end
  return changed
end

-- Applies a design to UICommon.Colors in place and repaints every surface
-- that was painted before (UICommon.RepaintDesign). Unknown names fall back
-- to DEFAULT_DESIGN. Idempotent. Returns the applied design name and whether any
-- color value or painted surface changed (callers repaint only then).
---@param name any stored design name; unknown values resolve to DEFAULT_DESIGN
---@return IsiLiveDesign design
---@return boolean changed
function UICommon.ApplyDesign(name)
  local design = UICommon.NormalizeDesign(name) or UICommon.DEFAULT_DESIGN
  if design == activeDesign then
    return design, false
  end
  local colors = UICommon.Colors
  local changed = false

  for token in pairs(overriddenTokens) do
    local classic = classicColorSnapshot[token]
    if classic and type(colors[token]) == "table" then
      changed = WriteColorInPlace(colors[token], classic) or changed
    end
  end
  overriddenTokens = {}

  local overrides = UICommon.ThemeOverrides[design]
  if type(overrides) == "table" then
    for token, value in pairs(overrides) do
      if type(value) == "table" and type(colors[token]) == "table" and classicColorSnapshot[token] then
        changed = WriteColorInPlace(colors[token], value) or changed
        overriddenTokens[token] = true
      end
    end
  end

  activeDesign = design
  local repainted = UICommon.RepaintDesign()
  return design, changed or repainted > 0
end

local function ResolveActiveLocale(localeTag)
  if type(localeTag) == "string" and localeTag ~= "" then
    return localeTag
  end

  local db = rawget(_G, "IsiLiveDB")
  if type(db) == "table" and type(db.locale) == "string" and db.locale ~= "" then
    return db.locale
  end

  local getLocale = rawget(_G, "GetLocale")
  if type(getLocale) == "function" then
    local ok, locale = pcall(getLocale)
    if ok and type(locale) == "string" and locale ~= "" then
      return locale
    end
  end

  return "enUS"
end

-- Shared addon-locale resolution: explicit tag, then the stored addon locale,
-- then the client locale, and finally enUS. Exported so UI modules consume the
-- one chain instead of re-implementing it; internal callers keep the local
-- upvalue.
UICommon.ResolveActiveLocale = ResolveActiveLocale

function UICommon.GetLocalizedText(key, fallback)
  if type(key) ~= "string" or key == "" then
    return fallback or ""
  end

  local textTables = addonTable.Texts
      and type(addonTable.Texts.GetLocaleTables) == "function"
      and addonTable.Texts.GetLocaleTables()
    or nil
  local labels = type(textTables) == "table" and (textTables[ResolveActiveLocale()] or textTables.enUS) or nil
  if type(labels) == "table" then
    local value = labels[key]
    if type(value) == "string" and value ~= "" then
      return value
    end
  end

  return fallback or ""
end

-- Supported languages that write decimals with a comma. Follows the addon
-- language like every other visible string, not the client locale.
local DECIMAL_COMMA_LOCALES = {
  deDE = true,
  frFR = true,
  ruRU = true,
  trTR = true,
}

function UICommon.GetDecimalSeparator(localeTag)
  return DECIMAL_COMMA_LOCALES[ResolveActiveLocale(localeTag)] and "," or "."
end

-- Formats a plain number with a fixed number of decimals and the decimal
-- separator of the addon language. Returns nil when the value cannot be
-- formatted (non-number or masked value).
function UICommon.FormatDecimal(value, decimals, localeTag)
  local places = math.max(0, math.floor(tonumber(decimals) or 0))
  local ok, text = pcall(string.format, "%." .. places .. "f", value)
  if not ok or type(text) ~= "string" then
    return nil
  end
  if UICommon.GetDecimalSeparator(localeTag) == "," then
    text = text:gsub("%.", ",")
  end
  return text
end

function UICommon.GetLocaleFontPath(localeTag)
  return UICommon.LOCALE_FONT_OVERRIDES[ResolveActiveLocale(localeTag)]
end

-- Every FontString that has been through ApplyLocaleFont, whether a font was
-- actually applied or not. Weak keys: a row that goes away must not be kept
-- alive by this table.
--
-- Tracking has to happen even when nothing is applied. The default selection
-- resolves to no path, so a string first seen under the default would never be
-- recorded -- and switching away from the default would then reach nothing.
local trackedFontStrings = setmetatable({}, { __mode = "k" })

local function TrackFontString(fontString)
  if
    type(fontString) == "table"
    and type(fontString.GetFont) == "function"
    and type(fontString.SetFont) == "function"
  then
    trackedFontStrings[fontString] = true
  end
end

local function ApplyFontPath(fontString, fontPath)
  if
    type(fontString) ~= "table"
    or type(fontString.GetFont) ~= "function"
    or type(fontString.SetFont) ~= "function"
  then
    return false
  end

  if type(fontPath) ~= "string" or fontPath == "" then
    return false
  end

  local currentPath, fontSize, fontFlags = fontString:GetFont()
  if type(fontSize) ~= "number" then
    return false
  end

  -- Compared against the string's actual font, not a cached decision, so a
  -- font another caller set in between is still corrected. SetFont is the
  -- expensive part of a roster text update and usually a no-op repaint.
  if currentPath ~= fontPath then
    fontString:SetFont(fontPath, fontSize, fontFlags)
  end
  return true
end

local function CaptureReadableFontBaseline(fontString)
  if
    type(fontString) ~= "table"
    or type(fontString.GetFont) ~= "function"
    or type(fontString.SetFont) ~= "function"
  then
    return nil
  end

  if type(fontString._isiLiveReadableFontBaseline) == "table" then
    return fontString._isiLiveReadableFontBaseline
  end

  local fontPath, fontSize, fontFlags = fontString:GetFont()
  if type(fontPath) ~= "string" or type(fontSize) ~= "number" then
    return nil
  end

  fontString._isiLiveReadableFontBaseline = {
    path = fontPath,
    size = fontSize,
    flags = fontFlags,
  }
  return fontString._isiLiveReadableFontBaseline
end

-- Applies the font this string should carry: the locale override where the
-- client locale needs one, otherwise the user's pick. Kept under its original
-- name so the ~20 existing call sites pick up the user font without change.
--
-- GetPreferredFontPath lives in ui/isiLive_ui_fonts.lua. Harness setups that
-- load this module alone fall back to the locale override, which is exactly
-- the pre-font-selection behaviour.
function UICommon.ApplyLocaleFont(fontString, localeTag)
  TrackFontString(fontString)
  local resolve = UICommon.GetPreferredFontPath
  local fontPath = type(resolve) == "function" and resolve(localeTag) or UICommon.GetLocaleFontPath(localeTag)
  return ApplyFontPath(fontString, fontPath)
end

-- Re-applies the current font decision to every tracked FontString.
--
-- Needed because the ApplyLocaleFont call sites sit in the *creation* of rows,
-- headers and labels, not in their update path: roster rows are pooled and
-- reused, so a re-render alone leaves their font untouched. Text-carrying
-- strings go back through the readable path so the Cyrillic veto still wins.
function UICommon.RefreshTrackedFonts()
  local refreshed = 0
  for fontString in pairs(trackedFontStrings) do
    local text = type(fontString.GetText) == "function" and fontString:GetText() or nil
    if type(text) == "string" and text ~= "" and type(UICommon.ApplyReadableFontForText) == "function" then
      UICommon.ApplyReadableFontForText(fontString, text)
    else
      UICommon.ApplyLocaleFont(fontString)
    end
    refreshed = refreshed + 1
  end
  return refreshed
end

function UICommon.TextNeedsCyrillicFont(text)
  if type(text) ~= "string" or text == "" then
    return false
  end

  return text:find("[\208-\211][\128-\191]") ~= nil
end

function UICommon.ApplyReadableFontForText(fontString, text, localeTag)
  local baseline = CaptureReadableFontBaseline(fontString)
  if UICommon.TextNeedsCyrillicFont(text) then
    -- A Cyrillic-capable user pick (ui/isiLive_ui_fonts.lua) renders the text
    -- itself; only a Latin-only pick or the template font is vetoed.
    local capable = type(UICommon.GetCyrillicCapableUserFontPath) == "function"
      and UICommon.GetCyrillicCapableUserFontPath()
    return ApplyFontPath(fontString, capable or UICommon.CYRILLIC_FONT_PATH)
  end

  if UICommon.ApplyLocaleFont(fontString, localeTag) then
    return true
  end

  if baseline then
    return ApplyFontPath(fontString, baseline.path)
  end

  return false
end

function UICommon.SetReadableText(fontString, text, localeTag)
  if type(fontString) ~= "table" or type(fontString.SetText) ~= "function" then
    return false
  end

  local value = tostring(text or "")
  UICommon.ApplyReadableFontForText(fontString, value, localeTag)
  -- Roster renders re-set ~45 unchanged texts; skip the ones the string
  -- already shows. Compared against GetText, so text set elsewhere in between
  -- is still overwritten.
  if type(fontString.GetText) == "function" and fontString:GetText() == value then
    return true
  end
  fontString:SetText(value)
  return true
end

-- Re-exported from the shared validator so UI callers keep a single import.
UICommon.IsSecretValue = addonTable.Validators.IsSecretValue

function UICommon.MeasureFontStringWidthSafe(fontString)
  if type(fontString) ~= "table" or type(fontString.GetStringWidth) ~= "function" then
    return nil
  end

  local ok, width = pcall(fontString.GetStringWidth, fontString)
  if not ok or UICommon.IsSecretValue(width) or width == nil then
    return nil
  end

  local numberOk, numericWidth = pcall(tonumber, width)
  if not numberOk or UICommon.IsSecretValue(numericWidth) or numericWidth == nil then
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

function UICommon.GetBackgroundAlpha()
  local db = rawget(_G, "IsiLiveDB")
  if type(db) == "table" and type(db.bgAlpha) == "number" then
    return db.bgAlpha
  end
  return UICommon.DEFAULT_BG_ALPHA
end

local backgroundAlphaSurfaces = setmetatable({}, { __mode = "k" })

local function PaintBackgroundAlphaSurface(target, surface, alpha)
  local method = type(target) == "table" and target[surface.methodName] or nil
  local color = surface.color
  if type(method) ~= "function" or type(color) ~= "table" then
    return
  end

  method(target, color[1], color[2], color[3], alpha * surface.alphaFactor)
end

---@param target table region or frame
---@param methodName string "SetBackdropColor", "SetColorTexture" or "SetVertexColor"
---@param color IsiLiveColor
---@param alphaFactor number multiplied with the background opacity
---@return boolean registered
function UICommon.RegisterBackgroundAlphaSurface(target, methodName, color, alphaFactor)
  if
    type(target) ~= "table"
    or type(target[methodName]) ~= "function"
    or type(color) ~= "table"
    or type(alphaFactor) ~= "number"
  then
    return false
  end

  local surface = {
    methodName = methodName,
    color = color,
    alphaFactor = alphaFactor,
  }
  backgroundAlphaSurfaces[target] = surface
  PaintBackgroundAlphaSurface(target, surface, UICommon.GetBackgroundAlpha())
  return true
end

-- Apply the configured background alpha to the BG_PRIMARY palette and to the
-- main / panel / settings frames in one place. Used by the ADDON_LOADED
-- restore path as well as the live settings slider and the reset-defaults
-- action — keeping the palette mutation and the frame paints in sync.
function UICommon.ApplyBgAlpha(frames, alpha)
  if type(alpha) ~= "number" then
    return
  end

  if type(UICommon.Colors) == "table" and type(UICommon.Colors.BG_PRIMARY) == "table" then
    UICommon.Colors.BG_PRIMARY[4] = alpha
  end

  frames = type(frames) == "table" and frames or {}

  -- A design that draws its own rounded fill (rule 233) keeps the backdrop
  -- transparent; the opacity reaches that fill through the surface registry.
  local function PaintsBackdrop(frame)
    return frame and type(frame.SetBackdropColor) == "function" and frame._isiLiveRoundedFill ~= true
  end

  local mainFrame = frames.mainFrame
  if PaintsBackdrop(mainFrame) then
    local surface = UICommon.Colors.SURFACE_MAIN_FRAME
    mainFrame:SetBackdropColor(surface[1], surface[2], surface[3], alpha)
  end

  -- The config window (rule 237) carries the main-frame surface.
  local settingsWindow = frames.settingsWindow
  if PaintsBackdrop(settingsWindow) then
    local surface = UICommon.Colors.SURFACE_MAIN_FRAME
    settingsWindow:SetBackdropColor(surface[1], surface[2], surface[3], alpha)
  end

  local bg = UICommon.Colors and UICommon.Colors.BG_PRIMARY or { 0.08, 0.08, 0.12, alpha }

  local panelFrame = frames.panelFrame
  if PaintsBackdrop(panelFrame) then
    panelFrame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4])
  end

  local settingsCanvas = frames.settingsCanvas
  if PaintsBackdrop(settingsCanvas) then
    settingsCanvas:SetBackdropColor(bg[1], bg[2], bg[3], bg[4])
  end

  for target, surface in pairs(backgroundAlphaSurfaces) do
    PaintBackgroundAlphaSurface(target, surface, alpha)
  end
end

UICommon.CONFIG_CANVAS_ALPHA = 0.85

local BACKDROP_PANEL = {
  bgFile = "Interface\\Buttons\\WHITE8X8",
  edgeFile = "Interface\\Buttons\\WHITE8X8",
  edgeSize = 1,
  insets = { left = 1, right = 1, top = 1, bottom = 1 },
}

local BACKDROP_FLAT_BUTTON = {
  bgFile = "Interface\\Buttons\\WHITE8X8",
  edgeFile = "Interface\\Buttons\\WHITE8X8",
  edgeSize = 1,
  insets = { left = 0, right = 0, top = 0, bottom = 0 },
}

local BACKDROP_BG_ONLY = {
  bgFile = "Interface\\Buttons\\WHITE8X8",
}

UICommon.BACKDROP_PRESETS = {
  PRIMARY = {
    backdrop = BACKDROP_PANEL,
    bgColor = function()
      local bg = UICommon.Colors.BG_PRIMARY
      return bg[1], bg[2], bg[3], UICommon.GetBackgroundAlpha()
    end,
    borderColor = UICommon.Colors.BORDER_ACTION_SECONDARY,
  },
  MAIN_FRAME = {
    backdrop = BACKDROP_PANEL,
    bgColor = function()
      local surface = UICommon.Colors.SURFACE_MAIN_FRAME
      return surface[1], surface[2], surface[3], UICommon.GetBackgroundAlpha()
    end,
    borderColor = UICommon.Colors.BORDER_TITLE_BAR,
  },
  NOTICE = {
    backdrop = BACKDROP_PANEL,
    bgColor = UICommon.Colors.SURFACE_NOTICE,
    borderColor = UICommon.Colors.BORDER_NOTICE,
  },
  CARD_STACK = {
    backdrop = BACKDROP_PANEL,
    bgColor = UICommon.Colors.SURFACE_CARD_STACK,
    borderColor = UICommon.Colors.BORDER_NOTICE,
  },
  TOOLTIP = {
    backdrop = BACKDROP_PANEL,
    bgColor = UICommon.Colors.SURFACE_NOTICE,
    borderColor = UICommon.Colors.BORDER_NOTICE,
  },
  CLOSE_BUTTON = {
    backdrop = BACKDROP_PANEL,
    bgColor = UICommon.Colors.SURFACE_ACTION_SECONDARY,
    borderColor = UICommon.Colors.BORDER_ACTION_SECONDARY,
  },
  FLAT_BUTTON = {
    backdrop = BACKDROP_FLAT_BUTTON,
    bgColor = UICommon.Colors.BG_SECONDARY,
    borderColor = UICommon.Colors.BORDER_ACTION_SECONDARY,
  },
  TITLE_BUTTON = {
    backdrop = BACKDROP_FLAT_BUTTON,
    bgColor = UICommon.Colors.SURFACE_ACTION_SECONDARY,
    borderColor = UICommon.Colors.BORDER_ACTION_SECONDARY,
  },
  BUTTON_BG = {
    backdrop = BACKDROP_BG_ONLY,
    bgColor = UICommon.Colors.BG_SECONDARY,
  },
  -- Config window body (rule 237): a fixed-opacity fill under the settings,
  -- so they stay readable at any background opacity of the window itself.
  CONFIG_CANVAS = {
    backdrop = BACKDROP_BG_ONLY,
    bgColor = function()
      local surface = UICommon.Colors.SURFACE_MAIN_FRAME
      return surface[1], surface[2], surface[3], UICommon.CONFIG_CANVAS_ALPHA
    end,
  },
  CD_BOX = {
    backdrop = BACKDROP_FLAT_BUTTON,
    bgColor = UICommon.Colors.SURFACE_RUN_ZONE,
    backgroundAlphaFactor = UICommon.STRUCTURAL_TINT_ALPHA_FACTOR,
    borderColor = UICommon.Colors.BORDER_RUN_ZONE,
  },
  MPLUS_BOX = {
    backdrop = BACKDROP_FLAT_BUTTON,
    bgColor = UICommon.Colors.SURFACE_RUN_ZONE,
    backgroundAlphaFactor = UICommon.STRUCTURAL_TINT_ALPHA_FACTOR,
    borderColor = UICommon.Colors.BORDER_RUN_ZONE,
  },
}

-- Surfaces painted through ApplyBackdrop / PaintToken, kept weakly so a design
-- switch can repaint frames that were built before SavedVariables existed.
local designSurfaces = setmetatable({}, { __mode = "k" })
local tokenPaints = setmetatable({}, { __mode = "k" })
local actionButtons = setmetatable({}, { __mode = "k" })
local plainSurfaces = setmetatable({}, { __mode = "k" })
local roleTexts = setmetatable({}, { __mode = "k" })

-- The classic preset with the active design's field patch on top.
local function ResolveBackdropPreset(presetName)
  local base = UICommon.BACKDROP_PRESETS[presetName]
  local designPatches = UICommon.DesignBackdropPresets[activeDesign]
  local patch = type(designPatches) == "table" and designPatches[presetName] or nil
  if not base or type(patch) ~= "table" then
    return base
  end
  local merged = {}
  for key, value in pairs(base) do
    merged[key] = value
  end
  for key, value in pairs(patch) do
    merged[key] = value
  end
  return merged
end

-- Shows the active design's decoration for this preset and hides the
-- decorations every other design may have added earlier.
local function DecorateSurface(frame, presetName)
  for design, decorators in pairs(UICommon.DesignDecorators) do
    local decorate = type(decorators) == "table" and decorators[presetName] or nil
    if type(decorate) == "function" then
      decorate(frame, design == activeDesign)
    end
  end
end

-- Paints a registered text with the active design's token for its role, or
-- restores the color it had before a design recolored it.
local function PaintRoleText(fontString, entry)
  local roles = UICommon.DesignTextRoles[activeDesign]
  local token = type(roles) == "table" and roles[entry.role] or nil
  local color = token and UICommon.Colors[token] or nil
  if type(color) == "table" then
    if not entry.original and type(fontString.GetTextColor) == "function" then
      entry.original = { fontString:GetTextColor() }
    end
    fontString:SetTextColor(color[1], color[2], color[3], color[4] or 1)
    return true
  end
  if entry.original then
    local original = entry.original
    fontString:SetTextColor(original[1], original[2], original[3], original[4])
    entry.original = nil
    return true
  end
  return false
end

-- Registers a font string under a text role (e.g. "RUN_VALUE"), so a design
-- can recolor it now and on every later design switch.
---@param fontString table
---@param role string e.g. "RUN_VALUE"
---@return boolean registered
function UICommon.RegisterDesignText(fontString, role)
  if type(fontString) ~= "table" or type(fontString.SetTextColor) ~= "function" or type(role) ~= "string" then
    return false
  end
  local entry = roleTexts[fontString] or {}
  entry.role = role
  roleTexts[fontString] = entry
  PaintRoleText(fontString, entry)
  return true
end

-- Registers a frame without a backdrop preset (e.g. a portal tile) under a
-- surface name, so designs can decorate it and a switch repaints it.
---@param frame table
---@param surfaceName string e.g. "PORTAL_TILE", "FORCES_BAR", "RUN_ICONS"
---@return boolean registered
function UICommon.RegisterDesignSurface(frame, surfaceName)
  if type(frame) ~= "table" or type(surfaceName) ~= "string" then
    return false
  end
  plainSurfaces[frame] = surfaceName
  DecorateSurface(frame, surfaceName)
  return true
end

---@param frame table BackdropTemplate frame
---@param presetName string key of UICommon.BACKDROP_PRESETS
---@return boolean applied
function UICommon.ApplyBackdrop(frame, presetName)
  if type(frame) ~= "table" or type(frame.SetBackdrop) ~= "function" then
    return false
  end
  local preset = ResolveBackdropPreset(presetName)
  if not preset then
    return false
  end
  designSurfaces[frame] = presetName
  frame:SetBackdrop(preset.backdrop)
  if preset.bgColor and preset.backgroundAlphaFactor then
    UICommon.RegisterBackgroundAlphaSurface(frame, "SetBackdropColor", preset.bgColor, preset.backgroundAlphaFactor)
  elseif preset.bgColor and type(frame.SetBackdropColor) == "function" then
    if type(preset.bgColor) == "function" then
      frame:SetBackdropColor(preset.bgColor())
    else
      local c = preset.bgColor
      frame:SetBackdropColor(c[1], c[2], c[3], c[4])
    end
  end
  if preset.borderColor and type(frame.SetBackdropBorderColor) == "function" then
    local bc = preset.borderColor
    frame:SetBackdropBorderColor(bc[1], bc[2], bc[3], bc[4])
  end
  DecorateSurface(frame, presetName)
  return true
end

--- Drops a frame from the design-switch repaint, e.g. a Blizzard frame that
--- isiLive styled only for a while and has handed back.
---@param frame table
function UICommon.UnregisterDesignSurface(frame)
  if type(frame) ~= "table" then
    return
  end
  designSurfaces[frame] = nil
  plainSurfaces[frame] = nil
end

-- Paints a region with a color token and remembers it, so a design switch
-- repaints regions whose color is set once at build time. `alpha` replaces
-- the token's alpha (or the implicit 1 of an RGB token) when given.
local function PaintTokenRegion(region, paint)
  local method = region[paint.methodName]
  local color = UICommon.Colors[paint.token]
  if type(method) ~= "function" or type(color) ~= "table" then
    return false
  end
  method(region, color[1], color[2], color[3], paint.alpha or color[4] or 1)
  return true
end

---@param region table
---@param methodName string e.g. "SetTextColor", "SetColorTexture"
---@param token string key of UICommon.Colors
---@param alpha? number replaces the token alpha
---@return boolean painted
function UICommon.PaintToken(region, methodName, token, alpha)
  if type(region) ~= "table" or type(methodName) ~= "string" or type(UICommon.Colors[token]) ~= "table" then
    return false
  end
  local paint = { methodName = methodName, token = token, alpha = tonumber(alpha) }
  tokenPaints[region] = paint
  return PaintTokenRegion(region, paint)
end

-- Re-applies backdrops, token paints and action-button visuals with the
-- active design. Returns how many surfaces were repainted.
---@return integer repainted number of surfaces repainted
function UICommon.RepaintDesign()
  local count = 0
  for frame, presetName in pairs(designSurfaces) do
    if UICommon.ApplyBackdrop(frame, presetName) then
      count = count + 1
    end
  end
  for frame, surfaceName in pairs(plainSurfaces) do
    DecorateSurface(frame, surfaceName)
    count = count + 1
  end
  for fontString, entry in pairs(roleTexts) do
    if PaintRoleText(fontString, entry) then
      count = count + 1
    end
  end
  for region, paint in pairs(tokenPaints) do
    if PaintTokenRegion(region, paint) then
      count = count + 1
    end
  end
  for button in pairs(actionButtons) do
    if UICommon.ApplyActionButtonVisual(button, button._isiLiveSemanticRole, "default") then
      count = count + 1
    end
  end
  if type(UICommon.RepaintCloseButtons) == "function" then
    count = count + UICommon.RepaintCloseButtons()
  end
  return count
end

local ACTION_BUTTON_STYLE_BY_ROLE = {
  primary = {
    defaultBg = UICommon.Colors.SURFACE_ACTION_PRIMARY,
    hoverBg = UICommon.Colors.SURFACE_ACTION_PRIMARY_HOVER,
    pressedBg = UICommon.Colors.SURFACE_ACTION_PRIMARY_PRESSED,
    border = UICommon.Colors.BORDER_ACTION_PRIMARY,
    text = UICommon.Colors.TEXT_HEADING,
  },
  secondary = {
    defaultBg = UICommon.Colors.SURFACE_ACTION_SECONDARY,
    hoverBg = UICommon.Colors.SURFACE_ACTION_SECONDARY_HOVER,
    pressedBg = UICommon.Colors.SURFACE_ACTION_SECONDARY_PRESSED,
    border = UICommon.Colors.BORDER_ACTION_SECONDARY,
    text = UICommon.Colors.TEXT_NORMAL,
  },
  title = {
    defaultBg = UICommon.Colors.SURFACE_ACTION_SECONDARY,
    hoverBg = UICommon.Colors.SURFACE_ACTION_SECONDARY_HOVER,
    pressedBg = UICommon.Colors.SURFACE_ACTION_SECONDARY_PRESSED,
    border = UICommon.Colors.BORDER_TITLE_BAR,
    text = UICommon.Colors.TEXT_SECTION,
  },
}

local function ApplyColorTuple(target, methodName, color)
  local method = type(target) == "table" and target[methodName] or nil
  if type(method) ~= "function" or type(color) ~= "table" then
    return
  end
  method(target, color[1], color[2], color[3], color[4] or 1)
end

-- Paints a button's state background: through the active design's button
-- shape when it has one, otherwise on the backdrop as before.
local function PaintButtonSurface(button, color)
  local shape = UICommon.DesignButtonShapes[activeDesign]
  if type(shape) == "table" and type(shape.Paint) == "function" and shape.Paint(button, color) then
    ApplyColorTuple(button, "SetBackdropColor", UICommon.Colors.TRANSPARENT)
    button._isiLiveButtonShape = shape
    return
  end
  local previous = button._isiLiveButtonShape
  if type(previous) == "table" and type(previous.Release) == "function" then
    previous.Release(button)
    button._isiLiveButtonShape = nil
  end
  ApplyColorTuple(button, "SetBackdropColor", color)
end

local function CallMethod(target, methodName, ...)
  local method = type(target) == "table" and target[methodName] or nil
  if type(method) == "function" then
    return method(target, ...)
  end
  return nil
end

-- Client textures behind the semantic state icons. Only textures that other
-- maintained addons already load are used here, so every path is known to
-- exist in the client. Item icons carry the usual 0.08 icon-border crop.
local ICON_CROP = { 0.08, 0.92, 0.08, 0.92 }
UICommon.StateIcons = {
  lock = { path = "Interface\\PetBattles\\PetBattle-LockIcon" },
  cooldown = { path = "Interface\\Icons\\INV_Relics_Hourglass_02", texCoord = ICON_CROP },
  warning = { path = "Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew" },
  unavailable = { path = "Interface\\RAIDFRAME\\ReadyCheck-NotReady" },
  info = { path = "Interface\\common\\help-i" },
  action = { path = "Interface\\Buttons\\UI-SpellbookIcon-NextPage-Up" },
  death = {
    path = "Interface\\WorldStateFrame\\SkullBones",
    texCoord = { 0.046875, 0.453125, 0.046875, 0.46875 },
  },
  settings = { path = "Interface\\WorldMap\\GEAR_64GREY" },
  refresh = { path = "Interface\\Buttons\\UI-RefreshButton" },
}

-- Puts a named state icon onto a texture; `nil` clears and hides it.
function UICommon.ApplyStateIcon(texture, iconKey)
  if type(texture) ~= "table" then
    return false
  end
  local icon = iconKey and UICommon.StateIcons[iconKey] or nil
  if not icon then
    if type(texture.SetTexture) == "function" then
      texture:SetTexture(nil)
    end
    if type(texture.Hide) == "function" then
      texture:Hide()
    end
    texture._isiLiveStateIcon = nil
    return false
  end
  if type(texture.SetTexture) == "function" then
    texture:SetTexture(icon.path)
  end
  if type(texture.SetTexCoord) == "function" then
    local coords = icon.texCoord or { 0, 1, 0, 1 }
    texture:SetTexCoord(coords[1], coords[2], coords[3], coords[4])
  end
  if type(texture.Show) == "function" then
    texture:Show()
  end
  texture._isiLiveStateIcon = iconKey
  return true
end

-- `false` marks a valid state without an icon: leader-only buttons are just
-- dimmed and not clickable, a lock in front of the label adds nothing.
local ACTION_ICON_SIZE = 12
local ACTION_ICON_LEFT = 5
local ACTION_ICON_GAP = 2

local AVAILABILITY_ICON_KEYS = {
  cooldown = "cooldown",
  combat = "warning",
  leader = false,
  unavailable = "unavailable",
}

local ACTION_AVAILABILITY_COLORS = {
  cooldown = UICommon.Colors.MUTED_GOLD_PCT_TEXT,
  combat = UICommon.Colors.ORANGE_WARNING_LABEL,
  leader = UICommon.Colors.TEXT_SUPPORTING,
  unavailable = UICommon.Colors.TEXT_DIM,
}

---@param button table
---@param role? "primary"|"secondary"|"title"
---@param state? "default"|"hover"|"pressed"
---@return boolean applied
function UICommon.ApplyActionButtonVisual(button, role, state)
  if type(button) ~= "table" then
    return false
  end
  local resolvedRole = ACTION_BUTTON_STYLE_BY_ROLE[role] and role or "secondary"
  -- A design may draw one role like another (rule 233); the semantic role on
  -- the button stays, so switching back restores the role's own look.
  local designRoles = UICommon.DesignButtonRoles[activeDesign]
  local styleRole = type(designRoles) == "table" and designRoles[resolvedRole] or resolvedRole
  local style = ACTION_BUTTON_STYLE_BY_ROLE[styleRole] or ACTION_BUTTON_STYLE_BY_ROLE[resolvedRole]
  local resolvedState = state == "hover" and "hover" or (state == "pressed" and "pressed" or "default")
  local background = resolvedState == "hover" and style.hoverBg
    or (resolvedState == "pressed" and style.pressedBg or style.defaultBg)
  local availability = button._isiLiveAvailability or "available"
  if availability ~= "available" then
    background = UICommon.Colors.SURFACE_ACTION_SECONDARY_PRESSED
  end

  -- A design may quiet the border of some availability states (a locked
  -- button must not outshine an available one).
  local designBorders = UICommon.DesignAvailabilityBorders[activeDesign]
  local border = type(designBorders) == "table" and designBorders[availability] or nil
  local labelColor = availability == "available" and style.text or UICommon.Colors.TEXT_SUPPORTING
  -- The selected option of a choice row stays recognisable in every design
  -- and while locked: a design may draw primary like secondary (Modern), so
  -- the role alone cannot carry "this one is active".
  if button._isiLiveSelected == true then
    border = UICommon.Colors.BORDER_ACTION_SELECTED
    labelColor = UICommon.Colors.GOLD_TARGET_TEXT
    if availability == "available" and resolvedState == "default" then
      background = style.hoverBg
    end
  end
  PaintButtonSurface(button, background)
  ApplyColorTuple(button, "SetBackdropBorderColor", border or ACTION_AVAILABILITY_COLORS[availability] or style.border)
  ApplyColorTuple(button._flatLabel, "SetTextColor", labelColor)
  button._isiLiveSemanticRole = resolvedRole
  button._isiLiveVisualState = resolvedState
  actionButtons[button] = true
  return true
end

-- Horizontal space a shown availability icon takes from the label (icon plus
-- its left margin and a gap); 0 while no icon is shown.
---@param button table
---@return number inset
function UICommon.GetActionButtonLabelInset(button)
  local icon = type(button) == "table" and button._availabilityIcon or nil
  if type(icon) == "table" and icon._isiLiveStateIcon ~= nil then
    return ACTION_ICON_LEFT + ACTION_ICON_SIZE + ACTION_ICON_GAP
  end
  return 0
end

function UICommon.CreateActionButton(parent, opts)
  opts = opts or {}
  local createFrame = rawget(_G, "CreateFrame")
  if type(createFrame) ~= "function" then
    return nil
  end

  local button = createFrame("Button", opts.name, parent, opts.template or "BackdropTemplate")
  button:SetSize(tonumber(opts.width) or 120, tonumber(opts.height) or 24)
  UICommon.ApplyBackdrop(button, "FLAT_BUTTON")
  if type(button.EnableMouse) == "function" then
    button:EnableMouse(true)
  end
  if type(button.RegisterForClicks) == "function" then
    button:RegisterForClicks("LeftButtonUp")
  end

  if type(button.CreateFontString) == "function" then
    local label = button:CreateFontString(nil, "OVERLAY", opts.fontObject or UICommon.Theme.typography.body)
    if type(label.SetPoint) == "function" then
      label:SetPoint("CENTER", button, "CENTER", 0, 0)
    end
    button._flatLabel = label
  end
  if type(button.CreateTexture) == "function" then
    local icon = button:CreateTexture(nil, "OVERLAY")
    CallMethod(icon, "SetSize", ACTION_ICON_SIZE, ACTION_ICON_SIZE)
    CallMethod(icon, "SetPoint", "LEFT", button, "LEFT", ACTION_ICON_LEFT, 0)
    CallMethod(icon, "Hide")
    button._availabilityIcon = icon
  end

  local role = ACTION_BUTTON_STYLE_BY_ROLE[opts.role] and opts.role or "secondary"
  function button:SetAvailabilityState(nextState)
    self._isiLiveAvailability = AVAILABILITY_ICON_KEYS[nextState] ~= nil and nextState or "available"
    UICommon.ApplyStateIcon(self._availabilityIcon, AVAILABILITY_ICON_KEYS[self._isiLiveAvailability])
    -- A shown state icon owns the left edge: the label moves right by half the
    -- reserved space, so a long label such as "Keys teilen (14s)" no longer
    -- runs over the hourglass.
    local label = self._flatLabel
    if type(label) == "table" and type(label.ClearAllPoints) == "function" then
      label:ClearAllPoints()
      label:SetPoint("CENTER", self, "CENTER", UICommon.GetActionButtonLabelInset(self) / 2, 0)
    end
    if type(self.SetAlpha) == "function" then
      self:SetAlpha(self._isiLiveAvailability == "available" and 1 or 0.72)
    end
    UICommon.ApplyActionButtonVisual(self, role, "default")
  end

  function button:SetSemanticRole(nextRole)
    role = ACTION_BUTTON_STYLE_BY_ROLE[nextRole] and nextRole or "secondary"
    UICommon.ApplyActionButtonVisual(self, role, "default")
  end

  -- Marks the chosen option of a choice row (gold border and label).
  function button:SetSelected(selected)
    self._isiLiveSelected = selected == true
    UICommon.ApplyActionButtonVisual(self, role, "default")
  end

  if type(button.HookScript) == "function" then
    button:HookScript("OnEnter", function(self)
      UICommon.ApplyActionButtonVisual(self, role, "hover")
    end)
    button:HookScript("OnLeave", function(self)
      UICommon.ApplyActionButtonVisual(self, role, "default")
    end)
    button:HookScript("OnMouseDown", function(self)
      UICommon.ApplyActionButtonVisual(self, role, "pressed")
    end)
    button:HookScript("OnMouseUp", function(self)
      local isMouseOver = type(self.IsMouseOver) == "function" and self:IsMouseOver()
      UICommon.ApplyActionButtonVisual(self, role, isMouseOver and "hover" or "default")
    end)
  end

  UICommon.ApplyActionButtonVisual(button, role, "default")
  return button
end

-- Replaces the classic UICheckButtonTemplate art with the flat isiLive look:
-- a thin cool outline around a dark box, a filled accent square when checked
-- and a soft additive hover. Works on any CheckButton, so the template keeps
-- providing click handling, checked state and accessibility.
local function InsetRegion(region, anchor, inset)
  if type(region.ClearAllPoints) == "function" and type(region.SetPoint) == "function" then
    region:ClearAllPoints()
    region:SetPoint("TOPLEFT", anchor, "TOPLEFT", inset, -inset)
    region:SetPoint("BOTTOMRIGHT", anchor, "BOTTOMRIGHT", -inset, inset)
  end
end

-- Draw layers are set explicitly instead of trusting the template defaults:
-- outline BACKGROUND, box fill ARTWORK, check mark OVERLAY, so the mark can
-- never end up underneath the fill.
local function StyleCheckboxSlot(check, slot)
  local setter, getter = check["Set" .. slot.name], check["Get" .. slot.name]
  if type(setter) ~= "function" or type(getter) ~= "function" then
    return nil
  end
  setter(check, "Interface\\Buttons\\WHITE8X8")
  local texture = getter(check)
  if type(texture) ~= "table" then
    return nil
  end
  InsetRegion(texture, check, slot.inset)
  ApplyColorTuple(texture, "SetVertexColor", slot.color)
  if slot.layer and type(texture.SetDrawLayer) == "function" then
    texture:SetDrawLayer(slot.layer, 0)
  end
  if slot.blendMode and type(texture.SetBlendMode) == "function" then
    texture:SetBlendMode(slot.blendMode)
  end
  return texture
end

function UICommon.ApplyFlatCheckboxStyle(check)
  if type(check) ~= "table" then
    return false
  end
  local size = type(check.GetWidth) == "function" and tonumber(check:GetWidth()) or nil
  local large = (size or 24) >= 22
  local boxInset = large and 3 or 2
  local fillInset = boxInset + 1
  local markInset = boxInset + (large and 4 or 3)
  local colors = UICommon.Colors

  if not check._isiLiveFlatOutline and type(check.CreateTexture) == "function" then
    local outline = check:CreateTexture(nil, "BACKGROUND")
    InsetRegion(outline, check, boxInset)
    ApplyColorTuple(outline, "SetColorTexture", colors.BORDER_ACTION_PRIMARY)
    check._isiLiveFlatOutline = outline
  end

  local slots = {
    { name = "NormalTexture", inset = fillInset, color = colors.SURFACE_ACTION_SECONDARY_PRESSED, layer = "ARTWORK" },
    { name = "PushedTexture", inset = fillInset, color = colors.SURFACE_ACTION_PRIMARY_PRESSED, layer = "ARTWORK" },
    { name = "HighlightTexture", inset = fillInset, color = colors.HOVER_HIGHLIGHT, blendMode = "ADD" },
    { name = "CheckedTexture", inset = markInset, color = colors.ACCENT_BLUE, layer = "OVERLAY" },
    { name = "DisabledCheckedTexture", inset = markInset, color = colors.GRAY_INACTIVE, layer = "OVERLAY" },
  }
  for _, slot in ipairs(slots) do
    StyleCheckboxSlot(check, slot)
  end
  check._isiLiveFlatCheckbox = true
  return true
end

function UICommon.CreatePanelChrome(parent, opts)
  opts = opts or {}
  if type(parent) ~= "table" or type(parent.CreateTexture) ~= "function" then
    return nil
  end

  local height = tonumber(opts.height) or 27
  local titleBar = parent:CreateTexture(nil, "BACKGROUND")
  titleBar:SetPoint("TOPLEFT", parent, "TOPLEFT", 1, -1)
  titleBar:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -1, -1)
  titleBar:SetHeight(height)
  UICommon.RegisterBackgroundAlphaSurface(
    titleBar,
    "SetColorTexture",
    UICommon.Colors.SURFACE_TITLE_BAR,
    UICommon.STRUCTURAL_TINT_ALPHA_FACTOR
  )

  local separator = parent:CreateTexture(nil, "ARTWORK")
  separator:SetPoint("TOPLEFT", parent, "TOPLEFT", 1, -(height + 1))
  separator:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -1, -(height + 1))
  separator:SetHeight(1)
  UICommon.PaintToken(separator, "SetColorTexture", "BORDER_TITLE_BAR")

  -- Designs with a rounded window replace this square band (rule 233).
  parent._isiLiveTitleBar = titleBar
  parent._isiLiveTitleBarHeight = height + 1
  return {
    titleBar = titleBar,
    separator = separator,
    height = height,
  }
end

function UICommon.CreateNoticeChrome(parent)
  if type(parent) ~= "table" or type(parent.CreateTexture) ~= "function" then
    return nil
  end

  local accent = parent:CreateTexture(nil, "ARTWORK")
  accent:SetPoint("TOPLEFT", parent, "TOPLEFT", 1, -1)
  accent:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -1, -1)
  accent:SetHeight(2)
  ApplyColorTuple(accent, "SetColorTexture", UICommon.Colors.ACCENT_NOTICE_TOP)
  parent._isiLiveSurfaceRole = "notice"
  return accent
end

function UICommon.ApplyNoticeKind(parent, kind)
  if type(parent) ~= "table" or type(parent.CreateTexture) ~= "function" then
    return false
  end
  local kinds = {
    info = { icon = "info", color = UICommon.Colors.ACCENT_NOTICE_TOP },
    warning = { icon = "warning", color = UICommon.Colors.TEXT_ALERT_DANGER },
    action = { icon = "action", color = UICommon.Colors.SUCCESS_GREEN_BAR },
  }
  local style = kinds[kind]
  if not style then
    return false
  end
  local rail = parent._isiLiveNoticeKindRail
  if not rail then
    rail = parent:CreateTexture(nil, "ARTWORK")
    rail:SetPoint("TOPLEFT", parent, "TOPLEFT", 1, -5)
    rail:SetPoint("TOPRIGHT", parent, "TOPLEFT", 4, -5)
    rail:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 1, 5)
    rail:SetPoint("BOTTOMRIGHT", parent, "BOTTOMLEFT", 4, 5)
    parent._isiLiveNoticeKindRail = rail
  end
  ApplyColorTuple(rail, "SetColorTexture", style.color)
  -- The top hairline follows the kind as well, so rail and accent read as one frame.
  if parent._isiLiveNoticeAccent then
    ApplyColorTuple(parent._isiLiveNoticeAccent, "SetColorTexture", style.color)
  end
  parent._isiLiveNoticeKindColor = style.color
  local icon = parent._isiLiveNoticeKindIcon
  if not icon then
    icon = parent:CreateTexture(nil, "OVERLAY")
    CallMethod(icon, "SetSize", 16, 16)
    CallMethod(icon, "SetPoint", "TOPLEFT", parent, "TOPLEFT", 9, -7)
    parent._isiLiveNoticeKindIcon = icon
  end
  UICommon.ApplyStateIcon(icon, style.icon)
  local changed = parent._isiLiveNoticeKind ~= nil and parent._isiLiveNoticeKind ~= kind
  parent._isiLiveNoticeKind = kind
  return true, changed
end

-- Motion tokens, reduced-motion handling and decorative alpha transitions
-- live in ui/isiLive_ui_motion.lua (loaded before this file). Installed here
-- so the UICommon motion surface exists at the same point as before.
assert(addonTable.UIMotion, "isiLive: UIMotion missing").Install(UICommon)

-- The addon-owned private tooltip lives in ui/isiLive_ui_private_tooltip.lua
-- (loaded before this file). Installed during this file's load because
-- notice.lua asserts UICommon.CreatePrivateTooltip at its own load time.
assert(addonTable.UIPrivateTooltip, "isiLive: UIPrivateTooltip missing").Install(UICommon)

local function ApplyCloseButtonBackdrop(button)
  UICommon.ApplyBackdrop(button, "CLOSE_BUTTON")
end

local CLOSE_BUTTON_STYLE = {
  default = {
    background = UICommon.Colors.SURFACE_ACTION_SECONDARY,
    border = UICommon.Colors.BORDER_ACTION_SECONDARY,
    text = UICommon.Colors.TEXT_SUPPORTING,
  },
  hover = {
    background = UICommon.Colors.SURFACE_CLOSE_DANGER_HOVER,
    border = UICommon.Colors.BORDER_CLOSE_DANGER_HOVER,
    text = UICommon.Colors.TEXT_HEADING,
  },
  pressed = {
    background = UICommon.Colors.SURFACE_CLOSE_DANGER_PRESSED,
    border = UICommon.Colors.BORDER_CLOSE_DANGER_PRESSED,
    text = UICommon.Colors.TEXT_CLOSE_DANGER_PRESSED,
  },
}

local function CreateCloseButtonLabel(button)
  if type(button.CreateFontString) ~= "function" then
    return nil
  end

  local label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
  label:SetPoint("CENTER", button, "CENTER", 0, 0)
  label:SetText("×")
  button._isiLiveCloseButtonLabel = label
  return label
end

-- Close controls painted so far, so a design switch repaints them too.
local closeButtons = setmetatable({}, { __mode = "k" })

local function ApplyCloseButtonVisual(button, label, state)
  closeButtons[button] = label or false
  local resolvedState = CLOSE_BUTTON_STYLE[state] and state or "default"
  local style = CLOSE_BUTTON_STYLE[resolvedState]
  PaintButtonSurface(button, style.background)
  ApplyColorTuple(button, "SetBackdropBorderColor", style.border)
  ApplyColorTuple(label, "SetTextColor", style.text)
  button._isiLiveVisualState = resolvedState
end

---@return integer repainted
function UICommon.RepaintCloseButtons()
  local count = 0
  for button, label in pairs(closeButtons) do
    ApplyCloseButtonVisual(button, label or nil, "default")
    count = count + 1
  end
  return count
end

local function AttachCloseButtonVisualStates(button, label, opts)
  if not label then
    return
  end

  opts = opts or {}
  local titleText = UICommon.GetLocalizedText(opts.tooltipTitleKey, opts.tooltipTitle or "")
  local bodyText = UICommon.GetLocalizedText(opts.tooltipBodyKey, opts.tooltipBody or "")
  local anchor = type(opts.tooltipAnchor) == "string" and opts.tooltipAnchor or "ANCHOR_LEFT"

  button:SetScript("OnEnter", function()
    ApplyCloseButtonVisual(button, label, "hover")
    local tooltip = rawget(_G, "GameTooltip")
    if tooltip and type(tooltip.SetOwner) == "function" and (titleText ~= "" or bodyText ~= "") then
      tooltip:SetOwner(button, anchor)
      if titleText ~= "" then
        tooltip:AddLine(titleText)
      end
      if bodyText ~= "" then
        tooltip:AddLine(bodyText, 0.8, 0.8, 0.8)
      end
      tooltip:Show()
    end
  end)

  button:SetScript("OnLeave", function()
    ApplyCloseButtonVisual(button, label, "default")
    local tooltip = rawget(_G, "GameTooltip")
    if tooltip and type(tooltip.Hide) == "function" then
      tooltip:Hide()
    end
  end)

  button:SetScript("OnMouseDown", function()
    ApplyCloseButtonVisual(button, label, "pressed")
  end)

  button:SetScript("OnMouseUp", function()
    local isMouseOver = type(button.IsMouseOver) == "function" and button:IsMouseOver()
    ApplyCloseButtonVisual(button, label, isMouseOver and "hover" or "default")
  end)
end

function UICommon.CreateCloseButton(parent, opts)
  opts = opts or {}
  local button = CreateFrame("Button", opts.name, parent, "BackdropTemplate")
  local size = tonumber(opts.size) or 20
  button:SetSize(size, size)

  local point = opts.point
  if type(point) == "table" then
    button:SetPoint(point[1], point[2], point[3], point[4], point[5])
  else
    button:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -2, -2)
  end

  local strata = opts.frameStrata or (parent and parent.GetFrameStrata and parent:GetFrameStrata()) or "MEDIUM"
  button:SetFrameStrata(strata)

  local level = tonumber(opts.frameLevel) or ((parent and parent.GetFrameLevel and parent:GetFrameLevel()) or 1) + 20
  button:SetFrameLevel(level)

  ApplyCloseButtonBackdrop(button)
  local label = CreateCloseButtonLabel(button)
  ApplyCloseButtonVisual(button, label, "default")
  AttachCloseButtonVisualStates(button, label, {
    tooltipTitleKey = opts.tooltipTitleKey,
    tooltipTitle = opts.tooltipTitle,
    tooltipBodyKey = opts.tooltipBodyKey,
    tooltipBody = opts.tooltipBody,
    tooltipAnchor = opts.tooltipAnchor,
  })

  return button
end

-- Legacy name kept as an alias so a missed call site fails visibly at review
-- time instead of silently at runtime. No in-repo caller uses it any more, and
-- `addonTable` is private to this addon, so nothing outside can reach it
-- either -- see docs/ARCHITECTURE.md and rules 27 / 104.
UICommon.CreateRedCloseButton = UICommon.CreateCloseButton
