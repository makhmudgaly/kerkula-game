# PROTOTYPE - NOT FOR PRODUCTION
# Question: Can a hand-rolled steering AI on the weighty mounted-movement model produce a believable kokpar team contest?
# Date: 2026-11-10
#
# Headless AI-vs-AI soak + self-test. Run:
#   flatpak run org.godotengine.Godot --headless --path . -s res://prototypes/kokpar-concept/soak.gd -- --soak [matches]
#   flatpak run org.godotengine.Godot --headless --path . -s res://prototypes/kokpar-concept/soak.gd -- --selftest
extends SceneTree

const Sim = preload("res://prototypes/kokpar-concept/kokpar_sim.gd")
const AI = preload("res://prototypes/kokpar-concept/kokpar_ai.gd")

const DT := 1.0 / 60.0

var failures: int = 0


func _check(ok: bool, msg: String) -> void:
	if not ok:
		failures += 1
		print("FAIL: ", msg)


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.has("--selftest"):
		_selftest()
		print("SELFTEST done - %d failure(s)" % failures)
		quit(1 if failures > 0 else 0)
	elif args.has("--trace"):
		var sim = Sim.new(1000)
		var ai = AI.new()
		ai.naive = args.has("--naive")
		var tick: int = 0
		while sim.time < 40.0:
			ai.think(sim, 0, DT)
			ai.think(sim, 1, DT)
			sim.step(DT)
			tick += 1
			if tick % 30 == 0:
				var line: String = "t=%5.1f carrier=%s" % [sim.time, "none" if sim.carrier == null else "T%d/%d" % [sim.carrier.team, sim.carrier.idx]]
				for r in sim.riders:
					line += " | %s %s (%.0f,%.0f) v%.1f" % [str(r.team), r.role.substr(0, 3), r.pos.x, r.pos.y, r.speed]
				print(line)
		quit(0)
	elif args.has("--sweep"):
		for cfg in [
			{},
			{"pull_rate": 0.6},
			{"pull_rate": 0.5, "base_resist": 0.2},
		]:
			tune = cfg
			print("######## tune ", cfg)
			_soak(10)
		quit(0)
	elif args.has("--soak"):
		var n: int = 20
		var idx: int = args.find("--soak")
		if idx + 1 < args.size() and args[idx + 1].is_valid_int():
			n = int(args[idx + 1])
		_soak(n)
		quit(0)
	else:
		print("usage: -- --selftest | --soak [matches]")
		quit(2)


# ------------------------------------------------------------------ soak

var tune: Dictionary = {}


func run_match(seed_value: int, naive: bool, check_invariants: bool = false) -> Dictionary:
	var sim = Sim.new(seed_value)
	for k in tune:
		sim.set(k, tune[k])
	var ai = AI.new()
	ai.naive = naive
	var ai_us: int = 0
	var ai_max_us: int = 0
	var ticks: int = 0
	while not sim.is_over():
		var t0: int = Time.get_ticks_usec()
		ai.think(sim, 0, DT)
		ai.think(sim, 1, DT)
		var dt_us: int = Time.get_ticks_usec() - t0
		ai_us += dt_us
		ai_max_us = maxi(ai_max_us, dt_us)
		sim.step(DT)
		ticks += 1
		if check_invariants:
			_invariants(sim)
	var out: Dictionary = sim.m.duplicate(true)
	out["ai_avg_us"] = float(ai_us) / float(maxi(ticks, 1))
	out["ai_max_us"] = ai_max_us
	return out


