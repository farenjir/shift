extends EnemyBase

## Stain — red close chaser.


func _ready() -> void:
	style = Style.CHASE
	speed = 4.5
	contact_damage = 15
	contact_range = 1.8
	contact_cooldown = 0.6
	aggro_range = 14.0
	voice = &"stain"
	silhouette = Color(0.78, 0.16, 0.12)
	super._ready()
	if health != null:
		health.max_health = 70
		health.current = 70
		health.health_changed.emit(health.current, health.max_health)
