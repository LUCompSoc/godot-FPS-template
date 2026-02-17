extends CharacterBody3D

@export var cam: Camera3D

@export_category("Params")
@export var target_ground_speed: float = 30
@export var target_air_speed: float = 10
@export var grounded_friction: float = 18

@onready var grounded_accel: float = target_ground_speed * 0.4
@onready var aerial_accel: float = target_ground_speed * 0.3


func _physics_process(delta: float) -> void:
	handle_hori_movement(delta)
	handle_gravity(delta)
	handle_jump()
	
	move_and_slide()


func handle_hori_movement(delta):
	var input_dir := Input.get_vector("strafe_left", "strafe_right", "move_forwards", "move_backwards")
	var input_vec := convert_to_cam_rel_vec2(input_dir).normalized()
	
	if is_on_floor():
		## grounded movement
		velocity = lerp(velocity, Vector3.ZERO, delta * grounded_friction)
		velocity += input_vec * grounded_accel * (delta * 10)
	else:
		## aerial movement
		var hori_vel := Vector3(velocity.x, 0, velocity.z)
		var accel = aerial_accel * delta * 10.0
		var speed := hori_vel.length()
		
		## air strafing, splits parralel and perpendicular force
		var vel_dir := hori_vel.normalized()
		var dot := vel_dir.dot(input_vec)
		var parallel := vel_dir * dot
		var perpendicular := input_vec - parallel
		
		## applies forward / backward vel
		if speed < target_air_speed or dot < 0:
			velocity += parallel * accel
		
		## applies strafing / left right vel
		velocity += perpendicular * accel


func handle_jump():
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = 11


func handle_gravity(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta


func convert_to_cam_rel_vec2(vector: Vector2) -> Vector3:
	## converts vec2 to vec3 relative to cam
	return cam.head.transform.basis * Vector3(vector.x, 0, vector.y)


func _on_health_component_no_health(health: Variant) -> void:
	get_tree().quit()
