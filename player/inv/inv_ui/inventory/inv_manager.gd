extends Control

@onready var wear: Button = $Panel/Panel2/VBoxContainer/wear
@onready var inspect: Button = $Panel/Panel2/VBoxContainer/inspect
@onready var eat: Button = $Panel/Panel2/VBoxContainer/eat
@onready var drop: Button = $Panel/Panel2/VBoxContainer/drop
@onready var panel_2: Panel = $Panel/Panel2

# 📦 PRELOAD SCENE FROM STEP 1
const DROPPED_ITEM_SCENE = preload("res://player/inv/world_item.tscn")

var current_item_node: Node = null
var item_data: ItemData = null

func _ready() -> void:
	hide_all_context_buttons()
	
	# Signal bindings
	SignalBoot.item_selected_in_slot.connect(_on_any_item_selected)
	SignalBoot.interactable.connect(ui_toggle)
	SignalBoot.able_to_press.connect(_on_food_item_received)
	SignalBoot.equip_stat_applied.connect(_on_equip_applied)
	SignalBoot.equip_stat_removed.connect(_on_equip_removed)
	
	# UI element action bindings
	

func _on_any_item_selected(slot_node: Node) -> void:
	if slot_node == null or slot_node.perk == null:
		current_item_node = null
		item_data = null
		hide_all_context_buttons()
		return
		
	current_item_node = slot_node
	item_data = slot_node.perk
	
	inspect.visible = true
	drop.visible = true
	panel_2.visible = true
	
	match item_data.ItemType:
		ItemData.item_type.FOOD:
			eat.visible = true
			wear.visible = false
			
		ItemData.item_type.WEAPON:
			eat.visible = false
			wear.visible = true
			
		ItemData.item_type.CLOTHES, ItemData.item_type.ARMOR:
			eat.visible = false
			wear.visible = true
			
		ItemData.item_type.COLLECTABLE:
			eat.visible = false
			wear.visible = false

func ui_toggle(value: bool) -> void:
	eat.disabled = !value
	wear.disabled = !value
	inspect.disabled = !value
	drop.disabled = !value

func _on_food_item_received(item: Node) -> void:
	if item == null:
		current_item_node = null
		item_data = null
		hide_all_context_buttons() 
		return
		
	current_item_node = item
	item_data = item.perk if "perk" in item else item.get("data") 
	
	if item_data:
		update_context_menu_visibility(item_data)

func _on_equip_applied(item: ItemData) -> void:
	StatManager.add_resource("def", item.DEF)
	StatManager.add_resource("fire", item.FIRE)
	StatManager.add_resource("frost", item.FROST)
	StatManager.add_resource("rot", item.ROT)
	StatManager.add_resource("dex", item.DEX)
	StatManager.add_resource("dark", item.DARK)
	StatManager.add_resource("warm", item.WARM)
	StatManager.add_resource("encum", item.EMCUM)
	StatManager.add_resource("atk",item.ATK)
	StatManager.add_resource("slash", item.SLASH)
	StatManager.add_resource("pierce", item.PIERCE)
	StatManager.add_resource("blunt", item.BLUNT)
	

	
	

func _on_equip_removed(item: ItemData) -> void:
	StatManager.spend_resource("def", item.DEF)
	StatManager.spend_resource("fire", item.FIRE)
	StatManager.spend_resource("frost", item.FROST)
	StatManager.spend_resource("rot", item.ROT)
	StatManager.spend_resource("dex", item.DEX)
	StatManager.spend_resource("dark", item.DARK)
	StatManager.spend_resource("warm", item.WARM)
	StatManager.spend_resource("encum", item.EMCUM)
	StatManager.spend_resource("atk",item.ATK)
	StatManager.spend_resource("slash", item.SLASH)
	StatManager.spend_resource("pierce", item.PIERCE)
	StatManager.spend_resource("blunt", item.BLUNT)

