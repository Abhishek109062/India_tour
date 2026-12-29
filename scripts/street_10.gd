extends "res://scripts/main.gd"

const ROAD_Y := 560.0
const ROAD_WALK_Y := ROAD_Y + 50.0
const DECK_Y := 440.0
const ROAD_DEPTH := 200.0
const DECK_DEPTH := 104.0
const LEVEL_WIDTH := 5100.0
const START_POS := Vector2(180, ROAD_WALK_Y)

# Beat 1: Fake painted pit + beam, then real cracking pothole
const FAKE_PIT_LEFT := 580.0
const FAKE_PIT_RIGHT := 720.0
const REAL_PIT_LEFT := 820.0
const REAL_PIT_RIGHT := 960.0
const BEAM_REST_Y := ROAD_WALK_Y - 240.0
const BEAM_SLAM_Y := ROAD_WALK_Y - 128.0

# Beat 2: Oil spill leading into lying traffic signal
const SPILL_LEFT := 1150.0
const SPILL_RIGHT := 1410.0
const ZEBRA_LEFT := 1440.0
const ZEBRA_RIGHT := 1720.0
const SIGNAL_CYCLE := 5.2
const SIGNAL_GREEN_END := 2.4
const SIGNAL_AUTO_START := 1960.0
const SIGNAL_AUTO_END := 1080.0

# Beat 3: TT spotlight + middle gap
const TT_ZONE_LEFT := 1980.0
const TT_ZONE_RIGHT := 2440.0
const TT_GAP_LEFT := 2170.0
const TT_GAP_RIGHT := 2300.0
const TT_BOOTH_X := 2500.0
const TT_CYCLE := 4.8

# Beat 4: Ramp + U-turn zone
const RAMP_LEFT := 2680.0
const RAMP_RIGHT := 2940.0
const UTURN_ON_X := 3000.0
const UTURN_OFF_X := 3400.0
const UTURN_GAP_LEFT := 3160.0
const UTURN_GAP_RIGHT := 3285.0

# Beat 5: Collapsing WELCOME carpet + Central Station gate prank
const CARPET_LEFT := 3760.0
const CARPET_RIGHT := 3900.0
const STATION_GATE_X := 4760.0

const CHECKPOINT_1 := Vector2(1040, ROAD_WALK_Y)
const CHECKPOINT_2 := Vector2(1800, ROAD_WALK_Y)
const CHECKPOINT_3 := Vector2(2580, ROAD_WALK_Y)
const CHECKPOINT_4 := Vector2(3460, DECK_Y)

enum BeamState { IDLE, SLAMMING, DOWN }
enum GateState { CLOSED_FAKE, SHUTTERING, CHASE, OPEN }

var checkpoint_level := 0

# Beat 1
var jump_sign_label: Label
var beam := Area2D.new()
var beam_state := BeamState.IDLE
var real_pit_cover := Node2D.new()
var real_pit_col: CollisionShape2D
var real_pit_crack: Line2D
var real_pit_timer := -1.0
var real_pit_failed := false

# Beat 2
var signal_started := false
var signal_clock := 0.0
var signal_green := true
var signal_red_lamp: ColorRect
var signal_green_lamp: ColorRect
var signal_label: Label
var signal_auto := Area2D.new()
var signal_auto_active := false
var signal_auto_warn := 0.0
var signal_auto_callout: Label

# Beat 3
var tt_clock := 0.0
var tt_state := 0
var tt_lamp: ColorRect
var tt_cone: ColorRect
var tt_label: Label

# Beat 4
var uturn_state := 0
var uturn_banner_label: Label
var uturn_exit_lamp: ColorRect
var uturn_flash := ColorRect.new()

# Beat 5
var carpet_cover := Node2D.new()
var carpet_col: CollisionShape2D
var carpet_crack: Line2D
var carpet_label: Label
var carpet_timer := -1.0
var carpet_failed := false
var gate_state := GateState.CLOSED_FAKE
var gate_timer := 0.0
var gate_shutter: ColorRect
var gate_label: Label
var story_ticket := Node2D.new()
var beam_seen := false
const TICKET_X := 4150.0
var clock_hand_min: ColorRect

