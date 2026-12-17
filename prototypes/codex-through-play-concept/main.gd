extends Node3D
# PROTOTYPE - NOT FOR PRODUCTION
# Question: Do in-fiction codex unlocks read as earned rather than as tooltips,
#           shown by behaviour (listen vs skip, recall, review-vs-lookup)?
# Date: 2026-11-08
#
# All entry text below is drawn only from Codex.md and the source-text notes in
# this repo. Real-world notes are deliberately NOT written: they need a
# folklorist / native-speaker review and a source line before they exist.

const PlayerControllerScript = preload("res://prototypes/codex-through-play-concept/player_controller.gd")

const CAMERA_HEIGHT := 14.0
const CAMERA_BACK_OFFSET := 10.0
const CAMERA_PITCH_DEGREES := -55.0
const CAMERA_FOLLOW_SPEED := 6.0

const DIALOGUE_WALK_AWAY_RANGE := 5.0
const KULAN_TRIGGER_RANGE := 6.0
const WOLF_NOTICE_RANGE := 9.0
const WOLF_NOTICE_PAUSE := 0.7
const WOLF_FLEE_TIME := 2.0
const WOLF_FLEE_SPEED := 6.0
const WOLF_HIDE_AFTER := 6.5
const TOAST_SECONDS := 4.5
const SKIMMED_RATIO := 0.4
const LOOKUP_GAP_SECONDS := 10.0

const CATEGORY_ORDER := ["Creatures", "Horses", "Music", "The tale"]

const ENTRIES := {
	"dombyra_kuy": {
		"category": "Music",
		"title": "Домбыра (dombyra) and күй (kuy)",
		"text": "The storyteller takes up the dombyra and plays a küi. In this world, küi melodies are the music of the open steppe.",
		"hint": "Küi melodies are the overworld music.",
	},
	"tale_openings": {
		"category": "The tale",
		"title": "Ертегі (ertegi) openings",
		"text": "Every tale told by this fire begins the same way: «Ерте-ерте ертеде, ешкі құйрығы келтеде». The storyteller says it, and the camp goes quiet to listen. [Translation pending native-speaker review.]",
		"hint": "",
	},
	"kokzhal": {
		"category": "Creatures",
		"title": "Көкжал (kokzhal), the grey wolf",
		"text": "In the tale, the wolf that kills the mare in the ravine is grey, and as big as a lion.",
		"hint": "Wolves flee when their leader falls.",
	},
	"peri": {
		"category": "Creatures",
		"title": "Пері (peri)",
		"text": "A golden slipper (алтын кебіс, altyn kebis), with writing on it, was left behind when the swans fled. In the tale, it belongs to a daughter of the khan of the peri.",
		"hint": "The slipper's writing points to a peri realm.",
	},
	"kulan": {
		"category": "Horses",
		"title": "Құлан (kulan), the wild ass",
		"text": "In the tale, the foal is raised on kulan milk. The kulan is the wild ass of the steppe.",
		"hint": "Kulan milk is Kerqula's growth item.",
	},
	"kokzhal_ravine": {
		"category": "The tale",
		"title": "The wolf in the ravine (Көкжал, kokzhal)",
		"text": "Kendebai finds the lion-sized grey wolf killing a pregnant mare in a ravine. He seizes it by the tail, swings it, and kills it. The mare is dying, so he cuts the foal free with his diamond dagger.",
		"hint": "",
	},
}

const STORY_FIRST := [
	{"text": "Sit, sit. The fire is warm, and the night is long.", "unlock": ""},
	{"text": "Listen. This is a küi, played on the dombyra. It is what the steppe sounds like, in my tales.", "unlock": "dombyra_kuy"},
	{"text": "Now the tale. Every tale here begins the same way: «Ерте-ерте ертеде, ешкі құйрығы келтеде».", "unlock": "tale_openings"},
	{"text": "Go and walk a while. Come back and tell me what you have seen.", "unlock": ""},
]
const STORY_WAIT := [
	{"text": "Walk a while. Come back and tell me what you have seen.", "unlock": ""},
]
const STORY_WITNESS := [
	{"text": "You met the grey wolf. I saw it bolt past the ridge.", "unlock": ""},
	{"text": "Then you should hear how the tale tells it. A lion-sized wolf, a dying mare, a foal in the ravine...", "unlock": "kokzhal_ravine"},
]
const STORY_DONE := [
	{"text": "That is all I have for now.", "unlock": ""},
]
const SLIPPER_LINES := [
	{"text": "A golden slipper, with writing on it. It was left behind when the swans fled.", "unlock": "peri"},
]
const WOLF_NARRATION := "In the tale, the grey wolf is as big as a lion. This one has seen you, and is already running."

