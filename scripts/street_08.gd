extends "res://scripts/main.gd"

const ROAD_Y := 560.0
const ROAD_WALK_Y := ROAD_Y + 50.0
const ROAD_DEPTH := 200.0
const LEVEL_WIDTH := 4300.0
const START_POS := Vector2(180, ROAD_WALK_Y)

# Beat 1: Slippery oil/chai spill + drain gap
const SPILL_LEFT := 530.0
const SPILL_RIGHT := 830.0
const DRAIN_RIGHT := 960.0

# Beat 2: Stubborn bazaar cow
const COW_START_X := 1480.0
const COW_CLEAR_X := 1900.0
const COW_CHARGE_END := 970.0

# Beat 3: Fake SHORTCUT trapdoor + safe upper awning
const SHORTCUT_LEFT := 2000.0
const SHORTCUT_RIGHT := 2170.0
const AWNING_LEFT := 1970.0
const AWNING_RIGHT := 2240.0
const AWNING_Y := 518.0

# Beat 4: Bounce awning + overhead tangled wire + cracking pothole
const BOUNCE_LEFT := 2680.0
const BOUNCE_RIGHT := 2780.0
const WIRE_LEFT := 2655.0
const WIRE_RIGHT := 2805.0
const PIT_LEFT := 2960.0
const PIT_RIGHT := 3090.0

# Beat 5: Fake EXIT door (TOILET) + drain gap + real EXIT
const FAKE_EXIT_X := 3580.0
const FINAL_PIT_LEFT := 3720.0
const FINAL_PIT_RIGHT := 3850.0
const REAL_EXIT_X := 4090.0

const CHECKPOINT_1 := Vector2(1040, ROAD_WALK_Y)
const CHECKPOINT_2 := Vector2(2330, ROAD_WALK_Y)
const CHECKPOINT_3 := Vector2(3260, ROAD_WALK_Y)

enum CowState { IDLE, CHARGING, CALMING, LEAVING, GONE }

var checkpoint_level := 0

# Beat 2
var cow := Area2D.new()
var cow_state := CowState.IDLE
var cow_wait_timer := 0.0
var cow_callout: Label
var cow_art := Node2D.new()
var cow_bob_time := 0.0

# Beat 3
var shortcut_cover := Node2D.new()
var shortcut_col: CollisionShape2D
var shortcut_crack: Line2D
var shortcut_timer := -1.0
var shortcut_failed := false

# Beat 4
var bounce_pad := Area2D.new()
var wire := Area2D.new()
var bounce_cooldown := 0.0
var pit_cover := Node2D.new()
var pit_col: CollisionShape2D
var pit_crack: Line2D
var pit_timer := -1.0
var pit_failed := false

# Beat 5
var fake_exit_label: Label
var far_exit_label: Label
var doors_swapped := false
var fake_exit_flipped := false
var final_pit_cover := Node2D.new()
var final_pit_col: CollisionShape2D
var final_pit_crack: Line2D
var final_pit_failed := false

func _ready() -> void:
	sky_sprite = GameFX.add_sky_backdrop(self, Color.WHITE, 8)

	# Road segments (full 200px pavers; walking plane centered at ROAD_WALK_Y!)
	_deck_at(0, SPILL_RIGHT, ROAD_Y, ROAD_DEPTH, null, ROAD_WALK_Y - ROAD_Y)
	_deck_at(DRAIN_RIGHT, SHORTCUT_LEFT - DRAIN_RIGHT, ROAD_Y, ROAD_DEPTH, null, ROAD_WALK_Y - ROAD_Y)
	_deck_at(SHORTCUT_RIGHT, PIT_LEFT - SHORTCUT_RIGHT, ROAD_Y, ROAD_DEPTH, null, ROAD_WALK_Y - ROAD_Y)
	_deck_at(PIT_RIGHT, FINAL_PIT_LEFT - PIT_RIGHT, ROAD_Y, ROAD_DEPTH, null, ROAD_WALK_Y - ROAD_Y)
	_deck_at(FINAL_PIT_RIGHT, LEVEL_WIDTH - FINAL_PIT_RIGHT, ROAD_Y, ROAD_DEPTH, null, ROAD_WALK_Y - ROAD_Y)

	_build_bazaar_shops()
	_build_beat_1_spill()
	_build_beat_2_cow()
	_build_beat_3_shortcut()
	_build_beat_4_bounce_wire()
	_build_beat_5_fake_exit()


	player.position = START_POS
	player.spawn = START_POS
	player.level_width = LEVEL_WIDTH
	player.exit_x = LEVEL_WIDTH + 500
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

	_start_street(8)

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
	surface.style = "pavers"
	surface.world_x = x
	surface.width = width
	surface.depth = depth
	parent.add_child(surface)
	return shape

