extends "res://scripts/main.gd"

const ROAD_Y := 560.0
const ROAD_WALK_Y := ROAD_Y + 50.0
const ROAD_DEPTH := 200.0
const LEVEL_WIDTH := 4400.0
const START_POS := Vector2(180, ROAD_WALK_Y)

# Beat 1: 3-tile bridge (middle tile collapses on step)
const TILE_A_X := 600.0
const TILE_B_X := 740.0
const TILE_C_X := 880.0
const TILE_W := 140.0

# Beat 2: Railway announcement switch (PF 2 drops, PF 5 is safe)
const TRACK_LEFT := 1320.0
const TRACK_RIGHT := 1800.0
const PF2_X := 1360.0
const PF2_W := 170.0
const PF5_X := 1590.0
const PF5_W := 170.0
const PF5_Y := 518.0

# Beat 3: Two alternating railway boom gates (phatak)
const GATE_1_X := 2300.0
const GATE_2_X := 2600.0
const GATE_CYCLE := 4.0

# Beat 4: Ticket Checker (TT) red-light / green-light spotlight
const TT_ZONE_LEFT := 2920.0
const TT_ZONE_RIGHT := 3320.0
const TT_BOOTH_X := 3390.0
const TT_CYCLE := 4.6

# Beat 5: Floating EXIT door (PF 9 3/4) + pop-up step block
const STEP_X := 3930.0
const STEP_R_X := 4230.0
const STEP_W := 100.0
const STEP_Y := 544.0
const EXIT_PLAT_X := 4060.0
const EXIT_PLAT_W := 140.0
const EXIT_HIGH_Y := 482.0

const CHECKPOINT_1 := Vector2(1110, ROAD_WALK_Y)
const CHECKPOINT_2 := Vector2(1910, ROAD_WALK_Y)
const CHECKPOINT_3 := Vector2(2810, ROAD_WALK_Y)

var checkpoint_level := 0

# Beat 1
var tile_b_cover := Node2D.new()
var tile_b_col: CollisionShape2D
var tile_b_crack: Line2D
var tile_b_timer := -1.0
var tile_b_failed := false

# Beat 2
var pf2_cover := Node2D.new()
var pf2_col: CollisionShape2D
var pf2_label: Label
var pf2_board_label: Label
var pf2_timer := -1.0
var pf2_failed := false

# Beat 3
var gate_clock := 0.0
var gate_arms: Array[Node2D] = []
var gate_hitboxes: Array[Area2D] = []
var gate_lamps: Array[ColorRect] = []
var gate_labels: Array[Label] = []
var gate_was_down: Array[bool] = [false, false]

# Beat 4
var tt_clock := 0.0
var tt_state := 0 # 0=green, 1=amber, 2=red
var tt_lamp: ColorRect
var inspection_strip: ColorRect

# Beat 5
var exit_sprung := false
var exit_gate := Node2D.new()
var exit_label: Label
var exit_plat := Node2D.new()
var exit_plat_col: CollisionShape2D
var step_block := Node2D.new()
var step_col: CollisionShape2D
var step_r_block := Node2D.new()
var step_r_col: CollisionShape2D
var exit_target_y := ROAD_WALK_Y
var exit_step_timer := 0.0
var loose_time := -1.0
var step_label: Label

