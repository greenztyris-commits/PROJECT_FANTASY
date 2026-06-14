extends Resource
class_name ItemData
@export var item_name: String
@export var texture: Texture2D
enum item_type{NONE,FOOD,WEAPON,CLOTHES,ARMOR,COLLECTABLE}
enum equip_slot_type { NONE = 0, HEAD = 1, BODY = 2, LEG = 3, ARM = 4, ACTIVE = 5 }
@export var target_equip_slot: equip_slot_type = equip_slot_type.NONE
@export var ItemType : item_type
@export var is_stackable: bool = false
@export var max_stack_size: int = 10
@export var required_station: String = "none" 
@export_group("weapon")
@export var ATK : float
@export var PIERCE: float
@export var BLUNT: float
@export var SLASH: float

@export_group("food")
@export var HUNGER: int
@export var THISRT: int
@export var SANITY: int
@export var SLEEPNESS: int

@export_group("clothes")
@export var WARM: int
@export var EMCUM: int
@export var STYLE: int

@export_group("armor")
@export var DEF: int
@export var DEX: int
@export var FIRE:int
@export var FROST:int
@export var ROT:int
@export var DARK:int

@export_group("potion")
@export var HEATLH: int
@export var STAMINA: int
# Inside item_data.gd
@export_group("Material Yield")
@export var is_crafting_resource: bool = false
@export var resource_type: String = "" 
@export var yield_amount: int = 5    
@export_group("Crafting & Recipes")
@export var craft_time: float 
@export var recipe : Array[ItemData]
func get_active_stats() -> Dictionary:
	var stats: Dictionary = {}
	
	match ItemType:
		item_type.WEAPON:
			stats["ATK"] = ATK
			stats["PIERCE"] = PIERCE
			stats["BLUNT"] = BLUNT
			stats["SLASH"] = SLASH
			
		item_type.FOOD:
			stats["HUNGER"] = HUNGER
			stats["THIRST"] = THISRT
			stats["SANITY"] = SANITY
			stats["SLEEPNESS"] = SLEEPNESS
			
		item_type.CLOTHES:
			stats["WARM"] = WARM
			stats["ENCUM"] = EMCUM 
			stats["STYLE"] = STYLE
			
		item_type.ARMOR:
			stats["DEF"] = DEF
			stats["DEX"] = DEX
			stats["FIRE"] = FIRE
			stats["FROST"] = FROST
			stats["ROT"] = ROT
			stats["DARK"] = DARK
			
	return stats
