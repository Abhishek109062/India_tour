extends RefCounted
## Stable IDs belong to saves. Chapter order belongs to this list.
const SAVE_PATH := "user://street_records.cfg"
const HOME := "res://scenes/front.tscn"
const BOOK := [
	{"title":"The Forgotten Ticket", "short":"STREETS", "first":1,
	"scene":"res://scenes/street_%02d.tscn", "night":false, "floor_sound":"walk", "music":"streets",
	"intro":[["DIDI", "Arre! I left my ticket at the chai stall!", "checkpoint"],
		["YOU", "Found it! Central Station, right?", "ticket"],
		["DIDI", "Haan! The train leaves in ten minutes!", "auto_horn"]]},
	{"title":"Last Local", "short":"RAILWAY", "first":11,
	"scene":"res://scenes/rail_%02d.tscn", "night":true, "floor_sound":"metal", "music":"railway",
	"intro":[["DIDI", "Made it! Thanks, chhotu. How are you getting home?", "station_chime"],
		["YOU", "Easy. I’ll take the local.", "tap"],
		["ANNOUNCEMENT", "Last train of the night. Now boarding.", "tt_whistle"]]},
	{"title":"Joota Chupai", "short":"WEDDING", "first":21,
	"scene":"res://scenes/wedding_%02d.tscn", "night":true, "floor_sound":"wood", "wedding":true, "music":"wedding",
	"intro":[["MAA", "Off the last local? Come to your cousin’s wedding!","phatak_ding"],
		["COUSIN", "We hid the groom’s shoes. I only remember one spot.","dhol"],
		["YOU", "Both shoes before the family photo? Bas, coming!","ticket"]]},
	{"title":"Lunch Break", "short":"OFFICE", "first":31,
	"scene":"res://scenes/office_%02d.tscn", "night":false, "floor_sound":"walk", "office":true, "music":"office",
	"intro":[["DIDI", "Arre chhotu! One stamp before 2 PM lunch!","station_chime"],
		["YOU", "One stamp? Easy. Back in five!","tap"],
		["CLERK", "Form filled? Go to Counter 4. Maybe.","slap_thud"]]},
	{"title":"Kati Patang", "short":"ROOFTOPS", "first":41,
	"scene":"res://scenes/patang_%02d.tscn", "night":false, "floor_sound":"walk", "theme":"patang", "music":"patang",
	"controls":"Swipe up to jump   •   Swipe again in the air for the kite",
	"intro":[["DADAJI", "Someone cut my lucky kite! It flew over the rooftops.","flutter"],
		["YOU", "I’ll take this one and follow it!","kite_open"],
		["DADAJI", "Back before sunset, beta. Mind the papads.","papad"]]},
	{"title":"Baarish", "short":"MONSOON", "first":51,
	"scene":"res://scenes/baarish_%02d.tscn", "night":false, "floor_sound":"walk", "theme":"baarish", "music":"baarish",
	"controls":"Swipe up to jump   •   In water, swipe up to swim",
	"intro":[["NANI", "Papa forgot his tiffin! His office is just across town.","tap"],
		["YOU", "Ten minutes, Nani. It’s hardly raining.","drip"],
		["NANI", "Beta… that’s not the street. That’s the river.","thunder"]]},
	{"title":"Mela", "short":"THE FAIR", "first":61,
	"scene":"res://scenes/mela_%02d.tscn", "night":true, "floor_sound":"wood", "theme":"mela", "music":"mela",
	"controls":"Swipe up to jump   •   Purple light turns you over",
	"intro":[["ANNOUNCEMENT", "Golu, wherever you are, come to the main stage.","station_chime"],
		["YOU", "Golu? That’s my cousin! I looked away for one jalebi!","wah"],
		["JAADUGAR", "Seek him, beta. But at my mela, up is down.","flip"]]},
	{"title":"Lights, Camera, Panga", "short":"FILM SET", "first":71,
	"scene":"res://scenes/filmy_%02d.tscn", "night":true, "floor_sound":"wood", "theme":"filmy", "music":"filmy",
	"controls":"Swipe up to jump   •   Swipe again in the air to shout CUT!",
	"intro":[["HAWALDAR", "Lost children, this way. Oh. This is a film shoot.","station_chime"],
		["DIRECTOR", "You! Same height, same shirt! My stunt double has run away!","clap"],
		["YOU", "Stunts? I only came for my cousin. Which way is out?","wah"]]},
]
const CHAPTER_SIZE := 10
## Set by the chapter map. Stage scenes read it when they start.
static var ulta := false
# Total seconds for the FAST medal, deaths included. Each is the route bot's
# clean time plus roughly a third.
const PAR := {
	1: 12.0, 2: 14.0, 3: 21.0, 4: 28.0, 5: 25.0, 6: 37.0, 7: 25.0, 8: 23.0, 9: 27.0, 10: 33.0,
	11: 17.0, 12: 19.0, 13: 16.0, 14: 20.0, 15: 23.0, 16: 19.0, 17: 21.0, 18: 25.0, 19: 33.0, 20: 19.0,
	21: 29.0, 22: 31.0, 23: 34.0, 24: 38.0, 25: 39.0, 26: 39.0, 27: 45.0, 28: 45.0, 29: 53.0, 30: 67.0,
	31: 28.0, 32: 26.0, 33: 29.0, 34: 35.0, 35: 33.0, 36: 46.0, 37: 45.0, 38: 43.0, 39: 56.0, 40: 74.0,
	41: 22.0, 42: 24.0, 43: 28.0, 44: 29.0, 45: 30.0, 46: 37.0, 47: 39.0, 48: 40.0, 49: 37.0, 50: 47.0,
	51: 23.0, 52: 24.0, 53: 32.0, 54: 31.0, 55: 41.0, 56: 40.0, 57: 44.0, 58: 48.0, 59: 48.0, 60: 59.0,
	61: 20.0, 62: 26.0, 63: 29.0, 64: 29.0, 65: 30.0, 66: 33.0, 67: 44.0, 68: 51.0, 69: 42.0, 70: 63.0,
	71: 25.0, 72: 28.0, 73: 32.0, 74: 30.0, 75: 47.0, 76: 40.0, 77: 39.0, 78: 46.0, 79: 48.0, 80: 62.0,
}
const STORY_LINES := {
	1: ["HOME LANE", "Didi left her train ticket! Reach Central Station."],
	2: ["BUS STOP", "Bus cancelled again. Guess we're walking..."],
	3: ["GARAGE LANE", "Shortcuts in India? Famous last words."],
	4: ["MARKET LANE", "Road under repair... since 2019."],
	5: ["TWO-LEVEL CROSSING", "Halfway to the station. Still on time!"],
	6: ["STAIRWAY LANE", "Didi just called. Where have you reached?"],
	7: ["FLYOVER APPROACH", "The station is just past the flyover."],
	8: ["OLD BAZAAR", "One last walk through the bazaar."],
	9: ["STATION ROAD", "Power cut! The station is so close."],
	10: ["CENTRAL STATION", "Didi is waiting at the gate!"],
	11: ["FOOTBRIDGE", "Didi made it! Now catch the last local home."],
	12: ["FLIP STEPS", "Two platforms. One ticket. Kya scene hai?"],
	13: ["PARCEL LIFT", "Passenger lift closed. Parcels only."],
	14: ["LEFT LUGGAGE", "Left luggage. Very expensive luggage."],
	15: ["PLATFORM SHUFFLE", "The board says Platform 5. Pakka?"],
	16: ["SHADOW SEAT", "Only one window seat left."],
	17: ["LOOSE SLEEPERS", "Maintenance finished. Apparently."],
	18: ["SHUNTING YARD", "No driver? Chalo, we’re late."],
	19: ["SIGNAL SWEEP", "Checking tickets at this hour?"],
	20: ["LAST LOCAL", "Last train home. Bas, almost there!"],
	21: ["RIBBON CUT", "The welcome arch is on hire. Time’s nearly up."],
	22: ["SAY PANEER", "The photographer wants everyone in the air."],
	23: ["BARAAT EXPRESS", "The band is leaving. Catch a ride with the baraat!"],
	24: ["BUFFET QUEUE", "The caterer promised hot food and quick service."],
	25: ["LEFT JUTTI", "Someone wrapped a shoe with the wedding gifts."],
	26: ["MUSICAL STATUES", "Nani is judging the dance competition. No cheating."],
	27: ["PHOOL JHOOLA", "The florist took the stairs away for a swing."],
	28: ["VALET PARKING", "Uncle wants his car back. The valet lost the brakes."],
	29: ["RIGHT JUTTI", "The cousins have a spotlight and a very convincing fake."],
	30: ["ONE LAST PHOTO", "Find the groom, deliver both shoes and join the photo."],
	31: ["TOKEN QUEUE", "Token 47! Only 46 ahead... right?"],
	32: ["XEROX CORNER", "Two photocopies. Front and back."],
	33: ["COUNTER FOUR", "Counter 1 sent you to Counter 4."],
	34: ["SERVER DOWN", "Server down. Try again after chai."],
	35: ["FILE MOUNTAIN", "Find your file from 2014."],
	36: ["SILENCE PLEASE", "Babu ji is napping. Walk softly!"],
	37: ["CHAI WINDOW", "Everyone’s at the chai stall. Even your form."],
	38: ["STAIRWELL B", "Lift out of order. Take the stairs."],
	39: ["BOSS’S CABIN", "1:58 PM! One signature left."],
	40: ["1:59 PM", "Stamp it before the lunch shutter drops!"],
	41: ["CHHAT PE MILO", "Dadaji’s kite went that way. Jump twice to glide."],
	42: ["PAPAD POLITICS", "Nani’s papads are drying. Tread lightly."],
	43: ["KAPDE SUKHAO", "Laundry day. The sarees are very springy."],
	44: ["TANKI FULL", "Someone left the motor on. Again."],
	45: ["BANDAR MAMA", "The monkey likes your kite."],
	46: ["HAWA BADLI", "The wind has picked up. Hold on!"],
	47: ["TEEN SEETI", "Three whistles means the dal is ready."],
	48: ["MANJHA", "Glass string everywhere. Watch your kite."],
	49: ["PECH LADAO", "The rival gang owns this sky."],
	50: ["KATI PATANG", "There it is! Catch it before sunset!"],
	51: ["HALKI BAARISH", "Light rain, they said. Bright water is safe."],
	52: ["KHULA MANHOLE", "Someone borrowed the manhole covers."],
	53: ["SHORT CIRCUIT", "Count the lamps before you swim."],
	54: ["HIGH TIDE", "Can’t climb it? Wait for the sea."],
	55: ["MOTI", "This dog can smell aloo paratha."],
	56: ["FLASH FLOOD", "Don’t look back. Really."],
	57: ["BIJLI", "Lightning never strikes twice. Usually."],
	58: ["ULTA CHHATA", "When the rain leans, don’t jump."],
	59: ["TRAFFIC JAM", "The taxi says it can swim."],
	60: ["PAPA KA TIFFIN", "The office is right there. Lunch is still warm!"],
	61: ["MELA CHALO", "Golu went towards the lights."],
	62: ["GUBBARE", "Those balloons held Golu’s weight. Barely."],
	63: ["GIANT WHEEL", "One round only. Mind your step."],
	64: ["DODGEM", "Nobody here has a licence."],
	65: ["ULTA GHAR", "The house where the ceiling is the floor."],
	66: ["JADUI TOPI", "The magician lent you a hat. Jump again to flip."],
	67: ["MAUT KA KUAN", "They ride on the walls. So can you."],
	68: ["BATTI GUL", "The purple light keeps going out."],
	69: ["JAADUGAR", "He wants his hat back."],
	70: ["GOLU KAHAN HAI", "There he is! Near the last ride!"],
	71: ["SCENE ONE", "Shout CUT in the air. Everyone stops except you."],
	72: ["NAKLI SET", "Half this set is only painted. The budget is over."],
	73: ["CLAPBOARD", "It is only a clapboard. It is also two storeys tall."],
	74: ["BODY DOUBLE", "He does whatever you did. A little late."],
	75: ["RETAKE", "The director did not like that. Again!"],
	76: ["ITEM NUMBER", "Stay off the red tiles. Smile."],
	77: ["GAADI UDAO", "The jeep is supposed to stop."],
	78: ["PAURANIK", "Mythology shoot. The arrows find you."],
	79: ["CLIMAX", "The set is on fire. Keep rolling!"],
	80: ["PICTURE ABHI BAAKI HAI", "Last shot. Somebody is stealing the exit."],
}


