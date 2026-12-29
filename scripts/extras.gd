extends Node2D
## Life around the errand, shared by every stage: the stage clock, locals who
## comment on your technique, pigeons, one chai break, garlanded photos where
## you fell, and the banner after a clear. Nothing here can hurt the runner or
## give away a trap.
const FX = preload("res://scripts/game_fx.gd")
const Cast = preload("res://scripts/cast.gd")
const Chapters = preload("res://scripts/chapters.gd")
const Banner = preload("res://scripts/clear_banner.gd")
const Local = preload("res://scripts/local.gd")
const INK := Color("#1b2033")
## Chai stops sit on the last checkpoint of each stage. Those spots already have
## to survive an idle player, which is the whole trick: stop, in this game.
const CHAI := {
	1: Vector2(1400, 578), 2: Vector2(1820, 578), 3: Vector2(2260, 578), 4: Vector2(2260, 578), 5: Vector2(1990, 708),
	6: Vector2(3930, 700), 7: Vector2(3340, 440), 8: Vector2(4035, 610), 9: Vector2(3380, 610), 10: Vector2(3955, 440),
	11: Vector2(1210, 280), 12: Vector2(1210, 280), 13: Vector2(816, 320), 14: Vector2(1030, 470), 15: Vector2(1400, 280),
	16: Vector2(1210, 280), 17: Vector2(1210, 280), 18: Vector2(2790, 330), 19: Vector2(2330, 600), 20: Vector2(2710, 600),
	21: Vector2(4610, 584), 22: Vector2(5535, 584), 23: Vector2(5610, 584), 24: Vector2(5415, 584), 25: Vector2(4660, 584),
	26: Vector2(4875, 584), 27: Vector2(6255, 584), 28: Vector2(7215, 584), 29: Vector2(7145, 584), 30: Vector2(8460, 584),
	31: Vector2(2730, 584), 32: Vector2(2870, 584), 33: Vector2(2990, 584), 34: Vector2(3070, 584), 35: Vector2(3150, 584),
	36: Vector2(4970, 584), 37: Vector2(5050, 584), 38: Vector2(3390, 584), 39: Vector2(5230, 584), 40: Vector2(6710, 584),
}
const SIP := 1.1
const HECKLERS := ["babuji", "nani", "cricketer", "didi", "dabbawala", "superstar"]
const HELLO := ["Shortcut hai, bhai!", "Kahan bhaag rahe ho?", "Road is safe. Mostly.",
	"Arre, aaram se!", "Five minutes only!", "Trust me, go straight."]
const TAUNTS := ["Phir se? Shabash!", "I blinked. Again?", "Main nahi hasunga.",
	"Beta, chai piyo pehle.", "Very stylish fall!", "Same mistake, new day.",
	"My goat did better.", "Uncle is recording.", "Try with eyes open?",
	"Engineering student?", "Full marks for effort.", "Neighbours are watching."]
var level: Node
var elapsed := 0.0
var had_chai := false
var sip := 0.0
var heckler: Local
var chaiwala: Local
var birds: Array[Dictionary] = []
var falls: Array[Node2D] = []
var last_ground := Vector2.INF
var badge: Label

func _init(stage: Node) -> void:
	level = stage
	name = "Extras"

func _ready() -> void:
	var id: int = level.street_number
	get_node("/root/GameMusic").play(Chapters.BOOK[Chapters.chapter(id)].get("music", "streets"))
	_settle.call_deferred()

func _settle() -> void:
	if Chapters.ulta:
		preload("res://scripts/ulta.gd").prime(level)
		badge = FX.make_pill_label(level.get_node("TouchControls"), "ULTA", 18, 18, 104, 40, 20, Color("#ffd7f0"), Color("#7a1f5cdd"))
	# Colliders reach the physics space after the first tick.
	for i in 2:
		if not is_inside_tree(): return
		await get_tree().physics_frame
	if not is_inside_tree(): return
	var id: int = level.street_number
	var start: Vector2 = level.player.spawn
	for dx in [-105, -84, 96, 130]:
		var x: float = start.x + dx
		if x < 44 or not _floor_near(x, start.y): continue
		heckler = Local.new(HECKLERS[id % HECKLERS.size()])
		heckler.position = Vector2(x, start.y)
		add_child(heckler)
		if id % 3 != 1: heckler.say(HELLO[id % HELLO.size()], 2.4)
		break
	if CHAI.has(id) or level.has_method("chai_spot"):
		chaiwala = Local.new("chaiwala", true)
		chaiwala.position = CHAI[id] if CHAI.has(id) else level.chai_spot()
		# These stops lie behind the lobby, so they move with it.
		chaiwala.position.x += level.Guests.LOBBY.get(id, 0)
		add_child(chaiwala)
	if not Chapters.BOOK[Chapters.chapter(id)].get("office", false):
		for part in [.33, .62]: _flock(level.player.level_width * part, start.y)

func _floor_near(x: float, y: float, reach := 6.0) -> Dictionary:
	var ray := PhysicsRayQueryParameters2D.create(Vector2(x, y - 30), Vector2(x, y + reach))
	ray.exclude = [level.player.get_rid()]
	return get_world_2d().direct_space_state.intersect_ray(ray)

func _flock(x: float, y: float) -> void:
	for i in 5:
		var hit := _floor_near(x + i * 23, y, 9)
		# Only settle on fixed ground. A lift full of pigeons is another game.
		if hit.is_empty() or hit.collider is AnimatableBody2D: continue
		var bird := Pigeon.new()
		bird.position = Vector2(x + i * 23, hit.position.y)
		bird.beat = i * 1.7
		add_child(bird)
		birds.append({"node":bird, "home":bird.position, "away":-1.0})

