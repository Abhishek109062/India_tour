extends Node2D
## Indian Bhawan Office pixel art. Local origin sits at y=0 (walking surface).
const INK := Color("#1c2432")
const SAGE := Color("#6ea094")
const MINT := Color("#a9d6c6")
const CREAM := Color("#f4ecd6")
const TEAK := Color("#8b5a36")
const TEAK_DARK := Color("#5c3a23")
const TEAK_LIGHT := Color("#b87c4e")
const BRASS := Color("#e8b648")
const GOLD := Color("#ffca42")
const LEMON := Color("#fff2a9")
const PAPER := Color("#fff8e7")
const VERMILION := Color("#df443e")
const RED := Color("#e84152")
const FILE := Color("#d99c4e")
const SLATE := Color("#42586c")
const TEAL := Color("#237d82")
const GREEN := Color("#48c294")
const PINK := Color("#f5b8bd")
const STEEL := Color("#aabac1")
const SHADOW := Color("#273545")

enum Part { HALL, DESK, COUNTER, CLERK, PLANT, CABINET, SLIP, CLOCK, STAMP_MARK }
var part := Part.HALL
var span := 0
var variant := 0
var accent := TEAL

func _init(kind := Part.HALL, width := 0, style := 0) -> void:
	part = kind
	span = width
	variant = style
	accent = [TEAL, SAGE, FILE, SLATE][posmod(style, 4)]

