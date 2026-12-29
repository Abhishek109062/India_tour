"""Rooftop props, walls and sky for Chapter 5. Run: python tools/art/patang.py"""
from pixel import *
D = "environments/patang/"

def kite(a, b, tail, name):
	k = Art(26, 40)
	k.poly([(12, 0), (24, 12), (12, 26), (0, 12)], a).poly([(12, 0), (24, 12), (12, 12)], b).poly([(12, 26), (0, 12), (12, 12)], b)
	k.line([(12, 0), (12, 26)], INK).line([(0, 12), (12, 8), (24, 12)], INK)
	k.poly([(12, 26), (8, 31), (16, 31)], tail).line([(12, 31), (10, 34), (13, 37), (11, 39)], tail)
	k.outline().save(D + name)

def tank():
	t = Art(30, 30); t.oval(0, 0, 29, 29, "#23262f"); t.oval(2, 2, 25, 25, "#343946"); t.oval(8, 8, 13, 13, "#23262f"); t.oval(11, 11, 7, 7, "#4d5566")
	for p in ((14, 3), (25, 14), (14, 25), (3, 14)): t.box(p[0] - 1, p[1] - 1, 3, 3, "#6a7488")
	t.line([(6, 7), (11, 3)], "#8b97ad", 2); t.outline().save(D + "tank_roll.png")
	s = Art(40, 58); s.shaded(4, 2, 32, 34, "#2f3440").oval(6, 0, 28, 7, "#454c5c").box(16, -1, 9, 4, "#23262f")
	for y in (12, 20, 28): s.box(4, y, 32, 2, "#454c5c")
	s.box(8, 6, 3, 28, "#5b6579"); s.box(2, 36, 36, 4, "#b26a45")
	for x in (4, 18, 32): s.box(x, 40, 4, 18, "#8d4f38")
	s.line([(5, 57), (34, 41)], "#8d4f38").outline().save(D + "tank_tower.png")

def cooker():
	c = Art(30, 30); c.shaded(3, 11, 22, 16, "#b9c3cf").box(5, 13, 4, 12, "#e8eef4").box(1, 9, 26, 3, "#8592a4").box(4, 6, 20, 4, "#c9d3dd").box(12, 1, 4, 6, "#e0463f").box(11, 0, 6, 2, "#ff8a72")
	c.box(24, 14, 6, 4, "#3a3f50").box(0, 15, 3, 4, "#3a3f50"); c.box(6, 27, 16, 3, "#4a3b3b"); c.outline().save(D + "cooker.png")

def papad():
	for n, c in (("papad.png", "#f2cf7c"), ("papad_burnt.png", "#c98a45")):
		p = Art(30, 11); p.shaded(1, 0, 28, 4, c)
		for x in range(3, 28, 4): p.dots([(x, 1), (x + 2, 2)], dim(c, .35))
		if "burnt" in n: p.line([(6, 0), (9, 2), (8, 3)], INK).line([(18, 0), (17, 2), (21, 3)], INK).dots([(13, 1), (24, 1)], "#6a3a2a")
		p.box(0, 4, 30, 2, "#a9703f").box(2, 6, 2, 5, "#7c4a30").box(26, 6, 2, 5, "#7c4a30").outline().save(D + n)

def monkey():
	fur, face = "#a5774f", "#f0c49a"
	for n, legs in (("monkey_sit.png", 0), ("monkey_run.png", 1), ("monkey_run2.png", 2)):
		m = Art(34, 32); m.line([(6, 22), (1, 17), (3, 9), (7, 7)], dim(fur), 2)
		if legs == 0:
			m.oval(6, 13, 17, 17, fur).oval(10, 17, 10, 11, lit(fur)).box(7, 27, 6, 4, fur).box(18, 27, 7, 4, fur).box(20, 17, 4, 10, fur)
		else:
			m.oval(5, 15, 20, 11, fur).box(9, 21, 12, 4, lit(fur))
			for x, y in (((3, 26), (9, 24), (19, 24), (24, 27)) if legs == 1 else ((8, 25), (11, 27), (17, 27), (20, 25))): m.box(x, y - 2, 4, 6, fur)
		m.oval(14, 1, 17, 15, fur).oval(12, 5, 5, 6, face).oval(19, 5, 12, 10, face).box(22, 7, 2, 3, INK).box(27, 7, 2, 3, INK).box(23, 12, 6, 1, "#8b4a3b").box(17, 1, 9, 2, dim(fur))
		m.outline().save(D + n)