func _ready() -> void:
	sky_sprite = GameFX.add_sky_backdrop(self, Color.WHITE, 10)

	# Road geometry (200px colonial tiles grounded at ROAD_WALK_Y!)
	_deck_at(0, REAL_PIT_LEFT, ROAD_Y, ROAD_DEPTH, null, "colonial", ROAD_WALK_Y - ROAD_Y)
	_deck_at(REAL_PIT_RIGHT, TT_GAP_LEFT - REAL_PIT_RIGHT, ROAD_Y, ROAD_DEPTH, null, "colonial", ROAD_WALK_Y - ROAD_Y)
	_deck_at(TT_GAP_RIGHT, RAMP_LEFT - TT_GAP_RIGHT, ROAD_Y, ROAD_DEPTH, null, "colonial", ROAD_WALK_Y - ROAD_Y)
	_build_ramp()
	_deck_at(RAMP_RIGHT, UTURN_GAP_LEFT - RAMP_RIGHT, DECK_Y, DECK_DEPTH, null, "flyover")
	_deck_at(UTURN_GAP_RIGHT, CARPET_LEFT - UTURN_GAP_RIGHT, DECK_Y, DECK_DEPTH, null, "flyover")
	_deck_at(CARPET_RIGHT, LEVEL_WIDTH - CARPET_RIGHT, DECK_Y, DECK_DEPTH, null, "flyover")

	# Pillars beneath elevated station plaza
	for px in [2960, 3360, 3660, 3980, 4340, 4660, 4930]:
		_rect(px, DECK_Y + DECK_DEPTH, 36, 360, Color("#4a535e"))
		_rect(px + 6, DECK_Y + DECK_DEPTH, 8, 360, Color("#606b77"))

	_build_start_banner()
	_build_beat_1()
	_build_beat_2()
	_build_beat_3()
	_build_beat_4()
	_build_beat_5()


	uturn_banner_label.add_theme_color_override("font_outline_color", Color("#202630"))
	uturn_banner_label.add_theme_constant_override("outline_size", 5)
	uturn_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	uturn_flash.color = Color(0.55, 0.35, 0.85, 0.0)
	uturn_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$TouchControls.add_child(uturn_flash)

	player.position = START_POS
	player.spawn = START_POS
	player.level_width = LEVEL_WIDTH
	player.exit_x = 99999.0 # Managed by Beat 5 Central Station gate
	player.fall_y = 740.0
	player.z_index = 3
	player.replay_on_jump = false
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	player.jumped.connect(_on_player_jump)
	add_child(player)

	camera.position = Vector2(850, 280)
	camera.zoom = Vector2.ONE * 0.75
	add_child(camera)

	_start_street(10)

func _deck_at(x: float, width: float, y: float, depth: float, parent: Node2D = null, style := "colonial", walk_offset := 0.0) -> CollisionShape2D:
	if parent == null:
		parent = self
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(width, depth - walk_offset)
	shape.shape = bounds
	body.position = Vector2(x + width / 2.0, y + walk_offset + bounds.size.y / 2.0)
	body.add_child(shape)
	parent.add_child(body)
	var surface := RoadSurface.new()
	surface.position = Vector2(x, y)
	surface.style = style
	surface.world_x = x
	surface.width = width
	surface.depth = depth
	parent.add_child(surface)
	return shape

func _build_ramp() -> void:
	var body := StaticBody2D.new()
	var poly := CollisionPolygon2D.new()
	poly.polygon = PackedVector2Array([
		Vector2(RAMP_LEFT, ROAD_WALK_Y),
		Vector2(RAMP_RIGHT, DECK_Y),
		Vector2(RAMP_RIGHT, DECK_Y + DECK_DEPTH),
		Vector2(RAMP_LEFT, ROAD_Y + ROAD_DEPTH),
	])
	body.add_child(poly)
	add_child(body)

	var fill := Polygon2D.new()
	fill.polygon = poly.polygon
	fill.color = Color("#7e868e")
	add_child(fill)

	var edge := Line2D.new()
	edge.points = PackedVector2Array([Vector2(RAMP_LEFT, ROAD_WALK_Y + 6), Vector2(RAMP_RIGHT, DECK_Y + 6)])
	edge.width = 12.0
	edge.default_color = Color("#ced3d6")
	add_child(edge)

func _build_start_banner() -> void:
	_rect(50, ROAD_Y - 180, 12, 180, Color("#202630"))
	_rect(250, ROAD_Y - 180, 12, 180, Color("#202630"))
	_rect(36, ROAD_Y - 210, 240, 44, Color("#202630"))
	_rect(42, ROAD_Y - 204, 228, 32, Color("#f7c248"))
	_label("LAST STREET!", 42, ROAD_Y - 199, 228, 21, Color("#202630"))

