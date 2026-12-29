extends "res://scripts/office_art.gd"
## Reactive Indian office hazards and scenery. Clocks are owned by office.gd.
var style: String
var state := 0:
	set(value):
		if state != value:
			queue_redraw()
		state = value
var amount := 0.0:
	set(value):
		if amount != value:
			queue_redraw()
		amount = value
var changed := false
var flash := 0.0:
	set(value):
		if flash != value:
			queue_redraw()
		flash = value

func _init(which: String, width := 0, theme := 0) -> void:
	super(Part.DESK, width, theme)
	style = which

func reset(alternate: bool) -> void:
	state = 0
	amount = 0.0
	flash = 0.0
	changed = alternate
	show()
	queue_redraw()

func _draw() -> void:
	match style:
		"backdrop": _background()
		"rope": _rope()
		"chair": _chair()
		"cart": _cart(false)
		"tea_cart": _cart(true)
		"scooter": _scooter()
		"shutter": _shutter()
		"xerox": _xerox()
		"ink_pad": _ink_pad()
		"fan_gust": _fan_gust()
		"press": _press()
		"tiffin": _tiffin()
		"bell": _bell()
		"monitor": _monitor()
		"kettle": _kettle()
		"sheets": _sheets()
		"mat": _mat()
		"stamp": _stamp()
		"prize_peon": _prize_peon()
		"screen": _screen()
		"form_pad": _form_pad()
		"tape": _tape()
		"typewriter": _typewriter()
		"wire_box": _wire_box()
		"slip": _sig_slip()
		"beam": _beam()
		"sofa": _sofa()
		"tube": _tube()
		"token_mat": _token_mat()
		"plate": _plate()
		"bulb_bar": _bulb_bar()
		"brick": _brick()
		"switch_pad": _switch_pad()
		"file_item": _file_item()
		"bin": _bin()
		"scale_bar": _scale_bar()
		"db_meter": _db_meter()
		"poster": _poster()
		"bell_btn": _bell_btn()
		"folder": _folder()
		"eye_sign": _eye_sign()
		"shredder_pit": _shredder_pit()
		"trap_tile": _trap_tile()
		"staple_trap": _staple_trap()
		"fan_drop": _fan_drop()
		"fake_ticket": _fake_ticket()
		"cabinet_drop": _cabinet_drop()
		"sarcasm_brick": _sarcasm_brick()
		"door_wheels": _door_wheels()
		"file_topple": _file_topple()
		"decoy_cp": _decoy_cp()
		"type_zap": _type_zap()
		"poison_chai": _poison_chai()

func _background() -> void:
	# Translucent mint-cream interior walls with tall arched windows letting daylight through.
	for x in range(0, span, 360):
		box(x, 0, 26, 720, Color(0.29, 0.44, 0.42, 0.34))
		# Wainscoting band near lower half
		box(x + 26, 392, 334, 328, Color(0.42, 0.62, 0.58, 0.25))
		box(x + 26, 386, 334, 8, Color(0.55, 0.35, 0.21, 0.42))
		# Tall window recess letting parallax skyline show
		box(x + 92, 134, 168, 224, Color(0.95, 0.92, 0.84, 0.14))
		box(x + 86, 128, 180, 10, Color(0.55, 0.35, 0.21, 0.36))
		box(x + 86, 352, 180, 10, Color(0.55, 0.35, 0.21, 0.36))
		box(x + 172, 134, 6, 220, Color(0.55, 0.35, 0.21, 0.25))

func _rope() -> void:
	# Brass stanchion poles + red velvet rope rising with amount (0 -> 1).
	for side in [-1, 1]:
		var px: int = side * 76
		box(px - 16, -12, 32, 12, INK)
		box(px - 12, -10, 24, 8, BRASS)
		box(px - 5, -96, 10, 86, INK)
		box(px - 3, -92, 6, 80, BRASS)
		draw_circle(Vector2(px, -98), 8, INK)
		draw_circle(Vector2(px, -98), 5, GOLD)
	var ry := roundi(-46 - amount * 168)
	box(-76, ry - 6, 152, 12, INK)
	box(-72, ry - 3, 144, 6, VERMILION)
	box(-72, ry - 1, 144, 2, PINK)

