extends Node2D
@onready var hour_dir: Control = $Control
@onready var icon: Sprite2D = $Control/Sprite2D
@export var normal_needle_texture: Texture2D
@export var special_12_hour_texture: Texture2D
var seconds: float = 0.0
var time_speed: float = 60.0 # 1 real second = 1 game minute
signal day_pass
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
	
	var start_month = 7 - 1  
	var start_day = 18 - 1    
	var start_hour = 8        
	
	
	var total_days = (start_month * DAYS_PER_MONTH) + start_day
	var total_hours = (total_days * HOURS_PER_DAY) + start_hour
	seconds = total_hours * MINS_PER_HOUR * SECS_PER_MIN

func _process(delta):
	seconds += delta * time_speed
	update_time_display()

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
	var day_of_month = (total_days % DAYS_PER_MONTH) + 1 
	@warning_ignore("integer_division")
	var month = (int(total_days / DAYS_PER_MONTH) % MONTHS_PER_YEAR) + 1
	var day_name = DAYS_OF_WEEK[total_days % 7]
	@warning_ignore("integer_division")
	var season_index = (month - 1) / 3 
	var season = SEASON_OF_THE_YEAR[season_index]
	
	$Label.text = "%s" % [season]

	var exact_hour: float = float(hour) + (float(minute) / 60.0)
	
	var rotation_angle_12hr = (exact_hour / 24.0) * TAU
	
	if hour >= 18 :
		icon.texture = special_12_hour_texture
	elif hour >= 6 :
		icon.texture = normal_needle_texture
	
	hour_dir.rotation = rotation_angle_12hr
