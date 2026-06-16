extends CharacterBody2D

var hunt_speed: float = 200.0
var patrol_speed: float = 100.0
var max_health: int = 500
var attack_cooldown: float = 1.2
var combat_range: float = 60.0

const WORLD_ITEM_SCENE = preload("res://player/inv/world_item.tscn")

var loot_table: Dictionary = {
	"carrot_seed": [0.60, 2],       
	"wooden_handle": [0.25, 1]       
}
@export var base_exp_reward: float = 150.0 
@onready var movement_comp = $MovementComponent
@onready var hearing_comp = $HearingComponent
@onready var attack_comp = $AttackComponent
@onready var health_comp = $health_component
@onready var detection_zone: Area2D = $detection
@onready var sprite_2d: Sprite2D = $Sprite2D

var knockback_velocity: Vector2 = Vector2.ZERO

var player_targets: Array[Node2D] = []
# 🪵 NEW: Tracker for nearby structural targets
var building_targets: Array[Node2D] = []

var current_target: Node2D = null
var wander_direction: Vector2 = Vector2.ZERO
var last_heard_position: Vector2 = Vector2.ZERO
var is_investigating: bool = false
var investigate_timer: float = 0.0
var wander_timer: float = 0.0

func _ready() -> void:
	add_to_group("enemies")
	if health_comp:
		health_comp.max_health = max_health
		health_comp.current_health = max_health
		if health_comp.died.is_connected(health_comp.queue_free):
			health_comp.died.disconnect(health_comp.queue_free)
		health_comp.died.connect(_on_entity_death)
		
	if attack_comp:
		attack_comp.attack_cooldown = attack_cooldown
		attack_comp.attack_range = combat_range

	if hearing_comp:
		hearing_comp.noise_detected.connect(_on_noise_heard)
		
	if detection_zone:
		detection_zone.body_entered.connect(_on_sight_entered)
		detection_zone.body_exited.connect(_on_sight_exited)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(movement_comp) or not is_instance_valid(attack_comp): 
		return
	
	
	_clean_destroyed_targets()
	
	if not player_targets.is_empty():
		is_investigating = false
		current_target = player_targets[0]
		state_hunt(delta)
	elif not building_targets.is_empty():
		is_investigating = false
		current_target = building_targets[0]
		state_hunt(delta)
	elif is_investigating:
		current_target = null
		state_investigate(delta)
	else:
		current_target = null
		state_patrol(delta)
		
	velocity += knockback_velocity
	move_and_slide()
	knockback_velocity = knockback_velocity.lerp(Vector2.ZERO, 0.15)

func take_damage(incoming_damage: float, source_position: Vector2 = Vector2.ZERO) -> void:
	if health_comp and "current_health" in health_comp:
		health_comp.current_health = max(health_comp.current_health - incoming_damage, 0.0)
		if health_comp.current_health <= 0 and health_comp.has_method("emit_signal"):
			health_comp.died.emit()
			return

	print("👹 Enemy hit! Damage taken: ", incoming_damage)

	if is_instance_valid(sprite_2d):
		var flash_tween = create_tween()
		flash_tween.tween_property(sprite_2d, "modulate", Color(4.0, 1.2, 1.2, 1.0), 0.08)
		flash_tween.tween_property(sprite_2d, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.08)

	if source_position != Vector2.ZERO:
		var knockback_direction = (global_position - source_position).normalized()
		var knockback_strength = 400.0
		knockback_velocity = knockback_direction * knockback_strength

func state_hunt(delta):
	if not is_instance_valid(current_target): return
	var distance = global_position.distance_to(current_target.global_position)
	if distance > combat_range:
		movement_comp.move_directly_toward(current_target.global_position, hunt_speed, delta)
	else:
		movement_comp.stop()
		var target_angle = (current_target.global_position - global_position).normalized().angle()
		global_rotation = lerp_angle(global_rotation, target_angle, 10.0 * delta)
	
	# Fires the generic combat script matching player or building references
	attack_comp.try_attack(global_position, current_target)

