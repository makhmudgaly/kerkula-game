extends Control
# PROTOTYPE - NOT FOR PRODUCTION
# Question: Can a first-time player learn togyzkumalak from play alone (one-line
#           prompt + animated sowing + a plain-language line after every move, no
#           rules lecture), and what does a plain search AI cost in GDScript?
# Date: 2026-11-08
#
# THE RULES ARE STAND-IN RULES, written from general knowledge and UNVERIFIED. They
# must be checked against a native-speaker / federation source before anything built
# from this ships.

const TogyzState = preload("res://prototypes/togyzkumalak-concept/togyz_state.gd")
const TogyzAI = preload("res://prototypes/togyzkumalak-concept/togyz_ai.gd")

const AI_DEPTHS := {1: 1, 2: 3, 3: 5}
const DIFFICULTY_NAMES := {1: "Easy", 2: "Medium", 3: "Hard"}

const PICK_PAUSE := 0.45
const STEP_DELAY := 0.20
const END_PAUSE := 0.90
const AI_THINK_PAUSE := 1.10
const EARLY_TURNS := 5
const HOLE_SIZE := 86
const BOARD_WIDTH := 838  # 9 holes of HOLE_SIZE plus 8 gaps of 8

# Background colours of a hole. Highlights replace the background outright: tinting a
# dark button multiplied to near-black and the sowing path was almost invisible.
const COLOR_BASE := Color(0.36, 0.27, 0.19)
const COLOR_EMPTY := Color(0.19, 0.15, 0.12)
const COLOR_PICK := Color(0.88, 0.68, 0.20)
const COLOR_SOW := Color(0.30, 0.58, 0.80)
const COLOR_END := Color(0.92, 0.48, 0.14)
const COLOR_RESOLVED := Color(0.26, 0.62, 0.32)
const COLOR_MY_TUZ := Color(0.12, 0.52, 0.45)
const COLOR_OPP_TUZ := Color(0.70, 0.22, 0.22)

const COLOR_YOUR_TURN := Color(0.55, 1.0, 0.55)
const COLOR_OPP_TURN := Color(1.0, 0.65, 0.45)
const COLOR_GAME_OVER_TEXT := Color(1.0, 0.85, 0.3)

const RULES_TEXT := "TOGYZKUMALAK  -  stand-in rules (UNVERIFIED, pending a native-speaker check)\n\n- Each side has 9 holes and a kazan (store). Every hole starts with 9 stones.\n- On your turn pick one of your holes (bottom row). All of its stones are sown one by one, counter-clockwise: along your row, then along the opponent's row (right to left), then back to yours. The first stone goes back into the hole you picked from. If that hole held only one stone, it goes into the next hole.\n- If your LAST stone lands in an opponent's hole and makes it EVEN, you capture all of that hole's stones into your kazan.\n- If it makes exactly THREE, that hole becomes your tuzdyq: its 3 stones go to your kazan, and from then on every stone that falls into it - yours or theirs - goes to your kazan. You may have only one tuzdyq. It cannot be the opponent's 9th hole, or the same hole number as the opponent's tuzdyq.\n- The game ends when the player to move has no stones; the other player banks the stones left on their side. More than 81 in your kazan wins.\n\nPress H to close."

var selftest := false
var selftest_failures := 0
var fast_mode := false
var log_path := "user://togyz_prototype_log.txt"
var session_start_ms := 0

var state: TogyzState
var ai := TogyzAI.new()
var difficulty := 2

var hole_buttons: Array[Button] = []
var prompt_label: Label
var message_label: Label
var footer_label: Label
var opp_kazan_label: Label
var my_kazan_label: Label
var rules_overlay: CenterContainer
var results_overlay: CenterContainer
var results_label: Label

var disp_holes := PackedInt32Array()
var disp_kazan := PackedInt32Array([0, 0])
var disp_tuz := PackedInt32Array([-1, -1])
var highlight_index := -1
var highlight_color := COLOR_BASE

var game_index := 0
var human_turn_count := 0
var turn_started_ms := 0
var game_started_ms := 0
var busy := false
var game_over := false
var result_text := ""
var invalid_notice := ""
var last_human_msg := ""
var last_ai_msg := ""

var events: Array[String] = []
var moves_log: Array[Dictionary] = []
var invalid_log: Array[Dictionary] = []
var help_log: Array[Dictionary] = []
var game_results: Array[Dictionary] = []
var help_opened_ms := 0


func _ready() -> void:
	session_start_ms = Time.get_ticks_msec()
	selftest = OS.get_cmdline_user_args().has("--selftest")
	if selftest:
		log_path = "user://togyz_prototype_selftest.txt"
		fast_mode = true
	ai.rng.seed = 777 if selftest else Time.get_ticks_usec()

	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	print("Togyzkumalak prototype log file: ", ProjectSettings.globalize_path(log_path))
	_log_event("scene start")
	_start_game()
	if selftest:
		_run_selftest()
	elif OS.get_cmdline_user_args().has("--demo"):
		_run_demo()


