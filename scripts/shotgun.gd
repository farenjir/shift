extends Node

# Intentionally infinite ammo. Cooldown only — no magazine, no reserve.
const WORLD_AND_ENEMY_MASK := 1 | 4

@export var pellet_count: int = 8
@export var spread_degrees: float = 6.0
@export var pellet_range: float = 20.0
@export var damage_per_pellet: int = 12
@export var cooldown: float = 0.7

var _can_fire: bool = true

@onready var _camera: Camera3D = get_parent().get_node("Head/Camera3D")
@onready var _player: CharacterBody3D = get_parent() as CharacterBody3D


func _physics_process(_delta: float) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if Input.is_action_pressed("shoot"):
		fire()


func fire() -> void:
	if not _can_fire:
		return
	_can_fire = false

	var space := _camera.get_world_3d().direct_space_state
	var origin := _camera.global_position
	var forward := -_camera.global_transform.basis.z
	var right := _camera.global_transform.basis.x
	var up := _camera.global_transform.basis.y
	var spread := tan(deg_to_rad(spread_degrees))
	var accumulated: Dictionary = {}

	for _i in pellet_count:
		var dir := (
			forward
			+ right * randf_range(-spread, spread)
			+ up * randf_range(-spread, spread)
		).normalized()
		var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * pellet_range)
		query.collision_mask = WORLD_AND_ENEMY_MASK
		query.exclude = [_player.get_rid()]
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			continue
		var collider: Object = hit.collider
		if collider != null and collider.has_method("take_damage"):
			accumulated[collider] = int(accumulated.get(collider, 0)) + damage_per_pellet

	for collider: Object in accumulated:
		collider.take_damage(accumulated[collider])

	get_tree().create_timer(cooldown).timeout.connect(_reload)


func _reload() -> void:
	_can_fire = true
