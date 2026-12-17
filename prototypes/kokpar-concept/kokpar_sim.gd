# PROTOTYPE - NOT FOR PRODUCTION
# Question: Can a hand-rolled steering AI on the weighty mounted-movement model produce a believable kokpar team contest?
# Date: 2026-11-10
#
# Pure simulation (no nodes). Riders use the SAME horse model as mounted-movement-concept
# (constants copied verbatim). Every rider - AI or human - is driven only by a command:
# a desired direction + a strength 0..1, exactly like the validated player controller.
#
# RULES BELOW ARE STAND-IN RULES, WRITTEN FROM GENERAL KNOWLEDGE - UNVERIFIED.
extends RefCounted

const HALF_LEN := 60.0
const HALF_WID := 30.0
const GOAL_X := 54.0
const GOAL_R := 5.0
const TEAM_SIZE := 4   # matches the official WKA rules (4 on field per side); pitch/goal
                        # dimensions below are still a scaled-down stand-in, see README
const RIDER_RADIUS := 0.7
const MATCH_TIME := 180.0

# --- horse model, verbatim from mounted-movement-concept/player_controller.gd
const HORSE_MAX_SPEED := 14.0
const HORSE_ACCEL := 6.0
const HORSE_DECEL := 3.0
const HORSE_TURN_RATE_MAX := 4.0
const HORSE_TURN_RATE_MIN := 1.0
const HORSE_BRAKE_DECEL := 10.0
const BRAKE_ANGLE_THRESHOLD := 100.0
const BRAKING_SPEED_FLOOR := 0.1

# --- stand-in kokpar rules
const CARRY_SPEED_MULT := 0.8
const PICKUP_RANGE := 1.6
const PULL_RANGE := 2.2
# (tunable, see vars)
const DEFAULT_PULL_RATE := 1.0
# (tunable, see vars)
const DEFAULT_ESCORT_RESIST := 0.6
# (tunable, see vars)
const DEFAULT_BASE_RESIST := 0.3
const ESCORT_RADIUS := 4.5
const PULL_THRESHOLD := 1.0
# (tunable, see vars)
const DEFAULT_PULL_IMMUNITY := 1.0
const COLLISION_DRAG_PER_SEC := 1.0   # fraction of speed lost per second of contact


class Rider:
	var team: int = 0
	var idx: int = 0
	var pos: Vector2 = Vector2.ZERO
	var heading: float = 0.0
	var speed: float = 0.0
	var cmd_dir: Vector2 = Vector2.ZERO
	var cmd_strength: float = 0.0
	var pulling: bool = false
	var bracing: bool = false
	var human: bool = false
	var role: String = ""
	var slow_t: float = 0.0
	var stuck_flagged: bool = false
	# Both default to the AI's flat contribution and are untouched by AI riders - only
	# main.gd's skill-check meter ever changes these, and only for the human rider, so
	# the headless soak and self-test (no human present) are completely unaffected.
	var pull_weight: float = 1.0
	var brace_bonus: float = 0.0

	func forward() -> Vector2:
		return Vector2.from_angle(heading)


var pull_rate: float = DEFAULT_PULL_RATE
var escort_resist: float = DEFAULT_ESCORT_RESIST
var base_resist: float = DEFAULT_BASE_RESIST
var immunity: float = DEFAULT_PULL_IMMUNITY
var riders: Array = []
var carcass_pos: Vector2 = Vector2.ZERO
var carrier: Rider = null
var pull_progress: float = 0.0
var immune_t: float = 0.0
var score: Array = [0, 0]
var time: float = 0.0
var rng := RandomNumberGenerator.new()
var events: Array = []   # short strings, drained by the UI

# metrics
var m: Dictionary = {}
var _last_poss_team: int = -1
var _loose_cur: float = 0.0
var _poss_cur: float = 0.0
var _pile_cur: float = 0.0
var _last_carrier: Rider = null


func _init(seed_value: int = 1) -> void:
	rng.seed = seed_value
	_reset_metrics()
	_make_riders()
	reset_positions()


func _reset_metrics() -> void:
	m = {
		"goals": [0, 0], "pickups": 0, "pulls": 0, "poss_changes": 0,
		"loose_longest": 0.0, "poss_longest": 0.0, "pile_longest": 0.0,
		"stuck_events": 0, "wall_hits": 0, "carry_time": [0.0, 0.0], "loose_time": 0.0,
		"puller_ticks": 0, "puller_contact_ticks": 0, "carry_speed_sum": 0.0, "carry_ticks": 0, "carry_best_x": 0.0,
	}


func _make_riders() -> void:
	riders.clear()
	for t in range(2):
		for i in range(TEAM_SIZE):
			var r := Rider.new()
			r.team = t
			r.idx = i
			riders.append(r)


