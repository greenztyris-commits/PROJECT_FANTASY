extends CharacterBody2D

@export var step_interval = 50.0
@export var speed = 200
@export var dash_speed = 1000
@export var dash_dur = 0.2
@export var cool_down = 0.5
@onready var dash_timer: Timer = $Timer
#if it work dont touch it 
var run_cost : float = 1.0
var is_dash = false
var can_dash = true
var dash_direct = Vector2.ZERO
var is_in_range = false
const fric = 1000 
signal footstep_emitted(pos: Vector2, loudness: float)
var distance_walked = 0.0


func _ready() -> void:
	dash_timer.wait_time = dash_dur
	dash_timer.one_shot = true
	dash_timer.timeout.connect(_on_dash_timer_timeout)


func _physics_process(delta: float) -> void:
	#if Input.is_action_just_pressed("dash") and can_dash and not is_dash:
	#	start_dash()
	
	if velocity.length() > 10 and not is_dash:
		distance_walked += velocity.length() * delta
		if distance_walked >= step_interval:
			emit_footstep()
			distance_walked = 0.0

	if is_dash:
		velocity = dash_direct * dash_speed
	else:
		get_input()
		velocity = velocity.move_toward(Vector2.ZERO, fric * delta)
	move_and_slide()
	

func get_input():
	var input_axis = Input.get_vector("left", "right", "up", "down")
	var current_speed = speed
	var mouse_pos = get_global_mouse_position()
	
	look_at(mouse_pos)
	
	if global_position.distance_to(mouse_pos) < 40:
		current_speed = 0
	elif Input.is_action_pressed("run"):
		current_speed *= 2
		StatManager.spend_resource("stamina",1.0)
	velocity = input_axis * current_speed
func start_dash():
	is_dash = true
	can_dash = false
	var to_mouse = Vector2.RIGHT.rotated(rotation)
	if Input.is_action_pressed("down"):
		dash_direct = -to_mouse 
	else:
		dash_direct = to_mouse
	if dash_direct == Vector2.ZERO:
		dash_direct = Vector2.RIGHT
	else:
		dash_direct = dash_direct.normalized()
		
	dash_timer.start()
func _on_dash_timer_timeout():
	is_dash = false
	await get_tree().create_timer(cool_down).timeout
	can_dash = true

func emit_footstep():
	var loudness = 0
	
	if Input.is_action_pressed("run"):
		loudness = 2.0 # Running is louder
	
	footstep_emitted.emit(global_position, loudness)
