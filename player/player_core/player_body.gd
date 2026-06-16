extends CharacterBody2D
@export_category('physics')
@export var forward_speed: float = 150.0
@export var strafe_speed: float = 90.0
@export var backward_speed: float = 75.0
@export var acceleration: float = 15.0
@export var friction: float = 20.0

@export_category('Body')
@export var torso_rotation_speed: float = 10.0
@export var legs_rotation_speed: float = 12.0
var footstep_timer: float = 0.0
@export_category("Damage")
@export var base_damage: int = 5
@export var weapon_orbit_distance: float = 30
@export var base_weapon_angle_offset: float = deg_to_rad(0) 
@export var weapon_texture_rotation_fix: float = deg_to_rad(0)
@export var flip_deadzone: float = 4.0 

@onready var torso_sprite: Sprite2D = $torso
@onready var legs_sprite: Sprite2D = $leg
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var weapon_hand: Sprite2D = $weapon_holder
var ground_item_scene = preload("res://player/inv/world_item.tscn") 
@export var body_status_ui: BodyStatusUI
@export var base_xp_requirement: float = 500.0
@export var xp_exponent: float = 1.5

var knockback_velocity: Vector2 = Vector2.ZERO
@onready var sprite: Sprite2D = $torso

var is_exhausted: bool = false
var stamina_spend : float = 80.0


var weapon_damage: int = 0
var is_attacking: bool = false
var attack_cooldown: float = 0.35
var cooldown_timer: float = 0.0



var is_facing_right: bool = true
var stam_status : bool = true
signal footstep_emitted(pos: Vector2, loudness: float)

func update_weapon_fixed_position() -> void:

	var torso_dir = Vector2.RIGHT.rotated(torso_sprite.global_rotation)
	weapon_hand.position = torso_dir * weapon_orbit_distance
	
	weapon_hand.rotation = torso_sprite.global_rotation + base_weapon_angle_offset + weapon_texture_rotation_fix

func _ready() -> void:
	StatManager.resource_changed.connect(level_up)
	SignalBoot.equip_stat_applied.connect(_on_item_equipped)
	SignalBoot.equip_stat_removed.connect(_on_item_unequipped)
	weapon_hand.texture = null
	weapon_hand.centered = true
	SignalBoot.player_dies.connect(_on_player_died)
	ReManager.current_spawn_position = global_position
	


func _process(delta: float) -> void:
	if cooldown_timer > 0:
		cooldown_timer -= delta
	stamina_check()

	if weapon_hand.texture != null and not is_attacking:
		update_weapon_fixed_position()

	if Input.is_action_just_pressed("attack") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if cooldown_timer <= 0 and not is_combat_ui_focused():
			if weapon_hand.texture != null and not is_attacking:
				perform_attack()

