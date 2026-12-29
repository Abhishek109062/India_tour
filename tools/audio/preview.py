"""Sequence a listening sample using the live bank and GameSound's level trims."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
import re
import numpy as np
import soundfile as sf
from scipy.signal import resample

ROOT = Path(__file__).resolve().parents[2]
GAME_SOUND = (ROOT / "scripts/game_sound.gd").read_text()
TRIMS = dict(re.findall(r'"([a-z_]+)"\s*:\s*(-?[0-9.]+)', GAME_SOUND.split("const TRIM :=")[1].split("}")[0]))
RATE = 24000
# Time, key, in-game gain, optional pitch. Three short scenes, no music bed.
EVENTS = [
    (0, "tap", -8), (.23, "walk_a", -9), (.48, "walk_b", -9), (.73, "walk_a", -9),
    (.91, "leap", -8), (1.12, "pothole_open", -6), (1.86, "landing", -6),
    (1.94, "spray", -6), (2.22, "ouch", -4), (2.87, "retry", -8),
    (3.22, "walk_b", -9), (3.46, "leap", -8), (3.70, "ticket", -3), (4.20, "landing", -7),
    (4.68, "station_chime", -5), (5.36, "metal_a", -9), (5.61, "metal_b", -9),
    (5.85, "shunt", -5), (6.15, "leap", -8), (6.27, "sweep", -7), (6.89, "landing", -7),
    (6.90, "wood_a", -12), (7.24, "crack", -5), (7.65, "tt_whistle", -4),
    (8.42, "wood_a", -9), (8.67, "wood_b", -9), (8.89, "dhol", -5, .96),
    (9.33, "ticket", -4), (10.10, "landing", -5), (10.10, "wood_a", -12),
    (10.55, "leap", -8), (10.68, "camera", -5), (11.14, "camera", -5),
    (11.34, "landing", -7), (11.79, "victory", -3),
]

def render(events, seconds, bank):
    mix = np.zeros(round(seconds * RATE))
    for t, key, db, *pitch in events:
        clip, rate = sf.read(bank / (key + ".wav"))
        length = round(len(clip) * RATE / rate / (pitch[0] if pitch else 1))
        if length != len(clip):
            clip = resample(clip, length)
        first = round(t * RATE)
        gain = min(0, db + float(TRIMS.get(key, 0)))
        mix[first:first + length] += clip * 10**(gain / 20)
    return mix


if __name__ == "__main__":
    bank = ROOT / "assets/sounds"
    mix = render(EVENTS, 13, bank)
    out = ROOT / "builds/sound-preview"
    out.mkdir(parents=True, exist_ok=True)
    (out / ".gdignore").touch()
    mix *= .88 / np.max(np.abs(mix))
    sf.write(out / "India-Hard-Mode-SFX.wav", mix, RATE, subtype="PCM_16")
    sf.write(out / "India-Hard-Mode-SFX.mp3", mix, RATE, compression_level=.1)
    with ZipFile(out / "India-Hard-Mode-ElevenLabs-SFX.zip", "w", ZIP_DEFLATED) as archive:
        for path in sorted(bank.glob("*.wav")):
            archive.write(path, path.name)
