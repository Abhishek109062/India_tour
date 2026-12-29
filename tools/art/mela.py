"""Fairground props, walls and night sky for Chapter 7. Run: python tools/art/mela.py"""
from pixel import *
D = "environments/mela/"

def wall(name, a, b, seed):
	"""A stage front: plank lip, a row of bulbs and a scalloped striped skirt."""
	w = Art(96, 110); w.box(0, 0, 96, 110, dim(a, .35))
	w.box(0, 0, 96, 6, "#c98a4b").box(0, 0, 96, 1, "#f3c98a").box(0, 6, 96, 1, INK)
	for x in range(0, 96, 16): w.box(x, 0, 1, 6, "#8a5632")
	w.box(0, 7, 96, 7, "#3a2350")
	for i, x in enumerate(range(3, 96, 12)): w.oval(x, 8, 5, 5, ("#ffe36e", "#ff8fb0", "#8ff0e0")[(i + seed) % 3]).box(x + 1, 9, 2, 1, "#ffffff")
	for i, x in enumerate(range(0, 96, 12)):
		c = a if i % 2 else b; w.box(x, 14, 12, 30, c).oval(x, 38, 12, 12, c).box(x, 14, 2, 30, lit(c, .25)).box(x, 14, 12, 2, dim(c, .3))
	k = dim(a, .5)
	for y in range(54, 110, 14):
		for x in range((y // 14 % 2) * 12, 96, 24): w.poly([(x + 6, y), (x + 12, y + 7), (x + 6, y + 14), (x, y + 7)], lit(k, .12))
	w.save(D + name)

def horse():
	for n, c, up in (("horse_a.png", "#f4efe2", 0), ("horse_b.png", "#f4efe2", 1)):
		h = Art(40, 42); h.box(19, 0, 2, 42, "#ffca42").oval(7, 14, 24, 13, c).poly([(24, 16), (28, 3), (34, 5), (32, 18)], c).box(30, 5, 8, 6, c).box(33, 6, 1, 2, INK).poly([(24, 15), (26, 2), (29, 3), (28, 16)], "#ef4f8b")
		h.poly([(7, 16), (1, 14), (3, 27), (8, 22)], "#ef4f8b").box(14, 12, 10, 8, "#3558a8").box(14, 18, 10, 2, "#ffca42")
		for i, x in enumerate((9, 14, 24, 28)): h.line([(x, 25), (x + (-4 if (i % 2) ^ up else 2), 34)], c, 3).box(x + (-5 if (i % 2) ^ up else 1), 34, 4, 2, "#ffca42")
		h.outline().save(D + n)

def props():
	for n, c in (("balloon.png", "#ff6f91"), ("balloon_bad.png", "#6b4b8c")):
		b = Art(30, 26)
		for i, x in enumerate((0, 9, 18)):
			q = c if i % 2 == 0 or "bad" in n else "#ffca42"; b.oval(x, 0 + i % 2, 12, 13, q).box(x + 3, 3, 2, 3, lit(q, .7)).line([(x + 6, 13), (15, 24)], "#f4efe2")
		if "bad" in n: b.line([(4, 5), (8, 9)], INK).line([(8, 5), (4, 9)], INK).line([(22, 5), (26, 9)], INK).line([(26, 5), (22, 9)], INK)
		b.outline().save(D + n)
	d = Art(36, 26)
	d.shaded(1, 12, 34, 9, "#e0463f").poly([(6, 12), (10, 5), (20, 5), (24, 12)], "#ff8a72").box(0, 19, 36, 4, "#2b2f3f").box(24, 0, 2, 13, "#8794b0").box(22, 0, 6, 2, "#ffe36e").oval(3, 13, 6, 6, "#ffe36e").box(14, 14, 10, 3, "#fff4d8").outline().save(D + "dodgem.png")
	m = Art(40, 28)
	for x in (0, 26): m.oval(x, 14, 13, 13, "#161a28").oval(x + 3, 17, 7, 7, "#9aa4b8")
	m.poly([(8, 14), (18, 9), (28, 10), (33, 16), (22, 20), (10, 19)], "#2aa198").box(28, 5, 2, 8, "#8794b0").box(26, 4, 6, 2, "#d5dde6").oval(13, 0, 9, 9, "#ffca42").box(18, 3, 4, 3, INK).shaded(12, 8, 8, 7, "#ef4f8b").outline().save(D + "bike.png")
	g = Art(40, 40); g.poly([(4, 10), (20, 0), (36, 10)], "#ef4f8b").poly([(14, 10), (20, 0), (26, 10)], "#ffca42").box(6, 10, 2, 14, "#ffca42").box(32, 10, 2, 14, "#ffca42").outline().save(D + "canopy.png")
	c = Art(40, 14); c.shaded(0, 0, 40, 4, "#ffca42").poly([(2, 4), (38, 4), (33, 13), (7, 13)], "#3558a8").box(8, 6, 24, 2, "#8ff0e0").outline().save(D + "gondola.png")
	t = Art(30, 24); t.box(1, 17, 28, 6, "#23264a").box(6, 1, 18, 17, "#2d3160").box(6, 12, 18, 4, "#e0463f").box(8, 2, 2, 10, "#5a62a8").poly([(24, 5), (27, 2), (28, 6), (32, 7)], "#ffe36e").outline().save(D + "topi.png")
	s = Art(26, 34); s.box(2, 0, 22, 32, "#fff8e8").box(4, 3, 5, 5, "#e0463f").box(17, 24, 5, 5, "#e0463f").poly([(13, 8), (20, 16), (13, 25), (6, 16)], "#e0463f").box(12, 13, 2, 6, "#fff8e8").outline().save(D + "card.png")
	k = Art(24, 24); k.oval(1, 5, 22, 18, "#c9643f").box(6, 2, 12, 5, "#df8054").box(4, 11, 16, 2, "#ffe0a8").dots([(6, 15), (10, 16), (14, 16), (18, 15)], "#ffe0a8").outline().save(D + "matka.png")
	b = Art(36, 60); b.box(16, 8, 4, 52, "#8a5632")
	b.line([(0, 6), (9, 11), (18, 6), (27, 11), (35, 6)], "#3a2350", 1)
	for i, x in enumerate((1, 9, 17, 26, 32)): b.oval(x - 1, 8 + (i % 2) * 3, 5, 5, ("#ffe36e", "#ff8fb0", "#8ff0e0")[i % 3])
	b.poly([(18, 0), (28, 3), (18, 6)], "#ff7043").outline().save(D + "bulbs.png")
	for n, a, q, goods in (("stall_a.png", "#ef4f8b", "#fff4d8", "#ffc0d6"), ("stall_b.png", "#2aa198", "#fff4d8", "#ff9a2e")):
		z = Art(58, 62); z.box(5, 16, 48, 44, "#4a2d45").box(7, 18, 44, 20, "#2a1c3a").shaded(2, 38, 54, 9, "#c98a4b").box(4, 47, 50, 13, a)
		for x in range(4, 54, 10): z.box(x, 47, 5, 13, q)
		for i in range(5): z.oval(9 + i * 9, 24 + i % 2 * 3, 8, 9, goods).box(12 + i * 9, 32, 1, 6, "#f4efe2")
		z.poly([(0, 16), (8, 3), (50, 3), (57, 16)], a)
		for x in range(8, 50, 14): z.poly([(x - 3, 16), (x + 2, 3), (x + 9, 3), (x + 6, 16)], q)
		z.outline().save(D + n)
	r = Art(50, 14); r.box(0, 2, 50, 4, "#3558a8").box(3, 3, 44, 2, "#8ff0e0").box(3, 6, 3, 8, "#8794b0").box(44, 6, 3, 8, "#8794b0").box(23, 6, 3, 8, "#8794b0").outline().save(D + "trampoline.png")
	f = Art(64, 74)
	f.line([(32, 32), (14, 73)], "#8794b0", 3).line([(32, 32), (50, 73)], "#8794b0", 3)
	f.oval(2, 2, 60, 60, "#ef4f8b").oval(5, 5, 54, 54, "#00000000")
	for i in range(8):
		x, y = 32 + 28 * np.cos(i * np.pi / 4), 32 + 28 * np.sin(i * np.pi / 4); f.line([(32, 32), (x, y)], "#ffca42")
	for i in range(8):
		x, y = 32 + 27 * np.cos(i * np.pi / 4), 32 + 27 * np.sin(i * np.pi / 4); f.oval(int(x) - 3, int(y) - 2, 7, 7, ("#8ff0e0", "#ffe36e")[i % 2])
	f.oval(28, 28, 9, 9, "#ffe36e").outline().save(D + "wheel.png")

def sky():
	a = np.asarray(Image.open(ROOT / "assets/environments/baarish/baarish_sky.png").convert("RGB")).astype(float) / 255
	h, w = a.shape[:2]; lum = (a @ np.array([.3, .55, .15]))[..., None]; y = np.linspace(0, 1, h)[:, None, None]
	top, low, dark = (np.array(rgb(c)) / 255 for c in ("#2a2a6e", "#c0568c", "#17123a"))
	out = dark + (top * (1 - y) ** .8 + low * y ** 1.3 - dark) * np.clip((lum - .1) / .55, 0, 1.1)
	r = np.random.default_rng(7); im = Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)); d = ImageDraw.Draw(im)
	for _ in range(150):
		x, q = int(r.integers(0, w)) // 3 * 3, int(r.integers(0, int(h * .34))) // 3 * 3; d.rectangle((x, q, x + 2, q + 2), fill=("#fff6d8", "#b9c0ff", "#7f86d8")[r.integers(0, 3)])
	for cx, cy, c, n in ((330, 150, "#ffd23f", 14), (1250, 110, "#8ff0e0", 16), (820, 80, "#ff8fb0", 12)):
		for i in range(n):
			for k in range(3, 11):
				x, q = cx + np.cos(i * 2 * np.pi / n) * k * 9, cy + np.sin(i * 2 * np.pi / n) * k * 9 + k * k * .3
				if k % 2: d.rectangle((int(x) // 3 * 3, int(q) // 3 * 3, int(x) // 3 * 3 + (5 if k > 7 else 2), int(q) // 3 * 3 + (5 if k > 7 else 2)), fill=c)
	# Festoon lights over the rooftops.
	for base, span, c0 in ((int(h * .5), 209, 0), (int(h * .62), 278, 1)):
		for x in range(0, w, 15):
			u = (x % span) / span; q = int(base + 60 * (1 - (2 * u - 1) ** 2)) // 3 * 3; d.rectangle((x, q, x + 5, q + 5), fill=("#ffe36e", "#ff8fb0", "#8ff0e0")[(x // 15 + c0) % 3])
	im.save(ROOT / "assets" / (D + "mela_sky.png"), optimize=True)

if __name__ == "__main__":
	(ROOT / "assets" / D).mkdir(parents=True, exist_ok=True)
	wall("wall_a.png", "#d8435a", "#fff0d8", 0); wall("wall_b.png", "#2f8f9f", "#ffe6a8", 1); wall("wall_c.png", "#7a4fb0", "#ffd0dc", 2)
	horse(); props(); sky()
