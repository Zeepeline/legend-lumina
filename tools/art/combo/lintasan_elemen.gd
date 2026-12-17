extends SceneTree
## Proyeksi bersama dengan eksperimen/arka_v35/susun.gd, tanpa bake ulang tubuh.
const Motion = preload("res://assets/rig_3d_v2/arka_v35.gd")
const MESH: String = "res://../eksperimen/arka_v3/godot/assets/rig_3d_v3/human_doll_3d_v3_data.json"
var piv: Array[Vector3] = []


func _init() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MESH))
	for v: Array in data.pivots:
		piv.append(Vector3(v[0], v[1], v[2]))
	var tracks: Dictionary = {}
	for style: String in Motion.CLIPS:
		tracks[style] = compose(style)
	var json: FileAccess = FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.WRITE)
	json.store_string(JSON.stringify(tracks))
	json.close()
	quit()


func project(view: Basis, p: Vector3) -> Vector2:
	var v: Vector3 = view * p
	return Vector2(v.x, -v.y) * 1.14


func compose(style: String) -> Array:
	var count: int = Motion.count(style)
	var dirs: Array = []
	for d: int in 8:
		var track: Array = []
		var view := Basis(Vector3.RIGHT,deg_to_rad(35.0))*Basis(Vector3.UP,-d*PI/4)
		for f: int in count:
			var m: Array[Transform3D] = Motion.transforms(TAU*f/count,style,piv,MESH)
			var p: Array[float] = Motion.sample(style,f)
			var ground: Vector2 = project(view,Vector3(p[17],0,p[16]))
			var hand: Vector2 = project(view,m[5]*Vector3(5.18,12.15,.08)).round()
			var other: Vector2 = project(view,m[3]*Vector3(-5.18,12.15,.08)).round()
			var toe: Vector2 = project(view,m[9]*Vector3(2.6,.9,2.25)).round()
			var kiri: Vector2 = project(view,m[7]*Vector3(-2.6,.9,2.25)).round()
			var siku := project(view,m[5]*piv[5]).round()
			var lutut := project(view,m[9]*piv[9]).round()
			var bahu := project(view,m[4]*piv[4]).round()
			track.append([snappedf(ground.x, .01), snappedf(ground.y, .01), snappedf(p[18], .01),
				int(hand.x),int(hand.y),int(other.x),int(other.y),int(toe.x),int(toe.y),
				int(kiri.x),int(kiri.y),int(siku.x),int(siku.y),int(lutut.x),int(lutut.y),
				int(bahu.x),int(bahu.y)])
		dirs.append(track)
	return dirs