func _soak(n: int) -> void:
	for naive in [true, false]:
		var label: String = "NAIVE seek" if naive else "TURN-AWARE"
		print("=== %s steering, %d matches x %.0fs sim ===" % [label, n, Sim.MATCH_TIME])
		var tot_goals: Array = [0, 0]
		var both_scored: int = 0
		var agg: Dictionary = {"pickups": 0, "pulls": 0, "poss_changes": 0, "stuck": 0, "wall": 0}
		var loose_worst: float = 0.0
		var poss_worst: float = 0.0
		var pile_worst: float = 0.0
		var loose_time: float = 0.0
		var ai_avg: float = 0.0
		var carry_speed: float = 0.0
		var carry_ticks: int = 0
		var pt: int = 0
		var pc: int = 0
		var ai_max: int = 0
		var zero_goal_matches: int = 0
		for i in range(n):
			var res: Dictionary = run_match(1000 + i, naive)
			tot_goals[0] += res["goals"][0]
			tot_goals[1] += res["goals"][1]
			if res["goals"][0] > 0 and res["goals"][1] > 0:
				both_scored += 1
			if res["goals"][0] + res["goals"][1] == 0:
				zero_goal_matches += 1
			agg["pickups"] += res["pickups"]
			agg["pulls"] += res["pulls"]
			agg["poss_changes"] += res["poss_changes"]
			agg["stuck"] += res["stuck_events"]
			agg["wall"] += res["wall_hits"]
			loose_worst = maxf(loose_worst, res["loose_longest"])
			poss_worst = maxf(poss_worst, res["poss_longest"])
			pile_worst = maxf(pile_worst, res["pile_longest"])
			loose_time += res["loose_time"]
			ai_avg += res["ai_avg_us"]
			carry_speed += res["carry_speed_sum"]
			carry_ticks += res["carry_ticks"]
			pt += res["puller_ticks"]
			pc += res["puller_contact_ticks"]
			ai_max = maxi(ai_max, res["ai_max_us"])
		var fn: float = float(n)
		print("goals total team0 %d / team1 %d (%.2f / %.2f per match); matches where BOTH scored: %d/%d; zero-goal matches: %d" % [
			tot_goals[0], tot_goals[1], tot_goals[0] / fn, tot_goals[1] / fn, both_scored, n, zero_goal_matches])
		print("per match: pickups %.1f, pulls %.1f, possession changes %.1f, wall hits %.1f, stuck events %.2f" % [
			agg["pickups"] / fn, agg["pulls"] / fn, agg["poss_changes"] / fn, agg["wall"] / fn, agg["stuck"] / fn])
		print("worst across matches: loose stretch %.1fs, one-team possession %.1fs, pile-up %.1fs; mean loose share %.0f%% of match" % [
			loose_worst, poss_worst, pile_worst, 100.0 * loose_time / (fn * Sim.MATCH_TIME)])
		print("mean carrier speed %.1f m/s (carrier cap %.1f), mean hold %.1fs" % [carry_speed / float(maxi(carry_ticks, 1)), Sim.HORSE_MAX_SPEED * Sim.CARRY_SPEED_MULT, float(carry_ticks) / 60.0 / maxf(agg["poss_changes"], 1.0)])
		print("pullers inside pull range %.0f%% of the time they are chasing a carrier" % (100.0 * float(pc) / float(maxi(pt, 1))))
		print("AI cost (both teams, per physics tick): avg %.0f us, max %d us" % [ai_avg / fn, ai_max])


# ------------------------------------------------------------------ invariants

func _invariants(sim) -> void:
	for r in sim.riders:
		_check(r.pos.x >= -Sim.HALF_LEN and r.pos.x <= Sim.HALF_LEN and r.pos.y >= -Sim.HALF_WID and r.pos.y <= Sim.HALF_WID, "rider out of pitch")
		_check(r.speed <= Sim.HORSE_MAX_SPEED + 0.001, "rider over max speed")
	if sim.carrier != null:
		_check(sim.carcass_pos.distance_to(sim.carrier.pos) < 1.0, "carcass not with carrier")


# ------------------------------------------------------------------ self-test

