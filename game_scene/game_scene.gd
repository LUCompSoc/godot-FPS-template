extends Node3D

@export var enemy_holder: Node

var enemy_scene = load("res://game_scene/enemies/enemy_oobi.tscn")


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("spawn"):
		var enemy_inst = enemy_scene.instantiate()
		
		enemy_inst.start_pos = Vector3(0,50,0)
		
		enemy_holder.add_child(enemy_inst)
