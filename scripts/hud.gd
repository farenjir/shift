extends Label


func _ready() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null or not player.has_node("Health"):
		text = "HP --"
		return
	var health: Health = player.get_node("Health")
	health.health_changed.connect(_on_health_changed)
	_on_health_changed(health.current, health.max_health)


func _on_health_changed(current: int, maximum: int) -> void:
	text = "HP %d / %d" % [current, maximum]