func _ready() -> void:
	sky_sprite = GameFX.add_sky_backdrop(self, Color.WHITE, 9)
	sky_sprite.modulate = Color("#494462")

	# Solid road segments (200px colonial tiles; player walks centered at ROAD_WALK_Y!)
	_deck_at(0, TILE_A_X, ROAD_Y, ROAD_DEPTH, null, ROAD_WALK_Y - ROAD_Y)
	_deck_at(TILE_A_X, TILE_W, ROAD_Y, ROAD_DEPTH, null, ROAD_WALK_Y - ROAD_Y)
	_deck_at(TILE_C_X, TILE_W, ROAD_Y, ROAD_DEPTH, null, ROAD_WALK_Y - ROAD_Y)
	_deck_at(TILE_C_X + TILE_W, TRACK_LEFT - (TILE_C_X + TILE_W), ROAD_Y, ROAD_DEPTH, null, ROAD_WALK_Y - ROAD_Y)
	_deck_at(TRACK_RIGHT, LEVEL_WIDTH - TRACK_RIGHT, ROAD_Y, ROAD_DEPTH, null, ROAD_WALK_Y - ROAD_Y)

	_build_station_sign()
	_build_beat_1_tile_b()
	_build_beat_2_platforms()
	_build_beat_3_phatak()
	_build_beat_4_tt_checker()
	_build_beat_5_floating_exit()


	player.position = START_POS
	player.spawn = START_POS
	player.level_width = LEVEL_WIDTH
	player.exit_x = 99999.0 # Managed by Beat 5
	player.fall_y = 740.0
	player.z_index = 3
	player.replay_on_jump = true
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	add_child(player)

	camera.position = Vector2(850, 280)
	camera.zoom = Vector2.ONE * 0.75
	add_child(camera)

	_start_street(9)
	$TouchControls.layer = 2
	var light := preload("res://scripts/station_light.gd").new()
	light.name = "StationLight"
	add_child(light)

func _deck_at(x: float, width: float, y: float, depth: float, parent: Node2D = null, walk_offset := 0.0) -> CollisionShape2D:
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
	surface.style = "colonial"
	surface.world_x = x
	surface.width = width
	surface.depth = depth
	parent.add_child(surface)
	return shape

func _build_station_sign() -> void:
	_rect(60, ROAD_Y - 172, 12, 172, Color("#202630"))
	_rect(210, ROAD_Y - 172, 12, 172, Color("#202630"))
	_rect(42, ROAD_Y - 208, 198, 48, Color("#202630"))
	_rect(48, ROAD_Y - 202, 186, 36, Color("#f7c248"))
	_label("STATION", 48, ROAD_Y - 196, 186, 22, Color("#202630"))

# Beat 1: Collapsing middle tile
func _build_beat_1_tile_b() -> void:
	add_child(RoadSurface.make_pothole("colonial", TILE_B_X, ROAD_Y, TILE_W, ROAD_DEPTH))
	add_child(tile_b_cover)
	tile_b_col = _deck_at(TILE_B_X, TILE_W, ROAD_Y, ROAD_DEPTH, tile_b_cover, ROAD_WALK_Y - ROAD_Y)
	tile_b_crack = Line2D.new()
	tile_b_crack.points = PackedVector2Array([
		Vector2(TILE_B_X + 16, ROAD_Y + 2), Vector2(TILE_B_X + 42, ROAD_Y + 22),
		Vector2(TILE_B_X + 28, ROAD_Y + 46),
	])
	tile_b_crack.width = 4
	tile_b_crack.default_color = Color("#7a303b")
	tile_b_cover.add_child(tile_b_crack)
	tile_b_crack.hide()

func _update_tile_b(delta: float) -> void:
	if not tile_b_cover.visible:
		return
	if tile_b_timer < 0.0:
		if player.is_on_floor() and absf(player.position.y - ROAD_WALK_Y) < 4.0 and player.position.x >= TILE_B_X and player.position.x <= TILE_B_X + TILE_W:
			tile_b_timer = .08 if tile_b_failed else .16
			tile_b_crack.show()
	else:
		tile_b_timer -= delta
		if tile_b_timer <= 0.0:
			tile_b_cover.hide()
			tile_b_col.set_deferred("disabled", true)
			_play_pothole_sfx()
			GameFX.shake(camera, 5.5, 0.16)
			GameFX.burst_dust(self, Vector2(TILE_B_X + TILE_W / 2.0, ROAD_WALK_Y), Color("#939ca3"), 8, 4)