static func chapter(stage: int) -> int:
	for i in BOOK.size():
		if stage >= BOOK[i].first and stage < BOOK[i].first + CHAPTER_SIZE:
			return i
	return -1

static func path(stage: int) -> String:
	if stage == 1:
		return "res://scenes/main.tscn"
	var index := chapter(stage)
	return BOOK[index].scene % stage if index >= 0 else ""

static func play(host: Node, stage: int) -> void:
	var scene := path(stage)
	if scene.is_empty() or not ResourceLoader.exists(scene):
		push_error("Missing stage %d" % stage)
		return
	host.get_tree().change_scene_to_file.call_deferred(scene)

static func total(records: ConfigFile, section: String) -> int:
	return records.get_section_keys(section).size() if records.has_section(section) else 0

const MEDALS := ["TICKET", "CHAI", "FIRST TRY", "FAST"]
static func medals(records: ConfigFile, stage: int) -> Array[bool]:
	var id := str(stage)
	return [records.has_section_key("tickets", id), records.has_section_key("chai", id),
		int(records.get_value("best", id, 99)) == 1,
		float(records.get_value("time", id, 9999.0)) <= PAR.get(stage, 0.0)]

static func count(records: ConfigFile, section: String, index: int) -> int:
	var total := 0
	for i in CHAPTER_SIZE:
		if records.has_section_key(section, str(BOOK[index].first + i)):
			total += 1
	return total

# A developer clear out of order should never skip an earlier unfinished stop.
static func next_stop(records: ConfigFile, index := -1) -> int:
	for i in BOOK.size():
		if index >= 0 and index != i:
			continue
		for offset in CHAPTER_SIZE:
			var id: int = BOOK[i].first + offset
			if not records.has_section_key("best", str(id)):
				return id
	return BOOK[maxi(0,index)].first
