class_name MainRoot
extends Node

@onready var world_root: Node2D = $WorldRoot
@onready var fade_rect: ColorRect = $FadeLayer/FadeRect
@onready var title_screen: TitleScreen = $UILayer/TitleScreen


func _ready() -> void:
	TranslationServer.set_locale("id")
	SceneService.ref.setup(world_root, fade_rect)
	call_deferred(&"_boot_first_map")


func _should_open_title_on_boot() -> bool:
	if OS.get_environment("HIDE_TITLE") == "1":
		return false
	if OS.get_environment("SHOW_TITLE") == "1":
		return true
	for arg: String in OS.get_cmdline_args():
		if arg == "--script" or arg == "-s":
			return false
	return true


func _boot_first_map() -> void:
	var show_title: bool = _should_open_title_on_boot()
	if show_title:
		if SaveService.ref != null:
			SaveService.ref.auto_save_suppressed = true
		if AudioService.ref != null:
			AudioService.ref.set_title_mode(true, 0.25)
	if ResourceLoader.exists(GameStateStore.DEFAULT_MAP):
		await SceneService.ref.change_map(GameStateStore.DEFAULT_MAP, GameStateStore.DEFAULT_SPAWN, false)
	if show_title and title_screen != null:
		title_screen.open_title()