func _selftest() -> void:
	# --- horse model parity with the validated controller
	var s = Sim.new(1)
	var r = s.riders[0]
	r.pos = Vector2(-40, 25)
	r.heading = 0.0
	r.cmd_dir = Vector2(1, 0)
	r.cmd_strength = 1.0
	for i in range(60):
		s._move_rider(r, DT)
	_check(absf(r.speed - Sim.HORSE_ACCEL * 1.0) < 0.05, "1 s of full input should give HORSE_ACCEL * 1 s of speed, got %.3f" % r.speed)
	for i in range(60 * 4):
		s._move_rider(r, DT)
	_check(r.speed > 13.9 and r.speed <= Sim.HORSE_MAX_SPEED + 0.001, "reaches max speed (got %.2f)" % r.speed)
	# opposed input brakes instead of spinning
	var h0: float = r.heading
	r.pos = Vector2(-10, 0)
	r.cmd_dir = Vector2(-1, 0)
	var sp0: float = r.speed
	for i in range(30):
		s._move_rider(r, DT)
	_check(r.speed < sp0 - 4.5, "opposed input should brake hard (speed %.2f -> %.2f)" % [sp0, r.speed])
	_check(absf(r.heading - h0) < 0.001, "braking must not turn the horse")

	# --- pickup
	s = Sim.new(2)
	for rr in s.riders:
		rr.pos = Vector2(rr.pos.x, 20.0 + rr.pos.y * 0.01)
	s.riders[0].pos = Vector2(0.5, 0)
	s.step(DT)
	_check(s.carrier == s.riders[0], "rider on the carcass picks it up")
	_check(s.m["pickups"] == 1, "one pickup counted")

	# --- pull: lone puller, no escorts -> transfers
	s = Sim.new(3)
	_park_everyone(s)
	var opp: int = Sim.TEAM_SIZE   # first rider of team 1
	s.carrier = s.riders[0]
	s.riders[0].pos = Vector2(0, 0)
	s.riders[opp].pos = Vector2(2.0, 0)
	s.riders[opp].pulling = true
	var transferred_at: float = -1.0
	for i in range(60 * 6):
		s.riders[0].cmd_strength = 0.0
		s.riders[opp].pos = s.riders[0].pos + Vector2(2.0, 0)
		s.step(DT)
		if s.carrier == s.riders[opp]:
			transferred_at = s.time
			break
	_check(transferred_at > 0.0, "lone puller vs lone carrier should win the carcass")
	_check(transferred_at > 1.0 and transferred_at < 4.0, "pull should take 1-4 s, took %.2f" % transferred_at)

	# --- pull: lone puller vs carrier with two close escorts -> must NOT transfer
	s = Sim.new(4)
	_park_everyone(s)
	var opp2: int = Sim.TEAM_SIZE
	s.carrier = s.riders[0]
	s.riders[0].pos = Vector2(0, 0)
	s.riders[1].pos = Vector2(0, 3)
	s.riders[2].pos = Vector2(0, -3)
	s.riders[opp2].pos = Vector2(2.0, 0)
	s.riders[opp2].pulling = true
	for i in range(60 * 10):
		s.step(DT)
		s.riders[0].pos = Vector2(0, 0)
		s.riders[1].pos = Vector2(0, 3)
		s.riders[2].pos = Vector2(0, -3)
		s.riders[opp2].pos = Vector2(2.0, 0)
		s.riders[opp2].speed = 0
	_check(s.carrier == s.riders[0], "two escorts should defeat a lone puller")

	# --- teammates cannot pull their own carrier
	s = Sim.new(5)
	_park_everyone(s)
	s.carrier = s.riders[0]
	s.riders[0].pos = Vector2(0, 0)
	s.riders[1].pos = Vector2(2.0, 0)
	s.riders[1].pulling = true
	for i in range(60 * 4):
		s.step(DT)
		s.riders[0].pos = Vector2(0, 0)
		s.riders[1].pos = Vector2(2.0, 0)
	_check(s.carrier == s.riders[0], "a teammate's pull must do nothing")

	# --- score + reset
	s = Sim.new(6)
	_park_everyone(s)
	s.carrier = s.riders[0]
	s.riders[0].pos = Sim.GOAL_X * Vector2(1, 0) - Vector2(1, 0)
	s.step(DT)
	_check(s.score[0] == 1 and s.score[1] == 0, "carrier in the opposing kazan scores for its team")
	_check(s.carrier == null and s.carcass_pos == Vector2.ZERO, "reset: carcass back to midfield and loose")
	s = Sim.new(7)
	_park_everyone(s)
	var opp3: int = Sim.TEAM_SIZE
	s.carrier = s.riders[opp3]
	s.riders[opp3].pos = Vector2(-Sim.GOAL_X + 1.0, 0)
	s.step(DT)
	_check(s.score[1] == 1 and s.score[0] == 0, "team 1 attacks the -x kazan")
	s = Sim.new(8)
	_park_everyone(s)
	s.carrier = s.riders[0]
	s.riders[0].pos = Vector2(-Sim.GOAL_X + 1.0, 0)
	s.step(DT)
	_check(s.score[0] == 0 and s.score[1] == 0, "carrying into your OWN kazan does not score")

	# --- skill-check wiring: a higher pull_weight must transfer the carcass faster, and
	# brace_bonus must be able to hold off a puller that would otherwise win (this is what
	# the human-only meter in main.gd drives; AI riders never touch these fields)
	var opp4: int = Sim.TEAM_SIZE
	s = Sim.new(9)
	_park_everyone(s)
	s.carrier = s.riders[0]
	s.riders[0].pos = Vector2(0, 0)
	s.riders[opp4].pos = Vector2(2.0, 0)
	s.riders[opp4].pulling = true
	s.riders[opp4].pull_weight = 3.0
	var fast_transfer_at: float = -1.0
	for i in range(60 * 6):
		s.riders[0].cmd_strength = 0.0
		s.riders[opp4].pos = s.riders[0].pos + Vector2(2.0, 0)
		s.step(DT)
		if s.carrier == s.riders[opp4]:
			fast_transfer_at = s.time
			break
	_check(fast_transfer_at > 0.0 and fast_transfer_at < transferred_at, "pull_weight 3.0 must transfer faster than the default 1.0 (%.2fs vs %.2fs)" % [fast_transfer_at, transferred_at])

	s = Sim.new(10)
	_park_everyone(s)
	s.carrier = s.riders[0]
	s.riders[0].pos = Vector2(0, 0)
	s.riders[1].pos = Vector2(0, 3)
	s.riders[1].brace_bonus = 2.0
	s.riders[opp4].pos = Vector2(2.0, 0)
	s.riders[opp4].pulling = true
	for i in range(60 * 10):
		s.step(DT)
		s.riders[0].pos = Vector2(0, 0)
		s.riders[1].pos = Vector2(0, 3)
		s.riders[opp4].pos = Vector2(2.0, 0)
		s.riders[opp4].speed = 0
	_check(s.carrier == s.riders[0], "a braced escort's bonus must be able to hold off a puller that would otherwise win")

	# --- determinism
	var a: Dictionary = run_match(42, false)
	var b: Dictionary = run_match(42, false)
	_check(a["goals"] == b["goals"] and a["poss_changes"] == b["poss_changes"] and a["pulls"] == b["pulls"], "same seed -> same match")

	# --- invariants across full AI-vs-AI matches (both steering modes)
	for naive in [true, false]:
		for seed_value in range(5):
			run_match(500 + seed_value, naive, true)


func _park_everyone(s) -> void:
	# put everyone far apart in the corners so a test controls exactly who is where
	for i in range(s.riders.size()):
		var rr = s.riders[i]
		rr.pos = Vector2(-50.0 + 20.0 * float(i), -28.0 if i % 2 == 0 else 28.0)
		rr.speed = 0.0
	s.carrier = null
	s.carcass_pos = Vector2(0, 0)
