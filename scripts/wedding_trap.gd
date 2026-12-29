extends "res://scripts/wedding_art.gd"
## Reactive scenery. The room owns the physics clock, including all animation.
var style: String
var state := 0:
	set(value):
		if state != value: queue_redraw()
		state = value
var amount := 0.0:
	set(value):
		if amount != value: queue_redraw()
		amount = value
var changed := false
var pivot := Vector2.ZERO
var flash := 0.0:
	set(value):
		if flash != value: queue_redraw()
		flash = value

func _init(which: String, width := 0, theme := 0) -> void:
	super(Part.TRAP,width,theme)
	style = which

func reset(alternate: bool) -> void:
	state = 0
	amount = 0
	flash = 0
	changed = alternate
	show()
	queue_redraw()

func _draw() -> void:
	match style:
		"cone":
			for i in 5:
				var width := 23-i*4
				box(-width,-10-i*10,width*2,10,INK)
				box(3-width,-9-i*10,width*2-6,10,ORANGE if i%2 else CREAM)
			_wheel(-16,-6,7)
			_wheel(16,-6,7)
		"mat":
			var half := 98 if changed else 75
			box(-half,-7,half*2,10,RED if state else GOLD)
		"drape":
			var hem := -29-amount*205
			for i in range(-60,60,12):
				box(i,-600,12,600+hem,ROSE if i%24 else RED)
				box(i,hem-12,12,9,GOLD)
				flower(i+6,hem-3,ORANGE,4)
		"prize_guest":
			draw_set_transform(Vector2(0,-absf(sin(amount*10))*5),0,Vector2(.87,.87))
			guest(0,0,3)
			draw_set_transform(Vector2.ZERO)
			box(-32,-98,13,54,INK)
			box(-29,-95,7,47,VIOLET)
			box(-33,-104,15,14,INK)
			box(-30,-101,9,8,GOLD)
			for side in [-1,1]:
				var x: int = -26+side*46
				var y := -132+roundi(11*sin(5*amount+side))
				box(x-7,y-2,15,4,LEMON)
				box(x-2,y-8,4,17,CREAM)
		"hand_camera":
			box(-21,-15,42,29,INK)
			box(-17,-11,34,20,TEAL)
			box(-13,-21,15,7,INK)
			box(-11,-19,11,4,LEMON)
			draw_circle(Vector2.ZERO,11,INK)
			draw_circle(Vector2.ZERO,7,MINT)
			box(-4,-5,5,4,CREAM)
		"hooks":
			# The seat ropes meet the two sliding couplings 204 px apart.
			box(-185,-23,306,15,INK)
			box(-181,-19,298,5,GOLD)
			for end in [-102,102]:
				for hook in [end-64,end]:
					box(hook-6,-16,12,20,INK)
					draw_circle(Vector2(hook,0),10,INK)
					draw_circle(Vector2(hook,0),6,GOLD)
				draw_circle(Vector2(end-64*amount,0),8,MINT)
		"runner_guest":
			draw_set_transform(Vector2(0,-absf(sin(amount*11))*6),0,Vector2(.7,.7))
			guest(0,0,variant%5+1)
			draw_set_transform(Vector2.ZERO)
			box(-28,-57,55,6,RED)
			flower(15,-55,GOLD)
		"rolling":
			draw_set_transform(Vector2(0,-26),-amount*8,Vector2.ONE)
			for i in range(8):
				var v := Vector2.RIGHT.rotated(i*PI/4)*18
				draw_circle(v,10,INK)
				draw_circle(v,7,GOLD if i%2 else ROSE)
			draw_circle(Vector2.ZERO,18,INK)
			draw_circle(Vector2.ZERO,14,ORANGE if variant<6 else TEAL)
			flower(0,0,LEMON)
		"pendulum":
			var bottom := roundi(-29-amount*205)
			for i in [-46,46]:
				box(i-5,-590,10,590+bottom-59,INK)
				box(i-2,-590,4,590+bottom-59,GOLD)
			box(-59,bottom-66,118,18,INK)
			box(-54,bottom-61,108,8,GOLD)
			if variant==7:
				for i in range(-54,54,18):
					box(i,bottom-49,18,49,RED if i%36 else CREAM)
			else:
				for i in range(-44,45,22):
					box(i-2,bottom-49,4,31,GOLD)
					if variant==6 or variant==9: lamp(i,bottom-18)
					else: flower(i,bottom-15,ROSE if i%44 else ORANGE,10)
		"backdrop": _background()
		"guests":
			for i in 10:
				var x := -296+i*66
				if abs(x-118)<149: continue
				draw_set_transform(Vector2(x,0),0,Vector2(.79,.79))
				guest(0,0,1+i%5)
			draw_set_transform(Vector2.ZERO)
		"ribbon":
			for sign_x in [-1,1]:
				var x: int = 113*sign_x
				draw_set_transform(Vector2(x,0),0,Vector2(-sign_x,1))
				guest(0,0,2 if sign_x==1 else 1)
				draw_set_transform(Vector2.ZERO)
				var top := roundi(-61-amount*186)
				draw_line(Vector2(x,-46),Vector2(x,top),INK,10)
				draw_line(Vector2(x,-46),Vector2(x,top),GOLD,5)
				lamp(x,top)
			var y := roundi(-61-amount*186)
			for x in range(-108,109,6):
				var sag := roundi(17*(1-pow(x/108.0,2)))
				box(x,y+sag-7,7,19,INK)
				box(x,y+sag-4,7,13,RED if x%18 else GOLD)
				if x%24==0: flower(x,y+sag+10,ORANGE)
		"runner":
			box(0,0,span,19,INK)
			box(0,0,span,5,LEMON)
			box(0,5,span,9,RED)
			for x in range(5,span-6,14): box(x,6,6,6,GOLD)
		"roll":
			for i in 8:
				draw_circle(Vector2(0,13),28-i*3,[INK,RED,GOLD,ROSE][i%4])
			box(17*cos(amount)-3,10+17*sin(amount),7,7,CREAM)
		"wheels":
			if state:
				box(-106,-27,212,25,INK)
				for x in range(-99,98,22): box(x,-23,13,15,RED if x%44==-11 else GOLD)
			for x in [-95,95]: _wheel(x,-7,18)
		"scissors":
			for k in [-1,1]:
				draw_line(Vector2(34*k,-91),Vector2(-22*k,-12),INK,14)
				draw_line(Vector2(34*k,-91),Vector2(-22*k,-12),CREAM,7)
				draw_circle(Vector2(-20*k,-19),16,INK)
				draw_circle(Vector2(-20*k,-19),12,GOLD)
				draw_circle(Vector2(-20*k,-19),7,PLUM)
			box(-4,-50,9,9,ORANGE)
		"studio":
			for x in [-115,115]:
				box(x-5,-180,10,180,INK)
				box(x-25,-5,50,5,INK)
				box(x-9,-81,18,24,GOLD)
				draw_colored_polygon(PackedVector2Array([Vector2(x,-187),Vector2(x*.45,-98),Vector2(-x*.8,-163)]),Color(1,.75,.52,.12))
				draw_line(Vector2(x,-188),Vector2(x*.45,-100),CREAM,23)
				draw_line(Vector2(x,-188),Vector2(x*.45,-100),PINK,9)
				lamp(roundi(x*.72),-142)
		"print":
			box(0,0,span,120,INK)
			box(4,3,span-8,113,CREAM)
			box(10,11,span-20,78,TEAL if variant%2 else ROSE)
			for x in range(49,span-35,86):
				draw_set_transform(Vector2(x,85),0,Vector2(.62,.62))
				guest(0,0,(x/2+variant)%6)
			draw_set_transform(Vector2.ZERO)
			box(18,98,span-36,4,Color("#c89e8a"))
		"camera": _camera()
		"drum":
			box(-54,1,108,71,INK)
			box(-50,4,100,63,ROSE)
			for x in range(-48,48,24):
				draw_polyline(PackedVector2Array([Vector2(x,5),Vector2(x+12,60),Vector2(x+24,5)]),LEMON,4)
			box(-57,-9+flash*30,114,15,INK)
			box(-53,-6+flash*30,106,7,CREAM)
			box(-54,59,108,7,ORANGE)
			if flash>0:
				for x in range(-48,49,24): flower(x,-68+flash*260,GOLD)
		"carriage": _carriage()
		"pot": _cooker()
		"plates":
			for offset in ([0,137] if changed else [0]):
				var x: float = -285*maxf(amount,0)+offset
				if x>=-750:
					for i in 6:
						var u := x+roundi(3*sin(amount*19+i))
						box(u-29,-i*9-13,58,13,INK)
						box(u-24,-i*9-10,47,7,CREAM)
						box(u-24,-i*9-7,33,4,Color("#7a99bb"))
						box(u-28,-i*9-11,55,2,GOLD)
		"belt":
			box(0,0,span,120,INK)
			box(0,0,span,4,LEMON)
			for x in range(0,span-40,40):
				var u := x+posmod(roundi(amount),40)
				box(u,6,34,23,DARK)
				draw_polyline(PackedVector2Array([Vector2(u+22,10),Vector2(u+10,17),Vector2(u+22,24)]),GOLD,4)
			for x in range(36,span,76): _wheel(x,68,25)
		"buffet":
			box(0,0,span,28,INK)
			box(2,0,span-4,6,LEMON)
			box(8,7,span-16,15,ROSE)
			for x in [12,span-23]: box(x,28,10,58,Color("#a56f62"))
			for x in range(32,span-30,48):
				for i in 3:
					for j in 3-i:
						draw_circle(Vector2(x+i*7+j*14-13,-7-i*12),8,INK)
						draw_circle(Vector2(x+i*7+j*14-13,-7-i*12),6,ORANGE)
						box(x+i*7+j*14-16,-11-i*12,5,5,LEMON)
		"gift": _gift(0,0,span,68,variant)
		"jack":
			if amount>.01:
				draw_set_transform(Vector2(0,-amount*58),0,Vector2(.61,.61))
				guest(0,92,5)
				draw_set_transform(Vector2.ZERO)
			_gift(-37,-18,74,36,4)
		"lights","disco": _dance_floor()
		"dance": _dj()
		"cannon": _fountain()
		"swing":
			for x in [18,span-18]:
				var to := pivot+Vector2(x-span*.5,0)
				draw_line(Vector2(x,1),to,INK,10)
				draw_line(Vector2(x,1),to,GOLD,4)
				for i in 12:
					var pt := Vector2(x,1).lerp(to,i/12.0)
					flower(pt.x,pt.y,ORANGE if i%2 else PINK)
			box(0,0,span,29,INK)
			box(0,0,span,5,LEMON)
			box(6,6,span-12,16,TEAL)
			cord(0,26,span,29,true)
		"flowers":
			box(-4,-367,8,166,PLUM)
			box(-2,-367,3,166,GOLD)
			var w := 99 if changed else 54
			box(-w-10,-208,2*w+20,13,INK)
			box(-w-5,-205,2*w+10,4,GOLD)
			for i in range(-w,w+1,18):
				var count := 5 if (i+w)%36 == 0 else 4
				box(i,-196,2,16*count,GOLD)
				for j in count: flower(i,-191+j*16,ORANGE if j%2 else ROSE,4)
				flower(i,-191+count*16,GOLD,4)
		"luggage":
			for i in 4:
				var x := i*130
				box(x,0,130,89,INK)
				box(x+4,5,122,78,TEAL if i%2 else ROSE)
				box(x,0,130,5,LEMON)
				for dx in [19,99]: box(x+dx,6,11,76,ORANGE)
				box(x+50,20,29,14,INK)
				box(x+54,22,21,6,GOLD)
				box(x+77,40,23,21,CREAM)
				box(x+81,46,16,6,RED)
		"pots":
			for x in ([-57,0,57] if changed else [-19,19]):
				box(x-24,-41,48,33,INK)
				box(x-18,-47,36,47,INK)
				box(x-20,-36,40,24,ORANGE)
				box(x-20,-29,40,5,CREAM)
				box(x-12,-13,24,8,ROSE)
				box(x-16,-48,32,8,GOLD)
		"barrier":
			for x in [-16,16]:
				box(x-7,-335,14,335,INK)
				box(x-3,-333,6,333,GOLD)
			for y in range(-324,0,32):
				box(-36,y,72,23,INK)
				box(-32,y+4,64,15,RED)
				for x in [-24,5]: box(x,y+4,13,15,CREAM)
			lamp(0,-345)
		"car": _car()
		"screen":
			box(-76,-208,152,211,INK)
			box(-71,-203,142,198,DARK)
			for side in [-1,1]:
				for i in 8:
					var x: int = side*(49+i*3)
					box(x-3,-201,6,196,ROSE if i%2 else RED)
					box(x-3,-92,6,12,GOLD)
			cord(-74,-204,148,29,true)
		"beam":
			box(-4,-601,8,65,INK)
			draw_colored_polygon(PackedVector2Array([Vector2(-10,-501),Vector2(10,-501),Vector2(64,0),Vector2(-64,0)]),Color(1,.87,.33,.33))
			for i in [-1,1]: draw_line(Vector2(i*10,-500),Vector2(i*60,0),Color(1,.91,.42,.66),3)
			box(-34,-541,68,43,INK)
			box(-27,-523,54,24,MINT if state else GOLD)
			box(-59,-5,118,7,MINT if state else LEMON)
		"rack":
			for x in [-180,180]:
				_gift(x-66,-27,132,31,3)
				lamp(x,-196)
		"fake":
			draw_set_transform(Vector2.ZERO,0,Vector2(-1,1))
			shoe(0,0)
			draw_set_transform(Vector2.ZERO)
			box(-26,-18,52,12,Color("#977d91"))
			box(6,-25,17,15,Color("#977d91"))
		"standee":
			if state:
				box(-24,-80,8,80,INK)
				box(18,-80,8,80,INK)
				box(-57,-137,114,78,Color("#844443"))
				box(-51,-131,102,68,Color("#e1a05a"))
				box(-34,-99,65,9,INK)
				draw_polyline(PackedVector2Array([Vector2(-11,-118),Vector2(-35,-95),Vector2(-11,-74)]),INK,9)
			else:
				guest(0,0,0)
				box(-35,-4,70,6,ORANGE)
				for x in [-105,105]:
					box(x-7,-231,14,231,ROSE)
					box(x-6,-228,4,223,GOLD)
				cord(-107,-228,214,49,true)

