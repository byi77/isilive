-- Defensives column setting (rules 267-269), part of the display section: one
-- switch (Pattern C, default on since 2026-12-04) for the column, the DEF sync
-- between isiLive users and the estimate. It re-applies the runtime at once
-- (DefensiveRuntime.ApplySettings -> ctx.RefreshDefensiveTracker and a roster
-- render). While the run focus is on (it hides the roster in a key) the
-- column and the estimate are off; the checkbox keeps the stored choice and
-- stays usable (it still switches the DEF sync), and its description tells
-- the player that the column is hidden and the sync keeps running.
local _, addonTable = ...
addonTable = addonTable or {}

local SettingsDefensives = {}
addonTable.SettingsDefensives = SettingsDefensives

local CreateSettingsCheckbox = addonTable.SettingsControls.CreateSettingsCheckbox
local CreateChildSeparator = addonTable.SettingsControls.CreateChildSeparator

local OPTIONS = {
  {
    control = "defensiveTracker",
    field = "defensiveTrackerEnabled",
    labelKey = "SETTINGS_DEFENSIVE_TRACKER",
    label = "M+: Defensives column",
    descKey = "SETTINGS_DEFENSIVE_TRACKER_DESC",
    desc = "Shows the group's defensives and externals in the key instead of DPS, shares yours with "
      .. "isiLive users and estimates the others.",
  },
}
SettingsDefensives.OPTIONS = OPTIONS

-- Restore-defaults value (Pattern C, default on since 2026-12-04).
SettingsDefensives.DEFAULTS = {
  defensiveTrackerEnabled = true,
}

--- Runs the runtime refresh after a switch (no-op before the factory wired it).
function SettingsDefensives.ApplyRuntime()
  local runtime = addonTable.DefensiveRuntime
  if type(runtime) == "table" and type(runtime.ApplySettings) == "function" then
    pcall(runtime.ApplySettings)
  end
end

local function IsBlockedByRunFocus(db)
  local store = addonTable.DefensiveStore
  return type(store) == "table" and type(store.IsBlockedByRunFocus) == "function" and store.IsBlockedByRunFocus(db)
end

-- Literal Pattern A reads and writes per field (tools/check_settings_default_pattern.lua).
local READERS = {
  defensiveTrackerEnabled = function(db)
    return db.defensiveTrackerEnabled ~= false
  end,
}

local BLOCKED_DESC_KEYS = {
  defensiveTracker = {
    "SETTINGS_DEFENSIVE_TRACKER_RUN_FOCUS",
    "Run focus is on: the column is hidden in the key (the run focus hides the roster). "
      .. "Your defensives are still shared with isiLive users.",
  },
}

-- Built controls and the last labels, for the run focus switch elsewhere.
local built = { controls = nil, labels = nil }

local function ApplyState(control, option, labels, db)
  local blocked = IsBlockedByRunFocus(db) and BLOCKED_DESC_KEYS[option.control] ~= nil
  control.label:SetText(labels[option.labelKey] or option.label)
  if control.description and type(control.description.SetText) == "function" then
    local text = labels[option.descKey] or option.desc
    if blocked then
      local hint = BLOCKED_DESC_KEYS[option.control]
      text = labels[hint[1]] or hint[2]
    end
    control.description:SetText(text)
  end
  control.check:SetChecked(READERS[option.field](db))
end

local WRITERS = {
  defensiveTrackerEnabled = function(db, checked)
    db.defensiveTrackerEnabled = checked
  end,
}

--- Builds the block (separator + checkbox) into `controls`;
-- `describe(text)` returns the description options of the hosting section.
-- Returns the next yOffset.
function SettingsDefensives.Build(canvas, yOffset, labels, config, controls, describe)
  controls.defensiveSeparator, yOffset = CreateChildSeparator(canvas, yOffset)
  for _, option in ipairs(OPTIONS) do
    local checkbox
    checkbox, yOffset = CreateSettingsCheckbox(canvas, yOffset, labels[option.labelKey] or option.label, function()
      return READERS[option.field](config.getDB())
    end, function(checked)
      WRITERS[option.field](config.getDB(), checked == true)
      SettingsDefensives.ApplyRuntime()
    end, option.labelKey, describe(labels[option.descKey] or option.desc))
    controls[option.control] = checkbox
    ApplyState(checkbox, option, labels, config.getDB())
  end
  built.controls, built.labels = controls, labels
  return yOffset
end

--- Repaints labels, descriptions and states (language switch, reset).
function SettingsDefensives.Refresh(controls, labels, db)
  built.controls, built.labels = controls, labels
  for _, option in ipairs(OPTIONS) do
    local control = controls[option.control]
    if control then
      ApplyState(control, option, labels, db)
    end
  end
end

--- The run focus switched (settings checkbox or title-bar toggle): re-apply
-- the defensives runtime and repaint the checkbox when the panel is built.
function SettingsDefensives.OnRunFocusChanged()
  SettingsDefensives.ApplyRuntime()
  local db = rawget(_G, "IsiLiveDB")
  if built.controls and type(db) == "table" then
    SettingsDefensives.Refresh(built.controls, built.labels or {}, db)
  end
end