func reset_positions() -> void:
	carcass_pos = Vector2.ZERO
	carrier = null
	pull_progress = 0.0
	immune_t = 0.0
	_loose_cur = 0.0
	for r in riders:
		var rr: Rider = r
		var side: float = -1.0 if rr.team == 0 else 1.0
		var lane: float = (float(rr.idx) - float(TEAM_SIZE - 1) / 2.0) * 10.0
		rr.pos = Vector2(side * 10.0 + rng.randf_range(-1.0, 1.0), lane + rng.randf_range(-1.0, 1.0))
		rr.heading = 0.0 if rr.team == 0 else PI
		rr.speed = 0.0
		rr.cmd_dir = Vector2.ZERO
		rr.cmd_strength = 0.0
		rr.pulling = false
		rr.bracing = false
		rr.pull_weight = 1.0
		rr.brace_bonus = 0.0
		rr.slow_t = 0.0
		rr.stuck_flagged = false


func goal_pos(attacking_team: int) -> Vector2:
	# Team 0 attacks +x, team 1 attacks -x.
	return Vector2(GOAL_X if attacking_team == 0 else -GOAL_X, 0.0)


func own_goal_pos(team: int) -> Vector2:
	return goal_pos(1 - team)


func step(dt: float) -> void:
	time += dt
	for r in riders:
		_move_rider(r, dt)
	_resolve_collisions(dt)
	_update_carcass_and_pickup()
	_update_pull(dt)
	_check_goal()
	_update_metrics(dt)


func is_over() -> bool:
	return time >= MATCH_TIME


# ------------------------------------------------------------------ movement

func _move_rider(r: Rider, dt: float) -> void:
	var max_speed: float = HORSE_MAX_SPEED
	if carrier == r:
		max_speed = HORSE_MAX_SPEED * CARRY_SPEED_MULT
	var dir: Vector2 = r.cmd_dir
	var input_strength: float = 0.0
	if dir.length() > 0.0001:
		input_strength = clampf(r.cmd_strength, 0.0, 1.0)
		dir = dir.normalized()
	var fwd: Vector2 = r.forward()

	var is_braking: bool = false
	if input_strength > 0.05 and r.speed > BRAKING_SPEED_FLOOR:
		var angle_to_input: float = absf(fwd.angle_to(dir))
		if angle_to_input > deg_to_rad(BRAKE_ANGLE_THRESHOLD):
			is_braking = true

	var target_speed: float = 0.0
	if not is_braking:
		target_speed = input_strength * max_speed
	var rate: float = HORSE_DECEL
	if is_braking:
		rate = HORSE_BRAKE_DECEL
	elif target_speed > r.speed:
		rate = HORSE_ACCEL
	r.speed = move_toward(r.speed, target_speed, rate * dt)

	var speed_fraction: float = clampf(r.speed / HORSE_MAX_SPEED, 0.0, 1.0)
	var turn_rate: float = lerpf(HORSE_TURN_RATE_MAX, HORSE_TURN_RATE_MIN, speed_fraction)
	if input_strength > 0.05 and not is_braking:
		var signed_delta: float = fwd.angle_to(dir)
		var max_step: float = turn_rate * dt
		r.heading += clampf(signed_delta, -max_step, max_step)

	r.pos += r.forward() * r.speed * dt

	# walls
	var hit: bool = false
	var lim_x: float = HALF_LEN - RIDER_RADIUS
	var lim_y: float = HALF_WID - RIDER_RADIUS
	if r.pos.x > lim_x:
		r.pos.x = lim_x
		hit = true
	elif r.pos.x < -lim_x:
		r.pos.x = -lim_x
		hit = true
	if r.pos.y > lim_y:
		r.pos.y = lim_y
		hit = true
	elif r.pos.y < -lim_y:
		r.pos.y = -lim_y
		hit = true
	if hit:
		r.speed *= 0.6
		m["wall_hits"] += 1


func _resolve_collisions(dt: float) -> void:
	var n: int = riders.size()
	for i in range(n):
		for j in range(i + 1, n):
			var a: Rider = riders[i]
			var b: Rider = riders[j]
			var d: Vector2 = a.pos - b.pos
			var l: float = d.length()
			var min_d: float = RIDER_RADIUS * 2.0
			if l < min_d:
				var push: Vector2
				if l < 0.001:
					push = Vector2(1.0, 0.0)
				else:
					push = d / l
				var overlap: float = min_d - l
				a.pos += push * overlap * 0.5
				b.pos -= push * overlap * 0.5
				a.speed *= 1.0 - COLLISION_DRAG_PER_SEC * dt
				b.speed *= 1.0 - COLLISION_DRAG_PER_SEC * dt


# ------------------------------------------------------------------ carcass

func _update_carcass_and_pickup() -> void:
	if carrier != null:
		carcass_pos = carrier.pos + carrier.forward() * 0.8
		return
	var best: Rider = null
	var best_d: float = PICKUP_RANGE
	for r in riders:
		var rr: Rider = r
		var d: float = rr.pos.distance_to(carcass_pos)
		if d < best_d:
			best_d = d
			best = rr
	if best != null:
		_set_carrier(best, "pickup")
		m["pickups"] += 1


