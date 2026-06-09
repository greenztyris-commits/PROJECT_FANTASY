extends PanelContainer
class_name Inventory

@export_dir var item_folder_path: String = "res://player/inv/inv_ui/item/"
@onready var item_grid:GridContainer = %GridContainer
@export var is_chest: bool = false
var current_inventory_data: InventoryData

func _ready() -> void:
	
	if current_inventory_data == null:
		current_inventory_data = InventoryData.new()
	
	add_to_group("inventory_main")
	SignalBoot.equip_item_from_slot.connect(_on_auto_equip_requested)
	SignalBoot.item_removed.connect(item_remove)
	SignalBoot.remove_item.connect(_perform_removal)
	SignalBoot.add_items_by_name.connect(items_res)

func set_inventory_data(data: InventoryData) -> void:
	current_inventory_data = data
	populate_grid()
func populate_grid() -> void:
	
	if not is_node_ready():
		await ready

	if item_grid == null:
		print("⚠️ Warning: populate_grid() aborted because item_grid is still null!")
		return
		
	if current_inventory_data == null:
		return
	var slots = item_grid.get_children()
	
	for slot in slots:
		if slot.has_method("clear_slot"):
			slot.clear_slot()

	for i in range(current_inventory_data.items.size()):
		var item_data = current_inventory_data.items[i]
		
		if i < slots.size():
			var target_slot = slots[i]
			if target_slot.has_method("visual_perk") and item_data != null:
				target_slot.visual_perk(item_data)
				
	get_tree().call_group("inventory_slots", "check")
func item_remove(item_names: Array) -> void:
	for item_name in item_names:
		remove_item_by_name(item_name)

func items_res(item_names: Array) -> void:
	for item_name in item_names:
		load_and_add_item(item_name)


func load_and_add_item(item_name: String) -> void:
	if item_grid == null:
		
		return
		
	var full_path = item_folder_path + item_name + ".tres"
	
	if not ResourceLoader.exists(full_path):
		
		return
		
	var item_data = load(full_path) as ItemData
	if not item_data:
		return
	if item_data.is_stackable:
		for slot in item_grid.get_children():
			if "filled" in slot and slot.filled and slot.perk:
				
				if slot.perk.resource_path == item_data.resource_path:
					
					if slot.amount < slot.perk.max_stack_size:
						
						if current_inventory_data:
							current_inventory_data.items.append(item_data)
						
						
						slot.add_to_stack(1)
						print("Stacked '", item_name, "' inside slot: ", slot.name, " (Total: ", slot.amount, ")")
						
						#SignalBoot.item_change.emit()
						get_tree().call_group("inventory_slots", "check")
						return 

	var found_empty_slot = false
	for slot in item_grid.get_children():
		if "filled" in slot and not slot.filled:
			if current_inventory_data:
				current_inventory_data.items.append(item_data)
			
			
			slot.visual_perk(item_data, 1)
			found_empty_slot = true
			
			
			SignalBoot.item_change.emit()
			
			break
			
	if not found_empty_slot:
		print("Inventory Full! Could not add: ", item_name)



func _on_auto_equip_requested(origin_slot: Node) -> void:
	if not origin_slot or origin_slot.perk == null:
		return
		
	var item_to_equip: ItemData = origin_slot.perk
	var target_slot_type: int = item_to_equip.target_equip_slot
	
	if target_slot_type == 0:
		print("This item has a Target Equip Slot of NONE. Cannot equip.")
		return
		
	var all_slots = get_tree().get_nodes_in_group("inventory_slots")
	
	
	
	for s in all_slots:
		if "slot_type" in s:
			print("  -> Slot Name: ", s.name, " | Slot Class: ", s.get_class(), " | slot_type ID value: ", s.slot_type)
		else:
			print("  -> WARNING: Non-slot node '", s.name, "' (Class: ", s.get_class(), ") is accidentally inside 'inventory_slots' group!")
	
	var destination_slot: Node = null
	for slot in all_slots:
		if "slot_type" in slot and slot.slot_type == target_slot_type:
			destination_slot = slot
			break

	if destination_slot == null:
		print("Group search failed. Running direct fallback .")
		destination_slot = _find_slot_by_type_recursive(self, target_slot_type)
			
	if destination_slot == null:
		print("Still could not find any designated equipment slot for type: ", target_slot_type)
		return
		

	var temp_perk = destination_slot.perk
	var temp_amount = destination_slot.amount
	
	destination_slot.visual_perk(origin_slot.perk, origin_slot.amount)
	
	if temp_perk != null:
		origin_slot.visual_perk(temp_perk, temp_amount)
	else:
		origin_slot.clear_slot()
		
	print("SUCCESS! Auto-equipped ", item_to_equip.item_name, " into ", destination_slot.name)
	SignalBoot.item_change.emit()


