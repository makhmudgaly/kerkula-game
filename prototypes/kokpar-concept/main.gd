# PROTOTYPE - NOT FOR PRODUCTION
# Question: Can a hand-rolled steering AI on the weighty mounted-movement model produce a believable kokpar team contest?
# Date: 2026-11-10
#
# Playable build: you ride one of the blue team's 4 riders (attacks the EAST / right kazan)
# against 7 AI riders. STAND-IN RULES, simplified from the official WKA rulebook (see README).
#   WASD move (direction, validated horse model - SAME model/constants as mounted-movement-concept)
#   SPACE mash (repeated taps, not a hold), near an opponent's carrier, to pull
#   E mash, near your own team's carrier, to brace - same mash-meter, for defence
#   N new match | T toggle AI steering naive <-> turn-aware | V overview camera
#   R behaviour log (after recall!)
extends Node3D

const Sim = preload("res://prototypes/kokpar-concept/kokpar_sim.gd")
const AI = preload("res://prototypes/kokpar-concept/kokpar_ai.gd")

const CAM_HEIGHT := 14.0
const CAM_BACK := 10.0
const CAM_PITCH_DEG := -55.0
const CAM_FOLLOW := 6.0
const HUMAN_INDEX := 1   # team 0, rider 1 (of 4)

# --- pull/brace mash contest: REPLACED the first version (a wandering marker you held
# inside a zone) after live feedback that it wasn't readable ("not intuitive... do I need
# to hold, or press something... just shows a white line"). This version mashes instead of
# holds: each SPACE/E tap adds power, power decays if you stop tapping. Reuses kokpar_sim's
# pull_weight/brace_bonus hooks, so it only ever changes the HUMAN rider's own contribution -
# the AI-vs-AI soak and self-test are untouched.
const MASH_GAIN := 0.42      # power added per tap
const MASH_DECAY := 1.1      # power lost per second of not tapping
const MASH_CAP := 1.0
const PULL_WEIGHT_MIN := 0.3   # effective pull_weight at zero power (still tapped in, holding ground)
const PULL_WEIGHT_MAX := 2.2   # effective pull_weight at full mash power
const BRACE_BONUS_MAX := 1.6
const PULL_ENGAGE_RANGE := Sim.PULL_RANGE + 1.5

const COL_BLUE := Color(0.25, 0.45, 0.85)
const COL_RED := Color(0.85, 0.3, 0.25)

var sim
var ai
var human = null
var demo: bool = false
var overview: bool = false
var rider_nodes: Array = []
var carcass_node: MeshInstance3D
var beacon_node: MeshInstance3D
var marker_node: MeshInstance3D
var cam_pivot: Node3D
var camera: Camera3D
var hud: Label
var prompt_label: Label
var minimap
var result_label: Label
var log_panel: Label
var match_over_shown: bool = false
var force_meter_demo: bool = false

# mash-meter state (human only)
var pull_power: float = 0.0
var brace_power: float = 0.0
var _prev_space: bool = false
var _prev_e: bool = false
var meter


class MashMeter extends Control:
	var shown: bool = false
	var label_text: String = ""
	var power01: float = 0.0      # your own mashing, fills as you tap
	var contest01: float = 0.0    # the real tug-of-war progress from kokpar_sim
	var bar_color: Color = Color.WHITE

	func _draw() -> void:
		if not shown:
			return
		var w: float = size.x
		draw_rect(Rect2(0, 0, w, 20), Color(0, 0, 0, 0.55))
		draw_rect(Rect2(0, 0, w * clampf(power01, 0.0, 1.0), 20), bar_color)
		draw_rect(Rect2(0, 0, w, 20), Color(1, 1, 1, 0.6), false, 1.5)
		draw_string(ThemeDB.fallback_font, Vector2(2, -6), "your mashing", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)
		draw_rect(Rect2(0, 28, w, 10), Color(0, 0, 0, 0.55))
		draw_rect(Rect2(0, 28, w * clampf(contest01, 0.0, 1.0), 10), Color(1.0, 0.85, 0.2))
		draw_rect(Rect2(0, 28, w, 10), Color(1, 1, 1, 0.5), false, 1.0)
		draw_string(ThemeDB.fallback_font, Vector2(2, 54), label_text, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)

