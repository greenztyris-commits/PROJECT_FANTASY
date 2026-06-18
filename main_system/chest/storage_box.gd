extends Node2D

@export var max_slots: int = 12
@export var chest_data: InventoryData # Reusing your InventoryData resource structure
@onready var collision_shape_2d: CollisionShape2D = $"../Area2D/CollisionShape2D"

var player_in_range: bool = false
var is_constructed: bool = false

func _ready():
	is_constructed = false 
	
	# Blueprint physics tracking
	if has_node("../StaticBody2D/CollisionShape2D"):
		$"../StaticBody2D/CollisionShape2D".disabled = true
		
	if get_parent().has_signal("on_fininsh"):
		$"..".on_fininsh.connect(func(): 
			is_constructed = true
			if has_node("../StaticBody2D/CollisionShape2D"):
				$"../StaticBody2D/CollisionShape2D".disabled = false
		)
	else:
		is_constructed = true
		
	
	chest_data = InventoryData.new()
	chest_data.items.resize(max_slots) 

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		if is_constructed and player_in_range:
			
			var storage_layer = get_tree().get_first_node_in_group("storage_box_ui_layer") as StorageBoxUI
			
			if storage_layer == null:
				print(" Godot could not find any UI node in group ")
				return
				
			
			if storage_layer.panel_container.visible:
				SignalBoot.close_chest.emit()
			else:
				storage_layer.open_storage(self)

func _on_area_2d_body_entered(body: Node2D) -> void:
	print("PHYSICAL CONTACT DETECTED with node named: ", body.name)
	print("   -> Node Groups: ", body.get_groups())
	
	# Open up the check to catch alternative naming structures
	if body.is_in_group("player") or body.name.to_lower().contains("player"):
		player_in_range = true

func _on_area_2d_body_exited(body: Node2D) -> void:
	print("🚗 Node left the chest area: ", body.name)
	if body.is_in_group("player") or body.name.to_lower().contains("player"):
		player_in_range = false
		SignalBoot.close_chest.emit()
