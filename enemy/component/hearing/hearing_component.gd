extends Area2D
class_name HearingComponent

signal noise_detected(position: Vector2, loudness: float)
signal target_lost_hearing

var is_hearing: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		is_hearing = true
		if not body.footstep_emitted.is_connected(_on_player_footstep):
			body.footstep_emitted.connect(_on_player_footstep)

func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		is_hearing = false
		if body.footstep_emitted.is_connected(_on_player_footstep):
			body.footstep_emitted.disconnect(_on_player_footstep)
		target_lost_hearing.emit()

func _on_player_footstep(pos: Vector2, loudness: float) -> void:
	noise_detected.emit(pos, loudness)
