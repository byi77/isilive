local _, addonTable = ...

addonTable = addonTable or {}

-- Feature-tile body of the rich center notice (rule 256, the what's-new
-- card): a hero icon beside the headline with a subtitle below it, one tile
-- per feature (icon, accent title, wrapping description) and a primary
-- confirm button that closes the card. Every region is created on first use
-- and pooled on the notice state; HideAll clears them for every other card.
local NoticeFeatureTiles = {}
addonTable.NoticeFeatureTiles = NoticeFeatureTiles

local Colors = addonTable.UICommon and addonTable.UICommon.Colors or {}
local NoticeCommon = addonTable.NoticeCommon or {}
local IsSecretValue = addonTable.Validators and addonTable.Validators.IsSecretValue
  or function(_value)
    return false
  end

NoticeFeatureTiles.MAX_TILES = 6
NoticeFeatureTiles.FALLBACK_ICON = "Interface\\Icons\\INV_Misc_Note_01"

local HERO_ICON_SIZE = 42
local HERO_TEXT_GAP = 12
local SUBTITLE_GAP = 3
local TILE_GAP = 6
local TILE_PAD = 10
local TILE_ICON_SIZE = 34
local TILE_ICON_GAP = 12
local TILE_TITLE_GAP = 3
local TILE_ACCENT_WIDTH = 2
-- Tile title one step above its description (old label / compact value).
local TILE_TITLE_FONT_DELTA = 5
local TILE_BODY_FONT_DELTA = 3
local CONFIRM_WIDTH = 160
local CONFIRM_HEIGHT = 26
local CONFIRM_GAP = 12
-- Trims the default icon border, as the portal tiles do.
local ICON_TEXCOORD = { 0.07, 0.93, 0.07, 0.93 }

local TILE_BG = { 0.055, 0.08, 0.12, 0.92 }
local TILE_BORDER = { 0.32, 0.45, 0.6, 0.35 }
local TILE_ACCENT = Colors.ACCENT_NOTICE_TOP or { 0.24, 0.72, 1, 0.72 }
local TILE_TITLE_COLOR = Colors.LIGHT_BLUE_LEVEL_TEXT or { 0.65, 0.85, 1 }
local TILE_BODY_COLOR = { 0.84, 0.88, 0.94 }
local ICON_BORDER = Colors.BORDER_ACTION_PRIMARY or { 0.28, 0.68, 1, 0.72 }
local SUBTITLE_COLOR = Colors.TEXT_SUPPORTING or { 0.58, 0.65, 0.74 }

local function CallMethod(target, methodName, ...)
  local method = type(target) == "table" and target[methodName] or nil
  if type(method) == "function" then
    return method(target, ...)
  end
  return nil
end

local function SetText(fontString, text)
  if type(NoticeCommon.SetReadableText) == "function" then
    NoticeCommon.SetReadableText(fontString, text or "")
  else
    fontString:SetText(text or "")
  end
end

local function IncreaseFontSize(fontString, delta)
  if type(NoticeCommon.IncreaseFontSize) == "function" then
    NoticeCommon.IncreaseFontSize(fontString, delta)
  end
end

local function StringHeight(fontString)
  local ok, height = pcall(fontString.GetStringHeight, fontString)
  if not ok or IsSecretValue(height) then
    return 0
  end
  return tonumber(height) or 0
end

local function CreateText(parent, fontObject, color, fontDelta, wrap)
  local text = parent:CreateFontString(nil, "OVERLAY", fontObject)
  IncreaseFontSize(text, fontDelta)
  text:SetJustifyH("LEFT")
  text:SetJustifyV("TOP")
  text:SetWordWrap(wrap == true)
  text:SetTextColor(color[1], color[2], color[3], color[4] or 1)
  text:Hide()
  return text
end

local function CreateColorTexture(parent, layer, color)
  local texture = parent:CreateTexture(nil, layer)
  texture:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
  texture:Hide()
  return texture
end

-- Icon with a 1 px frame: the frame texture sits behind the icon, one pixel
-- larger on every side.
local function CreateFramedIcon(parent, size)
  local frameTexture = CreateColorTexture(parent, "BORDER", ICON_BORDER)
  local icon = parent:CreateTexture(nil, "ARTWORK")
  CallMethod(icon, "SetTexCoord", ICON_TEXCOORD[1], ICON_TEXCOORD[2], ICON_TEXCOORD[3], ICON_TEXCOORD[4])
  icon:SetSize(size, size)
  icon:Hide()
  return { icon = icon, frame = frameTexture, size = size }
end

