extends "res://scripts/main.gd"
## Chapter 2. Each room has a separate route, but uses the street player's
## exact movement, controls, retries, sound system and local records.
const Art = preload("res://scripts/rail_art.gd")
const Traps = preload("res://scripts/rail_traps.gd")
const WIDTHS := [2600, 2980, 1280, 2350, 2370, 3290, 3360, 3520, 4110, 4280]
const TICKETS := [
	Vector2(903, 290), Vector2(1860, 250), Vector2(520, 178),
	Vector2(1930, 405), Vector2(1270, 194), Vector2(2760, 450),
	Vector2(1870, 203), Vector2(1680, 315), Vector2(2190, 445), Vector2(3570, 423)
]
# Build a list of takeoffs from the actual platform bodies, in route order.
# A missed landing belongs to the crossing the feet left, even after air drift.
var route: Array[PhysicsBody2D] = []
var crossings: Array[Dictionary] = []
var last_floor: PhysicsBody2D
var broken_underfoot := -1
var missed_switch := -1
var fan_origins: Array[Vector2] = []
var shadow_ticks := 0
var width: int
## New platform at the end, before the coach. See guests.gd.
var more := 0
var clock := 0.0
var train: Node2D
var destination: Vector2
var coach: Node2D
var door_label: Label
var fans: Array[Node2D] = []
var hanger: Line2D
var moving: AnimatableBody2D
var motion_time := -1.0
var stair_seen := false
var board: Label
var bank := 0
var switches: Array[Dictionary] = []
var upper_reached := false
var bags: Array[Node2D] = []
var jump_lights: Array[ColorRect] = []
var stamped := false
var return_fan: Node2D
var echo: Sprite2D
var history: Array[Dictionary] = []
var sleepers: Array[Traps.Sleeper] = []
var trolleys: Array[Traps.Trolley] = []
var scanners: Array[Traps.Scanner] = []
var departing := false
const TRAIN_START := 3280.0

func _ready() -> void:
	more = Guests.EXTRA.get(street_number, 0)
	width = WIDTHS[street_number - 11] + more
	sky_sprite = GameFX.add_sky_backdrop(self, Color.WHITE, 10)
	sky_sprite.modulate = [Color("#8587a7"), Color("#6e85ac"), Color("#617d8f"),
		Color("#997d95"), Color("#737ca6"), Color("#ae8091"), Color("#bb927e"),
		Color("#739ab7"), Color("#575789"), Color("#bb7c93")][street_number - 11]
	_art(Art.Part.HALL, Vector2(-430, 0), width + 860)
	train = _art(Art.Part.VAN, Vector2(-448,481), width + 1344, Color("#276179"))
	train.modulate = Color("#8793aa")
	train.z_index = -2
	player.position = Vector2(150, 600)
	match street_number:
		11: _footbridge()
		12: _flip_steps()
		13: _parcel_lift()
		14: _left_luggage()
		15: _shuffle()
		16: _shadow_seat()
		17: _loose_sleepers()
		18: _shunting_yard()
		19: _signal_sweep()
		20: _last_local()
	_build_crossings()
	player.level_width = width
	player.exit_x = width + 1000
	player.fall_y = 699
	player.z_index = 5
	player.replay_on_jump = false
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.jumped.connect(_jump)
	player.exited.connect(_finish)
	add_child(player)
	camera.position = Vector2(640,360)
	add_child(camera)
	_start_street(street_number, TICKETS[street_number - 11])

func _art(kind: Art.Part, pos: Vector2, span := 0, tint := Art.MINT) -> Node2D:
	var piece := Art.new(kind, span, tint)
	piece.position = pos
	add_child(piece)
	return piece

func _deck(x: int, y: int, span: int, tint := Art.MINT, movable := false) -> PhysicsBody2D:
	var body: PhysicsBody2D
	if movable:
		moving = AnimatableBody2D.new()
		body = moving
	else:
		body = StaticBody2D.new()
	body.position = Vector2(x,y)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(span, 42)
	shape.position = bounds.size * .5
	shape.shape = bounds
	shape.one_way_collision = true
	body.add_child(shape)
	body.add_child(Art.new(Art.Part.DECK, span, tint))
	add_child(body)
	route.append(body)
	return body

