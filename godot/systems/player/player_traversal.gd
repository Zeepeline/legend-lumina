extends RefCounted
## Posisi tubuh fisik tetap di sisi awal selama melayang. Pendaratan diperiksa lagi
## sebelum berpindah supaya interupsi tidak meninggalkan pemain di dalam pagar.
const FOOT: Vector2 = PlayerWaterNav.FOOT_OFFSET
const WORLD: int = PlayerWaterNav.LAYER_WORLD
const NPC: int = PlayerWaterNav.LAYER_NPC
const WATER: int = PlayerWaterNav.LAYER_WATER

static var _ray_query: PhysicsRayQueryParameters2D = null
static var _foot_box: RectangleShape2D = null
static var _shape_query: PhysicsShapeQueryParameters2D = null
static var _exclude_1: Array[RID] = []
static var _exclude_2: Array[RID] = []
static var _empty_rids: Array[RID] = []


static func obstacle(p: Player) -> StaticBody2D:
	if p == null or not p.is_inside_tree() or p.get_world_2d() == null:
		return null
	var space: PhysicsDirectSpaceState2D = p.get_world_2d().direct_space_state
	if space == null:
		return null
	var from: Vector2 = p.global_position + FOOT
	if _ray_query == null:
		_ray_query = PhysicsRayQueryParameters2D.new()
	_ray_query.from = from
	_ray_query.to = from + p.facing * 20.0
	_ray_query.collision_mask = WORLD
	_ray_query.collide_with_bodies = true
	_ray_query.collide_with_areas = false
	if _exclude_1.size() != 1:
		_exclude_1.resize(1)
	_exclude_1[0] = p.get_rid()
	_ray_query.exclude = _exclude_1
	var hit: Dictionary = space.intersect_ray(_ray_query)
	_ray_query.exclude = _empty_rids
	return hit.get("collider") as StaticBody2D


static func landing(p: Player, fence: StaticBody2D) -> Vector2:
	if p == null or not p.is_inside_tree() or p.get_world_2d() == null:
		return Vector2.INF
	if fence == null or not String(fence.name).begins_with("FarmFence"):
		return Vector2.INF
	var normal: Vector2 = Vector2.DOWN if String(fence.name).contains("H_") else Vector2.RIGHT
	if absf(p.facing.dot(normal)) < 0.68:
		return Vector2.INF
	var space: PhysicsDirectSpaceState2D = p.get_world_2d().direct_space_state
	if space == null:
		return Vector2.INF
	var forward: Vector2 = normal * signf(p.facing.dot(normal))
	var distance: float = (fence.global_position - p.global_position).dot(forward)
	var destination: Vector2 = p.global_position + forward * clampf(distance + 17.0, 24.0, 38.0)
	if _foot_box == null:
		_foot_box = RectangleShape2D.new()
		_foot_box.size = PlayerWaterNav.FOOT_BOX_SIZE
	elif not _foot_box.size.is_equal_approx(PlayerWaterNav.FOOT_BOX_SIZE):
		_foot_box.size = PlayerWaterNav.FOOT_BOX_SIZE
	if _shape_query == null:
		_shape_query = PhysicsShapeQueryParameters2D.new()
	_shape_query.shape = _foot_box
	_shape_query.motion = Vector2.ZERO
	_shape_query.margin = 0.0
	_shape_query.collision_mask = WORLD | NPC | WATER
	_shape_query.collide_with_bodies = true
	_shape_query.collide_with_areas = false
	if _exclude_2.size() != 2:
		_exclude_2.resize(2)
	_exclude_2[0] = p.get_rid()
	_exclude_2[1] = fence.get_rid()
	_shape_query.exclude = _exclude_2
	for i: int in range(1, 13):
		_shape_query.transform = Transform2D(0.0, p.global_position.lerp(destination, float(i) / 12.0) + FOOT)
		if not space.intersect_shape(_shape_query, 1).is_empty():
			_shape_query.exclude = _empty_rids
			return Vector2.INF
	_shape_query.exclude = _empty_rids
	if PlayerWaterNav.is_point_world_blocked(p, destination) or not PlayerWaterNav.is_footbox_clear_of_water(p, destination):
		return Vector2.INF
	return destination
