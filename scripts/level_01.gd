extends Node3D

## Leftover office junk still varies; gameplay props stay put.


func _ready() -> void:
	LiminalSkin.apply(self)
	_vary_props()
	_vary_lights()
	var baker := Node.new()
	baker.name = "NavBake"
	baker.set_script(load("res://scripts/world/nav_bake.gd"))
	add_child(baker)


func _vary_props() -> void:
	var props := get_node_or_null("Props")
	if props == null:
		return
	for child in props.get_children():
		if child.is_in_group("keep"):
			continue
		var show := randf() > 0.38
		child.visible = show
		if child is CSGShape3D:
			(child as CSGShape3D).use_collision = show


func _vary_lights() -> void:
	var lights := get_node_or_null("Lights")
	if lights == null:
		return
	for child in lights.get_children():
		if child is OmniLight3D:
			_roll_light(child as OmniLight3D)


func _roll_light(light: OmniLight3D) -> void:
	if light.get("killed") == true:
		return
	var base := float(light.get("base_energy"))
	if base <= 0.0:
		base = maxf(light.light_energy, 0.8)

	var roll := randf()
	if roll < 0.22:
		var dim := base * randf_range(0.7, 0.85)
		light.set("enabled_flicker", false)
		light.set("base_energy", dim)
		light.light_energy = dim
		light.set_process(false)
	elif roll < 0.62:
		light.set("enabled_flicker", true)
		light.set("base_energy", base)
		light.set_process(true)
	else:
		light.set("enabled_flicker", false)
		light.set("base_energy", base)
		light.light_energy = base
		light.set_process(false)