# hidden behaviour log (human only)
var lg: Dictionary = {}
var log_path: String = "user://kokpar_prototype_log.txt"
var _prev_carrier = null


class Minimap extends Control:
	var sim
	var human

	func _draw() -> void:
		if sim == null:
			return
		var w: float = size.x
		var h: float = size.y
		draw_rect(Rect2(0, 0, w, h), Color(0.08, 0.2, 0.08, 0.85))
		draw_rect(Rect2(0, 0, w, h), Color(1, 1, 1, 0.5), false, 1.0)
		var sx: float = w / (Sim.HALF_LEN * 2.0)
		var sy: float = h / (Sim.HALF_WID * 2.0)
		for t in range(2):
			var g: Vector2 = sim.goal_pos(t)
			var c := Color(0.25, 0.45, 0.85, 0.5) if t == 0 else Color(0.85, 0.3, 0.25, 0.5)
			draw_circle(Vector2((g.x + Sim.HALF_LEN) * sx, (g.y + Sim.HALF_WID) * sy), Sim.GOAL_R * sx, c)
		for r in sim.riders:
			var p := Vector2((r.pos.x + Sim.HALF_LEN) * sx, (r.pos.y + Sim.HALF_WID) * sy)
			var col := Color(0.35, 0.6, 1.0) if r.team == 0 else Color(1.0, 0.45, 0.4)
			draw_circle(p, 4.0 if r.human else 3.0, col)
			if r.human:
				draw_arc(p, 6.0, 0, TAU, 16, Color.WHITE, 1.5)
		var cp := Vector2((sim.carcass_pos.x + Sim.HALF_LEN) * sx, (sim.carcass_pos.y + Sim.HALF_WID) * sy)
		draw_circle(cp, 3.5, Color(1.0, 0.9, 0.2))


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	demo = args.has("--demo")
	sim = Sim.new(int(Time.get_ticks_usec()) if not demo else 4242)
	ai = AI.new()
	ai.naive = args.has("--naive")
	if not demo:
		human = sim.riders[HUMAN_INDEX]
		human.human = true
	_reset_log()
	_build_world()
	_build_hud()
	print("Kokpar prototype log file: ", ProjectSettings.globalize_path(log_path))
	if args.has("--demo-log"):
		# TEMP, visual-check only: force the (now full-screen) behaviour log open to confirm
		# nothing bleeds through around it.
		log_panel.visible = true
		log_panel.text = _log_text()
	if args.has("--demo-meter"):
		# TEMP, visual-check only: force the mash-meter widget on screen without needing
		# real OS key input (headless --write-movie has none) to confirm the draw() layout.
		force_meter_demo = true
		meter.shown = true
		meter.label_text = "MASH SPACE to pull it away!"
		meter.power01 = 0.65
		meter.contest01 = 0.4
		meter.bar_color = COL_BLUE
		meter.queue_redraw()


func _reset_log() -> void:
	lg = {"human_pickups": 0, "human_pulls_won": 0, "human_pull_hold_s": 0.0, "human_carry_s": 0.0,
		"first_contribution_s": -1.0, "human_goals": 0, "played_s": 0.0, "mode_toggles": 0, "stood_still_s": 0.0,
		"human_speed_sum": 0.0, "human_speed_ticks": 0, "ai_speed_sum": 0.0, "ai_speed_ticks": 0}


func _physics_process(dt: float) -> void:
	if sim == null:
		return
	if log_panel != null and log_panel.visible:
		return   # paused while the behaviour log is open - see _build_hud for why
	if sim.is_over():
		_show_result()
		if demo:
			get_tree().quit()
		return
	if human != null:
		_read_human_input()
		if not force_meter_demo:
			_update_meters(dt)
	ai.think(sim, 0, dt)
	ai.think(sim, 1, dt)
	sim.step(dt)
	_track_human(dt)
	if demo and sim.time >= 14.0:
		get_tree().quit()


