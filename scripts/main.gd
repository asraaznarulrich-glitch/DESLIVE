extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const StationScript = preload("res://scripts/activity_station.gd")
const SaveManager = preload("res://scripts/save_manager.gd")
const DailyObjective = preload("res://scripts/daily_objective.gd")

var player: CharacterBody3D
var stats := {"money": 120, "energy": 85, "health": 100, "knowledge": 12, "reputation": 0, "day": 1, "xp": 0, "level": 1, "daily_work_done": false, "daily_study_done": false}
var stations: Array[ActivityStation] = []
var hud: CanvasLayer
var stats_label: Label
var prompt_label: Label
var message_label: Label
var quest_label: Label
var nearest_station: ActivityStation

func _ready() -> void:
	_build_environment()
	_build_player()
	_build_stations()
	_build_hud()
	_restore_saved_game()
	_refresh_hud()
	if stats.get("_restored", false):
		stats.erase("_restored")
		_show_message("Welcome back. Your progress has been restored.")
	else:
		_show_message("Welcome to DESLIVE. Your future starts today.")

func _notification(what: int) -> void:
	# Mobile operating systems may suspend the app without a normal quit event.
	if what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if is_instance_valid(player):
			SaveManager.save_game(stats, player.global_position)

func _process(delta: float) -> void:
	var movement_input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if Input.is_action_pressed("run") and movement_input.length() > 0.1 and stats.energy > 0:
		var displayed_energy := int(stats.energy)
		stats.energy = maxf(0.0, float(stats.energy) - 5.0 * delta)
		if int(stats.energy) != displayed_energy:
			_refresh_hud()
	player.sprint_available = stats.energy > 0.0
	nearest_station = _find_nearest_station()
	if nearest_station:
		prompt_label.text = "E  •  " + nearest_station.title + " — " + nearest_station.description
	else:
		prompt_label.text = "Explore the neighbourhood and approach an activity."

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact"):
		_use_nearest_station()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F5:
			_save()
		elif event.keycode == KEY_F9:
			_load()

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.48, 0.58, 0.72)
	environment.ambient_light_energy = 0.7
	world_env.environment = environment
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

	_add_box("Ground", Vector3(0, -0.35, 0), Vector3(48, 0.6, 48), Color(0.19, 0.27, 0.25), true)
	_add_box("Main road", Vector3(0, -0.02, 0), Vector3(8, 0.08, 42), Color(0.12, 0.15, 0.18), false)
	_add_box("Cross street", Vector3(0, 0.0, -8), Vector3(42, 0.08, 5), Color(0.12, 0.15, 0.18), false)
	# Invisible perimeter colliders keep the player inside the playable neighbourhood.
	_add_boundary("Boundary_North", Vector3(0, 2, -24), Vector3(50, 4, 1))
	_add_boundary("Boundary_South", Vector3(0, 2, 24), Vector3(50, 4, 1))
	_add_boundary("Boundary_West", Vector3(-24, 2, 0), Vector3(1, 4, 50))
	_add_boundary("Boundary_East", Vector3(24, 2, 0), Vector3(1, 4, 50))
	for i in range(6):
		var x := -18.0 + float(i) * 7.2
		_add_box("Building_%d" % i, Vector3(x, 2.2 + float(i % 3) * 0.65, -15), Vector3(4.8, 4.4 + float(i % 3) * 1.3, 5.5), [Color(0.28,0.36,0.43), Color(0.36,0.34,0.31), Color(0.22,0.34,0.36)][i % 3], false)
		_add_box("BuildingSide_%d" % i, Vector3(x, 2.0, 16), Vector3(5.2, 4.0, 5.5), Color(0.31, 0.35, 0.39), false)
	for i in range(12):
		var tree := Node3D.new()
		tree.position = Vector3(-20 + float(i) * 3.6, 0, 7 if i % 2 == 0 else -5)
		add_child(tree)
		_add_box_to(tree, "Trunk", Vector3(0, 0.8, 0), Vector3(0.35, 1.6, 0.35), Color(0.28,0.18,0.12), false)
		_add_sphere_to(tree, "Canopy", Vector3(0, 2.0, 0), 0.95, Color(0.12,0.38,0.27))

func _build_player() -> void:
	player = PlayerScript.new()
	player.name = "Player"
	player.position = Vector3(0, 0.2, 5)
	add_child(player)

func _build_stations() -> void:
	_add_station("work", "WORK HUB", "Earn money and build your reputation.", "Start shift", Vector3(-6, 0, -3), Color(0.18, 0.55, 0.75))
	_add_station("study", "LEARNING CENTRE", "Invest in your knowledge and skills.", "Study", Vector3(6, 0, -3), Color(0.48, 0.36, 0.76))
	_add_station("rest", "YOUR HOME", "Rest, recover and begin a new day.", "Rest", Vector3(-6, 0, 7), Color(0.18, 0.62, 0.48))
	_add_station("market", "CITY MARKET", "Buy supplies to take care of yourself.", "Shop", Vector3(6, 0, 7), Color(0.78, 0.52, 0.2))

