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
local SetReadableText = addonTable.UICommon
    and type(addonTable.UICommon.SetReadableText) == "function"
    and addonTable.UICommon.SetReadableText
  or function(fontString, text)
    if type(fontString) == "table" and type(fontString.SetText) == "function" then
      fontString:SetText(tostring(text or ""))
      return true
    end
    return false
  end

-- 12.0 Secret-Value guard. Any value coming from a Blizzard tooltip or unit API
-- in a protected context must be Secret-checked BEFORE any `==`, `~=`, `<`, `..`
-- or `:match` operation - the comparison itself taints the execution stack.
-- Only type(), rawget and this helper are guaranteed non-tainting.
local IsSecretValue = addonTable.Validators.IsSecretValue

local TOOLTIP_HORIZONTAL_PADDING = 10
local TOOLTIP_VERTICAL_PADDING = 10
local TOOLTIP_LINE_SPACING = 3
local TOOLTIP_MIN_HEIGHT = 28
local TOOLTIP_MIN_WIDTH = 220
local TOOLTIP_MAX_WIDTH = 280
local TOOLTIP_TEXT_WIDTH = TOOLTIP_MAX_WIDTH - (TOOLTIP_HORIZONTAL_PADDING * 2)

local function DisableFontStringWrapping(fontString)
  if fontString.SetWordWrap then
    fontString:SetWordWrap(false)
  end
  if fontString.SetNonSpaceWrap then
    fontString:SetNonSpaceWrap(false)
  end
  if fontString.SetMaxLines then
    fontString:SetMaxLines(1)
  end
end
RI.DisableFontStringWrapping = DisableFontStringWrapping

local function AcquireSimpleTooltipLine(tooltip, index)
  if type(tooltip) ~= "table" or type(index) ~= "number" or index < 1 then
    return nil
  end

  tooltip._isiLiveTooltipLines = tooltip._isiLiveTooltipLines or {}
  local line = tooltip._isiLiveTooltipLines[index]
  if line or type(tooltip.CreateFontString) ~= "function" then
    return line
  end

  line = tooltip:CreateFontString(nil, "OVERLAY", index == 1 and "GameTooltipHeaderText" or "GameTooltipText")
  if type(line.SetWidth) == "function" then
    line:SetWidth(TOOLTIP_TEXT_WIDTH)
  end
  if type(line.SetJustifyH) == "function" then
    line:SetJustifyH("LEFT")
  end
  if type(line.SetWordWrap) == "function" then
    line:SetWordWrap(true)
  end
  if type(line.SetNonSpaceWrap) == "function" then
    line:SetNonSpaceWrap(true)
  end
  if type(line.SetMaxLines) == "function" then
    line:SetMaxLines(0)
  end
  tooltip._isiLiveTooltipLines[index] = line
  return line
end

local function LayoutSimpleTooltip(tooltip)
  if type(tooltip) ~= "table" then
    return
  end

  local lines = tooltip._isiLiveTooltipLines or {}
  local lineCount = tonumber(tooltip._isiLiveTooltipLineCount) or 0
  local tooltipHeight = TOOLTIP_VERTICAL_PADDING
  local tooltipWidth = TOOLTIP_MIN_WIDTH
  local previousLine = nil
  for index = 1, lineCount do
    local line = lines[index]
    if type(line) == "table" and type(line.SetPoint) == "function" then
      if type(line.ClearAllPoints) == "function" then
        line:ClearAllPoints()
      end
      if previousLine == nil then
        line:SetPoint("TOPLEFT", tooltip, "TOPLEFT", TOOLTIP_HORIZONTAL_PADDING, -TOOLTIP_VERTICAL_PADDING)
      else
        line:SetPoint("TOPLEFT", previousLine, "BOTTOMLEFT", 0, -TOOLTIP_LINE_SPACING)
      end
    end
    local lineHeight = 16
    if type(line) == "table" and type(line.GetStringHeight) == "function" then
      local ok, measuredHeight = pcall(line.GetStringHeight, line)
      local measuredHeightNumber = ok and tonumber(measuredHeight) or nil
      if measuredHeightNumber and measuredHeightNumber > 0 then
        lineHeight = math.max(measuredHeightNumber, 14)
      end
    end
    tooltipHeight = tooltipHeight + lineHeight
    if previousLine ~= nil then
      tooltipHeight = tooltipHeight + TOOLTIP_LINE_SPACING
    end
    if type(line) == "table" and type(line.GetStringWidth) == "function" then
      local ok, measuredWidth = pcall(line.GetStringWidth, line)
      local measuredWidthNumber = ok and not IsSecretValue(measuredWidth) and tonumber(measuredWidth) or nil
      if measuredWidthNumber and measuredWidthNumber > 0 then
        local paddedWidth = measuredWidthNumber + (TOOLTIP_HORIZONTAL_PADDING * 2)
        tooltipWidth = math.max(tooltipWidth, math.min(TOOLTIP_MAX_WIDTH, paddedWidth))
      end
    end
    previousLine = line
  end
  tooltipHeight = tooltipHeight + TOOLTIP_VERTICAL_PADDING

  if type(tooltip.SetSize) == "function" then
    tooltip:SetSize(tooltipWidth, math.max(TOOLTIP_MIN_HEIGHT, tooltipHeight))
  elseif type(tooltip.SetWidth) == "function" and type(tooltip.SetHeight) == "function" then
    tooltip:SetWidth(tooltipWidth)
    tooltip:SetHeight(math.max(TOOLTIP_MIN_HEIGHT, tooltipHeight))
  elseif type(tooltip.SetHeight) == "function" then
    tooltip:SetHeight(math.max(TOOLTIP_MIN_HEIGHT, tooltipHeight))
  end
end

local function PositionSimpleTooltip(tooltip)
  if type(tooltip) ~= "table" then
    return
  end

  if type(tooltip.ClearAllPoints) == "function" then
    tooltip:ClearAllPoints()
  end

  local owner = tooltip._isiLiveTooltipOwner
  local anchor = tooltip._isiLiveTooltipAnchor or "ANCHOR_CURSOR"
  if type(tooltip.SetPoint) ~= "function" then
    return
  end

  if anchor == "ANCHOR_CURSOR" and type(rawget(_G, "GetCursorPosition")) == "function" then
    local tooltipParent = rawget(_G, "UIParent") or owner
    local x, y = rawget(_G, "GetCursorPosition")()
    local scale = 1
    if type(tooltipParent) == "table" and type(tooltipParent.GetEffectiveScale) == "function" then
      local ok, tooltipScale = pcall(tooltipParent.GetEffectiveScale, tooltipParent)
      local tooltipScaleNumber = ok and tonumber(tooltipScale) or nil
      if tooltipScaleNumber and tooltipScaleNumber > 0 then
        scale = tooltipScaleNumber
      end
    end

    if tooltipParent then
      tooltip:SetPoint("BOTTOMLEFT", tooltipParent, "BOTTOMLEFT", (x / scale) + 16, (y / scale) + 16)
      return
    end
  end

  if owner then
    tooltip:SetPoint("TOPLEFT", owner, "BOTTOMLEFT", 0, -4)
  end
