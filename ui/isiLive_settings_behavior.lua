local _, addonTable = ...
addonTable = addonTable or {}

local SettingsBehavior = {}
addonTable.SettingsBehavior = SettingsBehavior

local CreateSectionHeader = addonTable.SettingsControls.CreateSectionHeader
local CreateSectionNote = addonTable.SettingsControls.CreateSectionNote
local CreateSettingsCheckbox = addonTable.SettingsControls.CreateSettingsCheckbox
local CreateSettingsOptionSelector = addonTable.SettingsControls.CreateSettingsOptionSelector
local DESCRIPTION_WIDTH = 620
local RUN_FOCUS_DESC_FALLBACK = "While a key runs, the M+ layout keeps only battle res, Bloodlust,"
  .. " the M+ timer and the killtracker; the rest slides away and returns a few seconds after the key ends."

local RUN_FOCUS_OOC_DESC_FALLBACK = "In a running key the full window opens 1.5 seconds after you leave combat"
  .. " and folds back to the run zone when the next fight starts."

local function NormalizeRunFocusAnchor(value)
  return value == "top" and "top" or "bottom"
end

local RUN_FOCUS_ANCHOR_OPTIONS = {
  { value = "bottom", labelKey = "SETTINGS_RUN_FOCUS_ANCHOR_BOTTOM", fallback = "Bottom", width = 80 },
  { value = "top", labelKey = "SETTINGS_RUN_FOCUS_ANCHOR_TOP", fallback = "Top", width = 80 },
}

-- Run focus anchor (rule 248): which window edge stays put while collapsed.
local function CreateRunFocusAnchorSelector(canvas, yOffset, labels, config)
  return CreateSettingsOptionSelector(
    canvas,
    yOffset,
    "SETTINGS_RUN_FOCUS_ANCHOR",
    labels.SETTINGS_RUN_FOCUS_ANCHOR or "Run focus edge",
    RUN_FOCUS_ANCHOR_OPTIONS,
    function()
      return labels
    end,
    function()
      return NormalizeRunFocusAnchor(config.getDB().runFocusAnchor)
    end,
    function(value)
      config.getDB().runFocusAnchor = NormalizeRunFocusAnchor(value)
      local runFocus = addonTable.RunFocus
      if type(runFocus) == "table" and type(runFocus.Refresh) == "function" then
        runFocus.Refresh()
      end
    end,
    NormalizeRunFocusAnchor,
    false,
    {
      descriptionKey = "SETTINGS_RUN_FOCUS_ANCHOR_DESC",
      descriptionText = labels.SETTINGS_RUN_FOCUS_ANCHOR_DESC
        or "Bottom: the window folds down onto the run zone. Top: the run zone moves up to the title bar.",
      descriptionWidth = DESCRIPTION_WIDTH,
      descriptionWordWrap = true,
    }
  )
end

local function DescriptionOptions(descriptionText)
  return {
    descriptionText = descriptionText,
    descriptionWidth = DESCRIPTION_WIDTH,
    descriptionWordWrap = true,
  }
end

local function SetDescription(control, text)
  if type(control) == "table" and control.description and type(control.description.SetText) == "function" then
    control.description:SetText(text or "")
  end
end

