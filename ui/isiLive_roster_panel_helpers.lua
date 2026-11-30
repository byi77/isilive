local _, addonTable = ...
addonTable = addonTable or {}

local RI = addonTable._RosterInternal or {}
addonTable._RosterInternal = RI

local function ApplyFontStringSize(fontString, size)
  if fontString == nil then
    return
  end
  if type(fontString.GetFont) ~= "function" or type(fontString.SetFont) ~= "function" then
    return
  end

  local fontPath, _, fontFlags = fontString:GetFont()
  if type(fontPath) ~= "string" or fontPath == "" then
    return
  end

  local uiCommon = addonTable and addonTable.UICommon
  local requiredFontPath = type(uiCommon) == "table" and (uiCommon.GetRequiredFontPath or uiCommon.GetLocaleFontPath)
  local localeFontPath = type(requiredFontPath) == "function" and requiredFontPath() or nil
  fontString:SetFont(localeFontPath or fontPath, size, fontFlags)
end

local function FormatMplusTime(seconds)
  local abs = math.abs(seconds)
  local m = math.floor(abs / 60)
  local s = math.floor(abs % 60)
  return string.format("%d:%02d", m, s)
end

local function SetFontStringTextColorSafe(fontString, r, g, b)
  if fontString and type(fontString.SetTextColor) == "function" then
    fontString:SetTextColor(r, g, b)
  end
end

-- Design-aware token paint (rule 233). Bare UICommon stubs without the
-- design registry paint the token directly.
local function PaintToken(region, methodName, token, alpha)
  local uiCommon = addonTable.UICommon or {}
  if type(uiCommon.PaintToken) == "function" then
    return uiCommon.PaintToken(region, methodName, token, alpha)
  end
  local color = type(uiCommon.Colors) == "table" and uiCommon.Colors[token] or nil
  local method = type(region) == "table" and region[methodName] or nil
  if type(color) == "table" and type(method) == "function" then
    method(region, color[1], color[2], color[3], alpha or color[4] or 1)
  end
end

-- Public surface of RosterPanel.CreateController (ui/isiLive_roster_panel.lua);
-- declared here to keep that file inside its size budget.
---@class RosterPanelController
---@field GetRefreshButton fun(): table
---@field GetCountdownCancelButton fun(): table
---@field GetStatusLine fun(): table
---@field SetCountdownCancelText fun(text: string)
---@field TriggerShareKeysCooldown fun(seconds: number)
---@field GetShareKeysCooldownRemaining fun(): number
---@field GetShareKeysLocalCooldownRemaining fun(): number
---@field ClearShareKeysCooldown fun()
---@field ApplyLocalization fun()
---@field IsCollapsed fun(): boolean
---@field GetLayoutMode fun(): string
---@field RestoreSavedState fun()
---@field RefreshLayoutState fun()
---@field SetCollapseChangedHandler fun(handler: fun(isCollapsed: boolean))
---@field SetLayoutChangedHandler fun(handler: fun(layoutMode: string))
---@field UpdateLeaderButtons fun()
---@field ApplyPendingLeaderButtonUpdates fun()
---@field RenderRoster fun(roster: table)
---@field FlushHiddenRender fun()
---@field IsHiddenRenderPending fun(): boolean
---@field RefreshReadyCheckState fun(roster: table)
---@field RefreshSystemOptionToggles fun()
---@field RefreshKickColumn fun()
---@field SetCdController fun(ctrl: table)
---@field RefreshCdTracker fun()
---@field RefreshKillTrackRow fun()
---@field PlayKillTrackRunEnd fun(outcome: "timed"|"late"|"abandoned"|"left")
---@field ClearKillTrackRunEnd fun()
---@field MarkCdTrackerDirty fun()
---@field AttachRunFocus fun(runFocus: table): table

RI.ApplyFontStringSize = ApplyFontStringSize
RI.PaintToken = PaintToken
RI.FormatMplusTime = FormatMplusTime
RI.SetFontStringTextColorSafe = SetFontStringTextColorSafe

-- Run focus (rule 248, ui/isiLive_run_focus.lua): every layout pass and
-- roster render ends here, so its hide pass is the last writer.
function RI.RunFocusPass(ui)
  if type(ui) == "table" and type(ui.runFocus) == "table" then
    ui.runFocus.Pass()
  end
end

-- Layout lock (rule 249, user decision 2026-11-14): the main window always
-- uses the M+ layout. The mode buttons stay hidden, saved V / H / M values
-- resolve to M+, and the settings and Edit Mode layout choices are disabled.
-- The layout code stays; setting this flag to false brings the switching back.
RI.LAYOUT_LOCKED_TO_MPLUS = true

function RI.IsLayoutLocked()
  return RI.LAYOUT_LOCKED_TO_MPLUS ~= false
end

-- Every layout write goes through here (UpdateCollapseState, ApplyLayoutMode).
function RI.LockLayoutMode(layoutMode)
  if RI.IsLayoutLocked() then
    return "compact_main_horizontal"
  end
  return layoutMode
end
