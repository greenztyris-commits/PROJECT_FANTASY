extends Node
class_name MovementComponent

@onready var parent: CharacterBody2D = get_parent()

func move_directly_toward(target_pos: Vector2, speed: float, delta: float, smooth_speed: float = 10.0) -> void:
	if not parent: return
	
	var direction = (target_pos - parent.global_position).normalized()
	parent.velocity = direction * speed
	
	parent.global_rotation = lerp_angle(parent.global_rotation, direction.angle(), smooth_speed * delta)

func move_in_direction(direction: Vector2, speed: float, delta: float, smooth_speed: float = 5.0) -> void:
	if not parent: return
	
	parent.velocity = direction * speed
	if direction != Vector2.ZERO:
		parent.global_rotation = lerp_angle(parent.global_rotation, direction.angle(), smooth_speed * delta)

func stop() -> void:
	if parent:
		parent.velocity = Vector2.ZERO