func _build_bazaar_shops() -> void:
	var shops := [
		{"x": 140, "title": "OLD BAZAAR", "tex": "res://assets/environments/street/props/bazaar_shop_a.png"},
		{"x": 1690, "title": "HALDI", "tex": "res://assets/environments/street/props/bazaar_shop_b.png"},
		{"x": 2525, "title": "SWEETS", "tex": "res://assets/environments/street/props/bazaar_shop_a.png"},
		{"x": 3375, "title": "CHAI", "tex": "res://assets/environments/street/props/chai_stall.png"},
	]
	for s in shops:
		GameFX.prop(self, s.tex, s.x, ROAD_Y + 2.0, 1.0)
		var label_y := ROAD_Y - 193.0 if s.tex.contains("bazaar_shop") else ROAD_Y - 178.0
		_label(s.title, s.x - 72, label_y, 144, 16, Color("#19242c"))
	GameFX.prop(self, "res://assets/environments/street/props/wood_crate.png", 285, ROAD_Y + 2.0, 0.9)
	GameFX.add_anchored_bunting(self, 224, 780, ROAD_Y - 194, ROAD_Y + 2.0, false, true)
	GameFX.add_anchored_bunting(self, 2610, 2940, ROAD_Y - 194, ROAD_Y + 2.0, false, true)

# Beat 1: Tipped oil/chai drum & slippery spill centered on the pavers
func _build_beat_1_spill() -> void:
	GameFX.prop(self, "res://assets/environments/street/props/oil_barrel.png", 498, ROAD_WALK_Y + 4.0, 1.05, 2)
	GameFX.spill(self, SPILL_LEFT, SPILL_RIGHT, ROAD_WALK_Y)
	# Pothole backdrop under drain gap
	add_child(RoadSurface.make_pothole("pavers", SPILL_RIGHT, ROAD_Y, DRAIN_RIGHT - SPILL_RIGHT, ROAD_DEPTH))

# Beat 2: Stubborn bazaar cow
func _build_beat_2_cow() -> void:
	cow.collision_layer = 0
	cow.z_index = 2
	cow.position = Vector2(COW_START_X, ROAD_WALK_Y)
	cow.body_entered.connect(_on_cow_contact)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(104, 72)
	shape.shape = bounds
	shape.position.y = -36
	cow.add_child(shape)

	# Crisp pixel-art Indian street cow facing left
	cow.add_child(cow_art)
	GameFX.ground_shadow(cow, 56.0, 8.0, 0.0)
	var cow_sprite := Sprite2D.new()
	cow_sprite.texture = preload("res://assets/environments/street/props/street_cow.png")
	cow_sprite.centered = false
	cow_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cow_sprite.scale = Vector2.ONE * 1.05
	cow_sprite.position = Vector2(-cow_sprite.texture.get_width() * 1.05 / 2.0, -cow_sprite.texture.get_height() * 1.05 + 2.0)
	cow_art.add_child(cow_sprite)

	cow_callout = _label("", -72, -132, 144, 22, Color("#fff1ae"))
	cow_callout.add_theme_color_override("font_outline_color", Color("#232332"))
	cow_callout.add_theme_constant_override("outline_size", 6)
	cow_callout.reparent(cow, false)
	add_child(cow)