func _sign(title: String, x: int, y: int, span := 172) -> Label:
	var label := GameFX.make_pill_label(self, title, x - span/2.0, y, span, 36, 19, Art.GOLD, Art.INK)
	label.get_parent().z_index = 1
	return label

func _door(x: int, y: int, left := false) -> void:
	destination = Vector2(x,y)
	coach = _art(Art.Part.EXPRESS if street_number == 20 else Art.Part.COACH, destination)
	if left:
		coach.scale.x = -1
	door_label = _label("BOARD", x-56, y-159, 112, 18, Art.INK)

func _fan(x: int, y: int) -> Node2D:
	var fan := _art(Art.Part.FAN, Vector2(x,y))
	fan.z_index = 2
	if street_number in [11,16]:
		hanger = Line2D.new()
		hanger.points = PackedVector2Array([Vector2(x,120),fan.position])
		hanger.default_color = Art.INK
		hanger.width = 12
		add_child(hanger)
	fan_origins.append(fan.position)
	fans.append(fan)
	return fan

func _stairs() -> void:
	_deck(0,600,340,Art.GOLD)
	for i in range(3):
		_deck(410 + i*240,520 - i*80,175,Art.MINT,street_number == 11 and i == 2)
	_deck(1130,280,300,Art.GOLD)

func _descent() -> void:
	for i in range(3):
		_deck(1510 + 240*i,360 + 80*i,160)

func _flight(left: int, top: int, up := false) -> void:
	# Sixteen 20px risers, each a one-way tread. Running down is continuous.
	# Open underneath so the return trip can pass below the footbridge.
	var rail := Line2D.new()
	var start := top + (320 if up else 0)
	var rise := -20 if up else 20
	rail.points = PackedVector2Array([Vector2(left,start-46),Vector2(left+800,start-46+16*rise)])
	rail.width = 6
	rail.default_color = Art.GOLD
	rail.z_index = -1
	add_child(rail)
	for i in range(16):
		var x := left + i * 50
		var y := start + (i + 1) * rise
		_rect(x,y-66 if not up else y-28,5,66 if not up else 28,Art.STEEL)
		_deck(x,y,50,Art.IVORY if i % 4 else Art.GOLD)

func _footbridge() -> void:
	_stairs()
	_descent()
	_deck(2230,600,370 + more,Art.GOLD)
	_door(2470 + more,600)
	board = _sign("EXPRESS ↑",978,530)
	_fan(1800,224)

func _flip_steps() -> void:
	_deck(0,600,340,Art.GOLD)
	for i in range(3):
		_flip_deck(410 + i*240,520 - i*80,1 - i%2)
	_deck(1130,280,350,Art.GOLD)
	_sign("PF 3",1305,336)
	for i in range(3):
		_flip_deck(1650 + i*320,360 + i*80,i%2)
	_deck(2610,600,370 + more,Art.GOLD)
	_door(2850 + more,600)
	_set_bank(0)

func _flip_deck(x: int, y: int, colour: int) -> void:
	var tint := Art.MINT if colour else Color("#ff87ce")
	var deck := _deck(x,y,184,tint)
	var marker := _sign("A" if colour else "B", x+92,y+7,90)
	marker.add_theme_color_override("font_color", tint)
	switches.append({"deck":deck, "colour":colour, "marker":marker})

func _set_bank(next: int) -> void:
	bank = next
	for slot in switches:
		var live: bool = slot.colour == bank
		slot.deck.get_child(0).set_deferred("disabled", not live)
		slot.deck.modulate.a = 1.0 if live else .32
		var letter := "A" if slot.colour else "B"
		slot.marker.text = letter + ("  ON" if live else "  OFF")

