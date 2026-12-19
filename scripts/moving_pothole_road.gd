extends Node2D

const DEPTH := 72.0
var road_y := 300.0
var road_width := 2200.0
var hole_left := 900.0
var hole_width := 150.0
var left_body := StaticBody2D.new()
var right_body := StaticBody2D.new()
var left_bounds := RectangleShape2D.new()
var right_bounds := RectangleShape2D.new()

func _ready() -> void:
	for body in [left_body, right_body]:
		var shape := CollisionShape2D.new()
		shape.shape = left_bounds if body == left_body else right_bounds
		body.add_child(shape)
		add_child(body)
	move_hole_to(hole_left)

func move_hole_to(next_left: float) -> void:
	# The adaptive gap may advance but never move back toward the player.
	hole_left = clampf(maxf(hole_left, next_left), 120.0, road_width - hole_width - 120.0)
	left_bounds.size = Vector2(hole_left, DEPTH)
	left_body.position = Vector2(hole_left / 2.0, road_y + DEPTH / 2.0)
	var right_edge := hole_left + hole_width
	right_bounds.size = Vector2(road_width - right_edge, DEPTH)
	right_body.position = Vector2((road_width + right_edge) / 2.0, road_y + DEPTH / 2.0)
	queue_redraw()

func _draw() -> void:
	_draw_road(0.0, hole_left)
	_draw_road(hole_left + hole_width, road_width)
	# An actual opening in the raised deck: skyline shows through the gap.
	# Concrete fracture faces stay attached to the road, with no hanging box.
	for side in [-1.0, 1.0]:
		var edge := hole_left if side < 0 else hole_left + hole_width
		draw_colored_polygon(PackedVector2Array([
			Vector2(edge, road_y + 18), Vector2(edge + side * 22, road_y + 22),
			Vector2(edge + side * 15, road_y + 37), Vector2(edge + side * 29, road_y + 49),
			Vector2(edge + side * 12, road_y + DEPTH), Vector2(edge, road_y + DEPTH)
		]), Color("#697078"))
		draw_polyline(PackedVector2Array([
			Vector2(edge + side * 38, road_y + 8), Vector2(edge + side * 27, road_y + 17),
			Vector2(edge + side * 33, road_y + 27), Vector2(edge + side * 15, road_y + 37)
		]), Color("#151e29"), 3)

func _draw_road(start: float, finish: float) -> void:
	draw_rect(Rect2(start, road_y, finish - start, DEPTH), Color("#303842"))
	draw_rect(Rect2(start, road_y + DEPTH - 5, finish - start, 5), Color("#202630"))
	for stripe_x in range(int(start / 32.0) * 32, int(finish), 32):
		var left := maxf(start, stripe_x)
		var right := minf(finish, stripe_x + 32)
		if right > left:
			draw_rect(Rect2(left, road_y, right - left, 18), Color("#f7c248") if int(stripe_x / 32) % 2 == 0 else Color("#202630"))
