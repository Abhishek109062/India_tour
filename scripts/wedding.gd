extends "res://scripts/main.gd"
## All positions are world coordinates. A room keeps story progress across deaths.
const Decor = preload("res://scripts/wedding_art.gd")
const Prop = preload("res://scripts/wedding_trap.gd")
const WIDTHS := [1920,2260,2350,2260,1520,2230,2430,2370,2580,2410]
const COLOURS := ["#ffbca2","#84679d","#ffd5b3","#e99876","#c4a4cb",
	"#695798","#ffb3b0","#8875bb","#474078","#a482ad"]
var aisle: int
var goal := Vector2.ZERO
var gate: Node2D
var gate_text: Label
var age := 0.0
var returning := false
var pose_required := false
var carrying: Node2D
var objects := {}
var planks := {}
var rules := {}
var rematch := {}
var timers := {}
var flags := {}
var fall_key := ""
var ride_origin := Vector2.ZERO
var ride_time := 0.0
var riding := false
var direction := 1
var negative: Sprite2D
var snapshots: Array[Array] = []
var line_guests: Array[Node2D] = []
var fugitive: Prop
var prize: Node2D
var recovered := false

func _ready() -> void:
	var index := street_number - 21
	aisle = WIDTHS[index]
	sky_sprite = GameFX.add_sky_backdrop(self, Color.WHITE, [1,9,8,4,1,9,8,9,9,1][index])
	sky_sprite.modulate = Color(COLOURS[index])
	_wedding_prop("backdrop", 0, 0, aisle, street_number).z_index = 0
	if street_number in [21,24,25,26,30]:
		_decor(Decor.Part.HALL, -65, 8, index, aisle+480)
	direction = -1 if street_number == 27 else 1
	player.position = Vector2(235,584)
	var ticket := _layout()
	_build_court()
	_build_tricks()
	player.level_width = aisle
	player.exit_x = aisle + 1000
	player.fall_y = 694
	player.z_index = 6
	player.replay_on_jump = false
	player.fell.connect(_on_fall)
	player.died.connect(_complete_death)
	player.exited.connect(_finish)
	add_child(player)
	player.sprite.flip_h = direction < 0
	carrying = _decor(Decor.Part.SHOE,0,0)
	carrying.scale = Vector2.ONE*.54
	carrying.z_index = 7
	carrying.visible = street_number in [26,27,28,29,30]
	if street_number == 30:
		var pair := Decor.new(Decor.Part.SHOE)
		pair.position = Vector2(-20,-21)
		carrying.add_child(pair)
	camera.position = Vector2(player.position.x,360)
	add_child(camera)
	_start_street(street_number,ticket)
	_reset_room()

func _decor(kind: int, x: int, y: int, style := 0, length := 0) -> Node2D:
	var obj := Decor.new(kind,length,style)
	obj.position = Vector2(x,y)
	add_child(obj)
	return obj

func _wedding_prop(kind: String, x: int, y: int, width := 0, style := 0, id := "") -> Prop:
	var obj := Prop.new(kind,width,style)
	obj.position = Vector2(x,y)
	obj.z_index = 3
	add_child(obj)
	objects[id if id != "" else kind] = obj
	return obj

func _sign(host: Node, title: String, x: int, y: int, width := 180) -> Label:
	return GameFX.make_pill_label(host,title,x-width*.5,y-16,width,32,17,Decor.LEMON,Decor.PLUM)

func _exit(x: int, y: int, title := "NEXT") -> void:
	goal = Vector2(x,y)
	gate = _decor(Decor.Part.ARCH,x,y,street_number)
	gate_text = _sign(gate,title,0,-222)
	if street_number in [25,30]: gate.scale = Vector2(.88,.73)

func _deck(left: int, right: int, height: int, style := "floor", id := "") -> StaticBody2D:
	var platform := StaticBody2D.new()
	platform.position = Vector2(left,height)
	platform.add_to_group("timber")
	var w := right-left
	var hit := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(w,26)
	hit.shape = rect
	hit.position = rect.size*.5
	hit.one_way_collision = true
	platform.add_child(hit)
	var art: Node2D
	if style in ["floor","ledge"]:
		art = Decor.new(Decor.Part.CARPET,w,street_number%4+(10 if style=="ledge" else 0))
	else:
		art = Prop.new(style,w,left%7)
	art.z_index = 2
	platform.add_child(art)
	add_child(platform)
	if id != "":
		planks[id] = platform
		platform.set_meta("home",platform.position)
	return platform

func _enable(id: String, enabled: bool) -> void:
	var deck: StaticBody2D = planks[id]
	deck.visible = enabled
	deck.collision_layer = 1 if enabled else 0

func _rule(key: String, x: int, y: int, advice: String, jump := false) -> void:
	rules[key] = [Vector2(x,y),advice,jump]

func _miss_trap(key: String, cause := "auto") -> void:
	var rule: Array = rules[key]
	_miss(key,rule[0],rule[1],cause,rule[2])

