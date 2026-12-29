extends SceneTree
## Solves all 10 escalating Lunch Break stages (31–40, 3 -> 13 live traps) using player inputs only.
var route := preload("res://tests/route_input.gd").new()
var records := ConfigFile.new()
var changed := OS.get_cmdline_user_args().has("--rematch")
var stage := 30
var level
var ticks := 0
var mem := {}
var ended := false

func _initialize() -> void:
	change_scene_to_file.call_deferred("res://scenes/office_31.tscn")

func _drive_and_jump(drive: int, do_jump: bool) -> void:
	route.send(root, "move_left", drive < 0)
	route.send(root, "move_right", drive > 0)
	route.send(root, "jump", do_jump)

func _dodge_traps(traps: Array[Dictionary], p: Vector2, drive: int, le: float) -> Array:
	var do_j := false
	for d in traps:
		var y: float = d.y
		if absf(p.y - y) > 130.0:
			continue
		var id: String = d.id
		var obj = level.objects[id]
		match d.kind:
			"staple":
				if absf(p.x - d.x) < 115.0 and obj.state in [1, 2] and drive > 0 and p.x < d.x + 18.0:
					do_j = true
				elif drive < 0 and p.x > d.x - 18.0 and absf(p.x - d.x) < 115.0 and obj.state in [1, 2]:
					do_j = true
			"tile":
				if drive > 0 and p.x >= d.x0 - 34.0 and p.x < d.x0 + 18.0 and level.player.is_on_floor():
					do_j = true
				elif drive < 0 and p.x <= d.x1 + 34.0 and p.x > d.x1 - 18.0 and level.player.is_on_floor():
					do_j = true
			"fan":
				if drive > 0 and p.x >= d.x - 102.0 and p.x < d.x - 62.0 and obj.state != 0:
					drive = 0
			"press":
				if d.brick == "" and drive > 0 and p.x >= d.x - 132.0 and p.x < d.x - 56.0 and obj.state != 0:
					drive = 0
			"chair":
				if drive > 0 and p.x < obj.position.x + 12.0 and obj.position.x - p.x < 165.0 and obj.state in [1, 2]:
					do_j = true
			"topple":
				if drive > 0 and p.x >= d.x - 165.0 and p.x < d.x - 125.0 and obj.state != 0 and obj.amount < 0.96:
					drive = 0
				elif drive > 0 and p.x >= d.x - 140.0 and p.x < d.x - 85.0 and obj.amount >= 0.96 and level.player.is_on_floor():
					do_j = true
			"type_zap":
				if drive > 0 and p.x >= d.x - 145.0 and p.x < d.x - 95.0 and obj.state != 0:
					drive = 0
	return [drive, do_j]

