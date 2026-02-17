extends CharacterBody3D

@export var nav_agent: NavigationAgent3D
@export var find_path_timer: Timer

@onready var anim_player = $"character-oobi/AnimationPlayer"

var health: float = 10
var turn_speed: float = 5.0
var start_pos: Vector3
var can_attack_player: bool = false
var is_near_player: bool = false
var is_alive: bool = true


func _ready() -> void:
	global_position = start_pos
	find_path()
	
	await get_tree().create_timer(randf()).timeout
	find_path_timer.start()


func _physics_process(delta: float) -> void:
	var dest = nav_agent.get_next_path_position()
	var local_dest = dest - global_position
	var dir = local_dest.normalized()
	
	dest.x += 0.1
	
	
	if is_near_player:
		dest = get_tree().get_first_node_in_group("player").global_position
		dest.y = global_position.y + 0.02
		
		var target_transform = global_transform.looking_at(dest, Vector3.UP)
		global_transform = global_transform.interpolate_with(target_transform, turn_speed * delta)
	
	elif global_position.distance_to(dest) > 1:
		dest.y = global_position.y + 0.02
		
		var target_transform = global_transform.looking_at(dest, Vector3.UP)
		global_transform = global_transform.interpolate_with(target_transform, turn_speed * delta)
	
	if !is_near_player:
		velocity.x = dir.x * 5
		velocity.z = dir.z * 5
	else:
		velocity.x = 0
		velocity.z = 0
	
	handle_gravity(delta)
	handle_attack(delta)
	set_anim()
	
	if health <= 0:
		set_process(false)
		set_physics_process(false)
		anim_player.play("die")
		await anim_player.animation_finished
		queue_free()
	
	move_and_slide()


func set_anim():
	if can_attack_player:
		anim_player.play("attack-melee-right")
	elif abs(velocity.y) > 5:
		anim_player.play("fall")
	elif velocity.length() > 2:
		anim_player.play("sprint")
	else:
		anim_player.stop()


func handle_attack(delta):
	if is_near_player:
		pass


func handle_gravity(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta


func find_path():
	var target_pos = get_tree().get_first_node_in_group("player").global_position
	nav_agent.target_position = target_pos


func _on_refresh_nav_timer_timeout() -> void:
	find_path()


func _on_player_detect_box_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		is_near_player = true


func _on_player_detect_box_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		is_near_player = false


func _on_attack_detect_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		can_attack_player = true


func _on_attack_detect_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		can_attack_player = false