func _layout() -> Vector2:
	match street_number:
		21:
			_deck(0,600,584)
			_deck(600,665,584,"runner","hem")
			_deck(665,824,584,"runner","rug")
			_deck(824,aisle,584)
			_wedding_prop("roll",824,584)
			_decor(Decor.Part.ARCH,230,584,0)
			_sign(self,"BARAAT",230,360)
			_decor(Decor.Part.GUEST,424,584,2)
			_decor(Decor.Part.GUEST,929,584,1)
			_wedding_prop("scissors",1180,584)
			_exit(1660,584,"WELCOME")
			_wedding_prop("wheels",1660,584)
			_rule("carpet",566,584,"Rolled out! Sike!",true)
			fall_key = "carpet"
			return Vector2(723,426)
		22:
			_deck(0,1120,584)
			_deck(1200,1400,510,"print")
			_deck(1480,1670,440,"print","wet")
			_deck(1750,aisle,378,"print")
			_wedding_prop("studio",235,584)
			_wedding_prop("camera",690,584)
			_decor(Decor.Part.GUEST,974,584,3)
			_exit(2100,378,"PRINTS")
			_rule("flash",553,584,"Blink and flash!",true)
			_rule("prints",1067,584,"Wet paint! Oops!",true)
			fall_key = "prints"
			return Vector2(1510,337)
		23:
			_deck(0,718,584)
			_deck(922,1212,495,"carriage","ride")
			_deck(1790,aisle,435)
			_wedding_prop("drum",670,584)
			for i in 3: _decor(Decor.Part.GUEST,343+52*i,584,i+1)
			_exit(2190,435,"BANQUET")
			_rule("dhol",610,584,"Off-beat, bhai!")
			_rule("carriage",1035,495,"Baraat jitter!",true)
			fall_key = "dhol"
			return Vector2(1756,337)
		24:
			_deck(0,1060,584)
			_deck(1060,1650,584,"belt","belt")
			_deck(1650,aisle,584)
			_deck(1030,1350,492,"buffet")
			_deck(1455,1730,404,"buffet")
			_decor(Decor.Part.STALL,240,584,3)
			_wedding_prop("pot",690,584)
			_wedding_prop("plates",1810,584)
			_exit(2100,584,"GIFTS")
			_rule("steam",536,584,"Too hot! Wait!")
			_rule("plates",976,584,"Buffet closed!",true)
			return Vector2(1580,337)
		25:
			player.position.y = 605
			_deck(0,aisle,605)
			_deck(462,708,521,"gift")
			_deck(802,1040,437,"gift","lid")
			_deck(1130,aisle,353,"gift","stack")
			_deck(788,1030,270,"gift","return_step")
			_deck(0,678,215,"ledge","return_end")
			_wedding_prop("jack",408,215)
			_place_shoe(1340,353)
			_exit(153,215,"COUSINS")
			_rule("lid",644,521,"Empty gift! Bonk!",true)
			_rule("jack",604,215,"Surprise box!",true)
			return Vector2(740,124)
		26:
			_deck(0,495,584)
			_deck(495,1250,584,"disco","lights")
			_deck(1250,aisle,584)
			_wedding_prop("dance",872,584)
			objects.beat_sign = _sign(self,"DANCE",872,253,150)
			_decor(Decor.Part.GUEST,392,584,4)
			_wedding_prop("cannon",1780,584)
			_exit(2070,584,"TERRACE")
			_rule("dance",459,584,"Freeze failed!")
			_rule("confetti",1500,584,"Party fouled!")
			return Vector2(916,425)
		27:
			player.position = Vector2(2190,380)
			_deck(1870,aisle,380)
			_deck(0,831,380)
			_deck(1570,1810,380,"swing","ride")
			_decor(Decor.Part.PLANT,1990,380)
			_decor(Decor.Part.PLANT,2330,380)
			_wedding_prop("flowers",460,380)
			_exit(149,380,"PARKING")
			_rule("swing",1940,380,"Swung too soon!",true)
			_rule("garland",665,380,"Petal ambush!")
			fall_key = "swing"
			return Vector2(895,269)
		28:
			_deck(0,aisle,584)
			_deck(1180,1700,495,"luggage")
			_wedding_prop("pots",708,584)
			_wedding_prop("barrier",1560,584)
			_wedding_prop("car",0,584)
			_decor(Decor.Part.GUEST,374,584,1)
			_exit(2190,584,"BACKSTAGE")
			_rule("pots",563,584,"Matka check!",true)
			_rule("car",1100,584,"Valet parked you!",true)
			return Vector2(1300,419)
		29:
			_deck(0,aisle,584)
			for x in [655,966,1277]:
				_wedding_prop("screen",x,584,150,0,"screen%d"%x)
			_wedding_prop("beam",530,584)
			_wedding_prop("rack",2000,584)
			_place_shoe(2180,584)
			_wedding_prop("fake",1820,541)
			_exit(2430,584,"STAGE")
			_rule("spot",449,584,"Spotlight caught you!")
			return Vector2(1580,426)
		30:
			player.position.y = 600
			_deck(0,1220,600)
			_deck(1310,1530,515,"ledge")
			_deck(1610,1900,430,"ledge","stair")
			_deck(1945,aisle,350,"ledge")
			_deck(1800,1950,268,"ledge","turn")
			_deck(1244,1680,232,"ledge","upper")
			_deck(1000,1190,232,"runner","veil")
			_deck(1190,1244,232,"runner","fringe")
			_deck(0,1000,232,"ledge","end")
			_wedding_prop("ribbon",688,600)
			_decor(Decor.Part.PLANT,108,600)
			_decor(Decor.Part.PLANT,1030,600)
			_wedding_prop("standee",2200,350)
			_wedding_prop("roll",1000,232)
			_wedding_prop("camera",540,232)
			_wedding_prop("guests",570,600).z_index = 1
			_decor(Decor.Part.GUEST,225,232,0).name = "Groom"
			_exit(181,232,"DULHA")
			_rule("ribbon",412,600,"Ribbon trap!")
			_rule("stair",1152,600,"Slippery step!",true)
			_rule("veil",1280,232,"Curtain call!",true)
			fall_key = "stair"
			return Vector2(1094,86)
	return Vector2.ZERO

func _place_shoe(x: int, y: int) -> void:
	objects.shoe = _decor(Decor.Part.SHOE,x,y-44)
	objects.shoe.z_index = 4

func _reset_room() -> void:
	snapshots.clear()
	if negative: negative.hide()
	age = 0
	timers.clear()
	flags.clear()
	riding = false
	ride_time = 0
	for id in planks:
		planks[id].position = planks[id].get_meta("home")
		_enable(id,true)
	for key in objects:
		if objects[key] is Prop:
			objects[key].reset(rematch.has(key))
	if fugitive: fugitive.hide()
	if street_number in [23,27]: ride_origin = planks.ride.position
	if retry_clues.has("carriage"): retry_clues.carriage.position.x = 1035
	if street_number == 21: direction = 1
	if guests: guests.reset()
	if in_court:
		direction = 1
		_reset_court()
		return
	match street_number:
		21:
			objects.roll.position.x = 824
			goal.x = 1660
			gate.position = goal
			gate_text.text = "WELCOME"
			objects.wheels.position = goal
		22: objects.camera.changed = rematch.has("flash")
		23: fall_key = "dhol"
		25,30: _turn_route()
		27:
			objects.flowers.changed = rematch.has("garland")
			planks.ride.get_child(1).pivot = Vector2(1350,40)-ride_origin
		28:
			objects.car.position.x = 40
			objects.barrier.show()
		29:
			objects.beam.position.x = 1458
			objects.shoe.position.x = 2180
			objects.fake.position.x = 1820
	_update_carried()

func _turn_route() -> void:
	direction = -1 if returning else 1
	gate.visible = returning
	if street_number == 25:
		for id in ["return_step","return_end"]: _enable(id,returning)
		objects.shoe.visible = not returning
		objects.jack.visible = returning
		objects.jack.position.x = 467 if rematch.has("jack") else 408
	else:
		for id in ["turn","upper","veil","end","fringe"]: _enable(id,returning)
		objects.standee.state = int(returning)
		objects.ribbon.amount = 1 if returning else 0
		objects.roll.visible = returning
		objects.roll.position.x = 1000
		objects.camera.visible = returning and court_done
		$Groom.visible = returning and court_done
		gate_text.text = "DULHA" if court_done else "MANDAP"
		fall_key = "veil" if returning else "stair"

func _update_carried() -> void:
	carrying.position = player.position + Vector2(28 if player.sprite.flip_h else -28,-44)
	carrying.scale.x = -.54 if player.sprite.flip_h else .54

