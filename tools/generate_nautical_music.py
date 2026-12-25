"""Generate an original nautical instrumental loop for the prototype."""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
BEAT = 60 / 112
LENGTH = round(32 * BEAT * RATE)
mix = [0.0] * LENGTH
rng = random.Random(37)


def note(midi, beat, duration, volume, instrument):
    start = round(beat * BEAT * RATE)
    count = round(duration * BEAT * RATE)
    frequency = 440 * 2 ** ((midi - 69) / 12)
    phase = 0.0
    step = math.tau * frequency / RATE
    for i in range(count):
        t = i / RATE
        edge = min(1.0, i / 160, (count - i) / 350)
        if instrument == "pluck":
            value = (math.sin(phase) + 0.38 * math.sin(phase * 2.003) +
                     0.18 * math.sin(phase * 3.01)) * math.exp(-t * 7)
        elif instrument == "bell":
            value = (math.sin(phase) + 0.42 * math.sin(phase * 2.71) *
                     math.exp(-t * 6)) * math.exp(-t * 3.8)
        else:
            value = (math.sin(phase) + 0.22 * math.sin(phase * 2)) * math.exp(-t * 2)
        mix[(start + i) % LENGTH] += value * volume * edge
        phase += step


chords = [(48, 52, 55), (45, 48, 52), (53, 57, 60), (55, 59, 62),
          (48, 52, 55), (52, 55, 59), (53, 57, 60), (55, 59, 62)]
melody = [(67, 0, 0.7), (64, 0.75, 0.7), (62, 1.5, 0.45), (64, 2, 0.8),
          (67, 3, 0.7), (69, 4, 0.8), (67, 5, 0.45), (64, 5.5, 1.2),
          (65, 7, 0.7), (69, 8, 0.7), (72, 8.75, 0.8), (69, 9.75, 0.7),
          (67, 10.5, 0.7), (65, 11.25, 0.7), (67, 12, 1.4),
          (62, 13.5, 0.7), (64, 14.5, 0.7), (67, 15.25, 0.6)]
for bar, chord in enumerate(chords):
    for beat in (0, 2):
        note(chord[0] - 12, bar * 4 + beat, 0.8, 0.18, "bass")
    for beat in (0.5, 1.5, 2.5, 3.5):
        for pitch in chord[1:]:
            note(pitch + 12, bar * 4 + beat, 0.38, 0.065, "pluck")
for repeat in range(2):
    for pitch, beat, duration in melody:
        note(pitch + (2 if repeat and beat == 13.5 else 0),
             repeat * 16 + beat, duration, 0.19, "bell")
for beat in range(32):
    start = round(beat * BEAT * RATE)
    for i in range(round(0.055 * RATE)):
        mix[(start + i) % LENGTH] += rng.uniform(-1, 1) * 0.035 * math.exp(-i / 230)

out = Path(__file__).resolve().parents[1] / "assets" / "nautical_loop.wav"
peak = max(1.0, max(abs(x) for x in mix) / 0.85)
with wave.open(str(out), "wb") as stream:
    stream.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
    stream.writeframes(b"".join(struct.pack("<h", int(x / peak * 30000)) for x in mix))
