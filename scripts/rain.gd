extends Node2D
## Rain over the visible part of the street. It leans before a gust arrives,
## so the weather itself is the warning.
var stage: Node
var t := 0.0

func _process(delta: float) -> void:
	if stage.pause_open: return
	t += delta
	queue_redraw()

func _draw() -> void:
	var view := get_viewport_rect().size
	var left: float = stage.camera.position.x - view.x * .5
	var top: float = stage.camera.position.y - view.y * .5
	var slant: float = stage.lean
	for i in 90:
		var speed := 900.0 + i % 5 * 130
		var y := fposmod(i * 97.0 + t * speed, view.y + 60) - 30
		var x := fposmod(i * 173.0 - t * speed * slant * .7 - left * (.2 + i % 3 * .1), view.x + 80) - 40
		var length := 18.0 + i % 4 * 7
		draw_line(Vector2(left + x, top + y), Vector2(left + x + length * slant * .8, top + y - length), Color(.86, .95, 1, .26 + i % 3 * .12), 2 + i % 2)