func _physics_process(delta: float) -> void:
	if pause_open: return
	if player.finished:
		if story_time <= 0 and not pause_open and player.wants_jump():
			_open_browser(3)
		return
	_follow_camera(lerpf(camera.position.x, player.position.x+direction*106, minf(1,delta*9)))
	_update_carried()
	if player.dying or player.entering or _tick_extras(delta): return
	age += delta
	var p: Vector2 = player.position
	var grounded := bool(player.is_on_floor())
	if in_court:
		_tick_court(p,delta)
		return
	match street_number:
		21: _entrance(p,delta)
		22: _prints(p,delta)
		23: _procession(p,delta)
		24: _buffet(p,delta)
		25: _tower(p,delta)
		26: _statues(p,delta)
		27: _terrace(p,delta)
		28: _valet(p,delta)
		29: _backstage(p,delta)
		30: _reception(p,delta)
	if player.dying or player.entering or pose_required: return
	if street_number == 21 and not flags.has("parked"): return
	if street_number in [25,29,30] and not returning: return
	if street_number == 28 and not flags.has("broken"): return
	if grounded and absf(p.y-goal.y)<6 and absf(p.x-goal.x)<46:
		if not court_done:
			_enter_court()
		elif street_number == 30:
			pose_required = true
			carrying.hide()
			GameFX.play(self,"phatak_ding",-7)
			helper_time = 0
			message.text = "Photo time!  →"
			message.position.y = 308
			message.show()
		else: player.begin_door_entry(goal - Vector2(0,25))

func _once(key: String) -> bool:
	if flags.has(key): return false
	flags[key] = true
	return true

func _clock(key: String, start: bool, delta: float) -> float:
	if not timers.has(key):
		if not start: return -1
		timers[key] = 0.0
	timers[key] += delta
	return timers[key]

func _save(x: int, y: int) -> void:
	player.spawn = Vector2(x,y)

func _on_fall() -> void:
	if not player.dying:
		_miss_trap(_nearest_key(player.position.x) if in_court else fall_key,"fall")

func _retry() -> void:
	_begin_retry()
	for key in retry_clues: rematch[key] = true
	_reset_room()
	if street_number==25 and returning and not in_court:
		flags.hold_stack = true
	player.respawn()
	player.sprite.flip_h = direction < 0
	_follow_camera(player.position.x)
	_update_carried()

func _unroll(key: String, id: String, start: bool, from_x: int, to_x: int, dt: float) -> void:
	var t := _clock(key,start,dt)
	if t < 0: return
	if _once(key):
		GameFX.play(self,"skid",-7)
		_enable(id,false)
	objects.roll.position.x = lerpf(from_x,to_x,smoothstep(0,.44,t))
	objects.roll.amount = t*14

func _entrance(p: Vector2, dt: float) -> void:
	var longer := rematch.has("carpet")
	if longer and p.x>=420: _enable("hem",false)
	_unroll("carpet","rug",p.x >= (420 if longer else 478),824,600 if longer else 665,dt)
	var t := _clock("gate",p.x>1330,dt)
	if t < 0: return
	if _once("moving"):
		gate_text.text = "←  IDHAR!"
		direction = -1
		GameFX.play(self,"roll",-4)
	# Roll away, then charge back. A missed wheel delays the return.
	var delay := .82 if rematch.has("charge") else .24
	goal.x = 1660+112*smoothstep(0,.23,t)-717*smoothstep(delay,delay+.68,t)
	objects.wheels.state = int(t<delay+.68)
	if t>delay and t<delay+.68 and absf(p.x-goal.x)<105 and p.y>546:
		_miss_trap("charge")
	gate.position = goal
	objects.wheels.position = goal
	if t >= delay+.68 and _once("parked"):
		gate_text.text = "WELCOME"
		GameFX.play(self,"checkpoint",-8)

func _sinking(id: String, key: String, delay: float, dt: float) -> void:
	var deck: StaticBody2D = planks[id]
	var top: Vector2 = deck.get_meta("home")
	var x := player.position.x-top.x
	var length: float = deck.get_child(0).shape.size.x
	var t := _clock(id,player.is_on_floor() and absf(player.position.y-top.y)<4 and x>=-16 and x<=length+16,dt)
	if t < 0: return
	if _once(id): GameFX.play(self,"crack",-7)
	deck.position.x = top.x+roundf(sin(t*64)*4)
	if t >= delay:
		deck.collision_layer = 0
		deck.position.y = top.y+pow(t-delay,2)*950
		if deck.position.y > 730: deck.hide()

func _prints(p: Vector2, dt: float) -> void:
	var t := _clock("flash",p.x>=475,dt)
	if t>0 and t<1.34:
		objects.camera.amount = t
		for snap in ([.53,.99] if rematch.has("flash") else [.71]):
			if t-dt<snap and t>=snap:
				objects.camera.flash = .14
				GameFX.play(self,"camera",-5)
				if absf(p.x-690)<122 and p.y>569:
					_miss_trap("flash")
					return
		objects.camera.flash = maxf(0,objects.camera.flash-dt)
	if p.x>=945 and player.is_on_floor() and p.y>570: _save(979,584)
	_photo_double(p)
	_sinking("wet","prints",.29 if rematch.has("prints") else .62,dt)

func _on_ride() -> bool:
	var off: Vector2 = player.position-planks.ride.position
	return player.is_on_floor() and absf(off.y)<5 and off.x>=-15 and off.x<=planks.ride.get_child(0).shape.size.x+15

func _move_ride(target: Vector2) -> void:
	var platform: StaticBody2D = planks.ride
	if _on_ride(): player.position += target-platform.position
	platform.position = target
	var art: Prop = platform.get_child(1)
	art.amount = target.x*.025
	art.pivot = Vector2(1350,40)-target

func _procession(p: Vector2, dt: float) -> void:
	if p.x<590: flags.erase("struck")
	if p.x>=658 and p.x<=716 and player.is_on_floor() and p.y>578 and _once("struck"):
		var stronger := rematch.has("dhol")
		player.velocity.y = -775.0 if stronger else -710.0
		player.edge_grace = 0
		player.jump_buffer = 0
		player.squash = Vector2(.78,1.21)
		GameFX.play(self,"dhol",-5,1.12 if stronger else .96)
		GameFX.burst_dust(self,objects.drum.position,Decor.GOLD,12,5)
		objects.drum.flash = .23
	objects.drum.flash = maxf(0,objects.drum.flash-dt)
	if _on_ride() and not riding:
		riding = true
		fall_key = "carriage"
		GameFX.play(self,"roll",-5)
	if not riding: return
	ride_time += dt
	var early := rematch.has("carriage")
	var reach := 458 if early else 526
	var u := fmod(ride_time,6.0)
	var travel := clampf(minf(u,5.6-u)/2.4,0,1)
	var front: bool = _on_ride() and p.x-planks.ride.position.x>153
	var brake := _clock("reversal",front and u>1.35,dt)
	var retreat := 0.0
	if brake>0:
		# Hold the travel clock during the feint to preserve a full takeoff window.
		if brake<1.13: ride_time -= dt
		if _once("reverse_bell"): GameFX.play(self,"skid",-4)
		var start := .28 if early else 0.0
		retreat = (148 if early else 111)*(smoothstep(start,start+.32,brake)-smoothstep(start+.38,start+.82,brake))
	_move_ride(ride_origin+Vector2(reach*smoothstep(0,1,travel)-retreat,0))
	if u>=2.15 and _once("bell"): GameFX.play(self,"phatak_ding",-9)
	if u<2: flags.erase("bell")
	if retry_clues.has("carriage"):
		retry_clues.carriage.position.x = planks.ride.position.x+113

