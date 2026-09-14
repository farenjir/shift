class_name Loadout
extends Node

signal ammo_changed(ammo_type: StringName, current: int)
signal weapon_changed(slot: int, weapon: WeaponBase)
signal weapon_unlocked(slot: int)

const SLOT_COUNT := 3

@export var start_bullets: int = 40
@export var start_shells: int = 0
@export var start_nails: int = 0

var reserves: Dictionary = {}
var caps: Dictionary = {
	&"bullets": 200,
	&"shells": 50,
	&"nails": 200,
}
var unlocked: Array[bool] = [true, false, false]
var slot: int = 0
var weapons: Array[WeaponBase] = []


func _ready() -> void:
	reserves = {
		&"bullets": start_bullets,
		&"shells": start_shells,
		&"nails": start_nails,
	}
	weapons.clear()
	for child in get_children():
		if child is WeaponBase:
			var weapon := child as WeaponBase
			weapon.loadout = self
			weapons.append(weapon)
	while weapons.size() < SLOT_COUNT:
		weapons.append(null)
	_apply_view()
	weapon_changed.emit(slot, get_active())
	for ammo_type: StringName in reserves:
		ammo_changed.emit(ammo_type, int(reserves[ammo_type]))


func _input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if event.is_echo():
		return
	if event.is_action_pressed("weapon_1"):
		select_slot(0)
	elif event.is_action_pressed("weapon_2"):
		select_slot(1)
	elif event.is_action_pressed("weapon_3"):
		select_slot(2)
	elif event.is_action_pressed("next_weapon"):
		cycle(1)
	elif event.is_action_pressed("prev_weapon"):
		cycle(-1)


func _physics_process(_delta: float) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	if get_tree().paused:
		return
	if not Input.is_action_pressed("shoot"):
		return
	var weapon := get_active()
	if weapon != null:
		weapon.try_fire()


func get_active() -> WeaponBase:
	if slot < 0 or slot >= weapons.size():
		return null
	return weapons[slot]


func is_unlocked(index: int) -> bool:
	return index >= 0 and index < unlocked.size() and unlocked[index]


func select_slot(index: int) -> void:
	if not is_unlocked(index):
		return
	if index == slot:
		return
	slot = index
	_apply_view()
	weapon_changed.emit(slot, get_active())


func cycle(step: int) -> void:
	if step == 0:
		return
	var next := slot
	for _i in SLOT_COUNT:
		next = posmod(next + step, SLOT_COUNT)
		if is_unlocked(next):
			select_slot(next)
			return


func unlock(index: int, switch_to: bool = true) -> void:
	if index < 0 or index >= SLOT_COUNT:
		return
	unlocked[index] = true
	weapon_unlocked.emit(index)
	if switch_to:
		select_slot(index)
	else:
		_apply_view()


func has_ammo(ammo_type: StringName, amount: int) -> bool:
	return int(reserves.get(ammo_type, 0)) >= amount


func consume_ammo(ammo_type: StringName, amount: int) -> bool:
	if not has_ammo(ammo_type, amount):
		return false
	reserves[ammo_type] = int(reserves[ammo_type]) - amount
	ammo_changed.emit(ammo_type, int(reserves[ammo_type]))
	return true


func add_ammo(ammo_type: StringName, amount: int) -> int:
	var cap := int(caps.get(ammo_type, 200))
	var cur := int(reserves.get(ammo_type, 0))
	var added := mini(cap - cur, maxi(amount, 0))
	if added <= 0:
		return 0
	reserves[ammo_type] = cur + added
	ammo_changed.emit(ammo_type, int(reserves[ammo_type]))
	return added


func ammo_of(ammo_type: StringName) -> int:
	return int(reserves.get(ammo_type, 0))


func current_ammo() -> int:
	var weapon := get_active()
	if weapon == null:
		return 0
	return ammo_of(weapon.ammo_type)


func _apply_view() -> void:
	var player := get_parent()
	if player == null or not player.has_node("Head/WeaponPivot"):
		return
	var pivot: Node = player.get_node("Head/WeaponPivot")
	var names := ["ViewPistol", "ViewShotgun", "ViewNailer"]
	for i in names.size():
		var node := pivot.get_node_or_null(names[i])
		if node != null:
			node.visible = is_unlocked(i) and i == slot
