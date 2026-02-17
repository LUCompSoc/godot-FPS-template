extends Node3D

@export var speed = 100

var origin_pos: Vector3
var target_pos: Vector3
var hit_target


func _ready() -> void:
	## moves the bullet to the gun
	global_position = origin_pos
	look_at(target_pos)


func _process(delta: float) -> void:
	## bullet moving towards pre-determined target
	global_position = global_position.move_toward(target_pos, delta * speed)
	
	## manual override for hurtbox, directly dealing damage
	if global_position.distance_to(target_pos) < 0.2:
		if hit_target and hit_target is CustomHurtBox:
			hit_target.deal_damage(10)
		
		queue_free()