func _parcel_lift() -> void:
	_deck(0,600,1020)
	_deck(0,320,1020,Art.GOLD)
	_fan(580,561)
	_fan(520,281)
	_door(128,320,true)
	for x in [1050,1200]:
		_rect(x,125,10,482,Art.INK)
		_rect(x+2,128,3,468,Art.STEEL)
	_art(Art.Part.MOTOR, Vector2(1128,161))
	_deck(1020,600,222,Art.GOLD,true)
	board = _sign("LIFT ↑",1128,175)
	_sign("←  BOARD",758,385)

func _left_luggage() -> void:
	player.position = Vector2(130,310)
	_deck(0,310,310,Art.GOLD)
	_deck(425,390,500)
	_deck(1040,470,500,Art.GOLD)
	_deck(1655,550,695 + more)
	for pos in [Vector2(462,390), Vector2(1112,470)]:
		var light := ColorRect.new()
		light.size = Vector2(48,10)
		light.position = pos - light.size * .5
		light.z_index = 2
		add_child(light)
		light.hide()
		jump_lights.append(light)
	for x in [675,1360]:
		var pivot := Node2D.new()
		pivot.position = Vector2(x,120)
		add_child(pivot)
		var length := 232 if x == 675 else 312
		_rect(-4,0,8,length,Art.INK,pivot)
		_rect(-2,0,3,length,Color("#a6ac97"),pivot)
		var bag := Art.new(Art.Part.BAG)
		bag.position.y = length
		pivot.add_child(bag)
		_art(Art.Part.MOTOR, pivot.position + Vector2(0,28))
		bags.append(bag)
	_fan(1930,511)
	_door(2210 + more,550)

func _shuffle() -> void:
	player.position.x = 270
	_deck(0,600,2260,Art.GOLD)
	_door(115,600,true)
	door_label.text = "PF 2"
	_flight(360,280,true)
	_deck(1160,280,350,Art.GOLD)
	_flight(1510,280)
	_deck(2310,600,60)
	_rect(1410,200,44,80,Art.INK)
	_rect(1416,206,32,22,Art.MINT)
	board = _sign("PF 5   •   STAMP",1418,161,190)
	_sign("PF 5  ↗",328,392)
	return_fan = _fan(1120,561)
	return_fan.hide()

func _shadow_seat() -> void:
	_stairs()
	_flight(1430,280)
	_fan(1910,299)
	_deck(2230,600,442,Art.GOLD)
	_deck(2850,600,440 + more)
	_door(3150 + more,600)
	_make_echo()
	board = _sign("SEAT 01",1270,360)
	_sign("NEXT COACH",2480,449)

func _make_echo() -> void:
	echo = Sprite2D.new()
	echo.texture = Cast.texture()
	echo.region_enabled = true
	echo.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	echo.modulate = Color("#ff487ccc")
	echo.z_index = 4
	echo.hide()
	add_child(echo)

func _sleeper(x: int, y: int) -> void:
	var sleeper := Traps.Sleeper.new(Vector2(x,y))
	sleeper.add_to_group("timber")
	route.append(sleeper)
	sleepers.append(sleeper)
	add_child(sleeper)

func _loose_sleepers() -> void:
	_deck(0,600,340,Art.GOLD)
	for i in range(3):
		_sleeper(410+i*240,520-i*80)
	_deck(1130,280,350,Art.GOLD)
	_sign("PF 4",1305,350)
	for i in range(3):
		_sleeper(1610+i*320,360+i*80)
	_deck(2570,600,790 + more,Art.GOLD)
	_fan(2920,561)
	_door(3200 + more,600)

func _trolley(start: int, end: int, y: int, reversed: bool) -> void:
	for x in range(start,end+250,48):
		_rect(x,y+51,14,33,Art.INK)
		_rect(x+3,y+54,4,26,Art.STEEL)
	_rect(start,y+62,end-start+260,12,Art.INK)
	_rect(start,y+62,end-start+260,4,Art.IVORY)
	for x in [start,end+250]:
		_rect(x,y+40,10,32,Art.GOLD)
	var car := Traps.Trolley.new(Vector2(start,y),end,reversed)
	route.append(car)
	trolleys.append(car)
	add_child(car)

