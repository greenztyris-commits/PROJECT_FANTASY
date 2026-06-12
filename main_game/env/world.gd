extends Node2D

func _ready() -> void:
	# ⏳ Let everything initialize for one frame, then drop the loot randomly!
	await get_tree().process_frame
	
	# 📦 ITEM SPAWNING LAYER
	if has_node("/root/ItemSpawner"): 
		get_node("/root/ItemSpawner").spawn_loot_on_map()
	elif has_node("ItemSpawner"):
		# Runs if it's attached as a regular local child node to this level
		$ItemSpawner.spawn_loot_on_map()
		
	# 💀 ENTITY/ENEMY SPAWNING LAYER
	if has_node("/root/EntitySpawner"):
		get_node("/root/EntitySpawner").spawn_entities_on_map()
	elif has_node("EntitySpawner"):
		# 🛠️ FIXED: Changed from $"/root/..." to local child syntax ($EntitySpawner)
		$EntitySpawner.spawn_entities_on_map()
