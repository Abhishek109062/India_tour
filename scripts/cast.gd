extends RefCounted
## Playable cast. Everyone shares the runner's frames and movement, so a
## character only changes the art, the dust colour and the death cry.
const SAVE_PATH := "user://outfit.cfg"
const BASE = preload("res://assets/references/generated-street-spritesheet.png")
# Painted hats rise above the original frames. Grow both sides evenly so the
# soles stay on the floor.
const HAT_ROOM := Vector2(12, 24)
const LIST := [
	{"id":"chhotu", "name":"CHHOTU", "need":0, "cry":"OUCH!", "dust":"#e8dfd0", "line":"Runs errands. Regrets them."},
	{"id":"didi", "name":"DIDI", "need":4, "cry":"HAYE!", "dust":"#ffb3cf", "line":"Forgot the ticket. Will not discuss it."},
	{"id":"chaiwala", "name":"CHAIWALA", "need":9, "cry":"AREY!", "dust":"#e0b48a", "line":"Has seen you fall. Every time."},
	{"id":"dabbawala", "name":"DABBAWALA", "need":15, "cry":"MY DABBA!", "dust":"#fff8e2", "line":"Never late. Until today."},
	{"id":"dulha", "name":"DULHA", "need":22, "cry":"MY SAFA!", "dust":"#ffd45c", "line":"Barefoot since the wedding."},
	{"id":"babuji", "name":"BABU JI", "need":30, "cry":"COMPLAINT!", "dust":"#cfe3d2", "line":"Will file this under 2014."},
	{"id":"cricketer", "name":"CAPTAIN", "need":38, "cry":"NOT OUT!", "dust":"#8fc0ff", "line":"Asks for a review after every fall."},
	{"id":"nani", "name":"NANI", "need":46, "cry":"BETA!", "dust":"#d9c5f7", "line":"Faster than all of you."},
	{"id":"superstar", "name":"SUPERSTAR", "need":56, "cry":"RETAKE!", "dust":"#ff8a6a", "line":"Does his own stunts. Badly."},
	{"id":"director", "name":"DIRECTOR", "need":66, "cry":"CUT! CUT!", "dust":"#ffe0a0", "line":"One more take. Always one more."},
	{"id":"hawaldar", "name":"HAWALDAR", "need":76, "cry":"SEETI BAJA!", "dust":"#d9c08a", "line":"Has been chasing you since Stage 1."},
	{"id":"bhoot", "name":"BHOOT", "need":-1, "cry":"AGAIN?!", "dust":"#c9f1ff", "line":"Finish any chapter in Ulta mode."},
]
static var current := ""

static func info(id := "") -> Dictionary:
	if id.is_empty(): id = chosen()
	for who in LIST:
		if who.id == id: return who
	return LIST[0]

static func texture(id := "") -> Texture2D:
	var who := info(id)
	return BASE if who.need == 0 else load("res://assets/characters/cast/%s.png" % who.id)

## The source rectangle for a pose, with room for headgear.
static func frame(region: Rect2, id := "") -> Rect2:
	return region if info(id).need == 0 else region.grow_individual(HAT_ROOM.x, HAT_ROOM.y, HAT_ROOM.x, 0)

static func chosen() -> String:
	if current.is_empty():
		var config := ConfigFile.new()
		current = config.get_value("me", "outfit", "chhotu") if config.load(SAVE_PATH) == OK else "chhotu"
	return current

static func choose(id: String) -> void:
	current = id
	var config := ConfigFile.new()
	config.set_value("me", "outfit", id)
	if config.save(SAVE_PATH) != OK:
		push_warning("Could not save the outfit.")

static func unlocked(who: Dictionary, records: ConfigFile) -> bool:
	const Chapters = preload("res://scripts/chapters.gd")
	if who.need < 0:
		for i in Chapters.BOOK.size():
			if Chapters.count(records, "ulta", i) == Chapters.CHAPTER_SIZE: return true
		return false
	return Chapters.total(records, "tickets") >= who.need