# Beat 1: Painted pit + beam (centered on colonial tiles), followed by real pothole
func _build_beat_1() -> void:
	_rect(FAKE_PIT_LEFT, ROAD_Y + 22, FAKE_PIT_RIGHT - FAKE_PIT_LEFT, 42, Color("#191923"))
	_rect(496, ROAD_Y - 118, 10, 118, Color("#202630"))
	_rect(444, ROAD_Y - 156, 116, 46, Color("#202630"))
	_rect(449, ROAD_Y - 151, 106, 36, Color("#f7c248"))
	jump_sign_label = _label("PWD", 449, ROAD_Y - 146, 106, 20, Color("#202630"))

	for gx in [FAKE_PIT_LEFT - 26, FAKE_PIT_RIGHT + 14]:
		_rect(gx, BEAM_REST_Y - 36, 12, ROAD_Y - (BEAM_REST_Y - 36), Color("#252b36"))
	beam.collision_layer = 0
	beam.z_index = 2
	beam.position = Vector2((FAKE_PIT_LEFT + FAKE_PIT_RIGHT) / 2.0, BEAM_REST_Y)
	beam.body_entered.connect(_on_beam_contact)
	var bshape := CollisionShape2D.new()
	var bbounds := RectangleShape2D.new()
	bbounds.size = Vector2(188, 34)
	bshape.shape = bbounds
	bshape.position.y = -17
	beam.add_child(bshape)
	_rect(-96, -38, 192, 38, Color("#202630"), beam)
	for i in range(6):
		_rect(-92 + i * 31, -33, 18, 28, Color("#f7c248") if i % 2 == 0 else Color("#ee7350"), beam)
	_rect(-34,-31,68,23,Color("#202630"),beam)
	for x in [-25,0,25]:
		_rect(x-4,-23,8,8,Color("#819498"),beam)
	add_child(beam)

	add_child(RoadSurface.make_pothole("colonial", REAL_PIT_LEFT, ROAD_Y, REAL_PIT_RIGHT - REAL_PIT_LEFT, ROAD_DEPTH))
	add_child(real_pit_cover)
	real_pit_col = _deck_at(REAL_PIT_LEFT, REAL_PIT_RIGHT - REAL_PIT_LEFT, ROAD_Y, ROAD_DEPTH, real_pit_cover, "colonial", ROAD_WALK_Y - ROAD_Y)
	real_pit_crack = Line2D.new()
	real_pit_crack.points = PackedVector2Array([
		Vector2(REAL_PIT_LEFT + 14, ROAD_Y + 2), Vector2(REAL_PIT_LEFT + 32, ROAD_Y + 20),
		Vector2(REAL_PIT_LEFT + 22, ROAD_Y + 42),
	])
	real_pit_crack.width = 4
	real_pit_crack.default_color = Color("#7a303b")
	real_pit_cover.add_child(real_pit_crack)
	real_pit_crack.hide()

func _on_beam_contact(body: Node2D) -> void:
	if body == player and beam_state != BeamState.IDLE and not player.dying and not player.entering and not player.finished:
		beam_seen = true
		_miss("beam",Vector2(505,ROAD_WALK_Y),"Painted hole! Gotcha!")

func _update_beat_1(delta: float) -> void:
	# On a rematch the beam falls on approach, leaving room to walk beneath.
	if beam_seen and beam_state == BeamState.IDLE and FAKE_PIT_LEFT - 185 <= player.position.x and player.position.x < FAKE_PIT_RIGHT:
		beam_state = BeamState.SLAMMING
	if beam_state == BeamState.SLAMMING:
		beam.position.y = move_toward(beam.position.y, BEAM_SLAM_Y, 1300.0 * delta)
		if is_equal_approx(beam.position.y, BEAM_SLAM_Y):
			beam_state = BeamState.DOWN
			GameFX.play(self, "slap_thud", -2.0)
			GameFX.shake(camera, 8.0, 0.2)
	if real_pit_cover.visible:
		if real_pit_timer < 0.0:
			if player.position.x >= REAL_PIT_LEFT - 105:
				real_pit_timer = .08 if real_pit_failed else .20
				real_pit_crack.show()
		else:
			real_pit_timer -= delta
			if real_pit_timer <= 0.0:
				real_pit_cover.hide()
				real_pit_col.set_deferred("disabled", true)
				_play_pothole_sfx()
				GameFX.shake(camera, 5.5, 0.16)

