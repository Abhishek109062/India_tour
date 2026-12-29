extends "res://scripts/kit.gd"
## Chapter 5, Kati Patang. A second jump in the air opens the kite.
## Layouts read left to right. See PATANG.md for the story and each beat.
const ART := "res://assets/environments/patang/"
var kite: Node2D
var lucky: Sprite2D

func _init() -> void:
	backdrop = ART + "patang_sky.png"
	walls = [ART + "wall_a.png", ART + "wall_b.png", ART + "wall_c.png"]

# --- Rig shorthands ---
func birds(dx: float, style := "birds", quip := "Kabootar attack!") -> void:
	var rig := Rigs.Burst.new()
	rig.style = style
	rig.quip = quip
	add_rig(rig, cx + dx, cy, tag(style))

func papads(count: int, bad: Array, worse: Array) -> void:
	var rig := Rigs.Tiles.new()
	rig.count = count
	rig.bad = bad
	rig.worse = worse
	rig.good_art = ART + "papad.png"
	rig.bad_art = ART + "papad_burnt.png"
	rig.quip = "Crunch. Sorry, Nani!"
	add_rig(rig, cx, cy, tag("papad"))
	cx += count * Rigs.Tiles.PITCH
	next_wall()

func falling(dx: float, art := "pot", quip := "Gamla from above!") -> void:
	var rig := Rigs.Drop.new()
	rig.file = ART + art + ".png"
	rig.quip = quip
	if art == "chappal": rig.sound = "slap_thud"
	add_rig(rig, cx + dx, cy, tag("drop"))

func tank(dx: float, from: float, stop := -60.0) -> void:
	var rig := Rigs.Roller.new()
	rig.from_x = cx + from
	rig.stop_x = cx + stop
	rig.quip = "Tanki said hello!"
	add_rig(rig, cx + dx, cy, tag("tank"))

func saree(dx: float, up: float, over_void := false) -> void:
	var rig := Rigs.Bounce.new()
	if rigs.size() % 2: rig.file = ART + "saree_teal.png"
	add_rig(rig, cx + dx, cy - up, tag("saree") if over_void else "")

func cooker(dx: float, offset := 0.0) -> void:
	var rig := Rigs.Cycle.new()
	rig.offset = offset
	rig.quip = "Teen seeti! Too soon!"
	add_rig(rig, cx + dx, cy, tag("cooker"))

func glide(w: float, string := false) -> void:
	var rig := gap(w, true)
	if string:
		var cut := Rigs.Cutter.new()
		cut.gap = rig
		add_rig(cut, rig.position.x + w * .5, rig.position.y)

func lift(w: float, top: float) -> void:
	var rig := gap(w, true)
	rig.quip = "Hawa nikal gayi!"
	var air := Rigs.Updraft.new()
	air.top = top
	air.width = w - 60
	add_rig(air, rig.position.x + 40, rig.position.y)
	air.lifts = true
	# The wind belongs to the gap: one memory, one clue.
	air.gap = rig

func rivals(length: float, shots := 4, every := 1.35) -> void:
	var rig := Rigs.Strike.new()
	rig.end_x = cx + length
	rig.shots = shots
	rig.every = every
	rig.quip = "Pech lad gaya!"
	add_rig(rig, cx + 40, cy, tag("rival"))

func shy(hops: Array[float]) -> void:
	var rig := Rigs.ShyGate.new()
	for hop in hops: rig.hops.append(goal.x + hop)
	add_rig(rig, goal.x, goal.y)

