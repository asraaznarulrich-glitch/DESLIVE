extends RefCounted
class_name DesliveDailyObjective

static func apply_activity(current_stats: Dictionary, activity_id: String) -> Dictionary:
	var updated: Dictionary = current_stats.duplicate(true)
	updated["daily_work_done"] = bool(updated.get("daily_work_done", false))
	updated["daily_study_done"] = bool(updated.get("daily_study_done", false))
	updated["daily_objective_claimed"] = bool(updated.get("daily_objective_claimed", false))
	if activity_id == "work":
		updated["daily_work_done"] = true
	elif activity_id == "study":
		updated["daily_study_done"] = true
	var completed := false
	if updated["daily_work_done"] and updated["daily_study_done"] and not updated["daily_objective_claimed"]:
		updated["daily_objective_claimed"] = true
		updated["money"] = int(updated.get("money", 0)) + 100
		completed = true
	return {"stats": updated, "completed": completed}

static func reset_for_new_day(current_stats: Dictionary) -> Dictionary:
	var updated: Dictionary = current_stats.duplicate(true)
	updated["daily_work_done"] = false
	updated["daily_study_done"] = false
	updated["daily_objective_claimed"] = false
	return updated
