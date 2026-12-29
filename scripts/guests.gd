extends Node2D
## Visiting traps for the hand-built stages of Chapters 1 to 4. The level keeps
## its own route, retry memory and checkpoints. This node adds rigs to a new
## stretch or a quiet corner, and hands every miss back to the level.
const Rigs = preload("res://scripts/kit_rigs.gd")
const Traps = preload("res://scripts/guest_rigs.gd")
const GameFX = preload("res://scripts/game_fx.gd")
const HOUSE := "res://assets/environments/guests/house_%s.png"
## Extra ground at the end of a street or platform.
const EXTRA := {1: 900, 2: 800, 3: 1000, 4: 1100, 11: 700, 12: 700, 14: 800, 16: 800, 17: 1300, 18: 1000, 19: 900}
## Lobby in front of a wedding courtyard or an office annex.
const LOBBY := {
	21: 800, 22: 1250, 23: 1150, 24: 900, 25: 1250, 26: 1300, 27: 1250, 28: 1250, 29: 1750, 30: 1700,
	31: 1250, 32: 900, 33: 1300, 34: 1200, 35: 900, 36: 1200, 37: 2150, 38: 1350, 39: 2050, 40: 1950,
}
var level: Node
var player: CharacterBody2D
var rigs: Array[Rigs.Rig] = []
var saves: Array[Vector2] = []
# What a rig expects of its stage.
var clock := 0.0
var held := 0.0
var reeling := 0.0
var rewinding := false
var want_pull := 1.0
var FLOOR := 584.0

func _init(stage: Node) -> void:
	level = stage
	player = stage.player
	name = "Guests"
	z_index = maxi(1, player.z_index - 2)

func _ready() -> void:
	var id: int = level.street_number
	if id <= 10: _street(id)
	elif id <= 20: _railway(id)
	elif LOBBY.has(id): _lobby(id, level.court_start - LOBBY[id])
	for at in saves:
		var flag := Rigs.Pennant.new()
		flag.position = at - Vector2(34, 0)
		flag.wave = player.spawn.x >= at.x
		add_child(flag)
	if "rules" in level:
		for rig in rigs:
			if not rig.key.is_empty(): level.rules[rig.key] = [rig.mark, rig.quip, rig.plate]
	reset()

# --- Where the guests stand ---
func _street(id: int) -> void:
	match id:
		1:
			saves = [Vector2(1660, 578)]
			_house("a", 1960, 522)
			_house("b", 2270, 522)
			Traps.ball(self, 1740, 578, 660)
		2:
			saves = [Vector2(2230, 578)]
			_house("b", 2600, 522)
			Traps.bucket(self, 2600, 578)
		3:
			saves = [Vector2(2900, 578)]
			_house("a", 3330, 522)
			Traps.roller(self, 2990, 578, "cylinder", "Gas delivery!", 860)
		4:
			saves = [Vector2(2900, 578)]
			_house("a", 3160, 522)
			_house("b", 3760, 522)
			Traps.totka(self, 3060, 578)
			Traps.bucket(self, 3760, 578)
		5: Traps.hopper(self, 1660, 708, "goat", 0.0, -1.0)
		6: Traps.ball(self, 3260, 700, 560)
		7: Traps.hopper(self, 430, 618)
		8: Traps.burst(self, 3430, 610, "birds", "Kabootar attack!")
		9: Traps.burst(self, 2090, 610, "birds", "Night shift pigeons!")

func _railway(id: int) -> void:
	match id:
		11:
			saves = [Vector2(2310, 600)]
			Traps.crowd(self, 2760, 600)
		12:
			saves = [Vector2(2690, 600)]
			Traps.falling(self, 3130, 600, "suitcase", "Excess baggage!")
		13: Traps.falling(self, 900, 600, "suitcase", "Parcel delivered!", 380)
		14:
			saves = [Vector2(2070, 550)]
			Traps.roller(self, 2160, 550, "cart", "Side please, side!", 800)
		15: Traps.crowd(self, 1690, 600, 0.0, -1.0)
		16:
			saves = [Vector2(2960, 600)]
			Traps.ball(self, 3040, 600, 640)
		17:
			saves = [Vector2(3080, 600)]
			Traps.crowd(self, 3440, 600)
			Traps.roller(self, 3580, 600, "cart", "Side please, side!", 860)
		18:
			saves = [Vector2(3230, 330)]
			Traps.burst(self, 3560, 330, "birds", "Platform pigeons!")
			Traps.falling(self, 3960, 330, "suitcase", "Excess baggage!")
		19:
			saves = [Vector2(3800, 600)]
			Traps.crowd(self, 4120, 600)
			Traps.crowd(self, 4500, 600, 1.2)

