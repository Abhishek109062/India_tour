extends "res://scripts/main.gd"
## Chapter 4 (Lunch Break) — Stages 31–40.
## Ten unique unlock-the-gate brain teasers using only Left, Right, and Jump
## (plus an optional Pause -> SFX OFF shortcut on Stage 36).
const Decor = preload("res://scripts/office_art.gd")
const Prop = preload("res://scripts/office_trap.gd")
const OFFICE_SKY_PATH := "res://assets/environments/office/office_sky.png"
const WIDTHS := [2200, 2340, 2460, 2540, 2620, 2700, 2780, 2860, 2960, 2640]
const TINTS := [
	"#eef6f0", "#e2f0ee", "#f3f1e5", "#d8eae8", "#ece7d8",
	"#d6e4e8", "#f4ecd9", "#dce8eb", "#cad6d6", "#e6efe9",
]
const ANNEXES := [
	[1660, "COUNTER 2", ["token_down"]],
	[1780, "DUPLEX", ["duplex"]],
	[1860, "COUNTER 4B", ["bridge_2"]],
	[1980, "IT DESK", ["relay"]],
	[2060, "ARCHIVE", ["scale_2"]],
	[2120, "QUIET ZONE", ["quiet_2"]],
	[2220, "CANTEEN", ["steam_rev"]],
	[2340, "ELEVATOR B", ["moon_lift"]],
	[2460, "CABIN", ["shy_door"]],
	[1800, "REGISTRY", ["clock_40", "duplex_40", "shy_40"]],
]

var aisle: int
var goal := Vector2.ZERO
var gate: Node2D
var gate_text: Label
var age := 0.0
var returning := false
var pose_required := false
var carrying: Node2D
var objects := {}
var planks := {}
var rules := {}
var rematch := {}
var timers := {}
var flags := {}
var fall_key := ""
var direction := 1
var in_court := false
var court_done := false
var court_start: int
## The lobby in front of the first piece starts here. See guests.gd.
var court_door: int
var court_exit: int
var centres := {}

# Shared puzzle state (per-stage lifetime, reset cleanly on _reset_room / reload)
var token_val := 0
var token_target := 3
var token_unlocked := false
var token2_val := 4
var token2_unlocked := false

var copy_active := false
var copy_history: Array[Array] = []
var copy_sprite: Sprite2D
var copy_tag: Label
var gate_32_open := false
var duplex_active := false
var duplex_open := false

var bricks_dropped := 0
var bricks2_dropped := 0
var bridge_segs: Array[StaticBody2D] = []
var bridge2_segs: Array[StaticBody2D] = []
var brick_nodes: Array[Prop] = []
var brick2_nodes: Array[Prop] = []

var ups_on := false
var relay_timer := -1.0
var relay_open := false

var carry_weight := 0
var files_data: Array[Dictionary] = []
var files2_data: Array[Dictionary] = []
var scale_open := false
var scale2_open := false
var bin_cooldown := 0.0

var noise_db := 0.0
var quiet_open := false
var quiet2_open := false

var steam_revealed := false
var bell_step := 0
var bell_open := false
var steam2_revealed := false
var bell2_step := 0
var bell2_open := false

var clock_time := -1.0
var clock_open := false
var clock_mins := 0 # 0=2:00 PM, -1=1:59 PM (open), 1=2:01 PM
var clock40_time := -1.0
var clock40_open := false
var elev_done := false

var folder_step := 0
var folder_open := false
var last_pad := -1
var shy_open_amt := 0.0
var shy_latched := false

var fugitive: Prop
var prize: Node2D
var recovered := false
var trap_state := {}
var slide_done := false
var exit_fled := false
var exit_home_x := 0.0
var door_wheels: Prop
var open_traps: Array[Dictionary] = []
var court_traps: Array[Dictionary] = []

func _ready() -> void:
	var index := street_number - 31
	aisle = WIDTHS[index]
	sky_sprite = GameFX.add_sky_backdrop(self, Color.WHITE, 4)
	if ResourceLoader.exists(OFFICE_SKY_PATH):
		sky_sprite.texture = load(OFFICE_SKY_PATH)
	sky_sprite.modulate = Color(TINTS[index])
	_office_prop("backdrop", 0, 0, aisle, street_number).z_index = 0
	_decor(Decor.Part.HALL, -65, 8, index, aisle + 480)
	_decor(Decor.Part.CLOCK, 180, 140)
	player.position = Vector2(620 if street_number == 34 else 210, 584)
	player.floor_sound = "walk"
	var ticket := _layout()
	_build_court()
	_build_extras()
	player.level_width = aisle
	player.exit_x = aisle + 1000
	player.fall_y = 694
	player.z_index = 6
	player.replay_on_jump = false
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	player.jumped.connect(_on_player_jumped)
	add_child(player)
	carrying = _decor(Decor.Part.STAMP_MARK, 0, 0)
	carrying.scale = Vector2.ONE * 0.62
	carrying.z_index = 7
	carrying.visible = false
	camera.position = Vector2(player.position.x, 360)
	add_child(camera)
	_start_street(street_number, ticket)
	_reset_room()

func _decor(kind: int, x: int, y: int, style := 0, length := 0) -> Node2D:
	var obj := Decor.new(kind, length, style)
	obj.position = Vector2(x, y)
	add_child(obj)
	return obj

func _office_prop(kind: String, x: int, y: int, width := 0, style := 0, id := "") -> Prop:
	var obj := Prop.new(kind, width, style)
	obj.position = Vector2(x, y)
	obj.z_index = 3
	add_child(obj)
	objects[id if id != "" else kind] = obj
	return obj

func _sign(host: Node, title: String, x: int, y: int, width := 188) -> Label:
	return GameFX.make_pill_label(host, title, x - width * 0.5, y - 16, width, 32, 16, Decor.LEMON, Decor.TEAL)

func _exit(x: int, y: int, title := "NEXT") -> void:
	goal = Vector2(x, y)
	gate = _decor(Decor.Part.COUNTER, x, y, street_number)
	gate_text = _sign(gate, title, 0, -220)

func _deck(left: int, right: int, height: int, style := "floor", id := "") -> StaticBody2D:
	var platform := StaticBody2D.new()
	platform.position = Vector2(left, height)
	if style == "wood":
		platform.add_to_group("timber")
	var w := right - left
	var hit := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w, 26)
	hit.shape = rect
	hit.position = rect.size * 0.5
	hit.one_way_collision = true
	platform.add_child(hit)
	var art := Decor.new(Decor.Part.DESK, w, street_number % 4 + (10 if style in ["ledge", "wood"] else 0))
	art.z_index = 2
	platform.add_child(art)
	add_child(platform)
	if id != "":
		planks[id] = platform
		platform.set_meta("home", platform.position)
	return platform

func _enable(id: String, enabled: bool) -> void:
	var deck: StaticBody2D = planks[id]
	deck.visible = enabled
	deck.collision_layer = 1 if enabled else 0

func _set_body_enabled(body: StaticBody2D, enabled: bool) -> void:
	body.visible = enabled
	body.collision_layer = 1 if enabled else 0

func _rule(key: String, x: int, y: int, quip: String, jump := false) -> void:
	rules[key] = [Vector2(x, y), quip, jump]

func _miss_trap(key: String, cause := "auto") -> void:
	if not rules.has(key):
		_start_death("Lunch break!", cause)
		return
	var rule: Array = rules[key]
	_miss(key, rule[0], rule[1], cause, rule[2])

func _pop_badge(pos: Vector2, txt: String, col: Color) -> void:
	var lbl := Label.new()
	lbl.text = txt
	lbl.position = pos - Vector2(56, 14)
	lbl.size = Vector2(112, 28)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.z_index = 8
	lbl.add_theme_font_size_override("font_size", 22)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Decor.INK)
	lbl.add_theme_constant_override("outline_size", 6)
	add_child(lbl)
	var tw := lbl.create_tween()
	tw.set_parallel(true)
	tw.tween_property(lbl, "position:y", lbl.position.y - 38.0, 0.62)
	tw.tween_property(lbl, "modulate:a", 0.0, 0.62)
	tw.chain().tween_callback(lbl.queue_free)

func _trap_list(annex: bool) -> Array[Dictionary]:
	return court_traps if annex else open_traps

func _deck_split(x0: int, x1: int, floor_y: int, cuts: Array) -> void:
	var sorted := cuts.duplicate()
	sorted.sort()
	var cursor := x0
	for cx in sorted:
		var cut_l := int(cx)
		if cut_l > cursor:
			_deck(cursor, cut_l, floor_y)
		cursor = cut_l + 100
	if x1 > cursor:
		_deck(cursor, x1, floor_y)

func _add_tile(annex: bool, id: String, x0: int, floor_y := 584) -> void:
	var body_id := id + "_body"
	_deck(x0, x0 + 100, floor_y, "floor", body_id)
	_office_prop("trap_tile", x0, floor_y, 100, 0, id).z_index = 2
	_office_prop("shredder_pit", x0, floor_y, 100, 0, id + "_pit").z_index = 1
	_rule(id, x0 - 26, floor_y, "Floor retired!", true)
	_trap_list(annex).append({"kind": "tile", "id": id, "body": body_id, "x0": float(x0), "x1": float(x0 + 100), "y": float(floor_y)})

func _add_staple(annex: bool, id: String, x: float, floor_y := 584.0) -> void:
	_office_prop("staple_trap", roundi(x), roundi(floor_y), 68, 0, id)
	_rule(id, roundi(x - 68), roundi(floor_y), "Ouch, stapled!", true)
	_trap_list(annex).append({"kind": "staple", "id": id, "x": x, "y": floor_y})

func _add_fan(annex: bool, id: String, x: float, floor_y := 584.0) -> void:
	_office_prop("fan_drop", roundi(x), roundi(floor_y), 0, 0, id).z_index = 5
	_rule(id, roundi(x - 75), roundi(floor_y), "Screw loose!")
	_trap_list(annex).append({"kind": "fan", "id": id, "x": x, "y": floor_y})

func _add_press(annex: bool, id: String, x: float, floor_y := 584.0, slams := 2, trig := 126.0, brick_id := "") -> void:
	_office_prop("press", roundi(x), roundi(floor_y), 0, 0, id).z_index = 5
	var quip := "Read carefully!" if brick_id != "" else "Form denied!"
	_rule(id, roundi(x - 68), roundi(floor_y), quip)
	_trap_list(annex).append({"kind": "press", "id": id, "x": x, "home_x": x, "y": floor_y, "slams": slams, "trig": trig, "brick": brick_id})

func _add_chair(annex: bool, id: String, x: float, trig_x: float, end_x: float, variant := 0, floor_y := 584.0) -> void:
	_office_prop("chair", roundi(x), roundi(floor_y), 0, variant, id).z_index = 5
	_rule(id, roundi(trig_x + 40), roundi(floor_y), "Chair said nope!", true)
	_trap_list(annex).append({"kind": "chair", "id": id, "home_x": x, "trig": trig_x, "end_x": end_x, "y": floor_y})

func _add_fake_tkt(annex: bool, id: String, x: float, floor_y := 584.0) -> void:
	_office_prop("fake_ticket", roundi(x), roundi(floor_y - 116), 0, 0, id).z_index = 4
	_office_prop("cabinet_drop", roundi(x), roundi(floor_y), 0, 0, id + "_cab").z_index = 5
	objects[id + "_cab"].hide()
	_rule(id, roundi(x - 40), roundi(floor_y), "Fake voucher!")
	_trap_list(annex).append({"kind": "fake_tkt", "id": id, "cab": id + "_cab", "x": x, "y": floor_y})

func _add_topple(annex: bool, id: String, x: float, floor_y := 584.0) -> void:
	_office_prop("file_topple", roundi(x), roundi(floor_y), 0, 0, id).z_index = 4
	_rule(id, roundi(x - 135), roundi(floor_y), "2014 archive!", true)
	_trap_list(annex).append({"kind": "topple", "id": id, "x": x, "y": floor_y})

func _add_decoy_cp(annex: bool, id: String, x: float, floor_y := 584.0) -> void:
	_office_prop("decoy_cp", roundi(x), roundi(floor_y), 0, 0, id).z_index = 3
	_sign(self, "SAVED!", roundi(x), roundi(floor_y - 122), 92)
	_office_prop("press", roundi(x), roundi(floor_y), 0, 0, id + "_press").z_index = 5
	_rule(id, roundi(x - 56), roundi(floor_y), "Auto-save failed!")
	_trap_list(annex).append({"kind": "decoy_cp", "id": id, "press": id + "_press", "x": x, "y": floor_y})

func _add_type_zap(annex: bool, id: String, x: float, floor_y := 584.0) -> void:
	_office_prop("type_zap", roundi(x), roundi(floor_y), 0, 0, id).z_index = 4
	_rule(id, roundi(x - 110), roundi(floor_y), "Typo! Retry!", true)
	_trap_list(annex).append({"kind": "type_zap", "id": id, "x": x, "y": floor_y})