def small():
	p = Art(20, 22); p.shaded(3, 9, 14, 11, "#c9643f").box(1, 7, 18, 4, "#df8054").box(9, 0, 2, 8, "#2f8a5b").oval(3, 0, 7, 5, "#48b07a").oval(10, 1, 8, 5, "#48b07a").oval(7, -2, 6, 5, "#ff6f91").outline().save(D + "pot.png")
	c = Art(24, 12); c.poly([(0, 5), (4, 1), (18, 1), (23, 5), (21, 9), (3, 9)], "#4e7fd0").box(3, 8, 18, 3, "#f0ece0").line([(8, 1), (12, 5), (16, 1)], "#ffca42", 2).outline().save(D + "chappal.png")
	l = Art(34, 30); l.poly([(4, 0), (29, 0), (33, 20), (28, 26), (5, 26), (0, 20)], "#ff9a4a").poly([(9, 3), (24, 3), (27, 19), (6, 19)], "#ffd27a").poly([(13, 8), (20, 8), (22, 19), (11, 19)], "#fff3c4").box(6, 25, 22, 3, "#a34a3a").box(14, 26, 6, 3, "#ffe36e").outline("#8a3b46").save(D + "lantern.png")
	a = Art(44, 60); a.box(20, 4, 3, 56, "#8a93a6").box(2, 8, 40, 2, "#c5ccd8")
	for i, x in enumerate(range(3, 42, 6)): a.box(x, 3 + i % 2, 2, 12 - 2 * (i % 2), "#c5ccd8")
	a.line([(22, 20), (36, 12)], "#8a93a6").outline().save(D + "antenna.png")
	s = Art(36, 34); s.oval(0, 0, 28, 28, "#d5dae4").oval(4, 4, 20, 20, "#eef1f6").line([(14, 14), (30, 4)], "#6a7488", 2).box(28, 2, 5, 5, "#e0463f").box(14, 26, 4, 8, "#6a7488").outline().save(D + "dish.png")
	w = Art(30, 24); w.box(0, 0, 2, 20, "#d8dce6").poly([(2, 1), (27, 5), (27, 11), (2, 15)], "#ff7043").poly([(8, 2), (14, 3), (14, 13), (8, 14)], "#fff4d8").poly([(20, 4), (27, 5), (27, 11), (20, 12)], "#fff4d8").outline().save(D + "windsock.png")

def cloth(name, c, trim, w=26, h=34, motif=True):
	s = Art(w, h); s.box(0, 1, w, h - 3, c)
	for x in range(3, w, 6): s.box(x, 2, 2, h - 4, dim(c, .16))
	s.box(0, h - 7, w, 5, trim).box(0, h - 5, w, 1, lit(trim))
	if motif:
		for y in range(6, h - 9, 7):
			for x in range(4 + (y % 2) * 3, w - 2, 7): s.box(x, y, 2, 2, trim)
	for x in (2, w - 5): s.box(x, 0, 3, 4, "#ffe9a8")
	s.outline().save(D + name)

def wall(name, c, seed):
	"""A repeating terrace: whitewashed lip, brick band, shuttered windows."""
	r = np.random.default_rng(seed); w = Art(96, 110); w.box(0, 0, 96, 110, c)
	w.box(0, 0, 96, 3, "#fff3d6").box(0, 3, 96, 3, "#e2c79c").box(0, 6, 96, 2, INK)
	for x in range(0, 96, 8): w.box(x, 9, 7, 5, dim(c, .1)).box(x, 9, 7, 1, lit(c, .25)); w.box(x + 3, 10, 2, 3, INK)
	w.box(0, 15, 96, 2, dim(c, .35))
	for _ in range(46):
		x, y = int(r.integers(0, 90)), int(r.integers(18, 108)); w.box(x, y, 5, 2, dim(c, .1) if r.random() < .6 else lit(c, .16))
	for i, x in enumerate((9, 57)):
		s = ("#2f8f86", "#d9603f", "#4b6cb7")[(seed + i) % 3]
		w.box(x - 2, 26, 32, 44, INK).box(x, 28, 28, 40, "#33284a").oval(x, 23, 28, 14, "#33284a")
		w.shaded(x, 34, 12, 34, s).shaded(x + 16, 34, 12, 34, s)
		for y in range(38, 66, 4): w.box(x + 2, y, 8, 1, dim(s, .4)).box(x + 18, y, 8, 1, dim(s, .4))
		w.box(x - 4, 69, 36, 4, "#fff3d6").box(x - 4, 72, 36, 1, dim(c, .4))
	w.box(44, 17, 3, 93, "#7f8da0").box(44, 17, 1, 93, "#b9c6d4").box(42, 50, 7, 3, "#5b6880")
	w.save(D + name)

def sky():
	src = Image.open(ROOT / "assets/environments/street/bazaar_sky.png").convert("RGB")
	a = np.asarray(src).astype(float) / 255
	# Swapping warm for cool turns the sunset bazaar into a January noon.
	r, g, b = a[..., 0], a[..., 1], a[..., 2]
	warm = np.clip((r - b) * 1.5, 0, 1)[..., None]
	y = np.linspace(0, 1, a.shape[0])[:, None, None]
	lum = (r * .3 + g * .55 + b * .15)[..., None]
	top, low, dark = (np.array(rgb(c)) / 255 for c in ("#3fa9e8", "#fff0cf", "#23477a"))
	cool = dark + (top * (1 - y) + low * y * 1.02 - dark) * np.clip((lum - .18) / .5, 0, 1.12)
	out = a * (1 - .86 * warm) + cool * .86 * warm
	Image.fromarray((np.clip(out, 0, 1) * 255).astype(np.uint8)).save(ROOT / "assets" / (D + "patang_sky.png"), optimize=True)

if __name__ == "__main__":
	kite("#ff5a5f", "#ffd23f", "#2f8f86", "kite_red.png"); kite("#2fb9a6", "#fff4d8", "#ff5a5f", "kite_teal.png")
	kite("#3a2350", "#e23b6d", "#e23b6d", "kite_rival.png"); kite("#ffc83a", "#fff3c0", "#e23b6d", "kite_gold.png")
	tank(); cooker(); papad(); monkey(); small()
	cloth("saree_pink.png", "#ef4f8b", "#ffca42"); cloth("saree_teal.png", "#2aa198", "#ffd98a"); cloth("shirt.png", "#f4efe2", "#7fa8d8", 22, 24, False)
	wall("wall_a.png", "#e79a7c", 1); wall("wall_b.png", "#8fc4d4", 2); wall("wall_c.png", "#f0cb7a", 3); sky()
