"""Edit the existing takes into movement and breakage cues. No synthesis or external calls."""
import numpy as np
from scipy import signal


def shape_bank(clips, rate):
    source = clips.copy()

    def samples(ms):
        return round(ms * rate / 1000)

    def cut(key, start, end, speed, low, high, fade=8):
        audio = source[key][samples(start):samples(end)]
        if speed != 1:
            audio = signal.resample(audio, round(len(audio) / speed))
        filt = signal.butter(2, [low, high], fs=rate, btype="bandpass", output="sos")
        audio = signal.sosfilt(filt, audio)
        n = min(len(audio) // 3, samples(fade))
        audio[:12] *= np.linspace(0, 1, 12)
        audio[-n:] *= np.linspace(1, 0, n)**2
        return audio / np.max(np.abs(audio))

    def mix(key, length, db, layers):
        out = np.zeros(samples(length))
        for offset, gain, audio in layers:
            i = samples(offset)
            n = min(len(audio), len(out) - i)
            out[i:i+n] += audio[:n] * 10**(gain / 20)
        out[-384:] *= np.linspace(1, 0, 384)**2
        out = np.tanh(out * 1.35)
        out *= min(.76 / np.abs(out).max(), 10**(db / 20) / np.sqrt(np.mean(out**2)))
        clips[key] = out

    # A sole leaving the ground with a short, upward sweep of fabric and air.
    # Slide the filter up through broadband air instead of playing a fixed note.
    air = cut("spray", 178, 550, 1, 150, 5800)
    t = np.arange(samples(188)) / rate
    breeze = np.zeros_like(t)
    for i, centre in enumerate([460, 680, 1020, 1600, 2420]):
        b, a = signal.iirpeak(centre, 2.1, fs=rate)
        band = signal.lfilter(b, a, air)[:len(t)]
        breeze += band / max(abs(band)) * np.exp(-((t-.012-.027*i)/.032)**2)
    breeze *= np.interp(t, [0, .033, .087, .145, .187], [0, .90, .77, .26, 0])
    mix("leap", 192, -19, [
        (0, -7, cut("walk_b", 0, 72, 1.17, 200, 3600)),
        (2, -8, cut("swing", 23, 152, 1.13, 180, 1500, 32)),
        (2, 0, breeze / max(abs(breeze))),
    ])

    # Stone fractures once, drops in two pieces, then sheds smaller grit.
    # Windows and offsets are fixed so the same source bank always renders identically.
    stones = [
        (0, -3, cut("crack", 0, 108, .89, 165, 4600)),
        (8, -4, cut("shunt", 7, 110, .62, 230, 3700)),
        (32, -5, cut("landing", 0, 153, .61, 82, 730, 45)),
        (39, -10, cut("roll", 128, 405, .87, 105, 880, 112)),
        (87, -5, cut("wood_b", 0, 128, .80, 115, 650, 28)),
        (130, -9, cut("crack", 25, 111, .55, 190, 3000)),
    ]
    for i, delay in enumerate([19, 45, 64, 91, 110, 155, 201, 233, 284, 311, 358, 412, 477]):
        start = [17, 63, 144, 204, 309, 336][i % 6]
        pebble = cut("shutter", start, start + 27, [.57, .48, .91, .74, 1.08][i % 5], 380, 3700)
        stones.append((delay, -6 - i * .51, pebble))
    mix("pothole_open", 525, -21, stones)
    scrape = cut("roll", 155, 411, 1.49, 150, 2300, 36)
    mix("pothole_shift", 170, -22, [
        (0, 0, scrape),
        (0, -6, cut("shutter", 301, 427, .78, 640, 2900, 32)),
    ])

    # Give the sole a lower, softer follow-through than the takeoff.
    mix("landing", 204, -20, [
        (0, 0, cut("landing", 0, 155, .86, 92, 1950, 25)),
        (23, -5, cut("walk_a", 0, 117, .86, 170, 3100)),
        (6, -10, cut("swing", 15, 141, .84, 90, 710, 22)),
    ])
    # Preserve the warning rhythm, tame piercing high bands and give small speakers
    # some midrange on deep impacts. These trims happen before Godot's live levels.
    mix("skid", 226, -22, [
        (0, 0, cut("skid", 2, 171, .8, 250, 1900, 55)),
        (8, -6, cut("spray", 224, 401, .86, 500, 2850, 80)),
    ])
    mix("mirror_warp", 385, -21, [
        (0, 0, cut("sweep", 52, 386, .9, 285, 3200, 56)[::-1]),
        (34, -8, cut("mirror_warp", 91, 309, .64, 460, 4100, 60)),
    ])
    mix("shadow", 412, -20, [
        (0, 0, cut("shadow", 0, 410, 1, 70, 750)),
        (0, -5, cut("shadow", 0, 410, 2.01, 135, 670)),
        (42, -8, cut("swing", 5, 258, .8, 130, 1250, 92)),
    ])
    for key, high in [("walk_a", 3200), ("walk_b", 3200), ("spray", 3500),
                      ("zap", 4250), ("shutter_clank", 4650), ("crack", 4700)]:
        sos = signal.butter(2, high, fs=rate, btype="lowpass", output="sos")
        clips[key] = signal.sosfilt(sos, source[key])
        clips[key][-32:] *= np.linspace(1, 0, 32)
