extends Control
class_name BodyStatusUI
@onready var head: TextureRect = $body/Panel/head
@onready var head_bar: ProgressBar = $body/Panel/head/head_bar

@onready var right_arm: TextureRect = $body/Panel/right_arm
@onready var rightarm_bar: ProgressBar = $body/Panel/right_arm/rightarm_bar

@onready var left_arm: TextureRect = $body/Panel/left_arm
@onready var leftarm_bar: ProgressBar = $body/Panel/left_arm/leftarm_bar

@onready var torso: TextureRect = $body/Panel/torso
@onready var torso_bar: ProgressBar = $body/Panel/torso/torso_bar

@onready var left_leg: TextureRect = $body/Panel/left_leg
@onready var leftleg_bar: ProgressBar = $body/Panel/left_leg/leftleg_bar

@onready var right_leg: TextureRect = $body/Panel/right_leg
@onready var rightleg_bar: ProgressBar = $body/Panel/right_leg/rightleg_bar

@onready var grid_container: GridContainer = $ui/Panel/disease/ScrollContainer/GridContainer
const STATUS_RESOURCE_PATH ="res://player/player_core/player_system/body_part/status_res/"
const STATUS_PERK_SCENE = preload("res://player/player_core/player_system/perk/disease_perk.tscn")
@export var perk: statusData
func _ready() -> void:
	#connect the body stat to the function (this is important)
	BodyManager.resource_changed.connect(ui_update)
	SignalBoot.effect_remove.connect(func(): remove_status("poisioning"))
	ui_start()
	pass

func calculate_damage(limb_type: String, raw_damage: float) -> void:
	# Randomize the damage slightly so fights feel dynamic
	var final_damage = randomize_damage(raw_damage)
	
	# Get current health of the target limb
	var current_health = BodyManager.get_amount(limb_type)
	
	if current_health > 0:
		var new_health = max(current_health - final_damage, 0.0)
		
		
		# This checks what your manager is actually named so it never crashes
		if BodyManager.has_method("set_amount"):
			BodyManager.set_amount(limb_type, new_health)
		elif BodyManager.has_method("set_resource"):
			BodyManager.set_resource(limb_type, new_health)
		elif BodyManager.has_method("spend_resource"):
			# If it only has spend_resource, we pass the raw damage directly
			BodyManager.spend_resource(limb_type, final_damage)
		else:
			push_error("BodyManager has no function to change stats! Check your body_manager.gd script.")
		
		# If that hit completely ruined the limb, run custom logic
		if new_health <= 0:
			on_health_change(limb_type, "blacked_out")
	else:
		
		_spread_overflow_damage(final_damage)


func _spread_overflow_damage(overflow_damage: float) -> void:
	var limbs = ["head", "torso", "l_arm", "r_arm", "l_leg", "r_leg"]
	var healthy_limbs: Array[String] = []
	
	for limb in limbs:
		if BodyManager.get_amount(limb) > 0:
			healthy_limbs.append(limb)
			
	if healthy_limbs.is_empty():
		return 
		
	var distributed_damage = overflow_damage / healthy_limbs.size()
	
	for limb in healthy_limbs:
		var old_hp = BodyManager.get_amount(limb)
		var new_hp = max(old_hp - distributed_damage, 0.0)
		
		
		if BodyManager.has_method("set_amount"):
			BodyManager.set_amount(limb, new_hp)
		elif BodyManager.has_method("set_resource"):
			BodyManager.set_resource(limb, new_hp)
		elif BodyManager.has_method("spend_resource"):
			BodyManager.spend_resource(limb, distributed_damage)
		
		if new_hp <= 0:
			on_health_change(limb, "blacked_out")


func randomize_damage(base_damage: float) -> float:
	var variance = randf_range(0.85, 1.15)
	return snapped(base_damage * variance, 0.1)
	
