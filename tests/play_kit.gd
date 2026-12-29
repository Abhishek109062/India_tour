extends SceneTree
## Clears every kit stage (41 onward) with player inputs only. Each rig's pilot()
## says how a careful player passes it, so new stages need no new route.
## -- --rematch plays every changed form. -- --stages 43-45 plays only those.
const Chapters = preload("res://scripts/chapters.gd")
const Daily = preload("res://scripts/daily.gd")
var route := preload("res://tests/route_input.gd").new()
var records := ConfigFile.new()
var args := OS.get_cmdline_user_args()
var changed := args.has("--rematch")
var first := 41
var last: int = Chapters.BOOK.size() * Chapters.CHAPTER_SIZE
var stage := 0
var level
var ticks := 0
var held := false
var best_x := 0.0
var best_tick := 0
var failed := 0
var ended := false
var ticket := false
var plain := false
var waiting := false

## -- --daily 1-20 plays the daily courses of days 1 to 20 instead of the stages.
var daily := args.has("--daily")

func _initialize() -> void:
	Daily.save_records = false
	if daily:
		var days := args[args.find("--daily") + 1].split("-")
		first = int(days[0])
		last = int(days[1])
	if args.has("--stages"):
		var span := args[args.find("--stages") + 1].split("-")
		first = int(span[0])
		last = int(span[1])
	_open.call_deferred(first)

func _open(id: int, again := false) -> void:
	stage = id
	ticks = 0
	best_x = 0.0
	best_tick = 0
	level = null
	waiting = true
	# The game may already be on its way there.
	for i in 3: await process_frame
	if daily:
		Daily.run = {"seed":id, "stage":Daily.theme(id), "practice":true, "live":false}
		change_scene_to_file(Chapters.path(Daily.run.stage))
		for i in 3: await process_frame
	elif again or not current_scene or current_scene.get("street_number") != id:
		change_scene_to_file(Chapters.path(id))
		for i in 3: await process_frame
	level = current_scene
	if not "rigs" in level:
		push_error("Stage %d did not load its script" % id)
		quit(1)
		return
	level.save_records = false
	level.records = records
	if changed:
		for key in level.rules: level.rematch[key] = true
		level._reset_room()
	waiting = false

func _send(drive: float, jump: bool) -> void:
	route.send(root, "move_left", drive < 0)
	route.send(root, "move_right", drive > 0)
	var press := jump and not held
	route.send(root, "jump", press)
	held = press

func _physics_process(_dt: float) -> bool:
	if ended or waiting or stage == 0: return false
	# Clearing a stage loads the next one, which frees this level.
	if not is_instance_valid(level) or current_scene != level:
		_close("")
		return false
	ticket = level.punch.collected
	ticks += 1
	var p = level.player
	if p.finished:
		_close("")
		return false
	if p.position.x > best_x + 5:
		best_x = p.position.x
		best_tick = ticks
	if p.dying or (ticks - best_tick > 60 * 9 and not p.entering):
		var near := []
		for rig in level.rigs:
			if absf(rig.position.x - p.position.x) < 420: near.append("%s@%d" % [rig.key, rig.position.x])
		_close("%s at %s, %s, near %s" % ["hit" if p.dying else "stalled", p.position, level.pending_helper, near])
		return false
	if p.entering:
		_send(0, false)
		return false
	var plan := {"drive":1.0, "jump":false}
	for rig in level.rigs:
		rig.pilot(p, plan)
	if plan.get("hold", false): plan.jump = false
	elif args.has("--tickets") and not ticket and not plain: _seek(p, plan)
	if level.has_method("pilot"): level.pilot(p, plan)
	_send(plan.drive, plan.jump)
	return false

## With --tickets, take any jump or kite whose arc crosses the gold ticket.
func _seek(p: CharacterBody2D, plan: Dictionary) -> void:
	var at: Vector2 = level.punch.position
	if absf(at.x - p.position.x) > 620 or plan.drive == 0: return
	for rig in level.rigs:
		# A short hop here would miss the far side. The gap's own jump is enough.
		if "wide" in rig and rig.position.x - p.position.x > -10 and rig.position.x - p.position.x < 290: return
		if "far_x" in rig and rig.riding(p) >= 0:
			if absf(at.x - p.position.x) < 34 and p.position.y - at.y < 186: plan.jump = true
			return
	if p.afloat():
		if p.velocity.y > -170 and _arc(p.position, Vector2(270, -462), at, false): plan.jump = true
	elif p.is_on_floor():
		if not plan.jump and _arc(p.position, Vector2(300, -470), at, false): plan.jump = true
	elif p.can_glide and not p.gliding and not p.glide_spent and p.velocity.y > -60 and _arc(p.position, Vector2(300, -60), at, true): plan.jump = true
	elif not p.gliding and absf(at.x - p.position.x) < 150 and at.y < p.position.y - 60 and p.velocity.y < -150:
		plan.drive = 0 if absf(at.x - p.position.x) < 14 else signf(at.x - p.position.x)

func _arc(from: Vector2, speed: Vector2, at: Vector2, kite: bool) -> bool:
	for i in 110:
		speed.y += 980 / 60.0
		if kite: speed.y = minf(speed.y, 85)
		from += speed / 60
		if absf(from.x - at.x) < 26 and from.y - at.y > -4 and from.y - at.y < 82: return true
	return false

func _close(problem: String) -> void:
	_send(0, false)
	if args.has("--tickets"):
		# Some tickets hang on the normal route, others need a detour. Either proves it.
		if not ticket and not plain:
			plain = true
			_open(stage, true)
			return
		plain = false
		if ticket: problem = ""
	var name: String = Daily.NAMES[Daily.theme(stage)] if daily else Chapters.STORY_LINES[stage][0]
	waiting = true
	if problem.is_empty(): print("PASS  Stage %d %s cleared in %.1fs, ticket=%s" % [stage, name, ticks / 60.0, ticket])
	else:
		failed += 1
		print("FAIL  Stage %d %s: %s" % [stage, name, problem])
	if args.has("--tickets") and not ticket:
		failed += 1
		print("FAIL  Stage %d gold ticket missed" % stage)
	if is_instance_valid(level):
		level.set_physics_process(false)
		level.player.set_physics_process(false)
	if stage < last:
		_open(stage + 1)
		return
	ended = true
	root.get_node("GameSound").stop_all()
	for i in 10:
		OS.delay_msec(10)
		await process_frame
	quit(1 if failed else 0)
