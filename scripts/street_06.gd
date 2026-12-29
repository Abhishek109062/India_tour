extends "res://scripts/main.gd"

const TOP_ROAD := 300.0
const TOP_WALK_Y := TOP_ROAD + 14.0
const LOWER_ROAD := 650.0
const LOWER_WALK_Y := LOWER_ROAD + 50.0
const LEVEL_WIDTH := 4800.0
const ROAD_DEPTH := 96.0
const LOWER_DEPTH := 200.0
const STAIR_START := 900.0
const STAIR_WIDTH := 80.0
const STREET_START := Vector2(220, TOP_WALK_Y)
const MIRROR_X := 2300.0
const MIRROR_REVEAL_X := 2100.0
const MIRROR_APPEAR_SECONDS := 0.3
const TAXI_START := 3650.0
const TAXI_STOP := 3150.0
const TAXI_TRIGGER := 2700.0
const GROW_DISTANCE := 420.0
const GROW_SECONDS := 0.18
const GROWN_SCALE := 2.8
const CART_START := 680.0
const SIGN_X := 1780.0
const SIGN_TRIGGER := 1570.0
const BAZAAR_START := 4050.0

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
var mirror := Area2D.new()
var mirror_disguise := Node2D.new()
var mirror_shape := CollisionShape2D.new()
var mirror_revealed := false
var mirror_ready := false
var mirror_used := false
var mirror_appear_time := 0.0
var mirror_teleport_pending := false
var warp_flash := ColorRect.new()
var shop_unlocked := false
var shop_door := Area2D.new()
var shop_shutter := Node2D.new()
var shop_arrow: Label
var cart := Area2D.new()
var cart_phase := 0
var cart_timer := 0.0
var cart_wheels: Array[Node2D] = []
var signboard := Area2D.new()
var sign_phase := 0
var sign_timer := 0.0
var bazaar_shutters: Array[Area2D] = []
var bazaar_lamps: Array[ColorRect] = []
var bazaar_clock := 0.0
var bazaar_checkpoint := false

func _ready() -> void:
	sky_sprite = GameFX.add_sky_backdrop(self, Color.WHITE, 6)

	# Solid sandstone viaduct supporting the upper terrace & 7 stairs (zero floating void!)
	_build_viaduct()
	_road_at(0, STAIR_START, TOP_ROAD, ROAD_DEPTH, TOP_WALK_Y - TOP_ROAD)
	_road_at(STAIR_START, LEVEL_WIDTH - STAIR_START, LOWER_ROAD, LOWER_DEPTH, LOWER_WALK_Y - LOWER_ROAD)
	for step in range(7):
		_road_at(STAIR_START + step * STAIR_WIDTH, STAIR_WIDTH, TOP_ROAD + step * 50.0, 58.0, 14.0)
	_build_stair_rail()
	_build_scenery()
	_build_shop()
	_build_cart()
	_build_signboard()
	_build_mirror()
	_build_taxi()
	_build_bazaar()
	var exit_gate := GameFX.prop(self, "res://assets/environments/street/props/exit_door.png", LEVEL_WIDTH - 95, LOWER_ROAD + 2.0, 0.90)
	_label("EXIT", exit_gate.position.x + 12, exit_gate.position.y + 10, 98, 19, Color("#19242c"))

	player.position = STREET_START
	player.level_width = LEVEL_WIDTH
	player.exit_x = LEVEL_WIDTH - 120
	player.fall_y = 850
	player.z_index = 3
	player.replay_on_jump = true
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	player.jumped.connect(_on_player_jump)
	add_child(player)
	camera.position = Vector2(850, 370)
	camera.zoom = Vector2.ONE * .75
	add_child(camera)
	warp_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	warp_flash.color = Color(0.72, 0.95, 1.0, 0.0)
	warp_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$TouchControls.add_child(warp_flash)
	_start_street(6)

func _road_at(x: float, width: float, y: float, depth := ROAD_DEPTH, walk_offset := 0.0) -> void:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(width, depth - walk_offset)
	shape.shape = bounds
	body.position = Vector2(x + width / 2, y + walk_offset + bounds.size.y / 2.0)
	body.add_child(shape)
	add_child(body)
	var surface := RoadSurface.new()
	surface.position = Vector2(x, y)
	surface.style = "pavers"
	surface.world_x = x
	surface.width = width
	surface.depth = depth
	add_child(surface)

