extends "res://scripts/kit.gd"
## Chapter 6, Baarish. Bright kerb-high water is safe to swim in. Dark drains
## are not. See BAARISH.md for the story and each beat.
const ART := "res://assets/environments/baarish/"
## How far the rain leans, from 0 (straight) to 1 (a gust).
var lean := .12
var tiffin: Sprite2D
var has_tiffin := true
var weather: Node2D
var drains: Array[Node2D] = []

func _init() -> void:
	backdrop = ART + "baarish_sky.png"
	walls = [ART + "wall_a.png", ART + "wall_b.png", ART + "wall_c.png"]

# --- Rig shorthands ---
func pool(w: float) -> void:
	var rig := Rigs.Pool.new()
	rig.width = w
	add_rig(rig, cx, cy + 30)
	rig.lifts = true
	cx += w
	next_wall()

## A manhole `back` pixels before the end of the pool just laid.
func manhole(back: float) -> void:
	var rig := Rigs.Whirl.new()
	rig.quip = "Kaun khola manhole?"
	add_rig(rig, cx - back, cy + 30, tag("manhole"))
	rig.lifts = true

func wire(back: float, offset := 0.0) -> void:
	var rig := Rigs.Shock.new()
	rig.offset = offset
	rig.span = 110
	rig.period = 3.3
	rig.hold = .9
	rig.quip = "Current life lessons!"
	add_rig(rig, cx - back, cy + 30, tag("wire"))
	rig.lifts = true

func jet(dx: float) -> void:
	var rig := Rigs.Burst.new()
	rig.style = "jet"
	rig.quip = "Free car wash!"
	add_rig(rig, cx + dx, cy, tag("jet"))

func falling(dx: float) -> void:
	var rig := Rigs.Drop.new()
	rig.file = ART + "coconut.png"
	rig.quip = "Nariyal delivery!"
	add_rig(rig, cx + dx, cy, tag("drop"))

func frog(dx: float, offset := 0.0) -> void:
	var rig := Rigs.Cycle.new()
	rig.style = "frog"
	rig.offset = offset
	rig.period = 2.1
	rig.hold = .7
	rig.quip = "Mendak ji, please!"
	add_rig(rig, cx + dx, cy, tag("frog"))

func taxi(dx: float, from: float, stop := -60.0) -> void:
	var rig := Rigs.Roller.new()
	rig.file = ART + "taxi.png"
	rig.spins = false
	rig.radius = 40
	rig.speed = 290
	rig.from_x = cx + from
	rig.stop_x = cx + stop
	rig.quip = "Kaali peeli surprise!"
	add_rig(rig, cx + dx, cy, tag("taxi"))
	rig.art.ball.scale = Vector2.ONE * .62
	rig.art.ball.flip_h = true

func bijli(length: float, shots := 4, every := 1.35) -> void:
	var rig := Rigs.Strike.new()
	rig.file = ""
	rig.sound = "thunder"
	rig.end_x = cx + length
	rig.shots = shots
	rig.every = every
	rig.quip = "Bijli bill came!"
	add_rig(rig, cx + 40, cy, tag("bijli"))

func windy(w: float) -> void:
	var rig := gap(w)
	rig.quip = "Hawa said no!"
	var wind := Rigs.Gust.new()
	wind.gap = rig
	add_rig(wind, rig.position.x, rig.position.y)

func raft(w: float, y: float, period := 4.2) -> void:
	var rig := Rigs.Ferry.new()
	var from := cy
	rig.file = ART + "raft.png"
	rig.width = 132
	rig.period = period
	rig.a = Vector2(cx + 100, from - 6)
	rig.b = Vector2(cx + w - 100, y - 2)
	rig.far_x = cx + w
	rig.far_y = y
	rig.quip = "Thermocol has feelings!"
	add_rig(rig, cx, from, tag("raft"))
	rig.lifts = true
	cx += w
	cy = y
	next_wall()

func tide(w: float, rise: float, period := 5.2) -> void:
	var rig := Rigs.Tide.new()
	rig.width = w
	rig.rise = rise
	rig.period = period
	add_rig(rig, cx, cy)
	roof(w)
	next_wall()
	rig.lifts = true

