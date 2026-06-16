extends CanvasLayer

@onready var overlay: ColorRect = $ColorRect

func _ready() -> void:
	overlay.modulate.a = 0.0


func trigger_sleep_fade(duration: float, sleep_duration_hours: float) -> void:
	var fade_time = 0.5 # Time to transition to pure black
	var pause_time = duration - (fade_time * 2.0) # Time spent in total darkness
	
	var tween = create_tween()
	
	tween.tween_property(overlay, "modulate:a", 1.0, fade_time).set_trans(Tween.TRANS_SINE)
	
	tween.tween_callback(func():
		print("⏰ Mid-transition: Advancing world clock...")
		# Skips time via your SignalBoot connection
		SignalBoot.advance_time_requested.emit(sleep_duration_hours)
		
		if StatManager:
			StatManager.add_resource("stamina", 100.0)
			
		var body_ui = get_tree().get_first_node_in_group("body_ui_group")
		if body_ui and body_ui.has_method("heal_all_limbs"):
			body_ui.heal_all_limbs(20.0)
	)
	
	tween.tween_interval(max(pause_time, 0.5))

	tween.tween_property(overlay, "modulate:a", 0.0, fade_time).set_trans(Tween.TRANS_SINE)
