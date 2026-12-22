local _, addonTable = ...

addonTable = addonTable or {}

local Roster = {}
addonTable.Roster = Roster
local IsSecretValue = addonTable.Validators.IsSecretValue

-- Project role badges, same set as the roster panel row icons.
local function CreateRoleIcon(name)
  return string.format("|TInterface\\AddOns\\isiLive\\media\\role_%s:12:12|t", name)
end

local ROLE_ICONS = {
  TANK = CreateRoleIcon("tank"),
  HEALER = CreateRoleIcon("healer"),
  DAMAGER = CreateRoleIcon("dps"),
}

local LEADER_MARKER = " |TInterface\\GroupFrame\\UI-Group-LeaderIcon:16:16|t"
local DEATH_MARKER_ICON = " |TInterface\\TargetingFrame\\UI-RaidTargetingIcon_8:12:12:0:0|t"
local READY_CHECK_MARKUP = {
  ready = "|TInterface\\RAIDFRAME\\ReadyCheck-Ready:16:16:0:0|t ",
  notready = "|TInterface\\RAIDFRAME\\ReadyCheck-NotReady:16:16:0:0|t ",
  waiting = "|TInterface\\RAIDFRAME\\ReadyCheck-Waiting:16:16:0:0|t ",
}
local INACTIVE_ACCENT_COLOR = { 0.5, 0.5, 0.5 }
local READY_CHECK_BACKGROUND_COLORS = {
  ready = { 0.08, 0.5, 0.16, 0.42 },
  notready = { 0.48, 0.12, 0.12, 0.34 },
  waiting = { 0.55, 0.4, 0.08, 0.32 },
}
local IsExistingUnit = addonTable.Validators.IsExistingUnit

local function NormalizeDisplayedKeyShortCode(shortCode)
  local text = tostring(shortCode or ""):gsub("%s+", "")
  if text == "" then
    return "?"
  end
  if text:match("^%d+$") then
    return "?"
  end
  return string.upper(string.sub(text, 1, 4))
end

local function BuildColorHexSafe(r, g, b)
  local createColor = rawget(_G, "CreateColor")
  if type(createColor) == "function" then
    local okColor, color = pcall(createColor, r, g, b)
    if okColor and type(color) == "table" and type(color.GenerateHexColor) == "function" then
      local okHex, hex = pcall(color.GenerateHexColor, color)
      if okHex and type(hex) == "string" and hex ~= "" then
        return hex
      end
    end
  end

  local rr = math.max(0, math.min(255, math.floor((tonumber(r) or 1) * 255)))
  local gg = math.max(0, math.min(255, math.floor((tonumber(g) or 1) * 255)))
  local bb = math.max(0, math.min(255, math.floor((tonumber(b) or 1) * 255)))
  return string.format("ff%02x%02x%02x", rr, gg, bb)
end

-- Text colours keep their hue but get a minimum brightness: the window is half
-- transparent, and Blizzard's darkest class, item and score colours (Death
-- Knight red, rare blue, epic purple) sank into the scenery behind it.
local MIN_TEXT_LUMINANCE = 0.25

local function Luminance(r, g, b)
  local function Linear(c)
    return c <= 0.04045 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * Linear(r) + 0.7152 * Linear(g) + 0.0722 * Linear(b)
end

--- Mixes a colour (channels 0..1) with white until it is bright enough for
-- small text; brighter colours come back unchanged.
function Roster.ReadableTextColor(r, g, b)
  if Luminance(r, g, b) >= MIN_TEXT_LUMINANCE then
    return r, g, b
  end
  local low, high = 0, 1
  for _ = 1, 8 do
    local mid = (low + high) / 2
    if Luminance(r + (1 - r) * mid, g + (1 - g) * mid, b + (1 - b) * mid) < MIN_TEXT_LUMINANCE then
      low = mid
    else
      high = mid
    end
  end
  return r + (1 - r) * high, g + (1 - g) * high, b + (1 - b) * high
end

-- The same for an "aarrggbb" string; anything else comes back unchanged.
-- Cached: a handful of season colours, asked for on every render.
local readableHexCache = {}

