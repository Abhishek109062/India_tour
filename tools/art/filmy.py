"""Film-set props, flats and the sound stage for Chapter 8. Run: python tools/art/filmy.py"""
from pixel import *
D = "environments/filmy/"

def wall(name, c, seed):
	"""The back of a set: a studio floor on raw timber framing and canvas."""
	w = Art(96, 110); w.box(0, 0, 96, 110, dim(c, .1))
	w.box(0, 0, 96, 7, "#5c6378").box(0, 0, 96, 1, "#aeb8cc").box(0, 7, 96, 1, INK)
	for x in range(6, 96, 32): w.box(x, 3, 14, 2, "#ffca42" if (x // 32 + seed) % 2 else "#e8e4da")
	for y in range(12, 110, 4):
		for x in range((y // 4 % 2) * 4, 96, 8): w.box(x, y, 3, 1, lit(c, .1))
	for x in (0, 48): w.shaded(x, 8, 7, 102, "#b98552").box(x + 3, 8, 1, 102, "#9a6a3e")
	for y in (30, 74): w.shaded(0, y, 96, 7, "#c9965f")
	w.line([(7, 73), (47, 38)], "#a87446", 4).line([(55, 38), (95, 73)], "#a87446", 4)
	for x, y in ((3, 33), (51, 33), (3, 77), (51, 77)): w.box(x, y, 1, 1, INK)
	if seed == 1: w.box(60, 88, 26, 14, "#e8e4da").box(63, 91, 20, 1, INK).box(63, 94, 14, 1, INK).box(63, 97, 17, 1, INK)
	if seed == 2: w.box(16, 12, 24, 16, "#23264a").box(18, 14, 20, 12, "#e0463f").box(21, 17, 14, 2, "#fff4d8").box(21, 21, 9, 2, "#fff4d8")
	w.save(D + name)

def props():
	# A studio light seen from the side: its flat top is the platform.
	l = Art(40, 24); l.shaded(0, 0, 40, 4, "#8794b0").shaded(5, 5, 30, 11, "#3a4056").box(8, 7, 24, 2, "#565f7c")
	l.poly([(4, 16), (36, 16), (39, 22), (1, 22)], "#2b3044").box(5, 19, 30, 4, "#fff3a8").box(9, 20, 22, 2, "#ffffff").outline().save(D + "lamp.png")
	s = Art(26, 26); s.box(11, 0, 4, 5, "#8794b0").shaded(4, 4, 18, 13, "#e0463f").poly([(4, 17), (22, 17), (25, 23), (1, 23)], "#a22f35").box(4, 21, 18, 3, "#fff3a8").outline().save(D + "spot.png")
	j = Art(38, 26)
	j.shaded(3, 9, 33, 9, "#5b7a45").box(3, 15, 33, 3, "#435c34").poly([(13, 9), (16, 1), (27, 1), (27, 9)], "#d9f2f5").box(12, 1, 2, 9, "#2b2f3f").box(26, 0, 2, 9, "#2b2f3f").box(12, 0, 16, 2, "#2b2f3f").box(1, 14, 3, 4, "#d5dde6").oval(3, 10, 5, 5, "#ffe36e").box(17, 11, 9, 5, "#fff4d8").box(19, 13, 5, 1, "#e0463f")
	for x in (5, 24): j.oval(x, 15, 10, 10, "#161a28").oval(x + 3, 18, 4, 4, "#9aa4b8")
	j.outline().save(D + "jeep.png")
	for n, c in (("crate.png", "#c9965f"), ("painted.png", "#d8a873")):
		b = Art(30, 30)
		if n == "crate.png":
			b.shaded(0, 0, 30, 30, c).line([(3, 27), (27, 3)], dim(c, .25), 3).shaded(0, 0, 30, 5, lit(c, .15)).shaded(0, 25, 30, 5, c)
			for x, y in ((2, 2), (27, 2), (2, 27), (27, 27)): b.box(x, y, 1, 1, INK)
		else:
			# Only canvas: flat colour, brush edges, and the easel shows behind it.
			b.line([(6, 8), (1, 29)], "#7a5232", 2).line([(23, 8), (28, 29)], "#7a5232", 2)
			b.box(0, 0, 30, 21, c).line([(3, 18), (26, 5)], "#b98a58", 2).box(0, 0, 30, 1, "#f3dcb0")
			for i, x in enumerate(range(0, 30, 3)): b.box(x, 21, 2, 1 + i % 3, c)
			b.box(12, 9, 6, 5, "#fff4d8").box(14, 10, 2, 3, "#e0463f")
		b.outline().save(D + n)
	a = Art(14, 44); a.box(6, 6, 3, 32, "#c9965f").poly([(7, 44), (1, 33), (13, 33)], "#d5dde6").poly([(7, 44), (7, 33), (13, 33)], "#8794b0")
	for y in (0, 4, 8): a.poly([(7, y + 4), (1, y), (1, y + 5), (7, y + 9)], "#e0463f").poly([(8, y + 4), (14, y), (14, y + 5), (8, y + 9)], "#ff7a5c")
	a.outline().save(D + "arrow.png")
	m = Art(22, 16); m.poly([(5, 5), (19, 0), (19, 14), (5, 10)], "#e0463f").poly([(5, 5), (19, 0), (19, 3), (5, 6)], "#ff8a72").box(18, 0, 3, 15, "#fff4d8").shaded(1, 5, 5, 5, "#5c6378").box(8, 10, 3, 5, "#3a4056").outline().save(D + "megaphone.png")
	r = Art(24, 24); r.oval(0, 0, 24, 24, "#5c6378").oval(1, 1, 21, 21, "#8794b0")
	for x, y in ((9, 2), (15, 7), (13, 14), (5, 14), (3, 7)): r.oval(x, y, 6, 6, "#23264a")
	r.oval(9, 9, 6, 6, "#ffca42").outline().save(D + "reel.png")
	c = Art(34, 44); c.line([(15, 22), (4, 43)], "#5c6378", 2).line([(16, 22), (28, 43)], "#5c6378", 2).line([(16, 22), (16, 43)], "#8794b0", 2)
	c.shaded(6, 10, 18, 12, "#3a4056").oval(5, 0, 10, 10, "#565f7c").oval(14, 1, 10, 10, "#565f7c").oval(8, 3, 4, 4, INK).oval(17, 4, 4, 4, INK).shaded(24, 12, 8, 8, "#8794b0").box(9, 14, 3, 3, "#ef4b4b").outline().save(D + "camera.png")
	h = Art(28, 36); h.line([(4, 18), (23, 35)], "#c9965f", 2).line([(23, 18), (4, 35)], "#c9965f", 2).box(3, 0, 2, 20, "#c9965f").box(23, 0, 2, 20, "#c9965f").shaded(3, 3, 22, 8, "#23264a").box(7, 6, 14, 2, "#fff4d8").shaded(2, 17, 24, 3, "#23264a").outline().save(D + "chair.png")
	t = Art(44, 58); t.box(19, 34, 6, 24, "#8a5632").line([(22, 44), (38, 57)], "#c9965f", 2)
	for x, y, w, q in ((2, 12, 40, 24), (8, 2, 28, 24)): t.oval(x, y, w, q, "#5fae62").oval(x + 3, y + 2, w - 12, q - 11, "#8bd07a")
	t.box(17, 20, 10, 7, "#fff4d8").box(19, 22, 6, 1, INK).box(19, 24, 4, 1, INK).outline().save(D + "tree.png")
	z = Art(34, 60); z.line([(16, 16), (5, 59)], "#5c6378", 2).line([(17, 16), (29, 59)], "#5c6378", 2).box(16, 14, 2, 45, "#8794b0").shaded(4, 2, 22, 14, "#3a4056").poly([(26, 2), (33, 0), (33, 18), (26, 16)], "#fff3a8").box(1, 5, 4, 7, "#565f7c").outline().save(D + "stand.png")
	p = Art(40, 54); p.shaded(0, 0, 40, 54, "#7a2f45").box(3, 3, 34, 48, "#ffb347").oval(9, 8, 22, 22, "#ffe36e").box(14, 14, 12, 14, "#2b2d3d").box(16, 10, 8, 8, "#c98a5b").box(16, 9, 8, 3, INK).box(16, 13, 8, 2, INK).poly([(8, 32), (20, 26), (32, 32), (32, 38), (8, 38)], "#2b2d3d").box(5, 40, 30, 6, "#e0463f").box(8, 42, 24, 2, "#fff4d8").box(10, 48, 20, 1, INK).outline().save(D + "poster.png")
	g = Art(40, 60)
	for y in range(0, 60, 12): g.shaded(0, y, 40, 12, "#7f8da8" if y // 12 % 2 else "#6b7894")
	for y in range(0, 60, 12): g.box((y // 12 % 2) * 12 + 8, y, 1, 12, "#4a5470")
	for x, y in ((3, 3), (35, 15), (4, 39), (34, 51)): g.box(x, y, 2, 2, "#c3cde0")
	g.outline().save(D + "gate.png")

def sky():
	"""Inside the studio: painted cloths between scaffold towers, under a lighting grid."""
	W, H = 556, 313; im = Image.new("RGB", (W, H), "#1a1d33"); d = ImageDraw.Draw(im); r = np.random.default_rng(8)
	box = lambda x, y, w, h, c: d.rectangle((x, y, x + w - 1, y + h - 1), fill=c)
	for y in range(0, H, 3): box(0, y, W, 3, mix("#15182b", "#3a2f55", y / H))
	for x in range(0, W, 14): box(x, 0, 1, H, "#1d2036")
	def cloth(x, w, kind):
		y0, h = 62, 172; before = im.copy()
		tops = {"palace": ("#ffb56b", "#ff7f8e"), "hills": ("#8fdcf0", "#e4f7e8"), "city": ("#2a2a72", "#a14f94")}[kind]
		for i in range(h // 4): box(x, y0 + i * 4, w, 4, mix(*tops, i / (h // 4)))
		floor = y0 + h
		if kind == "palace":
			d.ellipse((x + w - 52, y0 + 18, x + w - 24, y0 + 46), fill="#ffe9a8")
			for cx, s in ((x + w // 2, 1.0), (x + w // 2 - 46, .6), (x + w // 2 + 46, .6)):
				b = int(44 * s); t = floor - int(66 * s); box(cx - b // 2, t, b, floor - t, "#c65f7a")
				d.pieslice((cx - b // 2, t - b // 2, cx + b // 2, t + b // 2), 180, 360, fill="#e98a96"); box(cx - 1, t - b // 2 - 9, 2, 10, "#ffe9a8")
				for k in range(-1, 2): d.pieslice((cx + k * b // 3 - 4, floor - 34 * s, cx + k * b // 3 + 4, floor - 20 * s), 180, 360, fill="#7a2f58"); box(cx + k * b // 3 - 4, int(floor - 27 * s), 9, int(27 * s), "#7a2f58")
		elif kind == "hills":
			for cx, q, c in ((x + w * .28, 104, "#7fa6c9"), (x + w * .7, 122, "#6b93bd"), (x + w * .5, 70, "#6cb58a")):
				d.polygon([(cx - q, floor), (cx, floor - q), (cx + q, floor)], fill=c)
				if q > 100: d.polygon([(cx - 20, floor - q + 20), (cx, floor - q), (cx + 20, floor - q + 20), (cx + 7, floor - q + 15), (cx - 4, floor - q + 24)], fill="#ffffff")
			box(x, floor - 26, w, 26, "#8ccf7d")
			for _ in range(26): box(x + int(r.integers(2, w - 4)), floor - int(r.integers(3, 24)), 2, 2, ("#ff8fb0", "#ffe36e", "#ffffff")[r.integers(0, 3)])
		else:
			d.ellipse((x + 20, y0 + 14, x + 42, y0 + 36), fill="#fff1c4"); cx = x
			while cx < x + w:
				b, t = int(r.integers(14, 28)), int(r.integers(36, 104)); b = min(b, x + w - cx); box(cx, floor - t, b, t, "#35245f")
				for wy in range(floor - t + 5, floor - 4, 9):
					for wx in range(cx + 3, cx + b - 3, 6):
						if r.random() < .55: box(wx, wy, 2, 4, "#ffd76a")
				cx += b + 1
		inside = im.crop((x, y0, x + w, y0 + h)); im.paste(before); im.paste(inside, (x, y0))
		for i in range(0, w, 9): box(x + i, y0 - 3, 4, 6, "#e8e4da")
		box(x - 2, y0 - 6, w + 4, 4, "#8a5632"); box(x, floor, w, 3, "#2a2145")
		for i in range(3): d.line([(x + w - 1 - i * 5, y0), (x + w - 9 - i * 5, floor)], fill=mix(tops[1], "#2a2145", .22))
	cloth(14, 158, "palace"); cloth(200, 158, "hills"); cloth(386, 158, "city")
	for x in (186, 372, 552, -2):
		for y in range(30, 240, 22): d.line([(x - 5, y), (x + 5, y + 22)], fill="#4a5272"); d.line([(x + 5, y), (x - 5, y + 22)], fill="#4a5272")
		box(x - 6, 20, 2, 222, "#6b7596"); box(x + 5, 20, 2, 222, "#6b7596")
	for y in (14, 30): box(0, y, W, 3, "#5a6382"); box(0, y, W, 1, "#8b96b5")
	for x in range(0, W, 16): d.line([(x, 16), (x + 8, 30)], fill="#4a5272"); d.line([(x + 8, 30), (x + 16, 16)], fill="#4a5272")
	glow = Image.new("RGBA", (W, H)); g = ImageDraw.Draw(glow)
	for i, x in enumerate(range(34, W, 62)):
		c = ("#fff0a8", "#ff9ec4", "#9fe8ff")[i % 3]; q = (i * 37) % 50 - 25
		g.polygon([(x - 4, 44), (x + 5, 44), (x + 30 + q, 238), (x - 30 + q, 238)], fill=(*rgb(c), 26)); box(x - 6, 33, 13, 9, "#262b42"); box(x - 4, 41, 9, 3, c)
	im = Image.alpha_composite(im.convert("RGBA"), glow).convert("RGB"); d = ImageDraw.Draw(im)
	box = lambda x, y, w, h, c: d.rectangle((x, y, x + w - 1, y + h - 1), fill=c)
	for y in range(238, H, 5): box(0, y, W, 5, mix("#4b4468", "#241f3c", (y - 238) / 75))
	for i in range(-10, 40): d.line([(i * 24, H), (W / 2 + (i * 24 - W / 2) * .55, 238)], fill="#3a3456")
	im.resize((W * 3, H * 3), 0).save(ROOT / "assets" / (D + "filmy_sky.png"), optimize=True)

if __name__ == "__main__":
	(ROOT / "assets" / D).mkdir(parents=True, exist_ok=True)
	wall("wall_a.png", "#5a5f86", 0); wall("wall_b.png", "#7a5a7c", 1); wall("wall_c.png", "#4f7480", 2); props(); sky()