func food_effect_terminal(item: ItemData):
	if not item: return
	StatManager.add_resource("hunger", item.HUNGER)
	StatManager.add_resource("thirst", item.THISRT)
	StatManager.add_resource("stamina", item.STAMINA)
	StatManager.add_resource("sanity", item.SANITY)
	StatManager.add_resource("sleepness", item.SLEEPNESS)

func update_context_menu_visibility(data: ItemData) -> void:
	inspect.visible = true
	drop.visible = true
	
	match data.ItemType:
		ItemData.item_type.FOOD:
			eat.visible = true
			wear.visible = false
			panel_2.visible = true
		ItemData.item_type.WEAPON, ItemData.item_type.CLOTHES, ItemData.item_type.ARMOR:
			eat.visible = false
			wear.visible = true
			panel_2.visible = true

func hide_all_context_buttons() -> void:
	panel_2.visible = false
	eat.visible = false
	wear.visible = false
	inspect.visible = false
	drop.visible = false




func _on_drop_pressed() -> void:
	if not current_item_node or not item_data: return
	
	print("Dropping item onto the floor: ", item_data.item_name)
	
	# 1. Spawn the item on the floor (your original perfect code)
	var world_item = DROPPED_ITEM_SCENE.instantiate()
	world_item.item_data = item_data
	
	var player = get_tree().get_first_node_in_group("player") 
	if player:
		world_item.global_position = player.global_position
	else:
		world_item.global_position = global_position 
		
	get_tree().current_scene.add_child(world_item)
	
	# 2. 🎛️ SMART ROUTING REMOVAL:
	# Check if the node we are dropping from is your specialized equipment/passive slot class
	if current_item_node is PassiveSlot:
		# Let the equipment slot clean up its own internal data, stats, and graphics in 1 step!
		current_item_node.drop_equipped_item_by_button()
	else:
		# If it's a regular grid slot, send it down the standard global line safely
		SignalBoot.remove_item.emit(current_item_node, 1)
	
	# 3. Reset the context menu UI state
	_on_food_item_received(null)
func use_consumable_item(item_name: String) -> void:
	var body_ui = get_tree().get_first_node_in_group("body_ui_group")
	
	if body_ui == null:
		print("❌ Cannot find body_ui_group to apply item effects!")
		return
		
	match item_name:
		"antidote", "charcoal_tablets":
			if body_ui.has_method("remove_status"):
				body_ui.remove_status("poison") 
				
		"medkit", "bandage":
			if body_ui.has_method("remove_status"):
				body_ui.remove_status("bleeding")
				body_ui.remove_status("broken_bone")
				
			if body_ui.has_method("add_status"):
				body_ui.add_status("full_recovery") 
				
		"antibiotics":
			if body_ui.has_method("remove_status"):
				body_ui.remove_status("infection")

func _on_eat_pressed() -> void:
	if not current_item_node or not item_data:
		print("No valid item node or data found to eat!")
		return
	print("gay")
	var saved_food_stats: ItemData = item_data
	
	var clean_item_name = saved_food_stats.item_name.to_lower()
	use_consumable_item(clean_item_name)
	
	# Consume item and update standard baseline metrics (Hunger/Thirst)
	SignalBoot.remove_item.emit(current_item_node,1)
	food_effect_terminal(saved_food_stats)
	
	print("Player consumed 1 x ", saved_food_stats.item_name)
	
	if current_item_node and "amount" in current_item_node and current_item_node.amount > 0:
		update_context_menu_visibility(saved_food_stats) 
		
	else:
		_on_food_item_received(null)

func _on_wear_pressed() -> void:
	if not current_item_node or not item_data:
		return
		
	print("Auto-equipping item: ", item_data.item_name)
	SignalBoot.equip_item_from_slot.emit(current_item_node)
	_on_food_item_received(null)

func _on_inspect_pressed() -> void:
	if not item_data: return
	print("Item Name: ", item_data.item_name)
