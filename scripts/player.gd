extends CharacterBody3D

@export var speed: float = 9.0
@export var gravity: float = 20.0
@export var bob_amount: float = 0.034
@export var bob_speed: float = 10.5

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var health: Health = $Health
@onready var loadout: Loadout = $Loadout
@onready var muzzle: OmniLight3D = $Head/WeaponPivot/MuzzleFlash
@onready var flash_mesh: MeshInstance3D = $Head/WeaponPivot/MuzzleMesh

var _head_base: Vector3 = Vector3.ZERO
var _bob_t: float = 0.0
var _kick: float = 0.0
var _shake: float = 0.0
var _flash_left: float = 0.0


func _ready() -> void:
	_head_base = head.position
	health.uses_armor = true
	health.died.connect(_on_died)
	health.damaged.connect(_on_damaged)
	if muzzle != null:
		muzzle.visible = false
		muzzle.light_energy = 0.0
	if flash_mesh != null:
		flash_mesh.visible = false
	var game := get_node_or_null("/root/Game")
	if game != null and game.has_method("on_player_ready"):
		game.on_player_ready(self)
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sens := _sensitivity()
		rotate_y(-event.relative.x * sens)
		head.rotate_x(-event.relative.y * sens)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-89.0), deg_to_rad(89.0))
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if get_tree().paused:
			return
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	if direction != Vector3.ZERO:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()
	_update_motion_fx(delta)


func _process(delta: float) -> void:
	if _flash_left > 0.0:
		_flash_left -= delta
		if _flash_left <= 0.0:
			if muzzle != null:
				muzzle.visible = false
				muzzle.light_energy = 0.0
			if flash_mesh != null:
				flash_mesh.visible = false


func take_damage(amount: int) -> void:
	health.take_damage(amount)


func add_shake(amount: float) -> void:
	_shake = minf(0.45, _shake + amount)


func weapon_fired(kick_amount: float) -> void:
	_kick = maxf(_kick, kick_amount)
	_flash_left = 0.05
	if muzzle != null:
		muzzle.visible = true
		muzzle.light_energy = 3.6
	if flash_mesh != null:
		flash_mesh.visible = true


func _on_damaged(_amount: int, _health_lost: int, _armor_lost: int) -> void:
	if health.current <= 0:
		return
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("play"):
		sfx.play(&"player_hurt")
	var game := get_node_or_null("/root/Game")
	if game != null and game.has_method("request_flash"):
		game.request_flash()
	_shake = minf(0.35, _shake + 0.08)


func _on_died() -> void:
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("play"):
		sfx.play(&"player_death")
	var game := get_node_or_null("/root/Game")
	if game != null and game.has_method("player_died"):
		game.player_died()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		get_tree().call_deferred("reload_current_scene")


func _sensitivity() -> float:
	var game := get_node_or_null("/root/Game")
	if game != null and "mouse_sensitivity" in game:
		return float(game.mouse_sensitivity)
	return 0.002


func _update_motion_fx(delta: float) -> void:
	var moving := Vector2(velocity.x, velocity.z).length() > 0.45 and is_on_floor()
	if moving:
		_bob_t += delta * bob_speed
	else:
		_bob_t = move_toward(_bob_t, 0.0, delta * 6.0)
	var bob_y := sin(_bob_t) * bob_amount if moving else 0.0
	var bob_x := cos(_bob_t * 0.5) * bob_amount * 0.35 if moving else 0.0
	_kick = move_toward(_kick, 0.0, delta * 8.0)
	_shake = move_toward(_shake, 0.0, delta * 6.0)
	var shake_off := Vector3(
		randf_range(-_shake, _shake),
		randf_range(-_shake, _shake) * 0.6,
		0.0
	)
	head.position = _head_base + Vector3(bob_x, bob_y, 0.0) + shake_off
	if camera != null:
		camera.rotation.x = -_kick