func _build_viaduct() -> void:
	# Shadowed Indian sandstone masonry retaining wall with 3 arched bays under the upper street.
	var wall_top := TOP_ROAD + ROAD_DEPTH - 2.0
	var wall_h := LOWER_ROAD + LOWER_DEPTH - wall_top
	_rect(0, wall_top, STAIR_START, wall_h, Color("#574742"))
	# Subtle masonry horizontal courses
	for row_y in range(int(wall_top) + 28, int(LOWER_ROAD + LOWER_DEPTH), 32):
		_rect(0, row_y, STAIR_START, 3, Color("#403430"))
	# Three crisp dark recessed viaduct arches
	for arch_x in [115, 390, 665]:
		_rect(arch_x - 8, wall_top + 66, 156, wall_h - 66, Color("#202630"))
		_rect(arch_x, wall_top + 74, 140, wall_h - 74, Color("#30262a"))
		_rect(arch_x - 14, wall_top + 54, 168, 16, Color("#806b5d"))
		_rect(arch_x + 22, wall_top + 96, 96, 140, Color("#231c20"))
	# Stepped stone retaining wall beneath all 7 stairs
	for step in range(7):
		var sx := STAIR_START + step * STAIR_WIDTH
		var sy := TOP_ROAD + step * 50.0 + 48.0
		_rect(sx, sy, STAIR_WIDTH, LOWER_ROAD + LOWER_DEPTH - sy, Color("#4f413c"))
		_rect(sx, sy, 4, LOWER_ROAD + LOWER_DEPTH - sy, Color("#382e2b"))
	# Lower road base curb continuation line across retaining wall
	_rect(0, LOWER_ROAD + LOWER_DEPTH - 10, STAIR_START + 7 * STAIR_WIDTH, 10, Color("#2b2320"))

func _build_stair_rail() -> void:
	var rail := Line2D.new()
	rail.points = PackedVector2Array([Vector2(STAIR_START - 12, 274), Vector2(STAIR_START + 552, 625)])
	rail.width = 7
	rail.default_color = Color("#f7c248")
	add_child(rail)
	for step in range(8):
		var x := STAIR_START + step * STAIR_WIDTH
		var y := TOP_ROAD + step * 50.0 + 14.0
		_rect(x + 4, y - 42, 5, 42, Color("#252b36"))

func _build_scenery() -> void:
	_grounded_lower_prop("res://assets/environments/street/streetlight-grounded.png", 1570, 1.0)
	_grounded_lower_prop("res://assets/environments/street/tree-grounded.png", 2010, .85)
	_grounded_lower_prop("res://assets/environments/street/streetlight-grounded.png", 3060, .82)

func _build_shop() -> void:
	# Upgraded bazaar shopfront matching Street 06's lower bazaar stalls.
	GameFX.prop(self, "res://assets/environments/street/props/bazaar_shop_a.png", 118, TOP_ROAD + 4.0, 0.90)
	_label("SHOP", 58, TOP_ROAD - 169, 120, 18, Color("#19242c"))
	_rect(64, TOP_ROAD - 116, 108, 116, Color("#2b4d58"))
	shop_shutter.position = Vector2(66, TOP_ROAD - 114)
	_rect(0, 0, 104, 110, Color("#a5aa9f"), shop_shutter)
	for y in range(8, 104, 15):
		_rect(4, y, 96, 5, Color("#53616a"), shop_shutter)
	add_child(shop_shutter)
	shop_arrow = _label("", 207, TOP_ROAD - 145, 144, 18, Color("#fff1ae"))
	shop_door.collision_layer = 0
	shop_door.position = Vector2(118, TOP_ROAD - 50)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(46, 76)
	shape.shape = bounds
	shop_door.add_child(shape)
	shop_door.body_entered.connect(_on_shop_contact)
	add_child(shop_door)

func _on_shop_contact(body: Node2D) -> void:
	if body != player or not shop_unlocked or player.dying or player.entering or player.finished:
		return
	_enter_shop.call_deferred()