func moss(dx: float, w: float) -> void:
	var rig := Rigs.Slick.new()
	rig.width = w
	add_rig(rig, cx + dx, cy)

func flood(length: float) -> void:
	var rig := Rigs.Chase.new()
	rig.end_x = cx + length
	rig.quip = "Mumbai spirit, sir!"
	rig.draw_wave = _draw_flood
	add_rig(rig, cx + 60, cy, tag("flood"))
	rig.z_index = 7

func shy(hops: Array[float]) -> void:
	var rig := Rigs.ShyGate.new()
	for hop in hops: rig.hops.append(goal.x + hop)
	add_rig(rig, goal.x, goal.y)

func save_at(y: float) -> void:
	roof(150, y)
	save()

func dog(steps: Array) -> void:
	var rig := Rigs.Thief.new()
	rig.sheet = ART + "dog"
	rig.prize = ART + "tiffin.png"
	rig.prize_at = Vector2(48, -46)
	rig.size = 42
	rig.sound = "bark"
	rig.lines = ["MOTI! NAHI!", "GOOD BOY!"]
	for i in range(1, steps.size()): rig.stops.append(Vector2(cx + steps[i][0], cy + steps[i][1]))
	rig.hand_over = func(back: bool) -> void: has_tiffin = back
	add_rig(rig, cx + steps[0][0], cy + steps[0][1])

