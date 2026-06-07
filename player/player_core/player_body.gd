extends CharacterBody2D
@export_category('physics')
@export var forward_speed: float = 150.0
@export var strafe_speed: float = 90.0
@export var backward_speed: float = 75.0
@export var acceleration: float = 15.0
@export var friction: float = 20.0

@export_category('Body')
@export var torso_rotation_speed: float = 10.0
@export var legs_rotation_speed: float = 12.0

@export_category("Damage")
@export var base_damage: int = 5
@export var weapon_orbit_distance: float = 20
@export var base_weapon_angle_offset: float = deg_to_rad(0) 
@export var weapon_texture_rotation_fix: float = deg_to_rad(0)
@export var flip_deadzone: float = 4.0 

@onready var torso_sprite: Sprite2D = $torso
@onready var legs_sprite: Sprite2D = $leg
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var weapon_hand: Sprite2D = $weapon_holder

var weapon_damage: int = 0
var is_attacking: bool = false
var attack_cooldown: float = 0.35
var cooldown_timer: float = 0.0
var stamina_spend : float = 50.0


var is_facing_right: bool = true


func update_weapon_fixed_position() -> void:

	var torso_dir = Vector2.RIGHT.rotated(torso_sprite.global_rotation)
	weapon_hand.position = torso_dir * weapon_orbit_distance
	
	weapon_hand.rotation = torso_sprite.global_rotation + base_weapon_angle_offset + weapon_texture_rotation_fix

func _ready() -> void:
	StatManager.resource_changed.connect(level_up)
	SignalBoot.equip_stat_applied.connect(_on_item_equipped)
	SignalBoot.equip_stat_removed.connect(_on_item_unequipped)
	weapon_hand.texture = null
	weapon_hand.centered = true

func _process(delta: float) -> void:
	if cooldown_timer > 0:
		cooldown_timer -= delta

	if weapon_hand.texture != null and not is_attacking:
		update_weapon_fixed_position()

	if Input.is_action_just_pressed("attack") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		if cooldown_timer <= 0 and not is_combat_ui_focused():
			if weapon_hand.texture != null and not is_attacking:
				perform_attack()

func perform_attack() -> void:
	is_attacking = true
	cooldown_timer = attack_cooldown
	
	var total_damage = base_damage + weapon_damage
	var tween = create_tween().set_parallel(false)
	
	var current_torso_angle = torso_sprite.global_rotation
	var base_angle = current_torso_angle + base_weapon_angle_offset + weapon_texture_rotation_fix
	

	var slash_arc = deg_to_rad(75)
	var start_rotation = base_angle - slash_arc
	var end_rotation = base_angle + slash_arc
	
	tween.tween_property(weapon_hand, "rotation", end_rotation, 0.15).from(start_rotation).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	
	tween.tween_property(weapon_hand, "rotation", base_angle, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	tween.tween_callback(func(): 
		is_attacking = false
	)
	
	_deal_damage_to_enemies(total_damage)

func _deal_damage_to_enemies(damage_amount: int) -> void:

	var query = PhysicsShapeQueryParameters2D.new()
	
	var circle = CircleShape2D.new()
	circle.radius = 55.0 
	query.shape = circle
	var strike_vector = Vector2.RIGHT.rotated(torso_sprite.global_rotation)
	var strike_position = global_position + (strike_vector * (weapon_orbit_distance + 20.0))
	
	query.transform = Transform2D(0, strike_position)
	
	var space_state = get_world_2d().direct_space_state
	var results = space_state.intersect_shape(query)
	
	for result in results:
		var target = result["collider"]
		
		
		if target != self and target.has_method("take_damage"):
			target.take_damage(damage_amount)

func is_combat_ui_focused() -> bool:
	var inv = get_parent().get_node_or_null("InventoryMenu")
	return inv.visible if inv else false

func _on_item_equipped(item: ItemData) -> void:
	if item.ItemType == ItemData.item_type.WEAPON:
		weapon_hand.texture = item.texture
		weapon_hand.show()
		
		weapon_hand.offset = Vector2(item.texture.get_size().x / 3, 0)
		update_weapon_fixed_position()
		
		var stats = item.get_active_stats()
		if stats.has("ATK"):
			weapon_damage = stats["ATK"]

func _on_item_unequipped(item: ItemData) -> void:
	if item.ItemType == ItemData.item_type.WEAPON:
		weapon_hand.texture = null
		weapon_hand.hide()
		weapon_damage = 0

func level_up(_type :String, _amount: float):
	var expirence = StatManager.get_amount("exp")
	if expirence >= 1000:
		StatManager.spend_resource("exp",1000)
		SkillManager.add_resource("perk",3)
		SkillManager.add_resource("level",1)
		SkillManager.add_resource("point",10)

func _physics_process(delta: float) -> void:
	var target_torso_rot = global_position.direction_to(get_global_mouse_position()).angle()
	torso_sprite.global_rotation = rotate_toward(torso_sprite.global_rotation, target_torso_rot, torso_rotation_speed * delta)
	
	var input_dir = Input.get_vector("left", "right", "up", "down")
	
	if input_dir != Vector2.ZERO:
		var target_legs_rot = input_dir.angle()
		legs_sprite.global_rotation = rotate_toward(legs_sprite.global_rotation, target_legs_rot, legs_rotation_speed * delta)
		
		if Input.is_action_pressed("run"):
			animation_player.play("run")
			var move_speed = get_contextual_speed(input_dir) * 1.5 
			velocity = velocity.move_toward(input_dir * move_speed, acceleration * 2)
			StatManager.spend_resource("stamina", stamina_spend * delta)
		else:
			animation_player.play("walk")
			var move_speed = get_contextual_speed(input_dir)
			velocity = velocity.move_toward(input_dir * move_speed, acceleration)
			
	else:
		legs_sprite.global_rotation = rotate_toward(legs_sprite.global_rotation, torso_sprite.global_rotation, legs_rotation_speed * delta)
		animation_player.play("idle")
		velocity = velocity.move_toward(Vector2.ZERO, friction)

	move_and_slide()

func get_contextual_speed(input_dir: Vector2) -> float:
	var facing_dir = Vector2.RIGHT.rotated(torso_sprite.global_rotation)
	var dot = facing_dir.dot(input_dir.normalized())
	
	if dot >= 0.0:
		return lerp(strafe_speed, forward_speed, dot)
	else:
		return lerp(strafe_speed, backward_speed, abs(dot))
