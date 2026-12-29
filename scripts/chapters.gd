extends RefCounted
## Stable IDs belong to saves. Chapter order belongs to this list.
const SAVE_PATH := "user://street_records.cfg"
const HOME := "res://scenes/front.tscn"
const BOOK := [
	{"title":"The Forgotten Ticket", "short":"STREETS", "first":1,
	"scene":"res://scenes/street_%02d.tscn", "night":false, "floor_sound":"walk",
	"intro":[["DIDI", "Arre! I left my ticket at the chai stall!", "checkpoint"],
		["YOU", "Found it! Central Station, right?", "ticket"],
		["DIDI", "Haan! The train leaves in ten minutes!", "auto_horn"]]},
	{"title":"Last Local", "short":"RAILWAY", "first":11,
	"scene":"res://scenes/rail_%02d.tscn", "night":true, "floor_sound":"metal",
	"intro":[["DIDI", "Made it! Thanks, chhotu. How are you getting home?", "station_chime"],
		["YOU", "Easy. I’ll take the local.", "tap"],
		["ANNOUNCEMENT", "Last train of the night. Now boarding.", "tt_whistle"]]},
	{"title":"Joota Chupai", "short":"WEDDING", "first":21,
	"scene":"res://scenes/wedding_%02d.tscn", "night":true, "floor_sound":"wood", "wedding":true,
	"intro":[["MAA", "Off the last local? Come to your cousin’s wedding!","phatak_ding"],
		["COUSIN", "We hid the groom’s shoes. I only remember one spot.","dhol"],
		["YOU", "Both shoes before the family photo? Bas, coming!","ticket"]]},
	{"title":"Lunch Break", "short":"OFFICE", "first":31,
	"scene":"res://scenes/office_%02d.tscn", "night":false, "floor_sound":"walk", "office":true,
	"intro":[["DIDI", "Arre chhotu! One stamp before 2 PM lunch!","station_chime"],
		["YOU", "One stamp? Easy. Back in five!","tap"],
		["CLERK", "Form filled? Go to Counter 4. Maybe.","slap_thud"]]},
]
const CHAPTER_SIZE := 10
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
