extends SceneTree
## Drive the real controls and transitions. Progress for these checks lives in RAM.
const Chapters = preload("res://scripts/chapters.gd")
const Front = preload("res://scripts/front.gd")
var failed := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failed += 1
	print("PASS  " if ok else "FAIL  ", label)

func _click(button: Button) -> void:
	var point := button.get_global_rect().get_center()
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = point
		event.global_position = point
		event.pressed = down
		event.button_index = MOUSE_BUTTON_LEFT
		root.push_input(event, true)
		await process_frame

func _settle() -> void:
	for i in 5:
		await process_frame

func _run() -> void:
	_check(ProjectSettings.get_setting("application/run/main_scene") == Chapters.HOME, "Project opens at the title")
	change_scene_to_file(Chapters.HOME)
	await _settle()
	var menu = current_scene
	menu.records.clear()
	menu._home()
	await _settle()
	_check(menu.primary.text.ends_with("PLAY") and menu.stage == 1, "Fresh play begins at Home Lane")
	for id in range(1,Chapters.BOOK.size()*10+1):
		_check(ResourceLoader.exists(Chapters.path(id)) and Chapters.STORY_LINES.has(id), "Stage %02d has a scene and a story" % id)
	menu.records.set_value("best","1",2)
	menu.records.set_value("tickets","1",true)
	menu.records.set_value("best","15",1)
	menu._home()
	await _settle()
	_check(menu.stage == 2 and menu.primary.text.ends_with("CONTINUE"), "An out-of-order clear preserves the first gap")
	await _click(menu.screen.get_node("Chapters"))
	_check(menu.stops.size() == 10 and menu.stage == 2 and menu.chapter == 0, "Map selects the next stop")
	await _click(menu.stops[0])
	_check(menu.primary.text.begins_with("REPLAY") and Chapters.count(menu.records,"tickets",0) == 1, "Cleared stop offers replay with a banked ticket")
	await _click(menu.screen.get_node("NextChapter"))
	_check(menu.stage == 11 and menu.chapter == 1 and menu.stops.size() == 10, "Chapter switch selects Footbridge")
	await _click(menu.stops[9])
	_check(menu.stage == 20 and menu.primary.text.begins_with("PLAY"), "Last Local finale can be previewed")
	await _click(menu.screen.get_node("NextChapter"))
	_check(menu.stage == 21 and menu.stops.size() == 10, "Wedding map shows ten stops")
	await _click(menu.primary)
	_check(menu.art.wedding and menu.speaker.text == "MAA", "Wedding intro has its own scene")
	menu._back()
	await _settle()
	await _click(menu.screen.get_node("Back"))
	for id in range(1,Chapters.BOOK.size()*10+1):
		if id == 21: _check(Chapters.next_stop(menu.records) == 21, "Old full saves continue at the wedding")
		if id == 31: _check(Chapters.next_stop(menu.records) == 31, "30-stage saves continue at Lunch Break")
		if id == 41: _check(Chapters.next_stop(menu.records) == 41, "40-stage saves continue on the rooftops")
		menu.records.set_value("best",str(id),1)
	_check(Chapters.BOOK.size() >= 5 and Chapters.BOOK[3].short == "OFFICE", "Office chapter registered in BOOK")
	menu._home()
	_check(menu.primary.text.ends_with("PLAY AGAIN") and menu.stage == 1, "Full completion offers replay without erasing records")
	menu.records.clear()
	menu._home()
	await _settle()
	await _click(menu.primary)
	_check(menu.page == Front.Page.INTRO and menu.speaker.text == "DIDI", "Play opens the chai stall")
	await _click(menu.primary)
	_check(menu.art.beat == 1 and menu.speaker.text == "YOU", "Next moves the story forward")
	await _click(menu.screen.get_node("Skip"))
	await _settle()
	var game = current_scene
	game.save_records = false
	game.records.clear()
	_check(game.street_number == 1 and game.player.is_physics_processing(), "Skip reaches the first playable stage")
	game._notify_player("CHECKPOINT")
	await _settle()
	_check(is_instance_valid(game.notice), "Checkpoint briefly appears")
	for i in 80: await process_frame
	_check(not is_instance_valid(game.notice), "Checkpoint clears itself")
	await _click(game.pause_button)
	var pos: Vector2 = game.player.position
	var attempt: int = game.attempt
	_check(game.pause_open and not game.get_node("TouchControls").visible, "Pause hides active controls")
	menu = game.browser
	await _click(menu.screen.find_child("Chapters",true,false))
	await _click(menu.screen.get_node("NextChapter"))
	await _click(menu.primary)
	_check(menu.page == Front.Page.INTRO and menu.art.night, "Last Local has a night intro")
	menu._back()
	await _settle()
	_check(menu.page == Front.Page.ROUTE and menu.stage == 11, "Back cancels the intro without abandoning the run")
	await _click(menu.screen.get_node("PrevChapter"))
	_check(menu.primary.text.begins_with("RESUME"), "Current stop offers resume")
	await _click(menu.primary)
	_check(current_scene == game and not game.pause_open and game.player.position == pos and game.attempt == attempt, "Map browsing preserves the same run")
	game.show_test_menu = false
	await _click(game.pause_button)
	menu = game.browser
	_check(not menu.screen.find_child("Tests",true,false) and menu.screen.find_child("Restart",true,false) != null, "Pause remains available with test access disabled")
	await _click(menu.screen.find_child("Home",true,false))
	await _settle()
	_check(current_scene is Front and current_scene.page == Front.Page.HOME, "Title screen can be reopened")
	root.get_node("GameSound").stop_all()
	for i in 10:
		OS.delay_msec(12)
		await process_frame
	print("Journey failures: ",failed)
	quit(1 if failed else 0)
