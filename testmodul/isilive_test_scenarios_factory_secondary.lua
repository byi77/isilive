local _, addonTable = ...
addonTable = addonTable or {}

local function FindTicker(tickers, interval)
  for _, ticker in ipairs(tickers or {}) do
    if ticker.interval == interval then
      return ticker
    end
  end
  return nil
end

local function BuildDefaultKickInfo(initial)
  local kickInfo = initial.kickInfo
    or {
      availabilityResolved = true,
      spellID = 6552,
      hasKick = true,
      onCooldown = false,
      cooldownRemain = 0,
    }
  if kickInfo.availabilityResolved == nil then
    kickInfo.availabilityResolved = true
  end
  return kickInfo
end

local function BuildGlobalsEnv(state)
  return {
    GetTime = function()
      return state.time
    end,
    UnitName = function(unit)
      if unit == "player" then
        return "Player"
      end
      return nil
    end,
    GetRealmName = function()
      return "Realm"
    end,
    -- RuntimeMode resolves the OFF / IDLE / KEY profile from these globals, so
    -- the gated features (kick sync, CD polling) need them stubbed the same way
    -- production reads them. Default instance data stays inert: the key context
    -- is driven by state.activeChallengeMapID alone, matching how these
    -- scenarios have always expressed "inside a key".
    C_ChallengeMode = {
      GetActiveChallengeMapID = function()
        return state.activeChallengeMapID
      end,
    },
    GetInstanceInfo = function()
      return state.instanceName or "Instance",
        state.instanceType or "none",
        state.difficultyID or 0,
        nil,
        nil,
        nil,
        nil,
        state.instanceMapID
    end,
    IsiLiveDB = state.db,
    CreateFrame = function()
      local frame = {
        scripts = {},
        registeredEvents = {},
        registeredUnitEvents = {},
      }

      function frame:RegisterEvent(event)
        self.registeredEvents[event] = true
      end

      function frame:RegisterUnitEvent(event, ...)
        self.registeredUnitEvents[event] = { ... }
      end

      function frame:SetScript(name, fn)
        self.scripts[name] = fn
      end

      table.insert(state.createdFrames, frame)
      return frame
    end,
    C_Timer = {
      NewTicker = function(interval, callback)
        local ticker = {
          interval = interval,
          callback = callback,
          cancelled = false,
        }

        function ticker:Cancel()
          self.cancelled = true
        end

        table.insert(state.tickers, ticker)
        return ticker
      end,
      After = function(_seconds, callback)
        state.afterCallbacks = state.afterCallbacks or {}
        table.insert(state.afterCallbacks, callback)
      end,
    },
  }
end

local function BuildKickTrackerModule(state, initial, kickInfo)
  return {
    CreateController = function(opts)
      state.kickTrackerOpts = opts
      local function CacheCooldown()
        state.kickCacheCalls = (state.kickCacheCalls or 0) + 1
        local success = initial.kickCacheSuccess ~= false
        if type(initial.onKickCacheCooldown) == "function" then
          success = initial.onKickCacheCooldown(kickInfo, state) ~= false
        end
        if
          success
          and initial.fireKickCooldownChangedOnCache == true
          and state.kickTrackerOpts
          and type(state.kickTrackerOpts.onCooldownChanged) == "function"
        then
          state.kickCooldownChangedCallbacks = (state.kickCooldownChangedCallbacks or 0) + 1
          state.kickTrackerOpts.onCooldownChanged(kickInfo.onCooldown, kickInfo.cooldownRemain, kickInfo.spellID)
        end
        return success
      end
      return {
        OnCast = function(unit, spellID)
          state.kickOnCastCalls = (state.kickOnCastCalls or 0) + 1
          state.lastKickCast = {
            unit = unit,
            spellID = spellID,
          }
          local observedKick = true
          if type(initial.onKickCast) == "function" then
            observedKick = initial.onKickCast(kickInfo, state, unit, spellID) == true
          end
          if observedKick then
            kickInfo.availabilityResolved = true
            kickInfo.hasKick = true
          end
          if
            observedKick
            and initial.fireKickCooldownChangedOnCast == true
            and state.kickTrackerOpts
            and type(state.kickTrackerOpts.onCooldownChanged) == "function"
          then
            state.kickOnCastCooldownChangedCallbacks = (state.kickOnCastCooldownChangedCallbacks or 0) + 1
            state.kickTrackerOpts.onCooldownChanged(kickInfo.onCooldown, kickInfo.cooldownRemain, kickInfo.spellID)
          end
          return observedKick
        end,
        CacheCooldown = CacheCooldown,
        ResolveKickState = function()
          state.kickResolveCalls = (state.kickResolveCalls or 0) + 1
          local exactCooldownKnown = CacheCooldown()
          if type(initial.resolveKickState) == "function" then
            local overrideExactStateKnown = initial.resolveKickState(kickInfo, state)
            if overrideExactStateKnown ~= nil then
              exactCooldownKnown = overrideExactStateKnown == true
            end
          elseif type(initial.resolveKickSpellID) == "function" then
            kickInfo.spellID = initial.resolveKickSpellID(kickInfo, state)
            if kickInfo.spellID == nil then
              kickInfo.availabilityResolved = true
              kickInfo.hasKick = false
              kickInfo.onCooldown = false
              kickInfo.cooldownRemain = 0
            else
              kickInfo.availabilityResolved = true
              kickInfo.hasKick = true
            end
          end

          return {
            spellID = kickInfo.spellID,
            hasKick = kickInfo.hasKick == true,
            availabilityResolved = kickInfo.availabilityResolved == true,
            onCooldown = kickInfo.onCooldown == true,
            cooldownRemain = kickInfo.cooldownRemain,
            exactCooldownKnown = kickInfo.availabilityResolved == true
              and kickInfo.hasKick == true
              and exactCooldownKnown == true,
          }
        end,
        Scan = function()
          state.kickScans = (state.kickScans or 0) + 1
        end,
        GetKickInfo = function()
          return {
            availabilityResolved = kickInfo.availabilityResolved == true,
            spellID = kickInfo.spellID,
            hasKick = kickInfo.hasKick,
            onCooldown = kickInfo.onCooldown,
            cooldownRemain = kickInfo.cooldownRemain,
          }
        end,
      }
    end,
  }
end

