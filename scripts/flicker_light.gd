extends OmniLight3D

@export var base_energy: float = 1.6
@export var enabled_flicker: bool = true

var killed: bool = false


func _ready() -> void:
	if base_energy <= 0.0:
		base_energy = light_energy
	if not enabled_flicker:
		set_process(false)


func _process(_delta: float) -> void:
	if killed or not enabled_flicker:
		return
	if randf() < 0.012:
		light_energy = base_energy * randf_range(0.08, 0.4)
	else:
		light_energy = base_energy * randf_range(0.88, 1.04)


func kill_light() -> void:
	killed = true
	enabled_flicker = false
	light_energy = 0.03
	set_process(false)
