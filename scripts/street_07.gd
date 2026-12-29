extends "res://scripts/main.gd"

const ROAD_Y := 560.0
const ROAD_WALK_Y := ROAD_Y + 58.0
const FLYOVER_Y := 440.0
const ROAD_DEPTH := 200.0
const DECK_DEPTH := 104.0
const LEVEL_WIDTH := 4200.0
const START_POS := Vector2(180, ROAD_WALK_Y)

# Beat 1: Painted fake pothole + low-clearance slam beam
const FAKE_PIT_LEFT := 580.0
const FAKE_PIT_RIGHT := 750.0
const BEAM_REST_Y := ROAD_WALK_Y - 240.0
const BEAM_SLAM_Y := ROAD_WALK_Y - 128.0

# Beat 2: Lying traffic signal (GREEN sends an auto, RED is safe)
const ZEBRA_LEFT := 1180.0
const ZEBRA_RIGHT := 1480.0
const SIGNAL_CYCLE := 5.2
const SIGNAL_GREEN_END := 2.4
const SIGNAL_AUTO_START := 1780.0
const SIGNAL_AUTO_END := 880.0

# Beat 3: Ramp + sliding flyover slab
const RAMP_LEFT := 1720.0
const RAMP_RIGHT := 2040.0
const SLAB_PARKED_X := 2350.0
const SLAB_SLID_X := 2475.0
const SLAB_WIDTH := 200.0
const MAIN_FLYOVER_X := 2675.0

# Beat 4: U-turn zone (left/right swapped across a gap)
const UTURN_ON_X := 2860.0
const UTURN_OFF_X := 3345.0
const UTURN_GAP_LEFT := 3120.0
const UTURN_GAP_RIGHT := 3240.0

# Beat 5: Runaway exit gate + disappearing hatch behind it
const EXIT_START_X := 3620.0
const EXIT_END_X := 4010.0
const HATCH_RIGHT := 3755.0

const CHECKPOINT_1 := Vector2(1610, ROAD_WALK_Y)
const CHECKPOINT_2 := Vector2(2710, FLYOVER_Y)
const CHECKPOINT_3 := Vector2(3370, FLYOVER_Y)

enum BeamState { IDLE, SLAMMING, DOWN }
enum ExitState { WAITING, FLEEING, SETTLED }

var checkpoint_level := 0

# Beat 1 nodes
var jump_sign_label: Label
var beam := Area2D.new()
var beam_state := BeamState.IDLE
var beam_failed := false

# Beat 2 nodes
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
var signal_auto_failed := false

# Beat 3 nodes
var slab_body := AnimatableBody2D.new()
var slab_state := 0 # 0=parked, 1=sliding_out, 2=holding_out, 3=sliding_back, 4=cooldown
var slab_timer := 0.0
var slab_arrow_label: Label
var slab_failed := false

# Beat 4 nodes
var uturn_state := 0 # 0=before, 1=inverted, 2=restored
var uturn_banner_label: Label
var uturn_exit_lamp: ColorRect
var uturn_flash := ColorRect.new()
var uturn_failed := false

# Beat 5 nodes
var exit_gate := Node2D.new()
var exit_label: Label
var exit_wheels: Array[ColorRect] = []
var exit_state := ExitState.WAITING
var hatch_cover := Node2D.new()
var hatch_collision: CollisionShape2D
var hatch_crack: Line2D
var hatch_failed := false