local function BuildControllerContext(state, addon, initial)
  local ctx = {
    modules = {
      contextHelpers = {
        GetUnitServerLanguage = function()
          return "en"
        end,
      },
      locale = {
        ResolveLocaleTag = function(tag)
          return tag
        end,
      },
      testMode = {
        CreateController = function(opts)
          state.testModeOpts = opts
          return {
            EnterFullDummyPreview = function()
              if type(opts.setDemoTimerData) == "function" then
                opts.setDemoTimerData()
              end
              if type(opts.setDemoFeatureData) == "function" then
                opts.setDemoFeatureData()
              end
            end,
            ExitTestMode = function()
              if type(opts.clearDemoTimerData) == "function" then
                opts.clearDemoTimerData()
              end
              if type(opts.clearDemoFeatureData) == "function" then
                opts.clearDemoFeatureData()
              end
            end,
            ExitTestModeForCombat = function()
              state.combatExitCalls = (state.combatExitCalls or 0) + 1
              return true
            end,
            ToggleStandardTestMode = function() end,
            ToggleDemoMode = function() end,
            RefreshActivePreview = function()
              return false
            end,
          }
        end,
      },
      configBuilders = {
        BuildTestModeControllerOpts = function(opts)
          return opts
        end,
      },
      bindings = {
        CreateController = function(_opts)
          return {
            ApplyHotkeyBindings = function()
              state.bindingApplyCalls = (state.bindingApplyCalls or 0) + 1
            end,
            StartBindingWatchdog = function() end,
            GetPendingBindingApply = function()
              return false
            end,
          }
        end,
      },
      cdTracker = {
        CreateController = function(opts)
          state.cdTrackerOpts = opts
          return {
            Scan = function()
              state.cdScans = (state.cdScans or 0) + 1
            end,
            GetBResInfo = function()
              return state.bresInfo
            end,
            IsLustScanResolved = function()
              return true
            end,
            GetLustInfo = function()
              return state.lustInfo
            end,
            SetDemoData = function(data)
              state.cdTrackerDemoData = data
            end,
            ClearDemoData = function()
              state.cdTrackerDemoData = nil
              state.cdTrackerDemoCleared = (state.cdTrackerDemoCleared or 0) + 1
            end,
            HasDemoData = function()
              return state.cdTrackerDemoData ~= nil
            end,
            ClearRuntimeData = function()
              state.cdTrackerRuntimeCleared = (state.cdTrackerRuntimeCleared or 0) + 1
              state.bresInfo = nil
              state.lustInfo = nil
            end,
          }
        end,
      },
      teleport = {
        GetTeleportInfoByMapID = function(mapID)
          return {
            spellID = 100000 + mapID,
            icon = "icon-" .. tostring(mapID),
          }
        end,
      },
      sync = {
        SetPlayerKickInfo = function(name, realm, onCooldown, cooldownRemain, capturedAt, hasKick)
          state.lastSetKickInfo = {
            name = name,
            realm = realm,
            onCooldown = onCooldown,
            cooldownRemain = cooldownRemain,
            capturedAt = capturedAt,
            hasKick = hasKick,
          }
        end,
        SendKick = function(opts)
          table.insert(state.sentKick, {
            hasKick = opts.hasKick,
            onCooldown = opts.onCooldown,
            cooldownRemain = opts.cooldownRemain,
            force = opts.force,
          })
        end,
        ClearPlayerKickInfo = function(name, realm)
          state.clearKickInfoCalls = (state.clearKickInfoCalls or 0) + 1
          state.lastClearedKickInfo = {
            name = name,
            realm = realm,
          }
          return true
        end,
      },
    },
    ShowSimulationTablet = function()
      state.simulationTabletShown = true
      state.simulationTabletShowCalls = (state.simulationTabletShowCalls or 0) + 1
    end,
    HideSimulationTablet = function()
      state.simulationTabletShown = false
      state.simulationTabletHideCalls = (state.simulationTabletHideCalls or 0) + 1
    end,
    runtimeState = {
      GetRuntimeFlags = function()
        return {
          isStopped = false,
          isPaused = false,
          isTestMode = false,
          isTestAllMode = false,
        }
      end,
      PatchRuntimeFlags = function() end,
      IsTestMode = function()
        return state.testModeActive == true
      end,
      IsTestAllMode = function()
        return false
      end,
      SetLatestQueueState = function(dungeonName, activityID, teleportSpellID, mapID)
        state.latestQueueState = {
          dungeonName = dungeonName,
          activityID = activityID,
          teleportSpellID = teleportSpellID,
          mapID = mapID,
        }
      end,
      ClearLatestQueueTarget = function()
        state.latestQueueState = nil
      end,
      IsReadyCheckActive = function()
        return initial.readyCheckActive == true
      end,
      HasReadyCheckHold = function()
        return initial.readyCheckHold == true
      end,
    },
    addonTable = addon,
    GetDungeonName = function(mapID)
      return addon.SeasonData and addon.SeasonData.GetDungeonName(mapID) or nil
    end,
    locales = {
      enUS = {
        LANG_SET_EN = "Language set",
      },
    },
    L = {
      LANG_SET_EN = "Language set",
    },
    GetL = function()
      return {
        LANG_SET_EN = "Language set",
        INVITE_ACCEPTED_NOTICE_TITLE = "Invite accepted",
        INVITE_ACCEPTED_NOTICE_LABEL_DUNGEON = "Dungeon:",
        INVITE_ACCEPTED_NOTICE_LABEL_GROUP = "Title:",
        INVITE_ACCEPTED_NOTICE_LABEL_ROLE = "Role:",
        INVITE_ACCEPTED_NOTICE_LABEL_LEADER = "Leader:",
        INVITE_HINT_EYEBROW = "LFG Invite",
        INVITE_HINT_TITLE = "isiLive - Invite received",
        INVITE_HINT_SOURCE_LFG_INVITED = "LFG invite received",
        DUNGEON_DIFF_NORMAL = "Normal",
        NON_MYTHIC_ENTERED = "Warning: Entered non-Mythic dungeon (%s).",
        NON_MYTHIC_NOTICE_DUNGEON_EYEBROW = "Dungeon",
        NON_MYTHIC_NOTICE_DUNGEON_TITLE = "isiLive - Dungeon entered",
        NON_MYTHIC_NOTICE_LABEL_DUNGEON = "Dungeon:",
        NON_MYTHIC_NOTICE_LABEL_HINT = "Hint:",
        NON_MYTHIC_NOTICE_HINT_NON_MYTHIC = "Not a Mythic+ dungeon",
        PORTAL_NAVIGATOR_EYEBROW = "Portal - Navigation",
        PORTAL_NAVIGATOR_HALF_LEFT = "Half-left",
        PORTAL_NAVIGATOR_LEFT = "Left",
        PORTAL_NAVIGATOR_RIGHT = "Right",
        PORTAL_NAVIGATOR_HALF_RIGHT = "Half-right",
        PORTAL_NAVIGATOR_CENTER = "Straight ahead",
        PORTAL_NAVIGATOR_HEAVEN = "Heaven",
        PORTAL_NAVIGATOR_UNOCCUPIED = "Unoccupied",
        ROLE_NAME_DAMAGE = "Damage",
      }
    end,
    GetRealmInfoLib = function()
      return nil
    end,
    GetLanguageTooltipMarkup = function()
      return ""
    end,
    BuildDummyRoster = function()
      return {}
    end,
    SetRoster = function(roster)
      state.roster = roster
    end,
    SetMainFrameVisible = function(_visible) end,
    UpdateUI = function()
      state.uiUpdates = (state.uiUpdates or 0) + 1
    end,
    RefreshReadyCheckUI = function()
      state.readyCheckRefreshes = (state.readyCheckRefreshes or 0) + 1
    end,
    UpdateLeaderButtons = function() end,
    ShowCenterNotice = function(message, durationSeconds, dungeonName, activityID, opts)
      state.centerNotice = {
        message = message,
        durationSeconds = durationSeconds,
        dungeonName = dungeonName,
        activityID = activityID,
        opts = opts,
      }
      state.centerNoticeHistory = state.centerNoticeHistory or {}
      table.insert(state.centerNoticeHistory, state.centerNotice)
    end,
    ShowDemoCenterNotices = function(notices)
      state.demoCenterNotices = notices
    end,
    ShowInviteHint = function(payload, durationSeconds, searchResultID)
      state.inviteHintPayload = payload
      state.inviteHintDurationSeconds = durationSeconds
      state.inviteHintSearchResultID = searchResultID
    end,
    SetDemoCenterNoticesVisible = function(visible)
      state.demoCenterNoticesVisible = visible
    end,
    ResetInspectAll = function() end,
    CaptureRioBaselineSnapshot = function() end,
    ClearRioBaselineSnapshot = function() end,
    EnableRioDeltaDisplay = function() end,
    UpdateMPlusTeleportButton = function() end,
    SetCenterNoticeVisible = function() end,
    SetPortalNavigatorVisible = function(visible)
      state.portalNavigatorVisible = visible
    end,
    GetActiveLocaleTag = function()
      return "enUS"
    end,
    ShowPortalNavigatorNotice = function(layout)
      state.portalNavigatorLayout = layout
      state.portalNavigatorVisible = true
    end,
    inviteHint = {
      frame = {
        Hide = function()
          state.inviteHintHidden = true
        end,
      },
    },
    TriggerGroupRosterUpdate = function() end,
    ToggleMainFrameVisibility = function() end,
    ApplyLocalizationToUI = function() end,
    inspectController = {
      EnqueueInspect = function() end,
    },
    GetRoster = function()
      return state.roster
    end,
    ResolveStatusTargetMapID = function()
      return nil
    end,
    ClearLatestQueueTarget = function() end,
    mainFrame = {
      IsShown = function()
        return state.mainFrameShown == true
      end,
    },
    mainUI = {
      SetPositionChangedHandler = function(handler)
        state.mainUIPositionChangedHandler = handler
      end,
    },
    rosterPanelController = {
      RefreshCdTracker = function()
        state.cdRefreshes = (state.cdRefreshes or 0) + 1
      end,
      RefreshReadyCheckState = function()
        state.readyCheckRefreshes = (state.readyCheckRefreshes or 0) + 1
      end,
      RefreshKickColumn = function()
        state.kickRefreshes = (state.kickRefreshes or 0) + 1
      end,
      RefreshKillTrackRow = function()
        state.killTrackRowRefreshes = (state.killTrackRowRefreshes or 0) + 1
      end,
      SetCdController = function(ctrl)
        state.cdController = ctrl
      end,
    },
    SetReadyCheckActive = function(active)
      state.readyCheckActive = active == true
    end,
    SetReadyCheckReadyUntil = function(unit, untilTime)
      state.readyCheckReadyUntil = state.readyCheckReadyUntil or {}
      state.readyCheckReadyUntil[unit] = untilTime
    end,
    SetReadyCheckDeclinedUntil = function(unit, untilTime)
      state.readyCheckDeclinedUntil = state.readyCheckDeclinedUntil or {}
      state.readyCheckDeclinedUntil[unit] = untilTime
    end,
    ClearAllReadyCheckReady = function()
      state.readyCheckReadyUntil = {}
    end,
    ClearAllReadyCheckDeclined = function()
      state.readyCheckDeclinedUntil = {}
    end,
    TriggerShareKeysCooldown = function(seconds)
      state.shareKeysCooldownSeconds = seconds
      state.shareKeysCooldownHistory = state.shareKeysCooldownHistory or {}
      table.insert(state.shareKeysCooldownHistory, seconds)
    end,
    ClearShareKeysCooldown = function()
      state.shareKeysCooldownCleared = (state.shareKeysCooldownCleared or 0) + 1
      state.shareKeysCooldownSeconds = nil
    end,
    ShowRoleDeathAlert = function(role, unit)
      state.deathAlertPreviews = state.deathAlertPreviews or {}
      table.insert(state.deathAlertPreviews, {
        role = role,
        unit = unit,
      })
    end,
    ShowPowerInfusionAnnounce = function(casterName, recipientName, isLocalRecipient)
      state.powerInfusionPreviews = state.powerInfusionPreviews or {}
      table.insert(state.powerInfusionPreviews, {
        casterName = casterName,
        recipientName = recipientName,
        isLocalRecipient = isLocalRecipient == true,
      })
    end,
    IsRaidGroup = function()
      return state.isRaidGroup == true
    end,
    isInGroup = function()
      return state.inGroup == true
    end,
    isInInstanceGroup = function()
      return state.inInstanceGroup == true
    end,
    GetActiveChallengeMapID = function()
      return state.activeChallengeMapID
    end,
  }

  ctx.ApplyHotkeyBindings = function()
    if ctx.bindingController and type(ctx.bindingController.ApplyHotkeyBindings) == "function" then
      ctx.bindingController.ApplyHotkeyBindings()
    end
  end

  return ctx
end

local function BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, initial)
  initial = initial or {}

  local state = {
    time = tonumber(initial.time) or 0,
    mainFrameShown = initial.mainFrameShown == true,
    inGroup = initial.inGroup ~= false,
    inInstanceGroup = initial.inInstanceGroup == true,
    isRaidGroup = initial.isRaidGroup == true,
    activeChallengeMapID = initial.activeChallengeMapID == false and nil or (initial.activeChallengeMapID or 559),
    mplusTimerData = initial.mplusTimerData,
    sentKick = {},
    tickers = {},
    createdFrames = {},
    roster = initial.roster or {
      player = { name = "Player", realm = "Realm" },
    },
    db = initial.db or {},
  }

  local kickInfo = BuildDefaultKickInfo(initial)

  WithGlobals(BuildGlobalsEnv(state), function()
    local addon = LoadAddonModules({
      "isiLive_season_data.lua",
      "isiLive_status.lua",
      "isiLive_dungeon_location.lua",
      "isiLive_factory_controllers.lua",
      "isiLive_factory_kick_tracker.lua",
    }, {
      _FactoryInternal = {},
      KickTracker = BuildKickTrackerModule(state, initial, kickInfo),
      MplusTimer = {
        GetTimerData = function()
          return state.mplusTimerData
        end,
        SetDemoData = function(data)
          state.mplusDemoData = data
        end,
        ClearDemoData = function()
          state.mplusDemoData = nil
          state.mplusDemoCleared = (state.mplusDemoCleared or 0) + 1
        end,
      },
      KillTrack = {
        SetDemoData = function(data)
          state.killTrackDemoData = data
        end,
        ClearDemoData = function()
          state.killTrackDemoData = nil
          state.killTrackDemoCleared = (state.killTrackDemoCleared or 0) + 1
        end,
        OnUpdate = function(callback)
          state.killTrackCallbacks = state.killTrackCallbacks or {}
          table.insert(state.killTrackCallbacks, callback)
        end,
        SetDebugLogger = function() end,
      },
      MobNameplate = {
        SetEnabled = function(enabled)
          state.mobNameplateEnabled = enabled
        end,
        SetFormat = function(format)
          state.mobNameplateFormat = format
        end,
        SetAppearance = function(appearance)
          state.mobNameplateAppearance = appearance
        end,
        SetTestMode = function(enabled, percent, opts)
          state.mobNameplateTestMode = enabled
          state.mobNameplateTestPercent = percent
          state.mobNameplateTestOpts = opts
          state.mobNameplateTestModeHistory = state.mobNameplateTestModeHistory or {}
          table.insert(state.mobNameplateTestModeHistory, enabled)
        end,
        RefreshActive = function()
          state.mobNameplateActiveRefreshes = (state.mobNameplateActiveRefreshes or 0) + 1
        end,
        RefreshAll = function()
          state.mobNameplateRefreshes = (state.mobNameplateRefreshes or 0) + 1
        end,
      },
      MobTooltip = {
        SetEnabled = function(enabled)
          state.mobTooltipEnabled = enabled
        end,
      },
      LFGFlags = {
        SetEnabled = function(enabled)
          state.lfgFlagsEnabled = enabled
        end,
        SetGroupBonusesEnabled = function(enabled)
          state.lfgGroupBonusesEnabled = enabled
        end,
      },
      StatsBox = {
        SetDemoData = function(data)
          state.statsBoxDemoData = data
          state.statsBoxDemoHistory = state.statsBoxDemoHistory or {}
          table.insert(state.statsBoxDemoHistory, data)
        end,
        ClearDemoData = function()
          state.statsBoxDemoData = nil
          state.statsBoxDemoCleared = (state.statsBoxDemoCleared or 0) + 1
        end,
        SetEnabled = function(enabled)
          state.statsBoxEnabled = enabled
        end,
        ApplySettings = function()
          state.statsBoxApplySettings = (state.statsBoxApplySettings or 0) + 1
        end,
      },
      SoundUtils = {
        PlayBattleResReady = function()
          state.battleResReadySoundCalls = (state.battleResReadySoundCalls or 0) + 1
          return true
        end,
        PlayBloodlust = function()
          state.bloodlustSoundCalls = (state.bloodlustSoundCalls or 0) + 1
        end,
        PlayBloodlustReady = function()
          state.bloodlustReadySoundCalls = (state.bloodlustReadySoundCalls or 0) + 1
          return true
        end,
        PlayReadyCheckComplete = function()
          state.readyCheckCompleteSoundCalls = (state.readyCheckCompleteSoundCalls or 0) + 1
          return true
        end,
        PlayIncomingSummon = function()
          state.incomingSummonSoundCalls = (state.incomingSummonSoundCalls or 0) + 1
          return true
        end,
        StopAllActiveSounds = function()
          state.stopAllActiveSoundsCalls = (state.stopAllActiveSoundsCalls or 0) + 1
        end,
      },
      SimulationTablet = {
        CreateController = function(opts)
          state.simulationTabletOpts = opts
          return {
            Show = function()
              state.simulationTabletControllerShown = true
              state.simulationTabletControllerShowCalls = (state.simulationTabletControllerShowCalls or 0) + 1
            end,
            Hide = function()
              state.simulationTabletControllerShown = false
              state.simulationTabletControllerHideCalls = (state.simulationTabletControllerHideCalls or 0) + 1
            end,
            Toggle = function()
              state.simulationTabletControllerToggles = (state.simulationTabletControllerToggles or 0) + 1
            end,
            RefreshDock = function()
              state.simulationTabletDockRefreshes = (state.simulationTabletDockRefreshes or 0) + 1
            end,
          }
        end,
      },
    })

    local ctx = BuildControllerContext(state, addon, initial)

    addon._FactoryInternal.InitializeFactorySecondaryControllers(ctx)
    state.ctx = ctx
    state.addon = addon
  end)

  return state