func _chair() -> void:
	# Rolling swivel office chair; red brake sparks & warning halo when lunging (state == 1).
	draw_set_transform(Vector2(0, 0), 0, Vector2.ONE)
	draw_rect(Rect2(-34, -4, 68, 5), Color(0.11, 0.14, 0.20, 0.28))
	var tilt := -0.10 if state == 1 else 0.0
	draw_set_transform(Vector2(0, -10), tilt, Vector2.ONE)
	for wx in [-26, 0, 26]:
		draw_circle(Vector2(wx, 2), 9, INK)
		draw_circle(Vector2(wx, 2), 5, RED if state == 1 else STEEL)
		draw_circle(Vector2(wx, 2), 2, PAPER if state == 1 else INK)
	box(-28, -12, 56, 8, INK)
	box(-24, -9, 48, 3, STEEL)
	box(-7, -34, 14, 24, INK)
	box(-4, -32, 8, 20, SLATE)
	# Curved armrest & plush cushion
	box(-30, -44, 60, 16, INK)
	var cushion := Color("#a83439") if state == 1 else (TEAL if variant % 2 == 0 else Color("#8f3538"))
	box(-26, -40, 52, 10, cushion)
	box(-22, -39, 40, 3, cushion.lightened(0.28))
	# Backrest with stitched seam
	box(14, -98, 18, 62, INK)
	box(18, -94, 10, 54, cushion)
	box(20, -90, 3, 46, cushion.lightened(0.24))
	box(-10, -64, 26, 6, INK)
	box(-8, -62, 22, 3, SLATE)
	draw_set_transform(Vector2.ZERO)
	if state == 1:
		# Glowing brake sparks behind casters
		var sp := roundi(sin(amount * 40.0) * 6.0)
		box(28, -16 + sp * 0.4, 12, 5, GOLD)
		box(34, -22 - sp * 0.3, 9, 4, VERMILION)
		box(38, -10 + sp * 0.2, 8, 4, LEMON)

func _cart(tea: bool) -> void:
	# Paper-ream cart or peon's chai trolley.
	for wx in [-34, 34]:
		draw_circle(Vector2(wx, -10), 10, INK)
		draw_circle(Vector2(wx, -10), 6, STEEL)
	box(-44, -28, 88, 14, INK)
	box(-40, -24, 80, 6, BRASS if tea else SLATE)
	box(34, -92, 8, 66, INK)
	box(36, -90, 4, 62, STEEL)
	if tea:
		box(-32, -62, 34, 34, INK)
		box(-28, -58, 26, 26, BRASS)
		box(-20, -68, 12, 8, GOLD)
		box(8, -44, 18, 16, INK)
		box(11, -41, 12, 10, CREAM)
	else:
		for i in 3:
			box(-34 + i * 2, -40 - i * 16, 56, 14, INK)
			box(-30 + i * 2, -37 - i * 16, 48, 8, FILE if i == 1 else PAPER)

func _scooter() -> void:
	# Cute pastel mint scooter outside the canteen.
	for wx in [-38, 38]:
		draw_circle(Vector2(wx, -15), 15, INK)
		draw_circle(Vector2(wx, -15), 9, STEEL)
		draw_circle(Vector2(wx, -15), 4, INK)
	box(-46, -54, 92, 32, INK)
	box(-42, -50, 84, 24, MINT)
	box(-36, -46, 72, 6, CREAM)
	box(-22, -66, 36, 14, INK)
	box(-18, -62, 28, 8, TEAK_DARK)
	box(-48, -92, 16, 42, INK)
	box(-44, -88, 8, 34, MINT)
	draw_circle(Vector2(-50, -82), 8, LEMON)

func _shutter() -> void:
	# Brass counter shutter dropping inside frame (amount 0=open, 1=closed).
	var h := roundi(amount * 114)
	if h > 0:
		box(-52, -138, 104, h, INK)
		for y in range(-136, -136 + h, 14):
			box(-48, y, 96, min(10, -136 + h - y), BRASS if (y / 14) % 2 == 0 else Color("#b88a34"))
	# Status light plaque above
	box(-32, -172, 64, 18, INK)
	var lamp := GREEN if state == 0 else (GOLD if state == 1 else VERMILION)
	box(-28, -168, 56, 10, lamp)

func _xerox() -> void:
	# Detailed boxy office photocopier with paper stack, buttons, scanner bar & flash bloom.
	draw_rect(Rect2(-58, -5, 118, 6), Color(0.11, 0.14, 0.20, 0.28))
	# Side paper output tray
	box(46, -54, 24, 10, INK)
	box(48, -51, 20, 5, STEEL)
	box(52, -57, 14, 4, PAPER)
	# Main cabinet + casters
	for wx in [-34, 34]:
		draw_circle(Vector2(wx, -6), 6, INK)
		draw_circle(Vector2(wx, -6), 3, STEEL)
	box(-52, -92, 104, 86, INK)
	box(-48, -88, 96, 78, Color("#cdd6d2"))
	box(-48, -88, 96, 20, SLATE)
	box(-48, -68, 96, 4, Color("#9ba8a5"))
	# Lid hinge + platen glass
	box(-44, -96, 88, 10, INK)
	box(-40, -93, 80, 5, Color("#e4ebe8"))
	box(-40, -82, 54, 8, Color("#1f3a40"))
	# Blinking status buttons
	var blink := int(fmod(amount * 3.0, 2.0))
	box(22, -82, 10, 6, GREEN if blink == 0 else Color("#285c48"))
	box(35, -82, 8, 6, GOLD if flash > 0 else VERMILION)
	# Drawer handles & paper tray
	box(-34, -56, 68, 20, INK)
	box(-30, -52, 60, 12, Color("#adbab6"))
	box(-16, -48, 32, 4, SLATE)
	box(-34, -30, 68, 18, INK)
	box(-30, -26, 60, 10, PAPER)
	box(-22, -23, 44, 3, Color("#d4cab4"))
	# Sweeping green scanner beam
	var bar_x := -38 + fmod(amount * 120.0, 44.0)
	box(bar_x, -83, 9, 10, LEMON)
	box(bar_x + 2, -81, 5, 6, GREEN)
	if flash > 0.0:
		draw_circle(Vector2(0, -88), 118, Color(1, 1, 0.94, minf(0.88, flash * 5.0)))

