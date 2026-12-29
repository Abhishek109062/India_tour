extends SceneTree
## Use an isolated preference file. Leave the player's volume and records alone.
const FX = preload("res://scripts/game_fx.gd")
const Hazard = preload("res://scripts/street_hazard.gd")
var failures := 0
var mix: Node

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if ok:
		print("PASS  ", label)
	else:
		failures += 1
		push_error(label)

func _playing() -> int:
	var count := 0
	for voice in mix.voices:
		if voice.playing:
			count += 1
	return count

func _run() -> void:
	mix = root.get_node("GameSound")
	var tmp := OS.get_environment("TMPDIR")
	mix.settings_path = (tmp if not tmp.is_empty() else "user://").path_join("test_audio_%d.cfg" % OS.get_process_id())
	mix.percent = 100
	mix.muted = false
	mix._apply_volume()
	_check(AudioServer.get_bus_name(mix.bus_index) == "Effects" and AudioServer.get_bus_effect(mix.bus_index, 0) is AudioEffectHardLimiter, "Dedicated effects bus with peak protection")
	for key in FX.SFX:
		var clip: AudioStreamWAV = FX.SFX[key]
		_check(clip.get_length() > .045 and clip.get_length() < 1 and clip.loop_mode == AudioStreamWAV.LOOP_DISABLED and clip.data.count(0) < clip.data.size(), "Playable one-shot " + key)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.save_records = false
	for i in 5: await physics_frame
	_check(mix.next_time.is_empty(), "No spawn thump or hidden trap warning")
	Input.action_press("move_right")
	for i in 25: await physics_frame
	Input.action_release("move_right")
	_check(mix.next_time.has("walk_a") and mix.next_time.has("walk_b"), "Running alternates sandals")
	mix.stop_all()
	Input.action_press("jump")
	for i in 5: await physics_frame
	Input.action_release("jump")
	_check(mix.next_time.has("leap") and mix.next_time.size() == 1, "One leap and no steps in the air")
	for i in 60: await physics_frame
	_check(mix.next_time.has("landing"), "Landing after a real jump")
	game._toggle_pause()
	await process_frame
	_check(game.browser.sound_button.visible and game.browser.sound_button.get_rect().end.x < 1280 and game.browser.sound_button.get_rect().end.y < 172, "Controls fit above the pause card")
	_check(mix.next_time.keys() == ["tap"], "Pause clears active gameplay effects")
	game.browser.screen.get_node("Softer").pressed.emit()
	_check(mix.percent == 90 and game.browser.sound_button.text.contains("90%") and AudioServer.get_bus_volume_db(mix.bus_index) < 0, "Volume control updates mix and label")
	game.browser.sound_button.pressed.emit()
	FX.play(game, "fall")
	_check(mix.muted and AudioServer.is_bus_mute(mix.bus_index) and _playing() == 0, "Mute stops current and future voices")
	mix.muted = false
	mix.percent = 100
	mix.load_settings()
	_check(mix.muted and mix.percent == 90, "Preference survives a settings reload")
	game.browser.sound_button.pressed.emit()
	_check(not mix.muted and mix.percent == 90, "Unmute restores previous level")
	game._toggle_pause()
	mix.stop_all()
	for i in 15:
		FX.play(game, "roll")
	_check(_playing() == 1, "Same-frame repeats are suppressed")
	FX.nearby(game.player, game.player.global_position.x + 900, "shutter")
	_check(not mix.next_time.has("shutter"), "Distant machinery stays quiet")
	for key in ["boing", "swing", "shunt", "cow_moo", "shutter", "auto_horn", "phatak_ding", "spray"]:
		FX.play(game, key)
	_check(_playing() == 8, "Trap sounds leave two voices free")
	FX.play(game, "ticket")
	FX.play(game, "leap")
	_check(_playing() == 10 and mix.voices.size() == 10, "Movement and rewards can overlap a full trap mix")
	mix.stop_all()
	var jet := Hazard.new(Hazard.Kind.WATER_JET, game.player.position + Vector2(150,0))
	game.add_child(jet)
	jet.tick(game.player, .1)
	_check(not mix.next_time.has("spray"), "No splash before the jet rises")
	jet.tick(game.player, .13)
	_check(mix.next_time.has("spray"), "Water cue starts on the rising edge")
	mix.stop_all()
	jet.tick(game.player, 1.18)
	_check(not mix.next_time.has("spray"), "First pattern sprays once")
	jet.rematch = true
	jet.reset()
	jet.tick(game.player, .23)
	mix.stop_all()
	jet.tick(game.player, 1.18)
	_check(mix.next_time.has("spray"), "Rematch plays a real second burst")
	jet.queue_free()
	mix.stop_all()
	game.player.die("fall")
	_check(mix.next_time.has("fall"), "Pit fall has a dedicated cue")
	for i in 45: await physics_frame
	_check(mix.next_time.has("retry"), "Retry plays on respawn")
	mix.stop_all()
	game._record_clear()
	game.queue_free()
	await process_frame
	_check(mix.next_time.has("victory"), "Clear cue belongs to the persistent mixer")
	mix.stop_all()
	var street = load("res://scenes/main.tscn").instantiate()
	root.add_child(street)
	street.save_records = false
	for i in 4: await physics_frame
	var pit: Dictionary = street.traps[0]
	street.player.position.x = pit.trigger + 1
	for i in 3: await physics_frame
	_check(pit.cover.visible and not mix.next_time.has("pothole_open"), "No collapse sound during the initial crack")
	for i in 9: await physics_frame
	_check(not pit.cover.visible and mix.next_time.has("pothole_open") and not mix.next_time.has("pothole_shift"), "Fresh cover drop plays only the collapse")
	# Simulate the remembered state and take off just before the trigger.
	pit.failed = true
	street._retry()
	mix.stop_all()
	street.player.position.x = pit.left - 157
	Input.action_press("move_right")
	for i in 2: await physics_frame
	Input.action_press("jump")
	for i in 2: await physics_frame
	Input.action_release("jump")
	Input.action_release("move_right")
	_check(pit.sliding and mix.next_time.has("pothole_shift") and mix.next_time.has("leap") and not mix.next_time.has("pothole_open"), "Sliding pit scrapes alongside the jump without a second collapse")
	for i in 8: await physics_frame
	_check(not pit.cover.visible and mix.next_time.has("pothole_open"), "Moving pit collapses when its cover drops")
	street.queue_free()
	mix.stop_all()
	await process_frame
	var stage = load("res://scenes/rail_17.tscn").instantiate()
	root.add_child(stage)
	stage.save_records = false
	for i in 4: await physics_frame
	Input.action_press("move_right")
	for i in 12: await physics_frame
	Input.action_release("move_right")
	_check(mix.next_time.has("metal_a"), "Railway uses metal steps")
	mix.stop_all()
	stage.player.position = stage.sleepers[0].position + Vector2(70,-65)
	for i in 30: await physics_frame
	_check(mix.next_time.has("wood_a") or mix.next_time.has("wood_b"), "Landing on a sleeper sounds wooden")
	for i in 27: await physics_frame
	_check(mix.next_time.has("crack"), "Sleeper cracks when it actually breaks")
	stage.queue_free()
	mix.stop_all()
	await process_frame
	var hall = load("res://scenes/wedding_23.tscn").instantiate()
	root.add_child(hall)
	hall.save_records = false
	for i in 4: await physics_frame
	hall.player.position.x = 669
	for i in 4: await physics_frame
	_check(mix.next_time.has("dhol") and not mix.next_time.has("boing"), "Wedding launch plays its own dhol stroke")
	hall.queue_free()
	mix.stop_all()
	await process_frame
	var booth = load("res://scenes/wedding_22.tscn").instantiate()
	root.add_child(booth)
	booth.save_records = false
	for i in 4: await physics_frame
	booth.player.position.x = 490
	for i in 15: await physics_frame
	_check(not mix.next_time.has("camera"), "Photo countdown stays free of early shutter clicks")
	for i in 33: await physics_frame
	_check(mix.next_time.has("camera") and not mix.next_time.has("shutter"), "Exposure plays the camera click")
	booth.queue_free()
	mix.stop_all()
	for i in 8:
		OS.delay_msec(12)
		await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(mix.settings_path))
	await process_frame
	quit(int(failures > 0))