func _ready() -> void:
	sky_sprite = GameFX.add_sky_backdrop(self, Color.WHITE, 7)

	# Road geometry
	_deck_at(0, RAMP_LEFT, ROAD_Y, ROAD_DEPTH, null, "asphalt", ROAD_WALK_Y - ROAD_Y)
	_build_ramp()
	_deck_at(RAMP_RIGHT, 140.0, FLYOVER_Y, DECK_DEPTH, null, "flyover")
	_deck_at(MAIN_FLYOVER_X, UTURN_GAP_LEFT - MAIN_FLYOVER_X, FLYOVER_Y, DECK_DEPTH, null, "flyover")
	_deck_at(UTURN_GAP_RIGHT, EXIT_START_X - UTURN_GAP_RIGHT, FLYOVER_Y, DECK_DEPTH, null, "flyover")
	_deck_at(HATCH_RIGHT, LEVEL_WIDTH - HATCH_RIGHT, FLYOVER_Y, DECK_DEPTH, null, "flyover")

	# Flyover support pillars
	for px in [1980, 2110, 2720, 3040, 3300, 3550, 3840, 4110]:
		_rect(px, FLYOVER_Y + DECK_DEPTH, 36, 360, Color("#4a535e"))
		_rect(px + 6, FLYOVER_Y + DECK_DEPTH, 8, 360, Color("#606b77"))

	# Street props & landmarks
	_build_start_sign()
	_build_beat_1_fake_pit()
	_build_beat_2_traffic_signal()
	_build_beat_3_sliding_slab()
	_build_beat_4_uturn_zone()
	_build_beat_5_runaway_exit()


	uturn_banner_label.add_theme_color_override("font_outline_color", Color("#202630"))
	uturn_banner_label.add_theme_constant_override("outline_size", 5)
	uturn_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	uturn_flash.color = Color(0.55, 0.35, 0.85, 0.0)
	uturn_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$TouchControls.add_child(uturn_flash)

	player.position = START_POS
	player.spawn = START_POS
	player.level_width = LEVEL_WIDTH
	player.exit_x = 99999.0 # Handled manually by Beat 5 runaway exit
	player.fall_y = 740.0
	player.z_index = 3
	player.replay_on_jump = true
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	player.jumped.connect(_on_player_jump)
	add_child(player)

	camera.position = Vector2(850, 280)
	camera.zoom = Vector2.ONE * 0.75
	add_child(camera)

	_start_street(7)

func _deck_at(x: float, width: float, y: float, depth: float, parent: Node2D = null, style := "flyover", walk_offset := 0.0) -> CollisionShape2D:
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
		Vector2(RAMP_RIGHT, FLYOVER_Y),
		Vector2(RAMP_RIGHT, FLYOVER_Y + DECK_DEPTH),
		Vector2(RAMP_LEFT, ROAD_Y + ROAD_DEPTH),
	])
	body.add_child(poly)
	add_child(body)

	var fill := Polygon2D.new()
	fill.polygon = poly.polygon
	fill.color = Color("#7e868e")
	add_child(fill)

	var edge := Line2D.new()
	edge.points = PackedVector2Array([Vector2(RAMP_LEFT, ROAD_WALK_Y + 6), Vector2(RAMP_RIGHT, FLYOVER_Y + 6)])
	edge.width = 12.0
	edge.default_color = Color("#ced3d6")
	add_child(edge)

	var railing := Line2D.new()
	railing.points = PackedVector2Array([Vector2(RAMP_LEFT, ROAD_WALK_Y - 40), Vector2(RAMP_RIGHT, FLYOVER_Y - 40)])
	railing.width = 6.0
	railing.default_color = Color("#252b36")
	add_child(railing)
	for i in range(5):
		var t := float(i) / 4.0
		var x := lerpf(RAMP_LEFT, RAMP_RIGHT, t)
		var y := lerpf(ROAD_WALK_Y, FLYOVER_Y, t)
		_rect(x - 3, y - 40, 6, 40, Color("#252b36"))
	GameFX.prop(self, "res://assets/environments/street/props/traffic_cone.png", RAMP_LEFT - 24, ROAD_WALK_Y + 4.0, 0.9, 2)

func _build_start_sign() -> void:
	_rect(52, ROAD_Y - 178, 12, 178, Color("#202630"))
	_rect(182, ROAD_Y - 178, 12, 178, Color("#202630"))
	_rect(36, ROAD_Y - 210, 174, 54, Color("#202630"))
	_rect(42, ROAD_Y - 204, 162, 42, Color("#2f7e6c"))
	_label("FLYOVER", 42, ROAD_Y - 198, 162, 22, Color.WHITE)

