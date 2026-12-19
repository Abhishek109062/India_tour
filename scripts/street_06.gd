extends "res://scripts/main.gd"

const TOP_ROAD := 300.0
const LOWER_ROAD := 650.0
const LEVEL_WIDTH := 2600.0
const ROAD_DEPTH := 72.0
const STAIR_START := 560.0
const STAIR_WIDTH := 80.0
const TAXI_START := 2350.0
const TAXI_STOP := 1850.0
const TAXI_TRIGGER := 1450.0
const GROW_DISTANCE := 420.0
const GROW_SECONDS := 0.18
const GROWN_SCALE := 2.8

enum TaxiPhase { PARKED, WARNING, APPROACH, WAIT, LEAVE, DONE }
var taxi_phase := TaxiPhase.PARKED
var taxi_timer := 0.0
var taxi := Area2D.new()
var taxi_art := Sprite2D.new()
var taxi_callout := Label.new()
var checkpoint_reached := false
var jump_near_taxi := false
var taxi_sprung := false
var grow_elapsed := 0.0

func _ready() -> void:
	var backdrop := CanvasLayer.new()
	backdrop.layer = -1
	add_child(backdrop)
	var sky := Sprite2D.new()
	sky.texture = preload("res://assets/environments/street/street-background-concept.png")
	sky.centered = false
	sky.scale = Vector2(1280, 1040) / sky.texture.get_size()
	sky.modulate = Color("#c3c6ca")
	backdrop.add_child(sky)

	# A solid upper lane descends through seven physical steps. The lower road
	# beneath them catches an ordinary run or missed step without a hidden fall.
	_road_at(0, STAIR_START, TOP_ROAD)
	_road_at(STAIR_START, LEVEL_WIDTH - STAIR_START, LOWER_ROAD)
	for step in range(7):
		_road_at(STAIR_START + step * STAIR_WIDTH, STAIR_WIDTH, TOP_ROAD + step * 50.0, 58.0)
	_build_stair_rail()
	_build_scenery()
	_build_taxi()
	_prop(Rect2(80, 760, 160, 226), LEVEL_WIDTH - 95, .88, LOWER_ROAD + 2)
	_label("EXIT", LEVEL_WIDTH - 151, LOWER_ROAD - 196, 108, 24)

	_label("STREET 06", 20, 22, 176, 26, Color.WHITE).reparent($TouchControls, false)
	attempt_label = _label("Attempt 1", 1070, 20, 175, 24)
	attempt_label.reparent($TouchControls, false)
	message.text = ""
	message.anchor_left = .21
	message.anchor_right = .79
	message.anchor_top = 1.0
	message.anchor_bottom = 1.0
	message.offset_left = 0
	message.offset_right = 0
	message.offset_top = -98
	message.offset_bottom = -22
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	message.add_theme_font_size_override("font_size", 22)
	message.add_theme_color_override("font_color", Color("#242535"))
	player.position = Vector2(220, TOP_ROAD)
	player.level_width = LEVEL_WIDTH
	player.exit_x = LEVEL_WIDTH - 120
	player.fall_y = 850
	player.replay_on_jump = true
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	player.jumped.connect(_on_player_jump)
	add_child(player)
	camera.position = Vector2(850, 450)
	camera.zoom = Vector2.ONE * .75
	add_child(camera)
	if show_test_menu:
		_build_test_menu()

func _road_at(x: float, width: float, y: float, depth := ROAD_DEPTH) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(width, depth)
	shape.shape = bounds
	body.position = Vector2(x + width / 2, y + depth / 2)
	body.add_child(shape)
	add_child(body)
	_rect(x, y, width, depth, Color("#303842"))
	_rect(x, y + depth - 5, width, 5, Color("#202630"))
	for stripe_x in range(int(x), int(x + width), 32):
		var right := minf(x + width, stripe_x + 32)
		_rect(stripe_x, y, right - stripe_x, 16, Color("#f7c248") if int(stripe_x / 32) % 2 == 0 else Color("#202630"))

func _build_stair_rail() -> void:
	var rail := Line2D.new()
	rail.points = PackedVector2Array([Vector2(548, 260), Vector2(1112, 611)])
	rail.width = 7
	rail.default_color = Color("#f7c248")
	add_child(rail)
	for step in range(8):
		var x := STAIR_START + step * STAIR_WIDTH
		var y := TOP_ROAD + step * 50.0
		_rect(x + 4, y - 42, 5, 42, Color("#252b36"))
	_rect(65, 97, 239, 48, Color("#f7c248"))
	_label("LOWER LANE", 75, 105, 218, 24)
	for x in [78, 287]:
		_rect(x, 145, 11, TOP_ROAD - 145, Color("#252b36"))

func _build_scenery() -> void:
	_grounded_lower_prop("res://assets/environments/street/streetlight-grounded.png", 1390, 1.0)
	_grounded_lower_prop("res://assets/environments/street/tree-grounded.png", 2130, .85)
	_rect(1225, LOWER_ROAD - 122, 184, 122, Color("#544244"))
	_rect(1217, LOWER_ROAD - 134, 200, 17, Color("#f7c248"))
	_label("TEA STOP", 1242, LOWER_ROAD - 110, 153, 21)

func _grounded_lower_prop(path: String, x: float, factor: float) -> void:
	var prop := Sprite2D.new()
	prop.texture = load(path)
	prop.centered = false
	prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.scale = Vector2.ONE * factor
	prop.position = Vector2(x - prop.texture.get_width() * factor / 2, LOWER_ROAD - prop.texture.get_height() * factor)
	add_child(prop)

