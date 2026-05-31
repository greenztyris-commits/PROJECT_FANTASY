extends Resource
class_name ItemData
@export var item_name: String
@export var texture: Texture2D
enum item_type{NONE,FOOD,WEAPON,CLOTHES,ARMOR,COLLECTABLE}
enum equip_slot_type { NONE = 0, HEAD = 1, BODY = 2, LEG = 3, ARM = 4, ACTIVE = 5 }
@export var target_equip_slot: equip_slot_type = equip_slot_type.NONE
@export var ItemType : item_type
@export var is_stackable: bool = false
@export var max_stack_size: int = 99
@export var max_stack_size: int = 10
@export var time : float
@export_group("weapon")
@export var ATK : int
@export var PIERCE: int
@export var BLUNT: int
@export var SLASH: int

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
