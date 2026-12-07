---@diagnostic disable: undefined-global
local Harness = {}
local Unpack = rawget(_G, "unpack") or (type(table) == "table" and rawget(table, "unpack"))

-- Maps bare filenames to their subdirectory paths.
-- Scenario files and callers pass bare names; the harness resolves the real path.
local FILE_PATHS = {
  -- libs
  ["ChatThrottleLib.lua"] = "libs/ChatThrottleLib/ChatThrottleLib.lua",
  -- core
  ["isiLive_validation_helpers.lua"] = "core/isiLive_validation_helpers.lua",
  ["isiLive_difficulties.lua"] = "data/isiLive_difficulties.lua",
  ["isiLive_items.lua"] = "data/isiLive_items.lua",
  ["isiLive_runtime_mode.lua"] = "core/isiLive_runtime_mode.lua",
  ["isiLive_string_utils.lua"] = "core/isiLive_string_utils.lua",
  ["isiLive_sound_registry.lua"] = "core/isiLive_sound_registry.lua",
  ["isiLive_sound_utils.lua"] = "core/isiLive_sound_utils.lua",
  ["isiLive_db_schema.lua"] = "core/isiLive_db_schema.lua",
  ["isiLive_error_log.lua"] = "core/isiLive_error_log.lua",
  ["isiLive_event_utils.lua"] = "core/isiLive_event_utils.lua",
  ["isiLive_runtime_state.lua"] = "core/isiLive_runtime_state.lua",
  ["isiLive_bootstrap.lua"] = "core/isiLive_bootstrap.lua",
  ["isiLive_context_helpers.lua"] = "core/isiLive_context_helpers.lua",
  ["isiLive_action_button_overlay.lua"] = "core/isiLive_action_button_overlay.lua",
  ["isiLive_runtime_setup.lua"] = "core/isiLive_runtime_setup.lua",
  ["isiLive_log_buffer.lua"] = "core/isiLive_log_buffer.lua",
  ["isiLive_runtime_log.lua"] = "core/isiLive_runtime_log.lua",
  ["isiLive_guards.lua"] = "core/isiLive_guards.lua",
  -- locale
  ["realm_language_data.lua"] = "locale/realm_language_data.lua",
  ["isiLive_languages.lua"] = "locale/isiLive_languages.lua",
  ["isiLive_locale.lua"] = "locale/isiLive_locale.lua",
  ["isiLive_texts.lua"] = "locale/isiLive_texts.lua",
  ["isiLive_texts_common.lua"] = "locale/isiLive_texts_common.lua",
  ["isiLive_texts_enUS.lua"] = "locale/isiLive_texts_enUS.lua",
  ["isiLive_texts_deDE.lua"] = "locale/isiLive_texts_deDE.lua",
  ["isiLive_texts_frFR.lua"] = "locale/isiLive_texts_frFR.lua",
  ["isiLive_texts_ruRU.lua"] = "locale/isiLive_texts_ruRU.lua",
  ["isiLive_texts_trTR.lua"] = "locale/isiLive_texts_trTR.lua",
  -- game
  ["isiLive_spell_utils.lua"] = "game/isiLive_spell_utils.lua",
  ["isiLive_cd_tracker.lua"] = "game/isiLive_cd_tracker.lua",
  ["isiLive_season_data.lua"] = "game/isiLive_season_data.lua",
  ["isiLive_ilvl_bands.lua"] = "game/isiLive_ilvl_bands.lua",
  -- Frozen test reference instead of the shipped data (maintainability package 4 I).
  ["isiLive_seasons.lua"] = "testmodul/isilive_test_reference_seasons.lua",
  ["isiLive_travel_items.lua"] = "data/isiLive_travel_items.lua",
  ["isiLive_spells.lua"] = "data/isiLive_spells.lua",
  ["isiLive_specs.lua"] = "data/isiLive_specs.lua",
  ["isiLive_season_debug.lua"] = "game/isiLive_season_debug.lua",
  ["isiLive_api_health.lua"] = "game/isiLive_api_health.lua",
  ["isiLive_chat_history.lua"] = "game/isiLive_chat_history.lua",
  ["isiLive_wago_stats.lua"] = "game/isiLive_wago_stats.lua",
  ["isiLive_teleport.lua"] = "game/isiLive_teleport.lua",
  ["isiLive_teleport_debug.lua"] = "ui/isiLive_teleport_debug.lua",
  ["isiLive_units.lua"] = "game/isiLive_units.lua",
  ["isiLive_mplus_timer.lua"] = "game/isiLive_mplus_timer.lua",
  ["isiLive_interrupts.lua"] = "data/isiLive_interrupts.lua",
  ["isiLive_kick_tracker.lua"] = "game/isiLive_kick_tracker.lua",
  ["isiLive_defensives.lua"] = "data/isiLive_defensives.lua",
  ["isiLive_defensive_tracker.lua"] = "game/isiLive_defensive_tracker.lua",
  ["isiLive_defensive_talents.lua"] = "game/isiLive_defensive_talents.lua",
  ["isiLive_defensive_sensors.lua"] = "game/isiLive_defensive_sensors.lua",
  ["isiLive_lfg_entry_resolver.lua"] = "game/isiLive_lfg_entry_resolver.lua",
  ["isiLive_lfg_detect.lua"] = "game/isiLive_lfg_detect.lua",
  ["isiLive_combat_events.lua"] = "game/isiLive_combat_events.lua",
  ["isiLive_pi_tracker.lua"] = "game/isiLive_pi_tracker.lua",
  ["isiLive_bloodlust_button_warning.lua"] = "game/isiLive_bloodlust_button_warning.lua",
  ["isiLive_vip_dk_assist.lua"] = "game/isiLive_vip_dk_assist.lua",
  ["isiLive_forces_seed.lua"] = "data/isiLive_forces_seed.lua",
  ["isiLive_time_seed.lua"] = "data/isiLive_time_seed.lua",
  ["isiLive_forces_pace.lua"] = "game/isiLive_forces_pace.lua",
  ["isiLive_time_pace.lua"] = "game/isiLive_time_pace.lua",
  ["isiLive_ttk.lua"] = "game/isiLive_ttk.lua",
  ["isiLive_aggro_alert.lua"] = "game/isiLive_aggro_alert.lua",
  ["isiLive_consumable_check.lua"] = "game/isiLive_consumable_check.lua",
  ["isiLive_consumables.lua"] = "data/isiLive_consumables.lua",
  ["isiLive_ttk_nameplate.lua"] = "ui/isiLive_ttk_nameplate.lua",
  ["isiLive_ttk_test_panel.lua"] = "ui/isiLive_ttk_test_panel.lua",
  ["isiLive_killtrack.lua"] = "game/isiLive_killtrack.lua",
  ["isiLive_death_watch.lua"] = "game/isiLive_death_watch.lua",
  -- ui
  ["isiLive_death_alert.lua"] = "ui/isiLive_death_alert.lua",
  ["isiLive_loadout_check_card.lua"] = "ui/isiLive_loadout_check_card.lua",
  ["isiLive_loadout_check.lua"] = "game/isiLive_loadout_check.lua",
  ["isiLive_instance_reset.lua"] = "logic/isiLive_instance_reset.lua",
  ["isiLive_bindings.lua"] = "ui/isiLive_bindings.lua",
  ["isiLive_ui_motion.lua"] = "ui/isiLive_ui_motion.lua",
  ["isiLive_ui_private_tooltip.lua"] = "ui/isiLive_ui_private_tooltip.lua",
  ["isiLive_ui_common.lua"] = "ui/isiLive_ui_common.lua",
  ["isiLive_ui_fonts.lua"] = "ui/isiLive_ui_fonts.lua",
  ["isiLive_ui_design.lua"] = "ui/isiLive_ui_design.lua",
  ["isiLive_stats_box.lua"] = "ui/isiLive_stats_box.lua",
  ["isiLive_simulation_tablet.lua"] = "ui/isiLive_simulation_tablet.lua",
  ["isiLive_teleport_ui.lua"] = "ui/isiLive_teleport_ui.lua",
  ["isiLive_trace_chat_frame.lua"] = "ui/isiLive_trace_chat_frame.lua",
  ["isiLive_notice_common.lua"] = "ui/isiLive_notice_common.lua",
  ["isiLive_card_stack.lua"] = "ui/isiLive_card_stack.lua",
  ["isiLive_portal_navigator_notice.lua"] = "ui/isiLive_portal_navigator_notice.lua",
  ["isiLive_notice_feature_tiles.lua"] = "ui/isiLive_notice_feature_tiles.lua",
  ["isiLive_notice_rich_layout.lua"] = "ui/isiLive_notice_rich_layout.lua",
  ["isiLive_notice.lua"] = "ui/isiLive_notice.lua",
  ["isiLive_status.lua"] = "ui/isiLive_status.lua",
  ["isiLive_roster.lua"] = "ui/isiLive_roster.lua",
  ["isiLive_roster_tooltip.lua"] = "ui/isiLive_roster_tooltip.lua",
  ["isiLive_mob_tooltip.lua"] = "ui/isiLive_mob_tooltip.lua",
  ["isiLive_mob_nameplate_diagnostics.lua"] = "ui/isiLive_mob_nameplate_diagnostics.lua",
  ["isiLive_mob_nameplate.lua"] = "ui/isiLive_mob_nameplate.lua",
  ["isiLive_roster_layout.lua"] = "ui/isiLive_roster_layout.lua",
  ["isiLive_roster_panel.lua"] = "ui/isiLive_roster_panel.lua",
  ["isiLive_roster_panel_helpers.lua"] = "ui/isiLive_roster_panel_helpers.lua",
  ["isiLive_roster_panel_chrome.lua"] = "ui/isiLive_roster_panel_chrome.lua",
  ["isiLive_roster_defensive_cell.lua"] = "ui/isiLive_roster_defensive_cell.lua",
  ["isiLive_roster_panel_cd_row.lua"] = "ui/isiLive_roster_panel_cd_row.lua",
  ["isiLive_roster_panel_kill_row_run_end.lua"] = "ui/isiLive_roster_panel_kill_row_run_end.lua",
  ["isiLive_roster_panel_kill_row_time_pace.lua"] = "ui/isiLive_roster_panel_kill_row_time_pace.lua",
  ["isiLive_roster_panel_kill_row.lua"] = "ui/isiLive_roster_panel_kill_row.lua",
  ["isiLive_roster_panel_render.lua"] = "ui/isiLive_roster_panel_render.lua",
  ["isiLive_roster_panel_instance_reset.lua"] = "ui/isiLive_roster_panel_instance_reset.lua",
  ["isiLive_run_focus.lua"] = "ui/isiLive_run_focus.lua",
  ["isiLive_run_focus_title.lua"] = "ui/isiLive_run_focus_title.lua",
  ["isiLive_ui.lua"] = "ui/isiLive_ui.lua",
  ["isiLive_ui_main_frame.lua"] = "ui/isiLive_ui_main_frame.lua",
  ["isiLive_edit_mode.lua"] = "ui/isiLive_edit_mode.lua",
  ["isiLive_ui_game_menu_actions.lua"] = "ui/isiLive_ui_game_menu_actions.lua",
  ["isiLive_ui_game_menu_mounts.lua"] = "ui/isiLive_ui_game_menu_mounts.lua",
  ["isiLive_ui_game_menu_travel.lua"] = "ui/isiLive_ui_game_menu_travel.lua",
  ["isiLive_ui_game_menu_panel.lua"] = "ui/isiLive_ui_game_menu_panel.lua",
  ["isiLive_hearthstone_debug.lua"] = "ui/isiLive_hearthstone_debug.lua",
  ["isiLive_ui_game_menu.lua"] = "ui/isiLive_ui_game_menu.lua",
  ["isiLive_settings_reset.lua"] = "ui/isiLive_settings_reset.lua",
  ["isiLive_settings_hearthstone.lua"] = "ui/isiLive_settings_hearthstone.lua",
  ["isiLive_settings_layout.lua"] = "ui/isiLive_settings_layout.lua",
  ["isiLive_settings_search.lua"] = "ui/isiLive_settings_search.lua",
  ["isiLive_settings_controls.lua"] = "ui/isiLive_settings_controls.lua",
  ["isiLive_settings_nameplates.lua"] = "ui/isiLive_settings_nameplates.lua",
  ["isiLive_settings_behavior.lua"] = "ui/isiLive_settings_behavior.lua",
  ["isiLive_settings_sound.lua"] = "ui/isiLive_settings_sound.lua",
  ["isiLive_settings_sound_voice.lua"] = "ui/isiLive_settings_sound_voice.lua",
  ["isiLive_settings_defensives.lua"] = "ui/isiLive_settings_defensives.lua",
  ["isiLive_settings_support.lua"] = "ui/isiLive_settings_support.lua",
  ["isiLive_bug_report_window.lua"] = "ui/isiLive_bug_report_window.lua",
  ["isiLive_debug_window.lua"] = "ui/isiLive_debug_window.lua",
  ["isiLive_settings_general.lua"] = "ui/isiLive_settings_general.lua",
  ["isiLive_settings_sections.lua"] = "ui/isiLive_settings_sections.lua",
  ["isiLive_config_window.lua"] = "ui/isiLive_config_window.lua",
  ["isiLive_settings.lua"] = "ui/isiLive_settings.lua",
  ["isiLive_lfg_bonus_model.lua"] = "ui/isiLive_lfg_bonus_model.lua",
  ["isiLive_lfg_view_hooks.lua"] = "ui/isiLive_lfg_view_hooks.lua",
  ["isiLive_lfg_flags.lua"] = "ui/isiLive_lfg_flags.lua",
  ["isiLive_lfg_personal_best.lua"] = "ui/isiLive_lfg_personal_best.lua",
  -- logic
  ["isiLive_leader_watch.lua"] = "logic/isiLive_leader_watch.lua",
  ["isiLive_demo.lua"] = "logic/isiLive_demo.lua",
  ["isiLive_test_mode.lua"] = "logic/isiLive_test_mode.lua",
  ["isiLive_defensive_store.lua"] = "logic/isiLive_defensive_store.lua",
  ["isiLive_sync_codec.lua"] = "logic/isiLive_sync_codec.lua",
  ["isiLive_sync_transport.lua"] = "logic/isiLive_sync_transport.lua",
  ["isiLive_sync_peer_state.lua"] = "logic/isiLive_sync_peer_state.lua",
  ["isiLive_sync_receive.lua"] = "logic/isiLive_sync_receive.lua",
  ["isiLive_sync.lua"] = "logic/isiLive_sync.lua",
  ["isiLive_version_notice.lua"] = "logic/isiLive_version_notice.lua",
  ["isiLive_keysync.lua"] = "logic/isiLive_keysync.lua",
  ["isiLive_refresh.lua"] = "logic/isiLive_refresh.lua",
  ["isiLive_highlight.lua"] = "logic/isiLive_highlight.lua",
  ["isiLive_group.lua"] = "logic/isiLive_group.lua",
  ["isiLive_queue.lua"] = "logic/isiLive_queue.lua",
  ["isiLive_queue_debug.lua"] = "logic/isiLive_queue_debug.lua",
  ["isiLive_stats.lua"] = "logic/isiLive_stats.lua",
  ["isiLive_inspect.lua"] = "logic/isiLive_inspect.lua",
  ["isiLive_events.lua"] = "logic/isiLive_events.lua",
  ["isiLive_event_handlers_queue.lua"] = "logic/isiLive_event_handlers_queue.lua",
  ["isiLive_probe_samples.lua"] = "logic/isiLive_probe_samples.lua",
  ["isiLive_probe_log.lua"] = "logic/isiLive_probe_log.lua",
  ["isiLive_probe_party.lua"] = "logic/isiLive_probe_party.lua",
  ["isiLive_probe_auracontainer.lua"] = "logic/isiLive_probe_auracontainer.lua",
  ["isiLive_probe_report.lua"] = "logic/isiLive_probe_report.lua",
  ["isiLive_late_run_capture.lua"] = "logic/isiLive_late_run_capture.lua",
  ["isiLive_event_handlers_challenge.lua"] = "logic/isiLive_event_handlers_challenge.lua",
  ["isiLive_event_handlers_party_run.lua"] = "logic/isiLive_event_handlers_party_run.lua",
  ["isiLive_event_handlers_cd_coalescer.lua"] = "logic/isiLive_event_handlers_cd_coalescer.lua",
  ["isiLive_event_handlers_runtime.lua"] = "logic/isiLive_event_handlers_runtime.lua",
  ["isiLive_event_handlers.lua"] = "logic/isiLive_event_handlers.lua",
  ["isiLive_perf_probe.lua"] = "logic/isiLive_perf_probe.lua",
  ["isiLive_bug_report.lua"] = "logic/isiLive_bug_report.lua",
  ["isiLive_whats_new.lua"] = "logic/isiLive_whats_new.lua",
  ["isiLive_commands.lua"] = "logic/isiLive_commands.lua",
  -- factory
  ["isiLive_season_refresh.lua"] = "factory/isiLive_season_refresh.lua",
  ["isiLive_controller_wiring.lua"] = "factory/isiLive_controller_wiring.lua",
  ["isiLive_config_builders.lua"] = "factory/isiLive_config_builders.lua",
  ["isiLive_frame_bridge.lua"] = "factory/isiLive_frame_bridge.lua",
  ["isiLive_controller_init.lua"] = "factory/isiLive_controller_init.lua",
  ["isiLive_factory_frame_bridge.lua"] = "factory/isiLive_factory_frame_bridge.lua",
  ["isiLive_factory_cd_tracker.lua"] = "factory/isiLive_factory_cd_tracker.lua",
  ["isiLive_factory_status_helpers.lua"] = "factory/isiLive_factory_status_helpers.lua",
  ["isiLive_factory_runtime_helpers.lua"] = "factory/isiLive_factory_runtime_helpers.lua",
  ["isiLive_factory_demo_cards.lua"] = "factory/isiLive_factory_demo_cards.lua",
  ["isiLive_factory_demo.lua"] = "factory/isiLive_factory_demo.lua",
  ["isiLive_factory_testmode_bindings.lua"] = "factory/isiLive_factory_testmode_bindings.lua",
  ["isiLive_factory_combat_announces.lua"] = "factory/isiLive_factory_combat_announces.lua",
  ["isiLive_factory_death_alert.lua"] = "factory/isiLive_factory_death_alert.lua",
  ["isiLive_factory_localization.lua"] = "factory/isiLive_factory_localization.lua",
  ["isiLive_factory_refresh.lua"] = "factory/isiLive_factory_refresh.lua",
  ["isiLive_factory_notices.lua"] = "factory/isiLive_factory_notices.lua",
  ["isiLive_dungeon_location.lua"] = "game/isiLive_dungeon_location.lua",
  ["isiLive_factory_lfg_wiring.lua"] = "factory/isiLive_factory_lfg_wiring.lua",
  ["isiLive_factory_secondary_runtime.lua"] = "factory/isiLive_factory_secondary_runtime.lua",
  ["isiLive_factory_primary.lua"] = "factory/isiLive_factory_primary.lua",
  ["isiLive_factory_status.lua"] = "factory/isiLive_factory_status.lua",
  ["isiLive_factory_secondary.lua"] = "factory/isiLive_factory_secondary.lua",
  ["isiLive_factory_controllers.lua"] = "factory/isiLive_factory_controllers.lua",
  ["isiLive_factory_kick_tracker.lua"] = "factory/isiLive_factory_kick_tracker.lua",
  ["isiLive_factory_defensives.lua"] = "factory/isiLive_factory_defensives.lua",
  ["isiLive_factory_minimap.lua"] = "factory/isiLive_factory_minimap.lua",
  ["isiLive_factory_edit_mode.lua"] = "factory/isiLive_factory_edit_mode.lua",
  ["isiLive_factory_live_kicks.lua"] = "factory/isiLive_factory_live_kicks.lua",
  ["isiLive_factory_contracts.lua"] = "factory/isiLive_factory_contracts.lua",
  ["isiLive_factory_db_settings.lua"] = "factory/isiLive_factory_db_settings.lua",
  ["isiLive_factory_runtime_contexts.lua"] = "factory/isiLive_factory_runtime_contexts.lua",
  ["isiLive_factory_settings_wiring.lua"] = "factory/isiLive_factory_settings_wiring.lua",
  ["isiLive_factory.lua"] = "factory/isiLive_factory.lua",
}