# Beat 2: Railway Platform Announcement (PF 2 -> PF 5) with steel railway bed beneath!
func _build_beat_2_platforms() -> void:
	# Railway ballast trench, wooden sleepers & steel rails visible under PF 2 / PF 5
	_rect(TRACK_LEFT, ROAD_Y + 80, TRACK_RIGHT - TRACK_LEFT, 120, Color("#262930"))
	for rx in range(int(TRACK_LEFT) + 12, int(TRACK_RIGHT) - 10, 32):
		_rect(rx, ROAD_Y + 132, 16, 10, Color("#5c3f2e"))
	_rect(TRACK_LEFT, ROAD_Y + 128, TRACK_RIGHT - TRACK_LEFT, 5, Color("#96a1ab"))
	_rect(TRACK_LEFT, ROAD_Y + 142, TRACK_RIGHT - TRACK_LEFT, 5, Color("#737f8a"))

	# Overhead railway announcement board
	for px in [TRACK_LEFT + 90, TRACK_RIGHT - 102]:
		_rect(px, ROAD_Y - 252, 12, 252, Color("#202630"))
	_rect(TRACK_LEFT + 70, ROAD_Y - 280, TRACK_RIGHT - TRACK_LEFT - 140, 48, Color("#202630"))
	_rect(TRACK_LEFT + 76, ROAD_Y - 274, TRACK_RIGHT - TRACK_LEFT - 152, 36, Color("#233a44"))
	pf2_board_label = _label("BOARD PF 2", TRACK_LEFT + 80, ROAD_Y - 268, TRACK_RIGHT - TRACK_LEFT - 160, 22, Color("#48c294"))

	# PF 2 (drops shortly after stepping on it!)
	add_child(RoadSurface.make_pothole("colonial", PF2_X, ROAD_Y, PF2_W, ROAD_DEPTH))
	add_child(pf2_cover)
	pf2_col = _deck_at(PF2_X, PF2_W, ROAD_Y, ROAD_DEPTH, pf2_cover, ROAD_WALK_Y - ROAD_Y)
	pf2_label = GameFX.make_pill_label(pf2_cover, "PF 2", PF2_X + 42, ROAD_Y + 28, PF2_W - 84, 30, 17, Color("#48c294"))
	pf2_label.get_parent().z_index = 1

	# PF 5 (solid upper deck!)
	_deck_at(PF5_X, PF5_W, PF5_Y, 44)
	var pf5_lbl := GameFX.make_pill_label(self, "PF 5", PF5_X + 45, PF5_Y - 34, PF5_W - 90, 28, 16, Color("#f7c248"))
	pf5_lbl.get_parent().z_index = 1

func _update_pf2(delta: float) -> void:
	if not pf2_cover.visible:
		return
	if pf2_timer < 0.0:
		if player.is_on_floor() and absf(player.position.y - ROAD_WALK_Y) < 4.0 and player.position.x >= PF2_X and player.position.x <= PF2_X + PF2_W:
			pf2_timer = .40 if pf2_failed else .58
			pf2_board_label.text = "NOW PF 5!!"
			pf2_board_label.add_theme_color_override("font_color", Color("#f7c248"))
			pf2_label.text = "NOPE"
			pf2_label.add_theme_color_override("font_color", Color("#ee7350"))
			GameFX.play(self, "station_chime", -3.0)
	else:
		pf2_timer -= delta
		if pf2_timer <= 0.0:
			pf2_cover.hide()
			pf2_col.set_deferred("disabled", true)
			_play_pothole_sfx()
			GameFX.shake(camera, 5.5, 0.16)

