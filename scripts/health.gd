class_name Health
extends Node

signal health_changed(current: int, maximum: int)
signal armor_changed(current: int, maximum: int)
signal damaged(amount: int, health_lost: int, armor_lost: int)
signal healed(amount: int)
signal died

@export var max_health: int = 100
@export var max_armor: int = 100
@export var start_armor: int = 0
@export var uses_armor: bool = false
@export var armor_absorb: float = 0.6

var current: int = 0
var armor: int = 0


func _enter_tree() -> void:
	current = max_health
	armor = start_armor if uses_armor else 0


func _ready() -> void:
	health_changed.emit(current, max_health)
	if uses_armor:
		armor_changed.emit(armor, max_armor)


func take_damage(amount: int) -> void:
	if current <= 0 or amount <= 0:
		return
	var remaining := amount
	var armor_lost := 0
	if uses_armor and armor > 0:
		var want := int(round(float(remaining) * armor_absorb))
		armor_lost = mini(armor, maxi(want, 1) if remaining > 0 else 0)
		armor -= armor_lost
		remaining -= armor_lost
		armor_changed.emit(armor, max_armor)
	var health_lost := mini(current, remaining)
	current = maxi(0, current - remaining)
	health_changed.emit(current, max_health)
	damaged.emit(amount, health_lost, armor_lost)
	if current <= 0:
		died.emit()


func heal(amount: int) -> int:
	if current <= 0 or amount <= 0:
		return 0
	var before := current
	current = mini(max_health, current + amount)
	var gained := current - before
	if gained > 0:
		health_changed.emit(current, max_health)
		healed.emit(gained)
	return gained


func add_armor(amount: int) -> int:
	if not uses_armor or amount <= 0 or current <= 0:
		return 0
	var before := armor
	armor = mini(max_armor, armor + amount)
	var gained := armor - before
	if gained > 0:
		armor_changed.emit(armor, max_armor)
	return gained
