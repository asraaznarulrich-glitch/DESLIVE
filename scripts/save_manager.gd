extends Node
class_name DesliveSaveManager

const SAVE_PATH := "user://deslive_save.json"

static func save_game(stats: Dictionary, player_position: Vector3) -> bool:
	var payload := {"version": 1, "stats": stats, "position": [player_position.x, player_position.y, player_position.z]}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(payload))
	return true

static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	return parsed if parsed is Dictionary and parsed.get("version", 0) == 1 else {}