var selftest := false
var log_path := "user://codex_prototype_log.txt"
var session_start_ms := 0

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var storyteller_root: Node3D
var slipper_root: Node3D
var kulan_root: Node3D
var wolf_root: Node3D
var wolf_label: Label3D

var hint_label: Label
var codex_indicator: Label
var prompt_label: Label
var results_label: Label
var dialogue_panel: PanelContainer
var dialogue_label: Label
var toast_panel: PanelContainer
var toast_label: Label
var codex_panel: PanelContainer
var codex_label: Label

var interactables: Array[Dictionary] = []
var nearby_interactable: Dictionary = {}

# Codex state and behaviour log
var unlocked: Dictionary = {}
var unlock_log: Array[Dictionary] = []
var events: Array[String] = []
var unseen_count := 0
var first_unlock_ms := -1
var last_unlock_ms := -1
var codex_open_count := 0
var codex_opened_at_ms := 0
var codex_total_open_ms := 0
var first_codex_open_ms := -1
var first_open_unlocked_count := 0
var codex_open_gaps_s: Array[float] = []
var results_revealed := false

# Dialogue state (storyteller conversations and the slipper "held moment")
var dialogue_active := false
var dialogue_kind := ""
var dialogue_speaker := ""
var dialogue_conv_id := ""
var dialogue_lines: Array = []
var dialogue_index := -1
var dialogue_source_pos := Vector3.ZERO
var dialogue_line_open := false
var dialogue_line_started_ms := 0
var dialogue_line_expected_s := 0.0
var dialogue_line_unlock_id := ""
var line_stats: Array[Dictionary] = []
var story1_progress := 0
var witness_progress := 0
var story1_done_s := -1.0

# World encounters
var kulan_done := false
var toast_until_ms := 0
var wolf_met := false
var wolf_state := "idle"
var wolf_state_t := 0.0
var wolf_flee_dir := Vector3.ZERO


func _ready() -> void:
	session_start_ms = Time.get_ticks_msec()
	selftest = OS.get_cmdline_user_args().has("--selftest")
	if selftest:
		log_path = "user://codex_prototype_selftest.txt"

	_setup_input_actions()
	_build_environment()
	_build_ground()
	_build_camp()
	_build_kulan()
	_build_slipper()
	_build_wolf()
	_build_player()
	_build_camera()
	_build_ui()

	print("Codex prototype log file: ", ProjectSettings.globalize_path(log_path))
	_log_event("scene start")
	if selftest:
		_run_selftest()


func _process(delta: float) -> void:
	if player != null:
		var follow_weight: float = clamp(delta * CAMERA_FOLLOW_SPEED, 0.0, 1.0)
		camera_pivot.global_position = camera_pivot.global_position.lerp(player.global_position, follow_weight)

	if Input.is_action_just_pressed("toggle_codex"):
		_set_codex_open(not codex_panel.visible)
	if Input.is_action_just_pressed("reveal_results"):
		results_revealed = true

	if dialogue_active:
		_update_dialogue()
	else:
		_update_interactables()
	_update_wolf(delta)
	_update_kulan()
	_update_toast()
	_update_hud()
	_layout_panels()


# ---------------------------------------------------------------- input

func _setup_input_actions() -> void:
	_add_action("move_forward", KEY_W, JOY_AXIS_LEFT_Y, -1.0)
	_add_action("move_back", KEY_S, JOY_AXIS_LEFT_Y, 1.0)
	_add_action("move_left", KEY_A, JOY_AXIS_LEFT_X, -1.0)
	_add_action("move_right", KEY_D, JOY_AXIS_LEFT_X, 1.0)
	_add_action_key_only("interact", KEY_F)
	InputMap.action_add_event("interact", _joy_button_event(JOY_BUTTON_A))
	_add_action_key_only("toggle_codex", KEY_TAB)
	_add_action_key_only("skip_dialogue", KEY_ESCAPE)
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


