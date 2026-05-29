extends CharacterBody2D

@export var forward_speed: float = 150.0
@export var strafe_speed: float = 90.0
@export var backward_speed: float = 75.0
@export var acceleration: float = 15.0
@export var friction: float = 20.0

@export var torso_rotation_speed: float = 10.0
@export var legs_rotation_speed: float = 12.0
@onready var torso_sprite: Sprite2D = $torso
@onready var legs_sprite: Sprite2D = $leg
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _physics_process(delta: float) -> void:
	# 1. Torso rotation tracking the mouse
	var target_torso_rot = global_position.direction_to(get_global_mouse_position()).angle()
	torso_sprite.global_rotation = rotate_toward(torso_sprite.global_rotation, target_torso_rot, torso_rotation_speed * delta)
	
	# 2. Get movement input vector
	var input_dir = Input.get_vector("left", "right", "up", "down")
	
	if input_dir != Vector2.ZERO:
		# Always rotate the legs toward the movement direction if moving
		var target_legs_rot = input_dir.angle()
		legs_sprite.global_rotation = rotate_toward(legs_sprite.global_rotation, target_legs_rot, legs_rotation_speed * delta)
		
		if Input.is_action_pressed("run"):
			animation_player.play("run")
			var move_speed = get_contextual_speed(input_dir) * 1.5 
			velocity = velocity.move_toward(input_dir * move_speed, acceleration * 2)
		else:
			animation_player.play("walk")
			var move_speed = get_contextual_speed(input_dir)
			velocity = velocity.move_toward(input_dir * move_speed, acceleration)
			
	else:
		
		legs_sprite.global_rotation = rotate_toward(legs_sprite.global_rotation, torso_sprite.global_rotation, legs_rotation_speed * delta)
		animation_player.play("idle")
		velocity = velocity.move_toward(Vector2.ZERO, friction)
		
	move_and_slide()

func get_contextual_speed(input_dir: Vector2) -> float:
	
	var facing_dir = Vector2.RIGHT.rotated(torso_sprite.global_rotation)
	var dot = facing_dir.dot(input_dir.normalized())
	
	if dot >= 0.0:
		return lerp(strafe_speed, forward_speed, dot)
	else:
		return lerp(strafe_speed, backward_speed, abs(dot))
