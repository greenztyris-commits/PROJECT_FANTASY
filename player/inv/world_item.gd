extends Area2D
class_name DroppedItem

@onready var sprite_2d: Sprite2D = $Sprite2D

@export var item_data: ItemData:
	set(value):
		item_data = value
		if is_node_ready():
			_update_visuals()

var player_is_hovering: bool = false

func _ready() -> void:
	
	_update_visuals() 
	_play_drop_animation()

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	

func _update_visuals() -> void:
	if item_data and sprite_2d:
		sprite_2d.texture = item_data.texture

func _play_drop_animation() -> void:
	var tween = create_tween().set_parallel(true)
	sprite_2d.scale = Vector2.ZERO
	tween.tween_property(sprite_2d, "scale", Vector2(1.0, 1.0), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var random_offset = Vector2(randf_range(-15, 15), randf_range(-15, 15))
	tween.tween_property(self, "global_position", global_position + random_offset, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _unhandled_input(event: InputEvent) -> void:
	if player_is_hovering and event.is_action_pressed("interact"):
		_pick_up_item()


func _on_body_entered(body: Node2D) -> void:
	var is_player = body.is_in_group("player") or (body.get_parent() and body.get_parent().is_in_group("player"))
	if is_player:
		player_is_hovering = true
		print("Player entered pickup zone. Press your interact key!")

func _on_body_exited(body: Node2D) -> void:
	var is_player = body.is_in_group("player") or (body.get_parent() and body.get_parent().is_in_group("player"))
	if is_player:
		player_is_hovering = false
		print("Player left pickup zone.")

# Inside your dropped_item.gd script
@export var despawn_time_seconds: float = 300.0 # 5 minutes by default


func _start_despawn_timer() -> void:
	var life_timer = Timer.new()
	life_timer.wait_time = despawn_time_seconds
	life_timer.one_shot = true
	life_timer.autostart = true
	
	# Connect the timer to automatically delete the item when it runs out
	life_timer.timeout.connect(func():
		print("⏳ Item '", item_data.item_name, "' expired and despawned from the ground.")
		queue_free()
	)
	add_child(life_timer)

func _process_direct_pickup() -> void:
	if not item_data:
		queue_free()
		return

	# Check if this item is a raw crafting material
	if "is_crafting_resource" in item_data and item_data.is_crafting_resource:
		var mat_type = item_data.resource_type 
		var mat_qty = item_data.yield_amount     
		
	
		
		if has_node("/root/ResManager"):
			
			get_node("/root/ResManager").add_resource(mat_type, mat_qty)
		elif has_node("/root/StatManager"):
			
			StatManager.add_resource(mat_type, mat_qty)
		else:
			push_warning("No resource manager found! Collected item had nowhere to store data.")
			

		queue_free()

func _pick_up_item() -> void:
	if item_data == null: return
	
	# 🪵 PATH A: Direct Harvesting Loop (Wood, Stone, Iron, etc.)
	if "is_crafting_resource" in item_data and item_data.is_crafting_resource:
		print("⛏️ Item identified as raw resource. Routing to direct pickup terminal...")
		_process_direct_pickup()
		return # Stop execution here so it doesn't process backpack inventory logic!
		
	
	var file_name: String = item_data.resource_path.get_file().get_basename()	
	var main_inventory = get_tree().get_first_node_in_group("inventory_main") as Inventory
	
	if main_inventory:
		if main_inventory.is_inventory_full(file_name):
			print("🎒 Your backpack is completely full! Cannot pick up: ", file_name)
			return 
			
	print("Player manually picked up to backpack: ", file_name)
	SignalBoot.add_items_by_name.emit([file_name])
	queue_free()
	
