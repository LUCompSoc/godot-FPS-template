class_name CustomHurtBox
extends Area3D

@export var health_component: HealthComponent
@export var my_owner: Node

@export_enum("player", "enemy", "none") var team := 0


func _init() -> void:
	collision_layer = 3
	collision_mask = 2


func _ready() -> void:
	self.connect("area_entered",_on_area_entered)


## detects hitboxes and applies the damage itself
func _on_area_entered(hitbox: Area3D) -> void:
	if (hitbox == null) or !(hitbox is CustomHitBox): return
	if hitbox.my_owner == my_owner: return
	
	## prevents same team damage / allows for neutral damage
	if hitbox.team != team or team == 2:
		deal_damage(hitbox.damage)

## call this method to deal damage if you want to bypass hurt/hitbox system
func deal_damage(damage: float):
	if owner.has_method("take_damage"):
		## can be used to call unique damage methods
		owner.take_damage(damage)
		
	elif health_component:
		health_component.take_damage(damage)
