class_name Health
extends Node

signal health_changed(current: int, maximum: int)
signal died(entity_id: int)

@export var max_health: int = 100
@export var entity_id: int = 0

var current_health: int = 0
var _is_dead: bool = false


func _ready() -> void:
	current_health = max(max_health, 1)
	_is_dead = false
	health_changed.emit(current_health, max_health)


func is_dead() -> bool:
	return _is_dead


func apply_damage(amount: int) -> int:
	if amount <= 0 or _is_dead:
		return 0
	var previous: int = current_health
	current_health = max(current_health - amount, 0)
	var applied: int = previous - current_health
	if applied > 0:
		health_changed.emit(current_health, max_health)
	if current_health == 0 and not _is_dead:
		_is_dead = true
		died.emit(entity_id)
	return applied


func heal(amount: int) -> int:
	if amount <= 0 or _is_dead:
		return 0
	var previous: int = current_health
	current_health = min(current_health + amount, max_health)
	var restored: int = current_health - previous
	if restored > 0:
		health_changed.emit(current_health, max_health)
	return restored


func reset_health() -> void:
	max_health = max(max_health, 1)
	current_health = max_health
	_is_dead = false
	health_changed.emit(current_health, max_health)
