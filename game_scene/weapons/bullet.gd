extends Node3D

var speed_multiplier = 100

var origin_pos: Vector3
var target_pos: Vector3
var hit_target


func _ready() -> void:
	global_position = origin_pos
	look_at(target_pos)


func _process(delta: float) -> void:
	global_position = global_position.move_toward(target_pos, delta * speed_multiplier)
	
	if global_position.distance_to(target_pos) < 1:
		await get_tree().create_timer(1).timeout
		queue_free()
