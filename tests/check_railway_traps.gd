extends SceneTree
## Targeted physics tests. Set up a short approach, then let real contacts,
## falls and the death animation complete. No edits to retry_clues or records.
var level
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, detail: String) -> void:
	if not ok:
		failures += 1
		push_error("%d %s (keys %s)" % [level.street_number, detail, level.retry_clues.keys()])
	else:
		print("PASS  ", level.street_number, " ", detail)

func _frames(count: int) -> void:
	for i in count:
		await physics_frame

func _stage(number: int) -> void:
	if level:
		level.queue_free()
		await process_frame
	level = load("res://scenes/rail_%02d.tscn" % number).instantiate()
	root.add_child(level)
	level.save_records = false
	await _frames(5)
	_check(level.retry_clues.is_empty() and not level.message.visible, "Fresh entry has no clues")

func _capture(label: String) -> void:
	if not OS.get_cmdline_user_args().has("--capture"):
		return
	await RenderingServer.frame_post_draw
	var path := "res://builds/rail-memory/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path))
	root.get_texture().get_image().save_png(path + label + ".png")

func _miss(key: String, run := false) -> void:
	var attempt: int = level.attempt
	var known: bool = level.retry_clues.has(key)
	if run: Input.action_press("move_right")
	for i in 210:
		if level.player.dying: break
		await physics_frame
	Input.action_release("move_right")
	var clue = level.retry_clues.get(key)
	_check(level.player.dying and clue != null and (known or not clue.visible), "Death credited to " + key)
	for i in 48:
		if level.attempt > attempt: break
		await physics_frame
	await _frames(4)
	_check(level.attempt == attempt + 1 and clue != null and clue.visible and level.message.visible, "Local retry for " + key)

