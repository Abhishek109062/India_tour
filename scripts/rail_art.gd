extends Node2D
## Station kit. All platform origins sit exactly on the player's walking plane.
enum Part { HALL, DECK, COACH, FAN, BAG, VAN, MOTOR, EXPRESS }
const INK := Color("#10182f")
const STEEL := Color("#33586b")
const MINT := Color("#62e7c4")
const GOLD := Color("#ffbe45")
const IVORY := Color("#fff2c4")
const CORAL := Color("#ff615c")
var part: Part
var width: int
var accent: Color

func _init(kind: Part, span := 0, tint := MINT) -> void:
	part = kind
	width = span
	accent = tint

func box(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x, y, w, h), color)

func _draw() -> void:
	match part:
		Part.HALL: _hall()
		Part.DECK: _deck()
		Part.COACH, Part.EXPRESS: _coach()
		Part.VAN: _van()
		Part.FAN:
			draw_circle(Vector2.ZERO, 43, INK)
			draw_circle(Vector2.ZERO, 38, Color("#423142"))
			for i in range(4):
				draw_set_transform(Vector2.ZERO, i * PI/2)
				box(-5, -35, 14, 29, CORAL)
				box(-5, -35, 22, 12, GOLD)
				box(-5, -35, 22, 3, IVORY)
			draw_set_transform(Vector2.ZERO)
			draw_circle(Vector2.ZERO, 12, INK)
			draw_circle(Vector2.ZERO, 6, IVORY)
		Part.BAG:
			box(-15,-41,30,17, INK)
			box(-10,-37,20,9, GOLD)
			box(-38,-28,76,56, INK)
			box(-34,-24,68,48, Color("#bd3846"))
			box(-34,-24,68,36, CORAL)
			box(-34,-24,68,5, Color("#ffaa72"))
			for x in [-26,16]:
				box(x,-26,10,52, INK)
				box(x-1,-7,12,12, GOLD)
				box(x+2,-4,6,6, INK)
			box(-4,-15,8,17, IVORY)
			box(-4,6,8,7, IVORY)
		Part.MOTOR:
			box(-46,-35,92,35, INK)
			box(-42,-31,84,25, STEEL)
			for x in range(-36,38,12):
				box(x,-26,6,16, INK)
			box(-45,-6,90,6, GOLD)

func _deck() -> void:
	box(0,0,width,46, INK)
	box(4,4,width-8,34, STEEL)
	box(4,16,width-8,20, Color("#1d3349"))
	box(0,0,width,7, accent)
	box(2,0,width-4,3, accent.lightened(.45))
	for x in range(8,width-14,26):
		box(x,9,14,4, IVORY)
	for x in range(8,width-33,40):
		draw_line(Vector2(x,34), Vector2(x+16,18),STEEL,4)
		draw_line(Vector2(x+16,18), Vector2(x+32,34),STEEL,4)
		box(x+14,21,4,4, Color("#92a9a7"))
	box(3,38,width-6,4, Color("#577580"))
	for x in [4,width-14]:
		box(x,16,10,21, INK)
		box(x+3,21,4,5, accent)

func _hall() -> void:
	for x in range(0,width,430):
		box(x,96,22,555, Color("#192640"))
		box(x+4,99,5,540, Color("#315065"))
		for y in range(208,630,110):
			box(x-4,y,30,8, Color("#182338"))
		for side in [-1,1]:
			draw_line(Vector2(x+10,220), Vector2(x+10+side*100,106), Color("#1c2b43"),12)
		box(x+208,116,5,44, INK)
		box(x+188,151,44,12, INK)
		box(x+180,163,60,8, INK)
		box(x+185,171,50,5, IVORY)
		for i in range(8):
			box(x+180-i*4,176+i*7,60+i*8,7,Color(1,.8,.48,.09-i*.01))
	box(0,0,width,104, INK)
	box(0,103,width,19, Color("#2c4754"))
	box(0,120,width,5, Color("#538180"))
	for x in range(0,width,60):
		box(x,91,46,10, STEEL)
		box(x,125,30,5, INK)
	# Ballast, sleepers and track bed, below the walking decks.
	box(0,644,width,100, Color("#0d152a"))
	for x in range(0,width,42):
		box(x,654,18,64, Color("#473242"))
		box(x+3,654,4,64, Color("#674653"))
	for y in [659,696]:
		box(0,y,width,10, STEEL)
		box(0,y,width,3, Color("#899c9e"))