func _joy_button_event(button_index: int) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new()
	e.button_index = button_index
	return e


# ---------------------------------------------------------------- world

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
	var size := Vector3(40, 1, 70)
	var body := StaticBody3D.new()
	body.position = Vector3(0, -0.5, -12)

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


func _make_box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var mesh_instance := MeshInstance3D.new()
	var box_mesh := BoxMesh.new()
	box_mesh.size = size
	mesh_instance.mesh = box_mesh
	mesh_instance.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mesh_instance.material_override = mat
	parent.add_child(mesh_instance)
	return mesh_instance


func _build_camp() -> void:
	# The fire, and the storyteller beside it.
	var fire := MeshInstance3D.new()
	var fire_sphere := SphereMesh.new()
	fire_sphere.radius = 0.35
	fire_sphere.height = 0.7
	fire.mesh = fire_sphere
	fire.position = Vector3(1.8, 0.35, 0)
	var fire_mat := StandardMaterial3D.new()
	fire_mat.albedo_color = Color(1.0, 0.55, 0.15)
	fire_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	fire.material_override = fire_mat
	add_child(fire)

	storyteller_root = Node3D.new()
	storyteller_root.position = Vector3(0, 0, 0)
	add_child(storyteller_root)
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.35
	capsule.height = 1.7
	body.mesh = capsule
	body.position = Vector3(0, 0.85, 0)
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.6, 0.35, 0.6)
	body.material_override = body_mat
	storyteller_root.add_child(body)

	_register_interactable(storyteller_root, "[F] Listen to the storyteller", 3.2, false, _talk_to_storyteller)


func _build_kulan() -> void:
	kulan_root = Node3D.new()
	kulan_root.position = Vector3(-12, 0, -8)
	add_child(kulan_root)
	_make_box(kulan_root, Vector3(1.8, 1.0, 0.7), Vector3(0, 0.9, 0), Color(0.72, 0.6, 0.4))
	_make_box(kulan_root, Vector3(0.5, 0.5, 0.45), Vector3(1.05, 1.3, 0), Color(0.65, 0.53, 0.35))


func _build_slipper() -> void:
	slipper_root = Node3D.new()
	slipper_root.position = Vector3(10, 0, -6)
	add_child(slipper_root)
	var slipper := MeshInstance3D.new()
	var slipper_sphere := SphereMesh.new()
	slipper_sphere.radius = 0.35
	slipper_sphere.height = 0.7
	slipper.mesh = slipper_sphere
	slipper.position = Vector3(0, 0.15, 0)
	slipper.scale = Vector3(1.2, 0.35, 0.6)
	var slipper_mat := StandardMaterial3D.new()
	slipper_mat.albedo_color = Color(0.95, 0.8, 0.2)
	slipper_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	slipper.material_override = slipper_mat
	slipper_root.add_child(slipper)

	_register_interactable(slipper_root, "[F] Pick up the golden slipper", 2.5, true, _pick_up_slipper)


func _build_wolf() -> void:
	wolf_root = Node3D.new()
	wolf_root.position = Vector3(2, 0, -28)
	add_child(wolf_root)
	_make_box(wolf_root, Vector3(0.6, 0.8, 1.6), Vector3(0, 0.5, 0), Color(0.5, 0.5, 0.55))
	_make_box(wolf_root, Vector3(0.45, 0.45, 0.5), Vector3(0, 0.75, -0.95), Color(0.45, 0.45, 0.5))

	wolf_label = Label3D.new()
	wolf_label.text = WOLF_NARRATION
	# Found live: too small to read at the fixed camera's distance/angle —
	# this is half of the wolf-vs-kulan A/B comparison, so it has to be
	# legible for the test to mean anything.
	wolf_label.font_size = 56
	wolf_label.pixel_size = 0.024
	wolf_label.width = 560.0
	wolf_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	wolf_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	wolf_label.no_depth_test = true
	wolf_label.outline_size = 10
	wolf_label.position = Vector3(0, 2.6, 0)
	wolf_label.visible = false
	wolf_root.add_child(wolf_label)


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.set_script(PlayerControllerScript)
	player.position = Vector3(0, 1, 8)
	add_child(player)


