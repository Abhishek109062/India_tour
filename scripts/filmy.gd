extends "res://scripts/kit.gd"
## Chapter 8, Lights, Camera, Panga. Jump again in the air to shout CUT: the
## whole set holds still for a moment and only the runner moves. See FILMY.md.
const ART := "res://assets/environments/filmy/"
const HOLD := 1.6
var horn: Sprite2D
var slate: Node2D
var reeling := 0.0

func _init() -> void:
	backdrop = ART + "filmy_sky.png"
	walls = [ART + "wall_a.png", ART + "wall_b.png", ART + "wall_c.png"]

# --- Rig shorthands ---
func lamps(count: int, rise := 0.0, stagger := .02) -> void:
	var rig := Rigs.Lamps.new()
	rig.count = count
	rig.stagger = stagger
	rig.far_x = cx + 340 + (count - 1) * Rigs.Lamps.PITCH
	rig.far_y = cy - rise
	rig.quip = "Nobody shouted cut!"
	add_rig(rig, cx, cy, tag("lamps"))
	rig.lifts = true
	cx = rig.far_x
	next_wall()

func clap(dx: float, offset := 0.0) -> void:
	var rig := Rigs.Clapper.new()
	rig.offset = offset
	rig.quip = "Take two, flatter!"
	add_rig(rig, cx + dx, cy, tag("clap"))

func double(dx: float, reach := 460.0) -> void:
	var rig := Rigs.Double.new()
	rig.gate_x = cx + dx + reach
	add_rig(rig, cx + dx, cy)

func retake(dx: float) -> void: add_rig(Rigs.Retake.new(), cx + dx, cy)

func disco(count: int) -> void:
	var rig := Rigs.Disco.new()
	rig.count = count
	rig.quip = "Two left feet!"
	add_rig(rig, cx, cy, tag("disco"))
	roof(count * Rigs.Disco.PITCH)

func painted(count: int, bad: Array, worse: Array) -> void:
	var rig := Rigs.Tiles.new()
	rig.count = count
	rig.bad = bad
	rig.worse = worse
	rig.sound = "papad"
	rig.good_art = ART + "crate.png"
	rig.bad_art = ART + "painted.png"
	rig.quip = "Only paint, hero!"
	add_rig(rig, cx, cy, tag("set"))
	for slab in rig.slabs: slab.face.position.y = 45
	cx += count * Rigs.Tiles.PITCH
	next_wall()

func jeep(dx: float, from: float) -> void:
	var rig := Rigs.Roller.new()
	rig.file = ART + "jeep.png"
	rig.spins = false
	rig.radius = 42
	rig.speed = 340
	rig.from_x = cx + from
	rig.stop_x = cx - 60
	rig.quip = "Brakes were extra!"
	add_rig(rig, cx + dx, cy, tag("jeep"))

func bomb(dx: float) -> void:
	var rig := Rigs.Burst.new()
	rig.style = "flame"
	rig.quip = "Real bomb, sorry!"
	add_rig(rig, cx + dx, cy, tag("bomb"))

func fire(dx: float, offset := 0.0) -> void:
	var rig := Rigs.Cycle.new()
	rig.style = "flame"
	rig.offset = offset
	rig.quip = "Too much masala!"
	add_rig(rig, cx + dx, cy, tag("fire"))

func spot(dx: float) -> void:
	var rig := Rigs.Drop.new()
	rig.file = ART + "spot.png"
	rig.quip = "Spotlight is yours!"
	add_rig(rig, cx + dx, cy, tag("spot"))

func arrows(length: float, shots := 4, every := 1.35) -> void:
	var rig := Rigs.Strike.new()
	rig.file = ART + "arrow.png"
	rig.end_x = cx + length
	rig.shots = shots
	rig.every = every
	rig.quip = "Teer lag gaya!"
	add_rig(rig, cx + 40, cy, tag("arrow"))
	rig.art.body.flip_v = true

func chase(length: float) -> void:
	var rig := Rigs.Chase.new()
	rig.end_x = cx + length
	rig.speed = 238
	rig.quip = "The set was wood!"
	rig.draw_wave = _blaze
	add_rig(rig, cx, cy, tag("chase"))