func _ink_pad() -> void:
	var squash := roundi(flash * 14.0)
	box(-44, -22 + squash, 88, 22 - squash, INK)
	box(-40, -18 + squash, 80, 14 - squash, TEAK_DARK)
	box(-36, -26 + squash, 72, 10, VERMILION)
	box(-30, -24 + squash, 60, 4, PINK)

func _fan_gust() -> void:
	# Overhead spinning fan anchored to the ceiling + drifting white paper ribbons.
	box(-3, -576, 6, 376, INK)
	box(-16, -206, 32, 12, INK)
	box(-12, -202, 24, 6, STEEL)
	var span_w := roundi(22 + 54 * absf(sin(amount * 10.0)))
	box(-span_w, -202, span_w * 2, 6, INK)
	box(-span_w + 3, -201, max(2, span_w * 2 - 6), 4, CREAM)
	if state != 0:
		for i in 5:
			var prog := fmod(amount * 1.9 + i * 0.2, 1.0)
			var px := state * (prog * 220.0 - 110.0)
			var py := -170.0 + i * 32.0 + sin(amount * 8 + i) * 8.0
			box(px - 10, py - 3, 20, 6, Color(1, 0.98, 0.90, 0.78))

func _press() -> void:
	# Heavy ceiling-mounted hydraulic rubber-stamp press with red ink target ring & splatter.
	var drop := roundi(amount * 260.0)
	# Target ink ring painted cleanly on floor (brightens on telegraph state==1)
	var ring_a := 0.92 if state == 1 else 0.62
	draw_rect(Rect2(-54, -7, 108, 8), Color(0.87, 0.24, 0.22, ring_a))
	draw_rect(Rect2(-44, -5, 88, 4), Color(1.0, 0.72, 0.68, ring_a * 0.6))
	# Ceiling bracket + steel guide rod
	box(-28, -584, 56, 18, INK)
	box(-24, -580, 48, 10, SLATE)
	box(-11, -566, 22, 260 + drop, INK)
	box(-7, -566, 14, 260 + drop, STEEL)
	box(-3, -566, 4, 260 + drop, CREAM)
	# Coil spring collar
	for sy in range(-540, -320 + drop, 28):
		box(-15, sy, 30, 5, INK)
		box(-12, sy + 1, 24, 3, BRASS)
	# Heavy wooden stamp block + brass rivets + vermilion rubber pad
	var by := -306 + drop
	box(-48, by, 96, 40, INK)
	box(-44, by + 4, 88, 24, TEAK)
	box(-44, by + 4, 88, 6, TEAK_LIGHT)
	for rx in [-36, -12, 12, 36]:
		box(rx - 3, by + 12, 6, 6, BRASS)
	box(-48, by + 28, 96, 16, INK)
	box(-44, by + 30, 88, 10, VERMILION)
	box(-38, by + 36, 76, 4, Color("#9e1f1c"))
	if state == 1 and amount < 0.08:
		# Subtle downward anticipation chevron
		draw_polygon(PackedVector2Array([Vector2(-10, by + 56), Vector2(10, by + 56), Vector2(0, by + 70)]), [RED])

func _tiffin() -> void:
	var bottom := roundi(-29 - amount * 195.0)
	box(-2, -560, 4, 560 + bottom - 68, INK)
	box(-22, bottom - 72, 44, 68, INK)
	for i in 3:
		box(-18, bottom - 68 + i * 21, 36, 18, STEEL if i % 2 == 0 else CREAM)
		box(-18, bottom - 50 + i * 21, 36, 3, SLATE)
	box(-24, bottom - 76, 48, 6, BRASS)

func _bell() -> void:
	var bottom := roundi(-29 - amount * 195.0)
	box(-2, -560, 4, 560 + bottom - 50, INK)
	draw_circle(Vector2(0, bottom - 26), 28, INK)
	draw_circle(Vector2(0, bottom - 26), 23, BRASS)
	draw_circle(Vector2(0, bottom - 26), 16, GOLD)
	box(-6, bottom - 6, 12, 10, INK)

func _monitor() -> void:
	box(-44, -92, 88, 68, INK)
	box(-38, -86, 76, 54, STEEL)
	box(-32, -80, 64, 42, VERMILION if state == 1 else GREEN)
	box(-24, -64, 48, 8, PAPER)
	box(-10, -24, 20, 14, SLATE)
	box(-26, -12, 52, 12, INK)