func _build_camera() -> void:
	camera_pivot = Node3D.new()
	add_child(camera_pivot)

	camera = Camera3D.new()
	camera.position = Vector3(0, CAMERA_HEIGHT, CAMERA_BACK_OFFSET)
	camera.rotation_degrees = Vector3(CAMERA_PITCH_DEGREES, 0, 0)
	camera.current = true
	camera_pivot.add_child(camera)


# ---------------------------------------------------------------- interactables

func _register_interactable(root: Node3D, prompt: String, interact_range: float, one_shot: bool, on_interact: Callable) -> Dictionary:
	var interactable := {
		"root": root,
		"prompt": prompt,
		"range": interact_range,
		"one_shot": one_shot,
		"done": false,
		"on_interact": on_interact,
	}
	interactables.append(interactable)
	return interactable


func _update_interactables() -> void:
	nearby_interactable = {}
	for interactable in interactables:
		if interactable["done"]:
			continue
		var root: Node3D = interactable["root"]
		if player.global_position.distance_to(root.global_position) <= float(interactable["range"]):
			nearby_interactable = interactable
			break

	if nearby_interactable.is_empty():
		prompt_label.text = ""
		return

	prompt_label.text = String(nearby_interactable["prompt"])
	if Input.is_action_just_pressed("interact"):
		var is_one_shot: bool = nearby_interactable["one_shot"]
		if is_one_shot:
			nearby_interactable["done"] = true
		var callback: Callable = nearby_interactable["on_interact"]
		callback.call()


func _pick_up_slipper() -> void:
	slipper_root.visible = false
	_start_dialogue("object", "", SLIPPER_LINES, "slipper", slipper_root.global_position)


func _talk_to_storyteller() -> void:
	var source: Vector3 = storyteller_root.global_position
	if story1_progress < STORY_FIRST.size():
		_start_dialogue("storyteller", "Storyteller", STORY_FIRST, "story1", source)
	elif wolf_met and witness_progress < STORY_WITNESS.size():
		_log_event("witness conversation begins (%.0fs after the first conversation ended)" % (_t() - story1_done_s))
		_start_dialogue("storyteller_witness", "Storyteller", STORY_WITNESS, "witness", source)
	elif witness_progress >= STORY_WITNESS.size():
		_start_dialogue("storyteller_done", "Storyteller", STORY_DONE, "done", source)
	else:
		_start_dialogue("storyteller_wait", "Storyteller", STORY_WAIT, "wait", source)


# ---------------------------------------------------------------- dialogue

func _get_progress(conv_id: String) -> int:
	if conv_id == "story1":
		return story1_progress
	if conv_id == "witness":
		return witness_progress
	return 0


func _set_progress(conv_id: String, value: int) -> void:
	if conv_id == "story1":
		story1_progress = value
	elif conv_id == "witness":
		witness_progress = value


func _start_dialogue(kind: String, speaker: String, lines: Array, conv_id: String, source_pos: Vector3) -> void:
	dialogue_active = true
	dialogue_kind = kind
	dialogue_speaker = speaker
	dialogue_conv_id = conv_id
	dialogue_lines = lines
	dialogue_source_pos = source_pos
	dialogue_line_open = false
	dialogue_index = _get_progress(conv_id) - 1
	_log_event("dialogue start kind=%s resume_at_line=%d" % [kind, dialogue_index + 1])
	_advance_dialogue("start")


func _finish_current_line(outcome: String) -> void:
	if not dialogue_line_open:
		return
	dialogue_line_open = false
	var dwell: float = float(Time.get_ticks_msec() - dialogue_line_started_ms) / 1000.0
	var ratio: float = dwell / maxf(dialogue_line_expected_s, 0.01)
	line_stats.append({
		"kind": dialogue_kind,
		"index": dialogue_index,
		"expected": dialogue_line_expected_s,
		"dwell": dwell,
		"ratio": ratio,
		"outcome": outcome,
	})
	_log_event("line kind=%s idx=%d outcome=%s dwell=%.1fs expected=%.1fs" % [dialogue_kind, dialogue_index, outcome, dwell, dialogue_line_expected_s])

	# Unlock, and advance resume progress, on completion of THIS line — never
	# on display of the next one, and only if the player actually heard it
	# out or chose to move on, never on a skip or a walk-away. Found live:
	# the earlier version did both the instant a line appeared, so leaving
	# mid-line still "earned" the entry AND skipped that line on resume.
	if outcome == "listened" or outcome == "advanced_early":
		if dialogue_line_unlock_id != "":
			_unlock(dialogue_line_unlock_id, dialogue_kind, "in-fiction")
		_set_progress(dialogue_conv_id, dialogue_index + 1)
		if dialogue_conv_id == "story1" and dialogue_index + 1 >= dialogue_lines.size():
			story1_done_s = _t()
	dialogue_line_unlock_id = ""


