class_name WeaponBase
extends Node

const WORLD_AND_ENEMY_MASK := 1 | 4

signal fired
signal dry_fired
signal close_shotgun

@export var display_name: String = "GUN"
@export var ammo_type: StringName = &"bullets"
@export var ammo_per_shot: int = 1
@export var cooldown: float = 0.22
@export var damage: int = 14
@export var pellet_count: int = 1
@export var spread_degrees: float = 0.35
@export var pellet_range: float = 36.0
@export var fire_sfx: StringName = &"pistol_fire"
@export var kick: float = 0.014
@export var close_range: float = 4.0

var loadout: Node
var _cooling: bool = false
var _dry_cooling: bool = false


func can_fire() -> bool:
	if _cooling or loadout == null:
		return false
	return loadout.has_ammo(ammo_type, ammo_per_shot)


func try_fire() -> bool:
	if _cooling:
		return false
	if not can_fire():
		_dry()
		return false
	if not loadout.consume_ammo(ammo_type, ammo_per_shot):
		_dry()
		return false
	_cooling = true
	_cast_rays()
	_play_fire()
	fired.emit()
	var tree := get_tree()
	if tree != null:
		tree.create_timer(cooldown).timeout.connect(_finish_cool)
	else:
		_cooling = false
	return true


func _dry() -> void:
	if _dry_cooling:
		return
	_dry_cooling = true
	dry_fired.emit()
	if Engine.has_singleton("Sfx") == false:
		pass
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("play"):
		sfx.play(&"dry_fire")
	var tree := get_tree()
	if tree != null:
		tree.create_timer(0.16).timeout.connect(func() -> void: _dry_cooling = false)
	else:
		_dry_cooling = false


func _finish_cool() -> void:
	_cooling = false


func _play_fire() -> void:
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("play"):
		sfx.play(fire_sfx)
	var player := _player()
	if player != null and player.has_method("weapon_fired"):
		player.weapon_fired(kick)


func _player() -> Node:
	if loadout != null:
		return loadout.get_parent()
	return get_parent()


func _camera() -> Camera3D:
	var player := _player()
	if player != null and player.has_node("Head/Camera3D"):
		return player.get_node("Head/Camera3D") as Camera3D
	return null


func _cast_rays() -> void:
	var camera := _camera()
	var player := _player()
	if camera == null or player == null:
		return
	var space := camera.get_world_3d().direct_space_state
	var origin := camera.global_position
	var forward := -camera.global_transform.basis.z
	var right := camera.global_transform.basis.x
	var up := camera.global_transform.basis.y
	var spread := tan(deg_to_rad(spread_degrees))
	var accumulated: Dictionary = {}
	var close := false
	for _i in pellet_count:
		var dir := (
			forward
			+ right * randf_range(-spread, spread)
			+ up * randf_range(-spread, spread)
		).normalized()
		var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * pellet_range)
		query.collision_mask = WORLD_AND_ENEMY_MASK
		if player is CollisionObject3D:
			query.exclude = [(player as CollisionObject3D).get_rid()]
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			continue
		var collider: Object = hit.get("collider")
		if collider != null and collider.has_method("take_damage"):
			accumulated[collider] = int(accumulated.get(collider, 0)) + damage
			var hp: Vector3 = hit.get("position", origin)
			if origin.distance_to(hp) <= close_range:
				close = true
		else:
			var pos: Vector3 = hit.get("position", origin)
			var normal: Vector3 = hit.get("normal", Vector3.UP)
			FxUtil.spawn_hit_decal(self, pos, normal)
	for collider: Object in accumulated:
		collider.take_damage(accumulated[collider])
	if close and ammo_type == &"shells":
		close_shotgun.emit()
		var director := get_tree().get_first_node_in_group("shift_director")
		if director != null and director.has_method("notify_close_shotgun"):
			director.notify_close_shotgun()
