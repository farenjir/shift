extends Control

const STAIN := Color(0.86, 0.76, 0.32)
const DIM := Color(0.38, 0.34, 0.18)
const DIRT := Color(0.42, 0.36, 0.14, 0.82)

@onready var ar_value: Label = $Bottom/Stats/ArmorBox/ARValue
@onready var hp_value: Label = $Bottom/Stats/HealthBox/HPValue
@onready var am_value: Label = $Bottom/Stats/AmmoBox/AMValue
@onready var weapon_name: Label = $Bottom/WeaponName
@onready var slot_pistol: Label = $Bottom/Slots/Slot1
@onready var slot_shotgun: Label = $Bottom/Slots/Slot2
@onready var slot_nailer: Label = $Bottom/Slots/Slot3
@onready var banner: Label = $Banner
@onready var flash: ColorRect = $Flash
@onready var vignette: ColorRect = $Vignette
@onready var cross_pistol: Control = $Crosshair/Pistol
@onready var cross_shotgun: Control = $Crosshair/Shotgun
@onready var cross_nailer: Control = $Crosshair/Nailer

var _banner_left: float = 0.0
var _flash_a: float = 0.0
var _vignette_step: int = 0


func _ready() -> void:
	_ignore_mouse(self)
	banner.visible = false
	flash.modulate.a = 0.0
	_apply_vignette()
	var game := get_node_or_null("/root/Game")
	if game != null:
		if game.has_signal("banner_text"):
			game.banner_text.connect(_on_banner)
		if game.has_signal("damage_flashed"):
			game.damage_flashed.connect(_on_flash)
		if game.has_signal("shift_step"):
			game.shift_step.connect(_on_shift)
	call_deferred("_bind_player")


func _process(delta: float) -> void:
	if _banner_left > 0.0:
		_banner_left -= delta
		if _banner_left <= 0.0:
			banner.visible = false
	if _flash_a > 0.0:
		_flash_a = move_toward(_flash_a, 0.0, delta * 2.4)
		flash.modulate.a = _flash_a


func _bind_player() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player == null:
		return
	if player.has_node("Health"):
		var health: Health = player.get_node("Health")
		health.health_changed.connect(_on_health)
		if health.has_signal("armor_changed"):
			health.armor_changed.connect(_on_armor)
		_on_health(health.current, health.max_health)
		if health.uses_armor:
			_on_armor(health.armor, health.max_armor)
		else:
			_on_armor(0, 100)
	if player.has_node("Loadout"):
		var loadout: Loadout = player.get_node("Loadout")
		loadout.ammo_changed.connect(_on_ammo)
		loadout.weapon_changed.connect(_on_weapon)
		loadout.weapon_unlocked.connect(func(_i: int) -> void: _refresh_slots(loadout))
		_on_weapon(loadout.slot, loadout.get_active())
		_refresh_slots(loadout)


func _on_health(current: int, _maximum: int) -> void:
	hp_value.text = str(current)


func _on_armor(current: int, _maximum: int) -> void:
	ar_value.text = str(current)


func _on_ammo(_ammo_type: StringName, _current: int) -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_node("Loadout"):
		am_value.text = str((player.get_node("Loadout") as Loadout).current_ammo())


func _on_weapon(slot: int, weapon: WeaponBase) -> void:
	if weapon != null:
		weapon_name.text = weapon.display_name
		am_value.text = str((get_tree().get_first_node_in_group("player").get_node("Loadout") as Loadout).ammo_of(weapon.ammo_type))
	else:
		weapon_name.text = "—"
	cross_pistol.visible = slot == 0
	cross_shotgun.visible = slot == 1
	cross_nailer.visible = slot == 2
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_node("Loadout"):
		_refresh_slots(player.get_node("Loadout"))


func _refresh_slots(loadout: Loadout) -> void:
	_paint_slot(slot_pistol, "1 PSTL", 0, loadout)
	_paint_slot(slot_shotgun, "2 SHTG", 1, loadout)
	_paint_slot(slot_nailer, "3 NAIL", 2, loadout)


func _paint_slot(label: Label, text: String, index: int, loadout: Loadout) -> void:
	label.text = text
	if not loadout.is_unlocked(index):
		label.add_theme_color_override("font_color", DIM)
	elif loadout.slot == index:
		label.add_theme_color_override("font_color", Color(0.98, 0.92, 0.5))
	else:
		label.add_theme_color_override("font_color", STAIN)


func _on_banner(text: String) -> void:
	banner.text = text
	banner.visible = true
	_banner_left = 1.35


func _on_flash() -> void:
	_flash_a = 0.42
	flash.modulate.a = _flash_a


func _on_shift(step: int) -> void:
	_vignette_step = maxi(_vignette_step, step)
	_apply_vignette()


func _apply_vignette() -> void:
	var a := 0.08 + float(_vignette_step) * 0.16
	vignette.color = Color(0.12, 0.1, 0.04, a)


func _ignore_mouse(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)
