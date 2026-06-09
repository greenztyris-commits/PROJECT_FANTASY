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
var ground_item_scene = preload("res://player/inv/world_item.tscn") 

<<<<<<< HEAD
var is_exhausted: bool = false
var stamina_spend : float = 80.0
@export var base_damage: int = 5
=======
>>>>>>> dd626c79fcbe9ca29ebfc24389b0616895f770fd
var weapon_damage: int = 0
var is_attacking: bool = false
var attack_cooldown: float = 0.35
var cooldown_timer: float = 0.0
var stamina_spend : float = 50.0


var is_facing_right: bool = true
var stam_status : bool = true
signal footstep_emitted(pos: Vector2, loudness: float)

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
	SignalBoot.player_dies.connect(_on_player_died)
	ReManager.current_spawn_position = global_position
	


func _process(delta: float) -> void:
	if cooldown_timer > 0:
		cooldown_timer -= delta
	stamina_check()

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
	

	var slash_arc = deg_to_rad(-90)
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
		
		if target == self: 
			continue
			
		var health_comp = target.find_child("health_component", true, false)
		
	
		if not health_comp:
			health_comp = target.find_child("HealthComponent", true, false)
		if not health_comp and target.has_node("health_component"):
			health_comp = target.get_node("health_component")
		if not health_comp and target.has_node("HealthComponent"):
			health_comp = target.get_node("HealthComponent")
			
		if health_comp and health_comp.has_method("take_damage"):
			health_comp.take_damage(damage_amount)
			print("💥 SUCCESS! Dealt ", damage_amount, " damage to ", target.name, ".")
		else:
			if target.has_method("take_damage"):
				target.take_damage(damage_amount)
			else:
				print("⚠️ Overlapped with ", target.name, " but it doesn't have a health_component node attached!")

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

func on_recieve_damage() -> void:
	var damage_amount: int = 10
	
	if has_node("StatManager") or ResourceLoader.exists("res://..."): 
		StatManager.spend_resource("health", damage_amount)
		print(damage_amount)
	

func stamina_check():
	var current_stamina = StatManager.get_amount("stamina")
	
	# 1. If stamina drops to 0 or below, trigger exhaustion lock
	if current_stamina <= 0:
		is_exhausted = true
		stam_status = false
		
	# 2. If the player is exhausted, they MUST wait until it hits 100 to break the lock
	elif is_exhausted:
		if current_stamina >= 100:
			is_exhausted = false
			stam_status = true
		else:
			stam_status = false # Still recovering...
			
	# 3. Normal state (Not exhausted, plenty of stamina)
	else:
		stam_status = true
	
func level_up(_type :String, _amount: float):
	var expirence = StatManager.get_amount("exp")
	if expirence >= 1000:
		StatManager.spend_resource("exp",1000)
		SkillManager.add_resource("perk",3)
		SkillManager.add_resource("level",1)
		SkillManager.add_resource("point",10)

func _physics_process(delta: float) -> void:
	# 🧼 Update our stamina status and exhaustion locks immediately
	stamina_check()

	var target_torso_rot = global_position.direction_to(get_global_mouse_position()).angle()
	torso_sprite.global_rotation = rotate_toward(torso_sprite.global_rotation, target_torso_rot, torso_rotation_speed * delta)
	
	var input_dir = Input.get_vector("left", "right", "up", "down")
	
	if input_dir != Vector2.ZERO:
		var target_legs_rot = input_dir.angle()
		legs_sprite.global_rotation = rotate_toward(legs_sprite.global_rotation, target_legs_rot, legs_rotation_speed * delta)
		
		# This condition now respects our exhaustion lock!
		if Input.is_action_pressed("run") and stam_status:
			animation_player.play("run")
			var move_speed = get_contextual_speed(input_dir) * 1.5 
			velocity = velocity.move_toward(input_dir * move_speed, acceleration * 2)
			
			StatManager.spend_resource("stamina", stamina_spend * delta)
			var loudness = 2
			footstep_emitted.emit(global_position, loudness)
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



func _on_player_died() -> void:
	print("💀 Death sequence initiated...")
	
	if not ground_item_scene:
		push_error("❌ CRITICAL: ground_item_scene is NULL! Check your preload path at the top of the player script!")
	
	var player_inv_node = get_node_or_null("Inventory")
	
	if player_inv_node and player_inv_node.current_inventory_data:
		var backpack_data = player_inv_node.current_inventory_data
		print("🎒 Found player inventory data. Total slots to check: ", backpack_data.items.size())
		
		for i in range(backpack_data.items.size()):
			var current_item = backpack_data.items[i]
			
			if current_item != null:
				var item_name = current_item.resource_path.get_file().get_basename()
				print("📦 Attempting to drop item: ", item_name)
				
				if ground_item_scene:
					var drop = ground_item_scene.instantiate()
					
					drop.global_position = global_position
					
					if "item_data" in drop:
						drop.item_data = current_item
						print("✅ Successfully assigned item_data to drop scene.")
					else:
						push_error("⚠️ Drop scene does not have an 'item_data' variable! It won't know what texture to display.")
					
					get_tree().current_scene.add_child(drop)
					print("🌍 Drop scene added to current world scene at position: ", drop.global_position)
				
				backpack_data.items[i] = null
		
		if player_inv_node.has_method("populate_grid"):
			player_inv_node.populate_grid()
	else:
		push_error("❌ Could not find the player inventory node or its data registry!")

	if ReManager.has_method("show_death_screen"):
		ReManager.show_death_screen()
	else:
		ReManager.respawn_player()
	
	queue_free()