func tick(delta: float) -> void:
	elapsed += delta
	var p: CharacterBody2D = level.player
	if p.is_on_floor():
		last_ground = p.position
		for i in p.get_slide_collision_count():
			if p.get_slide_collision(i).get_collider() is AnimatableBody2D: last_ground = Vector2.INF
	for bird in birds:
		if bird.away < 0 and absf(p.position.x - bird.node.position.x) < 120 and absf(p.position.y - bird.home.y) < 130:
			bird.away = 0.0
			FX.play(self, "flutter", -14)
		if bird.away >= 0 and bird.away < 2:
			bird.away += delta
			var side := 1.0 if int(bird.home.x) % 2 else -1.0
			bird.node.flying = true
			bird.node.position = bird.home + Vector2(side * 150 * bird.away, -260 * bird.away - 60 * sin(bird.away * 5))
			bird.node.modulate.a = 1.0 - smoothstep(1.2, 2.0, bird.away)
	if chaiwala and not had_chai: _brew(p, delta)

func _brew(p: CharacterBody2D, delta: float) -> void:
	var near := absf(p.position.x - chaiwala.position.x) < 88 and absf(p.position.y - chaiwala.position.y) < 12
	if near and sip == 0: chaiwala.say("Chai?", 1.6)
	if near and p.is_on_floor() and absf(p.velocity.x) < 4:
		sip += delta
	else:
		sip = 0.0
	chaiwala.pour = sip / SIP
	if sip >= SIP:
		had_chai = true
		chaiwala.pour = 0.0
		chaiwala.say("Ekdum fresh!", 2.0)
		FX.play(self, "slurp", -4)
		FX.burst_dust(level, p.position - Vector2(0, 60), Color("#ffe6bd"), 8)

## Called while the runner is still where the trap caught them.
func remember_fall() -> void:
	if heckler and level.attempt >= 1:
		heckler.queue_taunt(TAUNTS[(level.attempt * 5 + level.street_number) % TAUNTS.size()])
	if last_ground == Vector2.INF or falls.size() >= 8: return
	for old in falls:
		if old.position.distance_to(last_ground) < 34: return
	var photo := Photo.new()
	photo.position = last_ground
	add_child(photo)
	falls.append(photo)

## Write the parts of a clear that belong to the medals, then show the banner.
func celebrate() -> void:
	var records: ConfigFile = level.records
	var key := str(level.street_number)
	var fresh: Array[String] = []
	var before := Chapters.medals(records, level.street_number)
	var record := false
	if not Chapters.ulta:
		var old := float(records.get_value("time", key, 9999.0))
		record = elapsed < old and old < 9999.0
		records.set_value("time", key, snappedf(minf(elapsed, old), .01))
		if had_chai: records.set_value("chai", key, true)
		var now := [before[0] or level.punch.collected, before[1] or had_chai,
			before[2] or level.attempt == 1, elapsed <= Chapters.PAR.get(level.street_number, 0.0) or before[3]]
		for i in 4:
			if now[i] and not before[i]: fresh.append(Chapters.MEDALS[i])
	Banner.show_on(get_tree(), level.street_number, level.attempt, elapsed, fresh, record)

class Pigeon extends Node2D:
	var flying := false
	var beat := 0.0
	func _process(delta: float) -> void:
		beat += delta
		queue_redraw()
	func _draw() -> void:
		var grey := Color("#8d97ab")
		var up := flying and fmod(beat * 11, 2) < 1
		var peck := 5.0 if not flying and fmod(beat, 2.3) < .3 else 0.0
		draw_rect(Rect2(-11, -13, 20, 11), INK)
		draw_rect(Rect2(-9, -11, 16, 7), grey)
		draw_rect(Rect2(-16, -10, 7, 5), INK)
		draw_rect(Rect2(5, -20 + peck, 10, 11), INK)
		draw_rect(Rect2(7, -18 + peck, 6, 7), Color("#5e6d8c"))
		draw_rect(Rect2(6, -12 + peck, 6, 3), Color("#5fc1a2"))
		draw_rect(Rect2(14, -16 + peck, 4, 3), Color("#ffb347"))
		draw_rect(Rect2(11, -17 + peck, 2, 2), Color("#ff6b57"))
		if flying: draw_rect(Rect2(-8, -23 if up else -7, 12, 12), Color("#b8c1d1"))
		else:
			draw_rect(Rect2(-7, -9, 10, 4), Color("#b8c1d1"))
			for x in [-3, 3]: draw_rect(Rect2(x, -2, 2, 3), Color("#ff8a6a"))

## A framed portrait with a marigold garland. Every Indian living room has one.
class Photo extends Node2D:
	func _ready() -> void:
		z_index = 1
		scale = Vector2.ZERO
		create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).tween_property(self, "scale", Vector2.ONE, .4)
		var face := Sprite2D.new()
		face.texture = Cast.texture()
		face.region_enabled = true
		face.region_rect = Rect2(78, 80, 88, 66)
		face.scale = Vector2.ONE * .22
		face.position = Vector2(0, -21)
		face.modulate = Color("#e9d3b4")
		add_child(face)
	func _draw() -> void:
		draw_rect(Rect2(-14, -36, 28, 32), INK)
		draw_rect(Rect2(-12, -34, 24, 28), Color("#d9a441"))
		draw_rect(Rect2(-9, -31, 18, 21), Color("#8fb3b0"))
		draw_rect(Rect2(-2, -4, 4, 4), INK)
		for i in 9:
			var x := -12 + i * 3
			var y := -34 + 17 * (1.0 - pow((i - 4) / 4.0, 2))
			draw_rect(Rect2(x - 2, y, 4, 4), Color("#ff9a2e") if i % 2 else Color("#ffd23f"))