func _read_human_input() -> void:
	var d := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_D): d.x += 1.0
	if Input.is_physical_key_pressed(KEY_A): d.x -= 1.0
	if Input.is_physical_key_pressed(KEY_S): d.y += 1.0
	if Input.is_physical_key_pressed(KEY_W): d.y -= 1.0
	human.cmd_dir = d
	human.cmd_strength = 1.0 if d.length() > 0.01 else 0.0


func _update_meters(dt: float) -> void:
	var space_down: bool = Input.is_physical_key_pressed(KEY_SPACE)
	var e_down: bool = Input.is_physical_key_pressed(KEY_E)
	var space_tap: bool = space_down and not _prev_space
	var e_tap: bool = e_down and not _prev_e
	_prev_space = space_down
	_prev_e = e_down

	# --- pulling: eligible only within pull range of an opposing carrier. Each SPACE tap
	# adds power; power decays on its own, so you have to keep mashing to stay engaged.
	var pull_eligible: bool = sim.carrier != null and sim.carrier.team != human.team \
		and human.pos.distance_to(sim.carrier.pos) < PULL_ENGAGE_RANGE
	if pull_eligible and space_tap:
		pull_power = minf(pull_power + MASH_GAIN, MASH_CAP)
	pull_power = maxf(0.0, pull_power - MASH_DECAY * dt)
	if not pull_eligible:
		pull_power = 0.0
	human.pulling = pull_eligible and pull_power > 0.01
	human.pull_weight = lerpf(PULL_WEIGHT_MIN, PULL_WEIGHT_MAX, pull_power / MASH_CAP) if human.pulling else 1.0

	# --- bracing: eligible near your OWN team's carrier (never your own carry). Same mash.
	var brace_eligible: bool = sim.carrier != null and sim.carrier.team == human.team \
		and sim.carrier != human and human.pos.distance_to(sim.carrier.pos) < Sim.ESCORT_RADIUS
	if brace_eligible and e_tap:
		brace_power = minf(brace_power + MASH_GAIN, MASH_CAP)
	brace_power = maxf(0.0, brace_power - MASH_DECAY * dt)
	if not brace_eligible:
		brace_power = 0.0
	human.bracing = brace_eligible and brace_power > 0.01
	human.brace_bonus = lerpf(0.0, BRACE_BONUS_MAX, brace_power / MASH_CAP) if human.bracing else 0.0

	var contest: float = sim.pull_progress / Sim.PULL_THRESHOLD if sim.carrier != null else 0.0
	if pull_eligible:
		meter.shown = true
		meter.label_text = "MASH SPACE to pull it away!"
		meter.power01 = pull_power / MASH_CAP
		meter.contest01 = contest
		meter.bar_color = COL_BLUE if human.team == 0 else COL_RED
	elif brace_eligible:
		meter.shown = true
		meter.label_text = "MASH E to brace and hold it!"
		meter.power01 = brace_power / MASH_CAP
		meter.contest01 = contest
		meter.bar_color = COL_BLUE if human.team == 0 else COL_RED
	else:
		meter.shown = false


func _track_human(dt: float) -> void:
	lg["played_s"] += dt
	if sim.carrier != _prev_carrier:
		if sim.carrier == human:
			if _prev_carrier == null:
				lg["human_pickups"] += 1
			else:
				lg["human_pulls_won"] += 1
			if lg["first_contribution_s"] < 0.0:
				lg["first_contribution_s"] = lg["played_s"]
			_write_log()
		_prev_carrier = sim.carrier
	if sim.carrier == human:
		lg["human_carry_s"] += dt
	if human != null and human.pulling and sim.carrier != null and sim.carrier.team != human.team \
			and human.pos.distance_to(sim.carrier.pos) < Sim.PULL_RANGE:
		lg["human_pull_hold_s"] += dt
	if human != null and human.speed < 0.5:
		lg["stood_still_s"] += dt
	if human != null:
		lg["human_speed_sum"] += human.speed
		lg["human_speed_ticks"] += 1
		for r in sim.riders:
			if not r.human:
				lg["ai_speed_sum"] += r.speed
				lg["ai_speed_ticks"] += 1
	for e in sim.events:
		if e == "GOAL team 0" and _prev_carrier == human:
			lg["human_goals"] += 1
	sim.events.clear()