# Beat 2: Slippery oil + lying traffic light (centered on colonial road!)
func _build_beat_2() -> void:
	GameFX.prop(self, "res://assets/environments/street/props/oil_barrel.png", SPILL_LEFT - 26, ROAD_WALK_Y + 4.0, 1.0, 2)
	GameFX.spill(self, SPILL_LEFT, SPILL_RIGHT, ROAD_WALK_Y)
	for zx in range(int(ZEBRA_LEFT), int(ZEBRA_RIGHT), 38):
		_rect(zx, ROAD_Y + 18, 22, 50, Color("#e9ecef"))

	var sx := (ZEBRA_LEFT + ZEBRA_RIGHT) / 2.0
	_rect(sx - 6, ROAD_Y - 252, 12, 252, Color("#202630"))
	_rect(sx - 30, ROAD_Y - 284, 60, 106, Color("#202630"))
	_rect(sx - 25, ROAD_Y - 279, 50, 96, Color("#3a4450"))
	signal_red_lamp = ColorRect.new()
	signal_red_lamp.position = Vector2(sx - 16, ROAD_Y - 270)
	signal_red_lamp.size = Vector2(32, 32)
	signal_red_lamp.color = Color("#5a2727")
	add_child(signal_red_lamp)
	signal_green_lamp = ColorRect.new()
	signal_green_lamp.position = Vector2(sx - 16, ROAD_Y - 226)
	signal_green_lamp.size = Vector2(32, 32)
	signal_green_lamp.color = Color("#48c294")
	add_child(signal_green_lamp)
	signal_label = GameFX.make_pill_label(self, "WALK", sx - 56, ROAD_Y - 324, 112, 32, 18, Color("#48c294"))

	signal_auto.collision_layer = 0
	signal_auto.z_index = 2
	signal_auto.position = Vector2(SIGNAL_AUTO_START, ROAD_WALK_Y)
	signal_auto.body_entered.connect(_on_signal_auto_contact)
	var ashape := CollisionShape2D.new()
	var abounds := RectangleShape2D.new()
	abounds.size = Vector2(118, 76)
	ashape.shape = abounds
	ashape.position.y = -38
	signal_auto.add_child(ashape)
	var art := Sprite2D.new()
	art.texture = AUTO_TEX
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.scale = Vector2.ONE * 0.80
	art.position.y = -art.texture.get_height() * 0.40 + 2.0
	GameFX.ground_shadow(signal_auto, 66.0, 8.0, 0.0)
	signal_auto.add_child(art)
	signal_auto_callout = _label("", -60, -124, 120, 22, Color("#fff1ae"))
	signal_auto_callout.add_theme_color_override("font_outline_color", Color("#232332"))
	signal_auto_callout.add_theme_constant_override("outline_size", 6)
	signal_auto_callout.reparent(signal_auto, false)
	add_child(signal_auto)
	signal_auto.hide()

func _update_beat_2(delta: float) -> void:
	if player.is_on_floor() and player.position.x >= SPILL_LEFT and player.position.x <= SPILL_RIGHT and absf(player.position.y - ROAD_WALK_Y) < 6.0:
		player.traction = 0.25
	else:
		player.traction = 1.0

	if not signal_started:
		if player.position.x >= SPILL_LEFT - 120:
			signal_started = true
		else:
			return
	signal_clock = fmod(signal_clock + delta, SIGNAL_CYCLE)
	signal_green = signal_clock < SIGNAL_GREEN_END
	signal_red_lamp.color = Color("#4f2323") if signal_green else Color("#ee5544")
	signal_green_lamp.color = Color("#48c294") if signal_green else Color("#1f4d3b")
	if signal_green:
		signal_label.text = "JK!" if signal_auto_active else "WALK"
		signal_label.add_theme_color_override("font_color", Color("#fff1ae") if signal_auto_active else Color("#48c294"))
	else:
		signal_label.text = "STOP"
		signal_label.add_theme_color_override("font_color", Color("#ee5544"))

	if not signal_auto_active and signal_green and player.position.x >= ZEBRA_LEFT - 10 and player.position.x <= ZEBRA_RIGHT + 10 and player.position.y <= ROAD_WALK_Y + 4:
		signal_auto_active = true
		signal_auto_warn = 0.16
		signal_auto.position = Vector2(SIGNAL_AUTO_START, ROAD_WALK_Y)
		signal_auto.show()
		signal_auto_callout.text = "BEEP!!" if retry_clues.has("traffic") else ""
		GameFX.play(self, "auto_horn", -2.0)

	if signal_auto_active:
		if signal_auto_warn > 0.0:
			signal_auto_warn -= delta
			return
		signal_auto.position.x = move_toward(signal_auto.position.x, SIGNAL_AUTO_END, 760.0 * delta)
		if signal_auto.position.x <= SIGNAL_AUTO_END:
			signal_auto_active = false
			signal_auto_callout.text = ""
			signal_auto.hide()

