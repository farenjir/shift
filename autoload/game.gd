extends Node

signal banner_text(text: String)
signal damage_flashed
signal shift_step(step: int)
signal stats_changed

const TITLE_PATH := "res://ui/title.tscn"
const SLICE_PATH := "res://scenes/level_01.tscn"
const SECRETS_TOTAL := 2

var mouse_sensitivity: float = 0.002
var run_time: float = 0.0
var kills: int = 0
var shifts: int = 0
var secrets: int = 0
var run_active: bool = false
var level_path: String = SLICE_PATH

var _paused: bool = false
var _end_open: bool = false
var _layer: CanvasLayer
var _pause_root: Control
var _death_root: Control
var _clear_root: Control
var _sens_label: Label
var _death_stats: Label
var _clear_stats: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_shell()


func _process(delta: float) -> void:
	if run_active and not get_tree().paused:
		run_time += delta


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if _is_title():
		return
	if _end_open:
		return
	toggle_pause()
	get_viewport().set_input_as_handled()


func on_player_ready(_player: Node) -> void:
	var scene := get_tree().current_scene
	if scene != null and scene.scene_file_path != "" and scene.scene_file_path != TITLE_PATH:
		level_path = scene.scene_file_path
	if not run_active:
		reset_stats()
		run_active = true
	_paused = false
	_end_open = false
	get_tree().paused = false
	_hide_menus()
	_capture_mouse()
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("start_level_beds"):
		sfx.start_level_beds()


func reset_stats() -> void:
	run_time = 0.0
	kills = 0
	shifts = 0
	secrets = 0
	stats_changed.emit()


func start_run() -> void:
	level_path = SLICE_PATH
	reset_stats()
	run_active = true
	_paused = false
	_end_open = false
	get_tree().paused = false
	_hide_menus()
	_capture_mouse()
	get_tree().change_scene_to_file(SLICE_PATH)


func restart_run() -> void:
	reset_stats()
	run_active = true
	_paused = false
	_end_open = false
	get_tree().paused = false
	_hide_menus()
	_capture_mouse()
	get_tree().change_scene_to_file(level_path)


func quit_to_title() -> void:
	run_active = false
	_paused = false
	_end_open = false
	get_tree().paused = false
	_hide_menus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("stop_beds"):
		sfx.stop_beds()
	get_tree().change_scene_to_file(TITLE_PATH)


func toggle_pause() -> void:
	if _end_open or _is_title():
		return
	if _paused:
		resume()
	else:
		pause()


func pause() -> void:
	_paused = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_set_menu_open(_pause_root, true)
	_refresh_sens()


func resume() -> void:
	_paused = false
	get_tree().paused = false
	_set_menu_open(_pause_root, false)
	_capture_mouse()


func player_died() -> void:
	if _end_open:
		return
	run_active = false
	_end_open = true
	_paused = false
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_set_menu_open(_pause_root, false)
	_set_menu_open(_death_root, true)
	_death_stats.text = "TIME  %s\nKILLS  %d" % [_fmt_time(run_time), kills]


func level_cleared() -> void:
	if _end_open:
		return
	run_active = false
	_end_open = true
	_paused = false
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_set_menu_open(_pause_root, false)
	_set_menu_open(_clear_root, true)
	_clear_stats.text = "TIME  %s\nKILLS  %d\nSHIFTS  %d\nSECRETS  %d / %d" % [
		_fmt_time(run_time), kills, shifts, secrets, SECRETS_TOTAL
	]


func on_enemy_killed(enemy: Node = null) -> void:
	kills += 1
	stats_changed.emit()
	var director := get_tree().get_first_node_in_group("shift_director")
	if director != null and director.has_method("notify_kill"):
		director.notify_kill(enemy)


func found_secret() -> void:
	secrets = mini(SECRETS_TOTAL, secrets + 1)
	stats_changed.emit()


func on_shift(step: int) -> void:
	shifts = maxi(shifts, step)
	stats_changed.emit()
	shift_step.emit(step)
	show_banner("SHIFT")
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("add_shake"):
		player.add_shake(0.18 if step == 1 else 0.28)
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null and sfx.has_method("on_shift"):
		sfx.on_shift(step)


func show_banner(text: String) -> void:
	banner_text.emit(text)


func request_flash() -> void:
	damage_flashed.emit()


func request_shake(amount: float) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("add_shake"):
		player.add_shake(amount)


func _is_title() -> bool:
	var scene := get_tree().current_scene
	return scene != null and scene.scene_file_path == TITLE_PATH


