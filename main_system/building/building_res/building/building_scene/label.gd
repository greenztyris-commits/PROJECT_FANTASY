extends Label

# Track the running tween so we can kill it manually if needed
var active_tween: Tween = null

func _ready() -> void:
	modulate.a = 0.0

func flash_message(new_text: String) -> void:
	text = new_text
	
	
	if active_tween and active_tween.is_valid():
		active_tween.kill()

	# Create the new tween on this specific object
	active_tween = create_tween()
	
	# Animate the fade-in, wait, and fade-out
	active_tween.tween_property(self, "modulate:a", 1.0, 0.2)
	active_tween.tween_interval(1.3)
	active_tween.tween_property(self, "modulate:a", 0.0, 0.5)
	
	
