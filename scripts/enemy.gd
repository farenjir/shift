extends CharacterBody3D

@export var speed: float = 4.5
@export var contact_damage: int = 15
@export var contact_range: float = 1.8
@export var contact_cooldown: float = 0.6
@export var aggro_range: float = 18.0
@export var gravity: float = 20.0

@onready var health: Health = $Health

var _player: Node3D
var _can_attack: bool = true


func _ready() -> void:
	health.died.connect(_on_died)
	_player = get_tree().get_first_node_in_group("player") as Node3D


func _physics_process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return

	var to_player := _player.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	if distance > aggro_range:
		velocity.x = 0.0
		velocity.z = 0.0
		if not is_on_floor():
			velocity.y -= gravity * delta
		else:
			velocity.y = 0.0
		move_and_slide()
		return
	if distance > 0.08:
		var dir := to_player.normalized()
		velocity.x = dir.x * speed
		velocity.z = dir.z * speed
		look_at(global_position + Vector3(dir.x, 0.0, dir.z), Vector3.UP)
	else:
		velocity.x = 0.0
		velocity.z = 0.0

	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	move_and_slide()

	if distance <= contact_range:
		_try_attack()


func _try_attack() -> void:
	if not _can_attack:
		return
	if _player != null and _player.has_method("take_damage"):
		_can_attack = false
		_player.take_damage(contact_damage)
		get_tree().create_timer(contact_cooldown).timeout.connect(_enable_attack)


func _enable_attack() -> void:
	_can_attack = true


func take_damage(amount: int) -> void:
	health.take_damage(amount)


func _on_died() -> void:
	queue_free()
