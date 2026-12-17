@tool
class_name LuminaQuestInventoryAdapter
extends QuestInventoryAdapterBase
## Adapter inventaris Quest Weaver v1.5.0 untuk Legenda Lumina.
## Menghubungkan operasi count/check/give/take & hadiah quest langsung ke GameStateStore.ref
## (mendukung item reguler, senjata, zirah, jimat, serta mata uang virtual &"gold" dan &"exp").

var _is_initialized: bool = false


func initialize() -> void:
	if Engine.is_editor_hint():
		return
	var bus: EventsBus = EventsBus.ref
	if is_instance_valid(bus):
		if not bus.inventory_changed.is_connected(_on_lumina_inventory_changed):
			bus.inventory_changed.connect(_on_lumina_inventory_changed)
		if not bus.player_stats_changed.is_connected(_on_lumina_stats_changed):
			bus.player_stats_changed.connect(_on_lumina_stats_changed)
	_is_initialized = true
	print_verbose("[LuminaQuestInventoryAdapter] Terhubung ke GameStateStore.ref & EventsBus.ref.")


func cleanup() -> void:
	var bus: EventsBus = EventsBus.ref
	if is_instance_valid(bus):
		if bus.inventory_changed.is_connected(_on_lumina_inventory_changed):
			bus.inventory_changed.disconnect(_on_lumina_inventory_changed)
		if bus.player_stats_changed.is_connected(_on_lumina_stats_changed):
			bus.player_stats_changed.disconnect(_on_lumina_stats_changed)
	_is_initialized = false


func _on_lumina_inventory_changed() -> void:
	inventory_updated.emit()


func _on_lumina_stats_changed() -> void:
	# Emas (&"gold") berubah lewat player_stats_changed — teruskan agar objektif cek emas ikut segar.
	inventory_updated.emit()


func count_item(item_id: StringName) -> int:
	if Engine.is_editor_hint() or item_id == &"":
		return 0
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return 0
	if item_id == &"gold":
		return gs.gold
	if item_id == &"exp":
		return gs.exp
	if ItemDatabase.has_weapon(item_id):
		return 1 if gs.owned_weapons.has(item_id) else 0
	if ItemDatabase.has_armor(item_id):
		return 1 if gs.owned_armors.has(item_id) else 0
	if CharmDatabase.has_charm(item_id):
		return 1 if gs.owned_charms.has(item_id) else 0
	return gs.get_item_count(item_id)


func check_item(item_id: StringName, amount: int) -> bool:
	if amount <= 0:
		return true
	return count_item(item_id) >= amount


func give_item(item_id: StringName, amount: int) -> void:
	if Engine.is_editor_hint() or item_id == &"" or amount <= 0:
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		print_verbose("[LuminaQuestInventoryAdapter] give_item dilewati: GameStateStore.ref == null.")
		return
	if item_id == &"gold":
		gs.grant_rewards(0, amount)
		return
	if item_id == &"exp":
		gs.grant_rewards(amount, 0)
		return
	gs.add_item(item_id, amount)


func take_item(item_id: StringName, amount: int) -> bool:
	if Engine.is_editor_hint() or item_id == &"" or amount <= 0:
		return false
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		print_verbose("[LuminaQuestInventoryAdapter] take_item gagal: GameStateStore.ref == null.")
		return false
	if item_id == &"gold":
		if gs.gold < amount:
			return false
		gs.gold -= amount
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
		return true
	if item_id == &"exp":
		return false
	if ItemDatabase.has_weapon(item_id) or ItemDatabase.has_armor(item_id) or CharmDatabase.has_charm(item_id):
		# Perlengkapan unik (senjata/zirah/jimat) tidak dihapus diam-diam oleh node TAKE.
		print_verbose("[LuminaQuestInventoryAdapter] take_item menolak hapus perlengkapan unik '%s'." % String(item_id))
		return false
	return gs.remove_item(item_id, amount)
