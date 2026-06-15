extends Node2D
@onready var world_tint_overlay: CanvasModulate = $CanvasModulate
func _ready() -> void:
	SignalBoot.add_items_by_name.emit(["hammer"])
	SignalBoot.time_ambient_tint_changed.connect(_on_world_tint_updated)
	await get_tree().process_frame
	
	
	if has_node("/root/ItemSpawner"): 
		get_node("/root/ItemSpawner").spawn_loot_on_map()
	elif has_node("ItemSpawner"):
		# Runs if it's attached as a regular local child node to this level
		$ItemSpawner.spawn_loot_on_map()
		
	if has_node("/root/EntitySpawner"):
		get_node("/root/EntitySpawner").spawn_entities_on_map()
	elif has_node("EntitySpawner"):
		$EntitySpawner.spawn_entities_on_map()


func _on_world_tint_updated(new_color: Color, exact_hour: float) -> void:
	if is_instance_valid(world_tint_overlay):
		world_tint_overlay.color = new_color
		
	if exact_hour >= 20.0:
		pass
