extends RefCounted
# PROTOTYPE - NOT FOR PRODUCTION
# Question: Can a first-time player learn togyzkumalak from play alone, and what
#           does a plain search AI cost in GDScript?
# Date: 2026-11-08
#
# Pure game logic, no nodes and no UI. THE RULES BELOW ARE STAND-IN RULES, written
# from general knowledge and UNVERIFIED. They must be checked against a native-
# speaker / federation source before anything built from this ships.
#
# Board model: a ring of 18 holes. Index 0..8 are player 0's holes 1..9, index 9..17
# are player 1's holes 1..9. Sowing runs index + 1 (mod 18), which is counter-clockwise
# when each player's holes are numbered left to right from their own seat.

const HOLES_PER_SIDE := 9
const TOTAL_HOLES := 18
const STONES_PER_HOLE := 9
const TOTAL_STONES := 162
const WIN_THRESHOLD := 81
const TUZ_VALUE := 6

var holes := PackedInt32Array()
var kazan := PackedInt32Array()
var tuz := PackedInt32Array()  # tuz[p] = ring index of the tuzdyq player p owns (on the other side), or -1
var to_move := 0
var record_trail := true

# Report on the most recent apply_move(), read by the UI to animate and explain it.
var last_player := 0
var last_hole_num := 0
var last_sown := 0
var last_end_index := -1
var last_end_count := 0
var last_outcome := ""  # none_own_side | none_odd | capture | tuzdyq | tuz_drop
var last_captured := 0
var last_trail := PackedInt32Array()
var last_trail_to_tuz := PackedInt32Array()  # parallel to last_trail: -1 normal, else the owner whose kazan got the stone
var last_tuz_gain := PackedInt32Array([0, 0])


func _init(skip_reset: bool = false) -> void:
	if not skip_reset:
		reset()


func reset() -> void:
	holes = PackedInt32Array()
	holes.resize(TOTAL_HOLES)
	for i in range(TOTAL_HOLES):
		holes[i] = STONES_PER_HOLE
	kazan = PackedInt32Array([0, 0])
	tuz = PackedInt32Array([-1, -1])
	to_move = 0


func copy() -> RefCounted:
	var s = get_script().new(true)
	s.holes = holes.duplicate()
	s.kazan = kazan.duplicate()
	s.tuz = tuz.duplicate()
	s.to_move = to_move
	s.record_trail = false
	return s


func side_of(index: int) -> int:
	return 0 if index < HOLES_PER_SIDE else 1


func hole_index(player: int, hole_num: int) -> int:
	return player * HOLES_PER_SIDE + hole_num


func is_legal(player: int, hole_num: int) -> bool:
	if hole_num < 0 or hole_num >= HOLES_PER_SIDE:
		return false
	return holes[player * HOLES_PER_SIDE + hole_num] > 0


func has_move(player: int) -> bool:
	var base := player * HOLES_PER_SIDE
	for h in range(HOLES_PER_SIDE):
		if holes[base + h] > 0:
			return true
	return false


func legal_moves(player: int) -> PackedInt32Array:
	var result := PackedInt32Array()
	var base := player * HOLES_PER_SIDE
	for h in range(HOLES_PER_SIDE):
		if holes[base + h] > 0:
			result.append(h)
	return result


func side_stones(player: int) -> int:
	var total := 0
	var base := player * HOLES_PER_SIDE
	for h in range(HOLES_PER_SIDE):
		total += holes[base + h]
	return total


func total_stones() -> int:
	var total := kazan[0] + kazan[1]
	for i in range(TOTAL_HOLES):
		total += holes[i]
	return total


func tuz_owner_of(index: int) -> int:
	if tuz[0] == index:
		return 0
	if tuz[1] == index:
		return 1
	return -1


func _drop(index: int) -> void:
	var owner_player := tuz_owner_of(index)
	if owner_player >= 0:
		kazan[owner_player] += 1
		last_tuz_gain[owner_player] += 1
	else:
		holes[index] += 1
	if record_trail:
		last_trail.append(index)
		last_trail_to_tuz.append(owner_player)


func _can_make_tuz(player: int, index: int) -> bool:
	if tuz[player] != -1:
		return false
	var hole_number := index % HOLES_PER_SIDE
	if hole_number == HOLES_PER_SIDE - 1:
		return false
	var other := 1 - player
	if tuz[other] != -1 and (tuz[other] % HOLES_PER_SIDE) == hole_number:
		return false
	return true


func apply_move(player: int, hole_num: int) -> bool:
	if not is_legal(player, hole_num):
		return false
	var start := hole_index(player, hole_num)
	var n := holes[start]
	holes[start] = 0
	last_player = player
	last_hole_num = hole_num
	last_sown = n
	last_trail = PackedInt32Array()
	last_trail_to_tuz = PackedInt32Array()
	last_tuz_gain = PackedInt32Array([0, 0])
	last_captured = 0
	last_end_count = 0
	last_outcome = "none_own_side"

	var index := start
	if n == 1:
		index = (start + 1) % TOTAL_HOLES
		_drop(index)
	else:
		_drop(index)
		for _i in range(n - 1):
			index = (index + 1) % TOTAL_HOLES
			_drop(index)
	last_end_index = index

	if tuz_owner_of(index) >= 0:
		last_outcome = "tuz_drop"
	elif side_of(index) != player:
		var count := holes[index]
		last_end_count = count
		if count % 2 == 0:
			kazan[player] += count
			holes[index] = 0
			last_captured = count
			last_outcome = "capture"
		elif count == 3 and _can_make_tuz(player, index):
			tuz[player] = index
			kazan[player] += 3
			holes[index] = 0
			last_captured = 3
			last_outcome = "tuzdyq"
		else:
			last_outcome = "none_odd"

	to_move = 1 - player
	return true


func is_over() -> bool:
	return not has_move(to_move)


# Kazan total as if the game ended now: when the player to move is stuck, the other
# player banks the stones left on their own side. Does not mutate.
func final_kazan(player: int) -> int:
	var total := kazan[player]
	if is_over() and to_move != player:
		total += side_stones(player)
	return total


func finalize() -> void:
	if not is_over():
		return
	var other := 1 - to_move
	kazan[other] += side_stones(other)
	for h in range(HOLES_PER_SIDE):
		holes[other * HOLES_PER_SIDE + h] = 0


# 0 or 1 for a winner, -1 for a draw. Meaningful once the game is over.
func winner() -> int:
	var a := final_kazan(0)
	var b := final_kazan(1)
	if a > WIN_THRESHOLD:
		return 0
	if b > WIN_THRESHOLD:
		return 1
	return -1


func evaluate(player: int) -> int:
	if is_over():
		var mine := final_kazan(player)
		var theirs := final_kazan(1 - player)
		if mine > WIN_THRESHOLD:
			return 10000 + (mine - theirs)
		if theirs > WIN_THRESHOLD:
			return -10000 + (mine - theirs)
		return 0
	var score := kazan[player] - kazan[1 - player]
	if tuz[player] != -1:
		score += TUZ_VALUE
	if tuz[1 - player] != -1:
		score -= TUZ_VALUE
	return score