func _buffet(p: Vector2, dt: float) -> void:
	var t := _clock("steam",p.x>=403,dt)
	if t>=0:
		var jet := t>.46 and t<1.11 or (rematch.has("steam") and t>1.43 and t<2.15)
		objects.pot.state = int(jet)
		objects.pot.amount = t
		if jet and _once("hiss"): GameFX.play(self,"spray",-5)
		if not jet: flags.erase("hiss")
		if absf(p.x-690)<54 and (jet or p.y>540):
			_miss_trap("steam")
			return
	if p.x>884 and p.y>580 and player.is_on_floor() and not checkpoint:
		_save(914,584)
		checkpoint = true
	_buffet_line(p,dt)
	if player.dying: return
	planks.belt.get_child(1).amount = -age*146
	if p.x>=1060 and p.x<1650 and p.y>581 and player.is_on_floor(): player.position.x -= 146*dt
	var slide := _clock("plates",p.x>1330,dt)
	objects.plates.amount = slide
	objects.plates.changed = rematch.has("plates")
	if slide<0: return
	if _once("clank"): GameFX.play(self,"shutter_clank",-6)
	for offset in ([0,137] if objects.plates.changed else [0]):
		var center: float = 1810-285*slide+offset
		if center>1060 and absf(p.x-center)<44 and p.y>525: _miss_trap("plates")

func _tower(p: Vector2, dt: float) -> void:
	if not returning:
		_sinking("lid","lid",.32 if rematch.has("lid") else .66,dt)
		objects.shoe.position.y = 309+5*sin(4*age)
		if flags.has("lid") and p.y>550:
			_miss_trap("lid","fall")
		elif p.x>=1130 and p.y>481 and player.is_on_floor():
			player.respawn()
			_notify_player("GIFTS UPSTAIRS!")
		elif absf(p.x-1340)<46 and p.y<=356 and p.y>=276:
			returning = true
			carrying.show()
			_save(1320,353)
			_turn_route()
			GameFX.play(self,"ticket",-5)
			_notify_player("LEFT JUTTI!  ←")
			last_spawn = player.spawn
		return
	# The whole return route fails in sequence once the shoe moves.
	if flags.has("hold_stack"):
		if absf(p.x-player.spawn.x)<8 and absf(p.y-player.spawn.y)<8: return
		flags.erase("hold_stack")
	var escape := _clock("escape",true,dt)
	var lead := .94 if rematch.has("collapse") else 1.44
	for i in 3:
		var id: String = ["stack","return_step","return_end"][i]
		var deck: StaticBody2D = planks[id]
		var home: Vector2 = deck.get_meta("home")
		var drop := escape-lead-i*1.7
		if drop<-.45: continue
		if _once("rumble_"+id): GameFX.play(self,"crack",-6)
		deck.position.x = home.x+roundf(4*sin(escape*60))
		if drop>=0:
			deck.collision_layer = 0
			deck.position.y = home.y+drop*drop*1050
			if deck.position.y>730: deck.hide()
	if p.y>403 or (p.x<780 and p.y>310):
		_miss_trap("collapse","fall")
		return
	var t := _clock("jack",p.x<(742 if rematch.has("jack") else 632),dt)
	if t>0:
		objects.jack.amount = smoothstep(.22,.47,t)
		if t>.22 and _once("pop"): GameFX.play(self,"boing",-6)
		if absf(p.x-objects.jack.position.x)<53 and p.y>215-objects.jack.amount*69 and p.y<231:
			_miss_trap("jack")


func _cannon(dt: float) -> void:
	var t := _clock("confetti",player.position.x>=1486,dt)
	if t<0: return
	var live := (t>.48 and t<1.25) or (rematch.has("confetti") and t>1.57 and t<2.28)
	objects.cannon.state = int(live)
	objects.cannon.amount = t
	if live and _once("bang"): GameFX.play(self,"zap",-4)
	if not live: flags.erase("bang")
	if live and absf(player.position.x-1780)<60 and player.position.y>356:
		_miss_trap("confetti")

func _statues(p: Vector2, dt: float) -> void:
	var t := _clock("dance",p.x>=466,dt)
	var beat := fmod(t+(.66 if rematch.has("dance") else 0),2.73) if t>=0 else 0.0
	var phase := 2 if beat>=1.9 else (1 if beat>=1.4 else 0)
	var art: Prop = planks.lights.get_child(1)
	art.state = phase
	art.amount = beat
	objects.dance.amount = beat
	if objects.dance.state != phase:
		GameFX.play(self,"phatak_ding" if phase==2 else "dhol",-8)
	objects.dance.state = phase
	objects.beat_sign.text = ["DANCE"," ... ","FREEZE"][phase]
	if phase == 2 and p.x>495 and p.x<1250 and (absf(player.velocity.x)>10 or not player.is_on_floor()):
		_miss_trap("dance")
	if p.x>=1320 and player.is_on_floor(): _save(1360,584)
	_cannon(dt)

func _terrace(p: Vector2, dt: float) -> void:
	var t := _clock("swing",p.x<2030,dt)
	if t>=0:
		var u := fmod(t,5.8)
		var travel := clampf(minf(u-.93,5.55-u)/1.97,0,1)
		if rematch.has("swing") and u<3.45:
			travel = clampf((u-.93-clampf(u-1.91,0,.55))/1.97,0,1)
		var x := 340.0*cos(PI*travel)
		# A second hook catches the ropes halfway through the arc.
		var transfer := smoothstep(.53,.82,travel)
		var shift := Vector2(-64,-36)*transfer
		var pivot := Vector2(1350+shift.x,40)
		_move_ride(Vector2(1230+x,40+sqrt(231200-x*x))+shift)
		var seat: Prop = planks.ride.get_child(1)
		seat.pivot = pivot-planks.ride.position
		seat.queue_redraw()
		objects.hooks.amount = transfer
		if transfer>.5 and _once("hook"): GameFX.play(self,"shutter_clank",-7)
		if transfer==0: flags.erase("hook")
		if _on_ride() and _once("on_swing"): GameFX.play(self,"swing",-6)
	if p.x<828 and p.y<=381 and player.is_on_floor(): _save(744,380)
	if absf(p.x-460)<(114 if rematch.has("garland") else 69) and p.y<354:
		_miss_trap("garland")