local function PlaceFramedIcon(framed, parent, x, y, texture)
  framed.icon:SetTexture(texture or NoticeFeatureTiles.FALLBACK_ICON)
  framed.icon:ClearAllPoints()
  framed.icon:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -y)
  framed.icon:Show()
  framed.frame:ClearAllPoints()
  framed.frame:SetPoint("TOPLEFT", framed.icon, "TOPLEFT", -1, 1)
  framed.frame:SetPoint("BOTTOMRIGHT", framed.icon, "BOTTOMRIGHT", 1, -1)
  framed.frame:Show()
end

local function HideFramedIcon(framed)
  framed.icon:Hide()
  framed.frame:Hide()
end

-- ---------------------------------------------------------------------------
-- Hero (icon beside the headline, subtitle below it)
-- ---------------------------------------------------------------------------

local function EnsureHero(state)
  if not state.featureHero then
    state.featureHero = {
      framedIcon = CreateFramedIcon(state.frame, HERO_ICON_SIZE),
      subtitle = CreateText(state.frame, "GameFontHighlight", SUBTITLE_COLOR, 2, true),
    }
  end
  return state.featureHero
end

--- Lays out headline (state.titleText, text already set by the caller) and
--- the optional hero icon and subtitle from `topY`. Returns the block height.
function NoticeFeatureTiles.ApplyHero(state, payload, paddingX, topY, width)
  local title = state.titleText
  local hasIcon = type(payload.heroIcon) == "string" and payload.heroIcon ~= ""
  local hasSubtitle = type(payload.subtitle) == "string" and payload.subtitle ~= ""
  local hero = (hasIcon or hasSubtitle or state.featureHero) and EnsureHero(state) or nil
  local textX = paddingX + (hasIcon and (HERO_ICON_SIZE + HERO_TEXT_GAP) or 0)
  local textWidth = math.max(60, width - (textX - paddingX))

  title:SetWidth(textWidth)
  local blockHeight = StringHeight(title)
  if hasSubtitle then
    hero.subtitle:SetWidth(textWidth)
    SetText(hero.subtitle, payload.subtitle)
    blockHeight = blockHeight + SUBTITLE_GAP + StringHeight(hero.subtitle)
  elseif hero then
    hero.subtitle:Hide()
  end

  local height = hasIcon and math.max(HERO_ICON_SIZE, blockHeight) or blockHeight
  local textY = topY + math.floor((height - blockHeight) / 2)
  title:ClearAllPoints()
  title:SetPoint("TOPLEFT", state.frame, "TOPLEFT", textX, -textY)
  title:Show()
  if hasSubtitle then
    hero.subtitle:ClearAllPoints()
    hero.subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -SUBTITLE_GAP)
    hero.subtitle:Show()
  end
  if hasIcon then
    PlaceFramedIcon(
      hero.framedIcon,
      state.frame,
      paddingX,
      topY + math.floor((height - HERO_ICON_SIZE) / 2),
      payload.heroIcon
    )
  elseif hero then
    HideFramedIcon(hero.framedIcon)
  end
  return height
end

-- ---------------------------------------------------------------------------
-- Feature tiles
-- ---------------------------------------------------------------------------

local function CreateTile(frame)
  local tile = {
    bg = CreateColorTexture(frame, "BACKGROUND", TILE_BG),
    accent = CreateColorTexture(frame, "BORDER", TILE_ACCENT),
    edges = {},
    framedIcon = CreateFramedIcon(frame, TILE_ICON_SIZE),
    title = CreateText(frame, "GameFontNormal", TILE_TITLE_COLOR, TILE_TITLE_FONT_DELTA, false),
    body = CreateText(frame, "GameFontHighlight", TILE_BODY_COLOR, TILE_BODY_FONT_DELTA, true),
  }
  for index = 1, 4 do
    tile.edges[index] = CreateColorTexture(frame, "BORDER", TILE_BORDER)
  end
  return tile
end

local function HideTile(tile)
  for _, region in ipairs({
    tile.bg,
    tile.accent,
    tile.title,
    tile.body,
    tile.edges[1],
    tile.edges[2],
    tile.edges[3],
    tile.edges[4],
  }) do
    region:Hide()
  end
  HideFramedIcon(tile.framedIcon)
end

