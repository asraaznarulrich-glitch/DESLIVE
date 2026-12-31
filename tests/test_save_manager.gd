extends SceneTree

const SaveManager = preload("res://scripts/save_manager.gd")
const StationScript = preload("res://scripts/activity_station.gd")
const DailyObjective = preload("res://scripts/daily_objective.gd")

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
	var negative_money: Dictionary = initial_stats.duplicate(true)
	negative_money.money = -1
	assert(not SaveManager.save_game(negative_money, Vector3.ZERO), "Negative money must be rejected.")
	var invalid_health: Dictionary = initial_stats.duplicate(true)
	invalid_health.health = 101
	assert(not SaveManager.save_game(invalid_health, Vector3.ZERO), "Health above 100 must be rejected.")
	var missing_required_stat: Dictionary = initial_stats.duplicate(true)
	missing_required_stat.erase("day")
	assert(not SaveManager.save_game(missing_required_stat, Vector3.ZERO), "Saves missing required stats must be rejected.")
	var invalid_objective: Dictionary = initial_stats.duplicate(true)
	invalid_objective["daily_work_done"] = "yes"
	assert(not SaveManager.save_game(invalid_objective, Vector3.ZERO), "Malformed objective flags must be rejected.")
	var still_valid: Dictionary = SaveManager.load_game()
	assert(still_valid.stats.level == 2, "Rejected saves must not overwrite the last valid save.")

	var objective_stats: Dictionary = initial_stats.duplicate(true)
	var first_goal_step: Dictionary = DailyObjective.apply_activity(objective_stats, "work")
	assert(not first_goal_step.completed and first_goal_step.stats.daily_work_done, "Work should mark the first daily objective step.")
	var second_goal_step: Dictionary = DailyObjective.apply_activity(first_goal_step.stats, "study")
	assert(second_goal_step.completed and second_goal_step.stats.money == 220, "Completing work and study should grant 100 bonus credits once.")
	var repeated_goal_step: Dictionary = DailyObjective.apply_activity(second_goal_step.stats, "study")
	assert(not repeated_goal_step.completed and repeated_goal_step.stats.money == 220, "The daily reward must not be claimable twice.")
	var next_day_stats: Dictionary = DailyObjective.reset_for_new_day(second_goal_step.stats)
	assert(not next_day_stats.daily_work_done and not next_day_stats.daily_study_done and not next_day_stats.daily_objective_claimed, "Rest/new day should reset daily objective flags.")

	var work_station = StationScript.new()
	work_station.activity_id = "work"
	var work_result: Dictionary = work_station.interact(initial_stats)
	assert(work_result.ok and work_result.stats.money == 200, "Work should award 80 credits.")
	assert(work_result.stats.energy == 70, "Work should consume 15 energy.")
	var exhausted_stats: Dictionary = initial_stats.duplicate(true)
	exhausted_stats.energy = 10
	var blocked_work: Dictionary = work_station.interact(exhausted_stats)
	assert(not blocked_work.ok, "Work must be blocked when energy is insufficient.")
	work_station.free()

	var study_station = StationScript.new()
	study_station.activity_id = "study"
	var study_result: Dictionary = study_station.interact(initial_stats)
	assert(study_result.ok and study_result.stats.knowledge == 20, "Study should award 8 knowledge.")
	assert(study_result.stats.energy == 75, "Study should consume 10 energy.")
	study_station.free()

	var market_station = StationScript.new()
	market_station.activity_id = "market"
	var market_stats: Dictionary = initial_stats.duplicate(true)
	market_stats.health = 70
	market_stats.energy = 50
	var market_result: Dictionary = market_station.interact(market_stats)
	assert(market_result.ok and market_result.stats.money == 95, "Market should charge 25 credits.")
	assert(market_result.stats.health == 88 and market_result.stats.energy == 60, "Market supplies should restore health and energy.")
	var poor_market_result: Dictionary = market_station.interact({"money": 10, "energy": 50, "health": 50})
	assert(not poor_market_result.ok, "Market purchases must be blocked without enough credits.")
	market_station.free()

	var rest_station = StationScript.new()
	rest_station.activity_id = "rest"
	var rest_result: Dictionary = rest_station.interact(initial_stats)
	assert(rest_result.ok and rest_result.stats.day == 2, "Rest should advance the day.")
	assert(rest_result.stats.energy == 100, "Rest should restore energy up to its cap.")
	assert(rest_result.stats.health == 100, "Rest should restore health up to its cap.")
	rest_station.free()

	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://deslive_save.json"))
	print("DESLIVE save and gameplay regression tests passed.")
	quit()