func _update_cow(delta: float) -> void:
	cow_bob_time += delta
	cow_art.position.y = sin(cow_bob_time * 3.2) * 2.0
	match cow_state:
		CowState.IDLE:
			if player.position.x >= 1150 and player.position.x <= 1410 and player.is_on_floor() and absf(player.velocity.x) < 18.0:
				cow_wait_timer += delta
				cow_callout.text = "z.." if cow_wait_timer > .3 else ""
				if retry_clues.has("cow") and .8 < cow_wait_timer and cow_wait_timer < 1.25:
					cow_callout.text = "*yawn*"
				if cow_wait_timer >= (1.45 if retry_clues.has("cow") else .9):
					cow_state = CowState.LEAVING
					cow_callout.text = "*yawn*"
					cow_art.scale.x = -1.0
			else:
				cow_wait_timer = maxf(0.0, cow_wait_timer - delta * 2.0)
				if cow_wait_timer == 0.0:
					cow_callout.text = ""
		CowState.CHARGING:
			cow.position.x = move_toward(cow.position.x, COW_CHARGE_END, 520.0 * delta)
			if is_equal_approx(cow.position.x, COW_CHARGE_END):
				cow_state = CowState.LEAVING
				cow_callout.text = ""
				cow_art.scale.x = -1.0
		CowState.LEAVING:
			cow.position.x = move_toward(cow.position.x, COW_CLEAR_X, 240.0 * delta)
			if is_equal_approx(cow.position.x, COW_CLEAR_X):
				cow_state = CowState.GONE
				cow_callout.text = ""
				cow.hide()

func _on_cow_contact(body: Node2D) -> void:
	if body == player and cow_state in [CowState.IDLE, CowState.CHARGING] and not player.dying and not player.entering and not player.finished:
		_miss("cow",Vector2(1230,ROAD_WALK_Y),"Gau mata said no!")

# Beat 3: Fake SHORTCUT trapdoor + safe upper awning
func _build_beat_3_shortcut() -> void:
	# Overhead shortcut arch
	for px in [SHORTCUT_LEFT - 18, SHORTCUT_RIGHT + 6]:
		_rect(px, ROAD_Y - 210, 12, 210, Color("#202630"))
	_rect(SHORTCUT_LEFT - 26, ROAD_Y - 224, SHORTCUT_RIGHT - SHORTCUT_LEFT + 52, 40, Color("#202630"))
	_rect(SHORTCUT_LEFT - 20, ROAD_Y - 218, SHORTCUT_RIGHT - SHORTCUT_LEFT + 40, 28, Color("#f7c248"))
	_label("SHORTCUT", SHORTCUT_LEFT - 16, ROAD_Y - 215, SHORTCUT_RIGHT - SHORTCUT_LEFT + 32, 20, Color("#202630"))

	# Solid elevated awning canopy (the real safe route)
	_deck_at(AWNING_LEFT, AWNING_RIGHT - AWNING_LEFT, AWNING_Y, 22).one_way_collision = true
	for ax in range(int(AWNING_LEFT), int(AWNING_RIGHT), 32):
		_rect(ax, AWNING_Y, 16, 12, Color("#d45e47"))

	# Trapdoor below
	add_child(RoadSurface.make_pothole("pavers", SHORTCUT_LEFT, ROAD_Y, SHORTCUT_RIGHT - SHORTCUT_LEFT, ROAD_DEPTH))
	add_child(shortcut_cover)
	shortcut_col = _deck_at(SHORTCUT_LEFT, SHORTCUT_RIGHT - SHORTCUT_LEFT, ROAD_Y, ROAD_DEPTH, shortcut_cover, ROAD_WALK_Y - ROAD_Y)
	shortcut_crack = Line2D.new()
	shortcut_crack.points = PackedVector2Array([
		Vector2(SHORTCUT_LEFT + 16, ROAD_Y + 2), Vector2(SHORTCUT_LEFT + 36, ROAD_Y + 18),
		Vector2(SHORTCUT_LEFT + 26, ROAD_Y + 36), Vector2(SHORTCUT_LEFT + 58, ROAD_Y + 52),
	])
	shortcut_crack.width = 4
	shortcut_crack.default_color = Color("#7a303b")
	shortcut_cover.add_child(shortcut_crack)
	shortcut_crack.hide()

