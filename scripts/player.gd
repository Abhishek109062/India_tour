extends CharacterBody2D

signal fell
signal exited
signal died
signal jumped

const SHEET = preload("res://assets/references/generated-street-spritesheet.png")
const GameFX = preload("res://scripts/game_fx.gd")
# Source rectangles end at the soles, with airborne strides slightly lifted.
const RUN = [
	Rect2(440,76,102,144), Rect2(620,76,116,132),
	Rect2(820,76,90,144), Rect2(1002,76,114,144),
	Rect2(1184,76,114,141), Rect2(1364,76,120,132)
]
var sprite := Sprite2D.new()
var elapsed := 0.0
var spawn: Vector2
var finished := false
var level_width := 1280.0
var exit_x := 1160.0
var fall_y := 620.0
var entering := false
var exit_target := Vector2.ZERO
var replay_on_jump := true
var invert_horizontal := false
var traction := 1.0
var dying := false
var death_time := 0.0
var death_label := Label.new()
var shadow: Polygon2D
var squash := Vector2.ONE
var was_on_floor := true
var edge_grace := 0.0
var jump_buffer := 0.0
const TouchControls = preload("res://scripts/touch_controls.gd")
var controls: TouchControls
const Cast = preload("res://scripts/cast.gd")
var dust := Color("#e8dfd0")
var floor_sound := "walk"
var skidding := false
var step_delay := 0.0
var last_step_frame := -1
var step_toggle := false


# Chapter verbs. All off by default, so earlier chapters keep their exact feel.
signal glided(open: bool)
signal shouted
const GLIDE_FALL := 85.0
var can_glide := false
var gliding := false
var glide_spent := false
var can_flip := false
var flip_spent := false
var can_cut := false
var cut_spent := false
var water_y := INF
var pull := 1.0
var hitbox := CollisionShape2D.new()

func afloat() -> bool:
	return position.y - 34 > water_y

## Turn gravity over. Feet stay the origin, so position.y is the ceiling's edge.
func set_pull(value: float) -> void:
	if pull == value: return
	pull = value
	up_direction = Vector2(0, -pull)
	# Pivot around the body so the flip never pushes the runner into a floor.
	position.y += 76.0 * pull
	hitbox.position.y = -38.0 * pull
	velocity.y *= .35
	sprite.flip_v = pull < 0
	edge_grace = 0.0

func _set_glide(open: bool) -> void:
	if gliding == open: return
	gliding = open
	glide_spent = true
	if open: velocity.y = minf(velocity.y, -60)
	glided.emit(open)

func _ready() -> void:
	spawn = position
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(32, 76)
	hitbox.shape = bounds
	hitbox.position.y = -38
	add_child(hitbox)
	sprite.texture = Cast.texture()
	dust = Color(Cast.info().dust)
	sprite.region_enabled = true
	sprite.region_filter_clip_enabled = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * 0.6
	shadow = GameFX.ground_shadow(self, 19.0, 5.5, -1.0)
	add_child(sprite)
	death_label.text = Cast.info().cry
	death_label.position = Vector2(-110, -137)
	death_label.size.x = 220
	death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_label.add_theme_font_size_override("font_size", 28)
	death_label.add_theme_color_override("font_color", Color("#f7c248"))
	death_label.add_theme_color_override("font_outline_color", Color("#242535"))
	death_label.add_theme_constant_override("outline_size", 6)
	add_child(death_label)
	death_label.hide()
	_idle()

func _pose(region: Rect2, lift := 0.0) -> void:
	region = Cast.frame(region)
	sprite.region_rect = region
	sprite.position.y = (-region.size.y * 0.3 - lift) * pull

func _idle() -> void:
	_pose(Rect2(75,76,94,144))

