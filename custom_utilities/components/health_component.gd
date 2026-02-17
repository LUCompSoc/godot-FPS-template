extends Node
class_name HealthComponent

@export_category("Parameters")
@export var MAX_HEALTH:= 10.0
@export var CAN_OVERHEAL:= false

var health: float

signal no_health(health)
signal reset_health
signal health_change(old_health, new_health)


func _ready() -> void:
	reset_hp()


func reset_hp():
	reset_health.emit()
	emit_signal("health_change", health, MAX_HEALTH)
	health = MAX_HEALTH


func take_damage(damage: float, hit_data: Dictionary = {}) -> float:
	var overkill: float
	emit_signal("health_change", health, health - damage)
	health -= damage
	
	if health <= 0:
		overkill = -health
		health = 0
		
		emit_signal("no_health", health)
	
	return overkill


func heal(heal_amount: float) -> float:
	var overheal: float
	emit_signal("health_change", health, health + heal_amount)
	health += heal_amount
	
	if health > MAX_HEALTH:
		overheal = health - MAX_HEALTH
		
		if !CAN_OVERHEAL:
			health = MAX_HEALTH
	
	return overheal