end

local function EnsureSimpleTooltipAPI(tooltip)
  if type(tooltip) ~= "table" then
    return nil
  end
  if tooltip._isiLiveTooltipReady == true then
    return tooltip
  end

  tooltip._isiLiveTooltipReady = true
  tooltip._isIsiLiveTooltip = true
  tooltip._isiLiveTooltipNativeShow = tooltip.Show
  tooltip._isiLiveTooltipNativeHide = tooltip.Hide

  function tooltip:ClearLines()
    local lines = self._isiLiveTooltipLines or {}
    for _, line in ipairs(lines) do
      if type(line) == "table" and type(line.Hide) == "function" then
        line:Hide()
      end
    end
    self._isiLiveTooltipLineCount = 0
  end

  function tooltip:SetOwner(anchorFrame, anchor)
    self._isiLiveTooltipOwner = anchorFrame
    self._isiLiveTooltipAnchor = anchor
    PositionSimpleTooltip(self)
  end

  function tooltip:SetText(text, r, g, b)
    self:ClearLines()
    local line = AcquireSimpleTooltipLine(self, 1)
    if type(line) ~= "table" then
      return
    end
    if type(line.SetTextColor) == "function" then
      line:SetTextColor(tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1)
    end
    SetReadableText(line, text)
    if type(line.Show) == "function" then
      line:Show()
    end
    self._isiLiveTooltipLineCount = 1
  end

  function tooltip:AddLine(text, r, g, b)
    local index = (tonumber(self._isiLiveTooltipLineCount) or 0) + 1
    local line = AcquireSimpleTooltipLine(self, index)
    if type(line) ~= "table" then
      return
    end
    if type(line.SetTextColor) == "function" then
      line:SetTextColor(tonumber(r) or 1, tonumber(g) or 1, tonumber(b) or 1)
    end
    SetReadableText(line, text)
    if type(line.Show) == "function" then
      line:Show()
    end
    self._isiLiveTooltipLineCount = index
  end

  function tooltip:Show()
    LayoutSimpleTooltip(self)
    self._isiLiveTooltipShown = true
    PositionSimpleTooltip(self)
    if type(self._isiLiveTooltipNativeShow) == "function" then
      pcall(self._isiLiveTooltipNativeShow, self)
    end
  end

  function tooltip:Hide()
    self._isiLiveTooltipShown = false
    self:ClearLines()
    if type(self._isiLiveTooltipNativeHide) == "function" then
      pcall(self._isiLiveTooltipNativeHide, self)
    end
  end

  return tooltip
end
RI.EnsureSimpleTooltipAPI = EnsureSimpleTooltipAPI

local function CreateRosterHoverTooltip(mainFrame)
  local tooltipParent = rawget(_G, "UIParent") or mainFrame
  local tooltipFrame = CreateFrame("Frame", nil, tooltipParent, "BackdropTemplate")
  local tooltip = EnsureSimpleTooltipAPI(tooltipFrame)
  if type(tooltip) ~= "table" then
    return nil
  end

  local UICommon = addonTable and addonTable.UICommon
  if not (type(UICommon) == "table" and UICommon.ApplyBackdrop and UICommon.ApplyBackdrop(tooltip, "TOOLTIP")) then
    if type(tooltip.CreateTexture) == "function" then
      tooltip._isiLiveTooltipBackground = tooltip._isiLiveTooltipBackground or tooltip:CreateTexture(nil, "BACKGROUND")
      if type(tooltip._isiLiveTooltipBackground.SetAllPoints) == "function" then
        tooltip._isiLiveTooltipBackground:SetAllPoints()
      end
      if type(tooltip._isiLiveTooltipBackground.SetColorTexture) == "function" then
        local bg = (type(UICommon) == "table" and UICommon.Colors and UICommon.Colors.TOOLTIP_BG_BLACK)
          or { 0, 0, 0, 0.92 }
        tooltip._isiLiveTooltipBackground:SetColorTexture(unpack(bg))
      end
    end
  end

  if type(tooltip.SetFrameStrata) == "function" then
    tooltip:SetFrameStrata("TOOLTIP")
  end
  if type(tooltip.SetClampedToScreen) == "function" then
    tooltip:SetClampedToScreen(true)
  end
  if type(tooltip.Hide) == "function" then
    tooltip:Hide()
  end

  return tooltip
end
RI.CreateRosterHoverTooltip = CreateRosterHoverTooltip

local function HideRosterHoverTooltip(tooltip)
  if type(tooltip) == "table" and type(tooltip.Hide) == "function" then
    tooltip:Hide()
  end
end
RI.HideRosterHoverTooltip = HideRosterHoverTooltip

local function AnchorRosterHoverTooltip(tooltip, anchorFrame)
  tooltip = EnsureSimpleTooltipAPI(tooltip)
  if type(tooltip) ~= "table" then
    return nil
  end

  if type(tooltip.ClearLines) == "function" then
    tooltip:ClearLines()
  end
  if type(tooltip.SetOwner) == "function" then
    tooltip:SetOwner(anchorFrame, "ANCHOR_CURSOR")
  end
  tooltip._isiLiveTooltipOwner = anchorFrame
  tooltip._isiLiveTooltipAnchor = "ANCHOR_CURSOR"

  return tooltip
end
RI.AnchorRosterHoverTooltip = AnchorRosterHoverTooltip

local function BuildFallbackTooltipPlayerName(name, realm)
  local playerName = type(name) == "string" and name or nil
  if addonTable.StringUtils.IsBlank(playerName) then
    return nil
  end

  local playerRealm = type(realm) == "string" and realm or nil
  if playerRealm and playerRealm ~= "" then
    return string.format("%s-%s", playerName, playerRealm)
  end

  return playerName
end

