extends Node2D

@onready var hour_dir: Control = $Control
@onready var icon: Sprite2D = $Control/Sprite2D

@export_group("Textures & UI Overrides")
@export var normal_needle_texture: Texture2D
@export var special_12_hour_texture: Texture2D

# 🎨 UI References from our updated aesthetic layout
@onready var texture_progress_bar: TextureProgressBar = $TEMP/Panel/TextureProgressBar
@onready var label: Label = $TEMP/Panel/Label

# Visual configuration fields
@export var smooth_ui_speed: float = 5.0
@export var cold_color: Color = Color("40a0ff")     # Ice Blue
@export var normal_color: Color = Color("ffffff")   # Clean White
@export var hot_color: Color = Color("ff5533")      # Danger Orange/Red

var seconds: float = 0.0
var time_speed: float = 60.0 # 1 real second = 1 game minute

# Target variable to hold incoming updates for smooth visual sliding
var target_temp_display: float = 36.5 
var visual_temp_display: float = 36.5

signal day_pass
@warning_ignore("unused_signal")
signal month_pass

# Time Constants
const SECS_PER_MIN = 60
const MINS_PER_HOUR = 60
const HOURS_PER_DAY = 24
const DAYS_PER_MONTH = 30
const MONTHS_PER_YEAR = 12 
const DAYS_OF_WEEK = ["Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"]
const SEASON_OF_THE_YEAR = ["Winter", "Spring", "Summer", "Fall"]

var last_emitted_day: int = -1
var last_emitted_hour: int = -1

func _ready():
	StatManager.resource_changed.connect(on_temp_change)
	SignalBoot.connect("advance_time_requested", advance_hours)
	var start_month = 7 - 1  
	var start_day = 18 - 1   
	var start_hour = 8        
	
	var total_days = (start_month * DAYS_PER_MONTH) + start_day
	var total_hours = (total_days * HOURS_PER_DAY) + start_hour
	seconds = total_hours * MINS_PER_HOUR * SECS_PER_MIN
	
	# Match initial meter values instantly on load
	if texture_progress_bar:
		visual_temp_display = target_temp_display
		texture_progress_bar.value = visual_temp_display

func _process(delta):
	seconds += delta * time_speed
	update_time_display()
	_animate_temperature_bar(delta)

func update_time_display():
	var total_mins = int(seconds / SECS_PER_MIN)
	@warning_ignore("integer_division")
	var total_hours = total_mins / MINS_PER_HOUR
	
	if total_hours > last_emitted_hour:
		last_emitted_hour = total_hours
		SignalBoot.hour_pass.emit()
		
	@warning_ignore("integer_division")
	var total_days = total_hours / HOURS_PER_DAY
	
	if total_days > last_emitted_day:
		last_emitted_day = total_days
		day_pass.emit()
		
	# Extract Current Values
	var minute = total_mins % MINS_PER_HOUR
	var hour = total_hours % HOURS_PER_DAY
	@warning_ignore("integer_division")
	var month = (int(total_days / DAYS_PER_MONTH) % MONTHS_PER_YEAR) + 1
	@warning_ignore("integer_division")
	var season_index = (month - 1) / 3 
	var season = SEASON_OF_THE_YEAR[season_index]
	
	# Update the main season display text beautifully
	if has_node("Label"):
		$Label.text = "%s" % [season]

	# High-precision hour calculation
	var exact_hour: float = float(hour) + (float(minute) / 60.0)
	
	# Dial spinning visualization
	var rotation_angle_12hr = (exact_hour / 24.0) * TAU
	hour_dir.rotation = rotation_angle_12hr
	

	if exact_hour >= 18.0 or exact_hour < 6.0:
		if icon.texture != special_12_hour_texture:
			icon.texture = special_12_hour_texture
	else:
		if icon.texture != normal_needle_texture:
			icon.texture = normal_needle_texture
			

	var current_tint: Color = _calculate_ambient_tint(exact_hour)
	SignalBoot.time_ambient_tint_changed.emit(current_tint, exact_hour)

func on_temp_change(type: String, amount: float):
	match type:
		"temp": 
			
			target_temp_display = amount

## 🛌 Called by the Bed System to advance game time when sleeping
func advance_hours(hours_to_advance: float) -> void:
	
	var added_seconds = hours_to_advance * MINS_PER_HOUR * SECS_PER_MIN
	seconds += added_seconds
	
	
	update_time_display()
	print("⏰ Time System: Advanced clock forward by ", hours_to_advance, " hours.")

## Slides the visual meter and changes colors dynamically
func _animate_temperature_bar(delta: float) -> void:
	if not texture_progress_bar or not label:
		return
		

	visual_temp_display = lerp(visual_temp_display, target_temp_display, smooth_ui_speed * delta)
	
	
	label.text = "%.1f°C" % visual_temp_display
	

	var visual_bar_offset: float = 40.0
	texture_progress_bar.value = visual_temp_display + visual_bar_offset
	

	if visual_temp_display < 20.0:
		# Freezing context
		var crossfade_factor = clamp((20.0 - visual_temp_display) / 20.0, 0.0, 1.0)
		texture_progress_bar.tint_progress = normal_color.lerp(cold_color, crossfade_factor)
	elif visual_temp_display > 45.0:
		# Overheating context
		var crossfade_factor = clamp((visual_temp_display - 45.0) / 45.0, 0.0, 1.0)
		texture_progress_bar.tint_progress = normal_color.lerp(hot_color, crossfade_factor)
	else:
		# Healthy baseline context
		texture_progress_bar.tint_progress = normal_color


func _calculate_ambient_tint(exact_hour: float) -> Color:
	if exact_hour >= 6.0 and exact_hour < 12.0:
		return Color("ffebd2").lerp(Color("ffffff"), (exact_hour - 6.0) / 6.0)
	elif exact_hour >= 12.0 and exact_hour < 17.0:
		return Color("ffffff")
	elif exact_hour >= 17.0 and exact_hour < 19.5:
		return Color("ffffff").lerp(Color("e18c5e"), (exact_hour - 17.0) / 2.5)
	elif exact_hour >= 19.5 and exact_hour < 22.0:
		return Color("e18c5e").lerp(Color("1e1e32"), (exact_hour - 19.5) / 2.5)
	elif exact_hour >= 22.0 or exact_hour < 4.0:
		return Color("1e1e32")
	else:
		return Color("1e1e32").lerp(Color("ffebd2"), (exact_hour - 4.0) / 2.0)
