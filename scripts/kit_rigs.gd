extends RefCounted
## Reusable rigs for kit stages. The stage ticks each rig on its physics clock,
## so pausing freezes motion, tells and collisions together.
##
## A rig sets `alt` when it has caught the runner this run. pilot() tells the
## route bot how a careful player gets past; the game itself never calls it.
const FX = preload("res://scripts/game_fx.gd")
const INK := Color("#1b2033")
const GOLD := Color("#ffca42")
const CREAM := Color("#fff4d8")
const RED := Color("#ef4b4b")
const MINT := Color("#5fd6b0")

class Wall extends Node2D:
	var texture: Texture2D
	var size: Vector2
	func _ready() -> void:
		texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	func _draw() -> void:
		draw_texture_rect_region(texture, Rect2(Vector2.ZERO, size), Rect2(Vector2(get_parent().position.x, 0), size))
		draw_rect(Rect2(0, 0, 3, size.y), INK)
		draw_rect(Rect2(size.x - 3, 0, 3, size.y), INK)
		draw_rect(Rect2(0, -3, size.x, 3), INK)

class Pennant extends Node2D:
	var wave := false
	var t := 0.0
	func _process(delta: float) -> void:
		t += delta
		queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(-3, -78, 6, 78), INK)
		draw_rect(Rect2(-1, -76, 2, 76), GOLD)
		var tint := MINT if wave else Color("#b9b3c9")
		for i in 6:
			var y := -75 + roundi(3 * sin(t * 6 - i)) * int(wave) + i * 2
			draw_rect(Rect2(3 + i * 6, y - 2, 6, 24 - i * 4), INK)
			draw_rect(Rect2(3 + i * 6, y, 6, 20 - i * 4), tint)

class Rig extends Node2D:
	var stage: Node
	var key := ""
	var quip := "Oops!"
	var mark := Vector2.ZERO
	var plate := false
	var alt := false
	var age := -1.0
	var lifts := false
	## True for a rig that hangs from a ceiling. It is drawn and hit upside down.
	var over := false
	var art := {}
	func build() -> void: pass
	func reset() -> void: pass
	func tick(_p: CharacterBody2D, _dt: float) -> void: pass
	func pilot(_p: CharacterBody2D, _plan: Dictionary) -> void: pass
	func fall_distance(_x: float) -> float: return INF
	func hits(p: CharacterBody2D, box: Rect2) -> bool:
		var top := p.position.y - (76.0 if p.pull > 0 else 0.0)
		if over: box.position.y = 2 * position.y - box.end.y
		return box.intersects(Rect2(p.position.x - 13, top + 5, 26, 66))
	## Is the runner on this rig's side of the room?
	func same_side(p: CharacterBody2D) -> bool: return over == (p.pull < 0)
	func sprite(file: String, factor := 1.0) -> Sprite2D:
		var s := Sprite2D.new()
		s.texture = load(file)
		s.scale = Vector2.ONE * factor
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(s)
		return s
	## Seconds until feet that leave now at 470 px/s come down to a height
	## `up` pixels above the takeoff.
	static func airtime(up := 0.0, speed := 470.0) -> float:
		return (speed + sqrt(maxf(0, speed * speed - 1960.0 * up))) / 980.0

## A plain step up. Not a trap, only a hint for the bot.
class Step extends Rig:
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		if p.is_on_floor() and p.position.y > position.y + 8 and absf(position.x - p.position.x) < 62: plan.jump = true

## A gap. After a miss the old parapet at the takeoff no longer holds.
class Gap extends Rig:
	var width := 170.0
	var wide := false
	var drop := 0.0
	var lip: StaticBody2D
	var crack := Node2D.new()
	func build() -> void:
		z_index = 1
		quip = quip if quip != "Oops!" else ("Kite was optional?" if wide else "Mind the gap, hero!")
		plate = true
		mark = position + Vector2(-86, 0)
		lip = stage.solid(position.x - 44, position.y - (26 if over else 0), 44, 26)
		if over:
			plate = false
			mark = position + Vector2(-100, 60)
	func reset() -> void:
		lip.position.y = position.y - (26 if over else 0)
		lip.get_child(0).set_deferred("disabled", false)
		queue_redraw()
	func tick(p: CharacterBody2D, dt: float) -> void:
		if not alt: return
		if age < 0:
			if p.is_on_floor() and absf(p.position.y - position.y) < 3 and p.position.x > position.x - 40 and p.position.x < position.x + 14:
				age = 0
				FX.play(self, "crack", -5)
			return
		age += dt
		if age > .16:
			lip.get_child(0).set_deferred("disabled", true)
			lip.position.y += 620 * dt * (-1 if over else 1)
			queue_redraw()
	func _draw() -> void:
		var y := absf(lip.position.y + (26 if over else 0) - position.y) if lip else 0.0
		draw_rect(Rect2(-44, y - 3, 44, 29), INK)
		draw_rect(Rect2(-42, y, 40, 9), Color("#fff3d6"))
		draw_rect(Rect2(-42, y + 9, 40, 14), Color("#c98a66"))
		if alt:
			for x in [-34, -20, -11]: draw_line(Vector2(x, y), Vector2(x + 6, y + 21), INK, 3)
	func fall_distance(x: float) -> float:
		if not same_side(stage.player) and not (wide and stage.player.can_flip): return INF
		return absf(x - position.x - width * .5) if x > position.x - 60 and x < position.x + width + 40 else INF
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var x := p.position.x - position.x
		if p.is_on_floor() and absf(p.position.y - position.y) < 4 and x > -(60 if alt else 34) and x < 12: plan.jump = true
		if wide and p.can_flip and same_side(p):
			# Leap, then turn over to the other side of the room.
			if p.is_on_floor() and absf(p.position.y - position.y) < 4 and x > -190 and x < 0: plan.jump = true
			elif not p.is_on_floor() and not p.flip_spent and p.velocity.y * p.pull > -330 and x > -190 and x < 60: plan.jump = true
			return
		if wide and p.can_glide and not p.gliding and not p.glide_spent and p.velocity.y > -40 and x > -40 and x < width: plan.jump = true
		# Fold the kite once the far roof is underneath.
		if wide and p.gliding and x > width + 40 and x < width + 160: plan.jump = true

## Stepping stones that give way. The burnt ones do not wait.
class Tiles extends Rig:
	const PITCH := 96.0
	var count := 5
	var bad: Array = [2]
	var worse: Array = [1, 5]
	var good_art := ""
	var bad_art := ""
	var sound := "papad"
	var slabs: Array[Dictionary] = []
	func build() -> void:
		mark = position + Vector2(-90, 0)
		for i in count:
			var body: StaticBody2D = stage.solid(position.x + i * PITCH + 3, position.y, 90, 16, true)
			var face := Sprite2D.new()
			face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			face.position = Vector2(45, 16)
			body.add_child(face)
			slabs.append({"body":body, "face":face, "age":-1.0})
	func rotten() -> Array: return worse if alt else bad
	func reset() -> void:
		for i in count:
			slabs[i].age = -1.0
			slabs[i].body.position.y = position.y
			slabs[i].body.rotation = 0
			slabs[i].body.modulate.a = 1
			slabs[i].body.get_child(0).set_deferred("disabled", false)
			slabs[i].face.texture = load(bad_art if i in rotten() else good_art)
	func tick(p: CharacterBody2D, dt: float) -> void:
		for i in count:
			var s := slabs[i]
			if s.age < 0:
				var x: float = p.position.x - s.body.position.x
				if p.is_on_floor() and absf(p.position.y - position.y) < 3 and x > -8 and x < 98: s.age = 0.0
				else: continue
			var limit := .05 if i in rotten() else .55
			var before: float = s.age
			s.age += dt
			if before < limit and s.age >= limit:
				s.body.get_child(0).set_deferred("disabled", true)
				FX.play(self, sound, -4)
				FX.burst_dust(stage, s.body.position + Vector2(45, 6), Color("#f4d58a"), 6)
			if s.age > limit:
				s.body.position.y += 520 * dt * (1 + s.age)
				s.body.modulate.a = maxf(0, 1 - (s.age - limit) * 2)
			elif s.age > 0: s.face.offset.x = sin(s.age * 70) * .8
	func fall_distance(x: float) -> float:
		var u := x - position.x
		return absf(u - count * PITCH * .5) if u > -30 and u < count * PITCH + 30 else INF
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		if not p.is_on_floor():
			# Steer the landing: stop above a good tile if the next one is burnt.
			var up: float = position.y - p.position.y
			if up < 0 or p.gliding or p.velocity.y < -200: return
			var ahead: float = (p.velocity.y + sqrt(p.velocity.y * p.velocity.y + 1960 * up)) / 980 * 300
			var here := floori((p.position.x - position.x) / PITCH)
			var there := floori((p.position.x + ahead - position.x) / PITCH)
			if there in rotten() and here >= 0 and not here in rotten() and p.position.x - position.x - here * PITCH > 34: plan.drive = 0
			return
		if absf(p.position.y - position.y) > 4: return
		for i in rotten():
			var edge: float = position.x + i * PITCH
			if p.position.x > edge - 32 and p.position.x < edge + 10: plan.jump = true