func _layout(id: int) -> void:
	match id:
		51:
			roof(700)
			pool(420)
			roof(330)
			jet(280)
			roof(560)
			save()
			falling(330)
			roof(660)
			gap(160)
			roof(340)
			pool(520)
			bonus(-250, 125)
			finish()
		52:
			roof(560)
			pool(560)
			manhole(270)
			roof(300)
			jet(260)
			roof(520)
			gap(170)
			roof(200)
			save()
			pool(860)
			manhole(590)
			manhole(250)
			bonus(-480, 112)
			roof(260)
			falling(300)
			roof(560)
			finish()
		53:
			roof(560)
			pool(620)
			wire(300)
			roof(360)
			frog(260)
			roof(480)
			save()
			gap(180)
			roof(240, 570)
			pool(980)
			wire(700, .4)
			wire(300, 1.7)
			bonus(-500, 112)
			roof(260)
			jet(280)
			roof(560)
			finish()
		54:
			roof(520)
			tide(430, 190)
			roof(420, 410)
			gap(180)
			roof(260)
			falling(430)
			roof(620, 560)
			save()
			pool(520)
			manhole(250)
			roof(200)
			tide(430, 230)
			roof(360, 330)
			jet(260)
			roof(460)
			raft(560, 500)
			bonus(-280, 236)
			finish()
		55:
			roof(620)
			dog([[0, 0], [600, 0], [1300, 0], [2180, -30], [2900, -30]])
			roof(620)
			pool(300)
			frog(300)
			roof(620)
			gap(180)
			jet(280)
			roof(560, 570)
			pool(420)
			manhole(210)
			roof(600)
			save()
			moss(0, 320)
			roof(360)
			gap(170)
			roof(260)
			tide(420, 200)
			roof(320, 370)
			taxi(40, 820)
			roof(900)
			bonus(-480, 165)
			gap(190)
			finish()
		56:
			roof(560)
			flood(2500)
			roof(420)
			gap(160)
			roof(520)
			falling(300)
			roof(480)
			gap(180)
			roof(500, 560)
			gap(170)
			roof(600)
			save()
			pool(700)
			wire(360)
			roof(240)
			save()
			flood(2500)
			roof(520)
			moss(60, 260)
			roof(420)
			gap(180)
			jet(320)
			roof(640, 590)
			gap(190)
			bonus(-95, 165)
			roof(520)
			finish()
		57:
			roof(560)
			bijli(1150)
			roof(1240)
			gap(180)
			frog(260)
			frog(560, .9)
			roof(820, 570)
			save()
			pool(560)
			manhole(270)
			roof(180)
			bijli(1000, 4, 1.25)
			roof(1080)
			gap(170)
			roof(560)
			tide(430, 210)
			roof(320, 360)
			save()
			raft(560, 480)
			bonus(-280, 212)
			falling(440)
			roof(640)
			finish()
		58:
			roof(560)
			windy(175)
			roof(420)
			moss(0, 300)
			roof(360)
			windy(180)
			jet(300)
			roof(560, 560)
			save()
			raft(600, 480, 4.0)
			roof(300)
			windy(185)
			roof(260)
			raft(620, 560, 3.8)
			bonus(-310, 190)
			save_at(560)
			pool(760)
			wire(500)
			manhole(220)
			roof(200)
			windy(190)
			roof(460)
			finish()
		59:
			roof(520)
			taxi(40, 880)
			roof(960)
			pool(560)
			manhole(280)
			roof(300)
			frog(230, .5)
			roof(460)
			gap(185)
			save_at(570)
			tide(430, 220)
			roof(300, 350)
			raft(600, 430, 4.0)
			roof(260)
			bijli(980, 3, 1.25)
			roof(1040, 560)
			save()
			pool(980)
			wire(690, .6)
			manhole(300)
			bonus(-520, 112)
			roof(220)
			taxi(60, 900)
			roof(980)
			windy(180)
			roof(420)
			finish()
		60:
			roof(560)
			jet(270)
			roof(480)
			windy(180)
			roof(320, 580)
			pool(840)
			manhole(580)
			wire(260, .5)
			save_at(580)
			taxi(40, 860)
			roof(920)
			tide(430, 220)
			roof(320, 360)
			raft(620, 470, 3.9)
			save_at(470)
			bijli(1000, 3, 1.25)
			roof(1060, 560)
			frog(240, .3)
			roof(460)
			save()
			flood(2300)
			roof(560)
			gap(170)
			roof(560)
			falling(300)
			roof(440)
			gap(180)
			bonus(-90, 165)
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
		var item: String = ["lamp", "stall", "sign", "umbrella_b"][n % 4]
		var x: float = r.x + r.z * [.24, .78, .52][n % 3]
		var busy := false
		for rig in rigs: busy = busy or (not rig is Rigs.Step and absf(rig.position.x - x) < 120)
		if not busy: picture(ART + item + ".png", x, r.y + 2, -1)
	for rig in rigs:
		if rig is Rigs.Pool: _buoy(rig)
		elif rig is Rigs.Gap: _drain(rig.position.x - 44, rig.position.y, rig.width + 44)
		elif rig is Rigs.Ferry: _drain(rig.position.x, maxf(rig.position.y, rig.far_y), rig.far_x - rig.position.x)
	tiffin = Sprite2D.new()
	tiffin.texture = load(ART + "tiffin.png")
	tiffin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tiffin.scale = Vector2.ONE * .5
	tiffin.z_index = -1
	player.add_child(tiffin)
	weather = preload("res://scripts/rain.gd").new()
	weather.stage = self
	weather.z_index = 8
	add_child(weather)
	# The afternoon storm darkens towards evening.
	sky_sprite.modulate = Color.WHITE.lerp(Color("#7c86b8"), (street_number - 51) / 9.0)
	if street_number == 51: GameFX.make_pill_label(self, "WATER? JUMP TO SWIM UP", 590, 380, 340, 44, 20)

## The city's storm drain: dark, fast and never safe.
func _drain(x: float, y: float, w: float) -> void:
	var run := Node2D.new()
	run.position = Vector2(x, minf(y + 78, 664))
	run.z_index = -1
	run.draw.connect(func():
		run.draw_rect(Rect2(0, 0, w, 260), Color("#2a2f38"))
		run.draw_rect(Rect2(0, 0, w, 5), Color("#8f9a86"))
		for i in int(w / 13):
			var at := fposmod(i * 41.0 + clock * (320 + i % 4 * 60), w)
			run.draw_rect(Rect2(at, 7 + i % 6 * 13, minf(30, w - at), 4), Color("#5f6b5c") if i % 3 else Color("#a9b39a")))
	add_child(run)
	drains.append(run)

