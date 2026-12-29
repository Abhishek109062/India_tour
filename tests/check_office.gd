extends SceneTree
## Tests every unique brain-teaser puzzle in Chapter 4 (Stages 31–40):
## token quota, xerox/duplex clones, sign bridges, behind-spawn UPS,
## file weight scale, sleep-meter + Pause-Mute meta bypass, steam ink reveal,
## 1:59 PM clock rewind, moonwalk elevator, folder order, shy door, and Stage 40 fake finish.
var failed := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, msg: String) -> void:
	if not ok:
		failed += 1
		push_error("FAIL  " + msg)
	else:
		print("PASS  " + msg)

func _step(n := 4) -> void:
	for i in n:
		await physics_frame

func _load_stage(id: int):
	change_scene_to_file("res://scenes/office_%02d.tscn" % id)
	for i in 6:
		await process_frame
	var lvl = current_scene
	lvl.save_records = false
	lvl.records.clear()
	await _step(6)
	_check(lvl.street_number == id and lvl.retry_clues.is_empty() and lvl.player.is_on_floor(), "Clean spawn %d" % id)
	return lvl

func _run() -> void:
	# Escalating trap density + length + concise ragebait copy audit across 31-40.
	var expected_traps := [3, 4, 5, 6, 7, 8, 9, 10, 11, 13]
	var prev_span := 0
	for id in range(31, 41):
		var lvl = await _load_stage(id)
		var trap_total: int = lvl.open_traps.size() + lvl.court_traps.size() + (1 if id == 31 else 0) # +shred_gap slide pit on 31
		_check(trap_total == expected_traps[id - 31], "Stage %d has %d escalating traps (got %d)" % [id, expected_traps[id - 31], trap_total])
		var plan: Array = lvl.ANNEXES[id - 31]
		var total_span: int = lvl.aisle + 400 + 300 + int(plan[0]) * plan[2].size() + 160 + (1000 if id == 40 else 0)
		_check(total_span > prev_span, "Stage %d length (%d) exceeds previous (%d)" % [id, total_span, prev_span])
		prev_span = total_span
		for key in lvl.rules:
			var quip: String = lvl.rules[key][1]
			var wc: int = quip.split(" ", false).size()
			_check(wc >= 1 and wc <= 5, "Stage %d [%s] quip concise: '%s'" % [id, key, quip])

	# 31: Token Quota (+1 mat, overshoot reset, -1 annex mat) + starter traps
	var s31 = await _load_stage(31)
	s31.player.position = Vector2(1140, 584)
	for i in 3: s31._on_player_jumped()
	_check(s31.token_unlocked and s31.token_val == 3, "31 unlocks at token 3")
	s31.token_unlocked = false; s31.token_val = 3; s31._on_player_jumped()
	_check(s31.token_val == 0 and not s31.token_unlocked, "31 overshoot resets token")
	s31.player.position = Vector2(440, 584)
	s31._tick_trap_list(s31.open_traps, s31.player.position, 0.016)
	_check(s31.objects.s31_tile1.state == 1, "31 collapsing tile rattles on step")
	s31.player.position = Vector2(790, 584)
	s31._tick_trap_list(s31.open_traps, s31.player.position, 0.016)
	_check(s31.objects.s31_staple.state == 1, "31 floor stapler telegraphs gleam")
	s31._enter_court()
	s31.player.position = Vector2(s31.court_start + 300 + 390, 584)
	s31._on_player_jumped(); s31._on_player_jumped()
	_check(s31.token2_unlocked and s31.token2_val == 2, "31 COUNTER 2 unlocks at 2 via -1 mat")

	# 32: Xerox clone + DUPLEX mirror + sarcasm brick & fleeing exit door
	var s32 = await _load_stage(32)
	s32.player.position = Vector2(600, 584)
	s32._s32(s32.player.position, 0.016)
	_check(s32.copy_active, "32 copier prints clone")
	s32.flags.clear()
	s32.player.position = Vector2(800, 540)
	s32.player.velocity.y = -300.0
	s32._tick_trap_list(s32.open_traps, s32.player.position, 0.016)
	_check(s32.objects.s32_brick.state == 1 and s32.objects.s32_brick_press.state == 1, "32 sarcasm brick flips and arms stamp press")
	s32._enter_court()
	s32.player.position = Vector2(s32.court_start + 300 + 520 + 320, 584)
	await _step(2)
	_check(s32.duplex_open, "32 DUPLEX mirror clone holds A while player stands on B")
	var home_exit: int = s32.court_exit
	s32.player.position = Vector2(s32.court_start + 300 + 1440, 584)
	s32._tick_court(s32.player.position, 0.05)
	_check(s32.exit_fled and s32.court_exit > home_exit, "32 fleeing exit door scoots away on approach")

	# 33: Headbutt L-U-N-C-H sign bridge + fake ticket cabinet mimic
	var s33 = await _load_stage(33)
	for i in 5:
		s33.player.position = Vector2(650, 550)
		s33.player.velocity.y = -300.0
		s33._try_drop_brick(s33.player.position, 520, 880, s33.brick_nodes, s33.bridge_segs, false)
	_check(s33.bricks_dropped == 5 and s33.bridge_segs[4].collision_layer == 1, "33 headbutting drops all 5 LUNCH bridge tiles")
	s33.player.position = Vector2(1780, 480)
	s33._tick_trap_list(s33.open_traps, s33.player.position, 0.016)
	_check(s33.objects.s33_fake_tkt_cab.visible and not s33.objects.s33_fake_tkt.visible, "33 fake ticket mimic drops cabinet")

	# 34: Behind-spawn UPS switch + 2014 file stack topple
	var s34 = await _load_stage(34)
	_check(s34.player.position.x > 500 and not s34.ups_on, "34 spawns away from left wall with power off")
	s34.player.position = Vector2(140, 584)
	s34._s34(s34.player.position, 0.016)
	_check(s34.ups_on and not s34.objects.wall_cover.visible, "34 walking left behind wall hits UPS and powers gate")
	s34.player.position = Vector2(1040, 584)
	s34._tick_trap_list(s34.open_traps, s34.player.position, 0.016)
	_check(s34.objects.s34_topple.state == 1, "34 2014 file tower leans on approach")

	# 35: File-weight balance scale + decoy SAVED! checkpoint bell
	var s35 = await _load_stage(35)
	for x in [620, 860, 1100]:
		s35.player.position = Vector2(x, 584)
		s35._s35(s35.player.position, 0.016)
	_check(s35.carry_weight == 3 and not s35.scale_open, "35 picking 3 files blocks weight-2 gate")
	s35.bin_cooldown = 0.0
	s35.player.position = Vector2(1390, 584)
	s35._s35(s35.player.position, 0.016)
	s35.player.position = Vector2(1645, 584)
	s35._s35(s35.player.position, 0.016)
	_check(s35.carry_weight == 2 and s35.scale_open, "35 dropping 1 file at return bin opens gate")
	s35.player.position = Vector2(1540, 584)
	s35._tick_trap_list(s35.open_traps, s35.player.position, 0.016)
	_check(s35.objects.s35_decoy_cp.state == 1 and s35.objects.s35_decoy_cp_press.state == 1, "35 fake SAVED bell flashes red and arms press")

	# 36: Sleep meter + Pause Mute meta bypass + typewriter zap
	var s36 = await _load_stage(36)
	var mix = root.get_node("GameSound")
	var was_muted: bool = mix.muted
	mix.muted = true
	s36._s36(s36.player.position, 0.016)
	_check(s36.quiet_open and s36.noise_db == 0.0, "36 muting SFX unlocks Silence Please immediately")
	mix.muted = was_muted
	s36.player.position = Vector2(900, 584)
	s36._tick_trap_list(s36.open_traps, s36.player.position, 0.016)
	_check(s36.objects.s36_type.state == 1, "36 typewriter carriage telegraphs ding zap")

	# 37: Steam reveals posters + forward/reverse bell orders + poison chai spill
	var s37 = await _load_stage(37)
	s37.player.position = Vector2(500, 584)
	s37._tick_trap_list(s37.open_traps, s37.player.position, 0.016)
	_check(s37.objects.s37_chai.state == 1 and s37.player.traction < 0.5, "37 chai cup spills slippery puddle")
	s37.player.position = Vector2(660, 584)
	s37._s37(s37.player.position, 0.016)
	_check(s37.steam_revealed and s37.objects.pst_0.amount == 1.0, "37 kettle steam reveals hidden ink posters")
	for bx in [1840, 1440, 1640]: # TEAL(2), RED(0), GOLD(1)
		s37.flags.clear()
		s37.player.position = Vector2(bx, 560)
		s37.player.velocity.y = -300.0
		s37._s37(s37.player.position, 0.016)
	_check(s37.bell_open, "37 ringing revealed TEAL->RED->GOLD unlocks door")
	s37._enter_court()
	s37.player.position = Vector2(s37.court_start + 300 + 240, 584)
	s37._tick_court(s37.player.position, 0.016)
	var rle: float = float(s37.court_start + 300)
	for bi in [0, 2, 1]: # Reversed [RED, GOLD, TEAL] -> TEAL(0), GOLD(2), RED(1)
		s37.flags.clear()
		s37.player.position = Vector2(rle + 1080 + bi * 150, 560)
		s37.player.velocity.y = -300.0
		s37._tick_court(s37.player.position, 0.016)
	_check(s37.bell2_open, "37 CANTEEN reversed order TEAL->GOLD->RED unlocks door")

	# 38: 1:59 PM clock rewind
	var s38 = await _load_stage(38)
	s38.player.position = Vector2(820, 550)
	s38.player.velocity.y = -300.0
	s38._s38(s38.player.position, 0.016)
	_check(s38.clock_open and s38.clock_mins == -1, "38 hitting -1 MIN opens 1:59 PM stairwell")

	# 39: Wall-folder deduction order + shy door
	var s39 = await _load_stage(39)
	for px in [1700, 1280, 1490]: # BLUE, RED, GREEN
		s39.player.position = Vector2(px, 584)
		s39._s39(s39.player.position, 0.016)
	_check(s39.folder_open, "39 stepping BLUE->RED->GREEN opens cabin")
	s39._enter_court()
	s39.player.position = Vector2(s39.court_start + 300 + 800, 584)
	s39.player.sprite.flip_h = true
	for i in 55: s39._tick_court(s39.player.position, 0.016)
	_check(s39.shy_open_amt > 0.72 and s39.objects.eye_sign.state == 1, "39 looking away opens shy door")

	# 40: Fake APPROVED! writes zero records; real form requires jump
	var s40 = await _load_stage(40)
	s40._enter_court()
	s40.player.position = Vector2(s40.court_exit - 95, 584)
	await _step(6)
	_check(s40.flags.has("celebrate") and not s40.recovered, "40 triggers fake APPROVED! getaway")
	_check(not s40.records.has_section("best") and not s40.records.has_section("tickets"), "40 fake finish writes zero records")
	s40.player.position = Vector2(s40.court_start + 300 + 1800, 584)
	s40._block_gate(s40.player.position, s40.court_start + 300 + 1220, false, "Clock ticked!", "c40_test")
	_check(s40.player.position.x > s40.court_start + 300 + 1700, "40 closed gate never teleports player backwards")
	s40.pose_required = true; s40.in_court = false
	s40.player.position = Vector2(540, 232)
	s40._s40(s40.player.position, 0.016)
	_check(not s40.player.entering, "40 standing on form mat does not finish")
	s40.player.position = Vector2(540, 160)
	s40._s40(s40.player.position, 0.016)
	_check(s40.player.entering, "40 jumping on form triggers PASSED! stamp")

	# Trap memory + pause + ticket persistence check on Stage 31
	s31 = await _load_stage(31)
	s31.punch.collected = true
	s31._miss_trap("shred_gap", "fall")
	await _step(52)
	_check(s31.attempt == 2 and s31.retry_clues.keys() == ["shred_gap"] and s31.punch.collected, "31 preserves ticket and isolates shred_gap clue")
	var clock_before: float = s31.age
	s31._toggle_pause()
	await _step(8)
	_check(s31.pause_open and is_equal_approx(s31.age, clock_before), "Pause freezes office clock")
	s31._toggle_pause()

	root.get_node("GameSound").stop_all()
	for i in 10:
		OS.delay_msec(10)
		await process_frame
	print("Office failures: ", failed)
	quit(1 if failed else 0)
