extends "res://scripts/main.gd"

const TOP_ROAD := 300.0
const LOWER_ROAD := 650.0
const LEVEL_WIDTH := 2200.0
const HOLE_START := 900.0
const SHUTTER_X := 1140.0
const ROAD_DEPTH := 72.0

var lower_street := false
const PotholeRoad = preload("res://scripts/moving_pothole_road.gd")
var pothole_road := PotholeRoad.new()
var hole_tracking := false
var hole_locked := false
var jump_active := false
var hole_target_left := HOLE_START
var shutter := Area2D.new()
var shutter_clock := 0.0
var shutter_lamp: ColorRect

func _ready() -> void:
	var backdrop := CanvasLayer.new()
	backdrop.layer = -1
	add_child(backdrop)
	var sky := Sprite2D.new()
	sky.texture = preload("res://assets/environments/street/street-background-concept.png")
	sky.centered = false
	sky.scale = Vector2(1280, 1040) / sky.texture.get_size()
	sky.modulate = Color("#b5c3cb")
	backdrop.add_child(sky)

	# Both road decks fit in the same frame, including the lower deck's base.
	pothole_road.road_y = TOP_ROAD
	pothole_road.road_width = LEVEL_WIDTH
	pothole_road.hole_left = HOLE_START
	add_child(pothole_road)
	_ground_at(0, LEVEL_WIDTH, LOWER_ROAD)

	# Two gates make the route fold back on itself.
	_prop(Rect2(80, 760, 160, 226), LEVEL_WIDTH - 95, 0.76, TOP_ROAD + 2)
	_label("DOWN", LEVEL_WIDTH - 143, TOP_ROAD - 164, 100, 20)
	_prop(Rect2(80, 760, 160, 226), 100, 0.76, LOWER_ROAD + 2)
	_label("EXIT", 49, LOWER_ROAD - 164, 100, 20)
	_build_shutter()
	_build_scenery()

	_label("STREET 05", 20, 22, 176, 26, Color.WHITE).reparent($TouchControls, false)
	attempt_label = _label("Attempt 1", 1070, 20, 175, 24)
	attempt_label.reparent($TouchControls, false)
	message.add_theme_color_override("font_color", Color("#242535"))
	message.text = ""
	player.position = Vector2(220, TOP_ROAD)
	player.level_width = LEVEL_WIDTH
	player.exit_x = LEVEL_WIDTH - 120
	player.fall_y = 770
	player.replay_on_jump = true
	player.jumped.connect(_on_upper_jump)
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	add_child(player)
	camera.position = Vector2(850, 445)
	camera.zoom = Vector2.ONE * 0.75
	add_child(camera)
	if show_test_menu:
		_build_test_menu()

func _ground_at(x: float, width: float, y: float, parent: Node2D = null) -> CollisionShape2D:
	if parent == null:
		parent = self
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(width, ROAD_DEPTH)
	shape.shape = bounds
	body.position = Vector2(x + width / 2, y + ROAD_DEPTH / 2)
	body.add_child(shape)
	parent.add_child(body)
	_rect(x, y, width, ROAD_DEPTH, Color("#303842"), parent)
	_rect(x, y + ROAD_DEPTH - 5, width, 5, Color("#202630"), parent)
	for stripe_x in range(int(x), int(x + width), 32):
		var right := minf(x + width, stripe_x + 32)
		_rect(stripe_x, y, right - stripe_x, 18, Color("#f7c248") if int(stripe_x / 32) % 2 == 0 else Color("#202630"), parent)
	return shape

func _build_scenery() -> void:
	# Slender supports leave the skyline visible between both road decks.
	_rect(34, 92, 232, TOP_ROAD - 92, Color("#4a4b58"))
	_rect(42, 99, 216, 45, Color("#f7c248"))
	_label("CROSSING", 44, 108, 212, 21)
	for x in [58, 238]:
		_rect(x, 150, 16, TOP_ROAD - 150, Color("#252b36"))
	for x in [580, 1690]:
		_rect(x, TOP_ROAD + ROAD_DEPTH, 25, LOWER_ROAD - TOP_ROAD - ROAD_DEPTH, Color("#48505b"))
		_rect(x - 15, LOWER_ROAD - 12, 55, 12, Color("#272f3a"))
	_rect(1320, LOWER_ROAD - 125, 194, 125, Color("#50434a"))
	_rect(1310, LOWER_ROAD - 135, 214, 16, Color("#f7c248"))
	_label("SERVICE", 1333, LOWER_ROAD - 113, 168, 19)

