extends Node2D
## A bystander with opinions. Uses the cast sheets, a speech bubble and,
## for the chaiwala, a kettle that pours while you stand still.
const Cast = preload("res://scripts/cast.gd")
const INK := Color("#1b2033")
const IDLE := Rect2(75, 76, 94, 144)
var who: String
var kettle: bool
var art := Sprite2D.new()
var bubble := Label.new()
var talk := 0.0
var waiting := ""
var beat := 0.0
var pour := 0.0:
	set(value):
		pour = value
		queue_redraw()

func _init(id: String, brews := false) -> void:
	who = id
	kettle = brews

func _ready() -> void:
	z_index = 1
	art.texture = Cast.texture(who)
	art.region_enabled = true
	art.region_filter_clip_enabled = true
	art.region_rect = Cast.frame(IDLE, who)
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.scale = Vector2.ONE * .58
	art.position.y = -art.region_rect.size.y * .29
	add_child(art)
	bubble.add_theme_font_size_override("font_size", 17)
	bubble.add_theme_color_override("font_color", INK)
	var paper := StyleBoxFlat.new()
	paper.bg_color = Color("#fff6de")
	paper.border_color = INK
	paper.set_border_width_all(3)
	paper.set_corner_radius_all(5)
	paper.content_margin_left = 10
	paper.content_margin_right = 10
	paper.content_margin_top = 3
	paper.content_margin_bottom = 4
	bubble.add_theme_stylebox_override("normal", paper)
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.hide()
	add_child(bubble)

func say(line: String, seconds := 2.0) -> void:
	bubble.text = line
	bubble.reset_size()
	bubble.show()
	bubble.position = Vector2(-bubble.size.x * .5, -140 - bubble.size.y * .5)
	# Keep the text inside the left wall of the level.
	bubble.position.x = maxf(bubble.position.x, 10 - global_position.x)
	talk = seconds

func queue_taunt(line: String) -> void: waiting = line

func _process(delta: float) -> void:
	var stage: Node = get_parent().level
	if stage.pause_open: return
	beat += delta
	art.scale.y = .58 + .008 * sin(beat * 4)
	art.position.y = -art.region_rect.size.y * art.scale.y * .5
	art.flip_h = stage.player.position.x < position.x
	if not waiting.is_empty() and not stage.player.dying:
		if absf(stage.player.position.x - position.x) < 330: say(waiting, 2.2)
		waiting = ""
	if talk > 0:
		talk -= delta
		if talk <= 0: bubble.hide()

func _draw() -> void:
	if not kettle: return
	# A folding table, the kettle and a row of kulhads.
	for x in [30, 78]: draw_rect(Rect2(x, -30, 5, 30), INK)
	draw_rect(Rect2(24, -36, 66, 9), INK)
	draw_rect(Rect2(27, -34, 60, 4), Color("#b87845"))
	draw_rect(Rect2(33, -58, 26, 23), INK)
	draw_rect(Rect2(36, -55, 20, 17), Color("#b9c6cf"))
	draw_rect(Rect2(36, -55, 6, 17), Color("#e7eff2"))
	draw_rect(Rect2(41, -64, 10, 7), INK)
	draw_rect(Rect2(58, -54, 9, 5), INK)
	for x in [68, 78]:
		draw_rect(Rect2(x - 1, -47, 9, 12), INK)
		draw_rect(Rect2(x + 1, -45, 5, 8), Color("#c9693f"))
	if pour > 0:
		draw_rect(Rect2(66, -52, 3, 14), Color("#c98546"))
		draw_arc(Vector2(0, -112), 13, 0, TAU, 28, INK, 9)
		draw_arc(Vector2(0, -112), 13, -PI / 2, -PI / 2 + TAU * minf(1, pour), 28, Color("#ffca42"), 5)
