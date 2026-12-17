# PROTOTYPE - NOT FOR PRODUCTION
# Question: Can a hand-rolled steering AI on the weighty mounted-movement model produce a believable kokpar team contest?
# Date: 2026-11-10
#
# Hand-rolled team AI: role assignment (with hysteresis) + steering behaviours that output
# the same command a human gives the horse (direction + strength). Two steering modes so the
# riskiest assumption can be measured directly:
#   naive      - textbook "seek at full speed", ignores the horse's turn radius
#   turn-aware - limits speed to what the turn radius allows, uses the brake, matches
#                target speed on arrival
extends RefCounted

const Sim = preload("res://prototypes/kokpar-concept/kokpar_sim.gd")

const MATE_SEP := 4.0
const ENEMY_SEP := 6.0
const ROLE_PERIOD := 0.4

var naive: bool = false
var role_timer: Array = [0.0, 0.0]
var last_sit: Array = [-1, -1]
var last_carrier: Array = [null, null]


func think(sim, team: int, dt: float) -> void:
	role_timer[team] -= dt
	var sit: int = 0
	if sim.carrier != null:
		sit = 1 if sim.carrier.team == team else 2
	if sit != last_sit[team] or sim.carrier != last_carrier[team] or role_timer[team] <= 0.0:
		_assign_roles(sim, team, sit)
		role_timer[team] = ROLE_PERIOD
		last_sit[team] = sit
		last_carrier[team] = sim.carrier
	for r in sim.riders:
		var rr = r
		if rr.team == team and not rr.human:
			_act(sim, rr, sit)


# ------------------------------------------------------------------ roles

func _ttr(r, point: Vector2) -> float:
	var to: Vector2 = point - r.pos
	var ang: float = absf(r.forward().angle_to(to)) if to.length() > 0.01 else 0.0
	return to.length() / 12.0 + ang * 0.4


func _sorted_by(riders: Array, point: Vector2, sticky_role: String) -> Array:
	var keyed: Array = []
	for r in riders:
		var k: float = _ttr(r, point)
		if r.role == sticky_role:
			k *= 0.8
		keyed.append([k, r])
	keyed.sort_custom(func(a, b): return a[0] < b[0])
	var out: Array = []
	for p in keyed:
		out.append(p[1])
	return out


func _assign_roles(sim, team: int, sit: int) -> void:
	var free: Array = []
	for r in sim.riders:
		if r.team == team and not r.human:
			free.append(r)
	if sit == 0:
		var order: Array = _sorted_by(free, sim.carcass_pos, "CHASE")
		var roles: Array = ["CHASE", "SUPPORT", "SUPPORT", "DEFEND"]
		for i in range(order.size()):
			order[i].role = roles[mini(i, roles.size() - 1)]
	elif sit == 1:
		var others: Array = []
		for r in free:
			if r == sim.carrier:
				r.role = "CARRY"
			else:
				others.append(r)
		var order: Array = _sorted_by(others, sim.carrier.pos, "ESCORT")
		var roles: Array = ["ESCORT", "ESCORT", "SCREEN"]
		for i in range(order.size()):
			order[i].role = roles[mini(i, roles.size() - 1)]
	else:
		var order: Array = _sorted_by(free, sim.carrier.pos, "PULL")
		var roles: Array = ["PULL", "PULL", "DEFEND", "DEFEND"]
		for i in range(order.size()):
			order[i].role = roles[mini(i, roles.size() - 1)]


# ------------------------------------------------------------------ behaviours

