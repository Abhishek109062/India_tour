extends "res://scripts/main.gd"
## Stage kit for Chapters 5 onward. A chapter script lays out terrain and rigs
## from left to right with a cursor. Each rig owns its clue, its changed form
## and an autopilot hint. See STAGE_KIT.md.
const Rigs = preload("res://scripts/kit_rigs.gd")
const Daily = preload("res://scripts/daily.gd")
const Visitors = preload("res://scripts/guest_rigs.gd")
const FLOOR := 600.0
var rules := {}
var rematch := {}
var rigs: Array[Rigs.Rig] = []
var saves: Array[Vector2] = []
var saved := 0
var cx := 0.0
var cy := FLOOR
var goal := Vector2.ZERO
var gate: Node2D
var gate_text: Label
var ticket_at := Vector2.ZERO
var chai_at := Vector2.INF
var walls: Array[String] = []
var wall_turn := 0
var last_roof := FLOOR
var roofs: Array[Vector3] = []
var toy: Node2D
var backdrop := ""
var clock := 0.0
## The way gravity should point this tick. Fields set it to -1.
var want_pull := 1.0
## Seconds left of a frozen set. Rigs get no time while it runs.
var held := 0.0
## True while a retake runs the runner backwards. Nothing can hurt then.
var rewinding := false
# A second cursor, for ceilings.
var tx := 0.0
var ty := 190.0
var lids: Array[Vector2] = []

# --- A chapter overrides these ---
func _layout(_id: int) -> void: pass
## Daily-run chunks as [tier, callable]. Each starts on safe ground near FLOOR.
func _chunks() -> Array: return []
func _dress() -> void: pass
func _world(_delta: float) -> void: pass
func _room_reset() -> void: pass
func _build_gate(_node: Node2D) -> void: pass
func _ending() -> Array: return ["CHAPTER CLEARED!", "Bas. Done."]

func _ready() -> void:
	sky_sprite = GameFX.add_sky_backdrop(self, Color.WHITE, 1)
	if not backdrop.is_empty():
		sky_sprite.texture = load(backdrop)
		sky_sprite.set_meta("base_height", 780.0)
	daily = not Daily.run.is_empty()
	if daily: _build_daily()
	else: _layout(street_number)
	player.position = Vector2(150, FLOOR)
	player.level_width = cx
	player.exit_x = cx + 9999
	player.fall_y = 790
	player.z_index = 5
	player.replay_on_jump = false
	# A sinking raft or gondola must not weaken the jump off it.
	player.platform_on_leave = CharacterBody2D.PLATFORM_ON_LEAVE_ADD_UPWARD_VELOCITY
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	add_child(player)
	camera.position = Vector2(640, 360)
	add_child(camera)
	gate = Node2D.new()
	gate.position = goal
	add_child(gate)
	_build_gate(gate)
	for rig in rigs:
		if not rig.key.is_empty(): rules[rig.key] = [rig.mark, rig.quip, rig.plate]
	_start_street(street_number, ticket_at)
	_dress()
	_reset_room()
	if daily: _open_daily()

func chai_spot() -> Vector2:
	return chai_at if chai_at != Vector2.INF else saves[-1] - Vector2(30, 0)

# --- Terrain ---
func solid(x: float, y: float, w: float, h: float, one_way := false) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = Vector2(x, y)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(w, h)
	shape.position = bounds.size * .5
	shape.shape = bounds
	shape.one_way_collision = one_way
	body.add_child(shape)
	add_child(body)
	return body

func roof(w: float, y := cy) -> void:
	# Rigs waiting for this roof settle onto it if its height changed.
	for rig in rigs:
		if y != cy and rig.position.x >= cx and rig.position.y == cy:
			rig.position.y = y
			rig.mark.y += y - cy
	cy = y
	if y < last_roof - 8 and not rigs.is_empty() and not rigs[-1].lifts:
		add_rig(Rigs.Step.new(), cx, y)
	last_roof = y
	var body := solid(cx, y, w, 900 - y)
	var face := Rigs.Wall.new()
	face.texture = load(walls[wall_turn % walls.size()])
	face.size = Vector2(w, 900 - y)
	body.add_child(face)
	roofs.append(Vector3(cx, y, w))
	cx += w

## A gap after this roof. Wide ones need the chapter's own verb.
func gap(w: float, wide := false) -> Rigs.Gap:
	var rig := Rigs.Gap.new()
	rig.width = w
	rig.wide = wide
	add_rig(rig, cx + 44, cy, tag("gap"))
	cx += 44 + w
	next_wall()
	return rig

## Ceiling from the second cursor. Runners with flipped gravity walk under it.
func lid(w: float) -> void:
	var body := solid(tx, -260, w, ty + 260)
	var face := Rigs.Wall.new()
	face.texture = load(walls[(wall_turn + 1) % walls.size()])
	face.size = Vector2(w, ty + 260)
	face.position.y = ty + 260
	face.scale.y = -1
	body.add_child(face)
	lids.append(Vector2(tx, tx + w))
	tx += w