func _on_signal_auto_contact(body: Node2D) -> void:
	if body == player and signal_auto_active and not player.dying and not player.entering and not player.finished:
		_miss("traffic",Vector2(ZEBRA_LEFT-105,ROAD_WALK_Y),"Slippery surprise!")

# Beat 3: TT spotlight + gap
func _build_beat_3() -> void:
	add_child(RoadSurface.make_pothole("colonial", TT_GAP_LEFT, ROAD_Y, TT_GAP_RIGHT - TT_GAP_LEFT, ROAD_DEPTH))
	tt_cone = ColorRect.new()
	tt_cone.position = Vector2(TT_ZONE_LEFT, ROAD_Y - 220)
	tt_cone.size = Vector2(TT_ZONE_RIGHT - TT_ZONE_LEFT, 290)
	tt_cone.color = Color(0.28, 0.76, 0.58, 0.14)
	tt_cone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tt_cone)

	_rect(TT_BOOTH_X - 46, ROAD_Y - 190, 92, 190, Color("#202630"))
	_rect(TT_BOOTH_X - 40, ROAD_Y - 184, 80, 184, Color("#3a4e5c"))
	_rect(TT_BOOTH_X - 54, ROAD_Y - 204, 108, 18, Color("#202630"))
	_rect(TT_BOOTH_X - 48, ROAD_Y - 200, 96, 10, Color("#f7c248"))
	_label("TT", TT_BOOTH_X - 38, ROAD_Y - 178, 76, 22, Color("#f7c248"))
	tt_lamp = ColorRect.new()
	tt_lamp.position = Vector2(TT_BOOTH_X - 16, ROAD_Y - 236)
	tt_lamp.size = Vector2(32, 26)
	tt_lamp.color = Color("#48c294")
	add_child(tt_lamp)
	tt_label = _label("CLEAR", TT_ZONE_LEFT + 130, ROAD_Y - 252, 180, 22, Color("#48c294"))
	tt_label.add_theme_color_override("font_outline_color", Color("#171d30"))
	tt_label.add_theme_constant_override("outline_size", 7)

func _update_beat_3(delta: float) -> void:
	tt_label.visible = retry_clues.has("tt") or retry_clues.has("tt_gap")
	tt_clock = fmod(tt_clock + delta, TT_CYCLE)
	if tt_clock < 2.4:
		tt_state = 0
		tt_lamp.color = Color("#48c294")
		tt_cone.color = Color(0.28, 0.76, 0.58, 0.14)
		tt_label.text = "CLEAR"
		tt_label.add_theme_color_override("font_color", Color("#48c294"))
	elif tt_clock < 2.95:
		tt_state = 1
		tt_lamp.color = Color("#f7c248")
		tt_cone.color = Color(0.97, 0.76, 0.28, 0.20)
		tt_label.text = "HOLD..."
		tt_label.add_theme_color_override("font_color", Color("#f7c248"))
	else:
		tt_state = 2
		tt_lamp.color = Color("#ee5544")
		tt_cone.color = Color(0.93, 0.33, 0.27, 0.26)
		tt_label.text = "TICKET!!"
		tt_label.add_theme_color_override("font_color", Color("#ee5544"))

	if tt_state == 2 and player.position.x >= TT_ZONE_LEFT and player.position.x <= TT_ZONE_RIGHT:
		if absf(player.velocity.x) > 18.0 or not player.is_on_floor():
			GameFX.play(self, "tt_whistle", -3.0)
			_miss("tt",Vector2(1910,ROAD_WALK_Y),"Caught red-handed!")

