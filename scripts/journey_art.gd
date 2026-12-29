extends Node2D
## A miniature stage set for the title, station map and story scenes.
const FX = preload("res://scripts/game_fx.gd")
const Player = preload("res://scripts/player.gd")
const Station = preload("res://scripts/station_front.gd")
const Rail = preload("res://scripts/rail_art.gd")
const Road = preload("res://scripts/road_surface.gd")
const Logo = preload("res://scripts/title_art.gd")
const SKY := preload("res://assets/environments/street/railway_sky.png")
const INK := Color("#141c33")
const GOLD := Color("#ffbd33")
const Cast = preload("res://scripts/cast.gd")
enum View { TITLE, INTRO, MAP }
const Wedding = preload("res://scripts/wedding_art.gd")
const Office = preload("res://scripts/office_art.gd")
var wedding := false
var office := false
## Chapters 5 onward: folder and prefix of the chapter's own art.
var theme := ""
var toy: Sprite2D
const THEMES := {
	"patang": {"ground":"wall_a", "toy":"kite_gold", "elder":"babuji",
		"props":[["tank_tower",150,1.5],["antenna",330,1.3],["dish",1130,1.35],["saree_pink",690,1.0]]},
	"baarish": {"ground":"wall_a", "toy":"tiffin", "elder":"nani",
		"props":[["stall",170,1.5],["lamp",350,1.3],["sign",1100,1.3],["taxi",690,1.1]]},
	"mela": {"ground":"wall_a", "toy":"topi", "elder":"superstar",
		"props":[["wheel",180,1.9],["stall_a",690,1.3],["bulbs",380,1.4],["stall_b",1130,1.5]]},
	"filmy": {"ground":"wall_a", "toy":"megaphone", "elder":"director",
		"props":[["stand",170,1.7],["camera",350,1.5],["poster",690,1.1],["chair",1130,1.5]]},
}
var juttis: Node2D
var stamp_prop: Node2D
var view: View
var night: bool
var hero: Sprite2D
var shadow: Polygon2D
var ticket: Node2D
var train: Node2D
var hand: Node2D
var car: Sprite2D
var sky: Sprite2D
var margin := Vector2.ZERO
var clock := 0.0
var beat := 0
var beat_start := 0.0

func _init(mode: View, evening: bool, celebration := false, bhawan := false, chapter_theme := "") -> void:
	view = mode
	night = evening
	wedding = celebration
	office = bhawan
	theme = chapter_theme

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sky = Sprite2D.new()
	sky.texture = SKY if night else FX.SKY_TEX
	if wedding:
		sky.texture = preload("res://assets/environments/street/bazaar_sky.png")
		sky.modulate = Color("#9880c9")
	elif office and ResourceLoader.exists("res://assets/environments/office/office_sky.png"):
		sky.texture = load("res://assets/environments/office/office_sky.png")
		sky.modulate = Color("#eef6f0")
	elif not theme.is_empty():
		sky.texture = _theme_art(theme + "_sky")
	sky.centered = false
	get_viewport().size_changed.connect(_fit_art)
	_fit_art()
	add_child(sky)
	if wedding:
		var canopy := Wedding.new(Wedding.Part.HALL,2560,0)
		canopy.position = Vector2(-480,36)
		add_child(canopy)
	elif office:
		var hall := Office.new(Office.Part.HALL,2560,0)
		hall.position = Vector2(-480,36)
		add_child(hall)
	if view == View.MAP:
		return
	if wedding:
		_wedding_party()
	elif office:
		_office_scene()
	elif not theme.is_empty():
		_theme_scene()
	else:
		train = Rail.new(Rail.Part.VAN,4000,Color("#277781"))
		train.scale = Vector2.ONE * .79
		train.modulate = Color("#ffc297") if not night else Color("#afbde6")
		train.position.y = 437
		add_child(train)
		if night:
			var coach := Rail.new(Rail.Part.EXPRESS)
			coach.position = Vector2(915,548)
			add_child(coach)
		elif view == View.TITLE:
			_station()
		else:
			_prop("tree-grounded.png", 1130, 548, 1.45)
			_prop("props/city_auto.svg", 957, 548, 1.35)
		var road := Road.new()
		road.position.y = 548
		road.width = 2560
		road.position.x = -640
		road.depth = maxf(245, 172 + margin.y)
		add_child(road)
		if view == View.INTRO:
			_prop("streetlight-grounded.png", 703, 548, 1.5)
	if view == View.TITLE:
		_prop("tree-grounded.png", 18, 548, 1.13)
		_prop("tree-grounded.png", 1268, 548, 1.0)
		var logo := Logo.new()
		logo.position = Vector2(72,98)
		logo.rotation = -.045
		add_child(logo)
		logo.scale = Vector2.ONE * .94
		var t := logo.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(logo,"scale",Vector2.ONE,.36)
		car = _prop("props/city_auto.svg", 1110, 638, 1.72)
		car.position.x += 390
		car.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).tween_property(car,"position:x",car.position.x-390,.87)
	elif office or not theme.is_empty():
		pass
	elif not night:
		_prop("props/chai_stall.png", 211, 548, 1.65)
		_text(self,"CHAI STALL",Vector2(96,247),230,24)
		FX.add_steam_emitter(self, Vector2(142,395))
	elif not wedding:
		_prop("props/wood_crate.png",214,548,1.4)
		_prop("props/wood_crate.png",330,548,1.1)
	shadow = FX.ground_shadow(self,60,10,0)
	shadow.z_index = 0
	hero = Sprite2D.new()
	hero.texture = Cast.texture()
	hero.region_enabled = true
	hero.region_filter_clip_enabled = true
	hero.scale = Vector2.ONE * 1.35
	add_child(hero)
	if not night and not office and theme.is_empty():
		ticket = Node2D.new()
		ticket.draw.connect(_draw_ticket)
		add_child(ticket)
	_actors()

