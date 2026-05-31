extends Resource
class_name  crafting
@export var recipe_name : String = "new name"
@export var description : String ="description"
@export var time : int
@export var matierial : String = "matierial "
@export var texture : Texture2D
@export var schema : Array[ItemData]
enum crafting_type{None,ARMORY,FOOD,TOOL,BUILDING}
@export var recipe_tyoe: crafting_type