func _kettle() -> void:
	box(-26, -54, 52, 54, INK)
	box(-22, -48, 44, 44, BRASS)
	box(-16, -42, 32, 8, LEMON)
	box(-12, -62, 24, 10, INK)
	box(-8, -58, 16, 6, GOLD)
	if state == 1:
		for i in 4:
			var sy := -68.0 - fmod(amount * 150.0 + i * 28.0, 112.0)
			var sx := sin(amount * 12 + i) * 14.0
			draw_circle(Vector2(sx, sy), 12, Color(1, 0.99, 0.95, 0.65))

func _sheets() -> void:
	for i in 3:
		var ox := -12 + i * 12
		var oy := -24 - roundi(absf(sin(amount * 10 + i)) * 20.0)
		box(ox - 16, oy, 32, 10, INK)
		box(ox - 13, oy + 2, 26, 6, PAPER)

func _mat() -> void:
	var half := 98 if changed else 75
	box(-half, -7, half * 2, 10, VERMILION if state else BRASS)
	if state:
		for x in range(-half + 12, half - 8, 28):
			box(x, -9, 10, 4, PINK)

func _stamp() -> void:
	# Giant wooden rubber stamp (prize / runaway target in Stage 40)
	box(-22, -12, 44, 12, INK)
	box(-18, -8, 36, 8, VERMILION)
	box(-14, -36, 28, 26, INK)
	box(-10, -32, 20, 20, TEAK)
	draw_circle(Vector2(0, -42), 14, INK)
	draw_circle(Vector2(0, -42), 10, TEAK_LIGHT)

func _prize_peon() -> void:
	draw_set_transform(Vector2(0, -absf(sin(amount * 10.0)) * 5.0), 0, Vector2(0.88, 0.88))
	clerk(0, 0, 2)
	draw_set_transform(Vector2.ZERO)

func _screen() -> void:
	# Frosted-glass & teak office partition bay (safe shelter from spotlight)
	box(-66, -158, 132, 158, INK)
	box(-60, -152, 120, 148, TEAK_DARK)
	box(-52, -142, 104, 86, Color(0.75, 0.90, 0.86, 0.82))
	box(-52, -52, 104, 42, TEAK)
	box(-44, -44, 88, 26, SAGE)

func _form_pad() -> void:
	# Real pink registry form lying flat for Stage 40's untimed jump-slam.
	box(-108, -10, 216, 12, INK)
	box(-104, -8, 208, 8, PINK)
	box(-96, -6, 192, 4, PAPER)

func _tape() -> void:
	for side in [-1, 1]:
		var px: int = side * 66
		box(px - 6, -96, 12, 96, INK)
		box(px - 3, -92, 6, 88, BRASS)
	var ty := roundi(-44 - amount * 165.0)
	box(-66, ty - 5, 132, 10, INK)
	box(-62, ty - 2, 124, 5, RED)

func _typewriter() -> void:
	box(-42, -38, 84, 38, INK)
	box(-38, -34, 76, 30, SLATE)
	var slide := roundi(sin(amount * 4.5) * 28.0)
	box(-34 + slide, -56, 68, 18, INK)
	box(-30 + slide, -52, 60, 12, STEEL)
	box(-16 + slide, -72, 32, 18, PAPER)
	for kx in range(-28, 29, 11):
		box(kx, -24, 7, 6, CREAM)

func _wire_box() -> void:
	# Painted fake floor patch + real dark junction box behind it.
	box(-40, -6, 80, 6, INK)
	box(-24, -44, 48, 44, INK)
	box(-20, -40, 40, 36, SLATE)
	box(-10, -28, 20, 10, RED)

func _sig_slip() -> void:
	box(-26, -34, 52, 34, INK)
	box(-22, -30, 44, 26, STEEL if state == 1 else PINK)
	box(-16, -24, 32, 5, PAPER)
	box(-16, -14, 22, 4, VERMILION if state == 0 else SLATE)

func _beam() -> void:
	var color := Color(0.28, 0.76, 0.58, 0.25) if state == 1 else Color(1.0, 0.88, 0.45, 0.36)
	draw_polygon(PackedVector2Array([Vector2(-18, -560), Vector2(18, -560), Vector2(74, 0), Vector2(-74, 0)]), [color])
	box(-60, -8, 120, 8, GREEN if state == 1 else GOLD)

func _sofa() -> void:
	box(-68, -42, 136, 42, INK)
	box(-62, -36, 124, 30, Color("#9b4844"))
	box(-62, -36, 124, 8, Color("#c7675f"))

func _tube() -> void:
	box(-58, -10, 116, 14, INK)
	box(-54, -7, 108, 8, PAPER if state == 0 else Color("#708084"))