func _set_carrier(r: Rider, why: String) -> void:
	var prev: Rider = carrier
	carrier = r
	carcass_pos = r.pos + r.forward() * 0.8
	pull_progress = 0.0
	immune_t = immunity
	m["poss_changes"] += 1
	events.append("%s: team %d rider %d" % [why, r.team, r.idx])
	if prev != null and prev.team == r.team:
		pass


func _update_pull(dt: float) -> void:
	if carrier == null:
		return
	if immune_t > 0.0:
		immune_t -= dt
		pull_progress = 0.0
		return
	var pullers: Array = []
	var pull_sum: float = 0.0
	var escorts: int = 0
	var brace_sum: float = 0.0
	for r in riders:
		var rr: Rider = r
		if rr == carrier:
			continue
		var d: float = rr.pos.distance_to(carrier.pos)
		if rr.team != carrier.team:
			if rr.pulling and d < PULL_RANGE:
				pullers.append(rr)
				pull_sum += rr.pull_weight
		elif d < ESCORT_RADIUS:
			escorts += 1
			brace_sum += rr.brace_bonus
	if pullers.is_empty():
		pull_progress = maxf(0.0, pull_progress - 1.0 * dt)
		return
	var rate: float = pull_sum * pull_rate - float(escorts) * escort_resist - brace_sum - base_resist
	pull_progress = maxf(0.0, pull_progress + rate * dt)
	if pull_progress >= PULL_THRESHOLD:
		var best: Rider = pullers[0]
		for p in pullers:
			var pr: Rider = p
			if pr.pos.distance_to(carrier.pos) < best.pos.distance_to(carrier.pos):
				best = pr
		m["pulls"] += 1
		_set_carrier(best, "PULL")


func _check_goal() -> void:
	if carrier == null:
		return
	if carrier.pos.distance_to(goal_pos(carrier.team)) < GOAL_R:
		score[carrier.team] += 1
		m["goals"][carrier.team] += 1
		events.append("GOAL team %d" % carrier.team)
		_last_carrier = null
		_last_poss_team = -1
		reset_positions()


# ------------------------------------------------------------------ metrics

func _update_metrics(dt: float) -> void:
	# loose / possession streaks
	if carrier == null:
		_loose_cur += dt
		m["loose_time"] += dt
		m["loose_longest"] = maxf(m["loose_longest"], _loose_cur)
		_poss_cur = 0.0
	else:
		_loose_cur = 0.0
		m["carry_time"][carrier.team] += dt
		m["carry_speed_sum"] += carrier.speed
		m["carry_ticks"] += 1
		if carrier.team == _last_poss_team:
			_poss_cur += dt
		else:
			_poss_cur = dt
		_last_poss_team = carrier.team
		m["poss_longest"] = maxf(m["poss_longest"], _poss_cur)

	# pile-up: 4+ riders within 5 of the carcass, all slow
	var near: int = 0
	for r in riders:
		var rr: Rider = r
		if rr.pos.distance_to(carcass_pos) < 5.0 and rr.speed < 3.0:
			near += 1
	if near >= 4:
		_pile_cur += dt
		m["pile_longest"] = maxf(m["pile_longest"], _pile_cur)
	else:
		_pile_cur = 0.0

	# puller contact efficiency: of the time a PULL-role rider is chasing a carrier, how
	# much is it actually inside pull range (low = overshooting / orbiting the carrier)
	if carrier != null:
		for r in riders:
			var rr2: Rider = r
			if rr2.role == "PULL" and rr2.team != carrier.team and not rr2.human:
				m["puller_ticks"] += 1
				if rr2.pos.distance_to(carrier.pos) < PULL_RANGE:
					m["puller_contact_ticks"] += 1

	# stuck: a role that should be active but crawling for 5+ s
	for r in riders:
		var rr: Rider = r
		var active_role: bool = rr.role == "CHASE" or rr.role == "PULL" or rr.role == "CARRY"
		if active_role and rr.speed < 0.5 and not rr.human:
			rr.slow_t += dt
			if rr.slow_t > 5.0 and not rr.stuck_flagged:
				rr.stuck_flagged = true
				m["stuck_events"] += 1
		else:
			rr.slow_t = 0.0
			rr.stuck_flagged = false


func metrics_line() -> String:
	return "goals %d-%d | pickups %d pulls %d poss_changes %d | longest loose %.1fs, longest one-team possession %.1fs, longest pile-up %.1fs | stuck %d | wall hits %d" % [
		m["goals"][0], m["goals"][1], m["pickups"], m["pulls"], m["poss_changes"],
		m["loose_longest"], m["poss_longest"], m["pile_longest"], m["stuck_events"], m["wall_hits"]]
