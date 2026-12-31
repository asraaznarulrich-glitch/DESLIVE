extends CharacterBody3D
class_name DeslivePlayer

@export var walk_speed := 4.2
@export var run_speed := 6.8
@export var acceleration := 18.0
@export var gravity := 22.0
var can_move := true
var sprint_available := true
var camera: Camera3D

func _ready() -> void:
	_build_body()
	_build_camera()

func _build_body() -> void:
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.38
	capsule.height = 1.75
	var visual := MeshInstance3D.new()
	visual.name = "CharacterVisual"
	visual.mesh = capsule
	visual.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.72, 0.68)
	material.roughness = 0.72
	visual.material_override = material
	add_child(visual)
	var shape := CapsuleShape3D.new()
	shape.radius = 0.36
	shape.height = 1.7
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = 0.85
	add_child(collider)

func _build_camera() -> void:
	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	pivot.position = Vector3(0, 5.8, 8.5)
	pivot.rotation_degrees.x = -29
	add_child(pivot)
	camera = Camera3D.new()
	camera.position = Vector3.ZERO
	camera.current = true
	camera.fov = 62
	pivot.add_child(camera)

func _physics_process(delta: float) -> void:
	if not can_move:
		return
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input.x, 0, input.y).normalized()
	var speed := run_speed if Input.is_action_pressed("run") and sprint_available else walk_speed
	var target := direction * speed
	velocity.x = move_toward(velocity.x, target.x, acceleration * delta)
	velocity.z = move_toward(velocity.z, target.z, acceleration * delta)
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = -0.1
	if direction.length() > 0.08:
		rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), 12.0 * delta)
	move_and_slide()
