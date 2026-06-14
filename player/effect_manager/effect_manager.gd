extends Node

# 🎛️ Configure Thresholds (At what point does the stat become dangerous?)
const DANGER_THRESHOLD: float = 80.0
const MAX_STAT_LIMIT: float = 100.0

# 🩹 Damage & Drain Rates (Per second)
@export var frost_damage_rate: float = 30
@export var rot_health_drain: float = 15
@export var rot_sanity_drain: float = 10
@export var dark_sanity_drain: float = 30
@export var fire_damage_rate: float = 50

func _process(delta: float) -> void:
	# Always ensure the player exists before calculating penalties
	var player = get_tree().get_first_node_in_group("player")
	if not player or not StatManager:
		return

	_handle_frost_consequences(delta, player)
	_handle_rot_consequences(delta)
	_handle_dark_consequences(delta)
	_handle_fire_consequences(delta)



# 🥶 FROST: Freezes your arms and legs first (Extremities)
func _handle_frost_consequences(delta: float, player: Node2D) -> void:
	var current_frost = StatManager.get_resource("frost")
	
	if current_frost >= DANGER_THRESHOLD:
		var severity = (current_frost - DANGER_THRESHOLD) / (MAX_STAT_LIMIT - DANGER_THRESHOLD)
		
		# Frost bite attacks your limbs!
		var frost_damage = frost_damage_rate * severity * delta
		BodyManager.add_resource("torso", frost_damage)
		BodyManager.add_resource("l_arm", frost_damage)
		BodyManager.add_resource("r_arm", frost_damage)
		BodyManager.add_resource("l_leg", frost_damage)
		BodyManager.add_resource("r_leg", frost_damage)
		
		# Apply movement speed penalties if your legs are frozen solid!
		if "speed_modifier" in player:
			player.speed_modifier = lerp(1.0, 0.4, severity)
	else:
		if "speed_modifier" in player:
			player.speed_modifier = 1.0

# 🤢 ROT: Saps your core internal organs (Torso) and mental health (Sanity)
func _handle_rot_consequences(delta: float) -> void:
	var current_rot = StatManager.get_resource("rot")
	var player = get_tree().get_first_node_in_group("player")
	
	if current_rot >= DANGER_THRESHOLD and player:
		var severity = (current_rot - DANGER_THRESHOLD) / (MAX_STAT_LIMIT - DANGER_THRESHOLD)
		
		# Rot poisons your central nervous system and organs
		BodyManager.add_resource("torso", -rot_health_drain * severity * delta)
		StatManager.add_resource("sanity", -rot_sanity_drain * severity * delta)


func _handle_fire_consequences(delta: float) -> void:
	var current_fire = StatManager.get_resource("fire")
	var player = get_tree().get_first_node_in_group("player")
	
	if current_fire >= DANGER_THRESHOLD and player:
		var severity = (current_fire - DANGER_THRESHOLD) / (MAX_STAT_LIMIT - DANGER_THRESHOLD)
		
		
		player.damage_body_part("torso", fire_damage_rate * severity * delta)
		player.damage_body_part("head", (fire_damage_rate * 0.5) * severity * delta)


# 🌑 DARK: Standing in unlit areas destroys sanity rapidly
func _handle_dark_consequences(delta: float) -> void:
	var current_dark = StatManager.get_resource("dark")
	
	if current_dark >= DANGER_THRESHOLD:
		var severity = (current_dark - DANGER_THRESHOLD) / (MAX_STAT_LIMIT - DANGER_THRESHOLD)
		
		
		StatManager.add_resource("sanity", -dark_sanity_drain * severity * delta)

# 🔥 FIRE: Extreme overheating/burning that melts health immediately