local function FormatCompactTooltipNumber(value)
  local numericValue = tonumber(value)
  if not numericValue then
    return nil
  end

  local roundedValue = math.floor(numericValue + 0.5)
  local abbreviateNumbers = rawget(_G, "AbbreviateNumbers")
  if type(abbreviateNumbers) == "function" then
    local ok, abbreviated = pcall(abbreviateNumbers, roundedValue)
    if ok and type(abbreviated) == "string" and abbreviated ~= "" then
      return abbreviated
    end
  end

  local absoluteValue = math.abs(roundedValue)
  local units = {
    { limit = 1000000000, suffix = "B" },
    { limit = 1000000, suffix = "M" },
    { limit = 1000, suffix = "K" },
  }

  for _, unit in ipairs(units) do
    if absoluteValue >= unit.limit then
      local scaled = roundedValue / unit.limit
      local formatted = string.format("%.1f%s", scaled, unit.suffix)
      return formatted:gsub("%.0([KMB])$", "%1")
    end
  end

  return tostring(roundedValue)
end
RI.FormatCompactTooltipNumber = FormatCompactTooltipNumber

local function GetCurrentSyncTimestamp()
  local getServerTime = rawget(_G, "GetServerTime")
  if type(getServerTime) == "function" then
    local ok, serverTime = pcall(getServerTime)
    local numericServerTime = ok and tonumber(serverTime) or nil
    if numericServerTime and numericServerTime > 0 then
      return math.floor(numericServerTime)
    end
  end

  local timeFn = rawget(_G, "time")
  if type(timeFn) == "function" then
    local ok, unixTime = pcall(timeFn)
    local numericUnixTime = ok and tonumber(unixTime) or nil
    if numericUnixTime and numericUnixTime > 0 then
      return math.floor(numericUnixTime)
    end
  end

  local getTime = rawget(_G, "GetTime")
  if type(getTime) == "function" then
    local ok, elapsed = pcall(getTime)
    local numericElapsed = ok and tonumber(elapsed) or nil
    if numericElapsed and numericElapsed > 0 then
      return math.floor(numericElapsed)
    end
  end

  return nil
end

local function FormatSyncAge(seconds)
  local numericSeconds = tonumber(seconds)
  if not numericSeconds or numericSeconds < 0 then
    return nil
  end

  numericSeconds = math.floor(numericSeconds)
  if numericSeconds <= 0 then
    return "0s"
  end
  if numericSeconds < 60 then
    return string.format("%ds", numericSeconds)
  end

  local minutes = math.floor(numericSeconds / 60)
  local remainingSeconds = numericSeconds % 60
  if minutes < 60 then
    if remainingSeconds > 0 then
      return string.format("%dm %ds", minutes, remainingSeconds)
    end
    return string.format("%dm", minutes)
  end

  local hours = math.floor(minutes / 60)
  local remainingMinutes = minutes % 60
  if remainingMinutes > 0 then
    return string.format("%dh %dm", hours, remainingMinutes)
  end
  return string.format("%dh", hours)
end

local function IsSyncDebugTooltipEnabled()
  local isShiftKeyDown = rawget(_G, "IsShiftKeyDown")
  if type(isShiftKeyDown) ~= "function" then
    return false
  end
  local ok, isDown = pcall(isShiftKeyDown)
  return ok and isDown == true
end

local function FormatSyncDebugField(label, info, currentStamp)
  if type(info) ~= "table" then
    return nil
  end

  local source = type(info.source) == "string" and info.source ~= "" and info.source or nil
  local stamp = tonumber(info.capturedAt) or tonumber(info.receivedAt)
  local ageText = stamp and currentStamp and currentStamp >= stamp and FormatSyncAge(currentStamp - stamp) or nil

  if source and ageText then
    return string.format("%s: %s (%s)", label, source, ageText)
  end
  if source then
    return string.format("%s: %s", label, source)
  end
  if ageText then
    return string.format("%s: %s", label, ageText)
  end
  return nil
end

local function BuildRosterBonusTooltipLine(info)
  if type(info) ~= "table" then
    return nil
  end
  local lfgFlags = addonTable and addonTable.LFGFlags
  local buildLine = type(lfgFlags) == "table" and lfgFlags.BuildRosterBonusTooltipLine or nil
  if type(buildLine) ~= "function" then
    return nil
  end
  local classToken = info.classToken or info.classFilename or info.classFileName or info.class
  local specID = info.specID or info.specId or info.specializationID or info.specializationId
  local ok, line = pcall(buildLine, classToken, specID)
  if ok and type(line) == "string" and line ~= "" then
    return line
  end
  return nil
end

local function ShowRosterNameFallbackTooltip(tooltipFrame, anchorFrame, name, realm)
  local tooltipName = BuildFallbackTooltipPlayerName(name, realm)
  if not tooltipName then
    return false
  end

  local tooltip = AnchorRosterHoverTooltip(tooltipFrame, anchorFrame)
  if type(tooltip) ~= "table" or type(tooltip.SetText) ~= "function" then
    return false
  end

  tooltip:SetText(tooltipName)
  if type(tooltip.Show) == "function" then
    tooltip:Show()
  end
  return true
end
RI.ShowRosterNameFallbackTooltip = ShowRosterNameFallbackTooltip

local function ResolveTooltipUnitLevel(unit, info)
  if type(unit) == "string" and unit ~= "" then
    local unitExists = rawget(_G, "UnitExists")
    if type(unitExists) == "function" then
      local okExists, exists = pcall(unitExists, unit)
      if okExists and not IsSecretValue(exists) and exists == true then
        local unitLevel = rawget(_G, "UnitLevel")
        if type(unitLevel) == "function" then
          local ok, level = pcall(unitLevel, unit)
          local levelNumber = ok and not IsSecretValue(level) and tonumber(level) or nil
          if levelNumber and levelNumber > 0 then
            return math.floor(levelNumber)
          end
        end
      end
    end
  end

  local infoLevelNumber = type(info) == "table" and tonumber(info.level) or nil
  if infoLevelNumber and infoLevelNumber > 0 then
    return math.floor(infoLevelNumber)
  end

  return nil
end

