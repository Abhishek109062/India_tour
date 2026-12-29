"""Compose the chapter loops and the newer sound effects. Everything is
synthesised here, so there are no samples to license.
Run: python tools/audio/compose.py [music|sfx]     (needs numpy and ffmpeg)

A melody line is a string of eighth notes. Digits are scale degrees, ' raises an
octave, , lowers one, - holds and . rests.
"""
import subprocess, sys, tempfile, wave
from pathlib import Path
import numpy as np

ROOT = Path(__file__).resolve().parents[2]
SR = 32000
rng = np.random.default_rng(1947)

def env(n, a=.005, d=.3):
	t = np.arange(n) / SR
	return np.minimum(1, t / a) * np.exp(-t / d)

def noise(n): return rng.uniform(-1, 1, n)

def lowpass(x, cut):
	k = np.exp(-2 * np.pi * cut / SR); out = np.empty_like(x); y = 0.0
	for i, v in enumerate(x): y = v * (1 - k) + y * k; out[i] = y
	return out

def pluck(f, dur=1.1, bright=.5, buzz=.0):
	"""Karplus-Strong string. buzz imitates the sitar's flat bridge."""
	n = int(SR * dur); p = max(2, int(SR / f)); buf = lowpass(noise(p), 1500 + 7000 * bright)
	out = np.empty(n); prev = 0.0
	for i in range(n):
		v = buf[i % p]; out[i] = v
		buf[i % p] = .4985 * (v + prev); prev = v
	out /= np.abs(out).max() + 1e-9
	if buzz: out = (1 - buzz) * out + buzz * np.tanh(5 * out) * np.sin(2 * np.pi * f * 3 * np.arange(n) / SR) * .6
	return out * np.minimum(1, (n - np.arange(n)) / (SR * .05))

def tone(f, dur, parts, vib=0.0, a=.03, r=.06, breath=0.0):
	n = int(SR * dur); t = np.arange(n) / SR
	ph = 2 * np.pi * f * (t + vib * np.sin(2 * np.pi * 5.4 * t) / 34 * np.minimum(1, t * 4))
	x = sum(g * np.sin(ph * k) for k, g in parts)
	if breath: x += breath * noise(n)
	return x * np.minimum(1, t / a) * np.minimum(1, (n - np.arange(n)) / (SR * r))

HARMONIUM = [(1, .5), (2, .32), (3, .22), (4, .12), (5, .1), (6, .05)]
SHEHNAI = [(1, .3), (2, .42), (3, .4), (4, .25), (5, .16), (6, .1), (7, .06)]
FLUTE = [(1, .8), (2, .16), (3, .05)]
BELL = [(1, .6), (2.76, .3), (5.4, .14)]

def drum(f0, f1, dur, click=.2, ring=.16):
	n = int(SR * dur); t = np.arange(n) / SR
	f = f1 + (f0 - f1) * np.exp(-t * 26)
	return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / ring) + click * noise(n) * np.exp(-t / .006)

KIT = {
	"G": lambda: drum(150, 72, .4, .1, .17) * .95,			# ge, bass side
	"N": lambda: drum(430, 395, .18, .35, .05) * .55,		# na, rim
	"T": lambda: drum(330, 300, .3, .18, .1) * .5,			# tin
	"K": lambda: drum(190, 150, .09, .5, .02) * .45,		# ke, damped
	"D": lambda: drum(170, 62, .5, .3, .2) * 1.15,			# dhol
	"S": lambda: noise(int(SR * .07)) * env(int(SR * .07), .002, .018) * .22,	# shaker
	"C": lambda: sum(np.roll(noise(int(SR * .13)) * env(int(SR * .13), .001, .02), k * 260) for k in range(3)) * .2,
	"Y": lambda: tone(2300, .06, [(1, .3), (1.47, .3)], a=.001) * env(int(SR * .06), .001, .012) * .8,	# typewriter
	"B": lambda: tone(1568, .5, BELL, a=.001) * env(int(SR * .5), .001, .14) * .35,
}

