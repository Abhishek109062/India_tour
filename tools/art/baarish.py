"""Monsoon street props, walls and sky for Chapter 6. Run: python tools/art/baarish.py"""
from pixel import *
D = "environments/baarish/"

def wall(name, c, seed):
	"""A wet footpath: painted kerb, brick band and a compound wall of old posters."""
	r = np.random.default_rng(seed); w = Art(96, 110); w.box(0, 0, 96, 110, dim(c, .12))
	for x in range(0, 96, 24): w.box(x, 0, 12, 7, "#f2c53d").box(x + 12, 0, 12, 7, "#2b3044").box(x, 0, 12, 1, "#fff0b0").box(x + 12, 0, 12, 1, "#5a6482")
	w.box(0, 7, 96, 2, INK).box(0, 9, 96, 3, "#8e9bb0").box(0, 12, 96, 1, INK)
	for y in range(14, 110, 6):
		for x in range(-6 + (y // 6 % 2) * 6, 96, 12):
			t = r.random(); w.box(x, y, 11, 5, dim(c, .05 + .2 * t)).box(x, y, 11, 1, lit(c, .12))
	for x, y, k in ((10, 24, "#e9e1c8"), (56, 30, "#c9dbe0")):
		w.box(x - 1, y - 1, 28, 36, INK).box(x, y, 26, 34, k).box(x + 3, y + 3, 20, 5, ("#d8483f", "#2f7f9a", "#e09a2d")[seed % 3])
		w.oval(x + 7, y + 10, 12, 12, dim(k, .35)).box(x + 4, y + 25, 18, 2, dim(k, .5)).box(x + 4, y + 29, 12, 2, dim(k, .4))
		w.poly([(x + 26, y + 33), (x + 18, y + 33), (x + 26, y + 26)], dim(c, .2))
	for _ in range(9):
		x = int(r.integers(0, 94)); y = int(r.integers(16, 60)); w.box(x, y, 1, int(r.integers(12, 40)), mix(c, "#9fd0e0", .45))
	for x in range(0, 96, 5): w.box(x, 13, 3, 1 + int(r.integers(0, 4)), "#4c8a57")
	w.save(D + name)

def props():
	t = Art(22, 30); t.box(6, 0, 10, 2, "#8592a4").box(5, 1, 2, 5, "#8592a4").box(15, 1, 2, 5, "#8592a4")
	for i, y in enumerate((5, 13, 21)): t.shaded(2, y, 18, 8, "#d5dde6").box(2, y + 6, 18, 2, "#e0463f" if i == 1 else "#f2a53a").box(5, y + 2, 2, 3, "#ffffff")
	t.outline().save(D + "tiffin.png")
	for n, c, k in (("umbrella", "#e0463f", "#ffd23f"), ("umbrella_b", "#3558a8", "#9fe0f5")):
		u = Art(44, 44); u.poly([(1, 20), (6, 9), (15, 2), (22, 0), (29, 2), (38, 9), (43, 20)], c).poly([(15, 20), (18, 3), (22, 0), (26, 3), (29, 20)], k)
		for x in (1, 15, 29): u.oval(x, 17, 14, 7, "#00000000")
		u.box(21, 0, 2, 40, "#6b4a35").line([(22, 40), (25, 43), (28, 40)], "#6b4a35", 2).outline().save(D + n + ".png")
	r = Art(44, 16); r.shaded(0, 0, 44, 9, "#f3f6f5")
	for x in (10, 21, 32): r.box(x, 0, 2, 9, "#c4d2d4")
	r.box(3, 9, 38, 4, "#9fb3b8").line([(0, 4), (43, 4)], "#e58b3c", 2).outline().save(D + "raft.png")
	x = Art(66, 34); x.poly([(4, 16), (14, 4), (42, 4), (54, 16)], "#f2c53d").box(1, 15, 64, 13, "#2b2f3f").box(1, 15, 64, 2, "#59627e").poly([(16, 7), (27, 7), (27, 15), (10, 15)], "#a9dcea").poly([(30, 7), (41, 7), (49, 15), (30, 15)], "#a9dcea").box(60, 18, 5, 4, "#ffe36e").box(1, 18, 3, 4, "#e0463f").box(24, 0, 10, 4, "#fff4d8")
	for q in (10, 46): x.oval(q, 22, 12, 12, "#161a28").oval(q + 3, 25, 6, 6, "#9aa4b8")
	x.outline().save(D + "taxi.png")
	c = Art(18, 18); c.oval(1, 1, 16, 16, "#6e8f3c").oval(3, 2, 9, 8, "#93b552").box(8, 0, 3, 3, "#6b4a35").outline().save(D + "coconut.png")
	b = Art(26, 26); b.oval(0, 0, 26, 26, "#f4efe2").oval(7, 7, 12, 12, "#00000000")
	for p in ((9, 0, 8, 7), (9, 19, 8, 7), (0, 9, 7, 8), (19, 9, 7, 8)): b.box(*p, "#e0463f")
	b.outline().save(D + "buoy.png")
	l = Art(26, 86); l.box(11, 8, 4, 76, "#4a5670").box(11, 8, 1, 76, "#8794b0").box(7, 80, 12, 6, "#36405a").line([(13, 8), (22, 4)], "#4a5670", 2).box(16, 3, 10, 5, "#36405a").box(17, 8, 8, 3, "#ffe9a0").outline().save(D + "lamp.png")
	s = Art(30, 54); s.box(13, 18, 3, 36, "#8794b0").oval(1, 0, 27, 24, "#f4efe2").oval(3, 2, 23, 20, "#e0463f").oval(6, 5, 17, 14, "#3558a8").line([(8, 6), (21, 17)], "#e0463f", 3).outline().save(D + "sign.png")
	k = Art(56, 60); k.box(4, 16, 48, 42, "#6a4b3a").box(6, 18, 44, 20, "#2d2438").shaded(2, 38, 52, 10, "#a8713f").box(4, 48, 48, 10, "#83532f")
	for i, q in enumerate(("#e0463f", "#f2c53d", "#3558a8", "#2aa198", "#ef4f8b")): k.poly([(9 + i * 9, 34), (11 + i * 9, 21), (15 + i * 9, 34)], q).box(11 + i * 9, 34, 1, 3, "#d5dde6")
	for i in range(8): k.box(i * 7, 8, 7, 9, "#2f7f9a" if i % 2 else "#e9f3f4")
	k.box(0, 6, 56, 3, "#1f5a70").outline().save(D + "stall.png")

def dog():
	fur = "#c98f55"
	for n, legs in (("dog_sit.png", 0), ("dog_run.png", 1), ("dog_run2.png", 2)):
		m = Art(40, 30)
		if legs == 0: m.line([(8, 24), (3, 20), (2, 14)], fur, 3).oval(6, 12, 17, 17, fur).box(17, 14, 6, 14, fur).box(8, 26, 8, 3, "#f3e3c6").box(18, 26, 6, 3, "#f3e3c6")
		else:
			m.line([(6, 14), (1, 8), (2, 5)], fur, 3).oval(5, 10, 22, 12, fur).box(10, 18, 14, 3, "#f3e3c6")
			for x, y in (((3, 22), (9, 20), (19, 20), (25, 22)) if legs == 1 else ((8, 21), (11, 23), (17, 23), (20, 21))): m.box(x, y - 2, 4, 7, fur).box(x, y + 4, 5, 2, "#f3e3c6")
		m.oval(19, 3, 15, 14, fur).box(29, 9, 9, 6, "#f3e3c6").box(36, 9, 3, 3, INK).box(28, 7, 2, 3, INK).poly([(19, 3), (24, 3), (20, 12), (17, 11)], dim(fur, .45)).box(20, 15, 10, 2, "#e0463f")
		m.outline().save(D + n)

def frog():
	g = "#7fbf4d"
	a = Art(30, 22); a.oval(3, 7, 24, 14, g).oval(6, 12, 18, 8, "#d8eaa6").oval(5, 1, 9, 9, g).oval(16, 1, 9, 9, g).box(8, 4, 3, 4, INK).box(19, 4, 3, 4, INK).box(10, 11, 10, 1, dim(g, .6)).oval(0, 14, 9, 7, dim(g, .2)).oval(21, 14, 9, 7, dim(g, .2)).outline().save(D + "frog_sit.png")
	b = Art(30, 32); b.oval(4, 5, 22, 14, g).oval(7, 9, 16, 8, "#d8eaa6").oval(5, 0, 9, 9, g).oval(16, 0, 9, 9, g).box(8, 2, 3, 4, INK).box(19, 2, 3, 4, INK)
	b.line([(7, 17), (3, 23), (7, 30)], dim(g, .2), 3).line([(22, 17), (26, 23), (22, 30)], dim(g, .2), 3).outline().save(D + "frog_jump.png")

def sky():
	a = np.asarray(Image.open(ROOT / "assets/environments/street/bazaar_sky.png").convert("RGB")).astype(float) / 255
	# Nobody flies a kite in this: cover the three in the bazaar sky with nearby cloud.
	for x0, x1, y0, y1, dx in ((1120, 1330, 20, 135, -240), (530, 650, 65, 170, -170), (1290, 1400, 145, 225, -130)):
		fade = np.minimum(np.minimum(np.arange(x1 - x0), np.arange(x1 - x0)[::-1])[None, :], np.minimum(np.arange(y1 - y0), np.arange(y1 - y0)[::-1])[:, None])
		k = np.clip(fade / 14, 0, 1)[..., None]; a[y0:y1, x0:x1] = a[y0:y1, x0:x1] * (1 - k) + a[y0:y1, x0 + dx:x1 + dx] * k
	lum = (a @ np.array([.3, .55, .15]))[..., None]; y = np.linspace(0, 1, a.shape[0])[:, None, None]
	top, low, dark = (np.array(rgb(c)) / 255 for c in ("#5c7693", "#a9c3c4", "#1c2b45"))
	out = dark + (top * (1 - y) + low * y - dark) * np.clip((lum - .12) / .62, 0, 1.15)
	out = out * .82 + a * .18
	r = np.random.default_rng(6); n = r.random((12, 1, 1)); s = np.asarray(Image.fromarray((r.random((9, 24)) * 255).astype(np.uint8)).resize((a.shape[1], a.shape[0]), Image.BICUBIC)).astype(float)[..., None] / 255
	s = np.floor(s * 6) / 6
	out *= 1 - .3 * s * np.clip(1 - y * 1.9, 0, 1)
	Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).save(ROOT / "assets" / (D + "baarish_sky.png"), optimize=True)

if __name__ == "__main__":
	(ROOT / "assets" / D).mkdir(parents=True, exist_ok=True)
	for i, c in enumerate(("#a9705c", "#6f8f94", "#9a8a5e")): wall("wall_%s.png" % "abc"[i], c, i + 1)
	props(); dog(); frog(); sky()