func _van() -> void:
	# A continuous train in the middle distance, behind the playable platforms.
	for x in range(0,width,448):
		box(x,0,442,144, INK)
		box(x+6,-7,430,12, Color("#6a8b98"))
		box(x+5,6,432,118, accent)
		box(x+5,82,432,10, Color("#f5cb7c"))
		box(x+5,100,432,24, Color("#234158"))
		for i in range(6):
			var u := x + 18 + i*58
			box(u,24,47,46, INK)
			box(u+4,28,39,38, Color("#fda860") if i%3 else Color("#677897"))
			box(u+4,28,39,19, Color("#ffe8a4") if i%3 else STEEL)
			box(u+20,26,5,40, STEEL)
			box(u,49,47,4, INK)
		box(x+374,12,48,110, INK)
		box(x+378,16,40,101, STEEL)
		box(x+384,24,28,42, Color("#97beb5"))
		for i in [40,90,340,390]:
			draw_circle(Vector2(x+i,140),18,INK)
			draw_circle(Vector2(x+i,140),9,STEEL)

func _coach() -> void:
	# A second coach is visible while the last train pulls away.
	if part == Part.EXPRESS:
		box(386,-75,28,54,INK)
		box(409,-183,508,182,INK)
		box(415,-190,492,9,Color("#b8cebf"))
		box(416,-175,494,156,Color("#198989"))
		box(416,-53,494,13,GOLD)
		for i in range(6):
			var pane := 435 + i*78
			box(pane,-145,64,73,INK)
			box(pane+5,-140,54,61,IVORY)
			box(pane+5,-110,54,31,GOLD)
			box(pane+29,-140,6,61,INK)
			box(pane,-110,64,6,INK)
		for x in [14,282,446,788]:
			box(x,-6,98,34,INK)
			for offset in [19,79]:
				draw_circle(Vector2(x+offset,22),20,INK)
				draw_circle(Vector2(x+offset,22),13,STEEL)
		box(-114,-107,12,28,INK)
		box(-112,-103,9,20,CORAL)
		draw_circle(Vector2(-108,-93),22,Color(1,.27,.1,.18))
	box(-107,-183,500,183, INK)
	box(-96,-192,490,12, Color("#b8cebf"))
	box(-87,-199,481,7, STEEL)
	box(-100,-175,492,156, Color("#198989"))
	box(-100,-53,492,13, GOLD)
	box(-100,-34,492,13, Color("#165267"))
	for i in range(4):
		var x := 79 + i*75
		box(x,-145,64,73, INK)
		box(x+5,-140,54,61, IVORY)
		box(x+5,-110,54,31, GOLD)
		box(x+30,-140,6,61, INK)
		box(x,-110,64,6, INK)
	box(-63,-165,126,165, INK)
	box(-48,-126,96,122, Color("#955340"))
	box(-42,-120,84,112, GOLD)
	box(-37,-114,74,102, IVORY)
	for x in [-57,51]:
		box(x,-123,6,114, Color("#a4c6c3"))
	for y in [-16,-7]:
		box(-52,y,104,6, STEEL)
	box(-59,-161,118,30, GOLD)
	for y in [-140,-120,-100,-80]:
		box(-92,y,19,6, INK)
	box(-94,-43,18,19, INK)
	box(-90,-39,10,11, CORAL)