func _background() -> void:
	# Distinct silhouettes for indoor rooms, open roofs and the service yard.
	if variant in [21,30]:
		# Courtyard jali stonework and paired lanterns below the skyline.
		for x in range(0,span+64,64):
			box(x,516,64,101,Color("#73354a"))
			box(x,519,64,6,Color("#ee9161"))
			box(x+6,531,52,52,Color("#502544"))
			for row in 3:
				for col in 3:
					var u := x+15+col*17
					var v := 539+row*17
					box(u-6,v-2,12,5,Color("#b95a50"))
					box(u-2,v-6,5,13,Color("#b95a50"))
			if x%256==0:
				box(x,467,12,51,PLUM)
				box(x-8,459,28,12,PLUM)
				lamp(x+6,449)
		if variant==30:
			for x in [448,912,1830]:
				draw_set_transform(Vector2(x,598),0,Vector2(.9,.88))
				_plant()
				draw_set_transform(Vector2.ZERO)
	if variant in [22,25,26,29]:
		box(0,0,span,720,Color("#291936") if variant!=25 else Color("#72354b"))
		for x in range(0,span+300,300):
			box(x+8,18,280,676,Color("#492548") if variant!=29 else Color("#201933"))
			for i in range(0,120,8):
				var inset := roundi(120*pow(i/120.0,2))
				box(x+26+inset,185-i,244-2*inset,9,Color("#282043"))
			box(x+26,185,244,361,Color("#282043"))
			for i in [36,260]:
				box(x+i,202,4,325,Color("#623256"))
				flower(x+i,178,Color("#a14d64"))
			if variant==26:
				for k in range(7):
					box(x+56+k*28,535-(k%4)*53,20,56+(k%4)*53,Color("#432b56"))
			if variant==25:
				for k in 3:
					_gift(x+41+k*70,554-(k%2)*36,67,55,k,Color("#763750"))
				for h in [295,427]:
					var w := 52 if h==295 else 77
					for j in range(0,360,30):
						var d := Vector2.from_angle(deg_to_rad(j))
						var centre := Vector2(x+150,h)
						draw_line(centre+d*w*.27,centre+d*w*.77,Color("#533055"),5)
						var end := centre+d*w*.81
						draw_circle(end,4,Color("#74405c"))
					draw_arc(Vector2(x+150,h),w*.55,0,TAU,36,Color("#623657"),3)
			if variant==29:
				box(x+24,355,252,6,Color("#644260"))
				for i in range(7):
					var col := x+45+i*34
					var fabric: Color = [Color("#392d51"),Color("#582d55"),Color("#274053")][i%3]
					box(col,355,3,22,Color("#8c5957"))
					box(col-15,375,32,32,fabric)
					box(col-12,403,26,115,fabric)
					box(col-11,501,24,4,Color("#935c57"))
					box(col,380,4,91,Color("#312549"))
			if variant==22:
				for i in range(3):
					box(x+58+i*66,233,57,78,Color("#ad7c86"))
					box(x+63+i*66,240,47,54,Color("#54314b"))
					lamp(x+84+i*66,264)
	if variant==27:
		for i in [-1,1]:
			box(1350+i*120-16,0,32,51,INK)
			box(1350+i*120-10,0,20,47,ORANGE)
			lamp(1350+i*120,38)
	if variant in [22,27,28,29]:
		for x in range(-80,span,460): cord(x,2,460,55,variant==27)
	if variant==23:
		cord(0,-13,span,54)
		for x in range(50,span,290):
			box(x,0,4,67,PLUM)
			box(x-23,61,50,55,ROSE)
			box(x-18,66,40,44,ORANGE)
			box(x-9,68,22,41,GOLD)
			lamp(x,101)
			for i in [-12,0,12]: box(x+i,117,3,26,ROSE)
	if variant==24:
		for x in range(33,span,310):
			for k in 3:
				box(x+60*k,35,4,166+32*(k%2),INK)
				box(x+60*k-15,196+32*(k%2),35,15,PLUM)
				lamp(x+60*k,213+32*(k%2))
	if variant==28:
		for x in range(0,span,350):
			box(x,287,14,297,PLUM)
			box(x,287,126,11,PLUM)
			lamp(x+119,301)
			for i in range(7):
				box(x+i*50,527,45,57,Color("#482944"))
				box(x+i*50,528,45,9,Color("#a87658"))

