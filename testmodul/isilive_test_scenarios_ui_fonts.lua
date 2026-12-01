---@diagnostic disable: undefined-global

-- Scenarios for ui/isiLive_ui_fonts.lua -- the font-family selection that
-- feeds UICommon.ApplyLocaleFont. The contract these pin down:
--   * a locale that needs its own font always beats the user's pick,
--   * an unknown or empty key resolves to nil so the template font stands,
--   * switching the font reaches FontStrings that already exist.

local function MakeFontStringStub()
  local fs = {}
  function fs:GetFont()
    return self._fontPath or "Fonts\\FRIZQT__.TTF", self._fontSize or 12, self._fontFlags
  end
  function fs:SetFont(path, size, flags)
    self._fontPath = path
    self._fontSize = size
    self._fontFlags = flags
  end
  return fs
end

return function(test, ctx)
  local Assert = ctx.assert
  local WithGlobals = ctx.with_globals
  local LoadAddonModules = ctx.load_modules

  local function LoadFonts(globals)
    local addon
    WithGlobals(globals or {}, function()
      addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
    end)
    return addon.UICommon, addon
  end

  test("UICommon.GetFontChoices lists the client fonts plus the bundled Roboto", function()
    local UICommon = LoadFonts()
    local choices = UICommon.GetFontChoices()
    Assert.Equal(#choices, 6, "the list must carry the default entry, four client fonts and Roboto")
    Assert.Equal(choices[1].key, "", "the default entry must come first")
  end)

  test("UICommon.ResolveFontPathByKey maps roboto to the bundled font file", function()
    local UICommon = LoadFonts()
    Assert.Equal(
      UICommon.ResolveFontPathByKey("roboto"),
      "Interface\\AddOns\\isiLive\\media\\fonts\\Roboto-Regular.ttf",
      "roboto must resolve to the font shipped in media/fonts"
    )
  end)

  test("the bundled Roboto file and its license are part of the addon", function()
    local function Exists(path)
      local handle = io.open(path, "rb")
      if handle then
        handle:close()
        return true
      end
      return false
    end
    Assert.True(Exists("media/fonts/Roboto-Regular.ttf"), "the Roboto font file must ship with the addon")
    Assert.True(Exists("media/fonts/OFL.txt"), "the SIL OFL license must ship next to the font")
  end)

  test("UICommon.ApplyLocaleFont sets the Roboto path when roboto is selected", function()
    WithGlobals({
      IsiLiveDB = { locale = "enUS", uiFontFamily = "roboto" },
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local fontString = MakeFontStringStub()
      Assert.True(addon.UICommon.ApplyLocaleFont(fontString), "the Roboto selection must be applied")
      Assert.Equal(
        fontString._fontPath,
        addon.UICommon.ResolveFontPathByKey("roboto"),
        "the FontString must carry the Roboto path"
      )
    end)
  end)

  test("UICommon.GetPreferredFontPath keeps a Cyrillic-capable pick under ruRU", function()
    -- Roboto renders Cyrillic, so the ruRU requirement is met by the pick
    -- itself and the locale font must not replace it.
    WithGlobals({
      IsiLiveDB = { locale = "ruRU", uiFontFamily = "roboto" },
      GetLocale = function()
        return "ruRU"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local robotoPath = addon.UICommon.ResolveFontPathByKey("roboto")
      Assert.Equal(addon.UICommon.GetPreferredFontPath(), robotoPath, "ruRU must keep the Roboto pick")
      Assert.Equal(
        addon.UICommon.GetRequiredFontPath(),
        robotoPath,
        "resize call sites that force the locale font must get Roboto too"
      )
    end)
  end)

  test("UICommon.GetRequiredFontPath is nil where the locale has no font requirement", function()
    WithGlobals({
      IsiLiveDB = { locale = "enUS", uiFontFamily = "roboto" },
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      Assert.Nil(addon.UICommon.GetRequiredFontPath(), "enUS must not force any font on resize call sites")
    end)
  end)

  test("UICommon.ApplyReadableFontForText keeps Roboto for Cyrillic text", function()
    WithGlobals({
      IsiLiveDB = { locale = "enUS", uiFontFamily = "roboto" },
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local fontString = MakeFontStringStub()
      addon.UICommon.ApplyReadableFontForText(fontString, "Юрий")
      Assert.Equal(
        fontString._fontPath,
        addon.UICommon.ResolveFontPathByKey("roboto"),
        "a Cyrillic name must stay in Roboto instead of switching to the locale font"
      )
    end)
  end)

  test("UICommon.ApplyReadableFontForText still vetoes the template font for Cyrillic text", function()
    WithGlobals({
      IsiLiveDB = { locale = "enUS", uiFontFamily = "" },
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local fontString = MakeFontStringStub()
      addon.UICommon.ApplyReadableFontForText(fontString, "Юрий")
      Assert.Equal(
        fontString._fontPath,
        addon.UICommon.CYRILLIC_FONT_PATH,
        "the default selection must keep the Cyrillic veto unchanged"
      )
    end)
  end)

  test("UICommon.ResolveFontPathByKey maps a built-in key to its client font path", function()
    local UICommon = LoadFonts()
    Assert.Equal(
      UICommon.ResolveFontPathByKey("morpheus"),
      "Fonts\\MORPHEUS.TTF",
      "a known key must resolve to the shipped font path"
    )
  end)

  test("UICommon.ResolveFontPathByKey returns nil for empty and unknown keys", function()
    local UICommon = LoadFonts()
    Assert.Nil(UICommon.ResolveFontPathByKey(""), "the default key must not resolve to a path")
    Assert.Nil(UICommon.ResolveFontPathByKey("media:Gone"), "a key from an older choice list must not resolve")
    Assert.Nil(UICommon.ResolveFontPathByKey(nil), "a non-string key must not resolve")
  end)

  test("UICommon.GetPreferredFontPath returns the user font when the locale needs no override", function()
    WithGlobals({
      IsiLiveDB = { locale = "enUS", uiFontFamily = "skurri" },
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      Assert.Equal(
        addon.UICommon.GetPreferredFontPath(),
        "Fonts\\SKURRI.TTF",
        "the user's pick must apply where the locale has no font requirement"
      )
    end)
  end)

  test("UICommon.GetPreferredFontPath lets the locale override win over the user font", function()
    -- The regression this guards: a Latin-only pick would turn every ruRU
    -- label into boxes. The locale requirement is not negotiable.
    WithGlobals({
      IsiLiveDB = { locale = "ruRU", uiFontFamily = "morpheus" },
      GetLocale = function()
        return "ruRU"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      Assert.Equal(
        addon.UICommon.GetPreferredFontPath(),
        addon.UICommon.CYRILLIC_FONT_PATH,
        "ruRU must keep its Cyrillic-capable font even when another font is selected"
      )
    end)
  end)

  test("UICommon.ApplyLocaleFont applies the selected user font to a FontString", function()
    WithGlobals({
      IsiLiveDB = { locale = "enUS", uiFontFamily = "arial" },
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local fontString = MakeFontStringStub()
      Assert.True(addon.UICommon.ApplyLocaleFont(fontString), "a selected font must be applied")
      Assert.Equal(fontString._fontPath, "Fonts\\ARIALN.TTF", "the FontString must carry the selected font")
      Assert.Equal(fontString._fontSize, 12, "the existing font size must survive a family change")
    end)
  end)

  test("UICommon.ApplyLocaleFont keeps the template font when no font is selected", function()
    WithGlobals({
      IsiLiveDB = { locale = "enUS", uiFontFamily = "" },
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local fontString = MakeFontStringStub()
      Assert.False(addon.UICommon.ApplyLocaleFont(fontString), "the default must not touch the template font")
      Assert.Nil(fontString._fontPath, "no SetFont call may happen for the default selection")
    end)
  end)

  test("UICommon.ApplyReadableFontForText keeps Cyrillic text readable under a Latin-only pick", function()
    WithGlobals({
      IsiLiveDB = { locale = "enUS", uiFontFamily = "morpheus" },
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local fontString = MakeFontStringStub()
      addon.UICommon.ApplyReadableFontForText(fontString, "Юрий")
      Assert.Equal(
        fontString._fontPath,
        addon.UICommon.CYRILLIC_FONT_PATH,
        "a Cyrillic player name must override the selected Latin-only font"
      )
    end)
  end)

  -- RefreshTrackedFonts ------------------------------------------------------
  --
  -- The bug this exists for: every ApplyLocaleFont call site sits in the
  -- *creation* of a row, header or label, and roster rows are pooled and
  -- reused. Changing the setting therefore reached no existing FontString at
  -- all, and the selection looked like it did nothing.

  test("UICommon.SetReadableText skips repaints that would not change the font or the text", function()
    local db = { locale = "enUS", uiFontFamily = "arial" }
    WithGlobals({
      IsiLiveDB = db,
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local fontString = MakeFontStringStub()
      local setFonts, setTexts = 0, 0
      local originalSetFont = fontString.SetFont
      function fontString:SetFont(...)
        setFonts = setFonts + 1
        return originalSetFont(self, ...)
      end
      function fontString:SetText(text)
        setTexts = setTexts + 1
        self._text = text
      end
      function fontString:GetText()
        return self._text
      end

      for _ = 1, 50 do
        addon.UICommon.SetReadableText(fontString, "Felix")
      end
      Assert.Equal(setFonts, 1, "50 unchanged writes must apply the user font once")
      Assert.Equal(setTexts, 1, "50 unchanged writes must set the text once")
      Assert.Equal(fontString._fontPath, "Fonts\\ARIALN.TTF", "the user font must be applied")

      addon.UICommon.SetReadableText(fontString, "Anna")
      Assert.Equal(setTexts, 2, "a new text must be written")
      Assert.Equal(setFonts, 1, "a new Latin text keeps the already correct font")

      addon.UICommon.SetReadableText(fontString, "\208\159\208\184\208\189")
      Assert.Equal(fontString._fontPath, addon.UICommon.CYRILLIC_FONT_PATH, "Cyrillic text must still switch the font")

      fontString:SetFont("Fonts\\FRIZQT__.TTF", 12)
      fontString._text = "changed elsewhere"
      addon.UICommon.SetReadableText(fontString, "Anna")
      Assert.Equal(fontString._fontPath, "Fonts\\ARIALN.TTF", "a font set elsewhere must be corrected")
      Assert.Equal(fontString._text, "Anna", "a text set elsewhere must be overwritten")

      db.uiFontFamily = "skurri"
      addon.UICommon.SetReadableText(fontString, "Anna")
      Assert.Equal(fontString._fontPath, "Fonts\\SKURRI.TTF", "a new font selection must apply on the next write")
    end)
  end)

  test("UICommon.RefreshTrackedFonts re-applies a changed selection to existing FontStrings", function()
    local db = { locale = "enUS", uiFontFamily = "" }
    WithGlobals({
      IsiLiveDB = db,
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      -- Built under the default, exactly like a row created before the user
      -- ever opens the settings panel: nothing is applied, but it is tracked.
      local fontString = MakeFontStringStub()
      addon.UICommon.ApplyLocaleFont(fontString)
      Assert.Nil(fontString._fontPath, "the default must not have touched the string")

      db.uiFontFamily = "skurri"
      Assert.Equal(addon.UICommon.RefreshTrackedFonts(), 1, "the tracked string must be visited")
      Assert.Equal(
        fontString._fontPath,
        "Fonts\\SKURRI.TTF",
        "an already existing FontString must pick up the new selection"
      )
    end)
  end)

  test("UICommon.RefreshTrackedFonts keeps the Cyrillic veto for text-carrying strings", function()
    local db = { locale = "enUS", uiFontFamily = "" }
    WithGlobals({
      IsiLiveDB = db,
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local cyrillic = MakeFontStringStub()
      function cyrillic:GetText()
        return "Юрий"
      end
      local latin = MakeFontStringStub()
      function latin:GetText()
        return "Felix"
      end
      addon.UICommon.ApplyLocaleFont(cyrillic)
      addon.UICommon.ApplyLocaleFont(latin)

      db.uiFontFamily = "morpheus"
      addon.UICommon.RefreshTrackedFonts()
      Assert.Equal(
        cyrillic._fontPath,
        addon.UICommon.CYRILLIC_FONT_PATH,
        "a Cyrillic label must stay on the Cyrillic-capable font after a refresh"
      )
      Assert.Equal(latin._fontPath, "Fonts\\MORPHEUS.TTF", "a Latin label must take the new selection")
    end)
  end)

  test("UICommon.RefreshTrackedFonts restores the template font when the selection is cleared", function()
    local db = { locale = "enUS", uiFontFamily = "skurri" }
    WithGlobals({
      IsiLiveDB = db,
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local fontString = MakeFontStringStub()
      function fontString:GetText()
        return "Felix"
      end
      addon.UICommon.ApplyReadableFontForText(fontString, "Felix")
      Assert.Equal(fontString._fontPath, "Fonts\\SKURRI.TTF", "the selection must apply first")

      db.uiFontFamily = ""
      addon.UICommon.RefreshTrackedFonts()
      Assert.Equal(
        fontString._fontPath,
        "Fonts\\FRIZQT__.TTF",
        "clearing the selection must return the string to its captured baseline"
      )
    end)
  end)

  test("UICommon.GetUserFontPath tolerates a missing IsiLiveDB", function()
    WithGlobals({ IsiLiveDB = nil }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      Assert.Nil(addon.UICommon.GetUserFontPath(), "a missing saved-variables table must resolve to no font")
    end)
  end)

  -- Font preview (demo tablet F7) -------------------------------------------

  test("UICommon.SetFontPreviewKey masks the saved font without writing it", function()
    local db = { locale = "enUS", uiFontFamily = "skurri" }
    WithGlobals({
      IsiLiveDB = db,
      GetLocale = function()
        return "enUS"
      end,
    }, function()
      local addon = LoadAddonModules({ "isiLive_ui_common.lua", "isiLive_ui_fonts.lua" })
      local UICommon = addon.UICommon
      Assert.True(UICommon.SetFontPreviewKey("roboto"), "a known key starts the preview")
      Assert.Equal(UICommon.GetActiveFontKey(), "roboto", "the preview is the active font")
      Assert.Equal(UICommon.GetUserFontPath(), UICommon.ResolveFontPathByKey("roboto"), "the preview drives the path")
      Assert.Equal(db.uiFontFamily, "skurri", "the saved font is never written")

      Assert.True(UICommon.SetFontPreviewKey(""), "the default entry can be previewed")
      Assert.Nil(UICommon.GetUserFontPath(), "previewing the default leaves the template font")

      Assert.False(UICommon.SetFontPreviewKey("media:Gone"), "an unknown key is refused")
      Assert.Equal(UICommon.GetFontPreviewKey(), "", "a refused key keeps the running preview")

      Assert.True(UICommon.SetFontPreviewKey(nil), "nil ends the preview")
      Assert.Equal(UICommon.GetActiveFontKey(), "skurri", "the saved font applies again")
    end)
  end)
end
