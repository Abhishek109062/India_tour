extends Node2D

const Player = preload("res://scripts/player.gd")
const SHEET = preload("res://assets/references/generated-street-spritesheet.png")
const ROAD := 520.0
const STREET_02_LENGTH := 2300.0
const STREET_03_LENGTH := 3020.0
const STREET_04_LENGTH := 3060.0
const STREET_01_LENGTH := 1800.0
const STREET_01_GAP := Vector2(780, 940)
const STREET_01_WALK_OFFSET := 58.0
# Each gap keeps its own timing across retries so players can learn it.
const TRAP_RULES := [
	{"lead": 145.0, "delay": 0.12, "step_trigger": false},
	{"lead": 0.0, "delay": 0.28, "step_trigger": true},
	{"lead": 35.0, "delay": 0.06, "step_trigger": false},
]
const AUTO_ART := Rect2(1200, 780, 305, 215)
const AUTO_WARNING := 0.65
@export var street_number := 1
@export var enable_road_repairs := false
@export var show_test_menu := true
var moving_autos: Array[Dictionary] = []
const Driver = preload("res://scripts/street_challenge.gd")
var driver: Driver
var bridge_timer := 0.0
const RepairVisual = preload("res://scripts/road_repair.gd")
const RoadSurface = preload("res://scripts/road_surface.gd")
const GameFX = preload("res://scripts/game_fx.gd")
const AUTO_TEX = preload("res://assets/environments/street/props/city_auto.svg")
const EXIT_TEX = preload("res://assets/environments/street/props/exit_door.png")
@onready var sound := get_node("/root/GameSound")
const Chapters = preload("res://scripts/chapters.gd")
const Front = preload("res://scripts/front.gd")
const Cast = preload("res://scripts/cast.gd")
const Extras = preload("res://scripts/extras.gd")
const Guests = preload("res://scripts/guests.gd")
var extras: Extras
## Visiting traps, only in the hand-built stages of Chapters 1 to 4.
var guests: Guests
var browser: Front
var repair_visual: RepairVisual
var checkpoint := false
@onready var player := Player.new()
const TRAP_TAUNTS := ["MOVED IT!", "NICE JUMP!", "SIKE!", "GOTCHA!", "NOT HERE!"]
var attempt := 1
var traps: Array[Dictionary] = []
var ground_segments: Array[Dictionary] = []
@onready var camera := Camera2D.new()
var sky_sprite: Sprite2D
var falling_trap := -1
var helper_time := 0.0
var story_time := 0.0
var story_layer: CanvasLayer
var pending_helper := ""
var pause_open := false
var pause_button: Button
var world_width: float
# Per-scene memory. A death reveals only its own clue on the next spawn.
# A fresh scene (including a menu replay) has no knowledge of previous runs.
var retry_clues: Dictionary = {}

@onready var message: Label = $TouchControls/Message