# ---------------------------------------------------------------------------
# Beat 1: Painted pothole + low-clearance slam beam
# ---------------------------------------------------------------------------
func _build_beat_1_fake_pit() -> void:
	# Purely painted dark patch directly on the asphalt lane
	_rect(FAKE_PIT_LEFT, ROAD_Y + 24, FAKE_PIT_RIGHT - FAKE_PIT_LEFT, 42, Color("#191923"))
	_rect(FAKE_PIT_LEFT + 10, ROAD_Y + 30, FAKE_PIT_RIGHT - FAKE_PIT_LEFT - 20, 12, Color("#262230"))

	# The roadside sign gives advice only after a beam hit
	_rect(490, ROAD_Y - 118, 10, 118, Color("#202630"))
	_rect(438, ROAD_Y - 156, 116, 46, Color("#202630"))
	_rect(443, ROAD_Y - 151, 106, 36, Color("#f7c248"))
	jump_sign_label = _label("PWD", 443, ROAD_Y - 146, 106, 20, Color("#202630"))

	# Overhead gantry columns supporting the drop beam
	for gx in [FAKE_PIT_LEFT - 32, FAKE_PIT_RIGHT + 18]:
		_rect(gx, BEAM_REST_Y - 40, 14, ROAD_Y - (BEAM_REST_Y - 40), Color("#252b36"))
		_rect(gx + 3, BEAM_REST_Y - 36, 4, ROAD_Y - (BEAM_REST_Y - 40) - 8, Color("#61707c"))

	beam.collision_layer = 0
	beam.z_index = 2
	beam.position = Vector2((FAKE_PIT_LEFT + FAKE_PIT_RIGHT) / 2.0, BEAM_REST_Y)
	beam.body_entered.connect(_on_beam_contact)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(218, 34)
	shape.shape = bounds
	shape.position.y = -17
	beam.add_child(shape)
	_rect(-112, -38, 224, 38, Color("#202630"), beam)
	for i in range(7):
		_rect(-108 + i * 31, -33, 18, 28, Color("#f7c248") if i % 2 == 0 else Color("#ee7350"), beam)
	_rect(-34,-31,68,23,Color("#202630"),beam)
	for x in [-25,0,25]:
		_rect(x-4,-23,8,8,Color("#819498"),beam)
	add_child(beam)

func _update_beam(delta: float) -> void:
	# On a rematch the beam falls on approach, leaving room to walk beneath.
	if beam_failed and beam_state == BeamState.IDLE and FAKE_PIT_LEFT - 185 <= player.position.x and player.position.x < FAKE_PIT_RIGHT:
		beam_state = BeamState.SLAMMING
	if beam_state == BeamState.SLAMMING:
		beam.position.y = move_toward(beam.position.y, BEAM_SLAM_Y, 1300.0 * delta)
		if is_equal_approx(beam.position.y, BEAM_SLAM_Y):
			beam_state = BeamState.DOWN
			GameFX.play(self, "slap_thud", -2.0)
			GameFX.shake(camera, 8.0, 0.2)
			GameFX.burst_dust(self, Vector2(beam.position.x, BEAM_SLAM_Y), Color("#e6dccb"), 8, 4)

func _on_beam_contact(body: Node2D) -> void:
	if body == player and beam_state != BeamState.IDLE and not player.dying and not player.entering and not player.finished:
		beam_failed = true
		_miss("beam",Vector2(505,ROAD_WALK_Y),"Nice jump! Bonk!")

# ---------------------------------------------------------------------------
# Beat 2: Lying traffic signal (GREEN = speeding auto, RED = safe)
# ---------------------------------------------------------------------------
func _build_beat_2_traffic_signal() -> void:
	# Zebra crossing stripes painted squarely across the asphalt lane
	for zx in range(int(ZEBRA_LEFT), int(ZEBRA_RIGHT), 38):
		_rect(zx, ROAD_Y + 20, 22, 50, Color("#e9ecef"))

	# Signal pole & housing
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

	# Speeding auto (triggers if crossing on GREEN)
	signal_auto.collision_layer = 0
	signal_auto.z_index = 2
	signal_auto.position = Vector2(SIGNAL_AUTO_START, ROAD_WALK_Y)
	signal_auto.body_entered.connect(_on_signal_auto_contact)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(118, 76)
	shape.shape = bounds
	shape.position.y = -38
	signal_auto.add_child(shape)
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

