extends Node3D

@export var shooting_raycast: RayCast3D
@export var muzzle_point: Marker3D

var bullet_scene = load("res://game_scene/weapons/bullet.tscn")

## detects inputs and triggers shots
func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		if event.button_index == MOUSE_BUTTON_LEFT:
			shoot_weapon()

## if we run more session, this is getting overhauled to be modular and use composition
func shoot_weapon():
	## IMPORTANT, whenever you activly call raycasts, always force a update
	shooting_raycast.force_raycast_update()
	
	var hit_collider := shooting_raycast.get_collider()
	var hit_position: Vector3
	
	## finds collision point, or creates one 100 units away if there is none
	if shooting_raycast.is_colliding():
		hit_position = shooting_raycast.get_collision_point()
	else:
		var forward_dir = -get_parent().global_transform.basis.z
		hit_position = global_position + forward_dir * 100
	
	## creates bullet inst
	var bullet_inst = bullet_scene.instantiate()
	
	bullet_inst.origin_pos = muzzle_point.global_position
	bullet_inst.target_pos = hit_position
	bullet_inst.hit_target = hit_collider
	
	get_tree().get_first_node_in_group("bullet_holder").add_child(bullet_inst)
