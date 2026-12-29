extends SceneTree
## Aaj Ka Chakkar: one course per day, three cups, one counted run, kept streaks.
const Chapters = preload("res://scripts/chapters.gd")
const Daily = preload("res://scripts/daily.gd")
const Front = preload("res://scripts/front.gd")
var failed := 0
var level

func _initialize() -> void:
	Daily.save_records = false
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok: failed += 1
	print("PASS  " if ok else "FAIL  ", label)

func _open(day: int, practice := false) -> void:
	Daily.run = {"seed":day, "stage":Daily.theme(day), "practice":practice, "live":false}
	change_scene_to_file(Chapters.path(Daily.run.stage))
	for i in 6: await process_frame
	level = current_scene
	level.save_records = false
	level.records.clear()

func _shape() -> Array:
	var out := []
	for rig in level.rigs: out.append([rig.key, roundi(rig.position.x), roundi(rig.position.y)])
	return out

func _lose_cup() -> void:
	level.blame(level.rigs[0]) if not level.rigs[0].key.is_empty() else level._start_death("Oops, boss!", "auto")
	for i in 90:
		await physics_frame
		if not level.player.dying: return

func _run() -> void:
	# The calendar.
	var file := ConfigFile.new()
	Daily.start(file, 100)
	_check(not Daily.run.practice and Daily.streak(file, 100) == 1, "The first run of the day counts")
	Daily.reached(file, 6)
	Daily.reached(file, 4)
	_check(file.get_value("day", "score") == 6, "A score never goes down")
	Daily.start(file, 100)
	Daily.reached(file, 10)
	_check(Daily.run.practice and file.get_value("day", "score") == 6, "A second run the same day is practice")
	Daily.start(file, 101)
	_check(Daily.streak(file, 101) == 2 and file.get_value("day", "score") == 0 and file.get_value("day", "best") == 6, "The next day extends the streak and keeps the best")
	_check(Daily.streak(file, 102) == 2 and Daily.streak(file, 103) == 0, "The streak waits one day, then lapses")
	Daily.start(file, 105)
	_check(Daily.streak(file, 105) == 1, "A missed day starts a new streak")
	_check(Daily.status(file, 106) == "NEW TODAY" and Daily.status(file, 105).begins_with("0 / 10"), "The title page knows whether today was played")
	# One course per day.
	await _open(20001)
	var first := _shape()
	_check(level.saves.size() == Daily.CHUNKS and level.daily, "A course has ten checkpoints")
	await _open(20001)
	_check(_shape() == first, "The same day always builds the same course")
	await _open(20005)
	_check(_shape() != first, "Another day builds another course")
	# Cups.
	await _open(20001)
	var p: CharacterBody2D = level.player
	await _lose_cup()
	_check(level.cups == 2 and not p.finished, "A miss costs a cup and the run goes on")
	level.extras.had_chai = true
	for i in 3: await physics_frame
	_check(level.cups == 3, "Chai refills one cup")
	await _lose_cup()
	level.extras.had_chai = true
	for i in 3: await physics_frame
	_check(level.cups == 2, "Only one refill per run")
	p.position = level.saves[0]
	for i in 6: await physics_frame
	_check(level.saved == 1 and level.day_file.get_value("day", "score", 0) == 1, "Reaching a checkpoint banks the score")
	await _lose_cup()
	await _lose_cup()
	_check(level.cups == 0 and p.finished and level.story_layer != null, "The last cup ends the run")
	_check(level.records.get_sections().is_empty(), "A daily run never touches stage records")
	# Restarting is practice. Leaving clears the run.
	Daily.run.live = true
	change_scene_to_file(Chapters.path(Daily.run.stage))
	for i in 6: await process_frame
	_check(Daily.run.practice, "Restarting turns the run into practice")
	level = current_scene
	level._toggle_pause()
	for i in 4: await process_frame
	_check(level.browser.screen.find_child("Restart", true, false) != null, "Pause offers practice, not the test grid")
	level.browser.screen.find_child("Home", true, false).pressed.emit()
	for i in 8: await process_frame
	_check(current_scene is Front and Daily.run.is_empty(), "The title screen ends the daily run")
	root.get_node("GameSound").stop_all()
	for i in 10:
		OS.delay_msec(12)
		await process_frame
	print("Daily failures: ", failed)
	quit(1 if failed else 0)
