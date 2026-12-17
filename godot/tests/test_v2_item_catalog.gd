extends SceneTree
## Regresi katalog item busana V2: definisi valid, sheet ada, preset konsisten,
## dan ModularCharacterV2 benar-benar memasang/melepas layer dari katalog.

const ModularCharacter: GDScript = preload("res://assets/rig_3d_v2/modular_character_v2.gd")
const LAYERS_DIR: String = "res://assets/rig_3d_v2/layers/"
const WEARABLE_SLOTS: PackedStringArray = ["hair", "top", "bottom", "boots"]
const SLOT_NODES: Dictionary = {"hair": "HairFront", "top": "Top", "bottom": "Bottom", "boots": "Boots"}

var _failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	_check_defs()
	_check_presets()
	_check_equip()
	for f: String in _failures:
		print_rich("[color=red]FAIL: %s[/color]" % f)
	if _failures.is_empty():
		print_rich("[color=green]PASS test_v2_item_catalog[/color]")
	quit(0 if _failures.is_empty() else 1)


func _expect(ok: bool, msg: String) -> void:
	if not ok:
		_failures.append(msg)


func _check_defs() -> void:
	_expect(V2ItemCatalog.all_defs().size() >= 20, "katalog harus memuat minimal 20 item")
	for d: V2ItemDef in V2ItemCatalog.all_defs():
		_expect(V2ItemDef.SLOTS.has(d.slot), "%s: slot tidak dikenal" % d.id)
		_expect(str(d.id) == "%s_%s" % [d.slot, d.style], "%s: id harus <slot>_<style>" % d.id)
		_expect(V2ItemCatalog.palette_ids().has(d.default_color), "%s: palet default tidak ada" % d.id)
		_expect(ResourceLoader.exists(d.shape_path), "%s: skrip bentuk tidak ada" % d.id)
		var anims: PackedStringArray = ["idle", "walk", "run"]
		if d.bake_in_actions:
			anims.append("jab")
		var parts: PackedStringArray = ["front", "back"] if d.split_back else [""]
		for anim: String in anims:
			for part: String in parts:
				var path: String = d.layer_path(LAYERS_DIR, anim, part)
				_expect(ResourceLoader.exists(path), "sheet tidak ada: %s" % path)


func _check_presets() -> void:
	_expect(not V2ItemCatalog.preset_ids().is_empty(), "preset outfit kosong")
	for pid: String in V2ItemCatalog.preset_ids():
		var cfg: Dictionary = V2ItemCatalog.preset(pid)
		for slot: String in WEARABLE_SLOTS:
			var style: String = str(cfg.get(slot, ""))
			_expect(style == "none" or V2ItemCatalog.find(slot, style) != null, "preset %s: %s '%s' tidak ada" % [pid, slot, style])
			_expect(V2ItemCatalog.palette_ids().has(str(cfg.get(slot + "_color", ""))), "preset %s: warna %s tidak ada" % [pid, slot])


func _check_equip() -> void:
	var mc: Node2D = ModularCharacter.new() as Node2D
	root.add_child(mc)
	mc.call("play_anim", "idle", 0, true)
	for slot: String in WEARABLE_SLOTS:
		var spr: Sprite2D = mc.get_node(str(SLOT_NODES[slot])) as Sprite2D
		for d: V2ItemDef in V2ItemCatalog.defs_for_slot(slot):
			mc.call("set_" + slot, d.style)
			var want: String = d.layer_path(LAYERS_DIR, "idle", "front" if d.split_back else "")
			_expect(spr.texture != null and spr.texture.resource_path == want, "%s tidak terpasang" % d.id)
		mc.call("set_" + slot, "none")
		_expect(spr.texture == null or not spr.visible, "slot %s masih tampil setelah dilepas" % slot)
	_check_hides_slots(mc)
	mc.free()


func _check_hides_slots(mc: Node2D) -> void:
	var robe: V2ItemDef = V2ItemCatalog.find("top", "mage_robe")
	var before: PackedStringArray = robe.hides_slots
	var bottom: Sprite2D = mc.get_node("Bottom") as Sprite2D
	mc.call("set_bottom", "pants")
	robe.hides_slots = PackedStringArray(["bottom"])
	mc.call("set_top", "mage_robe")
	_expect(bottom.texture == null or not bottom.visible, "hides_slots harus menyembunyikan bawahan")
	robe.hides_slots = before
	mc.call("set_top", "tunic")
	_expect(bottom.texture != null and bottom.visible, "bawahan harus muncul lagi setelah jubah dilepas")
