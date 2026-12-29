extends RefCounted
## Repeat the existing routes using the viewport, including chapter endings.
var gestures := OS.get_cmdline_user_args().has("--gestures")

func send(view: Viewport, action: String, down: bool) -> void:
	if not gestures:
		if down != Input.is_action_pressed(action):
			if down: Input.action_press(action)
			else: Input.action_release(action)
		return
	var size := view.get_visible_rect().size
	if action == "jump":
		if not down: return
		var start := size * Vector2(.78,.7)
		_touch(view, 2, start, true)
		var drag := InputEventScreenDrag.new()
		drag.index = 2
		drag.position = start - Vector2(0,75)
		view.push_input(drag, true)
		_touch(view, 2, drag.position, false)
	else:
		var controls = view.get_tree().current_scene.get_node("TouchControls")
		var center: Vector2 = controls.stick.position
		var side := -1 if action == "move_left" else 1
		if down and controls.axis * side <= 0:
			if not controls.contacts.has(0):
				_touch(view, 0, center, true)
			var drag := InputEventScreenDrag.new()
			drag.index = 0
			drag.position = center + Vector2(side * 60, 0)
			view.push_input(drag, true)
		elif not down and controls.axis * side > 0:
			_touch(view, 0, center, false)

func _touch(view: Viewport, id: int, pos: Vector2, down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = id
	event.position = pos
	event.pressed = down
	view.push_input(event, true)

## Let the visiting traps of guests.gd adjust a hand-written route.
func visit(level: Node, move: int, jump: bool) -> Array:
	if not level.guests: return [move, jump]
	var plan := {"drive":float(move), "jump":jump}
	for rig in level.guests.rigs: rig.pilot(level.player, plan)
	return [int(signf(plan.drive)), plan.jump and not plan.get("hold", false)]
