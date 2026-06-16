extends Control

@onready var point: Label = $point_level/Label/point
@onready var level: Label =$point_level/Label2/level

@onready var stri: Label = $Panel/stat/VBoxContainer/Label/str
@onready var dex: Label = $Panel/stat/VBoxContainer/Label2/dex
@onready var inte: Label = $Panel/stat/VBoxContainer/Label3/int
@onready var per: Label = $Panel/stat/VBoxContainer/Label4/per
@onready var loot: Label = $Panel/stat/VBoxContainer/Label5/loot
@onready var lock: Label = $Panel/stat/VBoxContainer/Label6/lock
@onready var stl: Label = $Panel/stat/VBoxContainer/Label7/stl
@onready var health: Label = $Panel/stat/display/resitance_and_stat/Label/health
@onready var stamina: Label = $Panel/stat/display/resitance_and_stat/Label2/stamina
@onready var fire: Label = $Panel/stat/display/resitance_and_stat/Label3/fire
@onready var frost: Label = $Panel/stat/display/resitance_and_stat/Label4/frost
@onready var rot: Label = $Panel/stat/display/resitance_and_stat/Label5/rot
@onready var dark: Label = $Panel/stat/display/resitance_and_stat/Label6/dark
@onready var pierce: Label = $Panel/stat/display/resitant/Label/pierce
@onready var slash: Label = $Panel/stat/display/resitant/Label2/slash
@onready var blunt: Label = $Panel/stat/display/resitant/Label3/blunt
@onready var crt_change: Label = $Panel/stat/VBoxContainer2/Label4/crt_change
@onready var spell: Label = $Panel/stat/VBoxContainer2/Label5/spell
@onready var crt_damage: Label = $Panel/stat/VBoxContainer2/Label7/crt_damage
@onready var def: Label = $Panel/stat/display/resitant/Label4/def
@onready var encum: Label = $Panel/stat/display/resitant/Label5/encum
@onready var warm: Label = $Panel/stat/display/resitant/Label6/warm
@onready var dexity: Label = $Panel/stat/display/resitance_and_stat/Label7/dexity
@onready var posion: Label = $Panel/stat/display/resitant/Label7/posion
@onready var defense: Label = $Panel/stat/display/resitance_and_stat/Label8/defense
@onready var perk: Label = $point_level/Label3/perk
@onready var atack: Label = $Panel/stat/display/resitant/Label8/atack


#  BUTTON TOGGLES 
@onready var add_str: Button = $Panel/stat/VBoxContainer/Label/add_str
@onready var add_dex: Button = $Panel/stat/VBoxContainer/Label2/add_dex
@onready var add_int: Button = $Panel/stat/VBoxContainer/Label3/add_int
@onready var add_perc: Button = $Panel/stat/VBoxContainer/Label4/add_perc
@onready var add_looting: Button = $Panel/stat/VBoxContainer/Label5/add_looting
@onready var add_lock_pick: Button = $Panel/stat/VBoxContainer/Label6/add_lock_pick
@onready var add_stealth: Button = $Panel/stat/VBoxContainer/Label7/add_stealth
@onready var add_crt_change: Button = $Panel/stat/VBoxContainer2/Label4/add_crt_change
@onready var add_spell_casting: Button = $Panel/stat/VBoxContainer2/Label5/add_spell_casting
@onready var add_crt_damage: Button = $Panel/stat/VBoxContainer2/Label7/add_crt_damage

#PERK CATEGORY BUTTONS 
@onready var skill: Button = $Panel/skill_panel/skill
@onready var survival: Button = $Panel/skill_panel/survival
@onready var fight: Button = $Panel/skill_panel/fight
@onready var crafting_: Button = $Panel/skill_panel/crafting

#  STAT DISPLAY SYSTEM 
const SKILL_RESOURCE_PATH = "res://player/skill/skill_res/"
const SKILL_PERK_SCENE = preload("res://player/skill/skill_slot/skill_perk.tscn")
@export var skill_data: skillResource
@onready var v_box_container: GridContainer = $Panel/PanelContainer/ScrollContainer/VBoxContainer
var is_availabe : bool = false