func _update_shortcut(delta: float) -> void:
	if not shortcut_cover.visible:
		return
	if shortcut_timer < 0.0:
		if player.is_on_floor() and absf(player.position.y - ROAD_WALK_Y) < 4.0 and player.position.x >= SHORTCUT_LEFT and player.position.x <= SHORTCUT_RIGHT:
			shortcut_timer = .29 if shortcut_failed else .1
			shortcut_crack.show()
	else:
		shortcut_timer -= delta
		if shortcut_timer <= 0.0:
			shortcut_cover.hide()
			shortcut_col.set_deferred("disabled", true)
			_play_pothole_sfx()
			GameFX.shake(camera, 5.5, 0.16)
			GameFX.burst_dust(self, Vector2((SHORTCUT_LEFT + SHORTCUT_RIGHT) / 2.0, ROAD_WALK_Y), Color("#c9ad86"), 9, 4)

# Beat 4: Bounce awning + overhead tangled wire + cracking pothole
func _build_beat_4_bounce_wire() -> void:
	# Striped bounce awning pad (launches player into overhead wire)
	bounce_pad.collision_layer = 0
	bounce_pad.z_index = 2
	bounce_pad.position = Vector2((BOUNCE_LEFT + BOUNCE_RIGHT) / 2.0, ROAD_WALK_Y)
	bounce_pad.body_entered.connect(_on_bounce_contact)
	var bshape := CollisionShape2D.new()
	var bbounds := RectangleShape2D.new()
	bbounds.size = Vector2(BOUNCE_RIGHT - BOUNCE_LEFT, 16)
	bshape.shape = bbounds
	bshape.position.y = -8
	bounce_pad.add_child(bshape)
	_rect(-(BOUNCE_RIGHT - BOUNCE_LEFT) / 2.0, -14, BOUNCE_RIGHT - BOUNCE_LEFT, 14, Color("#202630"), bounce_pad)
	for bx in range(0, int(BOUNCE_RIGHT - BOUNCE_LEFT), 20):
		_rect(-(BOUNCE_RIGHT - BOUNCE_LEFT) / 2.0 + bx + 2, -11, 10, 8, Color("#ee7350") if (bx / 20) % 2 == 0 else Color("#f7c248"), bounce_pad)
	add_child(bounce_pad)

	# Overhead tangled wires
	for wx in [WIRE_LEFT - 14, WIRE_RIGHT + 4]:
		_rect(wx, ROAD_Y - 285, 10, 285, Color("#252b36"))
	wire.collision_layer = 0
	wire.position = Vector2((WIRE_LEFT + WIRE_RIGHT) / 2.0, ROAD_WALK_Y - 246)
	wire.body_entered.connect(_on_wire_contact)
	var wshape := CollisionShape2D.new()
	var wbounds := RectangleShape2D.new()
	wbounds.size = Vector2(WIRE_RIGHT - WIRE_LEFT, 32)
	wshape.shape = wbounds
	wire.add_child(wshape)
	var wline := Line2D.new()
	wline.points = PackedVector2Array([
		Vector2(-75, -8), Vector2(-38, 10), Vector2(-5, -10),
		Vector2(30, 12), Vector2(75, -6),
	])
	wline.width = 5
	wline.default_color = Color("#1d2029")
	wire.add_child(wline)
	add_child(wire)

	# Bonus cracking pothole
	add_child(RoadSurface.make_pothole("pavers", PIT_LEFT, ROAD_Y, PIT_RIGHT - PIT_LEFT, ROAD_DEPTH))
	add_child(pit_cover)
	pit_col = _deck_at(PIT_LEFT, PIT_RIGHT - PIT_LEFT, ROAD_Y, ROAD_DEPTH, pit_cover, ROAD_WALK_Y - ROAD_Y)
	pit_crack = Line2D.new()
	pit_crack.points = PackedVector2Array([
		Vector2(PIT_LEFT + 14, ROAD_Y + 2), Vector2(PIT_LEFT + 32, ROAD_Y + 20),
		Vector2(PIT_LEFT + 22, ROAD_Y + 42),
	])
	pit_crack.width = 4
	pit_crack.default_color = Color("#7a303b")
	pit_cover.add_child(pit_crack)
	pit_crack.hide()

