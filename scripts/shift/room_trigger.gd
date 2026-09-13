extends Area3D

@export var room_id: StringName = &"d"


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	monitoring = true
	monitorable = false
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not body.is_in_group("player"):
		return
	var director := get_tree().get_first_node_in_group("shift_director")
	if director != null and director.has_method("enter_room"):
		director.enter_room(room_id)