func _advance_dialogue(outcome: String) -> void:
	_finish_current_line(outcome)
	dialogue_index += 1
	if dialogue_index >= dialogue_lines.size():
		_end_dialogue()
		return

	var line: Dictionary = dialogue_lines[dialogue_index]
	var line_text: String = String(line["text"])
	dialogue_line_unlock_id = String(line["unlock"])
	dialogue_line_started_ms = Time.get_ticks_msec()
	dialogue_line_expected_s = 1.0 + 0.055 * float(line_text.length())
	dialogue_line_open = true

	if dialogue_speaker == "":
		dialogue_label.text = "%s\n\n[F] next    [Esc] skip" % line_text
	else:
		dialogue_label.text = "%s\n\n%s\n\n[F] next    [Esc] skip" % [dialogue_speaker, line_text]
	dialogue_panel.visible = true


func _end_dialogue() -> void:
	dialogue_active = false
	dialogue_line_open = false
	dialogue_panel.visible = false
	_log_event("dialogue end kind=%s" % dialogue_kind)


func _update_dialogue() -> void:
	prompt_label.text = ""
	if player.global_position.distance_to(dialogue_source_pos) > DIALOGUE_WALK_AWAY_RANGE:
		_finish_current_line("walked_away")
		_end_dialogue()
		return
	if Input.is_action_just_pressed("skip_dialogue"):
		_finish_current_line("skipped")
		_end_dialogue()
		return
	if Input.is_action_just_pressed("interact"):
		_advance_dialogue("advanced_early")
		return
	var elapsed: float = float(Time.get_ticks_msec() - dialogue_line_started_ms) / 1000.0
	if elapsed >= dialogue_line_expected_s:
		_advance_dialogue("listened")


# ---------------------------------------------------------------- encounters

func _update_kulan() -> void:
	if kulan_done or kulan_root == null:
		return
	if player.global_position.distance_to(kulan_root.global_position) < KULAN_TRIGGER_RANGE:
		kulan_done = true
		_unlock("kulan", "encounter", "toast")
		var entry: Dictionary = ENTRIES["kulan"]
		_show_toast("Codex updated: %s\n%s" % [entry["title"], entry["text"]])


func _show_toast(toast_text: String) -> void:
	toast_label.text = toast_text
	toast_panel.visible = true
	toast_until_ms = Time.get_ticks_msec() + int(TOAST_SECONDS * 1000.0)


func _update_toast() -> void:
	if toast_panel.visible and Time.get_ticks_msec() > toast_until_ms:
		toast_panel.visible = false


func _update_wolf(delta: float) -> void:
	if wolf_root == null or wolf_state == "gone":
		return

	var player_flat := Vector3(player.global_position.x, wolf_root.global_position.y, player.global_position.z)
	if wolf_state == "idle":
		if player.global_position.distance_to(wolf_root.global_position) < WOLF_NOTICE_RANGE:
			wolf_state = "noticing"
			wolf_state_t = 0.0
			wolf_met = true
			wolf_root.look_at(player_flat, Vector3.UP)
			wolf_label.visible = true
			_unlock("kokzhal", "encounter", "in-fiction")
			_log_event("wolf noticed the player")
		return

	wolf_state_t += delta
	if wolf_state == "noticing" and wolf_state_t >= WOLF_NOTICE_PAUSE:
		wolf_state = "fleeing"
		wolf_flee_dir = (wolf_root.global_position - player_flat).normalized()
		wolf_root.look_at(wolf_root.global_position + wolf_flee_dir, Vector3.UP)
	if wolf_state == "fleeing" and wolf_state_t < WOLF_NOTICE_PAUSE + WOLF_FLEE_TIME:
		wolf_root.global_position += wolf_flee_dir * WOLF_FLEE_SPEED * delta
	if wolf_state_t >= WOLF_HIDE_AFTER:
		wolf_state = "gone"
		wolf_root.visible = false


