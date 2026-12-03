extends CharacterBody3D

signal ammo_changed(current: int, reserve: int)
signal enemy_eliminated
signal health_changed(current: int, maximum: int)
signal player_eliminated

@export var walk_speed := 5.0
@export var sprint_speed := 7.0
@export var jump_velocity := 6.5
@export var mouse_sensitivity := 0.0025
var gravity := 18.0
var camera_pivot: Node3D
var camera: Camera3D
var yaw := 0.0
var pitch := -0.22
var magazine_size := 30
var ammo := 30
var reserve_ammo := 90
var reloading := false
var health := 100
var alive := true

func _ready() -> void:
	_build_character()
	_build_camera()
	ammo_changed.emit(ammo, reserve_ammo)
	health_changed.emit(health, 100)

func _build_character() -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.65
	var visual := MeshInstance3D.new()
	visual.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.38, 0.65)
	visual.material_override = material
	visual.position.y = 0.82
	add_child(visual)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.38
	shape.height = 1.65
	collision.shape = shape
	collision.position.y = 0.82
	add_child(collision)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 1.35, 0)
	add_child(camera_pivot)
	camera = Camera3D.new()
	camera.position = Vector3(0, 1.1, 5.0)
	camera.current = true
	camera_pivot.add_child(camera)
	camera_pivot.rotation.x = pitch

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_rotate_camera(event.relative)
	elif event is InputEventScreenDrag:
		_rotate_camera(event.relative)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		elif event.button_index == MOUSE_BUTTON_LEFT:
			_fire()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _rotate_camera(relative: Vector2) -> void:
	yaw -= relative.x * mouse_sensitivity
	pitch = clampf(pitch - relative.y * mouse_sensitivity, -0.85, 0.35)
	rotation.y = yaw
	camera_pivot.rotation.x = pitch

func _physics_process(delta: float) -> void:
	if not alive:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = jump_velocity
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
	if direction:
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 5.0 * delta)
	move_and_slide()
	if Input.is_action_just_pressed("fire"):
		_fire()
	if Input.is_action_just_pressed("reload"):
		_reload()

func _fire() -> void:
	if not alive or reloading or ammo <= 0 or camera == null:
		return
	ammo -= 1
	ammo_changed.emit(ammo, reserve_ammo)
	var origin := camera.global_position
	var direction := -camera.global_transform.basis.z
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 120.0)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider = hit.get("collider")
		if collider is Node and collider.has_method("apply_damage"):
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
	await get_tree().create_timer(1.35).timeout
	if not is_inside_tree():
		return
	var needed := magazine_size - ammo
	var loaded := mini(needed, reserve_ammo)
	ammo += loaded
	reserve_ammo -= loaded
	reloading = false
	ammo_changed.emit(ammo, reserve_ammo)
