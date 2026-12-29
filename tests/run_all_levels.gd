extends SceneTree

# Run headless:
#   godot --headless --path . --script res://tests/run_all_levels.gd

const SCENES := [
	"res://scenes/main.tscn",
	"res://scenes/street_02.tscn",
	"res://scenes/street_03.tscn",
	"res://scenes/street_04.tscn",
	"res://scenes/street_05.tscn",
	"res://scenes/street_06.tscn",
	"res://scenes/street_07.tscn",
	"res://scenes/street_08.tscn",
	"res://scenes/street_09.tscn",
	"res://scenes/street_10.tscn",
]

const REQUIRED_SFX := [
	"camera", "dhol", "pothole_shift",
	"walk_a", "walk_b", "jump", "pothole_open", "fall",
	"auto_horn", "slap_thud", "boing", "zap", "cow_moo",
	"mirror_warp", "shutter_clank", "station_chime", "phatak_ding",
	"tt_whistle", "victory",
	"checkpoint", "crack", "landing", "leap", "metal_a",
	"metal_b", "ouch", "retry", "roll", "shadow",
	"shunt", "shutter", "skid", "spray", "sweep",
	"swing", "tap", "ticket", "wood_a", "wood_b",
]

var failures: Array[String] = []
var started := false

func _check(cond: bool, msg: String) -> void:
	if not cond:
		failures.append(msg)
		push_error("FAIL: " + msg)
	else:
		print("PASS: " + msg)

func _process(_delta: float) -> bool:
	if not started:
		started = true
		_run_suite()
	return false

func _run_suite() -> void:
	var GameFX = load("res://scripts/game_fx.gd")
	_check(GameFX != null, "GameFX script loads cleanly")
	for key in REQUIRED_SFX:
		_check(GameFX.SFX.has(key) and GameFX.SFX[key] != null, "SFX loaded: " + key)

	for i in range(SCENES.size()):
		var street := i + 1
		var packed: PackedScene = load(SCENES[i])
		_check(packed != null, "Scene loads: " + SCENES[i])
		if packed == null:
			continue
		var node: Node2D = packed.instantiate()
		root.add_child(node)

		# Let Godot run real _ready() + multiple physics frames
		for _t in range(12):
			await physics_frame

		_check(node.player != null, "Street %02d has player" % street)
		_check(node.camera != null, "Street %02d has camera" % street)
		_check(node.pause_button.visible and node.browser == null,
			"Street %02d starts with pause available and menu closed" % street)
		_check(node.player.is_on_floor(), "Street %02d player stands solidly on floor at spawn (y=%.1f)" % [street, node.player.position.y])

		_check(node.retry_clues.is_empty(), "Street %02d starts without advance warning markers" % street)
		# Verify death/retry state resets cleanly without errors
		var prev_attempt: int = node.attempt
		node._retry()
		await physics_frame
		_check(node.attempt == prev_attempt + 1, "Street %02d _retry increments attempt" % street)

		# Verify street-specific props, traps, and escalating difficulty
		match street:
			1:
				_check(node.traps.size() == 1, "Street 01 has 1 pothole")
				# Attempt 1 jump should NOT shift unfailed pothole
				node.player.position = Vector2(760, 578)
				node.player.velocity = Vector2(300, -470)
				node._on_player_jump_adaptive()
				_check(not node.traps[0].adapted and is_equal_approx(node.traps[0].left, 780.0),
					"Street 01 Attempt 1 jump leaves pothole unshifted")
				node.traps[0].failed = true
				node._on_player_jump_adaptive()
				_check(node.traps[0].target_left == 812, "First street moves just 32 pixels after a miss")
			2:
				_check(node.traps.size() == 1 and node.moving_autos.size() == 1, "Street 02 has 1 auto + 1 pothole")
				node.traps[0].failed = true
				node.player.position = Vector2(1460,578)
				node.player.velocity = Vector2(300,-470)
				node._on_player_jump_adaptive()
				_check(node.traps[0].target_left == 1585, "Street 02 extends the trick to 55 pixels")
			3:
				_check(node.traps.size() == 2 and node.driver != null, "Street 03 has 2 potholes + reversing auto")
				node.falling_trap = 0
				node._on_fall()
				for frame in range(45): await physics_frame
				node.player.position = Vector2(755,578)
				node.player.velocity = Vector2(300,-470)
				node._on_player_jump_adaptive()
				var tgt: float = node.traps[0].target_left
				_check(node.traps[0].adapted and tgt > 820 and tgt <= 965, "Garage pit predicts a landing once")
				node._retry()
				await physics_frame
				_check(is_equal_approx(node.traps[0].left,tgt) and is_equal_approx(node.retry_clues["pit_0"].position.x,tgt-62), "Moved pit and arrow stay aligned after retry")
				node.player.position.x = tgt - 65
				node.player.velocity.x = 300
				node._on_player_jump_adaptive()
				_check(is_equal_approx(node.traps[0].target_left,tgt), "Garage pit never moves a second time")
			4:
				_check(node.traps.size() == 2 and node.repair_visual != null and node.driver != null,
					"Street 04 has pothole + repair bridge + reversing auto")
			5:
				_check(node.shutter != null and node.shutter_2 != null and node.pothole_road != null,
					"Street 05 has moving pothole + 2 shutters")
			6:
				_check(node.cart != null and node.mirror != null and node.taxi != null and node.bazaar_shutters.size() == 2,
					"Street 06 has cart + mirror + growing auto + 2 bazaar shutters")
				# Test mirror warp camera & shop unlock
				node._complete_mirror_teleport()
				await physics_frame
				_check(node.shop_unlocked and is_equal_approx(node.camera.position.y, 370.0),
					"Street 06 mirror unlocks shop and preserves 370 camera framing")
			7:
				_check(node.beam != null and node.signal_auto != null and node.slab_body != null and node.exit_gate != null,
					"Street 07 has beam + signal auto + slab + runaway exit")
				# Trigger U-turn zone reversal & reset
				node.player.position = Vector2(2900, node.FLYOVER_Y)
				node._update_uturn()
				_check(node.player.invert_horizontal == true, "Street 07 U-turn zone swaps controls")
				node._retry()
				await physics_frame
				_check(node.player.invert_horizontal == false, "Street 07 _retry restores normal controls")
			8:
				_check(node.cow != null and node.bounce_pad != null and node.wire != null and node.shortcut_col != null,
					"Street 08 has cow + shortcut + bounce pad + wire")
			9:
				_check(node.gate_arms.size() == 2 and node.tt_lamp != null and node.pf2_col != null and node.step_block != null,
					"Street 09 has 2 phatak gates + TT + PF2 + step block")
			10:
				_check(node.beam != null and node.signal_auto != null and node.tt_lamp != null and node.gate_shutter != null,
					"Street 10 finale has beam + signal auto + TT + station shutter gate")

		for widget in ["StoryBanner", "StreetBadge", "Punch"]:
			_check(not node.has_node("TouchControls/" + widget), "Street %02d clear of %s" % [street, widget])
		_check(node.player.is_physics_processing(), "Street %02d starts with live controls" % street)

		root.remove_child(node)
		node.queue_free()
		await process_frame

	# The dummy mixer runs in real time even under --fixed-fps.
	root.get_node("GameSound").stop_all()
	for i in 10:
		OS.delay_msec(12)
		await process_frame
	if failures.is_empty():
		print("\nALL %d STREETS & %d SFX PASSED WITH ZERO ERRORS!" % [SCENES.size(), REQUIRED_SFX.size()])
		quit(0)
	else:
		print("\nFAILED (%d issues)" % failures.size())
		quit(1)
