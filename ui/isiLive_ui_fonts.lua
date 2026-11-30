local _, addonTable = ...

addonTable = addonTable or {}

-- Font-family selection for the isiLive interface.
--
-- Extracted from `ui/isiLive_ui_common.lua` along a clear UI responsibility:
-- that module owns colors, backdrops, text helpers and locale resolution,
-- while everything about *which typeface* a FontString should carry lives
-- here. The public surface stays on `UICommon`, so no call site changes.
local UICommon = addonTable.UICommon
if type(UICommon) ~= "table" then
  return
end

-- Selectable UI font families.
--
-- `key` is the stable identifier persisted in IsiLiveDB.uiFontFamily; it must
-- never change once shipped, because saved values are matched against it. The
-- empty key means "keep whatever font the Blizzard template brought", which is
-- the default and the behaviour every version before this one had.
--
-- Client fonts plus one font isiLive ships itself (media/fonts, SIL OFL 1.1,
-- license in media/fonts/OFL.txt). FRIZQT, MORPHEUS and SKURRI carry no
-- Cyrillic glyphs -- that is handled by the locale override and the per-text
-- Cyrillic veto in ApplyReadableFontForText, not by removing them here.
--
-- `cyrillic = true` marks a font with full Cyrillic coverage. Such a pick
-- meets the ruRU font requirement and the per-text veto, so it is kept
-- instead of being replaced by CYRILLIC_FONT_PATH (see GetRequiredFontPath).
UICommon.BUILTIN_FONT_CHOICES = {
  { key = "", path = "" },
  { key = "friz", path = "Fonts\\FRIZQT__.TTF" },
  { key = "arial", path = "Fonts\\ARIALN.TTF", cyrillic = true },
  { key = "morpheus", path = "Fonts\\MORPHEUS.TTF" },
  { key = "skurri", path = "Fonts\\SKURRI.TTF" },
  -- Tabular digits (columns of numbers line up) and full Latin-extended and
  -- Cyrillic coverage, so it serves all five isiLive languages.
  { key = "roboto", path = "Interface\\AddOns\\isiLive\\media\\fonts\\Roboto-Regular.ttf", cyrillic = true },
}

-- The selection is deliberately short: the client fonts plus single fonts
-- isiLive ships and owns.
--
-- Pulling in a shared media pool was tried and dropped on 2026-09-13: with a
-- pool loaded the list ran to dozens of entries, and the settings dropdown
-- renders every option as a button without scrolling. A short, predictable
-- list beats an unusable one. One bundled font is a different case -- it adds
-- one entry, not dozens -- but each costs package size (Roboto Regular is
-- 159 KB), so add another only for a concrete reason.
function UICommon.GetFontChoices()
  local choices = {}
  for _, entry in ipairs(UICommon.BUILTIN_FONT_CHOICES) do
    choices[#choices + 1] = { key = entry.key, path = entry.path, label = entry.label }
  end

  return choices
end

-- Resolves a persisted key to a usable font path. An unknown key resolves to
-- nil, which falls back to the template font instead of erroring -- that also
-- covers a value saved by a build whose choice list looked different.
--
-- Walks the shared read-only list directly: GetFontChoices() hands out a copy
-- for the settings dropdown, and this runs for every text a roster render
-- sets while a custom font is chosen.
local function FindChoiceByKey(key)
  if type(key) ~= "string" or key == "" then
    return nil
  end

  for _, entry in ipairs(UICommon.BUILTIN_FONT_CHOICES) do
    if entry.key == key and type(entry.path) == "string" and entry.path ~= "" then
      return entry
    end
  end

  return nil
end

function UICommon.ResolveFontPathByKey(key)
  local entry = FindChoiceByKey(key)
  return entry and entry.path or nil
end

local function GetUserFontChoice()
  local db = rawget(_G, "IsiLiveDB")
  if type(db) ~= "table" then
    return nil
  end

  return FindChoiceByKey(db.uiFontFamily)
end

function UICommon.GetUserFontPath()
  local entry = GetUserFontChoice()
  return entry and entry.path or nil
end

-- The user's pick when it can render Cyrillic, otherwise nil. The per-text
-- Cyrillic veto in ApplyReadableFontForText keeps such a pick.
function UICommon.GetCyrillicCapableUserFontPath()
  local entry = GetUserFontChoice()
  if entry and entry.cyrillic == true then
    return entry.path
  end
  return nil
end

-- The font a locale insists on, or nil when it has no requirement.
--
-- ruRU needs a Cyrillic-capable font. A Cyrillic-capable user pick meets that
-- requirement and is returned instead of CYRILLIC_FONT_PATH; any other pick
-- leaves the locale font in charge. Call sites that resize a string and force
-- the locale font (flat buttons, timer texts) use this, so they do not switch
-- a ruRU user's chosen font back to the locale font.
function UICommon.GetRequiredFontPath(localeTag)
  local localeFontPath = UICommon.GetLocaleFontPath(localeTag)
  if type(localeFontPath) ~= "string" or localeFontPath == "" then
    return nil
  end

  return UICommon.GetCyrillicCapableUserFontPath() or localeFontPath
end

-- The single decision point for "which font should this string use".
--
-- Order matters and is deliberate: a locale that needs its own font (ruRU)
-- wins over a Latin-only pick, because that choice would turn every localized
-- label into boxes. A Cyrillic-capable pick meets the requirement and is kept
-- (GetRequiredFontPath). Without a locale requirement the user's pick applies.
function UICommon.GetPreferredFontPath(localeTag)
  local requiredFontPath = UICommon.GetRequiredFontPath(localeTag)
  if type(requiredFontPath) == "string" and requiredFontPath ~= "" then
    return requiredFontPath
  end

  return UICommon.GetUserFontPath()
end
