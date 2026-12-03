extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player_controller.gd")
var world_root: Node3D
var ui: CanvasLayer
var status_label: Label
var ammo_label: Label
var score_label: Label
var active_mode := "training"
var targets_remaining := 0
var score := 0

func _ready() -> void:
	_build_input_map()
	_build_menu()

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
	ui = CanvasLayer.new()
	add_child(ui)
	var panel := PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(470, 410)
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
	title.add_theme_font_size_override("font_size", 38)
	layout.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "DROP IN  •  HOLD YOUR GROUND  •  GET OUT"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)
	var currency := Label.new()
	currency.text = "SOULS  ◆  Premium     |     SANDS  ◈  Battle currency"
	currency.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(currency)
	var wallet_note := Label.new()
	wallet_note.text = "Wallet services will be connected after gameplay validation."
	wallet_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(wallet_note)
	for mode in ["Training Range", "Team Deathmatch • Practice"]:
		var button := Button.new()
		button.text = mode
		button.custom_minimum_size.y = 52
		layout.add_child(button)
		button.pressed.connect(_on_mode_selected.bind(mode))
	var victory := Label.new()
	victory.text = "WIN O WIN CHAMPION"
	victory.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	victory.add_theme_font_size_override("font_size", 22)
	layout.add_child(victory)
	status_label = Label.new()
	status_label.text = "Offline prototype • No online players or purchases"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(status_label)

func _on_mode_selected(mode: String) -> void:
	active_mode = "tdm" if mode.begins_with("Team") else "training"
	_start_sandbox()

func _start_sandbox() -> void:
	if ui:
		ui.queue_free()
		ui = null
	score = 0
	targets_remaining = 0
	world_root = Node3D.new()
	world_root.name = "FoundryPractice"
	add_child(world_root)
	_build_test_world()
	var player := CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.name = "Player"
	player.position = Vector3(0, 1.2, 7)
	world_root.add_child(player)
	player.ammo_changed.connect(_on_ammo_changed)
	player.target_destroyed.connect(_on_target_destroyed)
	_build_hud()

func _build_test_world() -> void:
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.055, 0.075, 0.10)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.72, 0.82)
	env.ambient_light_energy = 0.8
	environment.environment = env
	world_root.add_child(environment)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.0
	world_root.add_child(sun)
	_make_box("Foundry floor", Vector3(0, -0.2, -8), Vector3(56, 0.4, 64), Color(0.12, 0.15, 0.17))
	for i in range(14):
		var x := float(i % 4) * 9.0 - 13.5
		var z := float(i / 4) * -8.0 - 3.0
		var size := Vector3(2.8, 2.4, 2.8)
		_make_box("Cover %02d" % i, Vector3(x, 1.2, z), size, Color(0.20, 0.24, 0.27))
	for i in range(5):
		var target := StaticBody3D.new()
		target.name = "Target_%02d" % i
		target.add_to_group("training_target")
		var mesh := MeshInstance3D.new()
		var capsule := CapsuleMesh.new()
		capsule.radius = 0.48
		capsule.height = 1.8
		mesh.mesh = capsule
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.72, 0.16, 0.12)
		mesh.material_override = material
		mesh.position.y = 0.9
		target.add_child(mesh)
		var collision := CollisionShape3D.new()
		var shape := CapsuleShape3D.new()
		shape.radius = 0.48
		shape.height = 1.8
		collision.shape = shape
		collision.position.y = 0.9
		target.add_child(collision)
		target.position = Vector3(float(i - 2) * 4.0, 0, -12)
		world_root.add_child(target)
		targets_remaining += 1

func _make_box(label: String, position: Vector3, size: Vector3, tint: Color) -> void:
	var body := StaticBody3D.new()
	body.name = label
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = tint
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
	title.text = "CRUST MOBILE  |  " + ("FOUNDRY • TDM PRACTICE" if active_mode == "tdm" else "TRAINING RANGE")
	title.position = Vector2(18, 14)
	ui.add_child(title)
	ammo_label = Label.new()
	ammo_label.text = "30 / 90"
	ammo_label.position = Vector2(18, 42)
	ui.add_child(ammo_label)
	score_label = Label.new()
	score_label.text = "TARGETS  0 / 5"
	score_label.position = Vector2(18, 70)
	ui.add_child(score_label)
	var hint := Label.new()
	hint.text = "WASD move • Mouse / touch-drag aim • Space jump • Click / FIRE • R reload"
	hint.position = Vector2(18, 100)
	ui.add_child(hint)
	_add_touch_button("FIRE", "fire", Vector2(-150, -155), Vector2(120, 58))
	_add_touch_button("RELOAD", "reload", Vector2(-285, -95), Vector2(110, 48))
	_add_touch_button("JUMP", "jump", Vector2(-150, -85), Vector2(100, 48))
	_add_touch_button("↑", "move_forward", Vector2(105, -150), Vector2(58, 52))
	_add_touch_button("↓", "move_back", Vector2(105, -45), Vector2(58, 52))
	_add_touch_button("←", "move_left", Vector2(45, -98), Vector2(58, 52))
	_add_touch_button("→", "move_right", Vector2(165, -98), Vector2(58, 52))
	var back := Button.new()
	back.text = "EXIT"
	back.position = Vector2(18, 138)
	back.pressed.connect(_return_to_menu)
	ui.add_child(back)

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

func _on_target_destroyed() -> void:
	score += 1
	targets_remaining -= 1
	if is_instance_valid(score_label):
		score_label.text = "TARGETS  %d / 5" % score
	if targets_remaining <= 0:
		var victory := Label.new()
		victory.text = "WIN O WIN CHAMPION"
		victory.add_theme_font_size_override("font_size", 34)
		victory.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		victory.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		ui.add_child(victory)

func _return_to_menu() -> void:
	if world_root:
		world_root.queue_free()
		world_root = null
	if ui:
		ui.queue_free()
		ui = null
	_build_menu()