func _enter_shop() -> void:
	# The shop exits well beyond the mirror, at a separate waiting space before
	# the approaching auto. Its warm flash distinguishes it from the mirror.
	player.spawn = Vector2(2520, LOWER_WALK_Y)
	player.respawn()
	checkpoint_reached = true
	_reset_taxi()
	warp_flash.color = Color(1.0, .84, .48, .45)
	GameFX.play(self, "mirror_warp", -3.0, 1.15)

func _build_cart() -> void:
	cart.collision_layer = 0
	cart.z_index = 2
	cart.position = Vector2(CART_START, TOP_WALK_Y)
	cart.body_entered.connect(_on_cart_contact)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(112, 94)
	shape.shape = bounds
	shape.position.y = -52
	cart.add_child(shape)
	# A timber frame, woven crates, vegetables, handles and turning wheels
	# make the thela read as a handcart at the game's wide camera zoom.
	_rect(-65, -68, 130, 9, Color("#202630"), cart)
	_rect(-57, -85, 114, 22, Color("#8c5239"), cart)
	_rect(-52, -81, 104, 14, Color("#c58a54"), cart)
	for x in [-45, -12, 21]:
		_rect(x, -105, 29, 20, Color("#202630"), cart)
		_rect(x + 3, -102, 23, 16, Color("#bb8052"), cart)
		for slat in range(2):
			_rect(x + 6 + slat * 10, -100, 2, 12, Color("#e6b77a"), cart)
		_rect(x + 4, -109, 20, 9, Color("#5f9d53"), cart)
		_rect(x + 9, -115, 10, 7, Color("#7bbd62"), cart)
	_rect(-61, -60, 122, 12, Color("#202630"), cart)
	_rect(-54, -58, 108, 8, Color("#d49b5e"), cart)
	GameFX.ground_shadow(cart, 58.0, 7.0, 0.0)
	for x in [-39, 34]:
		var wheel := Node2D.new()
		wheel.position = Vector2(x, -21)
		var wsp := Sprite2D.new()
		wsp.texture = preload("res://assets/environments/street/props/spoked_wheel.png")
		wsp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		wsp.scale = Vector2.ONE * 0.90
		wheel.add_child(wsp)
		cart.add_child(wheel)
		cart_wheels.append(wheel)
	_rect(58, -81, 30, 7, Color("#202630"), cart)
	_rect(83, -84, 8, 9, Color("#d49b5e"), cart)
	_rect(-65, -82, 8, 50, Color("#202630"), cart)
	_rect(57, -82, 8, 50, Color("#202630"), cart)
	add_child(cart)

func _update_cart(delta: float) -> void:
	match cart_phase:
		0:
			if player.position.x >= 395 and player.position.y < TOP_ROAD + 80:
				cart_phase = 1
				cart_timer = .58 if retry_clues.has("cart") else .3
		1:
			cart_timer -= delta
			if cart_timer <= 0:
				cart_phase = 2
				GameFX.play(self, "roll", -4)
		2:
			cart.position.x = move_toward(cart.position.x, 520, 190 * delta)
			if cart.position.x <= 520:
				cart_phase = 3
				cart_timer = .85 if retry_clues.has("cart") else .45
		3:
			cart_timer -= delta
			if cart_timer <= 0:
				cart_phase = 4
				GameFX.play(self, "roll", -4, 1.28)
		4:
			cart.position.x = move_toward(cart.position.x, 850, 315 * delta)
			if cart.position.x >= 850:
				cart_phase = 5
				cart.hide()
	if cart_phase in [2, 4]:
		for wheel in cart_wheels:
			wheel.rotation += delta * 9.0

func _on_cart_contact(body: Node2D) -> void:
	if body == player and cart_phase != 5 and not player.dying and not player.entering and not player.finished:
		_miss("cart",Vector2(416,TOP_WALK_Y),"Thela wins this round!")

func _reset_cart() -> void:
	cart_phase = 0
	cart_timer = 0
	cart.position = Vector2(CART_START, TOP_WALK_Y)
	cart.show()
	for wheel in cart_wheels:
		wheel.rotation = 0