local function ReadableHex(hex)
  local cached = readableHexCache[hex]
  if cached then
    return cached
  end
  local a, r, g, b = hex:match("^(%x%x)(%x%x)(%x%x)(%x%x)$")
  if not a then
    return hex
  end
  r, g, b = Roster.ReadableTextColor(tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255)
  local result =
    string.format("%s%02x%02x%02x", a, math.floor(r * 255 + 0.5), math.floor(g * 255 + 0.5), math.floor(b * 255 + 0.5))
  readableHexCache[hex] = result
  return result
end

local WHITE_CLASS_COLOR = { r = 1, g = 1, b = 1 }

-- Hex markup and accent RGB per class color, built once per color instead of
-- once per row and render (CreateColor + GenerateHexColor + a fresh accent
-- table). Keyed weakly by the RAID_CLASS_COLORS entry; an entry whose channels
-- changed since it was cached is rebuilt. Consumers only read accentColor.
local classColorDisplayCache = setmetatable({}, { __mode = "k" })

local function ResolveClassColorDisplay(knownClassColor)
  local classColor = knownClassColor or WHITE_CLASS_COLOR
  local r, g, b = classColor.r, classColor.g, classColor.b
  local cached = classColorDisplayCache[classColor]
  if cached and cached.r == r and cached.g == g and cached.b == b then
    return cached.hex, cached.accent
  end
  -- The text is brightened, the accent strip keeps the exact class colour.
  local hex = ReadableHex(BuildColorHexSafe(r, g, b))
  local accent = nil
  local nr, ng, nb = tonumber(r), tonumber(g), tonumber(b)
  if knownClassColor and nr and ng and nb then
    accent = { nr, ng, nb }
  end
  classColorDisplayCache[classColor] = { r = r, g = g, b = b, hex = hex, accent = accent }
  return hex, accent
end

local function GetReadyCheckStatusSafe(unit)
  if not IsExistingUnit(unit) then
    return nil
  end
  local getReadyCheckStatus = rawget(_G, "GetReadyCheckStatus")
  if type(getReadyCheckStatus) ~= "function" then
    return nil
  end

  local ok, status = pcall(getReadyCheckStatus, unit)
  if not ok or IsSecretValue(status) then
    return nil
  end

  return status
end

local function IsUnitConnectedSafe(unit)
  if not IsExistingUnit(unit) then
    return true
  end

  local unitIsConnected = rawget(_G, "UnitIsConnected")
  if type(unitIsConnected) ~= "function" then
    return true
  end

  local ok, isConnected = pcall(unitIsConnected, unit)
  if not ok or IsSecretValue(isConnected) then
    return true
  end

  return isConnected ~= false
end

-- One comparator for every render instead of a new closure per sort; the
-- priority tables are handed over through these upvalues, which every call
-- sets before it sorts.
local sortRolePriority = nil
local sortUnitPriority = nil

local function CompareRosterEntries(a, b)
  local ghostA = a.info.isGhost == true
  local ghostB = b.info.isGhost == true
  if ghostA ~= ghostB then
    return not ghostA
  end
  local roleA = sortRolePriority[a.info.role or "NONE"] or sortRolePriority.NONE or 99
  local roleB = sortRolePriority[b.info.role or "NONE"] or sortRolePriority.NONE or 99
  if roleA ~= roleB then
    return roleA < roleB
  end
  local unitA = sortUnitPriority[a.unit] or 99
  local unitB = sortUnitPriority[b.unit] or 99
  return unitA < unitB
end

function Roster.BuildOrderedRoster(roster, rolePriority, unitPriority)
  local orderedRoster = {}
  for unit, info in pairs(roster or {}) do
    table.insert(orderedRoster, { unit = unit, info = info })
  end

  sortRolePriority = rolePriority
  sortUnitPriority = unitPriority
  table.sort(orderedRoster, CompareRosterEntries)

  return orderedRoster
end

-- Wraps an item level's text in its season quality colour. Without season
-- reward data the text comes back unchanged, so the column looks as before.
function Roster.ColorizeItemLevelText(itemLevel, text)
  local bands = addonTable.ItemLevelBands
  local getColorHex = type(bands) == "table" and bands.GetColorHex or nil
  if type(text) ~= "string" or type(getColorHex) ~= "function" then
    return text
  end
  local colorHex = getColorHex(tonumber(itemLevel))
  if type(colorHex) ~= "string" then
    return text
  end
  return "|c" .. ReadableHex(colorHex) .. text .. "|r"
end