func _token_mat() -> void:
	# Woven queue runner carpet with brass border trim, stitched diamonds & lit bounce chevrons.
	var hw := roundi(span * 0.5)
	var base := TEAL if state >= 0 else VERMILION
	var dark := Color("#165257") if state >= 0 else Color("#942422")
	var stripe := GOLD if state >= 0 else LEMON
	box(-hw, -14, span, 17, INK)
	box(-hw + 3, -11, span - 6, 11, base)
	box(-hw + 3, -4, span - 6, 4, dark)
	# Brass edge endcaps
	for side in [-1, 1]:
		var ex: int = side * (hw - 8)
		box(ex - 4, -14, 12, 17, INK)
		box(ex - 2, -11, 8, 11, BRASS)
	for x in range(-hw + 32, hw - 28, 64):
		var lift := roundi(flash * 8.0)
		box(x - 14, -7, 28, 4, stripe)
		box(x - 8, -14 - lift, 16, 4, stripe)
		box(x - 4, -19 - lift, 8, 4, PAPER)
		if flash > 0.1:
			draw_circle(Vector2(x, -16 - lift), 4, Color(1, 0.96, 0.72, flash * 0.8))

func _plate() -> void:
	# Brass floor pressure plate with bolted base & indicator rim.
	var down := 5 if state == 1 else 0
	box(-72, -6, 144, 8, INK)
	box(-66, -15 + down, 132, 13 - down, INK)
	box(-62, -12 + down, 124, 8, GREEN if state == 1 else GOLD)
	box(-52, -10 + down, 104, 3, PAPER if state == 1 else LEMON)
	for rx in [-58, 54]:
		box(rx, -10 + down, 4, 4, INK)

func _bulb_bar() -> void:
	# Overhead quota / switch bulb indicator. span = total bulbs, state = lit count, changed = unlocked.
	var count := maxi(1, span)
	var w := count * 42 + 16
	box(-w * 0.5, -22, w, 40, INK)
	box(-w * 0.5 + 4, -18, w - 8, 32, SLATE)
	for i in count:
		var bx := -w * 0.5 + 29 + i * 42
		var lit := i < state
		var col := (GREEN if changed else GOLD) if lit else Color("#24303e")
		draw_circle(Vector2(bx, -2), 13, INK)
		draw_circle(Vector2(bx, -2), 9, col)
		if lit:
			draw_circle(Vector2(bx - 2, -5), 3, PAPER)

func _brick() -> void:
	# Floating sign brick that drops into a bridge deck (state=0 floating, 1 dropped).
	var w := maxi(56, span)
	var fill := GOLD if state == 0 else (VERMILION if changed else TEAK_LIGHT)
	box(-w * 0.5, -24, w, 28, INK)
	box(-w * 0.5 + 4, -20, w - 8, 20, fill)
	box(-w * 0.5 + 4, -20, w - 8, 5, LEMON if state == 0 else CREAM)

func _switch_pad() -> void:
	# Floor/UPS/RESET/coloured stamp pad. variant picks colour, state=1 pressed/active.
	var cols := [VERMILION, Color("#3a82c4"), GREEN, GOLD]
	var col: Color = cols[posmod(variant, cols.size())]
	var dy := 5 if state == 1 else 0
	box(-52, -16 + dy, 104, 16 - dy, INK)
	box(-46, -12 + dy, 92, 9, col if state == 0 else col.lightened(0.28))
	box(-38, -10 + dy, 76, 3, PAPER)

func _file_item() -> void:
	# Golden/urgent office file pickup (state=1 urgent double weight).
	var col := VERMILION if state == 1 else FILE
	box(-22, -32, 44, 32, INK)
	box(-18, -28, 36, 24, col)
	box(-18, -28, 16, 6, LEMON if state == 0 else PINK)
	box(-12, -14, 24, 3, PAPER)

func _bin() -> void:
	# Red RETURN BIN for dropping excess files.
	box(-34, -44, 68, 44, INK)
	box(-28, -38, 56, 34, VERMILION)
	box(-38, -48, 76, 8, INK)
	box(-34, -45, 68, 4, PINK)

func _scale_bar() -> void:
	# Balance dial bar: span=target, state=current weight, changed=locked green.
	var slots := maxi(3, span + 1)
	var w := slots * 34 + 16
	box(-w * 0.5, -22, w, 40, INK)
	box(-w * 0.5 + 4, -18, w - 8, 32, SLATE)
	for i in slots:
		var lit := i < state
		var col := GREEN if (changed and i < span) else (RED if state > span else GOLD)
		box(-w * 0.5 + 14 + i * 34, -10, 26, 18, col if lit else Color("#24303e"))

func _db_meter() -> void:
	# Live sound meter bar: amount = 0..100, state=1 muted green.
	box(-96, -18, 192, 32, INK)
	box(-90, -12, 180, 20, Color("#24303e"))
	if state == 1:
		box(-90, -12, 180, 20, GREEN)
	else:
		var fill_w := roundi(clampf(amount, 0.0, 100.0) / 100.0 * 180.0)
		var col := GREEN if amount < 50.0 else (GOLD if amount < 80.0 else RED)
		if fill_w > 0:
			box(-90, -12, fill_w, 20, col)

func _poster() -> void:
	# Blank poster that reveals coloured ink swatch (variant) when amount > 0.
	var cols := [TEAL, VERMILION, GOLD]
	box(-36, -54, 72, 68, INK)
	box(-32, -50, 64, 60, PAPER)
	if amount > 0.1:
		var col: Color = cols[posmod(variant, 3)]
		box(-22, -38, 44, 36, col)
		box(-14, -30, 28, 20, LEMON if variant == 2 else PAPER)
	else:
		box(-20, -24, 40, 4, Color("#d8d2c0"))

