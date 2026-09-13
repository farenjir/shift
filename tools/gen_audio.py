#!/usr/bin/env python3
"""Write tiny original PCM waveforms into audio/. No third-party samples."""

from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "audio"
RATE = 22050


def write_wav(name: str, samples: list[float], loop: bool = False) -> None:
    ROOT.mkdir(parents=True, exist_ok=True)
    path = ROOT / name
    with wave.open(str(path), "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(RATE)
        frames = b"".join(
            struct.pack("<h", max(-32767, min(32767, int(s * 32767)))) for s in samples
        )
        wf.writeframes(frames)


def burst(freq: float, dur: float, vol: float, noise: float) -> list[float]:
    n = int(dur * RATE)
    out = []
    for i in range(n):
        t = i / RATE
        env = math.exp(-t * 28.0)
        s = math.sin(2 * math.pi * freq * t) * (1.0 - noise)
        s += (random.random() * 2 - 1) * noise
        out.append(s * env * vol)
    return out


def boom() -> list[float]:
    n = int(0.32 * RATE)
    out = []
    for i in range(n):
        t = i / RATE
        env = math.exp(-t * 10.0)
        s = math.sin(2 * math.pi * (90 + t * 40) * t) * 0.55
        s += math.sin(2 * math.pi * 48 * t) * 0.35
        s += (random.random() * 2 - 1) * 0.45 * math.exp(-t * 16)
        out.append(max(-1.0, min(1.0, s * env * 0.85)))
    return out


def tone_loop(freqs: list[float], seconds: float, vol: float, dirty: bool) -> list[float]:
    n = int(seconds * RATE)
    out = []
    for i in range(n):
        t = i / RATE
        s = sum(math.sin(2 * math.pi * f * t) * a for f, a in freqs)
        if dirty:
            s += (random.random() * 2 - 1) * 0.04
        out.append(s * vol)
    return out


def main() -> None:
    random.seed(13)
    write_wav("pistol_fire.wav", burst(1800, 0.09, 0.42, 0.35))
    write_wav("shotgun_fire.wav", boom())
    write_wav("nailer_fire.wav", burst(2400, 0.05, 0.28, 0.15))
    write_wav("dry_fire.wav", burst(900, 0.04, 0.25, 0.8))
    write_wav("player_hurt.wav", burst(140, 0.18, 0.5, 0.2))
    write_wav(
        "player_death.wav",
        [
            math.sin(2 * math.pi * (220 - (i / RATE) * 180) * (i / RATE))
            * math.exp(-(i / RATE) * 3.2)
            * 0.55
            for i in range(int(0.7 * RATE))
        ],
    )
    write_wav("stain.wav", burst(90, 0.22, 0.35, 0.7))
    write_wav("hum.wav", burst(340, 0.2, 0.28, 0.1))
    write_wav("locker.wav", burst(70, 0.28, 0.55, 0.25))
    write_wav("barrel.wav", boom())
    write_wav("door.wav", burst(180, 0.35, 0.22, 0.55))
    write_wav("pickup.wav", burst(620, 0.14, 0.32, 0.05))
    write_wav(
        "fluorescent.wav",
        tone_loop([(118, 0.55), (236, 0.18)], 2.0, 0.07, True),
        loop=True,
    )
    write_wav(
        "drone.wav",
        tone_loop([(55, 0.45), (82.5, 0.22)], 4.0, 0.12, False),
        loop=True,
    )
    write_wav(
        "music_clean.wav",
        tone_loop([(110, 0.28), (164.8, 0.16), (220, 0.1)], 6.0, 0.18, False),
        loop=True,
    )
    write_wav(
        "music_dirty.wav",
        tone_loop([(110, 0.28), (164.8, 0.16), (165.6, 0.12), (103, 0.12)], 6.0, 0.22, True),
        loop=True,
    )
    print("wrote", ROOT)


if __name__ == "__main__":
    main()