func _add_chai_spill(annex: bool, id: String, x: float, floor_y := 584.0) -> void:
	_office_prop("poison_chai", roundi(x), roundi(floor_y), 140, 0, id).z_index = 3
	_rule(id, roundi(x - 65), roundi(floor_y), "Too hot, boss!")
	_trap_list(annex).append({"kind": "chai", "id": id, "x": x, "y": floor_y})

func _add_sarcasm_brick(annex: bool, id: String, x: float, floor_y := 584.0) -> void:
	_office_prop("sarcasm_brick", roundi(x), roundi(floor_y - 92), 56, 0, id).z_index = 4
	_add_press(annex, id + "_press", x, floor_y, 1, 0.0, id)

func _build_sign_bridge(bx_start: int, count: int, pit_left: int, letters: Array, nodes_out: Array[Prop], segs_out: Array[StaticBody2D], seg_w := 88) -> void:
	for i in count:
		var brick := _office_prop("brick", bx_start + i * 68, 492, 60, 0, "brk_%d_%d" % [pit_left, i])
		_sign(brick, letters[i], 0, -12, 46)
		nodes_out.append(brick)
		var seg := _deck(pit_left + i * seg_w, pit_left + (i + 1) * seg_w + 2, 584, "wood")
		_set_body_enabled(seg, false)
		segs_out.append(seg)

func _layout() -> Vector2:
	match street_number:
		31:
			# 3 traps: tile1, staple, shred_gap (sliding edge)
			_deck_split(0, 1730, 584, [400])
			_add_tile(false, "s31_tile1", 400)
			_deck(1730, 1830, 584, "floor", "s31_slide_deck")
			_office_prop("shredder_pit", 1800, 584, 135, 0, "s31_shred").z_index = 1
			_deck(1935, aisle, 584)
			_add_staple(false, "s31_staple", 790)
			_office_prop("token_mat", 1140, 584, 500, 0, "q_mat").state = 1
			objects.token_sign = _sign(self, "TOKEN: 0", 1140, 360, 170)
			objects.token_sign.get_parent().z_index = 6
			objects.token_bulbs = _office_prop("bulb_bar", 1560, 315, 3, 0, "token_bulbs")
			_decor(Decor.Part.COUNTER, 1560, 584)
			objects.token_serve = _sign(self, "SERVING: 3", 1560, 362, 165)
			_office_prop("shutter", 1560, 584, 0, 0, "token_gate")
			_decor(Decor.Part.PLANT, 300, 584)
			_decor(Decor.Part.CABINET, 120, 584)
			_exit(2080, 584, "COUNTER 2")
			_rule("token_gate", 1480, 584, "Missed token!")
			_rule("shred_gap", 1810, 584, "Shredded!", true)
			fall_key = "shred_gap"
			return Vector2(1740, 420)
		32:
			# 4 traps: staple, sarcasm brick+press, tile1, chair (+ fleeing wheelie exit gag)
			_deck_split(0, aisle, 584, [1230])
			_add_tile(false, "s32_tile1", 1230)
			_add_staple(false, "s32_staple", 400)
			_office_prop("xerox", 600, 584, 0, 0, "copier")
			_sign(self, "XEROX", 600, 425, 130)
			_add_sarcasm_brick(false, "s32_brick", 800)
			_office_prop("plate", 1000, 584, 0, 0, "plate_a")
			_sign(self, "A", 1000, 466, 48)
			_office_prop("plate", 1520, 584, 0, 0, "plate_b")
			_sign(self, "B", 1520, 466, 48)
			_add_chair(false, "s32_chair", 1760, 1550, 1590, 1)
			objects.copy_bulbs = _office_prop("bulb_bar", 1940, 315, 2, 0, "copy_bulbs")
			_decor(Decor.Part.COUNTER, 1940, 584)
			objects.copy_sign = _sign(self, "A + B", 1940, 362, 140)
			_office_prop("shutter", 1940, 584, 0, 0, "copy_gate")
			_decor(Decor.Part.PLANT, 300, 584)
			_decor(Decor.Part.CABINET, 120, 584)
			_exit(2200, 584, "DUPLEX")
			_rule("copy_gate", 1860, 584, "Need a hand!")
			fall_key = "s32_tile1"
			return Vector2(1280, 412)
		33:
			# 5 traps: staple, fan, fake_tkt (+ tile2, chair in annex)
			_deck(0, 920, 584)
			_office_prop("shredder_pit", 920, 584, 440, 0, "s33_pit").z_index = 1
			_deck(1360, aisle, 584)
			_add_staple(false, "s33_staple", 380)
			_build_sign_bridge(560, 5, 920, ["L", "U", "N", "C", "H"], brick_nodes, bridge_segs, 88)
			objects.brk_sign = _sign(self, "LUNCH: 0 / 5", 700, 365, 175)
			_add_fan(false, "s33_fan", 1540)
			_add_fake_tkt(false, "s33_fake_tkt", 1780)
			_decor(Decor.Part.PLANT, 290, 584)
			_exit(2240, 584, "COUNTER 4B")
			_rule("bridge_gap", 880, 584, "Broken tile!", true)
			fall_key = "bridge_gap"
			return Vector2(1140, 425)
		34:
			# 6 traps: staple_l, tile1, topple, fan (+ press, chair in annex)
			_deck_split(0, aisle, 584, [820])
			_add_tile(false, "s34_tile1", 820)
			_office_prop("switch_pad", 140, 584, 0, 2, "ups_pad")
			_sign(self, "UPS", 140, 496, 88)
			_office_prop("switch_pad", 300, 584, 0, 0, "reset_pad")
			_sign(self, "RESET", 300, 496, 92)
			_add_staple(false, "s34_staple_l", 460)
			objects.power_line = ColorRect.new()
			objects.power_line.position = Vector2(140, 580)
			objects.power_line.size = Vector2(1600, 6)
			objects.power_line.color = Color("#5a6670")
			objects.power_line.z_index = 2
			add_child(objects.power_line)
			objects.wall_cover = ColorRect.new()
			objects.wall_cover.position = Vector2(0, 200)
			objects.wall_cover.size = Vector2(360, 390)
			objects.wall_cover.color = Color("#4c746c")
			objects.wall_cover.z_index = 4
			add_child(objects.wall_cover)
			_sign(objects.wall_cover, "← ?", 285, 220, 90)
			_add_topple(false, "s34_topple", 1160)
			_add_fan(false, "s34_fan", 1440)
			_decor(Decor.Part.COUNTER, 1760, 584)
			objects.srv_sign = _sign(self, "NO POWER ✕", 1760, 362, 165)
			_office_prop("shutter", 1760, 584, 0, 0, "srv_gate")
			_exit(2320, 584, "IT DESK")
			_rule("srv_gate", 1660, 584, "Server down!")
			fall_key = "s34_tile1"
			return Vector2(220, 425)
		35:
			# 7 traps: tile1, staple, decoy_cp, fan (+ topple, press, chair in annex)
			_deck_split(0, aisle, 584, [380])
			_add_tile(false, "s35_tile1", 380)
			for i in 3:
				var fx := 620 + i * 240
				var node := _office_prop("file_item", fx, 584, 0, 0, "f_%d" % i)
				files_data.append({"x": float(fx), "node": node, "taken": false, "w": 1})
			_office_prop("bin", 1390, 584, 0, 0, "ret_bin")
			_sign(self, "DROP −1", 1390, 495, 110)
			_add_decoy_cp(false, "s35_decoy_cp", 1540)
			objects.wt_sign = _sign(self, "WEIGHT: 0 / 2", 1645, 362, 180)
			objects.wt_bar = _office_prop("scale_bar", 1645, 315, 2, 0, "wt_bar")
			_decor(Decor.Part.COUNTER, 1900, 584)
			_office_prop("shutter", 1900, 584, 0, 0, "wt_gate")
			_add_staple(false, "s35_staple", 2030)
			_add_fan(false, "s35_fan", 2190)
			_exit(2400, 584, "ARCHIVE")
			_rule("wt_gate", 1810, 584, "Too heavy!")
			fall_key = "s35_tile1"
			return Vector2(1100, 468)
		36:
			# 8 traps: staple, tile1, type_zap, fake_tkt (+ fan, tile2, press, chair in annex)
			_deck_split(0, aisle, 584, [660])
			_add_tile(false, "s36_tile1", 660)
			_add_staple(false, "s36_staple", 400)
			_add_type_zap(false, "s36_type", 1000)
			_add_fake_tkt(false, "s36_fake_tkt", 1260)
			objects.db_bar = _office_prop("db_meter", 1480, 320, 0, 0, "db_bar")
			objects.db_sign = _sign(self, "NOISE: 0 dB", 1480, 368, 185)
			_decor(Decor.Part.CLERK, 1660, 584, 4)
			_decor(Decor.Part.COUNTER, 1940, 584)
			objects.q_sign = _sign(self, "SHHH!", 1940, 362, 130)
			_office_prop("shutter", 1940, 584, 0, 0, "q_gate")
			_exit(2480, 584, "QUIET ZONE")
			_rule("q_gate", 1840, 584, "Shhh! Too loud!")
			fall_key = "s36_tile1"
			return Vector2(1140, 430)
		37:
			# 9 traps: staple, chai, tile1, fan, fake_tkt (+ type, press, tile2, chair in annex)
			_deck_split(0, aisle, 584, [1220])
			_add_tile(false, "s37_tile1", 1220)
			_add_staple(false, "s37_staple", 390)
			_add_chai_spill(false, "s37_chai", 500)
			_office_prop("kettle", 660, 584, 0, 0, "s_kettle")
			_sign(self, "STEAM", 660, 495, 100)
			for i in 3:
				_office_prop("poster", 840 + i * 140, 465, 0, i, "pst_%d" % i)
			var order := [1, 2, 0]
			for i in 3:
				_office_prop("bell_btn", 1440 + i * 200, 492, 0, order[i], "bell_%d" % i)
			_add_fan(false, "s37_fan", 1960)
			_add_fake_tkt(false, "s37_fake_tkt", 2080)
			objects.chai_bulbs = _office_prop("bulb_bar", 2240, 315, 3, 0, "chai_bulbs")
			_decor(Decor.Part.COUNTER, 2240, 584)
			objects.chai_sign = _sign(self, "CHAI CODE", 2240, 362, 150)
			_office_prop("shutter", 2240, 584, 0, 0, "chai_gate")
			_exit(2560, 584, "CANTEEN")
			_rule("chai_gate", 2160, 584, "Wrong chai order!")
			fall_key = "s37_tile1"
			return Vector2(1640, 434)
		38:
			# 10 traps: staple, tile1, brick+press, fan, topple, chair (+ staple2, type, press2, decoy_cp in annex)
			_deck_split(0, aisle, 584, [540])
			_add_tile(false, "s38_tile1", 540)
			_add_staple(false, "s38_staple", 370)
			objects.clk_minus = _office_prop("bell_btn", 820, 492, 0, 0, "clk_minus")
			objects.clk_minus_lbl = _sign(objects.clk_minus, "−1 MIN", 0, -52, 102)
			objects.clk_plus = _office_prop("bell_btn", 1100, 492, 0, 1, "clk_plus")
			objects.clk_plus_lbl = _sign(objects.clk_plus, "+1 MIN", 0, -52, 102)
			_add_sarcasm_brick(false, "s38_brick", 1280)
			_add_fan(false, "s38_fan", 1480)
			_add_topple(false, "s38_topple", 1700)
			objects.clk_sign = _sign(self, "2:00 PM · LOCKED", 1980, 362, 220)
			objects.clk_sign.get_parent().z_index = 6
			_decor(Decor.Part.COUNTER, 1980, 584)
			_office_prop("shutter", 1980, 584, 0, 0, "clk_gate")
			_add_chair(false, "s38_chair", 2280, 2020, 2110, 0)
			_exit(2640, 584, "ELEVATOR B")
			_rule("clk_gate", 1880, 584, "Late again!")
			fall_key = "s38_tile1"
			return Vector2(960, 425)
		39:
			# 11 traps: staple, tile1, chai, fan, fake_tkt, press (+ topple, type, staple2, press2, chair in annex)
			_deck_split(0, aisle, 584, [940])
			_add_tile(false, "s39_tile1", 940)
			_add_staple(false, "s39_staple", 370)
			var clue := [1, 0, 2]
			for i in 3:
				_office_prop("folder", 520 + i * 160, 360, 0, clue[i], "fld_%d" % i)
			_add_chai_spill(false, "s39_chai", 1130)
			var pads := [0, 2, 1]
			for i in 3:
				_office_prop("switch_pad", 1280 + i * 210, 584, 0, pads[i], "fpad_%d" % i)
			_add_fan(false, "s39_fan", 1860)
			_add_fake_tkt(false, "s39_fake_tkt", 2020)
			objects.fld_bulbs = _office_prop("bulb_bar", 2180, 315, 3, 0, "fld_bulbs")
			_decor(Decor.Part.COUNTER, 2180, 584)
			objects.fld_sign = _sign(self, "ORDER?", 2180, 362, 145)
			_office_prop("shutter", 2180, 584, 0, 0, "fld_gate")
			_add_press(false, "s39_press", 2440)
			_exit(2740, 584, "CABIN")
			_rule("fld_gate", 2100, 584, "Order galat!")
			fall_key = "s39_tile1"
			return Vector2(1490, 420)
		40:
			# 13 traps: staple, fan, fake_tkt (+ 10 across REGISTRY!)
			_deck(0, 1380, 584)
			_office_prop("shredder_pit", 1380, 584, 352, 0, "s40_pit").z_index = 1
			_deck(1732, aisle, 584)
			_deck(0, 1000, 232, "ledge", "balcony")
			_enable("balcony", false)
			_add_staple(false, "s40_staple", 340)
			_office_prop("token_mat", 640, 584, 380, 0, "q_mat").state = 1
			objects.token_sign = _sign(self, "TOKEN: 0", 640, 360, 155)
			objects.token_sign.get_parent().z_index = 6
			objects.token_bulbs = _office_prop("bulb_bar", 980, 315, 2, 0, "token_bulbs")
			_decor(Decor.Part.COUNTER, 980, 584)
			objects.token_serve = _sign(self, "SERVING: 2", 980, 362, 165)
			_office_prop("shutter", 980, 584, 0, 0, "token_gate")
			_build_sign_bridge(1080, 4, 1380, ["O", "P", "E", "N"], brick_nodes, bridge_segs, 88)
			_add_fan(false, "s40_fan", 1940)
			_add_fake_tkt(false, "s40_fake_tkt", 2160)
			_office_prop("form_pad", 540, 232, 0, 0, "real_form")
			_office_prop("stamp", 540, 204, 0, 0, "desk_stamp")
			objects.real_form.hide()
			objects.desk_stamp.hide()
			_exit(2400, 584, "REGISTRY")
			_rule("f40_pit", 1340, 584, "Broken tile!", true)
			_rule("token_gate", 900, 584, "Missed token!")
			fall_key = "f40_pit"
			return Vector2(1556, 420)
	return Vector2.ZERO