func _bell_btn() -> void:
	# Overhead bumpable coloured brass bell button (variant: 0=teal, 1=red, 2=gold).
	var cols := [TEAL, VERMILION, GOLD]
	var col: Color = cols[posmod(variant, 3)]
	var lift := roundi(flash * 10.0)
	box(-32, -34 - lift, 64, 34, INK)
	box(-28, -30 - lift, 56, 26, col)
	draw_circle(Vector2(0, -17 - lift), 10, INK)
	draw_circle(Vector2(0, -17 - lift), 7, PAPER if state == 1 else LEMON)

func _folder() -> void:
	# Framed wall clue folder (variant: 0=red, 1=blue, 2=green).
	var cols := [VERMILION, Color("#3a82c4"), GREEN]
	var col: Color = cols[posmod(variant, 3)]
	box(-32, -44, 64, 64, INK)
	box(-26, -38, 52, 52, PAPER)
	box(-20, -30, 40, 36, col)
	box(-16, -24, 32, 6, LEMON)

func _eye_sign() -> void:
	# Schrödinger door eye plaque (state=0 open/locked red, state=1 closed/safe green).
	box(-46, -26, 92, 50, INK)
	box(-40, -20, 80, 38, GREEN if state == 1 else VERMILION)
	if state == 1:
		# Closed eyes line
		box(-24, -2, 48, 5, INK)
	else:
		draw_circle(Vector2(0, -1), 15, PAPER)
		draw_circle(Vector2(0, -1), 8, INK)
		draw_circle(Vector2(-2, -4), 3, PAPER)

func _shredder_pit() -> void:
	# Recessed industrial paper-shredder pit spanning span px wide at floor y=0.
	var w := maxi(80, span)
	box(0, 0, w, 120, Color("#121720"))
	box(0, 0, 8, 120, SLATE)
	box(w - 8, 0, 8, 120, SLATE)
	# Hazard stripe rim walls
	for y in range(0, 108, 18):
		box(2, y, 6, 9, GOLD if (y / 18) % 2 == 0 else INK)
		box(w - 8, y, 6, 9, GOLD if (y / 18) % 2 == 0 else INK)
	# Spinning interlocking steel teeth + flying white paper confetti
	var phase := fmod(amount * 5.0, 1.0)
	for tx in range(18, w - 14, 24):
		var oy := roundi(sin((amount * 16.0) + tx * 0.15) * 3.0)
		draw_circle(Vector2(tx, 20 + oy), 12, INK)
		draw_circle(Vector2(tx, 20 + oy), 9, STEEL)
		draw_circle(Vector2(tx, 20 + oy), 4, INK)
		box(tx - 11, 18 + oy, 22, 4, CREAM)
		box(tx - 2, 9 + oy, 4, 22, CREAM)
		draw_circle(Vector2(tx, 20 + oy), 3, RED)
	for i in 4:
		var sx := 16.0 + fmod(float(i * 41) + amount * 28.0, float(max(24, w - 32)))
		var sy := 6.0 + absf(sin(amount * 6.0 + i)) * 28.0
		box(sx, sy, 8, 5, Color(1, 0.98, 0.9, 0.72 - phase * 0.12))

func _trap_tile() -> void:
	# Collapsing terrazzo floor slab. state: 0=solid (hairline crack), 1=rattling, 2=fallen (shows pit below).
	var w := maxi(80, span)
	if state == 2:
		return
	var jx := roundi(sin(amount * 68.0) * 3.0) if state == 1 else 0
	var jy := roundi(amount * 4.0) if state == 1 else 0
	box(jx, jy, w, 32, INK)
	box(jx + 2, jy, w - 4, 6, CREAM if state == 0 else LEMON)
	box(jx + 2, jy + 6, w - 4, 6, BRASS if state == 0 else RED)
	box(jx + 2, jy + 12, w - 4, 16, SLATE)
	# Subtle hairline crack telegraph (brightens when rattling!)
	var cr := Color("#ff685c") if state == 1 else Color("#24303e")
	var cx := roundi(w * 0.5) + jx
	draw_line(Vector2(cx - 10, jy + 1), Vector2(cx - 2, jy + 12), cr, 2)
	draw_line(Vector2(cx - 2, jy + 12), Vector2(cx + 8, jy + 18), cr, 2)
	draw_line(Vector2(cx + 8, jy + 18), Vector2(cx + 4, jy + 29), cr, 2)

