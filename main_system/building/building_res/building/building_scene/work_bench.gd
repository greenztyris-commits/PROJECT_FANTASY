extends Node2D
class_name CraftingStation

@export var station_type: String = "workbench"
@export var is_functional: bool = true
@export var is_preview: bool = true 

# 🧱 Collision & Node References
@onready var solid_collision: CollisionShape2D = $StaticBody2D/CollisionShape2D
@onready var solid_collision_2: CollisionShape2D = $StaticBody2D/CollisionShape2D2
@onready var detection_zone: CollisionShape2D = $CollisionShape2D # The Area2D's own zone!
@onready var work_bench: Sprite2D = $WorkBench
@onready var hitbox: Area2D = $"../Area2D"


@export_category("Structure Integrity")
@export var max_health: float = 150.0
@export var current_health: float = 150.0

var player_in_range: bool = false

func _ready() -> void:
	current_health = max_health
	add_to_group("buildings")
	
	
	if is_instance_valid(hitbox):
		hitbox.set_meta("is_building_hitbox", true)
		hitbox.set_meta("building_root", self)

	if get_parent() and get_parent().has_signal("on_fininsh"):
		get_parent().on_fininsh.connect(place_building)
		
	_update_collision_states()

func place_building() -> void:
	is_preview = false
	_update_collision_states()
	print("🏗️ Station constructed permanently in the world!")

func _update_collision_states() -> void:
	if is_instance_valid(solid_collision):
		solid_collision.disabled = is_preview
	if is_instance_valid(solid_collision_2):
		solid_collision_2.disabled = is_preview
		
	if is_instance_valid(hitbox) and hitbox.has_node("CollisionShape2D"):
		hitbox.get_node("CollisionShape2D").disabled = is_preview


func take_damage(amount: float) -> void:
	
	if is_preview or current_health <= 0: 
		return
		
	current_health = max(current_health - amount, 0.0)
	print("🧱 Station [", station_type, "] struck! HP Remaining: ", current_health)
	

	var flash_tween = create_tween()
	flash_tween.tween_property(work_bench, "modulate", Color(2.5, 1.5, 1.5, 1.0), 0.08) 
	flash_tween.tween_property(work_bench, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.08) 
	
	if current_health <= 0:
		destroy_station()

## 💥 DESTRUCTION PIPELINE
func destroy_station() -> void:
	print("💥 Crafting Station completely smashed by the enemy!")
	
	if player_in_range:
		unregister_station()
		
	if is_instance_valid(solid_collision): solid_collision.set_deferred("disabled", true)
	if is_instance_valid(solid_collision_2): solid_collision_2.set_deferred("disabled", true)
	if is_instance_valid(hitbox) and hitbox.has_node("CollisionShape2D"):
		hitbox.get_node("CollisionShape2D").set_deferred("disabled", true)
		
	queue_free()

func set_workbench_status(functional: bool) -> void:
	is_functional = functional
	if player_in_range:
		if is_functional:
			register_station()
		else:
			unregister_station()

func register_station() -> void:
	if not SignalBoot.active_stations.has(station_type):
		SignalBoot.active_stations.append(station_type)
		print("🛠️ Crafting Station [", station_type, "] Activated!")

func unregister_station() -> void:
	if SignalBoot.active_stations.has(station_type):
		SignalBoot.active_stations.erase(station_type)
		print("🏃 Player moved away from [", station_type, "].")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if is_preview or current_health <= 0: 
		return 
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = true
		if is_functional:
			register_station()

func _on_area_2d_body_exited(body: Node2D) -> void:
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = false
		unregister_station()
