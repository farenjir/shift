class_name FxUtil
extends RefCounted

const BLOOD := Color(0.18, 0.04, 0.05, 0.92)
const HIT := Color(0.12, 0.1, 0.08, 0.85)


static func spawn_floor_decal(host: Node, world_pos: Vector3, size: float, color: Color) -> void:
	if host == null or not host.is_inside_tree():
		return
	var parent := host.get_tree().current_scene
	if parent == null:
		parent = host.get_parent()
	if parent == null:
		return
	var mesh_i := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(size, size)
	mesh_i.mesh = quad
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh_i.material_override = mat
	mesh_i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh_i)
	mesh_i.global_position = Vector3(world_pos.x, 0.03, world_pos.z)
	mesh_i.rotation.x = -PI * 0.5
	mesh_i.rotate_y(randf() * TAU)


static func spawn_hit_decal(host: Node, world_pos: Vector3, normal: Vector3) -> void:
	if host == null or not host.is_inside_tree():
		return
	var parent := host.get_tree().current_scene
	if parent == null:
		return
	var mesh_i := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(0.16, 0.16)
	mesh_i.mesh = quad
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = HIT
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh_i.material_override = mat
	mesh_i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mesh_i)
	var n := normal.normalized()
	if n.length() < 0.1:
		n = Vector3.UP
	mesh_i.global_position = world_pos + n * 0.02
	mesh_i.look_at(world_pos + n, Vector3.UP if absf(n.dot(Vector3.UP)) < 0.95 else Vector3.FORWARD)


static func spawn_blood(host: Node, world_pos: Vector3) -> void:
	spawn_floor_decal(host, world_pos, randf_range(0.7, 1.15), BLOOD)
