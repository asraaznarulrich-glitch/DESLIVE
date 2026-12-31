extends Node
class_name DesliveSaveManager

const SAVE_PATH := "user://deslive_save.json"

static func save_game(stats: Dictionary, player_position: Vector3) -> bool:
	var payload := {
		"version": 1,
		"stats": stats.duplicate(true),
		"position": [player_position.x, player_position.y, player_position.z]
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("DESLIVE: unable to open save file for writing.")
		return false
	file.store_string(JSON.stringify(payload))
	return file.get_error() == OK

static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("DESLIVE: unable to open save file for reading.")
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or parsed.get("version", 0) != 1:
		return {}
	var saved_stats: Variant = parsed.get("stats", null)
	var saved_position: Variant = parsed.get("position", null)
	if not saved_stats is Dictionary or not saved_position is Array or saved_position.size() != 3:
		return {}
	for coordinate in saved_position:
		if not (coordinate is int or coordinate is float):
			return {}
	for optional_key in ["xp", "level"]:
		if saved_stats.has(optional_key) and not (saved_stats[optional_key] is int or saved_stats[optional_key] is float):
			return {}
	if int(saved_stats.get("xp", 0)) < 0 or int(saved_stats.get("level", 1)) < 1:
		return {}
	for required_key in ["money", "energy", "health", "knowledge", "reputation", "day"]:
		if not saved_stats.has(required_key) or not (saved_stats[required_key] is int or saved_stats[required_key] is float):
			return {}
	return parsed
