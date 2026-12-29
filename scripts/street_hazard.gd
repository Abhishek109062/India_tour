extends Node2D
## One-shot street pranks. The same clock drives the pixel art and damage bounds.
## The parent ticks these alongside its own traps so pausing freezes them too.
const FX = preload("res://scripts/game_fx.gd")
enum Kind { WATER_JET, DOUBLE_BURST, TYRE, CASE, FAKE_OUT }
const INK := Color("#192337")
const STEEL := Color("#62738a")
const GOLD := Color("#ffbe42")
const WHITE := Color("#fff6d2")

var kind: Kind
var origin: Vector2
var direction: int
var clock := -1.0
var height := 0.0
var distance := 0.0
var done := false
var warned := false
var rematch := false
var callout := Label.new()

func _init(type: Kind, pos: Vector2, travel := -1) -> void:
	kind = type
	origin = pos
	direction = travel
	z_index = 2
	callout.position = Vector2(-102, -120)
	callout.size.x = 204
	callout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	callout.add_theme_font_size_override("font_size", 20)
	callout.add_theme_color_override("font_color", WHITE)
	callout.add_theme_color_override("font_outline_color", INK)
	callout.add_theme_constant_override("outline_size", 6)
	add_child(callout)
	reset()

func reset() -> void:
	position = origin
	clock = -1.0
	distance = 0.0
	height = 0.0
	done = false
	warned = false
	callout.text = ""
	show()
	queue_redraw()

func tick(player: CharacterBody2D, delta: float) -> String:
	if done:
		return ""
	if clock < 0.0:
		var lead := 205.0 if kind <= Kind.DOUBLE_BURST else 300.0
		if (player.position.x - origin.x) * direction > lead or absf(player.position.y - origin.y) > 170:
			return ""
		clock = 0.0
		if kind <= Kind.DOUBLE_BURST:
			FX.play(self, "shutter_clank", -9, 1.35)
	clock += delta
	queue_redraw()
	var half_width := 30.0
	var hint := "Free shower!"
	if kind <= Kind.DOUBLE_BURST:
		var twice := kind == Kind.DOUBLE_BURST or rematch
		var interval := 1.68 if rematch and kind == Kind.DOUBLE_BURST else 1.18
		var second := twice and clock >= interval
		var phase := clock - interval if second else clock
		if second and not warned:
			warned = true
			FX.play(self, "shutter_clank", -9, 1.55)
		if phase >= .22 and phase - delta < .22:
			FX.play(self, "spray", -6, 1.12 if second else 1.0)
		height = (84.0 if twice else 68.0) * smoothstep(0.22, 0.36, phase) * (1.0 - smoothstep(0.88, 1.06, phase))
		callout.text = ("AGAIN!" if second else "!") if rematch and phase < 0.7 else ""
		if twice:
			hint = "One more splash!"
		if phase > 1.10 and (not twice or second):
			done = true
		if height < 6.0:
			return ""
	else:
		var tyre := kind == Kind.TYRE
		var fake := kind == Kind.FAKE_OUT or rematch
		height = 56.0 if tyre else 64.0
		half_width = 26 if tyre else 34
		hint = "Puncture check!" if tyre else "Luggage wins!"
		var delay := 0.28 if tyre else 0.20
		callout.text = "!" if rematch and clock < delay else ""
		if fake:
			# A short roll away invites a premature jump. A second clank signals the turn.
			delay = 1.05 if rematch and kind == Kind.FAKE_OUT else .65
			distance = -58.0 * smoothstep(0.08, 0.42, clock)
			callout.text = "BYE!" if clock < delay else "RETURN!"
			hint = "U-turn! Sike!"
			if clock >= delay and not warned:
				warned = true
				FX.play(self, "boing", -5.0)
			distance += maxf(0, clock - delay) * 260.0
		else:
			distance = maxf(0, clock - delay) * 205.0
		if clock >= delay and clock - delta < delay:
			FX.play(self, "roll", -4, 1.32 if tyre else .95)
		position.x = origin.x + direction * distance
		if distance >= 500.0:
			done = true
			hide()
			FX.burst_dust(get_parent(), position, STEEL, 5)
			return ""
	var foot := player.position - position
	if absf(foot.x) < half_width + 16.0 and foot.y > -height and foot.y < 76.0:
		return hint
	return ""