func _process(_delta: float) -> void:
	if results_overlay.visible:
		results_label.text = _build_summary()


func _unhandled_key_input(event: InputEvent) -> void:
	var key_event := event as InputEventKey
	if key_event == null or not key_event.pressed or key_event.echo:
		return
	match key_event.keycode:
		KEY_H:
			_toggle_rules()
		KEY_R:
			results_overlay.visible = not results_overlay.visible
		KEY_N:
			if not busy:
				_start_game()
		KEY_1:
			_set_difficulty(1)
		KEY_2:
			_set_difficulty(2)
		KEY_3:
			_set_difficulty(3)


# ---------------------------------------------------------------- UI construction

func _make_label(label_text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = label_text
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _make_row() -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	return row


func _make_hole_button() -> Button:
	var button := Button.new()
	button.custom_minimum_size = Vector2(HOLE_SIZE, HOLE_SIZE)
	button.add_theme_font_size_override("font_size", 30)
	button.focus_mode = Control.FOCUS_NONE
	# One StyleBoxFlat shared by every button state, recoloured in _refresh_board().
	var style := StyleBoxFlat.new()
	style.bg_color = COLOR_BASE
	style.set_corner_radius_all(16)
	style.set_border_width_all(2)
	style.border_color = Color(0.09, 0.06, 0.04)
	for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		button.add_theme_stylebox_override(style_name, style)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_disabled_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(color_name, Color.WHITE)
	button.set_meta("style", style)
	return button


func _make_overlay(content: Label) -> CenterContainer:
	# Opaque, auto-centred panel for the rules and the log. The default panel style is
	# translucent, which let the board show through the text.
	var overlay := CenterContainer.new()
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.07, 0.09, 1.0)
	style.set_corner_radius_all(12)
	style.set_border_width_all(2)
	style.border_color = Color(0.5, 0.5, 0.56)
	style.set_content_margin_all(24)
	panel.add_theme_stylebox_override("panel", style)
	panel.add_child(content)
	overlay.add_child(panel)
	overlay.visible = false
	return overlay