func _build_taxi() -> void:
	taxi.collision_layer = 0
	taxi.position = Vector2(TAXI_START, LOWER_ROAD)
	taxi.body_entered.connect(_on_taxi_contact)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(128, 88)
	shape.shape = bounds
	shape.position.y = -44
	taxi.add_child(shape)
	taxi_art.texture = SHEET
	taxi_art.region_enabled = true
	taxi_art.region_rect = AUTO_ART
	taxi_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	taxi_art.scale = Vector2.ONE * .55
	taxi_art.position.y = -59
	taxi_art.flip_h = true
	taxi.add_child(taxi_art)
	add_child(taxi)
	taxi_callout.position = Vector2(TAXI_START - 80, LOWER_ROAD - 188)
	taxi_callout.size.x = 160
	taxi_callout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	taxi_callout.add_theme_font_size_override("font_size", 25)
	taxi_callout.add_theme_color_override("font_color", Color("#fff1ae"))
	taxi_callout.add_theme_color_override("font_outline_color", Color("#242535"))
	taxi_callout.add_theme_constant_override("outline_size", 6)
	add_child(taxi_callout)
	_reset_taxi()

func _reset_taxi() -> void:
	taxi_phase = TaxiPhase.PARKED
	taxi_timer = 0
	taxi.position = Vector2(TAXI_START, LOWER_ROAD)
	taxi.scale = Vector2.ONE
	taxi.show()
	taxi_callout.text = ""
	taxi_art.flip_h = true
	jump_near_taxi = false
	taxi_sprung = false
	grow_elapsed = 0.0

func _on_player_jump() -> void:
	# An early jump can still spring the trap if the player is airborne when
	# the approaching auto enters the space they are trying to clear.
	if taxi_phase in [TaxiPhase.WARNING, TaxiPhase.APPROACH, TaxiPhase.WAIT] and player.position.x >= TAXI_TRIGGER:
		jump_near_taxi = true

func _grow_taxi_if_needed() -> void:
	if taxi_sprung or not jump_near_taxi or taxi_phase not in [TaxiPhase.APPROACH, TaxiPhase.WAIT]:
		return
	var gap := taxi.position.x - player.position.x
	if gap >= 0 and gap <= GROW_DISTANCE and not player.is_on_floor():
		taxi_sprung = true
		grow_elapsed = 0.0
		taxi_callout.text = "!"

func _physics_process(delta: float) -> void:
	if test_menu_open:
		return
	camera.position.x = clampf(player.position.x + 130, 850, LEVEL_WIDTH - 850)
	if player.dying or player.entering or player.finished:
		return
	if helper_time > 0:
		helper_time = maxf(0, helper_time - delta)
		if helper_time == 0:
			message.text = ""
	if not checkpoint_reached and player.position.x >= 1200 and player.is_on_floor() and player.position.y > TOP_ROAD + 200:
		checkpoint_reached = true
		player.spawn = Vector2(1200, LOWER_ROAD)
	_update_taxi(delta)

func _update_taxi(delta: float) -> void:
	if taxi_phase == TaxiPhase.PARKED and player.position.x >= TAXI_TRIGGER and player.is_on_floor():
		taxi_phase = TaxiPhase.WARNING
		taxi_timer = .7
		taxi_callout.text = "BEEP!"
	elif taxi_phase in [TaxiPhase.WARNING, TaxiPhase.WAIT]:
		taxi_timer -= delta
		if taxi_timer <= 0:
			if taxi_phase == TaxiPhase.WARNING:
				taxi_phase = TaxiPhase.APPROACH
			else:
				taxi_phase = TaxiPhase.LEAVE
				taxi_art.flip_h = false
				taxi_callout.text = ""
	elif taxi_phase == TaxiPhase.APPROACH:
		taxi.position.x = move_toward(taxi.position.x, TAXI_STOP, 300 * delta)
		if taxi.position.x <= TAXI_STOP:
			taxi_phase = TaxiPhase.WAIT
			taxi_timer = .65
	elif taxi_phase == TaxiPhase.LEAVE:
		taxi.position.x += 480 * delta
		if taxi_sprung:
			taxi.scale = Vector2.ONE * lerpf(GROWN_SCALE, 1.0, clampf((taxi.position.x - TAXI_STOP) / (LEVEL_WIDTH - TAXI_STOP), 0, 1))
		if taxi.position.x > LEVEL_WIDTH + 150:
			taxi.hide()
			taxi_phase = TaxiPhase.DONE
	_grow_taxi_if_needed()
	if taxi_sprung and taxi_phase in [TaxiPhase.APPROACH, TaxiPhase.WAIT]:
		grow_elapsed = minf(grow_elapsed + delta, GROW_SECONDS)
		taxi.scale = Vector2.ONE * lerpf(1.0, GROWN_SCALE, grow_elapsed / GROW_SECONDS)
	taxi_callout.position.x = taxi.position.x - 80
	taxi_callout.position.y = LOWER_ROAD - 118 * taxi.scale.x - 70

func _on_taxi_contact(body: Node2D) -> void:
	if body == player and taxi_phase != TaxiPhase.DONE and not player.dying and not player.entering and not player.finished:
		var hint := "The auto grows when you jump near it. Wait by the stairs until it clears." if taxi_sprung else "The approaching auto blocks the road. Wait by the stairs until it clears."
		_start_death(hint, "auto")

func _on_fall() -> void:
	_start_death("Keep moving down the stairs to the lower road.", "fall")

func _retry() -> void:
	attempt += 1
	attempt_label.text = "Attempt %d" % attempt
	_reset_taxi()
	player.respawn()
	helper_time = 0
	message.text = ""

func _finish() -> void:
	message.text = "Six streets down. Four more to the station. Tap Jump to replay."
