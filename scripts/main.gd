extends Node2D

const Player = preload("res://scripts/player.gd")
const SHEET = preload("res://assets/references/generated-street-spritesheet.png")
const ROAD := 520.0
const STREET_LENGTH := 3600.0
const GAPS := [Vector2(495, 655), Vector2(1490, 1660), Vector2(2540, 2730)]
# Each gap keeps its own timing across retries so players can learn it.
const TRAP_RULES := [
	{"lead": 145.0, "delay": 0.12, "step_trigger": false},
	{"lead": 0.0, "delay": 0.28, "step_trigger": true},
	{"lead": 35.0, "delay": 0.06, "step_trigger": false}
]
var player := Player.new()
var attempt := 1
var traps: Array[Dictionary] = []
var camera := Camera2D.new()
var attempt_label: Label

@onready var message: Label = $TouchControls/Message

func _ready() -> void:
	var backdrop := CanvasLayer.new()
	backdrop.layer = -1
	add_child(backdrop)
	var sky := Sprite2D.new()
	sky.texture = preload("res://assets/environments/street/street-background-concept.png")
	sky.centered = false
	sky.scale = Vector2(1280, 1040) / sky.texture.get_size()
	backdrop.add_child(sky)
	# Crop source-image plinths and transparent padding. Anchor visible bases to the road.
	_grounded_prop("res://assets/environments/street/streetlight-grounded.png", 994, 1.24)
	_prop(Rect2(1200, 780, 305, 215), 1130, 0.7, ROAD + 10)
	_grounded_prop("res://assets/environments/street/tree-grounded.png", 2190, 1.1, 8.0)
	_prop(Rect2(308,760,240,226), 154, 1.12, ROAD + 2)
	for x in [1960, 3010]:
		_grounded_prop("res://assets/environments/street/streetlight-grounded.png", x, 1.24)
	_label("CHAI STALL", 85, 277, 138, 20)
	_prop(Rect2(80,760,160,226), 3505, 0.94, ROAD + 2)
	_label("EXIT", 3450, 321, 110, 23)
	var road_start := 0.0
	for gap in GAPS:
		_ground(road_start, gap.x - road_start)
		_build_trap(gap)
		road_start = gap.y
	_ground(road_start, STREET_LENGTH - road_start)

	_label("STREET 01", 20, 22, 176, 26, Color.WHITE).reparent($TouchControls, false)
	attempt_label = _label("Attempt 1", 1070, 20, 175, 24)
	attempt_label.reparent($TouchControls, false)
	message.add_theme_color_override("font_color", Color("#242535"))
	message.text = "Cross the road and reach the exit."
	if not OS.has_feature("mobile"):
		_label("A / D or arrows to move     •     Space to jump", 300, 660, 680, 19, Color.WHITE).reparent($TouchControls, false)
	player.position = Vector2(340, ROAD)
	player.fell.connect(_retry)
	player.exited.connect(_finish)
	player.level_width = STREET_LENGTH
	player.exit_x = STREET_LENGTH - 120
	add_child(player)
	camera.position = Vector2(640, 360)
	add_child(camera)

func _build_trap(gap: Vector2) -> void:
	_rect(gap.x, ROAD, gap.y - gap.x, 200, Color("#191923"))
	_prop(Rect2(1266,565,221,138), (gap.x + gap.y) / 2, 0.72, ROAD + 95)
	var cover := Node2D.new()
	add_child(cover)
	var collision := _ground(gap.x, gap.y - gap.x, cover)
	var crack := Line2D.new()
	crack.points = PackedVector2Array([
		Vector2(gap.x + 8, ROAD + 1), Vector2(gap.x + 16, ROAD + 8),
		Vector2(gap.x + 11, ROAD + 13), Vector2(gap.x + 26, ROAD + 22)
	])
	crack.width = 4
	crack.default_color = Color("#602a34")
	cover.add_child(crack)
	crack.hide()
	var rule: Dictionary = TRAP_RULES[traps.size()]
	traps.append({"cover": cover, "collision": collision, "crack": crack,
		"trigger": gap.x - rule.lead, "right": gap.y,
		"delay": rule.delay, "step_trigger": rule.step_trigger,
		"warning": -1.0, "seen": false})

