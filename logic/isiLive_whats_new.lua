local _, addonTable = ...
addonTable = addonTable or {}

-- What's new (rule 256): one center notice card for the newest feature,
-- shown once shortly after login and then never again until a newer entry is
-- added. The seen state is the entry ID in IsiLiveDB.whatsNewSeen
-- (account-wide). Fresh installs see the card too.
--
-- Adding a feature notice: append an entry to WhatsNew.ENTRIES with a new,
-- unique `id` and its locale keys (all five languages). Only the last entry
-- is ever shown; older entries stay for the record and are never re-shown.
local WhatsNew = {}
addonTable.WhatsNew = WhatsNew

-- The time_pace_announce entry (rule 255) was withdrawn together with its
-- feature on 2026-11-21. Without an entry no card is shown.
WhatsNew.ENTRIES = {
  {
    id = "voice_announcements",
    titleKey = "WHATS_NEW_VOICE_TITLE",
    titleFallback = "Voice announcements", -- i18n-ok
    fields = {
      {
        labelKey = "WHATS_NEW_VOICE_WHAT_LABEL",
        labelFallback = "What", -- i18n-ok
        valueKey = "WHATS_NEW_VOICE_WHAT",
        valueFallback = "Alerts now speak instead of playing an effect.", -- i18n-ok
      },
      {
        labelKey = "WHATS_NEW_VOICE_CHANGE_LABEL",
        labelFallback = "Change", -- i18n-ok
        valueKey = "WHATS_NEW_VOICE_CHANGE",
        valueFallback = 'Turn off "Voice instead of effect" in the sound settings.', -- i18n-ok
      },
    },
  },
  -- Defensives column on by default (user decision 2026-12-04, rules 267-269).
  {
    id = "defensives_column",
    titleKey = "WHATS_NEW_DEFENSIVES_TITLE",
    titleFallback = "Defensives column", -- i18n-ok
    fields = {
      {
        labelKey = "WHATS_NEW_DEFENSIVES_WHAT_LABEL",
        labelFallback = "New", -- i18n-ok
        valueKey = "WHATS_NEW_DEFENSIVES_WHAT",
        valueFallback = "In a key the Def column replaces DPS: " -- i18n-ok
          .. "up to five defensives and externals per player.", -- i18n-ok
      },
      {
        labelKey = "WHATS_NEW_DEFENSIVES_SHOW_LABEL",
        labelFallback = "Reading", -- i18n-ok
        valueKey = "WHATS_NEW_DEFENSIVES_SHOW",
        valueFallback = "Bright = ready, grey with seconds = cooldown, blue frame = active. " -- i18n-ok
          .. "Blue-grey = estimate for players without isiLive.", -- i18n-ok
      },
      {
        labelKey = "WHATS_NEW_DEFENSIVES_RUN_FOCUS_LABEL",
        labelFallback = "Run focus", -- i18n-ok
        valueKey = "WHATS_NEW_DEFENSIVES_RUN_FOCUS",
        valueFallback = "Hidden while run focus is on; your defensives are still shared. " -- i18n-ok
          .. "Turn run focus off under Behavior to see the column.", -- i18n-ok
      },
      {
        labelKey = "WHATS_NEW_DEFENSIVES_CHANGE_LABEL",
        labelFallback = "Change", -- i18n-ok
        valueKey = "WHATS_NEW_DEFENSIVES_CHANGE",
        valueFallback = "Display > M+: Defensives column.", -- i18n-ok
      },
    },
  },
}

-- Delay after PLAYER_LOGIN, so the card does not land in the loading burst.
WhatsNew.LOGIN_DELAY_SECONDS = 8
-- How long the card stays (it can be closed earlier).
WhatsNew.DURATION_SECONDS = 60
-- While another notice holds the card or a key runs, the card waits: it
-- asks again every RETRY_SECONDS, at most RETRY_LIMIT times per session, and
-- stays pending (not seen) when it never got a free moment.
WhatsNew.RETRY_SECONDS = 30
WhatsNew.RETRY_LIMIT = 40

--- The newest entry, or nil when there is none.
function WhatsNew.GetLatest()
  return WhatsNew.ENTRIES[#WhatsNew.ENTRIES]
end

--- The entry still to show for `db`, or nil when it was seen already.
function WhatsNew.GetPending(db)
  local latest = WhatsNew.GetLatest()
  if type(latest) ~= "table" or type(latest.id) ~= "string" then
    return nil
  end
  if type(db) == "table" and db.whatsNewSeen == latest.id then
    return nil
  end
  return latest
end

local function Text(L, key, fallback)
  local value = type(L) == "table" and L[key] or nil
  return type(value) == "string" and value ~= "" and value or fallback
end

--- Center notice options for `entry` in the language of `L`.
function WhatsNew.BuildNoticeOptions(entry, L)
  local fields = {}
  for _, field in ipairs(entry.fields or {}) do
    -- Description values use the smaller compact field font.
    fields[#fields + 1] = {
      label = Text(L, field.labelKey, field.labelFallback),
      value = field.valueKey and Text(L, field.valueKey, field.valueFallback) or field.valueFallback,
      compact = true,
    }
  end
  return {
    noticeKind = "info",
    eyebrow = Text(L, "WHATS_NEW_EYEBROW", "What's new"),
    title = Text(L, entry.titleKey, entry.titleFallback),
    fields = fields,
  }
end

local function DefaultAfter(delay, fn)
  local timer = rawget(_G, "C_Timer")
  if type(timer) == "table" and type(timer.After) == "function" then
    timer.After(delay, fn)
    return
  end
  fn()
end

--- Creates the login hook.
-- @param deps table { getDB, getL, showCenterNotice, isBusy?, after? }
-- @return table { OnLogin, ShowPending }
function WhatsNew.Create(deps)
  deps = type(deps) == "table" and deps or {}
  local after = type(deps.after) == "function" and deps.after or DefaultAfter
  local scheduled = false
  local retries = 0
  local controller = {}

  local function IsBusy()
    if type(deps.isBusy) ~= "function" then
      return false
    end
    local ok, busy = pcall(deps.isBusy)
    return not ok or busy == true
  end

  --- Shows the pending card now and marks it seen. Returns true when shown.
  function controller.ShowPending()
    local db = type(deps.getDB) == "function" and deps.getDB() or nil
    local entry = WhatsNew.GetPending(db)
    if not entry or type(db) ~= "table" or type(deps.showCenterNotice) ~= "function" then
      return false
    end
    if IsBusy() then
      if retries < WhatsNew.RETRY_LIMIT then
        retries = retries + 1
        after(WhatsNew.RETRY_SECONDS, controller.ShowPending)
      end
      return false
    end
    local function Build()
      local L = type(deps.getL) == "function" and deps.getL() or nil
      local options = WhatsNew.BuildNoticeOptions(entry, L)
      -- A language switch rebuilds the open card in the new language.
      options.rebuild = function()
        return { durationSeconds = WhatsNew.DURATION_SECONDS, showOptions = Build() }
      end
      return options
    end
    deps.showCenterNotice(nil, WhatsNew.DURATION_SECONDS, nil, nil, Build())
    db.whatsNewSeen = entry.id
    return true
  end

  --- PLAYER_LOGIN: schedules the card once per session.
  function controller.OnLogin()
    if scheduled then
      return
    end
    scheduled = true
    after(WhatsNew.LOGIN_DELAY_SECONDS, controller.ShowPending)
  end

  return controller
end
