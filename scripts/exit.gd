extends Area3D

@export var clear_label: Label

var _triggered: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if _triggered:
		return
	if not body.is_in_group("player"):
		return
	_triggered = true
	if clear_label != null:
		clear_label.visible = true
	await get_tree().create_timer(2.0).timeout
	get_tree().call_deferred("reload_current_scene")