func _ready() -> void:
	var level_length := _level_length()
	var sky_tint := Color("#c4bddd") if street_number == 3 else Color.WHITE
	sky_sprite = GameFX.add_sky_backdrop(self, sky_tint, street_number)
	# Crop source-image plinths and transparent padding. Anchor visible bases to the road.
	_grounded_prop("res://assets/environments/street/streetlight-grounded.png", 700 if street_number == 4 else 994, 1.24)
	if street_number == 1:
		GameFX.prop(self, "res://assets/environments/street/props/city_auto.svg", 1130, _walk_y() + 2.0, 0.96, 2)
	var tree_x := 1450 if street_number == 1 else (1390 if street_number == 3 else (1500 if street_number == 4 else 1850))
	_grounded_prop("res://assets/environments/street/tree-grounded.png", tree_x, 1.1, 8.0)
	if street_number == 2:
		_build_bus_stop()
	elif street_number == 3:
		_build_garage_start()
	elif street_number == 4:
		_build_market_start()
	else:
		GameFX.prop(self, "res://assets/environments/street/props/chai_stall.png", 154, ROAD + 2.0, 1.04)
		GameFX.prop(self, "res://assets/environments/street/props/wood_crate.png", 315, ROAD + 2.0, 0.92)
		GameFX.add_steam_emitter(self, Vector2(114, 424))
		_label("CHAI STALL", 82, 333, 144, 18, Color("#19242c"))
	for x in ([] if street_number == 1 else [1960]):
		_grounded_prop("res://assets/environments/street/streetlight-grounded.png", x, 1.24)
	GameFX.prop(self, "res://assets/environments/street/props/exit_door.png", level_length - 95, ROAD + 2.0, 0.96)
	_label("EXIT", level_length - 148, 350, 106, 20, Color("#19242c"))
	var road_start := 0.0
	var gaps := [STREET_01_GAP] if street_number == 1 else [Vector2(1530, 1700)]
	if street_number == 3:
		gaps = [Vector2(820, 970), Vector2(1260, 1410)]
	elif street_number == 4:
		gaps = [Vector2(540, 680), Vector2(900, 1330)]
	if street_number == 1 and enable_road_repairs:
		gaps[0] = Vector2(780, 1210)
	for gap in gaps:
		var left_idx := _add_ground_segment(road_start, gap.x)
		_build_trap(gap, left_idx)
		road_start = gap.y
	_add_ground_segment(road_start, level_length)

	if street_number == 2:
		_build_auto(1080, 760, 605, 125)
	elif street_number == 3 or street_number == 4:
		driver = Driver.new()
		driver.road_y = _walk_y()
		driver.z_index = 2
		driver.fake_departure = street_number == 4
		driver.bait_x = 1800
		driver.stop_x = 1750
		driver.start_x = 2200
		# Gone before the stretch that guests.gd adds.
		driver.leave_x = level_length - Guests.EXTRA[street_number] + 120
		driver.caught.connect(_driver_retry)
		add_child(driver)

	player.position = Vector2(380 if street_number == 3 else 340, _walk_y())
	player.fall_y = 680.0
	player.z_index = 3
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	player.jumped.connect(_on_player_jump_adaptive)
	player.level_width = level_length
	player.exit_x = level_length - 120
	player.replay_on_jump = street_number == 4
	add_child(player)
	camera.position = Vector2(640, 360)
	add_child(camera)
	_start_street(street_number)

const Hazard = preload("res://scripts/street_hazard.gd")
const Punch = preload("res://scripts/ticket_punch.gd")
const PUNCH_POSITIONS := [
	Vector2(1170, 434), Vector2(1010, 434), Vector2(1350, 430), Vector2(1115, 425),
	Vector2(1570, 150), Vector2(2295, 548), Vector2(2450, 295), Vector2(2100, 456),
	Vector2(1540, 454), Vector2(2240, 457)
]
var prank: Hazard
var punch: Punch

func _start_street(number: int, bonus_position := Vector2.ZERO) -> void:
	street_number = number
	last_spawn = player.spawn
	player.controls = $TouchControls
	GameFX.style_hud($TouchControls)
	if FileAccess.file_exists(Chapters.SAVE_PATH):
		records.load(Chapters.SAVE_PATH)
	player.floor_sound = Chapters.BOOK[Chapters.chapter(number)].floor_sound
	match number:
		2: prank = Hazard.new(Hazard.Kind.WATER_JET, Vector2(2020, 578))
		3: prank = Hazard.new(Hazard.Kind.TYRE, Vector2(2630, 578))
		4: prank = Hazard.new(Hazard.Kind.DOUBLE_BURST, Vector2(2640, 578))
		5: prank = Hazard.new(Hazard.Kind.TYRE, Vector2(328, 708), 1)
		9: prank = Hazard.new(Hazard.Kind.CASE, Vector2(3740, 610))
		10: prank = Hazard.new(Hazard.Kind.FAKE_OUT, Vector2(4350, 440))
	if prank:
		add_child(prank)
	punch = Punch.new()
	punch.position = bonus_position if bonus_position != Vector2.ZERO else PUNCH_POSITIONS[number - 1]
	add_child(punch)
	world_width = player.level_width
	_build_pause()
	get_viewport().size_changed.connect(_fit_screen)
	_fit_screen()
	if number <= 40:
		guests = Guests.new(self)
		add_child(guests)
	extras = Extras.new(self)
	add_child(extras)

var last_spawn: Vector2
var notice: Control

func _notify_player(title: String) -> void:
	if is_instance_valid(notice):
		notice.queue_free()
	var flag := GameFX.make_pill_label($TouchControls, title, 530, 18, 220, 48, 18, Color("#82efcb"))
	notice = flag.get_parent()
	notice.position.x = (get_viewport_rect().size.x - notice.size.x) * .5
	var tween := notice.create_tween()
	tween.tween_interval(0.75)
	tween.tween_property(notice, "modulate:a", 0.0, 0.3)
	tween.tween_callback(notice.queue_free)


