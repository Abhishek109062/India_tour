extends Node

const SKY_TEX = preload("res://assets/environments/street/street-background-concept.png")
const BUNTING_TEX = preload("res://assets/environments/street/props/bunting_strip.png")

const SFX := {
	"camera": preload("res://assets/sounds/camera.wav"),
	"dhol": preload("res://assets/sounds/dhol.wav"),
	"walk_a": preload("res://assets/sounds/walk_a.wav"),
	"walk_b": preload("res://assets/sounds/walk_b.wav"),
	"jump": preload("res://assets/sounds/jump.wav"),
	"pothole_open": preload("res://assets/sounds/pothole_open.wav"),
	"pothole_shift": preload("res://assets/sounds/pothole_shift.wav"),
	"fall": preload("res://assets/sounds/fall.wav"),
	"auto_horn": preload("res://assets/sounds/auto_horn.wav"),
	"slap_thud": preload("res://assets/sounds/slap_thud.wav"),
	"boing": preload("res://assets/sounds/boing.wav"),
	"zap": preload("res://assets/sounds/zap.wav"),
	"cow_moo": preload("res://assets/sounds/cow_moo.wav"),
	"mirror_warp": preload("res://assets/sounds/mirror_warp.wav"),
	"shutter_clank": preload("res://assets/sounds/shutter_clank.wav"),
	"station_chime": preload("res://assets/sounds/station_chime.wav"),
	"phatak_ding": preload("res://assets/sounds/phatak_ding.wav"),
	"tt_whistle": preload("res://assets/sounds/tt_whistle.wav"),
	"victory": preload("res://assets/sounds/victory.wav"),
	"checkpoint": preload("res://assets/sounds/checkpoint.wav"),
	"crack": preload("res://assets/sounds/crack.wav"),
	"landing": preload("res://assets/sounds/landing.wav"),
	"leap": preload("res://assets/sounds/leap.wav"),
	"metal_a": preload("res://assets/sounds/metal_a.wav"),
	"metal_b": preload("res://assets/sounds/metal_b.wav"),
	"ouch": preload("res://assets/sounds/ouch.wav"),
	"retry": preload("res://assets/sounds/retry.wav"),
	"roll": preload("res://assets/sounds/roll.wav"),
	"shadow": preload("res://assets/sounds/shadow.wav"),
	"shunt": preload("res://assets/sounds/shunt.wav"),
	"shutter": preload("res://assets/sounds/shutter.wav"),
	"skid": preload("res://assets/sounds/skid.wav"),
	"spray": preload("res://assets/sounds/spray.wav"),
	"sweep": preload("res://assets/sounds/sweep.wav"),
	"swing": preload("res://assets/sounds/swing.wav"),
	"tap": preload("res://assets/sounds/tap.wav"),
	"ticket": preload("res://assets/sounds/ticket.wav"),
	"wood_a": preload("res://assets/sounds/wood_a.wav"),
	"wood_b": preload("res://assets/sounds/wood_b.wav"),
	"kite_open": preload("res://assets/sounds/kite_open.wav"),
	"gust": preload("res://assets/sounds/gust.wav"),
	"papad": preload("res://assets/sounds/papad.wav"),
	"cooker": preload("res://assets/sounds/cooker.wav"),
	"monkey": preload("res://assets/sounds/monkey.wav"),
	"thunder": preload("res://assets/sounds/thunder.wav"),
	"splash": preload("res://assets/sounds/splash.wav"),
	"paddle": preload("res://assets/sounds/paddle.wav"),
	"flip": preload("res://assets/sounds/flip.wav"),
	"pop": preload("res://assets/sounds/pop.wav"),
	"slurp": preload("res://assets/sounds/slurp.wav"),
	"bark": preload("res://assets/sounds/bark.wav"),
	"flutter": preload("res://assets/sounds/flutter.wav"),
	"medal": preload("res://assets/sounds/medal.wav"),
	"wah": preload("res://assets/sounds/wah.wav"),
	"drip": preload("res://assets/sounds/drip.wav"),
	"clap": preload("res://assets/sounds/clap.wav"),
	"rewind": preload("res://assets/sounds/rewind.wav"),
}

const ROAST_PREFIX := [
	"Nice try!",
	"Oops, again!",
	"Close one!",
	"Plot twist!",
	"Train chhoot jayegi!",
]

static func play(host: Node, sfx_name: String, volume_db := -3.0, pitch := 1.0) -> void:
	if host.is_inside_tree():
		host.get_node("/root/GameSound").play_cue(sfx_name, volume_db, pitch)

# Machinery gets quieter with distance. Never play an off-screen cycle as a hint.
static func nearby(listener: Node2D, source_x: float, key: String, db := -5.0, pitch := 1.0) -> void:
	var distance := absf(listener.global_position.x - source_x)
	if distance < 680:
		play(listener, key, db - 14.0 * smoothstep(180, 680, distance), pitch)

