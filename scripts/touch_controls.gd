extends CanvasLayer
## Only a contact starting on the joystick steers. Any finger can swipe to jump.
const RADIUS := 76.0
const DEAD_ZONE := 11.0
const TRAVEL := 46.0
const FREE := -2
const SWIPE := 42.0
const REARM := 28.0
const MOUSE := -1
var contacts := {}
var stick := Node2D.new()
var owner_id := FREE
var axis := 0.0
var jump_pending := false
var swiped := false
var pause_button: Button

func _ready() -> void:
	# Latch the swipe before the stage and player read this physics tick.
	process_physics_priority = -100
	stick.name = "Joystick"
	stick.draw.connect(_draw_stick)
	add_child(stick)
	visibility_changed.connect(_clear)

func fit_joystick(safe: Rect2) -> void:
	_clear()
	stick.position = Vector2(safe.position.x + 136, safe.end.y - 140).round()

func _draw_stick() -> void:
	# A translucent ring and a sliding thumb keep the platform visible.
	var ink := Color("#0c192e")
	var cream := Color("#fff4d3")
	var gold := Color("#ffc450")
	stick.draw_circle(Vector2.ZERO, RADIUS, Color("#101b344d"))
	stick.draw_arc(Vector2.ZERO, RADIUS, 0, TAU, 64, Color("#101b3499"), 6.0, true)
	stick.draw_arc(Vector2.ZERO, RADIUS, 0, TAU, 64, Color("#ffdf94cf"), 2.5, true)
	for side in [-1, 1]:
		var mark := PackedVector2Array([Vector2(side*48,-10), Vector2(side*59,0), Vector2(side*48,10)])
		stick.draw_polyline(mark, ink, 8.0, true)
		stick.draw_polyline(mark, cream, 4.0, true)
	var knob := Vector2(roundf(axis * TRAVEL), 0)
	stick.draw_circle(knob, 32, ink)
	stick.draw_circle(knob, 29, gold if owner_id != FREE else cream)
	stick.draw_circle(knob, 24, Color("#116c73"))
	for x in [-7, 0, 7]:
		stick.draw_line(knob + Vector2(x,-7), knob + Vector2(x,7), cream, 3.0)

func _process(delta: float) -> void:
	if not visible or not pause_button: return
	var feet: Vector2 = get_parent().player.get_global_transform_with_canvas().origin
	var near_player := (feet - Vector2(0,36)).distance_to(stick.position) < RADIUS + 52
	var opacity := .88 if owner_id != FREE else .58
	if near_player:
		opacity *= .52
	stick.modulate.a = move_toward(stick.modulate.a, opacity, delta * 7)


func _input(event: InputEvent) -> void:
	if not visible or not pause_button:
		return
	if event is InputEventScreenTouch:
		if event.canceled:
			_end(event.index)
		elif event.pressed:
			_begin(event.index, event.position)
		else:
			_drag(event.index, event.position)
			_end(event.index)
	elif event is InputEventScreenDrag:
		_drag(event.index, event.position)
	elif event.device != InputEvent.DEVICE_ID_EMULATION:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_begin(MOUSE, event.position)
			else:
				_drag(MOUSE, event.position)
				_end(MOUSE)
		elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_drag(MOUSE, event.position)

func _begin(id: int, pos: Vector2) -> void:
	if pause_button.get_global_rect().has_point(pos):
		return
	contacts[id] = {"anchor":pos, "armed":true}
	if owner_id == FREE and pos.distance_to(stick.position) <= RADIUS + 14:
		owner_id = id
		_steer(pos)

func _steer(pos: Vector2) -> void:
	var offset := pos.x - stick.position.x
	axis = signf(offset) * clampf((absf(offset) - DEAD_ZONE) / (TRAVEL - DEAD_ZONE), 0.0, 1.0)
	stick.queue_redraw()

func _drag(id: int, pos: Vector2) -> void:
	if not contacts.has(id):
		return
	var finger: Dictionary = contacts[id]
	if id == owner_id:
		_steer(pos)
	var rise: Vector2 = finger.anchor - pos
	if not finger.armed:
		# Reset after the thumb moves down, never during the same upward stroke.
		if rise.y > 0:
			finger.anchor = pos
		elif rise.y <= -REARM:
			finger.anchor = pos
			finger.armed = true
	elif rise.y < 0 or absf(rise.x) > maxf(SWIPE, rise.y):
		finger.anchor = pos
	elif rise.y >= SWIPE:
		jump_pending = true
		finger.armed = false
		finger.anchor = pos

func _end(id: int) -> void:
	contacts.erase(id)
	if id == owner_id:
		_release_stick()

func _release_stick() -> void:
	owner_id = FREE
	axis = 0.0
	stick.queue_redraw()

func _physics_process(_delta: float) -> void:
	# Even a swipe that finished between physics ticks produces a single jump.
	swiped = jump_pending
	jump_pending = false

func _clear() -> void:
	contacts.clear()
	_release_stick()
	jump_pending = false
	swiped = false

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_WM_WINDOW_FOCUS_OUT]:
		_clear()

func _exit_tree() -> void:
	_clear()
