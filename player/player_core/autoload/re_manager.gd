extends Node

var player_scene_path: String = "res://player/player_core/player.tscn"
var death_scene_path: String = "res://player/player_core/player_system/dead_scene.tscn"  


var current_spawn_position: Vector2 = Vector2.ZERO

func show_death_screen() -> void:
	var death_scene = load(death_scene_path)
	if death_scene:
		var overlay = death_scene.instantiate()
		get_tree().current_scene.add_child(overlay)
	else:
		push_error("Error: Could not load Death Scene at " + death_scene_path)

func respawn_player() -> void:
	var old_uis = get_tree().get_nodes_in_group("player_ui") # 
	for ui in old_uis:
		print("🗑️ Removing leftover duplicate UI instance...")
		ui.queue_free()
		
	var old_main_inv = get_tree().get_first_node_in_group("inventory_main")
	if old_main_inv and old_main_inv.get_parent():
		var main_ui_canvas = old_main_inv.get_parent()
		if main_ui_canvas is CanvasLayer or main_ui_canvas.name.to_lower().contains("ui"):
			main_ui_canvas.queue_free()

	var player_scene = load(player_scene_path)
	if player_scene:
		var new_player = player_scene.instantiate()
		new_player.global_position = current_spawn_position
		
		get_tree().current_scene.add_child(new_player)
		print(" Respawn successful! New body positioned at: ", current_spawn_position)
		
		await get_tree().process_frame
		
		var main_inv = get_tree().get_first_node_in_group("inventory_main")
		if main_inv:
			main_inv.current_inventory_data = InventoryData.new()
			var max_slots = main_inv.inventory_size if "inventory_size" in main_inv else 16
			main_inv.current_inventory_data.items.resize(max_slots)
			
			if main_inv.has_method("populate_grid"):
				main_inv.populate_grid()
				
	else:
		push_error("Respawn System Fail: Could not find template file at " + player_scene_path)
	BodyManager.add_resource("torso",200)
	BodyManager.add_resource("head",200)