func _find_slot_by_type_recursive(current_node: Node, type_to_find: int) -> Node:
	if "slot_type" in current_node and current_node.slot_type == type_to_find:
		return current_node
	for child in current_node.get_children():
		var found = _find_slot_by_type_recursive(child, type_to_find)
		if found:
			return found
	return null

func remove_item_by_name(item_name: String) -> void:
	for slot in item_grid.get_children():
		if "filled" in slot and slot.filled and slot.perk:
			var actual_name = slot.perk.resource_path.get_file().get_basename()
			if actual_name == item_name:
				_crafting_removal(slot)
				return
	print("Item not found: ", item_name)


func _perform_removal(slot_node: Node, amount_to_remove: int = -1) -> void:
	if not slot_node or not ("filled" in slot_node):
		print("Error: Invalid slot node provided for removal.")
		return

	var item_data = slot_node.perk
	if current_inventory_data and item_data:
		
		var exact_array_index: int = current_inventory_data.items.find(item_data)
		if exact_array_index != -1:
			current_inventory_data.items.remove_at(exact_array_index)

	
	if "amount" in slot_node and amount_to_remove > 0:
		slot_node.amount -= amount_to_remove
		
		
		if slot_node.amount > 0:
			slot_node.update_slot_visuals()
			print("Subtracted ", amount_to_remove, " from slot. Remaining: ", slot_node.amount)
			SignalBoot.item_change.emit()
			get_tree().call_group("inventory_slots", "check")
			return 

	
	slot_node.clear_slot()
	SignalBoot.item_change.emit()
	get_tree().call_group("inventory_slots", "check")


func is_inventory_full(incoming_item_name: String) -> bool:
	if item_grid == null:
		return true


	var full_path = item_folder_path + incoming_item_name + ".tres"
	
	
	if not ResourceLoader.exists(full_path):
		return true
		
	var item_data = load(full_path) as ItemData
	if not item_data:
		return true


	if item_data.is_stackable:
		for slot in item_grid.get_children():
			if "filled" in slot and slot.filled and slot.perk:
				if slot.perk.resource_path == item_data.resource_path:
					if slot.amount < slot.perk.max_stack_size:
						return false

	for slot in item_grid.get_children():
		if "filled" in slot and not slot.filled:
			return false 

	
	return true

func _crafting_removal(slot_node: Node, amount_to_remove: int = -1) -> void:
	var item_data = slot_node.perk
	if current_inventory_data and item_data:
		current_inventory_data.items.erase(item_data)

	if "amount" in slot_node and amount_to_remove > 0:
		slot_node.amount -= amount_to_remove
		if slot_node.amount > 0:
			slot_node.update_slot_visuals()
			SignalBoot.item_change.emit()
			get_tree().call_group("inventory_slots", "check")
			return

	slot_node.clear_slot()
	SignalBoot.item_change.emit()
	get_tree().call_group("inventory_slots", "check")

func is_available(target_name: String) -> bool:
	if current_inventory_data == null:
		return false
	
	for item_data in current_inventory_data.items:
		if item_data:
			var internal_name = item_data.resource_path.get_file().get_basename()
			if internal_name == target_name:
				return true
	return false