-- Blizzard's own Mythic+ score colour for a season rating
-- (C_ChallengeMode.GetDungeonScoreRarityColor returns a ColorMixin). The
-- channels are read directly instead of calling a method on the returned
-- object, and every step fails closed to nil, which leaves the text uncoloured.
local function ReadScoreColorHex(score)
  local challengeMode = rawget(_G, "C_ChallengeMode")
  local getColor = type(challengeMode) == "table" and rawget(challengeMode, "GetDungeonScoreRarityColor") or nil
  if type(getColor) ~= "function" then
    return nil
  end
  local ok, color = pcall(getColor, score)
  if not ok or IsSecretValue(color) or type(color) ~= "table" then
    return nil
  end
  local r, g, b = color.r, color.g, color.b
  if IsSecretValue(r) or IsSecretValue(g) or IsSecretValue(b) then
    return nil
  end
  if type(r) ~= "number" or type(g) ~= "number" or type(b) ~= "number" then
    return nil
  end
  if r < 0 or r > 1 or g < 0 or g > 1 or b < 0 or b > 1 then
    return nil
  end
  return string.format(
    "ff%02x%02x%02x",
    math.floor(r * 255 + 0.5),
    math.floor(g * 255 + 0.5),
    math.floor(b * 255 + 0.5)
  )
end

-- Wraps a Mythic+ score's text in Blizzard's score colour. A missing, secret,
-- non-positive or unresolvable score comes back unchanged.
function Roster.ColorizeScoreText(score, text)
  if type(text) ~= "string" or IsSecretValue(score) or type(score) ~= "number" or score <= 0 then
    return text
  end
  local colorHex = ReadScoreColorHex(score)
  if not colorHex then
    return text
  end
  return "|c" .. ReadableHex(colorHex) .. text .. "|r"
end