func _build_extras() -> void:
	if street_number in [32, 40]:
		copy_sprite = Sprite2D.new()
		copy_sprite.texture = Cast.texture()
		copy_sprite.region_enabled = true
		copy_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var bw := Shader.new()
		bw.code = "shader_type canvas_item; void fragment() { vec4 c = texture(TEXTURE, UV); float g = dot(c.rgb, vec3(0.299, 0.587, 0.114)); COLOR = vec4(vec3(g * 0.92 + 0.08), c.a * 0.86); }"
		var mat := ShaderMaterial.new()
		mat.shader = bw
		copy_sprite.material = mat
		copy_sprite.scale = Vector2.ONE * 0.6
		copy_sprite.z_index = 5
		copy_sprite.hide()
		add_child(copy_sprite)
		copy_tag = GameFX.make_pill_label(copy_sprite, "COPY", -48, -142, 96, 26, 15, Decor.PAPER, Decor.INK)
		copy_tag.get_parent().scale = Vector2.ONE * (1.0 / 0.6)
		copy_tag.get_parent().position = Vector2(-80, -148)
	if street_number == 40:
		fugitive = _office_prop("prize_peon", 0, 584, 0, 2, "fugitive")
		fugitive.z_index = 5
		fugitive.hide()
		prize = _office_prop("stamp", 0, 0, 0, 0, "prize_item")
		prize.reparent(fugitive, false)
		prize.position = Vector2(0, -96)
		objects.fake_banner = _sign(objects.court_arch, "APPROVED!", 0, -280, 210)
		objects.fake_banner.get_parent().hide()

func _build_court() -> void:
	var plan: Array = ANNEXES[street_number - 31]
	var pitch: int = plan[0]
	court_door = aisle + 400
	court_start = court_door + Guests.LOBBY[street_number]
	court_exit = court_start + 300 + pitch * plan[2].size() + 160
	var last_arch := gate_text.text
	if street_number != 31:
		gate_text.text = plan[1]
	_office_prop("backdrop", court_door, 0, court_exit - court_door + 400, street_number, "court_sky").z_index = 0
	_decor(Decor.Part.HALL, court_door, 0, street_number - 31, court_exit - court_door + 400)
	_deck(court_door, court_start + 300, 584)
	_sign(self, plan[1], court_door + 150, 318)
	_decor(Decor.Part.CLERK, court_start + 74, 584, 0)
	var edge := court_start + 300
	for key in plan[2]:
		var c := edge + pitch / 2
		centres[key] = c
		_build_piece(key, c, edge, edge + pitch)
		edge += pitch
	_deck(edge, edge + 400, 584)
	var court_gate := _decor(Decor.Part.COUNTER, court_exit, 584, street_number)
	objects.court_arch = court_gate
	_sign(court_gate, "DESK" if street_number == 40 else last_arch, 0, -220)
	if street_number == 32:
		door_wheels = _office_prop("door_wheels", 0, 0, 0, 0, "door_wheels")
		door_wheels.reparent(court_gate, false)
		door_wheels.position = Vector2(0, 0)
		door_wheels.hide()
		exit_home_x = float(court_start + 300 + 1560)
		court_exit = roundi(exit_home_x)
		court_gate.position.x = exit_home_x

func _build_piece(key: String, c: int, left: int, right: int) -> void:
	match key:
		"token_down":
			_deck(left, right, 584)
			_office_prop("token_mat", left + 390, 584, 420, 0, "minus_mat").state = -1
			_sign(self, "−1", left + 390, 476, 62)
			_office_prop("token_mat", left + 800, 584, 200, 0, "plus_mat").state = 1
			_sign(self, "+1", left + 800, 476, 62)
			objects.t2_sign = _sign(self, "TOKEN: 4 → 2", left + 390, 360, 195)
			objects.t2_bulbs = _office_prop("bulb_bar", left + 1240, 315, 4, 0, "t2_bulbs")
			_decor(Decor.Part.COUNTER, left + 1240, 584)
			objects.t2_serve = _sign(self, "SERVING: 2", left + 1240, 362, 165)
			_office_prop("shutter", left + 1240, 584, 0, 0, "t2_gate")
			_rule(key, left + 1160, 584, "Wrong token!")
		"duplex", "duplex_40":
			var is_32 := street_number == 32
			var mx := left + (520 if is_32 else 540)
			var pit_w := 115 if is_32 else 120
			_deck(left, mx + 90, 584)
			_deck(mx + 90 + pit_w, right, 584)
			_office_prop("shredder_pit", mx + 90, 584, pit_w, 0, "dup_shred").z_index = 1
			_office_prop("xerox", mx, 584, 0, 0, "duplex_copier")
			_sign(self, "DUPLEX: ON", mx, 425, 155)
			var p_off := 320
			_office_prop("plate", mx - p_off, 584, 0, 0, "d_plate_a")
			_sign(self, "A", mx - p_off, 466, 48)
			_office_prop("plate", mx + p_off, 584, 0, 0, "d_plate_b")
			_sign(self, "B", mx + p_off, 466, 48)
			var gx := left + (1220 if is_32 else 1360)
			objects.dup_bulbs = _office_prop("bulb_bar", gx, 315, 2, 0, "dup_bulbs")
			_decor(Decor.Part.COUNTER, gx, 584)
			objects.dup_sign = _sign(self, "A + B", gx, 362, 140)
			_office_prop("shutter", gx, 584, 0, 0, "dup_gate")
			if not is_32:
				_add_fan(true, "s40_fan2", mx - 160)
				_add_type_zap(true, "s40_type", left + 1080)
				_add_staple(true, "s40_staple2", left + 1620)
			_rule(key, mx + 50, 584, "Back side copy!", true)
		"bridge_2":
			_deck_split(left, left + 820, 584, [left + 190])
			_add_tile(true, "s33_tile2", left + 190)
			_office_prop("shredder_pit", left + 820, 584, 352, 0, "s33_pit2").z_index = 1
			_deck(left + 1172, right, 584)
			_build_sign_bridge(left + 430, 4, left + 820, ["O", "P", "E", "N"], brick2_nodes, bridge2_segs, 88)
			objects.brk2_sign = _sign(self, "OPEN: 0 / 4", left + 550, 365, 175)
			_add_chair(true, "s33_chair", left + 1620, left + 1250, left + 1440, 0)
			_rule(key, left + 780, 584, "Drop the sign!", true)
		"relay":
			_deck(left, left + 720, 584)
			_office_prop("shredder_pit", left + 720, 584, 140, 0, "s34_pit").z_index = 1
			_deck(left + 860, right, 584)
			_office_prop("switch_pad", left + 340, 584, 0, 0, "rel_a")
			_sign(self, "START", left + 340, 520, 100)
			_office_prop("switch_pad", left + 1140, 584, 0, 1, "rel_b")
			_sign(self, "LINK", left + 1140, 520, 92)
			objects.rel_sign = _sign(self, "FUSE: OFF", left + 790, 360, 180)
			_add_press(true, "s34_press", left + 1360)
			_decor(Decor.Part.COUNTER, left + 1600, 584)
			_office_prop("shutter", left + 1600, 584, 0, 0, "rel_gate")
			_add_chair(true, "s34_chair", left + 1860, left + 1640, left + 1700, 1)
			_rule(key, left + 680, 584, "Timed out!", true)
		"scale_2":
			_deck(left, left + 780, 584)
			_office_prop("shredder_pit", left + 780, 584, 150, 0, "s35_pit").z_index = 1
			_deck(left + 930, right, 584)
			for i in 3:
				var fx := left + 220 + i * 165
				var node := _office_prop("file_item", fx, 584, 0, 1 if i == 1 else 0, "f2_%d" % i)
				files2_data.append({"x": float(fx), "node": node, "taken": false, "w": 2 if i == 1 else 1})
			_office_prop("bin", left + 680, 584, 0, 0, "ret_bin2")
			_sign(self, "DROP −1", left + 680, 495, 110)
			_add_topple(true, "s35_topple", left + 1140)
			_add_press(true, "s35_press", left + 1340)
			objects.wt2_sign = _sign(self, "WEIGHT: 0 / 1", left + 1470, 362, 180)
			objects.wt2_bar = _office_prop("scale_bar", left + 1470, 315, 2, 0, "wt2_bar")
			_decor(Decor.Part.COUNTER, left + 1660, 584)
			_office_prop("shutter", left + 1660, 584, 0, 0, "wt2_gate")
			_add_chair(true, "s35_chair", left + 1930, left + 1700, left + 1760, 0)
			_rule(key, left + 740, 584, "Way too heavy!", true)
		"quiet_2":
			_deck_split(left, right, 584, [left + 660])
			_add_tile(true, "s36_tile2", left + 660)
			for sq_x in [left + 420, left + 860]:
				var strip := ColorRect.new()
				strip.position = Vector2(sq_x, 578)
				strip.size = Vector2(140, 8)
				strip.color = Decor.GOLD
				strip.z_index = 2
				add_child(strip)
			_add_fan(true, "s36_fan", left + 300)
			objects.db2_bar = _office_prop("db_meter", left + 1040, 320, 0, 0, "db2_bar")
			objects.db2_sign = _sign(self, "NOISE: 0 dB", left + 1040, 368, 185)
			_add_press(true, "s36_press", left + 1180)
			_decor(Decor.Part.CLERK, left + 1340, 584, 4)
			_decor(Decor.Part.COUNTER, left + 1580, 584)
			_office_prop("shutter", left + 1580, 584, 0, 0, "q2_gate")
			_add_chair(true, "s36_chair", left + 1880, left + 1620, left + 1710, 1)
			_rule(key, left + 1480, 584, "Squeaky floor!")
		"steam_rev":
			_deck(left, left + 1660, 584)
			_office_prop("shredder_pit", left + 1660, 584, 120, 0, "s37_pit").z_index = 1
			_deck_split(left + 1780, right, 584, [left + 2010])
			_add_tile(true, "s37_tile2", left + 2010)
			_office_prop("kettle", left + 240, 584, 0, 0, "s_kettle2")
			for i in 3:
				_office_prop("poster", left + 440 + i * 130, 465, 0, [1, 2, 0][i], "pst2_%d" % i)
			_add_type_zap(true, "s37_type", left + 860)
			# Revealed [1,2,0], reversed = [0,2,1] (TEAL -> GOLD -> RED)
			for i in 3:
				_office_prop("bell_btn", left + 1080 + i * 150, 492, 0, i, "bell2_%d" % i)
			objects.chai2_bulbs = _office_prop("bulb_bar", left + 1540, 315, 3, 0, "chai2_bulbs")
			_decor(Decor.Part.COUNTER, left + 1540, 584)
			_sign(self, "← REVERSE", left + 1540, 362, 165)
			_office_prop("shutter", left + 1540, 584, 0, 0, "chai2_gate")
			_add_press(true, "s37_press", left + 1900)
			_add_chair(true, "s37_chair", left + 2200, left + 1960, left + 2040, 0)
			_rule(key, left + 1560, 584, "Backwards order!", true)
		"moon_lift":
			_deck(left, left + 400, 584)
			_add_staple(true, "s38_staple2", left + 240)
			_deck(left + 410, left + 690, 584, "ledge", "moon_deck")
			_deck(left + 705, right + 400, 350, "ledge")
			objects.elev_sign = _sign(self, "← ↑  /  → ↓", left + 550, 290, 165)
			_add_type_zap(true, "s38_type", left + 1040, 350.0)
			_add_press(true, "s38_press2", left + 1360, 350.0)
			_add_decoy_cp(true, "s38_decoy_cp", left + 1680, 350.0)
			_rule(key, left + 360, 584, "Walk left to rise!", true)
		"shy_door", "shy_40":
			var is_40 := street_number == 40
			_deck_split(left, right, 584, [left + 260] if is_40 else [])
			if is_40:
				_add_tile(true, "s40_tile2", left + 260)
				_add_press(true, "s40_press2", left + 640)
			else:
				_add_topple(true, "s39_topple", left + 320)
				_add_type_zap(true, "s39_type", left + 600)
			var dx := left + 1240
			objects.eye_sign = _office_prop("eye_sign", dx, 310, 0, 0, "eye_sign")
			_decor(Decor.Part.COUNTER, dx, 584)
			objects.shy_gate = _office_prop("shutter", dx, 584, 0, 0, "shy_gate")
			_sign(self, "SHY DOOR", dx, 362, 150)
			if is_40:
				_add_chair(true, "s40_chair", left + 1540, left + 1280, left + 1370, 1)
				_add_chai_spill(true, "s40_chai", left + 1660)
			else:
				_add_staple(true, "s39_staple2", left + 1480)
				_add_press(true, "s39_press2", left + 1740)
				_add_chair(true, "s39_chair", left + 2040, left + 1790, left + 1850, 0)
			_rule(key, dx - 100, 584, "Don't look!")
		"clock_40":
			_deck_split(left, right, 584, [left + 600])
			_add_tile(true, "s40_tile1", left + 600)
			objects.c40_minus = _office_prop("bell_btn", left + 380, 492, 0, 0, "c40_minus")
			_sign(objects.c40_minus, "−1 MIN", 0, -52, 102)
			_add_topple(true, "s40_topple", left + 960)
			objects.c40_sign = _sign(self, "2:00 PM · LOCKED", left + 1320, 362, 220)
			objects.c40_sign.get_parent().z_index = 6
			_decor(Decor.Part.COUNTER, left + 1320, 584)
			objects.c40_gate = _office_prop("shutter", left + 1320, 584, 0, 0, "c40_gate")
			_add_press(true, "s40_press", left + 1580)
			_rule(key, left + 1240, 584, "Clock ticked!")