## A lifebuoy floats on every pool that is safe to enter.
func _buoy(rig: Rigs.Rig) -> void:
	var ring := Sprite2D.new()
	ring.texture = load(ART + "buoy.png")
	ring.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	ring.scale = Vector2.ONE * .55
	ring.position = Vector2(70, -6)
	ring.name = "Buoy"
	rig.add_child(ring)

func _room_reset() -> void:
	has_tiffin = true
	lean = .12

func _world(delta: float) -> void:
	lean = move_toward(lean, .12, delta * 1.5)
	tiffin.visible = has_tiffin and not player.dying
	tiffin.position = Vector2(20 if player.sprite.flip_h else -20, -40)
	for rig in rigs:
		if rig is Rigs.Pool: rig.get_node("Buoy").position.y = -8 + 4 * sin(clock * 3 + rig.position.x)
	for run in drains:
		if absf(run.position.x - player.position.x) < 1100: run.queue_redraw()
	if not has_tiffin and player.position.x > goal.x - 130:
		player.position.x = goal.x - 130

func _draw_flood(rig: Node2D, x: float, age: float) -> void:
	var brown := Color("#6d7f78")
	for i in 14:
		var h := 210 + 26 * sin(age * 7 + i) - i * 13
		var at := x - i * 44
		rig.draw_rect(Rect2(at - 44, -h, 46, h + 200), INK_DEEP if i == 0 else brown.darkened(i * .02))
		rig.draw_rect(Rect2(at - 44, -h - 6, 46, 14), Color("#e9f5ef"))
		rig.draw_rect(Rect2(at - 38, -h + 34 + i % 3 * 22, 26, 5), Color("#a9bdb2"))
	rig.draw_rect(Rect2(x - 2000, -30, 1400, 300), brown.darkened(.3))
	for i in 3:
		var bob := sin(age * 5 + i * 2) * 12
		rig.draw_texture_rect(load(ART + ["buoy", "coconut", "sign"][i] + ".png"), Rect2(x - 90 - i * 80, -190 + bob, 54, 54), false)
const INK_DEEP := Color("#51655f")

func _build_gate(node: Node2D) -> void:
	var door := Sprite2D.new()
	door.texture = EXIT_TEX
	door.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	door.scale = Vector2.ONE * (118.0 / EXIT_TEX.get_height())
	door.position.y = -57
	node.add_child(door)
	if street_number == 60: GameFX.make_pill_label(node, "PAPA’S OFFICE", -90, -168, 180, 36, 18)

func _ending() -> Array: return ["TIFFIN DELIVERED!", "Papa had vada pav already. It’s yours."]

## Building blocks for Aaj Ka Chakkar.
func _chunks() -> Array:
	return [
		[1, func():
			pool(roll(420, 540))
			roof(320)],
		[1, func():
			jet(roll(280, 340))
			roof(560)
			gap(roll(140, 180))
			roof(280)],
		[1, func():
			frog(roll(260, 320), roll(0, 20) * .1)
			roof(560)],
		[1, func():
			falling(roll(320, 380))
			roof(640)],
		[2, func():
			pool(600)
			manhole(roll(240, 300))
			roof(320)],
		[2, func():
			pool(640)
			wire(roll(290, 330), roll(0, 30) * .1)
			roof(320)],
		[2, func():
			# The wall is exactly as high as this tide can lift.
			var rise := roll(190, 220)
			tide(430, rise)
			roof(360, FLOOR - rise)
			roof(320, FLOOR)],
		[2, func():
			taxi(50, 900)
			roof(980)],
		[2, func():
			roof(160)
			windy(roll(160, 180))
			roof(420)],
		[3, func():
			roof(160)
			raft(roll(560, 620), roll(500, 600), 4.1)
			roof(360, FLOOR)],
		[3, func():
			bijli(980, 3, 1.25)
			roof(1040)
			gap(roll(160, 190))
			roof(300)],
		[3, func():
			pool(980)
			wire(700, roll(0, 30) * .1)
			manhole(roll(280, 320))
			roof(320)],
		[3, func():
			moss(0, 260)
			roof(360)
			windy(roll(170, 185))
			frog(roll(320, 360), roll(0, 20) * .1)
			roof(640)],
	]
