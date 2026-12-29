extends RefCounted
## The stage advances these traps on its own physics clock so pausing a room
## also freezes the telegraphs, the collision windows and the moving platforms.
const Art = preload("res://scripts/rail_art.gd")

class Surface:
	static func surface(body: PhysicsBody2D, span: int) -> void:
		var shape := CollisionShape2D.new()
		var bounds := RectangleShape2D.new()
		bounds.size = Vector2(span, 32)
		shape.position = bounds.size * .5
		shape.shape = bounds
		shape.one_way_collision = true
		body.add_child(shape)

class Sleeper extends StaticBody2D:
	const SPAN := 176
	var break_time := .55
	var age := -1.0

	func _init(at: Vector2) -> void:
		position = at
		Surface.surface(self, SPAN)

	func reset() -> void:
		age = -1
		get_child(0).disabled = false
		show()
		queue_redraw()

	func tick(runner: CharacterBody2D, delta: float) -> bool:
		var foot := runner.position - position
		if age < 0:
			if runner.is_on_floor() and absf(foot.y) < 2 and foot.x > -16 and foot.x < SPAN + 16:
				age = 0
			else:
				return false
		if age > break_time + .7:
			return false
		var before := age
		age += delta
		queue_redraw()
		if age >= break_time + .7:
			hide()
		if before < break_time and age >= break_time:
			get_child(0).disabled = true
			return true
		return false

	func _draw() -> void:
		var fall := maxf(0, age - break_time)
		var shake := 2.0 * sin(age * 55) if age >= 0 else 0.0
		for i in range(4):
			var side := -1 if i < 2 else 1
			var dx := 22 + 44*i + side * fall * 72 + shake
			draw_set_transform(Vector2(dx,16 + fall*fall*(800 + i*130)), side*fall*3)
			draw_rect(Rect2(-22,-16,44,36),Art.INK)
			draw_rect(Rect2(-19,-12,38,26),Color("#995036"))
			draw_rect(Rect2(-19,-12,38,15),Color("#de8753"))
			draw_rect(Rect2(-19,-12,38,4),Color("#ffd28b"))
			for x in [-14,8]:
				draw_rect(Rect2(x,-4,6,6),Art.INK)
				draw_rect(Rect2(x,-4,4,3),Art.IVORY)
			draw_rect(Rect2(-13,8,16,2),Color("#663645"))
		draw_set_transform(Vector2.ZERO)
		if fall == 0:
			draw_rect(Rect2(5,35,SPAN-10,8),Art.INK)
			var remaining := 1.0 - maxf(0,age)/break_time
			draw_rect(Rect2(8,36,(SPAN-16)*remaining,5),Art.CORAL if age >= 0 else Art.GOLD)

class Trolley extends AnimatableBody2D:
	const SPAN := 260
	var home: Vector2
	var limit: float
	var reversed: bool
	var direction := 0
	var rematch := false
	var kick_time := -1.0
	var kicked := false

	func _init(at: Vector2, end_x: float, backwards: bool) -> void:
		position = at
		home = at
		limit = end_x
		reversed = backwards
		Surface.surface(self, SPAN)

	func reset() -> void:
		kicked = false
		kick_time = -1
		position = home
		direction = 0
		queue_redraw()

	func tick(runner: CharacterBody2D, delta: float) -> void:
		var foot := runner.position - position
		var drive := 0
		if runner.is_on_floor() and absf(foot.y) < 2 and foot.x >= -16 and foot.x <= SPAN + 16:
			if absf(foot.x - 130) > 18:
				drive = 1 if foot.x > 130 else -1
				if reversed: drive *= -1
		# An empty car returns to the boarding end if the player jumps back.
		elif runner.is_on_floor() and runner.position.x < home.x:
			drive = -1
		# The coupling slips once at the midpoint. Pad arrows always describe
		# the controls. The wheel flash shows the short automatic recoil.
		if rematch and not kicked and position.x >= (home.x + limit) * .5:
			kick_time = 0
			kicked = true
		var speed := drive * 215.0
		if kick_time >= 0:
			kick_time += delta
			speed = -168.0 if kick_time < .32 else 0.0
			if kick_time >= .52:
				kick_time = -1
			queue_redraw()
		var next := clampf(position.x + speed * delta,home.x,limit)
		if direction != drive:
			direction = drive
			queue_redraw()
		position.x = next

	func _draw() -> void:
		draw_rect(Rect2(0,0,SPAN,46),Art.INK)
		draw_rect(Rect2(6,4,SPAN-12,34),Color("#a24834"))
		draw_rect(Rect2(6,4,SPAN-12,6),Art.GOLD)
		for x in [30,66,194,230]:
			var axle := Vector2(x,48)
			draw_circle(axle,17,Art.INK)
			draw_circle(axle,12,Art.CORAL if kick_time >= 0 else Art.STEEL)
			draw_circle(axle,6,Art.IVORY)
		for side in [-1,1]:
			var arrow: int = -side if reversed else side
			var center := Vector2(130+side*65,20)
			var tint := Art.MINT if direction == arrow else Art.IVORY
			draw_rect(Rect2(center.x-58,0,116,40),Art.INK)
			draw_rect(Rect2(center.x-55,4,110,32),Color("#185559") if arrow==1 else Color("#73344b"))
			for x in [-28,0,28]:
				var tip := center+Vector2(x+arrow*7,0)
				draw_line(tip-Vector2(arrow*12,10),tip,tint,6)
				draw_line(tip-Vector2(arrow*12,-10),tip,tint,6)
		draw_rect(Rect2(120,5,20,28),Art.GOLD)
		draw_rect(Rect2(126,10,8,18),Art.INK)