## Something erupts as you arrive. After a miss it does it twice.
class Burst extends Rig:
	var style := "birds"
	var lead := 150.0
	var tall := 165.0
	const TELL := .3
	const HOLD := .55
	const LULL := .5
	var live := false
	func build() -> void:
		mark = position + Vector2(-125, 0)
		if style == "cooker": art.pot = sprite("res://assets/environments/patang/cooker.png"); art.pot.position.y = -45
	func reset() -> void:
		live = false
		queue_redraw()
	func tick(p: CharacterBody2D, dt: float) -> void:
		if age < 0:
			if p.position.x > position.x - lead and p.position.x < position.x + 30 and absf(p.position.y - position.y) < 150: age = 0
			else: return
		var before := phase()
		age += dt
		if age > TELL + HOLD + (LULL + HOLD if alt else 0.0) + .4:
			if live: live = false
			queue_redraw()
			return
		live = phase() == 1
		if live and before != 1: FX.play(self, {"birds":"flutter","cooker":"cooker","jet":"splash","flame":"swing"}.get(style, "spray"), -3)
		queue_redraw()
		if live and hits(p, Rect2(position + Vector2(-30, -tall), Vector2(60, tall))): stage.blame(self)
	func phase() -> int:
		if age < 0: return -1
		if age < TELL: return 0
		if age < TELL + HOLD: return 1
		if alt and age < TELL + HOLD + LULL: return 0
		if alt and age < TELL + HOLD * 2 + LULL: return 1
		return 2
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		if phase() in [0, 1] and p.position.x < position.x - 40 and p.position.x > position.x - 230 and absf(p.position.y - position.y) < 6: plan.drive = 0
	func _draw() -> void:
		var ph := phase()
		var shake := sin(age * 60) * 3 if ph == 0 else 0.0
		match style:
			"birds":
				for i in 7:
					if ph == 2: break
					var up := fmod(age * 420 + i * 27, tall) if ph == 1 else 0.0
					var x := -34 + i * 11 + (shake if ph == 0 else sin(age * 17 + i * 2) * 14 * int(ph == 1))
					draw_rect(Rect2(x - 9, -14 - up, 18, 12), INK)
					draw_rect(Rect2(x - 7, -12 - up, 14, 8), Color("#9aa4b8") if i % 2 else Color("#c3cad8"))
					draw_rect(Rect2(x + 5, -19 - up, 7, 8), Color("#5e6d8c"))
					if ph == 1: draw_rect(Rect2(x - 12, -22 - up if int(age * 20 + i) % 2 else -8 - up, 15, 9), CREAM)
			"cooker":
				art.pot.position.x = shake
				if ph == 1: _steam(CREAM, Color("#ffffffcc"), 90)
				elif ph == 0: draw_rect(Rect2(-6, -104, 12, 12), RED)
			"jet":
				draw_rect(Rect2(-32, -6, 64, 9), INK)
				for x in range(-26, 26, 10): draw_rect(Rect2(x, -4, 5, 5), Color("#7f8da0"))
				if ph == 0: draw_rect(Rect2(-14 + shake, -20, 28, 14), Color("#9fe0f5"))
				if ph == 1: _steam(Color("#5bbbe0"), Color("#dff6ff"), 4)
			"flame":
				draw_rect(Rect2(-26, -20, 52, 22), INK)
				draw_rect(Rect2(-22, -16, 44, 14), Color("#c2453c"))
				if ph == 0: draw_rect(Rect2(-7 + shake, -34, 14, 14), GOLD)
				if ph == 1: _steam(Color("#ff8a2e"), Color("#ffe36e"), 16)
	func _steam(edge: Color, core: Color, base: float) -> void:
		for i in 9:
			var y := base + fmod(i * 19 + age * 330, tall - base)
			var w := 26 + (y / tall) * 24 + sin(age * 30 + i) * 5
			draw_rect(Rect2(-w * .5 + sin(y * .1 + age * 12) * 5, -y - 12, w, 20), edge)
			draw_rect(Rect2(-w * .28, -y - 10, w * .56, 16), core)

## A hazard on a clock, with a count-in that always tells the truth.
class Cycle extends Rig:
	var style := "whistle"
	## Sound of the hazard coming on. Empty picks one from the style.
	var noise := ""
	var period := 2.7
	var hold := .8
	var offset := 0.0
	var span := 84.0
	var tall := 150.0
	func build() -> void:
		mark = position + Vector2(-span * .5 - 80, 0)
		if style == "whistle": art.pot = sprite("res://assets/environments/patang/cooker.png", 1.15); art.pot.position.y = -52
		if style == "frog": build_frog()
	## The two frames of whatever is hopping.
	var hop_art := ["res://assets/environments/baarish/frog_sit.png", "res://assets/environments/baarish/frog_jump.png"]
	func build_frog() -> void:
		art.frog = sprite(hop_art[0])
	func hop() -> float: return 0.0 if on() else sin(clampf((t() - _quiet()) / (period - _quiet()), 0, 1) * PI) * 215
	func _quiet() -> float: return hold + (.3 if alt else 0.0)
	func t() -> float: return fposmod(stage.clock + offset + (period * .45 if alt else 0.0), period)
	func on() -> bool: return t() < hold + (.3 if alt else 0.0)
	func tick(p: CharacterBody2D, dt: float) -> void:
		var was := fposmod(t() - dt, period)
		if was > t(): FX.nearby(p, global_position.x, noise if not noise.is_empty() else {"whistle":"cooker","wire":"zap","flame":"swing"}.get(style, "spray"), -5)
		if style == "frog":
			# On the ground it fills the lane; at the top of its hop you can run under.
			art.frog.texture = load(hop_art[0 if on() else 1])
			art.frog.position.y = -31 - hop()
			if hits(p, Rect2(position + Vector2(-34, -56 - hop()), Vector2(68, 52))): stage.blame(self)
			return
		queue_redraw()
		if on() and hits(p, Rect2(position + Vector2(-span * .5, -tall), Vector2(span, tall))): stage.blame(self)
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var x := p.position.x - position.x + span * .5
		if x < -80 or x > -16 or absf(p.position.y - position.y) > 260: return
		var need := (span + 90) / 300.0 + .12
		# A hopper needs a moment to clear head height, and comes down as slowly.
		var edge := .14 if style == "frog" else 0.0
		if on() or t() < _quiet() + edge or period - t() < need + edge: plan.drive = 0
	func _draw() -> void:
		var quiet := hold + (.3 if alt else 0.0)
		var wait := clampf((t() - quiet) / (period - quiet), 0, 1)
		match style:
			"whistle":
				for i in 3:
					draw_rect(Rect2(-27 + i * 19, -134, 16, 16), INK)
					draw_rect(Rect2(-24 + i * 19, -131, 10, 10), RED if on() or wait > (i + 1) * .3 else Color("#5b6579"))
				art.pot.position.x = sin(t() * 70) * 2 * int(on() or wait > .85)
				if on():
					for side in [-1, 1]:
						for i in 5:
							var d := fmod(i * 11 + t() * 150, span * .5)
							draw_rect(Rect2(side * d - 9, -64 - d * .9 - i * 5, 18, 18), Color("#ffffffd0"))
							draw_rect(Rect2(side * d - 7, -22 - i * 3, 14, 14), Color("#ffffffb0"))
			"wire":
				draw_rect(Rect2(-span * .5, -5, span, 8), Color("#4fa9d8"))
				draw_rect(Rect2(-span * .5, -5, span, 3), Color("#c6f1ff"))
				draw_line(Vector2(span * .5 - 8, -190), Vector2(span * .5 - 22, -4), INK, 5)
				if on() or wait > .78:
					var n := 7 if on() else 2
					for i in n:
						var x := -span * .5 + fmod(i * 37 + t() * 260, span)
						draw_polyline([Vector2(x, 0), Vector2(x + 8, -16), Vector2(x - 5, -26), Vector2(x + 5, -48 if on() else -30)], Color("#ffe45e"), 4)
				for i in 4: draw_rect(Rect2(span * .5 - 30 + i * 12, -206, 9, 9), GOLD if on() or wait > (i + 1) * .24 else INK)
			"flame":
				draw_rect(Rect2(-span * .5, -12, span, 14), INK)
				for x in range(int(-span * .5) + 6, int(span * .5) - 6, 16): draw_rect(Rect2(x, -9, 9, 8), Color("#c2453c") if on() or wait > .7 else Color("#5b3a42"))
				if on():
					for i in 8:
						var h := 60 + 70 * absf(sin(t() * 13 + i * 1.7))
						draw_rect(Rect2(-span * .5 + i * span / 8, -12 - h, span / 8 + 2, h), Color("#ff8a2e"))
						draw_rect(Rect2(-span * .5 + i * span / 8 + 3, -12 - h * .6, span / 8 - 4, h * .6), Color("#ffe36e"))