func _box(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _draw() -> void:
	_box(-36, -3, 72, 7, Color("#191c3466"))
	if kind <= Kind.DOUBLE_BURST:
		_draw_jet()
	elif kind == Kind.TYRE:
		_draw_tyre()
	else:
		_draw_case()

func _draw_jet() -> void:
	_box(-43, -6, 86, 11, INK)
	_box(-39, -4, 78, 5, STEEL)
	var h := roundf(height / 3) * 3
	if h > 0:
		_box(-29, -h, 58, h, Color("#1f597f"))
		_box(-25, -h, 50, h, Color("#27bade"))
		for i in range(5):
			var offset := fmod(clock * 135 + 7 * i, 25)
			for j in range(4):
				var dy := offset + j * 25
				if dy + 12 < h:
					_box(-22 + i * 10, -dy - 12, 6, 12, Color("#acffff"))
		for side in [-1, 1]:
			for i in range(4):
				var t := fmod(clock * 2.8 + i * 0.25, 1.0)
				_box(side * (28 + roundf(t * 7) * 4) - 3, -h * (1 - t * t), 6, 6, Color("#d0ffff"))
	var y := -h - (3 if clock > 0 and not done and sin(clock * 45) > 0 else 0)
	_box(-36, y - 10, 72, 13, INK)
	_box(-32, y - 8, 64, 4, Color("#b9d2cd"))
	for i in range(5):
		_box(-30 + i * 13, y - 4, 8, 5, GOLD if not done else STEEL)

func _draw_tyre() -> void:
	# The tread stays on a 3px grid. Only the rim and chalk mark rotate.
	for i in range(-10, 10):
		for j in range(-10, 10):
			var d := Vector2(i + .5, j + .5).length()
			if d < 10:
				var c := INK
				if d < 8.9: c = Color("#41445b") if j < -3 else Color("#30344b")
				if d < 6.8: c = INK
				if d < 5.4: c = Color("#b3c0be")
				if d < 4.5: c = STEEL
				_box(i * 3, j * 3 - 30, 3, 3, c)
	for i in range(6):
		var angle := TAU * i / 6 + direction * distance / 30.0
		var v := Vector2.from_angle(angle)
		var p := (v * 10.0).round()
		_box(p.x - 2, p.y - 32, 5, 5, INK)
		if i == 0:
			_box(roundf(v.x * 23) - 3, roundf(v.y * 23) - 33, 7, 7, GOLD)
	_box(-5, -35, 10, 10, GOLD)

func _draw_case() -> void:
	for x in [-26, 16]:
		_box(x, -14, 12, 14, INK)
		_box(x + 3, -8, 6, 5, STEEL)
	_box(-15, -76, 30, 14, INK)
	_box(-10, -71, 20, 8, STEEL)
	_box(-38, -65, 76, 56, INK)
	_box(-34, -61, 68, 48, Color("#a33449"))
	_box(-34, -61, 68, 39, Color("#ed6047"))
	_box(-32, -59, 64, 5, Color("#ffad64"))
	_box(-34, -43, 68, 4, Color("#762e40"))
	for x in [-27, 18]:
		_box(x, -64, 9, 54, INK)
		_box(x + 2, -61, 5, 48, Color("#845042"))
		_box(x - 1, -46, 11, 11, GOLD)
		_box(x + 2, -43, 5, 5, INK)
	_box(-5, -56, 16, 23, WHITE)
	_box(-2, -52, 10, 5, Color("#168d8e"))
	_box(-2, -42, 7, 3, STEEL)
