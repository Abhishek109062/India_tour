extends CanvasLayer
## Entry scene and pausable chapter browser. Opening the map during play keeps
## the running level alive until the player actually chooses another journey.
const Chapters = preload("res://scripts/chapters.gd")
const Daily = preload("res://scripts/daily.gd")
const FX = preload("res://scripts/game_fx.gd")
const Art = preload("res://scripts/journey_art.gd")
const Cast = preload("res://scripts/cast.gd")
const INK := Color("#111b31")
const PAPER := Color("#fff0c7")
const GOLD := Color("#ffca42")
const MINT := Color("#6ce6be")
const TEAL := Color("#116c73")
const SLATE := Color("#233453")
enum Page { HOME, ROUTE, INTRO, PAUSE, TEST, CAST }
const PINK := Color("#ff8fd0")
signal resumed
var level: Node
var opening_chapter := -1
var page: Page
var records := ConfigFile.new()
var stage := 1
var chapter := 0
var screen: Control
var shade: ColorRect
var art: Art
var primary: Button
var sound_button: Button
var stops: Array[Button] = []
var stub: Control
var elapsed := 0.0
var leaving := false
var from_route := false
var dialogue: Label
var speaker: Label
var remix := false
var pick := 0
@onready var sound := get_node("/root/GameSound")
@onready var music := get_node("/root/GameMusic")

func _ready() -> void:
	layer = 20
	if not level: music.play("streets")
	get_viewport().size_changed.connect(_layout)
	get_tree().quit_on_go_back = false
	if level:
		records = level.records
		if opening_chapter >= 0:
			chapter = opening_chapter
			stage = Chapters.BOOK[chapter].first
			_start()
		else:
			_pause()
	else:
		if FileAccess.file_exists(Chapters.SAVE_PATH):
			records.load(Chapters.SAVE_PATH)
		_home()

func _layout() -> void:
	if not screen: return
	var view := get_viewport().get_visible_rect().size
	screen.position = ((view - screen.size) * .5).floor()
	if shade:
		shade.position = -screen.position
		shade.size = view

func _page(value: Page) -> void:
	if screen:
		screen.hide()
		screen.queue_free()
	page = value
	stops.clear()
	primary = null
	sound_button = null
	stub = null
	shade = null
	screen = Control.new()
	screen.name = "Page"
	screen.size = Vector2(1280,720)
	screen.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(screen)
	if value in [Page.HOME, Page.ROUTE, Page.INTRO]:
		var mode := Art.View.TITLE if value == Page.HOME else (Art.View.MAP if value == Page.ROUTE else Art.View.INTRO)
		art = Art.new(mode, value != Page.HOME and Chapters.BOOK[chapter].night,
			value != Page.HOME and Chapters.BOOK[chapter].get("wedding", false),
			value != Page.HOME and Chapters.BOOK[chapter].get("office", false),
			"" if value == Page.HOME else Chapters.BOOK[chapter].get("theme", ""))
		screen.add_child(art)
	else:
		shade = _rect(screen,Rect2(),Color("#0a1428df"))
	_layout()
	screen.modulate.a = .4
	screen.create_tween().tween_property(screen,"modulate:a",1.0,.14)

func _rect(host: Node, bounds: Rect2, color: Color) -> ColorRect:
	var r := ColorRect.new()
	r.position = bounds.position
	r.size = bounds.size
	r.color = color
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(r)
	return r

func _font(size: int) -> FontVariation:
	var face := FontVariation.new()
	face.base_font = ThemeDB.fallback_font
	face.variation_embolden = .7 if size >= 23 else .4
	return face

func _label(host: Node, title: String, bounds: Rect2, font: int, ink := PAPER, left := false) -> Label:
	var label := Label.new()
	label.text = title
	label.size = bounds.size
	label.position = bounds.position
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if left else HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_override("font",_font(font))
	label.add_theme_font_size_override("font_size",font)
	label.add_theme_color_override("font_color",ink)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(label)
	return label

