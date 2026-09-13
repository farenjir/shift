extends WeaponBase


func _ready() -> void:
	display_name = "PISTOL"
	ammo_type = &"bullets"
	ammo_per_shot = 1
	cooldown = 0.22
	damage = 14
	pellet_count = 1
	spread_degrees = 0.4
	pellet_range = 42.0
	fire_sfx = &"pistol_fire"
	kick = 0.01
