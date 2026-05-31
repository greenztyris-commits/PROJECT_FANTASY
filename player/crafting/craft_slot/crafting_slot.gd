extends PanelContainer

@onready var texture_rect: TextureRect = $TextureRect
@onready var highlight_panel: Panel = $Panel

var item: ItemData = null:
	set(value):
		item = value

		if is_node_ready():
			update_slot_visuals()

func _ready() -> void:
	SignalBoot.item_change.connect(check)
	update_slot_visuals()

func update_slot_visuals() -> void:
	if texture_rect:
		texture_rect.texture = item.texture if item else null
	check()

func enable(value: bool = true) -> bool:
	if highlight_panel:
		highlight_panel.visible = value 
	return value

func check() -> bool: 
	if item == null:
		enable(false)
		return true 
		
	var inv = get_tree().get_first_node_in_group("inventory_main")
	if inv == null:
		enable(false)
		return false
		
	var item_name = item.resource_path.get_file().get_basename()
	
	if inv.has_method("is_available"):
		var is_in_stock = inv.is_available(item_name)
		enable(is_in_stock)
		return is_in_stock 
	
	enable(false)
	return false
