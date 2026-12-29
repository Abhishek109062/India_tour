extends Node
## Autoload. Short sounds can ring across a scene change without retaining the scene.
const FX = preload("res://scripts/game_fx.gd")
const BUS := &"Effects"
const VOICES := 10
const TRIM := {
	"tt_whistle": -5, "sweep": -2, "boing": -4, "zap": -3, "cow_moo": -3,
	"auto_horn": -6, "phatak_ding": -4, "station_chime": -2, "spray": -4,
	"walk_a": -3, "walk_b": -3, "wood_a": -2, "wood_b": -2, "landing": -2,
	"shutter_clank": -2, "retry": -2, "leap": -1, "tap": -2, "metal_a": -1, "metal_b": -1,
}
const COOLDOWN := {"roll": .35, "shunt": .25, "shutter": .18, "skid": .45, "landing": .14}
const IMPORTANT := ["fall", "ouch", "tap", "victory", "ticket", "leap", "retry", "camera", "dhol"]
var voices: Array[AudioStreamPlayer] = []
var next_time := {}
var settings_path := "user://audio.cfg"
var percent := 100
var muted := false
var bus_index: int
var variation := RandomNumberGenerator.new()

func _ready() -> void:
	bus_index = AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus_index, BUS)
	var limiter := AudioEffectHardLimiter.new()
	limiter.ceiling_db = -1.5
	AudioServer.add_bus_effect(bus_index, limiter)
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		voice.bus = BUS
		add_child(voice)
		voices.append(voice)
	load_settings()

func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(settings_path) == OK:
		percent = clampi(config.get_value("effects", "percent", 100), 10, 100)
		muted = config.get_value("effects", "muted", false)
	_apply_volume()

func adjust(change: int) -> void:
	# The centre button toggles mute without losing the previous volume.
	if change == 0:
		muted = not muted
	else:
		var target := percent if muted and change > 0 else percent + change
		muted = target <= 0
		percent = clampi(target, 10, 100)
	_apply_volume()
	var config := ConfigFile.new()
	config.set_value("effects", "percent", percent)
	config.set_value("effects", "muted", muted)
	if config.save(settings_path) != OK:
		push_warning("Could not save sound preferences.")

func _apply_volume() -> void:
	if muted:
		stop_all()
	AudioServer.set_bus_mute(bus_index, muted)
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(percent / 100.0))

func stop_all() -> void:
	for voice in voices:
		voice.stop()
	next_time.clear()

func _voice(important: bool) -> AudioStreamPlayer:
	# Leave two channels for a jump, ticket or failure during a busy trap.
	for i in (VOICES if important else VOICES - 2):
		if not voices[i].playing:
			return voices[i]
	if not important:
		return null
	var quietest := voices[0]
	for voice in voices:
		if voice.volume_db < quietest.volume_db:
			quietest = voice
	return quietest

func play_cue(key: String, db: float, pitch: float) -> void:
	if muted:
		return
	if not FX.SFX.has(key):
		push_warning("Unknown effect " + key)
		return
	var now := Engine.get_physics_frames() / float(Engine.physics_ticks_per_second)
	if now < next_time.get(key, -1.0):
		return
	var voice := _voice(key in IMPORTANT)
	if voice == null:
		return
	next_time[key] = now + COOLDOWN.get(key, .055)
	voice.stream = FX.SFX[key]
	voice.volume_db = minf(0, db + TRIM.get(key, 0))
	# Keep signal pitches stable. Only vary repeated physical foley.
	if key.begins_with("walk_") or key.begins_with("wood_") or key.begins_with("metal_") or key in ["landing", "leap", "roll", "crack", "ouch"]:
		pitch *= variation.randf_range(.95, 1.05)
	voice.pitch_scale = pitch
	voice.play()