end

addonTable._FactorySecondaryTests = addonTable._FactorySecondaryTests or {}
addonTable._FactorySecondaryTests.BuildFactorySecondaryControllerState = BuildFactorySecondaryControllerState

local function RegisterTestModeDemoDataTests(test, Assert, WithGlobals, LoadAddonModules)
  test("Simulation tablet before-key-start action idles the timer and keeps the demo target", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      db = { powerInfusionTextEnabled = false },
    })
    WithGlobals(BuildGlobalsEnv(state), function()
      state.addon._FactoryInternal.FactoryDemo.InitializeSimulationTablet(state.ctx)
      state.ctx.EnterFullDummyPreview()
      state.ctx.ToggleSimulationTablet()
      local preKey
      for _, action in ipairs(state.simulationTabletOpts.getActions()) do
        if action.id == "C5" then
          preKey = action
        end
      end
      preKey = Assert.NotNil(preKey, "the tablet must offer the before-key-start action")
      Assert.Equal(preKey.category, "prekey", "the action sits on the before-key tab")
      local refreshesBefore = state.killTrackRowRefreshes or 0
      preKey.run()
      Assert.False(state.killTrackDemoData.active, "before the key the killtracker is idle")
      Assert.Equal(state.killTrackDemoData.mapID, 249, "the idle killtracker keeps the demo target map")
      Assert.Equal(state.mplusDemoCleared, 1, "before the key the M+ timer shows no run")
      Assert.Equal(state.latestQueueState.mapID, 249, "the demo target stays set for the pulsing name")
      Assert.Equal(state.killTrackRowRefreshes, refreshesBefore + 1, "the action refreshes the kill-track row")
      Assert.Equal(state.ctx._demoTargetKey.mapID, 249, "the demo target key names the demo dungeon")
      Assert.Equal(state.ctx._demoTargetKey.level, 15, "the demo target key carries the demo key level")
      state.testModeOpts.clearDemoTimerData()
      Assert.Nil(state.ctx._demoTargetKey, "leaving the preview drops the demo target level")
    end)
  end)

  test("Simulation tablet key end buttons show every banner and end it", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      db = { powerInfusionTextEnabled = false },
    })
    WithGlobals(BuildGlobalsEnv(state), function()
      state.addon._FactoryInternal.FactoryDemo.InitializeSimulationTablet(state.ctx)
      state.ctx.EnterFullDummyPreview()
      state.ctx.ToggleSimulationTablet()
      local played, clears = {}, 0
      local panel = state.ctx.rosterPanelController
      panel.PlayKillTrackRunEnd = function(outcome)
        table.insert(played, outcome)
      end
      panel.ClearKillTrackRunEnd = function()
        clears = clears + 1
      end
      local byId = {}
      for _, action in ipairs(state.simulationTabletOpts.getActions()) do
        byId[action.id] = action
      end
      Assert.Nil(byId.C11, "the separate end button is gone: a second click ends the banner")
      for _, id in ipairs({ "C7", "C8", "C9", "C10" }) do
        Assert.Equal(Assert.NotNil(byId[id], id .. " must exist").category, "keyend", id .. " sits on the key end tab")
        byId[id].run()
      end
      Assert.Equal(table.concat(played, ","), "timed,late,abandoned,left", "one button per outcome")
      Assert.Equal(clears, 0, "switching between outcomes does not end the banner")
      byId.C10.run()
      Assert.Equal(clears, 1, "a second click on the shown outcome ends the banner")
      byId.C10.run()
      Assert.Equal(table.concat(played, ","), "timed,late,abandoned,left,left", "a third click shows it again")
      byId.C5.run()
      Assert.Equal(clears, 2, "the pre-key preview ends the banner")
      state.testModeOpts.clearDemoTimerData()
      Assert.Equal(clears, 3, "leaving the preview ends the banner")
    end)
  end)

  test("Simulation tablet toggles ready check and Share Keys previews with a second click", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      db = { powerInfusionTextEnabled = false },
    })
    WithGlobals(BuildGlobalsEnv(state), function()
      state.addon._FactoryInternal.FactoryDemo.InitializeSimulationTablet(state.ctx)
      state.ctx.EnterFullDummyPreview()
      state.ctx.ToggleSimulationTablet()
      local byId = {}
      for _, action in ipairs(state.simulationTabletOpts.getActions()) do
        byId[action.id] = action
      end
      Assert.Nil(byId.B4, "the separate ready check clear button is gone")
      Assert.Nil(byId.D2, "the separate Share Keys clear button is gone")

      byId.B2.run()
      Assert.True(state.readyCheckActive, "B2 shows the waiting ready check")
      byId.B3.run()
      Assert.False(state.readyCheckActive, "B3 switches to the held result")
      Assert.Equal(state.readyCheckDeclinedUntil.party2, 20, "B3 marks the declined row")
      byId.B3.run()
      Assert.Equal(next(state.readyCheckDeclinedUntil), nil, "a second B3 ends the result preview")
      byId.B2.run()
      byId.B2.run()
      Assert.False(state.readyCheckActive, "a second B2 ends the waiting preview")

      local clearedBefore = state.shareKeysCooldownCleared or 0
      byId.D1.run()
      Assert.Equal(state.shareKeysCooldownSeconds, 30, "D1 starts the simulator cooldown")
      byId.D1.run()
      Assert.Equal(state.shareKeysCooldownCleared, clearedBefore + 1, "a second D1 ends it")
      byId.D1.run()
      Assert.Equal(state.shareKeysCooldownSeconds, 30, "a third D1 starts it again")
    end)
  end)

  test("Simulation tablet loadout check opens the real card for the preview target", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      db = { powerInfusionTextEnabled = false },
    })
    WithGlobals(BuildGlobalsEnv(state), function()
      local previews, hides = {}, 0
      state.addon.LoadoutCheck = {
        ShowPreview = function(mapID, name)
          previews[#previews + 1] = { mapID = mapID, name = name }
          return true
        end,
        HidePreview = function()
          hides = hides + 1
        end,
      }
      state.addon._FactoryInternal.FactoryDemo.InitializeSimulationTablet(state.ctx)
      state.ctx.ToggleSimulationTablet()
      local loadoutAction
      for _, action in ipairs(state.simulationTabletOpts.getActions()) do
        if action.id == "C6" then
          loadoutAction = action
        end
      end
      loadoutAction = Assert.NotNil(loadoutAction, "the tablet must offer the loadout check action")
      Assert.Equal(loadoutAction.category, "prekey", "the action sits on the before-key tab")

      loadoutAction.run()
      Assert.Equal(previews[1].mapID, 249, "without an own key the card opens for the season's first dungeon")
      Assert.Equal(previews[1].name, "King's Rest", "the card names the preview target")

      state.testModeOpts.setDemoFeatureData()
      Assert.Equal(#previews, 1, "the demo start opens no card of its own")
      state.addon._FactoryInternal.FactoryDemo.ApplyFullPreview(state.ctx)
      Assert.Equal(#previews, 1, "the full preview leaves the card to C6, it would cover the portal navigator")
      state.testModeOpts.clearDemoFeatureData()
      Assert.Equal(hides, 1, "leaving the preview closes the real card")
    end)
  end)

  test("Simulation tablet previews follow the player's own keystone", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      db = { powerInfusionTextEnabled = false },
    })
    local env = BuildGlobalsEnv(state)
    env.C_MythicPlus = {
      GetOwnedKeystoneChallengeMapID = function()
        return 399
      end,
      GetOwnedKeystoneLevel = function()
        return 12
      end,
    }
    WithGlobals(env, function()
      state.ctx.EnterFullDummyPreview()
      state.addon._FactoryInternal.FactoryDemo.ApplyFullPreview(state.ctx)
      local accepted = state.demoCenterNotices[1]
      Assert.Equal(accepted.showOptions.teleportMapID, 399, "the invite card targets the own keystone dungeon")
      Assert.Equal(
        accepted.showOptions.fields[1].value,
        "Ruby Life Pools +12",
        "the invite card carries the own key level"
      )
      Assert.Equal(state.mplusDemoData.keyLevel, 12, "the M+ timer runs the own key level")
      Assert.Equal(state.killTrackDemoData.mapID, 399, "the killtracker runs the own keystone dungeon")
    end)
  end)

  test("Factory test mode populates timer, cooldown and kill-track demo data", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      db = {
        powerInfusionTextEnabled = false,
        timePaceEnabled = false,
      },
    })

    Assert.NotNil(state.testModeOpts, "factory must pass test-mode options into the controller")
    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.EnterFullDummyPreview()
      -- The demo opens quietly: window, dummy group, timer and tablet only.
      Assert.True(state.simulationTabletShown == true, "the demo start opens the simulation tablet")
      Assert.Nil(state.deathAlertPreviews, "the demo start plays no death alert")
      Assert.Nil(state.powerInfusionPreviews, "the demo start shows no Power Infusion alert")
      Assert.Nil(state.readyCheckCompleteSoundCalls, "the demo start plays no sound")
      Assert.Nil(state.portalNavigatorLayout, "the demo start opens no portal navigator")
      Assert.Nil(state.demoCenterNotices, "the demo start shows no card")
      Assert.False(state.statsBoxEnabled == true, "the demo start leaves the stats box to its action")
      state.addon._FactoryInternal.FactoryDemo.ApplyFullPreview(state.ctx)
    end)

    Assert.NotNil(state.mplusDemoData, "test mode must populate M+ timer demo data")
    Assert.True(state.mplusDemoData.running, "M+ timer demo data must represent a running key")
    Assert.Equal(state.mplusDemoData.keyLevel, 15, "M+ timer demo data must expose the started key level")
    Assert.NotNil(state.killTrackDemoData, "test mode must populate bottom M+ forces tracker demo data")
    Assert.True(state.killTrackDemoData.active, "kill-track demo data must be active")
    Assert.Equal(state.killTrackDemoData.percent, 47.34, "kill-track demo percent must match the preview value")
    Assert.Equal(state.killTrackRowRefreshes, 1, "test mode must refresh the kill-track row after demo data is set")
    Assert.NotNil(state.latestQueueState, "test mode must populate a demo target dungeon context")
    Assert.Equal(
      state.latestQueueState.dungeonName,
      "King's Rest",
      "demo target must be the first dungeon of the active season"
    )
    Assert.Equal(state.latestQueueState.mapID, 249, "demo target dungeon map must match kill-track preview map")
    Assert.Equal(state.killTrackDemoData.mapID, 249, "kill-track demo must use the active season demo target")

    Assert.NotNil(state.afterCallbacks, "test mode must defer CD tracker demo data until controller creation")
    state.afterCallbacks[1]()
    Assert.NotNil(state.cdTrackerDemoData, "test mode must populate combat cooldown demo data")
    Assert.Nil(state.statsBoxDemoHistory, "the stats box shows the character's own stats, no demo values")
    Assert.True(state.statsBoxEnabled == true, "test mode must enable the stats box surface")
    Assert.True(state.lfgFlagsEnabled == true, "test mode must enable LFG language flags")
    Assert.True(state.lfgGroupBonusesEnabled == true, "test mode must enable LFG group-bonus markers")
    Assert.True(state.mobTooltipEnabled == true, "test mode must enable M+ forces tooltip demo surface")
    Assert.True(state.mobNameplateTestMode == true, "test mode must enable nameplate forces demo mode")
    Assert.Equal(state.mobNameplateTestPercent, "12.34", "nameplate demo percent must be explicit")
    Assert.NotNil(state.mobNameplateTestOpts, "nameplate demo must pass an explicit demo context")
    Assert.Equal(state.mobNameplateTestOpts.activeMapID, 249, "nameplate demo must use the demo target map context")
    Assert.Nil(state.mobNameplateFormat, "nameplate demo must not override the user's percent format settings")
    Assert.Nil(state.mobNameplateAppearance, "nameplate demo must not override the user's appearance settings")
    Assert.False(state.readyCheckActive, "demo mode must use finished ready-check hold states, not live active status")
    Assert.Equal(state.readyCheckReadyUntil.player, 20, "demo mode must mark the player ready for the hold preview")
    Assert.Equal(state.readyCheckReadyUntil.party1, 20, "demo mode must mark one party row ready for the hold preview")
    Assert.Equal(state.readyCheckDeclinedUntil.party2, 20, "demo mode must mark one party row declined")
    Assert.Equal(state.readyCheckRefreshes, 1, "demo mode must refresh ready-check row decoration")
    Assert.Equal(state.shareKeysCooldownSeconds, 18, "demo mode must show the mirrored share-keys cooldown state")
    Assert.True(state.db.powerInfusionTextEnabled == true, "demo mode must enable the PI text preview setting")
    Assert.True(state.db.timePaceEnabled == true, "demo mode must show the time strip on the forces bar")
    Assert.True(state.simulationTabletShown == true, "demo mode must show the simulation tablet")
    Assert.Equal(state.simulationTabletShowCalls, 1, "demo mode must show the simulation tablet once")
    Assert.NotNil(state.deathAlertPreviews, "demo mode must preview death alerts")
    Assert.Equal(state.deathAlertPreviews[1].role, "TANK", "demo mode must show the tank death alert preview")
    Assert.Equal(state.deathAlertPreviews[2].role, "DAMAGER", "demo mode must exercise the DPS death tracking path")
    Assert.NotNil(state.powerInfusionPreviews, "demo mode must preview Power Infusion")
    Assert.Equal(
      state.powerInfusionPreviews[1].casterName,
      "Velindra-Hyjal",
      "demo mode must use an explicit PI priest name"
    )
    Assert.Equal(
      state.powerInfusionPreviews[1].recipientName,
      "Player",
      "demo mode must put Power Infusion on the loaded player"
    )
    Assert.True(
      state.powerInfusionPreviews[1].isLocalRecipient,
      "demo mode PI preview must exercise the local center-alert path"
    )
    Assert.Equal(state.readyCheckCompleteSoundCalls, 1, "demo mode must preview the ready-check-complete sound")
    Assert.Nil(state.ttsPreviews, "demo mode must not preview removed native TTS")
    Assert.NotNil(state.portalNavigatorLayout, "test mode must show the portal navigator demo")
    Assert.Equal(
      state.portalNavigatorLayout.eyebrow,
      "Portal - Navigation",
      "portal navigator demo must render the blue header eyebrow"
    )
    Assert.Equal(
      state.portalNavigatorLayout.title,
      "isiLive - Midnight Season Two M+ Navigator",
      "portal navigator demo must render the season navigator title"
    )
    Assert.Equal(#state.portalNavigatorLayout.entries, 5, "portal navigator demo must render all five portal positions")
    local portalEntriesBySlot = {}
    for _, entry in ipairs(state.portalNavigatorLayout.entries) do
      portalEntriesBySlot[entry.slot] = entry
    end
    Assert.Equal(
      portalEntriesBySlot.half_left.icon,
      "icon-249",
      "demo half-left portal must use the King's Rest teleport icon"
    )
    Assert.Equal(
      portalEntriesBySlot.center.icon,
      "icon-399",
      "demo center portal must use the Ruby Life Pools teleport icon"
    )
    Assert.Equal(
      portalEntriesBySlot.half_right.icon,
      "icon-250",
      "demo half-right portal must use the Temple of Sethraliss teleport icon"
    )
    -- The demo reuses the live navigator layout: the active season's mapped slots
    -- carry its dungeons, its `false` slots render as unoccupied.
    Assert.Equal(
      portalEntriesBySlot.center.destination,
      "Ruby Life Pools",
      "demo center portal must name the active season's center dungeon"
    )
    Assert.False(portalEntriesBySlot.center.isEmpty == true, "a mapped demo portal must not render as unoccupied")
    Assert.True(portalEntriesBySlot.left.isEmpty == true, "an unmapped demo portal must render as unoccupied")
    Assert.True(portalEntriesBySlot.right.isEmpty == true, "an unmapped demo portal must render as unoccupied")
    Assert.Equal(
      portalEntriesBySlot.left.detail,
      "Unoccupied",
      "an unmapped demo portal must carry the unoccupied hint"
    )
    Assert.Nil(portalEntriesBySlot.left.icon, "an unmapped demo portal must not synthesize an icon")
    Assert.Nil(portalEntriesBySlot.left.spellID, "an unmapped demo portal must not synthesize a teleport")
    Assert.Nil(portalEntriesBySlot.right.icon, "an unmapped demo portal must not synthesize an icon")
    Assert.NotNil(state.demoCenterNotices, "test mode must show the demo center notices without replacing each other")
    Assert.Equal(#state.demoCenterNotices, 2, "test mode must show both center notice demo variants at once")
    Assert.Nil(state.inviteHintPayload, "test mode must not show the removed pre-accept invite hint preview")
    local acceptedNotice = state.demoCenterNotices[1]
    local difficultyNotice = state.demoCenterNotices[2]
    Assert.Equal(acceptedNotice.dungeonName, "King's Rest", "center notice demo must use the demo target")
    Assert.Equal(
      acceptedNotice.showOptions.teleportMapID,
      249,
      "center notice demo must configure a verified map portal"
    )
    Assert.Nil(acceptedNotice.showOptions.teleportLabel, "center notice demo must omit the redundant teleport header")
    Assert.Nil(acceptedNotice.showOptions.frameWidth, "the card stack sets the width of the demo card too")
    Assert.Equal(
      acceptedNotice.showOptions.fields[1].value,
      "King's Rest +15",
      "the live builder renders the simulated key level in the dungeon row"
    )
    Assert.Equal(
      acceptedNotice.showOptions.fields[2].value,
      "isiLive-Demo",
      "accepted-invite demo notice must render the simulated leader row"
    )
    Assert.Equal(
      acceptedNotice.showOptions.fields[3].label,
      "Navigation:",
      "accepted-invite demo notice must render the live navigation row"
    )
    Assert.Equal(
      acceptedNotice.showOptions.fields[3].value,
      "Zuldazar\nPortal Millennia's Threshold",
      "accepted-invite demo notice navigation must come from the curated season entrance"
    )
    Assert.Equal(
      difficultyNotice.showOptions.title,
      "isiLive - Dungeon entered",
      "demo mode must preview the non-mythic dungeon-entry center notice beside the target notice"
    )
    Assert.Equal(
      difficultyNotice.showOptions.fields[1].value,
      "King's Rest · Normal",
      "outside an instance the dungeon-entry card names the preview target and the normal difficulty"
    )
    Assert.True(
      difficultyNotice.showOptions.fields[2].warning == true,
      "non-mythic demo notice hint must be marked as a warning row"
    )
    Assert.True(
      difficultyNotice.showOptions.fields[2].blink == true,
      "non-mythic demo notice hint must blink for emphasis"
    )

    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.ExitTestMode()
    end)
    Assert.Nil(state.mplusDemoData, "test mode exit must clear M+ timer demo data")
    Assert.Nil(state.killTrackDemoData, "test mode exit must clear kill-track demo data")
    Assert.Equal(state.mplusDemoCleared, 1, "M+ timer demo data must be cleared once")
    Assert.Equal(state.killTrackDemoCleared, 1, "kill-track demo data must be cleared once")
    Assert.Nil(state.statsBoxDemoData, "test mode exit leaves no stats-box demo data")
    Assert.Equal(state.statsBoxDemoCleared, 2, "the preview and its exit both drop stats-box demo data")
    Assert.False(state.mobNameplateTestMode, "test mode exit must disable nameplate forces demo mode")
    Assert.Equal(next(state.readyCheckReadyUntil), nil, "test mode exit must clear ready-check ready holds")
    Assert.Equal(next(state.readyCheckDeclinedUntil), nil, "test mode exit must clear ready-check declined holds")
    Assert.Equal(state.shareKeysCooldownCleared, 1, "test mode exit must clear the demo share-keys cooldown")
    Assert.Nil(state.shareKeysCooldownSeconds, "test mode exit must leave no demo share-keys cooldown")
    Assert.Equal(state.db.powerInfusionTextEnabled, false, "test mode exit must restore the previous PI text setting")
    Assert.Equal(state.db.timePaceEnabled, false, "test mode exit must restore the previous time pace setting")
    Assert.False(state.portalNavigatorVisible, "test mode exit must hide the portal navigator demo")
    Assert.False(state.demoCenterNoticesVisible, "test mode exit must hide the stacked demo center notices")
    Assert.False(state.simulationTabletShown, "test mode exit must hide the simulation tablet")
    Assert.Equal(state.simulationTabletHideCalls, 1, "test mode exit must hide the simulation tablet once")
  end)

  test("Factory test mode does not show removed pre-accept invite hint demo", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules)

    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.EnterFullDummyPreview()
      state.addon._FactoryInternal.FactoryDemo.ApplyFullPreview(state.ctx)
      state.afterCallbacks[1]()

      Assert.Nil(state.inviteHintPayload, "removed pre-accept invite hint demo must not be shown")
      Assert.NotNil(state.demoCenterNotices, "accepted/group target center notices must still be previewed")
      Assert.Equal(#state.demoCenterNotices, 2, "center notice demos remain available after removing invite hint")
    end)
  end)

  test("Factory demo simulation tablet no longer offers the moved VIP DK action", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules)

    WithGlobals(BuildGlobalsEnv(state), function()
      state.addon._FactoryInternal.FactoryDemo.InitializeSimulationTablet(state.ctx)
      -- The tablet controller is created on first open (`/isilive sim`).
      state.ctx.ToggleSimulationTablet()
      for _, action in ipairs(state.simulationTabletOpts.getActions()) do
        Assert.True(action.id ~= "E5", "the VIP DK preview moved to isiBlightfallTracker")
      end
    end)
  end)

  test("Factory demo simulation tablet is created on the first open, not at initialization", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules)

    WithGlobals(BuildGlobalsEnv(state), function()
      state.addon._FactoryInternal.FactoryDemo.InitializeSimulationTablet(state.ctx)
      Assert.Nil(state.simulationTabletOpts, "initialization must not create the tablet controller")
      state.ctx.RefreshSimulationTabletDock()
      state.ctx.HideSimulationTablet()
      Assert.Nil(state.simulationTabletOpts, "dock refresh and hide before the first open create nothing")
      Assert.Nil(state.simulationTabletDockRefreshes, "there is no tablet to dock before the first open")

      Assert.True(state.ctx.ToggleSimulationTablet(), "the first toggle must open the tablet")
      local firstOpts = state.simulationTabletOpts
      Assert.NotNil(firstOpts, "the first open must create the tablet controller")
      Assert.Equal(state.simulationTabletControllerToggles, 1, "the first open must toggle the new tablet")

      state.ctx.ShowSimulationTablet()
      state.ctx.ToggleSimulationTablet()
      Assert.True(state.simulationTabletOpts == firstOpts, "later opens must reuse the same controller")
      state.ctx.RefreshSimulationTabletDock()
      Assert.Equal(state.simulationTabletDockRefreshes, 1, "an existing tablet is docked")
    end)
  end)

  test("Factory demo simulation tablet builds safe actions and runs preview hooks", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules)

    WithGlobals(BuildGlobalsEnv(state), function()
      state.addon._FactoryInternal.FactoryDemo.InitializeSimulationTablet(state.ctx)
      -- The tablet controller is created on first open (`/isilive sim`).
      state.ctx.ToggleSimulationTablet()
      Assert.NotNil(state.simulationTabletOpts, "simulation tablet must be initialized through the demo factory")
      Assert.True(
        state.simulationTabletOpts.anchorFrame == state.ctx.mainFrame,
        "simulation tablet must receive the live main frame as its responsive anchor"
      )
      Assert.True(
        type(state.ctx.RefreshSimulationTabletDock) == "function",
        "factory must expose a late-bound dock refresh for UI scale changes"
      )
      Assert.True(
        state.mainUIPositionChangedHandler == state.ctx.RefreshSimulationTabletDock,
        "factory must bind main-frame position changes to the simulator dock refresh"
      )
      state.ctx.RefreshSimulationTabletDock()
      local actions = state.simulationTabletOpts.getActions()
      -- 37 fixed actions plus one button per language and per font choice of
      -- the modules this harness loads.
      local generated, fixed = 0, 0
      for _, action in ipairs(actions) do
        if action.category == "lang" then
          generated = generated + 1
        else
          fixed = fixed + 1
        end
      end
      Assert.Equal(fixed, 37, "simulation tablet must expose the full action palette")
      local languages = state.ctx.addonTable.Languages
      local common = state.ctx.addonTable.UICommon
      Assert.Equal(
        generated,
        (languages and #languages.SETTINGS_SUPPORTED or 0) + (common and #common.BUILTIN_FONT_CHOICES or 0),
        "the language section carries one button per language and per font"
      )
      local sectionOf = {}
      for _, action in ipairs(actions) do
        Assert.True(action.id ~= "A0", "the blocked pre-accept placeholder is gone from the tablet")
        sectionOf[action.id] = action.category
      end
      for _, section in ipairs(state.addon._FactoryInternal.FactoryDemo.TABLET_SECTIONS) do
        for _, id in ipairs(section.ids) do
          Assert.Equal(sectionOf[id], section.key, id .. " must sit in its listed section")
        end
      end

      -- The language buttons run the real language switch, which confirms in
      -- chat; this harness has no chat printer of its own.
      state.ctx.Print = state.ctx.Print or function() end
      for index = 1, #actions do
        Assert.True(type(actions[index].run) == "function", "action " .. actions[index].id .. " must be executable")
        actions[index].run()
      end
      if state.afterCallbacks and state.afterCallbacks[1] then
        state.afterCallbacks[1]()
      end
    end)

    Assert.Equal(state.simulationTabletControllerToggles, 1, "the first open toggles the tablet once")
    Assert.Equal(state.simulationTabletDockRefreshes, 1, "factory dock refresh must reach the tablet controller")
    Assert.NotNil(state.centerNoticeHistory, "notice simulations must render center notices")
    Assert.True(#state.centerNoticeHistory >= 3, "multiple notice simulations must be covered")
    Assert.Equal(
      state.shareKeysCooldownHistory[#state.shareKeysCooldownHistory],
      30,
      "share-keys cooldown action must use the simulator lock"
    )
    Assert.Equal(state.shareKeysCooldownCleared, 1, "the reset ends the share-keys cooldown of the full preview")
    Assert.Equal(
      state.mplusDemoCleared,
      2,
      "the before-key-start action and the cleanup action must each clear M+ timer demo data"
    )
    Assert.Equal(state.killTrackDemoCleared, 1, "cleanup action must clear kill-track demo data")
    Assert.NotNil(state.portalNavigatorLayout, "portal action must show the portal navigator")
    local nameplateWasEnabled = false
    for _, enabled in ipairs(state.mobNameplateTestModeHistory or {}) do
      if enabled == true then
        nameplateWasEnabled = true
      end
    end
    Assert.True(nameplateWasEnabled, "nameplate forces action must enable test mode")
    Assert.True(state.lfgFlagsEnabled == true, "LFG action must enable language flags")
    Assert.True(state.lfgGroupBonusesEnabled == true, "LFG action must enable bonus markers")
    Assert.Nil(state.statsBoxDemoHistory, "the stats action shows the character's own stats")
    Assert.True(state.statsBoxEnabled == true, "the stats action shows the stats box")
    Assert.Equal(state.incomingSummonSoundCalls, 1, "incoming summon action must play the local summon preview sound")
    Assert.True(#state.deathAlertPreviews >= 5, "death alert actions must call preview hooks")
    local sawTank = false
    local sawHealer = false
    for _, preview in ipairs(state.deathAlertPreviews or {}) do
      if preview.role == "TANK" and preview.unit == "party1" then
        sawTank = true
      elseif preview.role == "HEALER" and preview.unit == "party2" then
        sawHealer = true
      end
    end
    Assert.True(sawTank, "tank-dead action must run as a standalone preview")
    Assert.True(sawHealer, "healer-dead action must run as a standalone preview")
    Assert.NotNil(state.powerInfusionPreviews, "PI preview action must call the announce hook")
    Assert.True(#state.powerInfusionPreviews >= 2, "PI preview must run from full preview and its standalone action")
    local sawLocalPi = false
    for _, preview in ipairs(state.powerInfusionPreviews or {}) do
      if
        preview.casterName == "Velindra-Hyjal"
        and preview.recipientName == "Player"
        and preview.isLocalRecipient == true
      then
        sawLocalPi = true
      end
    end
    Assert.True(sawLocalPi, "PI preview action must use the local recipient announce path")
    Assert.True(state.readyCheckCompleteSoundCalls >= 2, "sound action must play ready-check preview")
    Assert.Nil(state.ttsPreviews, "sound action must not speak removed TTS preview")
    local titles = {}
    for _, notice in ipairs(state.centerNoticeHistory) do
      titles[#titles + 1] = notice.opts and notice.opts.title or notice.message
    end
    local seen = table.concat(titles, "|")
    Assert.True(seen:find("Raid invite accepted", 1, true) ~= nil, "A6 renders the live raid-invite card")
    Assert.True(seen:find("Raid entered", 1, true) ~= nil, "A7 renders the live raid-entry card")
    Assert.True(seen:find("LFG key search", 1, true) ~= nil, "A3 renders the own-key-search variant")
  end)

  test("Factory combat exit ends only an active preview and keeps the solo roster rebuildable", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules)
    local wasInGroupWrites = {}
    state.ctx.SetWasInGroup = function(value)
      wasInGroupWrites[#wasInGroupWrites + 1] = value
    end

    WithGlobals(BuildGlobalsEnv(state), function()
      Assert.False(state.ctx.ExitTestModeForCombat(), "without a preview the combat exit is a no-op")
      Assert.Equal(state.combatExitCalls, nil, "an inactive preview must not reach the controller")
      state.testModeActive = true
      Assert.True(state.ctx.ExitTestModeForCombat(), "an active preview ends on combat start")
    end)

    Assert.Equal(state.combatExitCalls, 1, "the combat exit must use the frame-keeping controller path")
    Assert.Equal(wasInGroupWrites[1], true, "the solo player entry must be rebuilt after the preview")
  end)

  test("Factory demo cleanup stops active preview sounds", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules)

    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.EnterFullDummyPreview()
      state.ctx.ExitTestMode()
    end)

    Assert.Equal(state.stopAllActiveSoundsCalls, 1, "test-mode exit must stop all active preview sounds")
  end)

  test("Factory test mode shows portal navigator demo with matching header texts", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules)

    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.EnterFullDummyPreview()
      Assert.Nil(state.portalNavigatorLayout, "the demo start opens no portal navigator")
      state.addon._FactoryInternal.FactoryDemo.ApplyFullPreview(state.ctx)
    end)

    Assert.NotNil(state.portalNavigatorLayout, "the full preview must show the portal navigator demo")
    Assert.Equal(
      state.portalNavigatorLayout.eyebrow,
      "Portal - Navigation",
      "demo portal navigator must pass the blue eyebrow text"
    )
    Assert.Equal(
      state.portalNavigatorLayout.title,
      "isiLive - Midnight Season Two M+ Navigator",
      "demo portal navigator must pass the gold season title"
    )
  end)

  test("Factory test mode does not resize the stats box font setting", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      db = {
        statsBoxFontSizeOffset = -2,
      },
    })

    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.EnterFullDummyPreview()
    end)

    Assert.Equal(state.db.statsBoxFontSizeOffset, -2, "demo mode must not override the stats-box font size")

    state.ctx.ExitTestMode()
    Assert.Equal(state.db.statsBoxFontSizeOffset, -2, "demo exit must preserve the user's stats-box font size")
  end)

  test("Factory test mode temporarily enables notice demo settings", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      db = {
        acceptedInviteNoticeEnabled = false,
        groupJoinNoticeEnabled = false,
      },
    })

    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.EnterFullDummyPreview()
    end)

    Assert.True(state.db.acceptedInviteNoticeEnabled, "demo mode must enable accepted-invite notice preview")
    Assert.True(state.db.groupJoinNoticeEnabled, "demo mode must enable group-join target notice preview")

    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.ExitTestMode()
    end)
    Assert.False(state.db.acceptedInviteNoticeEnabled, "demo exit must restore accepted-invite notice setting")
    Assert.False(state.db.groupJoinNoticeEnabled, "demo exit must restore group-join target notice setting")
  end)

  -- The demo writes into the saved IsiLiveDB; the user's values must be saved
  -- with it so a /reload, logout or crash during the preview can restore them.
  test("Factory demo keeps the user's settings in the saved DB until the preview ends", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      db = { mobNameplateEnabled = true, mplusForcesEstimate = false },
    })

    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.EnterFullDummyPreview()
    end)
    local persisted = state.db.demoFeatureSnapshot
    Assert.True(type(persisted) == "table", "a running demo must persist the user's values")
    Assert.Equal(persisted.values.mobNameplateEnabled, true, "the nameplate choice is persisted")
    Assert.Equal(persisted.values.mplusForcesEstimate, false, "the tooltip choice is persisted")
    Assert.True(persisted.nilKeys.deathAlertEnabled, "an unset demo-owned key is persisted as unset")

    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.ExitTestMode()
    end)
    Assert.Nil(state.db.demoFeatureSnapshot, "a normal demo exit drops the persisted snapshot")
    Assert.Equal(state.db.mplusForcesEstimate, false, "a normal demo exit restores the tooltip choice")
  end)

  test("Factory demo snapshot left by a reload restores the user's settings on load", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      db = { mobNameplateEnabled = true, mplusForcesEstimate = false, mobNameplateFontSize = 18 },
    })

    WithGlobals(BuildGlobalsEnv(state), function()
      state.ctx.EnterFullDummyPreview()
    end)
    Assert.Equal(state.db.mplusForcesEstimate, true, "setup: the demo overrides the saved flag")

    -- /reload while the demo runs: only the saved table survives.
    local reloaded = {}
    for key, value in pairs(state.db) do
      reloaded[key] = value
    end
    reloaded.unrelatedSetting = "kept"
    local restore = state.addon._FactoryInternal.FactoryDemo.RestorePersistedDemoSnapshot
    Assert.True(restore(reloaded), "a persisted snapshot must be restored")
    Assert.Equal(reloaded.mobNameplateEnabled, true, "the nameplate choice survives the reload")
    Assert.Equal(reloaded.mplusForcesEstimate, false, "the tooltip choice survives the reload")
    Assert.Equal(reloaded.mobNameplateFontSize, 18, "a demo-owned value keeps the user's setting")
    Assert.Nil(reloaded.deathAlertEnabled, "a key the user never set returns to unset")
    Assert.Nil(reloaded.demoFeatureSnapshot, "the snapshot is consumed")
    Assert.Equal(reloaded.unrelatedSetting, "kept", "keys outside the demo set are untouched")
    Assert.False(restore(reloaded), "without a snapshot the load changes nothing")
    Assert.False(restore({ demoFeatureSnapshot = "corrupt" }), "a malformed snapshot is dropped")
  end)
