extends "res://scripts/kit.gd"
## Chapter 7, Mela. Purple light turns gravity over. From Stage 66 the
## magician's hat lets the runner turn it over alone. See MELA.md.
const ART := "res://assets/environments/mela/"
var hat: Sprite2D

func _init() -> void:
	backdrop = ART + "mela_sky.png"
	walls = [ART + "wall_a.png", ART + "wall_b.png", ART + "wall_c.png"]

## Stage 68 belongs to the lights, so the hat stays home.
func has_hat() -> bool: return street_number >= 66 and street_number != 68

# --- Rig shorthands. A true `up` hangs the trap from the ceiling. ---
func put(rig: Rigs.Rig, dx: float, prefix: String, up: bool) -> Rigs.Rig:
	return hang(rig, dx, tag(prefix)) if up else add_rig(rig, cx + dx, cy, tag(prefix))

func horse(dx: float, offset := 0.0, up := false) -> void:
	var rig := Rigs.Cycle.new()
	rig.style = "frog"
	rig.hop_art = [ART + "horse_a.png", ART + "horse_b.png"]
	rig.offset = offset
	rig.period = 2.2
	rig.hold = .75
	rig.quip = "Ghoda is off duty!"
	put(rig, dx, "horse", up)

func fire(dx: float, offset := 0.0, up := false) -> void:
	var rig := Rigs.Cycle.new()
	rig.style = "flame"
	rig.offset = offset
	rig.quip = "Circus wala tan!"
	put(rig, dx, "fire", up)

func spark(dx: float, up := false) -> void:
	var rig := Rigs.Burst.new()
	rig.style = "flame"
	rig.quip = "Anar lit early!"
	put(rig, dx, "spark", up)

func balloons(count: int, bad: Array, worse: Array) -> void:
	var rig := Rigs.Tiles.new()
	rig.count = count
	rig.bad = bad
	rig.worse = worse
	rig.sound = "pop"
	rig.good_art = ART + "balloon.png"
	rig.bad_art = ART + "balloon_bad.png"
	rig.quip = "Phoot gaya, boss!"
	add_rig(rig, cx, cy, tag("balloon"))
	cx += count * Rigs.Tiles.PITCH
	next_wall()

func roller(kind: String, dx: float, from: float, up := false, stop := -60.0) -> void:
	var rig := Rigs.Roller.new()
	var bike := kind == "bike"
	rig.file = ART + kind + ".png"
	rig.spins = false
	rig.radius = 38
	rig.speed = 330 if bike else 270
	rig.from_x = (tx if up else cx) + from
	rig.stop_x = (tx if up else cx) + stop
	rig.quip = "Maut ka kuan!" if bike else "Dodgem did not!"
	put(rig, dx, kind, up)
	rig.art.ball.scale = Vector2(-.78, .78)

func matka(dx: float) -> void:
	var rig := Rigs.Drop.new()
	rig.file = ART + "matka.png"
	rig.quip = "Matka phod, literally!"
	put(rig, dx, "drop", false)

func cards(length: float, shots := 4, every := 1.35) -> void:
	var rig := Rigs.Strike.new()
	rig.file = ART + "card.png"
	rig.end_x = cx + length
	rig.shots = shots
	rig.every = every
	rig.quip = "Pick a card!"
	put(rig, 40, "card", false)

func trampoline(dx: float) -> void:
	var rig := Rigs.Bounce.new()
	rig.file = ART + "balloon.png"
	add_rig(rig, cx + dx, cy - 58)

func wheel() -> void:
	var rig := Rigs.Wheel.new()
	rig.far_x = cx + 590
	rig.far_y = cy
	rig.quip = "Jhoola has rules!"
	add_rig(rig, cx, cy, tag("wheel"))
	rig.lifts = true
	cx += 590
	next_wall()

## A hole only the ceiling can cross. `lead` is how early the light begins.
func upside(w: float, lead := 260.0, tail := 150.0, period := 0.0, lit := 3.2) -> void:
	var from := cx - lead
	var rig := gap(w)
	rig.quip = "Upar dekho, hero!"
	rig.width = w
	var light := Rigs.Field.new()
	light.gap = rig
	light.width = lead + 44 + w + tail
	light.period = period
	light.lit = lit
	add_rig(light, from, 190)
	light.lifts = true
	tx = from - 60

## For the hat: a floor hole with a ceiling that starts early enough to reach
## and ends late enough to come back from. `own` leaves the ceiling to the stage.
func over(w: float, after := 420.0, own := false) -> void:
	tx = cx - 320
	gap(w, true).quip = "Topi ghumao, topi!"
	if not own: lid(320 + 44 + w + after)

## For the hat: a wall on the floor with a ceiling route around it.
func hurdle(dx: float, after := 420.0) -> void:
	add_rig(Rigs.Barrier.new(), cx + dx, cy)
	tx = cx + dx - 470
	lid(470 + after)

