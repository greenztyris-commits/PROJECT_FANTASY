extends CanvasLayer


@onready var carrot_btn: Button = $seed_selection/PanelContainer/ScrollContainer/VBoxContainer/carrot
@onready var label_carrot: Label =$seed_selection/PanelContainer/ScrollContainer/VBoxContainer/carrot/Label
@onready var panel: PanelContainer = $seed_selection/PanelContainer


var active_plot: Node2D = null

func _ready() -> void:
	hide()

	ResManager.resource_changed.connect(update_ui)

func update_ui(type: String, amount: int) -> void:
	if type == "carrot_seed":
		label_carrot.text = str(amount)


func open_selector(calling_plot: Node2D) -> void:
	active_plot = calling_plot
	

	var seed_count = ResManager.get_amount("carrot_seed")
	label_carrot.text = str(seed_count)
	

	if seed_count >= 1:
		carrot_btn.visible = true
	else:
		carrot_btn.visible = false
		
	show()


func _on_carrot_pressed() -> void:
	if active_plot and active_plot.has_method("_on_seed_selected_from_menu"):
		active_plot._on_seed_selected_from_menu("carrot_seed")
	hide()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and visible:
		if panel and not panel.get_global_rect().has_point(event.global_position):
			hide()
