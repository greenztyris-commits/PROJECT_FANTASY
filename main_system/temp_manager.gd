extends Node


const BASE_DAY_TEMP: float = 25.0
const BASE_NIGHT_TEMP: float = 5.0


@export var temperature_shift_speed: float = 0.1 

var current_environment_temp: float = 20.0
var player_body_temp: float = 36.5 

func _ready() -> void:
	
	SignalBoot.time_ambient_tint_changed.connect(_on_time_updated)

func _process(delta: float) -> void:
	
	var player_insulation: float = 0.0
	var external_heat_sources: float = 0.0
	
	var player = get_tree().get_first_node_in_group("player")
	if player:
		
		if StatManager.has_method("get_resource"): 
			player_insulation = StatManager.get_resource("warm") 
		
		if player.has_meta("near_fire") and player.get_meta("near_fire") == true:
			external_heat_sources += 15.0
			


	var target_exposure_temp = current_environment_temp + external_heat_sources
	if target_exposure_temp < 36.5:
		target_exposure_temp += player_insulation 


	player_body_temp = lerp(player_body_temp, target_exposure_temp, temperature_shift_speed * delta)
	
	
	if StatManager.has_method("set_resource"):
		StatManager.set_resource("temp", player_body_temp)
	else:
		
		StatManager.add_resource("temp", (player_body_temp - StatManager.get_amount("temp")))

func _on_time_updated(_current_tint: Color, exact_hour: float) -> void:
	var time_factor: float = (sin((exact_hour - 8.0) * (TAU / 24.0)) + 1.0) / 2.0
	
	current_environment_temp = lerp(BASE_NIGHT_TEMP, BASE_DAY_TEMP, time_factor)
