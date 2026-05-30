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
