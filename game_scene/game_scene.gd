extends Node3D

@export var enemy_holder: Node
@export var player: CharacterBody3D
@export var wave_timer: Timer

@export_category("Parameters")
@export var wave_spawn_rad: float = 150

var enemy_scene = load("res://game_scene/enemies/enemy_oobi.tscn")


func spawn_wave(enemy_number: int):
	for i in range(enemy_number):
		var spawn_point: Vector3 = find_spawnable_point()
		if spawn_point:
			spawn_enemy(spawn_point)


func find_spawnable_point():
	var potential_point := Vector3.ZERO
	
	## attempts to find a valid spawn location 500 times
	for i in (500):
		potential_point.x = randf_range(-wave_spawn_rad, wave_spawn_rad)
		potential_point.z = randf_range(-wave_spawn_rad, wave_spawn_rad)
		
		## prevents spawns from being too close to the player
		var player_pos = Vector3(player.global_position.x, 0, player.global_position.z)
		var player_dist = player_pos.distance_to(potential_point)
		
		if player_dist > 20 and player_dist < 30:
			potential_point.y = randf_range(30, 60)
			return potential_point
	
	return null


func spawn_enemy(spawn_pos: Vector3):
	var enemy_inst = enemy_scene.instantiate()
	enemy_inst.start_pos = spawn_pos
	enemy_holder.add_child(enemy_inst)

## spawns new wave and restarts timer once it hits zero
func _on_wave_timer_timeout() -> void:
	spawn_wave(randi_range(20, 30))
	wave_timer.wait_time = randf_range(8, 15)
	wave_timer.start()
