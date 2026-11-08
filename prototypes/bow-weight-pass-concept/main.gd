extends Node3D
# PROTOTYPE - NOT FOR PRODUCTION
# Question: Does real bow weight (draw/travel/reaction) still feel good without
#           breaking move-and-shoot, on foot and mounted? Does charge-buys-
#           consequence (never accuracy) feel like a real trade-off?
# Date: 2026-11-07

const PlayerControllerScript = preload("res://prototypes/bow-weight-pass-concept/player_controller.gd")

const CAMERA_HEIGHT := 14.0
const CAMERA_BACK_OFFSET := 10.0
const CAMERA_PITCH_DEGREES := -55.0
const CAMERA_FOLLOW_SPEED := 6.0

const RAY_DISTANCE := 200.0
const FLASH_DURATION := 0.3

const MAX_DRAW_TIME := 1.2
const MIN_ARROW_SPEED := 18.0
const MAX_ARROW_SPEED := 55.0

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var reticle: MeshInstance3D
var results_label: Label
var hint_label: Label
var draw_label: Label

var eye_hits := 0
var body_hits := 0
var misses := 0
var shots_fired := 0
var results_revealed := false

var is_drawing := false
var draw_time := 0.0

var arrows: Array[Dictionary] = []


func _ready() -> void:
	_setup_input_actions()
	_build_environment()
	_build_ground()
	_build_targets()
	_build_player()
	_build_camera()
	_build_reticle()
	_build_debug_ui()


func _process(delta: float) -> void:
	if player != null:
		var follow_weight: float = clamp(delta * CAMERA_FOLLOW_SPEED, 0.0, 1.0)
		camera_pivot.global_position = camera_pivot.global_position.lerp(player.global_position, follow_weight)

	_update_reticle()
	_handle_draw_input(delta)
	_update_arrows(delta)
	_update_ui()


func _handle_draw_input(delta: float) -> void:
	if Input.is_action_just_pressed("draw"):
		is_drawing = true
		draw_time = 0.0
	elif Input.is_action_pressed("draw") and is_drawing:
		draw_time = min(draw_time + delta, MAX_DRAW_TIME)
	elif Input.is_action_just_released("draw") and is_drawing:
		var charge: float = clamp(draw_time / MAX_DRAW_TIME, 0.0, 1.0)
		_release_shot(charge)
		is_drawing = false
		draw_time = 0.0


func _update_ui() -> void:
	if is_drawing:
		var charge_pct: float = clamp(draw_time / MAX_DRAW_TIME, 0.0, 1.0) * 100.0
		draw_label.text = "Draw: %d%%" % int(charge_pct)
	else:
		draw_label.text = ""

	if Input.is_action_just_pressed("reveal_results"):
		results_revealed = true

	if results_revealed:
		results_label.text = "Results: %d eye-shots, %d grazes, %d misses (of %d shots)" % [eye_hits, body_hits, misses, shots_fired]
	else:
		results_label.text = ""


func _setup_input_actions() -> void:
	_add_action("move_forward", KEY_W, JOY_AXIS_LEFT_Y, -1.0)
	_add_action("move_back", KEY_S, JOY_AXIS_LEFT_Y, 1.0)
	_add_action("move_left", KEY_A, JOY_AXIS_LEFT_X, -1.0)
	_add_action("move_right", KEY_D, JOY_AXIS_LEFT_X, 1.0)
	_add_action_key_only("toggle_mount", KEY_E)
	InputMap.action_add_event("toggle_mount", _joy_button_event(JOY_BUTTON_A))
	_add_mouse_action("draw", MOUSE_BUTTON_LEFT)
	_add_action_key_only("reveal_results", KEY_R)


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


func _add_mouse_action(action_name: String, button_index: int) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	var mouse_event := InputEventMouseButton.new()
	mouse_event.button_index = button_index
	InputMap.action_add_event(action_name, mouse_event)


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


