"""Tiny pixel-art kit. Draw small, get an automatic ink outline, export at 3x
so every prop shares the runner's pixel size."""
from pathlib import Path
from PIL import Image, ImageDraw
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
INK = "#1b2033"
SCALE = 3

def rgb(h): return tuple(int(h[i:i+2], 16) for i in (1, 3, 5))
def mix(a, b, t): return "#%02x%02x%02x" % tuple(round(x + (y - x) * t) for x, y in zip(rgb(a), rgb(b)))
def lit(c, t=.35): return mix(c, "#fff6d8", t)
def dim(c, t=.3): return mix(c, "#2a2145", t)

class Art:
	def __init__(self, w, h):
		self.im = Image.new("RGBA", (w, h)); self.d = ImageDraw.Draw(self.im); self.w, self.h = w, h
	def box(self, x, y, w, h, c): self.d.rectangle((x, y, x + w - 1, y + h - 1), fill=c); return self
	def oval(self, x, y, w, h, c): self.d.ellipse((x, y, x + w - 1, y + h - 1), fill=c); return self
	def poly(self, pts, c): self.d.polygon(pts, fill=c); return self
	def line(self, pts, c, w=1): self.d.line(pts, fill=c, width=w); return self
	def dots(self, pts, c):
		for p in pts: self.d.point(p, fill=c)
		return self
	def shaded(self, x, y, w, h, c):
		"""A box with a lit top left and a dim lower right edge."""
		self.box(x, y, w, h, c).box(x, y, w, 1, lit(c)).box(x, y, 1, h, lit(c, .2)).box(x, y + h - 1, w, 1, dim(c)).box(x + w - 1, y, 1, h, dim(c, .2)); return self
	def outline(self, c=INK):
		a = np.array(self.im); on = np.pad(a[..., 3] > 0, 1); edge = np.zeros_like(on)
		for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)): edge |= np.roll(on, (dy, dx), (0, 1))
		edge &= ~on
		out = np.zeros((*on.shape, 4), np.uint8); out[1:-1, 1:-1] = a; out[edge] = (*rgb(c), 255)
		self.im = Image.fromarray(out); self.d = ImageDraw.Draw(self.im); return self
	def save(self, path, scale=SCALE):
		p = ROOT / "assets" / path; p.parent.mkdir(parents=True, exist_ok=True)
		self.im.resize((self.im.width * scale, self.im.height * scale), 0).save(p, optimize=True); return self