func _staple_trap() -> void:
	# Proactive floor stapler jaws. state: 0=flush, 1=gleam telegraph, 2=snapped spikes!
	var w := maxi(60, span)
	var hw := roundi(w * 0.5)
	box(-hw, -6, w, 10, INK)
	box(-hw + 3, -4, w - 6, 6, STEEL if state == 0 else (GOLD if state == 1 else RED))
	if state == 1:
		# Sharp warning shimmer line right before snapping up
		box(-hw + 8, -14, w - 16, 4, LEMON)
		for sx in range(-hw + 14, hw - 10, 20):
			draw_polygon(PackedVector2Array([Vector2(sx - 5, -6), Vector2(sx + 5, -6), Vector2(sx, -16)]), [GOLD])
	elif state == 2:
		# Full protruding brass/steel staple spikes (42 px lethal height)
		var h := roundi(42.0 * clampf(amount, 0.2, 1.0))
		for sx in range(-hw + 12, hw - 8, 18):
			draw_polygon(PackedVector2Array([Vector2(sx - 7, -4), Vector2(sx + 7, -4), Vector2(sx, -h - 4)]), [INK])
			draw_polygon(PackedVector2Array([Vector2(sx - 4, -5), Vector2(sx + 4, -5), Vector2(sx, -h + 1)]), [PAPER])
			box(sx - 2, -h + 6, 4, maxi(2, h - 14), STEEL)

func _fan_drop() -> void:
	# Ceiling-anchored spinning steel fan that drops screws (state=1) then plunges down (amount 0..1).
	var drop_y := roundi(amount * 356.0)
	# Fixed ceiling canopy plate (never floats!)
	box(-24, -584, 48, 16, INK)
	box(-20, -580, 40, 8, SLATE)
	# Telescoping rod + warning snap wire
	box(-4, -568, 8, 126 + drop_y, INK)
	box(-2, -568, 4, 126 + drop_y, STEEL if state != 1 else GOLD)
	# Spinning motor housing & blades
	var fy := -442 + drop_y
	var wob := roundi(sin(amount * 60.0 + flash * 30.0) * (5.0 if state == 1 else 0.0))
	var bw := roundi(36 + 52 * absf(sin(flash * 14.0)))
	box(-bw + wob, fy - 4, bw * 2, 10, INK)
	box(-bw + 4 + wob, fy - 2, maxi(4, bw * 2 - 8), 5, CREAM if state != 2 else VERMILION)
	# Warning screw dropping during telegraph
	if state == 1:
		var sy := fy + 16 + roundi(fmod(flash * 120.0, 90.0))
		box(-4, sy, 8, 8, INK)
		box(-2, sy + 2, 4, 4, GOLD)
	box(-22 + wob, fy - 14, 44, 24, INK)
	box(-18 + wob, fy - 10, 36, 16, TEAL if state == 0 else (GOLD if state == 1 else VERMILION))
	draw_circle(Vector2(wob, fy + 2), 6, BRASS)

func _fake_ticket() -> void:
	# Bait golden ticket mimic (tilted wrong, mischievous eyes, zero sparkle!).
	draw_set_transform(Vector2(0, sin(amount * 5.0) * 4.0), 0.14, Vector2.ONE)
	box(-26, -18, 52, 34, INK)
	box(-22, -14, 44, 26, GOLD)
	box(-22, -14, 44, 6, LEMON)
	# Subtle suspicious pixel eyes & flat grin
	box(-11, -5, 5, 5, INK)
	box(6, -5, 5, 5, INK)
	box(-7, 4, 14, 3, VERMILION)
	draw_set_transform(Vector2.ZERO)

func _cabinet_drop() -> void:
	# Heavy olive filing cabinet that slams down on bait-ticket greed (amount 0..1).
	var cy := -390 + roundi(amount * 390.0)
	if amount < 0.98:
		# Floor warning shadow grows as it falls!
		var sw := 28.0 + amount * 20.0
		draw_rect(Rect2(-sw, -6, sw * 2.0, 8), Color(0.11, 0.14, 0.20, 0.25 + amount * 0.4))
	box(-38, cy - 128, 76, 128, INK)
	box(-34, cy - 124, 68, 120, Color("#56706c"))
	for i in 3:
		var dy := cy - 118 + i * 38
		box(-28, dy, 56, 32, SAGE)
		box(-26, dy + 2, 52, 4, MINT)
		box(-10, dy + 16, 20, 5, BRASS)
		box(-8, dy + 7, 16, 6, PAPER)

func _sarcasm_brick() -> void:
	# Classic troll '?' block; flips red '!' (state=1) after being bumped.
	var lift := roundi(flash * 12.0)
	box(-28, -56 - lift, 56, 56, INK)
	var face := GOLD if state == 0 else VERMILION
	box(-24, -52 - lift, 48, 48, face)
	box(-24, -52 - lift, 48, 6, LEMON if state == 0 else PINK)
	for rx in [-19, 15]:
		for ry in [-47, -13]:
			box(rx, ry - lift, 4, 4, INK)
	# Crisp pixel '?' vs '!'
	if state == 0:
		box(-8, -42 - lift, 16, 6, INK)
		box(2, -36 - lift, 6, 10, INK)
		box(-3, -28 - lift, 8, 6, INK)
		box(-3, -18 - lift, 6, 6, INK)
	else:
		box(-3, -42 - lift, 6, 18, PAPER)
		box(-3, -18 - lift, 6, 6, PAPER)

