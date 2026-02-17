extends Camera3D

@export var head_anchor: Marker3D
@export var head: Node3D

@export_category("Params")
@export var mouse_sens: float = 0.001


func _physics_process(delta: float) -> void:
	## interpolates the head position to prevent jittering due to roundings
	head.global_transform = head_anchor.get_global_transform_interpolated()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		calculate_cam_rotation(event)

## calculates the needed change in camera rotation from mouse movement
func calculate_cam_rotation(event: InputEvent):
	var cam_frame_change = Vector2.ZERO
	var viewport_trans = get_viewport().get_final_transform()
	
	cam_frame_change.x = -event.relative.x * viewport_trans.x.x * mouse_sens
	cam_frame_change.y = -event.relative.y * viewport_trans.y.y * mouse_sens
	
	rotate_camera(cam_frame_change)

## rotates camera by vector
func rotate_camera(adj_rot_vector):
	if get_window().has_focus():
		head_anchor.rotate_y(adj_rot_vector.x)
		rotation.x = clamp(rotation.x + adj_rot_vector.y, deg_to_rad(-90), deg_to_rad(90))
