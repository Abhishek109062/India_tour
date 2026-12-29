"""Visiting traps for Chapters 1 to 4. Run: python tools/art/guests.py"""
from pixel import *
D = "environments/guests/"
SKIN, HAIR, GOLD, CREAM, RED = "#c98a5b", "#2b2035", "#ffca42", "#fff4d8", "#e0463f"

def face(a, x, y, hair=HAIR, look=-1):
	"""An 8 by 8 head facing left (look -1) or right."""
	a.box(x, y, 8, 8, SKIN).box(x, y, 8, 3, hair).box(x + (6 if look < 0 else 0), y, 2, 6, hair).box(x + (1 if look < 0 else 6), y + 4, 1, 2, INK)

def street():
	for n in ("a", "b"):
		s = Art(34, 34); x = 14
		face(s, x, 2); s.box(x - 1, 1, 10, 3, "#3f7fd0").box(x - 4, 3, 4, 1, "#3f7fd0")
		s.shaded(x - 1, 10, 10, 11, CREAM).box(x - 1, 14, 10, 2, "#3f7fd0").box(x, 21, 4, 10, "#e8e4da").box(x + 5, 21, 4, 10, "#e8e4da").box(x - 1, 31, 5, 2, "#3a4056").box(x + 5, 31, 5, 2, "#3a4056")
		if n == "a": s.line([(x + 8, 12), (x + 13, 15)], SKIN, 2).line([(x + 13, 15), (x + 17, 3)], "#e2b06c", 3).line([(x + 13, 16), (x + 12, 18)], INK, 1)
		else: s.line([(x - 1, 13), (x - 6, 17)], SKIN, 2).line([(x - 6, 17), (x - 12, 27)], "#e2b06c", 3)
		s.outline().save(D + f"batsman_{n}.png")
	b = Art(9, 9); b.oval(0, 0, 9, 9, "#c4e04a").box(2, 1, 3, 2, "#eef7a8").line([(1, 6), (7, 3)], "#ffffff").outline().save(D + "ball.png")
	k = Art(18, 18); k.line([(2, 6), (5, 0), (12, 0), (15, 6)], "#aeb8cc").poly([(0, 5), (17, 5), (14, 17), (3, 17)], "#3f8fd0").box(0, 5, 18, 2, "#8fd0f5").box(2, 4, 14, 1, "#dff6ff").box(4, 9, 2, 6, "#6fb4e4").outline().save(D + "bucket.png")
	a = Art(44, 40)
	face(a, 18, 2, "#4a3b52"); a.box(24, 1, 4, 4, "#4a3b52").box(20, 7, 1, 1, RED).shaded(16, 10, 13, 12, "#c2457c").line([(17, 11), (28, 20)], GOLD, 2).line([(16, 13), (9, 17)], SKIN, 2).line([(28, 13), (34, 17)], SKIN, 2)
	for x in range(3, 42, 5): a.box(x, 21, 2, 12, "#5c6378")
	a.shaded(1, 19, 42, 3, "#8794b0").shaded(0, 33, 44, 6, "#d9a27a").box(4, 26, 9, 7, "#6b9a4a").box(6, 23, 2, 3, "#ff8fb0").outline().save(D + "auntie.png")
	c = Art(32, 32); c.oval(0, 0, 32, 32, "#c2352f").oval(3, 3, 26, 26, "#e0463f").oval(8, 5, 14, 9, "#f27a62").oval(10, 10, 12, 12, "#8a2430").oval(12, 12, 8, 8, "#d9a441").box(15, 14, 2, 4, INK).box(13, 24, 6, 3, CREAM).outline().save(D + "cylinder.png")
	l = Art(22, 13); l.line([(2, 11), (9, 3)], "#4f9a3e", 2).line([(19, 11), (12, 3)], "#6bbf4f", 2).line([(11, 12), (11, 4)], "#3f8a35", 2).oval(6, 3, 10, 8, "#ffd93b").box(8, 4, 3, 2, "#fff6b0").box(10, 0, 1, 3, INK).outline().save(D + "totka.png")
	for n in ("sit", "jump"):
		g = Art(34, 26); up = n == "jump"
		g.shaded(9, 9, 19, 9, "#efe6d6").box(14, 10, 7, 5, "#a3683f").box(27, 6, 3, 5, "#efe6d6")
		g.box(3, 3, 9, 8, "#efe6d6").box(1, 6, 3, 4, "#e2b99a").box(5, 5, 2, 2, INK).line([(8, 3), (12, 0)], "#7a5a45", 2).box(9, 5, 4, 3, "#a3683f").box(4, 11, 2, 4, "#c9bda8").box(12, 3, 2, 8, RED)
		if up: g.line([(11, 17), (6, 22)], "#c9bda8", 2).line([(25, 17), (31, 22)], "#c9bda8", 2)
		else:
			for x in (10, 14, 22, 26): g.box(x, 18, 2, 7, "#c9bda8")
		g.outline().save(D + f"goat_{n}.png")

