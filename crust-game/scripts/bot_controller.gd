extends CharacterBody3D

signal eliminated

@export var move_speed := 3.25
@export var attack_range := 17.0
@export var attack_damage := 7
@export var attack_interval := 1.25
var target: Node3D
var health := 100
var attack_clock := 0.0
var gravity := 18.0
var alive := true
var strafe_direction := 1.0
var strafe_clock := 0.0

func _ready() -> void:
	add_to_group("enemy_players")
	_build_body()

func _build_body() -> void:
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	mesh.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.72, 0.12, 0.10)
	mat.roughness = 0.82
	mesh.material_override = mat
	mesh.position.y = 0.9
	add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.42
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

func set_target(player: Node3D) -> void:
	target = player

func _physics_process(delta: float) -> void:
	if not alive or not is_instance_valid(target) or not bool(target.get("alive")):
		velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * delta)
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	var to_target := target.global_position - global_position
	to_target.y = 0.0
	var distance := to_target.length()
	if distance > 0.01:
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
	var visible_target := _has_line_of_sight()
	if distance > attack_range * 0.72 or not visible_target:
		var direction := to_target.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		strafe_clock += delta
		if strafe_clock > 2.0:
			strafe_clock = 0.0
			strafe_direction *= -1.0
		var side := Vector3(-to_target.normalized().z, 0.0, to_target.normalized().x) * strafe_direction
		velocity.x = side.x * move_speed * 0.55
		velocity.z = side.z * move_speed * 0.55
	move_and_slide()
	attack_clock += delta
	if visible_target and distance <= attack_range and attack_clock >= attack_interval:
		attack_clock = 0.0
		if target.has_method("apply_damage"):
			target.apply_damage(attack_damage)

func _has_line_of_sight() -> bool:
	if not is_instance_valid(target):
		return false
	var origin := global_position + Vector3.UP * 1.25
	var destination := target.global_position + Vector3.UP * 1.0
	var query := PhysicsRayQueryParameters3D.create(origin, destination)
	query.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.get("collider") == target

func apply_damage(amount: int) -> void:
	if not alive:
		return
	health = maxi(0, health - amount)
	if health <= 0:
		alive = false
		eliminated.emit()
		queue_free()