func _tick_extras(delta: float) -> bool:
	if helper_time > 0:
		helper_time = maxf(0, helper_time - delta)
		if helper_time == 0:
			message.hide()
			message.text = ""
	if last_spawn != player.spawn:
		last_spawn = player.spawn
		GameFX.play(self, "checkpoint", -10)
		_notify_player("CHECKPOINT")
	if punch.tick(player, delta):
		_notify_player("TICKET PUNCHED!")
	extras.tick(delta)
	if prank:
		var hint := prank.tick(player, delta)
		if not hint.is_empty():
			_miss("prank", prank.origin, hint)
			return true
	return guests != null and guests.tick(delta)

var records := ConfigFile.new()
var save_records := true

func _begin_retry() -> void:
	GameFX.play(self, "retry", -8)
	helper_time = 0.0
	message.hide()
	message.text = ""
	for marker in retry_clues.values():
		marker.show()
	if prank:
		prank.rematch = retry_clues.has("prank")
		prank.reset()
	if guests: guests.reset()
	attempt += 1

func _record_clear() -> void:
	GameFX.play(self, "victory", -3 if street_number % Chapters.CHAPTER_SIZE == 0 else -7)
	var key := str(street_number)
	extras.celebrate()
	if Chapters.ulta:
		# A remix never touches the ordinary records.
		records.set_value("ulta", key, mini(attempt, int(records.get_value("ulta", key, attempt))))
		if save_records and records.save(Chapters.SAVE_PATH) != OK:
			push_warning("Could not save street records.")
		return
	var best := int(records.get_value("best", key, attempt))
	records.set_value("best", key, mini(attempt, best))
	if punch.collected:
		records.set_value("tickets", key, true)
	if save_records and records.save(Chapters.SAVE_PATH) != OK:
		push_warning("Could not save street records.")

func _build_pause() -> void:
	get_tree().quit_on_go_back = false
	pause_button = Button.new()
	pause_button.name = "Pause"
	pause_button.text = "Ⅱ"
	pause_button.size = Vector2(70, 58)
	GameFX.style_button(pause_button, 25)
	pause_button.pressed.connect(_toggle_pause)
	$TouchControls.add_child(pause_button)
	$TouchControls.pause_button = pause_button

func _fit_screen() -> void:
	GameFX.fit_sky(sky_sprite)
	var view := get_viewport_rect().size
	var safe := Rect2(Vector2.ZERO, view)
	if OS.has_feature("mobile"):
		var display := Rect2(DisplayServer.get_display_safe_area())
		if display.has_area():
			safe = safe.intersection(get_viewport().get_screen_transform().affine_inverse() * display)
	$TouchControls.fit_joystick(safe)
	pause_button.position = Vector2(safe.end.x - 96, safe.position.y + 14)
	message.position = Vector2((view.x - message.size.x) * .5, pause_button.position.y + 70)
	if is_instance_valid(notice):
		notice.position.x = (view.x - notice.size.x) * .5
	_follow_camera(camera.position.x)

func _follow_camera(target: float) -> void:
	# A wider display reveals more terrain. Centre rooms narrower than the view.
	var half := minf(world_width * .5, get_viewport_rect().size.x / (2.0 * camera.zoom.x))
	camera.position.x = clampf(target, half, world_width - half)
	GameFX.update_parallax(sky_sprite, camera.position.x, half)

func _toggle_pause() -> void:
	if story_time > 0.0 or player.dying or player.entering:
		return
	if pause_open:
		browser._resume()
		return
	_open_browser()

func _open_browser(opening_chapter := -1) -> void:
	pause_open = true
	get_node("/root/GameMusic").duck(true)
	player.set_physics_process(false)
	$TouchControls.hide()
	sound.stop_all()
	if opening_chapter < 0:
		GameFX.play(self, "tap", -8, .9)
	browser = Front.new()
	browser.opening_chapter = opening_chapter
	browser.level = self
	browser.resumed.connect(_resume_game)
	add_child(browser)

func _resume_game() -> void:
	pause_open = false
	get_node("/root/GameMusic").duck(false)
	browser = null
	$TouchControls.show()
	player.set_physics_process(true)

func _unhandled_input(event: InputEvent) -> void:
	if not pause_open and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_toggle_pause()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready():
		if pause_open:
			browser._back()
		else:
			_toggle_pause()