## Rolls in from the right. After a miss it stops for a think first.
class Roller extends Rig:
	var from_x := 0.0
	var stop_x := 0.0
	var speed := 260.0
	var file := "res://assets/environments/patang/tank_roll.png"
	var radius := 45.0
	var spins := true
	var x := 0.0
	var paused := 0.0
	func build() -> void:
		mark = position + Vector2(40, 0)
		art.ball = sprite(file, radius * 2 / 96.0)
		art.ball.z_index = 3
	func reset() -> void:
		x = from_x
		paused = 0
		art.ball.visible = false
		art.ball.modulate.a = 1
		_place()
	func _place() -> void: art.ball.position = Vector2(x - position.x, -radius + 2)
	func tick(p: CharacterBody2D, dt: float) -> void:
		if age < 0:
			if p.position.x < position.x or p.position.x > from_x or absf(p.position.y - position.y) > 130: return
			age = 0
			art.ball.show()
			FX.nearby(p, global_position.x, "roll", -3)
		if not art.ball.visible: return
		age += dt
		if alt and paused < .7 and x - p.position.x < 330 and x > p.position.x:
			paused += dt
			art.ball.position.x = x - position.x + sin(age * 40) * 3
			if paused >= .7: FX.nearby(p, x, "roll", -2, 1.25)
			return
		var pace := speed * (1.3 if alt and paused >= .7 else 1.0)
		x -= pace * dt
		if spins: art.ball.rotation -= pace * dt / radius
		if x < stop_x:
			art.ball.modulate.a -= dt * 4
			if art.ball.modulate.a <= 0: art.ball.hide()
		else:
			var body := Rect2(x - radius * .68, position.y - radius * 1.5, radius * 1.36, radius * 1.5)
			if hits(p, body): stage.blame(self)
		_place()
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		if age < 0 or not art.ball.visible or not p.is_on_floor() or absf(p.position.y - position.y) > 6: return
		var gap: float = x - p.position.x
		if alt and paused < .7:
			if gap > 0 and gap < 340: plan.drive = 0
			return
		var closing := speed * (1.3 if alt else 1.0) + 300
		if gap > closing * .2 and gap < closing * .42: plan.jump = true

## Falls where you were about to be. After a miss, a second one covers the wait.
class Drop extends Rig:
	var file := "res://assets/environments/patang/pot.png"
	var lead := 210.0
	var sound := "crack"
	## Where it waits before it falls, in the room.
	var top := 60.0
	var drops: Array[Dictionary] = []
	const DELAY := .3
	const FALL := .4
	func build() -> void:
		mark = position + Vector2(-215, 0)
		for i in 2:
			var s := sprite(file)
			s.z_index = 3
			drops.append({"art":s, "x":-110.0 * i, "at":DELAY + .5 * i, "done":false})
	func reset() -> void:
		for d in drops:
			d.done = false
			d.art.position = Vector2(d.x, top - position.y)
			d.art.rotation = 0
			d.art.visible = false
		drops[0].art.visible = true
		queue_redraw()
	func tick(p: CharacterBody2D, dt: float) -> void:
		if age < 0:
			if p.position.x < position.x - lead or p.position.x > position.x + 40 or absf(p.position.y - position.y) > 130: return
			age = 0
		age += dt
		queue_redraw()
		for i in (2 if alt else 1):
			var d := drops[i]
			if d.done: continue
			d.art.visible = age > d.at - .3
			var t := clampf((age - d.at) / FALL, 0, 1)
			d.art.position = Vector2(d.x + sin(age * 50) * 3 * int(t <= 0), lerpf(top - position.y, -24, t * t))
			d.art.rotation = t * 1.4
			if t > .35 and hits(p, Rect2(position + d.art.position - Vector2(27, 27), Vector2(54, 54))): stage.blame(self)
			if t >= 1:
				d.done = true
				d.art.hide()
				FX.nearby(p, global_position.x, sound, -3)
				FX.burst_dust(stage, position + Vector2(d.x, -10), Color("#df8054"), 9)
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		if age < 0 or absf(p.position.y - position.y) > 6: return
		var wait := position.x - (185 if alt else 95)
		if p.position.x < wait + 30 and p.position.x > wait - 30 and not (drops[0].done and (not alt or drops[1].done)): plan.drive = 0
	func _draw() -> void:
		if age < 0: return
		for i in (2 if alt else 1):
			if drops[i].done: continue
			var w := 60.0 * clampf(age / (drops[i].at + FALL), .2, 1)
			draw_rect(Rect2(drops[i].x - w * .5, -4, w, 6), Color("#1b203399"))

## A washing line. After a miss the first landing only stretches it.
class Bounce extends Rig:
	var half := 74.0
	var power := 735.0
	var file := "res://assets/environments/patang/saree_pink.png"
	var spent := false
	var sag := 0.0
	func build() -> void:
		lifts = true
		mark = position + Vector2(-half - 60, 60)
		quip = "Stretchy saree!"
		for i in 3:
			var s := sprite(file, .8)
			s.z_index = -1
			s.position = Vector2(-48 + i * 48, 46)
			art[i] = s
	func reset() -> void:
		spent = false
		sag = 0
	func tick(p: CharacterBody2D, dt: float) -> void:
		sag = move_toward(sag, 0, dt * 90)
		queue_redraw()
		for i in 3: art[i].position.y = 46 + sag
		if p.velocity.y >= 0 and absf(p.position.x - position.x) < half + 10 and p.position.y > position.y - 10 and p.position.y < position.y + 26:
			var weak := alt and not spent
			spent = true
			p.position.y = position.y - 11
			p.velocity.y = -power * (.62 if weak else 1.0)
			p.glide_spent = false
			p._set_glide(false)
			p.glide_spent = false
			sag = 26
			FX.play(self, "boing", -5, .8 if weak else 1.1)
	func fall_distance(x: float) -> float:
		return absf(x - position.x) if not key.is_empty() and absf(x - position.x) < half + 190 else INF
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var x := p.position.x - position.x
		if p.is_on_floor() and x > -half - 150 and x < -half - 40 and p.position.y > position.y + 20: plan.jump = true
		if not p.is_on_floor() and absf(x) < half + 90 and not (spent and p.velocity.y < 0 and (not alt or p.velocity.y < -500 or p.position.y < position.y - 150)):
			plan.drive = 0 if absf(x) < 26 else -signf(x)
		if alt and spent and not p.is_on_floor() and p.position.y > position.y - 125 and p.velocity.y > -500 and absf(x) < half + 90:
			plan.drive = 0 if absf(x) < 26 else -signf(x)
	func _draw() -> void:
		for side in [-1, 1]:
			draw_rect(Rect2(side * (half + 14) - 4, -26, 8, stage.FLOOR - position.y + 26), INK)
			draw_rect(Rect2(side * (half + 14) - 2, -24, 4, stage.FLOOR - position.y + 24), Color("#b08a5e"))
		draw_polyline([Vector2(-half - 14, -8), Vector2(-half * .5, sag * .8), Vector2(0, sag), Vector2(half * .5, sag * .8), Vector2(half + 14, -8)], INK, 7)
		draw_polyline([Vector2(-half - 14, -8), Vector2(-half * .5, sag * .8), Vector2(0, sag), Vector2(half * .5, sag * .8), Vector2(half + 14, -8)], CREAM, 3)

