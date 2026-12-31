extends Node
class_name DesliveSaveManager

const SAVE_PATH := "user://deslive_save.json"
const SAVE_VERSION := 1
const MAX_POSITION := 10000.0

static func save_game(stats: Dictionary, player_position: Vector3) -> bool:
	if not _valid_stats(stats) or not _valid_position([player_position.x, player_position.y, player_position.z]):
		push_warning("DESLIVE: refused to save invalid game state.")
		return false
	var payload := {
		"version": SAVE_VERSION,
		"stats": stats.duplicate(true),
		"position": [player_position.x, player_position.y, player_position.z]
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("DESLIVE: unable to open save file for writing.")
		return false
	file.store_string(JSON.stringify(payload))
	file.flush()
	return file.get_error() == OK

static func load_game() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("DESLIVE: unable to open save file for reading.")
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary or parsed.get("version", 0) != SAVE_VERSION:
		return {}
	var saved_stats: Variant = parsed.get("stats", null)
	var saved_position: Variant = parsed.get("position", null)
	if not saved_stats is Dictionary or not saved_position is Array or saved_position.size() != 3:
		return {}
	if not _valid_position(saved_position) or not _valid_stats(saved_stats):
		return {}
	var normalized_stats: Dictionary = saved_stats.duplicate(true)
	# Older saves predate player progression; give them safe defaults.
	normalized_stats["xp"] = int(normalized_stats.get("xp", 0))
	normalized_stats["level"] = int(normalized_stats.get("level", 1))
	normalized_stats["daily_work_done"] = bool(normalized_stats.get("daily_work_done", false))
	normalized_stats["daily_study_done"] = bool(normalized_stats.get("daily_study_done", false))
	normalized_stats["daily_objective_claimed"] = bool(normalized_stats.get("daily_objective_claimed", false))
	var result: Dictionary = parsed.duplicate(true)
	result["stats"] = normalized_stats
	return result

static func _valid_position(position_data: Array) -> bool:
	if position_data.size() != 3:
		return false
	for coordinate in position_data:
		if not _is_finite_number(coordinate) or absf(float(coordinate)) > MAX_POSITION:
			return false
	return true

static func _valid_stats(stats: Dictionary) -> bool:
	for required_key in ["money", "energy", "health", "knowledge", "reputation", "day"]:
		if not stats.has(required_key) or not _is_finite_number(stats[required_key]):
			return false
	if float(stats.money) < 0.0 or float(stats.energy) < 0.0 or float(stats.energy) > 100.0:
		return false
	if float(stats.health) < 0.0 or float(stats.health) > 100.0:
		return false
	if float(stats.knowledge) < 0.0 or float(stats.reputation) < 0.0 or float(stats.day) < 1.0:
		return false
	if stats.has("xp") and (not _is_finite_number(stats.xp) or float(stats.xp) < 0.0):
		return false
	if stats.has("level") and (not _is_finite_number(stats.level) or float(stats.level) < 1.0):
		return false
	for flag in ["daily_work_done", "daily_study_done", "daily_objective_claimed"]:
		if stats.has(flag) and not (stats[flag] is bool):
			return false
	return true

static func _is_finite_number(value: Variant) -> bool:
	if not (value is int or value is float):
		return false
	return is_finite(float(value))
