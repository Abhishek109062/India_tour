extends "res://scripts/main.gd"

const TOP_ROAD := 300.0
const LOWER_ROAD := 650.0
const LEVEL_WIDTH := 2200.0
const HOLE_START := 900.0
const SHUTTER_X := 1140.0
const ROAD_DEPTH := 96.0
const LOWER_DEPTH := 200.0
const LOWER_WALK_Y := LOWER_ROAD + 58.0

var lower_street := false
const TOLL_X := 1570.0
var toll := Area2D.new()
var toll_clock := -1.0
var toll_sign: Label
var toll_seen := false
const PotholeRoad = preload("res://scripts/moving_pothole_road.gd")
var pothole_road := PotholeRoad.new()
var hole_tracking := false
var hole_locked := false
var jump_active := false
var hole_target_left := HOLE_START
var shutter := Area2D.new()
var shutter_clock := 0.0
var shutter_lamp: ColorRect
var shutter_was_open := false
var second_was_open := false
var shutter_2 := Area2D.new()
var shutter_2_lamp: ColorRect

func _ready() -> void:
	sky_sprite = GameFX.add_sky_backdrop(self, Color.WHITE, 5)

	# Both road decks fit in the same frame, including the lower deck's base.
	pothole_road.road_y = TOP_ROAD
	pothole_road.road_width = LEVEL_WIDTH
	pothole_road.hole_left = HOLE_START
	add_child(pothole_road)
	_ground_at(0, LEVEL_WIDTH, LOWER_ROAD)

	# Two gates make the route fold back on itself.
	GameFX.prop(self, "res://assets/environments/street/props/exit_door.png", LEVEL_WIDTH - 95, TOP_ROAD + 2.0, 0.80)
	_label("DOWN", LEVEL_WIDTH - 143, TOP_ROAD - 150, 96, 17, Color("#19242c"))
	GameFX.prop(self, "res://assets/environments/street/props/exit_door.png", 100, LOWER_ROAD + 2.0, 0.80)
	_label("EXIT", 52, LOWER_ROAD - 150, 96, 17, Color("#19242c"))
	_build_shutter()
	_build_scenery()
	_build_toll()

	player.position = Vector2(220, TOP_ROAD)
	player.level_width = LEVEL_WIDTH
	player.exit_x = LEVEL_WIDTH - 120
	player.fall_y = 830
	player.z_index = 3
	player.replay_on_jump = true
	player.jumped.connect(_on_upper_jump)
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	add_child(player)
	camera.position = Vector2(850, 370)
	camera.zoom = Vector2.ONE * 0.75
	add_child(camera)
	_start_street(5)

func _ground_at(x: float, width: float, y: float, parent: Node2D = null) -> CollisionShape2D:
	if parent == null:
		parent = self
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(width, LOWER_DEPTH - (LOWER_WALK_Y - LOWER_ROAD))
	shape.shape = bounds
	body.position = Vector2(x + width / 2, LOWER_WALK_Y + bounds.size.y / 2.0)
	body.add_child(shape)
	parent.add_child(body)
	var surface := RoadSurface.new()
	surface.position = Vector2(x, y)
	surface.style = "asphalt"
	surface.world_x = x
	surface.width = width
	surface.depth = LOWER_DEPTH
	parent.add_child(surface)
	return shape

func _build_scenery() -> void:
	GameFX.prop(self, "res://assets/environments/street/props/crossing_booth.png", 148, TOP_ROAD + 2.0, 1.0)
	_label("CROSSING", 74, TOP_ROAD - 187, 148, 18, Color("#19242c"))
	for x in [580, 1690]:
		_rect(x, TOP_ROAD + ROAD_DEPTH, 25, LOWER_ROAD - TOP_ROAD - ROAD_DEPTH, Color("#48505b"))
		_rect(x - 15, LOWER_ROAD - 12, 55, 12, Color("#272f3a"))
	GameFX.prop(self, "res://assets/environments/street/props/service_booth.png", 1420, LOWER_ROAD + 2.0, 1.0)
	_label("SERVICE", 1362, LOWER_ROAD - 96, 116, 15, Color("#19242c"))
	GameFX.add_anchored_bunting(self, 256, 820, TOP_ROAD - 148, TOP_ROAD + 2.0, false, true)

