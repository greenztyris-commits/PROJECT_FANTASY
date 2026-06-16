extends Node
class_name AttackComponent

signal attack_executed(target: Node2D)

@export var attack_cooldown: float = 1.5
@export var attack_range: float = 60.0
@export var damage_amount: int = 100  
@export var attack_damage: float = 15.0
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
	if not target or not is_instance_valid(target): return
	
	attack_timer = attack_cooldown
	attack_executed.emit(target)
	
	print(get_parent().name, " physically executed an attack on: ", target.name)
	
	@warning_ignore("incompatible_ternary")
	var final_damage: float = damage_amount if "damage_amount" in self else 20.0
	var bld_damage: float = attack_damage if "attack_damage" in self else final_damage

	
	var target_building: Node = null
	
	if target.has_meta("is_building_hitbox"):
		# Enemy targeted the Hitbox Area2D directly
		target_building = target.get_meta("building_root")
	elif target.is_in_group("buildings"):
		# Enemy targeted the root StaticBody2D building directly!
		target_building = target

	# 🔨 2. IF WE FOUND A BUILDING, CRUSH IT!
	if is_instance_valid(target_building) and target_building.has_method("take_damage"):
		target_building.take_damage(bld_damage)
		print("👹 Enemy successfully struck a building structural asset directly!")
		return # Exit early since we hit a structure!

	# 🩸 3. FALLBACK: PLAYER AND STANDARD ENTITY DAMAGE PIPELINE
	elif target.has_method("take_damage"):
		if "spike" in name.to_lower() or "trap" in name.to_lower():
			target.take_damage(100, "l_leg")
		else:
			target.take_damage(final_damage)
			
	else:
		var target_health = target.find_child("HealthComponent", true, false) as HealthComponent
		if target_health:
			@warning_ignore("narrowing_conversion")
			target_health.take_damage(final_damage)
		elif target.has_node("HealthComponent"):
			target.get_node("HealthComponent").take_damage(final_damage)
