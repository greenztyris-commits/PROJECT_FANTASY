extends Resource
class_name skillResource


@export var skill_name : String
@export var description : String
@export var texture : Texture2D
@export var cost : int
@export_group("unlock")
@export var crafting_arr: Array[crafting] = []
@export var building_arr: Array[BuildingData]= []
@export_group("player_attribute")
@export var STR : int
@export var DEX : int
@export var INT : int
@export_group("player_statistic")
@export var LIFE : int
@export var STAM : int
@export_group("combat")
@export var SPELL : int
@export var CRT_C : int
@export var EVA : int
@export var CRT_D : int
@export_group("resitance")
@export var SLASH : int
@export var PIERCE : int
@export var BLUNT  : int
@export var FIRE : int
@export var FROST : int
@export var DARK : int
@export var ROT : int
@export var POS : int
@export_group("ability_utility")

@export var PERCEPTION : int
@export var LOOT : int
@export var LOCK : int
@export var STEALTH : int