func _on_bounce_contact(body: Node2D) -> void:
	if body == player and bounce_cooldown <= 0.0 and not player.dying and not player.entering and not player.finished:
		bounce_cooldown = 0.25
		player.velocity.y = -735.0 if retry_clues.has("wire") else -640.0
		GameFX.play(self, "boing", -2.5)

func _on_wire_contact(body: Node2D) -> void:
	if body == player and not player.dying and not player.entering and not player.finished:
		GameFX.play(self, "zap", -2.0)
		GameFX.shake(camera, 7.0, 0.18)
		_miss("wire",Vector2(2575,ROAD_WALK_Y),"Shocking bounce!","auto",true)

func _update_pit(delta: float) -> void:
	if not pit_cover.visible:
		return
	if pit_timer < 0.0:
		if player.position.x >= PIT_LEFT - 110:
			pit_timer = .08 if pit_failed else .24
			pit_crack.show()
	else:
		pit_timer -= delta
		if pit_timer <= 0.0:
			pit_cover.hide()
			pit_col.set_deferred("disabled", true)
			_play_pothole_sfx()

# Beat 5: Fake EXIT door + pit + real EXIT
func _build_beat_5_fake_exit() -> void:
	GameFX.prop(self, "res://assets/environments/street/props/exit_door.png", FAKE_EXIT_X, ROAD_Y + 2.0, 0.90)
	fake_exit_label = _label("EXIT", FAKE_EXIT_X - 52, ROAD_Y - 160, 104, 19, Color("#19242c"))

	add_child(RoadSurface.make_pothole("pavers", FINAL_PIT_LEFT, ROAD_Y, FINAL_PIT_RIGHT - FINAL_PIT_LEFT, ROAD_DEPTH))
	add_child(final_pit_cover)
	final_pit_col = _deck_at(FINAL_PIT_LEFT, FINAL_PIT_RIGHT - FINAL_PIT_LEFT, ROAD_Y, ROAD_DEPTH, final_pit_cover, ROAD_WALK_Y - ROAD_Y)
	final_pit_crack = Line2D.new()
	final_pit_crack.points = PackedVector2Array([
		Vector2(FINAL_PIT_LEFT + 18, ROAD_Y + 2), Vector2(FINAL_PIT_LEFT + 38, ROAD_Y + 20),
		Vector2(FINAL_PIT_LEFT + 30, ROAD_Y + 42),
	])
	final_pit_crack.width = 4
	final_pit_crack.default_color = Color("#7a303b")
	final_pit_cover.add_child(final_pit_crack)
	final_pit_crack.hide()

	GameFX.prop(self, "res://assets/environments/street/props/exit_door.png", REAL_EXIT_X, ROAD_Y + 2.0, 0.94)
	far_exit_label = _label("EXIT", REAL_EXIT_X - 52, ROAD_Y - 168, 104, 19, Color("#19242c"))

func _update_fake_exit() -> void:
	if doors_swapped:
		# After a return miss, the drain looks repaired until the player nears it.
		if final_pit_cover.visible and player.position.x <= FINAL_PIT_RIGHT + 68:
			final_pit_cover.hide()
			final_pit_col.set_deferred("disabled", true)
			_play_pothole_sfx()
		if player.is_on_floor() and absf(player.position.x - FAKE_EXIT_X) < 40 and absf(player.position.y - ROAD_WALK_Y) < 4:
			player.begin_door_entry(Vector2(FAKE_EXIT_X,ROAD_WALK_Y-28))
		return
	if not fake_exit_flipped and player.position.x >= FAKE_EXIT_X - (0 if final_pit_failed else 110):
		fake_exit_flipped = true
		fake_exit_label.text = "CLOSED!"
		fake_exit_label.add_theme_color_override("font_color", Color("#a82c2c"))
		final_pit_cover.hide()
		final_pit_col.set_deferred("disabled", true)
		_play_pothole_sfx()
		GameFX.play(self, "slap_thud", -3.0)
	if player.position.x >= REAL_EXIT_X - 70 and player.is_on_floor():
		# The first door reopens behind you. A missed return jump keeps the swap.
		doors_swapped = true
		checkpoint_level = 4
		player.spawn = Vector2(REAL_EXIT_X - 25, ROAD_WALK_Y)
		far_exit_label.text = "← NEXT"
		far_exit_label.add_theme_color_override("font_color", Color("#a82c2c"))
		fake_exit_label.text = "OPEN!"
		fake_exit_label.add_theme_color_override("font_color", Color("#116448"))
		GameFX.play(self, "phatak_ding", -3.0)
		_show_helper("Door 1 open!  ←")

