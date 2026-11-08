extends CharacterBody3D
# PROTOTYPE - NOT FOR PRODUCTION
# Question: Does mounted movement feel weighty/grounded rather than floaty?
# Date: 2026-11-07

const GRAVITY := -24.0

const FOOT_MAX_SPEED := 5.0
const FOOT_ACCEL := 20.0
const FOOT_DECEL := 20.0
const FOOT_TURN_RATE := 6.0

const HORSE_MAX_SPEED := 14.0
const HORSE_ACCEL := 6.0
const HORSE_DECEL := 3.0
const HORSE_TURN_RATE_MAX := 4.0
const HORSE_TURN_RATE_MIN := 1.0
const HORSE_BRAKE_DECEL := 10.0

const BRAKE_ANGLE_THRESHOLD := 100.0  # degrees; input past this is "stop", not "steer"
const BRAKING_SPEED_FLOOR := 0.1

signal mode_changed(mounted: bool)

var mounted := false
var current_speed := 0.0
var turn_rate := 0.0

var mesh_instance: MeshInstance3D
var collision_shape: CollisionShape3D


func _ready() -> void:
	up_direction = Vector3.UP
	floor_max_angle = deg_to_rad(50.0)

	collision_shape = CollisionShape3D.new()
	add_child(collision_shape)

	mesh_instance = MeshInstance3D.new()
	add_child(mesh_instance)

	_apply_mode_visuals()


func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("toggle_mount"):
		mounted = not mounted
		current_speed = 0.0
		_apply_mode_visuals()
		mode_changed.emit(mounted)

	var max_speed := HORSE_MAX_SPEED if mounted else FOOT_MAX_SPEED
	var accel := HORSE_ACCEL if mounted else FOOT_ACCEL
	var decel := HORSE_DECEL if mounted else FOOT_DECEL
	var brake_decel := HORSE_BRAKE_DECEL if mounted else FOOT_DECEL
	var turn_max := HORSE_TURN_RATE_MAX if mounted else FOOT_TURN_RATE
	var turn_min := HORSE_TURN_RATE_MIN if mounted else FOOT_TURN_RATE

	var input_right := Input.get_axis("move_left", "move_right")
	var input_forward := Input.get_axis("move_back", "move_forward")
	var desired_dir := Vector3(input_right, 0.0, -input_forward)
	var input_strength: float = clamp(desired_dir.length(), 0.0, 1.0)
	if desired_dir.length() > 0.0001:
		desired_dir = desired_dir.normalized()

	var current_forward := -global_transform.basis.z

	# If the player is pressing roughly the opposite direction of travel
	# while still moving at speed, that is a request to STOP, not to spin
	# around and reverse instantly — brake first (reins), turn/reverse only
	# once speed has bled off. This is what RDR2/BotW/arcade-vehicle "press
	# reverse while moving forward" does, and it answers "how do I stop?"
	var is_braking := false
	if input_strength > 0.05 and current_speed > BRAKING_SPEED_FLOOR:
		var angle_to_input := current_forward.angle_to(desired_dir)
		if angle_to_input > deg_to_rad(BRAKE_ANGLE_THRESHOLD):
			is_braking = true

	var target_speed := 0.0 if is_braking else input_strength * max_speed
	var rate: float
	if is_braking:
		rate = brake_decel
	elif target_speed > current_speed:
		rate = accel
	else:
		rate = decel
	current_speed = move_toward(current_speed, target_speed, rate * delta)

	var speed_fraction: float = clamp(current_speed / max_speed, 0.0, 1.0)
	turn_rate = lerp(turn_max, turn_min, speed_fraction)

	if input_strength > 0.05 and not is_braking:
		# Classic 2D-style direct control: the horse turns to face wherever
		# you point, but the turn itself is still rate-limited by speed, so
		# a full-gallop turn can't snap instantly — that's where the weight
		# comes from now, instead of from tank-style steering.
		var signed_delta := current_forward.signed_angle_to(desired_dir, Vector3.UP)
		var max_step := turn_rate * delta
		rotate_y(clamp(signed_delta, -max_step, max_step))

	var forward := -global_transform.basis.z
	var horizontal_velocity := forward * current_speed

	velocity.x = horizontal_velocity.x
	velocity.z = horizontal_velocity.z

	if is_on_floor():
		velocity.y = 0.0
	else:
		velocity.y += GRAVITY * delta

	move_and_slide()


func _apply_mode_visuals() -> void:
	var capsule_shape := CapsuleShape3D.new()
	var capsule_mesh := CapsuleMesh.new()
	var mat := StandardMaterial3D.new()

	if mounted:
		capsule_shape.radius = 0.6
		capsule_shape.height = 2.4
		capsule_mesh.radius = 0.6
		capsule_mesh.height = 2.4
		mat.albedo_color = Color(0.5, 0.3, 0.1)
	else:
		capsule_shape.radius = 0.35
		capsule_shape.height = 1.7
		capsule_mesh.radius = 0.35
		capsule_mesh.height = 1.7
		mat.albedo_color = Color(0.2, 0.4, 0.7)

	collision_shape.shape = capsule_shape
	mesh_instance.mesh = capsule_mesh
	mesh_instance.material_override = mat


func get_debug_text() -> String:
	var mode_text := "MOUNTED (Kerqula)" if mounted else "ON FOOT"
	var max_speed := HORSE_MAX_SPEED if mounted else FOOT_MAX_SPEED
	return "%s\nSpeed: %.1f / %.1f\nTurn rate: %.1f rad/s" % [mode_text, current_speed, max_speed, turn_rate]