func respawn() -> void:
	dying = false
	entering = false
	finished = false
	invert_horizontal = false
	set_pull(1.0)
	_set_glide(false)
	glide_spent = false
	flip_spent = false
	cut_spent = false
	traction = 1.0
	edge_grace = 0.0
	jump_buffer = 0.0
	position = spawn
	velocity = Vector2.ZERO
	sprite.scale = Vector2.ONE * 0.6
	squash = Vector2.ONE
	was_on_floor = true
	if shadow != null:
		shadow.show()
	sprite.rotation = 0.0
	sprite.modulate = Color.WHITE
	death_label.position.y = -137
	death_label.hide()
	sprite.flip_h = false
	elapsed = 0
	last_step_frame = -1
	skidding = false
	step_delay = 0
	_idle()

func die(cause: String) -> void:
	if dying or finished or entering:
		return
	dying = true
	death_time = 0.65
	velocity = Vector2.ZERO
	if cause == "fall":
		_pose(Rect2(771, 328, 120, 141))
	else:
		_pose(Rect2(1003, 299, 136, 183))
	match cause:
		"fall": GameFX.play(self, "fall", -6)
		"shadow": GameFX.play(self, "shadow", -5, 1.15)
		"fan": GameFX.play(self, "zap", -5, .75)
		_: GameFX.play(self, "ouch", -4)
	if shadow != null:
		shadow.hide()
	death_label.show()

func begin_door_entry(target: Vector2) -> void:
	entering = true
	exit_target = target
	velocity = Vector2.ZERO
	GameFX.play(self, "tap", -9, .82)

func wants_jump() -> bool:
	return Input.is_action_just_pressed("jump") or (controls != null and controls.swiped)

