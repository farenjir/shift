extends WeaponBase


func _ready() -> void:
	display_name = "SHOTGUN"
	ammo_type = &"shells"
	ammo_per_shot = 1
	cooldown = 0.7
	damage = 12
	pellet_count = 8
	spread_degrees = 6.0
	pellet_range = 20.0
	fire_sfx = &"shotgun_fire"
	kick = 0.028
	close_range = 4.2