func _process(delta: float) -> void:
	if pause_open:
		return
	if story_time <= 0.0:
		return
	story_time -= delta
	if story_time <= 0.0:
		story_layer.queue_free()
		story_layer = null
		player.set_physics_process(true)

func _show_story(title: String, line: String) -> void:
	story_time = 2.8
	player.set_physics_process(false)
	story_layer = CanvasLayer.new()
	story_layer.layer = 10
	add_child(story_layer)
	var shade := ColorRect.new()
	shade.color = Color(0.08, 0.10, 0.15, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	story_layer.add_child(shade)
	var card := ColorRect.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.size = Vector2(820, 270)
	card.color = Color("#242d39")
	story_layer.add_child(card)
	card.position = (get_viewport_rect().size - card.size) * .5
	var stripe := ColorRect.new()
	stripe.size = Vector2(820, 12)
	stripe.color = Color("#f7c248")
	card.add_child(stripe)
	var heading := Label.new()
	heading.position = Vector2(35, 45)
	heading.size = Vector2(750, 45)
	heading.text = title
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size", 33)
	heading.add_theme_color_override("font_color", Color("#f7c248"))
	card.add_child(heading)
	var caption := Label.new()
	caption.position = Vector2(58, 110)
	caption.size = Vector2(704, 112)
	caption.text = line
	caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 27)
	caption.add_theme_color_override("font_color", Color.WHITE)
	card.add_child(caption)

func _level_length() -> float:
	return [STREET_01_LENGTH, STREET_02_LENGTH, STREET_03_LENGTH, STREET_04_LENGTH][street_number - 1] + Guests.EXTRA[street_number]

func _walk_y() -> float:
	return ROAD + STREET_01_WALK_OFFSET

func _jump_mark(x: float, y: float) -> Node2D:
	var plate := Node2D.new()
	plate.position = Vector2(x, y + 1)
	plate.z_index = 1
	add_child(plate)
	_rect(-36,0,72,25,Color("#192337"),plate)
	_rect(-32,3,64,18,Color("#f9bb42"),plate)
	for side in [-1,1]:
		_rect(side*27 - 2,10,4,4,Color("#fff4c2"),plate)
		for i in range(3):
			_rect(side*(4 + i*5) - 4,6 + i*4,8,5,Color("#192337"),plate)
	return plate

func _build_bus_stop() -> void:
	GameFX.prop(self, "res://assets/environments/street/props/bus_stop.png", 175, ROAD + 2.0, 1.0)
	GameFX.prop(self, "res://assets/environments/street/props/wood_crate.png", 332, ROAD + 2.0, 0.88)
	_label("BUS STOP", 96, 401, 88, 13, Color("#19242c"))

func _build_garage_start() -> void:
	GameFX.prop(self, "res://assets/environments/street/props/auto_garage.png", 168, ROAD + 2.0, 1.02)
	GameFX.prop(self, "res://assets/environments/street/props/tire_stack.png", 365, ROAD + 2.0, 0.95)
	GameFX.prop(self, "res://assets/environments/street/props/oil_barrel.png", 442, ROAD + 2.0, 0.88)
	GameFX.prop(self, "res://assets/environments/street/props/traffic_cone.png", 510, ROAD + 2.0, 0.92)
	_label("AUTO GARAGE", 70, 316, 196, 18, Color("#19242c"))

func _build_market_start() -> void:
	GameFX.prop(self, "res://assets/environments/street/props/market_stall.png", 165, ROAD + 2.0, 1.02)
	GameFX.prop(self, "res://assets/environments/street/props/wood_crate.png", 330, ROAD + 2.0, 0.9)
	GameFX.prop(self, "res://assets/environments/street/props/traffic_cone.png", 865, ROAD + 2.0, 0.95)
	_label("MARKET", 80, 328, 170, 19, Color("#19242c"))
	GameFX.add_anchored_bunting(self, 294, 830, 355, ROAD + 2.0, false, true)

func _add_ground_segment(start_x: float, end_x: float) -> int:
	var seg := _ground_tracked(start_x, end_x - start_x)
	seg["start"] = start_x
	seg["finish"] = end_x
	ground_segments.append(seg)
	return ground_segments.size() - 1