func _physics_process(delta: float) -> void:
	if dying:
		death_time -= delta
		# An impatient jump cuts the animation short.
		if death_time < 0.45 and wants_jump():
			death_time = 0.0
		var progress := 1.0 - maxf(0.0, death_time) / 0.65
		sprite.rotation = progress * 0.65
		sprite.scale = Vector2.ONE * (0.6 - progress * 0.2)
		sprite.modulate.a = 1.0 - progress * 0.7
		death_label.position.y = -137 - progress * 28
		if death_time <= 0.0:
			dying = false
			died.emit()
		return
	if entering:
		global_position = global_position.move_toward(exit_target, 145.0 * delta)
		sprite.scale = Vector2.ONE * lerpf(0.6, 0.25, 1.0 - global_position.distance_to(exit_target) / 70.0)
		if global_position.distance_to(exit_target) < 3.0:
			entering = false
			finished = true
			exited.emit()
		return
	if finished:
		if replay_on_jump and wants_jump():
			get_tree().reload_current_scene()
		return
	var wet := afloat()
	if wet:
		# Float up to the chest. A stroke briefly beats the water.
		var depth := position.y - 34 - water_y
		if velocity.y > -170: velocity.y = lerpf(velocity.y, clampf(-depth * 7, -230, 160), minf(1, delta * 9))
		else: velocity.y += 760.0 * delta
	else:
		velocity.y += 980.0 * pull * delta
	if gliding: velocity.y = minf(velocity.y, GLIDE_FALL)
	var move_dir := Input.get_axis("move_left", "move_right")
	if move_dir == 0 and controls:
		move_dir = controls.axis
	if invert_horizontal:
		move_dir = -move_dir
	if traction >= 1.0:
		velocity.x = move_dir * (225.0 if wet else 300.0)
	else:
		var accel := 680.0 if move_dir != 0.0 else 190.0
		velocity.x = move_toward(velocity.x, move_dir * 300.0, accel * delta)
	# A thumb tap just before touchdown or a few frames off a ledge still counts.
	jump_buffer = 0.10 if wants_jump() else maxf(0, jump_buffer - delta)
	edge_grace = 0.067 if is_on_floor() and velocity.y * pull >= 0 else maxf(0, edge_grace - delta)
	if jump_buffer > 0 and wet and not is_on_floor() and velocity.y > -170:
		jump_buffer = 0
		velocity.y = -430
		GameFX.play(self, "paddle", -9)
		GameFX.burst_dust(get_parent(), Vector2(position.x, water_y), Color("#d8f4ff"), 6, z_index + 1)
		jumped.emit()
	elif can_glide and not wet and jump_buffer >= .1 and edge_grace <= 0 and not is_on_floor():
		# The same swipe that jumps opens the kite, and closes it early.
		if gliding: _set_glide(false)
		elif not glide_spent:
			_set_glide(true)
			jump_buffer = 0
	elif can_flip and not wet and jump_buffer >= .1 and edge_grace <= 0 and not is_on_floor() and not flip_spent:
		jump_buffer = 0
		flip_spent = true
		set_pull(-pull)
		GameFX.play(self, "flip", -5)
		GameFX.burst_dust(get_parent(), position, Color("#e7a8ff"), 9, z_index + 1)
	elif can_cut and not wet and jump_buffer >= .1 and edge_grace <= 0 and not is_on_floor() and not cut_spent:
		# The set holds still. The stage does the freezing.
		jump_buffer = 0
		cut_spent = true
		GameFX.play(self, "clap", -2)
		shouted.emit()
	if jump_buffer > 0 and edge_grace > 0 and velocity.y * pull >= 0:
		jump_buffer = 0
		edge_grace = 0
		velocity.y = -470 * pull
		squash = Vector2(0.86, 1.16)
		GameFX.play(self, "leap", -8)
		GameFX.burst_dust(get_parent(), position, dust, 5, z_index - 1)
		jumped.emit()
	var impact_speed := velocity.y * pull
	step_delay = maxf(0, step_delay - delta)
	move_and_slide()
	var grounded := is_on_floor()
	if grounded:
		flip_spent = false
		cut_spent = false
		_set_glide(false)
		glide_spent = false
	var sliding := grounded and traction < 1 and absf(velocity.x) > 45
	if sliding and not skidding:
		GameFX.play(self, "skid", -8)
	skidding = sliding
	if grounded and not was_on_floor:
		if impact_speed > 250:
			GameFX.play(self, "landing", lerpf(-12, -4, smoothstep(250, 570, impact_speed)))
			if floor_sound != "walk":
				_footstep(-12)
			step_delay = .14
		elif impact_speed > 100 and absf(velocity.x) > 0 and step_delay <= 0:
			_footstep(-10)
		squash = Vector2(1.16, 0.86)
		GameFX.burst_dust(get_parent(), position, dust.darkened(.05), 5, z_index - 1)
	was_on_floor = grounded
	squash = squash.lerp(Vector2.ONE, minf(1.0, delta * 14.0))
	sprite.scale = Vector2(0.6 * squash.x, 0.6 * squash.y)
	if shadow != null:
		shadow.visible = grounded and pull > 0
	position.x = clampf(position.x, 36, level_width - 36)
	if position.y > fall_y or (pull < 0 and position.y < -40):
		fell.emit()
		return
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0
	var rise := velocity.y * pull
	if not is_on_floor():
		last_step_frame = -1
		_pose(Rect2(314,308,110,142) if rise < -90 else (Rect2(546,292,122,129) if rise < 90 else Rect2(771,328,120,141)))
	elif position.x >= exit_x:
		last_step_frame = -1
		begin_door_entry(Vector2(exit_x + 15, position.y - 28))
	elif velocity.x != 0:
		elapsed += delta
		var frame := int(elapsed * 12) % RUN.size()
		if frame != last_step_frame and frame in [1, 4] and not skidding and step_delay <= 0:
			_footstep(-9)
		last_step_frame = frame
		_pose(RUN[frame], 6.0 if frame in [1,5] else 0.0)
	else:
		elapsed = 0
		last_step_frame = -1
		_idle()

func _footstep(db: float) -> void:
	var surface := floor_sound
	for i in get_slide_collision_count():
		var hit := get_slide_collision(i)
		if hit.get_normal().y < -.7 and hit.get_collider().is_in_group("timber"):
			surface = "wood"
			break
	step_toggle = not step_toggle
	GameFX.play(self, surface + ("_a" if step_toggle else "_b"), db)
	step_delay = .14