func _wheel(x: int,y: int,r: int) -> void:
	draw_circle(Vector2(x,y),r,INK)
	draw_circle(Vector2(x,y),r-5,GOLD)
	draw_circle(Vector2(x,y),r-8,PLUM)
	for i in 6:
		var end := Vector2(x,y)+Vector2.from_angle(i*PI/3+amount)*(r-8)
		draw_line(Vector2(x,y),end,ORANGE,4)
	draw_circle(Vector2(x,y),6,CREAM)

func _gift(x: int,y: int,w: int,h: int,k: int,shade := Color.WHITE) -> void:
	var hue: Color = [TEAL,RED,VIOLET,ROSE][k%4]
	box(x,y,w,h,INK)
	box(x+4,y+4,w-8,h-8,hue*shade)
	box(x+4,y+10,w-8,8,PLUM)
	box(x+w/2-13,y,26,h,GOLD*shade)
	box(x+w/2-3,y,7,h,LEMON*shade)
	box(x,y,w,5,LEMON*shade)
	for side in [-1,1]:
		box(x+w/2+side*15-13,y-13,27,15,INK)
		box(x+w/2+side*15-9,y-10,18,10,ORANGE*shade)

func _carriage() -> void:
	box(0,0,span,14,INK)
	box(0,0,span,5,LEMON)
	box(12,14,span-24,69,ROSE)
	for x in [37,span-37]: _wheel(x,82,37)
	for x in [13,span-13]:
		box(x-6,-161,12,178,INK)
		box(x-2,-161,4,174,GOLD)
		lamp(x,-173)
	cord(11,-153,span-22,27,true)
	for x in range(20,span-8,18): flower(x,24,ORANGE)
	for x in [95,145,195]: flower(x,54,GOLD,9)
	box(65,75,span-130,6,ORANGE)