func _blaze(on: Node2D, x: float, age: float) -> void:
	# Three walls of flame, each a row of tongues tapering in pixel steps.
	for wall in 3:
		var tint: Color = [Color("#c9382c"), Color("#ff8a2e"), Color("#ffe36e")][wall]
		on.draw_rect(Rect2(x - 700, -150 + wall * 45, 690 - wall * 26, 400), tint)
		for i in 15:
			var at := x - 22 - wall * 26 - i * 46
			var h := (400 - i * 6) * (1 - wall * .3) * (.72 + .28 * sin(age * 9 + i * 2.1 + wall))
			for k in 6:
				var w := 66.0 - k * 10
				on.draw_rect(Rect2(at - w * .5 + sin(age * 8 + i + k * .8) * k * 2, -140 + wall * 45 - h * .62 * (k + 1) / 6, w, h * .62 / 6 + 3), tint)
	for i in 10: on.draw_rect(Rect2(x + 14 + fmod(i * 47 + age * 90, 110), 100 - fmod(i * 83 + age * 260, 520), 8, 8), Color("#ffe36e"))

func shy(hops: Array[float]) -> void:
	var rig := Rigs.ShyGate.new()
	for hop in hops: rig.hops.append(goal.x + hop)
	add_rig(rig, goal.x, goal.y)

func _layout(id: int) -> void:
	match id:
		71:
			roof(900)
			lamps(1)
			roof(520)
			gap(170)
			roof(200)
			save()
			bomb(300)
			roof(560)
			lamps(2)
			roof(520)
			bonus(-200, 165)
			finish()
		72:
			roof(620)
			painted(5, [2], [1, 3])
			spot(300)
			roof(620)
			lamps(1)
			roof(260)
			save()
			painted(6, [1, 4], [0, 3])
			roof(420)
			bonus(-200, 165)
			lamps(2)
			roof(300)
			painted(4, [1], [0, 2])
			finish()
		73:
			clap(700)
			roof(1100)
			gap(180)
			roof(200)
			save()
			clap(380)
			clap(860, .9)
			roof(1240)
			lamps(2)
			roof(200)
			save()
			clap(360, .4)
			roof(640)
			painted(5, [1, 3], [2, 4])
			roof(420)
			bonus(-200, 165)
			finish()
		74:
			double(620)
			roof(1320)
			gap(170)
			roof(240)
			save()
			lamps(2)
			roof(200)
			double(260, 430)
			roof(900)
			save()
			bomb(300)
			roof(560)
			painted(5, [2, 4], [1, 3])
			roof(480)
			bonus(-240, 165)
			finish()
		75:
			roof(620)
			gap(160)
			retake(540)
			roof(700)
			lamps(2)
			roof(240)
			save()
			clap(380, .3)
			retake(685)
			roof(860)
			jeep(60, 940)
			roof(980)
			save()
			painted(5, [1, 3], [2])
			retake(480)
			roof(640)
			lamps(1)
			roof(480)
			bonus(-240, 165)
			finish()
		76:
			roof(620)
			disco(8)
			roof(360)
			gap(180)
			roof(200)
			save()
			disco(10)
			roof(300)
			lamps(2)
			roof(300)
			save()
			fire(300, .5)
			roof(520)
			disco(12)
			roof(480)
			bonus(-240, 165)
			finish()
		77:
			roof(420)
			jeep(60, 980)
			roof(1000)
			lamps(3)
			roof(260)
			save()
			jeep(60, 940)
			roof(960)
			gap(190)
			roof(300)
			clap(260, .6)
			roof(520)
			save()
			painted(6, [1, 4], [2, 5])
			jeep(60, 900)
			roof(920)
			lamps(2)
			roof(520)
			bonus(-260, 165)
			finish()
		78:
			roof(520)
			arrows(980)
			roof(1040)
			lamps(2)
			roof(260)
			save()
			double(260, 440)
			roof(860)
			clap(200, .2)
			roof(520)
			save()
			arrows(900, 3, 1.2)
			roof(960)
			painted(5, [0, 3], [1, 4])
			roof(300)
			fire(240, .8)
			roof(560)
			lamps(3)
			roof(520)
			bonus(-260, 165)
			finish()
		79:
			roof(760)
			chase(3900)
			roof(520)
			gap(180)
			roof(420)
			jeep(20, 760)
			roof(800)
			painted(5, [2], [1, 3])
			roof(420)
			gap(190)
			roof(980)
			roof(300)
			save()
			lamps(3)
			roof(300)
			save()
			chase(2300)
			roof(480)
			painted(6, [1, 4], [2])
			roof(340)
			gap(170)
			roof(700)
			bonus(-420, 165)
			roof(360)
			finish()
		80:
			roof(520)
			clap(300, .5)
			roof(700)
			lamps(3)
			roof(260)
			save()
			disco(9)
			roof(300)
			jeep(60, 900)
			roof(940)
			save()
			double(280, 450)
			roof(900)
			painted(6, [1, 3], [2, 4])
			roof(260)
			save()
			arrows(900, 3, 1.2)
			roof(980)
			retake(440)
			roof(560)
			lamps(2)
			roof(300)
			clap(260)
			bonus(560, 165)
			roof(700)
			save()
			finish(1150)
			goal.x -= 560
			shy([260.0, 560.0])