function Roster.BuildDisplayData(info, opts)
  opts = opts or {}
  local unit = opts.unit
  local truncateName = opts.truncateName
  local getShortSpecLabel = opts.getShortSpecLabel
  local getLanguageFlagMarkup = opts.getLanguageFlagMarkup
  local getDungeonShortCode = opts.getDungeonShortCode
  local getRioDelta = opts.getRioDelta
  local syncMarker = opts.syncMarker or ""
  local syncBadge = opts.syncBadge or ""
  local syncSummary = opts.syncSummary
  local deathSummary = opts.deathSummary
  local isReadyCheckActive = opts.isReadyCheckActive
  local getReadyCheckReadyUntil = opts.getReadyCheckReadyUntil
  local getReadyCheckDeclinedUntil = opts.getReadyCheckDeclinedUntil
  local getTime = opts.getTime

  local isOffline = not info.isGhost and unit and not IsUnitConnectedSafe(unit)

  local colorHex
  -- RGB of the row's left accent strip: the class color, grey for inactive
  -- rows, nil when no class color is known (the strip then stays hidden).
  local accentColor
  if info.isGhost or isOffline then
    colorHex = "ff808080" -- Grey
    accentColor = INACTIVE_ACCENT_COLOR
  else
    local classColors = rawget(_G, "RAID_CLASS_COLORS")
    if type(classColors) ~= "table" then
      classColors = nil
    end
    local knownClassColor = classColors and classColors[info.class] or nil
    colorHex, accentColor = ResolveClassColorDisplay(knownClassColor)
  end

  local readyCheckStatus = nil
  local readyCheckBackgroundColor = nil
  local readyCheckMarkup = ""
  local readyUntil = nil
  local declinedUntil = nil
  -- End of the post-check hold window the row is currently showing, if any.
  local readyCheckHoldUntil = nil
  if type(getReadyCheckReadyUntil) == "function" and unit then
    readyUntil = tonumber(getReadyCheckReadyUntil(unit))
  end
  if type(getReadyCheckDeclinedUntil) == "function" and unit then
    declinedUntil = tonumber(getReadyCheckDeclinedUntil(unit))
  end
  local now = type(getTime) == "function" and tonumber(getTime()) or nil
  if not isOffline and not info.isGhost and isReadyCheckActive and unit then
    local status = GetReadyCheckStatusSafe(unit)
    if READY_CHECK_BACKGROUND_COLORS[status] then
      readyCheckStatus = status
      readyCheckBackgroundColor = READY_CHECK_BACKGROUND_COLORS[status]
      readyCheckMarkup = READY_CHECK_MARKUP[status] or ""
    end
  elseif not isOffline and not info.isGhost and readyUntil and now and readyUntil > now then
    readyCheckStatus = "ready"
    readyCheckBackgroundColor = READY_CHECK_BACKGROUND_COLORS.ready
    readyCheckMarkup = READY_CHECK_MARKUP.ready
    readyCheckHoldUntil = readyUntil
  elseif not isOffline and not info.isGhost and declinedUntil and now and declinedUntil > now then
    readyCheckStatus = "notready"
    readyCheckBackgroundColor = READY_CHECK_BACKGROUND_COLORS.notready
    readyCheckMarkup = READY_CHECK_MARKUP.notready
    readyCheckHoldUntil = declinedUntil
  end

  local displayName = info.name or ""
  if truncateName then
    displayName = truncateName(displayName, 12)
  end

  local lang = tostring(info.language or "")
  local languageShort = #lang >= 2 and lang:upper():sub(1, 2) or "??"
  local flagMarkup = getLanguageFlagMarkup and getLanguageFlagMarkup(languageShort) or "|cffbfbfbf??|r"
  local languageDisplay = flagMarkup

  local specText = info.spec or "-"
  if info.spec and getShortSpecLabel then
    specText = getShortSpecLabel(specText) or specText
  end
  if info.spec and truncateName then
    specText = truncateName(specText, 5)
  end
  local specs = addonTable.Specs
  local specIcon = info.spec
      and specs
      and type(specs.GetSpecIcon) == "function"
      and specs.GetSpecIcon(info.class, info.spec)
    or nil
  local ilvlText = info.ilvl and Roster.ColorizeItemLevelText(info.ilvl, tostring(math.floor(info.ilvl))) or "-"

  local rioDelta = nil
  if type(getRioDelta) == "function" then
    rioDelta = tonumber(getRioDelta(info, unit))
  end
  local rioText = info.rio and Roster.ColorizeScoreText(info.rio, tostring(math.floor(info.rio))) or "-"
  if rioDelta and info.rio then
    rioDelta = math.max(0, math.floor(rioDelta))
    rioText = string.format("(+%d)%s", rioDelta, rioText)
  end
  local keyText = "-"
  if info.keyMapID and info.keyLevel then
    local shortCode = getDungeonShortCode and getDungeonShortCode(info.keyMapID) or tostring(info.keyMapID)
    keyText = string.format("%s +%d", NormalizeDisplayedKeyShortCode(shortCode), tonumber(info.keyLevel) or 0)
  end
  local addonMarker = ""
  if info.hasIsiLive then
    addonMarker = addonMarker .. syncMarker
  end
  if info.isLeader then
    addonMarker = addonMarker .. LEADER_MARKER
  end
  if type(syncSummary) == "table" then
    addonMarker = addonMarker .. syncBadge
  end
  local deathCount = type(deathSummary) == "table" and tonumber(deathSummary.count) or tonumber(info.deathCount)
  -- The count is rendered from the first death on. A bare skull used to mean
  -- "exactly one death", which read as a marker without a value and hid a
  -- stuck counter.
  if deathCount and deathCount > 0 then
    addonMarker = addonMarker .. DEATH_MARKER_ICON .. "|cffff6060" .. tostring(math.floor(deathCount)) .. "|r"
  end
  local atDungeonMarker = opts.isAtDungeon and "|TInterface\\MINIMAP\\Minimap_Summon_Icon:12:12:0:0|t" or ""
  local roleIconMarkup = ROLE_ICONS[info.role] or ""

  return {
    colorHex = colorHex,
    displayName = displayName,
    languageDisplay = languageDisplay,
    specText = specText,
    specIcon = specIcon,
    role = info.role,
    ilvlText = ilvlText,
    rioText = rioText,
    keyText = keyText,
    addonMarker = addonMarker,
    atDungeonMarker = atDungeonMarker,
    roleIconMarkup = roleIconMarkup,
    readyCheckStatus = readyCheckStatus,
    readyCheckBackgroundColor = readyCheckBackgroundColor,
    readyCheckMarkup = readyCheckMarkup,
    -- Offline members and ghost rows (players who left the group) are no
    -- longer live data; the renderer fades the whole row for them.
    isInactive = info.isGhost == true or isOffline == true,
    accentColor = accentColor,
    readyCheckHoldUntil = readyCheckHoldUntil,
    readyCheckHoldRemaining = readyCheckHoldUntil and now and (readyCheckHoldUntil - now) or nil,
  }
end