local function ResolveBlizzardTooltipUnit(tooltip, unit, tooltipData, preferTooltipDataOnly)
  if type(unit) == "string" and unit ~= "" then
    return unit
  end

  if preferTooltipDataOnly then
    -- Use unitToken from tooltip data directly; avoids UnitTokenFromGUID which returns tainted
    -- strings inside securecallfunction contexts (e.g. SetWorldCursor → SetAttribute).
    if
      type(tooltipData) == "table"
      and type(tooltipData.unitToken) == "string"
      and not IsSecretValue(tooltipData.unitToken)
      and tooltipData.unitToken ~= ""
    then
      return tooltipData.unitToken
    end
    return nil
  end

  if type(tooltip) == "table" then
    local tooltipGetUnit = tooltip.GetUnit
    if type(tooltipGetUnit) == "function" then
      local okUnit, tooltipUnit = pcall(tooltipGetUnit, tooltip)
      if okUnit and type(tooltipUnit) == "string" and not IsSecretValue(tooltipUnit) and tooltipUnit ~= "" then
        return tooltipUnit
      end
    end

    if type(tooltip.unit) == "string" and not IsSecretValue(tooltip.unit) and tooltip.unit ~= "" then
      return tooltip.unit
    end
  end

  if type(tooltipData) == "table" then
    if
      type(tooltipData.unitToken) == "string"
      and not IsSecretValue(tooltipData.unitToken)
      and tooltipData.unitToken ~= ""
    then
      return tooltipData.unitToken
    end

    local tooltipLines = type(tooltipData.lines) == "table" and tooltipData.lines or nil
    if tooltipLines then
      for _, line in ipairs(tooltipLines) do
        if
          type(line) == "table"
          and type(line.unitToken) == "string"
          and not IsSecretValue(line.unitToken)
          and line.unitToken ~= ""
        then
          return line.unitToken
        end
      end
    end

    local unitTokenFromGUID = rawget(_G, "UnitTokenFromGUID")
    if type(unitTokenFromGUID) == "function" then
      local guid = tooltipData.guid
      if type(guid) ~= "string" or IsSecretValue(guid) then
        guid = tooltipData.healthGUID
      end
      if type(guid) == "string" and not IsSecretValue(guid) then
        -- secret-value-ok: IsSecretValue(tooltipUnit) runs on the next line before the comparison
        local okToken, tooltipUnit = pcall(unitTokenFromGUID, guid)
        if okToken and type(tooltipUnit) == "string" and not IsSecretValue(tooltipUnit) and tooltipUnit ~= "" then
          return tooltipUnit
        end
      end
    end
  end

  return nil
end

local guidLanguageCache, guidLanguageCacheSize = {}, 0
local function ResolveBlizzardTooltipLanguageTagFromTooltipData(tooltipData, getRealmInfoLib)
  if type(tooltipData) ~= "table" then
    return nil, nil
  end

  local guid = tooltipData.guid
  if type(guid) ~= "string" or IsSecretValue(guid) then
    guid = tooltipData.healthGUID
  end

  if type(guid) ~= "string" or IsSecretValue(guid) then
    return nil, nil
  end

  -- Masked counts as unknown (like nil); the plain GUID prefix check decides.
  local isPlayer = addonTable.Validators.ReadPlainField(tooltipData, "isPlayer")
  if isPlayer == false then
    return nil, nil
  end

  -- Cursor tooltips refresh on mouse movement. Creature data can have nil
  -- isPlayer, so reject non-player GUIDs before repeated realm-library work
  -- can exhaust the frame's script budget.
  if string.sub(guid, 1, 7) ~= "Player-" then
    return nil, nil
  end
  if guidLanguageCache[guid] then
    return guidLanguageCache[guid], guid
  end

  local realmInfoLib = type(getRealmInfoLib) == "function" and getRealmInfoLib() or nil
  if not realmInfoLib or type(realmInfoLib.GetRealmInfoByGUID) ~= "function" then
    return nil, nil
  end

  local okRealm, _, _, _, _, realmLocale = pcall(realmInfoLib.GetRealmInfoByGUID, realmInfoLib, guid)
  if not okRealm or type(realmLocale) ~= "string" or IsSecretValue(realmLocale) or realmLocale == "" then
    return nil, nil
  end

  local localeModule = addonTable and addonTable.Locale
  if type(localeModule) ~= "table" or type(localeModule.LocaleToLanguageTag) ~= "function" then
    return nil, nil
  end

  local languageTag = localeModule.LocaleToLanguageTag(realmLocale)
  if type(languageTag) ~= "string" or languageTag == "" or languageTag == "??" then
    return nil, nil
  end

  if guidLanguageCacheSize >= 128 then
    guidLanguageCache, guidLanguageCacheSize = {}, 0
  end
  guidLanguageCache[guid] = languageTag
  guidLanguageCacheSize = guidLanguageCacheSize + 1
  return languageTag, guid
end

local ENGLISH_CLASS_NAME_BY_TAG = {
  DEATHKNIGHT = "Death Knight",
  DEMONHUNTER = "Demon Hunter",
  DRUID = "Druid",
  EVOKER = "Evoker",
  HUNTER = "Hunter",
  MAGE = "Mage",
  MONK = "Monk",
  PALADIN = "Paladin",
  PRIEST = "Priest",
  ROGUE = "Rogue",
  SHAMAN = "Shaman",
  WARLOCK = "Warlock",
  WARRIOR = "Warrior",
}

local function ResolveTooltipClassName(info)
  if type(info) ~= "table" or type(info.class) ~= "string" or info.class == "" then
    return nil
  end

  local classTag = tostring(info.class):upper()
  local localizedMale = rawget(_G, "LOCALIZED_CLASS_NAMES_MALE")
  if type(localizedMale) == "table" and type(localizedMale[classTag]) == "string" and localizedMale[classTag] ~= "" then
    return localizedMale[classTag]
  end

  local localizedFemale = rawget(_G, "LOCALIZED_CLASS_NAMES_FEMALE")
  if
    type(localizedFemale) == "table"
    and type(localizedFemale[classTag]) == "string"
    and localizedFemale[classTag] ~= ""
  then
    return localizedFemale[classTag]
  end

  return ENGLISH_CLASS_NAME_BY_TAG[classTag] or info.class
end