func _theme_art(file: String) -> Texture2D:
	return load("res://assets/environments/%s/%s.png" % [theme, file])

func _theme_scene() -> void:
	var look: Dictionary = THEMES[theme]
	var ground := Sprite2D.new()
	ground.texture = _theme_art(look.ground)
	ground.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	ground.region_enabled = true
	ground.region_rect = Rect2(0,0,2880,330)
	ground.centered = false
	ground.position = Vector2(-640,630)
	for item in look.props:
		FX.prop(self,"res://assets/environments/%s/%s.png" % [theme,item[0]],item[1],634,item[2])
	add_child(ground)
	var elder := Sprite2D.new()
	elder.texture = Cast.texture(look.elder)
	elder.region_enabled = true
	elder.region_filter_clip_enabled = true
	elder.region_rect = Cast.frame(Rect2(75,76,94,144),look.elder)
	elder.scale = Vector2.ONE*1.35
	elder.flip_h = true
	elder.position = Vector2(930,630-elder.region_rect.size.y*.675)
	add_child(elder)
	toy = Sprite2D.new()
	toy.texture = _theme_art(look.toy)
	toy.z_index = 2
	add_child(toy)

func _office_scene() -> void:
	var floor_deck := Office.new(Office.Part.DESK,2560,0)
	floor_deck.position = Vector2(-640,630)
	add_child(floor_deck)
	var counter := Office.new(Office.Part.COUNTER)
	counter.position = Vector2(960,630)
	counter.scale = Vector2.ONE * 1.25
	add_child(counter)
	_text(counter,"COUNTER 4",Vector2(-108,-236),216,20,Color("#fff2a9"))
	var clerk := Office.new(Office.Part.CLERK,0,0)
	clerk.position = Vector2(960,552)
	clerk.scale = Vector2.ONE * 1.25
	add_child(clerk)
	stamp_prop = Office.new(Office.Part.STAMP_MARK)
	add_child(stamp_prop)

func _wedding_party() -> void:
	var stage := Wedding.new(Wedding.Part.CARPET,2560,0)
	stage.position = Vector2(-640,630)
	add_child(stage)
	var arch := Wedding.new(Wedding.Part.ARCH)
	arch.position = Vector2(940,630)
	arch.scale = Vector2.ONE * 1.34
	add_child(arch)
	for i in 7:
		var guest := Wedding.new(Wedding.Part.GUEST,0,i)
		guest.position = Vector2(940 if i == 0 else (65+i*72 if i < 5 else 840+i*62),630)
		guest.scale = Vector2.ONE * (1.65 if i == 0 else 1.32)
		add_child(guest)
	juttis = Node2D.new()
	add_child(juttis)
	for side in [-1,1]:
		var item := Wedding.new(Wedding.Part.SHOE)
		item.position = Vector2(side*45,0)
		item.scale.x = side
		juttis.add_child(item)

func _prop(file: String, x: float, bottom: float, factor: float) -> Sprite2D:
	return FX.prop(self, "res://assets/environments/street/" + file, x, bottom, factor)