func state_investigate(delta):
	var distance = global_position.distance_to(last_heard_position)
	if distance > 15.0:
		movement_comp.move_directly_toward(last_heard_position, patrol_speed, delta)
	else:
		movement_comp.stop()
		investigate_timer -= delta
		if investigate_timer <= 0: is_investigating = false

func state_patrol(delta):
	wander_timer -= delta
	if wander_timer <= 0:
		var angles = [0, 45, 90, 180, 270, -1]
		var choice = angles.pick_random()
		if choice == -1:
			wander_direction = Vector2.ZERO
			wander_timer = randf_range(1.0, 2.0)
		else:
			wander_direction = Vector2.RIGHT.rotated(deg_to_rad(choice))
			wander_timer = randf_range(2.0, 4.0)
	movement_comp.move_in_direction(wander_direction, patrol_speed, delta)


func _clean_destroyed_targets() -> void:
	player_targets = player_targets.filter(func(node): return is_instance_valid(node))
	building_targets = building_targets.filter(func(node): return is_instance_valid(node) and ("current_health" in node and node.current_health > 0 or not "current_health" in node))

func _on_sight_entered(body):
	if body == self: return
	
	if body.is_in_group("player") and not player_targets.has(body):
		player_targets.append(body)
		
	# 🪵 NEW: Catch buildings entering the detection zone Area2D
	elif body.is_in_group("buildings") and not building_targets.has(body):
		building_targets.append(body)

func _on_sight_exited(body):
	if player_targets.has(body): 
		player_targets.erase(body)
	# 🪵 NEW: Forget building if walking away
	if building_targets.has(body): 
		building_targets.erase(body)

func _on_noise_heard(pos, _loudness):
	if not player_targets.is_empty() or not building_targets.is_empty(): return
	last_heard_position = pos
	investigate_timer = 3.0
	is_investigating = true

func _on_entity_death() -> void:
	var true_death_pos: Vector2 = global_position
	if has_node("torso_sprite"):
		true_death_pos = get_node("torso_sprite").global_position
	elif has_node("Sprite2D"):
		true_death_pos = get_node("Sprite2D").global_position
	calculate_and_drop_loot(true_death_pos)
	_award_experience_to_player()
	queue_free()

func _award_experience_to_player() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if player:
		if player.has_method("exp_gain_comp"):
			var scaled_exp = player.exp_gain_comp(base_exp_reward)
			StatManager.add_resource("exp", scaled_exp)
			print("📈 Player awarded: ", scaled_exp, " XP")
		else:
			StatManager.add_resource("exp", base_exp_reward)

func calculate_and_drop_loot(spawn_pos: Vector2) -> void:
	var spawn_target = get_tree().current_scene
	if not spawn_target: return

	var loot_multiplier: float = 1.0
	var player = get_tree().get_first_node_in_group("player")
	if player and player.has_method("loot_gain_comp"):
		loot_multiplier = player.loot_gain_comp() 
	
	for resource_name in loot_table.keys():
		var drop_data = loot_table[resource_name]
		var drop_chance: float = drop_data[0]
		var max_amount: int = drop_data[1]
		var final_drop_chance = drop_chance * loot_multiplier
		
		if randf() <= final_drop_chance:
			var modified_max = roundi(max_amount * loot_multiplier)
			var final_amount = randi_range(1, modified_max)
			
			for i in range(final_amount):
				var resource_path = "res://player/inv/inv_ui/item/" + resource_name + ".tres"
				if not ResourceLoader.exists(resource_path):
					resource_path = "res://main_system/farming/crop_res/resources/" + resource_name + ".tres"
				if not ResourceLoader.exists(resource_path):
					continue
					
				var loaded_item_data = load(resource_path) as ItemData
				if loaded_item_data:
					var world_item = WORLD_ITEM_SCENE.instantiate()
					world_item.item_data = loaded_item_data
					world_item.global_position = spawn_pos
					spawn_target.add_child(world_item)
