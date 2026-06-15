extends Node

const SAVE_PATH = "user://savegame.save"

## 📦 Gather data from all managers and write it to the disk
func save_game() -> void:
	var save_data = {
		"timestamp": Time.get_datetime_dict_from_system(),
		
		
		"stats": StatManager.stats.duplicate(true) if typeof(StatManager) != TYPE_NIL else {},
		
		
		"body_parts": BodyManager.stats.duplicate(true) if typeof(BodyManager) != TYPE_NIL else {},
		
	
		"resources": ResManager.current_resources.duplicate(true) if typeof(ResManager) != TYPE_NIL else {},
		
	
		"unlocked_recipes": SignalBoot.unlocked_recipes.duplicate() if "unlocked_recipes" in SignalBoot else [],
		
	
		"skills": SkillManager.skills.duplicate(true) if typeof(SkillManager) != TYPE_NIL else {}
	}
	
	# Open a secure stream to write the data file
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		# Convert the Dictionary data structure directly into text strings
		var json_string = JSON.stringify(save_data)
		file.store_string(json_string)
		file.close()
		print("💾 Game configuration successfully saved to: ", SAVE_PATH)
	else:
		push_error("❌ System Error: Cannot access local disk storage to save data!")

## 🔓 Read text from disk and re-inject it directly back into your managers
func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		print("ℹ️ No save file found. Starting a fresh new journey.")
		return
		
	var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var json_string = file.get_as_text()
		file.close()
		
		var json = JSON.new()
		var parse_result = json.parse(json_string)
		
		if parse_result == OK:
			var loaded_data = json.get_data() as Dictionary
			print("⚡ Save file successfully parsed! Restoring game world states...")
			
			
			if loaded_data.has("stats") and typeof(StatManager) != TYPE_NIL:
				StatManager.stats = loaded_data["stats"]
				
			
			if loaded_data.has("body_parts") and typeof(BodyManager) != TYPE_NIL:
				BodyManager.stats = loaded_data["body_parts"]
				
			
			if loaded_data.has("resources") and typeof(ResManager) != TYPE_NIL:
				ResManager.resources = loaded_data["resources"]
				
			# 🔮 4. Restore Blueprint Receipts
			if loaded_data.has("unlocked_recipes") and typeof(SignalBoot) != TYPE_NIL:
				if "unlocked_recipes" in SignalBoot:
					SignalBoot.unlocked_recipes = loaded_data["unlocked_recipes"]
					
			# 🔮 5. Restore Skill Progressions
			if loaded_data.has("skills") and typeof(SkillManager) != TYPE_NIL:
				SkillManager.skills = loaded_data["skills"]
				
			# Force update the UI bars layout to immediately reflect loaded values
			get_tree().call_group("body_ui_group", "ui_start")
			print("✅ All stats, skills, inventory, and blueprints restored successfully!")
		else:
			push_error("❌ Corrupted File: Failed to parse save file strings.")