func _build_signboard() -> void:
	# The billboard stands on two posts planted in the road. Its panel comes
	# loose when approached; there is no advance symbol or warning callout.
	for post_x in [SIGN_X - 65, SIGN_X + 57]:
		_rect(post_x - 4, LOWER_ROAD - 221, 14, 221, Color("#202630"))
		_rect(post_x, LOWER_ROAD - 210, 5, 202, Color("#81746b"))
		_rect(post_x - 10, LOWER_ROAD - 12, 26, 12, Color("#202630"))
	signboard.collision_layer = 0
	signboard.position = Vector2(SIGN_X, LOWER_ROAD - 187)
	signboard.body_entered.connect(_on_sign_contact)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(152, 76)
	shape.shape = bounds
	signboard.add_child(shape)
	_rect(-85, -45, 170, 90, Color("#202630"), signboard)
	_rect(-78, -38, 156, 76, Color("#f7c248"), signboard)
	_rect(-71, -31, 142, 62, Color("#f5d378"), signboard)
	_rect(-67, -27, 24, 54, Color("#d76c4c"), signboard)
	_rect(43, -27, 24, 54, Color("#4f8d94"), signboard)
	_rect(-62, -20, 13, 13, Color("#f2bb81"), signboard)
	_rect(49, 0, 12, 17, Color("#f2bb81"), signboard)
	var caption := Label.new()
	caption.text = "BAZAAR"
	caption.position = Vector2(-42, -17)
	caption.size = Vector2(84, 36)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.add_theme_font_size_override("font_size", 17)
	caption.add_theme_color_override("font_color", Color("#242535"))
	signboard.add_child(caption)
	add_child(signboard)

func _update_signboard(delta: float) -> void:
	match sign_phase:
		0:
			if player.position.x >= SIGN_TRIGGER and player.position.y > TOP_ROAD + 200:
				sign_phase = 1
				sign_timer = 0
		1:
			sign_timer = minf(sign_timer + delta, .3)
			var fall := sign_timer / .3
			signboard.position.y = lerpf(LOWER_ROAD - 187, LOWER_WALK_Y - 44, fall * fall)
			signboard.rotation = .18 * fall
			if sign_timer >= .3:
				sign_phase = 2
				sign_timer = 1.8 if retry_clues.has("sign") else 1.15
				GameFX.play(self, "slap_thud", -3.0)
				GameFX.shake(camera, 7.0, 0.2)
				GameFX.burst_dust(self, Vector2(SIGN_X, LOWER_WALK_Y), Color("#e6d4b3"), 10, 4)
		2:
			sign_timer -= delta
			if sign_timer <= 0:
				sign_phase = 3
				sign_timer = 0
		3:
			sign_timer = minf(sign_timer + delta, .4)
			var clear := sign_timer / .4
			signboard.position = Vector2(SIGN_X + 140 * clear, LOWER_WALK_Y - 44 + 110 * clear)
			signboard.modulate.a = 1.0 - clear
			if sign_timer >= .4:
				sign_phase = 4
				signboard.hide()

func _on_sign_contact(body: Node2D) -> void:
	if body == player and sign_phase in [1, 2] and not player.dying and not player.entering and not player.finished:
		_miss("sign",Vector2(1610,LOWER_WALK_Y),"Special offer: bonk!")

func _reset_signboard() -> void:
	sign_phase = 0
	sign_timer = 0
	signboard.position = Vector2(SIGN_X, LOWER_ROAD - 187)
	signboard.rotation = 0
	signboard.modulate.a = 1.0
	signboard.show()

func _build_bazaar() -> void:
	# Two small shopfronts share the pavement, but their shutters alternate.
	# The clear space between them lets the player stop and read the rhythm.
	for index in range(2):
		var x := BAZAAR_START + index * 255.0
		var tex_path := "res://assets/environments/street/props/bazaar_shop_a.png" if index == 0 else "res://assets/environments/street/props/bazaar_shop_b.png"
		GameFX.prop(self, tex_path, x + 88, LOWER_ROAD + 2.0, 1.08)
		_label("SPICES" if index == 0 else "TAILOR", x + 17, LOWER_ROAD - 205, 142, 18, Color("#19242c"))
		var shutter := Area2D.new()
		shutter.collision_layer = 0
		shutter.z_index = 2
		shutter.position = Vector2(x + 88, LOWER_WALK_Y - 55)
		shutter.body_entered.connect(_on_bazaar_shutter_contact.bind(index))
		var shape := CollisionShape2D.new()
		var bounds := RectangleShape2D.new()
		bounds.size = Vector2(100, 108)
		shape.shape = bounds
		shutter.add_child(shape)
		var panel := Sprite2D.new()
		panel.texture = preload("res://assets/environments/street/props/shutter.svg")
		shutter.add_child(panel)
		add_child(shutter)
		bazaar_shutters.append(shutter)
		var lamp := ColorRect.new()
		_rect(x + 56, LOWER_ROAD - 245, 64, 24, Color("#152138"))
		lamp.position = Vector2(x + 60, LOWER_ROAD - 241)
		lamp.size = Vector2(56, 16)
		lamp.color = Color("#e56d4f")
		add_child(lamp)
		bazaar_lamps.append(lamp)
	GameFX.add_anchored_bunting(self, BAZAAR_START + 170, BAZAAR_START + 255, LOWER_ROAD - 216, LOWER_ROAD, false, false)
	GameFX.prop(self, "res://assets/environments/street/props/wood_crate.png", BAZAAR_START + 218, LOWER_ROAD + 2.0, 0.9)

