extends Node2D

signal caught

enum Phase { WAITING, WARNING, APPROACH, TURN, LEAVE, DONE }
const ROAD := 520.0
const AUTO_TEX = preload("res://assets/environments/street/props/city_auto.svg")
const GameFX = preload("res://scripts/game_fx.gd")
var road_y := ROAD
var bait_x := 2540.0
var stop_x := 2490.0
var start_x := 2960.0
var leave_x := 3720.0
var phase := Phase.WAITING
var timer := 0.0
var fake_departure := false
var fooled := false
var rematch := false
var vehicle := Area2D.new()
var art := Sprite2D.new()
var callout := Label.new()

func _ready() -> void:
	vehicle.collision_layer = 0
	vehicle.body_entered.connect(_contact)
	add_child(vehicle)
	art.texture = AUTO_TEX
	art.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	art.scale = Vector2.ONE * 0.90
	art.position.y = -art.texture.get_height() * 0.45 + 2.0
	GameFX.ground_shadow(vehicle, 66.0, 8.5, 0.0)
	vehicle.add_child(art)
	# The roof load extends beyond the player's jump height.
	for row in range(2):
		var crate := ColorRect.new()
		crate.position = Vector2(-49 + row * 9, -119 - row * 28)
		crate.size = Vector2(98 - row * 18, 29)
		crate.color = Color("#462b2b")
		vehicle.add_child(crate)
		var panel := ColorRect.new()
		panel.position = Vector2(3, 3)
		panel.size = crate.size - Vector2(6, 6)
		panel.color = Color("#d98643") if row == 0 else Color("#eab94a")
		crate.add_child(panel)
		for x in [12, int(panel.size.x) - 18]:
			var strap := ColorRect.new()
			strap.position.x = x
			strap.size = Vector2(6, panel.size.y)
			strap.color = Color("#644139")
			panel.add_child(strap)
	for box in [Rect2(-64, -87, 128, 87), Rect2(-40, -144, 80, 57)]:
		var shape := CollisionShape2D.new()
		var bounds := RectangleShape2D.new()
		bounds.size = box.size
		shape.shape = bounds
		shape.position = box.get_center()
		vehicle.add_child(shape)
	callout.position = Vector2(-110, -194)
	callout.size.x = 220
	callout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	callout.add_theme_font_size_override("font_size", 24)
	callout.add_theme_color_override("font_color", Color("#fff1ae"))
	callout.add_theme_color_override("font_outline_color", Color("#232332"))
	callout.add_theme_constant_override("outline_size", 7)
	vehicle.add_child(callout)
	reset()

func reset() -> void:
	phase = Phase.WAITING
	fooled = false
	vehicle.position = Vector2(start_x, road_y)
	vehicle.show()
	art.flip_h = false
	callout.text = ""

func update_driver(x: float, delta: float) -> void:
	timer -= delta
	match phase:
		Phase.WAITING:
			if x >= bait_x:
				phase = Phase.WARNING
				timer = .28 if rematch else .55
				callout.text = "BEEP BEEP!" if rematch else ""
				GameFX.play(self, "auto_horn", -2.5)
		Phase.WARNING:
			if timer <= 0:
				phase = Phase.APPROACH
				callout.text = ""
		Phase.APPROACH:
			vehicle.position.x = move_toward(vehicle.position.x, stop_x, 425 * delta)
			if vehicle.position.x <= stop_x:
				phase = Phase.TURN
				timer = 0.45
				callout.text = ""
		Phase.TURN:
			if timer <= 0:
				phase = Phase.LEAVE
				if (fake_departure or rematch) and not fooled:
					callout.text = "BYE!"
				art.flip_h = true
		Phase.LEAVE:
			vehicle.position.x += 540 * delta
			if (fake_departure or rematch) and not fooled and vehicle.position.x >= stop_x + (310 if rematch else 190):
				fooled = true
				phase = Phase.WARNING
				timer = .68 if rematch else .42
				callout.text = "EK MINUTE!"
				art.flip_h = false
				GameFX.play(self, "auto_horn", -2.5, 1.25)
			elif vehicle.position.x > leave_x:
				vehicle.hide()
				phase = Phase.DONE

func _contact(body: Node2D) -> void:
	if body is CharacterBody2D and phase != Phase.DONE:
		caught.emit()