## Tells the route bot when to come back down. The game never calls it.
func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
	if not has_hat() or p.pull > 0: return
	var end := p.position.x
	for span in lids:
		if span.x <= end + 230 and span.y > end: end = span.y
	var safe := true
	for x in range(int(p.position.x) + 130, int(p.position.x) + 431, 30):
		var under := false
		for r in roofs: under = under or (x > r.x + 20 and x < r.x + r.z - 20)
		safe = safe and under
	for rig in rigs:
		if rig is Rigs.Barrier and rig.position.x > p.position.x - 60 and rig.position.x < p.position.x + 460: safe = false
	if not safe and end - p.position.x > 60: return
	if p.is_on_floor() or (not p.flip_spent and p.velocity.y * p.pull > -330): plan.jump = true

func shy(hops: Array[float]) -> void:
	var rig := Rigs.ShyGate.new()
	for hop in hops: rig.hops.append(goal.x + hop)
	add_rig(rig, goal.x, goal.y)

func save_at(y: float) -> void:
	roof(150, y)
	save()

func _layout(id: int) -> void:
	match id:
		61:
			horse(560)
			roof(980)
			upside(520)
			lid(1060)
			roof(560)
			save()
			balloons(5, [2], [1, 3])
			spark(300)
			roof(720)
			gap(170)
			bonus(-85, 165)
			finish()
		62:
			roof(560)
			balloons(6, [1, 4], [2, 5])
			roller("dodgem", 60, 880)
			roof(940)
			balloons(4, [0, 2], [1, 3])
			roof(180)
			save()
			gap(180)
			roof(560)
			upside(560)
			lid(520)
			horse(150, .4, true)
			lid(600)
			roof(640)
			bonus(-150, 165)
			finish()
		63:
			roof(560)
			wheel()
			spark(300)
			roof(600)
			gap(180)
			roof(200)
			save()
			horse(260)
			roof(460)
			wheel()
			matka(380)
			roof(640)
			balloons(5, [1, 3], [2, 4])
			bonus(-190, 165)
			finish()
		64:
			roof(520)
			roller("dodgem", 40, 860)
			roof(900)
			upside(900)
			lid(300)
			roller("dodgem", 0, 880, true, -200)
			lid(1140)
			roof(560)
			save()
			horse(280)
			roof(520)
			roller("dodgem", 40, 860)
			roof(900)
			gap(190)
			roof(240)
			balloons(4, [1], [0, 2])
			bonus(-190, 165)
			finish()
		65:
			roof(560)
			upside(1000)
			lid(520)
			lid_gap(160)
			lid(760)
			roof(300)
			fire(240, .4)
			roof(560)
			save()
			gap(180)
			roof(520)
			upside(1300)
			lid(560)
			fire(200, .6, true)
			lid(420)
			lid_gap(170)
			lid(640)
			roof(520)
			bonus(-170, 165)
			roller("dodgem", 40, 820)
			roof(860)
			finish()
		66:
			roof(1000)
			hurdle(100)
			roof(820)
			over(480)
			roof(640)
			save()
			horse(300)
			roof(560)
			over(1000, 420, true)
			lid(720)
			lid_gap(160)
			lid(860)
			roof(720)
			hurdle(100)
			roof(800)
			bonus(-300, 165)
			finish()
		67:
			roof(560)
			roller("bike", 40, 900)
			roof(960)
			over(560)
			roof(620)
			spark(260)
			roof(480)
			save()
			over(1100)
			roller("bike", -1700, -480, true, -1840)
			roof(640)
			gap(180)
			roof(300)
			hurdle(200)
			roof(860)
			save()
			roller("bike", 40, 900)
			roof(960)
			over(640)
			roof(640)
			bonus(-140, 165)
			finish()
		68:
			roof(560)
			upside(480, 260, 150, 5.0, 3.6)
			lid(1060)
			horse(420, .3)
			roof(700)
			gap(180)
			roof(200)
			save()
			balloons(5, [0, 3], [2, 4])
			roof(560)
			upside(560, 260, 150, 5.0, 3.7)
			lid(1120)
			roof(300)
			fire(240)
			roof(520)
			save()
			wheel()
			roof(560)
			upside(620, 260, 150, 5.2, 4.0)
			lid(1180)
			bonus(300, 165)
			roof(700)
			finish()
		69:
			roof(560)
			cards(1000)
			roof(1060)
			over(560)
			roof(640)
			save()
			horse(260, .2)
			roof(480)
			gap(180)
			roof(420)
			hurdle(100)
			roof(760)
			save()
			cards(900, 3, 1.25)
			roof(960)
			over(1000, 420, true)
			lid(1784)
			fire(-900, .2, true)
			roof(700)
			balloons(5, [1, 4], [0, 3])
			bonus(-240, 165)
			finish()
		70:
			roof(560)
			horse(240)
			roof(520)
			over(560)
			roof(620)
			save()
			roller("bike", 40, 900)
			roof(960)
			wheel()
			spark(300)
			roof(560)
			save()
			hurdle(150)
			roof(900)
			over(1000)
			fire(-900, .3, true)
			roof(640)
			balloons(5, [1, 3], [0, 2, 4])
			roof(200)
			save()
			cards(980, 3, 1.25)
			roof(1040)
			over(500)
			roof(520)
			matka(300)
			bonus(-120, 165)
			roof(560)
			save()
			finish(1150)
			goal.x -= 560
			shy([260.0, 560.0])

