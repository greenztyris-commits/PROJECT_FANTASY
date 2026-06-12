extends Marker2D
class_name EntitySpawnPoint


@export var entity_tier: String = "animal" 

func _ready() -> void:
	add_to_group("entity_spawn_points")