func _build_trap(gap: Vector2, left_seg_idx := -1) -> void:
	var pit_sprite: Sprite2D = null
	if gap.y - gap.x <= 320:
		pit_sprite = RoadSurface.make_pothole("asphalt", gap.x, ROAD, gap.y - gap.x, 200.0)
		add_child(pit_sprite)
	else:
		_rect(gap.x, ROAD, gap.y - gap.x, 200, Color("#191923"))
	var cover := Node2D.new()
	add_child(cover)
	var cover_seg := _ground_tracked(gap.x, gap.y - gap.x, cover)
	var collision: CollisionShape2D = cover_seg["collision"]
	var crack := Line2D.new()
	var crack_y := _walk_y() - 12.0
	crack.points = PackedVector2Array([
		Vector2(8, crack_y), Vector2(16, crack_y + 7),
		Vector2(11, crack_y + 12), Vector2(26, crack_y + 21)
	])
	crack.position.x = gap.x
	crack.z_index = 1
	crack.width = 4
	crack.default_color = Color("#602a34")
	cover.add_child(crack)
	crack.hide()
	var is_bridge := gap.y - gap.x > 320
	var rule: Dictionary = TRAP_RULES[1] if street_number == 4 and not is_bridge else TRAP_RULES[traps.size()]
	if is_bridge:
		for child in cover.get_children():
			if child is Control:
				child.hide()
		cover.hide()
		collision.disabled = true
		repair_visual = RepairVisual.new()
		repair_visual.bluff = street_number == 4
		repair_visual.world_x = gap.x
		repair_visual.position = Vector2(gap.x, ROAD)
		add_child(repair_visual)
	traps.append({
		"cover": cover, "collision": collision, "cover_seg": cover_seg,
		"pit": pit_sprite, "crack": crack,
		"left_seg_idx": left_seg_idx, "right_seg_idx": left_seg_idx + 1,
		"key": "pit_%d" % traps.size(), "bridge": is_bridge, "left": gap.x, "orig_left": gap.x,
		"width": gap.y - gap.x, "trigger": gap.x - rule.lead, "lead": rule.lead,
		"right": gap.y, "delay": rule.delay,
		"step_trigger": rule.step_trigger, "warning": -1.0,
		"failed": false, "adapted": false, "sliding": false, "target_left": gap.x,
	})

func _physics_process(delta: float) -> void:
	if story_time > 0.0 or pause_open:
		return
	_follow_camera(player.position.x + 180)
	if player.entering or player.finished or player.dying:
		return
	if _tick_extras(delta):
		return
	# Remember the hole as the feet sink below the road, before sideways
	# movement can carry the falling player beyond its edge.
	var walk_y := _walk_y()
	if player.position.y <= walk_y:
		falling_trap = -1
	elif falling_trap == -1:
		for index in traps.size():
			if player.position.x >= traps[index].left and player.position.x <= traps[index].right:
				falling_trap = index
				break
	var checkpoint_x := 1850.0 if street_number == 2 else 1540.0
	if street_number != 1 and not checkpoint and player.position.x >= checkpoint_x and player.is_on_floor():
		checkpoint = true
		player.spawn = Vector2(checkpoint_x, walk_y)

	if driver and player.position.x >= 2290 and player.is_on_floor() and player.spawn.x < 2290:
		player.spawn = Vector2(2290, walk_y)
	if driver:
		driver.update_driver(player.position.x, delta)
	_update_autos(delta)
	for trap in traps:
		if trap.bridge:
			_update_bridge(trap, delta)
			continue
		if trap.sliding:
			var next_left := move_toward(trap.left, trap.target_left, 680.0 * delta)
			_apply_trap_span(trap, next_left)
			if is_equal_approx(next_left, trap.target_left):
				trap.sliding = false
				trap.warning = 0.01
				trap.crack.show()
			continue
		if not trap.cover.visible:
			continue
		if trap.warning < 0.0:
			var in_range: bool = player.position.x >= trap.trigger and player.position.x < trap.right
			var stepped_on: bool = player.is_on_floor() and absf(player.position.y - walk_y) < 2.0
			if in_range and (not trap.step_trigger or stepped_on):
				trap.warning = trap.delay
				trap.crack.show()
			continue
		trap.warning -= delta
		if trap.warning <= 0.0:
			trap.cover.hide()
			trap.collision.set_deferred("disabled", true)
			_play_pothole_sfx()
			GameFX.shake(camera, 5.0, 0.16)
			GameFX.burst_dust(self, Vector2((trap.left + trap.right) / 2.0, walk_y), Color("#998e7f"), 9, 4)