## A glass-coated string over a wide gap. It only wants your kite.
class Cutter extends Rig:
	var gap: Gap
	var reach := 200.0
	var middle := 0.0
	var speed := 1.9
	func build() -> void: middle = position.y - 100
	func level_at(ahead := 0.0) -> float: return middle + 105 * sin((stage.clock + ahead) * speed * (1.25 if alt else 1.0) + position.x)
	func tick(p: CharacterBody2D, _dt: float) -> void:
		alt = gap.alt
		queue_redraw()
		if p.gliding and absf(p.position.x - position.x) < 32 and absf(p.position.y - 60 - level_at()) < 28:
			p._set_glide(false)
			p.can_glide = false
			gap.quip = "Kaata hai!"
			FX.play(self, "zap", -6, 1.5)
			FX.burst_dust(stage, p.position - Vector2(0, 90), RED, 10)
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var takeoff := gap.position.x - (60 if gap.alt else 34)
		var x := p.position.x - takeoff
		if not p.is_on_floor() or x < -26 or x > 40 or absf(p.position.y - gap.position.y) > 5: return
		var t := (position.x - p.position.x) / 300.0
		var y := p.position.y - 115 + 85 * maxf(0, t - .6) - 60
		for k in [-.18, -.09, 0.0, .09, .18]:
			if absf(y - level_at(t + k)) < 50:
				plan.drive = 0
				plan.jump = false
				plan.hold = true
				return
	func _draw() -> void:
		var y := level_at() - position.y
		draw_line(Vector2(-130, y - 26), Vector2(130, y + 26), Color("#ffffffb0"), 9)
		draw_line(Vector2(-130, y - 26), Vector2(130, y + 26), RED, 5)
		for i in 7:
			var at := Vector2(-120 + i * 40, y - 24 + i * 8)
			draw_rect(Rect2(at - Vector2(5, 5), Vector2(10, 10)), CREAM if (i + int(stage.clock * 8)) % 3 else GOLD)

## Warm air that lifts an open kite. After a miss it comes in breaths.
class Updraft extends Rig:
	var gap: Gap
	var width := 230.0
	var top := 200.0
	func on() -> bool: return not alt or fmod(stage.clock, 2.1) < 1.5
	func tick(p: CharacterBody2D, dt: float) -> void:
		if gap: alt = gap.alt
		queue_redraw()
		if p.gliding and on() and p.position.x > position.x and p.position.x < position.x + width and p.position.y > top - 50:
			p.velocity.y = move_toward(p.velocity.y, -235, 1500 * dt)
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		if p.gliding and p.position.x > position.x + width * .5 and p.position.x < position.x + width + 10 and p.position.y > top - 22:
			plan.drive = 0 if p.position.x < position.x + width * .62 else -1
	func _draw() -> void:
		var strong := on()
		for i in 13:
			var x := fmod(i * 61.0, width - 20) + 8 + sin(stage.clock * 3 + i) * 7
			var span := position.y + 120 - top
			var y := 120 - fmod(stage.clock * (260 if strong else 40) + i * 53, span)
			var leaf := Color("#7ed07a") if i % 3 else Color("#ffe08a")
			draw_rect(Rect2(x, y, 6, 44 if strong else 8), Color("#ffffffa0"))
			draw_rect(Rect2(x - 6, y - 12, 18, 12), Color(INK, .9 if strong else .3))
			draw_rect(Rect2(x - 3, y - 9, 12, 6), Color(leaf, 1.0 if strong else .45))

## Takes something you need and keeps it just out of reach. Costs no attempt.
class Thief extends Rig:
	var sheet := "res://assets/environments/patang/monkey"
	var prize := "res://assets/environments/patang/kite_red.png"
	var prize_at := Vector2(-6, -112)
	var prize_scale := .5
	var size := 48.0
	var sound := "monkey"
	var lines := ["MERI PATANG!", "KITE BACK!"]
	## Called with true when the runner has it back, false when it is taken.
	var hand_over: Callable
	var stops: Array[Vector2] = []
	var at := 0
	var holding := false
	var done := false
	func build() -> void:
		art.body = sprite(sheet + "_sit.png")
		art.prize = sprite(prize, prize_scale)
		stops.push_front(position)
	func reset() -> void:
		if done or stage.player.spawn.x > stops[-1].x:
			done = true
			hide()
			return
		at = 0
		holding = false
		position = stops[0]
	func tick(p: CharacterBody2D, dt: float) -> void:
		if done: return
		var home: Vector2 = stops[at]
		var moving := position.distance_to(home) > 6
		if moving:
			var before := position
			position.x = move_toward(position.x, home.x, 470 * dt)
			var whole := absf(stops[at].x - stops[at - 1].x)
			var u := 1 - absf(home.x - position.x) / maxf(1, whole)
			position.y = lerpf(stops[at - 1].y, home.y, u) - absf(sin(u * PI * maxf(1, roundf(whole / 200)))) * 60
			art.body.flip_h = position.x < before.x
		art.body.texture = load(sheet + "_%s.png" % ("sit" if not moving else ("run" if int(stage.clock * 12) % 2 else "run2")))
		art.body.position = Vector2(0, -size + (absf(sin(stage.clock * 9)) * -5 if holding and not moving else 0.0))
		art.prize.visible = holding
		art.prize.position = prize_at
		if moving: return
		if p.gliding or p.dying: return
		var near := absf(p.position.x - position.x)
		if not holding:
			if near < 120 and absf(p.position.y - position.y) < 130:
				holding = true
				hand_over.call(false)
				at = 1
				stage._notify_player(lines[0])
				FX.play(self, sound, -3)
		elif at < stops.size() - 1:
			if near < 130:
				at += 1
				FX.play(self, sound, -4, 1.1)
		elif near < 46 and absf(p.position.y - position.y) < 90:
			done = true
			hand_over.call(true)
			FX.play(self, "checkpoint", -4)
			FX.burst_dust(stage, position - Vector2(0, 80), GOLD, 12)
			stage._notify_player(lines[1])
			var away := create_tween()
			away.tween_property(self, "position", position + Vector2(260, -460), .8)
			away.tween_callback(hide)

