extends Area3D

var _velocity: Vector3 = Vector3.ZERO
var _damage: int = 12
var _life: float = 4.0


func launch(vel: Vector3, dmg: int) -> void:
	_velocity = vel
	_damage = dmg


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	monitoring = true
	monitorable = false
	collision_layer = 0
	collision_mask = 2


func _physics_process(delta: float) -> void:
	global_position += _velocity * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _on_body_entered(body: Node) -> void:
	if body.is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(_damage)
		queue_free()