func _valet(p: Vector2, dt: float) -> void:
	if flags.has("broken"): return
	var t := _clock("car",p.x>338,dt)
	if t<0: return
	if _once("horn"): GameFX.play(self,"auto_horn",-4)
	var fast := rematch.has("car")
	var x := 40+maxf(0,t-(1.30 if fast else .60))*(436 if fast else 330)
	objects.car.position.x = minf(x,1440)
	objects.car.amount = t*12
	if absf(p.x-708)<(93 if rematch.has("pots") else 52) and p.y>531:
		_miss_trap("pots")
		return
	if x>=1440:
		objects.barrier.hide()
		objects.car.hide()
		GameFX.shake(camera,5,.16)
		GameFX.play(self,"shutter_clank",-3)
		GameFX.burst_dust(self,Vector2(1550,510),Decor.GOLD,20,6)
		flags.broken = true
		return
	if p.x>1514: player.position.x = 1514
	if x>40 and absf(p.x-x)<116 and p.y>509:
		_miss_trap("car")

func _backstage(p: Vector2, dt: float) -> void:
	var t := _clock("spot",p.x>384,dt)
	var sweep := maxf(0,t-.26)
	if rematch.has("spot"):
		sweep = maxf(0,sweep-clampf(sweep-1.16,0,.46)*2)
	var beam := 976+482*cos(PI*sweep/2.35)
	objects.beam.position.x = beam
	var safe := false
	for x in [655,966,1277]:
		if absf(p.x-x)<76 and player.is_on_floor(): safe = true
	objects.beam.state = int(safe)
	if not safe and absf(p.x-beam)<60 and p.x>454 and p.x<1480 and not checkpoint:
		GameFX.play(self,"sweep",-6)
		_miss_trap("spot")
		return
	if p.x>1516 and not checkpoint:
		checkpoint = true
		objects.beam.hide()
		_save(1540,584)
	if returning:
		fugitive.position.x = minf(aisle+60,fugitive.position.x+380*dt)
		fugitive.amount += dt
		return
	var shuffle := _clock("shuffle",p.x>1600,dt)
	if shuffle<0: return
	var progress := smoothstep(.14,.93,shuffle)
	objects.shoe.position = Vector2(2180-360*progress,540-100*sin(progress*PI))
	objects.fake.position.x = 1820+360*progress
	if shuffle>=.93 and p.y>504:
		if absf(p.x-objects.shoe.position.x)<46:
			returning = true
			objects.shoe.hide()
			objects.fake.hide()
			fugitive.position = Vector2(1890,584)
			fugitive.show()
			_notify_player("CHOR!  →")
			GameFX.play(self,"ticket",-5)

		elif absf(p.x-objects.fake.position.x)<41:
			player.position.x = 1560
			GameFX.play(self,"boing",-7)
			_notify_player("PLASTIC?!")

func _reception(p: Vector2, dt: float) -> void:
	if pose_required:
		if absf(p.x-540)<=108 and p.y<177:
			message.hide()
			GameFX.play(self,"camera",-4)
			GameFX.burst_dust(self,p,Decor.CREAM,24,6)
			player.begin_door_entry(p+Vector2(0,18))
		return
	if not returning:
		# The cousins copy the runner. Let a jump draw the ribbon overhead.
		var t := _clock("ribbon",p.x>308 and p.y<586 and player.velocity.y<0,dt)
		var lift := smoothstep(.24,.56,t)
		if rematch.has("ribbon"):
			lift += smoothstep(1.49,1.83,t)-smoothstep(.68,.95,t)
		objects.ribbon.amount = lift
		if t>.24 and _once("shout"): GameFX.play(self,"swing",-4)
		if absf(p.x-688)<85 and 42+lift*186 < 600-p.y+79:
			_miss_trap("ribbon")
			return
		if p.x>=1140 and p.y>595 and player.is_on_floor(): _save(1156,600)
		_sinking("stair","stair",.37 if rematch.has("stair") else .72,dt)
		if p.x>2130 and absf(p.y-350)<5 and player.is_on_floor():
			returning = true
			_save(2160,350)
			last_spawn = player.spawn
			_turn_route()
			_notify_player("CARDBOARD?!  ←")
			GameFX.play(self,"slap_thud",-3)
		return
	if p.x<1460 and rematch.has("veil"): _enable("fringe",false)
	_unroll("veil","veil",p.x<1460,1000,1244 if rematch.has("veil") else 1190,dt)
	if p.y>378 or (p.x<1680 and p.y>290):
		if timers.has("veil"): _miss_trap("veil","fall")
		else: player.respawn()

func _show_helper(text: String) -> void:
	message.text = text
	helper_time = 2.2
	if in_court: message.position.y = 88
	elif returning and street_number in [25,30]: message.position.y = 311
	message.show()

func _finish() -> void:
	_record_clear()
	var chapter := Chapters.chapter(street_number)
	if street_number < Chapters.BOOK[chapter].first + Chapters.CHAPTER_SIZE - 1:
		Chapters.play(self,street_number+1)
		return
	GameFX.confetti($TouchControls,80)
	var total := Chapters.count(records,"tickets",chapter)
	var title := "CHAPTER 3 CLEARED!" if Chapters.count(records,"best",chapter) == 10 else "PAIR DELIVERED!"
	_show_story(title,"Both shoes fit! Everyone made the photo.\n%d / 10 bonus tickets punched" % total)
	var photo := Decor.new(Decor.Part.PORTRAIT)
	photo.position = get_viewport_rect().size*.5 - Vector2(0,240)
	photo.scale = Vector2.ONE*.85
	photo.rotation = -.06
	story_layer.add_child(photo)
	var runner := Sprite2D.new()
	runner.texture = Player.SHEET
	runner.region_enabled = true
	runner.region_rect = Rect2(546,292,122,129)
	runner.scale = Vector2.ONE*.51
	runner.position = Vector2(33,-49)
	photo.add_child(runner)
	message.text = "Swipe up or press Space for Chapter 4   •   Lunch Break"
	story_layer.tree_exited.connect(message.show)

