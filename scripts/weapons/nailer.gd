extends WeaponBase


func _ready() -> void:
	display_name = "NAILER"
	ammo_type = &"nails"
	ammo_per_shot = 1
	cooldown = 0.09
	damage = 8
	pellet_count = 1
	spread_degrees = 1.1
	pellet_range = 28.0
	fire_sfx = &"nailer_fire"
	kick = 0.006