local function ResolveFile(file)
  return FILE_PATHS[file] or file
end

Harness.FILE_PATHS = FILE_PATHS

-- Modules loaded before any other module in LoadAddonModules (shared utilities).
local UNIVERSAL_DEPENDENCIES = {
  "isiLive_validation_helpers.lua",
  "isiLive_difficulties.lua",
  -- Blizzard item IDs (keystone) read by ContextHelpers and KeySync.
  "isiLive_items.lua",
  "isiLive_runtime_mode.lua",
  "isiLive_string_utils.lua",
  "isiLive_context_helpers.lua",
  -- Patch-safe event registration (rule 258) used by every module that registers events.
  "isiLive_event_utils.lua",
}

local IMPLICIT_DEPENDENCIES = {
  -- The kick tracker reads its interrupt data from the manifest at load.
  ["isiLive_kick_tracker.lua"] = { "isiLive_interrupts.lua" },
  -- The event-handler wiring builds its season refresh from SeasonRefresh at load.
  ["isiLive_controller_wiring.lua"] = { "isiLive_season_refresh.lua" },
  ["isiLive_sync.lua"] = {
    "isiLive_spells.lua",
    -- DEF bucket (rule 267): manifest IDs for the strict parser, peer records.
    "isiLive_defensives.lua",
    "isiLive_defensive_store.lua",
    "isiLive_sync_codec.lua",
    "isiLive_sync_transport.lua",
    "isiLive_sync_peer_state.lua",
    "isiLive_sync_receive.lua",
  },
  ["isiLive_notice.lua"] = {
    "isiLive_notice_common.lua",
    "isiLive_card_stack.lua",
    "isiLive_portal_navigator_notice.lua",
    "isiLive_notice_feature_tiles.lua",
    "isiLive_notice_rich_layout.lua",
  },
  ["isiLive_sound_utils.lua"] = {
    "isiLive_sound_registry.lua",
  },
  -- Cards register with the shared card stack while they are built.
  ["isiLive_loadout_check_card.lua"] = {
    "isiLive_card_stack.lua",
  },
  ["isiLive_mob_nameplate.lua"] = {
    "isiLive_mob_nameplate_diagnostics.lua",
  },
  -- UICommon installs its motion and private-tooltip surfaces while loading.
  ["isiLive_ui_common.lua"] = {
    "isiLive_ui_motion.lua",
    "isiLive_ui_private_tooltip.lua",
  },
  ["isiLive_probe_log.lua"] = { "isiLive_probe_samples.lua" },
  -- The party probes take ProbeLog's narrow interface at load (rule 239).
  ["isiLive_probe_party.lua"] = { "isiLive_probe_log.lua" },
  ["isiLive_probe_auracontainer.lua"] = { "isiLive_probe_log.lua", "isiLive_defensives.lua" },
  -- The own defensive tracker reads its spell list from the manifest (rule 267).
  ["isiLive_defensive_tracker.lua"] = { "isiLive_defensives.lua" },
  ["isiLive_defensive_sensors.lua"] = { "isiLive_defensives.lua" },
  ["isiLive_defensive_store.lua"] = { "isiLive_defensives.lua" },
  -- The challenge lifecycle binds the late run capture at load.
  ["isiLive_event_handlers_challenge.lua"] = {
    "isiLive_probe_log.lua",
    "isiLive_probe_party.lua",
    "isiLive_probe_auracontainer.lua",
    "isiLive_late_run_capture.lua",
  },
  -- The runtime lifecycle binds its party-run and CD-coalescer modules at load.
  ["isiLive_event_handlers_runtime.lua"] = {
    "isiLive_event_handlers_party_run.lua",
    "isiLive_event_handlers_cd_coalescer.lua",
  },
  ["isiLive_event_handlers.lua"] = {
    "isiLive_event_handlers_queue.lua",
    "isiLive_probe_log.lua",
    "isiLive_probe_party.lua",
    "isiLive_probe_auracontainer.lua",
    "isiLive_late_run_capture.lua",
    "isiLive_event_handlers_challenge.lua",
    "isiLive_event_handlers_runtime.lua",
  },
  ["isiLive_roster_panel.lua"] = {
    "isiLive_roster_tooltip.lua",
    "isiLive_roster_layout.lua",
    "isiLive_roster_panel_helpers.lua",
    "isiLive_roster_panel_chrome.lua",
    "isiLive_roster_defensive_cell.lua",
    "isiLive_roster_panel_cd_row.lua",
    "isiLive_roster_panel_kill_row.lua",
    "isiLive_roster_panel_render.lua",
    "isiLive_roster_panel_instance_reset.lua",
  },
  ["isiLive_roster_panel_render.lua"] = {
    "isiLive_roster_tooltip.lua",
    "isiLive_roster_layout.lua",
    "isiLive_roster_panel_chrome.lua",
    "isiLive_roster_defensive_cell.lua",
  },
  ["isiLive_roster_panel_chrome.lua"] = {
    "isiLive_roster_tooltip.lua",
    "isiLive_roster_layout.lua",
  },
  ["isiLive_roster_panel_cd_row.lua"] = {
    "isiLive_spells.lua",
    "isiLive_roster_panel_helpers.lua",
  },
  ["isiLive_roster_panel_kill_row.lua"] = {
    "isiLive_roster_panel_helpers.lua",
    "isiLive_roster_panel_kill_row_run_end.lua",
    "isiLive_roster_panel_kill_row_time_pace.lua",
  },
  -- KillTrack hands every scenario snapshot to ForcesPace and TimePace (TOC order).
  ["isiLive_killtrack.lua"] = {
    "isiLive_forces_seed.lua",
    "isiLive_time_seed.lua",
    "isiLive_forces_pace.lua",
    "isiLive_time_pace.lua",
  },
  ["isiLive_factory.lua"] = {
    "isiLive_factory_frame_bridge.lua",
    "isiLive_factory_kick_tracker.lua",
    "isiLive_factory_defensives.lua",
    "isiLive_factory_cd_tracker.lua",
    "isiLive_factory_status_helpers.lua",
    "isiLive_factory_runtime_helpers.lua",
    "isiLive_factory_demo_cards.lua",
    "isiLive_factory_demo.lua",
    "isiLive_factory_testmode_bindings.lua",
    "isiLive_factory_combat_announces.lua",
    "isiLive_factory_death_alert.lua",
    "isiLive_factory_localization.lua",
    "isiLive_factory_refresh.lua",
    "isiLive_factory_notices.lua",
    "isiLive_factory_lfg_wiring.lua",
    "isiLive_factory_secondary_runtime.lua",
    "isiLive_factory_primary.lua",
    "isiLive_factory_status.lua",
    "isiLive_factory_secondary.lua",
    "isiLive_factory_controllers.lua",
    "isiLive_factory_minimap.lua",
    "isiLive_edit_mode.lua",
    "isiLive_factory_edit_mode.lua",
    "isiLive_factory_live_kicks.lua",
    "isiLive_factory_contracts.lua",
    "isiLive_factory_db_settings.lua",
    "isiLive_factory_runtime_contexts.lua",
    "isiLive_factory_settings_wiring.lua",
    "isiLive_run_focus.lua",
    "isiLive_run_focus_title.lua",
  },
  ["isiLive_factory_controllers.lua"] = {
    "isiLive_factory_kick_tracker.lua",
    "isiLive_factory_defensives.lua",
    "isiLive_factory_cd_tracker.lua",
    "isiLive_factory_status_helpers.lua",
    "isiLive_factory_runtime_helpers.lua",
    "isiLive_factory_demo_cards.lua",
    "isiLive_factory_demo.lua",
    "isiLive_factory_testmode_bindings.lua",
    "isiLive_factory_combat_announces.lua",
    "isiLive_factory_death_alert.lua",
    "isiLive_factory_localization.lua",
    "isiLive_factory_refresh.lua",
    "isiLive_factory_notices.lua",
    "isiLive_factory_lfg_wiring.lua",
    "isiLive_factory_secondary_runtime.lua",
    "isiLive_factory_primary.lua",
    "isiLive_factory_status.lua",
    "isiLive_factory_secondary.lua",
  },
  -- Keep the sound registry available for teleport modules that share addon setup.
  ["isiLive_teleport_ui.lua"] = { "isiLive_sound_utils.lua" },
  -- isiLive_languages.lua must be loaded before any module that calls
  -- addonTable.Languages (locale, commands, season_data).
  ["isiLive_locale.lua"] = { "isiLive_languages.lua" },
  -- The texts aggregator collects the per-language tables registered by the
  -- locale/isiLive_texts_<tag>.lua files (TOC order in production).
  ["isiLive_texts.lua"] = {
    "isiLive_texts_common.lua",
    "isiLive_texts_enUS.lua",
    "isiLive_texts_deDE.lua",
    "isiLive_texts_frFR.lua",
    "isiLive_texts_ruRU.lua",
    "isiLive_texts_trTR.lua",
  },
  ["isiLive_commands.lua"] = {
    "isiLive_languages.lua",
    "isiLive_perf_probe.lua",
    "isiLive_probe_log.lua",
    "isiLive_probe_party.lua",
    "isiLive_probe_auracontainer.lua",
    "isiLive_probe_report.lua",
    "isiLive_bug_report.lua",
  },
  ["isiLive_season_data.lua"] = { "isiLive_languages.lua", "isiLive_seasons.lua" },
  ["isiLive_ui_game_menu_travel.lua"] = { "isiLive_travel_items.lua" },
  ["isiLive_settings_hearthstone.lua"] = { "isiLive_languages.lua" },
  -- Group-utility spell IDs and per-spec data (TOC order: data/ before game/).
  ["isiLive_combat_events.lua"] = { "isiLive_spells.lua" },
  ["isiLive_cd_tracker.lua"] = { "isiLive_spells.lua" },
  ["isiLive_bloodlust_button_warning.lua"] = { "isiLive_spells.lua" },
  ["isiLive_pi_tracker.lua"] = { "isiLive_spells.lua" },
  ["isiLive_event_handlers_cd_coalescer.lua"] = { "isiLive_spells.lua" },
  ["isiLive_factory_combat_announces.lua"] = { "isiLive_spells.lua" },
  ["isiLive_stats_box.lua"] = { "isiLive_specs.lua" },
  ["isiLive_ui_game_menu_mounts.lua"] = { "isiLive_travel_items.lua" },
  ["isiLive_lfg_entry_resolver.lua"] = { "isiLive_season_data.lua" },
  ["isiLive_dungeon_location.lua"] = { "isiLive_season_data.lua" },
  ["isiLive_lfg_detect.lua"] = { "isiLive_season_data.lua", "isiLive_lfg_entry_resolver.lua" },
  ["isiLive_lfg_bonus_model.lua"] = { "isiLive_specs.lua" },
  ["isiLive_lfg_view_hooks.lua"] = { "isiLive_lfg_bonus_model.lua" },
  ["isiLive_lfg_personal_best.lua"] = { "isiLive_lfg_bonus_model.lua", "isiLive_lfg_entry_resolver.lua" },
  ["isiLive_lfg_flags.lua"] = {
    "isiLive_lfg_bonus_model.lua",
    "isiLive_lfg_view_hooks.lua",
    "isiLive_lfg_personal_best.lua",
  },
  ["isiLive_status.lua"] = { "isiLive_season_data.lua" },
  ["isiLive_settings_controls.lua"] = { "isiLive_settings_layout.lua" },
  ["isiLive_settings.lua"] = {
    "isiLive_settings_reset.lua",
    "isiLive_settings_hearthstone.lua",
    "isiLive_settings_controls.lua",
    "isiLive_settings_nameplates.lua",
    "isiLive_settings_behavior.lua",
    "isiLive_settings_sound.lua",
    "isiLive_settings_sound_voice.lua",
    "isiLive_settings_defensives.lua",
    "isiLive_bug_report_window.lua",
    "isiLive_settings_support.lua",
    "isiLive_settings_general.lua",
    "isiLive_settings_sections.lua",
    "isiLive_config_window.lua",
    "isiLive_settings_search.lua",
  },
  -- SettingsSections re-exports the General / ESC-menu sections at load.
  ["isiLive_settings_sections.lua"] = {
    "isiLive_settings_general.lua",
  },
  ["isiLive_ui.lua"] = {
    "isiLive_ui_main_frame.lua",
    "isiLive_ui_game_menu_actions.lua",
    "isiLive_ui_game_menu_mounts.lua",
    "isiLive_ui_game_menu_travel.lua",
    "isiLive_ui_game_menu_panel.lua",
    "isiLive_ui_game_menu.lua",
  },
  ["isiLive_ui_game_menu.lua"] = {
    "isiLive_ui_game_menu_actions.lua",
    "isiLive_ui_game_menu_mounts.lua",
    "isiLive_ui_game_menu_travel.lua",
    "isiLive_ui_game_menu_panel.lua",
  },
}

