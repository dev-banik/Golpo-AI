#!/usr/bin/env python3
"""Procedurally synthesise GolpoAI's bundled background music.

Original, copyright-free, loopable ~32 s tracks (22050 Hz, mono, 16-bit WAV):
  calm    - soft pad chords with slow attack
  happy   - gentle plucked major-key arpeggio over a quiet pad
  mystery - low minor drone with soft bell tones

Notes are rendered into a circular buffer (index wraps at the loop length),
so tails that run past the end continue at the start => seamless looping.
Stdlib only. Usage: python3 tools/generate_music.py [out_dir]
"""
import math
import os
import random
import struct
import sys
import wave

SR = 22050
LOOP_SEC = 32.0
N = int(SR * LOOP_SEC)
PEAK = 10 ** (-6 / 20)  # -6 dBFS


def midi_hz(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def add_note(buf, start, dur, freq, amp, attack, release, partials=((1, 1.0),), detune=0.0, decay=None):
    """Additively render a note into the circular buffer."""
    total = dur + release
    n = int(total * SR)
    s0 = int(start * SR)
    twopi = 2 * math.pi
    freqs = []
    for mult, pamp in partials:
        f = freq * mult
        if f < SR / 2 - 200:
            freqs.append((f, pamp))
            if detune:
                freqs.append((f * (1 + detune), pamp * 0.6))
    norm = sum(a for _, a in freqs) or 1.0
    incs = [twopi * f / SR for f, _ in freqs]
    amps = [a / norm for _, a in freqs]
    for i in range(n):
        t = i / SR
        if t < attack:
            env = t / attack
        elif t < dur:
            env = 1.0
        else:
            env = max(0.0, 1.0 - (t - dur) / release)
        if decay is not None:
            env *= math.exp(-t / decay)
        if env <= 0.0:
            continue
        v = 0.0
        for k in range(len(incs)):
            v += amps[k] * math.sin(incs[k] * i)
        buf[(s0 + i) % N] += amp * env * v


def normalise(buf):
    # gentle high-cut via one-pole low-pass, then normalise to PEAK
    out = [0.0] * N
    y = 0.0
    a = 0.35
    for _ in range(2):  # run twice so the filter state wraps for loop continuity
        for i in range(N):
            y += a * (buf[i] - y)
            out[i] = y
    peak = max(abs(v) for v in out) or 1.0
    return [v / peak * PEAK for v in out]


def write_wav(path, samples):
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, s)) * 32767)) for s in samples))


PAD = ((1, 1.0), (2, 0.25), (3, 0.08))


def calm():
    buf = [0.0] * N
    # Cmaj7 - Am7 - Fmaj7 - G6, 8 s each
    chords = [[48, 55, 59, 64], [45, 52, 55, 60], [41, 48, 52, 57], [43, 50, 52, 59]]
    for c, notes in enumerate(chords):
        for m in notes:
            add_note(buf, c * 8.0, 8.0, midi_hz(m), 0.22, attack=2.5, release=3.0, partials=PAD, detune=0.003)
        # soft high melody note per chord
        add_note(buf, c * 8.0 + 2.0, 4.0, midi_hz(notes[-1] + 12), 0.08, attack=1.5, release=2.5, partials=((1, 1.0), (2, 0.1)))
    return normalise(buf)


def happy():
    buf = [0.0] * N
    beat = 0.5  # 120 bpm, 8th notes = 0.25 s
    # G - Em - C - D, 4 bars (8 s) each
    chords = [[55, 59, 62, 67], [52, 55, 59, 64], [48, 52, 55, 60], [50, 54, 57, 62]]
    pattern = [0, 1, 2, 3, 2, 1, 2, 3]
    pluck = ((1, 1.0), (2, 0.45), (3, 0.2), (4, 0.08))
    for c, notes in enumerate(chords):
        base = c * 8.0
        for bar in range(4):
            for k, idx in enumerate(pattern):
                t = base + bar * 2.0 + k * (beat / 2)
                add_note(buf, t, 0.05, midi_hz(notes[idx] + 12), 0.16, attack=0.005, release=0.6, partials=pluck, decay=0.35)
        for m in notes[:3]:
            add_note(buf, base, 8.0, midi_hz(m), 0.06, attack=1.0, release=2.0, partials=PAD)
        add_note(buf, base, 7.5, midi_hz(notes[0] - 12), 0.12, attack=0.3, release=1.0, partials=((1, 1.0), (2, 0.3)))
    return normalise(buf)


def mystery():
    random.seed(7)
    buf = [0.0] * N
    # Drone: D2 + A2 with slow tremolo baked in via two slightly detuned partials
    for m in (38, 45):
        add_note(buf, 0.0, LOOP_SEC, midi_hz(m), 0.25, attack=0.01, release=0.01, partials=((1, 1.0), (2, 0.35), (3, 0.12)), detune=0.0015)
    # Bell tones: inharmonic partials, D minor pentatonic-ish, sparse
    bell = ((1, 1.0), (2.76, 0.4), (5.4, 0.18), (8.93, 0.06))
    scale = [62, 65, 67, 69, 72, 74, 77]
    t = 1.0
    while t < LOOP_SEC:
        add_note(buf, t, 0.02, midi_hz(random.choice(scale)), 0.11, attack=0.003, release=3.5, partials=bell, decay=1.4)
        t += random.choice([2.0, 2.5, 3.0, 4.0])
    # low swell
    add_note(buf, 8.0, 8.0, midi_hz(50), 0.08, attack=4.0, release=4.0, partials=PAD)
    add_note(buf, 24.0, 6.0, midi_hz(48), 0.08, attack=3.0, release=4.0, partials=PAD)
    return normalise(buf)


def main():
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), "..", "assets", "music")
    os.makedirs(out, exist_ok=True)
    for name, fn in (("calm", calm), ("happy", happy), ("mystery", mystery)):
        path = os.path.join(out, f"{name}.wav")
        write_wav(path, fn())
        print(f"wrote {path} ({os.path.getsize(path)} bytes)")


if __name__ == "__main__":
    main()