# The first arch leads into a second courtyard. Every cell has a safe seam,
# a world-space trigger and one persistent retry key. No automatic warnings.
const COURTS := [
	[1060,"TORAN",["petals","scissor_gap","welcome"]],
	[1450,"DARKROOM",["negatives","exposure"]],
	[1440,"BAND BAJA",["bass","brass"]],
	[1370,"MITHAI",["laddoo","tables","tea"]],
	[1360,"SHAGUN",["parcels","cousin","envelope"]],
	[1030,"ENCORE",["remix","dancer","blackout"]],
	[1090,"ROOFTOPS",["planters","trellis","lantern","awning"]],
	[1070,"CAR PARK",["cones","valet","ramp","reverse","boom"]],
	[990,"GREEN ROOM",["mirror","wardrobe","sentry","curtain","twins"]],
	[1100,"MANDAP",["sparks","steps","band","chandelier","aisle","portrait"]]
]
var in_court := false
var court_done := false
var court_start: int
## The lobby in front of the first piece starts here. See guests.gd.
var court_door: int
var court_exit: int
var centres := {}
var models := {}

func _build_court() -> void:
	var plan: Array = COURTS[street_number-21]
	var pitch: int = plan[0]
	court_door = aisle + 400
	court_start = court_door + Guests.LOBBY[street_number]
	court_exit = court_start+300+pitch*plan[2].size()
	var last_arch := gate_text.text
	if street_number != 21: gate_text.text = plan[1]
	_wedding_prop("backdrop",court_door,0,court_exit-court_door+400,street_number,"court_sky").z_index = 0
	_decor(Decor.Part.HALL,court_door,0,street_number-21,court_exit-court_door+400)
	_deck(court_door,court_start+300,584)
	_sign(self,plan[1],court_door+150,318)
	_decor(Decor.Part.GUEST,court_start+72,584,3)
	var edge := court_start+300
	for key in plan[2]:
		var c := edge+pitch/2
		centres[key] = c
		_build_piece(key,c,edge,edge+pitch)
		edge += pitch
	_deck(edge,edge+400,584)
	court_exit += 160
	var court_gate := _decor(Decor.Part.ARCH,court_exit,584,street_number)
	objects.court_arch = court_gate
	_sign(court_gate,"DULHA" if street_number==30 else last_arch,0,-222)

func _build_piece(key: String,c: int,left: int,right: int) -> void:
	var style := ""
	match key:
		"negatives","tables","parcels","trellis","ramp","wardrobe","steps":
			var surface: String = {"negatives":"print","tables":"buffet","parcels":"gift","ramp":"ledge","wardrobe":"gift"}.get(key,"ledge")
			_deck(left,c-315,584)
			_deck(c-245,c-35,501,surface,key+"_a")
			_deck(c+45,c+245,418,surface,key)
			_deck(c+335,right,584)
			if key in ["tables","wardrobe","ramp"]:
				_deck(c-315,c+335,584)
				_wedding_prop("pots",c,584,0,0,key+"_low")
			if key=="trellis": _wedding_prop("flowers",c+342,330,0,0,"vines")
			if key=="steps":
				var guest := _decor(Decor.Part.GUEST,c-130,501,3)
				guest.reparent(planks[key+"_a"])
			if key=="wardrobe": _wedding_prop("screen",c+150,418,150,0,"closet")
			if key=="ramp":
				var plant := _decor(Decor.Part.PLANT,c+174,418)
				plant.reparent(planks[key])
			_rule(key,c-370,584,"Too slow! Sike!",true)
			return
		"scissor_gap","envelope","blackout","awning","aisle":
			_deck(left,c-274,584)
			_deck(c-190,c+190,584,"disco" if key=="blackout" else "runner",key)
			_deck(c+274,right,584)
			if key=="scissor_gap": _wedding_prop("scissors",c,406)
			if key=="blackout":
				var decoy := _decor(Decor.Part.ARCH,c,584,26)
				_sign(decoy,"EXIT",0,-244)
				decoy.reparent(planks[key])
			if key=="awning": _decor(Decor.Part.PLANT,c+394,584)
			if key=="envelope": _wedding_prop("jack",c,584,0,0,"gift_lid")
			_rule(key,c-295,584,"Short stay!",true)
			return
		"bass","band":
			_deck(left,c-150,584)
			_deck(c+182,c+351,499)
			_deck(c+182,right,584)
			_wedding_prop("drum",c-206,584,0,0,key)
			_rule(key,c-300,584,"Mega beat!")
			return
		"remix":
			_deck(left,left+116,584)
			_deck(right-116,right,584)
			_deck(left,right,584,"disco",key)
			_wedding_prop("dance",c,584,0,0,key)
			objects.dj_title = _sign(self,"ENCORE",c,253)
			_rule(key,c-405,584,"DJ said freeze!")
			return
		"valet","sentry","twins","dancer","cousin":
			style = "runner_guest"
		"laddoo","petals","cones","reverse":
			style = "rolling"
		"chandelier","lantern","boom","curtain","brass":
			style = "pendulum"
		"exposure","portrait","mirror":
			style = "beam"
		"tea","sparks": style = "cannon"
		"welcome": style = "jack"
		"planters": style = "pots"
	_deck(left,right,584)
	var art := _wedding_prop(style,c,584,0,street_number-21,key)
	models[key] = style
	if style=="beam":
		_decor(Decor.Part.GUEST,c-208,584,4)
		_wedding_prop("camera",c,367,0,0,key+"_lens")
	if key=="welcome":
		_decor(Decor.Part.ARCH,c,584,21)
		_sign(self,"WELCOME",c,363)
	if key=="twins": _decor(Decor.Part.GUEST,c+157,584,1)
	if key=="reverse":
		art.style = "car"
		art.scale = Vector2(.66,.66)
	if key=="tea": art.style = "pot"
	if key=="cones": art.style = "cone"
	if key=="curtain": art.style = "drape"
	if key=="portrait":
		art.style = "mat"
		art.z_index = 4
		objects.portrait_lens.position.y = 584
	if key=="tea": _decor(Decor.Part.STALL,c+280,584,3)
	var advice := "Guest alert!"
	match style:
		"rolling": advice = "Heads up! Too late!"
		"beam": advice = "Say paneer!"
		"pendulum": advice = "Bonk o'clock!"
		"cannon": advice = "Boom! Again!"
		"pots","jack": advice = "Oops, wider!"
	if key=="welcome": advice = "Not so welcome!"
	if key=="portrait": advice = "Photobombed!"
	if key=="tea": advice = "Chai break!"
	if key=="reverse": advice = "Brake check!"
	if key=="mirror": advice = "Mirror gotcha!"
	_rule(key,c-149 if style in ["pots","jack"] else c-346,584,advice,style in ["pots","jack"])

func _enter_court() -> void:
	in_court = true
	direction = 1
	player.level_width = court_exit+240
	player.exit_x = player.level_width+1000
	world_width = player.level_width
	_save(court_door+160,584)
	player.position = player.spawn
	player.velocity = Vector2.ZERO
	player.sprite.flip_h = false
	timers.clear()
	flags.clear()
	_reset_court()
	_follow_camera(player.position.x)
	_update_carried()