func _physics_process(delta: float) -> void:
	camera.position.x = clampf(player.position.x + 180, 640, STREET_LENGTH - 640)
	for trap in traps:
		if not trap.cover.visible:
			continue
		if trap.warning < 0.0:
			var in_range: bool = player.position.x >= trap.trigger and player.position.x < trap.right
			var stepped_on: bool = player.is_on_floor() and absf(player.position.y - ROAD) < 2.0
			if in_range and (not trap.step_trigger or stepped_on):
				trap.warning = trap.delay
				trap.crack.show()
				trap.seen = true
				if trap.step_trigger:
					message.text = "The road is cracking! Jump!"
			continue
		trap.warning -= delta
		if trap.warning <= 0.0:
			trap.cover.hide()
			trap.collision.set_deferred("disabled", true)
			message.text = "Arre! Jump over the gap."

func _ground(x: float, width: float, parent: Node2D = null) -> CollisionShape2D:
	if parent == null:
		parent = self
	var body := StaticBody2D.new()
	var collision := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(width, 200)
	collision.shape = bounds
	body.position = Vector2(x + width / 2, ROAD + 100)
	body.add_child(collision)
	parent.add_child(body)
	_rect(x, ROAD, width, 200, Color("#303842"), parent)
	var stripe_start := int(x) - int(x) % 32
	for stripe_x in range(stripe_start, int(x + width), 32):
		var left := maxf(x, stripe_x)
		var right := minf(x + width, stripe_x + 32)
		var color := Color("#f7c248") if stripe_x % 64 == 0 else Color("#202630")
		_rect(left, ROAD, right - left, 18, color, parent)
	return collision

func _prop(region: Rect2, x: float, factor: float, bottom := ROAD) -> void:
	var prop := Sprite2D.new()
	prop.texture = SHEET
	prop.region_enabled = true
	prop.region_rect = region
	prop.region_filter_clip_enabled = true
	prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.scale = Vector2.ONE * factor
	prop.position = Vector2(x, bottom - region.size.y * factor / 2)
	add_child(prop)

func _grounded_prop(path: String, x: float, factor: float, road_overlap := 0.0) -> void:
	var prop := Sprite2D.new()
	prop.texture = load(path)
	if path.contains("streetlight"):
		prop.z_index = 1
	prop.centered = false
	prop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	prop.scale = Vector2.ONE * factor
	prop.position = Vector2(x - prop.texture.get_width() * factor / 2.0, ROAD - prop.texture.get_height() * factor + road_overlap)
	add_child(prop)

func _rect(x: float, y: float, w: float, h: float, color: Color, parent: Node2D = null) -> void:
	var rect := ColorRect.new()
	rect.position = Vector2(x,y)
	rect.size = Vector2(w,h)
	rect.color = color
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if parent == null:
		parent = self
	parent.add_child(rect)

func _label(title: String, x: float, y: float, width: float, font_size: int, tint := Color("#19242c")) -> Label:
	var label := Label.new()
	label.text = title
	label.position = Vector2(x,y)
	label.size.x = width
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", tint)
	add_child(label)
	return label

func _retry() -> void:
	attempt += 1
	attempt_label.text = "Attempt %d" % attempt
	for trap in traps:
		trap.warning = -1.0
		trap.collision.set_deferred("disabled", false)
		trap.cover.show()
		trap.crack.visible = trap.seen
	player.respawn()
	message.text = "Watch the crack. Run and jump near the edge."

func _finish() -> void:
	message.text = "Street cleared! Press jump to play again."
