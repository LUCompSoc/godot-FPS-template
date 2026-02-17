class_name CustomHitBox
extends Area3D

@export var my_owner: Node

@export_category("Damage parameters")
@export_enum("player", "enemy", "none") var team := 0
@export var damage: float = 1


func _init() -> void:
	collision_layer = 2
	collision_mask = 3
