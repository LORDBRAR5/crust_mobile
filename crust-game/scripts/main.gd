extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player_controller.gd")
var world_root: Node3D
var ui: CanvasLayer
var status_label: Label
var active_mode := "training"

func _ready() -> void:
	_build_input_map()
	_build_menu()

func _build_input_map() -> void:
	_add_action("move_forward", [KEY_W, KEY_UP])
	_add_action("move_back", [KEY_S, KEY_DOWN])
	_add_action("move_left", [KEY_A, KEY_LEFT])
	_add_action("move_right", [KEY_D, KEY_RIGHT])
	_add_action("jump", [KEY_SPACE])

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
	panel.custom_minimum_size = Vector2(440, 360)
	ui.add_child(panel)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 16)
	panel.add_child(layout)
	var brand := Label.new()
	brand.text = "BLUEBOX STUDIOS"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(brand)
	var title := Label.new()
	title.text = "CRUST MOBILE"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	layout.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "THIRD-PERSON COMBAT FOUNDATION"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(subtitle)
	for mode in ["Training Sandbox", "Team Deathmatch (prototype)", "Battle Royale (not implemented)"]:
		var button := Button.new()
		button.text = mode
		button.custom_minimum_size.y = 48
		layout.add_child(button)
		button.pressed.connect(_on_mode_selected.bind(mode))
	status_label = Label.new()
	status_label.text = "Prototype build • Offline sandbox only"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(status_label)

func _on_mode_selected(mode: String) -> void:
	if mode.begins_with("Battle Royale"):
		status_label.text = "Battle Royale is planned, not implemented in this prototype."
		return
	active_mode = "tdm" if mode.begins_with("Team") else "training"
	_start_sandbox()

func _start_sandbox() -> void:
	if ui:
		ui.queue_free()
		ui = null
	world_root = Node3D.new()
	world_root.name = "PrototypeSandbox"
	add_child(world_root)
	_build_test_world()
	var player := CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.name = "Player"
	player.position = Vector3(0, 1.2, 4)
	world_root.add_child(player)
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
	var floor := StaticBody3D.new()
	floor.name = "Ground"
	var mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(100, 100)
	mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.13, 0.17, 0.18)
	mesh.material_override = mat
	floor.add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(100, 0.2, 100)
	collision.shape = shape
	collision.position.y = -0.1
	floor.add_child(collision)
	world_root.add_child(floor)
	for i in range(12):
		var block := StaticBody3D.new()
		var block_mesh := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(2.5, 2.0, 2.5)
		block_mesh.mesh = box
		var block_mat := StandardMaterial3D.new()
		block_mat.albedo_color = Color(0.20, 0.25, 0.29)
		block_mesh.material_override = block_mat
		block.add_child(block_mesh)
		var block_collision := CollisionShape3D.new()
		var block_shape := BoxShape3D.new()
		block_shape.size = box.size
		block_collision.shape = block_shape
		block.add_child(block_collision)
		block.position = Vector3(float(i % 4) * 8.0 - 12.0, 1.0, float(i / 4) * -9.0 - 5.0)
		world_root.add_child(block)

func _build_hud() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var label := Label.new()
	label.text = "CRUST MOBILE  |  " + ("TDM TEST AREA" if active_mode == "tdm" else "TRAINING")
	label.position = Vector2(20, 18)
	ui.add_child(label)
	var hint := Label.new()
	hint.text = "WASD / arrows: move   •   Space: jump   •   Left click: fire   •   Esc: release mouse"
	hint.position = Vector2(20, 48)
	ui.add_child(hint)
	var back := Button.new()
	back.text = "EXIT"
	back.position = Vector2(20, 86)
	back.pressed.connect(_return_to_menu)
	ui.add_child(back)

func _return_to_menu() -> void:
	if world_root:
		world_root.queue_free()
		world_root = null
	if ui:
		ui.queue_free()
		ui = null
	_build_menu()