class Track:
	def __init__(self, bpm, root, scale, bars, per_bar=8):
		self.step = 60 / bpm / 2; self.root, self.scale, self.per = root, scale, per_bar
		self.steps = bars * per_bar; self.mix = np.zeros(int(round(self.steps * self.step * SR)))
	def put(self, at, x, g=1.0):
		i = int(at * self.step * SR); idx = (i + np.arange(len(x))) % len(self.mix)	# wraps, so the loop is seamless
		np.add.at(self.mix, idx, x * g)
	def freq(self, deg, octave=0):
		d = deg - 1; n = len(self.scale)
		return self.root * 2 ** ((self.scale[d % n] + 12 * (d // n + octave)) / 12)
	def line(self, text, voice, gain, octave=0):
		text = text.replace(" ", "").replace("|", ""); i = pos = 0; notes = []
		while i < len(text):
			c = text[i]; i += 1
			if c.isdigit():
				o = 0
				while i < len(text) and text[i] in "',": o += 1 if text[i] == "'" else -1; i += 1
				notes.append([pos, int(c), o, 1])
			elif c == "-" and notes: notes[-1][3] += 1
			pos += 1
		if self.steps % pos: raise ValueError(f"line has {pos} steps in a loop of {self.steps}")
		for rep in range(self.steps // pos):
			for at, d, o, ln in notes:
				self.put(rep * pos + at + rng.uniform(0, .02), voice(self.freq(d, o + octave), ln * self.step), gain * rng.uniform(.88, 1.0))
	def beat(self, text, gain=1.0):
		text = text.replace(" ", "").replace("|", "")
		if self.steps % len(text): raise ValueError("beat length")
		for k in range(self.steps):
			c = text[k % len(text)]
			if c in KIT: self.put(k + (.04 if k % 2 else 0), KIT[c](), gain * rng.uniform(.8, 1))
	def drone(self, gain):
		for k in range(0, self.steps, 4):
			f = [self.freq(5, -1), self.root, self.root, self.root / 2][k // 4 % 4]
			self.put(k, pluck(f, 2.4, .35, .25), gain)
	def save(self, name, peak=.72):
		wet = self.mix.copy()
		for d, g in ((.113, .2), (.191, .13), (.307, .08)): wet += np.roll(self.mix, int(d * SR)) * g
		wet = np.tanh(wet / (np.percentile(np.abs(wet), 99.7) + 1e-9) * .9) * peak
		out = ROOT / "assets/music" / f"{name}.ogg"
		with tempfile.TemporaryDirectory() as tmp:
			write(Path(tmp) / "x.wav", wet)
			subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(Path(tmp) / "x.wav"), "-c:a", "libvorbis", "-q:a", "2", str(out)], check=True)
		print(f"{name}: {len(wet)/SR:.1f}s {out.stat().st_size//1024} KB")

def write(path, x):
	with wave.open(str(path), "wb") as w:
		w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR if path.name == "x.wav" else 24000)
		w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())

sitar = lambda f, d: pluck(f, max(.5, d + .5), .75, .3)
santoor = lambda f, d: pluck(f, .8, 1.0) * .8
bass = lambda f, d: pluck(f, max(.35, d), .12) * 1.2
flute = lambda f, d: tone(f, d + .04, FLUTE, .9, .05, .08, .02) * .5
shehnai = lambda f, d: tone(f, d + .02, SHEHNAI, 1.0, .02, .05) * .32
harmonium = lambda f, d: tone(f, d * .9, HARMONIUM, .1, .015, .05) * .3
bell = lambda f, d: tone(f * 2, .7, BELL, a=.001) * env(int(SR * .7), .001, .22) * .4

BHUPALI = [0, 2, 4, 7, 9]; KAFI = [0, 2, 3, 5, 7, 9, 10]; MEGH = [0, 2, 5, 7, 10]
MAJOR = [0, 2, 4, 5, 7, 9, 11]; BHAIRAV = [0, 1, 4, 5, 7, 8, 11]; DHANI = [0, 3, 5, 7, 10]

def music():
	t = Track(104, 220.0, BHUPALI, 16)	# Streets: strolling, slightly smug
	t.drone(.18); t.beat("G.NNK.N. G.NNKKN.", .75); t.beat("..S...S.", .8)
	t.line("1-1.5,-1. 1-1.4,-5,.", bass, .5, -1)
	t.line("3-5-1'-5- 3.2.1--- 2-3-5-3- 2.1.5,--- 3-5-1'-2'- 1'.5.3--- 5.3.2.3. 1-----.."
		"1'-1'.2'.1'. 5-3-5--- 4-4.5.4. 3-2-3--- 5.5.3.5. 1'-5-3-2- 3.2.1.5,. 1-------", sitar, .42)
	t.line("." * 64 + "5---3--- 2---3--- 1---2--- 5,------- 3---5--- 1'---5--- 3---2--- 1-------", flute, .3, 1); t.save("streets")

	t = Track(116, 196.0, DHANI, 16)	# Railway: wheels on the joints, night bass
	t.beat("KS.SKS.S", .9); t.beat("G..G..N. G..GN.N.", .7)
	t.line("1.1.3.1. 1.1.4.3. 5,.5,.1.5,. 4,.4,.5,.1.", bass, .6, -1)
	t.line("........ 1'-5-4-3- ........ 4-3-1--- ........ 5-1'-3'-1'- ........ 5.4.3.1.", sitar, .4)
	t.line("1-------3-------4-------5---4--- 1'-------5-------4---3---1-------", flute, .27, 0); t.save("railway")

	t = Track(122, 233.08, MAJOR, 16)	# Wedding: dhol and shehnai
	t.beat("D.NND.N. D.NNDDN.", .85); t.beat("..C...C.", .9); t.line("1.1.5,.1. 4,.4,.5,.5,.", bass, .55, -1)
	t.line("5-5.6.5. 3-1-3--- 4-4.5.4. 2-7,-2--- 5-5.6.5. 1'-7-6-5- 4.3.2.4. 3-1-1---"
		"1'-1'.2'.1'. 7-5-6--- 6-6.7.6. 5-3-5--- 4-4.5.4. 3-3.4.3. 2.3.4.2. 1-------", shehnai, .5)
	t.line("3.3.3.3. 4.4.2.2.", harmonium, .22); t.save("wedding")

	t = Track(92, 196.0, MAJOR, 16)		# Office: a harmonium that also wants lunch
	t.beat("..Y.Y.YY ..Y.YYB.", .5); t.beat("G...K...", .6); t.line("1...5,... 2...5,...", bass, .7, -1)
	t.line("..3...3. ..4...4.", harmonium, .3)
	t.line("5.5.6.5. 3--.1... 4.4.5.4. 2--.7,... 1.2.3.4. 5-6-5--- 4.3.2.7,. 1---....", santoor, .5); t.save("office")

	t = Track(112, 246.94, BHUPALI, 16)	# Kites: open sky, dholak and bansuri
	t.beat("G.KNG.N. G.KNGNN.", .75); t.beat("S.SSS.SS", .5); t.line("1..1..5,. 4,..4,..5,.", bass, .5, -1)
	t.line("1'---5-3- 5------- 2'---1'-5- 1'------- 3'-2'-1'-5- 3-5-1'--- 5-3-2-3- 1-------"
		"5-5-1'-1'- 2'---1'--- 3'-3'-2'-1'- 5------- 4-5-1'-2'- 1'---5--- 3.5.3.2. 1-------", flute, .55, 0)
	t.line("1.3.5.3. 1.3.5.3. 4,.1.3.1. 5,.2.4.2.", santoor, .27, 1); t.save("patang")

	t = Track(84, 220.0, MEGH, 12)		# Rain: Megh, the monsoon raga
	t.drone(.24); t.beat("G...T..K G..KT...", .6)
	rain = lowpass(noise(len(t.mix)), 2600) * .075; t.mix += rain * (1 + .4 * np.sin(2 * np.pi * np.arange(len(rain)) / len(rain) * 3))
	t.line("1-----2- 3---2--- 4-----3- 2------- 5---4--- 3-2-1--- 4-5-1'--- 5---4--- 3---2-3- 4---3--- 2-3-2-5,- 1-------", flute, .5, 1)
	t.line("1..5,..1. 3..1..5,.", santoor, .3); t.save("baarish")

	t = Track(168, 220.0, MAJOR, 24, 6)	# Mela: a merry-go-round in three
	t.beat("G.N.N.", .7); t.line("1.....5,.....", bass, .7, -1); t.line("..3.3. ..4.4.", harmonium, .34)
	t.line("5---3- 5---3- 6-5-4- 3----- 4---2- 4---2- 5-4-3- 2----- 5---3- 5---1'- 7-6-5- 6----- 4-5-6- 5-3-1- 2---7,- 1-----"
		"1'---7- 6----- 6---5- 4----- 5---4- 3---5- 4-3-2- 1-----", bell, .5)
	t.line("1-----3-----4-----5-----", harmonium, .16, 1); t.save("mela")

	t = Track(132, 207.65, MAJOR, 16)	# The film set: a retro title song that is far too pleased with itself
	t.beat("D.N.G.N. D.NND.N.", .8); t.beat("S.S.S.S.", .5); t.beat("........ ......CC", .5)
	t.line("1.1.5,.5,. 6,.6,.3,.3,. 4,.4,.1.1. 5,.5,.7,.7,.", bass, .7, -1)
	t.line("5---3-5- 1'-----7- 6---5-3- 5------- 4---3-4- 6-----5- 4---3-2- 3-------"
		"5---3-5- 1'-----2'- 3'---2'-1'- 6------- 4-5-6-1'- 7-6-5-4- 3---2-7,- 1-------", shehnai, .42)
	t.line("..5.5... ..6.6... ..4.4... ..5.5...", harmonium, .22, 1); t.save("filmy")

def fit(x, peak=.8): return x / (np.abs(x).max() + 1e-9) * peak

def sweep(f0, f1, dur, shape=1.0):
	n = int(SR * dur); t = np.linspace(0, 1, n) ** shape
	return np.sin(2 * np.pi * np.cumsum(f0 + (f1 - f0) * t) / SR)

def hiss(dur, cut, a, d):
	n = int(SR * dur); return lowpass(noise(n), cut) * env(n, a, d)

def join(*parts):
	n = max(int(at * SR) + len(x) for at, x in parts); out = np.zeros(n)
	for at, x in parts: i = int(at * SR); out[i:i+len(x)] += x
	return out

def effects():
	S = {}
	S["kite_open"] = join((0, hiss(.28, 2400, .02, .08) * 2.4), (.05, hiss(.1, 900, .004, .03) * 3), (.12, hiss(.12, 700, .004, .03) * 2))
	S["gust"] = join((0, hiss(.85, 700, .22, .25) * 4), (.1, hiss(.6, 1500, .2, .15)))
	S["papad"] = join(*[(.028 * k, hiss(.05, 6500, .001, .009) * (1.2 - .13 * k)) for k in range(7)])
	S["cooker"] = join((0, (sweep(1900, 2350, .8, .4) * .5 + hiss(.8, 9000, .01, .9) * .9) * np.interp(np.arange(int(.8 * SR)), [0, 900, .55 * SR, .8 * SR], [0, 1, 1, 0])))
	S["monkey"] = join(*[(.13 * k, sweep(620 + 90 * k, 1250 + 60 * k, .1, .6) * env(int(.1 * SR), .008, .06)) for k in range(4)])
	S["thunder"] = join((0, hiss(.12, 7000, .001, .03) * 1.3), (.03, hiss(.9, 240, .02, .35) * 9))
	S["splash"] = join((0, hiss(.4, 3800, .004, .09) * 2), (.05, sweep(420, 140, .16) * env(int(.16 * SR), .01, .06) * .7), (.14, sweep(700, 1100, .06) * env(int(.06 * SR), .01, .03) * .3))
	S["paddle"] = join((0, hiss(.2, 1800, .02, .05) * 2.2), (.04, sweep(330, 560, .1) * env(int(.1 * SR), .01, .04) * .5))
	S["flip"] = join((0, sweep(240, 1050, .3, 1.6) * env(int(.3 * SR), .02, .2) * .6), (0, sweep(362, 1575, .3, 1.6) * env(int(.3 * SR), .02, .2) * .3))
	S["pop"] = join((0, hiss(.09, 7000, .0005, .012) * 1.6), (0, sweep(900, 180, .08) * env(int(.08 * SR), .001, .025)))
	S["slurp"] = join((0, sweep(300, 900, .34, 2) * env(int(.34 * SR), .06, .3) * np.sign(np.sin(np.arange(int(.34 * SR)) * 2 * np.pi * 34 / SR) + .4) * .4 + hiss(.34, 3000, .05, .2) * .8), (.42, tone(1175, .3, BELL, a=.002) * env(int(.3 * SR), .002, .1) * .7), (.5, tone(1568, .4, BELL, a=.002) * env(int(.4 * SR), .002, .14) * .7))
	S["bark"] = join(*[(at, (sweep(520, 260, .11) + .6 * sweep(1040, 500, .11) + hiss(.11, 2500, .003, .04)) * env(int(.11 * SR), .004, .05)) for at in (0, .19)])
	S["flutter"] = join(*[(.045 * k, hiss(.05, 1700, .006, .014) * (1.4 - .1 * k)) for k in range(9)])
	S["medal"] = join(*[(.075 * k, tone(f, .45, BELL, a=.001) * env(int(.45 * SR), .001, .13)) for k, f in enumerate((1047, 1319, 1568, 2093))])
	S["wah"] = join((0, tone(330, .5, HARMONIUM, .4, .03, .1) * np.interp(np.arange(int(.5 * SR)), [0, .2 * SR, .5 * SR], [.3, 1, .2])), (.16, tone(247, .55, HARMONIUM, .8, .03, .2)))
	S["drip"] = sweep(600, 1500, .07, .5) * env(int(.07 * SR), .004, .03)
	S["clap"] = join((0, hiss(.05, 5200, .0004, .008) * 2.2), (0, sweep(980, 420, .09) * env(int(.09 * SR), .0005, .02) * .9), (.045, hiss(.12, 1600, .001, .03) * 1.1))
	S["rewind"] = join(*[(.05 * k, sweep(700 + 130 * k, 1500 + 150 * k, .06, .5) * env(int(.06 * SR), .004, .03) * .5) for k in range(11)], (0, hiss(.62, 4200, .2, .5) * .35))
	for name, x in S.items():
		x = fit(x); x = np.interp(np.arange(0, len(x), SR / 24000), np.arange(len(x)), x)
		write(ROOT / "assets/sounds" / f"{name}.wav", x); print(f"{name}: {len(x)/24000:.2f}s")

if __name__ == "__main__":
	what = sys.argv[1] if len(sys.argv) > 1 else "all"
	if what in ("all", "sfx"): effects()
	if what in ("all", "music"): music()
