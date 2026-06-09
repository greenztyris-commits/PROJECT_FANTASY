extends Node
class_name HealthComponent

signal health_changed(current_health: int, max_health: int)
signal died


var max_health: int = 100
var current_health: int = 100

func take_damage(amount: int) -> void:
	if amount <= 0: return
	
	current_health = clampi(current_health - amount, 0, max_health)
	health_changed.emit(current_health, max_health)
	
	print(get_parent().name, " took ", amount, " damage. HP: ", current_health, "/", max_health)
	
	if current_health <= 0:
		die()

func heal(amount: int) -> void:
	if amount <= 0: return
	
	current_health = clampi(current_health + amount, 0, max_health)
	health_changed.emit(current_health, max_health)

func die() -> void:
	died.emit()
	
	get_parent().queue_free()