func _update_bazaar(delta: float) -> void:
	bazaar_clock = fmod(bazaar_clock + delta, 4.4)
	for index in range(bazaar_shutters.size()):
		var offset := .74 if retry_clues.has("shutter_%d" % index) else 0.0
		var clock := fmod(bazaar_clock + index * 2.2 + offset, 4.4)
		var raised := 0.0
		if clock >= .7 and clock < 1.1:
			raised = smoothstep(.7, 1.1, clock)
		elif clock >= 1.1 and clock < 3.1:
			raised = 1.0
		elif clock >= 3.1 and clock < 3.5:
			raised = 1.0 - smoothstep(3.1, 3.5, clock)
		if (clock >= .7 and clock - delta < .7) or (clock >= 3.1 and clock - delta < 3.1):
			GameFX.nearby(player, bazaar_shutters[index].position.x, "shutter", -5, 1.25 if clock < 1 else .9)
		bazaar_shutters[index].position.y = LOWER_WALK_Y - 55 - 108 * raised
		bazaar_lamps[index].color = Color("#57ca8e") if raised > .94 else Color("#e56d4f")
		if raised > .94 and clock > 2.6:
			bazaar_lamps[index].color = Color("#f7c248")

func _on_bazaar_shutter_contact(body: Node2D, index: int) -> void:
	if body == player and bazaar_shutters[index].position.y > LOWER_WALK_Y - 150 and not player.dying and not player.entering and not player.finished:
		_miss("shutter_%d" % index,Vector2(bazaar_shutters[index].position.x-92,LOWER_WALK_Y),"Closed for lunch!")

func _grounded_lower_prop(path: String, x: float, factor: float) -> void:
	var prop := Sprite2D.new()
	prop.texture = load(path)
	prop.centered = false
	prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.scale = Vector2.ONE * factor
	prop.position = Vector2(x - prop.texture.get_width() * factor / 2, LOWER_ROAD - prop.texture.get_height() * factor)
	add_child(prop)

func _build_mirror() -> void:
	# Borrow the real exit's silhouette. The false door folds to reveal the mirror.
	mirror_disguise.position = Vector2(MIRROR_X, LOWER_ROAD)
	mirror_disguise.z_index = 1
	add_child(mirror_disguise)
	GameFX.prop(mirror_disguise, "res://assets/environments/street/props/exit_door.png", 0, 2, .86)
	GameFX.make_pill_label(mirror_disguise, "EXIT", -46, -157, 92, 30, 17, Color("#19242c"), Color("#ffc449"))
	# The frame is drawn with the same hard-edged street colors. Its reflection
	# and highlight make it readable even after the surprise has happened.
	mirror.collision_layer = 0
	mirror.z_index = 2
	mirror.position = Vector2(MIRROR_X, LOWER_WALK_Y - 110)
	mirror.scale = Vector2.ONE * 0.25
	mirror.modulate.a = 0.0
	mirror.body_entered.connect(_on_mirror_contact)
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(48, 70)
	mirror_shape.shape = bounds
	mirror_shape.position.y = -44
	mirror_shape.disabled = true
	mirror.add_child(mirror_shape)
	_rect(-42, -8, 84, 8, Color("#202630"), mirror)
	_rect(-36, -108, 72, 100, Color("#202630"), mirror)
	_rect(-30, -102, 60, 88, Color("#f7c248"), mirror)
	_rect(-24, -96, 48, 76, Color("#315a69"), mirror)
	_rect(-20, -92, 40, 67, Color("#75a6aa"), mirror)
	_rect(-15, -85, 9, 28, Color("#bfe3df"), mirror)
	_rect(3, -90, 5, 20, Color("#bfe3df"), mirror)
	_rect(-11, -73, 22, 9, Color("#202630"), mirror)
	_rect(-8, -64, 16, 16, Color("#d9a078"), mirror)
	_rect(-5, -58, 2, 3, Color("#202630"), mirror)
	_rect(3, -58, 2, 3, Color("#202630"), mirror)
	_rect(-14, -47, 28, 17, Color("#2872a0"), mirror)
	_rect(-17, -44, 4, 10, Color("#d9a078"), mirror)
	_rect(13, -44, 4, 10, Color("#d9a078"), mirror)
	_rect(-10, -30, 7, 7, Color("#252b36"), mirror)
	_rect(3, -30, 7, 7, Color("#252b36"), mirror)
	_rect(-37, -113, 74, 7, Color("#f9d878"), mirror)
	add_child(mirror)
	mirror.hide()

