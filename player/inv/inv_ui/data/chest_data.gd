extends Resource
class_name ChestInventoryData

@export var items: Array[ItemData] = []
@export var slot_count: int = 9 

func _init():
	
	if items.size() != slot_count:
		items.resize(slot_count)