func lid_gap(w: float, wide := false) -> Rigs.Gap:
	var rig := Rigs.Gap.new()
	rig.width = w
	rig.wide = wide
	hang(rig, 44, tag("gap"))
	tx += 44 + w
	return rig

## Hang any rig from the ceiling, `dx` past the ceiling cursor.
func hang(rig: Rigs.Rig, dx: float, key := "") -> Rigs.Rig:
	rig.over = true
	rig.scale.y = -1
	add_rig(rig, tx + dx, ty, key)
	if not rig is Rigs.Gap: rig.mark.y = ty + 60
	return rig

func next_wall() -> void: wall_turn += 1

func ledge(x: float, y: float, w: float) -> StaticBody2D:
	var body := solid(x, y, w, 30, true)
	var face := Rigs.Wall.new()
	face.texture = load(walls[wall_turn % walls.size()])
	face.size = Vector2(w, 42)
	body.add_child(face)
	return body

func picture(file: String, x: float, bottom: float, z := 0, factor := 1.0) -> Sprite2D:
	return GameFX.prop(self, file, x, bottom, factor, z)

func add_rig(rig: Rigs.Rig, x: float, y := cy, key := "") -> Rigs.Rig:
	rig.stage = self
	rig.position = Vector2(x, y)
	rig.key = key
	if rig.mark == Vector2.ZERO: rig.mark = Vector2(x - 95, y)
	rigs.append(rig)
	add_child(rig)
	rig.build()
	return rig

func tag(prefix: String) -> String:
	var n := 0
	for rig in rigs:
		if rig.key.begins_with(prefix + "_"): n += 1
	return "%s_%d" % [prefix, n]

## Safe ground with a pennant. Everything after it starts out of reach.
func save() -> void:
	roof(170)
	saves.append(Vector2(cx - 95, cy))
	var flag := Rigs.Pennant.new()
	flag.position = saves[-1] - Vector2(34, 0)
	flag.name = "Pennant%d" % saves.size()
	add_child(flag)

func bonus(dx: float, up: float) -> void: ticket_at = Vector2(cx + dx, cy - up)

func finish(w := 420.0) -> void:
	roof(w)
	goal = Vector2(cx - 150, cy)

# --- Stage loop ---
func _physics_process(delta: float) -> void:
	if pause_open: return
	if player.finished and daily:
		if story_time > 0: return
		message.show()
		message.text = "Swipe up or press Space to go home."
		if player.wants_jump():
			Daily.run = {}
			get_tree().change_scene_to_file.call_deferred(Chapters.HOME)
		return
	if player.finished:
		if story_time <= 0 and player.wants_jump() and street_number % Chapters.CHAPTER_SIZE == 0:
			var next := Chapters.chapter(street_number) + 1
			if next < Chapters.BOOK.size() and not Chapters.ulta: _open_browser(next)
			else: Chapters.play(self, Chapters.BOOK[next - 1].first)
		return
	_follow_camera(player.position.x + 150)
	if player.dying or player.entering or _tick_extras(delta): return
	# CUT! Everything on the set stops except the runner.
	held = maxf(0, held - delta)
	var step := 0.0 if held > 0 else delta
	clock += step
	# Zones claim these again each tick while the runner is inside them.
	player.water_y = INF
	player.traction = 1.0
	want_pull = 1.0
	if saved < saves.size() and player.is_on_floor() and player.position.x >= saves[saved].x and absf(player.position.y - saves[saved].y) < 4:
		player.spawn = saves[saved]
		saved += 1
		get_node("Pennant%d" % saved).wave = true
		if daily: _pass_chunk()
	if daily and extras.had_chai and not refilled:
		# Standing still for chai is worth a cup.
		refilled = true
		cups = mini(Daily.CUPS, cups + 1)
		cup_board.update(cups, saved)
	_world(delta)
	for rig in rigs:
		rig.tick(player, step)
		if player.dying: return
	if not player.can_flip: player.set_pull(want_pull)
	if player.is_on_floor() and absf(player.position.x - goal.x) < 30 and absf(player.position.y - goal.y) < 6:
		player.begin_door_entry(goal - Vector2(0, 28))

func blame(rig: Rigs.Rig, cause := "auto") -> void:
	if rewinding: return
	if rig.key.is_empty(): _start_death(rig.quip, cause)
	else: _miss(rig.key, rig.mark, rig.quip, cause, rig.plate)

func _on_fall() -> void:
	if player.dying or rewinding: return
	var pick: Rigs.Rig = null
	var best := INF
	for rig in rigs:
		var d := rig.fall_distance(player.position.x)
		if d < best:
			best = d
			pick = rig
	if pick: blame(pick, "fall")
	else: _start_death("Gravity says hi!", "fall")

func _reset_room() -> void:
	clock = 0
	held = 0
	rewinding = false
	for rig in rigs:
		rig.alt = rematch.has(rig.key)
		rig.age = -1
		rig.reset()
		if retry_clues.has(rig.key): retry_clues[rig.key].position.x = rig.mark.x
	_room_reset()

