extends RefCounted
# PROTOTYPE - NOT FOR PRODUCTION
# Question: Can a first-time player learn togyzkumalak from play alone, and what
#           does a plain search AI cost in GDScript?
# Date: 2026-11-08
#
# Deliberately the plainest thing that could work: depth-limited negamax with
# alpha-beta, scoring only kazan difference plus a flat bonus per tuzdyq. No opening
# book, no move ordering, no transposition table. The point is to measure what the
# naive version costs in the shipping language, not to build a strong player.

const INF := 1000000

var nodes := 0
var last_ms := 0.0
var rng := RandomNumberGenerator.new()


func choose_move(state, depth: int) -> int:
	nodes = 0
	var start_us := Time.get_ticks_usec()
	var player: int = state.to_move
	var best_score := -INF
	var best_holes := PackedInt32Array()
	for hole in state.legal_moves(player):
		var child = state.copy()
		child.apply_move(player, hole)
		var score := -_search(child, depth - 1, -INF, INF)
		if score > best_score:
			best_score = score
			best_holes = PackedInt32Array([hole])
		elif score == best_score:
			best_holes.append(hole)
	last_ms = float(Time.get_ticks_usec() - start_us) / 1000.0
	if best_holes.is_empty():
		return -1
	return best_holes[rng.randi() % best_holes.size()]


func _search(state, depth: int, alpha: int, beta: int) -> int:
	nodes += 1
	if depth <= 0 or state.is_over():
		return state.evaluate(state.to_move)
	var player: int = state.to_move
	var best := -INF
	var local_alpha := alpha
	for hole in range(9):
		if not state.is_legal(player, hole):
			continue
		var child = state.copy()
		child.apply_move(player, hole)
		var score := -_search(child, depth - 1, -beta, -local_alpha)
		if score > best:
			best = score
		if best > local_alpha:
			local_alpha = best
		if local_alpha >= beta:
			break
	return best