func _write_log() -> void:
	var f := FileAccess.open(log_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(_log_text())
	f.close()


func _log_text() -> String:
	var s: String = "KOKPAR behaviour log (human rider)\nsteering AI: %s\n" % ("NAIVE" if ai.naive else "TURN-AWARE")
	s += "match time %.0fs | score %d-%d\n" % [sim.time, sim.score[0], sim.score[1]]
	for k in lg:
		s += "%s: %s\n" % [k, str(lg[k])]
	var h_avg: float = lg["human_speed_sum"] / maxf(float(lg["human_speed_ticks"]), 1.0)
	var a_avg: float = lg["ai_speed_sum"] / maxf(float(lg["ai_speed_ticks"]), 1.0)
	s += "human avg speed: %.2f m/s | AI avg speed: %.2f m/s (both share the same %.1f m/s cap and accel/turn constants - no code-level advantage either way)\n" % [h_avg, a_avg, Sim.HORSE_MAX_SPEED]
	s += sim.metrics_line() + "\n"
	return s


func _process(delta: float) -> void:
	if sim == null:
		return
	for i in range(sim.riders.size()):
		var r = sim.riders[i]
		var n: Node3D = rider_nodes[i]
		n.position = Vector3(r.pos.x, 0.0, r.pos.y)
		n.rotation.y = -r.heading - PI / 2.0
	carcass_node.position = Vector3(sim.carcass_pos.x, 0.55, sim.carcass_pos.y)
	beacon_node.position = Vector3(sim.carcass_pos.x, 4.0, sim.carcass_pos.y)
	beacon_node.visible = sim.carrier == null
	if sim.carrier != null:
		marker_node.visible = true
		marker_node.position = Vector3(sim.carrier.pos.x, 3.6 + 0.25 * sin(sim.time * 6.0), sim.carrier.pos.y)
		var mat := marker_node.material_override as StandardMaterial3D
		mat.albedo_color = COL_BLUE if sim.carrier.team == 0 else COL_RED
	else:
		marker_node.visible = false

	var focus: Vector3 = Vector3(sim.carcass_pos.x, 0, sim.carcass_pos.y)
	if human != null:
		focus = Vector3(human.pos.x, 0, human.pos.y)
	if overview:
		camera.position = Vector3(0, 62, 38)
		camera.rotation_degrees = Vector3(-58, 0, 0)
		cam_pivot.global_position = Vector3.ZERO
	else:
		camera.position = Vector3(0, CAM_HEIGHT, CAM_BACK)
		camera.rotation_degrees = Vector3(CAM_PITCH_DEG, 0, 0)
		var w: float = clampf(delta * CAM_FOLLOW, 0.0, 1.0)
		cam_pivot.global_position = cam_pivot.global_position.lerp(focus, w)
	_update_hud()
	minimap.queue_redraw()
	if meter != null:
		meter.queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	var ke := event as InputEventKey
	if ke == null or not ke.pressed or ke.echo:
		return
	match ke.physical_keycode:
		KEY_N:
			get_tree().reload_current_scene()
		KEY_T:
			ai.naive = not ai.naive
			lg["mode_toggles"] += 1
		KEY_V:
			overview = not overview
		KEY_R:
			log_panel.visible = not log_panel.visible
			log_panel.text = _log_text()
			_write_log()


# ------------------------------------------------------------------ world / hud

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.5, 0.65, 0.8)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.7, 0.7, 0.7)
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-60, -30, 0)
	add_child(sun)

	_box(Vector3(0, -0.05, 0), Vector3(Sim.HALF_LEN * 2.0, 0.1, Sim.HALF_WID * 2.0), Color(0.3, 0.5, 0.25))
	for t in range(2):
		var g: Vector2 = sim.goal_pos(t)
		var disc := MeshInstance3D.new()
		var cm := CylinderMesh.new()
		cm.top_radius = Sim.GOAL_R
		cm.bottom_radius = Sim.GOAL_R
		cm.height = 0.06
		disc.mesh = cm
		var mat := StandardMaterial3D.new()
		mat.albedo_color = COL_BLUE.lerp(Color.WHITE, 0.2) if t == 0 else COL_RED.lerp(Color.WHITE, 0.2)
		disc.material_override = mat
		disc.position = Vector3(g.x, 0.04, g.y)
		add_child(disc)
	# pitch border + centre line
	_box(Vector3(0, 0.05, -Sim.HALF_WID), Vector3(Sim.HALF_LEN * 2.0, 0.3, 0.4), Color.WHITE)
	_box(Vector3(0, 0.05, Sim.HALF_WID), Vector3(Sim.HALF_LEN * 2.0, 0.3, 0.4), Color.WHITE)
	_box(Vector3(-Sim.HALF_LEN, 0.05, 0), Vector3(0.4, 0.3, Sim.HALF_WID * 2.0), Color.WHITE)
	_box(Vector3(Sim.HALF_LEN, 0.05, 0), Vector3(0.4, 0.3, Sim.HALF_WID * 2.0), Color.WHITE)
	_box(Vector3(0, 0.03, 0), Vector3(0.3, 0.05, Sim.HALF_WID * 2.0), Color(1, 1, 1, 0.6))

	for r in sim.riders:
		var n := Node3D.new()
		var body := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(0.9, 1.1, 2.2)
		body.mesh = bm
		var bmat := StandardMaterial3D.new()
		var base: Color = COL_BLUE if r.team == 0 else COL_RED
		bmat.albedo_color = base.lerp(Color(0.4, 0.28, 0.15), 0.45)
		body.material_override = bmat
		body.position = Vector3(0, 0.75, 0)
		n.add_child(body)
		var rider_m := MeshInstance3D.new()
		var cap := CapsuleMesh.new()
		cap.radius = 0.3
		cap.height = 1.2
		rider_m.mesh = cap
		var rmat := StandardMaterial3D.new()
		rmat.albedo_color = base
		rider_m.material_override = rmat
		rider_m.position = Vector3(0, 1.8, 0.1)
		n.add_child(rider_m)
		var head := MeshInstance3D.new()
		var hm := BoxMesh.new()
		hm.size = Vector3(0.5, 0.5, 0.7)
		head.mesh = hm
		head.material_override = bmat
		head.position = Vector3(0, 1.2, -1.4)
		n.add_child(head)
		if r.human:
			var lab := Label3D.new()
			lab.text = "YOU"
			lab.font_size = 56
			lab.pixel_size = 0.02
			lab.position = Vector3(0, 3.2, 0)
			lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			lab.no_depth_test = true
			n.add_child(lab)
		add_child(n)
		rider_nodes.append(n)

	carcass_node = MeshInstance3D.new()
	var cmesh := BoxMesh.new()
	cmesh.size = Vector3(1.0, 0.6, 1.7)
	carcass_node.mesh = cmesh
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.25, 0.15, 0.1)
	carcass_node.material_override = cmat
	add_child(carcass_node)

	beacon_node = MeshInstance3D.new()
	var bcm := CylinderMesh.new()
	bcm.top_radius = 0.2
	bcm.bottom_radius = 0.2
	bcm.height = 8.0
	beacon_node.mesh = bcm
	var bcmat := StandardMaterial3D.new()
	bcmat.albedo_color = Color(1.0, 0.9, 0.2)
	bcmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beacon_node.material_override = bcmat
	add_child(beacon_node)

	marker_node = MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.4
	sm.height = 0.8
	marker_node.mesh = sm
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color.WHITE
	smat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	marker_node.material_override = smat
	add_child(marker_node)

	cam_pivot = Node3D.new()
	add_child(cam_pivot)
	camera = Camera3D.new()
	cam_pivot.add_child(camera)
	camera.current = true


