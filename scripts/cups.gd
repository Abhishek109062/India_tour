extends Control
## Cups of chai left in a daily run, and the chunks cleared so far.
const INK := Color("#1b2033")
var cups := 3
var score := 0
var pop := 0.0

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	position = Vector2(18, 18)
	size = Vector2(250, 54)

func update(left: int, done: int) -> void:
	if left != cups or done != score: pop = 1.0
	cups = left
	score = done

func _process(delta: float) -> void:
	pop = move_toward(pop, 0, delta * 3)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 250, 54), Color(INK, .86))
	draw_rect(Rect2(0, 50, 250, 4), Color("#f7c248"))
	for i in 3:
		var x := 14.0 + i * 34
		var full := i < cups
		draw_rect(Rect2(x, 14 - pop * 4 * int(full), 22, 24), Color("#6b7488") if not full else Color("#fff4d8"))
		draw_rect(Rect2(x + 3, 17 - pop * 4 * int(full), 16, 18), INK if not full else Color("#c9793a"))
		if full: draw_rect(Rect2(x + 3, 17 - pop * 4, 16, 4), Color("#e8a765"))
	draw_string(ThemeDB.fallback_font, Vector2(130, 36), "%d / 10" % score, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#82efcb"))