func _car() -> void:
	box(-119,-51,237,35,INK)
	box(-111,-58,220,37,CREAM)
	box(-88,-82,144,37,INK)
	box(-80,-75,128,25,TEAL)
	box(-26,-76,8,29,INK)
	box(-111,-48,220,12,RED)
	box(96,-45,24,13,LEMON)
	if state:
		box(-126,-48,20,18,RED)
		box(-122,-45,11,10,CREAM)
		for i in 3: box(-150-i*24,-7,18,5,GOLD)
	for x in [-71,68]: _wheel(x,-20,22)
	for x in range(-91,72,19): flower(x,-84+abs(x)/12,ROSE,6)
	cord(-105,-54,195,13,true)
	for i in 3: box(-130-i*34,-17-i*11,27,5,CREAM)

func _cooker() -> void:
	box(-48,-42,96,45,INK)
	box(-41,-36,82,33,Color("#88a3b0"))
	box(-28,-32,8,24,CREAM)
	for s in [-1,1]: box(s*58-16,-39,32,11,INK)
	box(-51,-52-4*state,102,13,INK)
	box(-46,-50-4*state,92,6,CREAM)
	box(-10,-61-4*state,20,12,INK)
	if state:
		for i in 9:
			var y := fmod(i*28+amount*310,198)
			draw_circle(Vector2(round(sin(i*2+amount*18)*21),-63-y),17+y*.08,Color(.95,.91,1,.73))