func _on_player_jump_adaptive() -> void:
	# Only a missed pit reacts to a repeat jump. Later streets reach further.
	if player.velocity.x <= 10.0:
		return
	var gravity := 980.0
	var jump_vy := -470.0
	var flight_time := (-2.0 * jump_vy) / gravity
	var landing_x := player.position.x + player.velocity.x * flight_time
	for trap in traps:
		if trap.bridge or not trap.failed or trap.adapted or trap.sliding:
			continue
		if player.position.x >= trap.left - 190.0 and player.position.x <= trap.left + 40.0 and landing_x >= trap.left + 30.0:
			var r_idx: int = trap.right_seg_idx
			if r_idx < 0 or r_idx >= ground_segments.size():
				continue
			var right_finish: float = ground_segments[r_idx].finish
			# Leave room to brake on landing before the next arrow or bridge.
			var max_shift: float = [32.0,55.0,90.0,70.0][street_number-1]
			if street_number == 3 and trap.orig_left > 1000:
				max_shift = 45.0
			# Keep safe landing margin before next trap/bridge/checkpoint/exit.
			var safe_max_left := minf(trap.orig_left + max_shift, right_finish - trap.width - 100.0)
			var target := clampf(landing_x - trap.width * 0.5, trap.left + 30.0, safe_max_left)
			if target > trap.left + 28.0:
				trap.adapted = true
				trap.sliding = true
				trap.target_left = target
				GameFX.play(self, "pothole_shift", -10)
				GameFX.shake(camera, 4.5, 0.14)
				_spawn_trap_taunt(Vector2(target + trap.width * 0.5, _walk_y() - 56.0))
			break

func _apply_trap_span(trap: Dictionary, new_left: float) -> void:
	var w: float = trap.width
	if retry_clues.has(trap.key):
		retry_clues[trap.key].position.x += new_left - trap.left
	var new_right := new_left + w
	trap.left = new_left
	trap.right = new_right
	trap.trigger = new_left - trap.lead
	if trap.pit != null:
		trap.pit.position.x = new_left
	if trap.crack != null:
		trap.crack.position.x = new_left
	_resize_segment(trap.cover_seg, new_left, new_right)
	var l_idx: int = trap.left_seg_idx
	var r_idx: int = trap.right_seg_idx
	if l_idx >= 0 and l_idx < ground_segments.size():
		var lseg: Dictionary = ground_segments[l_idx]
		lseg.finish = new_left
		_resize_segment(lseg, lseg.start, new_left)
	if r_idx >= 0 and r_idx < ground_segments.size():
		var rseg: Dictionary = ground_segments[r_idx]
		rseg.start = new_right
		_resize_segment(rseg, new_right, rseg.finish)

func _resize_segment(seg: Dictionary, start_x: float, end_x: float) -> void:
	var w := maxf(1.0, end_x - start_x)
	var bounds: RectangleShape2D = seg.bounds
	bounds.size.x = w
	seg.body.position.x = start_x + w * 0.5
	if seg.surface != null:
		seg.surface.set_span(start_x, w)

func _spawn_trap_taunt(pos: Vector2) -> void:
	var text: String = TRAP_TAUNTS[randi() % TRAP_TAUNTS.size()]
	var lbl := Label.new()
	lbl.text = text
	lbl.position = pos - Vector2(70, 14)
	lbl.size = Vector2(140, 28)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.z_index = 6
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", Color("#ffe48a"))
	lbl.add_theme_color_override("font_outline_color", Color("#1c2028"))
	lbl.add_theme_constant_override("outline_size", 6)
	add_child(lbl)
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 38.0, 0.75)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.75)
	tw.chain().tween_callback(lbl.queue_free)

func _play_pothole_sfx() -> void:
	GameFX.play(self, "pothole_open", -6)

func _update_bridge(trap: Dictionary, delta: float) -> void:
	if player.position.x < trap.left - 290.0 or player.position.x > trap.right + 640.0:
		return
	var before := bridge_timer
	bridge_timer = fmod(bridge_timer + delta, RepairVisual.CYCLE)
	if repair_visual.bluff and before < 1.86 and bridge_timer >= 1.86:
		GameFX.play(self,"shutter_clank",-5)
	if before < RepairVisual.READY and bridge_timer >= RepairVisual.READY:
		GameFX.play(self,"phatak_ding",-6)
	repair_visual.set_clock(bridge_timer)
	var crossable := repair_visual.is_crossable()
	if trap.cover.visible != crossable:
		trap.cover.visible = crossable
		trap.collision.set_deferred("disabled", not crossable)
		if not crossable:
			_play_pothole_sfx()
			GameFX.shake(camera, 6.0, 0.18)
			GameFX.burst_dust(self, Vector2((trap.left + trap.right) / 2.0, _walk_y()), Color("#c7ab88"), 10, 4)

