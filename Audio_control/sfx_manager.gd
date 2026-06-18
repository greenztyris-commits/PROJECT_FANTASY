extends Node

var music_player: AudioStreamPlayer = null
var current_track_name: String = ""

const MUSIC = {
	"main_music": preload("res://Audios/sound_main.wav"),
	"ambience_day": preload("res://Audios/night sounds.mp3")
}

const SOUNDS = {
	"ui_click": preload("res://Audios/matthewvakaliuk73627-mouse-click-290204.mp3"),
	"ignite_fire": preload("res://Audios/soundreality-fire-crackling-sound-499636.mp3"),
	"footstep": preload("res://Audios/freesound_community-footsteps-on-wooden-floor-26822.mp3")
}

var base_music_volume_db: float = -12.0

# Add this right below your 'var base_music_volume_db' variable!
func _ready() -> void:
	# 📻 Create the music player node when the game starts
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	add_child(music_player)

## 🎚️ Smooth Master Volume Control (Handles the volume jump)
func set_master_volume_linear(linear_value: float) -> void:
	var master_bus_index = AudioServer.get_bus_index("Master")
	
	if linear_value <= 0.001:
		AudioServer.set_bus_mute(master_bus_index, true)
	else:
		AudioServer.set_bus_mute(master_bus_index, false)
		var smooth_linear = linear_value * linear_value * linear_value
		var db_value = linear_to_db(smooth_linear)
		
		AudioServer.set_bus_volume_db(master_bus_index, db_value)

func set_music_volume_linear(linear_value: float) -> void:
	if not is_instance_valid(music_player): return
	
	if linear_value <= 0.001:
		music_player.volume_db = -80.0
	else:
		music_player.volume_db = base_music_volume_db + linear_to_db(linear_value)

func play_sound_at(sound_name: String, global_pos: Vector2, pitch_randomness: float = 0.15, volume_db: float = 0.0) -> void:
	if not SOUNDS.has(sound_name):
		push_error(" AudioManager: Sound name '" + sound_name + "' not found in registry!")
		return
		
	var stream_player = AudioStreamPlayer2D.new()
	stream_player.stream = SOUNDS[sound_name]
	stream_player.global_position = global_pos
	stream_player.volume_db = volume_db
	stream_player.bus = "Master"
	
	if pitch_randomness > 0.0:
		stream_player.pitch_scale = randf_range(1.0 - pitch_randomness, 1.0 + pitch_randomness)
		
	get_tree().current_scene.add_child(stream_player)
	stream_player.play()
	
	
	stream_player.finished.connect(func(): stream_player.queue_free())

func play_music(track_name: String, volume_db: float = 0.0) -> void:
	if not MUSIC.has(track_name):
		push_error(" AudioManager: Music track '" + track_name + "' not found!")
		return
		
	base_music_volume_db = volume_db
	if current_track_name == track_name and music_player.playing:
		return
		
	current_track_name = track_name
	var stream_asset = MUSIC[track_name]
	
	if stream_asset is AudioStreamOggVorbis:
		stream_asset.loop = true
	elif stream_asset is AudioStreamMP3:
		stream_asset.loop = true
	elif stream_asset is AudioStreamWAV:
		stream_asset.loop_mode = AudioStreamWAV.LOOP_FORWARD
		
	music_player.stream = stream_asset
	music_player.volume_db = base_music_volume_db
	music_player.play()
	
	if music_player.finished.is_connected(_on_music_finished):
		music_player.finished.disconnect(_on_music_finished)
	music_player.finished.connect(_on_music_finished)
	
	print("🎵 AudioManager: Loop-playing track -> ", track_name)

# ⚡ Add this helper function right below play_music()
func _on_music_finished() -> void:
	if music_player and current_track_name != "":
		print(" Music track ended. Hard-looping back to start...")
		music_player.play()

func stop_music() -> void:
	if music_player:
		music_player.stop()
		current_track_name = ""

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
	stream_player.bus = "Master"
	
	get_tree().current_scene.add_child(stream_player)
	stream_player.play()
	stream_player.finished.connect(func(): stream_player.queue_free())
	