func _update_mirror(delta: float) -> void:
	if mirror_used:
		return
	if not mirror_revealed and player.position.x >= MIRROR_REVEAL_X and player.position.y > TOP_ROAD + 200 and player.is_on_floor():
		mirror_revealed = true
		mirror.show()
		GameFX.play(self,"mirror_warp",-9,1.45)
	if not mirror_revealed or mirror_ready:
		return
	mirror_appear_time = minf(mirror_appear_time + delta, MIRROR_APPEAR_SECONDS)
	var progress := mirror_appear_time / MIRROR_APPEAR_SECONDS
	mirror_disguise.scale.x = maxf(.01, 1.0 - progress*2.0)
	mirror_disguise.visible = progress < .5
	var pop := 1.0 - pow(1.0 - progress, 3.0)
	mirror.position.y = LOWER_WALK_Y - 110 * (1.0 - pop)
	mirror.scale = Vector2.ONE * lerpf(0.25, 1.0, pop)
	mirror.modulate.a = progress
	if mirror_appear_time >= MIRROR_APPEAR_SECONDS:
		mirror_ready = true
		mirror_shape.set_deferred("disabled", false)

func _on_mirror_contact(body: Node2D) -> void:
	if body != player or mirror_used or not mirror_ready or mirror_teleport_pending or player.dying or player.entering or player.finished:
		return
	mirror_teleport_pending = true
	_complete_mirror_teleport.call_deferred()

func _complete_mirror_teleport() -> void:
	# The mirror returns to the upper starting lane once. Hide it after use so
	# the later shop connection cannot look like a return to the same spot.
	checkpoint_reached = false
	mirror_used = true
	shop_unlocked = true
	shop_arrow.text = "← SHORTCUT"
	shop_arrow.add_theme_color_override("font_outline_color", Color("#1c2028"))
	shop_arrow.add_theme_constant_override("outline_size", 5)
	player.spawn = STREET_START
	player.respawn()
	camera.position = Vector2(850, 370)
	mirror_ready = false
	mirror_disguise.hide()
	mirror.hide()
	mirror_shape.set_deferred("disabled", true)
	_reset_taxi()
	helper_time = 0.0
	message.hide()
	message.text = ""
	warp_flash.color = Color(.72, .95, 1.0, .55)
	GameFX.play(self, "mirror_warp", -2.5)
	GameFX.shake(camera, 5.0, 0.14)
	mirror_teleport_pending = false

func _build_taxi() -> void:
	taxi.collision_layer = 0
	taxi.z_index = 2
	taxi.position = Vector2(TAXI_START, LOWER_WALK_Y)
	taxi.body_entered.connect(_on_taxi_contact)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(128, 88)
	shape.shape = bounds
	shape.position.y = -44
	taxi.add_child(shape)
	taxi_art.texture = AUTO_TEX
	taxi_art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	taxi_art.scale = Vector2.ONE * 0.92
	taxi_art.position.y = -taxi_art.texture.get_height() * 0.46 + 2.0
	taxi_art.flip_h = false
	GameFX.ground_shadow(taxi, 66.0, 8.0, 0.0)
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
	taxi.position = Vector2(TAXI_START, LOWER_WALK_Y)
	taxi.scale = Vector2.ONE
	taxi.show()
	taxi_callout.text = ""
	taxi_art.flip_h = false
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
		GameFX.play(self, "boing", -2.5)