func _reset_trap_list(list: Array[Dictionary]) -> void:
	for d in list:
		var id: String = d.id
		if objects.has(id):
			objects[id].reset(false)
		match d.kind:
			"tile":
				_enable(d.body, true)
			"staple":
				objects[id].span = 88 if rematch.has(id) else 68
			"press":
				var home_x: float = d.home_x
				if d.brick != "":
					objects[id].position.x = (home_x - 45.0) if rematch.has(id) else home_x
					objects[d.brick].reset(false)
				else:
					objects[id].position.x = home_x
			"chair":
				objects[id].position.x = d.home_x
			"fake_tkt":
				objects[id].show()
				objects[d.cab].reset(false)
				objects[d.cab].hide()
			"decoy_cp":
				objects[d.press].reset(false)

func _reset_room() -> void:
	age = 0.0
	timers.clear()
	flags.clear()
	trap_state.clear()
	slide_done = false
	exit_fled = false
	player.invert_horizontal = false
	player.traction = 1.0
	bin_cooldown = 0.0
	for id in planks:
		planks[id].position = planks[id].get_meta("home")
		_enable(id, true)
	for obj in objects.values():
		if obj is Prop:
			obj.reset(false)
	_reset_trap_list(open_traps)
	match street_number:
		31:
			token_val = 0
			token_target = 4 if rematch.has("token_gate") else 3
			token_unlocked = false
			objects.q_mat.state = 1
			objects.token_bulbs.span = token_target
			objects.token_bulbs.state = 0
			objects.token_bulbs.changed = false
			objects.token_bulbs.queue_redraw()
			objects.token_sign.text = "TOKEN: 0"
			objects.token_serve.text = "SERVING: %d" % token_target
			objects.token_gate.amount = 1.0
			objects.token_gate.state = 2
		32:
			copy_active = false
			copy_history.clear()
			gate_32_open = false
			if copy_sprite:
				copy_sprite.hide()
				copy_sprite.scale = Vector2.ONE * 0.6
				copy_tag.text = "COPY"
			objects.copy_bulbs.state = 0
			objects.copy_bulbs.changed = false
			objects.copy_sign.text = "A + B"
			objects.copy_gate.amount = 1.0
			objects.copy_gate.state = 2
		33:
			bricks_dropped = 0
			for i in brick_nodes.size():
				brick_nodes[i].state = 0
				brick_nodes[i].changed = false
				brick_nodes[i].show()
				_set_body_enabled(bridge_segs[i], false)
			objects.brk_sign.text = "LUNCH: 0 / 5"
		34:
			ups_on = false
			objects.wall_cover.show()
			objects.power_line.color = Color("#5a6670")
			objects.srv_sign.text = "NO POWER ✕"
			objects.srv_gate.amount = 1.0
			objects.srv_gate.state = 2
		35:
			carry_weight = 0
			scale_open = false
			for f in files_data:
				f.taken = false
				f.node.show()
				f.node.state = 1 if (rematch.has("wt_gate") and f == files_data[1]) else 0
				f.w = 2 if f.node.state == 1 else 1
			objects.wt_bar.state = 0
			objects.wt_bar.changed = false
			objects.wt_sign.text = "WEIGHT: 0 / 2"
			objects.wt_gate.amount = 1.0
			objects.wt_gate.state = 2
		36:
			noise_db = 0.0
			quiet_open = false
			objects.q_gate.amount = 1.0
			objects.q_gate.state = 2
		37:
			steam_revealed = false
			bell_step = 0
			bell_open = false
			objects.chai_bulbs.state = 0
			objects.chai_bulbs.changed = false
			objects.chai_sign.text = "CHAI CODE"
			objects.chai_gate.amount = 1.0
			objects.chai_gate.state = 2
		38:
			clock_mins = 0
			clock_time = -1.0
			clock_open = false
			var sw := rematch.has("clk_gate")
			objects.clk_minus.position.x = 1100.0 if sw else 820.0
			objects.clk_plus.position.x = 820.0 if sw else 1100.0
			objects.clk_sign.text = "2:00 PM · LOCKED"
			objects.clk_gate.amount = 1.0
			objects.clk_gate.state = 2
		39:
			folder_step = 0
			folder_open = false
			last_pad = -1
			objects.fld_bulbs.state = 0
			objects.fld_bulbs.changed = false
			objects.fld_sign.text = "ORDER?"
			objects.fld_gate.amount = 1.0
			objects.fld_gate.state = 2
		40:
			token_val = 0
			token_target = 2
			token_unlocked = false
			bricks_dropped = 0
			for i in brick_nodes.size():
				brick_nodes[i].state = 0
				brick_nodes[i].changed = false
				brick_nodes[i].show()
				_set_body_enabled(bridge_segs[i], false)
			objects.q_mat.state = 1
			objects.token_bulbs.span = 2
			objects.token_bulbs.state = 0
			objects.token_bulbs.changed = false
			objects.token_sign.text = "TOKEN: 0"
			objects.token_serve.text = "SERVING: 2"
			objects.token_gate.amount = 1.0
			objects.token_gate.state = 2
			if court_done:
				_enable("balcony", true)
				objects.real_form.show()
				objects.desk_stamp.show()
	if guests: guests.reset()
	if in_court:
		_reset_court()

func _enter_court() -> void:
	in_court = true
	direction = 1
	player.level_width = court_exit + (460 if street_number == 32 else 240)
	player.exit_x = player.level_width + 1000
	world_width = player.level_width
	_save(court_door + 160, 584)
	player.position = player.spawn
	player.velocity = Vector2.ZERO
	player.sprite.flip_h = false
	timers.clear()
	flags.clear()
	_reset_court()
	_follow_camera(player.position.x)

func _reset_court() -> void:
	_reset_trap_list(court_traps)
	match street_number:
		31:
			token2_val = 4
			token2_unlocked = false
			objects.minus_mat.state = -1
			objects.plus_mat.state = 1
			objects.t2_bulbs.state = 4
			objects.t2_bulbs.changed = false
			objects.t2_bulbs.queue_redraw()
			objects.t2_sign.text = "TOKEN: 4 → 2"
			objects.t2_serve.text = "SERVING: 2"
			objects.t2_gate.amount = 1.0
			objects.t2_gate.state = 2
		32:
			duplex_active = false
			duplex_open = false
			copy_active = false
			copy_history.clear()
			exit_fled = false
			if door_wheels:
				door_wheels.hide()
			if objects.has("court_arch") and exit_home_x > 0:
				court_exit = roundi(exit_home_x)
				objects.court_arch.position.x = exit_home_x
			if copy_sprite:
				copy_sprite.hide()
				copy_sprite.scale = Vector2(0.6, -0.6 if rematch.has("duplex") else 0.6)
				copy_tag.text = "UPSIDE?" if rematch.has("duplex") else "DUPLEX"
			objects.dup_bulbs.state = 0
			objects.dup_bulbs.changed = false
			objects.dup_sign.text = "A + B"
			objects.dup_gate.amount = 1.0
			objects.dup_gate.state = 2
		33:
			bricks2_dropped = 0
			for i in brick2_nodes.size():
				brick2_nodes[i].state = 0
				brick2_nodes[i].show()
				_set_body_enabled(bridge2_segs[i], false)
			objects.brk2_sign.text = "OPEN: 0 / 4"
		34:
			relay_timer = -1.0
			relay_open = false
			objects.rel_sign.text = "FUSE: OFF"
			objects.rel_gate.amount = 1.0
			objects.rel_gate.state = 2
		35:
			carry_weight = 0
			scale2_open = false
			for f in files2_data:
				f.taken = false
				f.node.show()
				f.node.state = 1 if f.w == 2 else 0
			objects.wt2_bar.state = 0
			objects.wt2_bar.changed = false
			objects.wt2_sign.text = "WEIGHT: 0 / 1"
			objects.wt2_gate.amount = 1.0
			objects.wt2_gate.state = 2
		36:
			noise_db = 0.0
			quiet2_open = false
			objects.q2_gate.amount = 1.0
			objects.q2_gate.state = 2
		37:
			steam2_revealed = false
			bell2_step = 0
			bell2_open = false
			objects.chai2_bulbs.state = 0
			objects.chai2_bulbs.changed = false
			objects.chai2_gate.amount = 1.0
			objects.chai2_gate.state = 2
		38:
			elev_done = false
			if planks.has("moon_deck"):
				planks.moon_deck.position.y = 584
		39:
			shy_open_amt = 0.0
			shy_latched = false
			objects.eye_sign.state = 0
			objects.shy_gate.amount = 1.0
		40:
			clock40_time = -1.0
			clock40_open = false
			duplex_active = false
			duplex_open = false
			shy_open_amt = 0.0
			shy_latched = false
			objects.c40_sign.text = "2:00 PM · LOCKED"
			objects.c40_gate.amount = 1.0
			objects.dup_bulbs.state = 0
			objects.dup_bulbs.changed = false
			objects.dup_sign.text = "A + B"
			objects.dup_gate.amount = 1.0
			objects.eye_sign.state = 0
			objects.shy_gate.amount = 1.0
			if fugitive:
				fugitive.visible = not recovered
				fugitive.position = Vector2(court_exit + 65, 584)
			if copy_sprite:
				copy_sprite.hide()
				copy_tag.text = "DUPLEX"

func _follow_camera(target: float) -> void:
	if not in_court:
		super._follow_camera(target)
		return
	var half := get_viewport_rect().size.x / (2.0 * camera.zoom.x)
	super._follow_camera(maxf(target, court_door + half))

