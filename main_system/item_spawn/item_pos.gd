extends Marker2D
class_name ItemSpawnPoint

@export var spawn_category: String = "all" 


var current_spawned_item: Node = null

func _ready() -> void:
	add_to_group("map_spawn_points")

# 🔍 Checks if the point is empty and ready for a fresh item roll
func is_empty() -> bool:
	
	return current_spawned_item == null or not is_instance_valid(current_spawned_item)