@export var recipe_ar: Array[Resource] = []

var current_skill_points: int = 0
var current_perk_points: int = 0 



func _ready() -> void: 
	StatManager.resource_changed.connect(stat_display)
	SkillManager.resource_changed.connect(point_display)
	
	add_str.pressed.connect(_on_add_str_pressed)
	add_dex.pressed.connect(_on_add_dex_pressed)
	add_int.pressed.connect(_on_add_int_pressed)
	add_perc.pressed.connect(_on_add_perc_pressed)
	add_looting.pressed.connect(_on_add_looting_pressed)
	add_lock_pick.pressed.connect(_on_add_lock_pick_pressed)
	add_stealth.pressed.connect(_on_add_stealth_pressed)
	add_crt_change.pressed.connect(_on_add_crt_change_pressed)
	add_spell_casting.pressed.connect(_on_add_spell_casting_pressed)
	add_crt_damage.pressed.connect(_on_add_crt_damage_pressed)
	
	# Connect tree panels
	skill.pressed.connect(_on_skill_pressed)
	survival.pressed.connect(_on_survival_pressed)
	fight.pressed.connect(_on_fight_pressed)
	crafting_.pressed.connect(_on_crafting_pressed)



func point_display(type: String, amount: int) -> void:
	match type:
		"point":
			current_skill_points = amount
			point.text = str(amount)
			_update_stat_button_states()
			
		
		
		"perk": 
			
			current_perk_points = amount
			perk.text = str(amount)
			_update_perk_tree_button_states()
		
		# DISPLAY SKILL STAT
		"STR": stri.text = str(amount)
		"DEX": dex.text = str(amount)
		"INT": inte.text = str(amount)
		"LOCK": lock.text = str(amount)
		"LOOT": loot.text = str(amount)
		"SPELL": spell.text = str(amount)
		"CRT_CH": crt_change.text = str(amount)
		"CRT_DM": crt_damage.text = str(amount)
		"PER": per.text = str(amount)
		"STL": stl.text = str(amount)
		"POS": posion.text = str(amount)




func stat_display(type: String, amount: float) -> void:
	match type: 
		"slash":slash.text = str(amount)
		"blunt": blunt.text = str(amount)
		"pierce":pierce.text = str(amount)
		"atk": atack.text = str(amount)
		"def": defense.text = str(amount)
		"fire": fire.text = str(amount)
		"frost": frost.text = str(amount)
		"rot": rot.text = str(amount)
		"dark": dark.text = str(amount)
		"def": def.text = str(amount)
		"dex": dexity.text = str(amount)
		"encum": encum.text = str(amount)
		"warm": warm.text = str(amount)
		"level": level.text = str(amount)



func _update_stat_button_states() -> void:
	var buttons_disabled: bool = (current_skill_points <= 0)
	
	var stat_buttons: Array[Button] = [
		add_str, add_dex, add_int, add_perc, 
		add_looting, add_lock_pick, add_stealth, 
		add_crt_change, add_spell_casting, add_crt_damage
	]
	
	for btn in stat_buttons:
		if btn:
			btn.disabled = buttons_disabled


func _update_perk_tree_button_states() -> void:
	var perk_buttons_disabled: bool = (current_perk_points <= 0)
	
	var tree_buttons: Array[Button] = [
		skill, survival, fight, crafting_
	]
	
	for btn in tree_buttons:
		if btn:
			btn.disabled = perk_buttons_disabled

func _on_add_str_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_skill_points > 0:
		SkillManager.spend_resource("point", 1)
		SkillManager.add_resource("STR", 1) 
		StatManager.add_resource("blunt", 2)

func _on_add_dex_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_skill_points > 0:
		SkillManager.spend_resource("point", 1)
		SkillManager.add_resource("DEX", 1)
		

func _on_add_int_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_skill_points > 0:
		SkillManager.spend_resource("point", 1)
		SkillManager.add_resource("INT", 1)

func _on_add_perc_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_skill_points > 0:
		SkillManager.spend_resource("point", 1)
		SkillManager.add_resource("PER", 1)