# ---------------------------------------------------------------- codex

func _unlock(entry_id: String, route: String, delivery: String) -> void:
	if unlocked.has(entry_id):
		return
	unlocked[entry_id] = true
	var now_ms: int = Time.get_ticks_msec()
	last_unlock_ms = now_ms
	if first_unlock_ms < 0:
		first_unlock_ms = now_ms
	unlock_log.append({"id": entry_id, "route": route, "delivery": delivery, "t": _t()})
	if codex_panel.visible:
		_refresh_codex_text()
	else:
		unseen_count += 1
	_log_event("unlock %s route=%s delivery=%s" % [entry_id, route, delivery])


func _set_codex_open(open: bool) -> void:
	if open == codex_panel.visible:
		return
	codex_panel.visible = open
	var now_ms: int = Time.get_ticks_msec()
	if open:
		codex_open_count += 1
		codex_opened_at_ms = now_ms
		unseen_count = 0
		var gap_s: float = -1.0
		if last_unlock_ms >= 0:
			gap_s = float(now_ms - last_unlock_ms) / 1000.0
		codex_open_gaps_s.append(gap_s)
		if first_codex_open_ms < 0:
			first_codex_open_ms = now_ms
			first_open_unlocked_count = unlocked.size()
		_refresh_codex_text()
		_log_event("codex opened (%.0fs since the last unlock, %d unlocked)" % [gap_s, unlocked.size()])
	else:
		codex_total_open_ms += now_ms - codex_opened_at_ms
		_log_event("codex closed after %.0fs" % (float(now_ms - codex_opened_at_ms) / 1000.0))


func _ids_in_category(category: String) -> Array[String]:
	var result: Array[String] = []
	for entry_id in ENTRIES.keys():
		var entry: Dictionary = ENTRIES[entry_id]
		if String(entry["category"]) == category:
			result.append(String(entry_id))
	return result


func _refresh_codex_text() -> void:
	var out := "CODEX    (Tab to close)\n"
	for category in CATEGORY_ORDER:
		var ids: Array[String] = _ids_in_category(String(category))
		var got := 0
		for entry_id in ids:
			if unlocked.has(entry_id):
				got += 1
		out += "\n%s  %d/%d\n" % [category, got, ids.size()]
		for entry_id in ids:
			if unlocked.has(entry_id):
				var entry: Dictionary = ENTRIES[entry_id]
				out += "  %s\n  %s\n" % [entry["title"], entry["text"]]
				if String(entry["hint"]) != "":
					out += "  Hint: %s\n" % String(entry["hint"])
				out += "  Real-world note: pending review\n\n"
			else:
				out += "  ???\n"
	codex_label.text = out


# ---------------------------------------------------------------- logging

func _t() -> float:
	return float(Time.get_ticks_msec() - session_start_ms) / 1000.0


func _log_event(event_text: String) -> void:
	events.append("%.1fs  %s" % [_t(), event_text])
	_write_log_file()