func _layout(id: int) -> void:
	match id:
		41:
			roof(760)
			gap(150)
			birds(330)
			roof(640)
			glide(340)
			roof(330, 620)
			bonus(40, 165)
			save()
			falling(360)
			roof(700)
			gap(170)
			finish(900)
			goal.x -= 330
			shy([330.0])
		42:
			roof(620)
			papads(5, [2], [1, 3])
			roof(260, 570)
			birds(210, "cooker", "Dal is not ready!")
			roof(430)
			papads(6, [1, 4], [2, 5])
			roof(200)
			save()
			falling(330, "chappal", "Nani never misses!")
			roof(620)
			glide(350)
			roof(170, 600)
			papads(4, [0, 2], [1, 3])
			bonus(-190, 185)
			finish()
		43:
			roof(560)
			saree(190, 58)
			roof(310)
			roof(520, 345)
			glide(360)
			roof(420, 590)
			saree(190, 40, true)
			cx += 330
			next_wall()
			save_at(400)
			birds(320)
			roof(560)
			gap(170)
			roof(330, 430)
			saree(200, 58)
			bonus(200, 330)
			roof(320)
			roof(360, 200)
			glide(420)
			finish(460)
		44:
			roof(540)
			birds(280, "jet", "Free shower!")
			roof(560)
			gap(160)
			tank(60, 900)
			roof(980)
			glide(350)
			save_at(560)
			birds(260, "jet", "Free shower!")
			roof(470)
			papads(4, [1], [0, 2])
			tank(40, 820)
			roof(620)
			falling(260)
			roof(520)
			gap(190)
			bonus(-95, 165)
			finish()
		45:
			roof(620)
			monkey([[0, 0], [620, 0], [1330, -30], [2060, -30]])
			roof(560)
			gap(170)
			cy = 570
			birds(330)
			roof(560)
			papads(4, [2], [1, 3])
			roof(700, 570)
			save()
			glide(380)
			roof(260, 590)
			falling(280, "chappal", "Monkey has aim!")
			roof(520)
			saree(180, 58)
			bonus(180, 330)
			roof(310)
			roof(360, 350)
			glide(430)
			finish(480)
		46:
			roof(560)
			lift(420, 290)
			roof(420, 330)
			glide(400)
			roof(300, 560)
			save()
			lift(400, 240)
			roof(260, 280)
			gap(180)
			cy = 300
			birds(300)
			roof(520)
			glide(430)
			save_at(520)
			falling(300)
			roof(480)
			lift(520, 210)
			bonus(-240, 330)
			roof(300, 260)
			glide(440)
			finish(480)
		47:
			roof(560)
			cooker(260)
			roof(520)
			gap(170)
			cooker(280, 1.2)
			cooker(620, .2)
			roof(840)
			save()
			papads(5, [1, 3], [2, 4])
			cy = 560
			cooker(270, .8)
			roof(500)
			glide(380)
			cy = 600
			tank(60, 900)
			roof(980)
			save()
			gap(180)
			cooker(270, 0)
			cooker(560, 1.0)
			bonus(415, 175)
			roof(800, 570)
			gap(170)
			finish()
		48:
			roof(600)
			glide(360, true)
			birds(300)
			roof(560)
			gap(180)
			roof(260, 540)
			glide(400, true)
			save_at(580)
			papads(5, [0, 3], [2, 4])
			roof(300)
			falling(280)
			roof(520)
			lift(460, 260)
			roof(300, 310)
			glide(430, true)
			bonus(-215, 190)
			save_at(580)
			tank(40, 820)
			roof(900)
			gap(190)
			finish()
		49:
			roof(560)
			rivals(1250, 4)
			roof(1300)
			gap(180)
			roof(280, 560)
			save()
			glide(400, true)
			cy = 600
			rivals(1000, 3, 1.25)
			roof(1080)
			papads(5, [1, 4], [0, 3])
			roof(180)
			save()
			saree(190, 58)
			roof(310)
			roof(340, 340)
			glide(430, true)
			bonus(-215, 190)
			cy = 590
			cooker(300, .6)
			roof(560)
			gap(190)
			finish()
		50:
			roof(620)
			papads(5, [1, 3], [0, 2, 4])
			birds(300)
			roof(560)
			glide(400, true)
			save_at(580)
			tank(40, 860)
			roof(900)
			saree(190, 58)
			roof(310)
			roof(320, 340)
			lift(460, 160)
			roof(300, 210)
			save()
			glide(440)
			cy = 520
			cooker(290, .4)
			roof(560)
			cy = 560
			rivals(980, 3, 1.25)
			roof(1040)
			save()
			papads(4, [2], [1, 3])
			falling(300, "chappal", "Nani, please!")
			roof(520)
			glide(430, true)
			bonus(-215, 190)
			finish(1150)
			goal.x -= 560
			shy([260.0, 560.0])

func save_at(y: float) -> void:
	roof(150, y)
	save()

func monkey(steps: Array) -> void:
	var rig := Rigs.Thief.new()
	var from := Vector2(cx + steps[0][0], cy + steps[0][1])
	for i in range(1, steps.size()): rig.stops.append(Vector2(cx + steps[i][0], cy + steps[i][1]))
	rig.hand_over = func(back: bool) -> void: player.can_glide = back
	add_rig(rig, from.x, from.y)

