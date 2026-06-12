extends Node

# 🎬 Preload your entity/enemy packed scenes
const enemy_rat = preload("res://enemy/entities/rotter.tscn")
const enemy_test = preload("res://enemy/enemy_core/enemy.tscn")

@export var max_spawned_entities: int = 15
@export var player_safe_distance: float =10.0# Minimum pixels away from player to spawn safely
@export var player_despawn_distance: float = 1200.0 
func _ready() -> void:
	# Spawn a wave immediately when the map loads
	await get_tree().process_frame
	spawn_entities_on_map()
	
	# ⏳ Check and spawn new waves every 45 seconds automatically
	var wave_timer = Timer.new()
	wave_timer.wait_time = 45.0
	wave_timer.autostart = true
	wave_timer.one_shot = false
	wave_timer.timeout.connect(func(): spawn_entities_on_map())
	add_child(wave_timer)
	var cleanup_timer = Timer.new()
	cleanup_timer.wait_time = 10.0
	cleanup_timer.autostart = true
	cleanup_timer.one_shot = false
	cleanup_timer.timeout.connect(_cleanup_distant_entities)
	add_child(cleanup_timer)




func _cleanup_distant_entities() -> void:
	var player = get_tree().get_first_node_in_group("player") as Node2D
	if not player: return
	
	var active_enemies = get_tree().get_nodes_in_group("enemies")
	if active_enemies.is_empty(): return
	
	print("🧹 Scanning ", active_enemies.size(), " enemies for distance cleanup...")
	
	for enemy in active_enemies:
		if not is_instance_valid(enemy) or not enemy is Node2D: continue
		
		var current_distance = enemy.global_position.distance_to(player.global_position)
		
		# If the enemy wanders too far away from the player's active zone
		if current_distance > player_despawn_distance:
			print("🗑️ Despawning faraway entity to save memory. Distance: ", current_distance)
			
			# Vaporize the enemy out of existence
			enemy.queue_free()

func spawn_entities_on_map() -> void:
	var current_enemy_count = get_tree().get_nodes_in_group("enemies").size()
	if current_enemy_count >= max_spawned_entities:
		print("Entity limit reached (", current_enemy_count, "/", max_spawned_entities, "). Skipping wave.")
		return
		
	var spawn_points = get_tree().get_nodes_in_group("entity_spawn_points")
	if spawn_points.is_empty(): 
		
		return
	
	print("🎲 Found ", spawn_points.size(), " total spawn markers. Testing them now...")
	
	var player = get_tree().get_first_node_in_group("player") as Node2D
	if not player:
		print(" No player node found in group 'player'!")

	for marker in spawn_points:
		if not marker is EntitySpawnPoint: 
			print("Node in group is not an EntitySpawnPoint script!")
			continue
		
		# 🎲 Test Dice Roll
		if randf() > 0.60: 
			print("🎲 Marker skipped by random 40% chance gate.")
			continue
		
		# 🛡️ Test Distance Gate
		if player:
			var distance_to_player = marker.global_position.distance_to(player.global_position)
			if distance_to_player < player_safe_distance:
				print("Marker skipped: Too close to player! (Distance: ", distance_to_player, ")")
				continue
				
		var scene_to_spawn = _get_enemy_scene_by_tier(marker.entity_tier)
		if scene_to_spawn == null: 
			print(" Marker skipped: _get_enemy_scene_by_tier returned null for tier: ", marker.entity_tier)
			continue
		
		# Instantiate if all gates passed
		var new_enemy = scene_to_spawn.instantiate()
		new_enemy.global_position = marker.global_position
		get_tree().current_scene.add_child(new_enemy)
		print("***SUCCESS! Spawned: ", marker.entity_tier, " at ", marker.global_position)

# 🎲 HELPER: Decides what scene matches the tier keyword
func _get_enemy_scene_by_tier(tier: String) -> PackedScene:
	match tier:
		"animal":
			return enemy_rat if randf() > 0.50 else enemy_test #if randf() > 0.50 else 
		_:
			return enemy_rat
