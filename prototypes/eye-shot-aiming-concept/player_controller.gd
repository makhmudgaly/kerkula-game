extends CharacterBody3D
# PROTOTYPE - NOT FOR PRODUCTION
# Question: Can players judge depth/precision well enough under the fixed 2.5D
#           camera to land an eye-shot vs. a graze, and tell them apart by feel?
# Date: 2026-11-07
#
# On-foot-only movement, carried over verbatim from the mounted-movement-concept
# prototype's on-foot profile (already confirmed "feels perfect" there). Mount
# state is out of scope for this prototype.

const GRAVITY := -24.0
const MAX_SPEED := 5.0
const ACCEL := 20.0
const DECEL := 20.0
const TURN_RATE := 6.0

var current_speed := 0.0


func _ready() -> void:
	up_direction = Vector3.UP
	floor_max_angle = deg_to_rad(50.0)

	var collision_shape := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.35
	capsule_shape.height = 1.7
	collision_shape.shape = capsule_shape
	add_child(collision_shape)

	var mesh_instance := MeshInstance3D.new()
	var capsule_mesh := CapsuleMesh.new()
	capsule_mesh.radius = 0.35
	capsule_mesh.height = 1.7
	mesh_instance.mesh = capsule_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.2, 0.4, 0.7)
	mesh_instance.material_override = mat
	add_child(mesh_instance)


func _physics_process(delta: float) -> void:
	var input_right := Input.get_axis("move_left", "move_right")
	var input_forward := Input.get_axis("move_back", "move_forward")
	var desired_dir := Vector3(input_right, 0.0, -input_forward)
	var input_strength: float = clamp(desired_dir.length(), 0.0, 1.0)
	if desired_dir.length() > 0.0001:
		desired_dir = desired_dir.normalized()

	var target_speed := input_strength * MAX_SPEED
	var rate := ACCEL if target_speed > current_speed else DECEL
	current_speed = move_toward(current_speed, target_speed, rate * delta)

	if input_strength > 0.05:
		var current_forward := -global_transform.basis.z
		var signed_delta := current_forward.signed_angle_to(desired_dir, Vector3.UP)
		var max_step := TURN_RATE * delta
		var step: float = clamp(signed_delta, -max_step, max_step)
		rotate_y(step)

	var forward := -global_transform.basis.z
	var horizontal_velocity := forward * current_speed

	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z

	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y += GRAVITY * delta

	move_and_slide()
