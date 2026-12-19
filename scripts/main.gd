extends Node2D

const Player = preload("res://scripts/player.gd")
const SHEET = preload("res://assets/references/generated-street-spritesheet.png")
const ROAD := 520.0
const STREET_02_LENGTH := 2300.0
const STREET_03_LENGTH := 2500.0
const STREET_04_LENGTH := 2500.0
const STREET_01_LENGTH := 1800.0
const STREET_01_GAP := Vector2(780, 940)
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
var repair_visual: RepairVisual
var checkpoint := false
var player := Player.new()
var attempt := 1
var traps: Array[Dictionary] = []
var camera := Camera2D.new()
var attempt_label: Label
var falling_trap := -1
var helper_time := 0.0
var story_time := 0.0
var story_layer: CanvasLayer
var pending_helper := ""
var test_menu_open := false
var test_menu_panel: ColorRect
var test_menu_button: Button

@onready var message: Label = $TouchControls/Message

func _ready() -> void:
	var level_length := _level_length()
	var backdrop := CanvasLayer.new()
	backdrop.layer = -1
	add_child(backdrop)
	var sky := Sprite2D.new()
	sky.texture = preload("res://assets/environments/street/street-background-concept.png")
	sky.centered = false
	sky.scale = Vector2(1280, 1040) / sky.texture.get_size()
	if street_number == 3:
		sky.modulate = Color("#a9accb")
	elif street_number == 4:
		sky.modulate = Color("#ead0ad")
	backdrop.add_child(sky)
	# Crop source-image plinths and transparent padding. Anchor visible bases to the road.
	_grounded_prop("res://assets/environments/street/streetlight-grounded.png", 700 if street_number == 4 else 994, 1.24)
	if street_number == 1:
		_prop(AUTO_ART, 1130, 0.7, ROAD + 10)
	var tree_x := 1450 if street_number == 1 else (1390 if street_number == 3 else (1500 if street_number == 4 else 1850))
	_grounded_prop("res://assets/environments/street/tree-grounded.png", tree_x, 1.1, 8.0)
	if street_number == 2:
		_build_bus_stop()
	elif street_number == 3:
		_build_garage_start()
	elif street_number == 4:
		_build_market_start()
	else:
		_prop(Rect2(308,760,240,226), 154, 1.12, ROAD + 2)
		_label("CHAI STALL", 85, 277, 138, 20)
	for x in ([] if street_number == 1 else [1960]):
		_grounded_prop("res://assets/environments/street/streetlight-grounded.png", x, 1.24)
	_prop(Rect2(80,760,160,226), level_length - 95, 0.94, ROAD + 2)
	_label("EXIT", level_length - 150, 321, 110, 23)
	var road_start := 0.0
	var gaps := [STREET_01_GAP] if street_number == 1 else [Vector2(1530, 1700)]
	if street_number == 3:
		gaps = [Vector2(880, 1050)]
	elif street_number == 4:
		gaps = [Vector2(900, 1330)]
	if street_number == 1 and enable_road_repairs:
		gaps[0] = Vector2(780, 1210)
	for gap in gaps:
		_ground(road_start, gap.x - road_start)
		_build_trap(gap)
		road_start = gap.y
	_ground(road_start, level_length - road_start)

	if street_number == 2:
		_build_auto(1080, 760, 605, 125)
	elif street_number == 3 or street_number == 4:
		driver = Driver.new()
		driver.bait_x = 1800
		driver.stop_x = 1750
		driver.start_x = 2200
		driver.leave_x = level_length + 120
		driver.caught.connect(_driver_retry)
		add_child(driver)

	_label("STREET %02d" % street_number, 20, 22, 176, 26, Color.WHITE).reparent($TouchControls, false)
	attempt_label = _label("Attempt 1", 1070, 20, 175, 24)
	attempt_label.reparent($TouchControls, false)
	message.add_theme_color_override("font_color", Color("#242535"))
	message.text = ""
	player.position = Vector2(380 if street_number == 3 else 340, ROAD)
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	player.level_width = level_length
	player.exit_x = level_length - 120
	player.replay_on_jump = street_number == 4
	add_child(player)
	camera.position = Vector2(640, 360)
	add_child(camera)
	if show_test_menu:
		_build_test_menu()

