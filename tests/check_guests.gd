extends SceneTree
## The visiting traps of Chapters 1 to 4: quiet first meeting, one clue and one
## change after a real miss, checkpoints that survive a wait, and pause.
## Optional shard: -- --stages 1-20
const Chapters = preload("res://scripts/chapters.gd")
const Rigs = preload("res://scripts/kit_rigs.gd")
var failed := 0

func _initialize() -> void: _run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok: failed += 1
	print("PASS  " if ok else "FAIL  ", label)

func _run() -> void:
	var first := 1
	var last := 40
	var args := OS.get_cmdline_user_args()
	if args.has("--stages"):
		var span := args[args.find("--stages") + 1].split("-")
		first = int(span[0])
		last = int(span[1])
	for id in range(first, last + 1):
		change_scene_to_file(Chapters.path(id))
		for i in 6: await physics_frame
		var level = current_scene
		level.save_records = false
		if level.guests.rigs.is_empty():
			_check(id in [10, 20], "Stage %02d has no visitor by design" % id)
			continue
		if id > 20: level._enter_court()
		await _stage(level, id)
	for i in 10:
		OS.delay_msec(12)
		await process_frame
	print("Guest failures: ", failed)
	quit(1 if failed else 0)

func _stage(level, id: int) -> void:
	var guests = level.guests
	var p: CharacterBody2D = level.player
	var quiet := true
	for rig in guests.rigs: quiet = quiet and not rig.alt
	_check(quiet and level.retry_clues.is_empty(), "Stage %02d meets its visitors without a clue" % id)
	if id in [3, 4]:
		# Nobody gets this far before the taxi has driven off.
		level.driver.phase = level.driver.Phase.DONE
		level.driver.vehicle.hide()
	for at in guests.saves:
		_place(p, at + Vector2(6, 0))
		for i in 420: await physics_frame
		_check(not p.dying and level.attempt == 1 and p.spawn.x == at.x, "Stage %02d checkpoint at %d survives a long wait" % [id, at.x])
	var before: float = guests.clock
	level._toggle_pause()
	for i in 20: await physics_frame
	_check(level.pause_open and guests.clock == before, "Stage %02d pause stops the visitors" % id)
	level.browser._resume()
	await physics_frame
	var known := 0
	for rig in guests.rigs:
		if rig.key.is_empty(): continue
		await _miss(level, id, rig)
		known += 1
		var changed := 0
		var shown := 0
		for other in guests.rigs:
			changed += int(other.alt)
			if level.retry_clues.has(other.key) and level.retry_clues[other.key].visible: shown += 1
		_check(rig.alt and changed == known and shown == known, "Stage %02d %s changes alone and shows one clue" % [id, rig.key])
		_check(rig.quip.split(" ").size() in [2, 3, 4, 5], "Stage %02d %s keeps its joke short" % [id, rig.key])

func _place(p: CharacterBody2D, at: Vector2) -> void:
	p.position = at
	p.velocity = Vector2.ZERO

## Walk into the trap for real, with nobody steering well.
func _miss(level, id: int, rig) -> void:
	var p: CharacterBody2D = level.player
	var tries: int = level.attempt
	var dir: float = rig.dir if "dir" in rig else 1.0
	# A careless runner: stand in the middle, run through, or jump at the ball.
	_place(p, rig.position - Vector2(170 * dir, 0))
	for i in 900:
		if level.attempt > tries: break
		if not p.dying:
			if rig is Rigs.Cycle or rig is Rigs.Burst: _place(p, rig.position + Vector2(-10 * dir, 0))
			elif rig is Rigs.Disco: _place(p, rig.position + Vector2(45, 0))
			elif rig is Rigs.Drop: _place(p, Vector2(rig.position.x, rig.position.y))
			elif rig is Rigs.Roller or rig is Rigs.Strike: _place(p, rig.position + Vector2(60, 0))
			elif "hop" in rig and rig.hop > 0: _place(p, rig.position + Vector2(20, -110))
			elif "hop" in rig: _place(p, rig.position + Vector2(20, 0))
			else: _place(p, rig.position)
		await physics_frame
	_check(level.attempt == tries + 1 and level.retry_clues.has(rig.key), "Stage %02d %s can catch a careless runner" % [id, rig.key])
	for i in 3: await physics_frame
