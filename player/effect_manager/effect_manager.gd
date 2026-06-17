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

func _ready() -> void:
	SignalBoot.hour_pass.connect(on_stat_edge)

func _process(delta: float) -> void:
	
	var player = get_tree().get_first_node_in_group("player")
	
	if not player or not is_instance_valid(player) or not player is Node2D or not StatManager:
		return

	# Now this is 100% safe to run!
	_handle_frost_consequences(delta, player)
	_handle_rot_consequences(delta)
	_handle_dark_consequences(delta)
	_handle_fire_consequences(delta)




func _handle_frost_consequences(delta: float, player: Node2D) -> void:
	var current_frost = StatManager.get_resource("frost")
	
	if current_frost >= DANGER_THRESHOLD:
		var severity = (current_frost - DANGER_THRESHOLD) / (MAX_STAT_LIMIT - DANGER_THRESHOLD)
		
		# Frost bite attacks your limbs!
		var frost_damage = frost_damage_rate * severity * delta
		BodyManager.spend_resource("torso", frost_damage)
		BodyManager.spend_resource("l_arm", frost_damage)
		BodyManager.spend_resource("r_arm", frost_damage)
		BodyManager.spend_resource("l_leg", frost_damage)
		BodyManager.spend_resource("r_leg", frost_damage)
		
		# Apply movement speed penalties if your legs are frozen solid!
		if "speed_modifier" in player:
			player.speed_modifier = lerp(1.0, 0.4, severity)
	else:
		if "speed_modifier" in player:
			player.speed_modifier = 1.0


func _handle_rot_consequences(delta: float) -> void:
	var current_rot = StatManager.get_resource("rot")
	var player = get_tree().get_first_node_in_group("player")
	
	if current_rot >= DANGER_THRESHOLD and player:
		var severity = (current_rot - DANGER_THRESHOLD) / (MAX_STAT_LIMIT - DANGER_THRESHOLD)
		
		
		BodyManager.add_resource("torso", -rot_health_drain * severity * delta)
		StatManager.add_resource("sanity", -rot_sanity_drain * severity * delta)


func _handle_fire_consequences(delta: float) -> void:
	var current_fire = StatManager.get_resource("fire")
	var player = get_tree().get_first_node_in_group("player")
	
	if current_fire >= DANGER_THRESHOLD and player:
		var severity = (current_fire - DANGER_THRESHOLD) / (MAX_STAT_LIMIT - DANGER_THRESHOLD)
		
		
		player.damage_body_part("torso", fire_damage_rate * severity * delta)
		player.damage_body_part("head", (fire_damage_rate * 0.5) * severity * delta)



func _handle_dark_consequences(delta: float) -> void:
	var current_dark = StatManager.get_resource("dark")
	
	if current_dark >= DANGER_THRESHOLD:
		var severity = (current_dark - DANGER_THRESHOLD) / (MAX_STAT_LIMIT - DANGER_THRESHOLD)
		
		
		StatManager.add_resource("sanity", -dark_sanity_drain * severity * delta)

func on_stat_edge():
	if StatManager.get_amount("hunger")<=0:
		BodyManager.spend_resource("torso",10)
		BodyManager.spend_resource("head",10)
	if StatManager.get_amount("thirst")<=0:
		BodyManager.spend_resource("torso",10)
		BodyManager.spend_resource("head",10)
	if StatManager.get_amount("sleepness")<= 0:
		SignalBoot.DARK_add.emit()
	if StatManager.get_amount("sleepness")>=100:
		SignalBoot.remove_dark.emit()
		
	if StatManager.get_amount("sanity")<= 0:
		SignalBoot.ROT_add.emit()
	if StatManager.get_amount("sanity")>=100:
		SignalBoot.remove_rot.emit()
	if StatManager.get_amount("temp")<= 20:
		SignalBoot.FROST_add.emit()
	else:
		SignalBoot.remove_frost.emit()
	if StatManager.get_amount("temp")>=50:
		SignalBoot.FIRE_add.emit()
	else:
		SignalBoot.remove_fire.emit()
	
	
	
