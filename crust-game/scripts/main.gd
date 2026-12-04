extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player_controller.gd")
const BOT_SCRIPT = preload("res://scripts/bot_controller.gd")
const TARGET_SCRIPT = preload("res://scripts/training_target.gd")
const JOYSTICK_SCRIPT = preload("res://scripts/virtual_joystick.gd")
const MATCH_LENGTH := 300.0
const SCORE_LIMIT := 10
var world_root: Node3D
var ui: CanvasLayer
var player: CharacterBody3D
var ammo_label: Label
var health_label: Label
var score_label: Label
var timer_label: Label
var target_label: Label
var active_mode := "menu"
var blue_score := 0
var red_score := 0
var match_time := MATCH_LENGTH
var match_running := false
var targets_remaining := 0
var mouse_sensitivity := 0.0025
var enemy_spawns: Array[Vector3] = [Vector3(-12, 0.2, -16), Vector3(12, 0.2, -16), Vector3(-12, 0.2, -4), Vector3(12, 0.2, -4)]

func _ready() -> void:
	_build_input_map()
	_load_settings()
	_build_menu()

func _process(delta: float) -> void:
	if active_mode != "tdm" or not match_running:
		return
	match_time = maxf(0.0, match_time - delta)
	if is_instance_valid(timer_label):
		timer_label.text = _format_time(match_time)
	if match_time <= 0.0 or blue_score >= SCORE_LIMIT or red_score >= SCORE_LIMIT:
		_finish_match()

func _build_input_map() -> void:
	_add_action("move_forward", [KEY_W, KEY_UP])
	_add_action("move_back", [KEY_S, KEY_DOWN])
	_add_action("move_left", [KEY_A, KEY_LEFT])
	_add_action("move_right", [KEY_D, KEY_RIGHT])
	_add_action("jump", [KEY_SPACE])
	_add_action("fire", [])
	_add_action("reload", [KEY_R])
	_add_action("sprint", [KEY_SHIFT])

func _add_action(action_name: String, keys: Array) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	for keycode in keys:
		var event := InputEventKey.new()
		event.physical_keycode = keycode
		InputMap.action_add_event(action_name, event)

func _build_menu() -> void:
	active_mode = "menu"
	ui = CanvasLayer.new()
	add_child(ui)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(500, 420)
	ui.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	panel.add_child(layout)
	var brand := Label.new()
	brand.text = "BLUEBOX STUDIOS"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(brand)
	var title := Label.new()
	title.text = "CRUST MOBILE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 42)
	layout.add_child(title)
	var currency := Label.new()
	currency.text = "SOULS  ◆  PREMIUM     |     SANDS  ◈  STANDARD"
	currency.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(currency)
	var note := Label.new()
	note.text = "SOULS: cosmetic premium currency  •  SANDS: earnable"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(note)
	for mode in ["TRAINING RANGE", "FOUNDRY • TEAM DEATHMATCH"]:
		var button := Button.new()
		button.text = mode
		button.custom_minimum_size.y = 58
		layout.add_child(button)
		button.pressed.connect(_on_mode_selected.bind(mode))
	var settings_button := Button.new()
	settings_button.text = "SETTINGS"
	settings_button.custom_minimum_size.y = 44
	layout.add_child(settings_button)
	settings_button.pressed.connect(_show_settings)
	var footer := Label.new()
	footer.text = "WIN O WIN CHAMPION"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_size_override("font_size", 24)
	layout.add_child(footer)


func _load_settings() -> void:
	var config := ConfigFile.new()
	if config.load("user://crust_settings.cfg") == OK:
		mouse_sensitivity = float(config.get_value("controls", "sensitivity", 0.0025))
	mouse_sensitivity = clampf(mouse_sensitivity, 0.001, 0.006)