func _physics_process(delta: float) -> void:
	if pause_open:
		return
	if player.finished:
		if story_time <= 0 and player.wants_jump():
			_open_browser(4)
		return
	_follow_camera(lerpf(camera.position.x, player.position.x + direction * 106, minf(1, delta * 9)))
	carrying.position = player.position + Vector2(28 if player.sprite.flip_h else -28, -46)
	if bin_cooldown > 0:
		bin_cooldown = maxf(0, bin_cooldown - delta)
	if player.dying or player.entering or _tick_extras(delta):
		return
	age += delta
	# File weight slows running speed visibly on Stage 35.
	if street_number == 35 and carry_weight > 0:
		player.velocity.x *= maxf(0.58, 1.0 - carry_weight * 0.14)
	var p: Vector2 = player.position
	var grounded := bool(player.is_on_floor())
	if in_court:
		if not (street_number == 40 and flags.has("celebrate")):
			_tick_trap_list(court_traps, p, delta)
			if player.dying:
				return
		_tick_court(p, delta)
		return
	if not (street_number == 40 and (court_done or pose_required)):
		_tick_trap_list(open_traps, p, delta)
		if player.dying:
			return
	match street_number:
		31: _s31(p, delta)
		32: _s32(p, delta)
		33: _s33(p)
		34: _s34(p, delta)
		35: _s35(p, delta)
		36: _s36(p, delta)
		37: _s37(p, delta)
		38: _s38(p, delta)
		39: _s39(p, delta)
		40: _s40(p, delta)
	if player.dying or player.entering or pose_required:
		return
	if street_number == 40 and not court_done and p.x >= goal.x - 48 and grounded and absf(p.y - goal.y) < 8:
		_enter_court()
		return
	if street_number == 40 and court_done and grounded and absf(p.y - 232) < 8 and absf(p.x - 181) < 60:
		pose_required = true
		carrying.hide()
		_show_helper("Stamp it!  →")
		helper_time = 999.0
		return
	if street_number != 40 and grounded and absf(p.y - goal.y) < 8 and (absf(p.x - goal.x) < 48 or (direction == 1 and p.x >= goal.x - 48)):
		_enter_court()

func _block_gate(p: Vector2, gx: float, is_open: bool, quip: String, once_key: String) -> void:
	if not is_open and p.x >= gx - 60.0 and p.x <= gx + 16.0:
		player.position.x = gx - 82.0
		player.velocity.x = 0.0
		if _once(once_key):
			_notify_player(quip)
			GameFX.play(self, "boing", -6)
	elif p.x < gx - 160.0:
		flags.erase(once_key)

func _on_player_jumped() -> void:
	if pause_open or player.dying:
		return
	var x: float = player.position.x
	if street_number == 35 and carry_weight > 0:
		player.velocity.y += carry_weight * 38.0
	if street_number == 36 and not sound.muted:
		noise_db = minf(100.0, noise_db + 42.0)
	if street_number == 31:
		if not in_court and not token_unlocked:
			if x >= 890.0 and x <= 1390.0:
				token_val += 1
				objects.q_mat.flash = 1.0
				_pop_badge(player.position + Vector2(0, -108), "+1", Decor.GOLD)
				GameFX.play(self, "phatak_ding", -6, 0.95 + token_val * 0.08)
			elif rematch.has("token_gate") and token_val > 0:
				token_val = 0
				_pop_badge(player.position + Vector2(0, -108), "RESET!", Decor.RED)
				GameFX.play(self, "boing", -6)
			if token_val == token_target:
				token_unlocked = true
				objects.token_serve.text = "SERVING: %d ✓" % token_target
				objects.token_bulbs.changed = true
				GameFX.play(self, "checkpoint", -4)
			elif token_val > token_target:
				token_val = 0
				objects.token_serve.text = "MISSED!"
				_notify_player("Missed token!")
				GameFX.play(self, "boing", -4)
				rematch["token_gate"] = true
			objects.token_sign.text = "TOKEN: %d" % token_val
			objects.token_bulbs.state = token_val
			objects.token_bulbs.queue_redraw()
		elif in_court and not token2_unlocked:
			var le := float(court_start + 300)
			if x >= le + 180.0 and x <= le + 600.0:
				token2_val = maxi(0, token2_val - 1)
				objects.minus_mat.flash = 1.0
				_pop_badge(player.position + Vector2(0, -108), "-1", Decor.PINK)
				GameFX.play(self, "tap", -4, 0.9)
			elif x >= le + 700.0 and x <= le + 900.0:
				token2_val += 1
				objects.plus_mat.flash = 1.0
				_pop_badge(player.position + Vector2(0, -108), "+1", Decor.GOLD)
				GameFX.play(self, "boing", -6)
			if token2_val == 2:
				token2_unlocked = true
				objects.t2_serve.text = "SERVING: 2 ✓"
				objects.t2_bulbs.changed = true
				GameFX.play(self, "checkpoint", -4)
			objects.t2_sign.text = "TOKEN: %d → 2" % token2_val
			objects.t2_bulbs.state = token2_val
			objects.t2_bulbs.queue_redraw()
	elif street_number == 40 and not in_court and not token_unlocked:
		if x >= 450.0 and x <= 830.0:
			token_val += 1
			objects.q_mat.flash = 1.0
			_pop_badge(player.position + Vector2(0, -108), "+1", Decor.GOLD)
			GameFX.play(self, "phatak_ding", -6, 0.95 + token_val * 0.1)
			if token_val == 2:
				token_unlocked = true
				objects.token_serve.text = "SERVING: 2 ✓"
				objects.token_bulbs.changed = true
				GameFX.play(self, "checkpoint", -4)
			elif token_val > 2:
				token_val = 0
				_notify_player("Missed token!")
			objects.token_sign.text = "TOKEN: %d" % token_val
			objects.token_bulbs.state = token_val
			objects.token_bulbs.queue_redraw()

func _try_drop_brick(p: Vector2, xmin: float, xmax: float, nodes: Array[Prop], segs: Array[StaticBody2D], is_second: bool) -> void:
	if player.velocity.y >= 0 or p.x < xmin or p.x > xmax or p.y - 76.0 > 502.0:
		return
	var idx := bricks2_dropped if is_second else bricks_dropped
	if idx >= nodes.size() or flags.has("brk_hit_%s_%d" % [is_second, idx]):
		return
	flags["brk_hit_%s_%d" % [is_second, idx]] = true
	player.velocity.y = 40.0
	nodes[idx].state = 1
	nodes[idx].hide()
	_set_body_enabled(segs[idx], true)
	GameFX.play(self, "slap_thud", -4)
	_pop_badge(p + Vector2(0, -96), "DROP!", Decor.GOLD)
	if is_second:
		bricks2_dropped += 1
		objects.brk2_sign.text = "OPEN: %d / %d" % [bricks2_dropped, nodes.size()]
	else:
		bricks_dropped += 1
		if objects.has("brk_sign"):
			objects.brk_sign.text = "LUNCH: %d / %d" % [bricks_dropped, nodes.size()]

func _tick_trap_list(list: Array[Dictionary], p: Vector2, dt: float) -> void:
	player.traction = 1.0
	for d in list:
		var y: float = d.y
		if absf(p.y - y) > 220.0 and d.kind != "fan" and d.kind != "press" and d.kind != "decoy_cp":
			continue
		match d.kind:
			"tile":
				_tick_trap_tile(p, d.id, d.body, d.x0, d.x1, d.id, dt, y)
			"staple":
				_tick_staple(p, d.id, d.id, dt, false, y)
			"fan":
				_tick_fan_drop(p, d.id, d.id, dt, y)
			"press":
				var arm := false
				if d.brick != "":
					var br: Prop = objects[d.brick]
					br.flash = maxf(0, br.flash - dt * 4.0)
					if player.velocity.y < 0 and absf(p.x - d.home_x) < 36.0 and p.y - 76.0 <= y - 88.0 and p.y - 76.0 >= y - 140.0 and _once("br_" + d.brick):
						br.state = 1
						br.flash = 1.0
						_pop_badge(Vector2(d.home_x, y - 164.0), "NO.", Decor.RED)
						GameFX.play(self, "boing", -4)
						arm = true
				var slams: int = int(d.slams) + (1 if (d.brick == "" and rematch.has(d.id)) else 0)
				_tick_press(p, d.id, d.id, dt, arm, slams, d.trig, y)
			"chair":
				_tick_chair(p, d.id, d.id, d.trig, d.end_x, dt, y)
			"fake_tkt":
				_tick_fake_tkt(p, d.id, d.cab, d.x, y, dt)
			"topple":
				_tick_topple(p, d.id, d.x, y, dt)
			"decoy_cp":
				_tick_decoy_cp(p, d.id, d.press, d.x, y, dt)
			"type_zap":
				_tick_type_zap(p, d.id, d.x, y, dt)
			"chai":
				_tick_chai(p, d.id, d.x, y, dt)
		if player.dying:
			return

func _tick_trap_tile(p: Vector2, tile_id: String, body_id: String, x0: float, x1: float, rule_key: String, dt: float, floor_y := 584.0) -> void:
	var art: Prop = objects[tile_id]
	var st: Dictionary = trap_state.get(tile_id, {"phase": 0, "t": 0.0})
	if st.phase == 0 and p.x >= x0 - 10.0 and p.x <= x1 + 4.0 and absf(p.y - floor_y) < 10.0 and player.is_on_floor():
		st.phase = 1
		st.t = 0.0
		art.state = 1
		GameFX.play(self, "crack", -5)
		GameFX.burst_dust(self, Vector2((x0 + x1) * 0.5, floor_y + 4.0), Decor.CREAM, 6, 3)
	elif st.phase == 1:
		st.t += dt
		art.amount = st.t * 2.0
		var delay := 0.15 if rematch.has(rule_key) else 0.30
		if st.t >= delay:
			st.phase = 2
			art.state = 2
			_enable(body_id, false)
			GameFX.play(self, "pothole_open", -4)
			GameFX.shake(camera, 5.0, 0.14)
			GameFX.burst_dust(self, Vector2((x0 + x1) * 0.5, floor_y + 10.0), Decor.SLATE, 10, 4)
	trap_state[tile_id] = st

func _tick_staple(p: Vector2, id: String, rule_key: String, dt: float, arm_override := false, floor_y := 584.0) -> void:
	var art: Prop = objects[id]
	var st: Dictionary = trap_state.get(id, {"phase": 0, "t": 0.0})
	var hw := float(art.span) * 0.5
	var near := absf(p.x - art.position.x) < hw + 58.0
	if st.phase == 0 and (arm_override or (near and p.y > floor_y - 84.0 and p.y <= floor_y + 16.0)):
		st.phase = 1
		st.t = 0.0
		art.state = 1
		GameFX.play(self, "tap", -5, 1.35)
	elif st.phase == 1:
		st.t += dt
		if st.t >= (0.16 if rematch.has(rule_key) else 0.24):
			st.phase = 2
			st.t = 0.0
			art.state = 2
			art.amount = 1.0
			GameFX.play(self, "shutter_clank", -4, 1.45)
			GameFX.burst_dust(self, art.position + Vector2(0, -14), Decor.GOLD, 5, 4)
	elif st.phase == 2:
		st.t += dt
		if absf(p.x - art.position.x) < hw - 4.0 and p.y > floor_y - 40.0 and p.y <= floor_y + 12.0 and not player.dying:
			_pop_badge(p + Vector2(0, -104), "SNAP!", Decor.RED)
			GameFX.shake(camera, 7.0, 0.18)
			_miss_trap(rule_key, "staple")
			return
		if st.t >= 0.55:
			st.phase = 3
			st.t = 0.0
			art.state = 0
			art.amount = 0.0
	elif st.phase == 3:
		st.t += dt
		if st.t >= 0.85:
			st.phase = 0
	trap_state[id] = st

func _tick_fan_drop(p: Vector2, id: String, rule_key: String, dt: float, floor_y := 584.0) -> void:
	var art: Prop = objects[id]
	art.flash += dt
	var st: Dictionary = trap_state.get(id, {"phase": 0, "t": 0.0})
	if st.phase == 0 and absf(p.x - art.position.x) < 92.0 and p.y < floor_y + 6.0 and p.y > floor_y - 240.0:
		st.phase = 1
		st.t = 0.0
		art.state = 1
		GameFX.play(self, "crack", -6, 1.3)
	elif st.phase == 1:
		st.t += dt
		if st.t >= (0.24 if rematch.has(rule_key) else 0.42):
			st.phase = 2
			st.t = 0.0
			art.state = 2
			GameFX.play(self, "swing", -4, 1.15)
	elif st.phase == 2:
		art.amount = minf(1.0, art.amount + dt * 5.2)
		if art.amount >= 1.0:
			st.t += dt
			if st.t >= (0.76 if rematch.has(rule_key) else 0.42):
				st.phase = 3
	elif st.phase == 3:
		art.amount = maxf(0.0, art.amount - dt * 1.8)
		if art.amount <= 0.0:
			art.state = 0
			st.phase = 4
			st.t = 0.0
	elif st.phase == 4:
		st.t += dt
		if st.t >= 0.85:
			st.phase = 0
	var fy := (floor_y - 442.0) + art.amount * 356.0
	if art.amount > 0.55 and absf(p.x - art.position.x) < 56.0 and p.y - 76.0 < fy + 16.0 and p.y > fy - 12.0 and not player.dying:
		_pop_badge(p + Vector2(0, -104), "BONK!", Decor.RED)
		GameFX.shake(camera, 8.0, 0.2)
		_miss_trap(rule_key, "fan")
		return
	trap_state[id] = st