func _lobby(id: int, x: float) -> void:
	var y := 584.0
	saves = [Vector2(level.court_start + 160, y)]
	match id:
		21: Traps.burst(self, x + 560, y, "flame", "Cold fire, hot shoes!")
		22: Traps.diver(self, x + 330, y, "drone", "Best angle, sir!")
		23: Traps.disco(self, x + 330, y)
		24: Traps.hopper(self, x + 600, y, "uncle")
		25:
			Traps.burst(self, x + 540, y, "flame", "Cold fire, hot shoes!")
			Traps.hopper(self, x + 960, y, "uncle")
		26: Traps.disco(self, x + 320, y, 10)
		27: Traps.diver(self, x + 330, y, "drone", "Best angle, sir!")
		28:
			Traps.hopper(self, x + 560, y, "uncle")
			Traps.hopper(self, x + 940, y, "uncle", 1.3)
		29:
			Traps.burst(self, x + 500, y, "flame", "Cold fire, hot shoes!")
			Traps.diver(self, x + 800, y, "drone", "Best angle, sir!")
		30:
			Traps.disco(self, x + 320, y)
			Traps.hopper(self, x + 1380, y, "uncle")
		31: Traps.diver(self, x + 330, y, "plane", "Air mail!")
		32: Traps.retake(self, x + 720, y)
		33: Traps.roller(self, x + 320, y, "jar", "Stay hydrated!", 940)
		34, 36: Traps.double(self, x + 560, y)
		35: Traps.falling(self, x + 620, y, "files", "Pending since 1998!")
		37:
			Traps.diver(self, x + 330, y, "plane", "Air mail!")
			Traps.roller(self, x + 1240, y, "jar", "Stay hydrated!")
		38:
			Traps.retake(self, x + 720, y)
			Traps.falling(self, x + 1100, y, "files", "Pending since 1998!")
		39:
			Traps.double(self, x + 560, y)
			Traps.diver(self, x + 1180, y, "plane", "Air mail!")
		40:
			Traps.falling(self, x + 620, y, "files", "Pending since 1998!")
			Traps.roller(self, x + 860, y, "jar", "Stay hydrated!")

func _house(which: String, x: float, base: float) -> void:
	GameFX.prop(level, HOUSE % which, x, base, 1.0, 0)

# --- The host side of a rig ---
func add_rig(rig: Rigs.Rig, x: float, y: float, key := "") -> Rigs.Rig:
	rig.stage = self
	rig.position = Vector2(x, y)
	rig.key = "" if key.is_empty() else "guest_" + key
	rig.mark = Vector2(x - 95, y)
	rigs.append(rig)
	add_child(rig)
	rig.build()
	return rig

func tag(prefix: String) -> String:
	var n := 0
	for rig in rigs:
		if rig.key.begins_with("guest_" + prefix + "_"): n += 1
	return "%s_%d" % [prefix, n]

func solid(x: float, y: float, w: float, h: float) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = Vector2(x, y)
	var shape := CollisionShape2D.new()
	var bounds := RectangleShape2D.new()
	bounds.size = Vector2(w, h)
	shape.position = bounds.size * .5
	shape.shape = bounds
	body.add_child(shape)
	add_child(body)
	return body

func blame(rig: Rigs.Rig, cause := "auto") -> void:
	if not rewinding: level._miss(rig.key, rig.mark, rig.quip, cause, rig.plate)

func _notify_player(title: String) -> void: level._notify_player(title)

## The level calls this on every retry and when its room starts over.
func reset() -> void:
	clock = 0
	rewinding = false
	for rig in rigs:
		rig.alt = level.retry_clues.has(rig.key) or ("rematch" in level and level.rematch.has(rig.key))
		rig.age = -1
		rig.reset()

## True when a guest just caught the runner.
func tick(delta: float) -> bool:
	clock += delta
	for i in saves.size():
		var at := saves[i]
		if player.spawn.x < at.x and player.position.x >= at.x and player.is_on_floor() and absf(player.position.y - at.y) < 6:
			player.spawn = at
			for child in get_children():
				if child is Rigs.Pennant and child.position.x == at.x - 34: child.wave = true
			if level.has_method("_guest_saved"): level._guest_saved()
	for rig in rigs:
		rig.tick(player, delta)
		if player.dying: return true
	return false
