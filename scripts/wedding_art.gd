extends Node2D
## Wedding decorations use local coordinates, with y=0 at the walking surface.
const INK := Color("#211631")
const PLUM := Color("#471e46")
const ROSE := Color("#b22b58")
const RED := Color("#e84152")
const PINK := Color("#fa7982")
const ORANGE := Color("#fa812e")
const GOLD := Color("#ffbf42")
const LEMON := Color("#fff2a9")
const CREAM := Color("#fff4d7")
const MINT := Color("#61ebc5")
const TEAL := Color("#127b81")
const DARK := Color("#163353")
const VIOLET := Color("#735099")
enum Part { HALL, CARPET, ARCH, SHOE, GUEST, TRAP, STALL, PLANT, PORTRAIT }
var part := Part.HALL
var span := 0
var variant := 0
var accent := ROSE

func _init(kind := Part.HALL, width := 0, style := 0) -> void:
	part = kind
	span = width
	variant = style
	accent = [ROSE,TEAL,VIOLET,Color("#ca473f")][posmod(style,4)]

func box(x: float, y: float, w: float, h: float, color: Color) -> void:
	draw_rect(Rect2(x,y,w,h),color)

func flower(x: float, y: float, c: Color, r := 4) -> void:
	box(x-r,y-2*r,2*r,4*r,c)
	box(x-2*r,y-r,4*r,2*r,c)
	box(x-r,y-r,2*r,2*r,LEMON)

func lamp(x: float, y: float) -> void:
	for size in [28,18,11]:
		draw_circle(Vector2(x,y),size,Color(1,.64,.27,.065))
	box(x-6,y-7,12,14,ORANGE)
	box(x-4,y-6,8,10,LEMON)
	box(x-3,y-4,5,6,CREAM)

func cord(x: int, y: int, length: int, sag: int, garland := false) -> void:
	for i in range(0,length,8):
		var t := float(i)/length
		var drop := y+roundi(4*t*(1-t)*sag)
		box(x+i,drop,9,5,INK)
		if garland:
			box(x+i,drop+3,8,9,ORANGE if i%24 else GOLD)
			box(x+i,drop+10,6,4,RED)
		if i%40 == 0:
			box(x+i,drop+2,3,13,INK)
			lamp(x+i+1,drop+18)

func _draw() -> void:
	match part:
		Part.HALL: _hall()
		Part.CARPET: _carpet()
		Part.ARCH: _arch()
		Part.SHOE: shoe(0,0)
		Part.GUEST: guest(0,0,variant)
		Part.STALL: _stall()
		Part.PLANT: _plant()
		Part.PORTRAIT: _portrait()

func _hall() -> void:
	# String lights, scalloped fabric and hanging lanterns.
	for x in range(0,span,480):
		cord(x,0,480,72)
		cord(x+130,-40,480,74)
		for i in range(0,480,8):
			var t := i/480.0
			var hem := roundi(4*t*(1-t)*37)-10
			box(x+i,-110,8,hem+110,PLUM)
			box(x+i,hem-21,8,20,accent if i%32 else ROSE)
			box(x+i,hem-4,8,5,GOLD)
		box(x-2,0,5,77,INK)
		box(x-14,72,28,9,GOLD)
		box(x-20,79,40,44,INK)
		box(x-16,82,32,37,RED)
		box(x-10,82,20,37,ORANGE)
		box(x-6,82,12,37,LEMON)
		box(x-14,122,28,5,GOLD)
		for i in [-8,0,8]:
			box(x+i,127,4,18-abs(i),PINK)
		lamp(x,100)

func _carpet() -> void:
	# Embroidered top edge is also the collision edge.
	box(0,0,span,47,INK)
	box(0,0,span,5,LEMON)
	box(0,5,span,5,GOLD)
	box(0,10,span,27,accent)
	box(0,37,span,4,ORANGE)
	for x in range(12,span-10,32):
		box(x-9,21,19,4,PLUM)
		box(x-2,14,5,18,PLUM)
		box(x-4,19,9,9,GOLD)
		box(x-2,21,5,5,CREAM)
		box(x+12,21,5,4,LEMON)
	if variant >= 10: return
	box(0,47,span,400,Color("#281c3f"))
	for x in range(0,span,32):
		box(x,47,min(28,span-x),400,Color("#502449"))
		box(x+4,47,min(8,span-x),400,Color("#682348"))
	for x in range(0,span,160):
		for i in range(0,min(160,span-x),8):
			var fold := roundi(sin(i*PI/160)*30)
			box(x+i,47,8,fold+3,PLUM)
			box(x+i,47+fold,8,3,ORANGE)
		box(x,49,6,53,GOLD)

func _arch() -> void:
	for side in [-1,1]:
		var x: int = side * 97
		box(x-20,-226,40,226,INK)
		box(x-14,-220,28,214,accent)
		box(x-9,-218,6,206,PINK)
		for y in [-202,-174,-43,-19]:
			box(x-22,y,44,14,INK)
			box(x-19,y+2,38,7,GOLD)
			box(x-15,y+2,30,3,LEMON)
		for y in range(-159,-49,16):
			flower(x+side*15,y,ORANGE if y%3 else RED,5)
		box(x-5,-267,10,36,GOLD)
		lamp(x,-268)
	for i in range(-136,137,8):
		var y := -220-roundi((1-absf(i/136.0))*55)
		box(i,y,8,-192-y,INK)
		box(i,y+6,8,-202-y,accent)
		box(i,y+4,8,5,GOLD)
	box(-134,-202,268,12,GOLD)
	box(-128,-197,256,5,ORANGE)
	for x in range(-124,130,16):
		flower(x,-189,RED if x%3 else GOLD,6)
	cord(-84,-184,168,27,true)
	flower(0,-269,GOLD,9)
	for x in [-66,66]:
		box(x-2,-174,4,49,GOLD)
		lamp(x,-126)