func _tick_press(p: Vector2, id: String, rule_key: String, dt: float, arm_override := false, slams_target := 2, trigger_dist := 126.0, floor_y := 584.0) -> void:
	var art: Prop = objects[id]
	var st: Dictionary = trap_state.get(id, {"phase": 0, "t": 0.0, "slams": 0})
	if st.phase == 0 and (arm_override or (trigger_dist > 0.0 and absf(p.x - art.position.x) < trigger_dist and absf(p.y - floor_y) < 120.0)):
		st.phase = 1
		st.t = 0.0
		st.slams = 0
		art.state = 1
		GameFX.play(self, "tap", -5, 0.8)
	elif st.phase == 1:
		st.t += dt
		if st.t >= (0.18 if rematch.has(rule_key) else 0.28):
			st.phase = 2
			st.t = 0.0
	elif st.phase == 2:
		art.amount = minf(1.0, art.amount + dt * 6.8)
		if art.amount >= 1.0:
			st.slams += 1
			st.phase = 3
			st.t = 0.0
			GameFX.play(self, "slap_thud", -3)
			GameFX.shake(camera, 7.0, 0.16)
			GameFX.burst_dust(self, art.position + Vector2(0, -10), Decor.VERMILION, 9, 5)
	elif st.phase == 3:
		st.t += dt
		if st.t >= 0.16:
			st.phase = 4
	elif st.phase == 4:
		var floor_ret := 0.45 if st.slams < slams_target else 0.0
		art.amount = maxf(floor_ret, art.amount - dt * 3.0)
		if art.amount <= floor_ret:
			if st.slams < slams_target:
				st.phase = 2
			else:
				st.phase = 5
				st.t = 0.0
				art.state = 0
	elif st.phase == 5:
		st.t += dt
		if st.t >= 0.90:
			st.phase = 0
	var press_bottom := (floor_y - 262.0) + art.amount * 260.0
	if art.amount > 0.28 and absf(p.x - art.position.x) < 46.0 and p.y - 76.0 < press_bottom and p.y > press_bottom - 44.0 and not player.dying:
		_pop_badge(p + Vector2(0, -104), "DENIED!", Decor.RED)
		GameFX.shake(camera, 9.0, 0.22)
		_miss_trap(rule_key, "press")
		return
	trap_state[id] = st

func _tick_chair(p: Vector2, id: String, rule_key: String, trigger_x: float, end_x: float, dt: float, floor_y := 584.0) -> void:
	var art: Prop = objects[id]
	art.amount += dt
	var st: Dictionary = trap_state.get(id, {"phase": 0, "t": 0.0})
	if st.phase == 0 and p.x >= trigger_x and absf(p.y - floor_y) < 120.0:
		st.phase = 1
		st.t = 0.0
		art.state = 1
		GameFX.play(self, "skid", -5)
	elif st.phase == 1:
		st.t += dt
		if st.t >= (0.48 if rematch.has(rule_key) else 0.26):
			st.phase = 2
			GameFX.play(self, "roll", -4)
	elif st.phase == 2:
		art.position.x = move_toward(art.position.x, end_x, 310.0 * dt)
		if absf(art.position.x - end_x) < 2.0:
			st.phase = 3
			art.state = 0
			GameFX.burst_dust(self, art.position + Vector2(-24, -8), Decor.CREAM, 6, 4)
	if st.phase in [1, 2] and absf(p.x - art.position.x) < 30.0 and p.y > floor_y - 66.0 and p.y <= floor_y + 12.0 and not player.dying:
		_pop_badge(p + Vector2(0, -104), "NOPE!", Decor.RED)
		GameFX.shake(camera, 6.0, 0.16)
		_miss_trap(rule_key, "chair")
		return
	trap_state[id] = st

func _tick_fake_tkt(p: Vector2, id: String, cab_id: String, x: float, floor_y: float, dt: float) -> void:
	objects[id].amount = age
	var st: Dictionary = trap_state.get(id, {"phase": 0, "t": 0.0})
	if st.phase == 0 and absf(p.x - x) < 42.0 and p.y - 40.0 < floor_y - 76.0 and p.y > floor_y - 210.0:
		st.phase = 1; st.t = 0.0
		objects[id].hide()
		objects[cab_id].show()
		objects[cab_id].amount = 0.0
		_pop_badge(Vector2(x, floor_y - 138.0), "FAKE!", Decor.RED)
		GameFX.play(self, "boing", -4)
		GameFX.burst_dust(self, Vector2(x, floor_y - 116.0), Decor.GOLD, 10, 5)
	elif st.phase == 1:
		st.t += dt
		var speed := 4.4 if rematch.has(id) else 2.8
		objects[cab_id].amount = minf(1.0, st.t * speed)
		if objects[cab_id].amount >= 1.0:
			st.phase = 2
			GameFX.play(self, "slap_thud", -3)
			GameFX.shake(camera, 8.0, 0.2)
			GameFX.burst_dust(self, Vector2(x, floor_y - 4.0), Decor.SAGE, 12, 5)
		var cb: float = (floor_y - 390.0) + float(objects[cab_id].amount) * 390.0
		if objects[cab_id].amount > 0.35 and absf(p.x - x) < 42.0 and p.y - 76.0 < cb and p.y > cb - 120.0:
			_miss_trap(id, "cabinet")
			return
	trap_state[id] = st

func _tick_topple(p: Vector2, id: String, x: float, floor_y: float, dt: float) -> void:
	var art: Prop = objects[id]
	art.flash += dt
	var st: Dictionary = trap_state.get(id, {"phase": 0, "t": 0.0})
	if st.phase == 0 and p.x >= x - 165.0 and p.x <= x + 40.0 and absf(p.y - floor_y) < 120.0:
		st.phase = 1; st.t = 0.0
		art.state = 1
		GameFX.play(self, "crack", -5, 0.9)
		GameFX.burst_dust(self, Vector2(x, floor_y - 80.0), Decor.FILE, 6, 4)
	elif st.phase == 1:
		st.t += dt
		if st.t >= (0.18 if rematch.has(id) else 0.34):
			st.phase = 2
			GameFX.play(self, "swing", -4, 0.85)
	elif st.phase == 2:
		art.amount = minf(1.0, art.amount + dt * 3.8)
		if art.amount >= 1.0:
			st.phase = 3
			art.state = 0
			GameFX.play(self, "slap_thud", -3)
			GameFX.shake(camera, 7.0, 0.16)
			GameFX.burst_dust(self, Vector2(x - 70.0, floor_y - 8.0), Decor.FILE, 12, 5)
		elif art.amount > 0.45 and p.x >= x - 125.0 and p.x <= x - 6.0 and p.y > floor_y - 52.0 and not player.dying:
			_pop_badge(p + Vector2(0, -104), "2014!", Decor.RED)
			GameFX.shake(camera, 8.0, 0.2)
			_miss_trap(id, "topple")
			return
	trap_state[id] = st

func _tick_decoy_cp(p: Vector2, id: String, press_id: String, x: float, floor_y: float, dt: float) -> void:
	var art: Prop = objects[id]
	art.amount += dt
	var arm := false
	if absf(p.x - x) < 42.0 and absf(p.y - floor_y) < 32.0 and _once("dcp_" + id):
		art.state = 1
		_pop_badge(Vector2(x, floor_y - 140.0), "SIKE!", Decor.RED)
		GameFX.play(self, "zap", -4)
		arm = true
	_tick_press(p, press_id, id, dt, arm, 2 if rematch.has(id) else 1, 0.0, floor_y)

func _tick_type_zap(p: Vector2, id: String, x: float, floor_y: float, dt: float) -> void:
	var art: Prop = objects[id]
	var st: Dictionary = trap_state.get(id, {"phase": 0, "t": 0.0})
	if st.phase == 0 and p.x >= x - 145.0 and p.x <= x + 40.0 and absf(p.y - floor_y) < 110.0:
		st.phase = 1; st.t = 0.0
		art.state = 1
		GameFX.play(self, "phatak_ding", -6, 1.4)
	elif st.phase == 1:
		st.t += dt
		if st.t >= (0.16 if rematch.has(id) else 0.28):
			st.phase = 2
			GameFX.play(self, "shutter_clank", -4, 1.6)
	elif st.phase == 2:
		art.amount = minf(1.0, art.amount + dt * 5.8)
		if art.amount >= 1.0:
			st.phase = 3; st.t = 0.0
	elif st.phase == 3:
		st.t += dt
		if st.t >= 0.35:
			art.state = 0
			st.phase = 4
	elif st.phase == 4:
		art.amount = maxf(0.0, art.amount - dt * 2.5)
		if art.amount <= 0.0:
			st.phase = 5; st.t = 0.0
	elif st.phase == 5:
		st.t += dt
		if st.t >= 0.85:
			st.phase = 0
	var cx: float = x - art.amount * 88.0
	if st.phase in [2, 3] and absf(p.x - cx) < 38.0 and p.y > floor_y - 68.0 and p.y <= floor_y + 12.0 and not player.dying:
		_pop_badge(p + Vector2(0, -104), "DING!", Decor.RED)
		GameFX.shake(camera, 7.0, 0.16)
		_miss_trap(id, "type")
		return
	trap_state[id] = st

func _tick_chai(p: Vector2, id: String, x: float, floor_y: float, dt: float) -> void:
	var art: Prop = objects[id]
	art.amount = age
	if art.state == 0 and absf(p.x - x) < 58.0 and absf(p.y - floor_y) < 80.0:
		art.state = 1
		_pop_badge(Vector2(x, floor_y - 68.0), "SPILL!", Decor.GOLD)
		GameFX.play(self, "spray", -5)
		GameFX.burst_dust(self, Vector2(x, floor_y - 10.0), Decor.GOLD, 8, 4)
	if art.state == 1 and absf(p.x - x) < 70.0 and absf(p.y - floor_y) < 16.0:
		player.traction = 0.22 if rematch.has(id) else 0.30

func _s31(p: Vector2, dt: float) -> void:
	objects.q_mat.flash = maxf(0, objects.q_mat.flash - dt * 4.0)
	objects.s31_shred.amount = age
	# Sliding desk edge right before shredder pit
	if not slide_done and p.x >= 1765.0:
		slide_done = true
		GameFX.play(self, "pothole_shift", -4)
		GameFX.burst_dust(self, Vector2(1830, 584), Decor.CREAM, 8, 4)
	if slide_done:
		planks.s31_slide_deck.position.x = move_toward(planks.s31_slide_deck.position.x, 1700.0, 260.0 * dt)
	objects.token_gate.amount = move_toward(objects.token_gate.amount, 0.0 if token_unlocked else 1.0, dt * 4.0)
	objects.token_gate.state = 0 if token_unlocked else 2
	_block_gate(p, 1560.0, token_unlocked, "Not your turn!", "t1_b")
	if token_unlocked and p.x >= 1650.0 and player.is_on_floor():
		_save(1660, 584)

func _s32(p: Vector2, dt: float) -> void:
	objects.copier.amount = age
	objects.copier.flash = maxf(0, objects.copier.flash - dt * 3.0)
	if not copy_active and p.x >= 570.0:
		copy_active = true
		objects.copier.flash = 0.35
		_notify_player("COPIED!")
		GameFX.play(self, "camera", -4)
		GameFX.burst_dust(self, Vector2(600, 520), Decor.PAPER, 10, 5)
		copy_history.clear()
	var clone_x := -999.0
	if copy_active:
		copy_history.append([p, player.sprite.region_rect, player.sprite.flip_h])
		if copy_history.size() > 95:
			var past: Array = copy_history.pop_front()
			var cp: Vector2 = past[0]
			clone_x = cp.x
			copy_sprite.position = cp + Vector2(0, -past[1].size.y * 0.3)
			copy_sprite.region_rect = past[1]
			copy_sprite.flip_h = past[2]
			copy_sprite.show()
	var a_on := absf(p.x - 1000.0) < 66.0 or (clone_x > 0 and absf(clone_x - 1000.0) < 66.0)
	var b_on := absf(p.x - 1520.0) < 66.0 or (clone_x > 0 and absf(clone_x - 1520.0) < 66.0)
	objects.plate_a.state = 1 if a_on else 0
	objects.plate_b.state = 1 if b_on else 0
	if a_on and b_on and not gate_32_open:
		gate_32_open = true
		objects.copy_sign.text = "A ✓  B ✓"
		objects.copy_bulbs.changed = true
		GameFX.play(self, "checkpoint", -4)
		_notify_player("COPIED! OPEN!")
	objects.copy_bulbs.state = 2 if gate_32_open else int(a_on) + int(b_on)
	objects.copy_bulbs.queue_redraw()
	objects.copy_gate.amount = move_toward(objects.copy_gate.amount, 0.0 if gate_32_open else 1.0, dt * 4.0)
	objects.copy_gate.state = 0 if gate_32_open else 2
	_block_gate(p, 1940.0, gate_32_open, "Need a hand!", "c32_b")

