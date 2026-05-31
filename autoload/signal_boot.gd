extends Node
signal on_run 
signal hour_pass
#item signal
signal item_removed(item_node: Node, source_inventory_data: InventoryData)
signal add_recipe_by_name(item_names: Array)
signal add_items_by_name(item_names: Array)
signal remove_item(item_node: Node)
#item type signal
signal eatable(value : bool)
signal wearable(value : bool)
signal collectable(value : bool)
signal weapon(value : bool)
signal interactable(value : bool)
#item node signal
signal able_to_eat(item: ItemData)
signal able_to_wear(item: ItemData)
signal able_to_inspect(item: ItemData)
signal able_to_weapon(item: ItemData)
signal able_to_press(item: ItemData)

#armor stst
signal equip_stat_applied(item_data: ItemData)
signal equip_stat_removed(item_data: ItemData)
signal item_selected_in_slot(slot_node: Node)
signal equip_item_from_slot(slot_node: Node)
# crafting signal
signal item_change
#add recipe
signal _add_recipe
