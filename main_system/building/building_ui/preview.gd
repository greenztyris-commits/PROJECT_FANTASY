extends Node2D

@export var build_data: Resource = null 
@export var build_time = 8.0
@export var energy_usage_per_tick: int = 1

var is_preview: bool = true
var is_constructed: bool = false

var rotation_step: float = 90.0

# 📏 NEW GRID CONFIGURATION
# Set this to match the width and height of your wall/floor tiles (e.g., 32, 64, or 128)
@export var grid_size: int = 64

@onready var build_timer: Timer = $maintainer
@onready var progress_bar: ProgressBar = $ProgressBar
var toggle : bool = false
signal on_fininsh

func _ready():
	if is_preview:
		set_process(true)
	progress_bar.hide()
	build_timer.wait_time = build_time
	build_timer.one_shot = true
	build_timer.timeout.connect(_on_build_finished)
	

func _input(event):
	if is_preview:
		if event.is_action_pressed("mouse_left"): 
			if can_place():
				start_construction()
		
		elif event.is_action_pressed("rotate"):
			rotation_degrees += rotation_step
			print("🔄 Rotated building preview to: ", rotation_degrees, "°")

func _process(_delta):
	if is_preview:
		var mouse_pos = get_global_mouse_position()
		
		var snapped_x = floor(mouse_pos.x / grid_size) * grid_size
		var snapped_y = floor(mouse_pos.y / grid_size) * grid_size
		
		
		global_position.x = snapped_x + (grid_size / 2.0)
		global_position.y = snapped_y + (grid_size / 2.0)
		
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
	
	modulate = Color(1, 1, 1, 1.0) # Set opacity back to full

func _on_build_finished():
	is_constructed = true 
	progress_bar.hide()
	set_process(false) 
	on_fininsh.emit()

func can_place() -> bool:
	var placement_area = $Area2D
	@warning_ignore("unused_variable")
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
