extends Control

@onready var hunger_bar: ProgressBar = $Panel/VBoxContainer/hunger_bar
@onready var thirst_bar: ProgressBar = $"Panel/VBoxContainer/thirst-bar"
@onready var stamina_bar: ProgressBar = $Panel/VBoxContainer/stamina_bar
@onready var sanity_bar: ProgressBar = $Panel/VBoxContainer/sanity
@onready var sleepness_bar: ProgressBar = $Panel/VBoxContainer/sleepness_bar

# text_display
@onready var hunger_amount: Label = $Panel/VBoxContainer/hunger_bar/Label/hunger_amount
@onready var thirst_amount: Label = $"Panel/VBoxContainer/thirst-bar/Label2/thirst_amount"
@onready var stamina_amount: Label = $Panel/VBoxContainer/stamina_bar/Label3/stamina_amount
@onready var sanity_amount: Label = $Panel/VBoxContainer/sanity/Label/sanity_amount
@onready var sleepness_amount: Label = $Panel/VBoxContainer/sleepness_bar/Label/sleepness_amount
#display
@onready var inv: Control = $"../inv"
@onready var crafting_ui: Control = $"../CraftingUi"
@onready var skill_ui: CanvasLayer = $"../SkillUi"
@onready var building_ui: Control = $"../BuildingUi"

#stat add
var stamina_rate : float = 30.0
#stat spend
var hunger_rate : float = 2.0
var thirst_rate : float = 3.0
var sanity_rate : float = 1.0
var sleepness_rate: float = 3.0
func _ready() -> void:
	building_ui.visible = false
	skill_ui.visible = false
	crafting_ui.visible = false
	inv.visible = false
	on_start()
	StatManager.resource_changed.connect(update_ui)

func _process(delta: float) -> void:
	stat_add(delta)
	stat_spend(delta)
	stat_change()

func update_ui(type: String, amount: float) -> void:
	var amount_string := str(amount)
	
	match type:
		"hunger":
			hunger_bar.value = amount
			hunger_amount.text = amount_string
		"thirst":
			thirst_bar.value = amount
			thirst_amount.text = amount_string
		"stamina":
			stamina_bar.value = amount
			stamina_amount.text = amount_string
		"sanity":
			sanity_bar.value = amount
			sanity_amount.text = amount_string
		"sleepness":
			sleepness_bar.value = amount
			sleepness_amount.text = amount_string

func update_stat_color(stat_node: CanvasItem, value: float):
	if value < 100.0:
		stat_node.modulate = Color.RED
	elif value < 400.0 :
		stat_node.modulate = Color(0.756, 0.522, 0.0, 1.0)
	elif value < 700.0:
		stat_node.modulate = Color(0.411, 0.401, 0.0, 1.0)
	elif value >700.0 :
		stat_node.modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		stat_node.modulate = Color.WHITE

func stat_spend(delta : float)->void:
	StatManager.spend_resource("hunger",hunger_rate*delta)
	StatManager.spend_resource("thirst",thirst_rate*delta)
	StatManager.spend_resource("sleepness",sleepness_rate*delta)
	StatManager.spend_resource("sanity",sanity_rate*delta)
	

func stat_add(delta:float)->void:
	StatManager.add_resource("stamina",stamina_rate*delta)
	

func stat_change():
	var hunger = StatManager.get_amount("hunger") 
	var thirst = StatManager.get_amount("thirst")
	var sanity = StatManager.get_amount("sanity")
	var stamina = StatManager.get_amount("stamina")
	var sleep = StatManager.get_amount("sleepness")
	update_stat_color(hunger_bar,hunger)
	update_stat_color(thirst_bar,thirst)
	update_stat_color(sleepness_bar,sleep)
	update_stat_color(sanity_bar,sanity)
	update_stat_color(stamina_bar,stamina)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inv"):
		crafting_ui.visible = true
		inv.visible = true
		skill_ui.visible = false
		building_ui.visible= false
	if event.is_action_pressed("skill"):
		skill_ui.visible = true
		inv.visible = false
		crafting_ui.visible = false
		building_ui.visible= false
	if event.is_action("building"):
		building_ui.visible= true
		skill_ui.visible = false
		inv.visible = false
		crafting_ui.visible = false
		SignalBoot.request_ui_check.emit()



func on_start():
	var hunger = StatManager.get_amount("hunger") 
	var thirst = StatManager.get_amount("thirst")
	var sanity = StatManager.get_amount("sanity")
	var stamina = StatManager.get_amount("stamina")
	var sleep = StatManager.get_amount("sleepness")
	
	hunger_bar.value = hunger
	hunger_amount.text = str(hunger)
	thirst_bar.value =thirst
	thirst_amount.text = str(thirst)
	sanity_bar.value=sanity
	sanity_amount.text = str(sanity)
	stamina_bar.value = stamina
	stamina_amount.text = str(stamina)
	sleepness_bar.value = sleep
	sleepness_amount.text = str( sleep)
	
	


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed() and event.button_index == MOUSE_BUTTON_LEFT:
		inv.visible = false
		crafting_ui.visible = false
		skill_ui.visible = false
		building_ui.visible= false
	pass # Replace with function body.