func _build_test_menu() -> void:
	test_menu_button = Button.new()
	test_menu_button.text = "TEST STREETS"
	test_menu_button.position = Vector2(515, 14)
	test_menu_button.size = Vector2(250, 48)
	test_menu_button.pressed.connect(_toggle_test_menu)
	$TouchControls.add_child(test_menu_button)
	test_menu_panel = ColorRect.new()
	test_menu_panel.position = Vector2(460, 74)
	test_menu_panel.size = Vector2(360, 448)
	test_menu_panel.color = Color("#242d39")
	$TouchControls.add_child(test_menu_panel)
	for street in range(1, 7):
		var option := Button.new()
		option.text = "STREET %02d" % street
		option.position = Vector2(18, 18 + (street - 1) * 70)
		option.size = Vector2(324, 58)
		option.pressed.connect(_select_test_street.bind(street))
		test_menu_panel.add_child(option)
	test_menu_panel.hide()

func _toggle_test_menu() -> void:
	if story_time > 0.0 or player.dying or player.entering:
		return
	test_menu_open = not test_menu_open
	test_menu_panel.visible = test_menu_open
	player.set_physics_process(not test_menu_open)

func _select_test_street(street: int) -> void:
	var path := "res://scenes/main.tscn" if street == 1 else "res://scenes/street_%02d.tscn" % street
	get_tree().change_scene_to_file.call_deferred(path)

func _process(delta: float) -> void:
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
	card.position = Vector2(230, 225)
	card.size = Vector2(820, 270)
	card.color = Color("#242d39")
	story_layer.add_child(card)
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
	match street_number:
		1: return STREET_01_LENGTH
		2: return STREET_02_LENGTH
		3: return STREET_03_LENGTH
		_: return STREET_04_LENGTH

func _build_bus_stop() -> void:
	# Simple street furniture, with every post and bench leg meeting the road.
	_rect(45, 341, 245, 15, Color("#202630"))
	_rect(51, 346, 233, 11, Color("#f7c248"))
	for x in [57, 270]:
		_rect(x, 355, 12, ROAD - 355, Color("#263541"))
		_rect(x + 3, 361, 4, ROAD - 367, Color("#538089"))
	_rect(75, 452, 150, 12, Color("#61453d"))
	_rect(82, 464, 9, ROAD - 464, Color("#382e31"))
	_rect(209, 464, 9, ROAD - 464, Color("#382e31"))
	_rect(79, 387, 105, 43, Color("#202630"))
	_rect(84, 392, 95, 33, Color("#f7c248"))
	_label("BUS STOP", 85, 396, 94, 16)

func _build_garage_start() -> void:
	_rect(27, 313, 273, ROAD - 313, Color("#252b37"))
	_rect(34, 320, 259, 41, Color("#f7c248"))
	_label("AUTO GARAGE", 52, 328, 220, 23)
	_rect(50, 374, 225, ROAD - 374, Color("#485867"))
	for y in range(387, 504, 18):
		_rect(55, y, 215, 4, Color("#26323d"))
	_rect(40, 360, 19, ROAD - 360, Color("#202630"))
	_rect(266, 360, 19, ROAD - 360, Color("#202630"))
	_rect(22, 307, 282, 8, Color("#202630"))

func _build_market_start() -> void:
	_rect(30, 375, 270, ROAD - 375, Color("#523c3a"))
	_rect(21, 358, 288, 20, Color("#252b35"))
	for x in range(26, 300, 48):
		_rect(x, 360, 24, 16, Color("#e9ad57"))
	_rect(42, 317, 246, 42, Color("#f7c248"))
	_label("MARKET", 48, 323, 234, 24)
	for x in [64, 122, 180, 238]:
		_rect(x, 441, 38, 35, Color("#8b6045"))
		_rect(x + 5, 435, 28, 9, Color("#68a457"))
	_rect(44, 478, 245, 12, Color("#262e36"))
	for x in [62, 264]:
		_rect(x, 490, 12, ROAD - 490, Color("#262e36"))

