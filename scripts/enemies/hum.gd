extends EnemyBase


func _ready() -> void:
	style = Style.KITE
	speed = 3.2
	contact_damage = 8
	contact_range = 1.5
	contact_cooldown = 0.7
	aggro_range = 18.0
	preferred_range = 8.0
	projectile_damage = 12
	projectile_speed = 7.0
	projectile_cooldown = 1.45
	voice = &"hum"
	silhouette = Color(0.62, 0.72, 0.18)
	super._ready()
	if health != null:
		health.max_health = 50
		health.current = 50
		health.health_changed.emit(health.current, health.max_health)
