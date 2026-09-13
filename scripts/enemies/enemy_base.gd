class_name EnemyBase
extends CharacterBody3D

enum Style { CHASE, KITE, TANK }

@export var style: Style = Style.CHASE
@export var speed: float = 4.5
@export var contact_damage: int = 15
@export var contact_range: float = 1.8
@export var contact_cooldown: float = 0.6
@export var aggro_range: float = 18.0
@export var gravity: float = 20.0
@export var preferred_range: float = 8.0
@export var kite_leash: float = 1.6
@export var projectile_damage: int = 12
@export var projectile_speed: float = 7.0
@export var projectile_cooldown: float = 1.45
@export var voice: StringName = &"stain"
@export var silhouette: Color = Color(0.78, 0.16, 0.12)

var _player: Node3D
var _can_melee: bool = true
var _can_shoot: bool = true
var _voice_cd: bool = false

@onready var health: Health = $Health
@onready var body_mesh: MeshInstance3D = $Body


func _ready() -> void:
	add_to_group("enemy")
	health.died.connect(_on_died)
	health.damaged.connect(_on_hurt)
	_player = get_tree().get_first_node_in_group("player") as Node3D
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
	if distance > aggro_range:
		_idle(delta)
		return

	_maybe_voice()
	var dir := to_player.normalized() if distance > 0.08 else Vector3.ZERO
	if dir != Vector3.ZERO:
		look_at(global_position + Vector3(dir.x, 0.0, dir.z), Vector3.UP)

	match style:
		Style.KITE:
			_kite(dir, distance)
		_:
			_chase(dir, distance)

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()

	if distance <= contact_range:
		_try_melee()
	if style == Style.KITE and distance <= preferred_range + 3.0:
		_try_shoot()


func _idle(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0
	move_and_slide()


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