## Dives at the runner's shadow. After a miss it aims ahead instead.
class Strike extends Rig:
	var end_x := 0.0
	var shots := 4
	var every := 1.35
	var file := "res://assets/environments/patang/kite_rival.png"
	var sound := "swing"
	var target := 0.0
	var shot := -1
	const AIM := .62
	func build() -> void:
		mark = position + Vector2(-60, 0)
		if not file.is_empty():
			art.body = sprite(file)
			art.body.z_index = 4
	func reset() -> void:
		shot = -1
		if art.has("body"): art.body.hide()
		queue_redraw()
	func tick(p: CharacterBody2D, dt: float) -> void:
		if age < 0:
			if p.position.x < position.x or p.position.x > end_x or not p.is_on_floor(): return
			age = 0
		if p.position.x > end_x and fmod(age, every) > AIM + .3:
			age += 0
			if art.has("body"): art.body.visible = false
			queue_redraw()
			return
		age += dt
		var n := int(age / every)
		var t := fmod(age, every)
		if n >= shots and shot == n - 1:
			if art.has("body"): art.body.visible = false
			queue_redraw()
			if n > shots: return
		if n >= shots: return
		if n != shot:
			shot = n
			target = clampf(p.position.x + (p.velocity.x * .62 if alt else 0.0), position.x - 40, end_x)
			FX.play(self, "tap", -10, 1.5)
		if art.has("body"):
			art.body.show()
			var u := clampf((t - AIM) / .13, 0, 1)
			var hover := Vector2(target - position.x + sin(age * 7) * 16, -330)
			art.body.position = hover.lerp(Vector2(target - position.x, -40), u) if t < AIM + .3 else Vector2(target - position.x, lerpf(-40, -330, clampf((t - AIM - .3) / .35, 0, 1)))
			art.body.rotation = PI * smoothstep(.3, AIM, t) * float(t < AIM + .3)
		if t >= AIM and t - dt < AIM: FX.play(self, sound, -3, 1.2)
		if t > AIM + .05 and t < AIM + .28 and hits(p, Rect2(target - 32, position.y - 175, 64, 175)): stage.blame(self)
		queue_redraw()
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		if age < 0 or shot < 0 or shot >= shots or int(age / every) >= shots: return
		var t := fmod(age, every)
		if alt and t < AIM + .3 and target > p.position.x + 30 and target - p.position.x < 200 and p.is_on_floor() and target - p.position.x < 110: plan.drive = 0
	func _draw() -> void:
		if age < 0 or shot < 0 or int(age / every) >= shots: return
		var t := fmod(age, every)
		if t > AIM + .3: return
		var x := target - position.x
		var w := 74 - 40 * minf(1, t / AIM)
		draw_rect(Rect2(x - w * .5, -4, w, 7), RED)
		for side in [-1, 1]: draw_rect(Rect2(x + side * w * .5 - 4, -20, 8, 18), RED)
		if sound == "thunder" and t > AIM:
			draw_polyline([Vector2(x - 20, -600), Vector2(x + 16, -390), Vector2(x - 18, -270), Vector2(x + 12, -120), Vector2(x, 0)], Color("#fff7b8"), 18)
			draw_polyline([Vector2(x - 20, -600), Vector2(x + 16, -390), Vector2(x - 18, -270), Vector2(x + 12, -120), Vector2(x, 0)], Color.WHITE, 8)

## A platform that ferries across a gap. After a miss it runs on the other beat.
class Ferry extends Rig:
	var a := Vector2.ZERO
	var b := Vector2.ZERO
	var period := 4.2
	var width := 118.0
	var file := "res://assets/environments/patang/lantern.png"
	var far_x := 0.0
	var far_y := 0.0
	var count := 1
	var bodies: Array[AnimatableBody2D] = []
	var leaving := false
	func build() -> void:
		mark = position + Vector2(-90, 0)
		plate = true
		for i in count:
			var body := AnimatableBody2D.new()
			body.sync_to_physics = false
			var shape := CollisionShape2D.new()
			var bounds := RectangleShape2D.new()
			bounds.size = Vector2(width, 18)
			shape.shape = bounds
			shape.position.y = 9
			shape.one_way_collision = true
			body.add_child(shape)
			body.z_index = 2
			stage.add_child(body)
			var s := Sprite2D.new()
			s.texture = load(file)
			s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			s.scale = Vector2.ONE * width / s.texture.get_width()
			s.position.y = s.texture.get_height() * s.scale.y * .5 - 8
			body.add_child(s)
			bodies.append(body)
	func where(ahead := 0.0, _i := 0) -> Vector2:
		var u := .5 - .5 * cos((stage.clock + ahead) * TAU / period + (PI if alt else 0.0))
		return a.lerp(b, u)
	func reset() -> void:
		leaving = false
		tick(null, 0)
	func tick(_p: CharacterBody2D, _dt: float) -> void:
		for i in count: bodies[i].position = where(0, i)
	func fall_distance(x: float) -> float:
		return absf(x - (position.x + far_x) * .5) if x > position.x - 50 and x < far_x + 40 else INF
	## The platform the runner stands on, or -1.
	func riding(p: CharacterBody2D) -> int:
		for i in count:
			var off := p.position - bodies[i].position
			if absf(off.x) < width * .5 + 20 and absf(off.y) < 20 and p.velocity.y >= -20: return i
		return -1
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var on := riding(p)
		if on >= 0 and p.position.x > position.x and p.position.x < far_x:
			var up := p.position.y - far_y
			var land := p.position.x + 300 * airtime(minf(up, 105))
			# Stay centred until the far side is one jump away.
			var x := p.position.x - bodies[on].position.x
			plan.drive = 0 if absf(x) < 14 else -signf(x)
			leaving = up < 96 and land > far_x + 26
			if leaving:
				plan.drive = 1
				plan.jump = true
			else: plan.hold = true
			return
		var edge := position.x - 30
		if p.is_on_floor() and p.position.x > edge - 26 and p.position.x < position.x + 14 and absf(p.position.y - position.y) < 5:
			leaving = false
			for i in count:
				var t := airtime(minf(p.position.y - where(.8, i).y, 105))
				var then := where(t, i)
				if p.position.y - then.y < 100 and absf(p.position.x + 300 * t - then.x) < width * .5 - 16:
					plan.jump = true
					return
			plan.drive = 0
			plan.jump = false
			plan.hold = true
		elif not leaving and not p.is_on_floor() and p.position.x > position.x - 60 and p.position.x < far_x - 80 and p.velocity.y > 0:
			var x := INF
			for body in bodies:
				if absf(p.position.x - body.position.x) < absf(x) and body.position.y > p.position.y - 10: x = p.position.x - body.position.x
			if x == INF: return
			if absf(x) < 20: plan.drive = 0
			elif x > 20: plan.drive = -1

## A giant wheel to ride across. After a miss it turns the other way.
class Wheel extends Ferry:
	var radius := 185.0
	func build() -> void:
		count = 6
		width = 104
		period = 10.0
		file = "res://assets/environments/mela/gondola.png"
		super()
		for body in bodies:
			var roof := Sprite2D.new()
			roof.texture = load("res://assets/environments/mela/canopy.png")
			roof.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			roof.scale = Vector2.ONE * .9
			roof.position.y = -54
			roof.modulate.a = .55
			body.add_child(roof)
	func hub() -> Vector2: return Vector2((position.x + far_x) * .5, position.y - 70)
	func where(ahead := 0.0, i := 0) -> Vector2:
		var angle: float = (stage.clock + ahead) * TAU / period + i * TAU / count
		return hub() + Vector2(-cos(angle), -sin(angle) * (-1 if alt else 1)) * radius
	func tick(p: CharacterBody2D, dt: float) -> void:
		super(p, dt)
		queue_redraw()
	func _draw() -> void:
		var at := hub() - position
		for side in [-1, 1]: draw_line(at, at + Vector2(side * 90, 330), Color("#8794b0"), 12)
		for ring in [[radius + 6, INK, 16.0], [radius + 6, Color("#ef4f8b"), 9.0], [radius * .55, Color("#ffca42"), 4.0]]: draw_arc(at, ring[0], 0, TAU, 40, ring[1], ring[2])
		for i in count: draw_line(at, where(0, i) - position, Color("#ffca42"), 4)
		for i in 24:
			var angle: float = i * TAU / 24 + stage.clock * .3
			draw_rect(Rect2(at + Vector2(cos(angle), sin(angle)) * (radius + 6) - Vector2(4, 4), Vector2(8, 8)), [Color("#ffe36e"), Color("#8ff0e0"), CREAM][(i + int(stage.clock * 4)) % 3])
		draw_circle(at, 20, INK)
		draw_circle(at, 14, GOLD)

