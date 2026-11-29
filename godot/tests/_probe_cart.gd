extends SceneTree
## Cek visual kuda + gerobak (HorseCart): tiap gerobak × arah × (diam, 8 frame jalan) →
## /tmp/gt/cart/<gerobak>_<ARAH>_<anim>_<k>.png. CART_OUT untuk folder lain.
var _vp: SubViewport = null
var _hc: Node2D = null
var _steps: Array = []
var _i: int = 0
var _wait: int = 0
var _out: String = "/tmp/gt/cart"
var _cur_cart: String = ""


func _initialize() -> void:
	if OS.get_environment("CART_OUT") != "":
		_out = OS.get_environment("CART_OUT")
	DirAccess.make_dir_recursive_absolute(_out)
	_vp = SubViewport.new()
	_vp.size = Vector2i(300, 270)
	_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	_vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	root.add_child(_vp)
	var bg: ColorRect = ColorRect.new()
	bg.color = Color8(120, 165, 95)
	bg.size = Vector2(300, 270)
	_vp.add_child(bg)
	for cart: String in ["cart_open", "cart_covered"]:
		for item: Array in [["S", Vector2.DOWN], ["SW", Vector2(-1, 1)], ["W", Vector2.LEFT], ["NW", Vector2(-1, -1)],
				["N", Vector2.UP], ["E", Vector2.RIGHT]]:
			_steps.append({"cart": cart, "label": "%s_%s_idle_0" % [cart, item[0]], "dir": item[1], "base": "idle", "t": 0.0})
			for k: int in 8:
				_steps.append({"cart": cart, "label": "%s_%s_walk_%d" % [cart, item[0], k], "dir": item[1], "base": "walk", "t": k * 0.1})


func _apply(q: Node, an_name: String, t: float) -> void:
	var ap: AnimationPlayer = q.get_node("AnimationPlayer") as AnimationPlayer
	ap.stop()
	var an: Animation = ap.get_animation(StringName(an_name))
	for ti: int in an.get_track_count():
		var path: NodePath = an.track_get_path(ti)
		var node: Node = q.get_node(NodePath(String(path).split(":")[0]))
		var prop: String = String(path).substr(String(path).find(":") + 1)
		node.set_indexed(NodePath(prop), an.value_track_interpolate(ti, t))


func _process(_d: float) -> bool:
	if _wait > 0:
		_wait -= 1
		if _wait == 0:
			_vp.get_texture().get_image().save_png("%s/%s.png" % [_out, _steps[_i]["label"]])
			_i += 1
		return false
	if _i >= _steps.size():
		return true
	var st: Dictionary = _steps[_i]
	if st["cart"] != _cur_cart:
		if _hc != null:
			_hc.queue_free()
		_hc = (ResourceLoader.load("res://systems/animals/horse_cart.gd") as GDScript).new() as Node2D
		_hc.set("cart", st["cart"])
		_hc.set("driver", OS.get_environment("CART_DRIVER"))
		_hc.position = Vector2(140, 165)
		_vp.add_child(_hc)
		_hc.set_process(false)
		_cur_cart = st["cart"]
		_wait = 0
		return false
	var q: Node = _hc.get("horse") as Node
	q.set_process(false)
	_hc.call("face", st["dir"])
	_hc.call("play_pose", st["base"], true)
	_apply(q, String((q.get("anim") as AnimationPlayer).current_animation), float(st["t"]))
	_hc.set("_t", float(st["t"]))
	_hc.call("_process", 0.0)
	var dr: Node = _hc.get("driver_rig") as Node
	if dr != null:
		var dap: AnimationPlayer = dr.get_node("AnimationPlayer") as AnimationPlayer
		var sit: String = String(dr.call("get_base_anim_for_dir", "sit", String(dr.get("_current_dir_name"))))
		dap.stop()
		_apply(dr, sit, 0.0)
		_hc.call("_update_reins")
		if OS.get_environment("CART_DEBUG") != "" and String(st["label"]).ends_with("idle_0"):
			printerr(st["label"], " ", (_hc.get("_reins") as Node2D).get("lines"), " horse_bits=", (_hc.get("horse") as Node).call("bit_points"))
	_wait = 3
	return false