local function ShowRosterInfoTooltip(
  tooltipFrame,
  anchorFrame,
  unit,
  info,
  getDungeonShortCode,
  getDungeonName,
  getPlayerLastRunDps,
  getLanguageTooltipMarkup,
  getL,
  getDeathSummaryForPlayer,
  getPlayerLastRunKicks
)
  if type(info) ~= "table" then
    return false
  end
  local name = type(info.name) == "string" and info.name ~= "" and info.name or nil
  if not name then
    return false
  end

  local lastRunDps = type(getPlayerLastRunDps) == "function" and getPlayerLastRunDps(info.name, info.realm) or nil
  local lastRunKicks = type(getPlayerLastRunKicks) == "function" and getPlayerLastRunKicks(info.name, info.realm) or nil
  if type(lastRunKicks) ~= "table" or type(lastRunKicks.landed) ~= "number" then
    lastRunKicks = nil
  end
  local deathSummary = type(getDeathSummaryForPlayer) == "function" and getDeathSummaryForPlayer(info.name, info.realm)
    or nil
  local syncModule = addonTable.Sync
  local syncSummary = type(syncModule) == "table"
      and type(syncModule.GetPlayerSyncSummary) == "function"
      and syncModule.GetPlayerSyncSummary(info.name, info.realm)
    or nil
  local syncHelloInfo = type(syncModule) == "table"
      and type(syncModule.GetPlayerHelloInfo) == "function"
      and syncModule.GetPlayerHelloInfo(info.name, info.realm)
    or nil
  local syncKeyInfo = type(syncModule) == "table"
      and type(syncModule.GetPlayerKeyInfo) == "function"
      and syncModule.GetPlayerKeyInfo(info.name, info.realm)
    or nil
  local syncStatsInfo = type(syncModule) == "table"
      and type(syncModule.GetPlayerStatsInfo) == "function"
      and syncModule.GetPlayerStatsInfo(info.name, info.realm)
    or nil
  local syncDpsInfo = type(syncModule) == "table"
      and type(syncModule.GetPlayerDpsInfo) == "function"
      and syncModule.GetPlayerDpsInfo(info.name, info.realm)
    or nil
  local syncLocInfo = type(syncModule) == "table"
      and type(syncModule.GetPlayerLocInfo) == "function"
      and syncModule.GetPlayerLocInfo(info.name, info.realm)
    or nil
  local unitLevel = ResolveTooltipUnitLevel(unit, info)
  local className = ResolveTooltipClassName(info)
  local rosterBonusTooltipLine = BuildRosterBonusTooltipLine(info)
  local languageCode = type(info.language) == "string"
      and info.language ~= ""
      and tostring(info.language):upper():sub(1, 2)
    or nil
  local languageTooltipMarkup = nil
  if languageCode then
    if type(getLanguageTooltipMarkup) == "function" then
      local okMarkup, markup = pcall(getLanguageTooltipMarkup, languageCode)
      if okMarkup and type(markup) == "string" and markup ~= "" then
        languageTooltipMarkup = markup
      end
    end
    if not languageTooltipMarkup then
      local localeModule = addonTable and addonTable.Locale
      if type(localeModule) == "table" and type(localeModule.GetLanguageTooltipMarkup) == "function" then
        local okLocaleMarkup, localeMarkup = pcall(localeModule.GetLanguageTooltipMarkup, languageCode, nil)
        if okLocaleMarkup and type(localeMarkup) == "string" and localeMarkup ~= "" then
          languageTooltipMarkup = localeMarkup
        end
      end
    end
  end

  -- Only show rich tooltip when actual addon-synced data is present beyond name/key
  local hasRichInfo = (type(info.class) == "string" and info.class ~= "")
    or (type(info.spec) == "string" and info.spec ~= "")
    or (tonumber(info.ilvl) and tonumber(info.ilvl) > 0)
    or (tonumber(info.rio) and tonumber(info.rio) > 0)
    or (tonumber(lastRunDps) and tonumber(lastRunDps) > 0)
    or lastRunKicks ~= nil
    or (type(deathSummary) == "table" and tonumber(deathSummary.count) and tonumber(deathSummary.count) > 0)
    or rosterBonusTooltipLine ~= nil
    or (unitLevel and unitLevel > 0)
    or (languageCode and languageCode ~= "")
    or syncSummary ~= nil
    or syncHelloInfo ~= nil
  if not hasRichInfo then
    return false
  end

  local syncDebugEnabled = IsSyncDebugTooltipEnabled()

  local tooltip = AnchorRosterHoverTooltip(tooltipFrame, anchorFrame)
  if type(tooltip) ~= "table" or type(tooltip.SetText) ~= "function" then
    return false
  end

  local classColors = rawget(_G, "RAID_CLASS_COLORS")
  local classColor = classColors and info.class and classColors[info.class]
  local titleText
  if classColor then
    local r = math.floor((classColor.r or 1) * 255)
    local g = math.floor((classColor.g or 1) * 255)
    local b = math.floor((classColor.b or 1) * 255)
    titleText = string.format("|cff%02x%02x%02x%s|r", r, g, b, name)
  else
    titleText = name
  end
  tooltip:SetText(titleText, 1, 1, 1)

  if type(tooltip.AddLine) == "function" then
    local realm = type(info.realm) == "string" and info.realm ~= "" and info.realm or nil
    if realm then
      tooltip:AddLine(realm, 0.7, 0.7, 0.7)
    end
    local Lrow = type(getL) == "function" and getL() or {}
    if unitLevel then
      local fmt = type(Lrow.TOOLTIP_LEVEL_FMT) == "string" and Lrow.TOOLTIP_LEVEL_FMT or "Level: %s"
      tooltip:AddLine(string.format(fmt, tostring(unitLevel)), 0.9, 0.9, 0.9)
    end
    if languageTooltipMarkup and languageTooltipMarkup ~= "" then
      tooltip:AddLine(languageTooltipMarkup, 0.9, 0.9, 0.9)
    end
    if className then
      local fmt = type(Lrow.TOOLTIP_CLASS_FMT) == "string" and Lrow.TOOLTIP_CLASS_FMT or "Class: %s"
      tooltip:AddLine(string.format(fmt, className), 0.9, 0.9, 0.9)
    elseif type(info.spec) == "string" and info.spec ~= "" then
      tooltip:AddLine(info.spec, 0.9, 0.9, 0.9)
    end
    if rosterBonusTooltipLine then
      tooltip:AddLine(rosterBonusTooltipLine, 0.2, 1, 0.2)
    end
    if info.ilvl then
      local fmt = type(Lrow.TOOLTIP_ILVL_FMT) == "string" and Lrow.TOOLTIP_ILVL_FMT or "iLvl: %s"
      local ilvlText = tostring(math.floor(tonumber(info.ilvl) or 0))
      local roster = addonTable.Roster
      if type(roster) == "table" and type(roster.ColorizeItemLevelText) == "function" then
        ilvlText = roster.ColorizeItemLevelText(info.ilvl, ilvlText)
      end
      tooltip:AddLine(string.format(fmt, ilvlText), 0.9, 0.9, 0.9)
    end
    if info.rio then
      local fmt = type(Lrow.TOOLTIP_RIO_FMT) == "string" and Lrow.TOOLTIP_RIO_FMT or "Rio: %s"
      local rioText = tostring(math.floor(tonumber(info.rio) or 0))
      local roster = addonTable.Roster
      if type(roster) == "table" and type(roster.ColorizeScoreText) == "function" then
        rioText = roster.ColorizeScoreText(tonumber(info.rio), rioText)
      end
      tooltip:AddLine(string.format(fmt, rioText), 0.9, 0.9, 0.9)
    end
    local deathCount = type(deathSummary) == "table" and tonumber(deathSummary.count) or nil
    if deathCount and deathCount > 0 then
      local fmt = type(Lrow.TOOLTIP_DEATH_COUNT_FMT) == "string" and Lrow.TOOLTIP_DEATH_COUNT_FMT or "Deaths: %d"
      tooltip:AddLine(string.format(fmt, math.floor(deathCount)), 1, 0.38, 0.38)
    end
    -- Multi-kick extras (Demo Warlock Inner Demons, Prot Pala Avenger's Shield etc.).
    -- Only rendered when at least one extra is on cooldown -- the primary kick
    -- already shows in the dedicated Kick column. C_Spell.GetSpellName drives
    -- the label per-spellID; falls back to the numeric ID if name lookup fails.
    if type(info.syncKickExtras) == "table" then
      local extrasHeader = type(Lrow.TOOLTIP_KICK_EXTRAS_HEADER) == "string" and Lrow.TOOLTIP_KICK_EXTRAS_HEADER
        or "Extra kicks:"
      local renderedHeader = false
      local C_Spell_ref = rawget(_G, "C_Spell")
      local getSpellName = type(C_Spell_ref) == "table"
          and type(C_Spell_ref.GetSpellName) == "function"
          and C_Spell_ref.GetSpellName
        or nil
      local extraEntries = {}
      for spellID, data in pairs(info.syncKickExtras) do
        local remain = type(data) == "table" and tonumber(data.cooldownRemain) or nil
        if remain and remain > 0 then
          extraEntries[#extraEntries + 1] = {
            spellID = tonumber(spellID),
            remain = remain,
          }
        end
      end
      table.sort(extraEntries, function(a, b)
        return (a.spellID or 0) < (b.spellID or 0)
      end)
      for _, entry in ipairs(extraEntries) do
        local spellID = entry.spellID
        local remain = entry.remain
        if spellID and remain then
          local spellName = nil
          if getSpellName then
            local okName, resolvedName = pcall(getSpellName, spellID)
            if okName and type(resolvedName) == "string" and resolvedName ~= "" then
              spellName = resolvedName
            end
          end
          spellName = spellName or ("Spell " .. tostring(spellID))
          if not renderedHeader then
            tooltip:AddLine(extrasHeader, 0.95, 0.7, 0.4)
            renderedHeader = true
          end
          -- i18n-ok: spellName is auto-translated by Blizzard's GetSpellName
          local lineText = string.format("  %s: %ds", spellName, math.ceil(remain))
          tooltip:AddLine(lineText, 0.9, 0.85, 0.7)
        end
      end
    end
    if syncSummary then
      local L = type(getL) == "function" and getL() or {}
      local intervalLabel = type(L.TOOLTIP_SYNC_FRESHNESS) == "string" and L.TOOLTIP_SYNC_FRESHNESS
        or "Sync interval: %s"
      local sourceLabel = type(L.TOOLTIP_SYNC_SOURCE) == "string" and L.TOOLTIP_SYNC_SOURCE or "Source: %s"
      local intervalSeconds = tonumber(syncSummary.intervalSeconds)
      local intervalText = intervalSeconds and FormatSyncAge(intervalSeconds) or nil
      if intervalText then
        tooltip:AddLine(string.format(intervalLabel, intervalText), 0.4, 0.8, 1)
      end
      if type(syncSummary.source) == "string" and syncSummary.source ~= "" then
        tooltip:AddLine(string.format(sourceLabel, syncSummary.source), 0.4, 0.8, 1)
      end
    end
    if syncHelloInfo and type(syncHelloInfo.addonVersion) == "string" and syncHelloInfo.addonVersion ~= "" then
      local L = type(getL) == "function" and getL() or {}
      local versionLabel = type(L.TOOLTIP_SYNC_VERSION) == "string" and L.TOOLTIP_SYNC_VERSION or "Client version: %s"
      local okFormatted, versionText = pcall(string.format, versionLabel, syncHelloInfo.addonVersion)
      if not okFormatted or type(versionText) ~= "string" or versionText == "" then
        versionText = string.format("Client version: %s", syncHelloInfo.addonVersion)
      end
      tooltip:AddLine(versionText, 0.65, 0.85, 1)
    end
    if syncDebugEnabled then
      local debugHeader = type(Lrow.TOOLTIP_SYNC_DEBUG_HEADER) == "string" and Lrow.TOOLTIP_SYNC_DEBUG_HEADER
        or "Sync debug"
      local currentStamp = GetCurrentSyncTimestamp()
      tooltip:AddLine(debugHeader, 0.5, 0.75, 1)
      for _, field in ipairs({
        { "TOOLTIP_SYNC_DEBUG_HELLO", syncHelloInfo, "Hello" },
        { "TOOLTIP_SYNC_DEBUG_KEY", syncKeyInfo, "Key" },
        { "TOOLTIP_SYNC_DEBUG_STATS", syncStatsInfo, "Stats" },
        { "TOOLTIP_SYNC_DEBUG_DPS", syncDpsInfo, "DPS" },
        { "TOOLTIP_SYNC_DEBUG_LOC", syncLocInfo, "Loc" },
      }) do
        local label = type(Lrow[field[1]]) == "string" and Lrow[field[1]] or field[3]
        local text = FormatSyncDebugField(label, field[2], currentStamp)
        if text then
          tooltip:AddLine(text, 0.6, 0.78, 1)
        end
      end
    end
    local keyMapID = tonumber(info.keyMapID)
    local keyLevel = tonumber(info.keyLevel)
    if keyMapID and keyMapID > 0 and keyLevel and keyLevel > 0 then
      local dungeonName = type(getDungeonName) == "function" and getDungeonName(keyMapID) or nil
      if type(dungeonName) ~= "string" or dungeonName == "" then
        dungeonName = type(getDungeonShortCode) == "function" and getDungeonShortCode(keyMapID) or nil
      end
      if type(dungeonName) ~= "string" or dungeonName == "" then
        dungeonName = "?"
      end
      local fmt = type(Lrow.TOOLTIP_KEY_FMT) == "string" and Lrow.TOOLTIP_KEY_FMT or "Key: %s +%d"
      tooltip:AddLine(string.format(fmt, tostring(dungeonName), keyLevel), 1, 0.85, 0)
    end

    local L = type(getL) == "function" and getL() or {}
    if lastRunDps and lastRunDps > 0 then
      local label = type(L.TOOLTIP_LAST_RUN_DPS) == "string" and L.TOOLTIP_LAST_RUN_DPS or "Last run DPS: %s"
      local formattedDps = FormatCompactTooltipNumber(lastRunDps) or tostring(math.floor(lastRunDps + 0.5))
      tooltip:AddLine(string.format(label, formattedDps), 0.4, 0.8, 1)
    end
    local rosterInternal = addonTable._RosterInternal
    local isKickUnknown = type(rosterInternal) == "table" and rosterInternal.IsKickUnknown or nil
    if (not lastRunKicks or lastRunKicks.live == true) and isKickUnknown and isKickUnknown(info) then
      local label = type(L.TOOLTIP_KICK_UNKNOWN) == "string" and L.TOOLTIP_KICK_UNKNOWN
        or "Kick ?: unknown, no live data from this player"
      tooltip:AddLine(label, 0.6, 0.66, 0.74)
    end
    -- Run kicks (rule 238): own casts and landed interrupts of the last run,
    -- plus the own missed kicks when that client counted them (rule 240).
    if lastRunKicks then
      local landed = math.floor(lastRunKicks.landed)
      if lastRunKicks.live == true then
        -- Rule 245: the running key's landed kicks, read between pulls.
        local label = type(L.TOOLTIP_LIVE_KICKS_LANDED) == "string" and L.TOOLTIP_LIVE_KICKS_LANDED
          or "Kicks this key: %d landed"
        tooltip:AddLine(string.format(label, landed), 0.4, 0.8, 1)
      elseif type(lastRunKicks.cast) == "number" and type(lastRunKicks.missed) == "number" then
        local label = type(L.TOOLTIP_LAST_RUN_KICKS_MISSED) == "string" and L.TOOLTIP_LAST_RUN_KICKS_MISSED
          or "Kicks last run: %d cast, %d landed, %d missed"
        tooltip:AddLine(
          string.format(label, math.floor(lastRunKicks.cast), landed, math.floor(lastRunKicks.missed)),
          0.4,
          0.8,
          1
        )
      elseif type(lastRunKicks.cast) == "number" then
        local label = type(L.TOOLTIP_LAST_RUN_KICKS) == "string" and L.TOOLTIP_LAST_RUN_KICKS
          or "Kicks last run: %d cast, %d landed"
        tooltip:AddLine(string.format(label, math.floor(lastRunKicks.cast), landed), 0.4, 0.8, 1)
      else
        local label = type(L.TOOLTIP_LAST_RUN_KICKS_LANDED) == "string" and L.TOOLTIP_LAST_RUN_KICKS_LANDED
          or "Kicks last run: %d landed"
        tooltip:AddLine(string.format(label, landed), 0.4, 0.8, 1)
      end
    end
  end

  -- Defensives block (rule 269): only while the cell replaces the DPS column.
  local defensiveCell = addonTable.RosterDefensiveCell
  if type(defensiveCell) == "table" and type(defensiveCell.AppendTooltip) == "function" then
    defensiveCell.AppendTooltip(tooltip, info, getL, unit)
  end

  if type(tooltip.Show) == "function" then
    tooltip:Show()
  end
  return true
end
RI.ShowRosterInfoTooltip = ShowRosterInfoTooltip

-- Dedup state for the language flag line, keyed by the tooltip frame.
--
-- This used to live as a `_isiLiveLanguageFlagUnit` field written straight onto
-- Blizzard's GameTooltip. Writing our own fields onto a Blizzard frame taints
-- it, and in 12.x that taint resurfaces much later inside Blizzard's own widget
-- layout as "attempt to compare a secret number value (execution tainted by
-- 'isiLive')" -- reported from whatever unrelated addon happened to hide the
-- tooltip next. An external table keyed by the frame keeps the same dedup
-- behavior without mutating anything we do not own; MobTooltip already tracks
-- its append state this way. Weak keys so a tooltip frame is never held alive
-- by this table alone.
local languageFlagKeyByTooltip = setmetatable({}, { __mode = "k" })
-- TEST-ONLY EXPORT (module-boundary exception per CLAUDE.md): production never
-- reads this; the weak table above is the tests' only observable surface.
RI.LanguageFlagKeyByTooltip = languageFlagKeyByTooltip