func _update_signal(delta: float) -> void:
	if not signal_started:
		if player.position.x >= ZEBRA_LEFT - 420:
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
		signal_auto_failed = true
		_miss("traffic",Vector2(ZEBRA_LEFT-105,ROAD_WALK_Y),"Plot twist signal!")

# ---------------------------------------------------------------------------
# Beat 3: Sliding flyover slab (trolls first jump, then slides back)
# ---------------------------------------------------------------------------
func _build_beat_3_sliding_slab() -> void:
	slab_body.position = Vector2(SLAB_PARKED_X, FLYOVER_Y)
	slab_body.sync_to_physics = true
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(SLAB_WIDTH, DECK_DEPTH)
	shape.shape = bounds
	shape.position = Vector2(SLAB_WIDTH / 2.0, DECK_DEPTH / 2.0)
	slab_body.add_child(shape)
	var slab_surface := RoadSurface.new()
	slab_surface.style = "flyover"
	slab_surface.world_x = SLAB_PARKED_X
	slab_surface.width = SLAB_WIDTH
	slab_surface.depth = DECK_DEPTH
	slab_body.add_child(slab_surface)
	# Small rollers underneath so the sliding reads physically
	for wx in [28, SLAB_WIDTH - 48]:
		_rect(wx, DECK_DEPTH, 20, 12, Color("#202630"), slab_body)
		_rect(wx + 4, DECK_DEPTH + 2, 12, 8, Color("#f7c248"), slab_body)
	slab_arrow_label = _label("", 20, 26, SLAB_WIDTH - 40, 20, Color("#fff1ae"))
	slab_arrow_label.reparent(slab_body, false)
	add_child(slab_body)

func _update_slab(delta: float) -> void:
	match slab_state:
		1:
			slab_body.position.x = move_toward(slab_body.position.x, SLAB_SLID_X, 650.0 * delta)
			slab_arrow_label.text = "NOPE"
			if is_equal_approx(slab_body.position.x, SLAB_SLID_X):
				slab_state = 2
				slab_timer = 1.0
		2:
			slab_timer -= delta
			if slab_timer <= 0.0:
				slab_state = 3
				GameFX.nearby(player, slab_body.position.x, "shunt", -6)
		3:
			slab_body.position.x = move_toward(slab_body.position.x, SLAB_PARKED_X, 260.0 * delta)
			slab_arrow_label.text = "OK"
			if is_equal_approx(slab_body.position.x, SLAB_PARKED_X):
				slab_state = 4
				slab_timer = 3.5
		4:
			slab_timer -= delta
			slab_arrow_label.text = "OK"
			if slab_timer <= 0.0:
				slab_state = 0
				slab_arrow_label.text = ""

# ---------------------------------------------------------------------------
# Beat 4: U-Turn Zone (reversed horizontal controls across a gap)
# ---------------------------------------------------------------------------
func _build_beat_4_uturn_zone() -> void:
	# Overhead gantry
	for px in [UTURN_ON_X - 46, UTURN_OFF_X - 10]:
		_rect(px, FLYOVER_Y - 210, 12, 210, Color("#202630"))
	_rect(UTURN_ON_X - 54, FLYOVER_Y - 224, UTURN_OFF_X - UTURN_ON_X + 64, 16, Color("#202630"))
	_rect(UTURN_ON_X - 44, FLYOVER_Y - 218, UTURN_OFF_X - UTURN_ON_X + 44, 6, Color("#8b6bc9"))
	uturn_banner_label = _label("FLYOVER", UTURN_ON_X + 55, FLYOVER_Y - 258, 330, 22, Color("#ffdf95"))

	# Subtle tinted pavement markings showing the exact zone
	_rect(UTURN_ON_X - 40, FLYOVER_Y + 18, UTURN_GAP_LEFT - (UTURN_ON_X - 40), 12, Color("#62528f"))
	_rect(UTURN_GAP_RIGHT, FLYOVER_Y + 18, UTURN_OFF_X - UTURN_GAP_RIGHT, 12, Color("#62528f"))

	# Green exit lamp at end of U-turn zone
	uturn_exit_lamp = ColorRect.new()
	uturn_exit_lamp.position = Vector2(UTURN_OFF_X - 16, FLYOVER_Y - 242)
	uturn_exit_lamp.size = Vector2(24, 18)
	uturn_exit_lamp.color = Color("#8b6bc9")
	add_child(uturn_exit_lamp)