func _dress() -> void:
	# Rooftop clutter stays behind the runner and clear of every rig.
	var n := street_number
	for r in roofs:
		if r.z < 240: continue
		n += 1
		var item: String = ["antenna", "dish", "tank_tower", "windsock"][n % 4]
		var x: float = r.x + r.z * [.22, .8, .5][n % 3]
		var busy := false
		for rig in rigs: busy = busy or (not rig is Rigs.Step and absf(rig.position.x - x) < 110)
		if busy: continue
		if item == "windsock":
			var pole := ColorRect.new()
			pole.color = Color("#1b2033")
			pole.position = Vector2(x - 46, r.y - 128)
			pole.size = Vector2(6, 128)
			pole.z_index = -1
			add_child(pole)
		picture(ART + item + ".png", x, r.y + (-54 if item == "windsock" else 2), -1, .9)
	# The chapter runs from a clear afternoon to the last light.
	sky_sprite.modulate = Color.WHITE.lerp(Color("#ff9a6e"), pow((street_number - 41) / 9.0, 1.4))
	kite = preload("res://scripts/kite.gd").new()
	kite.player = player
	player.add_child(kite)
	player.glided.connect(_on_glide)
	if street_number == 41: _control_sign(Vector2(520, 0))
	if street_number == 50:
		lucky = Sprite2D.new()
		lucky.texture = load(ART + "kite_gold.png")
		lucky.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		lucky.z_index = 4
		add_child(lucky)

func _control_sign(at: Vector2) -> void:
	GameFX.make_pill_label(self, "JUMP AGAIN IN THE AIR: KITE", at.x - 190, 330, 380, 44, 20)

func _on_glide(open: bool) -> void:
	GameFX.play(self, "kite_open" if open else "flutter", -7, 1.0)

func _room_reset() -> void:
	player.can_glide = true

func _world(_delta: float) -> void:
	if not lucky: return
	# The lucky kite keeps teasing until it reaches the last roof.
	var ahead := minf(player.position.x + 380, gate.position.x)
	var close := clampf(1 - (gate.position.x - ahead) / 500, 0, 1)
	var at := Vector2(ahead, lerpf(player.position.y - 250, gate.position.y - 96, close))
	lucky.position = lucky.position.lerp(at + Vector2(0, sin(clock * 3) * 14), .06) if lucky.position != Vector2.ZERO else at
	lucky.rotation = sin(clock * 2.2) * .22

func _build_gate(node: Node2D) -> void:
	if street_number == 50:
		var rug := Rigs.Pennant.new()
		rug.wave = true
		node.add_child(rug)
		return
	var door := Sprite2D.new()
	door.texture = EXIT_TEX
	door.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	door.scale = Vector2.ONE * (118.0 / EXIT_TEX.get_height())
	door.position.y = -57
	node.add_child(door)

func _ending() -> Array: return ["KATI PATANG!", "Dadaji’s kite is home. Sunset can wait."]

## Building blocks for Aaj Ka Chakkar.
func _chunks() -> Array:
	return [
		[1, func():
			birds(roll(280, 340))
			roof(roll(540, 620))
			gap(roll(140, 180))
			roof(280)],
		[1, func():
			papads(5, [2], [1, 3])
			roof(roll(260, 340))],
		[1, func():
			roof(120)
			glide(roll(330, 380))
			roof(320)],
		[1, func():
			falling(roll(320, 380))
			roof(620)],
		[2, func():
			saree(190, 58)
			roof(310)
			roof(roll(340, 420), roll(330, 370))
			glide(roll(360, 420))
			roof(320, FLOOR)],
		[2, func():
			tank(60, 900)
			roof(980)
			gap(roll(150, 190))
			roof(300)],
		[2, func():
			cooker(280, roll(0, 20) * .1)
			roof(560)
			gap(roll(150, 180))
			roof(300)],
		[2, func():
			roof(160)
			glide(roll(360, 400), true)
			roof(340)],
		[2, func():
			papads(6, [1, 4], [2, 5])
			falling(330, "chappal", "Nani never misses!")
			roof(600)],
		[3, func():
			roof(200)
			lift(roll(400, 460), 250)
			roof(320, 290)
			glide(roll(400, 440))
			roof(340, FLOOR)],
		[3, func():
			rivals(980, 3, 1.25)
			roof(1040)
			gap(roll(160, 190))
			roof(300)],
		[3, func():
			papads(5, [1, 3], [2, 4])
			roof(200)
			glide(roll(370, 410), true)
			roof(340)],
		[3, func():
			cooker(280, roll(0, 20) * .1)
			cooker(640, roll(0, 20) * .1)
			roof(900)
			gap(roll(170, 190))
			roof(300)],
	]