func _follow_camera(target: float) -> void:
	if not in_court:
		super._follow_camera(target)
		return
	var half := get_viewport_rect().size.x/(2*camera.zoom.x)
	super._follow_camera(maxf(target,court_door+half))

func _reset_court() -> void:
	if fugitive:
		fugitive.visible = not recovered
		fugitive.position = Vector2(player.spawn.x+220,584)
		if street_number==30: fugitive.position.x = court_exit+65
	if objects.has("gift_lid"): objects.gift_lid.position.y = 584
	for key in centres:
		if planks.has(key):
			planks[key].position = planks[key].get_meta("home")
			_enable(key,true)
		if objects.has(key):
			objects[key].reset(rematch.has(key))
			objects[key].position = Vector2(centres[key],584)
			if models.get(key,"")=="beam" and key!="portrait": objects[key].hide()
			if key in ["bass","band"]: objects[key].position.x -= 206

func _nearest_key(x: float) -> String:
	var pick := ""
	for key in centres:
		if pick=="" or absf(x-centres[key])<absf(x-centres[pick]): pick = key
	return pick

func _tick_court(p: Vector2,dt: float) -> void:
	player.position.x = maxf(p.x,court_door+38)
	var grounded := bool(player.is_on_floor())
	if street_number==29 and not recovered: _pursue_shoe(p,dt)
	if street_number==30 and not recovered and (p.x>=court_exit-110 or flags.has("celebrate")):
		_runaway_camera(p,dt)
		return
	for key in centres:
		var c: int = centres[key]
		var x := p.x-c
		if absf(x)>820 or (x>=410 and player.spawn.x>=c+430): continue
		if x>=407 and c+850<court_exit and grounded and absf(p.y-584)<4 and c+430>player.spawn.x:
			_save(c+430,584)
		var alt := rematch.has(key)
		if models.has(key):
			_act_prop(key,c,x,p.y,alt,dt)
		elif key=="remix":
			_encore(x,alt,dt)
		elif key in ["bass","band"]:
			if grounded and x>=-213 and x< -157:
				player.velocity.y = -892 if alt else -792
				GameFX.play(self,"dhol",-4)
		else:
			var delay := .32 if alt else .66
			if key=="blackout": delay = .3 if alt else .49
			if key=="aisle": delay = .25 if alt else .43
			_sinking(key,key,delay,dt)
			if objects.has(key+"_low"):
				var pots: Prop = objects[key+"_low"]
				if pots.changed != alt:
					pots.changed = alt
					pots.queue_redraw()
			if key=="wardrobe":
				objects.closet.position.y = planks[key].position.y
			if key in ["negatives","steps","parcels"]:
				var first: StaticBody2D = planks[key+"_a"]
				var home: Vector2 = first.get_meta("home")
				var elapsed := _clock(key+"_shift",x>=-396,dt)
				var shift := 52 if alt else 32
				if key=="parcels": shift = -shift
				first.position.x = home.x+roundf(shift*smoothstep(.05,.42,elapsed))
			if key=="blackout" and timers.has(key):
				planks[key].get_child(1).state = 2
			if key=="envelope" and timers.has(key):
				objects.gift_lid.amount = smoothstep(0,.2,timers[key])
				objects.gift_lid.position.y = planks[key].position.y
			if objects.has(key+"_low") and absf(x)<(82 if alt else 55) and p.y>535:
				_miss_trap(key)
		if player.dying: return
	if grounded and absf(p.x-court_exit)<46 and absf(p.y-584)<6:
		if street_number in [29,30] and not recovered: return
		if street_number!=30:
			player.begin_door_entry(Vector2(court_exit,559))
			return
		court_done = true
		in_court = false
		world_width = aisle
		player.level_width = aisle
		_save(181,232)
		player.position = player.spawn
		player.velocity = Vector2.ZERO
		_turn_route()
		_follow_camera(181)
		_update_carried()

func _encore(x: float, alt: bool, dt: float) -> void:
	var t := _clock("remix",x>=-424,dt)
	var end := 2.42 if alt else 1.85
	var phase := 0 if t<.4 or t>end else (1 if t<.92 else 2)
	if t>.4 and _once("cut"): GameFX.play(self,"phatak_ding",-6)
	if t>1.24 and _once("false_start"): GameFX.play(self,"dhol",-6)
	if t>end and _once("resume"): GameFX.play(self,"dhol",-4)
	objects.dj_title.text = ["DANCE"," ... ","FREEZE"][phase]
	for art in [planks.remix.get_child(1),objects.remix]:
		art.state = phase
		art.amount = clampf(t*2.06,0,1.9) if t<=end else 0.0
	# Tile motion is environmental. Only voluntary movement breaks the freeze.
	var drift := (-106.0 if alt else 93.0)*smoothstep(.92,end,t)
	var previous := (-106.0 if alt else 93.0)*smoothstep(.92,end,t-dt)
	var deck: StaticBody2D = planks.remix
	var home: Vector2 = deck.get_meta("home")
	deck.position.x = home.x+drift
	if player.is_on_floor() and absf(x-previous)<502:
		player.position.x += drift-previous
	if phase==2 and absf(x)<421 and (absf(player.velocity.x)>10 or not player.is_on_floor()):
		_miss_trap("remix")

