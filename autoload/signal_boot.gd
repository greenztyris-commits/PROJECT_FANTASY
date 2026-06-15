extends Node
@warning_ignore("unused_signal")
signal on_run 
@warning_ignore("unused_signal")
signal hour_pass
#effect remove
@warning_ignore("unused_signal")
signal effect_remove
#item signal
@warning_ignore("unused_signal")
signal item_removed(item_node: Node, source_inventory_data: InventoryData)
@warning_ignore("unused_signal")
signal add_recipe_by_name(item_names: Array)
@warning_ignore("unused_signal")
signal add_items_by_name(item_names: Array)
@warning_ignore("unused_signal")
signal remove_item(item_node: Node, amount_to_remove: int )
@warning_ignore("unused_signal")
signal building(items_name: Array)
#item type signal
@warning_ignore("unused_signal")
signal interactable(value : bool)
#item node signal
@warning_ignore("unused_signal")
signal able_to_press(item: ItemData)
#sound emit
#togg_chest loot
@warning_ignore("unused_signal")
signal open_chest(chest_node: Node2D)
@warning_ignore("unused_signal")
signal close_chest
#on player_dies
@warning_ignore("unused_signal")
signal player_dies
#effect
@warning_ignore("unused_signal")
signal DARK_add
@warning_ignore("unused_signal")
signal ROT_add
@warning_ignore("unused_signal")
signal FROST_add
@warning_ignore("unused_signal")
signal FIRE_add
#effect remove
@warning_ignore("unused_signal")
signal remove_dark
@warning_ignore("unused_signal")
signal remove_rot
@warning_ignore("unused_signal")
signal remove_frost
@warning_ignore("unused_signal")
signal remove_fire
#armor stst
@warning_ignore("unused_signal")
signal equip_stat_applied(item_data: ItemData)
@warning_ignore("unused_signal")
signal equip_stat_removed(item_data: ItemData)
@warning_ignore("unused_signal")
signal item_selected_in_slot(slot_node: Node)
@warning_ignore("unused_signal")
signal equip_item_from_slot(slot_node: Node)
# crafting signal
@warning_ignore("unused_signal")
signal item_change
@warning_ignore("unused_signal")
signal request_ui_check
#add recipe
@warning_ignore("unused_signal")
signal _add_recipe
#day night
@warning_ignore("unused_signal")
signal time_ambient_tint_changed(new_color: Color, exact_hour: float)
#varible
# Inside SignalBoot.gd
var active_stations: Array[String] = []

signal recipe_unlocked(recipe_id: String)
@warning_ignore("unused_signal")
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
