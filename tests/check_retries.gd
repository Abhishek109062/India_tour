extends SceneTree

const Hazard = preload("res://scripts/street_hazard.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(condition: bool, detail: String) -> void:
	if not condition:
		push_error(detail)
		failures += 1
	else:
		print("PASS  ", detail)

func _touch(index: int, pos: Vector2, held: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = pos
	event.pressed = held
	root.push_input(event, true)

func _drag(index: int, pos: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = pos
	root.push_input(event, true)

func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.save_records = false
	game.records.clear()
	for i in range(5): await physics_frame
	var view := root.get_visible_rect().size
	var controls = game.get_node("TouchControls")
	var start_x: float = game.player.position.x
	for down in [true, false]:
		var mouse := InputEventMouseButton.new()
		mouse.position = view * Vector2(.8, .3)
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = down
		root.push_input(mouse, true)
	for i in 3: await physics_frame
	_check(game.player.position.x == start_x, "Clicking away from the joystick does not steer")
	_touch(0, view * Vector2(.3,.3), true)
	_check(controls.axis == 0, "A screen tap cannot start a run")
	_touch(0, view * Vector2(.3,.3), false)
	_check(game.sky_sprite.scale.x * game.sky_sprite.texture.get_width() >= view.x + 220, "Sky covers the full view and camera travel")
	_check(is_equal_approx(game.camera.position.x, minf(900,view.x * .5)), "Camera at spawn fits the screen width")
	_check(not controls.has_node("Left") and not controls.has_node("Right") and not controls.has_node("Jump"), "No fixed action buttons")
	var center: Vector2 = controls.stick.position
	var left := center - Vector2(60,0)
	var right := center + Vector2(60,0)
	var pause: Vector2 = game.pause_button.get_global_rect().get_center()
	_touch(2,pause,true)
	_check(controls.contacts.is_empty() and controls.axis == 0, "Pause never steers")
	_touch(2,pause,false)
	_check(game.pause_open, "Tapping pause opens the menu")
	if game.pause_open:
		game._toggle_pause()
		await process_frame
	_touch(0,center,true)
	_drag(0,center + Vector2(6,0))
	_check(controls.axis == 0, "Joystick ignores centre drift")
	_drag(0,center - Vector2(23,0))
	_check(controls.axis < 0 and controls.axis > -1, "Partial deflection walks")
	_drag(0,left)
	_check(controls.axis == -1, "Full left deflection runs")
	_drag(0,right)
	_check(controls.axis == 1, "Dragging across the joystick turns around")
	_touch(0,right,false)
	_check(controls.axis == 0, "Lifting recentres the joystick")
	_touch(0,right,true)
	_check(controls.axis == 1, "The outer ring can initiate a run")
	_drag(0,right-Vector2(0,20))
	_check(not controls.jump_pending, "Thumb noise does not jump")
	_drag(0,right-Vector2(0,70))
	_check(controls.jump_pending, "One thumb can jump while steering")
	for i in range(5): await physics_frame
	_check(game.player.position.x > 340 and game.player.position.y < 575, "Simulated swipe moves player up and right")
	_drag(0,right-Vector2(0,155))
	_check(not controls.jump_pending, "Continuing one stroke cannot jump twice")
	_drag(0,right)
	_drag(0,right-Vector2(0,82))
	_check(controls.jump_pending, "Lowering the thumb lets it swipe up again")
	_touch(0,right-Vector2(0,82),false)
	for i in range(65): await physics_frame
	_touch(0,right,true)
	_touch(1,Vector2(170,400),true)
	_check(controls.axis == 1, "Second finger cannot steal steering")
	_touch(1,Vector2(170,320),false)
	for i in range(4): await physics_frame
	_check(game.player.velocity.y < 0 and controls.axis == 1, "Second finger flick between frames still jumps")
	_check(not game.player.wants_jump(), "Jump action releases while movement continues")
	game._toggle_pause()
	var pos: Vector2 = game.player.position
	for i in range(6): await physics_frame
	_check(game.player.position == pos and controls.axis == 0, "Pause holds position and releases touch")
	game.browser.screen.find_child("Tests", true, false).pressed.emit()
	game.browser.screen.get_node("Switch").pressed.emit()
	await process_frame
	_check(game.browser.chapter == 1 and game.browser.stops.size() == 10, "Chapter switch lists ten railway stages")
	var last = game.browser.stops[9]
	_check(last.text.begins_with("20") and last.get_rect().end.y <= game.browser.screen.size.y, "Stage 20 is visible in the menu")
	game.browser.screen.get_node("Switch").pressed.emit()
	await process_frame
	_check(game.browser.chapter == 2 and game.browser.stops[9].text.begins_with("30"), "Test grid includes wedding finale")
	game.browser.screen.get_node("Switch").pressed.emit()
	await process_frame
	_check(game.browser.chapter == 3 and game.browser.stops[9].text.begins_with("40"), "Test grid includes office finale")
	for extra in range(4, load("res://scripts/chapters.gd").BOOK.size() + 1):
		game.browser.screen.get_node("Switch").pressed.emit()
		await process_frame
	_check(game.browser.chapter == 0 and game.browser.stops.size() == 10, "Return to ten streets while still paused")
	_touch(0, right, false)
	game._toggle_pause()
	# No jump on landing. A real fall should reveal only the failed patch.
	Input.action_press("move_right")
	for i in range(260):
		await physics_frame
		if game.attempt == 2: break
	Input.action_release("move_right")
	_check(game.attempt == 2 and game.traps[0].crack.visible and game.message.visible, "Pit fall shows clue on retry")
	_check(game.message.position.y > game.pause_button.get_rect().end.y, "Hint clears the menu")
	_check(not game.punch.collected, "A fall never grants a ticket")
	game.attempt = 3
	game._record_clear()
	game.attempt = 4
	game._record_clear()
	_check(game.records.get_value("best", "1") == 3 and not game.records.has_section("tickets"), "Best score persists without a bonus")
	game.queue_free()
	await process_frame

	for number in [2,3,4,5,9,10]:
		var level = load("res://scenes/street_%02d.tscn" % number).instantiate()
		root.add_child(level)
		level.save_records = false
		for i in range(3): await physics_frame
		var trap: Hazard = level.prank
		var start := trap.position
		level.player.position = start
		level.player.spawn = start + Vector2(trap.direction * 170, 0)
		if number == 5: level.lower_street = true
		level.punch.collected = true
		for i in range(120):
			await physics_frame
			if level.attempt == 2: break
		_check(level.attempt == 2 and level.punch.collected and level.message.visible and trap.position == start and not trap.done,
			"Street %02d hazard kills, resets and preserves the punch" % number)
		_check(trap.rematch and level.retry_clues.has("prank") and level.retry_clues.prank.visible, "Street %02d rematch is tied to the failed obstacle" % number)
		level.queue_free()
		await process_frame

	var crossing = load("res://scenes/street_05.tscn").instantiate()
	root.add_child(crossing)
	crossing.save_records = false
	crossing.player.position = Vector2(1330, 300)
	for i in range(5): await physics_frame
	Input.action_press("move_right")
	for i in range(130):
		await physics_frame
		if crossing.attempt == 2: break
	Input.action_release("move_right")
	_check(crossing.toll_seen and crossing.attempt == 2 and crossing.player.spawn.x == 1330 and crossing.toll_sign.text == "JUMP!", "Toll trick leaves a checkpoint and clue")
	crossing.shutter_clock = 2.4
	crossing._update_shutter(0)
	_check(crossing.false_lift and crossing.shutter_2_lamp.color == Color("#ffbd40") and crossing.shutter_2.position.y + 55 > 632, "False lift stays amber and blocks walking")
	crossing.shutter_clock = 0.1
	crossing._update_shutter(0)
	_check(not crossing.false_lift and crossing.shutter_2_lamp.color == Color("#48c294") and crossing.shutter_2.position.y + 55 < 632, "Green lamp guarantees headroom")
	crossing.queue_free()
	await process_frame

	var station = load("res://scenes/street_09.tscn").instantiate()
	root.add_child(station)
	station.save_records = false
	station.gate_clock = 3.3
	station.player.position = Vector2(2240, 610)
	for i in range(10): await physics_frame
	_check(not station.player.dying, "Standing under a raised gate is safe")
	for i in range(30): await physics_frame
	_check(station.player.dying, "Closing gate catches an already-overlapping player")
	station.queue_free()
	await process_frame
	await _check_railway()
	# Let the audio thread drain accelerated test playback before shutdown.
	root.get_node("GameSound").stop_all()
	for i in range(60):
		OS.delay_msec(10)
		await process_frame
	quit(1 if failures else 0)

func _check_railway() -> void:
	for number in range(11, 21):
		var rail = load("res://scenes/rail_%02d.tscn" % number).instantiate()
		root.add_child(rail)
		rail.save_records = false
		for i in range(5): await physics_frame
		rail.punch.collected = true
		match number:
			11:
				var stick_left: Vector2 = rail.player.controls.stick.position - Vector2(56,0)
				_touch(0, stick_left, true)
				_check(rail.player.controls.axis == -1, "Railway uses the shared joystick")
				_touch(0, stick_left, false)
				rail.player.position = Vector2(760,440)
			12: rail._jump()
			13: rail.player.position = Vector2(1110,600)
			14: rail.player.position = Vector2(1060,470)
			15: rail.player.position = Vector2(1430,280)
			16: Input.action_press("move_right")
			17: rail.player.position = Vector2(500,520)
			18: rail.player.position = Vector2(568,540)
			19: Input.action_press("move_right")
			20:
				rail.player.spawn = Vector2(1300,280)
				rail.player.position = Vector2(2850,600)
		for i in range(24): await physics_frame
		if number != 19:
			Input.action_release("move_right")
		match number:
			11:
				_check(rail.moving.position.y < 250, "Stair retreats on approach")
			12: _check(rail.bank == 1, "Jump switches the active steps")
			13: _check(rail.moving.position.y < 600, "Boarding starts the lift")
			14: _check(rail.upper_reached, "Luggage checkpoint set")
			15: _check(rail.stamped and rail.return_fan.visible, "Validator activates return route")
			17: _check(rail.sleepers[0].age > 0, "Standing on a sleeper starts its countdown")
			18:
				var car = rail.trolleys[0]
				_check(car.position.x > car.home.x + 50, "Right pad drives the first car")
				rail._toggle_pause()
				await physics_frame
				var parked: Vector2 = car.position
				for i in range(10): await physics_frame
				_check(parked == car.position, "Pausing holds the trolley")
				rail._toggle_pause()
			20: _check(rail.destination.x > rail.TRAIN_START, "Final train departs when approached")
		# Trigger the shadow, sleeper collapse and scan without forcing a fall.
		if number not in [16,17,19,20]:
			rail._on_fall()
		for i in range(170):
			await physics_frame
			if rail.attempt == 2: break
		Input.action_release("move_right")
		for i in range(6): await physics_frame
		_check(rail.attempt == 2 and rail.message.visible and rail.punch.collected and not rail.player.dying,
			"Stage %d returns safely with the ticket and a hint" % number)
		match number:
			11: _check(rail.stair_seen and rail.moving.position.y == 360, "Runaway step settles after a miss")
			12: _check(rail.bank == 0, "Reset restores the initial step colours")
			13: _check(rail.moving.position.y == 600, "Lift returns to the bottom")
			14:
				for i in range(190): await physics_frame
				_check(rail.player.position.x == 1060 and not rail.player.dying and rail.attempt == 2, "Swing clears the checkpoint for a full cycle")
			15: _check(rail.stamped and rail.player.position.x == 1430, "Retry retains validation")
			16: _check(rail.history.is_empty() and not rail.echo.visible, "Retry clears the pursuing shadow")
			17: _check(rail.sleepers[0].age < 0 and not rail.sleepers[0].get_child(0).disabled, "Broken sleepers return on retry")
			18: _check(rail.trolleys[0].position == rail.trolleys[0].home, "Retry parks the trolley at its boarding end")
			19: _check(rail.scanners[0].elapsed < 0 and not rail.scanners[0].active, "Retry re-arms the red scan")
			20:
				_check(rail.player.position.x == 2740 and rail.history.is_empty(), "Final checkpoint gives a head start")
				_check(rail.coach.position.x == rail.TRAIN_START and not rail.departing, "Train returns for a new attempt")
		rail.queue_free()
		await process_frame
