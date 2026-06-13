extends Node
signal resource_changed(type: String, amount: float)
signal resource_added(type: String, amount_gained: float)

var stats = {
	"hunger": 300,
	"thirst": 300,
	"stamina": 700,
	"sleepness":300,
	"sanity":300,
	"exp":0,
	#armor_stat
	"atk":0.0,
	"def": 0.0,
	"dex":0.0,
	"encum":0.0,
	"warm":0.0,
	"fire":0.0,
	"frost":0.0,
	"rot":0.0,
	"dark":0.0,
	"slash":0.0,
	"pierce":0.0,
	"blunt": 0.0,
	#health
	"health":0.0,
	"level": 0.0
}

var stat_limits = {
	"hunger": Vector2(0, 1000),
	"thirst": Vector2(0, 1000),
	"stamina": Vector2(0,1000),
	"exp": Vector2(0,2000),
	"sanity": Vector2(0,1000),
	"sleepness":Vector2(0,1000),
	"level": Vector2(0,400)

}

func add_resource(type: String, amount: float):
	if stats.has(type):
		var old_val = stats[type]
		
		var limit = stat_limits.get(type, Vector2(0, 99999))
		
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