func _physics_process(delta: float) -> void:
	if warp_flash.color.a > 0.0:
		warp_flash.color.a = maxf(0.0, warp_flash.color.a - 1.8 * delta)
	if pause_open:
		return
	_follow_camera(player.position.x + 130)
	if mirror_teleport_pending or player.dying or player.entering or player.finished:
		return
	if _tick_extras(delta):
		return
	shop_shutter.position.y = move_toward(shop_shutter.position.y, TOP_ROAD - (142 if shop_unlocked else 99), 180 * delta)
	var shop_open_amount := clampf((TOP_ROAD - 99 - shop_shutter.position.y) / 43.0, 0, 1)
	shop_shutter.scale.y = lerpf(1.0, .15, shop_open_amount)
	if not checkpoint_reached and player.position.x >= 1530 and player.is_on_floor() and player.position.y > TOP_ROAD + 200:
		checkpoint_reached = true
		player.spawn = Vector2(1530, LOWER_WALK_Y)
	if checkpoint_reached and player.spawn.x < 2520 and player.position.x >= 2520 and player.is_on_floor():
		player.spawn = Vector2(2520, LOWER_WALK_Y)
	if not bazaar_checkpoint and player.position.x >= BAZAAR_START - 70 and player.is_on_floor():
		bazaar_checkpoint = true
		player.spawn = Vector2(BAZAAR_START - 90, LOWER_WALK_Y)
	_update_cart(delta)
	_update_signboard(delta)
	_update_mirror(delta)
	_update_taxi(delta)
	_update_bazaar(delta)

func _update_taxi(delta: float) -> void:
	if taxi_phase == TaxiPhase.PARKED and player.position.x >= TAXI_TRIGGER and player.is_on_floor():
		taxi_phase = TaxiPhase.WARNING
		taxi_timer = .38 if retry_clues.has("taxi") else .7
		taxi_callout.text = "BEEP!" if retry_clues.has("taxi") else ""
		GameFX.play(self, "auto_horn", -2.5)
	elif taxi_phase in [TaxiPhase.WARNING, TaxiPhase.WAIT]:
		taxi_timer -= delta
		if taxi_phase == TaxiPhase.WAIT and retry_clues.has("taxi"):
			# Turn to leave, then inch back toward anyone who rushed in.
			var feint := 1.25 - taxi_timer
			taxi_art.flip_h = feint < .5
			taxi.position.x = TAXI_STOP + 108 * (smoothstep(0,.45,feint) - smoothstep(.5,.92,feint))
		if taxi_timer <= 0:
			if taxi_phase == TaxiPhase.WARNING:
				taxi_phase = TaxiPhase.APPROACH
			else:
				taxi_phase = TaxiPhase.LEAVE
				taxi_art.flip_h = true
				taxi_callout.text = ""
	elif taxi_phase == TaxiPhase.APPROACH:
		taxi.position.x = move_toward(taxi.position.x, TAXI_STOP, 300 * delta)
		if taxi.position.x <= TAXI_STOP:
			taxi_phase = TaxiPhase.WAIT
			taxi_timer = 1.25 if retry_clues.has("taxi") else .65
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
	taxi_callout.position.y = LOWER_WALK_Y - 118 * taxi.scale.x - 70

func _on_taxi_contact(body: Node2D) -> void:
	if body == player and taxi_phase != TaxiPhase.DONE and not player.dying and not player.entering and not player.finished:
		var hint := "Surprise XL auto!" if taxi_sprung else "No meter, no mercy!"
		_miss("taxi",Vector2(2770,LOWER_WALK_Y),hint)

func _on_fall() -> void:
	_start_death("Stairs > shoes.", "fall")

func _retry() -> void:
	_begin_retry()
	_reset_taxi()
	_reset_cart()
	_reset_signboard()
	bazaar_clock = 0.0
	player.respawn()
	if bazaar_checkpoint:
		taxi_phase = TaxiPhase.DONE
		taxi.hide()

func _finish() -> void:
	_record_clear()
	Chapters.play(self, street_number + 1)
