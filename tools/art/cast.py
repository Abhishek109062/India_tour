"""Build the playable cast from the original runner sheet.

Every character keeps the runner's exact frames, so player.gd uses one set of
source rectangles for all of them. Clothes are recoloured through masks and
headgear is painted in 3 px blocks, the sheet's native pixel size, anchored to
the head in each frame.   Run: python tools/art/cast.py
"""
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SHEET = ROOT / "assets/references/generated-street-spritesheet.png"
OUT = ROOT / "assets/characters/cast"
FRAMES = [(75,76,94,144),(440,76,102,144),(620,76,116,132),(820,76,90,144),(1002,76,114,144),
	(1184,76,114,141),(1364,76,120,132),(314,308,110,142),(546,292,122,129),(771,328,120,141),(1003,299,136,183)]
INK = (15, 17, 24)
U = 3

def rgb(h): return tuple(int(h[i:i+2], 16) for i in (1, 3, 5))

def erode(mask, n):
	for _ in range(n):
		m = mask.copy()
		m[1:] &= mask[:-1]; m[:-1] &= mask[1:]; m[:, 1:] &= mask[:, :-1]; m[:, :-1] &= mask[:, 1:]
		mask = m
	return mask

def tint(px, mask, colour, ref):
	"""Keep the painted shading while moving the base colour."""
	shade = px[mask][:, :3].astype(float).mean(1, keepdims=True) / ref
	px[mask, :3] = np.clip(np.array(colour) * np.clip(shade, .78, 1.18), 0, 255)

class Head:
	"""Paint blocks relative to the top left of the hair."""
	def __init__(self, px, x, y): self.px, self.x, self.y = px, x, y
	def box(self, x, y, w, h, c):
		x, y = self.x + x * U, self.y + y * U
		x0, y0 = max(0, x), max(0, y)
		self.px[y0:max(0, y + h * U), x0:max(0, x + w * U)] = (*c, 255)
	def framed(self, x, y, w, h, c):
		self.box(x-1, y-1, w+2, h+2, INK); self.box(x, y, w, h, c)

def turban(h, main, light, plume=None):
	h.framed(7, -3, 13, 4, main); h.framed(4, -1, 20, 5, main); h.framed(1, 3, 25, 6, main)
	h.box(7, -2, 13, 2, main); h.box(4, 1, 20, 3, main)
	h.box(8, -2, 8, 1, light); h.box(5, 1, 16, 1, light); h.box(1, 5, 25, 1, light); h.box(6, 7, 15, 1, light)
	if plume:
		h.framed(18, -7, 3, 8, plume); h.framed(17, 1, 5, 5, rgb("#ffd34d")); h.box(18, 2, 3, 3, rgb("#ec3f55"))

def topi(h, c, shade):
	h.framed(4, -2, 20, 7, c); h.box(4, 3, 20, 2, shade); h.box(6, -1, 12, 1, (255, 255, 255))

def helmet(h, c, trim):
	h.framed(4, -2, 19, 3, c); h.framed(1, 1, 25, 7, c); h.box(5, -1, 10, 1, trim)
	h.framed(20, 6, 11, 2, c)
	for y in (12, 15, 18): h.box(17, y, 9, 1, rgb("#c9d3dc"))
	h.box(26, 9, 1, 10, rgb("#c9d3dc"))

def cap_glasses(h, lens):
	h.box(8, 11, 17, 1, INK); h.box(14, 10, 6, 6, INK); h.box(20, 10, 5, 6, INK)
	h.box(15, 11, 4, 4, lens); h.box(21, 11, 3, 4, lens)
	h.box(17, 12, 1, 3, INK); h.box(22, 12, 1, 3, INK); h.box(15, 11, 1, 1, (240, 250, 255))

def braid(h, c, ribbon):
	h.framed(-3, 9, 5, 17, c); h.framed(-3, 20, 5, 3, ribbon); h.framed(-2, 25, 3, 4, c)

def bindi(h, c): h.box(19, 8, 2, 2, c)
def moustache(h, c): h.box(15, 16, 9, 2, c); h.box(14, 15, 2, 2, c); h.box(23, 15, 2, 2, c)
def bun(h, c, flower):
	h.framed(-4, 3, 6, 7, c); h.box(-4, 2, 5, 2, flower)

