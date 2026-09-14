class_name EnemyBase
extends CharacterBody3D

enum Style { CHASE, KITE, TANK }

@export var style: Style = Style.CHASE
@export var speed: float = 4.5
@export var contact_damage: int = 15
@export var contact_range: float = 1.8
@export var contact_cooldown: float = 0.6
@export var aggro_range: float = 14.0
@export var leash_range: float = 48.0
@export var hear_range: float = 2.4
@export var gravity: float = 20.0
@export var preferred_range: float = 8.0
@export var kite_leash: float = 1.6
@export var projectile_damage: int = 12
@export var projectile_speed: float = 7.0
@export var projectile_cooldown: float = 1.45
@export var voice: StringName = &"stain"
@export var silhouette: Color = Color(0.78, 0.16, 0.12)

var _player: Node3D
var _alerted: bool = false
var _can_melee: bool = true
var _can_shoot: bool = true
var _voice_cd: bool = false
var _agent: NavigationAgent3D

@onready var health: Health = $Health
@onready var body_mesh: MeshInstance3D = $Body


func _ready() -> void:
	add_to_group("enemy")
	health.died.connect(_on_died)
	health.damaged.connect(_on_hurt)
	_player = get_tree().get_first_node_in_group("player") as Node3D
	_agent = NavigationAgent3D.new()
	_agent.path_desired_distance = 0.45
	_agent.target_desired_distance = 1.1
	_agent.path_max_distance = 80.0
	_agent.avoidance_enabled = false
	_agent.radius = 0.4
	_agent.height = 1.5
	add_child(_agent)
	if body_mesh != null:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = silhouette
		mat.roughness = 0.85
		body_mesh.material_override = mat


func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	_update_alert(distance)
	if not _alerted:
		_idle(delta)
		return

	_maybe_voice()
	var dir := to_player.normalized() if distance > 0.08 else Vector3.ZERO
	if dir != Vector3.ZERO:
		look_at(global_position + Vector3(dir.x, 0.0, dir.z), Vector3.UP)

	if style == Style.KITE and _can_see_player() and distance < preferred_range + 5.0:
		_kite(dir, distance)
	else:
		_follow(dir, distance)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()

	if distance <= contact_range and _can_see_player():
		_try_melee()
	if style == Style.KITE and distance <= preferred_range + 3.0 and _can_see_player():
		_try_shoot()


func _update_alert(distance: float) -> void:
	if _alerted:
		if distance > leash_range:
			_alerted = false
		return
	if distance <= hear_range:
		_alerted = true
		return
	if distance <= aggro_range and _can_see_player():
		_alerted = true


func _can_see_player() -> bool:
	if _player == null:
		return false
	var space := get_world_3d().direct_space_state
	var origin := global_position + Vector3(0.0, 1.05, 0.0)
	var target := _player.global_position + Vector3(0.0, 1.2, 0.0)
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.collision_mask = 1
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	return hit.is_empty()


func _idle(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()


func _follow(dir: Vector3, distance: float) -> void:
	var move_dir := _path_dir()
	if move_dir == Vector3.ZERO and dir != Vector3.ZERO:
		move_dir = _avoid_wall(dir)
	if move_dir == Vector3.ZERO:
		_chase(dir, distance)
		return
	velocity.x = move_dir.x * speed
	velocity.z = move_dir.z * speed


func _path_dir() -> Vector3:
	if _player == null or _agent == null:
		return Vector3.ZERO
	_agent.target_position = _player.global_position
	if _agent.is_navigation_finished():
		return Vector3.ZERO
	var next := _agent.get_next_path_position()
	var to_next := next - global_position
	to_next.y = 0.0
	if to_next.length() < 0.08:
		return Vector3.ZERO
	return _avoid_wall(to_next.normalized())


func _avoid_wall(dir: Vector3) -> Vector3:
	if _ray_clear(dir, 0.95):
		return dir
	for ang in [40.0, -40.0, 75.0, -75.0, 110.0, -110.0, 145.0, -145.0]:
		var side := dir.rotated(Vector3.UP, deg_to_rad(ang))
		if _ray_clear(side, 0.9):
			return side
	return dir


func _ray_clear(dir: Vector3, dist: float) -> bool:
	var space := get_world_3d().direct_space_state
	var origin := global_position + Vector3(0.0, 0.9, 0.0)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * dist)
	query.collision_mask = 1
	query.exclude = [get_rid()]
	return space.intersect_ray(query).is_empty()


func _chase(dir: Vector3, distance: float) -> void:
	if distance > 0.08:
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
	else:
		velocity.x = 0.0
		velocity.z = 0.0


func _kite(dir: Vector3, distance: float) -> void:
	if dir == Vector3.ZERO:
		velocity.x = 0.0
		velocity.z = 0.0
		return
	if distance < preferred_range - kite_leash:
		velocity.x = -dir.x * speed
		velocity.z = -dir.z * speed
	elif distance > preferred_range + kite_leash:
		velocity.x = dir.x * speed * 0.85
		velocity.z = dir.z * speed * 0.85
	else:
		var side := Vector3(-dir.z, 0.0, dir.x)
		velocity.x = side.x * speed * 0.45
		velocity.z = side.z * speed * 0.45


func _try_melee() -> void:
	if not _can_melee:
		return
	if _player != null and _player.has_method("take_damage"):
		_can_melee = false
		_player.take_damage(contact_damage)
		get_tree().create_timer(contact_cooldown).timeout.connect(func() -> void: _can_melee = true)


func _try_shoot() -> void:
	if not _can_shoot:
		return
	_can_shoot = false
	_spawn_projectile()
	get_tree().create_timer(projectile_cooldown).timeout.connect(func() -> void: _can_shoot = true)


func _spawn_projectile() -> void:
	if _player == null:
		return
	var scene := preload("res://scenes/hum_projectile.tscn")
	var bolt: Node3D = scene.instantiate()
	var origin := global_position + Vector3(0.0, 1.05, 0.0)
	var target := _player.global_position + Vector3(0.0, 1.2, 0.0)
	var heading := (target - origin).normalized()
	get_parent().add_child(bolt)
	bolt.global_position = origin + heading * 0.6
	if bolt.has_method("launch"):
		bolt.launch(heading * projectile_speed, projectile_damage)
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.play(&"hum")


func take_damage(amount: int) -> void:
	_alerted = true
	health.take_damage(amount)
	if body_mesh != null:
		var mat := body_mesh.material_override as StandardMaterial3D
		if mat != null:
			mat.emission_enabled = true
			mat.emission = Color(1, 0.7, 0.5)
			mat.emission_energy_multiplier = 1.6
			get_tree().create_timer(0.08).timeout.connect(_clear_flash)


func _clear_flash() -> void:
	if body_mesh == null:
		return
	var mat := body_mesh.material_override as StandardMaterial3D
	if mat != null:
		mat.emission_energy_multiplier = 0.0


func _on_hurt(_amount: int, _h: int, _a: int) -> void:
	pass


func _maybe_voice() -> void:
	if _voice_cd:
		return
	_voice_cd = true
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null and randf() < 0.35:
		sfx.play(voice)
	get_tree().create_timer(randf_range(1.8, 3.4)).timeout.connect(func() -> void: _voice_cd = false)


func _on_died() -> void:
	FxUtil.spawn_blood(self, global_position)
	var game := get_node_or_null("/root/Game")
	if game != null and game.has_method("on_enemy_killed"):
		game.on_enemy_killed(self)
	queue_free()
