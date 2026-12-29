extends Node2D

const WIDTH := 430.0
const HALF := WIDTH / 2.0
const REPAIR_START := 1.0
const READY := 3.0
const LAST_SAFE_START := 5.45 # Enough time to run from the worker across both panels.
const WARNING := 6.6
const COLLAPSE := 7.4
const CYCLE := 8.4
const OPEN_ANGLE := 1.12
const ROAD_TEX = preload("res://assets/environments/street/roads/asphalt_curb.png")
const PANEL_HEIGHT := 104.0
var world_x := 900.0
var clock := 0.0
var bluff := false

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

func set_clock(value: float) -> void:
	clock = value
	queue_redraw()

func is_crossable() -> bool:
	return clock >= READY and clock < COLLAPSE

func _fold_angle() -> float:
	if clock < REPAIR_START:
		return OPEN_ANGLE
	if clock < READY:
		if bluff:
			# Nearly lock the halves, then pull them back. Only flags promise a crossing.
			var lift := .94 * smoothstep(REPAIR_START,1.72,clock)
			lift -= .62 * smoothstep(1.86,2.18,clock)
			lift += .68 * smoothstep(2.28,READY,clock)
			return OPEN_ANGLE * (1.0 - lift)
		return OPEN_ANGLE * (1.0 - smoothstep(REPAIR_START, READY, clock))
	if clock < COLLAPSE:
		return 0.16 * smoothstep(WARNING, COLLAPSE, clock) if clock >= WARNING else 0.0
	return lerpf(0.16, OPEN_ANGLE, smoothstep(COLLAPSE, CYCLE - 0.12, clock))

func _draw() -> void:
	# The dark excavation remains underneath the folding road sections.
	draw_rect(Rect2(0, 0, WIDTH, 200), Color("#1a1922"))
	draw_rect(Rect2(0, 0, 9, 200), Color("#39333c"))
	draw_rect(Rect2(WIDTH - 9, 0, 9, 200), Color("#39333c"))
	for i in range(7):
		var x := 18.0 + i * 65.0
		var peak := 136.0 + (i % 3) * 17.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(x, 200), Vector2(x + 12, peak + 20),
			Vector2(x + 28, peak), Vector2(x + 48, 200)
		]), Color("#41363d"))
		draw_line(Vector2(x + 12, peak + 20), Vector2(x + 28, peak), Color("#705453"), 3)

	var fold := _fold_angle()
	# Each half stays attached to its road edge using the matching Asphalt & Curb slice.
	# At zero angle both halves lock seamlessly into one continuous road surface.
	draw_set_transform(Vector2.ZERO, fold)
	_draw_panel(0.0, HALF)
	draw_set_transform(Vector2(WIDTH, 0), -fold)
	_draw_panel(-HALF, 0.0)
	draw_set_transform(Vector2.ZERO)

	for x in [0.0, WIDTH]:
		draw_rect(Rect2(x - 6, -4, 12, 16), Color("#1c2028"))
		draw_circle(Vector2(x, 4), 3, Color("#e2ad47"))

	if clock >= WARNING and clock < COLLAPSE:
		var spread := smoothstep(WARNING, COLLAPSE, clock)
		var pulse := 0.45 + 0.45 * absf(sin(clock * 18.0))
		draw_line(Vector2(HALF - 16 - spread * 65, 44), Vector2(HALF + 16 + spread * 65, 44), Color("#eb7950", pulse), 5)
		draw_polyline(PackedVector2Array([
			Vector2(HALF - 24, 16), Vector2(HALF - 9, 44),
			Vector2(HALF + 6, 38), Vector2(HALF + 24, 72)
		]), Color("#171922"), 3 + spread * 2)

	if (clock >= REPAIR_START and clock < READY) or (clock >= COLLAPSE and clock < CYCLE):
		for i in range(7):
			var drift := fmod(clock * 87 + i * 31, 42)
			var x := 30.0 + i * 61.0
			draw_rect(Rect2(x, 80 - drift, 5 + i % 2 * 3, 5), Color(0.86, 0.72, 0.53, 1.0 - drift / 42.0))

	_worker(Vector2(-37, 0), 1)
	_worker(Vector2(WIDTH + 37, 0), -1)

func _draw_panel(start: float, finish: float) -> void:
	var w := finish - start
	var src_x := world_x + (start if start >= 0.0 else (WIDTH + start))
	draw_texture_rect_region(ROAD_TEX, Rect2(start, 0.0, w, PANEL_HEIGHT), Rect2(src_x, 0.0, w, PANEL_HEIGHT))
	draw_polyline(PackedVector2Array([
		Vector2(start, 0), Vector2(finish, 0),
		Vector2(finish, PANEL_HEIGHT), Vector2(start, PANEL_HEIGHT), Vector2(start, 0)
	]), Color("#1c2028"), 3)

func _worker(origin: Vector2, facing: int) -> void:
	draw_set_transform(origin)
	var teasing := bluff and clock >= 1.55 and clock < 1.94
	var working := (clock < READY and not teasing) or clock >= COLLAPSE
	var lift := 0.0
	if working:
		lift = (sin(clock * 15) + 1) * 9
	# Compact pixel-style road worker with helmet, reflective vest and boots.
	draw_rect(Rect2(-15,-7,14,7),Color("#252834"))
	draw_rect(Rect2(3,-7,14,7),Color("#252834"))
	draw_rect(Rect2(-11,-25,9,19),Color("#384d5b"))
	draw_rect(Rect2(3,-25,9,19),Color("#384d5b"))
	draw_rect(Rect2(-15,-49,30,26),Color("#252834"))
	draw_rect(Rect2(-12,-47,24,22),Color("#ef813c"))
	draw_rect(Rect2(-12,-37,24,5),Color("#ffe7a1"))
	draw_rect(Rect2(-10,-67,22,20),Color("#c98a60"))
	draw_rect(Rect2(5*facing,-62,3,4),Color("#20232a"))
	draw_rect(Rect2(-13,-73,27,10),Color("#f6c74c"))
	draw_rect(Rect2(-17,-65,35,5),Color("#ffd86a"))
	var hand := Vector2(25*facing,-39-lift)
	draw_line(Vector2(9*facing,-44),hand,Color("#c98a60"),7)
	if working:
		var head := hand + Vector2(12*facing,13)
		draw_line(hand-Vector2(5*facing,12),head,Color("#754b35"),5)
		draw_rect(Rect2(head-Vector2(9,3),Vector2(18,10)),Color("#a6adb3"))
	else:
		var sign_color := Color("#ffbd40") if teasing else (Color("#31bf8c") if clock < LAST_SAFE_START else Color("#e2763c"))
		draw_line(hand,hand+Vector2(0,-24),Color("#694a38"),4)
		draw_rect(Rect2(hand+Vector2(-10,-39),Vector2(23,17)),sign_color)
	draw_set_transform(Vector2.ZERO)
