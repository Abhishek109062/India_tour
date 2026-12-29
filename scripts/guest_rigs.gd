extends RefCounted
## Everyday trouble that can turn up anywhere: gully cricket, balcony buckets,
## goats, train doors, drones and office paperwork. Chapters 1 to 4 place these
## through guests.gd and the daily run borrows them, so every maker takes a host
## with add_rig() and tag(). See STAGE_KIT.md.
const Rigs = preload("res://scripts/kit_rigs.gd")
const FX = preload("res://scripts/game_fx.gd")
const ART := "res://assets/environments/guests/"

## A tennis ball that rolls at your feet, then leaps at the height of a jump.
## Running under it is the answer. After a miss it stays down and comes faster.
class Ball extends Rigs.Rig:
	const HOP := 250.0
	const AIR := 1.2
	var from_x := 0.0
	var x := 0.0
	var hop := -1.0
	func build() -> void:
		art.bat = sprite(ART + "batsman_a.png")
		art.bat.position = Vector2(from_x - position.x + 36, -52)
		art.ball = sprite(ART + "ball.png")
		art.ball.z_index = 3
	func reset() -> void:
		x = from_x - 20
		hop = -1
		art.ball.hide()
		art.bat.texture = load(ART + "batsman_a.png")
	func height() -> float:
		if hop < 0 or hop > AIR: return 0.0
		return sin(hop / AIR * PI) * (22.0 if alt else 172.0)
	func tick(p: CharacterBody2D, dt: float) -> void:
		if age < 0:
			if p.position.x < position.x or p.position.x > from_x - 240 or absf(p.position.y - position.y) > 130: return
			age = 0
			art.ball.show()
			art.bat.texture = load(ART + "batsman_b.png")
			FX.nearby(p, from_x, "tap", -2, .8)
		if not art.ball.visible: return
		age += dt
		x -= (430.0 if alt else 320.0) * dt
		art.ball.rotation -= dt * 14
		if hop < 0 and x - p.position.x < HOP + (90.0 if alt else 0.0):
			hop = 0
			FX.nearby(p, x, "boing", -8, 1.5)
		elif hop >= 0: hop += dt
		art.ball.position = Vector2(x - position.x, -14 - height())
		if hits(p, Rect2(x - 11, position.y - 25 - height(), 22, 22)): stage.blame(self)
		if x < position.x - 260: art.ball.hide()
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		if age < 0 or not art.ball.visible or absf(p.position.y - position.y) > 6: return
		var gap := x - p.position.x
		# Whatever else the route wants, never jump into the high bounce.
		if not alt and gap > -30 and gap < 420: plan.hold = true
		if alt and gap > 140 and gap < 260: plan.jump = true

## Lemon and chillies on the road. Step on the charm and a flower pot finds you.
## After a miss a second one waits where the usual jump comes down.
class Totka extends Rigs.Rig:
	const NEXT := 225.0
	const FALL := .3
	func build() -> void:
		for i in 2:
			art[i] = sprite(ART + "totka.png")
			art[i].position = Vector2(NEXT * i, -14)
		art.pot = sprite("res://assets/environments/patang/pot.png")
		art.pot.z_index = 4
	func reset() -> void:
		art[1].visible = alt
		art.pot.hide()
	func tick(p: CharacterBody2D, dt: float) -> void:
		if age < 0:
			if not p.is_on_floor() or absf(p.position.y - position.y) > 4: return
			for i in (2 if alt else 1):
				if absf(p.position.x - position.x - NEXT * i) < 22:
					age = 0
					FX.play(self, "crack", -8, .7)
			return
		age += dt
		art.pot.show()
		art.pot.position = Vector2(p.position.x - position.x, lerpf(-430, -84, minf(1, pow(age / FALL, 2))))
		if age >= FALL: stage.blame(self)
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		if not p.is_on_floor() or absf(p.position.y - position.y) > 4: return
		var u := p.position.x - position.x
		if alt: plan.jump = plan.jump or u > -150 and u < -110 or u > 125 and u < 195
		else: plan.jump = plan.jump or u > -70 and u < -36