func _door_wheels() -> void:
	# Little brass casters bolted under runaway exit counter!
	for wx in [-82, 82]:
		draw_circle(Vector2(wx, -8), 11, INK)
		draw_circle(Vector2(wx, -8), 7, BRASS)
		draw_circle(Vector2(wx, -8), 3, INK)

func _file_topple() -> void:
	# Dusty 2014 string-tied file stack that leans & topples left toward the player (amount 0..1).
	var angle := -amount * 1.48 # rotates 0 -> ~85 deg left onto the floor!
	draw_rect(Rect2(-28, -5, 56, 6), Color(0.11, 0.14, 0.20, 0.28))
	draw_set_transform(Vector2(-12, 0), angle, Vector2.ONE)
	var wob := roundi(sin(flash * 48.0) * (3.0 if state == 1 else 0.0))
	for i in 5:
		var y := -24 * (i + 1)
		var col := Color("#b86b3a") if i == 2 else (FILE if i % 2 == 0 else Color("#c99d66"))
		box(-24 + wob + (i % 2) * 3, y, 48, 22, INK)
		box(-20 + wob + (i % 2) * 3, y + 3, 40, 16, col)
		box(-4 + wob + (i % 2) * 3, y + 3, 6, 16, CREAM)
		box(-14 + wob + (i % 2) * 3, y + 9, 10, 4, VERMILION if state == 1 else PAPER)
	# Tag fluttering off top stack
	box(20 + wob, -118, 12, 16, RED if state == 1 else GOLD)
	draw_set_transform(Vector2.ZERO)

func _decoy_cp() -> void:
	# Fake shiny green 'SAVED!' desk bell pedestal; flashes alarm red on trigger (state=1).
	draw_rect(Rect2(-28, -5, 56, 6), Color(0.11, 0.14, 0.20, 0.28))
	box(-24, -14, 48, 14, INK)
	box(-20, -10, 40, 8, TEAK_DARK)
	box(-8, -54, 16, 42, INK)
	box(-5, -50, 10, 36, BRASS)
	var col := RED if state == 1 else GREEN
	var ring := roundi(sin(amount * 36.0) * 3.0) if state == 1 else 0
	draw_circle(Vector2(ring, -64), 22, INK)
	draw_circle(Vector2(ring, -64), 17, col)
	draw_circle(Vector2(ring - 5, -69), 5, PAPER)
	# Little flag pole behind bell
	box(-3, -104, 6, 28, INK)
	box(3, -104, 30, 18, INK)
	box(5, -101, 26, 12, col)

func _type_zap() -> void:
	# Retro office typewriter with violently snapping carriage (amount: -1..1).
	draw_rect(Rect2(-50, -5, 100, 6), Color(0.11, 0.14, 0.20, 0.28))
	box(-44, -36, 88, 36, INK)
	box(-40, -32, 80, 28, Color("#3a595c") if state != 1 else VERMILION)
	for kx in range(-32, 33, 12):
		box(kx, -18, 8, 6, LEMON if state == 1 else CREAM)
	# Carriage shoots left along amount!
	var cx := roundi(amount * -88.0)
	box(cx - 38, -54, 76, 18, INK)
	box(cx - 34, -50, 68, 10, STEEL)
	box(cx - 18, -76, 36, 22, PAPER)
	box(cx - 12, -70, 24, 3, INK)
	box(cx - 12, -62, 18, 3, INK)
	if state == 1:
		box(cx + 38, -50, 14, 6, GOLD)
		box(cx + 42, -58, 10, 4, LEMON)

func _poison_chai() -> void:
	# Steaming cutting-chai glass that tips (state=1) and spills a glossy hot puddle!
	if state == 1:
		var w := maxi(80, span)
		var hw := roundi(w * 0.5)
		box(-hw, -6, w, 10, INK)
		box(-hw + 4, -4, w - 8, 6, Color("#8f4a20"))
		box(-hw + 14, -4, w - 28, 3, GOLD)
		for i in 3:
			var sy := -10.0 - fmod(amount * 55.0 + i * 16.0, 32.0)
			var sx := float((i - 1) * 28) + sin(amount * 10.0 + i) * 6.0
			draw_circle(Vector2(sx, sy), 5, Color(1, 0.96, 0.88, 0.55))
	# Cup upright (state=0) vs tipped on side (state=1)
	draw_set_transform(Vector2(-10 if state == 1 else 0, -4 if state == 1 else 0), 1.45 if state == 1 else 0.0, Vector2.ONE)
	box(-14, -36, 28, 36, INK)
	box(-10, -32, 20, 28, CREAM)
	box(-10, -24, 20, 18, Color("#c6712e"))
	box(-12, -38, 24, 5, BRASS)
	draw_set_transform(Vector2.ZERO)
	if state == 0:
		for i in 2:
			var sy := -44.0 - fmod(amount * 50.0 + i * 18.0, 36.0)
			draw_circle(Vector2(sin(amount * 8 + i) * 6.0, sy), 5, Color(1, 0.98, 0.92, 0.65))