func _update_uturn() -> void:
	if uturn_state == 0 and player.position.x >= UTURN_ON_X - (55 if retry_clues.has("uturn") else 0) and player.position.y <= FLYOVER_Y + 20:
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

# ---------------------------------------------------------------------------
# Beat 5: Runaway exit gate + drop hatch underneath its starting spot
# ---------------------------------------------------------------------------
func _build_beat_5_runaway_exit() -> void:
	# Drop hatch right where the exit starts
	add_child(RoadSurface.make_pothole("flyover", EXIT_START_X, FLYOVER_Y, HATCH_RIGHT - EXIT_START_X, DECK_DEPTH))
	add_child(hatch_cover)
	hatch_collision = _deck_at(EXIT_START_X, HATCH_RIGHT - EXIT_START_X, FLYOVER_Y, DECK_DEPTH, hatch_cover, "flyover")
	hatch_crack = Line2D.new()
	hatch_crack.points = PackedVector2Array([
		Vector2(EXIT_START_X + 12, FLYOVER_Y + 2),
		Vector2(EXIT_START_X + 34, FLYOVER_Y + 18),
		Vector2(EXIT_START_X + 26, FLYOVER_Y + 34),
		Vector2(EXIT_START_X + 54, FLYOVER_Y + 52),
	])
	hatch_crack.width = 4
	hatch_crack.default_color = Color("#7a303b")
	hatch_cover.add_child(hatch_crack)
	hatch_crack.hide()

	# Wheeled exit gate
	exit_gate.position = Vector2(EXIT_START_X + 68, FLYOVER_Y)
	var door := GameFX.prop(self, "res://assets/environments/street/props/exit_door.png", 0, 2.0, 0.88)
	door.reparent(exit_gate, false)
	for wx in [-46, 26]:
		var wheel := ColorRect.new()
		wheel.position = Vector2(wx, -10)
		wheel.size = Vector2(20, 12)
		wheel.color = Color("#202630")
		exit_gate.add_child(wheel)
		exit_wheels.append(wheel)
	exit_label = _label("EXIT", -52, -156, 104, 19, Color("#19242c"))
	exit_label.reparent(exit_gate, false)
	add_child(exit_gate)

func _update_runaway_exit(delta: float) -> void:
	match exit_state:
		ExitState.WAITING:
			if player.position.x >= EXIT_START_X - (78 if hatch_failed else 130) and player.position.y <= FLYOVER_Y + 12:
				exit_state = ExitState.FLEEING
				exit_label.text = "NOPE!"
				for wheel in exit_wheels:
					wheel.color = Color("#f7c248")
				hatch_cover.hide()
				hatch_collision.set_deferred("disabled", true)
				_play_pothole_sfx()
				GameFX.play(self, "boing", -4.0)
		ExitState.FLEEING:
			exit_gate.position.x = move_toward(exit_gate.position.x, EXIT_END_X + 68, 560.0 * delta)
			if is_equal_approx(exit_gate.position.x, EXIT_END_X + 68):
				exit_state = ExitState.SETTLED
				exit_label.text = "OK FINE."
				for wheel in exit_wheels:
					wheel.color = Color("#202630")
		ExitState.SETTLED:
			if player.is_on_floor() and absf(player.position.x - exit_gate.position.x) <= 44.0 and absf(player.position.y - FLYOVER_Y) < 6.0:
				player.begin_door_entry(Vector2(exit_gate.position.x, FLYOVER_Y - 28))