function SettingsBehavior.BuildSection(canvas, yOffset, labels, config, controls)
  controls.behaviorHeader, yOffset =
    CreateSectionHeader(canvas, yOffset, labels.SETTINGS_SECTION_BEHAVIOR or "Behavior")
  controls.behaviorHint, yOffset = CreateSectionNote(
    canvas,
    yOffset,
    labels.SETTINGS_SECTION_BEHAVIOR_HINT or "Sync, auto-open, combat, and raid handling."
  )
  if controls.behaviorHint then
    controls.behaviorHint._sectionKey = "SETTINGS_SECTION_BEHAVIOR"
  end

  controls.sync, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_SYNC_ENABLED or "Addon Sync",
    function()
      local db = config.getDB()
      return db.syncEnabled ~= false
    end,
    function(checked)
      local db = config.getDB()
      db.syncEnabled = checked
      if type(config.onSyncToggle) == "function" then
        config.onSyncToggle(checked)
      end
    end,
    "SETTINGS_SYNC_ENABLED",
    DescriptionOptions(
      labels.SETTINGS_SYNC_ENABLED_DESC
        or "Shares key, roster, target, DPS, location, and kick data with isiLive group members."
    )
  )

  controls.lockMainFramePosition, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_LOCK_MAIN_FRAME_POSITION or "Lock main frame position",
    function()
      local db = config.getDB()
      return db.lockMainFramePosition ~= false
    end,
    function(checked)
      local db = config.getDB()
      db.lockMainFramePosition = checked
      if type(config.onMainFramePositionLockToggle) == "function" then
        config.onMainFramePositionLockToggle(checked)
      end
    end,
    "SETTINGS_LOCK_MAIN_FRAME_POSITION",
    DescriptionOptions(
      labels.SETTINGS_LOCK_MAIN_FRAME_POSITION_DESC
        or "Prevents dragging the main isiLive window and keeps the saved position unchanged."
    )
  )

  -- Blizzard Edit Mode (rule 243, Pattern A): acts at once; off = no
  -- per-layout profile and no isiLive element in the Edit Mode.
  controls.editModeIntegration, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_EDIT_MODE or "Show in Blizzard's Edit Mode",
    function()
      local db = config.getDB()
      return db.editModeIntegration ~= false
    end,
    function(checked)
      local db = config.getDB()
      db.editModeIntegration = checked
    end,
    "SETTINGS_EDIT_MODE",
    DescriptionOptions(
      labels.SETTINGS_EDIT_MODE_DESC
        or "Main window in Blizzard's Edit Mode; position, scale and layout per Edit Mode layout."
    )
  )

  controls.combatFadeMM, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_COMBAT_FADE_MM or "Fade out in Combat (M2 only)",
    function()
      local db = config.getDB()
      return db.combatFadeMM == true
    end,
    function(checked)
      local db = config.getDB()
      db.combatFadeMM = checked
      if type(config.onCombatFadeMMToggle) == "function" then
        config.onCombatFadeMMToggle(checked)
      end
    end,
    "SETTINGS_COMBAT_FADE_MM",
    DescriptionOptions(
      labels.SETTINGS_COMBAT_FADE_MM_DESC
        or "Fades the M+ layout during combat so nameplates and the dungeon view stay clear."
    )
  )

  -- Group the four auto-show/hide triggers together with an explanatory note.
  -- They are evaluated independently; multiple can be active at once.
  controls.autoTriggersNote, yOffset = CreateSectionNote(
    canvas,
    yOffset,
    labels.SETTINGS_AUTO_TRIGGERS_NOTE or "Automatic show/hide: each trigger below is independent. Hover for details."
  )
  if controls.autoTriggersNote then
    controls.autoTriggersNote._sectionKey = "SETTINGS_AUTO_TRIGGERS_NOTE"
  end

  controls.autoShowStartup, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_AUTO_SHOW_MAIN_FRAME_ON_STARTUP or "Show on Login / Reload",
    function()
      local db = config.getDB()
      return db.autoShowMainFrameOnStartup ~= false
    end,
    function(checked)
      local db = config.getDB()
      db.autoShowMainFrameOnStartup = checked
      if type(config.onAutoShowMainFrameOnStartupToggle) == "function" then
        config.onAutoShowMainFrameOnStartupToggle(checked)
      end
    end,
    "SETTINGS_AUTO_SHOW_MAIN_FRAME_ON_STARTUP",
    DescriptionOptions(
      labels.SETTINGS_AUTO_SHOW_MAIN_FRAME_ON_STARTUP_DESC
        or "Opens isiLive automatically after login or UI reload unless raid mode blocks it."
    )
  )

  controls.autoOpen, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_AUTO_OPEN_QUEUE or "Auto-Open on M+ Queue",
    function()
      local db = config.getDB()
      return db.autoOpenOnQueue ~= false
    end,
    function(checked)
      local db = config.getDB()
      db.autoOpenOnQueue = checked
      if type(config.onAutoOpenQueueToggle) == "function" then
        config.onAutoOpenQueueToggle(checked)
      end
    end,
    "SETTINGS_AUTO_OPEN_QUEUE",
    DescriptionOptions(
      labels.SETTINGS_AUTO_OPEN_QUEUE_DESC or "Opens isiLive automatically when you join a Mythic+ Group Finder queue."
    )
  )

  controls.autoOpenKeyEnd, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_AUTO_OPEN_MAIN_FRAME_ON_KEY_END or "Auto-Open on Key End",
    function()
      local db = config.getDB()
      return db.autoOpenMainFrameOnKeyEnd ~= false
    end,
    function(checked)
      local db = config.getDB()
      db.autoOpenMainFrameOnKeyEnd = checked
      if type(config.onAutoOpenMainFrameOnKeyEndToggle) == "function" then
        config.onAutoOpenMainFrameOnKeyEndToggle(checked)
      end
    end,
    "SETTINGS_AUTO_OPEN_MAIN_FRAME_ON_KEY_END",
    DescriptionOptions(
      labels.SETTINGS_AUTO_OPEN_MAIN_FRAME_ON_KEY_END_DESC
        or "Reopens isiLive after a Mythic+ run ends while you are still grouped."
    )
  )

  controls.autoCloseOnKeyStart, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_AUTO_CLOSE_ON_KEY_START or "Auto-close when key starts",
    function()
      local db = config.getDB()
      return db.autoCloseOnKeyStart == true
    end,
    function(checked)
      local db = config.getDB()
      db.autoCloseOnKeyStart = checked
      if type(config.onAutoCloseOnKeyStartToggle) == "function" then
        config.onAutoCloseOnKeyStartToggle(checked)
      end
    end,
    "SETTINGS_AUTO_CLOSE_ON_KEY_START",
    DescriptionOptions(
      labels.SETTINGS_AUTO_CLOSE_ON_KEY_START_DESC or "Closes the main window when a Mythic+ key starts."
    )
  )

  controls.runFocus, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_RUN_FOCUS_ENABLED or "Run focus during a key",
    function()
      local db = config.getDB()
      return db.runFocusEnabled == true
    end,
    function(checked)
      local db = config.getDB()
      db.runFocusEnabled = checked
      local runFocus = addonTable.RunFocus
      if type(runFocus) == "table" and type(runFocus.Refresh) == "function" then
        runFocus.Refresh()
      end
      -- The run focus switches the defensives column off and back on.
      local defensives = addonTable.SettingsDefensives
      if type(defensives) == "table" and type(defensives.OnRunFocusChanged) == "function" then
        defensives.OnRunFocusChanged()
      end
    end,
    "SETTINGS_RUN_FOCUS_ENABLED",
    DescriptionOptions(labels.SETTINGS_RUN_FOCUS_ENABLED_DESC or RUN_FOCUS_DESC_FALLBACK)
  )
  controls.runFocusAnchor, yOffset = CreateRunFocusAnchorSelector(canvas, yOffset, labels, config)
  controls.runFocusExpandOutOfCombat, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_RUN_FOCUS_OOC or "Run focus: open out of combat",
    function()
      return config.getDB().runFocusExpandOutOfCombat == true
    end,
    function(checked)
      config.getDB().runFocusExpandOutOfCombat = checked
      local runFocus = addonTable.RunFocus
      if type(runFocus) == "table" and type(runFocus.Refresh) == "function" then
        runFocus.Refresh()
      end
    end,
    "SETTINGS_RUN_FOCUS_OOC",
    DescriptionOptions(labels.SETTINGS_RUN_FOCUS_OOC_DESC or RUN_FOCUS_OOC_DESC_FALLBACK)
  )

  controls.autoCloseOnSoloChange, yOffset = CreateSettingsCheckbox(
    canvas,
    yOffset,
    labels.SETTINGS_AUTO_CLOSE_ON_SOLO_CHANGE or "Auto-close when leaving the group",
    function()
      local db = config.getDB()
      return db.autoCloseOnSoloChange == true
    end,
    function(checked)
      local db = config.getDB()
      db.autoCloseOnSoloChange = checked
      if type(config.onAutoCloseOnSoloChangeToggle) == "function" then
        config.onAutoCloseOnSoloChangeToggle(checked)
      end
    end,
    "SETTINGS_AUTO_CLOSE_ON_SOLO_CHANGE",
    DescriptionOptions(
      labels.SETTINGS_AUTO_CLOSE_ON_SOLO_CHANGE_DESC or "Closes the main window when you leave the group."
    )
  )

  -- Raid behaviour is a one-option future stub. Rendering it as a selector
  -- with a single button confuses users more than it informs them. Show a
  -- status note that explains the current always-hide behaviour instead;
  -- db.raidTransitionBehavior stays in the schema so the stub is still
  -- threaded through the runtime untouched.
  controls.raidBehaviorNote, yOffset = CreateSectionNote(
    canvas,
    yOffset,
    labels.SETTINGS_RAID_TRANSITION_NOTE or "Raid: main window hides automatically while in a raid group."
  )
  if controls.raidBehaviorNote then
    controls.raidBehaviorNote._sectionKey = "SETTINGS_RAID_TRANSITION_NOTE"
  end

  return yOffset