func _make_number_label(hole_number: int) -> Label:
	var label := _make_label(str(hole_number), 18)
	label.custom_minimum_size = Vector2(HOLE_SIZE, 0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.modulate = Color(0.75, 0.75, 0.8)
	return label


func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color(0.11, 0.12, 0.14)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Top-aligned, not centred: messages grow downward into free space, so the board
	# never shifts while stones are moving.
	var column := VBoxContainer.new()
	column.alignment = BoxContainer.ALIGNMENT_BEGIN
	column.add_theme_constant_override("separation", 8)
	add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var top_spacer := Control.new()
	top_spacer.custom_minimum_size = Vector2(0, 14)
	column.add_child(top_spacer)

	prompt_label = _make_label("", 26)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	prompt_label.custom_minimum_size = Vector2(0, 44)
	column.add_child(prompt_label)

	var opp_numbers := _make_row()
	var opp_row := _make_row()
	var my_row := _make_row()
	var my_numbers := _make_row()
	hole_buttons.resize(18)
	# The opponent sits opposite, so their holes read 9..1 left to right from our seat.
	for hole_num in range(8, -1, -1):
		opp_numbers.add_child(_make_number_label(hole_num + 1))
		var opp_button := _make_hole_button()
		opp_button.pressed.connect(_on_opp_hole_pressed.bind(hole_num))
		opp_row.add_child(opp_button)
		hole_buttons[9 + hole_num] = opp_button
	for hole_num in range(9):
		var my_button := _make_hole_button()
		my_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		my_button.pressed.connect(_on_my_hole_pressed.bind(hole_num))
		my_row.add_child(my_button)
		hole_buttons[hole_num] = my_button
		my_numbers.add_child(_make_number_label(hole_num + 1))

	var kazan_row := _make_row()
	kazan_row.custom_minimum_size = Vector2(BOARD_WIDTH, 0)
	kazan_row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	opp_kazan_label = _make_label("", 22)
	my_kazan_label = _make_label("", 22)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer.custom_minimum_size = Vector2(80, 0)
	kazan_row.add_child(opp_kazan_label)
	kazan_row.add_child(spacer)
	kazan_row.add_child(my_kazan_label)

	column.add_child(opp_numbers)
	column.add_child(opp_row)
	column.add_child(kazan_row)
	column.add_child(my_row)
	column.add_child(my_numbers)

	message_label = _make_label("", 20)
	message_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message_label.custom_minimum_size = Vector2(BOARD_WIDTH, 240)
	message_label.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(message_label)

	footer_label = _make_label("H: rules   |   N: new game", 16)
	footer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer_label.modulate = Color(0.7, 0.7, 0.75)
	column.add_child(footer_label)

	var rules_label := _make_label(RULES_TEXT, 18)
	rules_label.custom_minimum_size = Vector2(760, 0)
	rules_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	rules_overlay = _make_overlay(rules_label)

	results_label = _make_label("", 15)
	results_label.custom_minimum_size = Vector2(900, 0)
	results_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	results_overlay = _make_overlay(results_label)


# ---------------------------------------------------------------- game flow

func _t() -> float:
	return float(Time.get_ticks_msec() - session_start_ms) / 1000.0


func _wait(seconds: float) -> void:
	if not fast_mode:
		await get_tree().create_timer(seconds).timeout


func _start_game() -> void:
	if game_index > 0 and not game_over:
		_log_event("game %d abandoned" % game_index)
	state = TogyzState.new()
	game_index += 1
	human_turn_count = 0
	game_over = false
	busy = false
	result_text = ""
	invalid_notice = ""
	last_human_msg = ""
	last_ai_msg = ""
	disp_holes = state.holes.duplicate()
	disp_kazan = state.kazan.duplicate()
	disp_tuz = state.tuz.duplicate()
	highlight_index = -1
	game_started_ms = Time.get_ticks_msec()
	turn_started_ms = game_started_ms
	_refresh_board()
	_set_prompt()
	_update_message()
	_log_event("game %d start (opponent %s, depth %d)" % [game_index, DIFFICULTY_NAMES[difficulty], AI_DEPTHS[difficulty]])


func _set_difficulty(level: int) -> void:
	difficulty = level
	_log_event("difficulty set to %s (depth %d)" % [DIFFICULTY_NAMES[level], AI_DEPTHS[level]])


func _set_prompt() -> void:
	# Colour-coded, not just worded, after a naive tester found it hard to tell whose
	# turn it was while the AI's move was animating.
	if game_over:
		prompt_label.text = "%s     (press N for a new game)" % result_text
		prompt_label.modulate = COLOR_GAME_OVER_TEXT
	elif busy or state.to_move != 0:
		prompt_label.text = "OPPONENT'S TURN - watch the board..."
		prompt_label.modulate = COLOR_OPP_TURN
	else:
		prompt_label.text = "YOUR TURN - click one of your holes (bottom row)."
		prompt_label.modulate = COLOR_YOUR_TURN


func _update_message() -> void:
	var parts := PackedStringArray()
	if invalid_notice != "":
		parts.append("Not a valid move: " + invalid_notice)
	if last_human_msg != "":
		parts.append(last_human_msg)
	if last_ai_msg != "":
		parts.append(last_ai_msg)
	message_label.text = "\n\n".join(parts)


func _invalid(kind: String, notice: String) -> void:
	invalid_log.append({"game": game_index, "human_turn": human_turn_count + 1, "kind": kind, "t": _t()})
	invalid_notice = notice
	_update_message()
	_log_event("invalid attempt kind=%s on turn %d" % [kind, human_turn_count + 1])


func _on_opp_hole_pressed(_hole_num: int) -> void:
	if busy or game_over or state.to_move != 0:
		return
	_invalid("opponent_row", "those are the opponent's holes. Pick one from your own row, along the bottom.")


func _on_my_hole_pressed(hole_num: int) -> void:
	if busy or game_over or state.to_move != 0:
		return
	if not state.is_legal(0, hole_num):
		if state.tuz[1] == state.hole_index(0, hole_num):
			_invalid("opponent_tuzdyq", "that hole is the opponent's tuzdyq. It holds no stones and can't be played.")
		else:
			_invalid("empty_hole", "that hole is empty. Pick one of your holes that has stones in it.")
		return
	await _human_move(hole_num)


func _human_move(hole_num: int) -> void:
	human_turn_count += 1
	invalid_notice = ""
	var think_s: float = float(Time.get_ticks_msec() - turn_started_ms) / 1000.0
	prompt_label.text = "Sowing your stones counter-clockwise..."
	prompt_label.modulate = COLOR_YOUR_TURN
	await _play_move(0, hole_num)
	moves_log.append({
		"game": game_index, "turn": human_turn_count, "player": 0, "hole": hole_num + 1,
		"sown": state.last_sown, "outcome": state.last_outcome, "captured": state.last_captured,
		"think_s": think_s,
	})
	last_human_msg = _describe_move(0)
	last_ai_msg = ""
	_update_message()
	_log_event("human turn %d: hole %d, %d stones, %s, think %.1fs" % [human_turn_count, hole_num + 1, state.last_sown, state.last_outcome, think_s])
	if _check_game_over():
		return
	await _ai_turn()


func _ai_turn() -> void:
	busy = true
	prompt_label.text = "OPPONENT'S TURN - thinking..."
	prompt_label.modulate = COLOR_OPP_TURN
	await _wait(AI_THINK_PAUSE)
	var depth: int = AI_DEPTHS[difficulty]
	var hole := ai.choose_move(state, depth)
	var ai_ms := ai.last_ms
	var ai_nodes := ai.nodes
	if hole < 0:
		_check_game_over()
		return
	prompt_label.text = "OPPONENT'S TURN - sowing..."
	await _play_move(1, hole)
	moves_log.append({
		"game": game_index, "turn": human_turn_count, "player": 1, "hole": hole + 1,
		"sown": state.last_sown, "outcome": state.last_outcome, "captured": state.last_captured,
		"ai_ms": ai_ms, "ai_nodes": ai_nodes, "depth": depth,
	})
	last_ai_msg = _describe_move(1)
	_update_message()
	_log_event("opponent: hole %d, %d stones, %s, %.0f ms, %d nodes (depth %d)" % [hole + 1, state.last_sown, state.last_outcome, ai_ms, ai_nodes, depth])
	if _check_game_over():
		return
	busy = false
	turn_started_ms = Time.get_ticks_msec()
	_set_prompt()


func _check_game_over() -> bool:
	if not state.is_over():
		return false
	state.finalize()
	disp_holes = state.holes.duplicate()
	disp_kazan = state.kazan.duplicate()
	disp_tuz = state.tuz.duplicate()
	highlight_index = -1
	_refresh_board()
	game_over = true
	busy = false
	var you := state.kazan[0]
	var opp := state.kazan[1]
	var verdict := state.winner()
	if verdict == 0:
		result_text = "Game over - you win, %d to %d." % [you, opp]
	elif verdict == 1:
		result_text = "Game over - the opponent wins, %d to %d." % [opp, you]
	else:
		result_text = "Game over - a draw, %d each." % you
	game_results.append({
		"game": game_index, "depth": AI_DEPTHS[difficulty], "you": you, "opp": opp,
		"verdict": verdict, "human_turns": human_turn_count,
		"secs": float(Time.get_ticks_msec() - game_started_ms) / 1000.0,
	})
	_log_event("game %d over: you %d, opponent %d" % [game_index, you, opp])
	_set_prompt()
	return true


# ---------------------------------------------------------------- animation

func _refresh_board() -> void:
	for i in range(18):
		var button: Button = hole_buttons[i]
		var style: StyleBoxFlat = button.get_meta("style")
		var tuz_owner := -1
		if disp_tuz[0] == i:
			tuz_owner = 0
		elif disp_tuz[1] == i:
			tuz_owner = 1
		if tuz_owner >= 0:
			button.text = "TUZ"
			style.bg_color = COLOR_MY_TUZ if tuz_owner == 0 else COLOR_OPP_TUZ
		else:
			button.text = str(disp_holes[i])
			style.bg_color = COLOR_EMPTY if disp_holes[i] == 0 else COLOR_BASE
		if i == highlight_index:
			style.bg_color = highlight_color
	opp_kazan_label.text = "Opponent's kazan: %d" % disp_kazan[1]
	my_kazan_label.text = "Your kazan: %d" % disp_kazan[0]


func _play_move(player: int, hole_num: int) -> void:
	busy = true
	disp_holes = state.holes.duplicate()
	disp_kazan = state.kazan.duplicate()
	disp_tuz = state.tuz.duplicate()
	var start := state.hole_index(player, hole_num)
	state.apply_move(player, hole_num)

	# The rule returns the FIRST stone to the origin hole immediately (unless it only
	# held one stone, which moves on instead) - so the pick phase shows that result
	# directly, rather than an empty hole that then flickers back to 1. Found live:
	# showing 0-then-1 read as a bug, not a sequence.
	var trail: PackedInt32Array = state.last_trail
	var trail_tuz: PackedInt32Array = state.last_trail_to_tuz
	var step_start := 0
	if state.last_sown > 1:
		disp_holes[start] = 1
		step_start = 1
	else:
		disp_holes[start] = 0
	highlight_index = start
	highlight_color = COLOR_PICK
	_refresh_board()
	await _wait(PICK_PAUSE)

	for k in range(step_start, trail.size()):
		var target := trail[k]
		var tuz_owner := trail_tuz[k]
		if tuz_owner >= 0:
			disp_kazan[tuz_owner] += 1
		else:
			disp_holes[target] += 1
		highlight_index = target
		highlight_color = COLOR_SOW
		_refresh_board()
		await _wait(STEP_DELAY)

	# A beat on the final hole, showing its count before anything is captured, so the
	# player can see WHY the outcome follows.
	highlight_index = state.last_end_index
	highlight_color = COLOR_END
	_refresh_board()
	var resolves := state.last_outcome == "capture" or state.last_outcome == "tuzdyq"
	await _wait(END_PAUSE if resolves else END_PAUSE * 0.4)

	disp_holes = state.holes.duplicate()
	disp_kazan = state.kazan.duplicate()
	disp_tuz = state.tuz.duplicate()
	highlight_color = COLOR_RESOLVED
	_refresh_board()


func _describe_move(player: int) -> String:
	var who := "You" if player == 0 else "The opponent"
	var whose := "your" if player == 0 else "the opponent's"
	var other_whose := "the opponent's" if player == 0 else "your"
	var stone_word := "stone" if state.last_sown == 1 else "stones"
	var end_index := state.last_end_index
	var end_number := end_index % 9 + 1
	var text := "%s took %d %s from %s hole %d and sowed them counter-clockwise." % [who, state.last_sown, stone_word, whose, state.last_hole_num + 1]
	match state.last_outcome:
		"tuz_drop":
			text += " The last stone fell into a tuzdyq, so it went straight to that tuzdyq owner's kazan."
		"none_own_side":
			text += " The last stone landed on %s own side, so nothing is captured. Only landing on the other player's side can capture." % whose
		"none_odd":
			text += " The last stone landed in %s hole %d, making it %d - an odd number - so nothing is captured." % [other_whose, end_number, state.last_end_count]
			if state.last_end_count == 3:
				text += " It made exactly 3, but a tuzdyq isn't allowed in this hole (one per player, never the 9th hole, never the same number as the other player's tuzdyq)."
		"capture":
			text += " The last stone landed in %s hole %d, making it %d - an even number - so %s captured all %d stones into %s kazan." % [other_whose, end_number, state.last_end_count, who.to_lower() if player == 1 else "you", state.last_captured, whose]
		"tuzdyq":
			text += " The last stone landed in %s hole %d and made it exactly 3, so that hole becomes %s tuzdyq. Its 3 stones go to %s kazan, and from now on every stone that falls into it - from either side - goes to %s kazan." % [other_whose, end_number, whose, whose, whose]
	for tuz_owner in range(2):
		if state.last_tuz_gain[tuz_owner] > 0:
			var gain_whose := "your" if tuz_owner == 0 else "the opponent's"
			text += " %d stone(s) fell into %s tuzdyq on the way and went to %s kazan." % [state.last_tuz_gain[tuz_owner], gain_whose, gain_whose]
	return text


# ---------------------------------------------------------------- rules panel

func _toggle_rules() -> void:
	rules_overlay.visible = not rules_overlay.visible
	var now_ms: int = Time.get_ticks_msec()
	if rules_overlay.visible:
		help_opened_ms = now_ms
		_log_event("rules panel opened (human turn %d)" % (human_turn_count + 1))
	else:
		var secs: float = float(now_ms - help_opened_ms) / 1000.0
		help_log.append({"game": game_index, "human_turn": human_turn_count + 1, "secs": secs})
		_log_event("rules panel closed after %.0fs" % secs)


# ---------------------------------------------------------------- logging

func _log_event(event_text: String) -> void:
	events.append("%.1fs  %s" % [_t(), event_text])
	_write_log_file()


func _avg(values: Array[float]) -> float:
	if values.is_empty():
		return 0.0
	var total := 0.0
	for v in values:
		total += v
	return total / float(values.size())


func _summarize_game(g: int) -> String:
	var lines := PackedStringArray()
	var finished: Dictionary = {}
	for r in game_results:
		if int(r["game"]) == g:
			finished = r
	if finished.is_empty():
		lines.append("Game %d: in progress / abandoned" % g)
	else:
		var verdict_text := "WIN" if int(finished["verdict"]) == 0 else ("LOSS" if int(finished["verdict"]) == 1 else "DRAW")
		lines.append("Game %d [opponent depth %d]: you %d - %d opponent (%s)   %d human turns, %.1f min" % [g, int(finished["depth"]), int(finished["you"]), int(finished["opp"]), verdict_text, int(finished["human_turns"]), float(finished["secs"]) / 60.0])

	var early_think: Array[float] = []
	var late_think: Array[float] = []
	var ai_ms: Array[float] = []
	var ai_nodes: Array[float] = []
	var ai_max := 0.0
	for m in moves_log:
		if int(m["game"]) != g:
			continue
		if int(m["player"]) == 0:
			if int(m["turn"]) <= EARLY_TURNS:
				early_think.append(float(m["think_s"]))
			else:
				late_think.append(float(m["think_s"]))
		else:
			ai_ms.append(float(m["ai_ms"]))
			ai_nodes.append(float(m["ai_nodes"]))
			ai_max = maxf(ai_max, float(m["ai_ms"]))

	var inv_early := 0
	var inv_late := 0
	var kinds := {}
	for inv in invalid_log:
		if int(inv["game"]) != g:
			continue
		if int(inv["human_turn"]) <= EARLY_TURNS:
			inv_early += 1
		else:
			inv_late += 1
		var kind := String(inv["kind"])
		kinds[kind] = int(kinds.get(kind, 0)) + 1
	var kind_parts := PackedStringArray()
	for k in kinds.keys():
		kind_parts.append("%s %d" % [k, int(kinds[k])])
	lines.append("   invalid attempts: %d in the first %d turns, %d after   (%s)" % [inv_early, EARLY_TURNS, inv_late, ", ".join(kind_parts) if kind_parts.size() > 0 else "none"])

	var help_count := 0
	var help_secs := 0.0
	var first_help_turn := -1
	for h in help_log:
		if int(h["game"]) != g:
			continue
		help_count += 1
		help_secs += float(h["secs"])
		if first_help_turn < 0:
			first_help_turn = int(h["human_turn"])
	lines.append("   rules panel: opened %d times, %.0fs open%s" % [help_count, help_secs, ("   (first on turn %d)" % first_help_turn) if first_help_turn > 0 else ""])
	lines.append("   decision time: first %d turns avg %.1fs, later turns avg %.1fs" % [EARLY_TURNS, _avg(early_think), _avg(late_think)])
	lines.append("   outcomes you caused: %d captures, %d tuzdyq made" % [_count_player_outcomes(g, 0, "capture"), _count_player_outcomes(g, 0, "tuzdyq")])
	lines.append("   AI: avg %.0f ms/move (max %.0f), avg %.0f nodes" % [_avg(ai_ms), ai_max, _avg(ai_nodes)])
	return "\n".join(lines)


func _count_player_outcomes(g: int, player: int, outcome: String) -> int:
	var count := 0
	for m in moves_log:
		if int(m["game"]) == g and int(m["player"]) == player and String(m["outcome"]) == outcome:
			count += 1
	return count


func _build_summary() -> String:
	var lines := PackedStringArray()
	lines.append("TOGYZKUMALAK BEHAVIOUR LOG   (session %.0fs)   rules: STAND-IN, UNVERIFIED" % _t())
	lines.append("Games started: %d   finished: %d   (press R to close this panel)" % [game_index, game_results.size()])
	for g in range(1, game_index + 1):
		lines.append(_summarize_game(g))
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


# ---------------------------------------------------------------- demo (for screenshots)

func _run_demo() -> void:
	# Drives a few states so the UI can be rendered to PNG frames with --write-movie:
	#   godot --path . res://prototypes/togyzkumalak-concept/main.tscn \
	#     --write-movie <dir>/demo.png --fixed-fps 10 --resolution 1152x648 -- --demo
	await get_tree().create_timer(0.5).timeout
	await _on_my_hole_pressed(8)
	await get_tree().create_timer(0.6).timeout
	_toggle_rules()
	await get_tree().create_timer(0.6).timeout
	_toggle_rules()
	results_overlay.visible = true
	await get_tree().create_timer(0.6).timeout
	results_overlay.visible = false

	# Visual-only: show both players' tuzdyq cells, then a game-over screen. These
	# poke the state directly, so the stone totals are not meaningful here.
	state.tuz[0] = 12
	state.holes[12] = 0
	state.tuz[1] = 3
	state.holes[3] = 0
	disp_holes = state.holes.duplicate()
	disp_kazan = state.kazan.duplicate()
	disp_tuz = state.tuz.duplicate()
	highlight_index = -1
	_refresh_board()
	await get_tree().create_timer(0.5).timeout
	for i in range(9):
		state.holes[i] = 0
	state.kazan[0] = 71
	state.kazan[1] = 52
	_check_game_over()
	await get_tree().create_timer(0.5).timeout
	get_tree().quit()


# ---------------------------------------------------------------- self-test

func _check(condition: bool, message: String) -> void:
	if not condition:
		selftest_failures += 1
		print("FAIL: ", message)


func _blank_state() -> TogyzState:
	var s: TogyzState = TogyzState.new()
	s.holes.fill(0)
	return s


func _run_selftest() -> void:
	# Plays the engine and the UI flow without any input. Run with:
	#   godot --headless --path . res://prototypes/togyzkumalak-concept/main.tscn -- --selftest
	print("SELFTEST start")
	_selftest_engine()
	_selftest_random_playouts()
	_selftest_ai()
	await _selftest_ui()
	print("SELFTEST done - %d failure(s)" % selftest_failures)
	get_tree().quit(1 if selftest_failures > 0 else 0)


func _selftest_engine() -> void:
	# Hand-worked opening: player 0 plays hole 9 (9 stones). Sowing starts in the
	# origin hole and runs to the opponent's hole 8, which becomes 10 (even): captured.
	var s: TogyzState = TogyzState.new()
	_check(s.total_stones() == 162, "initial position holds 162 stones")
	_check(s.apply_move(0, 8), "opening move is legal")
	_check(s.holes[8] == 1, "opening: origin hole gets the first stone back")
	for i in range(9, 16):
		_check(s.holes[i] == 10, "opening: opponent hole index %d is 10" % i)
	_check(s.holes[16] == 0 and s.kazan[0] == 10, "opening: the 10 in opponent hole 8 is captured")
	_check(s.holes[17] == 9, "opening: opponent hole 9 untouched")
	_check(s.last_outcome == "capture" and s.last_captured == 10, "opening reports a capture of 10")
	_check(s.total_stones() == 162, "opening conserves stones")
	_check(s.to_move == 1, "turn passes after a move")

	# A single stone moves to the next hole, not back into its own.
	var one := _blank_state()
	one.holes[2] = 1
	one.apply_move(0, 2)
	_check(one.holes[2] == 0 and one.holes[3] == 1, "single stone moves on to the next hole")
	_check(one.last_outcome == "none_own_side", "ending on your own side captures nothing")

	# Even capture on a short sow.
	var cap := _blank_state()
	cap.holes[8] = 2
	cap.holes[9] = 1
	cap.apply_move(0, 8)
	_check(cap.holes[8] == 1 and cap.holes[9] == 0 and cap.kazan[0] == 2, "two-stone sow ending on 2 captures it")

	# Odd result captures nothing.
	var odd := _blank_state()
	odd.holes[8] = 2
	odd.holes[9] = 0
	odd.apply_move(0, 8)
	_check(odd.holes[9] == 1 and odd.kazan[0] == 0 and odd.last_outcome == "none_odd", "odd result captures nothing")

	# Tuzdyq creation, then stones falling into it from either player's sowing.
	var t := _blank_state()
	t.holes[8] = 2
	t.holes[9] = 2
	t.apply_move(0, 8)
	_check(t.last_outcome == "tuzdyq" and t.tuz[0] == 9, "making exactly 3 creates a tuzdyq")
	_check(t.holes[9] == 0 and t.kazan[0] == 3, "the 3 stones go to the creator's kazan")
	t.to_move = 0
	t.holes[7] = 3
	t.apply_move(0, 7)
	_check(t.last_outcome == "tuz_drop" and t.kazan[0] == 4, "a stone landing in your own tuzdyq goes to your kazan")
	var from_other := _blank_state()
	from_other.tuz[0] = 9
	from_other.holes[16] = 12
	from_other.to_move = 1
	from_other.apply_move(1, 7)
	_check(from_other.kazan[0] == 1 and from_other.last_tuz_gain[0] == 1, "the opponent's sowing into your tuzdyq credits your kazan")

	# Tuzdyq restrictions.
	var ninth := _blank_state()
	ninth.holes[8] = 10
	ninth.holes[17] = 2
	ninth.apply_move(0, 8)
	_check(ninth.last_outcome == "none_odd" and ninth.tuz[0] == -1, "no tuzdyq in the opponent's 9th hole")
	var second := _blank_state()
	second.tuz[0] = 10
	second.holes[8] = 2
	second.holes[9] = 2
	second.apply_move(0, 8)
	_check(second.last_outcome == "none_odd" and second.tuz[0] == 10, "only one tuzdyq per player")
	var mirror := _blank_state()
	mirror.tuz[1] = 0
	mirror.holes[8] = 2
	mirror.holes[9] = 2
	mirror.apply_move(0, 8)
	_check(mirror.last_outcome == "none_odd" and mirror.tuz[0] == -1, "no tuzdyq on the same hole number as the opponent's")

	# End of game: the stuck player's opponent banks the stones on their own side.
	var fin := _blank_state()
	fin.holes[9] = 5
	fin.holes[10] = 4
	fin.kazan[0] = 100
	fin.kazan[1] = 53
	fin.to_move = 0
	_check(fin.is_over(), "no stones for the player to move ends the game")
	_check(fin.final_kazan(1) == 62 and fin.winner() == 0, "end banking: 53 + 9 = 62, and 100 beats 81")
	fin.finalize()
	_check(fin.kazan[1] == 62 and fin.total_stones() == 162, "finalize banks the remaining stones")


func _selftest_random_playouts() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	var captures := 0
	var tuz_made := 0
	var tuz_drops := 0
	var total_moves := 0
	var longest := 0
	var wins := [0, 0, 0]
	for g in range(300):
		var s: TogyzState = TogyzState.new()
		var moves := 0
		while not s.is_over() and moves < 3000:
			var legal := s.legal_moves(s.to_move)
			var pick: int = legal[rng.randi() % legal.size()]
			var player := s.to_move
			var origin_index := s.hole_index(player, pick)
			var sown_count: int = s.holes[origin_index]
			if not s.apply_move(player, pick):
				_check(false, "random playout %d produced an illegal move" % g)
				break
			# Origin-hole rule, checked after every single move, not just the hand-worked
			# opening: the first sown stone returns to the hole it was taken from, UNLESS
			# that hole held exactly one stone, in which case it goes to the next hole.
			if sown_count == 1:
				_check(s.holes[origin_index] == 0, "playout %d: a 1-stone sow must leave the origin at 0" % g)
			elif sown_count <= TogyzState.TOTAL_HOLES:
				_check(s.holes[origin_index] >= 1, "playout %d: sowing %d stones must return at least 1 to the origin hole" % [g, sown_count])
			match s.last_outcome:
				"capture":
					captures += 1
				"tuzdyq":
					tuz_made += 1
				"tuz_drop":
					tuz_drops += 1
			if s.total_stones() != 162:
				_check(false, "random playout %d lost or gained stones" % g)
				break
			if s.tuz[0] != -1:
				_check(s.tuz[0] >= 9 and s.tuz[0] % 9 != 8, "player 0's tuzdyq sits on the opponent's side, never the 9th hole")
			if s.tuz[1] != -1:
				_check(s.tuz[1] < 9 and s.tuz[1] % 9 != 8, "player 1's tuzdyq sits on the opponent's side, never the 9th hole")
			if s.tuz[0] != -1 and s.tuz[1] != -1:
				_check(s.tuz[0] % 9 != s.tuz[1] % 9, "the two tuzdyqs never share a hole number")
			moves += 1
		_check(s.is_over(), "random playout %d terminated within 3000 moves" % g)
		s.finalize()
		_check(s.total_stones() == 162 and s.kazan[0] + s.kazan[1] == 162, "random playout %d banks all 162 stones" % g)
		var verdict := s.winner()
		wins[verdict + 1 if verdict >= 0 else 0] += 1
		total_moves += moves
		longest = maxi(longest, moves)
	print("SELFTEST random playouts: 300 games, avg %.0f moves (longest %d); captures %d, tuzdyq made %d, tuz drops %d; wins p0 %d / p1 %d / draw %d" % [float(total_moves) / 300.0, longest, captures, tuz_made, tuz_drops, wins[1], wins[2], wins[0]])
	_check(captures > 0 and tuz_made > 0 and tuz_drops > 0, "random playouts exercised captures, tuzdyq creation and tuzdyq drops")


func _selftest_ai() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var mid: TogyzState = TogyzState.new()
	var guard := 0
	while guard < 24 and not mid.is_over():
		var legal := mid.legal_moves(mid.to_move)
		mid.apply_move(mid.to_move, legal[rng.randi() % legal.size()])
		guard += 1
	var fresh: TogyzState = TogyzState.new()
	for depth in [1, 3, 5]:
		for label in ["opening", "midgame"]:
			var test_state: TogyzState = fresh if label == "opening" else mid
			var pick := ai.choose_move(test_state, depth)
			_check(test_state.is_legal(test_state.to_move, pick), "AI depth %d picked a legal move in the %s" % [depth, label])
			print("SELFTEST AI depth %d %s: %.1f ms, %d nodes" % [depth, label, ai.last_ms, ai.nodes])

	# Sanity: a depth-3 AI should beat a random mover most of the time.
	var ai_wins := 0
	var games := 10
	for g in range(games):
		var s: TogyzState = TogyzState.new()
		var moves := 0
		while not s.is_over() and moves < 3000:
			var hole := -1
			if s.to_move == 1:
				hole = ai.choose_move(s, 3)
			else:
				var legal := s.legal_moves(0)
				hole = legal[rng.randi() % legal.size()]
			s.apply_move(s.to_move, hole)
			moves += 1
		s.finalize()
		if s.winner() == 1:
			ai_wins += 1
	print("SELFTEST depth-3 AI beat a random mover in %d of %d games" % [ai_wins, games])
	_check(ai_wins >= 8, "a depth-3 AI beats a random mover in at least 8 of 10 games")


func _selftest_ui() -> void:
	_start_game()
	var before := invalid_log.size()
	_on_opp_hole_pressed(0)
	_check(invalid_log.size() == before + 1 and String(invalid_log[-1]["kind"]) == "opponent_row", "clicking the opponent's row logs an invalid attempt")
	state.holes[0] = 0
	_on_my_hole_pressed(0)
	_check(invalid_log.size() == before + 2 and String(invalid_log[-1]["kind"]) == "empty_hole", "clicking an empty hole logs an invalid attempt")
	state.holes[0] = 9

	for level in [1, 2]:
		difficulty = level
		_start_game()
		var guard := 0
		while not game_over and guard < 800:
			var legal := state.legal_moves(0)
			if legal.is_empty():
				break
			await _on_my_hole_pressed(legal[0])
			_check(disp_holes == state.holes, "displayed board matches the engine after a full turn")
			_check(state.total_stones() == 162, "UI game conserves stones")
			guard += 1
		_check(game_over, "UI game at level %d reached game over" % level)
		_check(state.kazan[0] + state.kazan[1] == 162, "UI game banked all stones")
		_check(result_text != "", "UI game produced a result line")
	_toggle_rules()
	_toggle_rules()
	_check(help_log.size() == 1, "opening and closing the rules panel is logged")
	print(_build_summary())
	_write_log_file()
