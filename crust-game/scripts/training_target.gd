extends StaticBody3D

signal destroyed

var health := 60

func _ready() -> void:
	add_to_group("training_target")
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.48
	capsule.height = 1.8
	mesh.mesh = capsule
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.78, 0.19, 0.12)
	material.roughness = 0.72
	mesh.material_override = material
	mesh.position.y = 0.9
	add_child(mesh)
	var collision := CollisionShape3D.new()
	var shape := CapsuleShape3D.new()
	shape.radius = 0.48
	shape.height = 1.8
	collision.shape = shape
	collision.position.y = 0.9
	add_child(collision)

func apply_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		destroyed.emit()
		queue_free()