end

local function SetLocalizedText(control, labels, key, fallback)
  if control and type(control.SetText) == "function" then
    control:SetText(labels[key] or fallback)
  end
end

-- Raid opt-ins (rule 144). isiLive stays hard off in raids (rule 11); each
-- checkbox lifts that for exactly one sound alert. All are default-off, and
-- the alert's own sound setting in the Sounds section still applies.
local RAID_SOUND_OPT_INS = {
  {
    controlKey = "raidIncomingSummonSound",
    labelKey = "SETTINGS_RAID_SUMMON_SOUND",
    labelFallback = "Incoming summon alert in raids",
    descKey = "SETTINGS_RAID_SUMMON_SOUND_DESC",
    descFallback = "Also plays the incoming-summon alert and its 5-second repeat in raid groups.",
    read = function(db)
      return db.raidIncomingSummonSoundEnabled == true
    end,
    write = function(db, checked)
      db.raidIncomingSummonSoundEnabled = checked
    end,
  },
  {
    controlKey = "raidPetStuckSound",
    labelKey = "SETTINGS_RAID_PET_STUCK_SOUND",
    labelFallback = "Pet-stuck voice alert in raids",
    descKey = "SETTINGS_RAID_PET_STUCK_SOUND_DESC",
    descFallback = "Also plays the pet-stuck voice alert in raid groups.",
    read = function(db)
      return db.raidPetStuckSoundEnabled == true
    end,
    write = function(db, checked)
      db.raidPetStuckSoundEnabled = checked
    end,
  },
  {
    controlKey = "raidLeaderTransferSound",
    labelKey = "SETTINGS_RAID_LEADER_SOUND",
    labelFallback = "Lead-transfer alert in raids",
    descKey = "SETTINGS_RAID_LEADER_SOUND_DESC",
    descFallback = "Also plays the lead-transfer sound in raid groups when you become raid leader.",
    read = function(db)
      return db.raidLeaderTransferSoundEnabled == true
    end,
    write = function(db, checked)
      db.raidLeaderTransferSoundEnabled = checked
    end,
  },
}