# Beat 4: U-Turn zone on the station deck
func _build_beat_4() -> void:
	for px in [UTURN_ON_X - 46, UTURN_OFF_X - 10]:
		_rect(px, DECK_Y - 210, 12, 210, Color("#202630"))
	_rect(UTURN_ON_X - 54, DECK_Y - 224, UTURN_OFF_X - UTURN_ON_X + 64, 16, Color("#202630"))
	_rect(UTURN_ON_X - 44, DECK_Y - 218, UTURN_OFF_X - UTURN_ON_X + 44, 6, Color("#8b6bc9"))
	uturn_banner_label = _label("FLYOVER", UTURN_ON_X + 35, DECK_Y - 258, 330, 22, Color("#ffdf95"))
	_rect(UTURN_ON_X - 40, DECK_Y + 18, UTURN_GAP_LEFT - (UTURN_ON_X - 40), 12, Color("#62528f"))
	_rect(UTURN_GAP_RIGHT, DECK_Y + 18, UTURN_OFF_X - UTURN_GAP_RIGHT, 12, Color("#62528f"))
	uturn_exit_lamp = ColorRect.new()
	uturn_exit_lamp.position = Vector2(UTURN_OFF_X - 16, DECK_Y - 242)
	uturn_exit_lamp.size = Vector2(24, 18)
	uturn_exit_lamp.color = Color("#8b6bc9")
	add_child(uturn_exit_lamp)

func _update_beat_4() -> void:
	if uturn_state == 0 and player.position.x >= UTURN_ON_X - (55 if retry_clues.has("uturn") else 0) and player.position.y <= DECK_Y + 20:
		uturn_state = 1
		player.invert_horizontal = true
		uturn_banner_label.text = "← IS RIGHT!"
		uturn_banner_label.add_theme_color_override("font_color", Color("#fff1ae"))
		uturn_flash.color = Color(0.55, 0.35, 0.85, 0.28)
		GameFX.play(self, "zap", -3.5)
	elif uturn_state == 1 and player.position.x >= UTURN_OFF_X:
		uturn_state = 2
		player.invert_horizontal = false
		uturn_banner_label.text = "NORMAL"
		uturn_banner_label.add_theme_color_override("font_color", Color("#48c294"))
		uturn_exit_lamp.color = Color("#48c294")

# Beat 5: Collapsing WELCOME carpet + grand Central Station gate
func _build_beat_5() -> void:
	# Collapsing welcome carpet
	add_child(RoadSurface.make_pothole("flyover", CARPET_LEFT, DECK_Y, CARPET_RIGHT - CARPET_LEFT, DECK_DEPTH))
	add_child(carpet_cover)
	carpet_col = _deck_at(CARPET_LEFT, CARPET_RIGHT - CARPET_LEFT, DECK_Y, DECK_DEPTH, carpet_cover, "flyover")
	_rect(CARPET_LEFT, DECK_Y - 2, CARPET_RIGHT - CARPET_LEFT, 12, Color("#b83b3b"), carpet_cover)
	carpet_label = _label("WELCOME!", CARPET_LEFT + 6, DECK_Y + 26, CARPET_RIGHT - CARPET_LEFT - 12, 16, Color("#fff1ae"))
	carpet_label.reparent(carpet_cover, false)
	carpet_label.add_theme_color_override("font_outline_color", Color("#5e2439"))
	carpet_label.add_theme_constant_override("outline_size", 5)
	carpet_crack = Line2D.new()
	carpet_crack.points = PackedVector2Array([
		Vector2(CARPET_LEFT + 18, DECK_Y + 2), Vector2(CARPET_LEFT + 38, DECK_Y + 22),
		Vector2(CARPET_LEFT + 28, DECK_Y + 46),
	])
	carpet_crack.width = 4
	carpet_crack.default_color = Color("#7a303b")
	carpet_cover.add_child(carpet_crack)
	carpet_crack.hide()

	# Grand Central Station facade
	var sx := STATION_GATE_X
	var facade := preload("res://scripts/station_front.gd").new()
	facade.position = Vector2(sx, DECK_Y)
	add_child(facade)
	_label("CENTRAL STATION", sx - 134, DECK_Y - 261, 268, 22, Color("#202630"))
	clock_hand_min = ColorRect.new()
	clock_hand_min.position = Vector2(sx, DECK_Y - 314)
	clock_hand_min.pivot_offset = Vector2(0, 2)
	clock_hand_min.size = Vector2(20, 4)
	clock_hand_min.color = Color("#b83b3b")
	add_child(clock_hand_min)
	gate_shutter = ColorRect.new()
	gate_shutter.position = Vector2(sx - 48, DECK_Y - 140)
	gate_shutter.size = Vector2(96, 140)
	gate_shutter.color = Color("#435763")
	add_child(gate_shutter)
	for y in range(4, 140, 16):
		_rect(0, y, 96, 4, Color("#1d3042"), gate_shutter)
		_rect(0, y + 4, 96, 2, Color("#84969a"), gate_shutter)
	gate_shutter.hide()
	gate_label = _label("STATION GATE", sx - 88, DECK_Y - 190, 176, 21, Color("#fff1ae"))
	gate_label.add_theme_color_override("font_outline_color", Color("#192337"))
	gate_label.add_theme_constant_override("outline_size", 5)
	GameFX.add_anchored_bunting(self, sx - 200, sx - 88, DECK_Y - 213, DECK_Y, false, false)
	GameFX.add_anchored_bunting(self, sx + 88, sx + 200, DECK_Y - 213, DECK_Y, false, false)
	# Didi's red paper ticket is separate from the optional gold punch.
	story_ticket.z_index = 5
	add_child(story_ticket)
	_rect(-42,-23,84,46,Color("#222037"),story_ticket)
	_rect(-38,-19,76,38,Color("#fff4cc"),story_ticket)
	_rect(-38,-19,76,10,Color("#df4146"),story_ticket)
	_rect(-38,12,76,7,Color("#df4146"),story_ticket)
	for y in range(-18,18,8):
		_rect(16,y,3,4,Color("#222037"),story_ticket)
	for x in [22,27,32]:
		_rect(x,-5,3,12,Color("#222037"),story_ticket)
	var name_tag := _label("DIDI", -36,-11,50,16,Color("#242536"))
	name_tag.reparent(story_ticket,false)
	story_ticket.hide()