local function AppendBlizzardUnitLanguageLine(
  tooltip,
  unit,
  getUnitNameAndRealm,
  getUnitServerLanguage,
  getRealmInfoLib,
  getLanguageTooltipMarkup,
  tooltipData,
  preferTooltipDataOnly
)
  if type(tooltip) ~= "table" then
    return false
  end
  if RI._blizzardUnitLanguageTooltipEnabled == false then
    return false
  end

  local resolvedUnit = ResolveBlizzardTooltipUnit(tooltip, unit, tooltipData, preferTooltipDataOnly)
  local languageTag = nil
  local languageKey = nil

  local tooltipLanguageTag = ResolveBlizzardTooltipLanguageTagFromTooltipData(tooltipData, getRealmInfoLib)
  if type(tooltipLanguageTag) == "string" and tooltipLanguageTag ~= "" then
    languageTag = tooltipLanguageTag
  end

  if not languageTag and type(resolvedUnit) == "string" then
    local unitExists = rawget(_G, "UnitExists")
    if type(unitExists) == "function" then
      local okExists, exists = pcall(unitExists, resolvedUnit)
      if okExists and not IsSecretValue(exists) and exists == true then
        local unitIsPlayer = rawget(_G, "UnitIsPlayer")
        local okPlayer, isPlayer = true, true
        if type(unitIsPlayer) == "function" then
          okPlayer, isPlayer = pcall(unitIsPlayer, resolvedUnit)
        end

        if okPlayer and not IsSecretValue(isPlayer) and isPlayer == true then
          local unitGUIDFn = rawget(_G, "UnitGUID")
          local realmInfoLib = type(getRealmInfoLib) == "function" and getRealmInfoLib() or nil
          if
            type(realmInfoLib) == "table"
            and type(realmInfoLib.GetRealmInfoByGUID) == "function"
            and type(unitGUIDFn) == "function"
          then
            local okGuid, unitGUID = pcall(unitGUIDFn, resolvedUnit)
            if okGuid and not IsSecretValue(unitGUID) and type(unitGUID) == "string" then
              local guidLanguageTag = ResolveBlizzardTooltipLanguageTagFromTooltipData({
                guid = unitGUID,
                isPlayer = true,
              }, getRealmInfoLib)
              if type(guidLanguageTag) == "string" and guidLanguageTag ~= "" then
                languageTag = guidLanguageTag
              end
            end
          end

          if not languageTag then
            if type(getUnitNameAndRealm) ~= "function" or type(getUnitServerLanguage) ~= "function" then
              return false
            end

            local okNameRealm, _, realm = pcall(getUnitNameAndRealm, resolvedUnit)
            if okNameRealm then
              local okLanguage, resolvedLanguageTag = pcall(getUnitServerLanguage, resolvedUnit, realm)
              if okLanguage and type(resolvedLanguageTag) == "string" and resolvedLanguageTag ~= "" then
                languageTag = resolvedLanguageTag
                languageKey = resolvedLanguageTag
              end
            end
          end
        end
      end
    end
  end

  -- "??" is the locale module's "no tag" answer (unknown realm): no line.
  if type(languageTag) ~= "string" or languageTag == "" or languageTag == "??" then
    return false
  end

  if preferTooltipDataOnly then
    local tooltipDataInstanceID = tonumber(addonTable.Validators.ReadPlainField(tooltipData, "dataInstanceID"))
    languageKey = tooltipDataInstanceID or languageTag
  elseif languageKey == nil then
    languageKey = languageTag
  end

  if languageFlagKeyByTooltip[tooltip] == languageKey then
    return false
  end

  local languageMarkup = nil
  if type(getLanguageTooltipMarkup) == "function" then
    local okMarkup, markup = pcall(getLanguageTooltipMarkup, languageTag)
    if okMarkup and type(markup) == "string" and markup ~= "" then
      languageMarkup = markup
    end
  end
  if not languageMarkup then
    local localeModule = addonTable and addonTable.Locale
    if type(localeModule) == "table" and type(localeModule.GetLanguageTooltipMarkup) == "function" then
      local okLocaleMarkup, localeMarkup = pcall(localeModule.GetLanguageTooltipMarkup, languageTag, nil)
      if okLocaleMarkup and type(localeMarkup) == "string" and localeMarkup ~= "" then
        languageMarkup = localeMarkup
      end
    end
  end

  if not languageMarkup then
    return false
  end

  if type(tooltip.AddLine) ~= "function" then
    return false
  end

  languageFlagKeyByTooltip[tooltip] = languageKey
  tooltip:AddLine(languageMarkup, 0.9, 0.9, 0.9)
  -- TooltipDataHandlerMixin:InternalProcessInfo shows the tooltip after its post-calls.
  if not preferTooltipDataOnly and type(tooltip.Show) == "function" then
    tooltip:Show()
  end
  return true
