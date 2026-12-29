extends SceneTree
# Exercise misleading routes and recovery separately from the clean playthrough.
var failures := 0
var street

func _initialize() -> void:
	_run.call_deferred()

func _load_street(number: int, x: float, y: float) -> void:
	if street:
		street.queue_free()
		await process_frame
	street = load("res://scenes/street_%02d.tscn" % number).instantiate()
	root.add_child(street)
	street.save_records = false
	street.player.position = Vector2(x,y)
	await _frames(4)

func _frames(count: int) -> void:
	for i in range(count):
		await physics_frame

func _check(ok: bool, detail: String) -> void:
	if ok:
		print("PASS  ",detail)
	else:
		push_error(detail)
		failures += 1

func _run() -> void:
	await _load_street(2,1810,578)
	_check(not street.prank.rematch and street.retry_clues.is_empty(), "A fresh water jet starts without a warning")
	Input.action_press("move_right")
	await _frames(43)
	Input.action_release("move_right")
	await _frames(48)
	_check(street.attempt == 2 and street.prank.rematch and street.retry_clues.keys() == ["prank"], "Jet death reveals only the jet")
	await _frames(98)
	_check(street.prank.warned and street.prank.height > 50 and not street.player.dying, "A second burst catches the old timing but the checkpoint is safe")
	await _frames(60)
	_check(street.prank.done, "Both bursts subside before crossing")
	await _load_street(2,1225,578)
	_check(street.retry_clues.is_empty() and not street.prank.rematch, "Reopening the same street forgets the previous run")
	await _frames(95)
	_check(street.moving_autos[0].turned and street.moving_autos[0].body.position.x == 1100 and street.attempt == 1, "The first U-turn stops short of a waiting player")

	await _load_street(3,1050,578)
	Input.action_press("move_right")
	Input.action_press("jump")
	await _frames(1)
	Input.action_release("jump")
	await _frames(57)
	Input.action_release("move_right")
	await _frames(110)
	_check(street.attempt == 2 and street.retry_clues.keys() == ["pit_1"] and street.retry_clues.pit_1.visible and street.traps[1].failed, "Only the second garage pit gets a marker after a missed landing")

	await _load_street(4,835,578)
	street.bridge_timer = 1.70
	await _frames(2)
	_check(not street.repair_visual.is_crossable() and street.traps[1].collision.disabled, "Amber workers have not locked the bridge")
	await _frames(85)
	_check(street.repair_visual.is_crossable() and not street.traps[1].collision.disabled, "The real repair has a solid crossing")

	await _load_street(6,2050,700)
	_check(street.mirror_disguise.visible and not street.mirror.visible, "The mirror looks like an exit at a distance")
	Input.action_press("move_right")
	await _frames(54)
	Input.action_release("move_right")
	_check(street.shop_unlocked and not street.mirror_disguise.visible and street.attempt == 1, "The mirror sends the player to an unlocked shortcut for free")

	for number in [7,10]:
		await _load_street(number,505,618 if number == 7 else 610)
		_check(street.retry_clues.is_empty() and street.jump_sign_label.text == "PWD", "Street %d has no jump advice on approach" % number)
		Input.action_press("move_right")
		Input.action_press("jump")
		await _frames(1)
		Input.action_release("jump")
		await _frames(25)
		Input.action_release("move_right")
		await _frames(65)
		_check(street.attempt == 2 and street.retry_clues.has("beam") and street.jump_sign_label.text.begins_with("WALK"), "Street %d reveals the walk clue after a beam hit" % number)

		Input.action_press("move_right")
		await _frames(83)
		Input.action_release("move_right")
		_check(street.beam_state == street.BeamState.DOWN and street.attempt == 2 and not street.player.dying, "Street %d drops the beam without a jump on rematch and walking works" % number)

	await _load_street(8,4030,610)
	_check(street.doors_swapped and street.player.spawn.x > 4000, "The far door saves a return checkpoint")
	Input.action_press("move_left")
	await _frames(52)
	Input.action_release("move_left")
	await _frames(110)
	_check(street.attempt == 2 and street.doors_swapped and street.player.position.x > 4000 and street.final_pit_cover.visible, "The return checkpoint sticks but the drain looks repaired")
	Input.action_press("move_left")
	await _frames(33)
	Input.action_release("move_left")
	_check(street.final_pit_col.disabled and street.retry_clues.has("return"), "The repaired drain opens after the marked takeoff")

	await _load_street(9,3970,610)
	await _frames(20)
	Input.action_press("jump")
	await _frames(1)
	Input.action_release("jump")
	await _frames(57)
	_check(street.loose_time > 0, "Landing starts the step warning")
	await _frames(42)
	_check(not street.step_block.visible and street.step_r_block.visible and street.step_col.disabled, "Only the left step gives way")
	await _frames(70)
	_check(street.step_block.visible and not street.step_col.disabled and street.attempt == 1, "Both steps return and waiting costs no life")

	await _load_street(10,4650,440)
	await _frames(85)
	var location: Vector2 = street.story_ticket.position
	street._toggle_pause()
	await _frames(30)
	_check(street.story_ticket.visible and street.story_ticket.position == location, "Pause freezes the flying story ticket")
	street._toggle_pause()
	await _frames(120)
	_check(street.gate_state == street.GateState.CHASE and street.story_ticket.position.x == street.TICKET_X, "The paper waits if the player misses it")
	street.player.position = Vector2(street.TICKET_X,440)
	await _frames(3)
	Input.action_press("jump")
	await _frames(1)
	Input.action_release("jump")
	await _frames(60)
	_check(street.gate_state == street.GateState.OPEN and not street.punch.collected, "A standing jump opens the station without the gold bonus")
	street.queue_free()
	root.get_node("GameSound").stop_all()
	for i in range(60):
		OS.delay_msec(10)
		await process_frame
	quit(1 if failures else 0)
