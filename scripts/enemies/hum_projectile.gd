extends Area3D

const HIT_MASK := 1 | 2

var _velocity: Vector3 = Vector3.ZERO
var _damage: int = 12
var _life: float = 4.0
var _spent: bool = false


func launch(vel: Vector3, dmg: int) -> void:
	_velocity = vel
	_damage = dmg


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	monitoring = true
	monitorable = false
	collision_layer = 0
	collision_mask = HIT_MASK


func _physics_process(delta: float) -> void:
	var next := global_position + _velocity * delta
	if _blocked(global_position, next):
		return
	global_position = next
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _blocked(from: Vector3, to: Vector3) -> bool:
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = HIT_MASK
	query.collide_with_areas = false
	query.collide_with_bodies = true
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return false
	_hit_collider(hit.collider)
	return true


func _on_body_entered(body: Node) -> void:
	_hit_collider(body)


func _hit_collider(body: Object) -> void:
	if _spent:
		return
	_spent = true
	if body != null and body is Node and (body as Node).is_in_group("player") and body.has_method("take_damage"):
		body.take_damage(_damage)
	queue_free()