func _act_prop(key: String,c: int,x: float,y: float,alt: bool,dt: float) -> void:
	var art: Prop = objects[key]
	var t := maxf(0,_clock(key,x>=-370,dt))
	var hit := false
	match models[key]:
		"runner_guest","rolling":
			var speed := 267 if alt else 192
			var offset := maxf(-350,246-t*speed)
			if key in ["dancer","twins"]:
				offset += sin(t*6)*45
			if key=="reverse":
				# Accelerate into the lane, brake, then back over the expected landing.
				var brake := .64 if alt else .89
				var hold := .76 if alt else .16
				offset = 246-(88 if alt else 193)*smoothstep(0,brake,t)
				offset += 85*smoothstep(brake,brake+hold,t)
				offset -= (565 if alt else 472)*smoothstep(brake+hold,brake+hold+.85,t)
				art.state = int(t>=brake and t<brake+hold)
				if art.state and _once("brake_lights"): GameFX.play(self,"skid",-5)
			if key=="cousin":
				offset += 128*smoothstep(.48,.75,t)
			if key=="sentry": offset = 90*sin(t*(4.0 if alt else 2.5))
			art.position.x = c+offset
			if key=="laddoo": art.position.y = 584-absf(sin(t*4))*27
			art.amount = t
			if t>.01 and _once(key):
				GameFX.play(self,"roll" if models[key]=="rolling" else "swing",-8)
			hit = absf(x-offset)<43 and y>art.position.y-(84 if models[key]=="runner_guest" else 50)
			if key=="reverse": hit = absf(x-offset)<82 and y>528
		"pendulum":
			var up := 1.7 if alt else 1.24
			var lift := 1.0-smoothstep(.05,.52,t)+smoothstep(up,up+.45,t)
			if key=="lantern": art.position.x = c+sin(t*3)*82
			if key=="brass": lift *= 1.0-smoothstep(2.85,3.15,t)+smoothstep(3.8,4.2,t)
			art.amount = lift
			if t>.05 and _once(key): GameFX.play(self,"phatak_ding",-6)
			hit = absf(player.position.x-art.position.x)<69 and y-78<555-lift*205
		"beam","cannon":
			var live := (t>.51 and t<1.46) or (alt and t>1.68 and t<2.44)
			if key=="mirror": art.position.x = c+84*sin(t*4)
			if key=="portrait": live = absf(x)<(98 if alt else 75)
			art.amount = t
			if live and art.state==0: GameFX.play(self,"zap",-7)
			art.state = int(live)
			if models[key]=="beam":
				art.visible = live or key=="portrait"
				objects[key+"_lens"].flash = .12 if live else 0
				hit = live and absf(player.position.x-art.position.x)<66
				if key=="mirror": hit = hit and absf(player.velocity.x)>10
				if key=="portrait":
					art.changed = alt
					hit = live and y>575
			else:
				hit = (live or (key=="tea" and y>533)) and absf(x)<58
		"jack":
			art.amount = smoothstep(.46,.69,t)
			art.position.x = c-45 if alt else c
			if t>.46 and _once(key): GameFX.play(self,"boing",-6)
			hit = absf(player.position.x-art.position.x)<44 and y>584-art.amount*69
		"pots":
			hit = absf(x)<(82 if alt else 51) and y>538
	if hit: _miss_trap(key)

func _build_tricks() -> void:
	match street_number:
		21:
			_rule("charge",1480,584,"Arch attacked!",true)
		22:
			negative = Sprite2D.new()
			negative.texture = Cast.texture()
			negative.region_enabled = true
			negative.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			negative.modulate = Color(1.4,.38,.75,.84)
			negative.scale = Vector2(.6,.6)
			negative.z_index = 5
			add_child(negative)
			_rule("echo",1020,584,"Double vision!")
		24:
			for i in 3: line_guests.append(_decor(Decor.Part.GUEST,1080+i*65,492,2+i))
			_rule("queue",945,584,"Line cut! Oops!")
		25:
			_rule("collapse",1290,353,"Box drop!")
		27:
			_wedding_prop("hooks",1350,40)
		29,30:
			fugitive = _wedding_prop("prize_guest",0,584,0,3,"fugitive")
			fugitive.z_index = 5
			if street_number==29:
				prize = Decor.new(Decor.Part.SHOE)
				prize.scale = Vector2(.93,.93)
			else:
				prize = Prop.new("hand_camera")
				objects.fake_banner = _sign(objects.court_arch,"PERFECT SHOT!",0,-282,233)
				objects.fake_banner.get_parent().hide()
			prize.position = Vector2(-26,-119)
			fugitive.add_child(prize)

func _photo_double(p: Vector2) -> void:
	if p.x<1005 or p.x>1800:
		snapshots.clear()
		negative.hide()
		return
	if _once("negative"): GameFX.play(self,"camera",-6)
	snapshots.append([p,player.sprite.region_rect,player.sprite.position,player.sprite.flip_h])
	var delay := 38 if rematch.has("echo") else 61
	var developing := snapshots.size()<=delay
	var frame: Array = snapshots.front() if developing else snapshots.pop_front()
	var past: Vector2 = frame[0]
	negative.position = past+frame[2]
	negative.region_rect = frame[1]
	negative.flip_h = frame[3]
	negative.show()
	if developing:
		var exposure := snapshots.size()/float(delay)
		negative.position.x -= 109*(1.0-exposure)
		negative.modulate.a = .25+.59*exposure
		return
	if absf(p.x-past.x)<31 and absf(p.y-past.y)<67:
		_miss_trap("echo")

func _buffet_line(p: Vector2,dt: float) -> void:
	var t := _clock("queue",p.x>=930,dt)
	var leave := .69 if rematch.has("queue") else .24
	var rush := leave+1.84
	for i in 3:
		var guest := line_guests[i]
		var depart := leave+.12*(2-i)
		var out := smoothstep(depart,depart+.72,t)
		var back := smoothstep(rush,rush+.72,t)
		guest.position.x = 1080+i*65+326*out-545*back
		guest.position.y = 492-absf(sin(t*12))*7
		guest.visible = out<1 or (back>0 and back<1)
		if guest.visible and absf(p.x-guest.position.x)<37 and p.y>408 and p.y<510:
			_miss_trap("queue")
			return
	if t>=rush and _once("rush"): GameFX.play(self,"swing",-7)

func _pursue_shoe(p: Vector2,dt: float) -> void:
	# The cousin waits for a straggler, then doubles back at the last arch.
	var turn := court_exit-80
	var flee := _clock("shoe_turn",p.x>turn-240,dt)
	fugitive.amount += dt
	if flee<0:
		fugitive.position.x = minf(turn,maxf(p.x+155,minf(p.x+355,fugitive.position.x+330*dt)))
		return
	fugitive.position.x = turn-238*smoothstep(0,.62,flee)
	if absf(p.x-fugitive.position.x)<54 and p.y<525:
		recovered = true
		fugitive.hide()
		prize.reparent(carrying,false)
		prize.position = Vector2(-22,-18)
		prize.scale = Vector2.ONE
		GameFX.play(self,"ticket",-5)
		_notify_player("RIGHT JUTTI!")
	elif flee>.68 and _once("shoe_hint"):
		_notify_player("CHOR!  ←")

func _runaway_camera(p: Vector2,dt: float) -> void:
	if _once("celebrate"):
		objects.portrait_lens.hide()
		objects.fake_banner.get_parent().show()
		_notify_player("SHAADI DONE?")
		GameFX.confetti($TouchControls,32)
		GameFX.play(self,"checkpoint",-4)
		_save(court_exit-95,584)
		last_spawn = player.spawn
		direction = -1
	var t := _clock("getaway",true,dt)
	fugitive.amount = t
	fugitive.position.x = court_exit+65-515*smoothstep(.37,1.45,t)
	if t>.4 and _once("camera_ran"):
		objects.fake_banner.text = "NO CAMERA?!"
		_notify_player("CAMERA!  ←")
		GameFX.play(self,"camera",-4)
	if t>1.22 and absf(p.x-fugitive.position.x)<56 and p.y<527:
		recovered = true
		fugitive.hide()
		direction = 1
		objects.fake_banner.get_parent().hide()
		_notify_player("PHOTO  →")
		GameFX.play(self,"ticket",-6)
	elif t>2.35 and _once("camera_hint"):
		_notify_player("CAMERA!  ←")