func _chase_ticket(delta: float) -> void:
	gate_timer += delta
	var t := minf(1.0, gate_timer / 1.65)
	var lift := 142.0 * sin(t*PI)
	story_ticket.position = Vector2(lerpf(STATION_GATE_X,TICKET_X,smoothstep(0,1,t)),
		DECK_Y - 112 - lift + 8 * sin(gate_timer*5))
	story_ticket.rotation = -.18 + .32 * sin(gate_timer*7)
	# A quick backward jump can intercept the paper. Otherwise it hovers in reach.
	var distance := player.position - story_ticket.position
	if t < .33 or absf(distance.x) > 54 or distance.y < -16 or distance.y > 90:
		return
	gate_state = GateState.OPEN
	story_ticket.hide()
	gate_shutter.hide()
	gate_label.text = "TICKET OK ✓"
	gate_label.add_theme_color_override("font_color", Color("#48c294"))
	_show_helper("Got it!  →")
	GameFX.play(self, "station_chime", -2.5)

func _update_beat_5(delta: float) -> void:
	if carpet_cover.visible:
		if carpet_timer < 0.0:
			if player.is_on_floor() and absf(player.position.y - DECK_Y) < 4.0 and player.position.x >= CARPET_LEFT and player.position.x <= CARPET_RIGHT:
				carpet_timer = .26 if carpet_failed else .10
				carpet_crack.show()
				carpet_label.text = "ALMOST!"
		else:
			carpet_timer -= delta
			if carpet_timer <= 0.0:
				carpet_cover.hide()
				carpet_col.set_deferred("disabled", true)
				_play_pothole_sfx()

	match gate_state:
		GateState.CLOSED_FAKE:
			if player.position.x >= STATION_GATE_X - 135 and player.position.y <= DECK_Y + 12:
				gate_state = GateState.SHUTTERING
				gate_timer = 1.05
				gate_shutter.show()
				player.level_width = STATION_GATE_X + 36
				gate_label.text = "WAIT!"
				gate_label.add_theme_color_override("font_color", Color("#ee5544"))
				GameFX.play(self, "shutter_clank", -3.0)
		GateState.SHUTTERING:
			gate_timer -= delta
			if gate_timer <= 0.0:
				gate_state = GateState.CHASE
				gate_timer = 0
				gate_label.text = "← TICKET?"
				story_ticket.show()
				_chase_ticket(0)
				GameFX.play(self,"boing",-3)
				_show_helper("Ticket ud gaya!  ←")
		GateState.CHASE:
			_chase_ticket(delta)
		GateState.OPEN:
			if player.is_on_floor() and absf(player.position.x - STATION_GATE_X) <= 44.0 and absf(player.position.y - DECK_Y) < 8.0:
				player.begin_door_entry(Vector2(STATION_GATE_X, DECK_Y - 28))

func _on_player_jump() -> void:
	if beam_state == BeamState.IDLE and player.position.x >= FAKE_PIT_LEFT - 110 and player.position.x <= FAKE_PIT_RIGHT + 20 and player.position.y >= ROAD_WALK_Y - 20:
		beam_state = BeamState.SLAMMING
		jump_sign_label.text = "OOPS!"

