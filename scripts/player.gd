extends CharacterBody2D

signal fell
signal exited
signal died
signal jumped

const SHEET = preload("res://assets/references/generated-street-spritesheet.png")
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
var dying := false
var death_time := 0.0
var death_label := Label.new()

func _ready() -> void:
	spawn = position
	var hitbox := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(32, 76)
	hitbox.shape = bounds
	hitbox.position.y = -38
	add_child(hitbox)
	sprite.texture = SHEET
	sprite.region_enabled = true
	sprite.region_filter_clip_enabled = true
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.scale = Vector2.ONE * 0.6
	add_child(sprite)
	death_label.text = "OUCH!"
	death_label.position = Vector2(-52, -137)
	death_label.size.x = 104
	death_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	death_label.add_theme_font_size_override("font_size", 28)
	death_label.add_theme_color_override("font_color", Color("#f7c248"))
	death_label.add_theme_color_override("font_outline_color", Color("#242535"))
	death_label.add_theme_constant_override("outline_size", 6)
	add_child(death_label)
	death_label.hide()
	_idle()

func _pose(region: Rect2, lift := 0.0) -> void:
	sprite.region_rect = region
	sprite.position.y = -region.size.y * 0.3 - lift

func _idle() -> void:
	_pose(Rect2(75,76,94,144))

func respawn() -> void:
	dying = false
	entering = false
	finished = false
	position = spawn
	velocity = Vector2.ZERO
	sprite.scale = Vector2.ONE * 0.6
	sprite.rotation = 0.0
	sprite.modulate = Color.WHITE
	death_label.position.y = -137
	death_label.hide()
	sprite.flip_h = false
	elapsed = 0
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
	death_label.show()

func begin_door_entry(target: Vector2) -> void:
	entering = true
	exit_target = target
	velocity = Vector2.ZERO

func _physics_process(delta: float) -> void:
	if dying:
		death_time -= delta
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
		if replay_on_jump and Input.is_action_just_pressed("jump"):
			get_tree().reload_current_scene()
		return
	velocity.y += 980.0 * delta
	velocity.x = Input.get_axis("move_left", "move_right") * 300
	if is_on_floor() and Input.is_action_just_pressed("jump"):
		velocity.y = -470
		jumped.emit()
	move_and_slide()
	position.x = clampf(position.x, 36, level_width - 36)
	if position.y > fall_y:
		fell.emit()
		return
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0
	if not is_on_floor():
		_pose(Rect2(314,308,110,142) if velocity.y < -90 else (Rect2(546,292,122,129) if velocity.y < 90 else Rect2(771,328,120,141)))
	elif position.x >= exit_x:
		begin_door_entry(Vector2(exit_x + 15, position.y - 28))
	elif velocity.x != 0:
		elapsed += delta
		var frame := int(elapsed * 12) % RUN.size()
		_pose(RUN[frame], 6.0 if frame in [1,5] else 0.0)
	else:
		elapsed = 0
		_idle()
