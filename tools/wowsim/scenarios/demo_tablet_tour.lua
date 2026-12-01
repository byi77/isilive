-- Demo tablet tour (rule 271): the demo opens quietly -- window, dummy group,
-- timer and the tablet, but no card, navigator, stats box, alert or sound --
-- and every section of the tablet shows its actions with a description line.
-- One step per section, for layout checks of the tablet design.
local SECTIONS = {
  { key = "group", label = "Group" },
  { key = "prekey", label = "Before key" },
  { key = "inkey", label = "In key" },
  { key = "keyend", label = "Key end" },
  { key = "alerts", label = "Alerts" },
  { key = "ui", label = "Interface" },
  { key = "lang", label = "Language" },
}

local function Tablet(sim)
  return sim.Env().isiLiveSimulationTablet
end

local function ClickSection(sim, key)
  for _, child in ipairs({ Tablet(sim):GetChildren() }) do
    if child._isiLiveCategory == key and child:IsVisible() then
      child:GetScript("OnClick")(child, "LeftButton")
      return true
    end
  end
  sim.Expect(false, "the tablet shows the section tab " .. key)
  return false
end

local function VisibleActions(sim)
  local actions = {}
  for _, child in ipairs({ Tablet(sim):GetChildren() }) do
    local action = child._isiLiveAction
    if action and child:IsVisible() and action.kind ~= "primary" and action.kind ~= "reset" then
      actions[#actions + 1] = child
    end
  end
  return actions
end

local function IsShown(frame)
  return frame ~= nil and frame:IsShown() == true
end

return {
  name = "demo_tablet_tour",
  description = "Demo tablet: quiet start, then every section with its actions",
  setup = {
    locale = "enUS",
    party = {
      {
        name = "Isiplayer",
        class = "MAGE",
        specID = 63,
        role = "DAMAGER",
        ilvl = 712,
        rating = 3120,
        key = { mapID = 249, level = 14 },
      },
    },
  },
  run = function(sim)
    sim.Login()
    sim.Wait(1)
    local since = sim.Now()
    sim.Slash("/il testall")
    sim.Wait(2)
    local env = sim.Env()

    sim.Step("Demo start")
    sim.Expect(IsShown(env.isiLiveMainFrame), "the demo opens the main window")
    sim.Expect(IsShown(Tablet(sim)), "the demo opens the tablet")
    sim.Expect(not IsShown(env.isiLiveCenterNotice), "quiet start: no card")
    sim.Expect(not IsShown(env.isiLivePortalNavigatorNotice), "quiet start: no portal navigator")
    sim.Expect(not IsShown(env.isiLiveStatsBox), "quiet start: no stats box")
    sim.Expect(#sim.FindLog("sound", ".", nil, since) == 0, "quiet start: no sound")
    sim.ExpectText("^Group$", "the tablet opens on the group section")
    sim.ExpectText("^Run full preview$", "the full preview stays on top")
    sim.ExpectText("^Reset everything$", "the reset stays at the bottom")

    for _, section in ipairs(SECTIONS) do
      ClickSection(sim, section.key)
      sim.Wait(0.3)
      sim.Step("Section: " .. section.label)
      local controller = Tablet(sim)
      sim.Expect(#VisibleActions(sim) > 0, section.label .. ": the section has actions")
      for _, button in ipairs(VisibleActions(sim)) do
        sim.Expect(
          button._isiLiveAction.category == section.key,
          section.label .. ": " .. tostring(button._isiLiveAction.id) .. " belongs to the section"
        )
        sim.Expect(not button.codeLabel:IsShown(), section.label .. ": no code on the button")
      end
      sim.Expect(controller ~= nil, section.label .. ": tablet still open")
    end

    -- Language section: switch to Russian and Roboto, then back; the saved
    -- language returns with the reset.
    local function ClickTitled(title)
      for _, child in ipairs({ Tablet(sim):GetChildren() }) do
        local action = child._isiLiveAction
        if action and action.category == "lang" and action.title == title and child:IsVisible() then
          child:GetScript("OnClick")(child, "LeftButton")
          return child
        end
      end
      sim.Expect(false, "the language section offers " .. title)
      return nil
    end
    local savedFont = sim.Env().IsiLiveDB.uiFontFamily
    ClickSection(sim, "lang")
    ClickTitled("Русский")
    ClickTitled("Roboto")
    sim.Wait(0.5)
    sim.Step("Language: Russian with Roboto")
    sim.Expect(sim.Client().addonTable.UICommon.ResolveActiveLocale() == "ruRU", "the demo switched to Russian")
    sim.ExpectText("^Язык$", "the tablet relabels in Russian")
    for _, child in ipairs({ Tablet(sim):GetChildren() }) do
      local action = child._isiLiveAction
      if action and action.category == "lang" and child:IsVisible() then
        local current = action.title == "Русский" or action.title == "Roboto"
        sim.Expect(
          (child._isiLiveActive == true) == current,
          tostring(action.title) .. (current and " is marked" or " is not marked")
        )
      end
    end
    for _, child in ipairs({ Tablet(sim):GetChildren() }) do
      if child._isiLiveAction and child._isiLiveAction.kind == "reset" then
        child:GetScript("OnClick")(child, "LeftButton")
      end
    end
    sim.Wait(0.5)
    sim.Expect(sim.Client().addonTable.UICommon.ResolveActiveLocale() == "enUS", "the reset brings English back")
    sim.Expect(sim.Env().IsiLiveDB.uiFontFamily == savedFont, "the font preview never wrote the setting")

    -- The full preview still shows everything at once.
    for _, child in ipairs({ Tablet(sim):GetChildren() }) do
      if child._isiLiveAction and child._isiLiveAction.kind == "primary" then
        child:GetScript("OnClick")(child, "LeftButton")
      end
    end
    sim.Wait(1)
    sim.Step("Full preview")
    sim.Expect(IsShown(env.isiLivePortalNavigatorNotice), "full preview: portal navigator")
    sim.Expect(IsShown(env.isiLiveStatsBox), "full preview: stats box")
  end,
}
