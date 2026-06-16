extends Node2D


@onready var physics_collision: CollisionShape2D =$StaticBody2D/CollisionShape2D
@onready var hitbox: Area2D =$hit_box
const SLEEP_FADER_SCENE = preload("res://main_system/transition_scene.tscn")

@export var is_preview: bool = true 
@export var stamina_recovery_amount: float = 100.0
@export var health_recovery_amount: float = 20.0
@export var hours_to_sleep: float = 6.0
@export var sleep_amount : float = 700
@export_category("Structure Integrity")
@export var max_health: float = 500
@export var current_health: float = 500

var player_in_range: bool = false

func _ready() -> void:
	current_health = max_health
	add_to_group("buildings")
	set_process(false)
	
	if is_instance_valid(hitbox):
		hitbox.set_meta("is_building_hitbox", true)
		hitbox.set_meta("building_root", self)

	
	$"..".on_fininsh.connect(place_bed)
	$"..".on_fininsh.connect(func(): if physics_collision: physics_collision.disabled = false)
	
	
	if is_preview and is_instance_valid(hitbox):
		var hitbox_shape = hitbox.get_node_or_null("CollisionShape2D")
		if hitbox_shape:
			hitbox_shape.disabled = true # Safe initialization
	if is_preview and physics_collision:
		physics_collision.disabled = true

func _process(_delta: float) -> void:
	if is_preview or current_health <= 0:
		return

	if player_in_range and Input.is_action_just_pressed("sleep"):
		try_to_sleep()

func try_to_sleep() -> void:
	if _are_enemies_nearby():
		
		var ui_label = get_node_or_null("InteractionLabel") 
		if ui_label and ui_label.has_method("flash_message"):
			ui_label.flash_message("Cannot sleep, monsters nearby!")
		return
		
	print("🛏️ Going to sleep...")
	var fader_instance = SLEEP_FADER_SCENE.instantiate()
	get_tree().current_scene.add_child(fader_instance)
	fader_instance.trigger_sleep_fade(2.5, hours_to_sleep) # timer
	get_tree().create_timer(2.6).timeout.connect(func():
		if is_instance_valid(fader_instance):
			fader_instance.queue_free())
	
	SignalBoot.advance_time_requested.emit(hours_to_sleep)
	
	# Recover Player Stats
	if StatManager:
		StatManager.add_resource("stamina", stamina_recovery_amount)
		print("🔋 Stamina fully restored!")
		StatManager.add_resource("sleepness",sleep_amount)
	# Heal Localized Limbs
	heal_all_limb()

func heal_all_limb():
	var limbs = ["head", "torso", "l_arm", "r_arm", "l_leg", "r_leg"]
	for limb in limbs:
		if BodyManager.get_amount(limb)>999:
			BodyManager.add_resource(limb,health_recovery_amount)


func _are_enemies_nearby() -> bool:
	var enemies = get_tree().get_nodes_in_group("enemy")
	for enemy in enemies:
		if enemy is Node2D and global_position.distance_to(enemy.global_position) < 400.0:
			return true
	return false

func place_bed() -> void:
	is_preview = false
	if physics_collision:
		physics_collision.disabled = false
	if is_instance_valid(hitbox) and hitbox.has_node("CollisionShape2D"):
		hitbox.get_node("CollisionShape2D").disabled = false # Becomes solid to enemies now!
	if is_instance_valid(hitbox) and hitbox.has_node("CollisionShape2D"):
		hitbox.get_node("CollisionShape2D").disabled = false
	print("🔨 Bed placed in the world! Collisions and interactions are now ACTIVE.")


func take_damage(amount: float) -> void:
	if is_preview or current_health <= 0: 
		return
		
	current_health = max(current_health - amount, 0.0)
	print("🧱 Bed struck by enemy! HP Remaining: ", current_health)
	
	# 🎨 VISUAL HIT FLASH
	var flash_tween = create_tween()
	flash_tween.tween_property(self, "modulate", Color(2.5, 1.2, 1.2, 1.0), 0.08)
	flash_tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.08)
	
	if current_health <= 0:
		destroy_bed()

## 💥 DESTRUCTION PIPELINE
func destroy_bed() -> void:
	print("💥 Bed has been thoroughly destroyed by enemies!")
	player_in_range = false
	set_process(false)
		
	
	if is_instance_valid(physics_collision): 
		physics_collision.set_deferred("disabled", true)
	if is_instance_valid(hitbox) and hitbox.has_node("CollisionShape2D"):
		hitbox.get_node("CollisionShape2D").set_deferred("disabled", true)
		
	
	
	queue_free()

func _on_area_2d_body_entered(body: Node2D) -> void:
	if is_preview or current_health <= 0: return 
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = true
		set_process(true)

func _on_area_2d_body_exited(body: Node2D) -> void:
	if is_preview: return
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = false
		set_process(false)
