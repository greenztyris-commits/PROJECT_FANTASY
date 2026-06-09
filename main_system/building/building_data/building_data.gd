extends Resource
class_name BuildingData

@export var name: String = "Structure"
@export var scene_to_place: PackedScene
@export var texture: Texture2D
@export var description : String
@export var required_tools: Array[ItemData] = []
enum type_building{NONE,HOUSE,FUNITURE,WORK_SHOP}
@export var building_type: type_building
# {"wood": 5, "stone": 3, "iron_bar": 2}
@export var required_materials: Dictionary = {}
@export var stone: int
@export var wood : int
@export var scrap : int

@export var is_wall: bool = false
@export var health: int = 800