func _show_settings() -> void:
	if is_instance_valid(ui):
		ui.queue_free()
	ui = CanvasLayer.new()
	add_child(ui)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(460, 260)
	ui.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	panel.add_child(layout)
	var heading := Label.new()
	heading.text = "CONTROLS & SETTINGS"
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 26)
	layout.add_child(heading)
	var sensitivity_label := Label.new()
	sensitivity_label.text = "CAMERA SENSITIVITY  %.4f" % mouse_sensitivity
	layout.add_child(sensitivity_label)
	var sensitivity_slider := HSlider.new()
	sensitivity_slider.min_value = 0.001
	sensitivity_slider.max_value = 0.006
	sensitivity_slider.step = 0.0001
	sensitivity_slider.value = mouse_sensitivity
	layout.add_child(sensitivity_slider)
	sensitivity_slider.value_changed.connect(func(value: float):
		mouse_sensitivity = value
		sensitivity_label.text = "CAMERA SENSITIVITY  %.4f" % value
		var config := ConfigFile.new()
		config.set_value("controls", "sensitivity", value)
		config.save("user://crust_settings.cfg")
	)
	var hint := Label.new()
	hint.text = "Touch-drag to look • V or FPP / TPP to switch view • AIM to zoom"
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	layout.add_child(hint)
	var close := Button.new()
	close.text = "BACK TO LOBBY"
	close.custom_minimum_size.y = 48
	close.pressed.connect(_return_to_menu)
	layout.add_child(close)

func _on_mode_selected(mode: String) -> void:
	active_mode = "tdm" if mode.begins_with("FOUNDRY") else "training"
	_start_match()

func _start_match() -> void:
	if is_instance_valid(ui):
		ui.queue_free()
	ui = null
	if is_instance_valid(world_root):
		world_root.queue_free()
	world_root = Node3D.new()
	world_root.name = "Foundry_Arena"
	add_child(world_root)
	blue_score = 0
	red_score = 0
	targets_remaining = 0
	match_time = MATCH_LENGTH
	match_running = active_mode == "tdm"
	_build_arena()
	player = CharacterBody3D.new()
	player.name = "Blue_Operator"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(0, 1.0, 16)
	player.mouse_sensitivity = mouse_sensitivity
	world_root.add_child(player)
	player.ammo_changed.connect(_on_ammo_changed)
	player.health_changed.connect(_on_health_changed)
	player.enemy_eliminated.connect(_on_player_eliminated)
	player.target_destroyed.connect(_on_target_hit)
	player.player_eliminated.connect(_on_player_died)
	if active_mode == "tdm":
		for i in range(4):
			_spawn_enemy(i)
	else:
		_spawn_training_targets()
	_build_hud()

func _build_arena() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.035, 0.055, 0.075)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.70, 0.78)
	env.ambient_light_energy = 0.75
	environment.environment = env
	world_root.add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -25, 0)
	world_root.add_child(sun)
	_make_box("Arena ground", Vector3(0, -0.25, 0), Vector3(58, 0.5, 58), Color(0.14, 0.16, 0.17))
	for i in range(4):
		var z := float(i) * 12.0 - 18.0
		_make_box("Central container %d" % i, Vector3(0, 1.2, z), Vector3(5.0, 2.4, 3.2), Color(0.22, 0.27, 0.30))
	for side in [-1.0, 1.0]:
		for i in range(4):
			var z := float(i) * 11.0 - 16.0
			_make_box("Flank cover", Vector3(side * 12.0, 1.1, z), Vector3(3.4, 2.2, 5.0), Color(0.27, 0.23, 0.19))
	_make_box("North boundary", Vector3(0, 2.0, -29), Vector3(58, 4, 1), Color(0.08, 0.10, 0.12))
	_make_box("South boundary", Vector3(0, 2.0, 29), Vector3(58, 4, 1), Color(0.08, 0.10, 0.12))
	_make_box("West boundary", Vector3(-29, 2.0, 0), Vector3(1, 4, 58), Color(0.08, 0.10, 0.12))
	_make_box("East boundary", Vector3(29, 2.0, 0), Vector3(1, 4, 58), Color(0.08, 0.10, 0.12))
	_make_box("Blue spawn stripe", Vector3(0, 0.012, 22.0), Vector3(34, 0.025, 0.22), Color(0.08, 0.34, 0.72))
	_make_box("Red spawn stripe", Vector3(0, 0.012, -22.0), Vector3(34, 0.025, 0.22), Color(0.72, 0.12, 0.10))
	for side in [-1.0, 1.0]:
		for lane in range(3):
			var crate_position := Vector3(side * (7.0 + float(lane % 2) * 5.0), 0.8, float(lane) * 13.0 - 13.0)
			_make_box("Field crate", crate_position, Vector3(2.0, 1.6, 2.0), Color(0.19, 0.23, 0.24))
			_make_box("Crate band", crate_position + Vector3(0, 0.0, -1.01), Vector3(1.55, 0.18, 0.035), Color(0.72, 0.49, 0.12))
	for x in [-24.0, 24.0]:
		_make_box("Arena floodlight mast", Vector3(x, 4.0, 0), Vector3(0.35, 8.0, 0.35), Color(0.09, 0.11, 0.13))
		_make_box("Floodlight head", Vector3(x, 8.0, 0), Vector3(2.0, 0.35, 0.8), Color(0.65, 0.73, 0.78))
	for z in [-8.0, 8.0]:
		_make_box("Center lane marking", Vector3(0, 0.014, z), Vector3(0.18, 0.028, 5.0), Color(0.76, 0.65, 0.32))