func _on_add_looting_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_skill_points > 0:
		SkillManager.spend_resource("point", 1)
		SkillManager.add_resource("LOOT", 1)

func _on_add_lock_pick_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_skill_points > 0:
		SkillManager.spend_resource("point", 1)
		SkillManager.add_resource("LOCK", 1)

func _on_add_stealth_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_skill_points > 0:
		SkillManager.spend_resource("point", 1)
		SkillManager.add_resource("STL", 1)

func _on_add_crt_change_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_skill_points > 0:
		SkillManager.spend_resource("point", 1)
		SkillManager.add_resource("CRT_CH", 1)

func _on_add_spell_casting_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_skill_points > 0:
		SkillManager.spend_resource("point", 1)
		SkillManager.add_resource("SPELL", 1)

func _on_add_crt_damage_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_skill_points > 0:
		SkillManager.spend_resource("point", 1)
		SkillManager.add_resource("CRT_DM", 1)




func _on_skill_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_perk_points > 0:
		add_skill("skill_1")
		skill.disabled = true

func _on_survival_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_perk_points > 0:
		add_skill("survivor_1") 
		survival.disabled = true

func _on_fight_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_perk_points > 0:
		add_skill("fighting_1")
		fight.disabled = true

func _on_crafting_pressed() -> void:
	SfxManager.play_ui_sound("ui_click")
	if current_perk_points > 0:
		add_skill("crafting_1")
		crafting_.disabled = true


func cost_terminal(perk_res: skillResource) -> bool:
	if perk_res == null: 
		return false
	var cost = perk_res.get("cost") if "cost" in perk_res else 1
	
	if current_perk_points >= cost:
		SkillManager.spend_resource("perk", cost)
		return true
	
	print("Cannot unlock perk! Missing necessary unspent perk points.")
	return false


func effect_terminal(new_perk: skillResource):
	if new_perk == null: return
	skill_data = new_perk
	var sl = new_perk.SLASH
	var pir = new_perk.PIERCE
	var blnt = new_perk.BLUNT
	var fir = new_perk.FIRE
	var fro = new_perk.FROST
	var dak = new_perk.DARK
	var rt = new_perk.ROT
	var pos = new_perk.POS
	
	StatManager.add_resource("slash", sl)
	StatManager.add_resource("pierce", pir)
	StatManager.add_resource("blunt", blnt)
	StatManager.add_resource("fire", fir)
	StatManager.add_resource("frost", fro)
	StatManager.add_resource("dark", dak)
	StatManager.add_resource("rot", rt)
	SkillManager.add_resource("POS", pos)


func add_skill(resource_name: String):
	if v_box_container == null: return
	
	for existing_perk in get_tree().get_nodes_in_group("active_perks"):
		if existing_perk.get_meta("skill_id") == resource_name:
			return 
	
	var full_path = SKILL_RESOURCE_PATH + resource_name + ".tres"
	var loaded_skill_data = load(full_path) as skillResource
	
	if loaded_skill_data:
		if cost_terminal(loaded_skill_data):
			effect_terminal(loaded_skill_data)
			var new_perk = SKILL_PERK_SCENE.instantiate()
			new_perk.add_to_group("active_perks")
			new_perk.set_meta("skill_id", resource_name)
			new_perk.perk = loaded_skill_data
			v_box_container.add_child(new_perk)
			
			if new_perk.has_method("visual_perk"):
				new_perk.visual_perk(loaded_skill_data)
				
			
			if "building_arr" in loaded_skill_data and loaded_skill_data.building_arr != null:
				for i in loaded_skill_data.building_arr:
					if i and i.resource_path != "":
						var ingredient_name: String = i.resource_path.get_file().get_basename()
						SignalBoot.building_un.emit([ingredient_name])
			
			
			if "crafting_arr" in loaded_skill_data and loaded_skill_data.crafting_arr != null:
				
				for r in loaded_skill_data.crafting_arr:
					if r and r.resource_path != "":
						
						var recipe_name: String = r.resource_path.get_file().get_basename()
						SignalBoot.crafting_un.emit([recipe_name])