func _driver_retry() -> void:
	if driver.fooled:
		_miss("driver",Vector2(1650,_walk_y()),"Fake bye! Gotcha!")
	else:
		_miss("driver",Vector2(1650,_walk_y()),"Reverse gear champion!")

func _miss(key: String, spot: Vector2, hint: String, cause := "auto", jump := false) -> void:
	if player.dying or player.entering or player.finished:
		return
	if not retry_clues.has(key):
		var marker: Node2D
		if jump:
			marker = _jump_mark(spot.x,spot.y)
		else:
			# A small roadside caution badge, with no extra tutorial text.
			marker = Node2D.new()
			marker.position = spot - Vector2(0, 23)
			marker.z_index = 2
			add_child(marker)
			var outline := Color("#192337")
			for i in range(-4,5):
				var half := 20 - absi(i)*4
				_rect(-half,i*4,half*2,4,outline,marker)
				if half > 4:
					_rect(4-half,i*4,half*2-8,4,Color("#ffc44c"),marker)
			_rect(-3,-8,6,12,outline,marker)
			_rect(-3,7,6,4,outline,marker)
		marker.hide()
		retry_clues[key] = marker
	_start_death(hint,cause)

func _start_death(helper: String, cause: String) -> void:
	if player.dying:
		return
	pending_helper = helper
	extras.remember_fall()
	player.die(cause)

func _complete_death() -> void:
	var helper := pending_helper
	pending_helper = ""
	_retry()
	if not helper.is_empty():
		_show_helper(helper)

func _show_helper(text: String) -> void:
	message.show()
	message.text = GameFX.roast(attempt, text)
	helper_time = 2.2

func _on_fall() -> void:
	if falling_trap < 0:
		_start_death("Gravity says hi!", "fall")
		return
	var trap: Dictionary = traps[falling_trap]
	trap.failed = true
	if trap.bridge:
		_miss(trap.key,Vector2(trap.left-95,_walk_y()),"Red means wait, boss!","fall")
	else:
		var offset := 50 if street_number == 4 else 62
		var hint := "Road tax refunded!"
		if trap.adapted:
			hint = "Moved it. Sike!"
		_miss(trap.key,Vector2(trap.left-offset,_walk_y()),hint,"fall",true)

func _build_auto(start_x: float, stop_x: float, trigger_x: float, speed: float) -> void:
	var auto := Area2D.new()
	auto.position = Vector2(start_x, _walk_y())
	auto.z_index = 2
	auto.collision_layer = 0
	auto.body_entered.connect(_on_auto_contact)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(108, 72)
	shape.position.y = -36
	shape.shape = bounds
	auto.add_child(shape)
	var art := Sprite2D.new()
	art.texture = AUTO_TEX
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.scale = Vector2.ONE * 0.76
	art.position.y = -art.texture.get_height() * 0.38 + 2.0
	GameFX.ground_shadow(auto, 62.0, 8.0, 0.0)
	auto.add_child(art)
	var warning := _label("BEEP!", -50, -124, 100, 23, Color("#702314"))
	warning.reparent(auto, false)
	warning.hide()
	add_child(auto)
	moving_autos.append({"body": auto, "warning": warning, "start": start_x,
		"art": art, "turned": false,
		"stop": stop_x, "trigger": trigger_x, "speed": speed, "time_left": AUTO_WARNING,
		"activated": false})

func _update_autos(delta: float) -> void:
	for auto in moving_autos:
		if not auto.activated:
			if player.position.x >= auto.trigger:
				auto.activated = true
				auto.warning.visible = retry_clues.has("auto")
				GameFX.play(self, "auto_horn", -2.5)
			continue
		if auto.time_left > 0.0:
			auto.time_left -= delta
			if auto.time_left <= 0.0:
				auto.warning.hide()
			continue
		# A harmless first U-turn. The garage and market drivers take the idea further.
		if not auto.turned and player.position.x >= 1220 and player.is_on_floor() and not checkpoint:
			auto.turned = true
			auto.art.flip_h = true
			auto.warning.text = "RIDE?"
			auto.warning.show()
			GameFX.play(self,"auto_horn",-8,1.4)
		if auto.turned:
			auto.body.position.x = move_toward(auto.body.position.x,1100,390*delta)
			if auto.body.position.x >= 1100:
				auto.warning.hide()
		else:
			auto.body.position.x = move_toward(auto.body.position.x, auto.stop, auto.speed * delta)