func _update_visual_modulation(texture_rect: TextureRect, progress_bar: ProgressBar, amount: float) -> void:
	if not progress_bar or not texture_rect: return
	progress_bar.value = amount
	
	# Calculate structural health percentage layout profile
	var health_pct = clamp(amount / progress_bar.max_value, 0.0, 1.0)
	
	
	var dynamic_color = Color.from_hsv(health_pct * 0.33, 0.9, 0.9)
	if health_pct <= 0:
		dynamic_color = Color(0.18, 0.18, 0.18, 1.0) # Completely blacked out limb color
		
	texture_rect.self_modulate = dynamic_color
	progress_bar.modulate = dynamic_color

# Triggers status effects or debuffs depending on which limb broke
func on_health_change(limb_type: String, status: String) -> void:
	if status == "blacked_out":
		match limb_type:
			"head":
				
				if has_node("../../"): # Find your player body root node safely
					var player = get_node("../../")
					if player.has_method("_on_player_died"):
						player._on_player_died()
			"torso":
				pass
				# Call player death here too if torso destruction is fatal in your game
			"l_leg", "r_leg":
				add_status("poisioning")
				pass
				# SkillManager.set_speed_modifier(0.5) or trigger a limp state
			"l_arm", "r_arm":
				pass

func remove_status(resource_name: String) -> void:
	var target_node: Node = null
	
	
	for existing_perk in get_tree().get_nodes_in_group("active_perks"):
		if existing_perk.has_meta("status_id") and existing_perk.get_meta("status_id") == resource_name:
			target_node = existing_perk
			break
			
	if target_node == null:
		print("ℹ️ Status '", resource_name, "' isn't active on the player. Nothing to remove.")
		return
		
	
	var perk_res = target_node.perk if "perk" in target_node else null
	
	if perk_res:
		print("🧼 Reversing status effects for: ", resource_name)
		
		# Reverse Flat Stat Reductions / Debuffs
		# If it lowered your stamina by 30, we add 30 back!
		if "stat_debuffs" in perk_res and perk_res.stat_debuffs != null:
			for stat_name in perk_res.stat_debuffs.keys():
				var penalty_amount = perk_res.stat_debuffs[stat_name]
				
				if StatManager.has_method("add_resource"):
					StatManager.add_resource(stat_name, penalty_amount)
				else:
					var current_val = StatManager.get_amount(stat_name)
					StatManager.set_resource(stat_name, current_val + penalty_amount)
				print("📈 Restored Debuff: Added back ", penalty_amount, " to ", stat_name)
				
		
		if "stat_boost" in perk_res and "boost_amount" in perk_res:
			if StatManager.has_method("spend_resource"):
				StatManager.spend_resource(perk_res.stat_boost, perk_res.boost_amount)
	target_node.queue_free()
	print("🗑️ Visual status badge removed from layout: ", resource_name)

func effect_terminal(perk_res: statusData) -> void:
	if perk_res == null : return
	perk = perk_res
	if "heals_body" in perk_res and perk_res.heals_body:
		var limbs = ["head", "torso", "l_arm", "r_arm", "l_leg", "r_leg"]
		for limb in limbs:
			BodyManager.set_resource(limb, 100.0)
		print("🩹 Positive Effect: All limbs fully healed.")
			
	if "stat_boost" in perk_res and "boost_amount" in perk_res:
		StatManager.add_resource(perk_res.stat_boost, perk_res.boost_amount)
		print("💪 Buff Applied: Added ", perk_res.boost_amount, " to ", perk_res.stat_boost)

#DEBUFF AREA:

	if "damage_body" in perk_res and perk_res.damage_body:
		if "target_limb" in perk_res and "damage_amount" in perk_res:
			var limb = perk_res.target_limb
			var dmg = perk_res.damage_amount
			
			if has_method("calculate_damage"):
				calculate_damage(limb, dmg)
			print("🤢 Negative Effect: ", limb, " took ", dmg, " status damage.")

	if "stat_debuffs" in perk_res and perk_res.stat_debuffs != null:
		for stat_name in perk_res.stat_debuffs.keys():
			var penalty_amount = perk_res.stat_debuffs[stat_name]
			
			if StatManager.has_method("spend_resource"):
				StatManager.spend_resource(stat_name, penalty_amount)
			print("📉 Debuff Applied: Reduced ", stat_name, " by -", penalty_amount)
