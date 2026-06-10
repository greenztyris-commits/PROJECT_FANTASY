extends Node
signal resource_changed(type: String, amount: float)
signal resource_added(type: String, amount_gained: float)
#just add the stat into the Var part the rest is work as intended 
var stats = {
	"head": 1000,
	"l_arm": 1000,
	"r_arm":1000,
	"torso": 1000,
	"l_leg": 1000,
	"r_leg":1000,
	
}

var stat_limits = {
	"head": Vector2(0,1000),
	"l_arm": Vector2(0,1000),
	"r_arm": Vector2(0,1000),
	"torso": Vector2(0,1000),
	"l_leg": Vector2(0,1000),
	"r_leg": Vector2(0,1000),

}

func add_resource(type: String, amount: float):
	if stats.has(type):
		var old_val = stats[type]
		
		var limit = stat_limits.get(type, Vector2(0, 99999))
		#the clamp doing it job is to make limit for the stat
		stats[type] = clamp(stats[type] + amount, limit.x, limit.y)
		
		if stats[type] != old_val:
			resource_changed.emit(type, int(stats[type]))
			resource_added.emit(type, int(stats[type] - old_val))
#this one just doing the bite back by add the negative amount 
func spend_resource(type: String, amount: float) -> bool:
	if has_enough(type, amount):
		add_resource(type, -amount) 
		return true
	return false

#this one is check the stat if it larger than the sudmit amount 
func has_enough(type: String, amount: float) -> bool:
	if stats.has(type):
		return stats[type] >= amount
	return false

func get_amount(type: String) -> int:
	return stats.get(type, 0)