func _build_trap(gap: Vector2) -> void:
	_rect(gap.x, ROAD, gap.y - gap.x, 200, Color("#191923"))
	if gap.y - gap.x <= 320:
		_prop(Rect2(1266,565,221,138), (gap.x + gap.y) / 2, 0.72, ROAD + 95)
	var cover := Node2D.new()
	add_child(cover)
	var collision := _ground(gap.x, gap.y - gap.x, cover)
	var crack := Line2D.new()
	crack.points = PackedVector2Array([
		Vector2(gap.x + 8, ROAD + 1), Vector2(gap.x + 16, ROAD + 8),
		Vector2(gap.x + 11, ROAD + 13), Vector2(gap.x + 26, ROAD + 22)
	])
	crack.width = 4
	crack.default_color = Color("#602a34")
	cover.add_child(crack)
	crack.hide()
	var is_bridge := gap.y - gap.x > 320
	var rule: Dictionary = TRAP_RULES[0] if is_bridge else TRAP_RULES[traps.size()]
	if is_bridge:
		for child in cover.get_children():
			if child is Control:
				child.hide()
		cover.hide()
		collision.disabled = true
		repair_visual = RepairVisual.new()
		repair_visual.position = Vector2(gap.x, ROAD)
		add_child(repair_visual)
	traps.append({"cover": cover, "collision": collision, "crack": crack,
		"bridge": is_bridge, "left": gap.x, "trigger": gap.x - rule.lead, "right": gap.y,
		"delay": rule.delay, "step_trigger": rule.step_trigger,
		"warning": -1.0, "failed": false})

func _physics_process(delta: float) -> void:
	if story_time > 0.0 or test_menu_open:
		return
	camera.position.x = clampf(player.position.x + 180, 640, _level_length() - 640)
	if player.entering or player.finished or player.dying:
		return
	if helper_time > 0.0:
		helper_time = maxf(0.0, helper_time - delta)
		if helper_time == 0.0:
			message.text = ""
	# Remember the hole as the feet sink below the road, before sideways
	# movement can carry the falling player beyond its edge.
	if player.position.y <= ROAD:
		falling_trap = -1
	elif falling_trap == -1:
		for index in traps.size():
			if player.position.x >= traps[index].left and player.position.x <= traps[index].right:
				falling_trap = index
				break
	var checkpoint_x := 1850.0 if street_number == 2 else 1500.0
	if street_number != 1 and not checkpoint and player.position.x >= checkpoint_x and player.is_on_floor():
		checkpoint = true
		player.spawn = Vector2(checkpoint_x, ROAD)

	if driver:
		driver.update_driver(player.position.x, delta)
	_update_autos(delta)
	for trap in traps:
		if trap.bridge:
			_update_bridge(trap, delta)
			continue
		if not trap.cover.visible:
			continue
		if trap.warning < 0.0:
			var in_range: bool = player.position.x >= trap.trigger and player.position.x < trap.right
			var stepped_on: bool = player.is_on_floor() and absf(player.position.y - ROAD) < 2.0
			if in_range and (not trap.step_trigger or stepped_on):
				trap.warning = trap.delay
				trap.crack.show()
			continue
		trap.warning -= delta
		if trap.warning <= 0.0:
			trap.cover.hide()
			trap.collision.set_deferred("disabled", true)

func _update_bridge(trap: Dictionary, delta: float) -> void:
	if player.position.x < trap.left - 290.0:
		return
	bridge_timer = fmod(bridge_timer + delta, RepairVisual.CYCLE)
	repair_visual.set_clock(bridge_timer)
	var crossable := repair_visual.is_crossable()
	if trap.cover.visible != crossable:
		trap.cover.visible = crossable
		trap.collision.set_deferred("disabled", not crossable)

func _driver_retry() -> void:
	_start_death("Step back when the loaded auto reverses toward you.", "auto")

func _start_death(helper: String, cause: String) -> void:
	if player.dying:
		return
	pending_helper = helper
	player.die(cause)

func _complete_death() -> void:
	var helper := pending_helper
	pending_helper = ""
	_retry()
	if not helper.is_empty():
		_show_helper(helper)

func _show_helper(text: String) -> void:
	message.text = text
	helper_time = 4.5