func add_status(resource_name: String) -> void:
	if grid_container == null: return
	
	#  Safe duplicate check using the 'status_id' metadata key
	for existing_perk in get_tree().get_nodes_in_group("active_perks"):
		if existing_perk.has_meta("status_id"):
			if existing_perk.get_meta("status_id") == resource_name:
				print("🛡️ Status condition is already active on the player.")
				return 
	
	# Typo protection safety net for path spelling
	var clean_name = resource_name
	if clean_name == "poison":
		var test_path_1 = STATUS_RESOURCE_PATH + "poison.tres"
		var test_path_2 = STATUS_RESOURCE_PATH + "poision.tres"
		if not ResourceLoader.exists(test_path_1) and ResourceLoader.exists(test_path_2):
			clean_name = "poision"
			
	var full_path = STATUS_RESOURCE_PATH + clean_name + ".tres"
	
	if not ResourceLoader.exists(full_path):
		push_error("❌ FILE DOES NOT EXIST: Cannot find status file at: " + full_path + " Check your spelling!")
		return

	var loaded_status_data = load(full_path) as statusData
	
	if loaded_status_data:
		effect_terminal(loaded_status_data)
		
		var new_perk = STATUS_PERK_SCENE.instantiate()
		new_perk.set_meta("status_id", resource_name)
		new_perk.add_to_group("active_perks")
		
		new_perk.perk = loaded_status_data
		grid_container.add_child(new_perk)
		
		if new_perk.has_method("visual_perk"):
			new_perk.visual_perk(loaded_status_data)
			print("✅ Status effect applied successfully: ", resource_name)
			
		if has_method("ui_start"):
			ui_start()
			
		if "skill_ar" in loaded_status_data and loaded_status_data.job_ar != null:
			for i in loaded_status_data.job_ar:
				if i and i.resource_path != "":
					var ingredient_name: String = i.resource_path.get_file().get_basename()
					SignalBoot.job_un.emit([ingredient_name])
		
		if "status_arr" in loaded_status_data and loaded_status_data.crafting_arr != null:
			print("🔨 Found crafting_arr in inspector! Total entries: ", loaded_status_data.crafting_arr.size())
			for r in loaded_status_data.crafting_arr:
				if r and r.resource_path != "":
					var recipe_name: String = r.resource_path.get_file().get_basename()
					SignalBoot.unlock_recipe_permanently(recipe_name)
				else:
					print("⚠️ Warning: An element inside your Crafting Arr inspector is empty!")


	else:
		push_error("❌ CLASS TYPE MISMATCH: File loaded but could not cast 'as statusData'.")


#this on responsible for display the amount in the manager has
func ui_update(type: String,amount: float):
	match type : 
		"head": _update_visual_modulation(head, head_bar, amount)
		"l_arm": _update_visual_modulation(left_arm, leftarm_bar, amount)
		"r_arm": _update_visual_modulation(right_arm, rightarm_bar, amount)
		"torso": _update_visual_modulation(torso, torso_bar, amount)
		"l_leg": _update_visual_modulation(left_leg, leftleg_bar, amount)
		"r_leg": _update_visual_modulation(right_leg, rightleg_bar, amount)
	pass
func ui_start() -> void:
	_update_visual_modulation(head, head_bar, BodyManager.get_amount("head"))
	_update_visual_modulation(left_arm, leftarm_bar, BodyManager.get_amount("l_arm"))
	_update_visual_modulation(right_arm, rightarm_bar, BodyManager.get_amount("r_arm"))
	_update_visual_modulation(torso, torso_bar, BodyManager.get_amount("torso"))
	_update_visual_modulation(left_leg, leftleg_bar, BodyManager.get_amount("l_leg"))
	_update_visual_modulation(right_leg, rightleg_bar, BodyManager.get_amount("r_leg"))
	
