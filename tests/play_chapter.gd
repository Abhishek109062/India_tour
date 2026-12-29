extends SceneTree
# Use normal input and real scene changes. No teleports, physics overrides or saves.
# godot --headless --fixed-fps 60 --script tests/play_chapter.gd

# Optional stress test: prime the second patterns before running the same route.
# godot --headless --fixed-fps 60 --script tests/play_chapter.gd -- --rematch
var route_input := preload("res://tests/route_input.gd").new()
var rematch := OS.get_cmdline_user_args().has("--rematch")
var street := 0
var ticks := 0
var jumps: Array = []
var n
var punches := 0
var records := ConfigFile.new()

func _initialize() -> void:
	change_scene_to_file.call_deferred("res://scenes/main.tscn")

func _physics_process(_delta: float) -> bool:
	if street == 11 or not current_scene:
		return false
	if n != current_scene:
		n = current_scene
		n.save_records = false
		n.records = records
		street += 1
		print("Entering ", street)
		if n.street_number != street: return _fail("wrong transition")
		if street == 11:
			_set_input("jump", false)
			print("Cleared all 10 streets and collected %d tickets. Jump opened Footbridge." % punches)
			root.get_node("GameSound").stop_all()
			_drain_audio()
			return false
		ticks = 0
		jumps.clear()
		if rematch: _prime_rematch()
	ticks += 1
	var p = n.player
	var x: float = p.position.x
	if ticks > 2400 or p.dying:
		return _fail("stalled or hit at %s, hint %s" % [p.position, n.pending_helper])
	if p.finished and street == 10:
		_set_input("move_right", false)
		_set_input("move_left", false)
		if not records.has_section("tickets") or records.get_section_keys("tickets").size() != 10:
			return _fail("incomplete chapter records")
		# The dummy audio driver still runs in wall time. Drain its final chime.
		if n.story_time > 0:
			OS.delay_msec(8)
			return false
		_set_input("jump", true)
		return false
	if n.punch.collected and punches < street:
		punches += 1
	if street == 4 and p.entering and not n.driver.fooled:
		return _fail("taxi never turned back")
	if p.entering and not n.punch.collected:
		return _fail("missed ticket")
	var move := 1
	var targets := []
	match street:
		1: targets = [750,1040] if rematch else [710,1040]
		2: targets = [880,1523,1875] if rematch else [855,1460,1875]
		3, 4:
			targets = [755, 1200, 2410] if street == 3 else [490, 980, 2510]
			if rematch:
				targets = [848,1243,2460] if street == 3 else [555,980,2510]
			if street == 4 and x >= 835 and x < 900 and not n.repair_visual.is_crossable():
				move = 0
			if n.driver.phase in [1, 2, 3]:
				move = -1 if x > 1600 else 0
		5:
			if not n.lower_street:
				# Bait the predictive gap by jumping forward then braking in the air.
				if x >= 745 and not n.hole_locked:
					targets = [745]
				elif n.hole_locked:
					if x < 850 and not p.is_on_floor(): move = 0
					targets = [n.hole_target_left - 65, 1430.0]
			else:
				move = -1
				var phase := fmod(n.shutter_clock + (.6 if rematch else 0.0),3.6)
				if (x <= 1240 and x > 1210 and (phase < 1.75 or phase > 2.25)) or (x <= 860 and x > 830 and (phase > 0.45 and phase < 3.55)):
					move = 0
				var mark := 455 if rematch else 490
				if x <= mark + 25 and x > mark:
					targets = [mark]
		6:
			targets = [2155]
			if x >= 410 and x < 520 and n.cart_phase < 4: move = 0
			if x >= 1600 and x < 1700 and n.sign_phase < 4: move = 0
			if x >= 2750 and x < 2890 and n.taxi_phase < 4: move = 0
			for i in range(2):
				var gap: float = n.bazaar_shutters[i].position.x - x
				var phase := fmod(n.bazaar_clock + (.74 if rematch else 0.0) + 2.2*i, 4.4)
				if gap > 72 and gap < 116 and (phase < 1.1 or phase > 2.5): move = 0
		7:
			if x >= 1070 and x < 1150 and n.signal_green: move = 0
			if not n.slab_failed and x >= 2090 and x < 2110 and n.slab_state != 4:
				move = 0
				targets = [2090]
			else:
				targets = [2130, 2340, 3040, 3550]
			if p.invert_horizontal: move = -1
		8:
			targets = [740, 1865, 2575, 2900, 3640]
			if x >= 1220 and x < 1320 and n.cow_state == 0: move = 0
			if n.doors_swapped:
				move = -1
				targets = [3900] if x <= 3930 else []
		9:
			targets = [675, 1165, 1460, 3565 if rematch else 3530, 3805, 3975]
			for i in range(2):
				var gap: float = n.gate_arms[i].position.x - x
				var phase := fmod(n.gate_clock + (.72 if rematch else 0.0) + 2.0*i, 4.0)
				if gap > 145 and gap < 185 and (phase < 1.7 or phase > 2.85): move = 0
			if x >= 2830 and x < 2900 and n.tt_clock > 0.4: move = 0
			if x >= 3975 and not jumps.has(3975) and x < 4020: move = 0
			if x >= 4100: move = 0
		10:
			targets = [775, 2100, 3090, 3680, 4260 if rematch else 4210]
			if x >= 1130 and x < 1150 and n.signal_clock < 1.55: move = 0
			if x >= 1900 and x < 1930 and n.tt_clock > 0.35: move = 0
			if n.gate_state == n.GateState.CHASE:
				move = -1 if x > n.TICKET_X else 0
				if x <= 4280: targets = [4200]
			if p.invert_horizontal: move = -1
	_set_input("move_right", move > 0)
	_set_input("move_left", move < 0)
	var jump := false
	for target in targets:
		if x >= target and not jumps.has(target) and p.is_on_floor():
			jumps.append(target)
			jump = true
			break
	_set_input("jump", jump)
	return false

