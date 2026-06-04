extends Node
signal on_run 
signal hour_pass
#item signal
signal item_removed(item_node: Node, source_inventory_data: InventoryData)
signal add_recipe_by_name(item_names: Array)
signal add_items_by_name(item_names: Array)
signal remove_item(item_node: Node)
signal building(items_name: Array)
#item type signal
signal interactable(value : bool)
#item node signal
signal able_to_press(item: ItemData)

	# Global trigger for full UI force updates
#armor stst
signal equip_stat_applied(item_data: ItemData)
signal equip_stat_removed(item_data: ItemData)
signal item_selected_in_slot(slot_node: Node)
signal equip_item_from_slot(slot_node: Node)
# crafting signal
signal item_change
signal request_ui_check
#add recipe
signal _add_recipe

signal recipe_unlocked(recipe_id: String)
signal building_selected(data: BuildingData)
var master_unlocked_recipes: Array[String] = [] 

func unlock_recipe_permanently(recipe_id: String) -> void:
	print("SignalBoot received global request to register: ", recipe_id)
	if not master_unlocked_recipes.has(recipe_id):
		master_unlocked_recipes.append(recipe_id)
		print("SignalBoot successfully appended recipe to cache. Current master list: ", master_unlocked_recipes)
		recipe_unlocked.emit(recipe_id)
	else:
		print("SignalBoot Note: ", recipe_id, " was already unlocked previously. Skipping registration.")