local function Fail(message)
  error(message or "test harness error", 2)
end

function Harness.WithGlobals(stubs, fn)
  stubs = stubs or {}

  local previous = {}
  local existed = {}
  for key, value in pairs(stubs) do
    existed[key] = rawget(_G, key) ~= nil
    previous[key] = rawget(_G, key)
    _G[key] = value
  end

  local results = { pcall(fn) }

  for key in pairs(stubs) do
    if existed[key] then
      _G[key] = previous[key]
    else
      _G[key] = nil
    end
  end

  if not results[1] then
    error(results[2], 0)
  end

  table.remove(results, 1)
  if Unpack then
    return Unpack(results)
  end
  return nil
end

function Harness.LoadAddonModules(files, seedAddonTable)
  local expandedFiles = {}
  local seenFiles = {}
  local function AddFileWithDependencies(file)
    if seenFiles[file] then
      return
    end

    local dependencies = IMPLICIT_DEPENDENCIES[file]
    if type(dependencies) == "table" then
      for _, dependency in ipairs(dependencies) do
        AddFileWithDependencies(dependency)
      end
    end

    seenFiles[file] = true
    table.insert(expandedFiles, file)
  end

  for _, file in ipairs(files or {}) do
    AddFileWithDependencies(file)
  end

  local addonTable = seedAddonTable or {}

  -- Load universal dependencies first (shared helpers available to all modules),
  -- also when a test lists one explicitly: a module later in the list may
  -- already call into it while it loads (EventUtils, rule 258).
  local loadedUniversal = {}
  for _, universalFile in ipairs(UNIVERSAL_DEPENDENCIES) do
    if not loadedUniversal[universalFile] then
      loadedUniversal[universalFile] = true
      seenFiles[universalFile] = true
      local uChunk, uLoadErr = loadfile(ResolveFile(universalFile))
      if not uChunk then
        Fail(string.format("cannot load universal dep %s: %s", universalFile, tostring(uLoadErr)))
      end
      local uOk, uRunErr = pcall(uChunk, "isiLive", addonTable)
      if not uOk then
        Fail(string.format("cannot execute universal dep %s: %s", universalFile, tostring(uRunErr)))
      end
    end
  end

  for _, file in ipairs(expandedFiles) do
    if not loadedUniversal[file] then
      local chunk, loadErr = loadfile(ResolveFile(file))
      if not chunk then
        Fail(string.format("cannot load %s: %s", file, tostring(loadErr)))
      end

      local ok, runErr = pcall(chunk, "isiLive", addonTable)
      if not ok then
        Fail(string.format("cannot execute %s: %s", file, tostring(runErr)))
      end
    end
  end
  _G.__isilive_last_loaded_addon = addonTable
  return addonTable
end

function Harness.NewRunner()
  local tests = {}
  local runner = {}

  function runner.Test(name, fn)
    table.insert(tests, {
      name = name,
      fn = fn,
    })
  end

  function runner.GetCount()
    return #tests
  end

  function runner.Run()
    local passed = 0
    local failed = 0

    for _, item in ipairs(tests) do
      local ok, err = xpcall(item.fn, debug.traceback)
      if ok then
        passed = passed + 1
        print("[PASS] " .. item.name)
      else
        failed = failed + 1
        print("[FAIL] " .. item.name)
        print(err)
      end
    end

    print(string.format("Usecase validation complete: %d passed, %d failed", passed, failed))
    return passed, failed
  end

  return runner
end

return Harness
