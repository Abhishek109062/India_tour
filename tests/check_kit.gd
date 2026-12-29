extends SceneTree
## The rules every kit stage (41 onward) must keep: quiet first encounters, one
## clue per missed trap, stable changed forms, safe checkpoints and a clean pause.
## Optional shard: -- --stages 41-45
const Chapters = preload("res://scripts/chapters.gd")
const Rigs = preload("res://scripts/kit_rigs.gd")
var failed := 0
var level

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok: failed += 1
	print("PASS  " if ok else "FAIL  ", label)

func _load(id: int) -> void:
	change_scene_to_file(Chapters.path(id))
	for i in 6: await physics_frame
	level = current_scene
	level.save_records = false
	level.records.clear()

func _settle_death() -> void:
	for i in 90:
		await physics_frame
		if not level.player.dying: return

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var first := 41
	var last: int = Chapters.BOOK.size() * Chapters.CHAPTER_SIZE
	if args.has("--stages"):
		var span := args[args.find("--stages") + 1].split("-")
		first = int(span[0])
		last = int(span[1])
	for id in range(first, last + 1): await _stage(id)
	if first == 41: await _verbs()
	root.get_node("GameSound").stop_all()
	for i in 10:
		OS.delay_msec(12)
		await process_frame
	print("Kit failures: ", failed)
	quit(1 if failed else 0)

func _stage(id: int) -> void:
	await _load(id)
	var n := "Stage %d " % id
	var p: CharacterBody2D = level.player
	_check(level.rules.size() >= 3 and level.retry_clues.is_empty(), n + "opens with %d quiet traps" % level.rules.size())
	var wordy := []
	for key in level.rules:
		var words: int = level.rules[key][1].split(" ", false).size()
		if words < 2 or words > 5: wordy.append(level.rules[key][1])
	_check(wordy.is_empty(), n + "keeps failure text short %s" % [wordy])
	# Idle at each checkpoint in both forms.
	var unsafe := []
	for changed in [false, true]:
		for i in range(-1, level.saves.size()):
			level.rematch.clear()
			if changed:
				for key in level.rules: level.rematch[key] = true
			var spot: Vector2 = Vector2(150, level.FLOOR) if i < 0 else level.saves[i]
			p.spawn = spot
			level._reset_room()
			p.respawn()
			for t in 420:
				await physics_frame
				if p.dying: break
			if p.dying or absf(p.position.x - spot.x) > 3: unsafe.append("%d%s" % [i, " changed" if changed else ""])
			await _settle_death()
	_check(unsafe.is_empty(), n + "checkpoints are safe to idle on %s" % [unsafe])
	# One miss changes one trap, and keeps it changed.
	level.rematch.clear()
	level.retry_clues.clear()
	level._reset_room()
	p.spawn = Vector2(150, level.FLOOR)
	p.respawn()
	var target: Rigs.Rig = null
	for rig in level.rigs:
		if not rig.key.is_empty():
			target = rig
			break
	for round in 2:
		level.blame(target)
		_check(level.retry_clues.size() == 1 and level.retry_clues[target.key].visible == (round > 0), n + ("shows no clue before the first retry" if round == 0 else "keeps one clue on later misses"))
		await _settle_death()
	var altered := []
	for rig in level.rigs:
		if not rig.key.is_empty() and rig.alt: altered.append(rig.key)
	_check(altered == [target.key] and level.retry_clues[target.key].visible, n + "changes only the missed trap")
	# Falling blames the gap underfoot.
	var wrong := []
	for rig in level.rigs:
		if rig is Rigs.Gap:
			p.pull = -1.0 if rig.over else 1.0
			p.position = Vector2(rig.position.x + rig.width * .5, 760)
			level._on_fall()
			if not level.retry_clues.has(rig.key): wrong.append(rig.key)
			await _settle_death()
	_check(wrong.is_empty(), n + "remembers the gap that caught you %s" % [wrong])
	var before: float = level.clock
	level._toggle_pause()
	for i in 20: await physics_frame
	_check(level.clock == before, n + "freezes its clock while paused")

func _verbs() -> void:
	await _load(41)
	var p: CharacterBody2D = level.player
	for i in 5: await physics_frame
	var opened := []
	p.glided.connect(func(open): opened.append(open))
	for press in 3:
		Input.action_press("jump")
		await physics_frame
		Input.action_release("jump")
		for i in 12: await physics_frame
	_check(opened == [true, false], "The kite opens once per jump and folds on the next press")
	for i in 60: await physics_frame
	_check(p.is_on_floor() and not p.glide_spent, "Landing readies the kite again")
	p.can_glide = false
	level.want_pull = -1.0
	level.set_physics_process(false)
	p.set_pull(-1)
	for i in 6: await physics_frame
	_check(p.up_direction == Vector2.DOWN and p.position.y < 600, "Flipped gravity pulls the runner up")
	p.respawn()
	await physics_frame
	_check(p.pull == 1.0 and p.up_direction == Vector2.UP and p.hitbox.position.y == -38, "Respawn restores normal gravity")
	await _load(66)
	p = level.player
	for i in 5: await physics_frame
	var pulls := []
	for press in 3:
		Input.action_press("jump")
		await physics_frame
		Input.action_release("jump")
		for i in 8: await physics_frame
		pulls.append(p.pull)
	_check(pulls == [1.0, -1.0, -1.0], "The hat turns the runner over once per leap")
	await _load(51)
	p = level.player
	p.position = Vector2(900, 640)
	for i in 90: await physics_frame
	_check(p.afloat() or absf(p.velocity.y) < 60, "The runner floats in a pool")
	_check(not p.dying and p.position.y < 700, "Bright water is safe to rest in")
	await _load(61)
	p = level.player
	p.position = Vector2(860, 599)
	for i in 80: await physics_frame
	_check(p.pull < 0 and p.is_on_floor() and absf(p.position.y - level.ty) < 2, "Purple light stands the runner on the ceiling")
