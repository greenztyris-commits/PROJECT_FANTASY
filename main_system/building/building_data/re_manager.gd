extends Control
class_name resmanager
signal resource_changed(type: String, amount: float)
signal resource_added(type: String, amount_gained: float)
var stats = {
	#player_attribute
	"wood": 100,
	"stone":100,
	"scrap":100,
	"carrot_seed":10
	}


var stat_limits = {
	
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