func _fmt_time(seconds: float) -> String:
	var t := int(seconds)
	return "%d:%02d" % [int(t / 60.0), t % 60]


func _hide_menus() -> void:
	_set_menu_open(_pause_root, false)
	_set_menu_open(_death_root, false)
	_set_menu_open(_clear_root, false)


func _set_menu_open(root: Control, open: bool) -> void:
	if root == null:
		return
	root.visible = open
	root.mouse_filter = Control.MOUSE_FILTER_STOP if open else Control.MOUSE_FILTER_IGNORE
	for child in root.get_children():
		if child is Control:
			(child as Control).mouse_filter = Control.MOUSE_FILTER_STOP if open else Control.MOUSE_FILTER_IGNORE


func _capture_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	call_deferred("_capture_mouse_now")


func _capture_mouse_now() -> void:
	if _paused or _end_open or _is_title():
		return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _refresh_sens() -> void:
	_sens_label.text = "MOUSE  %.0f%%" % ((mouse_sensitivity / 0.002) * 100.0)


func _nudge_sens(dir: int) -> void:
	mouse_sensitivity = clampf(mouse_sensitivity + 0.00025 * dir, 0.0008, 0.005)
	_refresh_sens()


func _build_shell() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 80
	_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_layer)

	_pause_root = _make_dim("PAUSE")
	var resume_btn := _btn("RESUME", resume)
	var sens_row := HBoxContainer.new()
	sens_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var minus := _btn("-", func() -> void: _nudge_sens(-1))
	minus.custom_minimum_size = Vector2(64, 48)
	_sens_label = Label.new()
	_sens_label.custom_minimum_size = Vector2(220, 48)
	_sens_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sens_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_style_label(_sens_label, 28)
	var plus := _btn("+", func() -> void: _nudge_sens(1))
	plus.custom_minimum_size = Vector2(64, 48)
	sens_row.add_child(minus)
	sens_row.add_child(_sens_label)
	sens_row.add_child(plus)
	var quit_pause := _btn("QUIT TO TITLE", quit_to_title)
	_pause_root.get_node("Center/Box").add_child(resume_btn)
	_pause_root.get_node("Center/Box").add_child(sens_row)
	_pause_root.get_node("Center/Box").add_child(quit_pause)
	_layer.add_child(_pause_root)

	_death_root = _make_dim("YOU DIED")
	_death_stats = Label.new()
	_style_label(_death_stats, 28)
	_death_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_death_root.get_node("Center/Box").add_child(_death_stats)
	_death_root.get_node("Center/Box").add_child(_btn("RESTART", restart_run))
	_death_root.get_node("Center/Box").add_child(_btn("TITLE", quit_to_title))
	_layer.add_child(_death_root)

	_clear_root = _make_dim("CLEAR")
	_clear_stats = Label.new()
	_style_label(_clear_stats, 28)
	_clear_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_clear_root.get_node("Center/Box").add_child(_clear_stats)
	_clear_root.get_node("Center/Box").add_child(_btn("RESTART", restart_run))
	_clear_root.get_node("Center/Box").add_child(_btn("TITLE", quit_to_title))
	_layer.add_child(_clear_root)
	_hide_menus()


func _make_dim(title: String) -> Control:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dim.color = Color(0.05, 0.045, 0.02, 0.78)
	root.add_child(dim)
	var center := CenterContainer.new()
	center.name = "Center"
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(center)
	var box := VBoxContainer.new()
	box.name = "Box"
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	center.add_child(box)
	var label := Label.new()
	label.text = title
	_style_label(label, 56)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	return root


func _style_label(label: Label, size: int) -> void:
	label.add_theme_color_override("font_color", Color(0.86, 0.78, 0.36))
	label.add_theme_font_size_override("font_size", size)


func _btn(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(280, 52)
	b.process_mode = Node.PROCESS_MODE_ALWAYS
	b.add_theme_font_size_override("font_size", 24)
	b.add_theme_color_override("font_color", Color(0.18, 0.15, 0.06))
	b.add_theme_color_override("font_hover_color", Color(0.08, 0.07, 0.03))
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.78, 0.7, 0.32)
	sb.border_color = Color(0.35, 0.28, 0.1)
	sb.set_border_width_all(2)
	b.add_theme_stylebox_override("normal", sb)
	var sb_h := sb.duplicate() as StyleBoxFlat
	sb_h.bg_color = Color(0.9, 0.82, 0.4)
	b.add_theme_stylebox_override("hover", sb_h)
	b.pressed.connect(cb)
	return b