func _build_toll() -> void:
	# Short approach rails stop before the adaptive hole's maximum reach.
	for x in [360, 520, 680, 1740, 1900]:
		for dx in [0, 76, 152]:
			_rect(x + dx, TOP_ROAD - 42, 8, 42, Color("#253047"))
		_rect(x, TOP_ROAD - 42, 160, 14, Color("#253047"))
		_rect(x, TOP_ROAD - 40, 160, 4, Color("#acbfc7"))
		for dx in [8, 84]:
			_rect(x + dx, TOP_ROAD - 36, 22, 6, Color("#ffc447"))
	_rect(TOLL_X - 52, TOP_ROAD - 3, 104, 10, Color("#182138"))
	toll_sign = GameFX.make_pill_label(self, "FREE PASS", TOLL_X - 73, TOP_ROAD + 22, 146, 40, 19, Color("#91ffca"))
	toll.position = Vector2(TOLL_X, TOP_ROAD)
	toll.collision_layer = 0
	toll.z_index = 2
	var hit := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(84, 68)
	hit.shape = bounds
	hit.position.y = -34
	toll.add_child(hit)
	for dx in [-39, -11, 17]:
		_rect(dx, -60, 22, 60, Color("#182138"), toll)
		_rect(dx + 4, -55, 14, 55, Color("#cc4838"), toll)
		_rect(dx + 4, -43, 14, 9, Color("#ffedb8"), toll)
		_rect(dx + 4, -25, 14, 9, Color("#ffedb8"), toll)
	_rect(-44, -68, 88, 12, Color("#182138"), toll)
	for i in range(4):
		_rect(-40 + i * 22, -65, 14, 6, Color("#ffbd40"), toll)
	toll.scale.y = 0.01
	toll.body_entered.connect(_on_toll_contact)
	add_child(toll)

func _update_toll(delta: float) -> void:
	if player.position.x >= 1330 and player.is_on_floor() and player.spawn.x < 1330:
		player.spawn = Vector2(1330, TOP_ROAD)
	if toll_clock < 0:
		if player.position.x < TOLL_X - (130 if toll_seen else 172):
			return
		toll_clock = 0
		toll_sign.text = "PAY UP!"
		toll_sign.add_theme_color_override("font_color", Color("#ffbf58"))
		GameFX.play(self, "phatak_ding", -5.0)
	toll_clock += delta
	toll.scale.y = maxf(0.01, smoothstep(0.07, 0.25, toll_clock))
	# Also check a player who stepped inside before the bollards rose.
	if toll.overlaps_body(player):
		_on_toll_contact(player)

func _on_toll_contact(body: Node2D) -> void:
	if body == player and toll.scale.y > 0.1 and not lower_street and not player.dying:
		toll_seen = true
		_miss("toll",Vector2(1430,TOP_ROAD),"Toll unpaid!","auto",true)

const FRAME = preload("res://assets/environments/street/props/lift_frame.svg")
const PANEL = preload("res://assets/environments/street/props/shutter.svg")
var chains: Array[Line2D] = []
var false_lift := false

func _build_shutter() -> void:
	shutter_lamp = _mount_gate(shutter, SHUTTER_X)
	shutter_2_lamp = _mount_gate(shutter_2, 760)

func _mount_gate(gate: Area2D, x: float) -> ColorRect:
	var frame := Sprite2D.new()
	frame.texture = FRAME
	frame.position = Vector2(x, LOWER_WALK_Y - 141)
	add_child(frame)
	var lamp := ColorRect.new()
	lamp.position = Vector2(x - 28, LOWER_WALK_Y - 262)
	lamp.size = Vector2(56, 16)
	lamp.color = Color("#ee7350")
	add_child(lamp)
	for side in [-1, 1]:
		var chain := Line2D.new()
		chain.position = Vector2(x + side * 32, LOWER_WALK_Y - 225)
		chain.width = 6
		chain.default_color = Color("#243044")
		chain.points = PackedVector2Array([Vector2.ZERO, Vector2(0, 115)])
		add_child(chain)
		chains.append(chain)
	gate.collision_layer = 0
	gate.z_index = 2
	gate.position = Vector2(x, LOWER_WALK_Y - 55)
	gate.body_entered.connect(_on_shutter_contact.bind(gate))
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = PANEL.get_size()
	shape.shape = bounds
	gate.add_child(shape)
	var face := Sprite2D.new()
	face.texture = PANEL
	gate.add_child(face)
	add_child(gate)
	return lamp