func _shunting_yard() -> void:
	_deck(0,600,320,Art.GOLD)
	_trolley(380,990,540,false)
	_deck(1290,470,280,Art.GOLD)
	_sign("CAR 02",1430,300,242)
	_trolley(1630,2420,400,true)
	_deck(2720,330,800 + more,Art.GOLD)
	_fan(3090,291)
	_door(3370 + more,330)

func _signal_sweep() -> void:
	_deck(0,600,1110)
	_deck(1270,600,870,Art.GOLD)
	_deck(2300,600,900)
	_deck(3360,600,750 + more,Art.GOLD)
	for x in [920,1990,3070]:
		var post := Traps.Scanner.new(Vector2(x,600),1 if x == 920 else 2)
		scanners.append(post)
		add_child(post)
	_sign("SIGNAL 01",600,255,208)
	_sign("SIGNAL 02",1650,255,208)
	_fan(3640,561)
	_door(3970 + more,600)

func _last_local() -> void:
	# Keep the train in front of station pillars but behind the platform edges.
	_door(int(TRAIN_START),600)
	_deck(0,600,390,Art.GOLD)
	for i in range(3):
		_sleeper(465+245*i,520-80*i)
	_deck(1190,280,325,Art.GOLD)
	_sign("PF 6",1350,345)
	for i in range(3):
		_flip_deck(1670+i*320,360+i*80,1-i%2)
	_set_bank(0)
	_deck(2630,600,870,Art.GOLD)
	var far_deck := _deck(3670,600,610)
	_fan(3100,561)
	for edge in [3440,3670]:
		var parent: Node2D = far_deck if edge == 3670 else self
		var origin := Vector2(edge,600) - parent.position
		_rect(origin.x,origin.y,60,14,Art.INK,parent)
		for i in range(3):
			_rect(origin.x+20*i,origin.y,10,14,Art.GOLD,parent)
	board = _sign("LAST LOCAL",2820,315,206)
	_make_echo()

func _jump() -> void:
	if not switches.is_empty():
		_set_bank(1 - bank)
		GameFX.play(self,"phatak_ding",-10,1.3 if bank else .9)