static func add_sky_backdrop(host: Node, tint: Color, street: int) -> Sprite2D:
	var backdrop := CanvasLayer.new()
	backdrop.layer = -1
	host.add_child(backdrop)
	var sky := Sprite2D.new()
	sky.centered = false
	var size := Vector2(1520, 1040)
	if street >= 9:
		sky.texture = load("res://assets/environments/street/railway_sky.png")
		size.y = 770
		sky.modulate = Color("#e2ddff") if street == 10 else Color.WHITE
	elif street in [4, 6, 8]:
		sky.texture = load("res://assets/environments/street/bazaar_sky.png")
		size.y = 870
		sky.modulate = Color("#ffceb7") if street == 8 else Color.WHITE
	else:
		sky.texture = SKY_TEX
		sky.modulate = Color("#ddb8ce") if street == 7 else tint
	sky.scale = size / sky.texture.get_size()
	sky.position.x = -120
	backdrop.add_child(sky)
	sky.set_meta("base_height", size.y)
	return sky

static func fit_sky(sky: Sprite2D) -> void:
	var view := sky.get_viewport_rect().size
	var extent := Vector2(view.x + 240, maxf(sky.get_meta("base_height"), view.y))
	sky.scale = extent / sky.texture.get_size()

static func update_parallax(sky: Sprite2D, cam_x: float, origin_x := 640.0) -> void:
	if sky == null:
		return
	sky.position.x = -120.0 - clampf((cam_x - origin_x) * 0.045, -110.0, 110.0)

static func prop(host: Node, path: String, x: float, bottom_y: float, factor := 1.0, z := 0) -> Sprite2D:
	var sp := Sprite2D.new()
	sp.texture = load(path)
	sp.centered = false
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sp.scale = Vector2.ONE * factor
	sp.z_index = z
	sp.position = Vector2(x - sp.texture.get_width() * factor / 2.0, bottom_y - sp.texture.get_height() * factor)
	host.add_child(sp)
	return sp

static func add_anchored_bunting(host: Node, x_start: float, x_end: float, y: float, post_bottom_y: float, left_post := true, right_post := true) -> void:
	# Always support garlands with real poles so nothing ever floats in mid-air.
	if left_post:
		var lp := ColorRect.new()
		lp.position = Vector2(x_start - 3.0, y - 4.0)
		lp.size = Vector2(6.0, post_bottom_y - (y - 4.0))
		lp.color = Color("#2a2422")
		lp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.add_child(lp)
	if right_post:
		var rp := ColorRect.new()
		rp.position = Vector2(x_end - 3.0, y - 4.0)
		rp.size = Vector2(6.0, post_bottom_y - (y - 4.0))
		rp.color = Color("#2a2422")
		rp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.add_child(rp)
	var span := BUNTING_TEX.get_width()
	var x := x_start
	while x < x_end:
		var w := minf(float(span), x_end - x)
		var sp := Sprite2D.new()
		sp.texture = BUNTING_TEX
		sp.centered = false
		sp.region_enabled = true
		sp.region_rect = Rect2(0, 0, w, BUNTING_TEX.get_height())
		sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sp.position = Vector2(x, y)
		host.add_child(sp)
		x += span - 4

static func make_pill_label(parent: Node, title: String, x: float, y: float, width: float, height: float, font_size := 18, fg := Color.WHITE, bg := Color(0.11, 0.14, 0.20, 0.86)) -> Label:
	var panel := ColorRect.new()
	panel.position = Vector2(x, y)
	panel.size = Vector2(width, height)
	panel.color = bg
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(panel)
	var lbl := Label.new()
	lbl.text = title
	lbl.size = Vector2(width, height)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", fg)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(lbl)
	return lbl

static func _frame(bg: Color, edge: Color, shadow := true) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = edge
	box.set_border_width_all(3)
	box.set_corner_radius_all(6)
	box.content_margin_left = 14
	box.content_margin_right = 14
	if shadow:
		box.shadow_color = Color("#10152799")
		box.shadow_size = 1
		box.shadow_offset = Vector2(0, 4)
	return box

static func style_button(btn: Button, font_size: int) -> void:
	btn.focus_mode = Control.FOCUS_NONE
	var normal := _frame(Color("#182339ef"), Color("#ffca58"))
	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", normal)
	btn.add_theme_stylebox_override("pressed", _frame(Color("#ffc253"), Color("#fff5cb"), false))
	btn.add_theme_color_override("font_color", Color("#fff7dd"))
	btn.add_theme_color_override("font_pressed_color", Color("#1c2028"))
	btn.add_theme_font_size_override("font_size", font_size)

static func style_hud(controls: CanvasLayer) -> void:
	var msg: Label = controls.get_node("Message")
	msg.position = Vector2(192, 84)
	msg.size = Vector2(896, 76)
	msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	msg.add_theme_font_size_override("font_size", 21)
	msg.add_theme_color_override("font_color", Color("#fff3d1"))
	msg.add_theme_stylebox_override("normal", _frame(Color("#152336f5"), Color("#f6b753")))
	msg.hide()