## A stage where up is down. After its gap catches you, the edge moves.
class Field extends Rig:
	var gap: Gap
	var width := 900.0
	## Above zero, the field blinks: seconds per cycle, and seconds lit.
	var period := 0.0
	var lit := 3.2
	func build() -> void: z_index = -1
	func start() -> float: return position.x + (90.0 if gap and gap.alt else 0.0)
	func beat() -> float: return fposmod(stage.clock + position.x * .002, period - (.5 if gap and gap.alt else 0.0))
	func on() -> bool: return period <= 0 or beat() < lit
	func tick(p: CharacterBody2D, _dt: float) -> void:
		queue_redraw()
		if on() and p.position.x > start() and p.position.x < position.x + width: stage.want_pull = -1.0
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var x := p.position.x - start()
		if period > 0 and p.is_on_floor() and p.pull > 0 and x > -40 and x < 8 and beat() > .2 and not (on() and x > 0): plan.drive = 0
	func _draw() -> void:
		var x0 := start() - position.x
		var glow := .2 if on() else .05
		draw_rect(Rect2(x0, 0, width - x0, 420), Color("#c86bff", glow))
		for side in [x0, width - 6]:
			for i in 14: draw_rect(Rect2(side, i * 30 + 4, 6, 20), Color("#ffd7ff", .95 if on() else .3))
		if period > 0:
			for i in 4: draw_rect(Rect2(x0 - 34, 330 - i * 26, 16, 16), Color("#ff9cf5") if on() and beat() < lit * (1 - i * .25) else INK)
		if not on(): return
		for i in int((width - x0) / 46):
			var y := 400 - fposmod(stage.clock * 150 + i * 89, 390)
			var x := x0 + 22 + i * 46
			draw_polyline([Vector2(x - 9, y + 9), Vector2(x, y), Vector2(x + 9, y + 9)], Color("#ffe3ff", .75), 4)

## Too tall to jump. Take the other side of the room.
class Barrier extends Rig:
	var tall := 270.0
	func build() -> void: stage.solid(position.x - 24, position.y if over else position.y - tall, 48, tall)
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var x := p.position.x - position.x
		if not p.can_flip or not same_side(p) or x < -330 or x > -40: return
		if p.is_on_floor(): plan.jump = true
		elif not p.flip_spent and p.velocity.y * p.pull > -330: plan.jump = true
	func _draw() -> void:
		draw_rect(Rect2(-27, -tall - 3, 54, tall + 3), INK)
		for i in int(tall / 30):
			draw_rect(Rect2(-24, -tall + i * 30, 48, 30), Color("#ef4f8b") if i % 2 else CREAM)
			draw_rect(Rect2(-24, -tall + i * 30, 48, 4), Color("#ffffff60"))
		draw_rect(Rect2(-32, -tall - 12, 64, 14), INK)
		draw_rect(Rect2(-29, -tall - 9, 58, 8), GOLD)

## Runs you down from behind. After a miss it starts closer.
class Chase extends Rig:
	var end_x := 0.0
	var speed := 248.0
	var x := 0.0
	var draw_wave: Callable
	func build() -> void: mark = position + Vector2(-40, 0)
	func reset() -> void:
		x = position.x - (330 if alt else 460)
		queue_redraw()
	func tick(p: CharacterBody2D, dt: float) -> void:
		if age < 0:
			if p.position.x < position.x: return
			age = 0
			FX.play(self, "wah", -4)
		if x >= end_x: return
		age += dt
		x += speed * dt
		if p.position.x - x > 620: x = p.position.x - 620
		queue_redraw()
		if p.position.x < x + 12: stage.blame(self)
	func _draw() -> void:
		if age >= 0 and x < end_x and draw_wave.is_valid(): draw_wave.call(self, x - position.x, age)

## An exit that would rather not. Moves once or twice, then gives up.
class ShyGate extends Rig:
	var hops: Array[float] = []
	var hop := 0
	func reset() -> void:
		hop = 0
		stage.goal.x = position.x
		stage.gate.position = stage.goal
	func tick(p: CharacterBody2D, dt: float) -> void:
		if hop < hops.size() and p.position.x > stage.goal.x - 135:
			stage.goal.x = hops[hop]
			hop += 1
			FX.play(self, "boing", -4, 1.2)
			stage._notify_player(["TOO SLOW!", "ALMOST!", "OKAY, FINE."][mini(hop - 1, 2)])
		stage.gate.position.x = move_toward(stage.gate.position.x, stage.goal.x, 760 * dt)
		stage.gate.position.y = stage.goal.y - 40 * sin(clampf(absf(stage.goal.x - stage.gate.position.x) / 200, 0, 1) * PI)

## Water you can swim in: bright, level with the kerb, safe to fall into.
class Pool extends Rig:
	var width := 500.0
	var far_y := 0.0
	func build() -> void:
		z_index = 6
	func tick(p: CharacterBody2D, _dt: float) -> void:
		queue_redraw()
		if p.position.x > position.x - 4 and p.position.x < position.x + width + 4: p.water_y = position.y
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var left := position.x + width - p.position.x
		if left > 0 and left < 62 and p.afloat() and not p.is_on_floor(): plan.jump = true
	func _draw() -> void: water(self, 0, width, 0, 700 - position.y + 140, stage.clock)
	static func water(on: Node2D, x: float, w: float, y: float, deep: float, t: float, tint := Color("#2f93a8")) -> void:
		on.draw_rect(Rect2(x, y + 6, w, deep), Color(tint, .5))
		on.draw_rect(Rect2(x, y + 60, w, deep - 54), Color(tint.darkened(.45), .4))
		for i in int(w / 16):
			var at := x + i * 16
			var up := roundf(3 * sin(t * 3.4 + at * .045))
			on.draw_rect(Rect2(at, y + up, 16, 9), tint.lightened(.18))
			on.draw_rect(Rect2(at, y + up - 3, 16, 4), Color("#e6fbff"))
			if i % 5 == 2: on.draw_rect(Rect2(at + 8 * sin(t + i), y + 26 + i % 3 * 17, 22, 3), Color("#d6f6ff70"))

## An open manhole under the water. After a miss it drifts to meet you.
class Whirl extends Rig:
	var x := 0.0
	func build() -> void:
		z_index = 7
		mark = position + Vector2(-130, -14)
	func reset() -> void: x = 0
	func tick(p: CharacterBody2D, dt: float) -> void:
		var dx := p.position.x - position.x - x
		if alt and absf(dx) < 300 and age < 0:
			age = 0
			FX.play(self, "drip", -4, .7)
		if age >= 0:
			age += dt
			x = move_toward(x, -105, 150 * dt)
		if absf(dx) < 130 and p.afloat(): p.position.x -= signf(dx) * 38 * dt
		queue_redraw()
		if absf(dx) < 30 and p.position.y > position.y + 12 and p.position.y < position.y + 190: stage.blame(self, "fall")
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var dx := p.position.x - position.x - x
		if alt and dx > -210 and dx < -70 and x > -104: plan.drive = 0
		elif dx > -78 and dx < -40 and not p.is_on_floor() and p.velocity.y > -170: plan.jump = true
	func _draw() -> void:
		for i in 7:
			var w := 88 - i * 11 + 5 * sin(stage.clock * 8 + i)
			var sway := sin(stage.clock * 9 + i * .9) * 7
			draw_rect(Rect2(x - w * .5 + sway, i * 15, w, 9), INK if i % 2 else Color("#dffaff"))
			draw_rect(Rect2(x - w * .3 + sway, i * 15 + 2, w * .6, 5), Color("#1d5f74"))

## A loose wire dipping into the water. The lamps count in each surge.
class Shock extends Cycle:
	func build() -> void:
		style = "wire"
		z_index = 7
		super()
		mark = position + Vector2(-span * .5 - 70, -14)
	func tick(p: CharacterBody2D, dt: float) -> void:
		var was := fposmod(t() - dt, period)
		if was > t(): FX.nearby(p, global_position.x, "zap", -6)
		queue_redraw()
		if on() and hits(p, Rect2(position + Vector2(-span * .5, -6), Vector2(span, 170))): stage.blame(self, "fan")
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var x := p.position.x - position.x + span * .5
		if x < -90 or x > -18: return
		if on() or period - t() < (span + 120) / 225.0 + .1: plan.drive = 0

