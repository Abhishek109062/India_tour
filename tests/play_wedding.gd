extends SceneTree
## Only inputs move the runner. Use --gestures to steer with the actual joystick.
var route := preload("res://tests/route_input.gd").new()
var records := ConfigFile.new()
var changed := OS.get_cmdline_user_args().has("--rematch")
var stage := 20
var level
var ticks := 0
var jumped := {}
var ended := false

func _initialize() -> void:
	change_scene_to_file.call_deferred("res://scenes/wedding_21.tscn")

func _physics_process(_dt: float) -> bool:
	if not current_scene or ended: return false
	if current_scene != level:
		level = current_scene
		level.save_records = false
		level.records = records
		stage += 1
		if stage == 31:
			if level.street_number != 31 or records.get_section_keys("tickets").size() != 10 or records.get_section_keys("best").size() != 10:
				return _fail("Incomplete handoff or records")
			print("PASS  All ten wedding tickets and clears. Stage 30 entered Chapter 4 Stage 31.")
			_drain(0)
			return false
		if level.street_number != stage: return _fail("Wrong scene")
		print("Playing ",stage)
		jumped.clear()
		ticks = 0
		if changed:
			for key in level.rules: level.rematch[key] = true
			level._reset_room()
	ticks += 1
	var p = level.player
	if p.dying or ticks > 4600: return _fail("Hit or stalled: " + level.pending_helper)
	if (p.entering or p.finished) and not jumped.has("time"):
		jumped.time = true
		print("Time ",stage," ",ticks/60.0)
	if p.entering or p.finished:
		if not level.punch.collected: return _fail("Ticket missed")
		route.send(root,"move_left",false)
		route.send(root,"move_right",false)
		if p.finished and stage == 30 and level.story_time <= 0:
			if level.pause_open and level.browser:
				route.send(root,"jump",false)
				level.browser._launch(31)
			else:
				route.send(root,"jump",true)
		return false
	var x: float = p.position.x
	var drive := 1
	var marks: Array = []
	if level.in_court:
		var k: String = level._nearest_key(x)
		var c: int = level.centres[k]
		var u := x-c
		var t: float = level.timers.get(k,0)
		match level.models.get(k,""):
			"rolling","runner_guest":
				var start := -182 if changed else -134
				if k=="reverse": start = 38 if changed else -58
				if k=="cousin": start += 68
				if k=="sentry": start = -180 if changed else -135
				marks = [c+start]
			"beam","cannon":
				if k=="portrait": marks = [c-142]
				else:
					if u>=-307 and t<(2.46 if changed else 1.55): drive = 0
					if k=="tea": marks = [c-140]
			"pendulum":
				if u>=-232 and t<(2.02 if changed else 1.62): drive = 0
			"pots","jack": marks = [c-149]
			_:
				if k=="remix":
					if t>=.5 and t<(2.5 if changed else 1.91): drive = 0
				elif level.planks.has(k+"_a"):
					marks = [c-371,c-108,c+153]
				elif level.planks.has(k):
					marks = [c-291,c+25]
		if stage==29 and x>level.court_exit-400:
			marks = [level.court_exit-340]
			if x>level.court_exit-179 and not level.recovered: drive = 0
		if stage==30 and level.flags.has("celebrate"):
			marks = []
			if not level.recovered:
				drive = -1 if x>level.court_exit-450 else 0
				marks = [level.court_exit-323]
	elif level.court_done and not level.pose_required:
		drive = 0
	else:
		match stage:
			21:
				marks = [570 if changed else 628]
				var takeoff := 1480 if changed else 1335
				if x>=takeoff and not jumped.has("gate_jump"):
					jumped.gate_jump = true
					marks = [takeoff]
				if x>=1510 or jumped.has("back"):
					jumped.back = true
					drive = -1 if x>1055 else 0
			22: marks = [550,1045,1340,1615]
			23:
				if x>=1065 and level.ride_time<2.38: drive = 0
				if level.timers.has("reversal") and level.timers.reversal<1.13: drive = 0
				marks = [1610]
			24:
				if x>=445 and level.timers.get("steam",0)<(2.23 if changed else 1.16): drive = 0
				if x>=940 and level.timers.get("queue",0)<(.93 if changed else .44): drive = 0
				marks = [550,955,1285]
			25:
				if level.returning:
					drive = -1
					marks = [1170,851,604 if changed else 555]
				else:
					marks = [400,650,948]
			26:
				var t: float = level.timers.get("dance",0)+(.66 if changed else 0)
				if x>=647 and t<2.77: drive = 0
				if x>=1175 and t<5.5: drive = 0
				marks = [766]
				if x>=1510 and level.timers.get("confetti",0)<(2.35 if changed else 1.32): drive = 0
			27:
				drive = -1
				if x<=1660 and x>995 and not jumped.has(995): drive = 0
				marks = [1940,995]
			28:
				marks = [563,1100]
				if x>=1410 and not level.flags.has("broken"): drive = 0
			29:
				var t: float = level.timers.get("spot",0)
				if x>=651 and t<(2.95 if changed else 2.1): drive = 0
				if x>=955 and t<(5.48 if changed else 4.56): drive = 0
				if x>=1280 and t<(7.8 if changed else 6.88): drive = 0
				marks = [1445]
				if x>=1818 and not level.returning: drive = 0
			30:
				if level.pose_required:
					if x>=537: drive = 0
					marks = [484]
				elif level.returning:
					drive = -1
					marks = [2050,1850,1265 if changed else 1204]
				else:
					if x>=417 and jumped.has(416) and level.timers.get("ribbon",0)<(1.87 if changed else .62): drive = 0
					marks = [416,1165,1470,1770]
	var jump := false
	for mark in marks:
		if jumped.has(mark): continue
		if (x<=mark if drive<0 else x>=mark) and p.is_on_floor() and drive != 0:
			jumped[mark] = true
			jump = true
		break
	if jump: print("  takeoff ",p.position)
	var plan := route.visit(level, drive, jump) if level.in_court else [drive, jump]
	route.send(root,"move_left",plan[0]<0)
	route.send(root,"move_right",plan[0]>0)
	route.send(root,"jump",plan[1])
	return false

func _fail(reason: String) -> bool:
	push_error("Stage %d at %s on tick %d: %s" % [stage,level.player.position,ticks,reason])
	_drain(1)
	return false

func _drain(code: int) -> void:
	ended = true
	level.set_physics_process(false)
	level.player.set_physics_process(false)
	root.get_node("GameSound").stop_all()
	for i in 12:
		OS.delay_msec(10)
		await process_frame
	quit(code)