func _dress() -> void:
	player.shouted.connect(func(): held = HOLD)
	var n := street_number
	for r in roofs:
		if r.z < 230: continue
		n += 1
		var item: String = ["stand", "chair", "tree", "camera", "poster"][n % 5]
		var x: float = r.x + r.z * [.24, .78, .52][n % 3]
		var busy := false
		for rig in rigs:
			if rig is Rigs.Disco: busy = busy or (x > rig.position.x - 40 and x < rig.position.x + rig.count * Rigs.Disco.PITCH + 40)
			elif rig is Rigs.Double: busy = busy or absf(rig.gate_x - x) < 110 or absf(rig.position.x - x) < 110
			elif not rig is Rigs.Step: busy = busy or absf(rig.position.x - x) < 135
		if not busy: picture(ART + item + ".png", x, r.y + 2, -1)
	horn = Sprite2D.new()
	horn.texture = load(ART + "megaphone.png")
	horn.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	horn.scale = Vector2.ONE * .55
	horn.z_index = 1
	player.add_child(horn)
	slate = Node2D.new()
	slate.z_index = 4
	slate.draw.connect(_draw_slate)
	add_child(slate)
	if street_number == 71: GameFX.make_pill_label(self, "JUMP AGAIN TO SHOUT CUT", 480, 330, 360, 44, 20)

func _room_reset() -> void:
	player.can_cut = true
	reeling = 0
	if slate: slate.queue_redraw()

func _world(delta: float) -> void:
	reeling = maxf(0, reeling - delta)
	horn.visible = not player.dying and not player.entering
	horn.position = Vector2(-20 if player.sprite.flip_h else 20, -50)
	horn.flip_h = player.sprite.flip_h
	horn.modulate = Color(.5, .5, .62) if player.cut_spent else Color.WHITE
	slate.queue_redraw()

## A held frame: the set dims behind black bars while the runner stays lit.
func _draw_slate() -> void:
	if held <= 0 and reeling <= 0: return
	var view := get_viewport_rect().size
	var corner := camera.get_screen_center_position() - view * .5
	slate.draw_rect(Rect2(corner, view), Color("#1b1f4a", .34))
	for y in [corner.y, corner.y + view.y - 34]:
		slate.draw_rect(Rect2(corner.x, y, view.x, 34), Color("#0c0e1a"))
		for i in int(view.x / 40) + 1: slate.draw_rect(Rect2(corner.x + i * 40 + 8, y + 9, 20, 16), Color("#e9e4d2", .75))
	if reeling > 0:
		for i in 9: slate.draw_rect(Rect2(corner.x, corner.y + fmod(i * 97 + reeling * 4000, view.y), view.x, 5), Color("#ffffff", .3))
		return
	var at := player.position + Vector2(0, -104)
	slate.draw_arc(at, 15, 0, TAU, 24, Color("#0c0e1a"), 9)
	slate.draw_arc(at, 15, -PI / 2, -PI / 2 + TAU * held / HOLD, 24, Color("#ffca42"), 5)

func _build_gate(node: Node2D) -> void:
	var door := Sprite2D.new()
	door.texture = EXIT_TEX
	door.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	door.scale = Vector2.ONE * (118.0 / EXIT_TEX.get_height())
	door.position.y = -57
	node.add_child(door)

func _ending() -> Array: return ["PICTURE SUPERHIT!", "Your face is not in it."]

func _chunks() -> Array:
	return [
		[1, func():
			roof(260)
			lamps(1)
			roof(360)],
		[1, func():
			painted(5, [2], [1, 3])
			roof(300)],
		[1, func():
			bomb(roll(300, 340))
			roof(560)
			gap(roll(140, 180))
			roof(280)],
		[2, func():
			clap(roll(320, 380), roll(0, 10) * .1)
			roof(660)],
		[2, func():
			roof(260)
			lamps(2)
			roof(360)],
		[2, func():
			roof(200)
			disco(8)
			roof(300)],
		[2, func():
			jeep(50, 920)
			roof(980)],
		[3, func():
			arrows(980, 3, 1.25)
			roof(1040)
			gap(roll(160, 190))
			roof(300)],
		[3, func():
			roof(260)
			lamps(3)
			roof(360)],
		[3, func():
			roof(200)
			disco(10)
			roof(260)
			fire(260, roll(0, 20) * .1)
			roof(520)],
		[3, func():
			double(roll(280, 340), 440)
			roof(960)
			painted(5, [1, 3], [2, 4])
			roof(260)],
	]