func shoe(x: int, y: int) -> void:
	# Upturned toe and embroidered gold heel.
	box(x-33,y-20,57,23,INK)
	box(x-32,y-31,23,19,INK)
	box(x+18,y-27,18,22,INK)
	box(x+28,y-34,12,16,INK)
	box(x-28,y-26,14,16,RED)
	box(x-28,y-15,57,11,RED)
	box(x+22,y-21,10,11,ORANGE)
	box(x+29,y-29,7,9,GOLD)
	box(x-29,y-4,54,4,GOLD)
	flower(x-14,y-13,GOLD,3)
	box(x+4,y-13,11,4,LEMON)

func guest(x: int, y: int, style: int) -> void:
	var coat: Color = [CREAM,TEAL,ROSE,VIOLET,GOLD,RED][posmod(style,6)]
	var scarf := style in [2,4,5]
	var skin: Color = [Color("#d38a5b"),Color("#ad6446"),Color("#efab74")][style%3]
	box(x-19,y-34,14,34,INK)
	box(x+6,y-34,14,34,INK)
	for side in [-1,1]:
		box(x+side*12-4,y-22,8,15,CREAM)
		box(x+side*14-8,y-6,16,6,INK)
		box(x+side*14-6,y-5,12,3,ORANGE)
	if scarf:
		for i in 5:
			box(x-17-i*3,y-54+i*9,34+i*6,13,INK)
			box(x-14-i*3,y-53+i*9,28+i*6,9,coat)
		box(x-26,y-14,52,5,GOLD)
	else:
		box(x-21,y-63,42,45,INK)
		box(x-17,y-60,34,38,coat)
		box(x-15,y-29,30,4,ORANGE)
		for i in 3: box(x+2,y-56+i*10,4,4,PLUM)
	for side in [-1,1]:
		box(x+side*21-6,y-60,12,30,INK)
		box(x+side*21-4,y-56,8,18,coat)
		box(x+side*21-4,y-38,8,8,skin)
	box(x-19,y-95,38,36,INK)
	box(x-14,y-89,29,26,skin)
	box(x+4,y-82,5,6,INK)
	box(x+15,y-78,5,5,skin)
	box(x-11,y-78,5,8,GOLD)
	if scarf:
		box(x-23,y-104,40,10,INK)
		box(x-26,y-99,12,51,INK)
		box(x-23,y-98,7,47,coat)
		box(x-19,y-101,33,6,GOLD)
		box(x+3,y-89,4,4,RED)
		box(x+6,y-69,8,3,ROSE)
		for i in 7: box(x-18+i*5,y-60+i*5,8,7,GOLD)
		flower(x-19,y-87,RED,4)
	else:
		box(x-3,y-72,20,5,INK)
		box(x-23,y-105,46,19,INK)
		box(x-19,y-106,38,15,RED if style%2 == 0 else ORANGE)
		box(x-10,y-112,22,9,GOLD)
		box(x-14,y-95,29,4,LEMON)
	if style == 0:
		flower(x+8,y-106,GOLD)
		for side in [-1,1]:
			for k in range(4):
				flower(x+(14-k*3)*side,y-56+6*k,RED,3)

func _stall() -> void:
	for x in [-97,85]:
		box(x,-146,12,146,INK)
		box(x+4,-146,3,146,GOLD)
	for i in 10:
		var x := -110+i*22
		box(x,-164,22,44,INK)
		box(x+1,-159,20,34,accent if i%2 else CREAM)
		box(x+5,-125,12,8,GOLD)
	box(-107,-63,214,63,PLUM)
	box(-107,-62,214,10,GOLD)
	for i in 4:
		var x := -80+i*54
		box(x-20,-87,40,24,INK)
		box(x-16,-82,32,16,Color("#aabac1"))
		box(x-17,-90,34,5,LEMON)
		box(x-4,-95,8,5,GOLD)
		flower(x,-30,ORANGE,6)

func _plant() -> void:
	for i in 5:
		var x := 16*(i-2)
		var y := -135+(i%2)*23
		draw_line(Vector2(0,-30),Vector2(x,y),TEAL,6)
		flower(x,y,RED if i%2 else GOLD,9)
	box(-24,-43,48,43,PLUM)
	box(-20,-39,40,36,ROSE)
	box(-26,-44,52,8,GOLD)

func _portrait() -> void:
	box(-184,-91,375,210,INK)
	box(-188,-96,376,210,CREAM)
	box(-178,-85,356,180,PLUM)
	cord(-178,-78,355,29,true)
	for i in 5:
		draw_set_transform(Vector2(-140+i*70,80),0,Vector2(-1 if i>2 else 1,1))
		guest(0,0,[1,2,0,4,3][i])
	draw_set_transform(Vector2.ZERO)
	for x in [-31,31]:
		shoe(x,83)
