extends Node2D
# Inside your world/level main script (e.g., main_world.gd)
func _ready() -> void:
	# Let everything initialize for one frame, then drop the loot randomly!
	await get_tree().process_frame
	
	if has_node("/root/ItemSpawner"): # If set up as an Autoload/Singleton
		get_node("/root/ItemSpawner").spawn_loot_on_map()
	else:
		# Or if you just attached it as a regular child node to your level manager
		$ItemSpawner.spawn_loot_on_map()
