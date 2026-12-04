extends Node3D

@export var team_color := Color(0.12, 0.38, 0.65)
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var clock := 0.0

func _ready() -> void:
	_build_model()

func _process(delta: float) -> void:
	clock += delta
	var actor := get_parent() as CharacterBody3D
	var speed := 0.0
	if is_instance_valid(actor):
		speed = Vector2(actor.velocity.x, actor.velocity.z).length()
	var stride := sin(clock * 10.0) * clampf(speed / 4.5, 0.0, 1.0) * 0.62
	left_arm.rotation.x = stride * 0.65
	right_arm.rotation.x = -stride * 0.65 - 0.12
	left_leg.rotation.x = -stride
	right_leg.rotation.x = stride

func _material(color: Color, metallic := 0.0, roughness := 0.82) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	return material

func _capsule(parent: Node3D, radius: float, height: float, color: Color, position: Vector3) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var shape := CapsuleMesh.new()
	shape.radius = radius
	shape.height = height
	mesh.mesh = shape
	mesh.material_override = _material(color)
	mesh.position = position
	parent.add_child(mesh)
	return mesh

func _box(parent: Node3D, size: Vector3, color: Color, position: Vector3) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.material_override = _material(color, 0.12)
	mesh.position = position
	parent.add_child(mesh)
	return mesh

func _build_model() -> void:
	var dark := _material(Color(0.055, 0.07, 0.085), 0.18)
	_capsule(self, 0.30, 0.78, team_color, Vector3(0, 1.05, 0))
	_box(self, Vector3(0.58, 0.34, 0.30), team_color.darkened(0.16), Vector3(0, 1.22, -0.015))
	var head := MeshInstance3D.new()
	var head_shape := SphereMesh.new()
	head_shape.radius = 0.19
	head_shape.height = 0.38
	head.mesh = head_shape
	head.material_override = _material(Color(0.67, 0.49, 0.36))
	head.position = Vector3(0, 1.68, 0)
	add_child(head)
	var helmet := MeshInstance3D.new()
	var helmet_shape := SphereMesh.new()
	helmet_shape.radius = 0.205
	helmet_shape.height = 0.20
	helmet.mesh = helmet_shape
	helmet.material_override = _material(team_color.darkened(0.35), 0.22)
	helmet.position = Vector3(0, 1.79, 0)
	add_child(helmet)
	_box(self, Vector3(0.30, 0.075, 0.055), Color(0.035, 0.055, 0.065), Vector3(0, 1.68, -0.17))
	_box(self, Vector3(0.34, 0.46, 0.20), Color(0.10, 0.12, 0.14), Vector3(0, 1.06, 0.25))
	left_arm = Node3D.new()
	left_arm.position = Vector3(-0.39, 1.34, 0)
	add_child(left_arm)
	_capsule(left_arm, 0.105, 0.48, team_color.darkened(0.12), Vector3(0, -0.23, 0))
	_capsule(left_arm, 0.085, 0.22, Color(0.12, 0.13, 0.14), Vector3(0, -0.50, -0.01))
	right_arm = Node3D.new()
	right_arm.position = Vector3(0.39, 1.34, 0)
	add_child(right_arm)
	_capsule(right_arm, 0.105, 0.48, team_color.darkened(0.12), Vector3(0, -0.23, 0))
	_capsule(right_arm, 0.085, 0.22, Color(0.12, 0.13, 0.14), Vector3(0, -0.50, -0.01))
	left_leg = Node3D.new()
	left_leg.position = Vector3(-0.18, 0.72, 0)
	add_child(left_leg)
	_capsule(left_leg, 0.13, 0.58, Color(0.10, 0.12, 0.14), Vector3(0, -0.27, 0))
	_box(left_leg, Vector3(0.24, 0.13, 0.38), dark.albedo_color, Vector3(0, -0.56, -0.055))
	right_leg = Node3D.new()
	right_leg.position = Vector3(0.18, 0.72, 0)
	add_child(right_leg)
	_capsule(right_leg, 0.13, 0.58, Color(0.10, 0.12, 0.14), Vector3(0, -0.27, 0))
	_box(right_leg, Vector3(0.24, 0.13, 0.38), dark.albedo_color, Vector3(0, -0.56, -0.055))
	_box(self, Vector3(0.18, 0.15, 0.12), Color(0.82, 0.68, 0.22), Vector3(0.0, 1.12, -0.18))