func _spawn_training_targets() -> void:
	for i in range(5):
		var target := StaticBody3D.new()
		target.set_script(TARGET_SCRIPT)
		target.name = "Practice_Target_%02d" % (i + 1)
		target.position = Vector3(float(i - 2) * 4.0, 0, -16)
		world_root.add_child(target)
		targets_remaining += 1

func _spawn_enemy(index: int) -> void:
	if not match_running or not is_instance_valid(player):
		return
	var enemy := CharacterBody3D.new()
	enemy.set_script(BOT_SCRIPT)
	enemy.name = "Red_Operator_%d" % (index + 1)
	enemy.position = enemy_spawns[index % enemy_spawns.size()]
	world_root.add_child(enemy)
	enemy.set_target(player)
	enemy.eliminated.connect(_on_enemy_eliminated.bind(index))

func _make_box(label: String, position: Vector3, size: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
	material.roughness = 0.9
	mesh.material_override = material
	body.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	body.position = position
	world_root.add_child(body)

func _build_hud() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var title := Label.new()
	title.text = "CRUST MOBILE  |  " + ("FOUNDRY • TEAM DEATHMATCH" if active_mode == "tdm" else "TRAINING RANGE")
	title.position = Vector2(18, 12)
	ui.add_child(title)
	score_label = Label.new()
	score_label.text = "BLUE  0  —  0  RED" if active_mode == "tdm" else "PRACTICE RANGE"
	score_label.position = Vector2(18, 40)
	ui.add_child(score_label)
	timer_label = Label.new()
	timer_label.text = _format_time(match_time) if active_mode == "tdm" else "ELIMINATE ALL TARGETS"
	timer_label.position = Vector2(18, 68)
	ui.add_child(timer_label)
	health_label = Label.new()
	health_label.text = "HEALTH  100"
	health_label.position = Vector2(18, 96)
	ui.add_child(health_label)
	ammo_label = Label.new()
	ammo_label.text = "AMMO  30 / 90"
	ammo_label.position = Vector2(18, 124)
	ui.add_child(ammo_label)
	if active_mode == "training":
		target_label = Label.new()
		target_label.text = "TARGETS  %d / 5" % targets_remaining
		target_label.position = Vector2(18, 152)
		ui.add_child(target_label)
	_add_touch_button("FIRE", "fire", Vector2(-150, -155), Vector2(120, 58))
	_add_touch_button("RELOAD", "reload", Vector2(-285, -95), Vector2(110, 48))
	_add_touch_button("JUMP", "jump", Vector2(-150, -85), Vector2(100, 48))
	var joystick := Control.new()
	joystick.set_script(JOYSTICK_SCRIPT)
	joystick.anchor_left = 0.0
	joystick.anchor_right = 0.0
	joystick.anchor_top = 1.0
	joystick.anchor_bottom = 1.0
	joystick.offset_left = 28
	joystick.offset_right = 204
	joystick.offset_top = -205
	joystick.offset_bottom = -29
	ui.add_child(joystick)
	joystick.vector_changed.connect(player.set_joystick_vector)
	var view_button := Button.new()
	view_button.text = "FPP / TPP"
	view_button.position = Vector2(-142, 18)
	view_button.anchor_left = 1.0
	view_button.anchor_right = 1.0
	view_button.offset_right = -18
	view_button.offset_left = -142
	view_button.pressed.connect(player.toggle_view_mode)
	ui.add_child(view_button)
	var aim_button := Button.new()
	aim_button.text = "AIM"
	aim_button.position = Vector2(-142, 66)
	aim_button.anchor_left = 1.0
	aim_button.anchor_right = 1.0
	aim_button.offset_right = -18
	aim_button.offset_left = -142
	aim_button.pressed.connect(func(): player.set_aiming(not player.aiming))
	ui.add_child(aim_button)
	var crosshair := Label.new()
	crosshair.text = "+"
	crosshair.add_theme_font_size_override("font_size", 28)
	crosshair.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	crosshair.offset_left = -12
	crosshair.offset_right = 12
	crosshair.offset_top = -18
	crosshair.offset_bottom = 18
	ui.add_child(crosshair)
	var exit_button := Button.new()
	exit_button.text = "LEAVE MATCH"
	exit_button.position = Vector2(18, 184)
	exit_button.pressed.connect(_return_to_menu)
	ui.add_child(exit_button)

func _add_touch_button(caption: String, action: String, offset: Vector2, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = button_size
	button.anchor_left = 1.0
	button.anchor_right = 1.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = offset.x
	button.offset_right = offset.x + button_size.x
	button.offset_top = offset.y
	button.offset_bottom = offset.y + button_size.y
	button.modulate = Color(1, 1, 1, 0.78)
	ui.add_child(button)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))

