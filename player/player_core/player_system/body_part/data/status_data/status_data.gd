extends Resource
class_name statusData
@export var name: String
@export var texture : Texture2D
@export var description : String
@export var duration: float = 10.0 # Total time the effect lasts in seconds
@export var tick_interval: float = 1.0 # How often it hits the player (e.g., every 1.0 second)
# effect
@export_category("Positive Effects")
@export var heals_body: bool = false
@export var stat_boost: String = ""
@export var boost_amount: float = 0.0

@export_category("Negative Effects")
@export var damage_body: bool = false
@export var target_limb: String = "torso" # head, torso, l_arm, r_arm, l_leg, r_leg
@export var damage_amount: float = 0.0
@export var stat_debuffs: Dictionary = {} # e.g. {"stamina": 25.0}
