class_name EventsBus
extends Node

static var ref: EventsBus = null

@warning_ignore("unused_signal")
signal player_stats_changed
@warning_ignore("unused_signal")
signal player_died
@warning_ignore("unused_signal")
signal enemy_defeated(enemy_id: StringName, exp_gain: int, gold_gain: int)
@warning_ignore("unused_signal")
signal boss_hp_changed(boss_name: String, hp: int, max_hp: int, active: bool)
@warning_ignore("unused_signal")
signal dialogue_requested(data: DialogueData)
@warning_ignore("unused_signal")
signal dialogue_finished(id: StringName)
@warning_ignore("unused_signal")
signal shop_requested(shop_id: StringName, title_key: String, item_ids: Array[StringName])
@warning_ignore("unused_signal")
signal interact_prompt_changed(label_key: String, visible: bool)
@warning_ignore("unused_signal")
signal map_changed(map_path: String, spawn_id: StringName)
@warning_ignore("unused_signal")
signal notification_requested(text: String)
@warning_ignore("unused_signal")
signal skin_changed(skin_id: StringName)
@warning_ignore("unused_signal")
signal touch_controls_toggled(enabled: bool)
@warning_ignore("unused_signal")
signal time_of_day_changed(hour: float)
@warning_ignore("unused_signal")
signal inventory_changed
@warning_ignore("unused_signal")
signal skill_changed(skill_id: StringName)
@warning_ignore("unused_signal")
signal quest_updated
@warning_ignore("unused_signal")
signal visual_quality_changed(high: bool)
@warning_ignore("unused_signal")
signal cooking_requested(station_title_key: String)
@warning_ignore("unused_signal")
signal quest_offer_requested(quest_id: StringName, giver_name: String)
@warning_ignore("unused_signal")
signal notice_board_requested(board_id: StringName, title_key: String, rumor_line_keys: PackedStringArray)
@warning_ignore("unused_signal")
signal forge_craft_requested
@warning_ignore("unused_signal")
signal arcane_study_requested
@warning_ignore("unused_signal")
signal homestead_changed
@warning_ignore("unused_signal")
signal farm_bed_changed(bed_idx: int, action: StringName)
@warning_ignore("unused_signal")
signal weather_changed(mode: StringName)
@warning_ignore("unused_signal")
signal caravan_requested(origin_region_id: StringName, driver_name: String)
@warning_ignore("unused_signal")
signal minimap_toggled(enabled: bool)
@warning_ignore("unused_signal")
signal arena_board_requested
@warning_ignore("unused_signal")
signal status_effects_changed
@warning_ignore("unused_signal")
signal day_changed(world_day: int, day_of_week: int)
@warning_ignore("unused_signal")
signal camera_zoom_changed(zoom_val: float)
## Susunan Rantai Jurus diubah pemain (Jurnal → Jurus).
@warning_ignore("unused_signal")
signal combo_chain_changed
## Posisi pemain di Rantai Jurus: index 0-based jurus yang sedang dimainkan, -1 bila rantai putus/selesai.
@warning_ignore("unused_signal")
signal combo_progress(index: int, length: int)


func _enter_tree() -> void:
	ref = self
