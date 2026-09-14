extends Node

signal beat_fired(index: int)

var beat: int = 0
var violence: int = 0
var _c_dead: int = 0


func _ready() -> void:
	add_to_group("shift_director")
	process_mode = Node.PROCESS_MODE_PAUSABLE


func notify_close_shotgun() -> void:
	violence += 1


func notify_kill(enemy: Node = null) -> void:
	violence += 2
	if enemy != null and is_instance_valid(enemy):
		if enemy.is_in_group("room_c"):
			_c_dead += 1
			if _c_dead >= 2:
				fire_beat(1)
		if enemy.is_in_group("room_e"):
			fire_beat(2)


func enter_room(room_id: StringName) -> void:
	if room_id == &"d" or room_id == &"c":
		if room_id == &"d":
			fire_beat(1)
	elif room_id == &"e":
		fire_beat(2)


func fire_beat(index: int) -> void:
	if index <= beat:
		return
	if index >= 1 and beat < 1:
		_do_beat_1()
		beat = 1
		beat_fired.emit(1)
		var game := get_node_or_null("/root/Game")
		if game != null:
			game.on_shift(1)
	if index >= 2 and beat < 2:
		_do_beat_2()
		beat = 2
		beat_fired.emit(2)
		var game2 := get_node_or_null("/root/Game")
		if game2 != null:
			game2.on_shift(2)


func _do_beat_1() -> void:
	_kill_named_lights(["LightA", "LightB", "LightL", "LightC"])
	_stain_remaining_lights(Color(0.42, 0.55, 0.2))
	_shift_environment(1)
	_remove_group("shift_beat1")
	_spawn_from_marker("HumShift1", "res://scenes/hum.tscn")
	_dim_fixtures(["FixA", "FixB", "FixL", "FixC"])
	_rebake_nav()


func _do_beat_2() -> void:
	_kill_named_lights(["LightE1", "LightE2"])
	_shift_environment(2)
	_remove_group("shift_beat2")
	_stain_ceiling()
	if get_tree().get_first_node_in_group("locker") == null:
		_spawn_from_marker("LockerShift2", "res://scenes/locker.tscn", [&"locker", &"room_e"])
	_dim_fixtures(["FixE1", "FixE2"])
	_rebake_nav()


func _kill_named_lights(names: Array) -> void:
	var lights := get_parent().get_node_or_null("Lights")
	if lights == null:
		return
	for n in names:
		var light := lights.get_node_or_null(String(n))
		if light != null and light.has_method("kill_light"):
			light.kill_light()
		elif light is OmniLight3D:
			var omni := light as OmniLight3D
			omni.light_energy = maxf(omni.light_energy * 0.45, 0.55)


func _stain_remaining_lights(color: Color) -> void:
	var lights := get_parent().get_node_or_null("Lights")
	if lights == null:
		return
	for child in lights.get_children():
		if child is OmniLight3D:
			var omni := child as OmniLight3D
			if String(child.name) in ["LightF", "LightD", "LightE3"]:
				continue
			omni.light_color = color.lerp(omni.light_color, 0.35)


func _dim_fixtures(names: Array) -> void:
	var fixtures := get_parent().get_node_or_null("Fixtures")
	if fixtures == null:
		return
	for n in names:
		var node := fixtures.get_node_or_null(String(n))
		if node is CSGShape3D:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.18, 0.16, 0.1)
			mat.emission_enabled = false
			(node as CSGShape3D).material = mat


func _shift_environment(step: int) -> void:
	var we := get_parent().get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we == null or we.environment == null:
		return
	var env := we.environment
	if step == 1:
		env.background_color = Color(0.32, 0.34, 0.16)
		env.ambient_light_color = Color(0.52, 0.5, 0.26)
		env.ambient_light_energy = 0.5
		env.fog_light_color = Color(0.48, 0.46, 0.22)
		env.fog_density = 0.028
	else:
		env.background_color = Color(0.22, 0.2, 0.12)
		env.ambient_light_color = Color(0.42, 0.38, 0.2)
		env.ambient_light_energy = 0.48
		env.fog_light_color = Color(0.34, 0.3, 0.16)
		env.fog_density = 0.034


func _stain_ceiling() -> void:
	var e := get_parent().get_node_or_null("RoomE/ECeiling")
	if e is CSGShape3D:
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.22, 0.18, 0.1)
		mat.roughness = 0.92
		(e as CSGShape3D).material = mat


func _remove_group(group_name: String) -> void:
	for node in get_tree().get_nodes_in_group(group_name):
		if node is CSGShape3D:
			(node as CSGShape3D).use_collision = false
		node.visible = false
		node.queue_free()


func _spawn_from_marker(marker_name: String, scene_path: String, extra_groups: Array = []) -> void:
	var marker := get_parent().get_node_or_null(marker_name)
	if marker == null:
		return
	var packed := load(scene_path) as PackedScene
	if packed == null:
		return
	var inst: Node3D = packed.instantiate()
	for g in extra_groups:
		inst.add_to_group(String(g))
	get_parent().add_child(inst)
	inst.global_position = (marker as Node3D).global_position


func _rebake_nav() -> void:
	var baker := get_tree().get_first_node_in_group("nav_bake")
	if baker != null and baker.has_method("rebake"):
		baker.rebake()