-- Background and 1 px outline of a tile from (left, top) with the given size.
local function PlaceTileSurface(tile, frame, left, top, width, height)
  tile.bg:ClearAllPoints()
  tile.bg:SetPoint("TOPLEFT", frame, "TOPLEFT", left, -top)
  tile.bg:SetSize(width, height)
  tile.bg:Show()
  local edges = {
    { left, top, width, 1 },
    { left, top + height - 1, width, 1 },
    { left, top, 1, height },
    { left + width - 1, top, 1, height },
  }
  for index, edge in ipairs(edges) do
    local texture = tile.edges[index]
    texture:ClearAllPoints()
    texture:SetPoint("TOPLEFT", frame, "TOPLEFT", edge[1], -edge[2])
    texture:SetSize(edge[3], edge[4])
    texture:Show()
  end
  tile.accent:ClearAllPoints()
  tile.accent:SetPoint("TOPLEFT", frame, "TOPLEFT", left, -top)
  tile.accent:SetSize(TILE_ACCENT_WIDTH, height)
  tile.accent:Show()
end

local function ApplyTile(tile, frame, feature, left, top, width)
  local textX = left + TILE_PAD + TILE_ICON_SIZE + TILE_ICON_GAP
  local textWidth = math.max(60, width - (textX - left) - TILE_PAD)
  tile.title:SetWidth(textWidth)
  SetText(tile.title, feature.title)
  tile.body:SetWidth(textWidth)
  SetText(tile.body, feature.text)
  local hasBody = type(feature.text) == "string" and feature.text ~= ""
  local textHeight = StringHeight(tile.title) + (hasBody and (TILE_TITLE_GAP + StringHeight(tile.body)) or 0)
  local height = math.ceil(math.max(TILE_ICON_SIZE, textHeight) + TILE_PAD * 2)

  PlaceTileSurface(tile, frame, left, top, width, height)
  PlaceFramedIcon(tile.framedIcon, frame, left + TILE_PAD, top + TILE_PAD, feature.icon)
  tile.title:ClearAllPoints()
  tile.title:SetPoint("TOPLEFT", frame, "TOPLEFT", textX, -(top + TILE_PAD))
  tile.title:Show()
  if hasBody then
    tile.body:ClearAllPoints()
    tile.body:SetPoint("TOPLEFT", tile.title, "BOTTOMLEFT", 0, -TILE_TITLE_GAP)
    tile.body:Show()
  else
    tile.body:Hide()
  end
  return height
end

--- Lays out one tile per feature from `topY` across `width`; returns the y
--- below the last tile. Features without a title are skipped.
function NoticeFeatureTiles.ApplyTiles(state, features, paddingX, topY, width)
  state.featureTiles = state.featureTiles or {}
  local pool = state.featureTiles
  local y = topY
  local used = 0
  for _, feature in ipairs(features) do
    if used >= NoticeFeatureTiles.MAX_TILES then
      break
    end
    if type(feature) == "table" and type(feature.title) == "string" and feature.title ~= "" then
      used = used + 1
      pool[used] = pool[used] or CreateTile(state.frame)
      if used > 1 then
        y = y + TILE_GAP
      end
      y = y + ApplyTile(pool[used], state.frame, feature, paddingX, y, width)
    end
  end
  for index = used + 1, #pool do
    HideTile(pool[index])
  end
  return y
end

-- ---------------------------------------------------------------------------
-- Confirm button
-- ---------------------------------------------------------------------------

--- Places the primary confirm button centered below `topY`; a click closes
--- the card through state.requestClose. Returns the y below the button.
function NoticeFeatureTiles.ApplyConfirm(state, label, topY)
  local UICommon = addonTable.UICommon
  if not state.featureConfirm and type(UICommon) == "table" and type(UICommon.CreateActionButton) == "function" then
    state.featureConfirm = UICommon.CreateActionButton(state.frame, {
      width = CONFIRM_WIDTH,
      height = CONFIRM_HEIGHT,
      role = "primary",
      fontObject = "GameFontHighlight",
    })
    if state.featureConfirm then
      state.featureConfirm:SetScript("OnClick", function()
        if type(state.requestClose) == "function" then
          state.requestClose()
        end
      end)
    end
  end
  local button = state.featureConfirm
  if not button then
    return topY
  end
  local y = topY + CONFIRM_GAP
  button:ClearAllPoints()
  button:SetPoint("TOP", state.frame, "TOP", 0, -y)
  if button._flatLabel then
    SetText(button._flatLabel, label)
  end
  CallMethod(button, "SetAvailabilityState", "available")
  button:Show()
  return y + CONFIRM_HEIGHT
end

--- Hides hero extras, tiles and the confirm button (every other card).
function NoticeFeatureTiles.HideAll(state)
  if state.featureHero then
    HideFramedIcon(state.featureHero.framedIcon)
    state.featureHero.subtitle:Hide()
  end
  for _, tile in ipairs(state.featureTiles or {}) do
    HideTile(tile)
  end
  if state.featureConfirm then
    state.featureConfirm:Hide()
  end
end

return NoticeFeatureTiles