func _s33(p: Vector2) -> void:
	objects.s33_pit.amount = age
	_try_drop_brick(p, 520.0, 880.0, brick_nodes, bridge_segs, false)
	if bricks_dropped == 5 and p.x >= 1450.0 and player.is_on_floor():
		_save(1470, 584)

func _s34(p: Vector2, dt: float) -> void:
	if p.x < 350.0:
		objects.wall_cover.hide()
	if not ups_on and absf(p.x - 140.0) < 56.0 and p.y > 550.0:
		ups_on = true
		objects.ups_pad.state = 1
		objects.power_line.color = Decor.GREEN
		objects.srv_sign.text = "SERVER: OK ✓"
		GameFX.play(self, "checkpoint", -4)
		_notify_player("POWER ON!")
	if absf(p.x - 300.0) < 48.0 and p.y > 550.0 and _once("rst_gag"):
		_notify_player("Blue screen!")
		GameFX.play(self, "zap", -6)
	objects.srv_gate.amount = move_toward(objects.srv_gate.amount, 0.0 if ups_on else 1.0, dt * 4.0)
	objects.srv_gate.state = 0 if ups_on else 2
	_block_gate(p, 1760.0, ups_on, "No power!", "srv_b")

func _tick_files(p: Vector2, list: Array[Dictionary], bin_x: float, gate_x: float, target: int, bar: Prop, sign_lbl: Label, gate_obj: Prop, is_second: bool, dt: float) -> void:
	for f in list:
		if not f.taken and absf(p.x - f.x) < 42.0 and p.y > 520.0:
			f.taken = true
			f.node.hide()
			carry_weight += int(f.w)
			_pop_badge(p + Vector2(0, -108), "+%d FILE" % f.w, Decor.GOLD)
			GameFX.play(self, "ticket", -6)
	if carry_weight > 0 and bin_cooldown <= 0.0 and absf(p.x - bin_x) < 48.0 and p.y > 540.0:
		carry_weight -= 1
		bin_cooldown = 0.65
		_pop_badge(p + Vector2(0, -108), "−1 FILE", Decor.PINK)
		GameFX.play(self, "tap", -5)
	var is_open: bool = (scale2_open if is_second else scale_open)
	if carry_weight == target and absf(p.x - (gate_x - 160.0)) < 160.0 and not is_open:
		if is_second:
			scale2_open = true
		else:
			scale_open = true
		is_open = true
		bar.changed = true
		GameFX.play(self, "checkpoint", -4)
		_notify_player("BALANCED!")
	bar.state = carry_weight
	bar.queue_redraw()
	sign_lbl.text = "WEIGHT: %d / %d" % [carry_weight, target] + (" ✓" if is_open else "")
	gate_obj.amount = move_toward(gate_obj.amount, 0.0 if is_open else 1.0, dt * 4.0)
	gate_obj.state = 0 if is_open else 2
	_block_gate(p, gate_x, is_open, "Too heavy!" if carry_weight > target else "Need %d!" % target, "wt_b_%s" % is_second)

func _s35(p: Vector2, dt: float) -> void:
	_tick_files(p, files_data, 1390.0, 1900.0, 2, objects.wt_bar, objects.wt_sign, objects.wt_gate, false, dt)

func _tick_quiet(p: Vector2, bar: Prop, sign_lbl: Label, gate_obj: Prop, gx: float, is_second: bool, dt: float, reset_x: float) -> void:
	var is_open: bool = (quiet2_open if is_second else quiet_open)
	if sound.muted:
		noise_db = 0.0
		bar.state = 1
		sign_lbl.text = "MUTED ✓"
		if not is_open:
			if is_second:
				quiet2_open = true
			else:
				quiet_open = true
			is_open = true
			_notify_player("Smart move!")
	else:
		bar.state = 0
		var loud := absf(player.velocity.x) > 180.0
		var extra := 0.0
		if is_second:
			var le := float(court_start + 300)
			if (p.x > le + 420.0 and p.x < le + 560.0) or (p.x > le + 860.0 and p.x < le + 1000.0):
				extra = 28.0
		noise_db = clampf(noise_db + ((38.0 + extra) if loud else -75.0) * dt, 0.0, 100.0)
		bar.amount = noise_db
		sign_lbl.text = "NOISE: %d dB" % roundi(noise_db)
		if noise_db >= 100.0 and not is_open:
			noise_db = 0.0
			player.position = Vector2(reset_x, 584)
			_notify_player("Shhh! Wake up!")
			GameFX.play(self, "slap_thud", -4)
			return
	if not is_open and p.x >= gx - 130.0:
		if is_second:
			quiet2_open = true
		else:
			quiet_open = true
		is_open = true
		GameFX.play(self, "checkpoint", -4)
	gate_obj.amount = move_toward(gate_obj.amount, 0.0 if is_open else 1.0, dt * 4.0)
	gate_obj.state = 0 if is_open else 2
	_block_gate(p, gx, is_open, "Shhh! Key first!", "q_b_%s" % is_second)

func _s36(p: Vector2, dt: float) -> void:
	_tick_quiet(p, objects.db_bar, objects.db_sign, objects.q_gate, 1940.0, false, dt, 210.0)

func _s37(p: Vector2, dt: float) -> void:
	objects.s_kettle.amount = age
	if not steam_revealed and p.x >= 560.0 and p.x <= 780.0:
		steam_revealed = true
		objects.s_kettle.state = 1
		for i in 3:
			objects["pst_%d" % i].amount = 1.0
		GameFX.play(self, "spray", -5)
		_notify_player("STEAM REVEAL!")
	var bell_cols := [1, 2, 0]
	for i in 3:
		var b: Prop = objects["bell_%d" % i]
		b.flash = maxf(0, b.flash - dt * 5.0)
		if not bell_open and player.velocity.y < 0 and absf(p.x - b.position.x) < 34.0 and p.y - 76.0 <= 496.0 and p.y - 76.0 >= 455.0 and not flags.has("b1_%d" % i):
			flags["b1_%d" % i] = true
			b.flash = 1.0
			if bell_cols[i] == bell_step:
				bell_step += 1
				GameFX.play(self, "phatak_ding", -5, 0.9 + bell_step * 0.1)
				if bell_step == 3:
					bell_open = true
					objects.chai_bulbs.changed = true
					objects.chai_sign.text = "CHAI ✓"
					GameFX.play(self, "checkpoint", -4)
			else:
				bell_step = 0
				_notify_player("Wrong chai order!")
				GameFX.play(self, "boing", -6)
		elif player.is_on_floor():
			flags.erase("b1_%d" % i)
	objects.chai_bulbs.state = 3 if bell_open else bell_step
	objects.chai_bulbs.queue_redraw()
	objects.chai_gate.amount = move_toward(objects.chai_gate.amount, 0.0 if bell_open else 1.0, dt * 4.0)
	objects.chai_gate.state = 0 if bell_open else 2
	_block_gate(p, 2240.0, bell_open, "Ring the bells!", "ch_b")

func _s38(p: Vector2, dt: float) -> void:
	objects.clk_minus.flash = maxf(0, objects.clk_minus.flash - dt * 5.0)
	objects.clk_plus.flash = maxf(0, objects.clk_plus.flash - dt * 5.0)
	if player.velocity.y < 0 and p.y - 76.0 <= 502.0:
		if absf(p.x - objects.clk_minus.position.x) < 44.0 and _once("cm_hit"):
			objects.clk_minus.flash = 1.0
			clock_mins -= 1
			GameFX.play(self, "phatak_ding", -5)
			if clock_mins <= -1:
				clock_mins = -1
				clock_open = true
				clock_time = 10.5
				_notify_player("1:59 PM! GO!")
		elif absf(p.x - objects.clk_plus.position.x) < 44.0 and _once("cp_hit"):
			objects.clk_plus.flash = 1.0
			clock_mins = 1
			clock_open = false
			clock_time = -1.0
			_notify_player("Late again!")
			GameFX.play(self, "boing", -5)
	elif player.is_on_floor():
		flags.erase("cm_hit")
		flags.erase("cp_hit")
	if clock_open and p.x < 2040.0:
		clock_time -= dt
		objects.clk_sign.text = "1:59 PM  (%.1fs)" % maxf(0, clock_time)
		if clock_time <= 0.0:
			clock_open = false
			clock_mins = 0
			objects.clk_sign.text = "2:00 PM · LOCKED"
	elif clock_open:
		objects.clk_sign.text = "1:59 PM ✓"
	elif clock_mins == 1:
		objects.clk_sign.text = "2:01 PM · LATE!"
	objects.clk_gate.amount = move_toward(objects.clk_gate.amount, 0.0 if clock_open else 1.0, dt * 4.0)
	objects.clk_gate.state = 0 if clock_open else 2
	_block_gate(p, 1980.0, clock_open, "2:00 PM! Lunch!", "ck_b")

func _s39(p: Vector2, dt: float) -> void:
	var target_seq := [1, 0, 2]
	var pad_cols := [0, 2, 1]
	var active_pad := -1
	for i in 3:
		var pad: Prop = objects["fpad_%d" % i]
		if absf(p.x - pad.position.x) < 52.0 and p.y > 550.0:
			pad.state = 1
			active_pad = i
		else:
			pad.state = 0
	if active_pad != last_pad and active_pad >= 0 and not folder_open:
		if pad_cols[active_pad] == target_seq[folder_step]:
			folder_step += 1
			GameFX.play(self, "phatak_ding", -5, 0.9 + folder_step * 0.1)
			if folder_step == 3:
				folder_open = true
				objects.fld_bulbs.changed = true
				objects.fld_sign.text = "ORDER ✓"
				GameFX.play(self, "checkpoint", -4)
		else:
			folder_step = 0
			_notify_player("Order galat!")
			GameFX.play(self, "boing", -6)
	last_pad = active_pad
	objects.fld_bulbs.state = 3 if folder_open else folder_step
	objects.fld_bulbs.queue_redraw()
	objects.fld_gate.amount = move_toward(objects.fld_gate.amount, 0.0 if folder_open else 1.0, dt * 4.0)
	objects.fld_gate.state = 0 if folder_open else 2
	_block_gate(p, 2180.0, folder_open, "Check wall order!", "fl_b")

func _s40(p: Vector2, dt: float) -> void:
	if pose_required:
		if absf(p.x - 540.0) <= 108.0 and p.y < 177.0:
			message.hide()
			GameFX.play(self, "slap_thud", -3)
			GameFX.burst_dust(self, p, Decor.PINK, 26, 6)
			player.begin_door_entry(p + Vector2(0, 18))
		return
	objects.s40_pit.amount = age
	objects.q_mat.flash = maxf(0, objects.q_mat.flash - dt * 4.0)
	objects.token_gate.amount = move_toward(objects.token_gate.amount, 0.0 if token_unlocked else 1.0, dt * 4.0)
	objects.token_gate.state = 0 if token_unlocked else 2
	_block_gate(p, 980.0, token_unlocked, "Token 2!", "t40_b")
	_try_drop_brick(p, 1040.0, 1340.0, brick_nodes, bridge_segs, false)