func _physics_process(delta: float) -> void:
	if pause_open:
		return
	if player.finished:
		if story_time <= 0 and player.wants_jump():
			_open_browser(Chapters.chapter(street_number) + 1)
		return
	var x := player.position.x
	var y := player.position.y
	var returning := (street_number == 13 and y < 420) or (stamped and player.spawn.y > 500)
	var lead := -130.0 if returning else 130.0
	_follow_camera(x+lead)
	if player.dying or player.entering or _tick_extras(delta):
		return
	clock += delta
	train.position.x = -448 - fmod(clock * 37,448)
	var grounded := player.is_on_floor()
	_track_crossings(delta)
	if street_number in [11,12,16,17,20] and grounded and x >= 1130 and y < 285 and not upper_reached:
		upper_reached = true
		player.spawn = Vector2(1300 if street_number == 20 else 1240,280)
		history.clear()
		shadow_ticks = 0
	for i in sleepers.size():
		var sleeper := sleepers[i]
		if sleeper.tick(player,delta):
			if grounded and last_floor == sleeper:
				broken_underfoot = i
			GameFX.nearby(player, sleeper.position.x + 88, "crack", -4)
	match street_number:
		11: _express(delta)
		13: _lift(delta)
		14: _pendulums(delta)
		15: _validate_ticket()
		16: _chase()
		18:
			for car in trolleys:
				var old_x := car.position.x
				var was_kicked := car.kicked
				car.tick(player,delta)
				if car.kicked and not was_kicked:
					GameFX.nearby(player, car.position.x + 130, "shunt", -4, 1.25)
				if not is_equal_approx(old_x, car.position.x):
					if car.position.x == car.limit or car.position.x == car.home.x:
						GameFX.nearby(player, car.position.x + 130, "shunt", -4, .86)
					elif floori(old_x / 140) != floori(car.position.x / 140):
						GameFX.nearby(player, car.position.x + 130, "roll", -8, 1.16)
			if grounded and x >= 1290 and x < 1570 and not upper_reached:
				upper_reached = true
				player.spawn = Vector2(1390,470)
			if grounded and x >= 2720 and player.spawn.x < 2820:
				player.spawn = Vector2(2820,330)
		19:
			if grounded and x >= 2300 and player.spawn.x < 2360:
				player.spawn = Vector2(2360,600)
			elif grounded and x >= 1270 and player.spawn.x < 1270:
				player.spawn = Vector2(1300,600)
			for i in scanners.size():
				var post := scanners[i]
				if post.position.x < player.spawn.x:
					continue
				var was_active := post.active
				if post.tick(player,delta):
					_miss("scan_%d" % i, post.position - Vector2(470,0),
						"Caught on duty!", "scan")
					return
				if post.active and not was_active:
					GameFX.play(self, "sweep", -7, .87)
		20:
			_departure(delta)
			_chase()
	if player.dying:
		return
	for i in fans.size():
		var fan := fans[i]
		fan.rotation += 4.5 * delta
		if not fan.visible:
			continue
		var overhead := street_number in [11,16]
		var reverse := street_number == 15 or (street_number == 13 and i == 1)
		var direction := -1 if reverse else 1
		var origin := fan_origins[i]
		var key := "fan_%d" % i
		if retry_clues.has(key) and absf(y-origin.y) < 190 and (x-origin.x)*direction >= -220:
			fan.position.x = move_toward(fan.position.x, origin.x + direction * 48, 165 * delta)
		if overhead:
			hanger.set_point_position(1, fan.position)
		var closest := Rect2(player.position - Vector2(16,76),Vector2(32,76))
		var contact := fan.position.clamp(closest.position,closest.end)
		if contact.distance_to(fan.position) < 37:
			var spot := origin + Vector2(-direction * 92, 39)
			if overhead:
				spot = Vector2(1580,360) if street_number == 11 else Vector2(1780,440)
			var hint := "Fresh haircut!" if overhead else "Too slow, breeze wins!"
			_miss(key, spot, hint, "fan", not overhead)
			return
	var can_board := street_number != 15 or stamped
	if street_number == 20:
		can_board = x >= route.back().position.x
	if can_board and grounded and absf(x-destination.x) < 38 and absf(y-destination.y) < 5:
		player.begin_door_entry(destination - Vector2(0,28))

func _departure(delta: float) -> void:
	if player.position.x >= 2630 and player.is_on_floor() and player.spawn.y < 500:
		player.spawn = Vector2(2740,600)
		history.clear()
		shadow_ticks = 0
	if not departing and player.position.x >= 2790:
		departing = true
		board.text = "DEPARTING →"
		GameFX.play(self,"tt_whistle")
		GameFX.play(self, "shunt", -6, .8)
	if departing:
		destination.x = minf(4090, destination.x + 175 * delta)
		coach.position = destination
		door_label.position.x = destination.x - 56

func _express(delta: float) -> void:
	if retry_clues.has("express"):
		# It stays down this time, but slides sideways as the player leaves step two.
		if player.position.x >= 750:
			if moving.position.x == 890:
				GameFX.nearby(player, 890, "shunt", -7, 1.3)
			moving.position.x = move_toward(moving.position.x, 950, 200 * delta)
		return
	if motion_time < 0 and player.position.x >= 654 and not stair_seen:
		motion_time = 0
		GameFX.play(self,"boing",-5)
	if motion_time < 0:
		return
	motion_time += delta
	var rise := smoothstep(0,.26,motion_time) * (1.0 - smoothstep(.95,1.38,motion_time))
	moving.position.y = 360 - 170 * rise
	board.text = "NON-STOP!" if rise > .05 else "AFTER YOU"
	if motion_time >= 1.4:
		stair_seen = true
		motion_time = -1

