extends CharacterBody3D

@export var nav_agent: NavigationAgent3D
@export var find_path_timer: Timer
@export var attack_timer: Timer
@export var hit_box: CollisionShape3D

@onready var anim_player = $"character-oobi/AnimationPlayer"

var turn_speed: float = 5.0
var start_pos: Vector3
var can_attack_player: bool = false
var is_near_player: bool = false
var is_alive: bool = true
var ran_attack_on = false


func _ready() -> void:
	## moves to it's allocated spawn
	global_position = start_pos
	hit_box.disabled = true
	
	## delay to stagger pathfinding requests
	await get_tree().create_timer(randf()).timeout
	find_path_timer.start()
	find_path()


func _physics_process(delta: float) -> void:
	var dest = nav_agent.get_next_path_position()
	var local_dest = dest - global_position
	var dir = local_dest.normalized()
	
	## looks at player if they are close, if not, looks at the target node
	if is_near_player:
		look_towards(get_tree().get_first_node_in_group("player").global_position, delta)
	elif global_position.distance_to(dest) > 1:
		look_towards(dest, delta)
	
	## stops moving when near player
	if !is_near_player:
		velocity.x = dir.x * 5
		velocity.z = dir.z * 5
	else:
		velocity.x = 0
		velocity.z = 0
	
	handle_gravity(delta)
	handle_attack(delta)
	set_anim()
	
	move_and_slide()


func set_anim():
	if can_attack_player:
		return
	elif abs(velocity.y) > 5:
		anim_player.play("fall")
	elif velocity.length() > 2:
		anim_player.play("sprint")
	else:
		anim_player.stop()


func look_towards(target_pos, delta):
	## ensures that the positions are not overlapping
	target_pos.y = global_position.y + 0.02
	target_pos.x += 0.1
	
	var target_transform = global_transform.looking_at(target_pos, Vector3.UP)
	global_transform = global_transform.interpolate_with(target_transform, turn_speed * delta)


func handle_attack(delta):
	if is_near_player:
		
		## starts attacking if player is close
		if attack_timer.is_stopped():
			attack_timer.start()
			anim_player.play("attack-melee-right")
		
		## very scuffed attack script to activate hitboxes
		## if you have your own animations, you should trigger hitboxes
		## in the animation player
		if attack_timer.time_left < 0.8 and ran_attack_on == false:
			ran_attack_on = true
			hit_box.disabled = false
			await get_tree().create_timer(0.1).timeout
			hit_box.disabled = true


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


func _on_attack_timer_timeout() -> void:
	## starts another hit
	if can_attack_player:
		ran_attack_on = false
		attack_timer.start()
		anim_player.play("attack-melee-right")


func _on_health_component_no_health(health: Variant) -> void:
	## plays death
	set_process(false)
	set_physics_process(false)
	anim_player.play("die")
	await anim_player.animation_finished
	queue_free()