class Scanner extends Node2D:
	const REACH := 640.0
	var warning := .72
	var rematch := false
	var initial_passes: int
	const PASS := 1.1
	var passes: int
	var elapsed := -1.0
	var beam_x := 0.0
	var active := false
	var done := false

	func _init(at: Vector2, count: int) -> void:
		position = at
		initial_passes = count
		passes = count

	func reset() -> void:
		passes = 2 if rematch else initial_passes
		warning = 1.02 if rematch else .72
		beam_x = 0.0
		elapsed = -1.0
		active = false
		done = false
		queue_redraw()

	func tick(runner: CharacterBody2D, delta: float) -> bool:
		if done or runner.position.x < position.x - REACH and elapsed < 0:
			return false
		if elapsed < 0:
			elapsed = 0
		elapsed += delta
		var t := fmod(elapsed, warning + PASS)
		done = elapsed >= passes * (warning + PASS)
		active = t >= warning and not done
		var progress := clampf((t - warning) / PASS, 0, 1)
		beam_x = -REACH * (1.0 - progress if _returning() else progress)
		queue_redraw()
		var foot := runner.position - position
		return active and absf(foot.x-beam_x) < 36 and foot.y > -62 and foot.y < 90 and absf(runner.velocity.x) > 1

	func _returning() -> bool:
		return rematch and elapsed >= warning + PASS

	func _draw() -> void:
		var idle := elapsed < 0 or done
		var lit := 2 if idle else (0 if active else 1)
		draw_rect(Rect2(-8,-300,16,300),Art.INK)
		draw_rect(Rect2(-4,-300,5,300),Art.STEEL)
		for i in range(5):
			draw_rect(Rect2(-9,-132+24*i,18,9),Art.IVORY)
		draw_rect(Rect2(-32,-314,64,172),Art.INK)
		draw_rect(Rect2(-27,-309,54,162),Art.STEEL)
		for i in range(3):
			var center := Vector2(0,-280+52*i)
			draw_circle(center,24,Art.INK)
			var color: Color = [Art.CORAL,Art.GOLD,Art.MINT][i]
			draw_circle(center,18,color if lit==i else color.darkened(.76))
			if lit == i:
				draw_circle(center,35,Color(color,.15))
				draw_rect(Rect2(center.x-9,center.y-10,12,5),Art.IVORY)
		if idle: return
		var remaining := passes - int(elapsed / (warning + PASS)) if rematch else 0
		for i in range(remaining):
			draw_rect(Rect2(-56-i*28,-252,19,34),Art.INK)
			draw_rect(Rect2(-52-i*28,-248,11,26),Art.CORAL if active else Art.GOLD)
		if active:
			draw_colored_polygon(PackedVector2Array([Vector2(0,-280),Vector2(beam_x-22,0),Vector2(beam_x+22,0)]),Color(1,.16,.22,.32))
			draw_line(Vector2(0,-280),Vector2(beam_x,0),Art.CORAL,3)
			draw_rect(Rect2(beam_x-20,-62,40,62),Color(1,.23,.25,.7))
			draw_rect(Rect2(beam_x-3,-62,6,62),Art.IVORY)
		else:
			var progress := fmod(elapsed,warning+PASS) / warning
			for x in range(-640,0,40):
				draw_rect(Rect2(x,-6,28,6),Art.GOLD if (x + 640 if _returning() else -x) <= REACH*progress else Art.STEEL)
