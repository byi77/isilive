---@diagnostic disable: undefined-global
local helpersChunk, helpersErr = loadfile("testmodul/isilive_test_ui_helpers.lua")
if not helpersChunk then
  error("cannot load UI helpers: " .. tostring(helpersErr))
end
local helpers = helpersChunk()
local BuildCreateFrameStub = helpers.BuildCreateFrameStub

return function(test, ctx)
  local Assert = ctx.assert
  local WithGlobals = ctx.with_globals
  local LoadAddonModules = ctx.load_modules

  test("Settings panel exposes VIP guest sound toggle and applies astral aurochs muting", function()
    local createFrameStub, createdFrames = BuildCreateFrameStub()
    local db = { vipDkPutrefyWarningEnabled = true }
    local labels = { moved = "Now in isiBlightfallTracker" }
    local muted = {}
    local unmuted = {}

    WithGlobals({
      UIParent = {},
      IsiLiveDB = db,
      CreateFrame = createFrameStub,
      MuteSoundFile = function(id)
        muted[#muted + 1] = id
      end,
      UnmuteSoundFile = function(id)
        unmuted[#unmuted + 1] = id
      end,
      Settings = {
        RegisterAddOnCategory = function() end,
      },
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_sound_utils.lua", "isiLive_settings.lua" })
      local panel = addon.SettingsPanel.Create({
        getL = function()
          return {
            SETTINGS_SECTION_VIP_GUESTS = "VIP Guest Settings",
            SETTINGS_SECTION_VIP_GUESTS_HINT = "Special sound controls.",
            SETTINGS_VIP_ASTRAL_AUROCHS_SOUND = "Mute Astral Aurochs mount sound",
            SETTINGS_VIP_GRAND_EXPEDITION_YAK_SOUND = "Mute Grand Expedition Yak mount sound",
            SETTINGS_VIP_GILDED_BRUTOSAUR_SOUND = "Mute Trader Brutosaur mount sound",
            SETTINGS_VIP_BLOODLUST_DEBUFF_BUTTON_WARNING = "Bloodlust button warning while debuffed",
            SETTINGS_VIP_DK_MOVED = labels.moved,
          }
        end,
        getCurrentLocale = function()
          return "enUS"
        end,
        setLanguage = function() end,
        getDB = function()
          return db
        end,
      })

      Assert.NotNil(panel, "settings panel should be created when Blizzard Settings API exists")
      Assert.Nil(db.vipAstralAurochsSoundMuted, "opening settings should not persist the default VIP mute state")

      local vipHeader = nil
      local aurochsCheck = nil
      local yakCheck = nil
      local yakVendorCheck = nil
      local brutosaurCheck = nil
      local bloodlustDebuffCheck = nil
      local dkSeparator = nil
      for _, frame in ipairs(createdFrames) do
        if frame._sectionKey == "SETTINGS_SECTION_VIP_GUESTS" then
          vipHeader = vipHeader or frame
        end
        if frame._settingKey == "SETTINGS_VIP_ASTRAL_AUROCHS_SOUND" then
          aurochsCheck = frame
        elseif frame._settingKey == "SETTINGS_VIP_GRAND_EXPEDITION_YAK_SOUND" then
          yakCheck = frame
        elseif frame._settingKey == "SETTINGS_VIP_GRAND_EXPEDITION_YAK_VENDOR_SOUND" then
          yakVendorCheck = frame
        elseif frame._settingKey == "SETTINGS_VIP_GILDED_BRUTOSAUR_SOUND" then
          brutosaurCheck = frame
        elseif frame._settingKey == "SETTINGS_VIP_BLOODLUST_DEBUFF_BUTTON_WARNING" then
          bloodlustDebuffCheck = frame
        elseif frame._settingKey == "SETTINGS_VIP_DK_SEPARATOR" then
          dkSeparator = frame
        end
        Assert.True(
          frame._frameType ~= "CheckButton" or not tostring(frame._settingKey):find("^SETTINGS_VIP_DK_"),
          "the moved DK helpers must not leave a dead checkbox behind"
        )
      end

      Assert.NotNil(vipHeader, "settings panel should create the VIP guest section")
      aurochsCheck = Assert.NotNil(aurochsCheck, "settings panel should create the astral aurochs sound checkbox")
      yakCheck = Assert.NotNil(yakCheck, "settings panel should create the grand expedition yak sound checkbox")
      yakVendorCheck =
        Assert.NotNil(yakVendorCheck, "settings panel should create the grand expedition yak vendor sound checkbox")
      brutosaurCheck = Assert.NotNil(brutosaurCheck, "settings panel should create the gilded brutosaur sound checkbox")
      bloodlustDebuffCheck =
        Assert.NotNil(bloodlustDebuffCheck, "settings panel should create the VIP Bloodlust debuff checkbox")
      dkSeparator = Assert.NotNil(dkSeparator, "settings panel should create the blue VIP DK separator")
      local function CountMovedNotes()
        local count = 0
        for _, fontString in ipairs(panel.content._fontStrings) do
          if fontString:GetText() == labels.moved then
            count = count + 1
          end
        end
        return count
      end
      Assert.Equal(CountMovedNotes(), 1, "one line says where the four DK helpers went")

      local _, _, _, bloodlustX = bloodlustDebuffCheck:GetPoint()
      Assert.Equal(bloodlustX, 16, "Bloodlust debuff warning should be a top-level VIP checkbox")
      Assert.Equal(dkSeparator._height, 1, "VIP DK separator should be a thin one-pixel line")
      Assert.NotNil(dkSeparator.line, "VIP DK separator should own a visible line texture")
      Assert.Equal(dkSeparator.line._height, 1, "VIP DK separator texture should be one pixel tall")
      Assert.Equal(dkSeparator.line._color[1], 0.3, "VIP DK separator should use the accent-blue red channel")
      Assert.Equal(dkSeparator.line._color[4], 0.42, "VIP DK separator should use the subtle section alpha")

      Assert.False(aurochsCheck:GetChecked(), "astral aurochs sound mute should default to off")
      Assert.False(yakCheck:GetChecked(), "grand expedition yak sound mute should default to off")
      Assert.False(yakVendorCheck:GetChecked(), "grand expedition yak vendor sound mute should default to off")
      Assert.False(brutosaurCheck:GetChecked(), "gilded brutosaur sound mute should default to off")
      Assert.False(bloodlustDebuffCheck:GetChecked(), "VIP Bloodlust debuff button warning should default to off")

      local onClick =
        Assert.NotNil(aurochsCheck._scripts and aurochsCheck._scripts.OnClick or nil, "VIP checkbox needs OnClick")

      aurochsCheck:SetChecked(true)
      onClick(aurochsCheck)
      Assert.True(db.vipAstralAurochsSoundMuted, "checking the VIP sound option should persist muted=true")
      Assert.True(#muted >= 88, "checking the VIP sound option should mute every known astral aurochs file")
      Assert.Equal(muted[1], 7340960, "muting should include the model-sound first file")
      Assert.Equal(muted[#muted], 6788058, "muting should include the model loop tail file")

      aurochsCheck:SetChecked(false)
      onClick(aurochsCheck)
      Assert.False(db.vipAstralAurochsSoundMuted, "unchecking the VIP sound option should persist muted=false")
      Assert.Equal(#unmuted, #muted, "unchecking should unmute the same number of astral aurochs files")

      panel.Refresh()
      Assert.False(aurochsCheck:GetChecked(), "refresh should keep the unmuted VIP sound state")
      local yakOnClick =
        Assert.NotNil(yakCheck._scripts and yakCheck._scripts.OnClick or nil, "yak VIP checkbox needs OnClick")
      local brutosaurOnClick = Assert.NotNil(
        brutosaurCheck._scripts and brutosaurCheck._scripts.OnClick or nil,
        "brutosaur VIP checkbox needs OnClick"
      )
      muted = {}
      yakCheck:SetChecked(true)
      yakOnClick(yakCheck)
      Assert.True(db.vipGrandExpeditionYakSoundMuted, "checking the yak option should persist muted=true")
      Assert.Equal(muted[1], 613111, "yak muting should include the verified first model sound file")
      local yakVendorOnClick = Assert.NotNil(
        yakVendorCheck._scripts and yakVendorCheck._scripts.OnClick or nil,
        "yak vendor VIP checkbox needs OnClick"
      )
      muted = {}
      yakVendorCheck:SetChecked(true)
      yakVendorOnClick(yakVendorCheck)
      Assert.True(db.vipGrandExpeditionYakVendorSoundMuted, "checking the yak vendor option should persist muted=true")
      Assert.Equal(#muted, 14, "yak vendor muting should mute both vendors' greetings and farewells")
      Assert.Equal(muted[1], 640336, "yak vendor muting should include Cousin Slowhands' first greeting")
      muted = {}
      brutosaurCheck:SetChecked(true)
      brutosaurOnClick(brutosaurCheck)
      Assert.True(db.vipGildedBrutosaurSoundMuted, "checking the brutosaur option should persist muted=true")
      Assert.Equal(muted[1], 1824124, "brutosaur muting should include the verified first model sound file")

      local bloodlustOnClick = Assert.NotNil(
        bloodlustDebuffCheck._scripts and bloodlustDebuffCheck._scripts.OnClick or nil,
        "Bloodlust debuff VIP checkbox needs OnClick"
      )
      bloodlustDebuffCheck:SetChecked(true)
      bloodlustOnClick(bloodlustDebuffCheck)
      Assert.True(
        db.vipBloodlustDebuffButtonWarningEnabled,
        "checking Bloodlust debuff warning should persist enabled=true"
      )

      labels.moved = "Jetzt in isiBlightfallTracker"
      panel.Refresh()
      Assert.Equal(CountMovedNotes(), 1, "a language change repaints the DK line")
      Assert.True(db.vipDkPutrefyWarningEnabled, "saved DK values stay untouched")
    end)
  end)
end