func _on_auto_contact(body: Node2D) -> void:
	if body == player and not player.finished and not player.entering and not player.dying:
		_miss("auto",Vector2(820,_walk_y()),"Beep beep! Surprise!")

func _ground_tracked(x: float, width: float, parent: Node2D = null, left_cap := false, right_cap := false) -> Dictionary:
	if parent == null:
		parent = self
	var walk_y := _walk_y()
	var body := StaticBody2D.new()
	var collision := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(width, 200.0 - (walk_y - ROAD))
	collision.shape = bounds
	body.position = Vector2(x + width / 2, walk_y + bounds.size.y / 2.0)
	body.add_child(collision)
	parent.add_child(body)
	var surface := RoadSurface.new()
	surface.position = Vector2(x, ROAD)
	surface.style = "asphalt"
	surface.world_x = x
	surface.width = width
	surface.depth = 200.0
	surface.draw_left_cap = left_cap
	surface.draw_right_cap = right_cap
	parent.add_child(surface)
	return {"body": body, "collision": collision, "bounds": bounds, "surface": surface}

func _ground(x: float, width: float, parent: Node2D = null, left_cap := false, right_cap := false) -> CollisionShape2D:
	return _ground_tracked(x, width, parent, left_cap, right_cap)["collision"]

func _prop(region: Rect2, x: float, factor: float, bottom := ROAD) -> Sprite2D:
	var prop := Sprite2D.new()
	prop.texture = SHEET
	prop.region_enabled = true
	prop.region_rect = region
	prop.region_filter_clip_enabled = true
	prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.scale = Vector2.ONE * factor
	prop.position = Vector2(x, bottom - region.size.y * factor / 2)
	add_child(prop)
	return prop

func _grounded_prop(path: String, x: float, factor: float, road_overlap := 0.0) -> void:
	var prop := Sprite2D.new()
	prop.texture = load(path)
	if path.contains("streetlight"):
		prop.z_index = 1
	prop.centered = false
	prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.scale = Vector2.ONE * factor
	prop.position = Vector2(x - prop.texture.get_width() * factor / 2.0, ROAD - prop.texture.get_height() * factor + road_overlap)
	add_child(prop)

func _rect(x: float, y: float, w: float, h: float, color: Color, parent: Node = null) -> void:
	var rect := ColorRect.new()
	rect.position = Vector2(x,y)
	rect.size = Vector2(w,h)
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent == null:
		parent = self
	parent.add_child(rect)

func _label(title: String, x: float, y: float, width: float, font_size: int, tint := Color("#19242c")) -> Label:
	var label := Label.new()
	label.text = title
	label.position = Vector2(x,y)
	label.size.x = width
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	add_child(label)
	return label

func _retry() -> void:
	_begin_retry()
	for trap in traps:
		if trap.bridge:
			bridge_timer = -0.65 if trap.failed else 0.0
			repair_visual.set_clock(bridge_timer)
			trap.cover.hide()
			trap.collision.set_deferred("disabled", true)
			continue
		trap.warning = -1.0
		if trap.adapted and not is_equal_approx(trap.left, trap.target_left):
			_apply_trap_span(trap, trap.target_left)
		trap.sliding = false
		trap.collision.set_deferred("disabled", false)
		trap.cover.show()
		trap.crack.visible = trap.failed
	for auto in moving_autos:
		auto.body.position.x = auto.start
		auto.activated = false
		auto.turned = false
		auto.art.flip_h = false
		auto.warning.text = "BEEP!"
		auto.time_left = AUTO_WARNING + (.32 if retry_clues.has("auto") else 0.0)
		auto.warning.hide()
	if driver:
		driver.rematch = retry_clues.has("driver")
		driver.reset()
		if player.spawn.x >= 2290:
			driver.phase = Driver.Phase.DONE
			driver.vehicle.hide()
	player.respawn()
	falling_trap = -1

func _finish() -> void:
	_record_clear()
	Chapters.play(self, street_number + 1)
