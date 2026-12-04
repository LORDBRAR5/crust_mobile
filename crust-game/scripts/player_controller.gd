extends CharacterBody3D

const OPERATOR_VISUAL = preload("res://scripts/operator_visual.gd")
signal ammo_changed(current: int, reserve: int)
signal enemy_eliminated
signal target_destroyed
signal health_changed(current: int, maximum: int)
signal player_eliminated
signal view_mode_changed(first_person: bool)

@export var walk_speed := 5.0
@export var sprint_speed := 7.0
@export var jump_velocity := 6.5
@export var mouse_sensitivity := 0.0025
@export var fire_interval := 0.105
var gravity := 18.0
var camera_pivot: Node3D
var camera: Camera3D
var weapon_root: Node3D
var character_visual: Node3D
var joystick_vector := Vector2.ZERO
var yaw := 0.0
var pitch := -0.22
var magazine_size := 30
var ammo := 30
var reserve_ammo := 90
var reloading := false
var reload_token := 0
var fire_clock := 0.0
var health := 100
var alive := true
var first_person := false
var aiming := false

func _ready() -> void:
	_build_character()
	_build_camera()
	ammo_changed.emit(ammo, reserve_ammo)
	health_changed.emit(health, 100)

func set_joystick_vector(value: Vector2) -> void:
	joystick_vector = value

func _build_character() -> void:
	character_visual = Node3D.new()
	character_visual.set_script(OPERATOR_VISUAL)
	character_visual.team_color = Color(0.12, 0.38, 0.72)
	add_child(character_visual)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.85
	collision.shape = shape
	collision.position.y = 0.92
	add_child(collision)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.35, 0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.1, 5.0)
	camera.fov = 76.0
	camera.current = true
	camera_pivot.add_child(camera)
	camera_pivot.rotation.x = pitch
	_build_weapon()

func _build_weapon() -> void:
	weapon_root = Node3D.new()
	weapon_root.position = Vector3(0.48, -0.36, -0.82)
	camera.add_child(weapon_root)
	var gun_mat := StandardMaterial3D.new()
	gun_mat.albedo_color = Color(0.075, 0.09, 0.105)
	gun_mat.metallic = 0.55
	gun_mat.roughness = 0.48
	var receiver := MeshInstance3D.new()
	var receiver_mesh := BoxMesh.new()
	receiver_mesh.size = Vector3(0.18, 0.16, 0.62)
	receiver.mesh = receiver_mesh
	receiver.material_override = gun_mat
	weapon_root.add_child(receiver)
	var barrel := MeshInstance3D.new()
	var barrel_mesh := CylinderMesh.new()
	barrel_mesh.top_radius = 0.035
	barrel_mesh.bottom_radius = 0.035
	barrel_mesh.height = 0.42
	barrel.mesh = barrel_mesh
	barrel.rotation.x = PI / 2.0
	barrel.position.z = -0.48
	barrel.material_override = gun_mat
	weapon_root.add_child(barrel)
	var grip := MeshInstance3D.new()
	var grip_mesh := BoxMesh.new()
	grip_mesh.size = Vector3(0.12, 0.25, 0.16)
	grip.mesh = grip_mesh
	grip.position = Vector3(0, -0.18, 0.12)
	grip.rotation.x = -0.2
	grip.material_override = gun_mat
	weapon_root.add_child(grip)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative)
	elif event is InputEventScreenDrag:
		_rotate_camera(event.relative)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			set_aiming(not aiming)
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_fire()
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_ESCAPE:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		elif event.keycode == KEY_V:
			toggle_view_mode()

func _rotate_camera(relative: Vector2) -> void:
	yaw -= relative.x * mouse_sensitivity
	pitch = clampf(pitch - relative.y * mouse_sensitivity, -0.85, 0.35)
	rotation.y = yaw
	camera_pivot.rotation.x = pitch

func toggle_view_mode() -> void:
	first_person = not first_person
	var destination := Vector3(0, 0.12, -0.12) if first_person else Vector3(0, 1.1, 5.0)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(camera, "position", destination, 0.22)
	character_visual.visible = not first_person
	view_mode_changed.emit(first_person)

func set_aiming(value: bool) -> void:
	if aiming == value:
		return
	 aiming = value
	var target_fov := 48.0 if aiming else (76.0 if not first_person else 66.0)
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(camera, "fov", target_fov, 0.14)

func _physics_process(delta: float) -> void:
	if not alive:
		return
	fire_clock = maxf(0.0, fire_clock - delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if joystick_vector.length() > input_dir.length():
		input_dir = Vector2(joystick_vector.x, -joystick_vector.y)
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 5.0 * delta)
	move_and_slide()
	if Input.is_action_pressed("fire"):
		_fire()
	if Input.is_action_just_pressed("reload"):
		_reload()

func _fire() -> void:
	if not alive or reloading or ammo <= 0 or camera == null or fire_clock > 0.0:
		return
	fire_clock = fire_interval
	ammo -= 1
	ammo_changed.emit(ammo, reserve_ammo)
	if is_instance_valid(weapon_root):
		weapon_root.position.z = -0.72
		var tween := create_tween()
		tween.tween_property(weapon_root, "position:z", -0.82, 0.08)
	var origin := camera.global_position
	var direction := -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 120.0)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider = hit.get("collider")
		if collider is Node and collider.has_method("apply_damage"):
			if collider.is_in_group("training_target"):
				collider.apply_damage(60)
				target_destroyed.emit()
			else:
				var was_alive := bool(collider.get("alive"))
				collider.apply_damage(34)
				if was_alive and not bool(collider.get("alive")) and collider.is_in_group("enemy_players"):
					enemy_eliminated.emit()

func apply_damage(amount: int) -> void:
	if not alive:
		return
	health = maxi(0, health - amount)
	health_changed.emit(health, 100)
	if health <= 0:
		alive = false
		player_eliminated.emit()

func respawn(at: Vector3) -> void:
	reload_token += 1
	health = 100
	ammo = magazine_size
	reserve_ammo = 90
	reloading = false
	alive = true
	velocity = Vector3.ZERO
	global_position = at
	health_changed.emit(health, 100)
	ammo_changed.emit(ammo, reserve_ammo)

func _reload() -> void:
	if reloading or ammo == magazine_size or reserve_ammo <= 0:
		return
	reloading = true
	reload_token += 1
	var this_reload := reload_token
	await get_tree().create_timer(1.35).timeout
	if not is_inside_tree() or this_reload != reload_token:
		return
	var needed := magazine_size - ammo
	var loaded := mini(needed, reserve_ammo)
	ammo += loaded
	reserve_ammo -= loaded
	reloading = false
	ammo_changed.emit(ammo, reserve_ammo)