func _add_station(id: String, title: String, detail: String, label: String, pos: Vector3, tint: Color) -> void:
	var station = StationScript.new()
	station.configure(id, title, detail, label, tint)
	station.position = pos
	station.add_to_group("activity_stations")
	add_child(station)
	stations.append(station)
	var marker := Label3D.new()
	marker.text = title
	marker.font_size = 40
	marker.position = Vector3(0, 2.0, 0)
	marker.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	marker.modulate = Color(0.94, 0.96, 0.98)
	station.add_child(marker)

func _find_nearest_station() -> ActivityStation:
	var best: ActivityStation
	var best_distance := 3.8
	for station: ActivityStation in stations:
		var distance := player.global_position.distance_to(station.global_position)
		if distance < best_distance:
			best_distance = distance
			best = station
	return best

func _use_nearest_station() -> void:
	if nearest_station == null:
		_show_message("Move closer to a location to interact.")
		return
	var previous_day := int(stats.day)
	var objective_completed := false
	var result: Dictionary = nearest_station.interact(stats)
	if result.get("ok", false):
		stats = result.stats
		if int(stats.day) != previous_day:
			stats = DailyObjective.reset_for_new_day(stats)
		else:
			objective_completed = _update_daily_objective(nearest_station.activity_id)
		_grant_progress(nearest_station.activity_id)
		_refresh_hud()
	if objective_completed:
		_show_message("DAILY GOAL COMPLETE! +100 credits and +30 XP.")
	else:
		_show_message(result.get("message", "Activity unavailable."))

func _build_hud() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.add_child(root)

	var top := PanelContainer.new()
	top.position = Vector2(20, 18)
	top.custom_minimum_size = Vector2(420, 150)
	root.add_child(top)
	var top_box := VBoxContainer.new()
	top.add_child(top_box)
	var brand := Label.new()
	brand.text = "DESLIVE  /  YOUR FUTURE, YOUR WAY"
	brand.add_theme_color_override("font_color", Color(0.18, 0.78, 0.71))
	brand.add_theme_font_size_override("font_size", 18)
	top_box.add_child(brand)
	stats_label = Label.new()
	stats_label.add_theme_font_size_override("font_size", 15)
	top_box.add_child(stats_label)
	quest_label = Label.new()
	quest_label.add_theme_font_size_override("font_size", 13)
	quest_label.add_theme_color_override("font_color", Color(0.98, 0.82, 0.42))
	top_box.add_child(quest_label)

	var prompt_panel := PanelContainer.new()
	prompt_panel.anchor_left = 0.5
	prompt_panel.anchor_right = 0.5
	prompt_panel.anchor_top = 1.0
	prompt_panel.anchor_bottom = 1.0
	prompt_panel.offset_left = -310
	prompt_panel.offset_right = 310
	prompt_panel.offset_top = -104
	prompt_panel.offset_bottom = -58
	root.add_child(prompt_panel)
	prompt_label = Label.new()
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_panel.add_child(prompt_label)

	var message_panel := PanelContainer.new()
	message_panel.anchor_left = 0.5
	message_panel.anchor_right = 0.5
	message_panel.anchor_top = 0.0
	message_panel.anchor_bottom = 0.0
	message_panel.offset_left = -230
	message_panel.offset_right = 230
	message_panel.offset_top = 145
	message_panel.offset_bottom = 190
	root.add_child(message_panel)
	message_label = Label.new()
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_panel.add_child(message_label)

	var save_button := Button.new()
	save_button.text = "SAVE  F5"
	save_button.position = Vector2(20, 150)
	save_button.size = Vector2(105, 38)
	save_button.pressed.connect(_save)
	root.add_child(save_button)
	var load_button := Button.new()
	load_button.text = "LOAD  F9"
	load_button.position = Vector2(135, 150)
	load_button.size = Vector2(105, 38)
	load_button.pressed.connect(_load)
	root.add_child(load_button)

	var interact_button := Button.new()
	interact_button.text = "INTERACT"
	interact_button.anchor_left = 1.0
	interact_button.anchor_right = 1.0
	interact_button.anchor_top = 1.0
	interact_button.anchor_bottom = 1.0
	interact_button.offset_left = -150
	interact_button.offset_right = -22
	interact_button.offset_top = -178
	interact_button.offset_bottom = -112
	interact_button.pressed.connect(_use_nearest_station)
	root.add_child(interact_button)

	var movement := GridContainer.new()
	movement.columns = 3
	movement.anchor_left = 0.0
	movement.anchor_right = 0.0
	movement.anchor_top = 1.0
	movement.anchor_bottom = 1.0
	movement.offset_left = 20
	movement.offset_top = -170
	movement.offset_bottom = -18
	movement.add_theme_constant_override("h_separation", 5)
	movement.add_theme_constant_override("v_separation", 5)
	root.add_child(movement)
	_add_touch_spacer(movement)
	_add_touch_button(movement, "↑", "move_forward")
	_add_touch_spacer(movement)
	_add_touch_button(movement, "←", "move_left")
	_add_touch_button(movement, "↓", "move_back")
	_add_touch_button(movement, "→", "move_right")

	var run_button := Button.new()
	run_button.text = "RUN"
	run_button.custom_minimum_size = Vector2(96, 42)
	run_button.anchor_top = 1.0
	run_button.anchor_bottom = 1.0
	run_button.offset_left = 20
	run_button.offset_right = 116
	run_button.offset_top = -220
	run_button.offset_bottom = -178
	run_button.button_down.connect(func(): Input.action_press("run"))
	run_button.button_up.connect(func(): Input.action_release("run"))
	root.add_child(run_button)