func _physics_process(delta: float) -> void:
	if story_time > 0.0 or pause_open:
		return
	_follow_camera(player.position.x + (0 if lower_street else 160))
	if player.entering or player.finished or player.dying:
		return
	if _tick_extras(delta):
		return
	if lower_street:
		if player.position.x <= 675 and player.is_on_floor() and player.spawn.x > 675:
			player.spawn = Vector2(675, LOWER_WALK_Y)
		_update_shutter(delta)
		if player.position.x <= 125 and player.is_on_floor():
			player.begin_door_entry(Vector2(100, LOWER_WALK_Y - 28))
	else:
		_update_toll(delta)
		if player.position.y > TOP_ROAD + 110:
			if not retry_clues.has("hole"):
				# Once the player has missed, lay the trap a little farther along.
				hole_target_left = minf(hole_target_left + 70,1100)
				hole_locked = true
			_miss("hole",Vector2(hole_target_left-65,TOP_ROAD),"Oops, shifted again!","fall",true)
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
					if hole_target_left > pothole_road.hole_left:
						GameFX.play(self, "pothole_shift", -7)
					GameFX.shake(camera, 5.5, 0.16)
					_spawn_trap_taunt(Vector2(hole_target_left + pothole_road.hole_width * 0.5, TOP_ROAD - 42.0))
		if hole_tracking:
			pothole_road.move_hole_to(move_toward(pothole_road.hole_left, hole_target_left, 600.0 * delta))
			if is_equal_approx(pothole_road.hole_left, hole_target_left):
				hole_tracking = false

func _on_upper_jump() -> void:
	if not lower_street and not hole_locked:
		jump_active = true

func _update_shutter(delta: float) -> void:
	shutter_clock = fmod(shutter_clock + delta, 3.6)
	var c1 := fmod(shutter_clock + (.6 if retry_clues.has("shutter") else 0.0),3.6)
	var c2 := fmod(shutter_clock + (2.4 if retry_clues.has("shutter_2") else 1.8), 3.6)
	var first := _lift(c1)
	var second := _lift(c2)
	# A short amber twitch before the true opening. There is never a false green.
	var twitch := c2 >= 0.25 and c2 < 1.0
	if twitch:
		second = 0.46 * smoothstep(0.25, 0.57, c2) * (1.0 - smoothstep(0.66, 1.0, c2))
	if twitch and not false_lift:
		GameFX.nearby(player, shutter_2.position.x, "shutter_clank", -8, 1.45)
	false_lift = twitch
	shutter.position.y = LOWER_WALK_Y - 55 - 135 * first
	shutter_2.position.y = LOWER_WALK_Y - 55 - 135 * second
	for i in range(chains.size()):
		var lift := first if i < 2 else second
		chains[i].set_point_position(1, Vector2(0, maxf(0, 115 - 135 * lift)))
	shutter_lamp.color = _lamp_color(first, c1)
	shutter_2_lamp.color = Color("#ffbd40") if twitch else _lamp_color(second, c2)
	if (first > 0.85) != shutter_was_open:
		shutter_was_open = first > 0.85
		GameFX.nearby(player, shutter.position.x, "shutter", -4, 1.28 if shutter_was_open else .94)
	if (second > .85) != second_was_open:
		second_was_open = second > .85
		GameFX.nearby(player, shutter_2.position.x, "shutter", -4, 1.33 if second_was_open else .9)

func _lift(phase: float) -> float:
	return smoothstep(1.3, 1.8, phase) * (1.0 - smoothstep(2.8, 3.3, phase))

func _lamp_color(raised: float, phase: float) -> Color:
	if raised <= 0.85: return Color("#ee7350")
	return Color("#f7c248") if phase >= 2.35 else Color("#48c294")

func _on_shutter_contact(body: Node2D, gate: Area2D) -> void:
	if body == player and lower_street and not player.dying and not player.entering and not player.finished:
		_miss("shutter" if gate == shutter else "shutter_2",Vector2(gate.position.x+90, LOWER_WALK_Y),"Shutter therapy!")

func _on_fall() -> void:
	_start_death("Mind the gap!", "fall")

func _retry() -> void:
	_begin_retry()
	toll_clock = -1.0
	toll.scale.y = 0.01
	toll_sign.text = "JUMP!" if toll_seen else "FREE PASS"
	hole_tracking = false
	jump_active = false
	shutter_clock = 0.0
	false_lift = false
	if hole_locked:
		pothole_road.move_hole_to(hole_target_left)
	shutter_was_open = false
	second_was_open = false
	shutter.position.y = LOWER_WALK_Y - 55
	shutter_lamp.color = Color("#ee7350")
	shutter_2.position.y = LOWER_WALK_Y - 55
	shutter_2_lamp.color = Color("#ee7350")
	player.respawn()

func _finish() -> void:
	if not lower_street:
		lower_street = true
		player.spawn = Vector2(LEVEL_WIDTH - 180, LOWER_WALK_Y)
		player.respawn()
		player.exit_x = LEVEL_WIDTH + 1000
		_follow_camera(LEVEL_WIDTH)
	else:
		_record_clear()
		Chapters.play(self, street_number + 1)