func _dress() -> void:
	var n := street_number
	for r in roofs:
		if r.z < 230: continue
		n += 1
		var item: String = ["bulbs", "stall_a", "wheel", "stall_b"][n % 4]
		var x: float = r.x + r.z * [.24, .78, .52][n % 3]
		var busy := false
		for rig in rigs: busy = busy or (not rig is Rigs.Step and not rig is Rigs.Field and absf(rig.position.x - x) < 125)
		if not busy: picture(ART + item + ".png", x, r.y + 2, -1)
	if has_hat():
		hat = Sprite2D.new()
		hat.texture = load(ART + "topi.png")
		hat.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		hat.scale = Vector2.ONE * .5
		hat.z_index = 1
		player.add_child(hat)
	if street_number == 61: GameFX.make_pill_label(self, "PURPLE LIGHT: UP IS DOWN", 420, 330, 360, 44, 20)
	if street_number == 66: GameFX.make_pill_label(self, "JADUI TOPI: JUMP AGAIN TO FLIP", 330, 330, 420, 44, 20)

func _room_reset() -> void: player.can_flip = has_hat()

func _world(_delta: float) -> void:
	if not hat: return
	hat.visible = not player.dying and not player.entering
	hat.position = Vector2(0, -86 * player.pull)
	hat.flip_v = player.pull < 0
	hat.modulate = Color(.55, .5, .7) if player.flip_spent else Color.WHITE

func _build_gate(node: Node2D) -> void:
	if street_number == 70:
		var golu := Sprite2D.new()
		golu.texture = Cast.texture("chhotu")
		golu.region_enabled = true
		golu.region_filter_clip_enabled = true
		golu.region_rect = Cast.frame(Rect2(75, 76, 94, 144), "chhotu")
		golu.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		golu.scale = Vector2.ONE * .42
		golu.flip_h = true
		golu.modulate = Color("#ffd9a8")
		golu.position.y = -golu.region_rect.size.y * .21
		node.add_child(golu)
		GameFX.make_pill_label(node, "GOLU!", -60, -122, 120, 36, 18)
		return
	var door := Sprite2D.new()
	door.texture = EXIT_TEX
	door.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	door.scale = Vector2.ONE * (118.0 / EXIT_TEX.get_height())
	door.position.y = -57
	node.add_child(door)

func _ending() -> Array: return ["GOLU MIL GAYA!", "Golu says you were the lost one."]

## Building blocks for Aaj Ka Chakkar. The hat and the purple light never mix.
func _chunks() -> Array:
	var chunks := [
		[1, func():
			horse(roll(260, 320), roll(0, 20) * .1)
			roof(560)],
		[1, func():
			balloons(5, [2], [1, 3])
			roof(300)],
		[1, func():
			spark(roll(300, 340))
			roof(560)
			gap(roll(140, 180))
			roof(280)],
		[2, func():
			roller("bike" if has_hat() else "dodgem", 50, 900)
			roof(980)],
		[2, func():
			balloons(6, [1, 4], [2, 5])
			matka(340)
			roof(620)],
		[2, func():
			wheel()
			roof(360)],
		[3, func():
			cards(980, 3, 1.25)
			roof(1040)
			gap(roll(160, 190))
			roof(300)],
		[3, func():
			wheel()
			roof(320)
			fire(260, roll(0, 20) * .1)
			roof(560)],
	]
	if has_hat():
		chunks.append_array([
			[1, func():
				roof(300)
				over(roll(440, 520))
				roof(660)],
			[2, func():
				roof(420)
				hurdle(100)
				roof(780)],
			[3, func():
				roof(300)
				over(1000, 420, true)
				lid(720)
				lid_gap(roll(140, 170))
				lid(880)
				roof(700)],
			[3, func():
				roof(300)
				over(1000)
				fire(-900, roll(0, 20) * .1, true)
				roof(700)],
		])
	else:
		chunks.append_array([
			[1, func():
				roof(260)
				upside(roll(480, 560))
				lid(1080)
				roof(420)],
			[2, func():
				roof(260)
				upside(900)
				lid(520)
				lid_gap(roll(140, 170))
				lid(720)
				roof(420)],
			[3, func():
				roof(260)
				upside(1000)
				lid(400)
				roller("dodgem", 0, 860, true, -260)
				lid(1160)
				roof(420)],
			[3, func():
				roof(300)
				upside(roll(480, 560), 260, 150, 5.0, 3.7)
				lid(1120)
				roof(420)],
		])
	return chunks
