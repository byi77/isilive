---@diagnostic disable: undefined-global, undefined-field
-- Architecture rule 18: no factory context reads a link that nothing sets.
local FactoryFixture = dofile("testmodul/isilive_test_factory_fixture.lua")
local BuildGlobals = FactoryFixture.buildGlobals
local GetAllIsiLiveFiles = FactoryFixture.moduleFiles

return function(test, ctx)
  local Assert = ctx.assert
  local LoadAddonModules = ctx.load_modules
  local WithGlobals = ctx.with_globals

  -- The wiring replaces a missing ctx link by a silent no-op, so a typo or a
  -- dropped link breaks a feature without any error. This boots the real
  -- factory with a ctx that records every read of a key nobody ever sets.
  -- breakLink (optional): a ctx key that is thrown away, to prove the guard.
  local function CollectMissingLinks(breakLink)
    local missing = {}
    local tracked = {}
    local function Track(name, context)
      local reads = {}
      tracked[#tracked + 1] = { name = name, context = context, reads = reads }
      setmetatable(context, {
        __index = function(_, key)
          reads[key] = true
          return nil
        end,
        __newindex = function(self, key, value)
          if key ~= breakLink then
            rawset(self, key, value)
          end
        end,
      })
    end
    -- Factory captures its builders while it loads, so they are wrapped when
    -- the factory files publish them.
    local internal = setmetatable({}, {
      __newindex = function(self, key, value)
        if key == "CreateFactoryContext" or key == "BuildRuntimeSetupContext" then
          local build = value
          value = function(...)
            local context = build(...)
            if key == "CreateFactoryContext" then
              Track("ctx", context)
            else
              for name, nested in pairs(context) do
                if type(nested) == "table" and name:find("Context$") then
                  Track(name, nested)
                end
              end
            end
            return context
          end
        end
        rawset(self, key, value)
      end,
    })
    local files = GetAllIsiLiveFiles()
    table.insert(files, #files, "isiLive_simulation_tablet.lua")
    WithGlobals(BuildGlobals(), function()
      local addon = LoadAddonModules(files, { _FactoryInternal = internal })
      local runtime = addon.Factory.InitializeAddon("isiLive", addon, { returnContext = true })
      local dispatch = runtime.eventFrame:GetScript("OnEvent")
      dispatch(runtime.eventFrame, "PLAYER_LOGIN")
      dispatch(runtime.eventFrame, "PLAYER_ENTERING_WORLD", true, false)
    end)
    Assert.Equal(#tracked, 6, "the factory ctx and its five runtime contexts must be watched")
    for _, entry in ipairs(tracked) do
      for key in pairs(entry.reads) do
        if rawget(entry.context, key) == nil then
          missing[entry.name .. "." .. key] = true
        end
      end
    end
    return missing
  end

  -- Links that are empty after login on purpose, each with its reason.
  local EXPECTED_EMPTY_LINKS = {
    ["ctx.enteredTargetDungeon"] = "state: set on entering the target dungeon",
    ["ctx.panelUI"] = "created on ADDON_LOADED, read through getPanelUI",
    ["eventHandlersContext.mainFrame"] = "the wiring takes the frame from mainUI",
    -- Bootstrap adds the runtime-log commands from runtimeLogController.
    ["slashCommandsContext.clearRuntimeLog"] = "bootstrap",
    ["slashCommandsContext.getRuntimeLogCount"] = "bootstrap",
    ["slashCommandsContext.getRuntimeLogEnabled"] = "bootstrap",
    ["slashCommandsContext.getRuntimeLogLevel"] = "bootstrap",
    ["slashCommandsContext.getRuntimeLogTail"] = "bootstrap",
    ["slashCommandsContext.getRuntimeLogTailFiltered"] = "bootstrap",
    ["slashCommandsContext.getRuntimeLogWatchActive"] = "bootstrap",
    ["slashCommandsContext.setRuntimeLogEnabled"] = "bootstrap",
    ["slashCommandsContext.setRuntimeLogLevel"] = "bootstrap",
    ["slashCommandsContext.setRuntimeLogWatch"] = "bootstrap",
  }

  test("factory composition root: no ctx link is read that nothing ever sets", function()
    local missing = CollectMissingLinks()
    local unexpected = {}
    for key in pairs(missing) do
      if not EXPECTED_EMPTY_LINKS[key] then
        unexpected[#unexpected + 1] = key
      end
    end
    table.sort(unexpected)
    Assert.Equal(table.concat(unexpected, ", "), "", "missing ctx links fall back to silent no-ops")
    for key in pairs(EXPECTED_EMPTY_LINKS) do
      Assert.True(missing[key], key .. " is set now or no longer read -- drop it from the list")
    end
    Assert.True(
      CollectMissingLinks("ToggleSimulationTablet")["ctx.ToggleSimulationTablet"],
      "a dropped link must be reported"
    )
  end)
end
