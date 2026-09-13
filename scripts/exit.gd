extends Area3D

var _triggered: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if _triggered:
		return
	if not body.is_in_group("player"):
		return
	_triggered = true
	var game := get_node_or_null("/root/Game")
	if game != null and game.has_method("level_cleared"):
		game.level_cleared()
	else:
		get_tree().call_deferred("reload_current_scene")