func _set_input(action: String, pressed: bool) -> void:
	route_input.send(root, action, pressed)

func _fail(reason: String) -> bool:
	push_error("Street %d tick %d — %s" % [street, ticks, reason])
	quit(1)
	return false

# Seed memory in this test only. check_street_tricks exercises actual deaths.
func _prime_rematch() -> void:
	var keys := {
		2: ["prank","auto"], 3: ["prank","driver"], 4: ["prank","driver"],
		5: ["prank","shutter","shutter_2"],
		6: ["cart","taxi","sign","shutter_0","shutter_1"],
		7: ["traffic","uturn"], 8: ["spill","wire","cow"],
		9: ["prank","tt","gate_0","gate_1"], 10: ["prank","traffic","tt","uturn"]
	}
	for key in keys.get(street, []):
		n.retry_clues[key] = Node2D.new()
		n.add_child(n.retry_clues[key])
	match street:
		1,2,3,4:
			for pit in n.traps:
				pit.failed = true
				if pit.bridge: continue
				n.player.position.x = pit.left - 62
				n.player.velocity.x = 300
				n._on_player_jump_adaptive()
		5:
			n.hole_locked = true
			n.hole_target_left = 1090
			n.toll_seen = true
		7:
			n.beam_failed = true
			n.signal_auto_failed = true
			n.slab_failed = true
			n.hatch_failed = true
		8:
			n.shortcut_failed = true
			n.pit_failed = true
			n.final_pit_failed = true
		9:
			n.pf2_failed = true
			n.tile_b_failed = true
		10:
			n.beam_seen = true
			n.real_pit_failed = true
			n.carpet_failed = true
	n._retry()

func _drain_audio() -> void:
	for i in 10:
		OS.delay_msec(12)
		await process_frame
	quit(0 if punches == 10 else 1)