# Beat 3: Two alternating railway boom gates (phatak)
func _build_beat_3_phatak() -> void:
	var positions := [GATE_1_X, GATE_2_X]
	for i in range(2):
		var gx: float = positions[i]
		# Post & lamp
		_rect(gx - 8, ROAD_Y - 120, 16, 120, Color("#202630"))
		_rect(gx - 12, ROAD_Y - 134, 24, 16, Color("#202630"))
		var lamp := ColorRect.new()
		lamp.position = Vector2(gx - 8, ROAD_Y - 131)
		lamp.size = Vector2(16, 10)
		lamp.color = Color("#48c294")
		add_child(lamp)
		gate_lamps.append(lamp)

		var lbl := _label("", gx - 60, ROAD_Y - 164, 120, 20, Color("#fff1ae"))
		lbl.add_theme_color_override("font_outline_color", Color("#232332"))
		lbl.add_theme_constant_override("outline_size", 5)
		gate_labels.append(lbl)

		# Pivoting striped arm
		var arm := Node2D.new()
		arm.position = Vector2(gx, ROAD_WALK_Y - 62)
		_rect(-128, -8, 134, 16, Color("#202630"), arm)
		for sx in range(-124, 4, 26):
			_rect(sx, -5, 13, 10, Color("#ee5544") if ((sx + 124) / 26) % 2 == 0 else Color.WHITE, arm)
		add_child(arm)
		gate_arms.append(arm)

		# Hazard box when lowered
		var hb := Area2D.new()
		hb.collision_layer = 0
		hb.position = Vector2(gx - 64, ROAD_WALK_Y - 52)
		hb.body_entered.connect(_on_gate_contact.bind(i))
		var shape := CollisionShape2D.new()
		var bounds := RectangleShape2D.new()
		bounds.size = Vector2(118, 52)
		shape.shape = bounds
		hb.add_child(shape)
		add_child(hb)
		gate_hitboxes.append(hb)

func _update_phatak(delta: float) -> void:
	gate_clock = fmod(gate_clock + delta, GATE_CYCLE)
	for i in range(2):
		var offset := .72 if retry_clues.has("gate_%d" % i) else 0.0
		var c := fmod(gate_clock + i * (GATE_CYCLE / 2.0) + offset, GATE_CYCLE)
		# 0..1.35: CLOSED (down), 1.35..1.7: opening, 1.7..3.65: OPEN (up), 3.65..4.0: closing
		var down := 1.0
		if c >= 1.35 and c < 1.7:
			down = 1.0 - smoothstep(1.35, 1.7, c)
		elif c >= 1.7 and c < 3.65:
			down = 0.0
		elif c >= 3.65:
			down = smoothstep(3.65, 4.0, c)
		gate_arms[i].rotation = lerpf(1.42, 0.0, down)
		var is_down := down > 0.65
		gate_lamps[i].color = Color("#ee5544") if down > 0.35 else Color("#48c294")
		if c >= 2.95 and not is_down:
			gate_lamps[i].color = Color("#ffc349")
			gate_labels[i].text = "WAIT" if retry_clues.has("gate_%d" % i) else ""
		else:
			gate_labels[i].text = ""
		if is_down and not gate_was_down[i] and absf(player.position.x - (GATE_1_X if i == 0 else GATE_2_X)) < 680.0:
			GameFX.nearby(player, gate_arms[i].position.x, "phatak_ding", -5)
		gate_was_down[i] = is_down
		# Arm can lower after the player has already entered its footprint.
		if is_down and gate_hitboxes[i].overlaps_body(player):
			_on_gate_contact(player, i)

func _on_gate_contact(body: Node2D, index: int) -> void:
	if body == player and gate_arms[index].rotation < 0.55 and not player.dying and not player.entering and not player.finished:
		_miss("gate_%d" % index,Vector2(gate_arms[index].position.x-160,ROAD_WALK_Y),"Phatak says wait!")

# Beat 4: Ticket Checker (TT) red-light / green-light
func _build_beat_4_tt_checker() -> void:
	# Mark the exact danger zone without a second light source.
	_rect(TT_ZONE_LEFT, ROAD_Y + 60, TT_ZONE_RIGHT - TT_ZONE_LEFT, 14, Color("#111729"))
	inspection_strip = ColorRect.new()
	inspection_strip.position = Vector2(TT_ZONE_LEFT, ROAD_Y + 63)
	inspection_strip.size = Vector2(TT_ZONE_RIGHT - TT_ZONE_LEFT, 8)
	inspection_strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(inspection_strip)
	for x in range(int(TT_ZONE_LEFT) + 18, int(TT_ZONE_RIGHT), 24):
		_rect(x, ROAD_Y + 63, 6, 8, Color("#111729"))

	# TT Booth
	_rect(TT_BOOTH_X - 46, ROAD_Y - 190, 92, 190, Color("#202630"))
	_rect(TT_BOOTH_X - 40, ROAD_Y - 184, 80, 184, Color("#3a4e5c"))
	_rect(TT_BOOTH_X - 54, ROAD_Y - 204, 108, 18, Color("#202630"))
	_rect(TT_BOOTH_X - 48, ROAD_Y - 200, 96, 10, Color("#f7c248"))
	_label("TT", TT_BOOTH_X - 38, ROAD_Y - 178, 76, 22, Color("#f7c248"))

	# TT Officer silhouette in black coat
	_rect(TT_BOOTH_X - 16, ROAD_Y - 122, 32, 48, Color("#1f222a"))
	_rect(TT_BOOTH_X - 12, ROAD_Y - 144, 24, 22, Color("#d19870"))
	_rect(TT_BOOTH_X - 15, ROAD_Y - 152, 30, 10, Color("#1f222a"))

	tt_lamp = ColorRect.new()
	tt_lamp.position = Vector2(TT_BOOTH_X - 16, ROAD_Y - 236)
	tt_lamp.size = Vector2(32, 26)
	tt_lamp.color = Color("#48c294")
	add_child(tt_lamp)


