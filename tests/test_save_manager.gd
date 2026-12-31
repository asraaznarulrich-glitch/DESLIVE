extends SceneTree

const SaveManager = preload("res://scripts/save_manager.gd")

func _initialize() -> void:
	var initial_stats := {
		"money": 120,
		"energy": 85,
		"health": 100,
		"knowledge": 12,
		"reputation": 0,
		"day": 1,
		"xp": 45,
		"level": 2
	}
	assert(SaveManager.save_game(initial_stats, Vector3(1.0, 0.2, 3.0)), "Valid save should succeed.")
	var restored: Dictionary = SaveManager.load_game()
	assert(not restored.is_empty(), "Saved state should load.")
	assert(restored.stats.level == 2 and restored.stats.xp == 45, "Progression must survive save/load.")
	assert(restored.stats.money == 120, "Core stats must survive save/load.")
	assert(restored.stats.daily_work_done == false, "Legacy saves must receive daily objective defaults.")

	var invalid_stats: Dictionary = initial_stats.duplicate(true)
	invalid_stats.energy = 101
	assert(not SaveManager.save_game(invalid_stats, Vector3.ZERO), "Energy above 100 must be rejected.")
	assert(not SaveManager.save_game(initial_stats, Vector3(20000.0, 0.0, 0.0)), "Out-of-world positions must be rejected.")
	var invalid_objective: Dictionary = initial_stats.duplicate(true)
	invalid_objective["daily_work_done"] = "yes"
	assert(not SaveManager.save_game(invalid_objective, Vector3.ZERO), "Malformed objective flags must be rejected.")
	var still_valid: Dictionary = SaveManager.load_game()
	assert(still_valid.stats.level == 2, "Rejected saves must not overwrite the last valid save.")

	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://deslive_save.json"))
	print("DESLIVE save-manager tests passed.")
	quit()
