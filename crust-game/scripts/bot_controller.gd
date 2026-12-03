extends CharacterBody3D

signal eliminated

@export var move_speed := 3.0
@export var attack_range := 22.0
@export var attack_damage := 8
@export var attack_interval := 1.1
var target: Node3D
var health := 100
var attack_clock := 0.0
var gravity := 18.0
var alive := true

func _ready() -> void:
	add_to_group("enemy_players")
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.42
	capsule.height = 1.8
	mesh.mesh = capsule
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.72, 0.12, 0.10)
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
	if not alive or not is_instance_valid(target):
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	var to_target := target.global_position - global_position
	to_target.y = 0.0
	var distance := to_target.length()
	if distance > 3.0:
		var direction := to_target.normalized()
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
		look_at(Vector3(target.global_position.x, global_position.y, target.global_position.z), Vector3.UP)
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 4.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, move_speed * 4.0 * delta)
	move_and_slide()
	attack_clock += delta
	if distance <= attack_range and attack_clock >= attack_interval:
		attack_clock = 0.0
		if target.has_method("apply_damage"):
			target.apply_damage(attack_damage)

func apply_damage(amount: int) -> void:
	if not alive:
		return
	health -= amount
	if health <= 0:
		alive = false
		eliminated.emit()
		queue_free()
