extends Control

@export var pause_menu: Control

var paused: bool = false


func _ready() -> void:
	update_pause_state(false)


func _process(delta: float) -> void:
	if !get_window().has_focus() and !paused:
		update_pause_state(true)
	
	if Input.is_action_just_pressed("escape"):
		paused = !paused
		update_pause_state()


func update_pause_state(new_state = null):
	if new_state:
		paused = new_state
	
	pause_menu.visible = paused
	get_tree().paused = paused
	
	## captures are releases the mouse
	if paused:
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
