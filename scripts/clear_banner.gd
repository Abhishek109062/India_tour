extends CanvasLayer
## Lives on the root so it can ride over the next stage. Never takes input.
const FX = preload("res://scripts/game_fx.gd")
const Chapters = preload("res://scripts/chapters.gd")
const RANKS := ["PEHLI BAAR MEIN! WAH!", "Almost professional.", "Third time lucky.",
	"Pure stubbornness.", "The traps know your name.", "Neighbours clapped. Slowly."]

static func show_on(tree: SceneTree, stage: int, tries: int, seconds: float, fresh: Array[String], record: bool) -> void:
	var old := tree.root.get_node_or_null("ClearBanner")
	if old:
		old.name = "OldBanner"
		old.queue_free()
	var banner := new()
	banner.name = "ClearBanner"
	banner.layer = 15
	tree.root.add_child.call_deferred(banner)
	banner._fill.call_deferred(stage, tries, seconds, fresh, record)

static func clock(seconds: float) -> String:
	return "%d:%04.1f" % [int(seconds) / 60, fmod(seconds, 60)]

func _fill(stage: int, tries: int, seconds: float, fresh: Array[String], record: bool) -> void:
	var view := get_viewport().get_visible_rect().size
	var card := Panel.new()
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.size = Vector2(560, 84 if fresh.is_empty() else 118)
	card.position = Vector2((view.x - card.size.x) * .5, -140)
	card.add_theme_stylebox_override("panel", FX._frame(Color("#152336f2"), Color("#ff7fc4") if Chapters.ulta else Color("#f6b753")))
	add_child(card)
	_line(card, "%s   CLEARED" % Chapters.STORY_LINES[stage][0], 8, 22, Color("#ffd35c"))
	var rank: String = RANKS[clampi(tries - 1, 0, 2) if tries < 4 else (3 if tries < 8 else (4 if tries < 15 else 5))]
	_line(card, "%s%s     •     %d %s     •     %s" % [clock(seconds), "  BEST!" if record else "", tries, "TRY" if tries == 1 else "TRIES", rank], 43, 16, Color("#fff3d1"))
	if not fresh.is_empty():
		_line(card, "NEW MEDAL   " + "   +   ".join(fresh), 76, 19, Color("#6ce6be"))
		FX.play(self, "medal", -8)
	var move := card.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	move.tween_property(card, "position:y", 14.0, .35)
	move.tween_interval(2.3)
	move.tween_property(card, "position:y", -150.0, .3).set_ease(Tween.EASE_IN)
	move.tween_callback(queue_free)

func _line(card: Control, text: String, y: float, font: int, ink: Color) -> void:
	var label := Label.new()
	label.text = text
	label.position.y = y
	label.size.x = card.size.x
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font)
	label.add_theme_color_override("font_color", ink)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(label)
