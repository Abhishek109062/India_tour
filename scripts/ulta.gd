extends RefCounted
## Ulta mode starts a finished stage with every trap in its changed form and no
## clues. The route bots use the same call for their --rematch runs, so each
## stage offered here has been cleared this way.
const STREET_KEYS := {
	2: ["prank","auto"], 3: ["prank","driver"], 4: ["prank","driver"],
	5: ["prank","shutter","shutter_2"],
	6: ["cart","taxi","sign","shutter_0","shutter_1"],
	7: ["traffic","uturn"], 8: ["spill","wire","cow"],
	9: ["prank","tt","gate_0","gate_1"], 10: ["prank","traffic","tt","uturn"]
}

static func prime(level: Node) -> void:
	var id: int = level.street_number
	if "rules" in level:
		# Wedding, office and every stage built with the kit.
		for key in level.rules: level.rematch[key] = true
		level._reset_room()
		return
	if id > 10:
		_railway(level)
	else:
		_street(level, id)
	for rig in level.guests.rigs:
		if not rig.key.is_empty(): _remember(level, rig.key)
	level._retry()
	level.attempt = 1

static func _remember(level: Node, key: String) -> void:
	if level.retry_clues.has(key): return
	# An empty marker keeps the changed trap without giving it away.
	var marker := Node2D.new()
	level.add_child(marker)
	level.retry_clues[key] = marker

static func _railway(level: Node) -> void:
	var keys := ["lift", "shadow_150", "shadow_1240", "shadow_1300", "shadow_2740", "shadow_2960"]
	for gap in level.crossings: keys.append(gap.key)
	var groups := {"fan":level.fans, "car":level.trolleys, "scan":level.scanners, "bag":level.bags}
	for family in groups:
		for i in groups[family].size(): keys.append("%s_%d" % [family, i])
	for key in keys: _remember(level, key)

static func _street(level: Node, id: int) -> void:
	for key in STREET_KEYS.get(id, []): _remember(level, key)
	match id:
		1,2,3,4:
			for pit in level.traps:
				pit.failed = true
				if pit.bridge: continue
				level.player.position.x = pit.left - 62
				level.player.velocity.x = 300
				level._on_player_jump_adaptive()
		5:
			level.hole_locked = true
			level.hole_target_left = 1090
			level.toll_seen = true
		7:
			level.beam_failed = true
			level.signal_auto_failed = true
			level.slab_failed = true
			level.hatch_failed = true
		8:
			level.shortcut_failed = true
			level.pit_failed = true
			level.final_pit_failed = true
		9:
			level.pf2_failed = true
			level.tile_b_failed = true
		10:
			level.beam_seen = true
			level.real_pit_failed = true
			level.carpet_failed = true