CAST = {
	"didi": dict(shirt="#ef4f8b", legs="#7a2f77", kurta=True, extra=lambda h: (braid(h, rgb("#1b1622"), rgb("#ffca42")), bindi(h, rgb("#e0303c")), h.box(9, 16, 2, 3, rgb("#ffca42")))),
	"chaiwala": dict(shirt="#f3efe2", legs="#4d7a86", extra=lambda h: (turban(h, rgb("#d8443c"), rgb("#ff8a5c")), moustache(h, INK))),
	"dabbawala": dict(shirt="#fbf6e6", legs="#e8dfc8", kurta=True, extra=lambda h: (topi(h, rgb("#fffaf0"), rgb("#cfd6dd")), moustache(h, rgb("#3a2a24")))),
	"dulha": dict(shirt="#f0b63c", legs="#fff1cf", kurta=True, extra=lambda h: turban(h, rgb("#d42c50"), rgb("#ff9f43"), rgb("#fff5d6"))),
	"babuji": dict(shirt="#9cc7ae", legs="#6d5a47", hair="#b9bec4", extra=lambda h: (cap_glasses(h, rgb("#7fb7d6")), moustache(h, rgb("#a4a9ae")))),
	"cricketer": dict(shirt="#1f6fe0", legs="#1f6fe0", stripe="#ff9933", extra=lambda h: helmet(h, rgb("#1d4fb4"), rgb("#ff9933"))),
	"nani": dict(shirt="#a987d8", legs="#efe6ff", kurta=True, hair="#e4e4ea", extra=lambda h: (bun(h, rgb("#e4e4ea"), rgb("#ff9f43")), cap_glasses(h, rgb("#d9eef7")), bindi(h, rgb("#e0303c")))),
	"superstar": dict(shirt="#2b2d3d", legs="#d23b3b", stripe="#e9c34a", extra=lambda h: (h.box(7, 11, 18, 1, INK), h.box(13, 10, 7, 5, INK), h.box(20, 10, 5, 5, INK), h.box(15, 11, 3, 1, rgb("#ffb84d")), moustache(h, INK), h.framed(5, 21, 15, 3, rgb("#e2314a")))),
	"director": dict(shirt="#e9e2d0", legs="#6b5a4a", stripe="#b23b3b", extra=lambda h: (h.framed(3, -2, 21, 6, rgb("#b23b3b")), h.box(12, -4, 3, 2, INK), h.box(5, -1, 12, 1, rgb("#e0675c")), cap_glasses(h, rgb("#40506e")), h.box(16, 17, 6, 3, rgb("#2a211d")), h.framed(5, 21, 16, 3, rgb("#ffb347")))),
	"hawaldar": dict(shirt="#b89a5e", legs="#b89a5e", stripe="#6b3f24", extra=lambda h: (h.framed(3, -2, 21, 5, rgb("#9c7f45")), h.box(3, 2, 21, 2, rgb("#7a2f2a")), h.framed(18, 4, 11, 2, rgb("#3a2a24")), h.box(12, -2, 4, 4, rgb("#ffd34d")), moustache(h, INK), h.box(13, 17, 12, 1, INK))),
	"bhoot": dict(shirt="#cfeeff", legs="#a9d5f2", hair="#eafaff", skin="#e6f8ff", extra=lambda h: (h.box(14, 11, 4, 5, rgb("#3a1d5c")), h.box(20, 11, 3, 5, rgb("#3a1d5c")), h.box(16, 17, 6, 3, rgb("#7b2d6b")))),
}

def build(spec):
	src = np.array(Image.open(SHEET).convert("RGBA"))
	out = np.zeros((500, src.shape[1], 4), np.uint8)
	for fx, fy, w, hgt in FRAMES:
		# The painted glow behind the concept sheet is semi-transparent. Leave it out.
		px = src[fy:fy+hgt, fx:fx+w].copy()
		solid = px[..., 3] > 150
		if fy == 299: solid[:40] &= px[:40, :, 0] < 90
		px[~solid] = 0
		rows, cols = np.where(solid & (px[..., :3].max(2) < 90))
		top = 58 if fy == 299 else rows.min()
		if fy == 299:
			dark = solid & (px[..., :3].max(2) < 60); top = np.where(dark[45:].any(1))[0][0] + 45
		band = np.where(solid[top:top+30].any(0))[0]
		hx = band.max() - 83
		r, g, b = (px[..., i].astype(int) for i in range(3))
		yy, xx = np.mgrid[0:hgt, 0:w]
		shirt = solid & (b > r + 60)
		skin = solid & (r > 120) & (r > b + 40)
		waist = np.where(shirt.any(1))[0].max()
		legs = solid & (yy > waist) & (b > r + 9) & (b > 38) & ~shirt
		inner = erode(solid, 4)
		face = (xx > hx + 34) & (xx < hx + 80) & (yy > top + 27) & (yy < top + 62)
		hair = inner & (px[..., :3].max(2) < 60) & (yy < top + 56) & ~face
		if "hair" in spec: tint(px, hair, rgb(spec["hair"]), max(1, px[hair][:, :3].mean()))
		if "skin" in spec: tint(px, skin, rgb(spec["skin"]), px[skin][:, :3].mean())
		ref = px[shirt][:, :3].mean()
		if legs.any(): tint(px, legs, rgb(spec["legs"]), px[legs][:, :3].mean())
		if spec.get("kurta"):
			hem = legs & (yy < waist + 20)
			px[hem, :3] = np.array(rgb(spec["shirt"])) * .9
			edge = legs & (yy >= waist + 17) & (yy < waist + 20)
			px[edge, :3] = rgb("#ffca42")
		tint(px, shirt, rgb(spec["shirt"]), ref)
		if "stripe" in spec:
			band = shirt & (yy > waist - 13) & (yy < waist - 6)
			px[band, :3] = rgb(spec["stripe"])
		canvas = np.zeros((hgt + 60, w + 60, 4), np.uint8); canvas[30:30+hgt, 30:30+w] = px
		spec["extra"](Head(canvas, hx + 30, top + 30))
		dst = out[max(0, fy-30):fy+hgt+30, fx-30:fx+w+30]
		cut = canvas[max(0, 30-fy):][:dst.shape[0]]
		on = cut[:dst.shape[0], :dst.shape[1], 3] > 0
		dst[on] = cut[:dst.shape[0], :dst.shape[1]][on]
	return Image.fromarray(out)

if __name__ == "__main__":
	OUT.mkdir(parents=True, exist_ok=True)
	for name, spec in CAST.items():
		build(spec).save(OUT / f"{name}.png", optimize=True)
		print("built", name)