func _skin(fill: Color, edge: Color, radius: int, depth: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = fill
	box.border_color = edge
	box.set_border_width_all(4)
	box.set_corner_radius_all(radius)
	box.shadow_size = 1
	box.shadow_offset = Vector2(0,depth)
	box.shadow_color = INK
	return box

func _paint(btn: Button, fill: Color, rounded := false) -> void:
	var dark := fill in [GOLD,PAPER,MINT,PINK]
	var radius := 52 if rounded else 9
	btn.add_theme_stylebox_override("normal",_skin(fill,INK,radius,5))
	btn.add_theme_stylebox_override("hover",_skin(fill.lightened(.09),INK,radius,5))
	btn.add_theme_stylebox_override("pressed",_skin(fill.darkened(.1),INK,radius,1))
	var focus := _skin(Color.TRANSPARENT,Color.WHITE,radius,0)
	focus.shadow_size = 0
	focus.set_expand_margin_all(3)
	btn.add_theme_stylebox_override("focus",focus)
	for state in ["font_color","font_focus_color","font_hover_color","font_pressed_color"]:
		btn.add_theme_color_override(state, INK if dark else PAPER)

func _button(host: Node, id: String, title: String, bounds: Rect2, action: Callable, fill := SLATE, font := 23) -> Button:
	var btn := Button.new()
	btn.name = id
	btn.position = bounds.position
	btn.size = bounds.size
	btn.text = title
	btn.add_theme_font_override("font",_font(font))
	btn.add_theme_font_size_override("font_size",font)
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_paint(btn,fill)
	btn.pressed.connect(func():
		if leaving or not btn.is_visible_in_tree(): return
		if id not in ["Softer","Louder","Sound"]:
			FX.play(self,"tap",-8)
		action.call()
	)
	host.add_child(btn)
	return btn

func _sound_controls(compact: bool) -> void:
	if not compact:
		_button(screen,"Softer","−",Rect2(930,30,64,60),_volume.bind(-10))
		_button(screen,"Louder","+",Rect2(1180,30,64,60),_volume.bind(10))
	var x := 1076 if compact else 1001
	sound_button = _button(screen,"Sound","",Rect2(x,30,170,60),_volume.bind(0),TEAL,19)
	_sound_label()
	if page == Page.ROUTE: return
	var tune: Button
	tune = _button(screen,"Music","",Rect2(37,30,170,60) if page == Page.PAUSE else Rect2(888,30,170,60),func():
		music.toggle()
		_tune_label(tune),TEAL,19)
	_tune_label(tune)

func _tune_label(tune: Button) -> void:
	tune.text = "MUSIC   OFF" if music.muted else "MUSIC   ON"
	_paint(tune, SLATE if music.muted else TEAL)

func _sound_label() -> void:
	sound_button.text = "SFX   OFF" if sound.muted else "SFX   %d%%" % sound.percent
	_paint(sound_button, SLATE if sound.muted else TEAL)

func _volume(change: int) -> void:
	sound.adjust(change)
	_sound_label()
	if not sound.muted: FX.play(self,"tap",-7)

func _home() -> void:
	stage = Chapters.next_stop(records)
	chapter = Chapters.chapter(stage)
	_page(Page.HOME)
	_sound_controls(true)
	var title := "▶    PLAY"
	if records.has_section("best"):
		title = "▶    PLAY AGAIN" if records.has_section_key("best",str(stage)) else "▶    CONTINUE"
	primary = _button(screen,"Play",title,Rect2(157,415,412,87),_start,GOLD,32)
	_button(screen,"Chapters","CHAPTERS",Rect2(157,519,198,78),_route.bind(stage),TEAL,23)
	_button(screen,"Cast","CAST",Rect2(371,519,198,78),_cast,TEAL,23)
	var file := Daily.load_file()
	var streak := Daily.streak(file, Daily.today())
	_button(screen,"Daily","AAJ KA CHAKKAR   •   %s%s" % [Daily.status(file, Daily.today()), "   •   %d DAYS" % streak if streak > 1 else ""],Rect2(157,613,412,58),func():
		if leaving: return
		leaving = true
		Daily.begin(self),PINK,18)

func _start() -> void:
	from_route = page == Page.ROUTE
	if level and level.street_number == stage and not level.player.finished and remix == Chapters.ulta and Daily.run.is_empty():
		_resume()
		return
	if remix:
		_launch(stage)
		return
	if stage != Chapters.BOOK[chapter].first:
		_launch(stage)
		return
	_page(Page.INTRO)
	elapsed = 0
	_button(screen,"Skip","SKIP   ▶",Rect2(1078,30,165,60),_launch.bind(stage),SLATE,20)
	var panel := _panel(Rect2(64,53,925,179))
	_label(panel,"CHAPTER %02d     /     %s" % [chapter+1,Chapters.BOOK[chapter].title.to_upper()],Rect2(32,14,845,32),18,MINT,true)
	speaker = _label(panel,"",Rect2(32,55,840,30),20,GOLD,true)
	dialogue = _label(panel,"",Rect2(32,83,848,71),28,PAPER,true)
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	primary = _button(screen,"Next","NEXT   →",Rect2(1032,611,210,70),_advance,GOLD)
	var guide := _panel(Rect2(66,642,753,53))
	_label(guide,Chapters.BOOK[chapter].get("controls", "Drag the joystick to run     •     Swipe up to jump"),Rect2(0,0,753,53),21)
	_beat(0)

func _beat(index: int) -> void:
	var beats: Array = Chapters.BOOK[chapter].intro
	if index == beats.size():
		_launch(stage)
		return
	art.set_beat(index)
	speaker.text = beats[index][0]
	dialogue.text = beats[index][1]
	if index == beats.size()-1:
		primary.text = "LET’S GO   ▶"
	FX.play(self,beats[index][2],-7)

func _advance() -> void:
	elapsed = 0
	_beat(art.beat + 1)

func _process(delta: float) -> void:
	if leaving or page != Page.INTRO: return
	elapsed += delta
	if elapsed >= 2.9:
		_advance()

func _launch(id: int) -> void:
	if leaving: return
	leaving = true
	Daily.run = {}
	Chapters.ulta = remix
	Chapters.play(self,id)

func _panel(bounds: Rect2) -> Panel:
	var panel := Panel.new()
	panel.position = bounds.position
	panel.size = bounds.size
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel",_skin(INK,GOLD,12,6))
	screen.add_child(panel)
	return panel

func _route(id: int) -> void:
	chapter = Chapters.chapter(id)
	_page(Page.ROUTE)
	if not _remixable(): remix = false
	shade = _rect(screen,Rect2(),Color("#50104860" if remix else "#17173930"))
	_layout()
	_button(screen,"Back","←  BACK",Rect2(37,30,163,63),_back)
	_sound_controls(true)
	var heading := _panel(Rect2(265,29,750,145))
	_label(heading,"CHAPTER   %02d   /   %02d" % [chapter+1,Chapters.BOOK.size()],Rect2(0,10,750,31),19,GOLD)
	_label(heading,Chapters.BOOK[chapter].title.to_upper(),Rect2(0,36,750,61),36)
	var progress := "%d / 10   CLEARED       •       %d / 10   TICKETS       •       %d / 10   CHAI" % [Chapters.count(records,"best",chapter),Chapters.count(records,"tickets",chapter),Chapters.count(records,"chai",chapter)]
	if remix: progress = "ULTA MODE       •       %d / 10   CLEARED" % Chapters.count(records,"ulta",chapter)
	_label(heading,progress,Rect2(0,95,750,37),19,MINT)
	_button(screen,"PrevChapter","◀",Rect2(280,66,67,68),_cycle.bind(-1),TEAL,25)
	_button(screen,"NextChapter","▶",Rect2(933,66,67,68),_cycle.bind(1),TEAL,25)
	# Two rails span the skyline. Coloured ties trace only the cleared segments.
	_rect(screen,Rect2(-640,310,2560,29),INK)
	for i in range(-640,1920,20):
		_rect(screen,Rect2(i,319,10,11),Color("#536377"))
	for index in Chapters.CHAPTER_SIZE:
		var n: int = Chapters.BOOK[chapter].first + index
		var x := 105 + index * 119
		var done := records.has_section_key("best",str(n))
		if index < Chapters.CHAPTER_SIZE-1 and done:
			_rect(screen,Rect2(x,318,119,12),MINT)
		var stop := _button(screen,"Stop%d" % n,"%02d" % n,Rect2(x-41,283,82,82),_select.bind(n),SLATE,26)
		stops.append(stop)
		if records.has_section_key("tickets",str(n)):
			var punch := preload("res://scripts/ticket_punch.gd").new()
			punch.position = Vector2(x,391)
			punch.scale = Vector2.ONE * .55
			screen.add_child(punch)
		var medals := Chapters.medals(records,n)
		for i in 4:
			_rect(screen,Rect2(x-33+i*17,413,14,14),INK)
			_rect(screen,Rect2(x-30+i*17,416,8,8),[GOLD,Color("#e08a4f"),MINT,Color("#7cc6ff")][i] if medals[i] else Color("#46536e"))
	if _remixable():
		var flip := _button(screen,"Ulta","ULTA   ON" if remix else "ULTA   OFF",Rect2(1048,104,195,56),func():
			remix = not remix
			_route(stage),PINK if remix else SLATE,19)
		flip.tooltip_text = "Every trap already knows you."
	_select(id)

## A finished chapter can be replayed with every trap in its second form.
func _remixable() -> bool:
	return Chapters.count(records,"best",chapter) == Chapters.CHAPTER_SIZE

func _cycle(step: int) -> void:
	var next := posmod(chapter + step, Chapters.BOOK.size())
	var id := Chapters.next_stop(records,next)
	if level and next == Chapters.chapter(level.street_number): id = level.street_number
	_route(id)

func _select(id: int) -> void:
	stage = id
	if stub:
		stub.hide()
		stub.queue_free()
	stub = Control.new()
	stub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	screen.add_child(stub)
	for index in stops.size():
		var n: int = Chapters.BOOK[chapter].first + index
		var fill := MINT if records.has_section_key("best",str(n)) else SLATE
		_paint(stops[index], GOLD if n == stage else fill, true)
	var runner := Sprite2D.new()
	runner.texture = Cast.texture()
	runner.region_enabled = true
	runner.region_rect = Cast.frame(Rect2(75,76,94,144))
	runner.scale = Vector2.ONE * .63
	runner.position = Vector2(105 + (stage-Chapters.BOOK[chapter].first)*119,237)
	runner.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stub.add_child(runner)
	var bob := runner.create_tween().set_loops().set_trans(Tween.TRANS_SINE)
	bob.tween_property(runner,"position:y",runner.position.y-4,.6)
	bob.tween_property(runner,"position:y",runner.position.y,.6)
	var info: Array = Chapters.STORY_LINES[stage]
	_rect(stub,Rect2(57,442,1166,232),INK)
	_rect(stub,Rect2(64,449,1152,213),PAPER)
	_rect(stub,Rect2(64,449,15,213),Color("#ee6543"))
	for y in range(451,659,20):
		_rect(stub,Rect2(887,y,4,10),Color("#927d63"))
	_label(stub,"STAGE  %02d" % stage,Rect2(111,468,295,31),20,TEAL,true)
	_label(stub,info[0],Rect2(110,501,760,50),32,INK,true)
	var line := _label(stub,info[1],Rect2(111,553,760,86),23,INK,true)
	line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var best := "BEST    —"
	if records.has_section_key("best",str(stage)):
		var attempts := int(records.get_value("best",str(stage)))
		best = "BEST   %d %s" % [attempts,"TRY" if attempts == 1 else "TRIES"]
	if records.has_section_key("time",str(stage)):
		best += "    %s" % preload("res://scripts/clear_banner.gd").clock(float(records.get_value("time",str(stage))))
	if remix:
		best = "ULTA    —"
		if records.has_section_key("ulta",str(stage)): best = "ULTA    %d TRIES" % int(records.get_value("ulta",str(stage)))
	_label(stub,best,Rect2(900,455,300,36),20,INK)
	var medals := Chapters.medals(records,stage)
	for i in 4:
		var at := Vector2(912 + (i%2)*146, 492 + (i/2)*29)
		_rect(stub,Rect2(at,Vector2(18,18)),INK)
		_rect(stub,Rect2(at + Vector2(3,3),Vector2(12,12)),[Color("#ffb638"),Color("#c9693f"),Color("#2aa583"),Color("#3f8fd6")][i] if medals[i] else Color("#d8c8a0"))
		var title: String = Chapters.MEDALS[i]
		if i == 3: title += " %ds" % int(Chapters.PAR.get(stage,0))
		_label(stub,title,Rect2(at + Vector2(25,-4),Vector2(118,26)),15,INK if medals[i] else Color("#8b7a5c"),true)
	var text := "REPLAY" if records.has_section_key("best",str(stage)) else "PLAY"
	if remix: text = "ULTA"
	if level and level.street_number == stage and not level.player.finished and remix == Chapters.ulta and Daily.run.is_empty(): text = "RESUME"
	primary = _button(stub,"Board",text + "    ▶",Rect2(920,557,260,77),_start,GOLD,26)

func _pause() -> void:
	stage = level.street_number
	remix = Chapters.ulta
	chapter = Chapters.chapter(stage)
	_page(Page.PAUSE)
	_sound_controls(false)
	var panel := _panel(Rect2(200,122,880,507))
	_label(screen,"Drag the joystick to run     •     Swipe up to jump     •     Lift to stop",Rect2(160,646,960,51),21)
	var daily := not Daily.run.is_empty()
	_label(panel,"CHAPTER %02d    /    %s" % [chapter+1,Chapters.BOOK[chapter].title.to_upper()] if not daily else "TODAY    /    %s" % Daily.NAMES[Daily.run.stage],Rect2(0,28,880,42),20,GOLD)
	_label(panel,"%02d    %s" % [stage,Chapters.STORY_LINES[stage][0]] if not daily else "AAJ KA CHAKKAR",Rect2(0,73,880,65),38)
	_label(panel,Chapters.STORY_LINES[stage][1] if not daily else "Three cups. One course. Stand still for a refill.",Rect2(0,144,880,46),21)
	_rect(panel,Rect2(50,208,780,2),SLATE)
	var best := str(records.get_value("best",str(stage),"—"))
	var stats := "ATTEMPT   %d        /        BEST   %s        /        TICKET   %s" % [level.attempt,best,"PUNCHED" if level.punch.collected else "0 / 1"]
	if daily: stats = "%d   CUPS LEFT        /        %d / %d   CLEARED" % [level.cups,level.saved,Daily.CHUNKS]
	_label(panel,stats,Rect2(0,218,880,66),22,MINT)
	primary = _button(panel,"Resume","▶   RESUME",Rect2(52,302,377,77),_resume,GOLD,26)
	_button(panel,"Chapters","CHAPTERS",Rect2(451,302,377,77),_route.bind(stage),TEAL)
	_button(panel,"Home","TITLE SCREEN",Rect2(52,399,377,68),_quit_to_home)
	if not daily and level.show_test_menu and OS.is_debug_build():
		_button(panel,"Tests","TEST STAGES",Rect2(451,399,377,68),_tests.bind(chapter),SLATE,19)
	else:
		_button(panel,"Restart","RESTART STAGE" if not daily else "PRACTICE AGAIN",Rect2(451,399,377,68),_launch.bind(stage) if not daily else Daily.begin.bind(self,Daily.run.get("seed",0)))

func _cast(index := -1) -> void:
	if index < 0:
		index = 0
		for i in Cast.LIST.size():
			if Cast.LIST[i].id == Cast.chosen(): index = i
	pick = index
	_page(Page.CAST)
	shade.color = Color("#132038")
	_button(screen,"Back","←  BACK",Rect2(37,30,163,63),_back)
	var owned := Chapters.total(records,"tickets")
	_label(screen,"WHO IS RUNNING LATE TODAY?",Rect2(230,22,820,50),30,GOLD)
	_label(screen,"%d GOLD TICKETS BANKED" % owned,Rect2(230,66,820,32),19,MINT)
	for i in Cast.LIST.size():
		var who: Dictionary = Cast.LIST[i]
		var open := Cast.unlocked(who,records)
		var at := Vector2(65 + (i%5)*234, 118 + (i/5)*218)
		var card := _button(screen,"Who%d" % i,"",Rect2(at,Vector2(214,202)),_cast.bind(i),TEAL if i == index else (SLATE if open else Color("#4a5f8c")))
		_face(card,who.id,Vector2(107,88),.92,open)
		var tag: String = who.name if open else ("%d / %d TICKETS" % [owned,who.need] if who.need >= 0 else "ULTA CHAPTER")
		_label(card,tag,Rect2(0,161,214,32),18,PAPER if open else GOLD)
		if who.id == Cast.chosen(): _rect(card,Rect2(12,12,18,18),MINT)
	var chosen: Dictionary = Cast.LIST[index]
	var ready := Cast.unlocked(chosen,records)
	var foot := _panel(Rect2(65,566,1150,122))
	_label(foot,chosen.name if ready else "? ? ?",Rect2(32,14,720,46),32,GOLD,true)
	_label(foot,chosen.line,Rect2(32,60,780,40),22,PAPER,true)
	var title := "RUNNING" if chosen.id == Cast.chosen() else "PICK   ▶"
	if ready: primary = _button(foot,"Pick",title,Rect2(868,24,250,72),_wear,GOLD,26)
	else: _label(foot,"%d MORE TICKETS" % (chosen.need-owned) if chosen.need >= 0 else "LOCKED",Rect2(820,24,310,72),24,MINT)

func _wear() -> void:
	Cast.choose(Cast.LIST[pick].id)
	FX.play(self,"checkpoint",-8)
	_home()

func _face(host: Node, id: String, at: Vector2, size: float, open: bool) -> void:
	var body := Sprite2D.new()
	body.texture = Cast.texture(id)
	body.region_enabled = true
	body.region_rect = Cast.frame(Rect2(75,76,94,144),id)
	body.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body.scale = Vector2.ONE * size
	body.position = at - Vector2(0,12.0*size if body.region_rect.size.y > 144 else 0.0)
	if not open: body.modulate = Color("#0b1222")
	host.add_child(body)

func _tests(index: int) -> void:
	chapter = index
	_page(Page.TEST)
	_button(screen,"Back","←   BACK",Rect2(72,33,170,62),_pause)
	_label(screen,"TEST    /    " + Chapters.BOOK[index].short,Rect2(290,24,700,79),30)
	_button(screen,"Switch","CHAPTER   ▶",Rect2(994,33,214,62),_tests.bind((index+1)%Chapters.BOOK.size()),TEAL)
	for i in Chapters.CHAPTER_SIZE:
		var n: int = Chapters.BOOK[index].first + i
		var title := "%02d     %s" % [n,Chapters.STORY_LINES[n][0]]
		var rect := Rect2(72+(i/5)*579,134+(i%5)*108,555,91)
		var btn := _button(screen,"Test%d" % n,title,rect,_launch.bind(n),TEAL if stage == n else SLATE,20)
		stops.append(btn)

func _resume() -> void:
	leaving = true
	resumed.emit()
	queue_free()

func _quit_to_home() -> void:
	leaving = true
	Daily.run = {}
	get_tree().change_scene_to_file.call_deferred(Chapters.HOME)

func _back() -> void:
	match page:
		Page.ROUTE:
			if level: _pause()
			else: _home()
		Page.PAUSE: _resume()
		Page.TEST: _pause()
		Page.CAST: _home()
		Page.INTRO:
			if from_route or level: _route(stage)
			else: _home()
		Page.HOME:
			if OS.get_name() == "Android": get_tree().quit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and not level and not leaving:
		_back()

func _unhandled_input(event: InputEvent) -> void:
	if leaving: return
	if event.is_action_pressed("ui_cancel"):
		_back()
	elif event.is_action_pressed("jump") or event.is_action_pressed("ui_accept"):
		if not primary: return
		primary.pressed.emit()
	elif event.is_action_pressed("move_left") or event.is_action_pressed("move_right"):
		var direction := -1 if event.is_action_pressed("move_left") else 1
		if page == Page.ROUTE:
			var first: int = Chapters.BOOK[chapter].first
			_select(first + posmod(stage-first+direction,Chapters.CHAPTER_SIZE))
		elif page == Page.CAST: _cast(posmod(pick+direction,Cast.LIST.size()))
		elif page == Page.HOME: _route(stage)
		else: return
	else:
		return
	get_viewport().set_input_as_handled()