func _physics_process(delta: float) -> void:
	if clock_hand_min != null and not pause_open:
		clock_hand_min.rotation += delta * 0.45
	if uturn_flash.color.a > 0.0:
		uturn_flash.color.a = maxf(0.0, uturn_flash.color.a - 0.9 * delta)
	if pause_open:
		return
	_follow_camera(player.position.x + 150)
	if player.finished and story_time <= 0 and player.wants_jump():
		_open_browser(Chapters.chapter(street_number) + 1)
	if player.dying or player.entering or player.finished:
		return
	if _tick_extras(delta):
		return

	if checkpoint_level < 1 and player.position.x >= CHECKPOINT_1.x and player.is_on_floor():
		checkpoint_level = 1
		player.spawn = CHECKPOINT_1
	elif checkpoint_level < 2 and player.position.x >= CHECKPOINT_2.x and player.is_on_floor():
		checkpoint_level = 2
		player.spawn = CHECKPOINT_2
	elif checkpoint_level < 3 and player.position.x >= CHECKPOINT_3.x and player.is_on_floor():
		checkpoint_level = 3
		player.spawn = CHECKPOINT_3
	elif checkpoint_level < 4 and player.position.x >= CHECKPOINT_4.x and player.is_on_floor() and player.position.y <= DECK_Y + 6:
		checkpoint_level = 4
		player.spawn = CHECKPOINT_4

	if checkpoint_level == 4 and player.position.x >= 3985 and player.is_on_floor():
		checkpoint_level = 5
		player.spawn = Vector2(3985, DECK_Y)
	_update_beat_1(delta)
	_update_beat_2(delta)
	_update_beat_3(delta)
	_update_beat_4()
	_update_beat_5(delta)

func _on_fall() -> void:
	# Falling players still travel horizontally before the death signal fires.
	var x := player.position.x
	if x < SPILL_LEFT + 150:
		real_pit_failed = true
		_miss("real_pit",Vector2(775,ROAD_WALK_Y),"Fake one was safer!","fall",true)
	elif x < RAMP_LEFT:
		_miss("tt_gap",Vector2(2100,ROAD_WALK_Y),"Whistle check failed!","fall",true)
	elif x < CARPET_LEFT - 80:
		_miss("uturn",Vector2(3090,DECK_Y),"Left? Right? Good luck!","fall",true)
	else:
		carpet_failed = true
		_miss("carpet",Vector2(3680,DECK_Y),"Not so welcome!","fall",true)

func _retry() -> void:
	_begin_retry()

	beam_state = BeamState.IDLE
	beam.position.y = BEAM_REST_Y
	jump_sign_label.text = "WALK →" if beam_seen else "PWD"
	real_pit_timer = -1.0
	real_pit_cover.show()
	real_pit_col.set_deferred("disabled", false)
	real_pit_crack.visible = real_pit_failed

	signal_started = false
	signal_clock = .75 if retry_clues.has("traffic") else 0.0
	signal_green = true
	signal_auto_active = false
	signal_auto_warn = 0.0
	signal_auto_callout.text = ""
	signal_auto.hide()

	tt_clock = 1.15 if retry_clues.has("tt") or retry_clues.has("tt_gap") else 0.0
	tt_state = 0

	uturn_state = 2 if player.spawn.x > UTURN_OFF_X else 0
	uturn_banner_label.text = "FLYOVER"
	uturn_banner_label.add_theme_color_override("font_color", Color("#ffdf95"))
	uturn_exit_lamp.color = Color("#8b6bc9")

	carpet_timer = -1.0
	carpet_cover.show()
	carpet_col.set_deferred("disabled", false)
	carpet_label.text = "WELCOME!"
	carpet_crack.visible = carpet_failed

	gate_state = GateState.CLOSED_FAKE
	story_ticket.hide()
	gate_timer = 0.0
	player.level_width = LEVEL_WIDTH
	gate_shutter.hide()
	gate_label.text = "STATION GATE"
	gate_label.add_theme_color_override("font_color", Color("#fff1ae"))

	player.respawn()

func _finish() -> void:
	_record_clear()
	GameFX.confetti($TouchControls, 60)
	message.show()
	message.text = "Swipe up or press Space for Chapter 2   •   Last Local"
	var total := Chapters.count(records, "tickets", Chapters.chapter(street_number))
	var title := "CHAPTER 1 CLEARED!" if Chapters.count(records, "best", Chapters.chapter(street_number)) == Chapters.CHAPTER_SIZE else "TICKET DELIVERED!"
	_show_story(title, "Didi made her train!\n%d / 10 bonus tickets punched" % total)