end

local function RegisterBlizzardUnitLanguageTooltip(opts)
  opts = opts or {}
  if RI._blizzardUnitLanguageTooltipRegistered == true then
    return true
  end

  local getUnitNameAndRealm = opts.getUnitNameAndRealm
  local getUnitServerLanguage = opts.getUnitServerLanguage
  local getRealmInfoLib = opts.getRealmInfoLib
  local getLanguageTooltipMarkup = opts.getLanguageTooltipMarkup
  if type(getUnitNameAndRealm) ~= "function" or type(getUnitServerLanguage) ~= "function" then
    return false
  end

  local gameTooltip = rawget(_G, "GameTooltip")
  if type(gameTooltip) ~= "table" then
    return false
  end

  local hooksecurefunc = rawget(_G, "hooksecurefunc")
  if type(hooksecurefunc) ~= "function" then
    return false
  end

  if type(gameTooltip.HookScript) == "function" then
    gameTooltip:HookScript("OnTooltipCleared", function(self)
      languageFlagKeyByTooltip[self] = nil
    end)
  end

  local tooltipDataProcessor = rawget(_G, "TooltipDataProcessor")
  local enumRef = rawget(_G, "Enum")
  local tooltipDataType = type(enumRef) == "table" and enumRef.TooltipDataType or nil
  local registeredTooltipDataProcessor = false
  if
    type(tooltipDataProcessor) == "table"
    and type(tooltipDataProcessor.AddTooltipPostCall) == "function"
    and type(tooltipDataType) == "table"
    and tooltipDataType.Unit ~= nil
  then
    tooltipDataProcessor.AddTooltipPostCall(tooltipDataType.Unit, function(self, data)
      AppendBlizzardUnitLanguageLine(
        self,
        nil,
        getUnitNameAndRealm,
        getUnitServerLanguage,
        getRealmInfoLib,
        getLanguageTooltipMarkup,
        data,
        true
      )
    end)
    registeredTooltipDataProcessor = true
  end

  if not registeredTooltipDataProcessor then
    hooksecurefunc(gameTooltip, "SetUnit", function(self, unit)
      AppendBlizzardUnitLanguageLine(
        self,
        unit,
        getUnitNameAndRealm,
        getUnitServerLanguage,
        getRealmInfoLib,
        getLanguageTooltipMarkup
      )
    end)
  end

  RI._blizzardUnitLanguageTooltipEnabled = true
  RI._blizzardUnitLanguageTooltipRegistered = true
  return true
end
RI.RegisterBlizzardUnitLanguageTooltip = RegisterBlizzardUnitLanguageTooltip
RosterUI.RegisterBlizzardUnitLanguageTooltip = RegisterBlizzardUnitLanguageTooltip

function RI.SetTooltipFlagsEnabled(enabled)
  RI._blizzardUnitLanguageTooltipEnabled = enabled ~= false
end

function RosterUI.SetTooltipFlagsEnabled(enabled)
  RI.SetTooltipFlagsEnabled(enabled)
end

-- Expose pure formatters via _RosterInternal so tests can drive them
-- directly. The production code paths continue to use the local
-- references; assigning them is behaviour-neutral.
RI.IsSecretValue = IsSecretValue
RI.BuildFallbackTooltipPlayerName = BuildFallbackTooltipPlayerName
RI.FormatCompactTooltipNumber = FormatCompactTooltipNumber
RI.FormatSyncAge = FormatSyncAge
RI.FormatSyncDebugField = FormatSyncDebugField
RI.ResolveTooltipClassName = ResolveTooltipClassName