func _build_summary() -> String:
	var lines := PackedStringArray()
	lines.append("BEHAVIOUR LOG   (session time %.0fs)" % _t())

	var in_fiction_count := 0
	var toast_count := 0
	for u in unlock_log:
		if String(u["delivery"]) == "toast":
			toast_count += 1
		else:
			in_fiction_count += 1
	lines.append("Unlocks: %d of %d   |   in-fiction %d, toast %d" % [unlock_log.size(), ENTRIES.size(), in_fiction_count, toast_count])

	var listened := 0
	var advanced_early := 0
	var skipped := 0
	var walked_away := 0
	var skimmed := 0
	var ratio_sum := 0.0
	for s in line_stats:
		var outcome: String = String(s["outcome"])
		if outcome == "listened":
			listened += 1
		elif outcome == "advanced_early":
			advanced_early += 1
		elif outcome == "skipped":
			skipped += 1
		elif outcome == "walked_away":
			walked_away += 1
		var ratio: float = float(s["ratio"])
		ratio_sum += ratio
		if ratio < SKIMMED_RATIO:
			skimmed += 1
	var avg_ratio := 0.0
	if line_stats.size() > 0:
		avg_ratio = ratio_sum / float(line_stats.size())
	lines.append("Lines shown: %d   |   listened %d, advanced early %d, skipped %d, walked away %d" % [line_stats.size(), listened, advanced_early, skipped, walked_away])
	lines.append("Avg dwell / expected reading time: %.2f   |   skimmed (under %.1fx): %d" % [avg_ratio, SKIMMED_RATIO, skimmed])

	var open_line := "Codex opened %d times, %.0fs total" % [codex_open_count, float(codex_total_open_ms) / 1000.0]
	if first_codex_open_ms < 0:
		open_line += "   |   never opened"
	elif first_unlock_ms >= 0:
		open_line += "   |   first open %.0fs after the first unlock, with %d of %d unlocked" % [float(first_codex_open_ms - first_unlock_ms) / 1000.0, first_open_unlocked_count, ENTRIES.size()]
	lines.append(open_line)

	var gap_strings := PackedStringArray()
	var lookups := 0
	for g in codex_open_gaps_s:
		gap_strings.append("%.0f" % g)
		if g >= 0.0 and g < LOOKUP_GAP_SECONDS:
			lookups += 1
	lines.append("Seconds since the last unlock at each open: [%s]   |   opened right after an unlock (under %.0fs): %d" % [", ".join(gap_strings), LOOKUP_GAP_SECONDS, lookups])

	var witness_state := "not heard"
	if witness_progress >= STORY_WITNESS.size():
		witness_state = "heard"
	elif witness_progress > 0:
		witness_state = "started"
	lines.append("Witness beat (exploratory): wolf met %s   |   witness conversation %s" % ["yes" if wolf_met else "no", witness_state])

	for u in unlock_log:
		lines.append("  %s  @%.0fs  %s / %s" % [u["id"], float(u["t"]), u["route"], u["delivery"]])
	return "\n".join(lines)


func _write_log_file() -> void:
	var f := FileAccess.open(log_path, FileAccess.WRITE)
	if f == null:
		return
	var body := _build_summary() + "\n\nEVENTS\n"
	for e in events:
		body += e + "\n"
	f.store_string(body)
	f.close()


# ---------------------------------------------------------------- UI

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)

	hint_label = Label.new()
	hint_label.position = Vector2(16, 16)
	hint_label.add_theme_font_size_override("font_size", 16)
	hint_label.text = "WASD: move   |   F: interact   |   Tab: codex   |   Esc: skip dialogue"
	canvas.add_child(hint_label)

	codex_indicator = Label.new()
	codex_indicator.position = Vector2(16, 40)
	codex_indicator.add_theme_font_size_override("font_size", 16)
	canvas.add_child(codex_indicator)

	prompt_label = Label.new()
	prompt_label.position = Vector2(16, 66)
	prompt_label.add_theme_font_size_override("font_size", 20)
	canvas.add_child(prompt_label)

	results_label = Label.new()
	results_label.position = Vector2(16, 104)
	results_label.add_theme_font_size_override("font_size", 14)
	canvas.add_child(results_label)

	dialogue_panel = PanelContainer.new()
	dialogue_label = Label.new()
	dialogue_label.custom_minimum_size = Vector2(720, 0)
	dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_label.add_theme_font_size_override("font_size", 20)
	dialogue_panel.add_child(dialogue_label)
	dialogue_panel.visible = false
	canvas.add_child(dialogue_panel)

	toast_panel = PanelContainer.new()
	toast_label = Label.new()
	toast_label.custom_minimum_size = Vector2(380, 0)
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_label.add_theme_font_size_override("font_size", 16)
	toast_panel.add_child(toast_label)
	toast_panel.visible = false
	canvas.add_child(toast_panel)

	codex_panel = PanelContainer.new()
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(680, 440)
	codex_label = Label.new()
	codex_label.custom_minimum_size = Vector2(650, 0)
	codex_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	codex_label.add_theme_font_size_override("font_size", 16)
	scroll.add_child(codex_label)
	codex_panel.add_child(scroll)
	codex_panel.visible = false
	canvas.add_child(codex_panel)