static func shake(cam: Camera2D, strength := 6.0, duration := 0.16) -> void:
	if cam == null or not cam.is_inside_tree():
		return
	var tw := cam.create_tween()
	var steps := 4
	for i in range(steps):
		var decay := 1.0 - float(i) / float(steps)
		var ox := randf_range(-strength, strength) * decay
		var oy := randf_range(-strength, strength) * decay
		tw.tween_property(cam, "offset", Vector2(ox, oy), duration / float(steps + 1))
	tw.tween_property(cam, "offset", Vector2.ZERO, duration / float(steps + 1))

static func burst_dust(host: Node2D, pos: Vector2, col := Color("#e6dccb"), count := 7, z := 4) -> void:
	if host == null or not host.is_inside_tree():
		return
	for _i in range(count):
		var p := ColorRect.new()
		var sz := randf_range(5.0, 9.0)
		p.size = Vector2(sz, sz)
		p.position = pos - p.size * 0.5
		p.color = col
		p.z_index = z
		p.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.add_child(p)
		var dest := p.position + Vector2(randf_range(-42.0, 42.0), randf_range(-34.0, -8.0))
		var tw := p.create_tween()
		tw.set_parallel(true)
		tw.tween_property(p, "position", dest, randf_range(0.24, 0.38))
		tw.tween_property(p, "modulate:a", 0.0, randf_range(0.24, 0.38))
		tw.chain().tween_callback(p.queue_free)

static func add_steam_emitter(host: Node2D, pos: Vector2) -> void:
	var timer := Timer.new()
	timer.wait_time = 0.45
	timer.autostart = true
	timer.timeout.connect(func() -> void:
		if not host.is_inside_tree():
			return
		var puff := ColorRect.new()
		puff.size = Vector2(7, 7)
		puff.position = pos + Vector2(randf_range(-6.0, 6.0), 0.0)
		puff.color = Color(1.0, 0.98, 0.92, 0.72)
		puff.mouse_filter = Control.MOUSE_FILTER_IGNORE
		host.add_child(puff)
		var tw := puff.create_tween()
		tw.set_parallel(true)
		tw.tween_property(puff, "position", puff.position + Vector2(randf_range(-8.0, 10.0), -34.0), 1.1)
		tw.tween_property(puff, "modulate:a", 0.0, 1.1)
		tw.chain().tween_callback(puff.queue_free)
	)
	host.add_child(timer)

static func confetti(controls: CanvasLayer, count := 48) -> void:
	var palette := [Color("#f7c248"), Color("#ee7350"), Color("#48c294"), Color("#fff5c9"), Color("#56949a")]
	for i in range(count):
		var c := ColorRect.new()
		c.size = Vector2(randf_range(8.0, 13.0), randf_range(8.0, 13.0))
		c.position = Vector2(randf_range(120.0, controls.get_viewport().get_visible_rect().size.x - 120.0), randf_range(-120.0, -10.0))
		c.color = palette[i % palette.size()]
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		controls.add_child(c)
		var fall_dur := randf_range(1.6, 2.8)
		var dest := Vector2(c.position.x + randf_range(-90.0, 90.0), randf_range(640.0, 790.0))
		var tw := c.create_tween()
		tw.set_parallel(true)
		tw.tween_property(c, "position", dest, fall_dur)
		tw.tween_property(c, "rotation", randf_range(-6.0, 6.0), fall_dur)
		tw.chain().tween_property(c, "modulate:a", 0.0, 0.35)
		tw.chain().tween_callback(c.queue_free)

static func ground_shadow(host: Node2D, rx := 22.0, ry := 6.0, y_off := 0.0) -> Polygon2D:
	var pts := PackedVector2Array()
	for i in range(12):
		var a := TAU * float(i) / 12.0
		pts.append(Vector2(cos(a) * rx, sin(a) * ry + y_off))
	var poly := Polygon2D.new()
	poly.polygon = pts
	poly.color = Color(0.08, 0.09, 0.13, 0.36)
	poly.z_index = -1
	host.add_child(poly)
	return poly

static func roast(attempt_num: int, hint: String) -> String:
	if not hint.is_empty():
		return hint
	return ROAST_PREFIX[attempt_num % ROAST_PREFIX.size()]

static func spill(host: Node2D, left: float, right: float, walk_y: float) -> void:
	# Stepped puddle edges and broken reflections, aligned with the slippery span.
	var surface := Node2D.new()
	surface.position = Vector2(left, walk_y - 5)
	host.add_child(surface)
	surface.draw.connect(func() -> void:
		var width := right - left
		for x in range(0, int(width), 10):
			var t := float(x) / width
			var h := 6 + roundi(13 * sin(t * PI) + 4 * sin(t * 31))
			surface.draw_rect(Rect2(x, -h, 10, h * 2), Color("#5e3641"))
			surface.draw_rect(Rect2(x, 3 - h, 10, h * 2 - 6), Color("#c66837"))
			if x % 50 < 30:
				surface.draw_rect(Rect2(x, 2 - h, 10, 4), Color("#ffe598"))
			if x % 80 < 40:
				surface.draw_rect(Rect2(x, 2, 10, 3), Color("#fca845"))
	)
