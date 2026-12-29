"""Master downloaded ElevenLabs Sound Effects files for Godot, entirely offline.

Use a directory of WAV or MP3 exports named after cues in elevenlabs.tsv.
Requires numpy, scipy and soundfile. The default run stages a listening reel.
--install requires a complete reviewed set, and backs up the previous mix.
"""
import argparse
import csv
import datetime
import math
from pathlib import Path
import re
import shutil

import numpy as np
from scipy import signal
import soundfile as sf
from foley import shape_bank

ROOT = Path(__file__).resolve().parents[2]
LIVE = ROOT / "assets/sounds"
WORK = ROOT / "builds/sound-sources/elevenlabs"
RATE = 24000


def master(path, spec):
    samples, rate = sf.read(path, always_2d=True)
    audio = samples.mean(axis=1)
    if not len(audio) or not np.isfinite(audio).all():
        raise ValueError(f"{path.name}: invalid audio")
    divisor = math.gcd(RATE, rate)
    audio = signal.resample_poly(audio, RATE // divisor, rate // divisor)
    # Remove inaudible rumble and soften the top end on small phone speakers.
    sos = signal.butter(2, [85, 9800], btype="bandpass", fs=RATE, output="sos")
    audio = signal.sosfilt(sos, audio)
    peak = np.abs(audio).max()
    if peak < .001:
        raise ValueError(f"{path.name}: silent or too faint")
    # Target the impact, skipping quiet handling noise on the way in.
    threshold = {"landing": .20, "wood_b": .11, "camera": .12, "swing": .12,
                 "mirror_warp": .12, "ticket": .09}.get(spec["cue"], .045)
    hits = np.flatnonzero(np.abs(audio) >= threshold * peak)
    start = max(0, hits[0] - int(.002 * RATE))
    end = min(hits[-1] + int(.032 * RATE), start + int(spec["max_ms"]) * RATE // 1000)
    audio = audio[start:end].copy()
    if not .045 * RATE < len(audio) < RATE:
        raise ValueError(f"{path.name}: check timing")
    if np.abs(audio).max() < .4 * peak:
        raise ValueError(f"{path.name}: main transient would be cut, trim source first")
    fade = min(len(audio) // 4, int(.038 * RATE))
    audio[:12] *= np.linspace(0, 1, 12)
    audio[-fade:] *= np.linspace(1, 0, fade)**2
    rms = np.sqrt(np.mean(audio**2))
    target = 10**(float(spec["rms_db"]) / 20)
    if rms < .0001:
        raise ValueError(f"{path.name}: no usable signal")
    audio *= min(.70 / np.abs(audio).max(), target / rms)
    return audio


def game_mix(clips, specs):
    """Layer short attacks and tails from the selected ElevenLabs takes."""
    def blend(key, *parts):
        combined = np.zeros(int(specs[key]["max_ms"]) * RATE // 1000)
        for source, speed, delay_ms, gain in parts:
            clip = clips[source]
            if speed != 1:
                clip = signal.resample(clip, round(len(clip) / speed))
            offset = delay_ms * RATE // 1000
            length = min(len(combined) - offset, len(clip))
            combined[offset:offset + length] += clip[:length] * 10**(gain / 20)
        combined[-480:] *= np.linspace(1, 0, 480)**2
        combined[:12] *= np.linspace(0, 1, 12)
        combined = np.tanh(combined * 1.6)
        target = 10**(float(specs[key]["rms_db"]) / 20)
        clips[key] = combined * min(.70 / np.abs(combined).max(), target / np.sqrt(np.mean(combined**2)))

    # The menu take was almost silent. Use a tight wooden click instead.
    blend("tap", ("wood_a", 1.62, 0, 0), ("pothole_open", 1.82, 0, -12))
    blend("landing", ("landing", .91, 0, 0), ("walk_b", .81, 16, -6), ("wood_b", .78, 3, -7))
    blend("ticket", ("ticket", 1.03, 0, 0), ("station_chime", 1.52, 112, -3))
    blend("ouch", ("ouch", .82, 0, 0), ("slap_thud", .85, 0, -7))
    blend("dhol", ("dhol", 1, 0, 0), ("shadow", 1.65, 0, -7))
    for side in ("a", "b"):
        step = "walk_" + side
        blend("metal_" + side, ("metal_" + side, 1.23, 0, -3), (step, .9, 2, -1))
        blend("wood_" + side, ("wood_" + side, 1, 0, 0), (step, .89, 1, -6))
        blend(step, (step, .89, 0, 0), ("landing", 1.32, 2, -8))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("exports", type=Path)
    parser.add_argument("--install", action="store_true")
    args = parser.parse_args()
    with Path(__file__).with_name("elevenlabs.tsv").open() as source:
        specs = {row["cue"]: row for row in csv.DictReader(source, delimiter="\t")}
    keys = set(re.findall(r"assets/sounds/(\w+)\.wav", (ROOT / "scripts/game_fx.gd").read_text()))
    if set(specs) | {"pothole_shift"} != keys:
        parser.error("The cue list and the Godot sound bank disagree")
    takes = {}
    for path in args.exports.iterdir():
        if path.stem in specs and path.suffix.lower() in (".mp3", ".wav"):
            if path.stem in takes:
                parser.error(f"Select just one take for {path.stem}")
            takes[path.stem] = path
    if not takes:
        parser.error("No matching exports")
    missing = set(specs) - set(takes)
    if args.install and missing:
        parser.error("Missing " + ", ".join(sorted(missing)))
    clips = {name: master(takes[name], spec) for name, spec in specs.items()
             if name in takes and name != "tap"}
    if not missing:
        game_mix(clips, specs)
        shape_bank(clips, RATE)
    elif "tap" in takes:
        clips["tap"] = master(takes["tap"], specs["tap"])
    stage = WORK / "staged"
    stage.mkdir(parents=True, exist_ok=True)
    reel = []
    for name in [*specs, "pothole_shift"]:
        if name not in clips:
            continue
        clip = clips[name]
        sf.write(stage / (name + ".wav"), clip, RATE, subtype="PCM_16")
        reel.extend([clip, np.zeros(int(.22 * RATE))])
    sf.write(stage / "audition.wav", np.concatenate(reel), RATE, subtype="PCM_16")
    print(f"Prepared {len(clips)} of {len(keys)}. Listen at {stage / 'audition.wav'}")
    if args.install:
        backup = WORK / datetime.datetime.now().strftime("backup-%Y%m%d-%H%M%S-%f")
        backup.mkdir()
        for name in clips:
            dest = LIVE / (name + ".wav")
            if dest.exists():
                shutil.copy2(dest, backup / dest.name)
        for name in clips:
            shutil.copyfile(stage / (name + ".wav"), LIVE / (name + ".wav"))
        print(f"Installed {len(clips)} clips. Previous files at {backup}")


if __name__ == "__main__":
    main()
