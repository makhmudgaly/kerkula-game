extends Node3D
# PROTOTYPE - NOT FOR PRODUCTION
# Question: Does mounted movement feel weighty/grounded rather than floaty?
# Date: 2026-11-07

const PlayerControllerScript = preload("res://prototypes/mounted-movement-concept/player_controller.gd")

const CAMERA_HEIGHT := 14.0
const CAMERA_BACK_OFFSET := 10.0
const CAMERA_PITCH_DEGREES := -55.0
const CAMERA_FOLLOW_SPEED := 6.0

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var debug_label: Label


func _ready() -> void:
	_setup_input_actions()
	_build_environment()
	_build_ground()
	_build_ramps()
	_build_obstacles()
	_build_player()
	_build_camera()
	_build_debug_ui()


func _process(delta: float) -> void:
	if player == null:
		return
	# 2.5D fixed-angle camera (Hades/Octopath style): position follows the
	# player, but the camera never rotates to match the player's facing.
	var follow_weight: float = clamp(delta * CAMERA_FOLLOW_SPEED, 0.0, 1.0)
	camera_pivot.global_position = camera_pivot.global_position.lerp(player.global_position, follow_weight)
	if debug_label != null and player.has_method("get_debug_text"):
		debug_label.text = player.get_debug_text()


func _setup_input_actions() -> void:
	_add_action("move_forward", KEY_W, JOY_AXIS_LEFT_Y, -1.0)
	_add_action("move_back", KEY_S, JOY_AXIS_LEFT_Y, 1.0)
	_add_action("move_left", KEY_A, JOY_AXIS_LEFT_X, -1.0)
	_add_action("move_right", KEY_D, JOY_AXIS_LEFT_X, 1.0)
	_add_action_key_only("toggle_mount", KEY_E)
	InputMap.action_add_event("toggle_mount", _joy_button_event(JOY_BUTTON_A))


func _add_action(action_name: String, key_code: int, axis: int, axis_dir: float) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var key_event := InputEventKey.new()
	key_event.physical_keycode = key_code
	InputMap.action_add_event(action_name, key_event)
	var axis_event := InputEventJoypadMotion.new()
	axis_event.axis = axis
	axis_event.axis_value = axis_dir
	InputMap.action_add_event(action_name, axis_event)


func _add_action_key_only(action_name: String, key_code: int) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var key_event := InputEventKey.new()
	key_event.physical_keycode = key_code
	InputMap.action_add_event(action_name, key_event)


func _joy_button_event(button_index: int) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = button_index
	return e


func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	world_env.environment = env
	add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.light_energy = 1.2
	add_child(sun)


func _build_ground() -> void:
	var size := Vector3(120, 1, 120)
	var body := StaticBody3D.new()
	body.position = Vector3(0, -0.5, 0)

	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(shape)

	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.3, 0.45, 0.25)
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)

	add_child(body)


func _build_ramps() -> void:
	_build_ramp(Vector3(20, 0, 0), 15.0, Vector3(10, 1, 14))
	_build_ramp(Vector3(-20, 0, 15), -20.0, Vector3(10, 1, 14))


func _build_ramp(pos: Vector3, tilt_degrees: float, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation_degrees = Vector3(tilt_degrees, 0, 0)

	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(shape)

	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.35, 0.2)
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)

	add_child(body)


func _build_obstacles() -> void:
	var positions := [
		Vector3(5, 0.5, -10),
		Vector3(-6, 0.5, -14),
		Vector3(8, 0.5, -18),
		Vector3(-3, 0.5, -22),
	]
	for pos in positions:
		_build_box_obstacle(pos)


func _build_box_obstacle(pos: Vector3) -> void:
	var size := Vector3(2, 2, 2)
	var body := StaticBody3D.new()
	body.position = pos

	var shape := CollisionShape3D.new()
	var box_shape := BoxShape3D.new()
	box_shape.size = size
	shape.shape = box_shape
	body.add_child(shape)

	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.6, 0.2, 0.2)
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)

	add_child(body)


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PlayerControllerScript)
	player.position = Vector3(0, 1, 5)
	add_child(player)


func _build_camera() -> void:
	camera_pivot = Node3D.new()
	add_child(camera_pivot)

	camera = Camera3D.new()
	camera.position = Vector3(0, CAMERA_HEIGHT, CAMERA_BACK_OFFSET)
	camera.rotation_degrees = Vector3(CAMERA_PITCH_DEGREES, 0, 0)
	camera.current = true
	camera_pivot.add_child(camera)


func _build_debug_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)

	debug_label = Label.new()
	debug_label.position = Vector2(16, 16)
	debug_label.add_theme_font_size_override("font_size", 20)
	debug_label.text = "Loading..."
	canvas.add_child(debug_label)

	var hint_label := Label.new()
	hint_label.position = Vector2(16, 110)
	hint_label.add_theme_font_size_override("font_size", 14)
	hint_label.text = "WASD / Left Stick: move (horse turns to face input)   |   E / Gamepad A: mount / dismount"
	canvas.add_child(hint_label)
