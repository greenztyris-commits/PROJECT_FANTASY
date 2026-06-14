extends Control
@onready var log_edit: LineEdit = %log_edit
@onready var loging: RichTextLabel = %loging
@onready var def: Label = $Panel/VBoxContainer/Label/def
@onready var dex: Label = $Panel/VBoxContainer/Label2/dex
@onready var warm: Label = $Panel/VBoxContainer/Label3/warm
@onready var encum: Label = $Panel/VBoxContainer/Label4/encum
@onready var fire: Label = $Panel/VBoxContainer2/Label5/fire
@onready var frost: Label = $Panel/VBoxContainer2/Label6/frost
@onready var rot: Label = $Panel/VBoxContainer2/Label7/rot
@onready var dark: Label = $Panel/VBoxContainer2/Label8/dark

@onready var panel: Panel = $Panel

var dragging = false
var offset = Vector2.ZERO
var is_forward: bool = false

func _on_resource_added(type: String, amount: int):
	log_message("+ %d %s" % [amount, type])
func _ready():
	StatManager.resource_changed.connect(armor_check)
	panel.visible = false
	log_edit.text_submitted.connect(_on_command_input_text_submitted)
	log_message("[color=yellow]System Initialized...[/color]")
	get_tree().node_added.connect(_on_node_added)
	

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("debug"):
		panel.visible = !panel.visible
		
# Function to add text to the ui
func log_message(text: String):
	if has_node("%ConsoleLog"): 
		loging.append_text("\n" + text)
	else:
		print("Console UI not found, but message was: ", text)
func _gui_input(event):
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				dragging = true
				offset = get_global_mouse_position() - global_position
			else:
				dragging = false
	if event is InputEventMouseMotion and dragging:
		global_position = get_global_mouse_position() - offset
		
func _on_command_input_text_submitted(new_text: String):
	var clean_text = new_text.strip_edges()
	if clean_text.is_empty(): 
		log_edit.hide()
		return
	
	log_message(">" + clean_text)
	process_command(clean_text.to_lower())
	
	log_edit.clear()
	#log_edit.hide()
func _on_node_added(node: Node):
	if node.name == "CommandInput":
		node.text_submitted.connect(_on_command_input_text_submitted)
		print("Reconnected to new CommandInput in new scene!")
	if node.name == "CommandInput":
		if not node.text_submitted.is_connected(_on_command_input_text_submitted):
			node.text_submitted.connect(_on_command_input_text_submitted)

func prepare_for_scene_change():
	if is_instance_valid(log_edit): 
		log_edit.release_focus()
		log_edit.hide()
		log_edit.clear()
#the command term
func process_command(cmd: String):
	match cmd:
		"steel_":
			SignalBoot.add_items_by_name.emit(["steel","wooden_handle"])
		"dex_100":
			SkillManager.add_resource("DEX",70)
		"remove_effect":
			SignalBoot.effect_remove.emit()
		"add_schematic":
			SignalBoot._add_recipe.emit()
		"dies":
			
			SignalBoot.player_dies.emit()
		"add_carrot":
			SignalBoot.add_items_by_name.emit(["carrot_soup"])
		"sdent":
			StatManager.spend_resource("hunger",100.0)
		"quit":
			#log_edit.release_focus()
			#var target_scene = "res://main/menu_ scene/menu_scene.tscn"
			#MainManager.switch_scene(target_scene)
			get_tree().quit()
			log_message("Switching to Menu...")
		
		_:
			log_message("[color=red]Unknown command.[/color]")



func _on_button_pressed() -> void:
	StatManager.add_resource("hunger",1000)
	StatManager.add_resource("thirst",1000)
	StatManager.add_resource("sanity",1000)
	StatManager.add_resource("stamina",1000)
	pass # Replace with function body.

func armor_check(type : String,amount: float):
	match type :
		"def":def.text =str(amount)
		"dex":dex.text = str(amount)
		"warm":warm.text = str(amount)
		"encum":encum.text = str(amount)
		"fire":fire.text = str(amount)
		"frost":frost.text = str(amount)
		"rot": rot.text = str(amount)
		"dark":dark.text = str(amount)
	pass

func _on_time_toggled(toggled_on: bool) -> void:
	is_forward = toggled_on
	
	if is_forward:
		print("gay")
		Engine.time_scale = 100.0
	else:
		Engine.time_scale = 1.0
	pass # Replace with function body.


func _on_food_pressed() -> void:
	SignalBoot.add_items_by_name.emit(["carrot_soup"])
	SignalBoot.add_items_by_name.emit(["meat_cook","peasent_shirt","peasent_pant","peasant_hat"])
	SignalBoot.add_items_by_name.emit(["steel_sword","steel_pick","steel_axe","hamer","saw"])
	
	pass # Replace with function body.