func _build_shutter() -> void:
	for x in [SHUTTER_X - 66, SHUTTER_X + 58]:
		_rect(x, LOWER_ROAD - 174, 8, 174, Color("#202630"))
		_rect(x + 2, LOWER_ROAD - 165, 3, 151, Color("#66717a"))
	_rect(SHUTTER_X - 76, LOWER_ROAD - 188, 152, 22, Color("#202630"))
	_rect(SHUTTER_X - 70, LOWER_ROAD - 184, 140, 10, Color("#f7c248"))
	shutter_lamp = ColorRect.new()
	shutter_lamp.position = Vector2(SHUTTER_X - 7, LOWER_ROAD - 204)
	shutter_lamp.size = Vector2(14, 14)
	shutter_lamp.color = Color("#ee7350")
	add_child(shutter_lamp)
	shutter.collision_layer = 0
	shutter.position = Vector2(SHUTTER_X, LOWER_ROAD - 55)
	shutter.body_entered.connect(_on_shutter_contact)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(100, 110)
	shape.shape = bounds
	shutter.add_child(shape)
	var panel := ColorRect.new()
	panel.position = Vector2(-50, -55)
	panel.size = Vector2(100, 110)
	panel.color = Color("#202630")
	shutter.add_child(panel)
	var face := ColorRect.new()
	face.position = Vector2(5, 5)
	face.size = Vector2(90, 100)
	face.color = Color("#65727d")
	panel.add_child(face)
	for y in [18, 40, 62]:
		var groove := ColorRect.new()
		groove.position = Vector2(8, y)
		groove.size = Vector2(84, 5)
		groove.color = Color("#394853")
		panel.add_child(groove)
	for i in range(5):
		var stripe := ColorRect.new()
		stripe.position = Vector2(i * 20, 91)
		stripe.size = Vector2(20, 14)
		stripe.color = Color("#f7c248") if i % 2 == 0 else Color("#202630")
		panel.add_child(stripe)
	add_child(shutter)

func _physics_process(delta: float) -> void:
	if story_time > 0.0 or test_menu_open:
		return
	camera.position.x = clampf(player.position.x + (0 if lower_street else 160), 850, LEVEL_WIDTH - 850)
	if player.entering or player.finished or player.dying:
		return
	if helper_time > 0.0:
		helper_time = maxf(0.0, helper_time - delta)
		if helper_time == 0.0:
			message.text = ""
	if lower_street:
		_update_shutter(delta)
		if player.position.x <= 125 and player.is_on_floor():
			player.begin_door_entry(Vector2(100, LOWER_ROAD - 28))
	else:
		if player.position.y > TOP_ROAD + 110:
			_start_death("The pothole moved to your landing spot. Try a different jump.", "fall")
			return
		if jump_active and not hole_locked:
			if player.velocity.y >= 0 and (player.is_on_floor() or player.position.y >= TOP_ROAD):
				jump_active = false
			elif player.velocity.x > 0:
				var gravity := 980.0
				var height := maxf(0.0, TOP_ROAD - player.position.y)
				var flight_time := (-player.velocity.y + sqrt(player.velocity.y * player.velocity.y + 2.0 * gravity * height)) / gravity
				var landing_x := player.position.x + player.velocity.x * flight_time
				if player.position.x < pothole_road.hole_left + pothole_road.hole_width and landing_x >= pothole_road.hole_left:
					hole_target_left = maxf(hole_target_left, landing_x - pothole_road.hole_width / 2.0)
					hole_target_left = minf(hole_target_left, LEVEL_WIDTH - pothole_road.hole_width - 120)
					hole_tracking = true
					hole_locked = true
					jump_active = false
		if hole_tracking:
			pothole_road.move_hole_to(move_toward(pothole_road.hole_left, hole_target_left, 600.0 * delta))
			if is_equal_approx(pothole_road.hole_left, hole_target_left):
				hole_tracking = false

func _on_upper_jump() -> void:
	if not lower_street and not hole_locked:
		jump_active = true

func _update_shutter(delta: float) -> void:
	shutter_clock = fmod(shutter_clock + delta, 3.6)
	var raised := 0.0
	if shutter_clock >= 1.3 and shutter_clock < 1.8:
		raised = smoothstep(1.3, 1.8, shutter_clock)
	elif shutter_clock >= 1.8 and shutter_clock < 2.8:
		raised = 1.0
	elif shutter_clock >= 2.8 and shutter_clock < 3.3:
		raised = 1.0 - smoothstep(2.8, 3.3, shutter_clock)
	shutter.position.y = LOWER_ROAD - 55 - 135 * raised
	shutter_lamp.color = Color("#48c294") if raised > 0.85 else Color("#ee7350")

func _on_shutter_contact(body: Node2D) -> void:
	if body == player and lower_street and not player.dying and not player.entering and not player.finished:
		_start_death("Pass under the shutter while it is raised.", "auto")

func _on_fall() -> void:
	_start_death("Watch the road ahead.", "fall")

func _retry() -> void:
	attempt += 1
	attempt_label.text = "Attempt %d" % attempt
	hole_tracking = false
	jump_active = false
	shutter_clock = 0.0
	shutter.position.y = LOWER_ROAD - 55
	shutter_lamp.color = Color("#ee7350")
	player.respawn()
	helper_time = 0.0
	message.text = ""

func _finish() -> void:
	if not lower_street:
		lower_street = true
		player.spawn = Vector2(LEVEL_WIDTH - 180, LOWER_ROAD)
		player.respawn()
		player.exit_x = LEVEL_WIDTH + 1000
		camera.position.x = LEVEL_WIDTH - 850
	else:
		get_tree().change_scene_to_file.call_deferred("res://scenes/street_06.tscn")