func _add_touch_spacer(parent: GridContainer) -> void:
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(46, 44)
	parent.add_child(spacer)

func _add_touch_button(parent: GridContainer, label_text: String, action: String) -> void:
	var button := Button.new()
	button.text = label_text
	button.custom_minimum_size = Vector2(46, 44)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)

func _grant_progress(activity_id: String) -> void:
	var rewards := {"work": 25, "study": 20, "rest": 5, "market": 2}
	_grant_xp(int(rewards.get(activity_id, 0)))

func _grant_xp(amount: int) -> void:
	stats.xp = int(stats.get("xp", 0)) + amount
	var leveled_up := false
	while stats.xp >= int(stats.get("level", 1)) * 100:
		stats.xp -= int(stats.level) * 100
		stats.level = int(stats.level) + 1
		leveled_up = true
	if leveled_up:
		_show_message("LEVEL UP! You reached level %d." % stats.level)

func _update_daily_objective(activity_id: String) -> bool:
	var result: Dictionary = DailyObjective.apply_activity(stats, activity_id)
	stats = result.stats
	if result.completed:
		_grant_xp(30)
	return result.completed

func _refresh_hud() -> void:
	if stats_label:
		stats_label.text = "DAY %d    ¢ %d    LEVEL %d\nENERGY %d%%    HEALTH %d%%\nKNOWLEDGE %d    REPUTATION %d    XP %d" % [stats.day, stats.money, stats.get("level", 1), stats.energy, stats.health, stats.knowledge, stats.reputation, stats.get("xp", 0)]
	if quest_label:
		var work_mark := "✓" if stats.get("daily_work_done", false) else "○"
		var study_mark := "✓" if stats.get("daily_study_done", false) else "○"
		var goal_status := "COMPLETE" if stats.get("daily_objective_claimed", false) else "IN PROGRESS"
		quest_label.text = "DAILY GOAL — %s\\nWork %s   Study %s   •   Reward: +100 credits / +30 XP" % [goal_status, work_mark, study_mark]

func _show_message(message: String) -> void:
	if message_label:
		message_label.text = message

func _save() -> void:
	var success: bool = SaveManager.save_game(stats, player.global_position)
	_show_message("Progress saved." if success else "Could not save progress.")

func _restore_saved_game() -> void:
	var payload: Dictionary = SaveManager.load_game()
	if payload.is_empty():
		return
	stats = payload.get("stats", stats)
	var position_data: Array = payload.get("position", [0, 0.2, 5])
	player.global_position = Vector3(position_data[0], position_data[1], position_data[2])
	stats["_restored"] = true

func _load() -> void:
	var payload: Dictionary = SaveManager.load_game()
	if payload.is_empty():
		_show_message("No save found yet.")
		return
	stats = payload.get("stats", stats)
	var position_data: Array = payload.get("position", [0, 0.2, 5])
	player.global_position = Vector3(position_data[0], position_data[1], position_data[2])
	_refresh_hud()
	_show_message("Your progress has been restored.")

func _add_box(label: String, pos: Vector3, dimensions: Vector3, tint: Color, collision: bool) -> void:
	_add_box_to(self, label, pos, dimensions, tint, collision)

func _add_box_to(parent: Node3D, label: String, pos: Vector3, dimensions: Vector3, tint: Color, collision: bool) -> void:
	var node: Node3D = StaticBody3D.new() if collision else Node3D.new()
	node.name = label
	node.position = pos
	parent.add_child(node)
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	mat.roughness = 0.9
	mesh_instance.material_override = mat
	node.add_child(mesh_instance)
	if collision:
		var shape := BoxShape3D.new()
		shape.size = dimensions
		var collider := CollisionShape3D.new()
		collider.shape = shape
		node.add_child(collider)

func _add_sphere_to(parent: Node3D, label: String, pos: Vector3, radius: float, tint: Color) -> void:
	var visual := MeshInstance3D.new()
	visual.name = label
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	visual.mesh = mesh
	visual.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint
	visual.material_override = mat
	parent.add_child(visual)

func _add_boundary(label: String, pos: Vector3, dimensions: Vector3) -> void:
	var wall := StaticBody3D.new()
	wall.name = label
	wall.position = pos
	var shape := BoxShape3D.new()
	shape.size = dimensions
	var collider := CollisionShape3D.new()
	collider.shape = shape
	wall.add_child(collider)
	add_child(wall)
