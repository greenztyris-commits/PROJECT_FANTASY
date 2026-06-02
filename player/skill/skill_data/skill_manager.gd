extends Control

signal resource_changed(type: String, amount: float)
signal resource_added(type: String, amount_gained: float)
var stats = {
	#player_attribute
	"STR": 0.0,"DEX": 0.0,"INT": 0.0,
	#player_statistic
	"LIFE": 2000 , "STAM":1000,
	#COMBAT
	"SPELL": 0.0 ,"CRT_CH":0.0, " CRT_DM": 0.0,
	# RESIT
	#"SLA": 0.0 , "PRC":0.0, "BLU":0.0,"FIRE":0.0,"FROST":0.0,"DARK":0.0,"ROT":0.0,
	#"ability_utility
	"PER": 0.0,"LOOT":0.0, "LOCK":0.0,"STL":0.0,"POS": 0.0,
	
	"level": 0.0,"point": 0.0, "perk": 0.0
	
	
	}


var stat_limits = {
	"STR":Vector2(0, 100),"DEX": Vector2(0, 100),"INT":Vector2(0, 100),
	
	"LIFE": Vector2(0, 10000), "STAM":Vector2(0, 10000),
	
	"SPELL": Vector2(0, 50) ,"CRT_CH":Vector2(0, 20), " CRT_DM": Vector2(0, 200), "EVA": Vector2(0, 50),
	
	"PER":  Vector2(0, 100),"LOOT": Vector2(0, 100), "LOCK": Vector2(0, 100),"STL": Vector2(0, 100),
	
	"level": Vector2(0,400)

}


func add_resource(type: String, amount: float):
	if stats.has(type):
		var old_val = stats[type]
		
		var limit = stat_limits.get(type, Vector2(0, 9999))
		
		stats[type] = clamp(stats[type] + amount, limit.x, limit.y)
		
		if stats[type] != old_val:
			resource_changed.emit(type, int(stats[type]))
			resource_added.emit(type, int(stats[type] - old_val))

func spend_resource(type: String, amount: float) -> bool:
	if has_enough(type, amount):
		add_resource(type, -amount) 
		return true
	return false


func has_enough(type: String, amount: float) -> bool:
	if stats.has(type):
		return stats[type] >= amount
	return false

func get_amount(type: String) -> int:
	return stats.get(type, 0)