function SettingsBehavior.BuildRaidSection(canvas, yOffset, labels, config, controls)
  controls.raidHeader, yOffset = CreateSectionHeader(canvas, yOffset, labels.SETTINGS_SECTION_RAID or "Raid")
  controls.raidHint, yOffset = CreateSectionNote(
    canvas,
    yOffset,
    labels.SETTINGS_SECTION_RAID_HINT
      or "isiLive stays off in raid groups. The alerts below can be turned on for raids individually."
  )
  if controls.raidHint then
    controls.raidHint._sectionKey = "SETTINGS_SECTION_RAID"
  end

  for _, optIn in ipairs(RAID_SOUND_OPT_INS) do
    controls[optIn.controlKey], yOffset = CreateSettingsCheckbox(
      canvas,
      yOffset,
      labels[optIn.labelKey] or optIn.labelFallback,
      function()
        return optIn.read(config.getDB())
      end,
      function(checked)
        optIn.write(config.getDB(), checked)
      end,
      optIn.labelKey,
      DescriptionOptions(labels[optIn.descKey] or optIn.descFallback)
    )
  end

  return yOffset
end

function SettingsBehavior.RefreshRaidControls(controls, labels, db)
  if controls.raidHeader then
    controls.raidHeader:SetText(labels.SETTINGS_SECTION_RAID or "Raid")
  end
  SetLocalizedText(
    controls.raidHint,
    labels,
    "SETTINGS_SECTION_RAID_HINT",
    "isiLive stays off in raid groups. The alerts below can be turned on for raids individually."
  )
  for _, optIn in ipairs(RAID_SOUND_OPT_INS) do
    local control = controls[optIn.controlKey]
    if control then
      control.label:SetText(labels[optIn.labelKey] or optIn.labelFallback)
      SetDescription(control, labels[optIn.descKey] or optIn.descFallback)
      control.check:SetChecked(optIn.read(db))
    end
  end
