extends Node3D
# PROTOTYPE - NOT FOR PRODUCTION
# Question: Does an authored (not simulated) before/after world change,
#           discovered unprompted on return, feel like "the land remembers me"?
# Date: 2026-11-08

const PlayerControllerScript = preload("res://prototypes/world-state-persistence-concept/player_controller.gd")

const CAMERA_HEIGHT := 14.0
const CAMERA_BACK_OFFSET := 10.0
const CAMERA_PITCH_DEGREES := -55.0
const CAMERA_FOLLOW_SPEED := 6.0

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var hint_label: Label
var prompt_label: Label

var interactables: Array[Dictionary] = []
var nearby_interactable: Dictionary = {}


func _ready() -> void:
	_setup_input_actions()
	_build_environment()
	_build_ground()
	_build_area_a()
	_build_corridor()
	_build_area_b()
	_build_player()
	_build_camera()
	_build_debug_ui()


func _process(delta: float) -> void:
	if player != null:
		var follow_weight: float = clamp(delta * CAMERA_FOLLOW_SPEED, 0.0, 1.0)
		camera_pivot.global_position = camera_pivot.global_position.lerp(player.global_position, follow_weight)

	_update_interactables()


func _setup_input_actions() -> void:
	_add_action("move_forward", KEY_W, JOY_AXIS_LEFT_Y, -1.0)
	_add_action("move_back", KEY_S, JOY_AXIS_LEFT_Y, 1.0)
	_add_action("move_left", KEY_A, JOY_AXIS_LEFT_X, -1.0)
	_add_action("move_right", KEY_D, JOY_AXIS_LEFT_X, 1.0)
	_add_action_key_only("interact", KEY_F)
	InputMap.action_add_event("interact", _joy_button_event(JOY_BUTTON_A))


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
	var size := Vector3(20, 1, 100)
	var body := StaticBody3D.new()
	body.position = Vector3(0, -0.5, -30)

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


func _build_area_a() -> void:
	# The fallen log blocks the only way through a narrow corridor. Clearing
	# it is a one-shot, authored state change — no simulation, just a flag
	# (collision disabled + mesh sunk) that never resets for the rest of the
	# session, including on return.
	var log_root := Node3D.new()
	log_root.position = Vector3(0, 0, -11)
	add_child(log_root)

	var log_body := StaticBody3D.new()
	var log_shape := CollisionShape3D.new()
	var log_box_shape := BoxShape3D.new()
	log_box_shape.size = Vector3(4.0, 0.7, 0.9)
	log_shape.shape = log_box_shape
	log_body.add_child(log_shape)
	log_root.add_child(log_body)

	var log_mesh := MeshInstance3D.new()
	var log_cylinder := CylinderMesh.new()
	log_cylinder.height = 4.0
	log_cylinder.top_radius = 0.4
	log_cylinder.bottom_radius = 0.4
	log_mesh.mesh = log_cylinder
	log_mesh.rotation_degrees = Vector3(0, 0, 90)
	var log_mat := StandardMaterial3D.new()
	log_mat.albedo_color = Color(0.4, 0.28, 0.15)
	log_mesh.material_override = log_mat
	log_root.add_child(log_mesh)

	_register_interactable(log_root, "[F] Clear the fallen log", 2.5, func() -> void:
		log_shape.disabled = true
		var tween := create_tween()
		tween.tween_property(log_mesh, "position:y", -1.2, 0.6)
	)

	# The marker — only meaningfully visible once the log is cleared and the
	# player can actually walk up to it.
	var marker := MeshInstance3D.new()
	var marker_sphere := SphereMesh.new()
	marker_sphere.radius = 0.4
	marker_sphere.height = 0.8
	marker.mesh = marker_sphere
	marker.position = Vector3(0, 0.4, -17)
	var marker_mat := StandardMaterial3D.new()
	marker_mat.albedo_color = Color(0.9, 0.7, 0.2)
	marker_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker.material_override = marker_mat
	add_child(marker)


func _build_corridor() -> void:
	# Narrow walls flanking the log so it is a genuine chokepoint, not an
	# obstacle the player can simply walk around.
	_build_wall(Vector3(-2.0, 1.0, -11), Vector3(0.6, 2.0, 10))
	_build_wall(Vector3(2.0, 1.0, -11), Vector3(0.6, 2.0, 10))


func _build_wall(pos: Vector3, size: Vector3) -> void:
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
	mat.albedo_color = Color(0.5, 0.5, 0.45)
	mesh_instance.material_override = mat
	body.add_child(mesh_instance)
	add_child(body)


func _build_area_b() -> void:
	# A small, unrelated task far down the path — just enough of a
	# task-switch that returning to Area A is a genuine "coming back",
	# not an immediate glance over the shoulder.
	var bush_root := Node3D.new()
	bush_root.position = Vector3(0, 0, -60)
	add_child(bush_root)

	var bush_mesh := MeshInstance3D.new()
	var bush_sphere := SphereMesh.new()
	bush_sphere.radius = 0.6
	bush_sphere.height = 1.2
	bush_mesh.mesh = bush_sphere
	bush_mesh.position = Vector3(0, 0.6, 0)
	var bush_mat := StandardMaterial3D.new()
	bush_mat.albedo_color = Color(0.2, 0.5, 0.2)
	bush_mesh.material_override = bush_mat
	bush_root.add_child(bush_mesh)

	_register_interactable(bush_root, "[F] Pick the berries", 2.5, func() -> void:
		bush_mat.albedo_color = Color(0.35, 0.3, 0.15)
		var tween := create_tween()
		tween.tween_property(bush_mesh, "scale", Vector3(0.6, 0.6, 0.6), 0.3)
	)


func _register_interactable(root: Node3D, prompt: String, interact_range: float, on_interact: Callable) -> void:
	interactables.append({
		"root": root,
		"prompt": prompt,
		"range": interact_range,
		"done": false,
		"on_interact": on_interact,
	})


func _update_interactables() -> void:
	nearby_interactable = {}
	if player == null:
		return

	for interactable in interactables:
		if interactable["done"]:
			continue
		var root: Node3D = interactable["root"]
		var dist := player.global_position.distance_to(root.global_position)
		if dist <= interactable["range"]:
			nearby_interactable = interactable
			break

	if not nearby_interactable.is_empty():
		prompt_label.text = String(nearby_interactable["prompt"])
		if Input.is_action_just_pressed("interact"):
			nearby_interactable["done"] = true
			var callback: Callable = nearby_interactable["on_interact"]
			callback.call()
	else:
		prompt_label.text = ""


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PlayerControllerScript)
	player.position = Vector3(0, 1, 10)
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

	hint_label = Label.new()
	hint_label.position = Vector2(16, 16)
	hint_label.add_theme_font_size_override("font_size", 16)
	hint_label.text = "WASD: move   |   F: interact when prompted"
	canvas.add_child(hint_label)

	prompt_label = Label.new()
	prompt_label.position = Vector2(16, 44)
	prompt_label.add_theme_font_size_override("font_size", 20)
	prompt_label.text = ""
	canvas.add_child(prompt_label)