func _on_player_jump() -> void:
	if cow_state == CowState.IDLE and player.position.x >= 1180 and player.position.x <= 1620:
		cow_state = CowState.CHARGING
		cow_callout.text = "MOOO!"
		GameFX.play(self, "cow_moo", -2.0)
		GameFX.shake(camera, 5.0, 0.14)

func _physics_process(delta: float) -> void:
	if pause_open:
		return
	_follow_camera(player.position.x + 150)
	if bounce_cooldown > 0.0:
		bounce_cooldown = maxf(0.0, bounce_cooldown - delta)
	if player.dying or player.entering or player.finished:
		return
	if _tick_extras(delta):
		return

	# Checkpoints
	if checkpoint_level < 1 and player.position.x >= CHECKPOINT_1.x and player.is_on_floor():
		checkpoint_level = 1
		player.spawn = CHECKPOINT_1
	elif checkpoint_level < 2 and player.position.x >= CHECKPOINT_2.x and player.is_on_floor():
		checkpoint_level = 2
		player.spawn = CHECKPOINT_2
	elif checkpoint_level < 3 and player.position.x >= CHECKPOINT_3.x and player.is_on_floor():
		checkpoint_level = 3
		player.spawn = CHECKPOINT_3

	# Slippery oil/chai spill traction
	if player.is_on_floor() and player.position.x >= SPILL_LEFT and player.position.x <= SPILL_RIGHT and absf(player.position.y - ROAD_WALK_Y) < 6.0:
		# After a miss, the middle of the slick briefly grips before the drain.
		var dry_patch := retry_clues.has("spill") and player.position.x > 650 and player.position.x < 735
		player.traction = 1.0 if dry_patch else .25
	else:
		player.traction = 1.0

	_update_cow(delta)
	_update_shortcut(delta)
	_update_pit(delta)
	_update_fake_exit()

func _on_fall() -> void:
	var x := player.position.x
	if doors_swapped:
		_miss("return",Vector2(3930,ROAD_WALK_Y),"Wrong turn, boss!","fall",true)
	elif x < 1170:
		_miss("spill",Vector2(740,ROAD_WALK_Y),"Slippery much?","fall",true)
	elif x < 2440:
		shortcut_failed = true
		_miss("shortcut",Vector2(1865,ROAD_WALK_Y),"Shortcut? Haha, nope!","fall",true)
	elif x < 3430:
		pit_failed = true
		_miss("pit",Vector2(2900,ROAD_WALK_Y),"Cracked it! Literally.","fall",true)
	else:
		final_pit_failed = true
		_miss("outbound",Vector2(3640,ROAD_WALK_Y),"Door took a break!","fall",true)

func _retry() -> void:
	_begin_retry()

	cow_state = CowState.IDLE
	cow_wait_timer = 0.0
	cow.position = Vector2(COW_START_X, ROAD_WALK_Y)
	cow.show()
	cow_art.scale.x = 1.0
	cow_callout.text = ""

	shortcut_timer = -1.0
	shortcut_cover.show()
	shortcut_col.set_deferred("disabled", false)
	shortcut_crack.visible = shortcut_failed

	bounce_cooldown = 0.0
	pit_timer = -1.0
	pit_cover.show()
	pit_col.set_deferred("disabled", false)
	pit_crack.visible = pit_failed

	if doors_swapped:
		final_pit_cover.show()
		final_pit_col.set_deferred("disabled",false)
		final_pit_crack.hide()
	else:
		fake_exit_flipped = false
		fake_exit_label.text = "EXIT"
		fake_exit_label.add_theme_color_override("font_color", Color("#19242c"))
		final_pit_cover.show()
		final_pit_col.set_deferred("disabled", false)
		final_pit_crack.visible = final_pit_failed

	player.respawn()

func _finish() -> void:
	_record_clear()
	Chapters.play(self, street_number + 1)
