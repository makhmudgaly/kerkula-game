extends Node3D
# PROTOTYPE - NOT FOR PRODUCTION
# Question: With a real draw cost (sway) and a target that can flee, does
#           charging feel like a genuine risk/reward trade-off? Does it
#           recover the flattened peak moment from the last session?
# Date: 2026-11-07

const PlayerControllerScript = preload("res://prototypes/commitment-cost-concept/player_controller.gd")

const CAMERA_HEIGHT := 14.0
const CAMERA_BACK_OFFSET := 10.0
const CAMERA_PITCH_DEGREES := -55.0
const CAMERA_FOLLOW_SPEED := 6.0

const RAY_DISTANCE := 200.0
const FLASH_DURATION := 0.3

const MAX_DRAW_TIME := 1.2
const MIN_ARROW_SPEED := 18.0
const MAX_ARROW_SPEED := 55.0

# The real draw cost: the longer you hold, the more the reticle wobbles, and
# that wobble is the ACTUAL aim used at release — not just a visual effect.
# A quick tap stays perfectly stable (deadzone) so "tap for a safe, weak shot"
# stays true; sway only grows, and accelerates, past that point.
const SWAY_DEADZONE_TIME := 0.15
const SWAY_STEP := 2.0
const SWAY_MIN := 0.0
const SWAY_MAX := 80.0
var max_sway_pixels := 25.0  # live-adjustable with [ and ] while running; 25px tuned as the fair default

# The "hold too long, lose the shot" cost: aiming a drawn bow at the wary
# target for ALERT_DRAW_TIME seconds alerts it; FLEE_DELAY later it runs.
const ALERT_DRAW_TIME := 0.5
const FLEE_DELAY := 0.4
const FLEE_SPEED := 6.0
const FLEE_DURATION := 2.5
const ALERT_COLOR := Color(0.75, 0.3, 0.2)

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

# Per-shot draw-time log — added per the creative-director's CD-PLAYTEST review:
# "feels like a trade-off" needs behavioural evidence (does the player ever
# actually choose the cheap tap?), not just sentiment after tuning.
const QUICK_TAP_THRESHOLD := 0.3
const COMMITTED_DRAW_THRESHOLD := 0.9
var shot_draw_times: Array[float] = []

var is_drawing := false
var draw_time := 0.0

var arrows: Array[Dictionary] = []

var wary_root: Node3D = null
var wary_alert_timer := 0.0
var wary_is_alerted := false
var wary_flee_delay_timer := 0.0
var wary_is_fleeing := false
var wary_flee_elapsed := 0.0
var wary_flee_direction := Vector3.ZERO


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
	_handle_sway_tuning_input()
	_update_arrows(delta)
	_update_wary_target(delta)
	_update_ui()


func _handle_draw_input(delta: float) -> void:
	if Input.is_action_just_pressed("draw"):
		is_drawing = true
		draw_time = 0.0
	elif Input.is_action_pressed("draw") and is_drawing:
		draw_time = min(draw_time + delta, MAX_DRAW_TIME)
	elif Input.is_action_just_released("draw") and is_drawing:
		var charge: float = clamp(draw_time / MAX_DRAW_TIME, 0.0, 1.0)
		shot_draw_times.append(draw_time)
		_release_shot(charge)
		is_drawing = false
		draw_time = 0.0


func _handle_sway_tuning_input() -> void:
	if Input.is_action_just_pressed("sway_decrease"):
		max_sway_pixels = clamp(max_sway_pixels - SWAY_STEP, SWAY_MIN, SWAY_MAX)
	elif Input.is_action_just_pressed("sway_increase"):
		max_sway_pixels = clamp(max_sway_pixels + SWAY_STEP, SWAY_MIN, SWAY_MAX)


func _update_ui() -> void:
	if is_drawing:
		var charge_pct: float = clamp(draw_time / MAX_DRAW_TIME, 0.0, 1.0) * 100.0
		draw_label.text = "Draw: %d%%   |   Max sway: %d px ([ / ])" % [int(charge_pct), int(max_sway_pixels)]
	else:
		draw_label.text = "Max sway: %d px ([ / ])" % int(max_sway_pixels)

	if Input.is_action_just_pressed("reveal_results"):
		results_revealed = true

	if results_revealed:
		results_label.text = "Results: %d eye-shots, %d grazes, %d misses (of %d shots)\n%s" % [eye_hits, body_hits, misses, shots_fired, _draw_time_summary()]
	else:
		results_label.text = ""


func _draw_time_summary() -> String:
	if shot_draw_times.is_empty():
		return "Draw times: no shots fired yet"
	var quick_count := 0
	var committed_count := 0
	var total := 0.0
	var lowest: float = shot_draw_times[0]
	var highest: float = shot_draw_times[0]
	for draw_t in shot_draw_times:
		total += draw_t
		lowest = min(lowest, draw_t)
		highest = max(highest, draw_t)
		if draw_t < QUICK_TAP_THRESHOLD:
			quick_count += 1
		elif draw_t > COMMITTED_DRAW_THRESHOLD:
			committed_count += 1
	var average: float = total / shot_draw_times.size()
	return "Draw times: avg %.2fs, range %.2fs-%.2fs | %d quick taps (<%.1fs), %d full draws (>%.1fs), %d in between" % [
		average, lowest, highest, quick_count, QUICK_TAP_THRESHOLD, committed_count, COMMITTED_DRAW_THRESHOLD,
		shot_draw_times.size() - quick_count - committed_count,
	]