func perform_attack() -> void:
	is_attacking = true
	cooldown_timer = attack_cooldown
	var raw_hit = base_damage + weapon_damage
	var total_damage = damage_crit_comp(raw_hit)
	var tween = create_tween().set_parallel(false)
	
	var current_torso_angle = torso_sprite.global_rotation
	var base_angle = current_torso_angle + base_weapon_angle_offset + weapon_texture_rotation_fix
	

	var slash_arc = deg_to_rad(-90)
	var start_rotation = base_angle - slash_arc
	var end_rotation = base_angle + slash_arc
	
	tween.tween_property(weapon_hand, "rotation", end_rotation, 0.15).from(start_rotation).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(weapon_hand, "rotation", base_angle, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	tween.tween_callback(func(): 
		is_attacking = false
	)
	
	_deal_damage_to_enemies(total_damage)

func _deal_damage_to_enemies(damage_amount: int) -> void:
	var query = PhysicsShapeQueryParameters2D.new()
	
	var circle = CircleShape2D.new()
	circle.radius = 55.0 
	query.shape = circle
	var strike_vector = Vector2.RIGHT.rotated(torso_sprite.global_rotation)
	var strike_position = global_position + (strike_vector * (weapon_orbit_distance + 20.0))
	
	query.transform = Transform2D(0, strike_position)
	
	var space_state = get_world_2d().direct_space_state
	var results = space_state.intersect_shape(query)
	
	# ... (Keep the top part of your _deal_damage_to_enemies function the same) ...

# ... (Keep the top part of your _deal_damage_to_enemies function identical) ...

	for result in results:
		var target = result["collider"]
		
		if target == self: 
			continue
			
		
		if target.has_method("take_damage"):
			
			var arg_count = target.get_method_argument_count("take_damage")
			
			if arg_count >= 2:
				
				target.take_damage(damage_amount, global_position)
				print("💥 Hit Type-A Enemy Root (Knockback applied): ", target.name)
			else:
				
				target.take_damage(damage_amount)
				print("💥 Hit Type-B Enemy Root (Damage applied safely): ", target.name)
				
		else:
			var health_comp = target.find_child("health_component", true, false)
			if not health_comp:
				health_comp = target.find_child("HealthComponent", true, false)
				
			if health_comp and health_comp.has_method("take_damage"):
				health_comp.take_damage(damage_amount)
				print("💥 Hit Enemy Component: Dealt ", damage_amount, " damage.")
func is_combat_ui_focused() -> bool:
	var inv = get_parent().get_node_or_null("InventoryMenu")
	return inv.visible if inv else false

func _on_item_equipped(item: ItemData) -> void:
	if item.ItemType == ItemData.item_type.WEAPON:
		weapon_hand.texture = item.texture
		weapon_hand.show()
		
		weapon_hand.offset = Vector2(item.texture.get_size().x / 3, 0)
		update_weapon_fixed_position()
		
		var stats = item.get_active_stats()
		if stats.has("ATK"):
			weapon_damage = stats["ATK"]

func _on_item_unequipped(item: ItemData) -> void:
	if item.ItemType == ItemData.item_type.WEAPON:
		weapon_hand.texture = null
		weapon_hand.hide()
		weapon_damage = 0



func take_damage(incoming_damage: float, specific_limb: String = "", source_position: Vector2 = Vector2.ZERO) -> void:
	
	if change_of_recive_dmg_comp() == false:
		print("💨 Player dodged the incoming attack!")
		return 


	if is_instance_valid(sprite):
		var flash_tween = create_tween()
		
		flash_tween.tween_property(sprite, "modulate", Color(1.931, 0.0, 0.216, 1.0), 0.08)
		
		flash_tween.tween_property(sprite, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.08)


	if source_position != Vector2.ZERO:
		var knockback_direction = (global_position - source_position).normalized()
		
		# Define the initial burst velocity of the pushback (adjust 450.0 to change intensity)
		var knockback_strength = 450.0 
		knockback_velocity = knockback_direction * knockback_strength

	var body_ui = get_tree().get_first_node_in_group("body_ui_group")
	
	if body_ui and body_ui.has_method("calculate_damage"):
		var target_limb = specific_limb
		if target_limb == "":
			target_limb = _get_weighted_random_limb()
			
		print("Hit localized! Target: ", target_limb, " | Damage: ", incoming_damage)
		body_ui.calculate_damage(target_limb, incoming_damage)
	else:
		push_error("player_body cannot find a Node in group 'body_ui_group'!")
func _get_weighted_random_limb() -> String:
	# Define your hit probabilities (Weights must total up to 100 or 1.0)
	var limb_weights = {
		"torso": 0.40,  # 40% chance 
		"l_leg": 0.15,  # 15% chance
		"r_leg": 0.15,  # 15% chance
		"l_arm": 0.12,  # 12% chance
		"r_arm": 0.12,  # 12% chance
		"head":  0.06   # 6% chance 
	}
	
	var roll = randf() # Generates a random number between 0.0 and 1.0
	var cumulative_weight = 0.0
	
	for limb in limb_weights:
		cumulative_weight += limb_weights[limb]
		if roll <= cumulative_weight:
			return limb
			
	return "torso" 
	
func stamina_check():
	var current_stamina = StatManager.get_amount("stamina")
	
	if current_stamina <= 0:
		is_exhausted = true
		stam_status = false
		
	
	elif is_exhausted:
		if current_stamina >= 100:
			is_exhausted = false
			stam_status = true
		else:
			stam_status = false 
			
	else:
		stam_status = true

func get_required_xp_for_next_level() -> float:
	var current_level = SkillManager.get_amount("level")
	
	
	if current_level == 0:
		current_level = 1.0
		
	return float(roundi(base_xp_requirement * pow(current_level, xp_exponent)))

func level_up(_type: String, _amount: float) -> void:
	var current_experience = StatManager.get_amount("exp")
	var required_xp = get_required_xp_for_next_level()
	
	while current_experience >= required_xp:
		StatManager.spend_resource("exp", required_xp)
		StatManager.add_resource("level", 1)
		SkillManager.add_resource("perk", 1)
		SkillManager.add_resource("point", 5)
		
		print("🎉 LEVEL UP! You reached Level ", StatManager.get_amount("level"), "!")
		StatManager.resource_changed.emit("level", StatManager.get_amount("level"))
		
		current_experience = StatManager.get_amount("exp")
		required_xp = get_required_xp_for_next_level()


func _physics_process(delta: float) -> void:
	stamina_check()

	var target_torso_rot = global_position.direction_to(get_global_mouse_position()).angle()
	torso_sprite.global_rotation = rotate_toward(torso_sprite.global_rotation, target_torso_rot, torso_rotation_speed * delta)
	
	var input_dir = Input.get_vector("left", "right", "up", "down")
	

	var intended_velocity: Vector2 = Vector2.ZERO
	
	if input_dir != Vector2.ZERO:
		
		var target_legs_rot = input_dir.angle()
		legs_sprite.global_rotation = rotate_toward(legs_sprite.global_rotation, target_legs_rot, legs_rotation_speed * delta)
		
		# 🏃 RUNNING STATE
		if Input.is_action_pressed("run") and stam_status:
			animation_player.play("run")
			handle_footstep_sfx(delta)
			# Ensure 'walk_speed_comp()' is called inside get_contextual_speed!
			var move_speed = get_contextual_speed(input_dir) * 1.5 
			intended_velocity = velocity.move_toward(input_dir * move_speed, acceleration * 2)
			
			StatManager.spend_resource("stamina", stamina_spend * delta)
			var loudness = 2
			footstep_emitted.emit(global_position, loudness)
			
		# 🚶 WALKING STATE
		else:
			animation_player.play("walk")
			handle_footstep_sfx(delta)
			var move_speed = get_contextual_speed(input_dir)
			intended_velocity = velocity.move_toward(input_dir * move_speed, acceleration)
			
	else:
		legs_sprite.global_rotation = rotate_toward(legs_sprite.global_rotation, torso_sprite.global_rotation, legs_rotation_speed * delta)
		animation_player.play("idle")
		intended_velocity = velocity.move_toward(Vector2.ZERO, friction)

	# CHANGE THIS: Combine your movement velocity with the knockback force!
	velocity = intended_velocity + knockback_velocity
	move_and_slide()
	
	# Apply friction decay to the knockback burst values
	knockback_velocity = knockback_velocity.lerp(Vector2.ZERO, 0.15)
	

func get_contextual_speed(input_dir: Vector2) -> float:
	var facing_dir = Vector2.RIGHT.rotated(torso_sprite.global_rotation)
	var dot = facing_dir.dot(input_dir.normalized())
	
	var dynamic_forward_max = walk_speed_comp()
	
	if dot >= 0.0:
		return lerp(strafe_speed, dynamic_forward_max, dot)
	else:
		return lerp(strafe_speed, backward_speed, abs(dot))


#  Every point in DEX increases movement speed by 1%.
func walk_speed_comp() -> float:
	var dex = SkillManager.get_amount("DEX")
	var base_speed: float = 200.0
	var dex_modifier: float = 1.0 + (dex * 0.01)
	
	var final_speed: float = base_speed * dex_modifier
	if has_node("body_parts") or "body_parts" in self:
		var left_leg_health: float = BodyManager.get_amount("l_leg")
		var right_leg_health: float = BodyManager.get_amount("r_leg")
		var legs_average_pct: float = ((left_leg_health + right_leg_health) / 2.0) / 100.0
		
		var injury_modifier: float = lerp(0.30, 1.0, legs_average_pct)
		final_speed *= injury_modifier
	if StatManager:
		var core_temp: float = StatManager.get_resource("temp")
		if core_temp < 35.0:

			var temp_efficiency: float = clamp(core_temp / 35.0, 0.0, 1.0)
			
			var temperature_modifier: float = lerp(0.40, 1.0, temp_efficiency)
			final_speed *= temperature_modifier
			
	return final_speed

func change_of_recive_dmg_comp() -> bool:
	var eva = SkillManager.get_amount("DEX")
	var dodge_roll = randf_range(0.0, 100.0)
	var final_dodge_chance = eva * 0.7
	
	
	print(" [DODGE CHECK] Rolled: ", snapped(dodge_roll, 0.1), " | Target Needed: <= ", final_dodge_chance, " (Raw DEX: ", eva, ")")
	
	if dodge_roll <= final_dodge_chance:
		print("Success! Attack completely avoided.")
		return false
		
	return true # Receive damage normally


func health_recive_comp() -> float:
	var strength = SkillManager.get_amount("STR")
	var base_life: float = 1000.0
	var bonus_life: float = strength * 10.0
	
	return base_life + bonus_life


# Takes base weapon damage and scales it up if a crit roll succeeds.
func damage_crit_comp(incoming_dmg: float) -> float:
	
	var raw_ch = SkillManager.get_amount("CRT_CH")
	var raw_dmg = SkillManager.get_amount("CRT_DM") 
	
	
	var base_crit_chance: float = 5.0 
	var final_crit_chance: float = raw_ch + base_crit_chance
	
	
	var roll = randf_range(0.0, 100.0)
	
	
	print("Dice Rolled: ", snapped(roll, 0.1), " | Target Needed: Less than ", final_crit_chance, " (Stat: ", raw_ch, " + Base: ", base_crit_chance, ")")
	
	if roll < final_crit_chance:
		
		var multiplier_bonus = 2.0 if raw_dmg == 0 else 1.0 + (raw_dmg / 100.0)
		var total_crit_damage = incoming_dmg * multiplier_bonus
		
		print(" CRITICAL HIT SUCCESSFUL! Dealt: ", total_crit_damage, " damage (Multiplier: ", multiplier_bonus, "x)")
		return total_crit_damage
		
	return incoming_dmg



# Every point in INT gives +2% bonus experience points earned.
func exp_gain_comp(incoming_exp: float) -> float:
	var inte = SkillManager.get_amount("INT")
	var exp_multiplier = 1.0 + (inte * 0.02)
	
	return incoming_exp * exp_multiplier



func build_craft_speed_comp(base_craft_time: float = 5.0) -> float:
	var per = SkillManager.get_amount("PER")
	var reduction = per * 0.005 
	var final_craft_time = base_craft_time * (1.0 - reduction)
	
	return max(final_craft_time, 0.1)



func handle_footstep_sfx(delta: float) -> void:
	if velocity.length() > 10.0: # If moving...
		footstep_timer -= delta
		if footstep_timer <= 0:
			SfxManager.play_sound_at("footstep", global_position, 0.2, -12.0)
			footstep_timer = 0.35 
	else:
		footstep_timer = 0.0

# Increases drop calculations. 25 LOOT = 1.25x items spawned.
func loot_gain_comp() -> float:
	var loot = SkillManager.get_amount("LOOT")
	var base_drop_modifier: float = 1.0
	
	return base_drop_modifier + (loot * 0.01)

func _on_player_died() -> void:
	print("💀 Death sequence initiated...")
	
	# Look directly inside the player node tree (NOT the global tree)
	var player_inv_node: Node = null
	
	# node attached to your player character body scene!
	if has_node("PlayerInventory"):
		player_inv_node = get_node("PlayerInventory")
	elif has_node("Inventory"):
		var test_node = get_node("Inventory")
		# Safety check: Ensure this node doesn't belong to the StorageBoxUI
		if not test_node.get_parent() is Panel or not test_node.is_in_group("storage_box_ui_layer"):
			player_inv_node = test_node
			
	if player_inv_node == null:
		for child in get_children():
			if "current_inventory_data" in child and not child.get_parent().name.contains("Storage"):
				player_inv_node = child
				break

	if player_inv_node and player_inv_node.current_inventory_data:
		var backpack_data = player_inv_node.current_inventory_data
		print("🎒 Verified Player Inventory Found! Dropping backpack items: ", backpack_data.items.size())
		
		for i in range(backpack_data.items.size()):
			var current_item = backpack_data.items[i]
			
			if current_item != null:
				print("📦 Dropping item out of player slot index: ", i)
				
				if ground_item_scene:
					var drop = ground_item_scene.instantiate()
					drop.global_position = global_position
					
					if "item_data" in drop:
						drop.item_data = current_item
						
					get_tree().current_scene.add_child(drop)
				
				backpack_data.items[i] = null
				
		if player_inv_node.has_method("populate_grid"):
			player_inv_node.populate_grid()
	else:
		push_error("❌ CRITICAL: Player death sequence could not isolate the player's backpack node!")

	if ReManager.has_method("show_death_screen"):
		ReManager.show_death_screen()
	else:
		ReManager.respawn_player()
	
	queue_free()
