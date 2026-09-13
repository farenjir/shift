extends StaticBody3D

@export var max_health: int = 28
@export var radius: float = 3.5
@export var damage: int = 55

var _hp: int = 0
var _exploded: bool = false


func _ready() -> void:
	add_to_group("barrel")
	_hp = max_health
	collision_layer = 1
	collision_mask = 0


func take_damage(amount: int) -> void:
	if _exploded or amount <= 0:
		return
	_hp -= amount
	if _hp <= 0:
		explode()


func explode() -> void:
	if _exploded:
		return
	_exploded = true
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.play(&"barrel")
	var game := get_node_or_null("/root/Game")
	if game != null and game.has_method("request_shake"):
		game.request_shake(0.22)
	var origin := global_position + Vector3(0.0, 0.5, 0.0)
	var space := get_world_3d().direct_space_state
	var sphere := SphereShape3D.new()
	sphere.radius = radius
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = sphere
	params.transform = Transform3D(Basis(), origin)
	params.collision_mask = 1 | 2 | 4
	params.collide_with_areas = false
	params.collide_with_bodies = true
	var hits := space.intersect_shape(params, 32)
	var seen: Dictionary = {}
	for hit in hits:
		var collider: Object = hit.get("collider")
		if collider == null or collider == self or seen.has(collider):
			continue
		seen[collider] = true
		if collider.has_method("take_damage"):
			var other_pos: Vector3 = (collider as Node3D).global_position if collider is Node3D else origin
			var dist := origin.distance_to(other_pos)
			var falloff := 1.0 - clampf(dist / radius, 0.0, 1.0)
			var dmg := maxi(8, int(round(float(damage) * (0.35 + 0.65 * falloff))))
			collider.take_damage(dmg)
	FxUtil.spawn_floor_decal(self, global_position, 2.2, Color(0.12, 0.06, 0.03, 0.9))
	visible = false
	collision_layer = 0
	queue_free()
