extends Node2D


@export var build_data: Resource = null 
@export var build_time = 5.0
@export var energy_usage_per_tick: int = 1

var is_preview: bool = true
var is_constructed: bool = false

@onready var build_timer: Timer = $Timer
@onready var progress_bar: ProgressBar = $Node2D/ProgressBar
var toggle : bool = false
signal on_fininsh(cons: bool)

func _ready():
	if is_preview:
		set_process(true)
	progress_bar.hide()
	build_timer.wait_time = build_time
	build_timer.one_shot = true
	build_timer.timeout.connect(_on_build_finished)
	

func _input(event):
	
	if is_preview and event.is_action_pressed("left_mouse"): 
		if can_place():
			start_construction()

func _process(_delta):
	if is_preview:
		global_position = get_global_mouse_position()
		modulate = Color(0, 1, 0, 0.5) if can_place() else Color(1, 0, 0, 0.5)
	

	elif not is_constructed:
		var progress_ratio = (build_time - build_timer.time_left) / build_time
		progress_bar.value = progress_ratio * 100

func start_construction():
	is_preview = false

	is_constructed = false 
	
	progress_bar.show()
	progress_bar.value = 0
	
	build_timer.wait_time = build_time
	build_timer.start()
	
	modulate = Color(1, 1, 1, 0.7)

func _on_build_finished():
	is_constructed = true 
	progress_bar.hide()
	modulate = Color(1, 1, 1, 1.0)
	set_process(false) 
	on_fininsh.emit(true)
	



func can_place() -> bool:

	var placement_area = $Area2D
	var is_on_valid_ground = false
	var overlapping_areas = placement_area.get_overlapping_areas()
	
	for area in overlapping_areas:
		if area.is_in_group("build_able"):
			is_on_valid_ground = true
		if area.get_parent() != self and not area.is_in_group("build_able"):
			return false 
			
	if placement_area.get_overlapping_bodies().size() > 0:
		return false
		
	return true
