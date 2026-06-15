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

var active_running_effects: Array[Dictionary] = []
const DEFAULT_TICK_INTERVAL: float = 1.0 # Ticks every 1 second by default

func _ready() -> void:
	BodyManager.resource_changed.connect(ui_update)
	SignalBoot.DARK_add.connect(func(): add_status("dark"))
	SignalBoot.ROT_add.connect(func(): add_status("rot"))
	SignalBoot.FROST_add.connect(func(): add_status("frost"))
	SignalBoot.FIRE_add.connect(func(): add_status("fire"))
	
	SignalBoot.remove_frost.connect(func(): remove_status("frost"))
	SignalBoot.remove_fire.connect(func(): remove_status("fire"))
	SignalBoot.effect_remove.connect(func(): remove_status("poisioning"))
	ui_start()

func _process(delta: float) -> void:
	if active_running_effects.is_empty(): return
	
	# Loop backwards so we can safely strip out expired effects on the fly
	for i in range(active_running_effects.size() - 1, -1, -1):
		var effect = active_running_effects[i]
		
		# Direct safety check to ensure visual badge node is still valid in scene tree
		if not is_instance_valid(effect["node"]):
			active_running_effects.remove_at(i)
			continue
			
		var data: statusData = effect["data"]
		
		# Update intervals
		effect["time_since_last_tick"] += delta
		
		# Get custom tick interval if defined in your statusData resource file, else fallback to 1.0s
		var target_interval = data.get("tick_interval") if "tick_interval" in data else DEFAULT_TICK_INTERVAL
		
		# Has enough time passed to run a damage/drain tick?
		if effect["time_since_last_tick"] >= target_interval:
			effect["time_since_last_tick"] = 0.0 # Reset tracking clock
			_process_status_tick_execution(data)
			
		# Optional feature: If your status data resources track a maximum duration, add removal handling here:
		if "duration" in data and data.duration > 0:
			effect["duration_left"] -= delta
			if effect["duration_left"] <= 0:
				remove_status(effect["id"])

func _process_status_tick_execution(perk_res: statusData) -> void:
	# 🤢 DEBUFF / POISON DAMAGE OVER TIME TICK:
	if "damage_body" in perk_res and perk_res.damage_body:
		if "target_limb" in perk_res and "damage_amount" in perk_res:
			var limb = perk_res.target_limb
			var dmg = perk_res.damage_amount
			
			if has_method("calculate_damage"):
				calculate_damage(limb, dmg)
			print("☣️ Status DOT Tick: ", limb, " suffered -", dmg, " interval damage.")

	# 📉 STAT DRAIN OVER TIME TICK:
	if "stat_debuffs" in perk_res and perk_res.stat_debuffs != null:
		for stat_name in perk_res.stat_debuffs.keys():
			var penalty_amount = perk_res.stat_debuffs[stat_name]
			
			if StatManager.has_method("spend_resource"):
				StatManager.spend_resource(stat_name, penalty_amount)
			print("📉 Status Stat Drain: ", stat_name, " dropped by -", penalty_amount)


func calculate_damage(limb_type: String, raw_damage: float) -> void:
	var final_damage = randomize_damage(raw_damage)
	var current_health = BodyManager.get_amount(limb_type)
	
	if current_health > 0:
		var new_health = max(current_health - final_damage, 0.0)
		if BodyManager.has_method("set_amount"):
			BodyManager.set_amount(limb_type, new_health)
		elif BodyManager.has_method("set_resource"):
			BodyManager.set_resource(limb_type, new_health)
		elif BodyManager.has_method("spend_resource"):
			BodyManager.spend_resource(limb_type, final_damage)
		else:
			push_error("BodyManager has no function to change stats!")
		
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
	if healthy_limbs.is_empty(): return 
		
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
	var health_pct = clamp(amount / progress_bar.max_value, 0.0, 1.0)
	var dynamic_color = Color.from_hsv(health_pct * 0.33, 0.9, 0.9)
	if health_pct <= 0:
		dynamic_color = Color(0.18, 0.18, 0.18, 1.0)
	texture_rect.self_modulate = dynamic_color
	progress_bar.modulate = dynamic_color

func on_health_change(limb_type: String, status: String) -> void:
	if status == "blacked_out":
		match limb_type:
			"head":
				if get_parent() and get_parent().has_method("_on_player_died"):
					get_parent()._on_player_died()
			"torso": pass
			"l_leg", "r_leg": pass
			"l_arm", "r_arm": pass