end

local function RegisterKillTrackNameplateRefreshTests(test, Assert, WithGlobals, LoadAddonModules)
  test("Factory kill-track updates refresh the kill row and active nameplates", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
    })

    Assert.NotNil(state.killTrackCallbacks, "factory must subscribe to KillTrack updates")
    local callback = Assert.NotNil(state.killTrackCallbacks[1], "KillTrack update callback must be registered")
    callback()

    Assert.Equal(state.killTrackRowRefreshes, 1, "KillTrack update must refresh the lower M+ forces row")
    Assert.Equal(state.mobNameplateActiveRefreshes, 1, "KillTrack update must refresh active nameplate text")
    Assert.Equal(state.mobNameplateRefreshes or 0, 0, "KillTrack update must not rescan all nameplate unit tokens")
  end)
end

local function RegisterPostRaidKickRecoveryTests(test, Assert, WithGlobals, LoadAddonModules)
  test("Factory post-raid kick reply stays unresolved until exact recovery succeeds", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      isRaidGroup = true,
      kickInfo = {
        spellID = 6552,
        hasKick = true,
        onCooldown = false,
        cooldownRemain = 0,
      },
      onKickCacheCooldown = function()
        return false
      end,
    })

    local ticker = FindTicker(state.tickers, 0.5)
    Assert.NotNil(ticker, "secondary controller init must register the kick ticker")
    if type(ticker) ~= "table" or type(ticker.callback) ~= "function" then
      return
    end

    ticker.callback()

    Assert.Equal(state.clearKickInfoCalls or 0, 1, "raid suppression must clear stale local kick sync state")
    Assert.Equal(#state.sentKick, 0, "raid suppression must not send kick sync")

    state.isRaidGroup = false
    local sentAfterRaid = state.ctx.SendOwnKickState()

    Assert.False(sentAfterRaid, "post-raid explicit kick reply must stay unresolved when exact recovery fails")
    Assert.Equal(state.kickResolveCalls or 0, 1, "post-raid unresolved reply must still attempt exact recovery")
    Assert.Equal(state.kickCacheCalls or 0, 1, "post-raid unresolved reply must check exact cooldown data once")
    Assert.Equal(#state.sentKick, 0, "post-raid unresolved reply must not send stale kick data")
    Assert.Equal(state.kickScans or 0, 0, "post-raid unresolved reply must not resume periodic kick scans yet")
    Assert.Equal(
      state.clearKickInfoCalls or 0,
      2,
      "failed post-raid recovery must keep the local kick state unresolved"
    )
    Assert.Equal(state.kickRefreshes or 0, 1, "visible unresolved recovery must refresh the kick column once")
  end)

  test("Factory post-raid kick recovery sends exact no-kick state when spell is unavailable", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      isRaidGroup = true,
      kickInfo = {
        spellID = 6552,
        hasKick = true,
        onCooldown = false,
        cooldownRemain = 0,
      },
      resolveKickSpellID = function()
        return nil
      end,
    })

    local ticker = FindTicker(state.tickers, 0.5)
    Assert.NotNil(ticker, "secondary controller init must register the kick ticker")
    if type(ticker) ~= "table" or type(ticker.callback) ~= "function" then
      return
    end

    ticker.callback()
    state.isRaidGroup = false

    local sentAfterRaid = state.ctx.SendOwnKickState()

    Assert.True(sentAfterRaid, "exact no-kick recovery after raid must complete immediately")
    Assert.Equal(state.kickResolveCalls or 0, 1, "post-raid no-kick recovery must resolve the tracked spell once")
    Assert.Equal(#state.sentKick, 1, "post-raid no-kick recovery must emit one clearing kick sync packet")
    Assert.False(state.sentKick[1].hasKick, "post-raid no-kick recovery must send hasKick=false")
    Assert.NotNil(state.lastSetKickInfo, "post-raid no-kick recovery must update the local kick cache")
    Assert.False(state.lastSetKickInfo.hasKick, "local kick cache must store the exact no-kick state")
  end)

  test("Factory post-raid unresolved kick availability does not invent a no-kick state", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      isRaidGroup = true,
      kickInfo = {
        availabilityResolved = true,
        spellID = 6552,
        hasKick = true,
        onCooldown = false,
        cooldownRemain = 0,
      },
      resolveKickState = function(info)
        info.availabilityResolved = false
        info.spellID = nil
        info.hasKick = false
        info.onCooldown = false
        info.cooldownRemain = 0
        return false
      end,
    })

    local ticker = FindTicker(state.tickers, 0.5)
    Assert.NotNil(ticker, "secondary controller init must register the kick ticker")
    if type(ticker) ~= "table" or type(ticker.callback) ~= "function" then
      return
    end

    ticker.callback()
    state.isRaidGroup = false

    local sentAfterRaid = state.ctx.SendOwnKickState()

    Assert.False(sentAfterRaid, "post-raid unresolved kick availability must stay unsent")
    Assert.Equal(#state.sentKick, 0, "unresolved post-raid kick availability must not invent a no-kick sync packet")
    Assert.Nil(state.lastSetKickInfo, "unresolved post-raid kick availability must not repopulate the local kick cache")
    Assert.Equal(
      state.clearKickInfoCalls or 0,
      2,
      "unresolved post-raid kick availability must keep the local kick sync cache cleared"
    )
  end)

  test("Factory post-raid kick recovery emits exactly one sync after exact cooldown change", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      isRaidGroup = true,
      kickInfo = {
        spellID = 6552,
        hasKick = true,
        onCooldown = false,
        cooldownRemain = 0,
      },
      fireKickCooldownChangedOnCache = true,
      onKickCacheCooldown = function(info)
        info.onCooldown = true
        info.cooldownRemain = 12
      end,
    })

    local ticker = FindTicker(state.tickers, 0.5)
    Assert.NotNil(ticker, "secondary controller init must register the kick ticker")
    if type(ticker) ~= "table" or type(ticker.callback) ~= "function" then
      return
    end

    ticker.callback()

    state.isRaidGroup = false
    local sentAfterRaid = state.ctx.SendOwnKickState()

    Assert.True(sentAfterRaid, "post-raid recovery must succeed once exact cooldown data is available")
    Assert.Equal(
      state.kickCooldownChangedCallbacks or 0,
      1,
      "exact recovery may report one internal cooldown change while rebuilding the local kick state"
    )
    Assert.Equal(#state.sentKick, 1, "post-raid recovery must emit exactly one outgoing kick sync packet")
    Assert.Equal(state.kickRefreshes or 0, 1, "visible post-raid recovery must refresh the kick column exactly once")
    Assert.True(state.sentKick[1].onCooldown, "the single recovered kick sync packet must carry the active cooldown")
    Assert.Equal(
      state.sentKick[1].cooldownRemain,
      12,
      "the recovered kick sync packet must use the exact cooldown remain"
    )
  end)

  test("Factory post-raid unrelated cast keeps kick state unresolved until the tracked kick is observed", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      isRaidGroup = true,
      kickInfo = {
        spellID = 6552,
        hasKick = true,
        onCooldown = false,
        cooldownRemain = 0,
      },
      onKickCacheCooldown = function()
        return false
      end,
      onKickCast = function(info, _state, _unit, spellID)
        if spellID ~= 6552 then
          return false
        end
        info.onCooldown = true
        info.cooldownRemain = 15
        return true
      end,
      fireKickCooldownChangedOnCast = true,
    })

    local ticker = FindTicker(state.tickers, 0.5)
    Assert.NotNil(ticker, "secondary controller init must register the kick ticker")
    if type(ticker) ~= "table" or type(ticker.callback) ~= "function" then
      return
    end
    Assert.Equal(type(state.ctx.HandleKickTrackerEvent), "function", "kick tracker must expose central event handler")
    if type(state.ctx.HandleKickTrackerEvent) ~= "function" then
      return
    end

    ticker.callback()
    state.isRaidGroup = false

    state.ctx.HandleKickTrackerEvent("UNIT_SPELLCAST_SUCCEEDED", "player", nil, 133)
    Assert.Equal(state.kickOnCastCalls or 0, 1, "post-raid unrelated casts must still reach the kick tracker")
    Assert.Equal(#state.sentKick, 0, "unrelated post-raid casts must not resume stale kick sync")
    Assert.Equal(
      state.kickOnCastCooldownChangedCallbacks or 0,
      0,
      "unrelated post-raid casts must not fire the kick cooldown changed callback"
    )

    ticker.callback()
    Assert.Equal(
      state.kickResolveCalls or 0,
      1,
      "ticker must still attempt exact recovery while state stays unresolved"
    )
    Assert.Equal(#state.sentKick, 0, "unresolved post-raid state must stay unsent after unrelated casts")

    state.ctx.HandleKickTrackerEvent("UNIT_SPELLCAST_SUCCEEDED", "player", nil, 6552)
    Assert.Equal(
      state.kickOnCastCooldownChangedCallbacks or 0,
      1,
      "the first tracked post-raid kick cast must raise one local cooldown change callback"
    )
    Assert.Equal(#state.sentKick, 1, "the first tracked post-raid kick cast must restore kick sync immediately")
    Assert.True(state.sentKick[1].onCooldown, "the restored kick sync packet must carry the observed active cooldown")
    Assert.Equal(
      state.sentKick[1].cooldownRemain,
      15,
      "the restored kick sync packet must carry the observed cooldown remain"
    )
  end)
end

return function(test, ctx)
  local Assert = ctx.assert
  local WithGlobals = ctx.with_globals
  local LoadAddonModules = ctx.load_modules

  test("Factory hidden CD ticker skips polling while frame is hidden", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = false,
      mplusTimerData = {
        running = true,
      },
    })

    local ticker = FindTicker(state.tickers, 1.0)
    Assert.Nil(ticker, "hidden controller init must not register a CD polling ticker")

    Assert.Equal(state.cdScans or 0, 0, "hidden CD ticker must not keep polling the CD tracker")
    Assert.Equal(state.cdRefreshes or 0, 0, "hidden CD ticker must not refresh the CD row")
    Assert.Equal(state.readyCheckRefreshes or 0, 0, "hidden CD ticker must not refresh ready-check rows")
    Assert.Equal(state.uiUpdates or 0, 0, "hidden CD ticker must not rerender the UI for active timers")
  end)

  test("Factory hidden explicit CD refresh keeps pre-rendered state current", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = false,
      readyCheckActive = true,
      mplusTimerData = {
        running = true,
      },
    })

    state.ctx.UpdateCdTracker()

    Assert.Equal(state.cdScans or 0, 1, "event-driven hidden CD refresh must still scan the CD tracker")
    Assert.Equal(state.cdRefreshes or 0, 1, "event-driven hidden CD refresh must still pre-render the CD row")
    Assert.Equal(state.readyCheckRefreshes or 0, 1, "event-driven hidden CD refresh must keep ready-check rows current")
    Assert.Equal(state.uiUpdates or 0, 1, "event-driven hidden CD refresh must keep the timer display current")
  end)

  test("Factory CD polling starts only for visible utility context and cancels when hidden", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      mplusTimerData = { running = true },
    })
    local ticker = Assert.NotNil(FindTicker(state.tickers, 1.0), "visible active context must own a CD ticker")
    state.mainFrameShown = false
    ticker.callback()
    Assert.True(ticker.cancelled, "hidden transition must cancel the owned CD ticker")
    state.mainFrameShown = true
    state.ctx.RefreshCdTrackerPolling()
    Assert.True(#state.tickers >= 2, "visible transition must be able to create a fresh CD ticker")
  end)

  test("Factory visible CD polling refreshes timer row without full roster render", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      mplusTimerData = { running = true },
    })
    local ticker = Assert.NotNil(FindTicker(state.tickers, 1.0), "visible active context must own a CD ticker")

    ticker.callback()

    Assert.Equal(state.cdScans or 0, 1, "visible CD tick must scan cooldown state once")
    Assert.Equal(state.cdRefreshes or 0, 1, "visible CD tick must refresh the targeted timer row")
    Assert.Equal(state.uiUpdates or 0, 0, "visible CD tick must not rebuild the complete roster UI")
  end)

  test("Factory UNIT_AURA CD refresh plays Bloodlust sound only on new aura onset", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustSoundCalls or 0, 0, "plain CD refresh must not play a Bloodlust sound")

    state.lustInfo = { remain = 39, icon = 132114 }
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    Assert.Equal(state.bloodlustSoundCalls or 0, 1, "Sated aura onset must play the Bloodlust sound")

    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    Assert.Equal(state.bloodlustSoundCalls or 0, 1, "still-active Sated aura must not replay the Bloodlust sound")

    state.lustInfo = nil
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    state.lustInfo = { remain = 25, icon = 132114 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustSoundCalls or 0, 1, "non-UNIT_AURA refresh must not play a Bloodlust sound")
  end)

  test("Factory CD refresh plays Bloodlust-ready sound and repeats while unused every 60 seconds", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 0, "inactive initial scan must not play Bloodlust-ready")

    state.lustInfo = { remain = 2, icon = 132114 }
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 0, "active Bloodlust must not play the ready alert")

    state.lustInfo = { remain = 0, icon = 132114 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      1,
      "displayed zero Bloodlust timer must play the ready alert once"
    )
    local readyDisplay = state.cdController.GetLustInfo()
    Assert.NotNil(readyDisplay, "Bloodlust-ready display state must stay visible after the ready transition")
    Assert.Equal(readyDisplay.remain, 0, "Bloodlust-ready display state must render as 00:00 through the UI controller")

    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 1, "still-ready Bloodlust must not replay the ready alert")

    state.time = 59
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 1, "Bloodlust-ready must not remind before 60 seconds")

    state.time = 60
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 2, "unused Bloodlust-ready must remind after 60 seconds")

    state.time = 119
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 2, "Bloodlust-ready reminders must wait another full minute")

    state.time = 120
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 3, "unused Bloodlust-ready must keep reminding every 60 seconds")

    state.lustInfo = { remain = 10, icon = 132114 }
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    state.lustInfo = nil
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 4, "a later Bloodlust cycle may play one new ready alert")
  end)

  test("Factory CD refresh respects disabled Bloodlust-ready reminder loop setting", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      db = {
        soundBloodlustReadyReminderEnabled = false,
      },
      mplusTimerData = {
        running = true,
      },
    })

    -- The reminder reads the global IsiLiveDB at refresh time: pin it to this
    -- test's DB instead of whatever an earlier test left in _G.
    WithGlobals({ IsiLiveDB = state.db }, function()
      state.lustInfo = { remain = 2, icon = 132114 }
      state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
      state.lustInfo = nil
      state.ctx.UpdateCdTracker()
      Assert.Equal(state.bloodlustReadySoundCalls or 0, 1, "first Bloodlust-ready alert must still play")

      state.time = 60
      state.ctx.UpdateCdTracker()
      Assert.Equal(
        state.bloodlustReadySoundCalls or 0,
        1,
        "disabled Bloodlust-ready reminder setting must suppress the 60-second repeat"
      )
    end)
  end)

  test("Factory CD refresh exposes BL: -- when ready display context is inactive", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.lustInfo = { remain = 2, icon = 132114 }
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    state.lustInfo = nil
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.cdController.GetLustInfo().remain, 0, "running grouped key must expose ready display as 00:00")

    state.inGroup = false
    state.ctx.UpdateCdTracker()
    Assert.Nil(state.cdController.GetLustInfo(), "ungrouped context must fall back to BL: --")
  end)

  test("Factory CD display serves demo BR/BL values solo and outside a key", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = false,
      },
    })
    state.inGroup = false
    state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 112, cooldownDuration = 600 }
    state.lustInfo = { remain = 23, duration = 600 }
    Assert.Nil(state.cdController.GetBResInfo(), "live values must stay hidden solo outside a key")
    Assert.Nil(state.cdController.GetLustInfo(), "live Bloodlust must stay hidden solo outside a key")

    state.cdTrackerDemoData = { bres = state.bresInfo, lust = state.lustInfo }
    Assert.NotNil(state.cdController.GetBResInfo(), "the demo preview must show its BRes values")
    Assert.NotNil(state.cdController.GetLustInfo(), "the demo preview must show its Bloodlust values")
  end)

  test("Factory CD refresh resets visible Battle Res and Bloodlust timers when key ends", function()
    local function AssertEndRefreshClearsVisibleTimers(reason)
      local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
        mplusTimerData = {
          running = true,
        },
      })

      state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 120 }
      state.lustInfo = { remain = 20, icon = 132114 }
      state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
      Assert.NotNil(state.cdController.GetBResInfo(), reason .. ": running key must expose BRes timer info")
      Assert.NotNil(state.cdController.GetLustInfo(), reason .. ": running key must expose Bloodlust timer info")

      state.mplusTimerData = {
        running = false,
      }
      state.ctx.UpdateCdTracker({
        suppressBattleResReadySound = true,
        suppressLustReadySound = true,
        resetRuntimeTimers = true,
      })

      Assert.Equal(state.cdTrackerRuntimeCleared or 0, 1, reason .. ": key-end refresh must clear runtime data")
      Assert.Equal(state.cdRefreshes or 0, 2, reason .. ": key-end refresh must rerender the CD tracker row")
      Assert.Nil(state.cdController.GetBResInfo(), reason .. ": key-end refresh must reset BRes display")
      Assert.Nil(state.cdController.GetLustInfo(), reason .. ": key-end refresh must reset Bloodlust display")

      state.bresInfo = { charges = 1, maxCharges = 1, cooldownRemain = 0 }
      state.lustInfo = { remain = 0, icon = 132114 }
      state.cdController.Scan()
      Assert.Nil(state.cdController.GetBResInfo(), reason .. ": visible out-of-key scan must keep BRes reset")
      Assert.Nil(state.cdController.GetLustInfo(), reason .. ": visible out-of-key scan must keep Bloodlust reset")
    end

    AssertEndRefreshClearsVisibleTimers("completion")
    AssertEndRefreshClearsVisibleTimers("reset")
  end)

  test("Factory CD refresh routes Bloodlust-ready through the real SoundUtils asset", function()
    local now = 100
    local lustInfo = nil
    local playCalls = {}

    WithGlobals({
      IsiLiveDB = {
        soundBloodlustReadyEnabled = true,
      },
      GetTime = function()
        return now
      end,
      PlaySoundFile = function(path, channel)
        playCalls[#playCalls + 1] = { path = path, channel = channel }
        return true
      end,
      C_Timer = {
        NewTicker = function()
          return {
            Cancel = function() end,
          }
        end,
      },
    }, function()
      local addon = LoadAddonModules({ "isiLive_sound_utils.lua", "isiLive_factory_cd_tracker.lua" })
      addon.MplusTimer = {
        GetTimerData = function()
          return { running = true }
        end,
      }
      local modules = {
        cdTracker = {
          CreateController = function()
            return {
              Scan = function() end,
              GetBResInfo = function()
                return nil
              end,
              IsLustScanResolved = function()
                return true
              end,
              GetLustInfo = function()
                return lustInfo
              end,
            }
          end,
        },
      }
      local factoryCtx = {
        addonTable = addon,
        isInGroup = function()
          return true
        end,
        UpdateUI = function() end,
      }

      addon._FactoryInternal.InitializeFactorySecondaryCdTracker(factoryCtx, modules, {}, function()
        return now
      end, function()
        return false
      end, function()
        return false
      end)

      factoryCtx.UpdateCdTracker()
      lustInfo = { remain = 5, icon = 132114 }
      factoryCtx.UpdateCdTracker()
      lustInfo = { remain = 0, icon = 132114 }
      factoryCtx.UpdateCdTracker()
    end)

    Assert.Equal(#playCalls, 2, "the 10-second warning and the ready transition each emit one real sound call")
    Assert.Equal(
      playCalls[1].path,
      "Interface\\AddOns\\isiLive\\sounds\\BloodlustSoon.ogg",
      "a remain at or below 10 seconds plays the dedicated warning WAV first"
    )
    Assert.Equal(
      playCalls[2].path,
      "Interface\\AddOns\\isiLive\\sounds\\BloodlustReady.ogg",
      "Bloodlust-ready transition must use the dedicated WAV asset"
    )
    Assert.Equal(playCalls[2].channel, "Master", "Bloodlust-ready transition must use the configured channel")
  end)

  test("Factory CD refresh suppresses Bloodlust-ready sound on key reset refresh", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.lustInfo = { remain = 20, icon = 132114 }
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 0, "active Bloodlust must not play ready before reset")

    state.lustInfo = nil
    state.mplusTimerData = {
      running = false,
    }
    state.ctx.UpdateCdTracker({ suppressLustReadySound = true })
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      0,
      "key reset refresh must not announce Bloodlust-ready when the aura is force-cleared"
    )

    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 0, "suppressed reset must clear the observed cycle")
  end)

  test("Factory CD refresh suppresses Bloodlust-ready sound on stale timer after challenge abort", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      activeChallengeMapID = 559,
      mplusTimerData = {
        running = true,
      },
    })

    state.lustInfo = { remain = 20, icon = 132114 }
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 0, "active Bloodlust must not play ready before abort")

    state.activeChallengeMapID = nil
    state.lustInfo = nil
    state.ctx.UpdateCdTracker()
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      0,
      "challenge-abort aura removal must not announce Bloodlust-ready while the timer snapshot is stale"
    )

    state.activeChallengeMapID = 559
    state.ctx.UpdateCdTracker()
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      0,
      "stale challenge-abort refresh must discard the observed Bloodlust-ready cycle"
    )
  end)

  test("Factory CD refresh suppresses Bloodlust-ready sound on dungeon-entry refresh", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.lustInfo = { remain = 20, icon = 132114 }
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 0, "active Bloodlust must not play ready before dungeon entry")

    state.lustInfo = nil
    state.ctx.UpdateCdTracker({
      suppressBattleResReadySound = true,
      suppressLustReadySound = true,
    })
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      0,
      "dungeon-entry refresh must not announce Bloodlust-ready when aura restore is incomplete"
    )

    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 0, "dungeon-entry suppress must discard the observed cycle")
  end)

  test("Factory CD refresh clears Bloodlust-ready cycle when key ends during exhaustion", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.lustInfo = { remain = 20, icon = 132114 }
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 0, "active Bloodlust must not play ready before key end")

    state.ctx.UpdateCdTracker({ suppressLustReadySound = true })
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      0,
      "key end refresh must not announce Bloodlust-ready while exhaustion is still active"
    )

    state.lustInfo = nil
    state.mplusTimerData = {
      running = false,
    }
    state.ctx.UpdateCdTracker()
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      0,
      "post-key zone refresh must not announce Bloodlust-ready after the suppressed cycle was cleared"
    )
  end)

  test("Factory CD refresh stops Bloodlust-ready reminders after key end or dungeon leave", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.lustInfo = { remain = 2, icon = 132114 }
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    state.lustInfo = { remain = 0, icon = 132114 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 1, "in-key Bloodlust-ready must play before the key ends")

    state.time = 60
    state.mplusTimerData = {
      running = false,
    }
    state.ctx.UpdateCdTracker({ suppressLustReadySound = true })
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      1,
      "key-end refresh must not start the next Bloodlust-ready reminder"
    )

    state.time = 180
    state.ctx.UpdateCdTracker()
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      1,
      "post-key or dungeon-leave refreshes must not resume Bloodlust-ready reminders"
    )
  end)

  test("Factory CD refresh suppresses Bloodlust-ready reminders after group leave with stale timer", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.lustInfo = { remain = 2, icon = 132114 }
    state.ctx.UpdateCdTracker({ playLustSoundOnStart = true })
    Assert.Equal(state.bloodlustReadySoundCalls or 0, 0, "active Bloodlust must not play ready before group leave")

    state.inGroup = false
    state.lustInfo = { remain = 0, icon = 132114 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      0,
      "group-leave refresh must not announce Bloodlust-ready even when the timer is stale"
    )

    state.time = 60
    state.ctx.UpdateCdTracker()
    Assert.Equal(
      state.bloodlustReadySoundCalls or 0,
      0,
      "group-leave refresh must discard the 60-second Bloodlust-ready reminder cycle"
    )
  end)

  test("Factory CD refresh plays Battle Res-ready sound once when cooldown reaches zero or charges recover", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 0, "unresolved initial BRes scan must not play ready")

    state.bresInfo = { charges = 1, maxCharges = 1, cooldownRemain = 0 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 0, "available initial BRes scan must not play ready")

    state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 120 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 0, "BRes cooldown start must not play ready")

    state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 0 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 1, "displayed zero BRes cooldown must play ready once")

    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 1, "still-ready BRes must not replay")

    state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 90 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 1, "a later BRes cooldown start must not play ready")

    state.bresInfo = { charges = 1, maxCharges = 1, cooldownRemain = 0 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 2, "BRes charge increase may still play one new ready alert")

    state.bresInfo = { charges = 2, maxCharges = 2, cooldownRemain = 0 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(
      state.battleResReadySoundCalls or 0,
      3,
      "any later BRes charge increase should play one new ready alert"
    )

    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 3, "unchanged increased BRes charges must not loop")
  end)

  test("Factory CD refresh suppresses the first Battle Res-ready state after key start only", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = false,
      },
    })

    state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 30 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 0, "pre-key BRes cooldown must not play ready")

    state.mplusTimerData = {
      running = true,
    }
    state.bresInfo = { charges = 1, maxCharges = 1, cooldownRemain = 0 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(
      state.battleResReadySoundCalls or 0,
      0,
      "first available BRes state directly after key start must stay silent"
    )

    state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 90 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 0, "first in-key BRes usage must not play ready early")

    state.bresInfo = { charges = 1, maxCharges = 1, cooldownRemain = 0 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 1, "later in-key BRes recovery must still play the ready alert")
  end)

  test("Factory visible CD rescan routes Battle Res-ready sound through the displayed timer path", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      mplusTimerData = {
        running = true,
      },
    })

    state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 45 }
    state.cdController.Scan()
    Assert.Equal(state.battleResReadySoundCalls or 0, 0, "visible UI cooldown scan must not play ready early")
    Assert.Equal(state.uiUpdates or 0, 0, "visible UI cooldown scan must not re-enter the full UI render")

    state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 0 }
    state.cdController.Scan()
    Assert.Equal(
      state.battleResReadySoundCalls or 0,
      1,
      "visible UI cooldown scan must use the same BRes-ready transition as the displayed timer"
    )
    Assert.Equal(state.uiUpdates or 0, 0, "ready sound scan from visible render must not re-enter the full UI render")
  end)

  test("Factory CD refresh suppresses Battle Res-ready sound on key reset refresh", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 120 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 0, "BRes cooldown state must not play ready")

    state.bresInfo = { charges = 1, maxCharges = 1, cooldownRemain = 0 }
    state.mplusTimerData = {
      running = false,
    }
    state.ctx.UpdateCdTracker({ suppressBattleResReadySound = true })
    Assert.Equal(
      state.battleResReadySoundCalls or 0,
      0,
      "key reset refresh must not announce Battle Res-ready when charges are force-restored"
    )

    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 0, "suppressed BRes reset must clear the observed cycle")
  end)

  test("Factory CD refresh clears Battle Res-ready cycle when key ends during cooldown", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mplusTimerData = {
        running = true,
      },
    })

    state.bresInfo = { charges = 0, maxCharges = 1, cooldownRemain = 120 }
    state.ctx.UpdateCdTracker()
    Assert.Equal(state.battleResReadySoundCalls or 0, 0, "BRes cooldown state must not play ready")

    state.ctx.UpdateCdTracker({ suppressBattleResReadySound = true })
    Assert.Equal(
      state.battleResReadySoundCalls or 0,
      0,
      "key end refresh must not announce Battle Res-ready while BRes is still on cooldown"
    )

    state.bresInfo = { charges = 1, maxCharges = 1, cooldownRemain = 0 }
    state.mplusTimerData = {
      running = false,
    }
    state.ctx.UpdateCdTracker()
    Assert.Equal(
      state.battleResReadySoundCalls or 0,
      0,
      "post-key zone refresh must not announce Battle Res-ready after the suppressed cycle was cleared"
    )
  end)

  test("Factory hidden kick ticker keeps syncing while frame is hidden", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = false,
      kickInfo = {
        spellID = 6552,
        hasKick = true,
        onCooldown = false,
        cooldownRemain = 0,
      },
    })

    local ticker = FindTicker(state.tickers, 0.5)
    Assert.NotNil(ticker, "grouped hidden controller init must register the kick sync ticker")
    if type(ticker) ~= "table" or type(ticker.callback) ~= "function" then
      return
    end
    ticker.callback()

    Assert.Equal(state.kickScans or 0, 1, "hidden kick ticker must still scan the local kick state")
    Assert.Equal(#state.sentKick, 1, "hidden kick ticker must keep syncing kick state for peers")
    Assert.NotNil(state.lastSetKickInfo, "hidden kick ticker must still update the local kick sync cache")
    Assert.Equal(state.kickRefreshes or 0, 0, "hidden kick ticker must avoid polling-driven UI refreshes")
  end)

  test("Factory kick ticker skips solo polling while frame is hidden", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = false,
      inGroup = false,
      kickInfo = {
        spellID = 6552,
        hasKick = true,
        onCooldown = false,
        cooldownRemain = 0,
      },
    })

    local ticker = FindTicker(state.tickers, 0.5)
    Assert.Nil(ticker, "solo controller init must not register a kick polling ticker")

    Assert.Equal(state.kickScans or 0, 0, "solo kick ticker must not scan local kick state")
    Assert.Equal(#state.sentKick, 0, "solo kick ticker must not send peer sync")
    Assert.Nil(state.lastSetKickInfo, "solo kick ticker must not mutate the local kick sync cache")
    Assert.Equal(state.kickRefreshes or 0, 0, "solo kick ticker must not refresh the visible kick column")
  end)

  test("Factory kick polling starts on group entry and cancels on solo transition", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = false,
      inGroup = false,
    })
    Assert.Nil(FindTicker(state.tickers, 0.5), "solo initialization must not create a kick ticker")
    state.inGroup = true
    state.ctx.HandleKickTrackerEvent("GROUP_ROSTER_UPDATE")
    local ticker = Assert.NotNil(FindTicker(state.tickers, 0.5), "group entry must create the kick ticker")
    state.inGroup = false
    state.ctx.HandleKickTrackerEvent("GROUP_ROSTER_UPDATE")
    Assert.True(ticker.cancelled, "solo transition must cancel the owned kick ticker")
  end)

  test("Factory hidden kick ticker accepts verified instance groups", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = false,
      inGroup = false,
      inInstanceGroup = true,
      kickInfo = {
        spellID = 6552,
        hasKick = true,
        onCooldown = false,
        cooldownRemain = 0,
      },
    })

    local ticker = FindTicker(state.tickers, 0.5)
    Assert.NotNil(ticker, "secondary controller init must register the kick ticker")
    if type(ticker) ~= "table" or type(ticker.callback) ~= "function" then
      return
    end

    ticker.callback()

    Assert.Equal(state.kickScans or 0, 1, "instance-group kick ticker must scan the local kick state")
    Assert.Equal(#state.sentKick, 1, "instance-group kick ticker must keep syncing kick state")
    Assert.NotNil(state.lastSetKickInfo, "instance-group kick ticker must update the local kick sync cache")
    Assert.Equal(state.kickRefreshes or 0, 0, "hidden instance-group kick ticker must avoid UI refreshes")
  end)

  test("Factory raid kick tracker suppresses sync until raid ends and then recovers", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = true,
      isRaidGroup = true,
      kickInfo = {
        spellID = 6552,
        hasKick = true,
        onCooldown = false,
        cooldownRemain = 0,
      },
    })

    local ticker = FindTicker(state.tickers, 0.5)
    Assert.NotNil(ticker, "secondary controller init must register the kick ticker")
    if type(ticker) ~= "table" or type(ticker.callback) ~= "function" then
      return
    end
    Assert.Equal(type(state.ctx.HandleKickTrackerEvent), "function", "kick tracker must expose central event handler")
    if type(state.ctx.HandleKickTrackerEvent) ~= "function" then
      return
    end

    ticker.callback()
    state.ctx.HandleKickTrackerEvent("UNIT_SPELLCAST_SUCCEEDED", "player", nil, 6552)

    Assert.Equal(#state.sentKick, 0, "raid mode must suppress outgoing kick sync")
    Assert.Nil(state.lastSetKickInfo, "raid mode must not mutate the local kick sync cache")
    Assert.Equal(state.kickOnCastCalls or 0, 0, "raid mode must ignore dedicated kick cast events")
    Assert.Equal(state.kickRefreshes or 0, 0, "raid mode must not refresh the kick column")

    state.isRaidGroup = false
    ticker.callback()

    Assert.Equal(state.kickResolveCalls or 0, 1, "kick tracker must recover spell resolution after leaving raid")
    Assert.Equal(state.kickCacheCalls or 0, 1, "kick tracker must refresh cooldown data after leaving raid")
    Assert.Equal(#state.sentKick, 1, "kick tracker must resume syncing once raid hard-off ends")
    Assert.NotNil(state.lastSetKickInfo, "kick tracker must restore the local kick sync cache after raid exit")
    Assert.Equal(state.kickRefreshes or 0, 1, "visible raid exit recovery must refresh the kick column once")
  end)

  test("Factory explicit kick sync reply uses recovered cooldown state instead of stale ready state", function()
    local state = BuildFactorySecondaryControllerState(WithGlobals, LoadAddonModules, {
      mainFrameShown = false,
      isRaidGroup = true,
      kickInfo = {
        spellID = 6552,
        hasKick = true,
        onCooldown = false,
        cooldownRemain = 0,
      },
      onKickCacheCooldown = function(info)
        info.onCooldown = true
        info.cooldownRemain = 11
      end,
    })

    local sentInRaid = state.ctx.SendOwnKickState()
    Assert.False(sentInRaid, "explicit kick sync replies must stay suppressed while raid hard-off is active")
    Assert.Equal(#state.sentKick, 0, "raid hard-off must suppress explicit kick sync replies")

    state.isRaidGroup = false
    local sentAfterRaid = state.ctx.SendOwnKickState()

    Assert.True(sentAfterRaid, "first explicit kick sync reply after raid exit must succeed")
    Assert.Equal(
      state.kickResolveCalls or 0,
      1,
      "post-raid explicit reply must recover spell resolution before sending"
    )
    Assert.Equal(
      state.kickCacheCalls or 0,
      1,
      "post-raid explicit reply must refresh exact cooldown state before sending"
    )
    Assert.Equal(#state.sentKick, 1, "post-raid explicit reply must emit exactly one kick sync packet")
    Assert.True(state.sentKick[1].onCooldown, "post-raid explicit reply must send the recovered active cooldown state")
    Assert.Equal(
      state.sentKick[1].cooldownRemain,
      11,
      "post-raid explicit reply must send the recovered cooldown remain"
    )
  end)
  RegisterTestModeDemoDataTests(test, Assert, WithGlobals, LoadAddonModules)
  RegisterKillTrackNameplateRefreshTests(test, Assert, WithGlobals, LoadAddonModules)
  RegisterPostRaidKickRecoveryTests(test, Assert, WithGlobals, LoadAddonModules)
end