func _update_hud() -> void:
	var new_marker := "  *" if unseen_count > 0 else ""
	codex_indicator.text = "Codex [Tab]" + new_marker
	if results_revealed:
		results_label.text = _build_summary()
	else:
		results_label.text = ""


func _layout_panels() -> void:
	var vp: Vector2 = get_viewport().get_visible_rect().size
	if dialogue_panel.visible:
		dialogue_panel.reset_size()
		dialogue_panel.position = Vector2((vp.x - dialogue_panel.size.x) * 0.5, vp.y - dialogue_panel.size.y - 36.0)
	if toast_panel.visible:
		toast_panel.reset_size()
		toast_panel.position = Vector2(vp.x - toast_panel.size.x - 20.0, 20.0)
	if codex_panel.visible:
		codex_panel.reset_size()
		codex_panel.position = Vector2((vp.x - codex_panel.size.x) * 0.5, (vp.y - codex_panel.size.y) * 0.5)


# ---------------------------------------------------------------- self-test

func _run_selftest() -> void:
	# Exercises every route and the witness beat without input, so runtime
	# errors surface before a tester sees the build. Run with:
	#   godot --headless --path . res://prototypes/codex-through-play-concept/main.tscn -- --selftest
	print("SELFTEST start")

	# Regression check for the walk-away/skip unlock bug a naive tester found
	# live: leaving mid-line must NOT grant that line's entry.
	_start_dialogue("storyteller", "Storyteller", [{"text": "regression check line", "unlock": "__selftest_should_not_unlock__"}], "selftest_walkaway", Vector3.ZERO)
	_finish_current_line("walked_away")
	_end_dialogue()
	assert(not unlocked.has("__selftest_should_not_unlock__"), "walking away mid-line must not unlock its entry")
	_start_dialogue("storyteller", "Storyteller", [{"text": "regression check line 2", "unlock": "__selftest_should_not_unlock_2__"}], "selftest_skip", Vector3.ZERO)
	_finish_current_line("skipped")
	_end_dialogue()
	assert(not unlocked.has("__selftest_should_not_unlock_2__"), "skipping mid-line must not unlock its entry")
	print("SELFTEST walk-away/skip regression check passed")

	# Regression check for the resume-skips-current-line bug a tester found
	# live: walking away mid-line must leave THAT line to replay on return,
	# not jump straight to the one after it.
	player.global_position = storyteller_root.global_position + Vector3(1.0, 0.0, 2.0)
	_talk_to_storyteller()  # shows STORY_FIRST[0]
	_advance_dialogue("advanced_early")  # finishes [0], shows [1] ("Listen. This is a küi...")
	_finish_current_line("walked_away")  # leaves [1] unfinished
	_end_dialogue()
	assert(story1_progress == 1, "walking away mid-line must not advance resume progress past it")
	_talk_to_storyteller()  # must resume at [1] again, not skip to [2]
	assert(dialogue_label.text.find("Listen. This is a küi") != -1, "resuming after a walk-away must replay the same line, not skip it")
	print("SELFTEST resume-after-walk-away regression check passed")

	var guard := 0
	while dialogue_active and guard < 20:
		_advance_dialogue("advanced_early")
		guard += 1

	_set_codex_open(true)
	_set_codex_open(false)

	player.global_position = kulan_root.global_position + Vector3(3.0, 0.0, 0.0)
	_update_kulan()
	_update_toast()

	player.global_position = slipper_root.global_position + Vector3(1.0, 0.0, 0.0)
	_pick_up_slipper()
	guard = 0
	while dialogue_active and guard < 20:
		_advance_dialogue("advanced_early")
		guard += 1

	player.global_position = wolf_root.global_position + Vector3(0.0, 0.0, 6.0)
	for _step in range(80):
		_update_wolf(0.1)

	player.global_position = storyteller_root.global_position + Vector3(1.0, 0.0, 2.0)
	_talk_to_storyteller()
	guard = 0
	while dialogue_active and guard < 20:
		_advance_dialogue("advanced_early")
		guard += 1
	_talk_to_storyteller()
	_finish_current_line("skipped")
	_end_dialogue()

	_refresh_codex_text()
	print(_build_summary())
	print("SELFTEST done")
	get_tree().quit()
