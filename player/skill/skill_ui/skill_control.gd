extends Control
@onready var point: Label = $point_level/Label/point
@onready var level: Label =$point_level/Label2/level

@onready var v_box_container: VBoxContainer = $Panel/PanelContainer/ScrollContainer/VBoxContainer

func _ready() -> void: 
	SkillManager.resource_changed.connect(point_display)

func point_display(type: String,amount : int):
	match type :
		"point":point.text = str(amount)
		"level": level.text = str(amount)


func _on_skill_pressed() -> void:
	pass # Replace with function body.


func _on_survival_pressed() -> void:
	pass # Replace with function body.


func _on_fight_pressed() -> void:
	pass # Replace with function body.


func _on_crafting_pressed() -> void:
	pass # Replace with function body.