func _on_ammo_changed(current: int, reserve: int) -> void:
	if is_instance_valid(ammo_label):
		ammo_label.text = "AMMO  %02d / %02d" % [current, reserve]

func _on_health_changed(current: int, maximum: int) -> void:
	if is_instance_valid(health_label):
		health_label.text = "HEALTH  %d" % current

func _on_player_eliminated() -> void:
	blue_score += 1
	_update_score()

func _on_enemy_eliminated(index: int) -> void:
	if not match_running:
		return
	red_score += 1
	_update_score()
	await get_tree().create_timer(3.0).timeout
	if match_running:
		_spawn_enemy(index)

func _on_player_died() -> void:
	if not match_running:
		return
	red_score += 1
	_update_score()
	player.set_physics_process(false)
	await get_tree().create_timer(3.0).timeout
	if match_running and is_instance_valid(player):
		player.respawn(Vector3(0, 1.0, 16))
		player.set_physics_process(true)

func _on_target_hit() -> void:
	if active_mode != "training":
		return
	targets_remaining = maxi(0, targets_remaining - 1)
	if is_instance_valid(target_label):
		target_label.text = "TARGETS  %d / 5" % targets_remaining
	if targets_remaining == 0:
		_show_result("RANGE CLEARED", "WIN O WIN CHAMPION")

func _update_score() -> void:
	if is_instance_valid(score_label):
		score_label.text = "BLUE  %d  —  %d  RED" % [blue_score, red_score]
	if blue_score >= SCORE_LIMIT or red_score >= SCORE_LIMIT:
		_finish_match()

func _finish_match() -> void:
	if not match_running:
		return
	match_running = false
	for enemy in get_tree().get_nodes_in_group("enemy_players"):
		enemy.set_physics_process(false)
	var winner := "BLUE TEAM WINS" if blue_score > red_score else "RED TEAM WINS" if red_score > blue_score else "MATCH DRAW"
	_show_result(winner, "WIN O WIN CHAMPION  •  FINAL SCORE  %d — %d" % [blue_score, red_score])

func _show_result(heading_text: String, detail_text: String) -> void:
	var result := PanelContainer.new()
	result.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	result.custom_minimum_size = Vector2(420, 190)
	var content := VBoxContainer.new()
	result.add_child(content)
	var heading := Label.new()
	heading.text = heading_text
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(heading)
	var detail := Label.new()
	detail.text = detail_text
	detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(detail)
	var close := Button.new()
	close.text = "RETURN TO LOBBY"
	close.pressed.connect(_return_to_menu)
	content.add_child(close)
	ui.add_child(result)

func _format_time(seconds: float) -> String:
	var total := int(ceil(seconds))
	return "%02d:%02d" % [total / 60, total % 60]

func _return_to_menu() -> void:
	match_running = false
	if is_instance_valid(world_root):
		world_root.queue_free()
		world_root = null
	if is_instance_valid(ui):
		ui.queue_free()
		ui = null
	_build_menu()