func _setup_input_actions() -> void:
	_add_action("move_forward", KEY_W, JOY_AXIS_LEFT_Y, -1.0)
	_add_action("move_back", KEY_S, JOY_AXIS_LEFT_Y, 1.0)
	_add_action("move_left", KEY_A, JOY_AXIS_LEFT_X, -1.0)
	_add_action("move_right", KEY_D, JOY_AXIS_LEFT_X, 1.0)
	_add_action_key_only("toggle_mount", KEY_E)
	InputMap.action_add_event("toggle_mount", _joy_button_event(JOY_BUTTON_A))
	_add_mouse_action("draw", MOUSE_BUTTON_LEFT)
	_add_action_key_only("reveal_results", KEY_R)
	_add_action_key_only("sway_decrease", KEY_BRACKETLEFT)
	_add_action_key_only("sway_increase", KEY_BRACKETRIGHT)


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
	# 4 stationary (same family as the last two sessions) plus 1 wary target
	# that can be alerted and will flee — the new risk half of the trade-off.
	var depths := [-8.0, -16.0, -32.0, -40.0]
	var laterals := [-3.0, 2.0, 4.0, 0.0]
	for i in range(depths.size()):
		_build_target_dummy(Vector3(laterals[i], 0.0, depths[i]))
	wary_root = _build_target_dummy(Vector3(6.0, 0.0, -20.0))


func _build_target_dummy(pos: Vector3) -> Node3D:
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

	return root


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


func _get_swayed_mouse_pos() -> Vector2:
	var mouse_pos := get_viewport().get_mouse_position()
	if not is_drawing or draw_time <= SWAY_DEADZONE_TIME:
		return mouse_pos
	var charge_after_deadzone: float = clamp((draw_time - SWAY_DEADZONE_TIME) / (MAX_DRAW_TIME - SWAY_DEADZONE_TIME), 0.0, 1.0)
	var eased_charge := charge_after_deadzone * charge_after_deadzone
	var amplitude := max_sway_pixels * eased_charge
	var t := Time.get_ticks_msec() / 1000.0
	var offset := Vector2(sin(t * 9.0), cos(t * 7.0)) * amplitude
	return mouse_pos + offset


func _raycast_from_mouse() -> Dictionary:
	var mouse_pos := _get_swayed_mouse_pos()
	var from := camera.project_ray_origin(mouse_pos)
	var to := from + camera.project_ray_normal(mouse_pos) * RAY_DISTANCE
	var space_state := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to)
	return space_state.intersect_ray(query)


func _update_wary_target(delta: float) -> void:
	if wary_root == null:
		return

	if not wary_is_fleeing:
		var aiming_at_wary := false
		if is_drawing:
			var hit := _raycast_from_mouse()
			if not hit.is_empty():
				var collider: Object = hit.collider
				if collider != null and collider.has_meta("root_ref") and collider.get_meta("root_ref") == wary_root:
					aiming_at_wary = true

		if not wary_is_alerted:
			if aiming_at_wary:
				wary_alert_timer += delta
				if wary_alert_timer >= ALERT_DRAW_TIME:
					_alert_wary_target()
			else:
				wary_alert_timer = 0.0

	if wary_is_alerted and not wary_is_fleeing:
		wary_flee_delay_timer += delta
		if wary_flee_delay_timer >= FLEE_DELAY:
			_start_wary_flee()

	if wary_is_fleeing and wary_flee_elapsed < FLEE_DURATION:
		wary_root.position += wary_flee_direction * FLEE_SPEED * delta
		wary_flee_elapsed += delta


func _alert_wary_target() -> void:
	wary_is_alerted = true
	for child in wary_root.get_children():
		if child is StaticBody3D:
			for grandchild in child.get_children():
				if grandchild is MeshInstance3D:
					var mesh_child: MeshInstance3D = grandchild
					var mat: Material = mesh_child.material_override
					if mat is StandardMaterial3D:
						(mat as StandardMaterial3D).albedo_color = ALERT_COLOR


func _start_wary_flee() -> void:
	wary_is_fleeing = true
	wary_flee_elapsed = 0.0
	var away := wary_root.global_position - player.global_position
	away.y = 0.0
	if away.length() < 0.01:
		away = Vector3(0, 0, -1)
	wary_flee_direction = away.normalized()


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
	hint_label.text = "WASD: move | E: mount | Mouse: aim | Hold Click: draw | [ ]: tune max sway | One target goes wary and flees if you stay aim-drawn on it | R: reveal results"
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