## A street that fills and drains. The wall ahead is only low at high tide.
class Tide extends Rig:
	var width := 420.0
	var rise := 200.0
	var period := 5.2
	func build() -> void:
		lifts = true
		z_index = 6
		mark = position + Vector2(60, 0)
	## How far the water stands above the street.
	func depth() -> float: return maxf(-30, rise * .5 - 45 - (rise * .5 + 15) * cos(stage.clock * TAU / period + (PI * .8 if alt else 0.0)))
	func tick(p: CharacterBody2D, _dt: float) -> void:
		queue_redraw()
		if depth() > 0 and p.position.x > position.x and p.position.x < position.x + width: p.water_y = position.y - depth()
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var left := position.x + width - p.position.x
		if left > 0 and left < 56 and p.afloat() and p.position.y - (position.y - rise) < 96: plan.jump = true
	func _draw() -> void:
		if depth() > -4: Pool.water(self, 0, width, -depth(), depth() + 4, stage.clock)
		for i in int(rise / 40):
			draw_rect(Rect2(width - 12, -i * 40 - 26, 12, 4), CREAM)
			draw_rect(Rect2(width - 8, -i * 40 - 12, 8, 3), Color("#ffffff80"))

## Wind across a gap. The rain leans over before it blows.
class Gust extends Rig:
	var gap: Gap
	var period := 2.9
	var hold := 1.15
	func t(ahead := 0.0) -> float: return fposmod(stage.clock + ahead + position.x * .001, period)
	func on(ahead := 0.0) -> bool: return t(ahead) < hold + (.35 if gap.alt else 0.0)
	func tick(p: CharacterBody2D, dt: float) -> void:
		if absf(p.position.x - position.x) > 640: return
		stage.lean = move_toward(stage.lean, 1.0 if on(.3) else .12, dt * 5)
		if on() and not on(-dt): FX.nearby(p, global_position.x, "gust", -5)
		if on() and not p.is_on_floor() and p.position.x > gap.position.x - 44 and p.position.x < gap.position.x + gap.width + 10: p.position.x -= 165 * dt
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var x := p.position.x - gap.position.x + (60 if gap.alt else 34)
		if not p.is_on_floor() or x < -26 or x > 40 or absf(p.position.y - gap.position.y) > 5: return
		if on() or on(.45) or on(.85):
			plan.drive = 0
			plan.jump = false
			plan.hold = true

## Moss and engine oil. Shoes do not argue with it.
class Slick extends Rig:
	var width := 320.0
	func tick(p: CharacterBody2D, _dt: float) -> void:
		if p.is_on_floor() and absf(p.position.y - position.y) < 6 and p.position.x > position.x and p.position.x < position.x + width: p.traction = .4
	func _draw() -> void:
		draw_rect(Rect2(0, 0, width, 7), Color("#5a8f4a"))
		for i in int(width / 24):
			draw_rect(Rect2(i * 24 + 3, -2, 15, 4), Color("#8bc46a"))
			draw_rect(Rect2(i * 24 + 8, 5, 6, 5 + i % 3 * 3), Color("#4a7a3d"))

## Studio lights dropping one after another. Too fast to stand on, unless
## somebody shouts CUT. After a miss they are being hoisted instead.
class Lamps extends Ferry:
	const FIRST := 170.0
	const PITCH := 205.0
	const TOP := -110.0
	const DROP := 960.0
	var stagger := .02
	## The bot's next lamp.
	var aim := 0
	func build() -> void:
		width = 112
		file = "res://assets/environments/filmy/lamp.png"
		period = 2.5 if period == 4.2 else period
		super()
	func where(ahead := 0.0, i := 0) -> Vector2:
		var u := fposmod((stage.clock + ahead) / (period * (1.12 if alt else 1.0)) + i * stagger, 1.0)
		return Vector2(position.x + FIRST + i * PITCH, TOP + DROP * (1 - u if alt else u))
	func tick(p: CharacterBody2D, dt: float) -> void:
		super(p, dt)
		queue_redraw()
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var on := riding(p)
		if p.position.x < position.x - 70 or p.position.x > far_x + 20: return
		if on >= 0 and p.is_on_floor():
			aim = on + 1
			plan.drive = 1
			plan.jump = true
			return
		if p.is_on_floor():
			if p.position.x > position.x + 14: return
			plan.jump = false
			if p.position.x < position.x - 52: return
			plan.drive = 0
			plan.hold = true
			# Would the row make a staircase if it stopped just after takeoff?
			var from := position.y
			for i in count:
				var y := where(.13, i).y
				if from - y > 62 or y - from > 110: return
				from = y
			if from - far_y > 62: return
			aim = 0
			plan.drive = 1
			plan.hold = false
			plan.jump = true
			return
		if not p.cut_spent and p.velocity.y > -400: plan.jump = true
		if aim < count:
			var x: float = bodies[aim].position.x - p.position.x
			plan.drive = 0 if absf(x) < 12 else signf(x)
	func _draw() -> void:
		for i in count:
			var at := where(0, i) - position
			draw_line(Vector2(at.x - 34, -700), at + Vector2(-34, 0), INK, 3)
			draw_line(Vector2(at.x + 34, -700), at + Vector2(34, 0), INK, 3)
			for k in 3: draw_rect(Rect2(at.x - 5, (at.y - 50 - k * 26) if not alt else (at.y + 78 + k * 26), 10, 12), Color("#fff3a8", (.0 if stage.held > 0 else .7) - k * .2))

## A clapboard the size of a door. It opens for less time than you need.
class Clapper extends Cycle:
	func build() -> void:
		style = "clapper"
		span = 150
		period = 2.0
		hold = 1.45
		tall = 200
		super()
	func _quiet() -> float: return hold + (.12 if alt else 0.0)
	func on() -> bool: return t() < _quiet()
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var x := p.position.x - position.x + span * .5
		if absf(p.position.y - position.y) > 200 or x > span + 30 or x < -110: return
		if not p.is_on_floor():
			if not p.cut_spent and x > -60 and not on(): plan.jump = true
			return
		if x < -58: return
		if x > -14: return
		if on() or t() > _quiet() + .1: plan.drive = 0
		else: plan.jump = true
	func _draw() -> void:
		var shut := on()
		var rest := clampf((t() - _quiet()) / .1, 0, 1) * clampf((period - t()) / .12, 0, 1)
		var lift := 0.0 if shut else 128.0 * rest
		for side in [-1, 1]:
			draw_rect(Rect2(side * (span * .5 + 6) - 6, -330, 12, 330), INK)
			draw_rect(Rect2(side * (span * .5 + 6) - 3, -330, 6, 330), Color("#6b7596"))
		var y := -tall - lift
		draw_rect(Rect2(-span * .5, y, span, tall), INK)
		draw_rect(Rect2(-span * .5 + 5, y + 34, span - 10, tall - 40), Color("#2b3044"))
		for i in 6:
			var x := -span * .5 + 4 + i * 24
			draw_colored_polygon(PackedVector2Array([Vector2(x, y + 28), Vector2(x + 9, y + 6), Vector2(x + 22, y + 6), Vector2(x + 13, y + 28)]), CREAM)
		for i in 3: draw_rect(Rect2(-span * .5 + 16, y + 54 + i * 34, span - 32 - i * 22, 5), Color("#8b96b5"))
		draw_rect(Rect2(-span * .5, y + tall - 8, span, 8), RED)
		for i in 3: draw_rect(Rect2(-29 + i * 22, -tall - 150, 14, 14), MINT if not shut else (GOLD if t() > hold * (i + 1) * .3 else INK))

