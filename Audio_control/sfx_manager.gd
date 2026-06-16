extends Node

# 🗂️ Preload your sound files here so they load instantly into memory
const SOUNDS = {
	"ui_click": preload("res://Audios/matthewvakaliuk73627-mouse-click-290204.mp3"),
	"ignite_fire": preload("res://Audios/soundreality-fire-crackling-sound-499636.mp3"),
	"footstep": preload("res://Audios/freesound_community-footsteps-on-wooden-floor-26822.mp3")
}


func play_sound_at(sound_name: String, global_pos: Vector2, pitch_randomness: float = 0.15, volume_db: float = 0.0) -> void:
	if not SOUNDS.has(sound_name):
		push_error("❌ AudioManager: Sound name '" + sound_name + "' not found in registry!")
		return
		
	# Create a temporary 2D audio node 
	var stream_player = AudioStreamPlayer2D.new()
	stream_player.stream = SOUNDS[sound_name]
	stream_player.global_position = global_pos
	stream_player.volume_db = volume_db
	
	
	if pitch_randomness > 0.0:
		stream_player.pitch_scale = randf_range(1.0 - pitch_randomness, 1.0 + pitch_randomness)
		
	# Add it to the active scene tree root
	get_tree().current_scene.add_child(stream_player)
	stream_player.play()
	
	stream_player.finished.connect(func(): stream_player.queue_free())


func set_sound_muted(is_muted: bool) -> void:
	var master_bus_index = AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(master_bus_index, is_muted)
	print("🔊 Audio System Mute State Changed: ", is_muted)


func is_sound_muted() -> bool:
	var master_bus_index = AudioServer.get_bus_index("Master")
	return AudioServer.is_bus_mute(master_bus_index)

func play_ui_sound(sound_name: String, volume_db: float = -5.0) -> void:
	if not SOUNDS.has(sound_name): return
	
	var stream_player = AudioStreamPlayer.new()
	stream_player.stream = SOUNDS[sound_name]
	stream_player.volume_db = volume_db
	
	get_tree().current_scene.add_child(stream_player)
	stream_player.play()
	stream_player.finished.connect(func(): stream_player.queue_free())
