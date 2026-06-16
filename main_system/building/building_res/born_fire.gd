extends Node2D

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var light: PointLight2D = $PointLight2D
@onready var physics_collision: CollisionShape2D = $StaticBody2D/CollisionShape2D
@onready var hitbox: Area2D = $hitbox

@export var station_type: String = "bonfire" # Change this in the inspector for each building!
@export var is_active: bool = true 
@export var is_preview: bool = true 
@export var heat_amount_per_second: float = 10.0
@export var max_bonfire_warmth: float = 37.0 # Human core body temp baseline


@export_category("Structure Integrity")
@export var max_health: float = 1000
@export var current_health: float = 1000

var player_in_range: bool = false
var is_lit: bool = false

var burn_time_remaining: float = 0.0
const FUEL_COST: int = 5
const BURN_DURATION: float = 300

func _ready() -> void:
	current_health = max_health
	add_to_group("buildings")
	set_process(false)
	
	if is_instance_valid(hitbox):
		hitbox.set_meta("is_building_hitbox", true)
		hitbox.set_meta("building_root", self)

	$"..".on_fininsh.connect(place_bonfire)
	$"..".on_fininsh.connect(func(): if physics_collision: physics_collision.disabled = false)
	anim_player.play("bonfire_bare")
	if light:
		light.visible = false
	if is_preview and is_instance_valid(hitbox):
		var hitbox_shape = hitbox.get_node_or_null("CollisionShape2D")
		if hitbox_shape:
			hitbox_shape.disabled = true # Safe initialization
	if is_preview and physics_collision:
		physics_collision.disabled = true

func _process(delta: float) -> void:
	if is_preview or current_health <= 0:
		return

	# 🔥 Interaction handler (Ignite / Extinguish)
	if player_in_range and Input.is_action_just_pressed("interact"):
		if not is_lit:
			if ResManager.get_amount("wood") >= FUEL_COST:
				ResManager.spend_resource("wood", FUEL_COST)
				burn_time_remaining = BURN_DURATION
				ignite_bonfire()
			else:
				print("❌ Cannot ignite: You need at least ", FUEL_COST, " wood!")
		else:
			unlit_bonfire()

	
	
	if is_lit:
		burn_time_remaining -= delta
		if burn_time_remaining <= 0.0:
			starve_bonfire()
			
		# Check if player is nearby (now a boolean check)
		if player_in_range and StatManager:
			var current_temp = StatManager.get_amount("temp")
			
			if current_temp < max_bonfire_warmth:
				# Add heat over time based on your delta frame-rate multiplier
				var new_temp = min(current_temp + (heat_amount_per_second * delta), max_bonfire_warmth)
				var amount_to_add = new_temp - current_temp
				
				StatManager.add_resource("temp", amount_to_add)

func place_bonfire() -> void:
	is_preview = false
	
	if physics_collision:
		physics_collision.disabled = false
		
	if is_instance_valid(hitbox) and hitbox.has_node("CollisionShape2D"):
		hitbox.get_node("CollisionShape2D").disabled = false # Becomes solid to enemies now!
	if is_instance_valid(hitbox) and hitbox.has_node("CollisionShape2D"):
		hitbox.get_node("CollisionShape2D").disabled = false
	
	print("🔨 Bonfire placed in the world! Collisions and interactions are now ACTIVE.")


func take_damage(amount: float) -> void:
	
	if is_preview or current_health <= 0: 
		return
		
	current_health = max(current_health - amount, 0.0)
	print("🧱 Bonfire struck by enemy! HP Remaining: ", current_health)
	
	# 🎨 VISUAL HIT FLASH: Causes the modulative asset hue to shift red momentarily
	var flash_tween = create_tween()
	flash_tween.tween_property(self, "modulate", Color(2.5, 1.2, 1.2, 1.0), 0.08)
	flash_tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.08)
	
	if current_health <= 0:
		destroy_bonfire()

## 💥 DESTRUCTION PIPELINE
func destroy_bonfire() -> void:
	print("💥 Bonfire has been thoroughly destroyed by enemies!")
	
	# 1. Kill the light emissions and station registrations
	if is_lit:
		is_lit = false
		if light: light.visible = false
	if player_in_range:
		unregister_station()
		
	# 2. Kill all collision shapes permanently
	if is_instance_valid(physics_collision): physics_collision.set_deferred("disabled", true)
	if is_instance_valid(hitbox) and hitbox.has_node("CollisionShape2D"):
		hitbox.get_node("CollisionShape2D").set_deferred("disabled", true)
		
	# 3. Swap to an unlit or ash state before removing the object entirely
	anim_player.play("bonfire_unlit")
	
	# 4. Vaporize from scene tree safely
	queue_free()

func ignite_bonfire() -> void:
	is_lit = true
	if light:
		light.visible = true
		SfxManager.play_sound_at("ignite_fire",global_position)
	anim_player.play("bonfire_liting")
	anim_player.queue("bonfire_burning")

func unlit_bonfire() -> void:
	is_lit = false
	burn_time_remaining = 0.0 
	anim_player.play("bonfire_unlit")
	if light:
		light.visible = false

func starve_bonfire() -> void:
	is_lit = false
	burn_time_remaining = 0.0
	anim_player.play("bonfire_unlit")
	if light:
		light.visible = false

func set_station_active(value: bool) -> void:
	is_active = value
	if player_in_range:
		if is_active:
			register_station()
		else:
			unregister_station()

func register_station() -> void:
	if not SignalBoot.active_stations.has(station_type):
		SignalBoot.active_stations.append(station_type)
		print("✅ Nearby station registered: ", station_type)

func unregister_station() -> void:
	if SignalBoot.active_stations.has(station_type):
		SignalBoot.active_stations.erase(station_type)
		print("❌ Left station range: ", station_type)


func _on_area_2d_body_entered(body: Node2D) -> void:
	
	print("gay")
	if is_preview or current_health <= 0: return 
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = true
		set_process(true)
		if is_active:
			register_station()

func _on_area_2d_body_exited(body: Node2D) -> void:
	if is_preview: return
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = false
		set_process(false)
		unregister_station()