func _run() -> void:
	await _stage(11)
	level.player.position = Vector2(760,440)
	await _frames(4)
	await _miss("express",true)
	level.player.position = Vector2(760,440)
	await _frames(23)
	_check(level.moving.position.is_equal_approx(Vector2(950,360)), "Stair slides instead of rising")

	await _stage(12)
	await _miss("flip_0",true)
	level.player.position = Vector2(285,600)
	await _frames(19)
	_check(level.switches[0].deck.position.x == 452 and level.switches[1].deck.position.x == 650, "Only missed flip step moves")
	_check(level.retry_clues.has("flip_0") and level.retry_clues.flip_0.position.x == 544, "Badge follows its step")
	level.player.position = Vector2(736,440)
	await _frames(5)
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	await _miss("flip_1")
	_check(level.retry_clues.size() == 2 and level.bank == 0, "Jump in place remembers the tile switched off")
	await _capture("flip-retry")

	await _stage(13)
	await _miss("fan_0",true)
	level.player.position = Vector2(378,600)
	await _frames(22)
	_check(level.fans[0].position.x == 628 and level.fans[1].position.x == 520, "Upper fan stays fresh")
	level.player.position = Vector2(1110,600)
	await _frames(85)
	level.player.position = Vector2(1110,610)
	await _miss("lift")
	level.player.position = Vector2(1110,600)
	await _frames(85)
	_check(is_equal_approx(level.moving.position.y,518), "Shaft miss lowers the bluff stop only")

	await _stage(14)
	_check(not level.jump_lights[0].visible and not level.jump_lights[1].visible, "Luggage timing strips hidden")
	level.player.position = Vector2(675,390)
	await _miss("bag_0")
	_check(level.jump_lights[0].visible and not level.jump_lights[1].visible, "Only the first swing reveals a strip")
	_check(level.bags[0].get_parent().rotation > .9, "The swing has a new phase")
	await _capture("luggage-retry")
	level.player.position = Vector2(1360,470)
	await _miss("bag_1")
	await _frames(196)
	_check(level.player.position.x == 1060 and level.attempt == 3 and not level.player.dying, "Both changed swings clear checkpoint")

	await _stage(15)
	level.player.position = Vector2(1430,280)
	await _frames(5)
	level.player.position = Vector2(1120,600)
	await _miss("fan_0")
	_check(level.stamped and level.return_fan.visible and level.player.spawn == Vector2(1430,280), "Return trip retains stamp")
	level.player.position = Vector2(1280,600)
	await _frames(22)
	_check(level.return_fan.position.x == 1072, "Return fan slides left")

	await _stage(16)
	Input.action_press("move_right")
	await _frames(20)
	Input.action_release("move_right")
	await _miss("shadow_150")
	await _frames(115)
	_check(level.history.is_empty() and not level.echo.visible, "Chaser never starts at idle spawn")
	level.player.position = Vector2(255,600)
	await _frames(83)
	_check(not level.echo.visible and not level.player.dying, "Second chase starts later")
	await _miss("shadow_150")
	_check(level.retry_clues.size() == 1, "Repeated chase keeps one clue")

	await _stage(17)
	level.player.position = Vector2(735,440)
	await _miss("timber_1")
	_check(level.sleepers[0].break_time == .55 and level.sleepers[1].break_time == .41 and level.sleepers[2].break_time == .55, "Only the broken board weakens")
	level.player.position = Vector2(735,440)
	await _frames(11)
	level._toggle_pause()
	var age: float = level.sleepers[1].age
	await _frames(40)
	_check(level.sleepers[1].age == age, "Menu freezes the changed collapse timer")
	level._toggle_pause()
	await _miss("timber_1")
	_check(level.sleepers[1].break_time == .41 and level.retry_clues.size() == 1, "No further shortening on a third try")

	await _stage(18)
	level.player.position = Vector2(565,540)
	await _frames(4)
	await _miss("car_0",true)
	_check(level.trolleys[0].rematch and not level.trolleys[1].rematch, "Only car one has a loose coupling")
	level.player.position = Vector2(565,540)
	await _frames(93)
	var car = level.trolleys[0]
	var pos: float = car.position.x
	await _frames(13)
	_check(car.kicked and car.position.x < pos, "Car recoils with its rider aboard")
	await _frames(170)
	_check(car.position.x == car.limit and not level.player.dying, "Holding the right pad still works")

	await _stage(19)
	await _capture("signal-first")
	await _miss("scan_0",true)
	_check(level.scanners[0].passes == 2 and not level.scanners[1].rematch, "First post alone gains a return pass")
	await _capture("signal-retry")
	await _miss("scan_0",true)
	_check(level.retry_clues.size() == 1 and level.scanners[0].warning == 1.02, "Scan pattern locks")
	level.player.position = Vector2(510,600)
	await _frames(198)
	var scanner = level.scanners[0]
	var beam: float = scanner.beam_x
	await _frames(6)
	_check(scanner.active and scanner.beam_x > beam and not level.player.dying, "The second sweep travels back")
	await _capture("signal-return")
	await _frames(74)
	_check(scanner.done and level.attempt == 3, "Standing still clears both passes")
	level.player.position = Vector2(1310,600)
	await _frames(4)
	await _miss("scan_1",true)
	_check(level.retry_clues.size() == 2 and not level.scanners[2].rematch, "Next post remains independent")
	await _stage(19)
	_check(level.scanners[0].passes == 1 and level.attempt == 1, "Replay forgets prior misses")

	await _stage(20)
	level.player.spawn = Vector2(1300,280)
	level.player.position = Vector2(2740,600)
	await _frames(4)
	Input.action_press("move_right")
	await _frames(44)
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	await _miss("gap_3500",true)
	_check(level.player.spawn == Vector2(2740,600) and level.destination.x == level.TRAIN_START, "Train waits at an earned restart")
	Input.action_press("move_right")
	await _frames(44)
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	await _frames(92)
	Input.action_release("move_right")
	_check(level.route.back().position.x == 3722 and level.departing, "Striped landing retracts with the train moving")
	await _capture("last-gap")
	Input.action_press("move_right")
	await _frames(6)
	Input.action_press("jump")
	await _frames(2)
	Input.action_release("jump")
	for i in 126:
		if level.player.entering or level.player.dying: break
		await physics_frame
	Input.action_release("move_right")
	_check(level.player.entering and level.punch.collected, "Jumping at the retry plate catches the train with the ticket")
	level.queue_free()
	root.get_node("GameSound").stop_all()
	for i in 12:
		OS.delay_msec(12)
		await process_frame
	print("Railway trap failures: ", failures)
	quit(int(failures > 0))
