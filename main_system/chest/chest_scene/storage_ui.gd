extends CanvasLayer
class_name StorageBoxUI

@onready var chest_grid_display: Inventory = $PanelContainer/Panel/Inventory
@onready var panel_container: PanelContainer = $PanelContainer

func _ready() -> void:
	if not is_in_group("storage_box_ui_layer"):
		add_to_group("storage_box_ui_layer")
	

	panel_container.hide()
	

	SignalBoot.open_chest.connect(open_storage)
	SignalBoot.close_chest.connect(close_storage)

func open_storage(chest_node: Node2D) -> void:
	if chest_grid_display and chest_node.chest_data:
		chest_grid_display.current_inventory_data = chest_node.chest_data
		chest_grid_display.populate_grid()
		
		panel_container.show() 
		self.visible = true
	else:
		print("⚠️ Error: Missing data connection parameters!")

func close_storage() -> void:
	if panel_container:
		panel_container.hide()
		print("🔒 PanelContainer hidden.")