def house(name, c, trim):
	"""A two-storey lane house. The upper door opens where the balcony hangs."""
	h = Art(82, 158); h.shaded(0, 6, 82, 152, c).shaded(0, 0, 82, 7, trim).box(0, 86, 82, 4, trim)
	for x in range(2, 80, 6): h.box(x, 7, 3, 3, dim(trim))
	h.shaded(27, 22, 28, 38, trim).box(30, 25, 10, 35, "#4f8f8a").box(42, 25, 10, 35, "#4f8f8a")
	for y in range(28, 58, 5): h.box(31, y, 8, 1, "#3a6f6c").box(43, y, 8, 1, "#3a6f6c")
	for x in (7, 63): h.shaded(x, 28, 13, 20, trim).box(x + 2, 30, 9, 16, "#2f3a52").box(x + 6, 30, 1, 16, trim)
	h.shaded(30, 104, 24, 54, trim).box(33, 107, 18, 51, "#8a4a3a").box(41, 107, 2, 51, "#6d3528").box(38, 132, 2, 4, GOLD).box(45, 132, 2, 4, GOLD)
	for x in (6, 60): h.shaded(x, 106, 16, 24, trim).box(x + 2, 108, 12, 20, "#ffe9a8").box(x + 7, 108, 2, 20, trim).box(x + 2, 117, 12, 2, trim)
	for x, y in ((8, 72), (60, 76), (22, 96), (70, 140), (10, 144)): h.box(x, y, 7, 2, dim(c, .12)).box(x + 3, y + 3, 5, 2, dim(c, .12))
	h.outline().save(D + name)

def railway():
	for n in ("shut", "open"):
		d = Art(40, 58); d.shaded(0, 0, 40, 58, "#2f6f86").box(0, 6, 40, 3, GOLD).box(5, 12, 30, 46, "#101626")
		if n == "shut":
			for x in (5, 20): d.shaded(x, 12, 15, 46, "#4a93a8").shaded(x + 3, 17, 9, 14, "#bfe6ee").box(x + (11 if x == 5 else 2), 38, 2, 6, GOLD)
		else: d.box(5, 12, 3, 46, "#4a93a8").box(32, 12, 3, 46, "#4a93a8").box(9, 14, 22, 44, "#ffe9a8").box(9, 14, 22, 3, "#fff8dc")
		d.outline().save(D + f"door_{n}.png")
	c = Art(44, 36)
	for x, y, shirt, hair in ((3, 4, "#7a5cc9", HAIR), (18, 1, "#e0863f", "#8a8794"), (31, 5, "#3f9a78", HAIR), (10, 11, "#d9486f", "#4a3b52"), (25, 12, "#3f7fd0", HAIR)):
		face(c, x, y, hair, -1 if x < 20 else 1); c.shaded(x - 2, y + 8, 12, 12, shirt).box(x - 1, y + 20, 4, 35 - y - 20, "#3a4056").box(x + 5, y + 20, 4, 35 - y - 20, "#3a4056")
	c.box(0, 22, 8, 9, "#a3683f").box(2, 20, 4, 2, "#5a3a28").box(37, 20, 7, 11, "#c2352f").box(39, 18, 3, 2, "#5a3a28").line([(9, 14), (3, 8)], SKIN, 2).outline().save(D + "crowd.png")
	s = Art(20, 18); s.box(7, 0, 6, 3, "#5a3a28").shaded(0, 3, 20, 14, "#a3683f").box(3, 3, 3, 14, "#7a4a2e").box(14, 3, 3, 14, "#7a4a2e").box(8, 7, 5, 4, CREAM).box(9, 8, 3, 1, RED).outline().save(D + "suitcase.png")
	t = Art(34, 34); t.shaded(2, 15, 14, 11, "#7a5cc9").shaded(16, 13, 15, 13, "#a3683f").shaded(6, 5, 13, 10, "#e0863f").shaded(19, 5, 10, 8, "#3f9a78").box(0, 26, 34, 3, "#8794b0").line([(32, 26), (32, 3)], "#8794b0", 2)
	for x in (4, 22): t.oval(x, 27, 7, 7, "#23264a").box(x + 3, 30, 1, 1, CREAM)
	t.outline().save(D + "cart.png")

