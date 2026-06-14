extends Slot
class_name PassiveSlot

func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
	if not data is Slot:
		return false
		
	if data.perk == null:
		return false
			
	if self.slot_type != 0:
		if data.perk.target_equip_slot != self.slot_type:
			return false
			
	return true


func _drop_data(_pos: Vector2, origin_slot: Variant) -> void:
	if not origin_slot is Slot or origin_slot.perk == null:
		return
	SignalBoot.item_change.emit()
	get_tree().call_group("inventory_slots", "check")


## 🗑️ BUTTON ACTION HOOK: Call this function directly when pressing your Context Menu "Drop" button!
func drop_equipped_item_by_button() -> void:
	if not filled or perk == null:
		return
		
	
	var main_inv = get_tree().get_first_node_in_group("inventory_main")
	if main_inv and main_inv.current_inventory_data:
		var inv_data = main_inv.current_inventory_data
		var exact_idx = inv_data.items.find(perk)
		if exact_idx != -1:
			inv_data.items.remove_at(exact_idx)
			
	clear_slot()
	
	SignalBoot.item_change.emit()
	get_tree().call_group("inventory_slots", "check")