func _tick_court(p: Vector2, dt: float) -> void:
	player.position.x = maxf(p.x, court_door + 38)
	var grounded := bool(player.is_on_floor())
	if street_number == 40 and not recovered and (p.x >= court_exit - 110 or flags.has("celebrate")):
		_runaway_stamp(p, dt)
		return
	for key in centres:
		var c: int = centres[key]
		var le := float(c - ANNEXES[street_number - 31][0] / 2)
		if p.x > le + 1700 and c + 1200 < court_exit and grounded and absf(p.y - 584) < 5 and le + 1600 > player.spawn.x:
			_save(int(le + 1600), 584)
		match key:
			"token_down":
				objects.minus_mat.flash = maxf(0, objects.minus_mat.flash - dt * 4.0)
				objects.plus_mat.flash = maxf(0, objects.plus_mat.flash - dt * 4.0)
				objects.t2_gate.amount = move_toward(objects.t2_gate.amount, 0.0 if token2_unlocked else 1.0, dt * 4.0)
				objects.t2_gate.state = 0 if token2_unlocked else 2
				_block_gate(p, le + 1240.0, token2_unlocked, "Wrong token!", "t2_b")
			"duplex", "duplex_40":
				var is_32 := street_number == 32
				var mx := le + (520.0 if is_32 else 540.0)
				var gx := le + (1220.0 if is_32 else 1360.0)
				objects.dup_shred.amount = age
				objects.duplex_copier.amount = age
				objects.duplex_copier.flash = maxf(0, objects.duplex_copier.flash - dt * 3.0)
				if is_32:
					if not exit_fled and p.x >= le + 1410.0:
						exit_fled = true
						if door_wheels: door_wheels.show()
						_pop_badge(Vector2(exit_home_x, 420), "LATER!", Decor.GOLD)
						GameFX.play(self, "skid", -4)
					if exit_fled:
						var target_x := exit_home_x + 200.0
						court_exit = roundi(move_toward(float(court_exit), target_x, 340.0 * dt))
						objects.court_arch.position.x = float(court_exit)
				if not duplex_active and p.x >= mx - 40.0 and p.x <= le + 1450.0:
					duplex_active = true
					objects.duplex_copier.flash = 0.35
					GameFX.play(self, "camera", -4)
					_notify_player("BACK SIDE!")
				var dx := -999.0
				if duplex_active and p.x >= le and p.x <= le + 1450.0:
					dx = mx * 2.0 - p.x
					copy_sprite.position = Vector2(dx, p.y - player.sprite.region_rect.size.y * 0.3)
					copy_sprite.region_rect = player.sprite.region_rect
					copy_sprite.flip_h = not player.sprite.flip_h
					copy_sprite.show()
				var da := absf(p.x - (mx - 320.0)) < 66.0 or (dx > 0 and absf(dx - (mx - 320.0)) < 66.0)
				var db := absf(p.x - (mx + 320.0)) < 66.0 or (dx > 0 and absf(dx - (mx + 320.0)) < 66.0)
				objects.d_plate_a.state = 1 if da else 0
				objects.d_plate_b.state = 1 if db else 0
				if da and db and not duplex_open:
					duplex_open = true
					objects.dup_sign.text = "A ✓  B ✓"
					objects.dup_bulbs.changed = true
					GameFX.play(self, "checkpoint", -4)
					_notify_player("DUPLEX OPEN!")
				objects.dup_bulbs.state = 2 if duplex_open else int(da) + int(db)
				objects.dup_bulbs.queue_redraw()
				objects.dup_gate.amount = move_toward(objects.dup_gate.amount, 0.0 if duplex_open else 1.0, dt * 4.0)
				objects.dup_gate.state = 0 if duplex_open else 2
				_block_gate(p, gx, duplex_open, "Match A + B!", "dp_b")
			"bridge_2":
				objects.s33_pit2.amount = age
				_try_drop_brick(p, le + 390.0, le + 720.0, brick2_nodes, bridge2_segs, true)
			"relay":
				objects.s34_pit.amount = age
				if absf(p.x - (le + 340.0)) < 54.0 and p.y > 550.0 and not relay_open:
					objects.rel_a.state = 1
					if relay_timer < 0.0:
						relay_timer = 7.5
						GameFX.play(self, "tap", -4)
				if relay_timer > 0.0 and not relay_open:
					relay_timer -= dt
					objects.rel_sign.text = "FUSE: %.1fs" % maxf(0, relay_timer)
					if absf(p.x - (le + 1140.0)) < 56.0 and p.y > 550.0:
						relay_open = true
						objects.rel_b.state = 1
						objects.rel_sign.text = "LINKED ✓"
						GameFX.play(self, "checkpoint", -4)
					elif relay_timer <= 0.0:
						relay_timer = -1.0
						objects.rel_a.state = 0
						objects.rel_sign.text = "FUSE: OFF"
						_notify_player("Timed out!")
				objects.rel_gate.amount = move_toward(objects.rel_gate.amount, 0.0 if relay_open else 1.0, dt * 4.0)
				objects.rel_gate.state = 0 if relay_open else 2
				_block_gate(p, le + 1600.0, relay_open, "Link both ends!", "rl_b")
			"scale_2":
				objects.s35_pit.amount = age
				_tick_files(p, files2_data, le + 680.0, le + 1660.0, 1, objects.wt2_bar, objects.wt2_sign, objects.wt2_gate, true, dt)
			"quiet_2":
				_tick_quiet(p, objects.db2_bar, objects.db2_sign, objects.q2_gate, le + 1580.0, true, dt, le + 80.0)
			"steam_rev":
				objects.s37_pit.amount = age
				objects.s_kettle2.amount = age
				if not steam2_revealed and p.x >= le + 160.0 and p.x <= le + 360.0:
					steam2_revealed = true
					objects.s_kettle2.state = 1
					for i in 3:
						objects["pst2_%d" % i].amount = 1.0
					GameFX.play(self, "spray", -5)
				for i in 3:
					var b: Prop = objects["bell2_%d" % i]
					b.flash = maxf(0, b.flash - dt * 5.0)
					if not bell2_open and player.velocity.y < 0 and absf(p.x - b.position.x) < 34.0 and p.y - 76.0 <= 496.0 and p.y - 76.0 >= 455.0 and not flags.has("b2_%d" % i):
						flags["b2_%d" % i] = true
						b.flash = 1.0
						if i == [0, 2, 1][bell2_step]:
							bell2_step += 1
							GameFX.play(self, "phatak_ding", -5, 0.9 + bell2_step * 0.1)
							if bell2_step == 3:
								bell2_open = true
								objects.chai2_bulbs.changed = true
								GameFX.play(self, "checkpoint", -4)
						else:
							bell2_step = 0
							_notify_player("Backwards order!")
							GameFX.play(self, "boing", -6)
					elif grounded:
						flags.erase("b2_%d" % i)
				objects.chai2_bulbs.state = 3 if bell2_open else bell2_step
				objects.chai2_bulbs.queue_redraw()
				objects.chai2_gate.amount = move_toward(objects.chai2_gate.amount, 0.0 if bell2_open else 1.0, dt * 4.0)
				objects.chai2_gate.state = 0 if bell2_open else 2
				_block_gate(p, le + 1540.0, bell2_open, "Ring in reverse!", "ch2_b")
			"moon_lift":
				if not elev_done:
					var on_lift := grounded and p.x >= le + 400.0 and p.x <= le + 700.0 and absf(p.y - planks.moon_deck.position.y) < 8
					if on_lift:
						var dy := -165.0 * dt if player.sprite.flip_h else 65.0 * dt
						var next_y := clampf(planks.moon_deck.position.y + dy, 350.0, 584.0)
						player.position.y += next_y - planks.moon_deck.position.y
						planks.moon_deck.position.y = next_y
						if next_y <= 351.0:
							elev_done = true
							objects.elev_sign.text = "FLOOR 2 ✓"
							GameFX.play(self, "checkpoint", -4)
			"shy_door", "shy_40":
				var dx := le + 1240.0
				var near := p.x >= le + 680.0 and p.x <= dx + 140.0
				var away := player.sprite.flip_h
				if near and not shy_latched:
					objects.eye_sign.state = 1 if away else 0
					var speed := 1.45 if away else -(1.32 if rematch.has(key) else 1.02)
					shy_open_amt = clampf(shy_open_amt + speed * dt, 0.0, 1.0)
					if p.x >= dx + 10.0:
						shy_latched = true
						shy_open_amt = 1.0
				elif shy_latched:
					shy_open_amt = 1.0
				objects.shy_gate.amount = 1.0 - shy_open_amt
				objects.shy_gate.state = 0 if shy_open_amt > 0.72 else 2
				_block_gate(p, dx, shy_open_amt > 0.72, "Don't look!", "sh_b")
			"clock_40":
				objects.c40_minus.flash = maxf(0, objects.c40_minus.flash - dt * 5.0)
				if player.velocity.y < 0 and p.y - 76.0 <= 502.0 and absf(p.x - objects.c40_minus.position.x) < 44.0 and _once("c40_hit"):
					objects.c40_minus.flash = 1.0
					clock40_open = true
					clock40_time = 11.5
					GameFX.play(self, "phatak_ding", -5)
					_notify_player("1:59 PM! GO!")
				elif grounded:
					flags.erase("c40_hit")
				if clock40_open and p.x < le + 1380.0:
					clock40_time -= dt
					objects.c40_sign.text = "1:59 PM (%.1fs)" % maxf(0, clock40_time)
					if clock40_time <= 0.0:
						clock40_open = false
						objects.c40_sign.text = "2:00 PM · LOCKED"
				elif clock40_open:
					objects.c40_sign.text = "1:59 PM ✓"
				objects.c40_gate.amount = move_toward(objects.c40_gate.amount, 0.0 if clock40_open else 1.0, dt * 4.0)
				objects.c40_gate.state = 0 if clock40_open else 2
				_block_gate(p, le + 1320.0, clock40_open, "2:00 PM! Lunch!", "c40_b")
	if grounded and (absf(p.x - court_exit) < 52 or (p.x >= court_exit - 52 and (street_number < 40 or recovered))) and (absf(p.y - 584) < 8 or (street_number == 38 and absf(p.y - 350) < 8)):
		if street_number == 40 and not recovered:
			return
		if street_number != 40:
			player.begin_door_entry(Vector2(court_exit, p.y - 25))
			return
		court_done = true
		in_court = false
		world_width = aisle
		player.level_width = aisle
		_enable("balcony", true)
		objects.real_form.show()
		objects.desk_stamp.show()
		_save(181, 232)
		player.position = player.spawn
		player.velocity = Vector2.ZERO
		_follow_camera(181)

func _runaway_stamp(p: Vector2, dt: float) -> void:
	if _once("celebrate"):
		objects.fake_banner.get_parent().show()
		_notify_player("APPROVED?")
		GameFX.confetti($TouchControls, 32)
		GameFX.play(self, "checkpoint", -4)
		_save(court_exit - 95, 584)
		last_spawn = player.spawn
		direction = -1
	var t := _clock("getaway", true, dt)
	fugitive.show()
	fugitive.amount = t
	fugitive.position.x = court_exit + 65 - 515 * smoothstep(0.37, 1.45, t)
	if t > 0.4 and _once("stamp_ran"):
		objects.fake_banner.text = "NO STAMP?!"
		_notify_player("STAMP!  ←")
		GameFX.play(self, "slap_thud", -4)
	if t > 1.22 and absf(p.x - fugitive.position.x) < 58 and p.y < 527:
		recovered = true
		fugitive.hide()
		prize.reparent(carrying, false)
		prize.position = Vector2(0, -12)
		carrying.show()
		direction = 1
		objects.fake_banner.get_parent().hide()
		_notify_player("DESK  →")
		GameFX.play(self, "ticket", -6)

func _clock(key: String, start: bool, delta: float) -> float:
	if not timers.has(key):
		if not start:
			return -1.0
		timers[key] = 0.0
	timers[key] += delta
	return timers[key]

func _once(key: String) -> bool:
	if flags.has(key):
		return false
	flags[key] = true
	return true

func _save(x: int, y: int) -> void:
	player.spawn = Vector2(x, y)

func _nearest_key(x: float) -> String:
	var pick := ""
	for key in centres:
		if pick == "" or absf(x - centres[key]) < absf(x - centres[pick]):
			pick = key
	return pick

func _on_fall() -> void:
	if not player.dying:
		_miss_trap(_nearest_key(player.position.x) if in_court else fall_key, "fall")

func _retry() -> void:
	_begin_retry()
	for key in retry_clues:
		rematch[key] = true
	_reset_room()
	player.respawn()
	player.sprite.flip_h = direction < 0
	_follow_camera(player.position.x)

func _show_helper(text: String) -> void:
	message.text = text
	helper_time = 2.2
	if in_court:
		message.position.y = 88
	elif street_number == 40 and court_done:
		message.position.y = 311
	message.show()

func _finish() -> void:
	_record_clear()
	var chapter := Chapters.chapter(street_number)
	if street_number < Chapters.BOOK[chapter].first + Chapters.CHAPTER_SIZE - 1:
		Chapters.play(self, street_number + 1)
		return
	GameFX.confetti($TouchControls, 80)
	var total := Chapters.count(records, "tickets", chapter)
	var title := "CHAPTER 4 CLEARED!" if Chapters.count(records, "best", chapter) == 10 else "PASSED!"
	_show_story(title, "Stamped right before lunch!\n%d / 10 bonus tickets punched" % total)
	var slip := Decor.new(Decor.Part.SLIP)
	slip.position = get_viewport_rect().size * 0.5 - Vector2(0, 236)
	slip.scale = Vector2.ONE * 0.85
	slip.rotation = -0.05
	story_layer.add_child(slip)
	message.text = "Swipe up or press Space for Chapter 5   •   Kati Patang"
	story_layer.tree_exited.connect(message.show)
