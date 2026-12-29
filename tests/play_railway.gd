extends SceneTree
# godot --headless --fixed-fps 60 --script tests/play_railway.gd
# Movement inputs only. Keep the records in memory.
var route_input := preload("res://tests/route_input.gd").new()
var rematch := OS.get_cmdline_user_args().has("--rematch")
var records := ConfigFile.new()
var stage := 10
var level
var ticks := 0
var fired := {}
var previous_bag_x := [INF, INF]


func _initialize() -> void:
	change_scene_to_file.call_deferred("res://scenes/rail_11.tscn")

func _physics_process(_delta: float) -> bool:
	if stage == 21 or not current_scene:
		return false
	if level != current_scene:
		level = current_scene
		level.save_records = false
		level.records = records
		stage += 1
		ticks = 0
		fired.clear()
		if stage == 21:
			_key("jump",false)
			if level.street_number != 21:
				return _fail("transition did not reach Ribbon Cut")
			print("Cleared ten railway stages with all tickets and entered Chapter 3")
			_drain()
			return false
		if level.street_number != stage:
			return _fail("wrong stage")
		print("Entering stage ", stage)
		if rematch:
			_prime_rematch()
	ticks += 1
	var p = level.player
	var x: float = p.position.x
	var y: float = p.position.y
	if ticks >= 1600 or p.dying:
		return _fail("stalled or hit: %s" % level.pending_helper)
	if p.entering and not level.punch.collected:
		return _fail("missed ticket")
	if p.finished and stage == 20:
		if records.get_section_keys("tickets").size() != 10 or records.get_section_keys("best").size() != 10:
			return _fail("incomplete records")
		if level.story_time > 0:
			OS.delay_msec(8)
			return false
		_key("jump",true)
		return false
	var move := 1
	var targets := []
	match stage:
		11,12,16:
			targets = [295,535,775,1015]
			if stage == 11 and x >= 705 and x < 755 and not level.stair_seen:
				move = 0
			if stage == 12:
				if x >= 1220 and x < 1290 and (not fired.has(1220) or not p.is_on_floor()):
					move = 0
				targets += [1220,1415,1740,2060,2380]
			if stage == 16:
				targets += [2620]
		13:
			if x < 1080 and y > 410 and not level.upper_reached:
				targets = [440]
			elif not level.upper_reached and (level.motion_time < 3.2 or x > 1000):
				move = 0
				if level.motion_time >= 3.2: move = -1
			else:
				move = -1
				if x <= 665: targets = [600]
		14:
			targets = [460,1110,1790] if rematch else [450,1100,1790]
			for i in range(2):
				var mark: int = targets[i]
				# Read visible luggage on the first run. Only retries have a strip.
				var bag = level.bags[i]
				var bx: float = bag.global_position.x
				var lead: float = bag.get_parent().position.x - bx
				var ready: bool = bx < previous_bag_x[i] and lead < -90 and lead > -154
				previous_bag_x[i] = bx
				if level.jump_lights[i].visible:
					ready = level.jump_lights[i].color == level.Art.MINT
				if x >= mark and x < mark + 20 and not fired.has(mark) and not ready:
					targets = []
					move = 0
					break
		15:
			if not level.stamped:
				targets = [315,555,795,1035]
			elif x >= 2300 or fired.has("turn"):
				fired["turn"] = true
				move = -1
				if x <= 1265: targets = [1200]
		17:
			targets = [295,535,775,1015,1390,1735,2080,2425,2780]
		18:
			targets = [265,1190,1470,2560,2950]
			for i in range(2):
				var car = level.trolleys[i]
				var foot: float = x - car.position.x
				if p.is_on_floor() and absf(y - car.position.y) < 2 and car.position.x < car.limit:
					var pad := 185 if i == 0 else 84
					if foot >= pad: move = 0
		19:
			targets = [1040,2040,3120,3500]
			# Jump through the first live sweep, freeze through the two double scans.
			targets.push_front(515)
			for post in level.scanners:
				var distance: float = post.position.x - x
				if post.passes == 2 and distance > 0 and distance <= 420 and not post.done:
					move = 0
		20:
			targets = [330,575,820,1065,1440,1785,2130,2475,2960,3430]
	var jump := false
	for mark in targets:
		if x >= mark and not fired.has(mark) and p.is_on_floor():
			jump = true
			fired[mark] = true
			break
	_key("move_right", move == 1)
	_key("move_left", move == -1)
	_key("jump",jump)
	return false

func _key(action: String, pressed: bool) -> void:
	route_input.send(root, action, pressed)

func _fail(reason: String) -> bool:
	push_error("Stage %d tick %d at %s: %s" % [stage,ticks,level.player.position,reason])
	quit(1)
	return false


# Exercise all retry patterns together. Real misses and checkpoint retries
# are covered separately by check_railway_traps.gd.
func _prime_rematch() -> void:
	var keys := ["lift", "shadow_150", "shadow_1240", "shadow_1300", "shadow_2740"]
	for gap in level.crossings:
		keys.append(gap.key)
	var groups := {"fan":level.fans, "car":level.trolleys, "scan":level.scanners, "bag":level.bags}
	for family in groups:
		var nodes: Array = groups[family]
		for i in nodes.size():
			keys.append("%s_%d" % [family,i])
	for key in keys:
		var marker := Node2D.new()
		level.add_child(marker)
		level.retry_clues[key] = marker
	level._retry()

func _drain() -> void:
	root.get_node("GameSound").stop_all()
	for i in 10:
		OS.delay_msec(12)
		await process_frame
	quit()