func _lift(delta: float) -> void:
	var p := player.position
	if not upper_reached and player.is_on_floor() and p.y < 325 and p.x < 940:
		upper_reached = true
		player.spawn = Vector2(846,320)
	if motion_time < 0:
		if player.is_on_floor() and p.x >= 1060 and p.y > 595:
			motion_time = 0
			GameFX.play(self, "shunt", -5)
		return
	var before := motion_time
	motion_time += delta
	var t := motion_time
	if (before < 1.98 and t >= 1.98) or (before < 5.6 and t >= 5.6):
		GameFX.nearby(player, moving.position.x + 110, "shunt", -6, .85)
	# The fake stop moves on a shaft miss. The real top and its dwell stay fixed.
	var first_rise := 82 if retry_clues.has("lift") else 125
	var lift_y := 600.0 - first_rise * smoothstep(.18,1.12,t) - (280-first_rise) * smoothstep(1.98,3.2,t)
	moving.position.y = lift_y + 280 * smoothstep(5.6,7.5,t)
	if before < 1.12 and t >= 1.12 or before < 3.2 and t >= 3.2:
		GameFX.play(self,"station_chime",-6)
	if t < 1.12: board.text = "↑"
	elif t < 1.98: board.text = "ARRIVED!"
	elif t < 3.2: board.text = "JUST KIDDING"
	elif t < 5.6: board.text = "←  NOW!"
	else: board.text = "↓"
	if t >= 7.6:
		board.text = "LIFT ↑"
		motion_time = -1

func _pendulums(delta: float) -> void:
	if player.is_on_floor() and player.position.x >= 1045 and not upper_reached:
		upper_reached = true
		player.spawn = Vector2(1060,470)
	for i in bags.size():
		var bag := bags[i]
		var pivot := bag.get_parent() as Node2D
		var speed := 2.0 if i == 0 else 2.35
		var key := "bag_%d" % i
		var angle := clock * speed + i * 1.9 + (1.65 if retry_clues.has(key) else 0.0)
		if floori(angle / PI) != floori((angle - delta * speed) / PI):
			GameFX.nearby(player, pivot.position.x, "swing", -7, 1.18)
		pivot.rotation = (1.04 if i == 0 else .81) * sin(angle)
		# Signal the jump that meets the bag at the bottom of its arc.
		var until_pass := fposmod(-angle, TAU) / speed
		jump_lights[i].color = Art.MINT if until_pass > .23 and until_pass < .50 else Art.CORAL
		bag.rotation = -pivot.rotation
		var offset := bag.global_position - (player.position - Vector2(0,38))
		if absf(offset.x) < 50 and absf(offset.y) < 63:
			var strip := jump_lights[i].position + jump_lights[i].size * .5
			_miss(key, strip - Vector2(0,26), "Heavy luggage!", "bag")
			return

func _validate_ticket() -> void:
	var p := player.position
	if stamped and p.x >= 2220 and player.is_on_floor() and p.y > 575:
		player.spawn = Vector2(2250,600)
	elif not stamped and player.is_on_floor() and p.x >= 1390 and p.y < 290:
		stamped = true
		board.text = "PF 2  ↓"
		door_label.text = "BOARD"
		return_fan.show()
		player.spawn = Vector2(1430,280)
		GameFX.play(self,"station_chime")
		_show_helper("Now PF 2!")
	elif not stamped and p.y > 590 and p.x >= 1100 and helper_time <= 0:
		_show_helper("Stamp at PF 5!")

func _chase() -> void:
	if history.is_empty() and player.position.x <= player.spawn.x + 28:
		echo.hide()
		return
	history.append({"pos":player.position,"rect":player.sprite.region_rect,"flip":player.sprite.flip_h})
	shadow_ticks += 1
	# On retry the copy starts late, then takes two recorded steps per tick.
	# Never skip ahead of the runner or advance a chase while paused.
	var lag := 78
	var key := "shadow_%d" % int(player.spawn.x)
	if retry_clues.has(key):
		lag = maxi(56, 92 - maxi(0, shadow_ticks - 116))
	if history.size() <= lag:
		echo.hide()
		return
	while history.size() > lag + 1:
		history.pop_front()
	var past: Dictionary = history.pop_front()
	echo.region_rect = past.rect
	echo.position = past.pos - Vector2(0,echo.region_rect.size.y * .3)
	echo.scale = Vector2.ONE * .6
	echo.flip_h = past.flip
	if not echo.visible:
		GameFX.play(self, "shadow", -11)
	echo.show()
	if player.position.distance_to(past.pos) < 35:
		_miss(key, player.spawn + Vector2(62,0), "Shadow beat you!", "shadow")

