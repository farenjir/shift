extends EnemyBase


func _ready() -> void:
	style = Style.TANK
	speed = 2.6
	contact_damage = 28
	contact_range = 2.0
	contact_cooldown = 0.85
	aggro_range = 20.0
	voice = &"locker"
	silhouette = Color(0.28, 0.16, 0.08)
	super._ready()
	if health != null:
		health.max_health = 140
		health.current = 140
		health.health_changed.emit(health.current, health.max_health)