func _dance_floor() -> void:
	var hue: Color = [MINT,GOLD,RED][state]
	box(0,0,span,164,INK)
	for x in range(0,span-8,44):
		for j in 3:
			var light := hue if (x/44+j+floori(amount*4))%3==0 else hue.darkened(.58)
			box(x,5+j*44,39,39,light)
	box(0,0,span,6,hue)

func _dj() -> void:
	var hue: Color = [MINT,GOLD,RED][state]
	for s in [-1,1]:
		box(s*291-37,-166,74,166,INK)
		for y in [-48,-123]:
			draw_circle(Vector2(s*291,y),31,PLUM)
			draw_circle(Vector2(s*291,y),19+3*sin(amount*19),hue)
			draw_circle(Vector2(s*291,y),10,INK)
	box(-135,-300,270,106,INK)
	box(-130,-295,260,96,DARK)
	box(-114,-226,roundi(228*clampf(1-amount/1.9,0,1)),10,hue)
	if state==0:
		draw_colored_polygon(PackedVector2Array([Vector2(-15,-285),Vector2(24,-262),Vector2(-15,-239)]),MINT)
	elif state==1:
		for x in [-18,5]: box(x,-285,12,43,GOLD)
	else: box(-22,-284,44,44,RED)
	for i in 5:
		draw_set_transform(Vector2(-127+63*i,-8-absf(sin(amount*7+i))*16 if state==0 else 0),0,Vector2.ONE)
		guest(0,0,i+1)
	draw_set_transform(Vector2.ZERO)