func _build_crossings() -> void:
	# The lift and trolley shafts have their own moving boundaries.
	if street_number in [13,18]:
		return
	for i in range(1, route.size()):
		# PF 5's upper stairs cross an uninterrupted lower deck. Only the
		# turnaround gap on the bottom floor can send the player down.
		if street_number == 15 and i != route.size() - 1:
			continue
		var source := route[0] if street_number == 15 else route[i-1]
		var target := route[i]
		var shape := source.get_child(0) as CollisionShape2D
		var edge := source.position.x + (shape.shape as RectangleShape2D).size.x
		if target.position.x <= edge:
			continue
		var key := "gap_%d" % int(edge)
		var panel: Control
		var shift := 42.0
		if target == moving:
			key = "express"
			shift = 0
		elif target is Traps.Sleeper:
			key = "timber_%d" % sleepers.find(target)
			shift = 0
		elif street_number in [14,15]:
			# The luggage landing strip and the narrow turnaround must stay usable.
			shift = -30.0
		elif int(edge) in [2672,3500]:
			shift = 52.0
		for j in switches.size():
			if switches[j].deck == target:
				key = "flip_%d" % j
				panel = switches[j].marker.get_parent()
				break
		crossings.append({"key":key, "source":source, "target":target, "home":target.position.x,
			"edge":edge, "shift":shift, "panel":panel, "moved":false})

func _reset_crossings() -> void:
	last_floor = null
	broken_underfoot = -1
	missed_switch = -1
	for gap in crossings:
		# Never slide the floor out from under an earned checkpoint.
		gap.moved = gap.home <= player.spawn.x
		_place_deck(gap, gap.home)

func _place_deck(gap: Dictionary, x: float) -> void:
	var body: PhysicsBody2D = gap.target
	if gap.panel:
		gap.panel.position.x += x - body.position.x
		if retry_clues.has(gap.key):
			retry_clues[gap.key].position.x = x + 92
	body.position.x = x

func _track_crossings(delta: float) -> void:
	if player.is_on_floor():
		broken_underfoot = -1
		missed_switch = -1
		for i in player.get_slide_collision_count():
			var hit := player.get_slide_collision(i)
			if hit.get_normal().y < -.7:
				last_floor = hit.get_collider()
				break
	elif missed_switch < 0 and player.velocity.y > 0:
		# Jumping straight up can turn off the very step we jumped from.
		for i in switches.size():
			var offset: Vector2 = player.position - switches[i].deck.position
			if switches[i].colour != bank and offset.y >= 0 and offset.y < 18 and offset.x >= -16 and offset.x <= 200:
				missed_switch = i
				break
	for gap in crossings:
		if gap.shift == 0 or not retry_clues.has(gap.key):
			continue
		var x: float = gap.target.position.x
		var goal: float = gap.home + gap.shift
		if gap.moved:
			continue
		if player.position.x >= gap.edge - 145:
			if x == gap.home:
				GameFX.nearby(player, gap.home, "shunt", -9, 1.4)
			_place_deck(gap, move_toward(x, goal, delta * 210))
			gap.moved = gap.target.position.x == goal
	# A changed landing can itself become the next takeoff.
	for gap in crossings:
		if retry_clues.has(gap.key) and (gap.key.begins_with("gap_") or gap.key == "express"):
			retry_clues[gap.key].position.x = _takeoff(gap).x

func _takeoff(gap: Dictionary) -> Vector2:
	var source: PhysicsBody2D = gap.source
	var shape := source.get_child(0) as CollisionShape2D
	var span := (shape.shape as RectangleShape2D).size.x
	return source.position + Vector2(span - 41, 0)