func _build_targets() -> void:
	# Same depths as eye-shot-aiming-concept: 8 to 40 units, near/mid/far.
	var depths := [-8.0, -16.0, -24.0, -32.0, -40.0]
	var laterals := [-3.0, 2.0, -1.5, 4.0, 0.0]
	for i in range(depths.size()):
		_build_target_dummy(Vector3(laterals[i], 0.0, depths[i]))


func _build_target_dummy(pos: Vector3) -> void:
	var root := Node3D.new()
	root.position = pos
	add_child(root)

	var body := StaticBody3D.new()
	body.position = Vector3(0, 0.9, 0)
	body.set_meta("zone", "body")
	body.set_meta("root_ref", root)
	var body_shape := CollisionShape3D.new()
	var body_capsule_shape := CapsuleShape3D.new()
	body_capsule_shape.radius = 0.6
	body_capsule_shape.height = 1.8
	body_shape.shape = body_capsule_shape
	body.add_child(body_shape)
	var body_mesh := MeshInstance3D.new()
	var body_capsule_mesh := CapsuleMesh.new()
	body_capsule_mesh.radius = 0.6
	body_capsule_mesh.height = 1.8
	body_mesh.mesh = body_capsule_mesh
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.45, 0.4, 0.3)
	body_mesh.material_override = body_mat
	body.add_child(body_mesh)
	root.add_child(body)

	var eye := StaticBody3D.new()
	eye.position = Vector3(0, 1.6, 0)
	eye.set_meta("zone", "eye")
	eye.set_meta("root_ref", root)
	var eye_shape := CollisionShape3D.new()
	var eye_sphere_shape := SphereShape3D.new()
	eye_sphere_shape.radius = 0.22
	eye_shape.shape = eye_sphere_shape
	eye.add_child(eye_shape)
	var eye_mesh := MeshInstance3D.new()
	var eye_sphere_mesh := SphereMesh.new()
	eye_sphere_mesh.radius = 0.22
	eye_sphere_mesh.height = 0.44
	eye_mesh.mesh = eye_sphere_mesh
	var eye_mat := StandardMaterial3D.new()
	eye_mat.albedo_color = Color(0.25, 0.22, 0.18)
	eye_mesh.material_override = eye_mat
	eye.add_child(eye_mesh)
	root.add_child(eye)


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


func _build_reticle() -> void:
	reticle = MeshInstance3D.new()
	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = 0.12
	sphere_mesh.height = 0.24
	reticle.mesh = sphere_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(1.0, 1.0, 1.0, 0.85)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	reticle.material_override = mat
	add_child(reticle)


func _update_reticle() -> void:
	var hit := _raycast_from_mouse()
	if hit.is_empty():
		reticle.visible = false
		return
	reticle.visible = true
	reticle.global_position = hit.position


func _raycast_from_mouse() -> Dictionary:
	var mouse_pos := get_viewport().get_mouse_position()
	var from := camera.project_ray_origin(mouse_pos)
	var to := from + camera.project_ray_normal(mouse_pos) * RAY_DISTANCE
	var space_state := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to)
	return space_state.intersect_ray(query)


func _release_shot(charge: float) -> void:
	var hit := _raycast_from_mouse()
	shots_fired += 1

	var shoot_origin := player.global_position + Vector3(0, 1.2, 0)
	var impact_point := shoot_origin + (-camera.global_transform.basis.z) * RAY_DISTANCE
	var zone: String = ""
	var target_root: Node3D = null

	if not hit.is_empty():
		impact_point = hit.position
		var collider: Object = hit.collider
		if collider != null and collider.has_meta("zone"):
			zone = String(collider.get_meta("zone"))
		if collider != null and collider.has_meta("root_ref"):
			target_root = collider.get_meta("root_ref")

	var distance := shoot_origin.distance_to(impact_point)
	var speed: float = lerp(MIN_ARROW_SPEED, MAX_ARROW_SPEED, charge)
	var travel_time: float = distance / speed

	var arrow_mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.05, 0.05, 0.5)
	arrow_mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.85, 0.75, 0.5)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	arrow_mesh.material_override = mat
	add_child(arrow_mesh)

	var direction := (impact_point - shoot_origin).normalized()
	if direction.length() > 0.0001:
		arrow_mesh.global_transform = Transform3D(Basis.looking_at(direction, Vector3.UP), shoot_origin)

	arrows.append({
		"mesh": arrow_mesh,
		"from": shoot_origin,
		"to": impact_point,
		"elapsed": 0.0,
		"travel_time": max(travel_time, 0.05),
		"zone": zone,
		"charge": charge,
		"root": target_root,
	})