func _box(pos: Vector3, size: Vector3, color: Color) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	m.position = pos
	add_child(m)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	hud = Label.new()
	hud.position = Vector2(16, 10)
	hud.add_theme_font_size_override("font_size", 22)
	layer.add_child(hud)
	prompt_label = Label.new()
	prompt_label.position = Vector2(16, 44)
	prompt_label.add_theme_font_size_override("font_size", 20)
	layer.add_child(prompt_label)

	minimap = Minimap.new()
	minimap.sim = sim
	minimap.position = Vector2(16, 90)
	minimap.size = Vector2(300, 150)
	layer.add_child(minimap)

	meter = MashMeter.new()
	meter.anchor_left = 0.5
	meter.anchor_right = 0.5
	meter.anchor_top = 1.0
	meter.anchor_bottom = 1.0
	meter.offset_left = -220
	meter.offset_right = 220
	meter.offset_top = -120
	meter.offset_bottom = -58
	layer.add_child(meter)

	result_label = Label.new()
	result_label.position = Vector2(300, 260)
	result_label.add_theme_font_size_override("font_size", 40)
	result_label.visible = false
	layer.add_child(result_label)

	log_panel = Label.new()
	# Full-coverage panel, not a small autosized box: the first version only covered its own
	# text's bounding box, so the result screen and the 3D riders behind it stayed visible
	# at the same time - found live ("surprise -> that there [were] multiple views"). This
	# also now PAUSES the match (see _physics_process) while open, so what you read matches
	# what's on screen when you close it, instead of the game continuing invisibly behind it.
	log_panel.anchor_left = 0.0
	log_panel.anchor_right = 1.0
	log_panel.anchor_top = 0.0
	log_panel.anchor_bottom = 1.0
	log_panel.offset_left = 16
	log_panel.offset_right = -16
	log_panel.offset_top = 150
	log_panel.offset_bottom = -16
	log_panel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	log_panel.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	log_panel.add_theme_font_size_override("font_size", 16)
	log_panel.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.03, 0.05, 0.03, 0.97)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	log_panel.add_theme_stylebox_override("normal", sb)
	layer.add_child(log_panel)


