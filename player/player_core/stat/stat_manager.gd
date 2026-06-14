extends Node

signal resource_changed(type: String, amount: float)
signal resource_added(type: String, amount_gained: float)

var stats = {
	"hunger": 300.0,
	"thirst": 300.0,
	"stamina": 700.0,
	"sleepness": 300.0,
	"sanity": 300.0,
	"exp": 0.0,
	# armor_stats
	"atk": 0.0,
	"def": 0.0,
	"dex": 0.0,
	"encum": 0.0,
	
	"fire": 0.0,
	"frost": 0.0,
	"rot": 0.0,
	"dark": 0.0,
	"slash": 0.0,
	"pierce": 0.0,
	"blunt": 0.0,
	# Temp
	"temp": 0.0,
	"warm": 0.0,
	# health
	"health": 100.0,
	"level": 1.0
}

var stat_limits = {
	"hunger": Vector2(0, 1000),
	"thirst": Vector2(0, 1000),
	"stamina": Vector2(0, 1000),
	"exp": Vector2(0, 2000),
	"sanity": Vector2(0, 1000),
	"sleepness": Vector2(0, 1000),
	"level": Vector2(1, 400),
	"temp": Vector2(0, 100), # 🌡️ Matches your target scale flawlessly!
}

## 📥 Sets a resource value directly and handles limits automatically
func set_resource(type: String, target_amount: float) -> void:
	if stats.has(type):
		var old_val = stats[type]
		var limit = stat_limits.get(type, Vector2(-99999, 99999))
		
		stats[type] = clamp(target_amount, limit.x, limit.y)
		
		if stats[type] != old_val:
			# 🎯 FIXED: Removed int() casting so floats pass seamlessly to the UI!
			resource_changed.emit(type, stats[type])
			resource_added.emit(type, stats[type] - old_val)

func add_resource(type: String, amount: float) -> void:
	if stats.has(type):
		set_resource(type, stats[type] + amount)

func spend_resource(type: String, amount: float) -> bool:
	if has_enough(type, amount):
		add_resource(type, -amount) 
		return true
	return false

func has_enough(type: String, amount: float) -> bool:
	if stats.has(type):
		return stats[type] >= amount
	return false


func get_resource(type: String) -> float:
	return float(stats.get(type, 0.0))


func get_amount(type: String) -> int:
	return int(stats.get(type, 0))