func _retry() -> void:
	if daily:
		cups -= 1
		cup_board.update(cups, saved)
		if cups <= 0:
			_end_daily(false)
			return
	_begin_retry()
	for key in retry_clues: rematch[key] = true
	_reset_room()
	player.respawn()

func _finish() -> void:
	if daily:
		_end_daily(true)
		return
	_record_clear()
	if street_number % Chapters.CHAPTER_SIZE != 0:
		Chapters.play(self, street_number + 1)
		return
	GameFX.confetti($TouchControls, 80)
	var index := Chapters.chapter(street_number)
	var lines := _ending()
	_show_story(lines[0], "%s\n%d / 10 bonus tickets punched" % [lines[1], Chapters.count(records, "tickets", index)])
	message.text = "Swipe up or press Space for the next story." if index + 1 < Chapters.BOOK.size() else "Swipe up or press Space to replay this story."
	story_layer.tree_exited.connect(message.show)

# --- Aaj Ka Chakkar ---
var daily := false
var cups := Daily.CUPS
var refilled := false
var cup_board: Control
var day_file := ConfigFile.new()
var dice := RandomNumberGenerator.new()

## A multiple of ten between two values, from the day's dice.
func roll(low: int, high: int) -> int: return low + dice.randi_range(0, (high - low) / 10) * 10

func _build_daily() -> void:
	dice.seed = hash("chakkar-%d" % Daily.run.seed)
	roof(640)
	var last := -1
	var own := _chunks()
	var visits := _visits()
	var seen := []
	for slot in Daily.TIERS.size():
		var tier: int = Daily.TIERS[slot]
		if slot in Daily.VISITS:
			# A street, station, wedding or office drops in on the day's theme.
			var open := []
			for i in visits.size():
				if visits[i][0] == tier and not i in seen: open.append(i)
			seen.append(open[dice.randi_range(0, open.size() - 1)])
			visits[seen[-1]][1].call()
			roof(170, FLOOR)
			save()
			continue
		var choices := []
		for i in own.size():
			if own[i][0] == tier and i != last: choices.append(i)
		last = choices[dice.randi_range(0, choices.size() - 1)]
		own[last][1].call()
		roof(170, FLOOR)
		save()
	finish(560)
	ticket_at = Vector2(-900, -900)
	chai_at = saves[4] - Vector2(30, 0)

## Traps on loan from Chapters 1 to 4, on flat ground.
func _visits() -> Array:
	return [
		[1, func():
			Visitors.ball(self, cx + 60, cy, 700)
			roof(860)],
		[1, func():
			Visitors.falling(self, cx + 330, cy, "suitcase", "Excess baggage!")
			roof(520)],
		[1, func():
			Visitors.hopper(self, cx + 300, cy, "goat", roll(0, 20) * .1)
			roof(480)],
		[2, func():
			Visitors.crowd(self, cx + 260, cy, roll(0, 20) * .1)
			Visitors.crowd(self, cx + 640, cy, roll(0, 20) * .1)
			roof(860)],
		[2, func():
			Visitors.totka(self, cx + 240, cy)
			roof(760)
			gap(roll(140, 180))
			roof(280)],
		[2, func():
			Visitors.diver(self, cx + 60, cy, "drone", "Best angle, sir!", 760)
			roof(900)],
		[3, func():
			roof(120)
			Visitors.disco(self, cx, cy)
			roof(860)
			Visitors.hopper(self, cx + 200, cy, "uncle", roll(0, 20) * .1)
			roof(420)],
		[3, func():
			Visitors.double(self, cx + 440, cy)
			roof(980)
			Visitors.roller(self, cx + 40, cy, "jar", "Stay hydrated!", 760)
			roof(900)],
	]

func _open_daily() -> void:
	# Restarting from the pause page reuses the course, but only as practice.
	if Daily.run.live: Daily.run.practice = true
	Daily.run.live = true
	punch.hide()
	day_file = Daily.load_file()
	cup_board = preload("res://scripts/cups.gd").new()
	$TouchControls.add_child(cup_board)
	_notify_player("PRACTICE RUN" if Daily.run.practice else "AAJ KA CHAKKAR")

func _pass_chunk() -> void:
	cup_board.update(cups, saved)
	Daily.reached(day_file, saved)

func _end_daily(won: bool) -> void:
	player.finished = true
	player.velocity = Vector2.ZERO
	if won: GameFX.confetti($TouchControls, 80)
	GameFX.play(self, "victory" if won else "wah", -5)
	var notes := "Practice run. Today’s score stands." if Daily.run.practice else "Streak: %d day%s. New course tomorrow." % [Daily.streak(day_file, Daily.run.seed), "" if Daily.streak(day_file, Daily.run.seed) == 1 else "s"]
	_show_story("CHAKKAR COMPLETE!" if won else "CHAI KHATAM!", "%d / %d cleared\n%s" % [saved, Daily.CHUNKS, notes])