func add_status(resource_name: String) -> void:
	if grid_container == null: return
	
	for existing_perk in get_tree().get_nodes_in_group("active_perks"):
		if existing_perk.has_meta("status_id") and existing_perk.get_meta("status_id") == resource_name:
			print("🛡️ Status condition is already active on the player.")
			return 
	
	var clean_name = resource_name
	if clean_name == "poison":
		var test_path_1 = STATUS_RESOURCE_PATH + "poison.tres"
		var test_path_2 = STATUS_RESOURCE_PATH + "poision.tres"
		if not ResourceLoader.exists(test_path_1) and ResourceLoader.exists(test_path_2):
			clean_name = "poision"
			
	var full_path = STATUS_RESOURCE_PATH + clean_name + ".tres"
	if not ResourceLoader.exists(full_path):
		push_error("❌ FILE DOES NOT EXIST: " + full_path)
		return

	var loaded_status_data = load(full_path) as statusData
	if loaded_status_data:
		# 🎛️ INSTANTIATE THE VISUAL INTERFACE CARD
		var new_perk = STATUS_PERK_SCENE.instantiate()
		new_perk.set_meta("status_id", resource_name)
		new_perk.add_to_group("active_perks")
		new_perk.perk = loaded_status_data
		grid_container.add_child(new_perk)
		
		if new_perk.has_method("visual_perk"):
			new_perk.visual_perk(loaded_status_data)
			print("✅ Status Badge Rendered: ", resource_name)

		# ⏳ REGISTER EFFECT TO RUN CONTINUOUSLY OVER TIME IN _PROCESS:
		effect_terminal(loaded_status_data, new_perk, resource_name)
		
		if has_method("ui_start"): ui_start()
			
		# Unlocks recipes/jobs from inspectors immediately
		if "job_ar" in loaded_status_data and loaded_status_data.job_ar != null:
			for i in loaded_status_data.job_ar:
				if i and i.resource_path != "":
					SignalBoot.job_un.emit([i.resource_path.get_file().get_basename()])
		
		if "crafting_arr" in loaded_status_data and loaded_status_data.crafting_arr != null:
			for r in loaded_status_data.crafting_arr:
				if r and r.resource_path != "":
					SignalBoot.unlock_recipe_permanently(r.resource_path.get_file().get_basename())
	else:
		push_error("❌ CLASS TYPE MISMATCH: Could not cast resource as statusData.")


func effect_terminal(perk_res: statusData, tracking_node: Node, status_id_string: String) -> void:
	if perk_res == null: return
	perk = perk_res
	
	# ⚡ Instant Positive Full Heal Recovery
	if "heals_body" in perk_res and perk_res.heals_body:
		var limbs = ["head", "torso", "l_arm", "r_arm", "l_leg", "r_leg"]
		for limb in limbs:
			BodyManager.set_resource(limb, 100.0)
		print("🩹 Restorative Flash: All limbs fully healed.")
		return # Instantly return; do not track over time
			
	# ⚡ Instant Flat Stat Boosts/Buffs
	if "stat_boost" in perk_res and "boost_amount" in perk_res:
		StatManager.add_resource(perk_res.stat_boost, perk_res.boost_amount)
		print("💪 Instant Buff Applied: Added ", perk_res.boost_amount, " to ", perk_res.stat_boost)

	var tracking_payload = {
		"id": status_id_string,
		"data": perk_res,
		"node": tracking_node,
		"time_since_last_tick": 0.0, # Will fire its first tick following 1 interval cycle
		"duration_left": perk_res.get("duration") if "duration" in perk_res else 99999.0
	}
	active_running_effects.append(tracking_payload)

func remove_status(resource_name: String) -> void:
	var target_node: Node = null
	for existing_perk in get_tree().get_nodes_in_group("active_perks"):
		if existing_perk.has_meta("status_id") and existing_perk.get_meta("status_id") == resource_name:
			target_node = existing_perk
			break
			
	if target_node == null: return
	
	# Clean array loop tracking records instantly
	for idx in range(active_running_effects.size() - 1, -1, -1):
		if active_running_effects[idx]["id"] == resource_name:
			active_running_effects.remove_at(idx)
			
	var perk_res = target_node.perk if "perk" in target_node else null
	if perk_res:
		# Reverse stat adjustments if flat modifications were calculated out
		if "stat_debuffs" in perk_res and perk_res.stat_debuffs != null:
			for stat_name in perk_res.stat_debuffs.keys():
				var penalty_amount = perk_res.stat_debuffs[stat_name]
				if StatManager.has_method("add_resource"):
					StatManager.add_resource(stat_name, penalty_amount)
				else:
					StatManager.set_resource(stat_name, StatManager.get_amount(stat_name) + penalty_amount)
		
		if "stat_boost" in perk_res and "boost_amount" in perk_res:
			if StatManager.has_method("spend_resource"):
				StatManager.spend_resource(perk_res.stat_boost, perk_res.boost_amount)
				
	target_node.queue_free()

func ui_update(type: String, amount: float) -> void:
	match type:
		"head": _update_visual_modulation(head, head_bar, amount)
		"l_arm": _update_visual_modulation(left_arm, leftarm_bar, amount)
		"r_arm": _update_visual_modulation(right_arm, rightarm_bar, amount)
		"torso": _update_visual_modulation(torso, torso_bar, amount)
		"l_leg": _update_visual_modulation(left_leg, leftleg_bar, amount)
		"r_leg": _update_visual_modulation(right_leg, rightleg_bar, amount)

func ui_start() -> void:
	_update_visual_modulation(head, head_bar, BodyManager.get_amount("head"))
	_update_visual_modulation(left_arm, leftarm_bar, BodyManager.get_amount("l_arm"))
	_update_visual_modulation(right_arm, rightarm_bar, BodyManager.get_amount("r_arm"))
	_update_visual_modulation(torso, torso_bar, BodyManager.get_amount("torso"))
	_update_visual_modulation(left_leg, leftleg_bar, BodyManager.get_amount("l_leg"))
	_update_visual_modulation(right_leg, rightleg_bar, BodyManager.get_amount("r_leg"))
