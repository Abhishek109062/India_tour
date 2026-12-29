extends Node2D
## A station on a four-pixel grid, with sandstone trim and backlit arches.
## The origin is the centre of the threshold. The clock and gate animate separately.
const INK := Color("#191e34")
const BRICK := Color("#b95646")
const DARK := Color("#773648")
const SAND := Color("#ee9961")
const CREAM := Color("#ffda8d")
const LIGHT := Color("#fff4bd")
const TEAL := Color("#21707a")

func _box(x: int, y: int, w: int, h: int, c: Color) -> void:
	draw_rect(Rect2(x * 4, y * 4, w * 4, h * 4), c)

func _arch(x: int, y: int, w: int, h: int, c: Color) -> void:
	_box(x - w, y - h + 4, w * 2, h - 4, c)
	_box(x - w + 1, y - h + 2, w * 2 - 2, 3, c)
	_box(x - w + 2, y - h + 1, w * 2 - 4, 2, c)
	_box(x - w + 3, y - h, w * 2 - 6, 1, c)

func _spire(x: int, y: int) -> void:
	_box(x - 1, y - 15, 2, 6, INK)
	_box(x - 2, y - 13, 4, 2, CREAM)
	_arch(x, y, 7, 10, INK)
	_arch(x, y, 6, 8, TEAL)
	_box(x - 4, y - 5, 2, 5, Color("#50b6ab"))
	_box(x + 3, y - 6, 2, 6, Color("#234357"))
	_box(x - 8, y - 1, 16, 3, INK)
	_box(x - 7, y - 1, 14, 1, CREAM)

func _draw() -> void:
	_box(-53, -60, 106, 60, INK)
	_box(-52, -59, 104, 59, BRICK)
	for y in range(-56, 0, 5):
		_box(-52, y, 104, 1, Color("#9a4344"))
		for x in range(-50, 46, 12):
			_box(x + absi(y) % 2 * 5, y, 1, 5, DARK)
	_box(-54, -63, 108, 5, INK)
	_box(-53, -62, 106, 2, SAND)
	_box(-52, -57, 104, 2, DARK)
	_box(-52, -7, 104, 7, DARK)
	_box(-53, -8, 106, 2, SAND)
	_box(-53, -2, 106, 2, INK)
	for side in [-1, 1]:
		var x: int = side * 45
		_spire(x, -72)
		_box(x - 7, -71, 14, 9, INK)
		_box(x - 6, -70, 12, 7, BRICK)
		for dx in [-3, 0, 3]:
			_box(x + dx - 1, -69, 2, 5, CREAM)
		for i in range(2):
			var wx: int = side * (27 + 16 * i)
			_arch(wx, -12, 7, 25, DARK)
			_arch(wx, -13, 6, 23, SAND)
			_arch(wx, -14, 5, 21, INK)
			_arch(wx, -15, 4, 19, CREAM)
			_box(wx - 3, -30, 6, 7, LIGHT)
			_box(wx - 1, -34, 2, 20, DARK)
			_box(wx - 5, -27, 10, 1, INK)
			_box(wx - 5, -21, 10, 1, DARK)
			_box(wx - 7, -13, 14, 2, SAND)
		for dx in [19, 50]:
			var cx: int = side * dx
			_box(cx - 2, -55, 4, 52, DARK)
			_box(cx - 1, -55, 2, 52, SAND)
			for y in [-55, -39, -6]:
				_box(cx - 3, y, 6, 2, CREAM)
	# Clock tower and copper dome.
	_box(-15, -91, 30, 29, INK)
	_box(-14, -90, 28, 28, DARK)
	_box(-12, -90, 24, 28, BRICK)
	_arch(0, -90, 14, 14, INK)
	_arch(0, -90, 13, 12, TEAL)
	_box(-2, -108, 4, 5, INK)
	_box(-1, -109, 2, 5, CREAM)
	_box(-9, -98, 2, 8, Color("#4aa797"))
	_box(-7, -100, 2, 5, Color("#8ad4b2"))
	_box(7, -100, 3, 10, Color("#234357"))
	_box(-17, -92, 34, 4, INK)
	_box(-16, -91, 32, 2, CREAM)
	for i in range(-8, 9):
		var r := roundi(sqrt(73 - i * i))
		_box(-r, -78 + i, r * 2, 1, INK)
	for i in range(-7, 8):
		var r := roundi(sqrt(54 - i * i))
		_box(-r, -78 + i, r * 2, 1, LIGHT)
	_box(-1, -84, 2, 7, INK)
	_box(-6, -78, 2, 1, DARK)
	_box(4, -78, 2, 1, DARK)
	_box(-1, -73, 2, 1, DARK)
	# Gold station nameboard, canopy and illuminated doorway.
	_box(-37, -68, 74, 13, INK)
	_box(-36, -67, 72, 11, Color("#f7b640"))
	_box(-35, -66, 70, 1, LIGHT)
	_box(-23, -50, 46, 12, INK)
	_box(-22, -49, 44, 10, TEAL)
	_box(-22, -40, 44, 1, Color("#8fceb2"))
	_box(-16, -38, 32, 38, DARK)
	_box(-15, -38, 30, 38, SAND)
	_box(-13, -38, 26, 38, INK)
	_box(-12, -35, 24, 35, CREAM)
	_box(-10, -33, 20, 33, LIGHT)
	_box(-12, -3, 24, 3, Color("#f6b457"))