end

function SettingsBehavior.RefreshControls(controls, labels, db)
  if controls.behaviorHeader then
    controls.behaviorHeader:SetText(labels.SETTINGS_SECTION_BEHAVIOR or "Behavior")
  end
  SetLocalizedText(
    controls.behaviorHint,
    labels,
    "SETTINGS_SECTION_BEHAVIOR_HINT",
    "Sync, auto-open, combat, and raid handling."
  )
  SetLocalizedText(
    controls.autoTriggersNote,
    labels,
    "SETTINGS_AUTO_TRIGGERS_NOTE",
    "Automatic show/hide: each trigger below is independent."
  )
  SetLocalizedText(
    controls.raidBehaviorNote,
    labels,
    "SETTINGS_RAID_TRANSITION_NOTE",
    "Raid: main window hides automatically while in a raid group."
  )

  if controls.sync then
    controls.sync.label:SetText(labels.SETTINGS_SYNC_ENABLED or "Addon Sync")
    SetDescription(
      controls.sync,
      labels.SETTINGS_SYNC_ENABLED_DESC
        or "Shares key, roster, target, DPS, location, and kick data with isiLive group members."
    )
    controls.sync.check:SetChecked(db.syncEnabled ~= false)
  end
  if controls.autoOpen then
    controls.autoOpen.label:SetText(labels.SETTINGS_AUTO_OPEN_QUEUE or "Auto-Open on M+ Queue")
    SetDescription(
      controls.autoOpen,
      labels.SETTINGS_AUTO_OPEN_QUEUE_DESC or "Opens isiLive automatically when you join a Mythic+ Group Finder queue."
    )
    controls.autoOpen.check:SetChecked(db.autoOpenOnQueue ~= false)
  end
  if controls.autoCloseOnKeyStart then
    controls.autoCloseOnKeyStart.label:SetText(labels.SETTINGS_AUTO_CLOSE_ON_KEY_START or "Auto-close when key starts")
    SetDescription(
      controls.autoCloseOnKeyStart,
      labels.SETTINGS_AUTO_CLOSE_ON_KEY_START_DESC or "Closes the main window when a Mythic+ key starts."
    )
    controls.autoCloseOnKeyStart.check:SetChecked(db.autoCloseOnKeyStart == true)
  end
  if controls.runFocus then
    controls.runFocus.label:SetText(labels.SETTINGS_RUN_FOCUS_ENABLED or "Run focus during a key")
    SetDescription(controls.runFocus, labels.SETTINGS_RUN_FOCUS_ENABLED_DESC or RUN_FOCUS_DESC_FALLBACK)
    controls.runFocus.check:SetChecked(db.runFocusEnabled == true)
  end
  if controls.runFocusAnchor and type(controls.runFocusAnchor.UpdateHighlight) == "function" then
    controls.runFocusAnchor.UpdateHighlight()
  end
  if controls.runFocusExpandOutOfCombat then
    controls.runFocusExpandOutOfCombat.label:SetText(labels.SETTINGS_RUN_FOCUS_OOC or "Run focus: open out of combat")
    SetDescription(
      controls.runFocusExpandOutOfCombat,
      labels.SETTINGS_RUN_FOCUS_OOC_DESC or RUN_FOCUS_OOC_DESC_FALLBACK
    )
    controls.runFocusExpandOutOfCombat.check:SetChecked(db.runFocusExpandOutOfCombat == true)
  end
  if controls.autoCloseOnSoloChange then
    controls.autoCloseOnSoloChange.label:SetText(
      labels.SETTINGS_AUTO_CLOSE_ON_SOLO_CHANGE or "Auto-close when leaving the group"
    )
    SetDescription(
      controls.autoCloseOnSoloChange,
      labels.SETTINGS_AUTO_CLOSE_ON_SOLO_CHANGE_DESC or "Closes the main window when you leave the group."
    )
    controls.autoCloseOnSoloChange.check:SetChecked(db.autoCloseOnSoloChange == true)
  end
  if controls.lockMainFramePosition then
    controls.lockMainFramePosition.label:SetText(labels.SETTINGS_LOCK_MAIN_FRAME_POSITION or "Lock main frame position")
    SetDescription(
      controls.lockMainFramePosition,
      labels.SETTINGS_LOCK_MAIN_FRAME_POSITION_DESC
        or "Prevents dragging the main isiLive window and keeps the saved position unchanged."
    )
    controls.lockMainFramePosition.check:SetChecked(db.lockMainFramePosition ~= false)
  end
  if controls.editModeIntegration then
    controls.editModeIntegration.label:SetText(labels.SETTINGS_EDIT_MODE or "Show in Blizzard's Edit Mode")
    SetDescription(
      controls.editModeIntegration,
      labels.SETTINGS_EDIT_MODE_DESC
        or "Main window in Blizzard's Edit Mode; position, scale and layout per Edit Mode layout."
    )
    controls.editModeIntegration.check:SetChecked(db.editModeIntegration ~= false)
  end
  if controls.combatFadeMM then
    controls.combatFadeMM.label:SetText(labels.SETTINGS_COMBAT_FADE_MM or "Fade out in Combat (M2 only)")
    SetDescription(
      controls.combatFadeMM,
      labels.SETTINGS_COMBAT_FADE_MM_DESC
        or "Fades the M+ layout during combat so nameplates and the dungeon view stay clear."
    )
    controls.combatFadeMM.check:SetChecked(db.combatFadeMM == true)
  end
  if controls.autoShowStartup then
    controls.autoShowStartup.label:SetText(labels.SETTINGS_AUTO_SHOW_MAIN_FRAME_ON_STARTUP or "Show on Login / Reload")
    SetDescription(
      controls.autoShowStartup,
      labels.SETTINGS_AUTO_SHOW_MAIN_FRAME_ON_STARTUP_DESC
        or "Opens isiLive automatically after login or UI reload unless raid mode blocks it."
    )
    controls.autoShowStartup.check:SetChecked(db.autoShowMainFrameOnStartup ~= false)
  end
  if controls.autoOpenKeyEnd then
    controls.autoOpenKeyEnd.label:SetText(labels.SETTINGS_AUTO_OPEN_MAIN_FRAME_ON_KEY_END or "Auto-Open on Key End")
    SetDescription(
      controls.autoOpenKeyEnd,
      labels.SETTINGS_AUTO_OPEN_MAIN_FRAME_ON_KEY_END_DESC
        or "Reopens isiLive after a Mythic+ run ends while you are still grouped."
    )
    controls.autoOpenKeyEnd.check:SetChecked(db.autoOpenMainFrameOnKeyEnd ~= false)
  end
  if controls.raidBehavior then
    controls.raidBehavior.UpdateHighlight()
  end
end
