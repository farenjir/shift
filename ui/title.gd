extends Control


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var game := get_node_or_null("/root/Game")
	if game != null:
		game.run_active = false
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("stop_beds"):
		sfx.stop_beds()
	_style_button($Center/Box/Start)
	_style_button($Center/Box/Quit)


func _style_button(button: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.78, 0.7, 0.32)
	sb.set_border_width_all(2)
	sb.border_color = Color(0.32, 0.26, 0.1)
	button.add_theme_stylebox_override("normal", sb)
	var hover := sb.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.9, 0.82, 0.4)
	button.add_theme_stylebox_override("hover", hover)


func _on_start() -> void:
	var game := get_node_or_null("/root/Game")
	if game != null and game.has_method("start_run"):
		game.start_run()
	else:
		get_tree().change_scene_to_file("res://scenes/level_01.tscn")


func _on_quit() -> void:
	get_tree().quit()