# ---------------------------------------------------------------------------
# Signals & main loop
# ---------------------------------------------------------------------------
func _on_player_jump() -> void:
	if beam_state == BeamState.IDLE and player.position.x >= FAKE_PIT_LEFT - 110 and player.position.x <= FAKE_PIT_RIGHT + 20 and player.position.y >= ROAD_WALK_Y - 20:
		beam_state = BeamState.SLAMMING
		jump_sign_label.text = "OOPS!"
	elif not slab_failed and slab_state == 0 and player.position.x >= RAMP_RIGHT - 40 and player.position.x <= RAMP_RIGHT + 145 and player.position.y <= FLYOVER_Y + 12:
		slab_state = 1
		GameFX.play(self, "shunt", -6, 1.42)
		GameFX.play(self, "boing", -5.0, 0.85)
		GameFX.shake(camera, 4.5, 0.12)

func _physics_process(delta: float) -> void:
	if uturn_flash.color.a > 0.0:
		uturn_flash.color.a = maxf(0.0, uturn_flash.color.a - 0.9 * delta)
	if pause_open:
		return
	_follow_camera(player.position.x + 150)
	if player.dying or player.entering or player.finished:
		return
	if _tick_extras(delta):
		return

	# Checkpoints
	if checkpoint_level < 1 and player.position.x >= CHECKPOINT_1.x and player.is_on_floor():
		checkpoint_level = 1
		player.spawn = CHECKPOINT_1
	elif checkpoint_level < 2 and player.position.x >= CHECKPOINT_2.x and player.is_on_floor() and player.position.y <= FLYOVER_Y + 6:
		checkpoint_level = 2
		player.spawn = CHECKPOINT_2
	elif checkpoint_level < 3 and player.position.x >= CHECKPOINT_3.x and player.is_on_floor() and player.position.y <= FLYOVER_Y + 6:
		checkpoint_level = 3
		player.spawn = CHECKPOINT_3

	_update_beam(delta)
	_update_signal(delta)
	_update_slab(delta)
	_update_uturn()
	_update_runaway_exit(delta)

func _on_fall() -> void:
	if player.position.x >= EXIT_START_X - 30:
		hatch_failed = true
		_miss("hatch",Vector2(3550,FLYOVER_Y),"Door ran away!","fall",true)
	elif uturn_state == 1 or player.position.x >= UTURN_GAP_LEFT - 40:
		uturn_failed = true
		_miss("uturn",Vector2(3040,FLYOVER_Y),"Brain.exe swapped!","fall",true)
	else:
		slab_failed = true
		_miss("slab",Vector2(2130,FLYOVER_Y),"Floor said bye!","fall",true)

func _retry() -> void:
	_begin_retry()

	# Reset Beat 1
	beam_state = BeamState.IDLE
	beam.position.y = BEAM_REST_Y
	jump_sign_label.text = "WALK →" if beam_failed else "PWD"

	# Reset Beat 2
	signal_started = false
	signal_clock = .75 if retry_clues.has("traffic") else 0.0
	signal_green = true
	signal_auto_active = false
	signal_auto_warn = 0.0
	signal_auto_callout.text = ""
	signal_auto.hide()

	# Reset Beat 3
	slab_state = 0
	slab_timer = 0.0
	slab_body.position.x = SLAB_PARKED_X
	slab_arrow_label.text = "OK" if slab_failed else ""

	# Reset Beat 4
	uturn_state = 2 if player.spawn.x > UTURN_OFF_X else 0
	uturn_banner_label.text = "FLYOVER"
	uturn_banner_label.add_theme_color_override("font_color", Color("#ffdf95"))
	uturn_exit_lamp.color = Color("#8b6bc9")

	# Reset Beat 5
	exit_state = ExitState.WAITING
	exit_gate.position.x = EXIT_START_X + 68
	exit_label.text = "EXIT"
	for wheel in exit_wheels:
		wheel.color = Color("#202630")
	hatch_cover.show()
	hatch_collision.set_deferred("disabled", false)
	hatch_crack.visible = hatch_failed

	player.respawn()

func _finish() -> void:
	_record_clear()
	Chapters.play(self, street_number + 1)
