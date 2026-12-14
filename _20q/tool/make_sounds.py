"""Synthesizes the game's sound effects into assets/sounds/*.wav.

Pure Python (no dependencies), so the sounds are original and can be tweaked
and regenerated:  python3 tool/make_sounds.py
"""
import math
import os
import struct
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sounds')


def note(name):
    """Frequency of a note like 'C5' or 'F#4'."""
    names = {'C': -9, 'C#': -8, 'D': -7, 'D#': -6, 'E': -5, 'F': -4, 'F#': -3,
             'G': -2, 'G#': -1, 'A': 0, 'A#': 1, 'B': 2}
    pitch, octave = name[:-1], int(name[-1])
    return 440 * 2 ** ((names[pitch] + 12 * (octave - 4)) / 12)


def tone(freq, length, wave_shape='sine', attack=0.005, release=0.08,
         slide_to=None, vibrato=0.0, volume=1.0):
    """One enveloped tone; freq may slide linearly to slide_to."""
    count = int(RATE * length)
    samples = []
    phase = 0.0
    for i in range(count):
        t = i / RATE
        progress = i / max(count - 1, 1)
        f = freq if slide_to is None else freq + (slide_to - freq) * progress
        if vibrato:
            f *= 1 + 0.012 * math.sin(2 * math.pi * vibrato * t)
        phase += 2 * math.pi * f / RATE
        if wave_shape == 'sine':
            v = math.sin(phase)
        elif wave_shape == 'triangle':
            v = 2 / math.pi * math.asin(math.sin(phase))
        else:  # soft square
            v = math.tanh(3 * math.sin(phase)) * 0.7
        env = min(1.0, t / attack) if attack else 1.0
        tail = length - t
        if tail < release:
            env *= max(tail / release, 0.0)
        samples.append(v * env * volume)
    return samples


def mix(*tracks):
    """Overlays (offset_seconds, samples) tracks."""
    end = max(int(o * RATE) + len(s) for o, s in tracks)
    out = [0.0] * end
    for offset, samples in tracks:
        start = int(offset * RATE)
        for i, v in enumerate(samples):
            out[start + i] += v
    return out


def sequence(notes, step, **kwargs):
    """Notes played one after another, each `step` seconds apart."""
    return mix(*[(i * step, tone(note(n), length, **kwargs))
                 for i, (n, length) in enumerate(notes)])


def save(name, samples, volume=0.55):
    peak = max(abs(v) for v in samples) or 1
    path = os.path.join(OUT, f'{name}.wav')
    with wave.open(path, 'wb') as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(b''.join(
            struct.pack('<h', int(v / peak * volume * 32767)) for v in samples))
    print(f'{path}  {len(samples) / RATE:.2f}s')


def main():
    os.makedirs(OUT, exist_ok=True)
    # Light click for buttons.
    save('tap', tone(1400, 0.035, 'sine', attack=0.001, release=0.03), 0.35)
    # Bubbly pop when answering a question.
    save('answer', tone(520, 0.09, 'sine', attack=0.002, release=0.06,
                        slide_to=880), 0.45)
    # Rising arpeggio: "I think I've got it..."
    save('guess', sequence([('C5', .14), ('E5', .14), ('G5', .14), ('C6', .4)],
                           0.1, wave_shape='triangle', release=0.12))
    # Wah-wah when a guess is wrong.
    save('wrong', mix(
        (0.0, tone(note('G4'), 0.22, 'square', slide_to=note('F#4'), release=0.06)),
        (0.24, tone(note('F#4'), 0.45, 'square', slide_to=note('E4'),
                    vibrato=6, release=0.2))), 0.4)
    # Cheeky "ta-da" when the AI reads your mind.
    save('ai_win', mix(
        (0.0, tone(note('G5'), 0.12, 'triangle', release=0.05)),
        (0.13, tone(note('C6'), 0.6, 'triangle', vibrato=5, release=0.35)),
        (0.13, tone(note('E5'), 0.6, 'sine', release=0.35, volume=0.5))))
    # Fanfare when you stump it.
    fanfare = sequence([('C5', .12), ('E5', .12), ('G5', .12), ('C6', .12),
                        ('E6', .12)], 0.09, wave_shape='triangle')
    chord = mix(*[(0.0, tone(note(n), 0.9, 'triangle', release=0.5, volume=0.5))
                  for n in ('C5', 'E5', 'G5', 'C6')])
    save('player_win', mix((0.0, fanfare), (0.47, chord)))


if __name__ == '__main__':
    main()
