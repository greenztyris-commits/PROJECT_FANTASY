extends Node2D

@onready var anim_player: AnimationPlayer = $AnimationPlayer
@onready var light: PointLight2D = $PointLight2D

@onready var physics_collision: CollisionShape2D = $StaticBody2D/CollisionShape2D

@export var is_preview: bool = true 
var player_in_range: bool = false
var is_lit: bool = false

var burn_time_remaining: float = 0.0
const FUEL_COST: int = 10
const BURN_DURATION: float = 900.0 

func _ready() -> void:
	$"..".on_fininsh.connect(place_bonfire)
	$"..".on_fininsh.connect(func():physics_collision.disabled=false)
	anim_player.play("bonfire_bare")
	if light:
		light.visible = false
		
	if is_preview and physics_collision:
		physics_collision.disabled = true

func _process(delta: float) -> void:
	if is_preview:
		return

	if player_in_range and Input.is_action_just_pressed("add_wood"):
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


func place_bonfire() -> void:
	is_preview = false
	
	
	if physics_collision:
		physics_collision.disabled = false
		
	print("🔨 Bonfire placed in the world! Collisions and interactions are now ACTIVE.")

func ignite_bonfire() -> void:
	is_lit = true
	if light:
		light.visible = true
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


func _on_area_2d_body_entered(body: Node2D) -> void:
	print("gay")
	if is_preview: return 
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	if is_preview: return
	if body.is_in_group("player") or body.name == "Player":
		player_in_range = false