func _text(parent: Node, value: String, at: Vector2, w: float, font: int, ink := INK) -> void:
	var label := Label.new()
	label.text = value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.position = at
	label.size = Vector2(w,40)
	label.add_theme_font_size_override("font_size",font)
	label.add_theme_color_override("font_color",ink)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)

func _station() -> void:
	var facade := Station.new()
	facade.position = Vector2(969,548)
	facade.scale = Vector2.ONE * .89
	add_child(facade)
	_text(facade,"CENTRAL STATION",Vector2(-144,-266),288,24)
	_text(facade,"GATE  01",Vector2(-90,-196),180,18,Color("#fff0c7"))
	hand = Node2D.new()
	hand.position = Vector2(0,-312)
	facade.add_child(hand)
	hand.draw.connect(func():
		hand.draw_rect(Rect2(-2,-23,5,25),INK)
		hand.draw_rect(Rect2(-2,-2,18,5),INK)
	)

func _draw_ticket() -> void:
	ticket.draw_rect(Rect2(-43,-27,86,54), INK)
	ticket.draw_rect(Rect2(-38,-22,76,44), Color("#f64538"))
	ticket.draw_rect(Rect2(-33,-17,42,6),Color("#fff3cd"))
	for y in [-16,-4,8]:
		ticket.draw_rect(Rect2(14,y,4,7),INK)
	for i in range(3):
		ticket.draw_rect(Rect2(-32+i*12,1,7,13),Color("#ffe393"))
	for side in [-1,1]:
		var p := Vector2(side * 48, -side * 33)
		ticket.draw_rect(Rect2(p-Vector2(3,10), Vector2(6,20)),Color.WHITE)
		ticket.draw_rect(Rect2(p-Vector2(10,3), Vector2(20,6)),Color.WHITE)

func set_beat(value: int) -> void:
	beat = value
	beat_start = clock

func _actors() -> void:
	var age := clock - beat_start
	var x := 734.0 if view == View.TITLE else 514.0
	var lift := 0.0
	var running := false
	if view == View.INTRO and beat == 2:
		x += minf(age*332,880)
		running = true
		var jump := clampf((age-.4)/.9,0,1)
		lift = 115 * 4 * jump * (1-jump)
	var pose := Rect2(75,76,94,144)
	if running:
		pose = Player.RUN[int(clock*12)%6] if lift < 5 else Rect2(546,292,122,129)
	pose = Cast.frame(pose)
	hero.region_rect = pose
	hero.position = Vector2(roundf(x), 630 - pose.size.y * .675 - roundf(lift) + roundf(sin(clock*4)*2))
	shadow.position = Vector2(x,630)
	shadow.scale.x = 1.0 - lift / 220
	if ticket:
		var dest := Vector2(x + 124, 456 - lift + roundf(6*sin(clock*3)))
		if view == View.INTRO:
			var blend := smoothstep(0,.67,age) if beat == 1 else float(beat > 0)
			dest = Vector2(333,415).lerp(dest,blend) - Vector2(0,110 * sin(PI*blend))
		ticket.position = dest
		ticket.rotation = -.18 + .11 * cos(clock*3)

func _fit_art() -> void:
	var view := get_viewport_rect().size
	margin = (view - Vector2(1280,720)) * .5
	sky.scale = Vector2(view.x + 380, view.y + (300 if night else 400)) / sky.texture.get_size()
	sky.position = -margin - Vector2(180,0)

func _process(delta: float) -> void:
	clock += delta
	sky.position.x = -margin.x - 180 + roundf(18 * sin(clock*.18))
	if view == View.MAP:
		return
	if hand:
		hand.rotation = clock*.16
	if train:
		train.position.x = -896*.79 - fmod(clock*80,448*.79)
	if juttis:
		var fly := smoothstep(0,.72,clock-beat_start) if beat == 1 else float(beat > 1)
		juttis.position = Vector2(938 - 750*fly, 608 - 220*fly - 110*sin(fly*PI))
		juttis.rotation = fly*TAU
	if toy:
		var away := smoothstep(0,1.1,clock-beat_start) if beat == 1 else float(beat > 1)
		toy.position = Vector2(846,430).lerp(Vector2(1120,170),away) + Vector2(sin(clock*2)*9,sin(clock*3)*6)
		toy.rotation = .16*sin(clock*2.4)
	if stamp_prop:
		var slide := smoothstep(0,.65,clock-beat_start) if beat == 1 else float(beat > 1)
		stamp_prop.position = Vector2(360 + 270*slide, 495 - 95*sin(slide*PI))
		stamp_prop.rotation = -0.15 + 0.3 * sin(clock*3)
	_actors()
