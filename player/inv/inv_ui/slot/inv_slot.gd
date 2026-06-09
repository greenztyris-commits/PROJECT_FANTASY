extends PanelContainer
class_name Slot

@export var perk: ItemData:
	set(value):
		perk = value
		if perk:
			process_data(perk)
		else:
			reset_item_types()

@onready var label: Label = $TextureRect/Label
@onready var texture_rect: TextureRect = $TextureRect

# item_type toggles
var is_glow : bool = false
var is_collectable : bool = false
var is_food : bool = false
var is_weapon: bool = false
var is_wearable: bool = false
var is_drag : bool = false

@export_enum("NONE:0","HEAD:1","BODY:2","LEG:3","ARM:4", "ACTIVE:5") var slot_type : int
var amount: int = 0
var filled : bool = false

func _ready() -> void:
	if perk is ItemData:
		visual_perk(perk, amount if amount > 0 else 1)
	else:
		clear_slot()

func add_to_stack(quantity: int = 1) -> void:
	amount += quantity
	update_slot_visuals()

func visual_perk(new_perk: ItemData, starting_amount: int = 1) -> void:
	if slot_type != 0 and filled and perk != null:
		SignalBoot.equip_stat_removed.emit(perk)
		
	perk = new_perk
	amount = starting_amount
	filled = true
	update_slot_visuals()
	if perk:
		process_data(perk)
		if slot_type != 0:
			SignalBoot.equip_stat_applied.emit(perk)

func clear_slot() -> void:
	if slot_type != 0 and filled and perk != null:
		SignalBoot.equip_stat_removed.emit(perk)
		
	perk = null
	amount = 0
	label.text = ""
	texture_rect.texture = null
	filled = false
	set_selection_glow(false)
	reset_item_types()

func update_slot_visuals() -> void:
	if perk == null:
		clear_slot()
		return
		
	texture_rect.texture = perk.texture
	
	if perk.is_stackable and amount > 1:
		label.text = "x" + str(amount)
	else:
		label.text = "" 

func reset_item_types() -> void:
	is_weapon = false
	is_collectable = false
	is_wearable = false
	is_food = false
	is_drag = false


func process_data(data: ItemData) -> void:
	if not data:
		return
	reset_item_types()
	match data.ItemType:
		ItemData.item_type.WEAPON:
			is_weapon = true
		ItemData.item_type.FOOD:
			is_food = true
		ItemData.item_type.CLOTHES, ItemData.item_type.ARMOR:
			is_wearable = true
		ItemData.item_type.COLLECTABLE:
			is_collectable = true



func _get_drag_data(_at_position):
	if not filled or perk == null:
		return null 
	set_selection_glow(false)
	set_drag_preview(get_preview())
	is_drag = true
	return self

func _can_drop_data(_pos, data) -> bool:
	if not data is Slot:
		return false
	if data.perk == null:
		return false
		
	if self.slot_type != 0: 
		if data.perk.target_equip_slot != self.slot_type:
			return false
			
	if self.slot_type == 0 and data.slot_type != 0:
		if self.perk != null:
			if self.perk.target_equip_slot != data.slot_type:
				return false

	return true

func _drop_data(_pos: Vector2, data: Variant) -> void:
	var origin_slot = data as Slot
	if not origin_slot: 
		return 

	if origin_slot == self:
		is_drag = false
		return
	var my_inventory = get_parent().get_parent() as Inventory
	var origin_inventory = origin_slot.get_parent().get_parent() as Inventory

	if origin_slot.perk and self.perk and origin_slot.perk.resource_path == self.perk.resource_path and self.perk.is_stackable:
		var total_items = self.amount + origin_slot.amount
		var max_capacity = self.perk.max_stack_size
		
		if total_items <= max_capacity:
			self.add_to_stack(origin_slot.amount)
			origin_slot.clear_slot()
			
			if origin_inventory and origin_inventory.current_inventory_data:
				origin_inventory.current_inventory_data.items[origin_slot.get_index()] = null
		else:
			var room_left = max_capacity - self.amount
			self.amount = max_capacity
			self.update_slot_visuals()
			origin_slot.amount -= room_left
			origin_slot.update_slot_visuals()
		
		if my_inventory and my_inventory.current_inventory_data:
			my_inventory.current_inventory_data.items[self.get_index()] = self.perk
		return


	var temp_perk = self.perk
	var temp_amount = self.amount 
	

	if origin_slot.perk != null:
		visual_perk(origin_slot.perk, origin_slot.amount)
	else:
		clear_slot()

	if temp_perk != null:
		origin_slot.visual_perk(temp_perk, temp_amount)
	else:
		origin_slot.clear_slot()


	if my_inventory and my_inventory.current_inventory_data:
		my_inventory.current_inventory_data.items[self.get_index()] = self.perk
		
	if origin_inventory and origin_inventory.current_inventory_data:
		origin_inventory.current_inventory_data.items[origin_slot.get_index()] = origin_slot.perk

	origin_slot.is_drag = false
	is_drag = false
	print("💾 Grid data synchronized between panels.")

func set_selection_glow(glow_on: bool) -> void:
	is_glow = glow_on
	if is_glow:
		modulate = Color(2.0, 2.0, 2.0, 1.0) 
	else:
		modulate = Color(1.0, 1.0, 1.0, 1.0) 

func get_preview() -> Control:
	var preview_control = Control.new()
	var preview_texture = TextureRect.new()
	preview_texture.texture = texture_rect.texture
	preview_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_texture.size = Vector2(40, 40)
	preview_texture.position = -preview_texture.size / 2
	preview_control.add_child(preview_texture)
	return preview_control



func _on_texture_rect_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		is_drag = false 
		
		
		get_tree().call_group("inventory_slots", "set_selection_glow", false)
		
		if filled and perk != null:
			
			set_selection_glow(true)
			
			SignalBoot.able_to_press.emit(self)
			SignalBoot.item_selected_in_slot.emit(self)
			
			var is_interactable = is_food or is_collectable or is_weapon or is_wearable
			SignalBoot.interactable.emit(is_interactable)
		else:
			
			set_selection_glow(false)
			
			SignalBoot.able_to_press.emit(null)
			SignalBoot.item_selected_in_slot.emit(null)
			SignalBoot.interactable.emit(false)
		


func _on_mouse_entered() -> void:
	if not is_glow:
		modulate = Color(1.4, 1.4, 1.4, 1.0)

func _on_mouse_exited() -> void:
	
	if not is_glow:
		modulate = Color(1.0, 1.0, 1.0, 1.0)
