extends Node2D

const FULL_TEXTURES := {
	"asphalt": preload("res://assets/environments/street/roads/asphalt_curb.png"),
	"pavers": preload("res://assets/environments/street/roads/pavers_full.png"),
	"colonial": preload("res://assets/environments/street/roads/colonial_full.png"),
}

const DECK_TEXTURES := {
	"asphalt": preload("res://assets/environments/street/roads/asphalt_deck.png"),
	"pavers": preload("res://assets/environments/street/roads/pavers_deck.png"),
	"colonial": preload("res://assets/environments/street/roads/colonial_deck.png"),
	"flyover": preload("res://assets/environments/street/roads/flyover_deck.png"),
}

const POTHOLE_FULL := {
	"asphalt": preload("res://assets/environments/street/roads/pothole_asphalt.png"),
	"pavers": preload("res://assets/environments/street/roads/pothole_pavers.png"),
	"colonial": preload("res://assets/environments/street/roads/pothole_colonial.png"),
}

const POTHOLE_DECK := {
	"asphalt": preload("res://assets/environments/street/roads/pothole_flyover_deck.png"),
	"pavers": preload("res://assets/environments/street/roads/pothole_pavers_deck.png"),
	"colonial": preload("res://assets/environments/street/roads/pothole_colonial_deck.png"),
	"flyover": preload("res://assets/environments/street/roads/pothole_flyover_deck.png"),
}

@export var style := "asphalt"
@export var world_x := 0.0
@export var width := 256.0
@export var depth := 200.0
@export var draw_left_cap := false
@export var draw_right_cap := false

var sprite := Sprite2D.new()

func _ready() -> void:
	var tex: Texture2D
	if depth >= 140.0 and FULL_TEXTURES.has(style):
		tex = FULL_TEXTURES[style]
	else:
		tex = DECK_TEXTURES.get(style, DECK_TEXTURES["asphalt"])
	sprite.texture = tex
	sprite.centered = false
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sprite.region_enabled = true
	sprite.region_rect = Rect2(world_x, 0.0, width, tex.get_height())
	sprite.scale = Vector2(1.0, depth / float(tex.get_height()))
	add_child(sprite)

func set_span(new_x: float, new_w: float) -> void:
	position.x = new_x
	world_x = new_x
	width = maxf(0.0, new_w)
	if sprite.texture != null:
		sprite.region_rect = Rect2(new_x, 0.0, width, sprite.texture.get_height())
		sprite.visible = width > 0.5
	queue_redraw()

func _draw() -> void:
	if draw_left_cap:
		draw_rect(Rect2(0.0, 0.0, 6.0, depth), Color("#1c2028"))
		draw_rect(Rect2(6.0, 4.0, 4.0, depth - 8.0), Color("#3d3a3a"))
	if draw_right_cap:
		draw_rect(Rect2(width - 6.0, 0.0, 6.0, depth), Color("#1c2028"))
		draw_rect(Rect2(width - 10.0, 4.0, 4.0, depth - 8.0), Color("#3d3a3a"))

static func make_pothole(p_style: String, x: float, y: float, w: float, h: float) -> Sprite2D:
	var tex: Texture2D
	if h >= 140.0 and POTHOLE_FULL.has(p_style):
		tex = POTHOLE_FULL[p_style]
	else:
		tex = POTHOLE_DECK.get(p_style, POTHOLE_DECK["flyover"])
	var pit := Sprite2D.new()
	pit.texture = tex
	pit.centered = false
	pit.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pit.position = Vector2(x, y)
	pit.scale = Vector2(w / float(tex.get_width()), h / float(tex.get_height()))
	return pit