## The stunt double. He hits every mark you hit, a little later. The gate
## stays up only while somebody stands on the cross.
class Double extends Rig:
	const LAG := 108
	var gate_x := 0.0
	var gate_art := "res://assets/environments/filmy/gate.png"
	var film: Array[Dictionary] = []
	var body: StaticBody2D
	var lift := 0.0
	var waited := 0.0
	func build() -> void:
		z_index = 1
		body = stage.solid(gate_x - 24, position.y - 300, 48, 300)
		art.gate = Sprite2D.new()
		art.gate.texture = load(gate_art)
		art.gate.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.gate.scale = Vector2(.42, 1.62)
		art.gate.position = Vector2(24, 150)
		body.add_child(art.gate)
		art.twin = Sprite2D.new()
		art.twin.region_enabled = true
		art.twin.region_filter_clip_enabled = true
		art.twin.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		art.twin.scale = Vector2.ONE * .6
		art.twin.modulate = Color("#ffb0a0")
		art.twin.z_index = 4
		add_child(art.twin)
	func reset() -> void:
		film.clear()
		lift = 0
		waited = 0
		art.twin.hide()
		tick(stage.player, 0)
	func on_mark(at: Vector2) -> bool: return absf(at.x - position.x) < 34 and absf(at.y - position.y) < 8
	func tick(p: CharacterBody2D, dt: float) -> void:
		queue_redraw()
		if p.position.x > position.x - 420 and p.position.x < gate_x + 60 and not p.dying:
			film.append({"at":p.position, "pose":p.sprite.region_rect, "up":p.sprite.position.y, "left":p.sprite.flip_h})
		elif p.position.x > gate_x + 60 and film.size() > 0 and dt > 0: film.pop_back()
		var pressed := on_mark(p.position)
		if film.size() > LAG:
			var shot: Dictionary = film[0]
			if dt > 0: film.pop_front()
			art.twin.texture = p.sprite.texture
			art.twin.region_rect = shot.pose
			art.twin.flip_h = shot.left
			art.twin.position = shot.at - position + Vector2(0, shot.up)
			art.twin.show()
			pressed = pressed or on_mark(shot.at)
		else: art.twin.visible = art.twin.visible and film.size() > 0
		var under := absf(p.position.x - gate_x) < 44
		var before := lift
		lift = move_toward(lift, 1.0 if pressed or under and lift > .5 else 0.0, dt * (4.5 if pressed else 2.6))
		if before == 0 and lift > 0: FX.play(self, "shutter", -8, 1.3)
		body.position.y = position.y - 300 - lift * 130
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var x := p.position.x - position.x
		if waited < .8 and x > -8 and x < 60 and p.is_on_floor():
			plan.drive = 0
			plan.hold = true
			waited += 1 / 60.0
		elif waited >= .8 and p.position.x > gate_x - 66 and p.position.x < gate_x - 30:
			plan.hold = true
			if lift < .85: plan.drive = 0
	func _draw() -> void:
		var hot := on_mark(stage.player.position) or lift > .3
		draw_rect(Rect2(-34, -3, 68, 6), INK)
		for side in [-1, 1]: draw_line(Vector2(-20 * side, -14), Vector2(20 * side, 0), GOLD if hot else RED, 7)
		draw_rect(Rect2(gate_x - position.x - 34, -312, 68, 16), INK)
		draw_rect(Rect2(gate_x - position.x - 8, -309, 16, 10), MINT if lift > .8 else RED)

## The director wants it again. Runs the last moments backwards, once.
class Retake extends Rig:
	## The stretch before this spot. Leave 460 px whose far end is open ground.
	var film: Array[Vector2] = []
	var whole := 0
	var line := "CUT! RETAKE!"
	var done := false
	var back := false
	func reset() -> void:
		film.clear()
		back = false
	func tick(p: CharacterBody2D, dt: float) -> void:
		if done: return
		if back:
			for i in maxi(3, whole / 45):
				if film.is_empty(): break
				p.position = film.pop_back()
			p.velocity = Vector2.ZERO
			p.sprite.flip_h = false
			stage.reeling = .2
			if film.is_empty():
				done = true
				back = false
				stage.rewinding = false
			return
		if p.position.x < position.x - 460: return
		film.append(p.position)
		if p.position.x > position.x and p.is_on_floor() and dt > 0:
			back = true
			whole = film.size()
			stage.rewinding = true
			FX.play(self, "rewind", -3)
			stage._notify_player(line)

## A dance floor on the beat. Tiles glow first, then they mean it.
class Disco extends Rig:
	const PITCH := 90.0
	var count := 8
	var beat := .84
	## The bot's current step and how many ticks of it remain.
	var choice := 0
	var left := 0
	func build() -> void:
		z_index = 1
		mark = position + Vector2(-80, 0)
	func step(ahead := 0.0) -> int: return int((stage.clock + ahead) / (beat * (.86 if alt else 1.0)))
	func part(ahead := 0.0) -> float: return fposmod((stage.clock + ahead) / (beat * (.86 if alt else 1.0)), 1.0)
	func red(i: int, n: int) -> bool: return posmod(i + n * (-1 if alt else 1), 3) == 0
	func hot(x: float, ahead := 0.0) -> bool:
		if x < 0 or x >= count * PITCH: return false
		return part(ahead) > .5 and red(int(x / PITCH), step(ahead))
	func burnt(x: float, ahead := 0.0) -> bool: return hot(x - 11, ahead) or hot(x + 11, ahead)
	func tick(p: CharacterBody2D, dt: float) -> void:
		queue_redraw()
		if part() < part(-dt) and absf(p.position.x - position.x - count * PITCH * .5) < 700: FX.nearby(p, global_position.x, "dhol", -9)
		if p.is_on_floor() and absf(p.position.y - position.y) < 4 and burnt(p.position.x - position.x): stage.blame(self, "fan")
	## A short search over walk, leap, wait and step back, a tenth of a second at
	## a time. Returns whether some way of dancing on from here stays unburnt.
	func _can(x: float, n: int, seen: Dictionary) -> bool:
		if x > count * PITCH + 12 or n >= 45: return true
		var at := Vector2i(roundi(x), n)
		if seen.has(at): return seen[at]
		seen[at] = false
		for move in 4:
			if _step_ok(x, n, move) and _after(x, n, move, seen):
				seen[at] = true
				break
		return seen[at]
	## A leap may land a little early or late. Both must leave a way on.
	func _after(x: float, n: int, move: int, seen: Dictionary) -> bool:
		if move == 1: return _can(x + 285, n + 10, seen) and _can(x + 300, n + 10, seen)
		return _can(x + [30, 0, 0, -30][move], n + 1, seen)
	## Wider than the real contact, so a plan never depends on a perfect frame.
	func _near(x: float, t: float) -> bool: return hot(x - 17, t) or hot(x + 17, t)
	func _step_ok(x: float, n: int, move: int) -> bool:
		if move == 1:
			# Takeoff takes a few frames too.
			for i in 7:
				if _near(x + 5 * i, n * .1 + i / 60.0): return false
			return not _near(x + 300, n * .1 + 1.03) and not _near(x + 285, n * .1 + .95)
		for i in range(1, 7):
			if _near(x + [5, 0, 0, -5][move] * i, n * .1 + i / 60.0 + .02): return false
		return true
	func pilot(p: CharacterBody2D, plan: Dictionary) -> void:
		var x := p.position.x - position.x
		if not p.is_on_floor(): left = 0
		if x < -70 or x > count * PITCH + 10 or not p.is_on_floor() or absf(p.position.y - position.y) > 4: return
		# Finish the step in hand before thinking again.
		if left > 0:
			left -= 1
			plan.drive = [1, 1, 0, -1][choice]
			plan.jump = choice == 1
			return
		var seen := {}
		for move in 4:
			if _step_ok(x, 0, move) and _after(x, 0, move, seen):
				plan.drive = [1, 1, 0, -1][move]
				plan.jump = move == 1
				choice = move
				left = 5 if move != 1 else 2
				return
		plan.drive = 0
	func _draw() -> void:
		for i in count:
			var due := red(i, step())
			var tint: Color = [Color("#7c5cff"), Color("#2fb8d6"), Color("#ff8fd0")][i % 3].darkened(.35)
			if due: tint = RED if part() > .5 else (GOLD if int(part() * 12) % 2 else Color("#b8862e"))
			draw_rect(Rect2(i * PITCH, -4, PITCH, 16), INK)
			draw_rect(Rect2(i * PITCH + 3, -2, PITCH - 6, 11), tint)
			if due and part() > .5:
				for k in 4: draw_rect(Rect2(i * PITCH + 8 + k * 21, -20 - 14 * absf(sin(stage.clock * 18 + k)), 9, 26), Color("#ff8a2e", .85))
