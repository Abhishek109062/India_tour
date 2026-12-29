extends CanvasLayer
## Station Road only. The lamp tracks horizontal movement, keeping the landing
## surface lit even when the player jumps up onto the raised platforms.
const MASK = preload("res://scripts/station_light.gdshader")
const WARM := Color("#ffda8c")
var shade := ShaderMaterial.new()
var fixture := Node2D.new()
var bulb: ColorRect
var signal_text := Label.new()
var dust: Array[ColorRect] = []
var clock := 0.0
var street: Node2D

func _ready() -> void:
	street = get_parent()
	layer = 1
	var mask := ColorRect.new()
	mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.shader = MASK
	mask.material = shade
	add_child(mask)
	mask.resized.connect(func(): shade.set_shader_parameter("mask_size", mask.size))
	shade.set_shader_parameter("mask_size", mask.size)
	add_child(fixture)
	# Suspended enamel shade, brass collar and frosted lens.
	_strip(-3, -190, 6, 153, "#424253")
	_strip(-10, -45, 20, 21, "#5d5350")
	_strip(-10, -40, 20, 5, "#e69b45")
	_strip(-18, -29, 36, 9, "#476e70")
	_strip(-25, -21, 50, 8, "#245160")
	_strip(-33, -14, 66, 10, "#1b394c")
	_strip(-36, -7, 72, 6, "#ffae48")
	bulb = _strip(-27, -1, 54, 6, "#fff4cd")
	signal_text.position = Vector2(-105, 16)
	signal_text.size = Vector2(210, 36)
	signal_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	signal_text.add_theme_font_size_override("font_size", 23)
	signal_text.add_theme_constant_override("outline_size", 6)
	signal_text.add_theme_color_override("font_outline_color", Color("#0a101b"))
	signal_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fixture.add_child(signal_text)
	for i in range(24):
		dust.append(_strip(0, 0, 2 + i % 2, 2 + i % 2, "#fff6da"))
	_process(0)

func _strip(x: float, y: float, w: float, h: float, col: String) -> ColorRect:
	var r := ColorRect.new()
	r.position = Vector2(x, y)
	r.size = Vector2(w, h)
	r.color = Color(col)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fixture.add_child(r)
	return r

func _process(delta: float) -> void:
	if street.pause_open:
		return
	clock += delta
	var x: float = street.player.position.x
	var screen_x: float = street.player.get_global_transform_with_canvas().origin.x
	fixture.position = Vector2(screen_x, 192)
	shade.set_shader_parameter("lamp", fixture.position)
	# Spread the cone slightly over the two-level crossing and floating exit.
	var reach := 302.0
	if (x > 970 and x < 2040) or x > 3630:
		reach += 62.0 * maxf(smoothstep(970, 1210, x) * (1.0 - smoothstep(1800, 2040, x)), smoothstep(3630, 3880, x))
	shade.set_shader_parameter("reach", reach)
	var color := WARM
	signal_text.text = ""
	if x >= street.TT_ZONE_LEFT - 210 and x <= street.TT_ZONE_RIGHT:
		color = street.tt_lamp.color
		if street.retry_clues.has("tt"):
			signal_text.text = ["GO", "HOLD", "FREEZE"][street.tt_state]
	elif street.pf2_failed and x >= street.TRACK_LEFT - 160 and x < street.TRACK_RIGHT:
		signal_text.text = "PF 5  →" if street.pf2_timer >= 0 or not street.pf2_cover.visible or street.pf2_failed else "PF 2  →"
	elif street.prank.rematch and x >= 3390 and not street.prank.done and street.prank.clock >= 0 and street.prank.position.x > x:
		signal_text.text = "BAG!"
	elif street.loose_time >= .65 and street.loose_time < 1.65:
		signal_text.text = "STEP  →"
	bulb.color = color.lightened(.35)
	signal_text.add_theme_color_override("font_color", color)
	shade.set_shader_parameter("tint", color)
	for i in range(dust.size()):
		var t := fmod(clock * .09 + i * .618, 1.0)
		dust[i].position = Vector2(roundf(sin(i * 45.0 + t * 1.6) * (16 + 125 * t)), roundf(45 + 290 * t))
		dust[i].modulate.a = .46 * sin(PI * t)
