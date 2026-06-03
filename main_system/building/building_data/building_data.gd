extends Resource
class_name BuildingData

@export var name: String = "Structure"
@export var scene_to_place: PackedScene
@export var icon: Texture2D
@export var grid_size: Vector2i = Vector2i(1, 1) # Width and height in tiles