func _fountain() -> void:
	box(-35,-12,70,18,INK)
	box(-31,-8,62,11,GOLD)
	if amount<0 or amount>2.4: return
	if state:
		for i in 46:
			var y := fmod(i*41+amount*405,222)
			var x := sin(i*7.1)*(12+y*.22)
			box(roundi(x),-y-8,7,12,[PINK,GOLD,MINT,LEMON][i%4])
	else:
		for i in 5: box(10*i-21,-12-12*absf(sin(amount*15+i)),6,7,ORANGE)
func _camera() -> void:
	box(-122,-5,244,10,INK)
	for i in range(-120,120,20): box(i,-4,17,6,MINT if flash <= 0 else CREAM)
	for side in [-1,1]:
		draw_line(Vector2(87,-108),Vector2(87+side*28,0),INK,7)
		box(side*118-3,-152,6,32,LEMON)
		box(side*108-12,-152,24,5,LEMON)
	box(52,-132,70,42,INK)
	box(58,-125,56,24,DARK)
	box(77,-146,28,13,INK)
	box(81,-143,20,8,LEMON)
	draw_circle(Vector2(77,-112),17,INK)
	draw_circle(Vector2(77,-112),11,TEAL)
	box(72,-119,6,6,CREAM)
	var duration := .53 if changed else .71
	var progress := amount / duration
	if changed and amount >= .53: progress = (amount-.53)/.46
	for i in 3:
		box(53+i*24,-175,19,17,INK)
		box(56+i*24,-172,13,11,GOLD if progress > i/3.0 and amount < (1.0 if changed else .72) else PLUM)
	if flash > 0:
		box(-121,-159,242,154,Color(1,.98,.78,flash*2.4))
		flower(87,-141,CREAM,10)
