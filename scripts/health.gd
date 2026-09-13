class_name Health
extends Node

signal health_changed(current: int, maximum: int)
signal died

@export var max_health: int = 100

var current: int = 0


func _enter_tree() -> void:
	current = max_health


func _ready() -> void:
	health_changed.emit(current, max_health)


func take_damage(amount: int) -> void:
	if current <= 0:
		return
	current = maxi(0, current - amount)
	health_changed.emit(current, max_health)
	if current <= 0:
		died.emit()
