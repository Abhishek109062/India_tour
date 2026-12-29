extends SceneTree
## Medals, chai stops, Ulta mode, the cast and the quick respawn.
## Optional shard: -- --stages 1-20 checks only those stages.
const Chapters = preload("res://scripts/chapters.gd")
const Cast = preload("res://scripts/cast.gd")
const Extras = preload("res://scripts/extras.gd")
var failed := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok: failed += 1
	print("PASS  " if ok else "FAIL  ", label)

func _load(id: int) -> Node:
	change_scene_to_file(Chapters.path(id))
	for i in 6: await physics_frame
	current_scene.save_records = false
	current_scene.records.clear()
	return current_scene

func _run() -> void:
	var first := 1
	var last: int = Chapters.BOOK.size() * Chapters.CHAPTER_SIZE
	var args := OS.get_cmdline_user_args()
	if args.has("--stages"):
		var span := args[args.find("--stages") + 1].split("-")
		first = int(span[0])
		last = int(span[1])
	for id in range(first, last + 1):
		_check(Chapters.PAR.get(id, 0) > 0, "Stage %02d has a FAST time" % id)
		var level = await _load(id)
		_check(level.extras.heckler != null, "Stage %02d has a local at the start" % id)
		if not Extras.CHAI.has(id) and not level.has_method("chai_spot"):
			_check(false, "Stage %02d has a chai stop" % id)
			continue
		var spot: Vector2 = level.extras.chaiwala.position
		_check(not level.extras._floor_near(spot.x + 40, spot.y).is_empty(), "Stage %02d chaiwala stands on a floor" % id)
		# Stand in for the runner at the counter. Only this node's clock is under test.
		var p: CharacterBody2D = level.player
		level.set_physics_process(false)
		p.level_width = 99999.0
		p.exit_x = 99999.0
		p.position = spot + Vector2(30, 0)
		p.velocity = Vector2.ZERO
		for i in 90:
			await physics_frame
			level.extras.tick(1.0 / 60)
		_check(level.extras.had_chai and not p.dying, "Stage %02d serves chai to a patient runner" % id)
	if first == 1:
		await _systems()
	for i in 10:
		OS.delay_msec(12)
		await process_frame
	print("Extras failures: ", failed)
	quit(1 if failed else 0)

func _systems() -> void:
	var level = await _load(3)
	var p: CharacterBody2D = level.player
	level._start_death("Test", "auto")
	for i in 16: await physics_frame
	_check(p.dying, "The death pose holds for a moment")
	Input.action_press("jump")
	for i in 3: await physics_frame
	Input.action_release("jump")
	_check(not p.dying and level.attempt == 2, "Jump cuts straight to the retry")
	_check(level.extras.falls.size() == 1, "A garlanded photo marks the spot")
	level.extras.had_chai = true
	level.extras.elapsed = 5.0
	level._record_clear()
	_check(Chapters.medals(level.records, 3) == [false, true, false, true], "A clear banks chai and speed, not a first try")
	level.attempt = 1
	level.extras.elapsed = 500.0
	level._record_clear()
	_check(Chapters.medals(level.records, 3) == [false, true, true, true] and level.records.get_value("time", "3") == 5.0, "Medals only accumulate")
	await process_frame
	_check(root.get_node_or_null("ClearBanner") != null, "The clear banner outlives the stage")
	Chapters.ulta = true
	for id in [4, 14, 24, 34]:
		level = await _load(id)
		_check(level.attempt == 1 and level.extras.badge != null, "Ulta %02d starts on the first attempt with a badge" % id)
		var hidden := true
		for clue in level.retry_clues.values(): hidden = hidden and clue.get_child_count() == 0
		_check(hidden, "Ulta %02d gives no clues away" % id)
		level._record_clear()
		_check(not level.records.has_section("best") and level.records.has_section_key("ulta", str(id)), "Ulta %02d keeps its own records" % id)
	Chapters.ulta = false
	var book := ConfigFile.new()
	_check(Cast.unlocked(Cast.LIST[0], book) and not Cast.unlocked(Cast.LIST[1], book), "Only Chhotu runs on day one")
	for i in Cast.LIST[1].need: book.set_value("tickets", str(i + 1), true)
	_check(Cast.unlocked(Cast.LIST[1], book) and not Cast.unlocked(Cast.LIST[2], book), "Tickets unlock the next runner")
	for i in 10: book.set_value("ulta", str(11 + i), 1)
	_check(Cast.unlocked(Cast.LIST[-1], book), "An Ulta chapter wakes the bhoot")
	for who in Cast.LIST: _check(Cast.texture(who.id) != null, "Art for " + who.name)
