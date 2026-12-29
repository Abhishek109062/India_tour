extends RefCounted
## Aaj Ka Chakkar: one shared course per calendar day, built from handmade
## chunks. The first run of the day counts; later ones are practice.
## Everything stays on the device.
const PATH := "user://chakkar.cfg"
const CHUNKS := 10
const CUPS := 3
const TIERS := [1, 1, 2, 1, 2, 2, 3, 2, 3, 3]
## Slots lent to traps from Chapters 1 to 4.
const VISITS := [1, 4, 8]
## Scenes whose chapter script lends its traps, sky and verb.
const THEMES := [41, 51, 61, 66, 71]
const NAMES := {41: "ROOFTOPS", 51: "MONSOON", 61: "THE FAIR", 66: "MAGIC HAT", 71: "FILM SET"}
## Empty outside a daily run. The scene reads it when it starts.
static var run := {}
static var save_records := true

## Whole days since 1970 on the player's own clock.
static func today() -> int:
	var bias := int(Time.get_time_zone_from_system().bias) * 60
	return int(floor((Time.get_unix_time_from_system() + bias) / 86400.0))

static func theme(day: int) -> int: return THEMES[posmod(day, THEMES.size())]

static func load_file() -> ConfigFile:
	var file := ConfigFile.new()
	if FileAccess.file_exists(PATH): file.load(PATH)
	return file

static func begin(host: Node, day := today()) -> void:
	start(load_file(), day)
	load("res://scripts/chapters.gd").ulta = false
	load("res://scripts/chapters.gd").play(host, run.stage)

## Starting spends the day's counted run, so quitting early is still a run.
static func start(file: ConfigFile, day: int) -> void:
	var last := int(file.get_value("day", "last", -1))
	run = {"seed":day, "stage":theme(day), "practice":last == day, "live":false}
	if run.practice: return
	file.set_value("day", "streak", int(file.get_value("day", "streak", 0)) + 1 if last == day - 1 else 1)
	file.set_value("day", "last", day)
	file.set_value("day", "score", 0)
	_save(file)

static func reached(file: ConfigFile, score: int) -> void:
	if run.is_empty() or run.practice: return
	file.set_value("day", "score", maxi(score, int(file.get_value("day", "score", 0))))
	file.set_value("day", "best", maxi(score, int(file.get_value("day", "best", 0))))
	_save(file)

static func _save(file: ConfigFile) -> void:
	if save_records and file.save(PATH) != OK: push_warning("Could not save the daily run.")

## A short status for the title page.
static func status(file: ConfigFile, day: int) -> String:
	if int(file.get_value("day", "last", -1)) != day: return "NEW TODAY"
	return "%d / %d TODAY" % [int(file.get_value("day", "score", 0)), CHUNKS]

static func streak(file: ConfigFile, day: int) -> int:
	return int(file.get_value("day", "streak", 0)) if int(file.get_value("day", "last", -1)) >= day - 1 else 0