def wedding():
	d = Art(32, 20)
	for x in (0, 21): d.box(x, 0, 11, 2, "#c3cde0").box(x + 5, 2, 1, 4, "#5c6378")
	d.shaded(8, 5, 16, 7, "#3a4056").line([(5, 6), (9, 8)], "#5c6378", 2).line([(26, 6), (22, 8)], "#5c6378", 2).box(12, 12, 8, 5, "#5c6378").oval(13, 13, 5, 5, "#8fd0f5").box(9, 7, 2, 2, RED).outline().save(D + "drone.png")
	for n in ("sit", "jump"):
		u = Art(32, 36); y = 8 if n == "sit" else 2
		face(u, 12, y, "#8a8794"); u.poly([(10, y + 1), (12, y - 2), (20, y - 2), (22, y + 1), (22, y + 3), (10, y + 3)], "#e0863f").box(20, y - 4, 3, 4, GOLD).box(13, y + 6, 4, 1, "#e8e4da")
		u.shaded(10, y + 8, 12, 12, "#b0355e").box(15, y + 8, 2, 12, GOLD)
		if n == "sit": u.line([(10, 18), (4, 24)], SKIN, 2).line([(21, 18), (28, 24)], SKIN, 2).line([(13, 28), (6, 34)], CREAM, 4).line([(18, 28), (26, 34)], CREAM, 4)
		else: u.line([(10, 12), (3, 3)], SKIN, 2).line([(21, 12), (29, 3)], SKIN, 2).line([(13, 22), (8, 27), (13, 31)], CREAM, 4).line([(18, 22), (24, 27), (19, 31)], CREAM, 4)
		u.outline().save(D + f"uncle_{n}.png")

def office():
	p = Art(20, 26); p.poly([(10, 0), (1, 25), (9, 20)], "#ffffff").poly([(10, 0), (19, 25), (11, 20)], "#d5dde6").poly([(9, 3), (11, 3), (12, 25), (8, 25)], "#aeb8cc").box(4, 19, 3, 1, "#3f7fd0").box(14, 19, 3, 1, "#3f7fd0").outline().save(D + "plane.png")
	j = Art(32, 32); j.oval(0, 0, 32, 32, "#5bbbe0").oval(3, 3, 26, 26, "#9fe0f5").oval(7, 5, 13, 8, "#e8fbff").oval(11, 11, 10, 10, "#3f8fd0").oval(13, 13, 6, 6, CREAM)
	for x, y in ((6, 20), (22, 20), (14, 25), (23, 9)): j.box(x, y, 3, 3, "#dff6ff")
	j.outline().save(D + "jar.png")
	f = Art(22, 18)
	for i, c in enumerate(("#d9a441", "#e8c98a", "#c9865f", "#e8d8a8")): f.shaded(i % 2, i * 4 + 1, 20, 4, c)
	f.box(9, 0, 3, 18, RED).box(7, 7, 7, 3, "#ff8a72").outline().save(D + "files.png")
	g = Art(40, 60); g.shaded(0, 0, 40, 60, "#7f9a94")
	for y in range(6, 56, 9): g.box(4, y, 32, 5, "#a8c4bc").box(4, y + 4, 32, 1, "#5d7a74")
	g.shaded(9, 18, 22, 13, CREAM).box(12, 21, 16, 2, RED).box(12, 25, 11, 2, INK).outline().save(D + "gate.png")

def sheet():
	files = sorted((ROOT / "assets" / D).glob("*.png")); w = Image.new("RGBA", (1100, 620), "#d9b8a0"); x = y = 8; row = 0
	for f in files:
		im = Image.open(f)
		if x + im.width > 1090: x, y, row = 8, y + row + 10, 0
		w.alpha_composite(im, (x, y)); x += im.width + 14; row = max(row, im.height)
	return w

if __name__ == "__main__":
	street(); house("house_a.png", "#d98f6b", "#f3e0c0"); house("house_b.png", "#7fb0a4", "#fbe6c8"); railway(); wedding(); office()
	import sys
	if len(sys.argv) > 1: sheet().save(sys.argv[1])
