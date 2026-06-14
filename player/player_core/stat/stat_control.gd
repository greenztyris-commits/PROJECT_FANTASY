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
@onready var storage_ui: CanvasLayer = $"../storage_ui"
@onready var body: Control = $"../Body"
@onready var exp_: ProgressBar = $Panel/Panel/exp

#togg
var is_box : bool = false
#stat add
var stamina_rate : float = 30.0
#stat spend
var hunger_rate : float = 2.0
var thirst_rate : float = 3.0
var sanity_rate : float = 1.0
var sleepness_rate: float = 3.0
func _ready() -> void:
	SignalBoot.open_chest.connect(func(_chest_node): 
		is_box = true
		inv.visible = true 
		storage_ui.visible = true
	)
	SignalBoot.close_chest.connect(func(): 
		is_box = false
		storage_ui.visible = false
		inv.visible = false
	)
	body.visible = false
	building_ui.visible = false
	skill_ui.visible = false
	crafting_ui.visible = false
	inv.visible = false
	storage_ui.visible = false 
	
	on_start()
	StatManager.resource_changed.connect(_on_stat_changed)
	SignalBoot.hour_pass.connect(player_imunity)
	StatManager.resource_changed.connect(update_ui)
	_update_xp_bar_bounds()

func _process(delta: float) -> void:
	stat_add(delta)
	stat_spend(delta)
	stat_change()
	player_healing(delta)

func update_ui(type: String, amount: float) -> void:
	var rounded_amount := int(roundf(amount))
	var amount_string := str(rounded_amount)
	
	match type:
		"hunger":
			hunger_bar.value = rounded_amount
			hunger_amount.text = amount_string
		"thirst":
			thirst_bar.value = rounded_amount
			thirst_amount.text = amount_string
		"stamina":
			stamina_bar.value = rounded_amount
			stamina_amount.text = amount_string
		"sanity":
			sanity_bar.value = rounded_amount
			sanity_amount.text = amount_string
		"sleepness":
			sleepness_bar.value = rounded_amount
			sleepness_amount.text = amount_string


func player_imunity():
	var limbs = ["head", "torso", "l_arm", "r_arm", "l_leg", "r_leg"]
	for limb in limbs:
		if BodyManager.get_amount(limb)>999:
			SignalBoot.effect_remove.emit()


func player_healing(delta: float):
	var limbs = ["head", "torso", "l_arm", "r_arm", "l_leg", "r_leg"]
	#spend
	for limb in limbs:
		if BodyManager.get_amount(limb)<=999:
			StatManager.spend_resource("hunger",2*delta)
			StatManager.spend_resource("thirst",2*delta)
			StatManager.spend_resource("stamina",2*delta)
			BodyManager.add_resource(limb,1*delta)
		

func _on_stat_changed(type: String, _new_amount: float) -> void:
	# If either the current experience points or the base level changes, refresh the bar
	if type == "exp" or type == "level":
		_update_xp_bar_bounds()

func _update_xp_bar_bounds() -> void:
	var player = get_tree().get_first_node_in_group("player")
	if not player: return
	
	# 🎯 Fetch current XP points
	var current_xp = StatManager.get_amount("exp")
	
	# 📈 Fetch the dynamic, scaling target limit from your player script calculation
	var required_xp = 1000.0 # Safety fallback
	if player.has_method("get_required_xp_for_next_level"):
		required_xp = player.get_required_xp_for_next_level()
	
	# Update the UI Control node's internal tracking values
	$Panel/Panel/exp.max_value = required_xp
	$Panel/Panel/exp.value = current_xp
	
	# Optional: Update text overlay if you have a Label node child on your b
	if has_node("Label"):
		get_node("Label").text = str(int(current_xp)) + " / " + str(int(required_xp)) + " XP"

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
	# 🎒 INVENTORY MENU TOGGLE
	if event.is_action_pressed("inv"):
		var current_state = inv.visible
		inv.visible = not current_state
		crafting_ui.visible = not current_state
		body.visible = false
		skill_ui.visible = false
		building_ui.visible = false
		storage_ui.visible = false
		

	elif event.is_action_pressed("skill"):
		var current_state = skill_ui.visible
		skill_ui.visible = not current_state
		inv.visible = false
		crafting_ui.visible = false
		building_ui.visible = false
		storage_ui.visible = false
		body.visible = false
		if is_box: SignalBoot.close_chest.emit()


	elif event.is_action_pressed("building"):
		var current_state = building_ui.visible
		building_ui.visible = not current_state
		skill_ui.visible = false
		inv.visible = false
		crafting_ui.visible = false
		storage_ui.visible = false
		body.visible = false
		if is_box: SignalBoot.close_chest.emit()
		
		if building_ui.visible:
			SignalBoot.request_ui_check.emit()
		


	elif event.is_action_pressed("interact"):
		
		if is_box and storage_ui.visible:
			SignalBoot.close_chest.emit()
			print("🔒 Storage Box closed via master control input key.")
	
	elif  event.is_action_pressed("physical"):
		var current_state = body.visible
		body.visible = not current_state
		building_ui.visible = false
		skill_ui.visible = false
		inv.visible = false
		crafting_ui.visible = false
		storage_ui.visible = false
		if is_box: SignalBoot.close_chest.emit()
		
		if building_ui.visible:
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