func _act(sim, r, sit: int) -> void:
	r.pulling = false
	var ball: Vector2 = sim.carcass_pos
	var own_goal: Vector2 = sim.own_goal_pos(r.team)
	var enemy_goal: Vector2 = sim.goal_pos(r.team)
	match r.role:
		"CHASE":
			_steer(sim, r, ball, Vector2.ZERO, false, 0.3, null)
		"SUPPORT":
			var tgt: Vector2 = ball + (enemy_goal - ball).normalized() * 7.0
			_steer(sim, r, _clamp_pitch(tgt), Vector2.ZERO, true, 1.0, null)
		"DEFEND":
			var tgt2: Vector2
			if sit == 2:
				var c: Vector2 = sim.carrier.pos
				var toward: Vector2 = (own_goal - c)
				tgt2 = c + toward.normalized() * minf(10.0, toward.length() * 0.5)
			else:
				tgt2 = ball.lerp(own_goal, 0.45)
			_steer(sim, r, _clamp_pitch(tgt2), Vector2.ZERO, true, 0.5, null)
		"CARRY":
			_steer(sim, r, enemy_goal, Vector2.ZERO, false, 2.0, null)
		"ESCORT", "SCREEN":
			var car = sim.carrier
			if car == null:
				_steer(sim, r, ball, Vector2.ZERO, true, 1.0, null)
				return
			var gdir: Vector2 = (enemy_goal - car.pos).normalized()
			var side: float = _free_side(sim, car, gdir)
			var lat: Vector2 = Vector2(-gdir.y, gdir.x) * side
			var tgt3: Vector2
			if r.role == "ESCORT":
				tgt3 = car.pos + gdir * 1.0 + lat * 3.0
			else:
				tgt3 = car.pos + gdir * 9.0 - lat * 2.0
			_steer(sim, r, _clamp_pitch(tgt3), car.forward() * car.speed, true, 1.0, null)
		"PULL":
			var car2 = sim.carrier
			if car2 == null:
				_steer(sim, r, ball, Vector2.ZERO, false, 0.3, null)
				return
			var d: float = r.pos.distance_to(car2.pos)
			var lead: float = minf(d / 14.0, 1.5)
			var tgt4: Vector2 = car2.pos + car2.forward() * car2.speed * lead
			r.pulling = d < Sim.PULL_RANGE + 0.3
			_steer(sim, r, tgt4, car2.forward() * car2.speed, true, 0.3, car2)
		_:
			r.cmd_dir = Vector2.ZERO
			r.cmd_strength = 0.0


func _clamp_pitch(p: Vector2) -> Vector2:
	return Vector2(clampf(p.x, -Sim.HALF_LEN + 3.0, Sim.HALF_LEN - 3.0), clampf(p.y, -Sim.HALF_WID + 3.0, Sim.HALF_WID - 3.0))


func _free_side(sim, car, gdir: Vector2) -> float:
	# Escort on the side AWAY from the nearest opponent.
	var nearest = null
	var best: float = 1e9
	for o in sim.riders:
		if o.team != car.team:
			var d: float = o.pos.distance_to(car.pos)
			if d < best:
				best = d
				nearest = o
	if nearest == null:
		return 1.0
	var rel: Vector2 = nearest.pos - car.pos
	var cross: float = gdir.x * rel.y - gdir.y * rel.x
	return -1.0 if cross > 0.0 else 1.0


# ------------------------------------------------------------------ steering

func _steer(sim, r, target: Vector2, tvel: Vector2, arrive: bool, enemy_w: float, ignore) -> void:
	var to: Vector2 = target - r.pos
	var dist: float = to.length()
	var dir: Vector2 = Vector2.ZERO
	if dist > 0.01:
		dir = to / dist

	var push: Vector2 = Vector2.ZERO
	for o in sim.riders:
		if o == r or o == ignore:
			continue
		var d: Vector2 = r.pos - o.pos
		var l: float = d.length()
		var radius: float = MATE_SEP if o.team == r.team else ENEMY_SEP
		var w: float = 1.0 if o.team == r.team else enemy_w
		if l < radius and l > 0.01 and w > 0.0:
			push += d / l * ((radius - l) / radius) * w
	# Cap avoidance so it bends the path (max ~44 deg) but can never reverse it: an
	# uncapped push from adjacent pullers cancelled the goal direction and made the
	# carrier brake to a stop (found by tracing a soak match).
	var steer_dir: Vector2 = dir + (push * 1.5).limit_length(0.7)
	if steer_dir.length() < 0.01:
		steer_dir = dir
	if steer_dir.length() > 0.01:
		steer_dir = steer_dir.normalized()

	if naive:
		r.cmd_dir = steer_dir
		r.cmd_strength = 1.0
		return

	var strength: float = 1.0
	if arrive:
		var v_des: float = clampf(tvel.length() + dist * 1.5, 0.0, Sim.HORSE_MAX_SPEED)
		if dist < 0.8 and tvel.length() < 0.5:
			r.cmd_dir = Vector2.ZERO
			r.cmd_strength = 0.0
			return
		strength = v_des / Sim.HORSE_MAX_SPEED

	var angle: float = absf(r.forward().angle_to(steer_dir))
	if angle > 0.35 and angle < deg_to_rad(Sim.BRAKE_ANGLE_THRESHOLD):
		var r_need: float = maxf(dist / (2.0 * maxf(sin(angle), 0.05)), 1.0)
		var v_allowed: float = 4.0 * r_need / (1.0 + 3.0 * r_need / 14.0)
		strength = minf(strength, maxf(v_allowed / Sim.HORSE_MAX_SPEED, 0.15))
	r.cmd_dir = steer_dir
	r.cmd_strength = strength