func box(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _draw() -> void:
	match part:
		Part.HALL: _hall()
		Part.DESK: _desk()
		Part.COUNTER: _counter()
		Part.CLERK: clerk(0, 0, variant)
		Part.PLANT: _plant()
		Part.CABINET: _cabinet()
		Part.SLIP: _slip()
		Part.CLOCK: _clock()
		Part.STAMP_MARK: _stamp_mark()

func _hall() -> void:
	# Overhead office cornice, fluorescent tubes, and ceiling fan mounts.
	box(0, -110, span, 118, Color("#3f6965"))
	box(0, 0, span, 12, TEAK_DARK)
	box(0, 12, span, 6, BRASS)
	for x in range(180, span, 420):
		# Hanging fluorescent tube light with soft cone glow
		box(x - 2, 18, 4, 24, INK)
		box(x + 88, 18, 4, 24, INK)
		box(x - 16, 40, 122, 14, INK)
		box(x - 12, 43, 114, 8, PAPER)
		box(x - 10, 46, 110, 4, Color("#e4f8f2"))
		for r in [44, 28]:
			draw_rect(Rect2(x - 20, 52, 130, r), Color(0.95, 1.0, 0.96, 0.045))
		# Decorative ceiling fan housing between tubes
		var fx := x + 210
		if fx < span - 80:
			box(fx - 3, 18, 6, 40, INK)
			box(fx - 12, 54, 24, 12, INK)
			box(fx - 9, 57, 18, 6, STEEL)
			box(fx - 54, 58, 42, 6, INK)
			box(fx + 12, 58, 42, 6, INK)
			box(fx - 51, 59, 36, 4, CREAM)
			box(fx + 15, 59, 36, 4, CREAM)

func _desk() -> void:
	# Top brass-trimmed terrazzo/teak edge matches the exact collision top (y = 0).
	var ledge := variant >= 10
	box(0, 0, span, 32 if ledge else 46, INK)
	box(0, 0, span, 6, CREAM if variant % 2 == 0 else LEMON)
	box(0, 6, span, 6, BRASS)
	box(0, 12, span, 14 if ledge else 28, TEAK if ledge else SLATE)
	if not ledge:
		# Subtle terrazzo speckles
		for x in range(10, span - 10, 26):
			box(x, 16 + (x % 9), 4, 4, MINT)
			box(x + 12, 26 - (x % 7), 3, 3, CREAM)
		box(0, 40, span, 6, TEAK_DARK)
		box(0, 46, span, 400, Color("#2f3e4b"))
		for x in range(0, span, 140):
			box(x, 46, min(132, span - x), 400, TEAK_DARK)
			box(x + 6, 56, min(116, span - x - 8), 86, TEAK)
			box(x + 48, 86, 32, 6, BRASS)
			box(x + 12, 162, min(104, span - x - 16), 92, Color("#6b4428"))
			box(x + 48, 198, 32, 6, BRASS)
	else:
		box(0, 26, span, 6, TEAK_DARK)
		for x in range(20, span - 16, 48):
			box(x, 14, 18, 6, BRASS)

func _counter() -> void:
	# Classic brass-grille service counter frame (y = 0 is floor).
	for side in [-1, 1]:
		var x: int = side * 94
		box(x - 18, -220, 36, 220, INK)
		box(x - 13, -214, 26, 208, TEAK)
		box(x - 8, -208, 6, 196, TEAK_LIGHT)
		for y in [-196, -110, -28]:
			box(x - 20, y, 40, 10, BRASS)
	# Top header board
	box(-126, -242, 252, 46, INK)
	box(-120, -236, 240, 34, TEAL)
	box(-116, -232, 232, 5, BRASS)
	box(-116, -207, 232, 4, BRASS)
	# Front counter sill
	box(-114, -84, 228, 16, INK)
	box(-110, -80, 220, 8, CREAM)
	box(-108, -72, 216, 72, TEAK_DARK)
	box(-100, -64, 200, 56, TEAK)
	box(-92, -56, 184, 40, Color("#73492a"))
	# Brass grille bars above sill
	for gx in range(-72, 73, 24):
		box(gx - 2, -196, 4, 112, BRASS)

func _cabinet() -> void:
	box(-34, -150, 68, 150, INK)
	box(-29, -145, 58, 140, Color("#5f7976"))
	for i in 3:
		var y := -138 + i * 46
		box(-24, y, 50, 38, SAGE)
		box(-22, y + 2, 46, 5, MINT)
		box(-10, y + 18, 20, 5, BRASS)
		box(-8, y + 7, 16, 7, PAPER)

func _plant() -> void:
	# Office potted palm in terracotta planter
	for i in 5:
		var lx := 16 * (i - 2)
		var ly := -116 + (i % 2) * 20
		draw_line(Vector2(0, -34), Vector2(lx, ly), Color("#2c6e59"), 7)
		box(lx - 9, ly - 5, 18, 10, GREEN if i % 2 else SAGE)
		box(lx - 5, ly - 8, 10, 6, MINT)
	box(-22, -40, 44, 40, INK)
	box(-18, -36, 36, 32, Color("#b96747"))
	box(-24, -44, 48, 9, Color("#cf7b56"))

func clerk(x: float, y: float, style: int) -> void:
	# 0 = Babu, 1 = Typist, 2 = Peon, 3 = Boss, 4 = Napping clerk
	var shirt: Color = [CREAM, Color("#7ca8b5"), Color("#c99d66"), SLATE, CREAM][posmod(style, 5)]
	var skin: Color = [Color("#d38a5b"), Color("#efab74"), Color("#ad6446"), Color("#c47c50"), Color("#d38a5b")][style % 5]
	box(x - 18, y - 34, 14, 34, INK)
	box(x + 5, y - 34, 14, 34, INK)
	for side in [-1, 1]:
		box(x + side * 12 - 5, y - 28, 10, 22, SLATE if style != 2 else TEAL)
		box(x + side * 14 - 8, y - 6, 16, 6, INK)
	# Torso & shirt/coat
	box(x - 21, y - 64, 42, 42, INK)
	box(x - 17, y - 60, 34, 34, shirt)
	if style == 3:
		# Boss tie & suit lapels
		box(x - 3, y - 58, 6, 26, VERMILION)
		box(x - 10, y - 58, 5, 18, CREAM)
		box(x + 5, y - 58, 5, 18, CREAM)
	else:
		# Shirt pocket + pen
		box(x + 5, y - 50, 9, 10, MINT)
		box(x + 8, y - 54, 3, 6, VERMILION)
	# Arms
	for side in [-1, 1]:
		box(x + side * 21 - 6, y - 58, 12, 26, INK)
		box(x + side * 21 - 4, y - 55, 8, 16, shirt)
		box(x + side * 21 - 4, y - 39, 8, 7, skin)
	# Head + glasses
	box(x - 18, y - 94, 36, 34, INK)
	box(x - 14, y - 89, 28, 25, skin)
	box(x - 18, y - 96, 36, 9, INK if style != 3 else Color("#9da6ad"))
	if style == 4:
		# Closed eyes + tilted head nap
		box(x - 8, y - 80, 7, 3, INK)
		box(x + 3, y - 80, 7, 3, INK)
	else:
		box(x - 9, y - 84, 9, 8, INK)
		box(x + 2, y - 84, 9, 8, INK)
		box(x - 7, y - 82, 5, 4, CREAM)
		box(x + 4, y - 82, 5, 4, CREAM)
	# Mustache
	if style in [0, 2, 3, 4]:
		box(x - 8, y - 72, 16, 4, INK if style != 3 else Color("#6e757d"))

func _clock() -> void:
	draw_circle(Vector2.ZERO, 24, INK)
	draw_circle(Vector2.ZERO, 20, PAPER)
	draw_circle(Vector2.ZERO, 18, CREAM)
	for i in 12:
		var a := i * TAU / 12.0
		var pt := Vector2(cos(a), sin(a)) * 15
		box(pt.x - 1, pt.y - 1, 3, 3, INK)
	# Hands permanently stuck at 1:59 PM!
	draw_line(Vector2.ZERO, Vector2(9, -5), INK, 3)
	draw_line(Vector2.ZERO, Vector2(-2, -14), VERMILION, 2)
	draw_circle(Vector2.ZERO, 3, BRASS)

func _slip() -> void:
	# Official pink stamped certificate for Stage 40 end card.
	box(-182, -88, 372, 204, INK)
	box(-186, -94, 372, 204, PINK)
	box(-176, -84, 352, 184, PAPER)
	box(-176, -84, 352, 28, TEAL)
	for y in [-36, -14, 8, 30]:
		box(-152, y, 192, 6, Color("#b9c4c2"))
	box(-152, 52, 128, 8, TEAK_DARK)
	# Red official circular stamp impression
	draw_circle(Vector2(98, 22), 48, VERMILION)
	draw_circle(Vector2(98, 22), 42, PAPER)
	draw_circle(Vector2(98, 22), 36, VERMILION)
	draw_circle(Vector2(98, 22), 30, PAPER)
	box(56, 12, 84, 20, VERMILION)
	box(62, 17, 72, 10, PAPER)
	box(68, 19, 60, 6, VERMILION)

func _stamp_mark() -> void:
	box(-22, -14, 44, 28, INK)
	box(-18, -10, 36, 20, VERMILION)
	box(-12, -5, 24, 10, PAPER)