func _update_tt(delta: float) -> void:
	tt_clock = fmod(tt_clock + delta, TT_CYCLE)
	if tt_clock < 2.2:
		tt_state = 0
		tt_lamp.color = Color("#48c294")
	elif tt_clock < 2.95:
		tt_state = 1
		tt_lamp.color = Color("#f7c248")
	else:
		tt_state = 2
		tt_lamp.color = Color("#ee5544")

	inspection_strip.color = tt_lamp.color
	if tt_state == 2 and player.position.x >= TT_ZONE_LEFT and player.position.x <= TT_ZONE_RIGHT:
		if absf(player.velocity.x) > 18.0 or not player.is_on_floor():
			GameFX.play(self, "tt_whistle", -3.0)
			_miss("tt",Vector2(2840,ROAD_WALK_Y),"Ticket please, hero!")

# Beat 5: Floating EXIT door (PF 9 3/4) + one-way pop-up step blocks on both sides
func _build_beat_5_floating_exit() -> void:
	# One-way platform under the raised door (jump up from below or walk under freely)
	exit_plat.position = Vector2(EXIT_PLAT_X, ROAD_Y)
	exit_plat_col = _deck_at(0, EXIT_PLAT_W, 0, 24, exit_plat)
	exit_plat_col.one_way_collision = true
	add_child(exit_plat)
	exit_plat.hide()
	exit_plat_col.disabled = true

	# Left one-way step block
	step_block.position = Vector2(STEP_X, STEP_Y)
	step_col = _deck_at(0, STEP_W, 0, 22, step_block)
	step_col.one_way_collision = true
	step_label = GameFX.make_pill_label(step_block, "", 14, -4, STEP_W - 28, 22, 13, Color("#48c294"))
	step_label.get_parent().hide()
	add_child(step_block)
	step_block.hide()
	step_col.disabled = true

	# Right one-way step block (prevents ever getting stuck if you overshoot the gate!)
	step_r_block.position = Vector2(STEP_R_X, STEP_Y)
	step_r_col = _deck_at(0, STEP_W, 0, 22, step_r_block)
	step_r_col.one_way_collision = true
	add_child(step_r_block)
	step_r_block.hide()
	step_r_col.disabled = true

	# Door
	exit_gate.position = Vector2(EXIT_PLAT_X + EXIT_PLAT_W / 2.0, ROAD_WALK_Y)
	var door := GameFX.prop(self, "res://assets/environments/street/props/exit_door.png", 0, 2.0, 0.90)
	door.reparent(exit_gate, false)
	exit_label = _label("EXIT", -52, -160, 104, 19, Color("#19242c"))
	exit_label.reparent(exit_gate, false)
	add_child(exit_gate)