## A hopper or a crowd that can also be met while running left.
class Turn extends Rigs.Cycle:
	var dir := 1.0
	func build() -> void:
		super()
		mark = position + Vector2(-(span * .5 + 80) * dir, 0)
		if style != "crowd": return
		art.door = sprite(ART + "door_shut.png")
		art.door.position.y = -90
		art.mob = sprite(ART + "crowd.png")
		art.mob.position.y = -54
		art.mob.z_index = 3
	func tick(p: CharacterBody2D, dt: float) -> void:
		super(p, dt)
		if style != "crowd": return
		var due := clampf((t() - _quiet()) / (period - _quiet()), 0, 1)
		art.mob.visible = on()
		art.door.texture = load(ART + ("door_open.png" if on() else "door_shut.png"))
		art.door.position.x = sin(t() * 60) * 3 * float(due > .8)
		art.mob.position = Vector2(sin(t() * 34) * 5, -54 - absf(sin(t() * 17)) * 7)
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var u := (p.position.x - position.x) * dir + span * .5
		if u < -80 or u > -16 or absf(p.position.y - position.y) > 60: return
		var need := (span + 90) / 300.0 + .12
		var edge := .14 if style == "frog" else 0.0
		if on() or t() < _quiet() + edge or period - t() < need + edge: plan.drive = 0
	func _draw() -> void:
		super()
		if style != "crowd": return
		var due := clampf((t() - _quiet()) / (period - _quiet()), 0, 1)
		for i in 3:
			draw_rect(Rect2(-31 + i * 22, -204, 18, 18), Rigs.INK)
			draw_rect(Rect2(-28 + i * 22, -201, 12, 12), Rigs.RED if on() or due > (i + 1) * .3 else Rigs.MINT)

## The aunty upstairs is washing the balcony. She does not look down.
class Bucket extends Rigs.Drop:
	func build() -> void:
		super()
		art.aunty = sprite(ART + "auntie.png")
		art.aunty.position = Vector2(12, top - position.y + 14)

## The wedding videographer has a new toy. It stays level while it dives.
class Drone extends Rigs.Strike:
	func tick(p: CharacterBody2D, dt: float) -> void:
		super(p, dt)
		art.body.rotation = sin(age * 9) * .08

# --- Makers ---
static func ball(host, x: float, y: float, reach := 640.0) -> void:
	var rig := Ball.new()
	rig.from_x = x + reach
	rig.quip = "Clean bowled!"
	host.add_rig(rig, x, y, host.tag("ball"))

static func totka(host, x: float, y: float) -> void:
	var rig := Totka.new()
	rig.quip = "Nazar lag gayi!"
	host.add_rig(rig, x, y, host.tag("totka"))

static func hopper(host, x: float, y: float, who := "goat", offset := 0.0, dir := 1.0) -> void:
	var rig := Turn.new()
	rig.style = "frog"
	rig.hop_art = [ART + who + "_sit.png", ART + who + "_jump.png"]
	rig.noise = "boing"
	rig.offset = offset
	rig.dir = dir
	rig.quip = "Goat says no!" if who == "goat" else "Uncle owns this floor!"
	host.add_rig(rig, x, y, host.tag(who))

static func crowd(host, x: float, y: float, offset := 0.0, dir := 1.0) -> void:
	var rig := Turn.new()
	rig.style = "crowd"
	rig.span = 116.0
	rig.period = 3.0
	rig.noise = "shutter"
	rig.offset = offset
	rig.dir = dir
	rig.quip = "Pehle utarne do!"
	host.add_rig(rig, x, y, host.tag("crowd"))

static func bucket(host, x: float, y: float) -> void:
	var rig := Bucket.new()
	rig.file = ART + "bucket.png"
	rig.top = y - 460
	rig.sound = "splash"
	rig.quip = "Free shower!"
	host.add_rig(rig, x, y, host.tag("bucket"))

static func falling(host, x: float, y: float, what: String, quip: String, from := INF) -> void:
	var rig := Rigs.Drop.new()
	rig.file = ART + what + ".png"
	if from != INF: rig.top = from
	rig.sound = "slap_thud"
	rig.quip = quip
	host.add_rig(rig, x, y, host.tag(what))

static func roller(host, x: float, y: float, what: String, quip: String, reach := 900.0) -> void:
	var rig := Rigs.Roller.new()
	rig.file = ART + what + ".png"
	rig.from_x = x + reach
	rig.stop_x = x - 60
	rig.spins = what != "cart"
	rig.quip = quip
	host.add_rig(rig, x, y, host.tag(what))

static func burst(host, x: float, y: float, style: String, quip: String) -> void:
	var rig := Rigs.Burst.new()
	rig.style = style
	rig.quip = quip
	host.add_rig(rig, x, y, host.tag(style))

static func diver(host, x: float, y: float, what: String, quip: String, reach := 780.0) -> void:
	var rig := Drone.new() if what == "drone" else Rigs.Strike.new()
	rig.file = ART + what + ".png"
	rig.end_x = x + reach
	rig.quip = quip
	host.add_rig(rig, x, y, host.tag(what))

static func disco(host, x: float, y: float, count := 8) -> void:
	var rig := Rigs.Disco.new()
	rig.count = count
	rig.quip = "Two left feet!"
	host.add_rig(rig, x, y, host.tag("disco"))

static func double(host, x: float, y: float, reach := 460.0) -> void:
	var rig := Rigs.Double.new()
	rig.gate_art = ART + "gate.png"
	rig.gate_x = x + reach
	host.add_rig(rig, x, y)

static func retake(host, x: float, y: float) -> void:
	var rig := Rigs.Retake.new()
	rig.line = "FORM REJECTED!"
	host.add_rig(rig, x, y)
