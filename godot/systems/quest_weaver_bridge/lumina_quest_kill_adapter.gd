@tool
class_name LuminaQuestKillAdapter
extends QuestKillAdapterBase
## Adapter statistik pembunuhan musuh Quest Weaver v1.5.0 untuk Legenda Lumina.
## Membaca jumlah musuh tumbang secara deterministik dari GameStateStore.ref.defeated_enemies
## dan merespons sinyal EventsBus.ref.enemy_defeated secara real-time.

var _is_initialized: bool = false


func initialize() -> void:
	if Engine.is_editor_hint():
		return
	var bus: EventsBus = EventsBus.ref
	if is_instance_valid(bus) and not bus.enemy_defeated.is_connected(_on_enemy_defeated):
		bus.enemy_defeated.connect(_on_enemy_defeated)
	_is_initialized = true
	print_verbose("[LuminaQuestKillAdapter] Terhubung ke GameStateStore.ref & EventsBus.ref.")


func cleanup() -> void:
	var bus: EventsBus = EventsBus.ref
	if is_instance_valid(bus) and bus.enemy_defeated.is_connected(_on_enemy_defeated):
		bus.enemy_defeated.disconnect(_on_enemy_defeated)
	_is_initialized = false


func _on_enemy_defeated(_enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	kills_updated.emit()


func count_kill(enemy_id: StringName) -> int:
	if Engine.is_editor_hint() or enemy_id == &"":
		return 0
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return 0
	if enemy_id == &"any":
		return gs.kill_count
	if enemy_id == &"any_bandit":
		return gs.get_group_kills([&"slaver", &"bandit_archer", &"bandit_brute"])
	return gs.get_enemy_kills(enemy_id)
