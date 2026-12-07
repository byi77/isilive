---@diagnostic disable: undefined-global, undefined-field
-- What's new (rule 256, logic/isiLive_whats_new.lua). The login flows boot
-- the real factory through the stress fixture and pump PLAYER_LOGIN through
-- the real gated dispatcher; the card is the real center notice.
local Fixture = dofile("testmodul/isilive_test_factory_fixture.lua")
local Stress = dofile("testmodul/isilive_test_mplus_stress_helpers.lua")

-- The login flows add this entry as the newest one right after login, so
-- they do not depend on the shipped cards.
local TITLE_EN = "New: test feature"
local EXAMPLE_LINE = "Example value of the test feature"
local TEST_ENTRY = {
  id = "test_feature",
  titleKey = "WHATS_NEW_TEST_TITLE",
  titleFallback = TITLE_EN,
  fields = {
    { labelFallback = "What", valueFallback = EXAMPLE_LINE }, -- i18n-ok
  },
}

-- ShowPending reads the list when the login timer fires, so an entry added
-- right after PLAYER_LOGIN is the one the real flow shows.
local function AddTestEntry(session)
  local entries = session.addon.WhatsNew.ENTRIES
  entries[#entries + 1] = TEST_ENTRY
end

local function ShownTexts(session)
  local texts = {}
  for _, frame in ipairs(session.frames) do
    for _, fontString in ipairs(frame._fontStrings or {}) do
      local text = type(fontString.GetText) == "function" and fontString:GetText() or nil
      if type(text) == "string" and text ~= "" then
        texts[text] = true
      end
    end
  end
  return texts
end

local function FindFontString(session, text)
  for _, frame in ipairs(session.frames) do
    for _, fontString in ipairs(frame._fontStrings or {}) do
      if type(fontString.GetText) == "function" and fontString:GetText() == text then
        return fontString
      end
    end
  end
  return nil
end

-- The mock client has no frame loop: play the OnUpdate scripts (the center
-- notice hides itself there once its time ran out).
local function Pump(session, seconds)
  local step = 0.5
  for _ = 1, math.floor(seconds / step) do
    for index = 1, #session.frames do
      local frame = session.frames[index]
      local onUpdate = frame.GetScript and frame:GetScript("OnUpdate")
      if onUpdate then
        onUpdate(frame, step)
      end
    end
    session.Advance(step)
  end
end

-- The simulation tablet and the DB schema are not part of the default fixture.
local FixtureWithTablet = {
  buildGlobals = Fixture.buildGlobals,
  moduleFiles = function()
    local files = Fixture.moduleFiles()
    table.insert(files, 1, "isiLive_simulation_tablet.lua")
    table.insert(files, 1, "isiLive_db_schema.lua")
    return files
  end,
}

-- Clicks a tablet action through its tab and its real button.
local function ClickTabletAction(session, id)
  local tablet = assert(session.runtime.simulationTabletController, "the tablet is open")
  local category
  for _, action in ipairs(tablet.actions) do
    if action.id == id then
      category = action.category or action.kind
    end
  end
  assert(category, "the tablet offers " .. id)
  for _, tab in ipairs(tablet.tabButtons) do
    if tab._isiLiveCategory == category then
      tab:GetScript("OnClick")(tab)
    end
  end
  local button
  for _, candidate in ipairs(tablet.buttons) do
    if candidate._isiLiveAction and candidate._isiLiveAction.id == id then
      button = candidate
    end
  end
  assert(button, "the tablet shows a button for " .. id)
  button:GetScript("OnClick")(button)
end

local function SeenBefore(id)
  return function(globals)
    globals.IsiLiveDB.whatsNewSeen = id
  end
end

return function(test, ctx)
  local Assert = ctx.assert
  local LoadAddonModules = ctx.load_modules

  test("WhatsNew shows the newest feature card once after login and marks it seen", function()
    Stress.WithParty(ctx, Fixture, function(session)
      local WhatsNew = session.addon.WhatsNew
      local db = session.globals.IsiLiveDB
      AddTestEntry(session)
      Assert.True(db.whatsNewSeen ~= WhatsNew.GetLatest().id, "the card is still pending right after login")
      Assert.Nil(ShownTexts(session)[TITLE_EN], "the card waits for the login delay")
      session.Advance(WhatsNew.LOGIN_DELAY_SECONDS)
      Assert.True(ShownTexts(session)[TITLE_EN] == true, "the card appears after the login delay")
      local label = FindFontString(session, "What")
      local value = FindFontString(session, EXAMPLE_LINE)
      Assert.NotNil(label, "the card shows the What label")
      Assert.NotNil(value, "the card shows the field value")
      local _, labelSize = label:GetFont()
      local _, valueSize = value:GetFont()
      Assert.True(valueSize < labelSize, "description values use the smaller compact font")
      Assert.Equal(db.whatsNewSeen, WhatsNew.GetLatest().id, "the shown card is marked seen")
    end)
  end)

  test("WhatsNew card shows hero, feature tiles and a confirm button that closes it", function()
    Stress.WithParty(ctx, Fixture, function(session)
      local WhatsNew = session.addon.WhatsNew
      local entry = WhatsNew.GetLatest()
      local options = WhatsNew.BuildNoticeOptions(entry, nil, "1.2.3")
      Assert.Equal(options.heroIcon, entry.icon, "the hero shows the entry icon")
      Assert.Equal(options.eyebrow, "What's new · 1.2.3", "the version follows the eyebrow")
      Assert.Equal(#options.features, #entry.fields, "one tile per field")
      for index, feature in ipairs(options.features) do
        Assert.Equal(feature.icon, entry.fields[index].icon or entry.icon, "each tile has an icon")
        Assert.Equal(feature.title, entry.fields[index].labelFallback, "the label is the tile title")
      end

      session.Advance(WhatsNew.LOGIN_DELAY_SECONDS)
      local notice = session.runtime.centerNotice
      Assert.True(notice.IsActive() == true, "the card is open")
      Assert.True(ShownTexts(session)["Here is what changed since last time."] == true, "the subtitle is shown")
      local confirm = nil
      for _, frame in ipairs(session.frames) do
        local label = frame._flatLabel
        if label and label:GetText() == "Got it!" then
          confirm = frame
        end
      end
      Assert.NotNil(confirm, "the card has the confirm button")
      confirm:GetScript("OnClick")(confirm)
      Assert.False(notice.IsActive() == true, "the confirm button closes the card")
    end)
  end)

  test("Simulation tablet F8 shows the what's new card without marking it seen and closes it again", function()
    Stress.WithParty(ctx, FixtureWithTablet, function(session)
      local WhatsNew = session.addon.WhatsNew
      local entry = WhatsNew.GetLatest()
      local db = session.globals.IsiLiveDB
      local notice = session.runtime.centerNotice
      -- The login card shows once and is closed before the demo starts.
      session.Advance(WhatsNew.LOGIN_DELAY_SECONDS + 1)
      notice.SetVisible(false)
      local seenBefore = db.whatsNewSeen
      session.globals.SlashCmdList.ISILIVE("testall")
      session.Advance(1)
      ClickTabletAction(session, "F8")
      Assert.True(notice.IsActive() == true, "F8 opens the card")
      Assert.True(ShownTexts(session)[entry.titleFallback] == true, "with the newest entry")
      Assert.True(ShownTexts(session)["Got it!"] == true, "and its confirm button")
      Assert.Equal(db.whatsNewSeen, seenBefore, "the preview leaves the seen ID alone")
      ClickTabletAction(session, "F8")
      Assert.False(notice.IsActive() == true, "a second click closes it")
    end)
  end)

  test("WhatsNew shows no card while the entry list is empty", function()
    Stress.WithParty(ctx, Fixture, function(session)
      local WhatsNew = session.addon.WhatsNew
      for index = #WhatsNew.ENTRIES, 1, -1 do
        WhatsNew.ENTRIES[index] = nil
      end
      Assert.Nil(WhatsNew.GetPending(session.globals.IsiLiveDB), "nothing is pending")
      session.Advance(WhatsNew.LOGIN_DELAY_SECONDS + 5)
      Assert.Nil(session.globals.IsiLiveDB.whatsNewSeen, "no card was shown or marked seen")
    end)
  end)

  test("WhatsNew stays silent after login when the newest card was seen", function()
    Stress.WithParty(ctx, Fixture, function(session)
      AddTestEntry(session)
      session.Advance(session.addon.WhatsNew.LOGIN_DELAY_SECONDS + 5)
      Assert.Nil(ShownTexts(session)[TITLE_EN], "a seen card never comes back")
    end, SeenBefore(TEST_ENTRY.id))
  end)

  test("WhatsNew ships the defensives column card in five languages", function()
    Stress.WithParty(ctx, Fixture, function(session)
      local entry = session.addon.WhatsNew.GetLatest()
      Assert.Equal(entry.id, "defensives_column", "the defensives card is the newest entry")
      session.Advance(session.addon.WhatsNew.LOGIN_DELAY_SECONDS)
      Assert.True(ShownTexts(session)[entry.titleFallback] == true, "the card appears after login")
      Assert.Equal(session.globals.IsiLiveDB.whatsNewSeen, entry.id, "and is marked seen")
      for _, locale in ipairs({ "enUS", "deDE", "frFR", "ruRU", "trTR" }) do
        local handle = assert(io.open("locale/isiLive_texts_" .. locale .. ".lua", "r"))
        local source = handle:read("*a")
        handle:close()
        local keys = { entry.titleKey }
        for _, field in ipairs(entry.fields) do
          keys[#keys + 1] = field.labelKey
          keys[#keys + 1] = field.valueKey
        end
        for _, key in ipairs(keys) do
          Assert.NotNil(source:find("  " .. key .. " = ", 1, true), locale .. " has " .. key)
        end
      end
    end)
  end)

  test("WhatsNew waits while another notice holds the card and shows afterwards", function()
    Stress.WithParty(ctx, Fixture, function(session)
      local WhatsNew = session.addon.WhatsNew
      AddTestEntry(session)
      session.runtime.ShowCenterNotice("Other notice", 45)
      session.Advance(WhatsNew.LOGIN_DELAY_SECONDS + 1)
      Assert.Nil(ShownTexts(session)[TITLE_EN], "the other notice keeps the card")
      Assert.True(ShownTexts(session)["Other notice"] == true, "and stays readable")
      Assert.True(session.globals.IsiLiveDB.whatsNewSeen ~= TEST_ENTRY.id, "still pending")
      Pump(session, 45 + WhatsNew.RETRY_SECONDS)
      Assert.True(ShownTexts(session)[TITLE_EN] == true, "the card follows once the card is free")
      Assert.Equal(session.globals.IsiLiveDB.whatsNewSeen, TEST_ENTRY.id, "and is marked seen")
    end)
  end)

  test("WhatsNew stays pending during a running key", function()
    local WhatsNew = LoadAddonModules({ "isiLive_whats_new.lua" }).WhatsNew
    WhatsNew.ENTRIES[#WhatsNew.ENTRIES + 1] = TEST_ENTRY
    local db, shown, waits = {}, 0, 0
    local busy = true
    local controller = WhatsNew.Create({
      getDB = function()
        return db
      end,
      showCenterNotice = function()
        shown = shown + 1
      end,
      isBusy = function()
        return busy
      end,
      after = function(_, fn)
        waits = waits + 1
        if waits <= WhatsNew.RETRY_LIMIT + 5 then
          fn()
        end
      end,
    })
    controller.OnLogin()
    Assert.Equal(shown, 0, "nothing during the key")
    Assert.Equal(waits, WhatsNew.RETRY_LIMIT + 1, "it asks again only up to the limit")
    Assert.Nil(db.whatsNewSeen, "and stays pending for the next session")
    busy = false
    Assert.True(controller.ShowPending(), "free again: shown")
    Assert.Equal(db.whatsNewSeen, TEST_ENTRY.id, "and marked seen")
  end)

  test("WhatsNew shows again only for a newer entry", function()
    local WhatsNew = LoadAddonModules({ "isiLive_whats_new.lua" }).WhatsNew
    local shown = {}
    WhatsNew.ENTRIES[#WhatsNew.ENTRIES + 1] = TEST_ENTRY
    local db = { whatsNewSeen = WhatsNew.GetLatest().id }
    local controller = WhatsNew.Create({
      getDB = function()
        return db
      end,
      getL = function()
        return { WHATS_NEW_EYEBROW = "Neu in isiLive", NEXT_TITLE = "Neu: X" }
      end,
      showCenterNotice = function(message, duration, _, _, options)
        shown[#shown + 1] = { message = message, duration = duration, options = options }
      end,
      after = function(_, fn)
        fn()
      end,
    })
    Assert.False(controller.ShowPending(), "the seen entry is not shown")
    WhatsNew.ENTRIES[#WhatsNew.ENTRIES + 1] = { id = "next_feature", titleKey = "NEXT_TITLE", fields = {} }
    controller.OnLogin()
    controller.OnLogin()
    Assert.Equal(#shown, 1, "a newer entry is shown once per session")
    Assert.Equal(shown[1].options.title, "Neu: X", "the card uses the player's language")
    Assert.Equal(shown[1].options.eyebrow, "Neu in isiLive", "the eyebrow is localized")
    Assert.Equal(shown[1].duration, WhatsNew.DURATION_SECONDS, "the card stays for its duration")
    Assert.Equal(type(shown[1].options.rebuild), "function", "a language switch can rebuild the card")
    Assert.Equal(db.whatsNewSeen, "next_feature", "the newer entry is marked seen")
    Assert.False(controller.ShowPending(), "and is not shown again")
  end)
end