func _update_arrows(delta: float) -> void:
	var i := arrows.size() - 1
	while i >= 0:
		var arrow: Dictionary = arrows[i]
		arrow["elapsed"] = arrow["elapsed"] + delta
		var t: float = clamp(arrow["elapsed"] / arrow["travel_time"], 0.0, 1.0)
		var mesh: MeshInstance3D = arrow["mesh"]
		mesh.global_position = (arrow["from"] as Vector3).lerp(arrow["to"], t)

		if t >= 1.0:
			_resolve_arrow(arrow)
			mesh.queue_free()
			arrows.remove_at(i)
		i -= 1


func _resolve_arrow(arrow: Dictionary) -> void:
	var zone: String = arrow["zone"]
	var charge: float = arrow["charge"]
	var impact_point: Vector3 = arrow["to"]
	var target_root: Node3D = arrow["root"]

	if zone == "eye":
		eye_hits += 1
		_spawn_impact(impact_point, Color(1.0, 0.95, 0.4), 0.35)
		_spawn_reaction(target_root, charge, 1.0)
	elif zone == "body":
		body_hits += 1
		_spawn_impact(impact_point, Color(0.6, 0.3, 0.2), 0.2)
		_spawn_reaction(target_root, charge, 0.5)
	else:
		misses += 1
		_spawn_impact(impact_point, Color(0.5, 0.5, 0.5), 0.12)


func _spawn_impact(pos: Vector3, color: Color, size: float) -> void:
	var marker := MeshInstance3D.new()
	var sphere_mesh := SphereMesh.new()
	sphere_mesh.radius = size
	sphere_mesh.height = size * 2.0
	marker.mesh = sphere_mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	marker.material_override = mat
	marker.global_position = pos
	add_child(marker)
	get_tree().create_timer(FLASH_DURATION).timeout.connect(marker.queue_free)


func _spawn_reaction(target_root: Node3D, charge: float, intensity: float) -> void:
	if target_root == null:
		return
	# Charge scales the reaction's SIZE (how hard the hit reads), never
	# whether it was an eye-shot or a graze — that was already decided by
	# aim alone, at release time. This is the "charge buys consequence, not
	# accuracy" constraint from the creative-director's review.
	var tilt: float = deg_to_rad(lerp(4.0, 22.0, charge) * intensity)
	var tween := create_tween()
	tween.tween_property(target_root, "rotation:x", tilt, 0.04)
	tween.tween_property(target_root, "rotation:x", 0.0, 0.22)


func _build_debug_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)

	hint_label = Label.new()
	hint_label.position = Vector2(16, 16)
	hint_label.add_theme_font_size_override("font_size", 16)
	hint_label.text = "WASD: move   |   E: mount/dismount   |   Mouse: aim   |   Hold Left Click: draw, release to fire   |   R: reveal results"
	canvas.add_child(hint_label)

	draw_label = Label.new()
	draw_label.position = Vector2(16, 44)
	draw_label.add_theme_font_size_override("font_size", 20)
	draw_label.text = ""
	canvas.add_child(draw_label)

	results_label = Label.new()
	results_label.position = Vector2(16, 72)
	results_label.add_theme_font_size_override("font_size", 20)
	results_label.text = ""
	canvas.add_child(results_label)
