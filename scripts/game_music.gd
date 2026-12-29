extends Node
## Autoload. One quiet loop per chapter that carries on through retries and
## stage changes. Kept apart from GameSound so effects and music mute separately.
const SAVE_PATH := "user://music.cfg"
const BUS := &"Music"
const LEVEL := -15.0
const DUCKED := -25.0
var player := AudioStreamPlayer.new()
var track := ""
var muted := false
var fade: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	AudioServer.add_bus()
	AudioServer.set_bus_name(AudioServer.bus_count - 1, BUS)
	player.bus = BUS
	add_child(player)
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		muted = config.get_value("music", "muted", false)

func play(key: String) -> void:
	var path := "res://assets/music/%s.ogg" % key
	if key == track and player.playing:
		_slide(LEVEL)
		return
	track = key
	# Headless test runs have nobody listening.
	if muted or DisplayServer.get_name() == "headless" or not ResourceLoader.exists(path): return
	var stream: AudioStreamOggVorbis = load(path)
	stream.loop = true
	player.stream = stream
	player.volume_db = -40
	player.play()
	_slide(LEVEL)

func duck(on: bool) -> void:
	if player.playing: _slide(DUCKED if on else LEVEL)

func _slide(level: float) -> void:
	if fade: fade.kill()
	fade = create_tween()
	fade.tween_property(player, "volume_db", level, .5)

func toggle() -> void:
	muted = not muted
	if muted: player.stop()
	else: play(track)
	var config := ConfigFile.new()
	config.set_value("music", "muted", muted)
	if config.save(SAVE_PATH) != OK:
		push_warning("Could not save the music preference.")