func _on_fall() -> void:
	if street_number == 13:
		_miss("lift", Vector2(960,600), "Wrong floor, sike!", "fall")
		return
	if street_number == 18:
		var idx := trolleys.find(last_floor)
		if idx < 0:
			idx = 1 if player.spawn.x >= 1290 else 0
		var spot := Vector2(260,600) if idx == 0 else Vector2(1490,470)
		_miss("car_%d" % idx, spot, "Reverse recoil!", "fall")
		return
	if broken_underfoot >= 0:
		_miss_timber(broken_underfoot)
		return
	if missed_switch >= 0:
		_miss_switch(missed_switch)
		return
	var crossing: Dictionary = {}
	for gap in crossings:
		if gap.source == last_floor:
			crossing = gap
			break
		if gap.edge <= player.position.x + 16:
			crossing = gap
	if crossing.is_empty() and crossings.is_empty():
		_start_death("Mind the gap!", "fall")
		return
	if crossing.is_empty():
		# Falling back off a landing can happen before a forward takeoff.
		crossing = crossings.front()
	var key: String = crossing.key
	var spot := _takeoff(crossing)
	if key == "express":
		_miss(key, spot, "Express? Nope!", "fall", true)
	elif key.begins_with("timber_"):
		_miss_timber(sleepers.find(crossing.target))
	elif key.begins_with("flip_"):
		_miss_switch(int(key.get_slice("_",1)))
	else:
		var hint := "Floor shifted! Oops!"
		var walk: bool = street_number == 14 or (street_number == 11 and crossing.edge >= 1430)
		if walk:
			hint = "Step moved! Sike!"
		if street_number == 15:
			hint = "Wrong end, boss!"
		_miss(key, spot, hint, "fall", not walk and street_number != 15)

func _miss_switch(index: int) -> void:
	_miss("flip_%d" % index, switches[index].deck.position + Vector2(92,-29),
		"Wrong switch, bhai!", "fall")

func _miss_timber(index: int) -> void:
	_miss("timber_%d" % index, sleepers[index].position + Vector2(88,-22),
		"Crack! Too slow!", "fall")

## The shadow starts again from a new checkpoint.
func _guest_saved() -> void:
	history.clear()
	shadow_ticks = 0

func _retry() -> void:
	_begin_retry()
	clock = 0
	motion_time = -1
	_reset_crossings()
	for i in fans.size():
		fans[i].position = fan_origins[i]
	for i in jump_lights.size():
		jump_lights[i].visible = retry_clues.has("bag_%d" % i)
	for i in sleepers.size():
		sleepers[i].break_time = .41 if retry_clues.has("timber_%d" % i) else .55
		sleepers[i].reset()
	for i in trolleys.size():
		trolleys[i].rematch = retry_clues.has("car_%d" % i)
		trolleys[i].reset()
	for i in scanners.size():
		scanners[i].rematch = retry_clues.has("scan_%d" % i)
		scanners[i].reset()
	if echo:
		history.clear()
		shadow_ticks = 0
		echo.hide()
	if not switches.is_empty():
		_set_bank(0)
	match street_number:
		11:
			stair_seen = retry_clues.has("express")
			moving.position = Vector2(890,360)
			board.text = "AFTER YOU" if stair_seen else "EXPRESS ↑"
		13:
			moving.position.y = 600
			board.text = "LIFT ↑"
		20:
			departing = false
			destination.x = TRAIN_START
			coach.position = destination
			door_label.position.x = TRAIN_START - 56
			board.text = "LAST LOCAL"
	player.respawn()

func _finish() -> void:
	_record_clear()
	var chapter := Chapters.chapter(street_number)
	if street_number < Chapters.BOOK[chapter].first + Chapters.CHAPTER_SIZE - 1:
		Chapters.play(self, street_number + 1)
		return
	GameFX.confetti($TouchControls,70)
	var total := Chapters.count(records, "tickets", chapter)
	var title := "CHAPTER 2 CLEARED!" if Chapters.count(records, "best", chapter) == Chapters.CHAPTER_SIZE else "LAST LOCAL CAUGHT!"
	_show_story(title,"One seat left. Your shadow can take the next train.\n%d / %d bonus tickets punched" % [total, Chapters.CHAPTER_SIZE])
	message.text = "Swipe up or press Space for Chapter 3   •   Joota Chupai"
	message.show()