func _update_hud() -> void:
	var left: float = maxf(0.0, Sim.MATCH_TIME - sim.time)
	var mode: String = "NAIVE AI" if ai.naive else "turn-aware AI"
	hud.text = "BLUE (you) %d - %d RED    %d:%02d    [%s]" % [sim.score[0], sim.score[1], int(left) / 60, int(left) % 60, mode]
	hud.add_theme_color_override("font_color", Color.WHITE)
	hud.add_theme_color_override("font_outline_color", Color.BLACK)
	hud.add_theme_constant_override("outline_size", 6)
	prompt_label.add_theme_color_override("font_color", Color(1, 1, 0.6))
	prompt_label.add_theme_color_override("font_outline_color", Color.BLACK)
	prompt_label.add_theme_constant_override("outline_size", 6)
	prompt_label.text = _prompt_text()


func _prompt_text() -> String:
	if human == null:
		return "AI vs AI"
	var c = sim.carrier
	if c == null:
		return "The carcass is loose (yellow beam). Ride over it to grab it."
	if c == human:
		return "You have it! Ride into the RIGHT (blue) circle. Others will try to pull it away."
	if c.team == human.team:
		var d0: float = human.pos.distance_to(c.pos)
		if d0 < Sim.ESCORT_RADIUS:
			return "A teammate has it. Mash E (repeated taps) to brace it against a pull!"
		return "A teammate has it. Ride close to escort - escorts make it hard to pull."
	var d: float = human.pos.distance_to(c.pos)
	var pct: int = int(100.0 * sim.pull_progress / Sim.PULL_THRESHOLD)
	if d < PULL_ENGAGE_RANGE:
		return "Mash SPACE (repeated taps, not a hold) to pull it away!  progress %d%%" % pct
	return "The other team has it (red marker). Ride up beside them, then mash SPACE to pull."


func _show_result() -> void:
	if match_over_shown:
		return
	match_over_shown = true
	_write_log()
	var verdict: String = "DRAW"
	if sim.score[0] > sim.score[1]:
		verdict = "BLUE WINS"
	elif sim.score[1] > sim.score[0]:
		verdict = "RED WINS"
	result_label.text = "%s  %d - %d\nN for a new match" % [verdict, sim.score[0], sim.score[1]]
	result_label.visible = true