func _on_fall() -> void:
	var helper := ""
	if falling_trap >= 0:
		var trap: Dictionary = traps[falling_trap]
		trap.failed = true
		if trap.bridge:
			helper = "Wait for the road repairs, then cross while it is solid."
		elif trap.step_trigger:
			helper = "That patch gives way underfoot. Jump before stepping on it."
		else:
			helper = "That patch opens up. Jump from the solid edge."
	_start_death(helper, "fall")

func _build_auto(start_x: float, stop_x: float, trigger_x: float, speed: float) -> void:
	var auto := Area2D.new()
	auto.position = Vector2(start_x, ROAD)
	auto.collision_layer = 0
	auto.body_entered.connect(_on_auto_contact)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(108, 72)
	shape.position.y = -36
	shape.shape = bounds
	auto.add_child(shape)
	var art := _prop(AUTO_ART, 0, 0.46, 5.52)
	art.reparent(auto, false)
	art.flip_h = true
	var warning := _label("BEEP!", -50, -111, 100, 23, Color("#702314"))
	warning.reparent(auto, false)
	warning.hide()
	add_child(auto)
	moving_autos.append({"body": auto, "warning": warning, "start": start_x,
		"stop": stop_x, "trigger": trigger_x, "speed": speed, "time_left": AUTO_WARNING,
		"activated": false})

func _update_autos(delta: float) -> void:
	for auto in moving_autos:
		if not auto.activated:
			if player.position.x >= auto.trigger:
				auto.activated = true
				auto.warning.show()
			continue
		if auto.time_left > 0.0:
			auto.time_left -= delta
			if auto.time_left <= 0.0:
				auto.warning.hide()
			continue
		auto.body.position.x = move_toward(auto.body.position.x, auto.stop, auto.speed * delta)

func _on_auto_contact(body: Node2D) -> void:
	if body == player and not player.finished and not player.entering and not player.dying:
		_start_death("Jump over the approaching auto.", "auto")

func _ground(x: float, width: float, parent: Node2D = null) -> CollisionShape2D:
	if parent == null:
		parent = self
	var body := StaticBody2D.new()
	var collision := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(width, 200)
	collision.shape = bounds
	body.position = Vector2(x + width / 2, ROAD + 100)
	body.add_child(collision)
	parent.add_child(body)
	_rect(x, ROAD, width, 200, Color("#303842"), parent)
	var stripe_start := int(x) - int(x) % 32
	for stripe_x in range(stripe_start, int(x + width), 32):
		var left := maxf(x, stripe_x)
		var right := minf(x + width, stripe_x + 32)
		var color := Color("#f7c248") if stripe_x % 64 == 0 else Color("#202630")
		_rect(left, ROAD, right - left, 18, color, parent)
	return collision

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

func _rect(x: float, y: float, w: float, h: float, color: Color, parent: Node2D = null) -> void:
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
	attempt += 1
	attempt_label.text = "Attempt %d" % attempt
	for trap in traps:
		if trap.bridge:
			bridge_timer = 0.0
			repair_visual.set_clock(0.0)
			trap.cover.hide()
			trap.collision.set_deferred("disabled", true)
			continue
		trap.warning = -1.0
		trap.collision.set_deferred("disabled", false)
		trap.cover.show()
		trap.crack.visible = trap.failed
	for auto in moving_autos:
		auto.body.position.x = auto.start
		auto.activated = false
		auto.time_left = AUTO_WARNING
		auto.warning.hide()
	if driver:
		driver.reset()
	player.respawn()
	falling_trap = -1
	helper_time = 0.0
	message.text = ""

func _finish() -> void:
	if street_number == 1:
		message.text = "Street 01 cleared!"
		get_tree().change_scene_to_file.call_deferred("res://scenes/street_02.tscn")
	elif street_number == 2:
		message.text = "Street 02 cleared!"
		get_tree().change_scene_to_file.call_deferred("res://scenes/street_03.tscn")
	elif street_number == 3:
		message.text = "Street 03 cleared!"
		get_tree().change_scene_to_file.call_deferred("res://scenes/street_04.tscn")
	elif street_number == 4:
		message.text = "Street 04 cleared!"
		get_tree().change_scene_to_file.call_deferred("res://scenes/street_05.tscn")
	else:
		message.text = "Tap Jump to play again."
		_show_story("MARKET CLEARED", "Four streets down. Six more to go before the station.")
