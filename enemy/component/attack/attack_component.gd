extends Node
class_name AttackComponent

signal attack_executed(target: Node2D)

@export var attack_cooldown: float = 1.5
@export var attack_range: float = 60.0
@export var damage_amount: int = 100  

var attack_timer: float = 0.0

func _physics_process(delta: float) -> void:
	if attack_timer > 0:
		attack_timer -= delta

func try_attack(my_position: Vector2, target: Node2D) -> bool:
	if not is_instance_valid(target) or attack_timer > 0:
		return false
		
	var distance = my_position.distance_to(target.global_position)
	if distance <= attack_range:
		execute_attack(target)
		return true
		
	return false

func execute_attack(target: Node2D) -> void:
	attack_timer = attack_cooldown
	attack_executed.emit(target)
	
	print(get_parent().name, " physically executed an attack on: ", target.name)
	
	var final_damage: float = damage_amount if "damage_amount" in self else 20.0
	
	# Inside a floor-based Spike Trap script
	if target.has_method("take_damage"):
		target.take_damage(100, "l_leg") # Bypasses randomizer, guarantees a left leg hit!

	# Inside your regular enemy attack script
	if target.has_method("take_damage"):
		target.take_damage(100)
		
	else:
		var target_health = target.find_child("HealthComponent", true, false) as HealthComponent
		if target_health:
			target_health.take_damage(final_damage)
		elif target.has_node("HealthComponent"):
			target.get_node("HealthComponent").take_damage(final_damage)