func _physics_process(_dt: float) -> bool:
	if not current_scene or ended:
		return false
	if current_scene != level:
		level = current_scene
		level.save_records = false
		level.records = records
		stage += 1
		if stage == 41:
			if level.street_number != 41 or records.get_section_keys("best").size() != 10:
				return _fail("Incomplete replay or best records")
			print("PASS  Solved all 10 escalating office stages (tickets=%d/10) and continued to 41." % records.get_section_keys("tickets").size())
			_drain(0)
			return false
		if level.street_number != stage:
			return _fail("Wrong scene %d" % level.street_number)
		print("Playing ", stage)
		mem.clear()
		ticks = 0
		if changed:
			for key in level.rules:
				level.rematch[key] = true
			level._reset_room()
	ticks += 1
	var p = level.player
	if p.dying or ticks > 7500:
		return _fail("Hit or stalled at %s (court=%s, hint=%s)" % [p.position, level.in_court, level.pending_helper])
	if (p.entering or p.finished) and not mem.has("done"):
		mem.done = true
		print("  Time %d: %.1fs (ticket=%s)" % [stage, ticks / 60.0, level.punch.collected])
	if p.entering or p.finished:
		if level.pause_open and level.browser:
			_drive_and_jump(0, false)
			level.browser._launch(41)
			return false
		_drive_and_jump(0, p.finished and stage == 40 and level.story_time <= 0)
		return false

	var x: float = p.position.x
	var drive := 1
	var do_jump := false
	var le := float(level.court_start + 300) if level.in_court else 0.0

	if level.in_court:
		match stage:
			31:
				if not level.token2_unlocked:
					if x < le + 390: drive = 1
					else:
						drive = 0
						if p.is_on_floor() and not mem.has("m_%d" % level.token2_val):
							mem["m_%d" % level.token2_val] = true; do_jump = true
			32:
				var mx := le + 520.0
				if not level.duplex_open:
					if x >= mx + 315.0: drive = 0
					if x >= mx + 45.0 and x < mx + 88.0 and p.is_on_floor() and not mem.has("dj"):
						mem.dj = true; do_jump = true
			33:
				if level.bricks2_dropped < 4:
					if x < le + 540: drive = 1
					elif x > le + 600: drive = -1
					else:
						drive = 0
						if p.is_on_floor() and not mem.has("b2_%d" % level.bricks2_dropped):
							mem["b2_%d" % level.bricks2_dropped] = true; do_jump = true
			34:
				if not level.relay_open and x >= le + 665.0 and x < le + 720.0 and p.is_on_floor() and not mem.has("rj"):
					mem.rj = true; do_jump = true
			35:
				if not level.scale2_open:
					if level.carry_weight > 1 and x < le + 750.0:
						drive = 1 if x < le + 680.0 else (-1 if x > le + 700.0 else 0)
					elif x >= le + 730.0 and x < le + 780.0 and p.is_on_floor() and not mem.has("s2j"):
						mem.s2j = true; do_jump = true
			36:
				if not level.quiet2_open and x > le and x < le + 1500.0:
					drive = 1 if (ticks % 2 == 0 and level.noise_db < 75.0) else 0
			37:
				if not level.bell2_open:
					var target_x: float = le + [1080.0, 1380.0, 1230.0][level.bell2_step]
					if not p.is_on_floor() and absf(x - target_x) < 70.0: drive = 0
					elif x < target_x - 10.0: drive = 1
					elif x > target_x + 10.0: drive = -1
					else:
						drive = 0
						if not mem.has("bl2_%d" % level.bell2_step):
							mem["bl2_%d" % level.bell2_step] = true; do_jump = true
				elif x >= le + 1600.0 and x < le + 1660.0 and p.is_on_floor() and not mem.has("c37j"):
					mem.c37j = true; do_jump = true
			38:
				if not level.elev_done:
					if x < le + 520.0: drive = 1
					elif not p.sprite.flip_h: drive = -1
					else: drive = 0
			39:
				if not level.shy_latched:
					if x < le + 1020.0: drive = 1
					elif level.shy_open_amt < 0.85:
						drive = -1 if not p.sprite.flip_h else 0
					else: drive = 1
			40:
				if level.flags.has("celebrate"):
					if not level.recovered:
						drive = -1 if x > level.court_exit - 420.0 else 0
						if x <= level.court_exit - 320.0 and p.is_on_floor() and not mem.has("stj"):
							mem.stj = true; do_jump = true
					else: drive = 1
				elif not level.clock40_open and x < le + 1320.0:
					if x < le + 370.0: drive = 1
					elif x > le + 390.0: drive = -1
					else:
						drive = 0
						if p.is_on_floor() and not mem.has("c40j"):
							mem.c40j = true; do_jump = true
				elif not level.duplex_open and x >= le + 1700.0:
					var mx40 := le + 1800.0 + 540.0
					if x >= mx40 + 315.0: drive = 0
					if x >= mx40 + 45.0 and x < mx40 + 88.0 and p.is_on_floor() and not mem.has("d40j"):
						mem.d40j = true; do_jump = true
				elif not level.shy_latched and x >= le + 3600.0:
					var door40 := le + 3600.0 + 1240.0
					if x < door40 - 180.0: drive = 1
					elif level.shy_open_amt < 0.85:
						drive = -1 if not p.sprite.flip_h else 0
					else: drive = 1
		if not (stage == 40 and level.flags.has("celebrate")):
			var adj: Array = _dodge_traps(level.court_traps, p.position, drive, le)
			drive = adj[0]; do_jump = do_jump or adj[1]
	elif level.court_done and not level.pose_required:
		drive = 0
	else:
		match stage:
			31:
				if not level.token_unlocked:
					if x < 980.0: drive = 1
					else:
						drive = 0
						if p.is_on_floor() and not mem.has("tok_%d" % level.token_val):
							mem["tok_%d" % level.token_val] = true; do_jump = true
				else:
					if (x >= 1675 and x < 1720 or x >= 1755 and x < 1795) and p.is_on_floor():
						do_jump = true
			32:
				if not level.gate_32_open:
					if x >= 1510.0: drive = 0
					if x >= 1195.0 and x < 1235.0 and p.is_on_floor() and not mem.has("t32"):
						mem.t32 = true; do_jump = true
			33:
				if level.bricks_dropped < 5:
					if x < 660.0: drive = 1
					elif x > 720.0: drive = -1
					else:
						drive = 0
						if p.is_on_floor() and not mem.has("b1_%d" % level.bricks_dropped):
							mem["b1_%d" % level.bricks_dropped] = true; do_jump = true
				elif x >= 1060.0 and x < 1110.0 and p.is_on_floor() and not mem.has("t33"):
					mem.t33 = true; do_jump = true
			34:
				if not level.ups_on:
					drive = -1 if x > 140.0 else 1
					if x <= 300.0 and x > 220.0 and p.is_on_floor() and not mem.has("t34"):
						mem.t34 = true; do_jump = true
				else: drive = 1
			35:
				if not level.scale_open:
					if x >= 1020.0 and x < 1070.0 and p.is_on_floor() and not mem.has("t35"):
						mem.t35 = true; do_jump = true
					elif level.carry_weight >= 3 and x > 1410.0: drive = -1
				# Jump past fake SAVED! bell at 1540 if not muted/avoided!
				if x >= 1465.0 and x < 1515.0 and not mem.has("d35j"):
					do_jump = true
				elif x >= 1515.0:
					mem.d35j = true
			36:
				if not level.quiet_open and x < 1800.0:
					if x >= 1060.0 and x < 1100.0 and level.noise_db < 35.0 and not mem.has("t36"):
						mem.t36 = true; do_jump = true
					else:
						drive = 1 if (ticks % 2 == 0 and level.noise_db < 75.0) else 0
			37:
				if not level.bell_open:
					var seq_x := [1840.0, 1440.0, 1640.0] # TEAL, RED, GOLD
					var tx: float = seq_x[level.bell_step]
					if not p.is_on_floor() and absf(x - tx) < 70.0: drive = 0
					elif x < tx - 10.0: drive = 1
					elif x > tx + 10.0: drive = -1
					else:
						drive = 0
						if not mem.has("bl1_%d" % level.bell_step):
							mem["bl1_%d" % level.bell_step] = true; do_jump = true
			38:
				if not level.clock_open:
					var mx38: float = level.objects.clk_minus.position.x
					if x < mx38 - 10.0: drive = 1
					elif x > mx38 + 10.0: drive = -1
					else:
						drive = 0
						if p.is_on_floor() and not mem.has("ckj"):
							mem.ckj = true; do_jump = true
			39:
				if not level.folder_open:
					var f_seq := [1700.0, 1280.0, 1490.0] # BLUE, RED, GREEN
					var fx: float = f_seq[level.folder_step]
					drive = 1 if x < fx - 12.0 else (-1 if x > fx + 12.0 else 0)
					if level.folder_step == 1 and x >= 1565.0 and x <= 1595.0 and p.is_on_floor():
						do_jump = true
			40:
				if level.pose_required:
					if x >= 535.0: drive = 0
					if x >= 485.0 and p.is_on_floor() and not mem.has("pz"):
						mem.pz = true; do_jump = true
				elif not level.token_unlocked:
					if x < 640.0: drive = 1
					else:
						drive = 0
						if p.is_on_floor() and not mem.has("t40_%d" % level.token_val):
							mem["t40_%d" % level.token_val] = true; do_jump = true
				elif level.bricks_dropped < 4:
					if x < 1160.0: drive = 1
					elif x > 1220.0: drive = -1
					else:
						drive = 0
						if p.is_on_floor() and not mem.has("b40_%d" % level.bricks_dropped):
							mem["b40_%d" % level.bricks_dropped] = true; do_jump = true
				elif x >= 1460.0 and x < 1520.0 and p.is_on_floor() and not mem.has("t40k"):
					mem.t40k = true; do_jump = true
		if not level.pose_required:
			var adj2: Array = _dodge_traps(level.open_traps, p.position, drive, 0.0)
			drive = adj2[0]; do_jump = do_jump or adj2[1]

	var plan := route.visit(level, drive, do_jump) if level.in_court else [drive, do_jump]
	_drive_and_jump(plan[0], plan[1])
	return false

func _fail(reason: String) -> bool:
	push_error("Stage %d at %s on tick %d: %s" % [stage, level.player.position, ticks, reason])
	_drain(1)
	return false

func _drain(code: int) -> void:
	ended = true
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	root.get_node("GameSound").stop_all()
	for i in 10:
		OS.delay_msec(10)
		await process_frame
	quit(code)
