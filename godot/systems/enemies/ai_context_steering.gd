class_name AIContextSteering
extends RefCounted

## Context Steering 12-arah (Andrew Fray) untuk Action RPG 2D:
## Memisahkan "Interest Map" (arah yang diinginkan: mengejar slot, mengitari, atau menjauh)
## dan "Danger Map" (rintangan dinding/pohon/air + tolakan antar-musuh) sehingga musuh
## melingkari penghalang dengan mulus tanpa tersangkut atau saling menumpuk.

const DIR_COUNT: int = 12
# Layer 1 (world) + Layer 8 (water) = 1 + 128 = 129
const OBSTACLE_MASK: int = 129
const WORLD_ONLY_MASK: int = 1

static var _dirs: Array[Vector2] = []


static func _ensure_dirs() -> void:
	if _dirs.size() == DIR_COUNT:
		return
	_dirs.clear()
	for i: int in range(DIR_COUNT):
		var ang: float = (TAU / float(DIR_COUNT)) * float(i)
		_dirs.append(Vector2.from_angle(ang))


static func compute_direction(
	actor: CharacterBody2D,
	desired_dir: Vector2,
	strafe_dir: Vector2 = Vector2.ZERO,
	strafe_weight: float = 0.0,
	sep_radius: float = 26.0,
	check_obstacles: bool = true
) -> Vector2:
	_ensure_dirs()
	if actor == null or not is_instance_valid(actor):
		return desired_dir.normalized() if desired_dir.length_squared() > 0.001 else Vector2.ZERO

	var interest: PackedFloat32Array = PackedFloat32Array()
	var danger: PackedFloat32Array = PackedFloat32Array()
	interest.resize(DIR_COUNT)
	danger.resize(DIR_COUNT)

	var goal_n: Vector2 = desired_dir.normalized() if desired_dir.length_squared() > 0.0001 else Vector2.ZERO
	var strafe_n: Vector2 = strafe_dir.normalized() if strafe_dir.length_squared() > 0.0001 else Vector2.ZERO

	# 1. Isi Interest Map (arah tujuan + komponen strafe/mengitari)
	for i: int in range(DIR_COUNT):
		var d: Vector2 = _dirs[i]
		var val: float = 0.0
		if goal_n != Vector2.ZERO:
			var dot_g: float = d.dot(goal_n)
			if dot_g > -0.15:
				val = maxf(0.0, (dot_g + 0.15) / 1.15)
		if strafe_weight > 0.0 and strafe_n != Vector2.ZERO:
			var dot_s: float = maxf(0.0, d.dot(strafe_n))
			val = maxf(val, dot_s * strafe_weight)
		interest[i] = val

	# 2. Isi Danger Map dari rintangan fisik (dinding, pohon, batu, air)
	var ed: EnemyData = actor.get(&"data") as EnemyData
	var is_flying: bool = ed != null and ed.ai_type == "fly"
	if check_obstacles and not is_flying and actor.is_inside_tree():
		var world_2d: World2D = actor.get_world_2d()
		if world_2d != null:
			var space: PhysicsDirectSpaceState2D = world_2d.direct_space_state
			var body_r: float = ed.collision_radius if ed != null else 9.0
			var ray_len: float = body_r + 18.0
			var origin: Vector2 = actor.global_position + Vector2(0.0, -4.0)
			var excl: Array[RID] = [actor.get_rid()]
			for i: int in range(DIR_COUNT):
				var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
					origin,
					origin + _dirs[i] * ray_len,
					OBSTACLE_MASK,
					excl
				)
				query.collide_with_areas = false
				query.collide_with_bodies = true
				var hit: Dictionary = space.intersect_ray(query)
				if not hit.is_empty():
					var hit_pos: Vector2 = hit.get("position", origin) as Vector2
					var dist_hit: float = origin.distance_to(hit_pos)
					var closeness: float = clampf(1.0 - (dist_hit / maxf(ray_len, 1.0)), 0.25, 1.0)
					danger[i] = maxf(danger[i], closeness)
					var prev_i: int = (i - 1 + DIR_COUNT) % DIR_COUNT
					var next_i: int = (i + 1) % DIR_COUNT
					danger[prev_i] = maxf(danger[prev_i], closeness * 0.45)
					danger[next_i] = maxf(danger[next_i], closeness * 0.45)

	# 3. Isi Danger Map dari tolakan (separation) musuh lain di sekitar
	if sep_radius > 0.0 and actor.is_inside_tree():
		var tree: SceneTree = actor.get_tree()
		if tree != null:
			var sep_sq: float = sep_radius * sep_radius
			var enemies: Array[Node] = tree.get_nodes_in_group(&"enemies")
			for node: Node in enemies:
				var other: CharacterBody2D = node as CharacterBody2D
				if other == null or other == actor or not is_instance_valid(other):
					continue
				if int(other.get(&"hp")) <= 0:
					continue
				var to_other: Vector2 = other.global_position - actor.global_position
				var d_sq: float = to_other.length_squared()
				if d_sq < 0.01 or d_sq > sep_sq:
					continue
				var dist_o: float = sqrt(d_sq)
				var to_other_n: Vector2 = to_other / dist_o
				var weight: float = clampf((sep_radius - dist_o) / sep_radius, 0.0, 1.0) * 0.95
				for i: int in range(DIR_COUNT):
					var dot_o: float = _dirs[i].dot(to_other_n)
					if dot_o > 0.25:
						danger[i] = maxf(danger[i], dot_o * weight)

	# 4. Gabungkan Interest - Danger menjadi vektor arah mulus
	var chosen: Vector2 = Vector2.ZERO
	for i: int in range(DIR_COUNT):
		var score: float = maxf(0.0, interest[i] - danger[i] * 1.15)
		chosen += _dirs[i] * score

	if chosen.length_squared() < 0.001:
		var best_idx: int = -1
		var best_val: float = -999.0
		for i: int in range(DIR_COUNT):
			var v: float = interest[i] - danger[i] * 0.85
			if v > best_val:
				best_val = v
				best_idx = i
		if best_idx >= 0 and danger[best_idx] < 0.92:
			chosen = _dirs[best_idx]
		else:
			return Vector2.ZERO

	return chosen.normalized()


static func has_clear_shot(actor: CharacterBody2D, target_pos: Vector2) -> bool:
	if actor == null or not is_instance_valid(actor) or not actor.is_inside_tree():
		return true
	var world_2d: World2D = actor.get_world_2d()
	if world_2d == null:
		return true
	var origin: Vector2 = actor.global_position + Vector2(0.0, -8.0)
	var dest: Vector2 = target_pos + Vector2(0.0, -8.0)
	if origin.distance_squared_to(dest) < 16.0:
		return true
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
		origin,
		dest,
		WORLD_ONLY_MASK,
		[actor.get_rid()]
	)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var hit: Dictionary = world_2d.direct_space_state.intersect_ray(query)
	return hit.is_empty()
