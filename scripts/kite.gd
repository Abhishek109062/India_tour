extends Node2D
## The kite in the runner's hands: folded on the back, open overhead.
const TEX = preload("res://assets/environments/patang/kite_red.png")
var player: CharacterBody2D
var open := 0.0
var t := 0.0

func _process(delta: float) -> void:
	t += delta
	open = move_toward(open, 1.0 if player.gliding else 0.0, delta * 7)
	visible = player.can_glide and not player.dying and not player.entering
	z_index = 1 if player.gliding else -1
	queue_redraw()

func _draw() -> void:
	var side := -1.0 if player.sprite.flip_h else 1.0
	var size := Vector2(84, 126) * lerpf(.52, .95, open)
	var at := Vector2(-20 * side, -44).lerp(Vector2(4 * side + sin(t * 5) * 3, -128 + sin(t * 7) * 2), open)
	if open > .2:
		draw_line(Vector2(9 * side, -52), at + Vector2(0, size.y * .2), Color("#fff4d8"), 2)
		draw_line(Vector2(-7 * side, -52), at + Vector2(0, size.y * .2), Color("#fff4d8"), 2)
	draw_set_transform(at, lerpf(.5, .12 * sin(t * 4), open) * side)
	draw_texture_rect(TEX, Rect2(-size * .5, size), false)