func _update_floating_exit(delta: float) -> void:
	if not exit_sprung and player.position.x >= 3920:
		exit_sprung = true
		exit_target_y = EXIT_HIGH_Y
		exit_label.text = "PF 9¾!"
		exit_plat.position.y = EXIT_HIGH_Y
		exit_plat.show()
		exit_plat_col.disabled = false
		exit_step_timer = 0.22
		GameFX.play(self, "boing", -2.5)

	if exit_sprung:
		_update_loose_step(delta)
		exit_gate.position.y = move_toward(exit_gate.position.y, exit_target_y, 480.0 * delta)
		if exit_step_timer > 0.0:
			exit_step_timer -= delta
			if exit_step_timer <= 0.0:
				GameFX.play(self, "jump", -9, 1.45)
				step_block.show()
				step_col.set_deferred("disabled", false)
				step_r_block.show()
				step_r_col.set_deferred("disabled", false)
		if player.is_on_floor() and absf(player.position.x - exit_gate.position.x) <= 44.0 and absf(player.position.y - EXIT_HIGH_Y) < 8.0:
			player.begin_door_entry(Vector2(exit_gate.position.x, EXIT_HIGH_Y - 28))

func _update_loose_step(delta: float) -> void:
	# A hesitation costs a short drop to solid road. Only the near step gives way.
	if loose_time < 0:
		if not player.is_on_floor() or absf(player.position.y - STEP_Y) > 2 or player.position.x > STEP_X + STEP_W + 16:
			return
		loose_time = 0
		step_block.modulate = Color("#ffb95b")
		GameFX.play(self,"phatak_ding",-6)
	if loose_time >= 1.65:
		return
	var before := loose_time
	loose_time += delta
	if before < .65 and loose_time >= .65:
		step_col.disabled = true
		step_block.hide()
		GameFX.play(self, "crack", -5)
	if loose_time >= 1.65:
		step_block.modulate = Color.WHITE
		step_label.get_parent().show()
		step_label.text = "SOLID"
		step_label.add_theme_color_override("font_color",Color("#48c294"))
		step_block.show()
		step_col.disabled = false

func _physics_process(delta: float) -> void:
	if pause_open:
		return
	_follow_camera(player.position.x + 150)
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

	if checkpoint_level == 3 and player.position.x >= 3410 and player.is_on_floor():
		checkpoint_level = 4
		player.spawn = Vector2(3410, ROAD_WALK_Y)
	_update_tile_b(delta)
	_update_pf2(delta)
	_update_phatak(delta)
	_update_tt(delta)
	_update_floating_exit(delta)

func _on_fall() -> void:
	if player.position.x < TRACK_LEFT - 130:
		tile_b_failed = true
		_miss("tile",Vector2(675,ROAD_WALK_Y),"Floor went on leave!","fall",true)
	else:
		pf2_failed = true
		_miss("platform",Vector2(1460,ROAD_WALK_Y),"Platform cancelled!","fall",true)

func _retry() -> void:
	_begin_retry()

	tile_b_timer = -1.0
	tile_b_cover.show()
	tile_b_col.set_deferred("disabled", false)
	tile_b_crack.visible = tile_b_failed

	pf2_timer = -1.0
	pf2_cover.show()
	pf2_col.set_deferred("disabled", false)
	pf2_board_label.text = "PF 2 → PF 5" if pf2_failed else "BOARD PF 2"
	pf2_board_label.add_theme_color_override("font_color", Color("#48c294"))
	pf2_label.text = "PF 2"
	pf2_label.add_theme_color_override("font_color", Color("#48c294"))

	gate_clock = 0.0
	gate_was_down = [false, false]
	tt_clock = 1.3 if retry_clues.has("tt") else 0.0
	tt_state = 0

	exit_sprung = false
	exit_target_y = ROAD_WALK_Y
	exit_gate.position.y = ROAD_WALK_Y
	exit_label.text = "EXIT"
	exit_plat.hide()
	exit_plat_col.disabled = true
	step_block.hide()
	step_col.set_deferred("disabled", true)
	step_r_block.hide()
	step_r_col.set_deferred("disabled", true)
	exit_step_timer = 0.0
	loose_time = -1.0
	step_block.modulate = Color.WHITE
	step_label.get_parent().hide()
	step_label.add_theme_color_override("font_color",Color("#48c294"))

	player.respawn()

func _finish() -> void:
	_record_clear()
	Chapters.play(self, street_number + 1)
