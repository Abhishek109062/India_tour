extends Node2D
## Optional airborne challenge. A punch stays collected through checkpoint retries.
const FX = preload("res://scripts/game_fx.gd")
var collected := false
var time := 0.0
var base_y: float

func _ready() -> void:
	base_y = position.y
	z_index = 2

func tick(player: CharacterBody2D, delta: float) -> bool:
	if collected:
		return false
	time += delta
	position.y = base_y + roundf(4.0 * sin(time * 4))
	rotation = -0.16 + 0.08 * sin(time * 3.5)
	var offset := player.position - position
	if absf(offset.x) > 34 or offset.y < -12 or offset.y > 90:
		return false
	collected = true
	hide()
	FX.play(self, "ticket", -3)
	FX.burst_dust(get_parent(), position, Color("#ffdd63"), 12)
	return true

func _draw() -> void:
	var ink := Color("#202137")
	var gold := Color("#ffb638")
	for side in [-1, 1]:
		draw_rect(Rect2(-24, 2 * side - (14 if side < 0 else 0), 48, 14), ink)
		draw_rect(Rect2(-21, 2 * side - (11 if side < 0 else 0), 42, 11), gold)
	draw_rect(Rect2(-18, -8, 36, 16), gold)
	draw_rect(Rect2(-21, -13, 42, 3), Color("#fff8bf"))
	for y in [-10, -2, 6]:
		draw_rect(Rect2(9, y, 3, 4), ink)
	draw_rect(Rect2(-9, -8, 6, 16), ink)
	draw_rect(Rect2(-14, -3, 16, 6), ink)
	draw_rect(Rect2(-9, -4, 6, 7), Color("#fffbc8"))
	for side in [-1, 1]:
		var p := Vector2(side * 28, -side * 17)
		draw_rect(Rect2(p - Vector2(2, 7), Vector2(4,14)), Color.WHITE)
		draw_rect(Rect2(p - Vector2(7, 2), Vector2(14,4)), Color.WHITE)
