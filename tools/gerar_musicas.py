"""Gera a trilha do jogo em music/. Uso: python3 tools/gerar_musicas.py [menu exploracao lobisomem vampiro matriarca floresta jonathan cacador]

Precisa de numpy, scipy, mido, ffmpeg, fluidsynth e do soundfont livre MuseScore General
(no Ubuntu: apt install fluidsynth musescore-general-soundfont-lossless).

Cada faixa é uma função que escreve as notas de cada instrumento. Ela tem uma entrada e um corpo;
no jogo, a entrada toca uma vez e o corpo se repete para sempre, sem emenda audível.
"""
import random
import subprocess
import sys
import tempfile
import warnings
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import mido
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, fftconvolve, sosfilt

warnings.filterwarnings("ignore", category=wavfile.WavFileWarning)
SR = 44100
ROOT = Path(__file__).resolve().parent.parent
SOUNDFONT = "/usr/share/sounds/sf2/MuseScore_General_Full.sf2"
## Segundos do corpo repetidos no fim do arquivo: quando o laço volta, a reverberação já é a mesma.
OVERLAP = 6.0
TICKS = 960  # por segundo

STEPS = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}

# (banco, programa) no soundfont. Os "expr" seguem a curva de dinâmica, não a força da nota.
INSTRUMENTS = {
    "violinos": (21, 49), "violinos2": (26, 49), "violas": (31, 49), "celos": (41, 49), "baixos": (51, 49),
    "violinos_curto": (20, 48), "violas_curto": (30, 48), "celos_curto": (40, 48), "baixos_curto": (50, 48),
    "violinos_trem": (21, 44), "violas_trem": (31, 44), "celos_trem": (41, 44),
    "violinos_pizz": (20, 45), "celos_pizz": (40, 45), "baixos_pizz": (50, 45),
    "violino_solo": (17, 40), "celo_solo": (17, 42), "coro": (17, 52), "vozes": (17, 53),
    "trompas": (17, 60), "trombones": (17, 57), "tuba": (17, 58), "fagote": (17, 70),
    "corne": (17, 69), "clarinete": (17, 71), "flauta": (0, 73),
    "orgao": (0, 19), "cravo": (8, 6), "piano": (0, 0), "harpa": (0, 46), "celesta": (0, 8),
    "sino": (8, 14), "sinos_tubulares": (0, 14), "timpanos": (0, 47), "taiko": (0, 116), "percussao": (128, 48),
}


def pitch(name):
    """'C4' = 60, 'F#3', 'Bb2'."""
    value = STEPS[name[0]] + 12 * (int(name[-1]) + 1)
    return value + name.count("#") - name.count("b")


def pitches(names):
    return [pitch(n) for n in names.split()]


class Part:
    def __init__(self, song, name, instrument, db, pan, wet, loose):
        self.song, self.name, self.instrument = song, name, instrument
        self.db, self.pan, self.wet, self.loose = db, pan, wet, loose
        self.notes = []  # (tempo, notas midi, duração, força)
        self.curve = []  # (tempo, dinâmica 0 a 127)
        self.bends = []  # (tempo, semitons)
        self.random = random.Random(name)

    def play(self, beat, names, length, force=80):
        """Uma nota ou acorde. Tempos contados do começo da faixa."""
        values = pitches(names) if isinstance(names, str) else names
        for value in values:
            shift = self.random.gauss(0, self.loose)
            strength = force + self.random.randint(-5, 5)
            self.notes.append([beat, value, length, int(np.clip(strength, 1, 127)), float(np.clip(shift, -0.03, 0.03))])

    def line(self, beat, text, force=80, legato=1.02, up=0):
        """Melodia 'D4:2 A4:1 -:1' (nota:duração, - é pausa). Devolve o tempo em que termina."""
        for token in text.replace("|", " ").split():
            name, length = token.split(":")
            length = float(length)
            if name != "-":
                self.play(beat, [pitch(n) + up for n in name.split("+")], length * legato, force)
            beat += length
        return beat

    def swell(self, *points):
        """Curva de dinâmica: (tempo, valor)..., ligada por retas."""
        self.curve += points

    def bend(self, *points):
        self.bends += points


class Song:
    def __init__(self, name, bpm, intro, body, loudness, room=3.0, bar=4):
        self.name, self.bpm, self.loudness, self.room, self.bar = name, bpm, loudness, room, bar
        self.intro, self.body = intro * bar, body * bar  # em tempos
        self.parts = []
        self.texture = None

    def part(self, instrument, db=0.0, pan=0.0, wet=0.35, loose=0.008, name=None):
        part = Part(self, name or f"{instrument}{len(self.parts)}", instrument, db, pan, wet, loose)
        self.parts.append(part)
        return part

    def seconds(self, beat):
        return beat * 60.0 / self.bpm

    # --- Do papel para o som ---

    def _midi(self, part, path):
        drums = part.instrument == "percussao"
        bank, program = INSTRUMENTS[part.instrument]
        channel = 9 if drums else 0
        start, size = self.intro, self.body
        extra = OVERLAP * self.bpm / 60.0 + 1
        events = []

        def at(beat, order, kind, **values):
            tick = max(0, round(self.seconds(beat) * TICKS + 0.05 * TICKS))
            events.append((tick, order, mido.Message(kind, channel=channel, **values)))

        def looped(items, margin=0):
            """O corpo recomeça igual depois do fim, para o laço encaixar."""
            again = [[i[0] + size, *i[1:]] for i in items if start <= i[0] < start + extra + margin]
            return [i for i in items if i[0] < start + size] + again

        if not drums:
            at(0, 0, "control_change", control=0, value=bank)
        at(0, 1, "program_change", program=program)
        notes, upcoming = [], {}
        for beat, value, length, force, shift in sorted(looped(part.notes), key=lambda n: -n[0]):
            # Uma nota repetida solta a anterior antes de soar, senão o fim de uma corta a outra.
            length = min(length, upcoming.get(value, 1e9) - beat - 0.06)
            upcoming[value] = beat
            notes.append((beat, value, length, force, shift))
        for beat, value, length, force, shift in notes:
            shift *= self.bpm / 60.0
            at(beat + shift, 5, "note_on", note=value, velocity=force)
            at(beat + shift + length, 4, "note_off", note=value)
        curve = sorted(looped([list(p) for p in part.curve], 64), key=lambda p: p[0])
        for (b0, v0), (b1, v1) in zip(curve, curve[1:]):
            steps = max(1, int((b1 - b0) * 6))
            for i in range(steps):
                value = int(np.clip(v0 + (v1 - v0) * i / steps, 0, 127))
                at(b0 + (b1 - b0) * i / steps, 2, "control_change", control=2, value=value)
        bends = looped([list(p) for p in part.bends], 64)
        if bends:
            # Alcance de 12 semitons.
            for control, value in ((101, 0), (100, 0), (6, 12), (38, 0)):
                at(0, 1, "control_change", control=control, value=value)
            for (b0, v0), (b1, v1) in zip(bends, bends[1:]):
                steps = max(1, int((b1 - b0) * 24))
                for i in range(steps):
                    value = v0 + (v1 - v0) * i / steps
                    at(b0 + (b1 - b0) * i / steps, 3, "pitchwheel", pitch=int(np.clip(value / 12 * 8191, -8192, 8191)))
        track, now = mido.MidiTrack(), 0
        for tick, _, message in sorted(events, key=lambda e: (e[0], e[1])):
            track.append(message.copy(time=tick - now))
            now = tick
        track.append(mido.MetaMessage("end_of_track", time=TICKS * 4))
        mid = mido.MidiFile(ticks_per_beat=TICKS // 2)  # 120 bpm: 960 ticks por segundo
        mid.tracks.append(track)
        mid.save(path)

    def _stem(self, part, folder, total):
        midi, wav = folder / f"{part.name}.mid", folder / f"{part.name}.wav"
        self._midi(part, midi)
        subprocess.run(["fluidsynth", "-ni", "-q", "-R", "0", "-C", "0", "-g", "0.5", "-r", str(SR), "-O", "float",
                        "-o", "synth.polyphony=512", "-F", str(wav), SOUNDFONT, str(midi)],
                       check=True, capture_output=True)
        audio = wavfile.read(wav)[1].astype(np.float64)[round(0.05 * SR):]
        out = np.zeros((total, 2))
        size = min(total, len(audio))
        out[:size] = audio[:size]
        angle = (part.pan + 1) * np.pi / 4
        mid = out.mean(axis=1, keepdims=True)
        out = mid * 0.55 + out * 0.45  # estreita antes de posicionar
        return out * np.array([np.cos(angle), np.sin(angle)]) * np.sqrt(2) * 10 ** (part.db / 20)

    def render(self):
        start, loop = self.seconds(self.intro), self.seconds(self.body)
        offset = start + OVERLAP
        end = offset + loop
        total = round((end + 0.5) * SR)
        with tempfile.TemporaryDirectory() as folder, ThreadPoolExecutor(4) as pool:
            stems = list(pool.map(lambda p: self._stem(p, Path(folder), total), self.parts))
        dry = sum(stems)
        send = sum(s * p.wet for s, p in zip(stems, self.parts))
        if self.texture:
            layer = self.texture(total, loop)
            dry, send = dry + layer, send + layer * 0.5
        mix = dry + reverb(send, self.room)
        mix = sosfilt(butter(2, 28, "high", fs=SR, output="sos"), mix, axis=0)
        mix += 0.7 * sosfilt(butter(1, 2800, "high", fs=SR, output="sos"), mix, axis=0)  # mais ar nos agudos
        mix = master(mix, self.loudness)
        # Emenda: o fim do arquivo vira, aos poucos, o som que vem logo antes do ponto de retorno.
        last, back = round(end * SR), round(offset * SR)
        fade = round(0.5 * SR)
        ramp = np.linspace(0, 1, fade)[:, None]
        mix[last - fade:last] = mix[last - fade:last] * (1 - ramp) + mix[back - fade:back] * ramp
        mix = mix[:last]
        self._save(mix, back / SR)
        return mix, back

    def _save(self, mix, offset):
        out = ROOT / "music" / f"{self.name}.ogg"
        out.parent.mkdir(exist_ok=True)
        data = mix.astype(np.float32).tobytes()
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-",
                        "-c:a", "libvorbis", "-q:a", "5", str(out)], input=data, check=True)
        print(f"{out.name}: {len(mix) / SR:.1f} s, laço volta em {offset:.4f} s")


def reverb(send, seconds):
    """Nave de igreja: ruído que se apaga, os agudos antes dos graves."""
    rng = np.random.default_rng(7)
    size = int(SR * seconds * 1.3)
    time = np.arange(size) / SR
    tail = np.zeros((size, 2))
    for low, high, scale in ((90, 400, 1.1), (400, 1800, 1.0), (1800, 4500, 0.65), (4500, 9000, 0.35)):
        band = sosfilt(butter(2, (low, high), "band", fs=SR, output="sos"), rng.standard_normal((size, 2)), axis=0)
        tail += band * np.exp(-6.9 * time / (seconds * scale))[:, None]
    tail *= (1 - np.exp(-time / 0.03))[:, None]
    tail = np.vstack([np.zeros((int(0.028 * SR), 2)), tail])
    tail /= np.sqrt((tail ** 2).sum(axis=0))
    return np.stack([fftconvolve(send[:, c], tail[:, c])[:len(send)] for c in (0, 1)], axis=1) * 1.5


def loudness_of(mix):
    """LUFS integrado, medido pelo ffmpeg."""
    result = subprocess.run(["ffmpeg", "-hide_banner", "-nostats", "-f", "f32le", "-ar", str(SR), "-ac", "2", "-i", "-",
                             "-af", "ebur128", "-f", "null", "-"], input=mix.astype(np.float32).tobytes(), capture_output=True)
    return float(result.stderr.decode().rsplit("I:", 1)[1].split("LUFS")[0])


def master(mix, target):
    for _ in range(2):
        mix = mix * 10 ** ((target - loudness_of(mix)) / 20)
        peak = np.abs(mix).max(axis=1)
        over = np.maximum(peak / 0.82, 1.0)
        # Limitador: segura o volume um pouco antes e depois de cada pico.
        block = 64
        gains = 1 / over[:len(over) // block * block].reshape(-1, block).max(axis=1)
        reach = int(0.06 * SR / block)
        padded = np.pad(gains, reach, mode="edge")
        gains = np.lib.stride_tricks.sliding_window_view(padded, 2 * reach + 1).min(axis=1)
        window = np.hanning(reach * 2 + 1)
        gains = np.convolve(np.pad(gains, reach, mode="edge"), window / window.sum(), "valid")
        mix = mix * np.interp(np.arange(len(mix)), np.arange(len(gains)) * block + block / 2, gains)[:, None]
    return mix


# --- As músicas ---

# O tema de Matteo, em ré menor. Aparece inteiro no menu, em pedaços na exploração e de novo contra o vampiro.
MATTEO = ("D4:2 A4:2 | G#4:1 A4:1 F4:2 | E4:1.5 F4:0.5 D4:2 | C#4:4 |"
          "D4:2 Bb4:2 | A4:1 G4:1 E4:2 | F4:1.5 E4:0.5 C#4:2 | D4:4")


def menu():
    """Vigília: violoncelo sozinho, depois coro e violinos. Lento, de luto."""
    s = Song("menu", bpm=58, intro=3, body=24, loudness=-18, room=4.2)
    bell = s.part("sino", -15, 0.25, 0.9)
    solo = s.part("celo_solo", -1, -0.1, 0.45)
    violins = s.part("violinos", -1, -0.45, 0.5)
    violas = s.part("violas", -1, 0.2, 0.5)
    cellos = s.part("celos", -1, 0.4, 0.45)
    basses = s.part("baixos", -2, 0.3, 0.35)
    choir = s.part("coro", -3, 0, 0.75)
    harp = s.part("harpa", -1, -0.3, 0.6, loose=0.015)
    fiddle = s.part("violino_solo", -5, -0.25, 0.65)

    bell.play(0, "D3", 8, 70)
    basses.play(0, "D2", 12.2)
    basses.swell((0, 0), (4, 62), (12, 48))
    violas.play(4, "A3 F3", 8.2)
    violas.swell((0, 0), (4, 8), (9, 48), (12, 42))

    chords = [  # baixo, violoncelos, violas, harpa
        ("D2", "A2", "F3 A3", "D3 A3 D4 F4"), ("D2", "A2", "F3 B3", "D3 G#3 D4 F4"),
        ("Bb1", "Bb2", "D3 F3", "Bb2 F3 D4 E4"), ("A1", "A2", "E3 G3", "A2 E3 C#4 G4"),
        ("G1", "G2", "D3 Bb3", "G2 D3 Bb3 D4"), ("A1", "A2", "E3 G3", "A2 G3 C#4 E4"),
        ("A1", "A2", "D3 F3", "A2 F3 A3 D4"), ("D2", "A2", "F3 A3", "D3 A3 D4 F4"),
    ]
    for turn in (0, 1):
        at = 12 + turn * 32
        for i, (low, cello, viola, arp) in enumerate(chords):
            beat = at + i * 4
            basses.play(beat, low, 4.1)
            cellos.play(beat, cello, 4.1)
            violas.play(beat, viola, 4.1)
            for k, note in enumerate(arp.split()):
                harp.play(beat + k * (1 if turn == 0 else 0.5), note, 3, 48 + 4 * k)
            if turn:
                for k, note in enumerate(reversed(arp.split()[1:])):
                    harp.play(beat + 2 + k * 0.5, note, 3, 46)
            for part, base in ((basses, 55), (cellos, 48), (violas, 46)):
                base += 16 * turn
                part.swell((beat, base), (beat + 2, base + 12), (beat + 3.9, base - 2))
    # Primeira vez: só o violoncelo canta.
    solo.line(12, MATTEO, up=-12)
    for i in range(8):
        solo.swell((12 + i * 4, 72), (14 + i * 4, 100), (15.9 + i * 4, 74))
    # Segunda vez: violinos e coro, com o violoncelo respondendo por baixo.
    violins.line(44, MATTEO, up=12)
    violins.swell((44, 40), (52, 78), (59, 62), (64, 92), (70, 80), (76, 40))
    for i, voicing in enumerate(("A3 D4 F4", "B3 D4 F4", "Bb3 D4 F4", "A3 C#4 E4", "Bb3 D4 G4", "A3 C#4 G4", "A3 D4 F4", "A3 D4 F4")):
        choir.play(44 + i * 4, voicing, 4.1)
    choir.swell((44, 30), (56, 64), (59, 52), (66, 86), (72, 66), (76, 46))
    solo.line(44, "D3:3 F3:1 | G#3:2 F3:2 | F3:2 E3:1 D3:1 | E3:2 G3:2 | G3:3 D3:1 | C#3:2 E3:2 | D3:2 E3:2 | D3:4")
    solo.swell((44, 52), (60, 70), (76, 56))
    # Ponte: o acorde do vampiro (si bemol menor) passa por baixo do violino.
    for i, (low, cello, viola, voices) in enumerate((("Bb1", "F2", "Db3 Bb3", "Bb3 Db4 F4"), ("D2", "A2", "D3 A3", "A3 D4 F4"),
                                                     ("Bb1", "F2", "Db3 Bb3", "Bb3 Db4 F4"), ("A1", "E2", "C#3 A3", "A3 C#4 E4"))):
        beat = 76 + i * 8
        basses.play(beat, low, 8.1)
        cellos.play(beat, cello, 8.1)
        violas.play(beat, viola, 8.1)
        choir.play(beat, voices, 8.1)
        for part, base in ((basses, 50), (cellos, 46), (violas, 44), (choir, 34)):
            part.swell((beat, base), (beat + 4, base + 18), (beat + 7.9, base))
    fiddle.line(76, "-:1 F5:2 Db5:1 | Bb4:3 C5:1 | D5:2 F5:1 E5:1 | D5:4 | -:1 F5:2 Gb5:1 | F5:2 Db5:2 | C#5:2 E5:1 G5:1 | A4:4")
    fiddle.swell((76, 40), (80, 78), (84, 62), (88, 82), (92, 40), (97, 84), (102, 74), (107.9, 24))
    bell.play(76, "D3", 8, 52)
    bell.play(92, "D3", 8, 48)
    bell.play(100, "A2", 8, 60)
    return s


def exploracao():
    """Ponte na neblina: quase nada toca. Graves longos, um sino ao longe, pedaços do tema."""
    s = Song("exploracao", bpm=50, intro=2, body=36, loudness=-21, room=5.0)
    basses = s.part("baixos", -6, 0.3, 0.4)
    cellos = s.part("celos", -3, 0.35, 0.5)
    violas = s.part("violas_trem", -8, 0.15, 0.7)
    glass = s.part("violinos", -7, -0.4, 0.8)
    glass2 = s.part("violinos2", -5, 0.4, 0.8)
    piano = s.part("piano", 2, -0.15, 0.85, loose=0.02)
    celesta = s.part("celesta", -3, 0.35, 0.9, loose=0.02)
    bell = s.part("sino", -11, 0.5, 1.0)
    voices = s.part("vozes", -10, 0, 0.9)
    solo = s.part("celo_solo", -8, -0.2, 0.6)
    drum = s.part("taiko", -2, 0, 0.9)

    def breath(part, beat, names, length, top):
        """Uma nota que surge do nada e some."""
        part.play(beat, names, length)
        part.swell((beat - 0.01, 2), (beat + length * 0.55, top), (beat + length - 0.05, 2))

    breath(basses, 0, "D2", 8, 60)
    b = 8
    for beat, low, mid in ((0, "D2", "A2"), (16, "D2", "G#2"), (32, "Bb1", "F2"), (48, "A1", "E2"), (64, "D2", "A2"),
                           (80, "Eb2", "Bb2"), (96, "G1", "D2"), (112, "A1", "G2"), (128, "D2", "A2")):
        breath(basses, b + beat, low, 13, 74)
        breath(cellos, b + beat + 3, mid, 11, 56)
    for beat, one, two in ((6, "A5", "Bb5"), (38, "F5", "E5"), (70, "D6", "C#6"), (102, "G5", "Ab5"), (126, "A5", "G#5")):
        breath(glass, b + beat, one, 11, 52)
        breath(glass2, b + beat + 2, two, 9, 46)
    for beat, names in ((22, "D4 Eb4"), (54, "E4 F4"), (86, "Bb3 B3"), (116, "C#4 D4")):
        breath(violas, b + beat, names, 9, 58)
    # Pedaços do tema de Matteo, longe um do outro.
    for beat, text, force in ((4, "D4:2 A4:2 G#4:4", 50), (20, "D2+D3:6", 52), (28, "A4:1 G#4:1 F4:4", 44),
                              (44, "D4:2 Bb4:2 A4:5", 50), (59, "A1+A2:5", 54), (68, "D4:2 A4:2 G#4:1 A4:1 F4:5", 52),
                              (84, "Eb2+Eb3:6", 50), (106, "F4:1.5 E4:0.5 C#4:5", 46), (120, "E5:2 D5:2 C#5:5", 40),
                              (136, "D2+D3:6", 48)):
        piano.line(b + beat, text, force, legato=1.6)
    for beat, text in ((34, "F6:1 D6:1 Bb5:3"), (91, "G6:0.5 Gb6:0.5 Eb6:3"), (131, "A5:1 G#5:3")):
        celesta.line(b + beat, text, 46, legato=2)
    for beat, text, top in ((48, "E3:3 F3:1 D3:2 C#3:5", 82), (96, "D3:2 Bb3:3 A3:1 G3:1 E3:5", 86)):
        end = solo.line(b + beat, text)
        solo.swell((b + beat, 6), (b + beat + 4, top), (end - 3, top - 18), (end, 0))
    for beat, names, top in ((64, "A3 D4 E4", 50), (80, "Bb3 Eb4 F4", 56), (112, "A3 C#4 Bb4", 48)):
        breath(voices, b + beat, names, 13, top)
    for beat in (0, 32, 76, 108):
        bell.play(b + beat, "D3", 10, 58)
    for beat in (15, 47.25, 79, 111.25, 127):
        drum.play(b + beat, "C3", 3, 46)
        drum.play(b + beat + 0.75, "C3", 3, 32)

    def air(total, loop):
        """Ar frio: ruído afinado em ré e lá, que vai e vem com o tamanho exato do laço."""
        rng = np.random.default_rng(3)
        size = round(loop * SR)
        out = np.zeros((size, 2))
        freqs = np.fft.rfftfreq(size, 1 / SR)
        time = np.arange(size) / size
        for k, (note, width, level) in enumerate(((73.4, 1.2, 1.0), (110, 1.5, 0.7), (220, 3, 0.35), (233.1, 3, 0.22), (587.3, 9, 0.12), (1108.7, 20, 0.05))):
            for c in (0, 1):
                spectrum = np.fft.rfft(rng.standard_normal(size)) * np.exp(-((freqs - note) / width) ** 2)
                band = np.fft.irfft(spectrum, size)
                wave = 0.55 + 0.45 * np.sin(2 * np.pi * (time * (5 + 2 * k) + k * 0.37 + c * 0.1))
                out[:, c] += band / band.std() * level * wave
        begin = round(s.seconds(s.intro) * SR)
        looped = np.tile(out, (3, 1))[size - begin:size - begin + total]
        return looped * np.minimum(np.arange(total) / (3 * SR), 1)[:, None] * 0.004

    s.texture = air
    return s


def lobisomem():
    """A fera do hospital: cordas graves em galope 3+3+2, tambores, metais e uivos."""
    s = Song("lobisomem", bpm=152, intro=6, body=68, loudness=-15, room=2.4)
    low = s.part("celos_curto", 2, 0.35, 0.22)
    bass = s.part("baixos_curto", 2, 0.25, 0.18)
    high = s.part("violinos_curto", 3, -0.45, 0.3)
    mid = s.part("violas_curto", -2, 0.1, 0.28)
    howl = s.part("violinos_trem", 1, -0.35, 0.55)
    cluster = s.part("violas_trem", -5, 0.2, 0.5)
    lead = s.part("violinos", 0, -0.4, 0.4)
    horns = s.part("trompas", 0, -0.25, 0.5)
    bones = s.part("trombones", -1, 0.3, 0.4)
    tuba = s.part("tuba", -3, 0.1, 0.3)
    choir = s.part("coro", -2, 0, 0.6)
    taiko = s.part("taiko", 1, 0, 0.35)
    timpani = s.part("timpanos", 0, -0.1, 0.4)
    kit = s.part("percussao", -4, 0, 0.5)
    piano = s.part("piano", -5, -0.1, 0.35)

    gallop = (0, 1.5, 3)  # 3+3+2 colcheias

    def riff(beat, root, force=92, upper=True):
        """Um compasso de galope sobre a nota grave root (midi)."""
        for k, step in enumerate((0, 0, 1, 0, 3, 1, 0, 6)):
            loud = force + (18 if k in (0, 3, 6) else -12)
            low.play(beat + k * 0.5, [root + 12 + step], 0.36, loud)
            if k in (0, 3, 6) or force > 95:
                bass.play(beat + k * 0.5, [root + (0 if k in (0, 3, 6) else step)], 0.38, loud)
            if upper:
                mid.play(beat + k * 0.5, [root + 24 + step], 0.3, loud - 14)

    def drums(beat, level):
        if level >= 1:
            for k in gallop:
                taiko.play(beat + k, "C3", 1, 84 + 10 * level)
        if level >= 2:
            for k in (0.5, 1, 2, 2.5, 3.5):
                taiko.play(beat + k, "G3", 0.5, 58 + 6 * level)
            kit.play(beat, [36], 1, 104)
        if level >= 3:
            for k in gallop:
                timpani.play(beat + k, "C2" if k != 3 else "G2", 1, 100)

    def stab(beat, names, force=106):
        bones.play(beat, names, 0.45, force)
        horns.play(beat, [p + 12 for p in pitches(names)], 0.45, force)
        tuba.play(beat, [min(pitches(names)) - 12], 0.45, force)

    # Entrada: algo se mexe no escuro.
    cluster.play(0, "B3 C4 Db4", 24)
    cluster.swell((0, 10), (12, 60), (23, 118), (24, 0))
    howl.play(8, "C5", 15.8)
    howl.bend((0, 0), (8, 0), (14, 3), (18, 6), (21, 5), (23.8, 0), (24, 0))
    howl.swell((0, 0), (8, 10), (18, 100), (23.9, 30), (24, 0))
    for beat in (0, 8, 14, 16, 19, 20, 21.5, 22, 22.5, 23, 23.5):
        taiko.play(beat, "C3", 2, 70 + beat * 2)
    tuba.play(4, "C2", 7.5)
    bones.play(12, "C2 Gb2", 11)
    s_intro = ((tuba, ((0, 0), (4, 20), (8, 90), (11.5, 10), (12, 10))), (bones, ((0, 0), (12, 20), (22, 116), (24, 100))))
    for part, points in s_intro:
        part.swell(*points)
    kit.play(20, [49], 4, 60)
    kit.play(24, [49, 36], 4, 112)

    b = 24
    # Dinâmica constante dos metais curtos fora das frases.
    horns.swell((0, 100), (b, 104))
    # A: o galope sozinho e depois a trompa, a fera aparecendo.
    theme = ("C4:1.5 Eb4:1.5 D4:1 | Gb4:3 F4:1 | Eb4:1.5 F4:0.5 D4:2 | C4:4 |"
             "Ab4:1.5 G4:1.5 Eb4:1 | Gb4:4 | F4:2 Db4:2 | C4:4")
    for bar in range(16):
        beat = b + bar * 4
        riff(beat, 36, 86 if bar < 8 else 96, bar >= 4)
        drums(beat, 1 if bar < 4 else 2)
        if bar % 4 == 3:
            stab(beat + 3, "C3 Gb3")
            stab(beat + 3.5, "Db3 G3")
    horns.line(b + 32, theme)
    horns.swell((b + 32, 96), (b + 38, 116), (b + 46, 96), (b + 54, 120), (b + 63, 100))
    bones.swell((b, 108), (b + 64, 108))
    tuba.swell((b, 106), (b + 64, 106))

    # B: coro por cima, o chão muda.
    c = b + 64
    roots = (36, 36, 32, 32, 29, 29, 37, 37) * 2
    voicings = ("C4 Eb4 G4", "C4 Eb4 G4", "C4 Eb4 Ab4", "C4 Eb4 Ab4", "C4 F4 Ab4", "C4 F4 Ab4", "Db4 F4 Ab4", "B3 F4 Ab4",
                "G4 C5 Eb5", "G4 C5 Eb5", "Ab4 C5 Eb5", "Ab4 C5 Eb5", "Ab4 C5 F5", "Ab4 C5 F5", "Ab4 Db5 F5", "G4 B4 F5")
    for bar in range(16):
        beat = c + bar * 4
        riff(beat, roots[bar] if roots[bar] >= 28 else roots[bar] + 12, 94)
        drums(beat, 2)
        choir.play(beat, voicings[bar], 4.05)
        notes = pitches(voicings[bar])
        for k in range(8):
            high.play(beat + k * 0.5, [notes[(k * 2) % 3] + 12], 0.3, 96 if k in (0, 3, 6) else 74)
        if bar % 2 == 0:
            tuba.play(beat, [roots[bar]], 7.5)
            kit.play(beat, [57 if bar % 8 else 49], 4, 78)
    choir.swell((b, 90), (c, 84), (c + 28, 104), (c + 32, 96), (c + 60, 124), (c + 64, 90))
    tuba.swell((c, 96), (c + 64, 106))

    # C: a caçada para. Piano grave, tambor solto, uivos.
    d = c + 64
    for bar in range(0, 16, 2):
        beat = d + bar * 4
        piano.play(beat, "C1 C2", 7, 92)
        piano.play(beat + 3, "Db2" if bar % 4 == 0 else "Gb2", 4, 76)
        taiko.play(beat, "C3", 2, 104)
        taiko.play(beat + 3, "C3", 2, 78)
        taiko.play(beat + 3.5, "C3", 2, 88)
        bass.play(beat, "C2", 0.9, 100)
    for start, size, note in ((d + 4, 11, "G4"), (d + 20, 11, "C5"), (d + 36, 11, "Eb5")):
        howl.play(start, note, size)
        howl.bend((start, -2), (start + 4, 3), (start + 7, 4), (start + size, -5), (start + size + 0.5, 0))
        howl.swell((start, 8), (start + 5, 116), (start + size, 10))
    cluster.play(d, "G3 Ab3 C4", 32)
    cluster.play(d + 32, "Ab3 A3 C4 Db4", 32)
    cluster.swell((b, 0), (d, 20), (d + 16, 66), (d + 30, 40), (d + 48, 84), (d + 63, 122), (d + 64, 0))
    bones.play(d + 32, "C2 Gb2", 7.5)
    bones.play(d + 40, "Db2 G2", 7.5)
    bones.swell((d, 108), (d + 31, 40), (d + 36, 96), (d + 39.5, 40), (d + 44, 106), (d + 48, 70), (d + 50, 112))
    for k in range(32):  # sobe aos poucos até o ataque final
        beat = d + 48 + k * 0.5
        low.play(beat, [36 + 12 + k // 8], 0.36, 64 + k)
        bass.play(beat, [36 + k // 8], 0.36, 64 + k)
        taiko.play(beat, "C3" if k % 3 == 0 else "G3", 0.5, 56 + k * 2)

    # D: tudo junto, o tema nos trombones e nos violinos.
    e = d + 64
    upper = ("C4 Eb4 G4", "Bb3 Db4 Gb4", "C4 Eb4 G4", "C4 Eb4 G4", "C4 Eb4 Ab4", "Bb3 Db4 Gb4", "Ab3 Db4 F4", "G3 C4 Eb4")
    for bar in range(16):
        beat = e + bar * 4
        riff(beat, 36, 102)
        drums(beat, 3)
        choir.play(beat, [p + (12 if bar >= 8 else 0) for p in pitches(upper[bar % 8])], 4.05)
        if bar % 4 == 0:
            kit.play(beat, [49, 36], 4, 110)
        notes = pitches(upper[bar % 8])
        if bar < 8:
            for k in range(8):
                high.play(beat + k * 0.5, [notes[(k * 2) % 3] + 12], 0.3, 92 if k in (0, 3, 6) else 72)
    for turn in (0, 1):
        bones.line(e + turn * 32, theme, up=-12)
        horns.line(e + turn * 32, theme)
        lead.line(e + turn * 32, theme, up=12 + 12 * turn)
    for part, base in ((bones, 110), (horns, 108), (lead, 104), (choir, 100)):
        part.swell((e, base), (e + 28, base + 8), (e + 32, base), (e + 60, 124), (e + 63.8, base - 10))
    tuba.swell((e, 100), (e + 64, 104))

    # Quatro compassos de corte: silêncio em pedaços, e o galope volta.
    f = e + 64
    for bar, chord in enumerate(("C3 Gb3", "Db3 G3", "C3 Gb3", "B2 F3")):
        for k in gallop:
            stab(f + bar * 4 + k, chord, 110)
            taiko.play(f + bar * 4 + k, "C3", 1, 110)
            bass.play(f + bar * 4 + k, [pitches(chord)[0] - 12], 0.4, 112)
            low.play(f + bar * 4 + k, [pitches(chord)[0]], 0.4, 112)
    cluster.play(f, "B3 C4 Db4", 16)
    cluster.swell((f, 20), (f + 15, 116), (f + 15.9, 20))
    for part in (bones, tuba, horns):
        part.swell((f, 108), (f + 16, 112))
    return s


def vampiro():
    """Baile do conde: valsa elegante que apodrece. Órgão, cravo, violino, coro."""
    s = Song("vampiro", bpm=162, intro=12, body=100, loudness=-15, room=3.4, bar=3)
    organ = s.part("orgao", -9, 0, 0.5)
    cravo = s.part("cravo", -3, 0.35, 0.35)
    fiddle = s.part("violino_solo", 1, -0.2, 0.45)
    violins = s.part("violinos", 4, -0.45, 0.4)
    violins2 = s.part("violinos2", 0, -0.2, 0.4)
    runs = s.part("violinos_curto", 1, -0.4, 0.35)
    violas = s.part("violas_curto", -3, 0.15, 0.3)
    cellos = s.part("celos_curto", -1, 0.35, 0.3)
    basses = s.part("baixos_curto", 1, 0.3, 0.25)
    pizz = s.part("baixos_pizz", 2, 0.3, 0.3)
    horns = s.part("trompas", -1, -0.3, 0.5)
    bones = s.part("trombones", -3, 0.3, 0.45)
    choir = s.part("coro", -2, 0, 0.65)
    bell = s.part("sinos_tubulares", -9, 0.3, 0.7)
    timpani = s.part("timpanos", 0, 0.1, 0.4)
    kit = s.part("percussao", -6, 0, 0.5)

    chords = {  # baixo; acorde do meio
        "Dm": ("D2", "A3 D4 F4"), "Bbm": ("Bb1", "Bb3 Db4 F4"), "A7": ("A1", "A3 C#4 G4"), "D7": ("D2", "A3 C4 F#4"),
        "Gm": ("G1", "Bb3 D4 G4"), "Edim": ("G1", "Bb3 E4 G4"), "Dm/A": ("A1", "A3 D4 F4"), "G#dim": ("G#1", "B3 D4 F4"),
        "F#m": ("F#1", "A3 C#4 F#4"), "Eb": ("Eb2", "Bb3 Eb4 G4"), "A": ("A1", "A3 C#4 E4"), "Cm": ("C2", "G3 C4 Eb4"),
    }
    waltz = ("Dm Dm Bbm Bbm A7 A7 Dm A7 Dm D7 Gm Edim Dm/A G#dim A7 Dm").split()
    melody = ("A4:2 D5:1 | F5:2 E5:1 | Db5:2 F5:1 | Bb5:3 | A5:1.5 G#5:0.5 A5:1 | G5:1 E5:1 C#5:1 | D5:2 F5:1 | E5:1 C#5:1 A4:1 |"
              "A4:2 D5:1 | F#5:2 A5:1 | Bb5:1.5 A5:0.5 G5:1 | E5:2 G5:1 | F5:1.5 E5:0.5 D5:1 | F5:1 D5:1 B4:1 | C#5:1 E5:1 G5:1 | D5:3")

    def oompah(beat, chord, parts, force=74, low=None):
        root, body = chords[chord]
        (low or pizz).play(beat, root, 0.9, force + 20)
        if low is basses:
            cellos.play(beat, [pitch(root) + 12], 0.7, force + 14)
        for part in parts:
            part.play(beat + 1, body, 0.45, force)
            part.play(beat + 2, body, 0.4, force - 10)

    # Entrada: o órgão abre a sala, o sino conta as horas.
    for bar, names in ((0, "D2 D3 A3 D4 F4"), (3, "Bb1 Bb2 Bb3 Db4 F4 Bb4"), (6, "F#2 A3 C#4 F#4 A4"), (9, "A1 A2 G3 Bb3 C#4 E4")):
        organ.play(bar * 3, names, 8.6 if bar < 9 else 7.5, 92)
        bell.play(bar * 3, "D4", 6, 84)
        timpani.play(bar * 3, "D2" if bar < 9 else "A1", 3, 96)
        choir.play(bar * 3, pitches(names)[-3:], 8.8)
    choir.swell((0, 30), (9, 64), (18, 84), (30, 120), (35, 60))
    runs.line(27, "A4:0.5 Bb4:0.5 C#5:0.5 D5:0.5 E5:0.5 F5:0.5 G5:0.5 A5:0.5 Bb5:0.5 C#6:0.5 D6:0.5 E6:0.5", 84, 0.9)

    a = 36
    # A: dança. Violino sozinho com cravo.
    for bar, chord in enumerate(waltz):
        oompah(a + bar * 3, chord, (cravo,), 70)
        cravo.play(a + bar * 3, [pitch(chords[chord][0]) + 12], 1, 70)
    fiddle.line(a, melody)
    for k in range(4):
        fiddle.swell((a + k * 12, 84), (a + k * 12 + 8, 116), (a + k * 12 + 11.8, 82))

    # A2: a sala inteira entra; o coro dobra os acordes.
    a2 = a + 48
    for bar, chord in enumerate(waltz):
        beat = a2 + bar * 3
        oompah(beat, chord, (violas, cravo), 82, basses)
        choir.play(beat, chords[chord][1], 3.05)
        if bar % 4 == 0:
            timpani.play(beat, "D2" if "D" in chord else "A1", 2, 84)
    violins.line(a2, melody)
    violins2.line(a2, melody, up=-12)
    violins.swell((0, 90), (a2, 92), (a2 + 20, 114), (a2 + 24, 94), (a2 + 40, 120), (a2 + 48, 96))
    violins2.swell((0, 90), (a2, 90), (a2 + 48, 104))
    choir.swell((a2, 56), (a2 + 24, 74), (a2 + 40, 92), (a2 + 48, 70))

    # B: o tema de Matteo nas trompas, contra acordes que não combinam entre si.
    b = a2 + 48
    path = "Dm Dm F#m F#m Bbm Bbm Dm Dm Gm Gm Eb Eb Cm Cm A7 A7 Dm Dm Bbm Bbm Gm Edim A7 A7".split()
    theme = ("D4:3 | A4:3 | G#4:1.5 A4:1.5 | F#4:3 | F4:3 | Db4:3 | E4:1 F4:1 E4:1 | D4:3 |"
             "D4:3 | Bb4:3 | A4:1.5 Bb4:1.5 | G4:3 | G4:1.5 F4:1.5 | Eb4:3 | E4:3 | C#4:3 |"
             "D4:3 | A4:3 | Bb4:3 | Db5:3 | D5:1.5 Bb4:1.5 | G4:1.5 E4:1.5 | A4:3 | A4:3")
    horns.line(b, theme)
    horns.swell((0, 90), (b, 92), (b + 12, 112), (b + 24, 90), (b + 36, 116), (b + 48, 96), (b + 66, 126), (b + 72, 100))
    for bar, chord in enumerate(path):
        beat = b + bar * 3
        root, body = chords[chord]
        for k in range(6):  # cordas em colcheias, sem parar
            notes = pitches(body)
            violas.play(beat + k * 0.5, [notes[(0, 1, 2, 1, 2, 1)[k]]], 0.35, 86 if k % 3 == 0 else 66)
            if bar >= 8:
                runs.play(beat + k * 0.5, [notes[(2, 1, 0, 1, 0, 1)[k]] + 12], 0.35, 84 if k % 3 == 0 else 66)
        if bar % 2 == 0:
            organ.play(beat, [pitch(root), pitch(root) + 12], 5.9, 84)
            choir.play(beat, body, 6.05)
            basses.play(beat, root, 1, 100)
            timpani.play(beat, [pitch(root) if pitch(root) >= 36 else pitch(root) + 12], 2, 78 + bar)
        cellos.play(beat, [pitch(root) + 12], 0.6, 90)
        cellos.play(beat + 1.5, [pitch(root) + 12], 0.6, 76)
    choir.swell((b, 62), (b + 24, 78), (b + 48, 88), (b + 69, 122), (b + 72, 40))

    # C: a máscara cai. Escalas correndo sobre um pedal em ré, batidas de dois contra três.
    c = b + 72
    scale = [62, 64, 65, 68, 69, 70, 73, 74, 76, 77, 80, 81, 82, 85, 86]
    shape = (0, 1, 2, 3, 4, 5, 6, 5, 4, 3, 2, 1)
    for bar in range(0, 20, 2):
        beat = c + bar * 3
        step = bar // 4 + (3 if bar >= 16 else 0)
        for k in range(12):
            note = scale[min(shape[k] + step, 14)]
            runs.play(beat + k * 0.5, [note], 0.36, 96 if k % 3 == 0 else 74)
            violas.play(beat + k * 0.5, [note - 12], 0.36, 86 if k % 3 == 0 else 64)
        for k in range(3):
            hit = beat + k * 2
            basses.play(hit, "D2", 0.8, 108)
            cellos.play(hit, "D3", 0.7, 104)
            timpani.play(hit, "D2", 1.5, 80 + bar)
        brass = ("D3 A3 F4", "Eb3 Bb3 G4", "D3 G#3 F4", "C#3 A3 G4", "D3 Bb3 G4")[(bar // 2) % 5]
        bones.play(beat, pitches(brass)[:2], 5.6)
        horns.play(beat, [pitches(brass)[2]], 5.6)
        choir.play(beat, [p + 12 for p in pitches(brass)], 6.05)
        organ.play(beat, "D2 D3", 5.9, 78)
        if bar % 4 == 0:
            kit.play(beat, [49], 4, 80 + bar)
    for part in (bones, horns):
        part.swell((c - 0.02, 90))
        for bar in range(0, 20, 2):
            part.swell((c + bar * 3, 76 + bar), (c + bar * 3 + 4, 104 + bar), (c + bar * 3 + 5.9, 70 + bar))
    choir.swell((c, 56), (c + 30, 90), (c + 58, 126), (c + 60, 100))

    # A3: a valsa volta com tudo.
    a3 = c + 60
    kit.play(a3, [49, 36], 5, 118)
    for bar, chord in enumerate(waltz):
        beat = a3 + bar * 3
        root, body = chords[chord]
        oompah(beat, chord, (violas,), 94, basses)
        organ.play(beat, [pitch(root)] + pitches(body), 2.9, 90)
        choir.play(beat, [p + 12 for p in pitches(body)], 3.05)
        bones.play(beat, [pitch(root) + 12, pitches(body)[0]], 2.6)
        timpani.play(beat, [38 if "D" in chord else 45], 1.5, 92)
        if bar % 4 == 0:
            kit.play(beat, [36], 2, 104)
            bell.play(beat, "D4" if chord == "Dm" else "A4", 6, 88)
    violins.line(a3, melody, up=12)
    violins2.line(a3, melody)
    horns.line(a3, melody, up=-12)
    for part, top in ((violins, 124), (violins2, 118), (horns, 112), (bones, 96), (choir, 116)):
        part.swell((a3, top - 16), (a3 + 21, top), (a3 + 24, top - 14), (a3 + 44, top), (a3 + 47.9, top - 24))

    # Fecho: sobra o cravo, desafinando a harmonia, até o violino recomeçar.
    f = a3 + 48
    for bar, chord in enumerate(("Dm", "Dm", "Bbm", "Bbm", "F#m", "F#m", "A7", "A7")):
        oompah(f + bar * 3, chord, (cravo,), 72)
    bell.play(f, "D4", 9, 70)
    return s


def matriarca():
    """A mãe da peste: marcha fúnebre e pesada, sinos, e uma canção de ninar que ela não esqueceu."""
    s = Song("matriarca", bpm=96, intro=4, body=48, loudness=-15, room=3.6)
    low = s.part("celos_curto", 1, 0.35, 0.3)
    bass = s.part("baixos_curto", 3, 0.25, 0.25)
    mid = s.part("violas_curto", 0, 0.1, 0.3)
    drone = s.part("baixos", -3, 0.25, 0.4)
    cluster = s.part("violas_trem", -3, 0.2, 0.6)
    glass = s.part("violinos_trem", -6, -0.35, 0.6)
    violins = s.part("violinos", 4, -0.4, 0.45)
    bones = s.part("trombones", -4, 0.3, 0.45)
    tuba = s.part("tuba", -2, 0.1, 0.4)
    horns = s.part("trompas", -1, -0.3, 0.5)
    choir = s.part("coro", 0, 0, 0.7)
    voice = s.part("vozes", -1, -0.1, 0.8)
    box = s.part("celesta", 3, 0.3, 0.8, loose=0.014)
    bell = s.part("sinos_tubulares", -5, 0.25, 0.7)
    church = s.part("sino", -9, -0.25, 0.9)
    taiko = s.part("taiko", 2, 0, 0.45)
    timpani = s.part("timpanos", 1, -0.1, 0.45)
    kit = s.part("percussao", -4, 0, 0.55)

    # Mi frígio. A canção de ninar e a harmonia dela.
    lullaby = ("B4:1.5 C5:0.5 B4:1 G4:1 | A4:2 F4:2 | G4:1.5 A4:0.5 G4:1 E4:1 | F4:4 |"
               "B4:1.5 C5:0.5 B4:1 G4:1 | D5:2 C5:2 | Bb4:2 A4:1 F4:1 | E4:4")
    chords = (("E2", "G3 B3 E4"), ("F2", "A3 C4 F4"), ("C2", "G3 C4 E4"), ("D2", "A3 D4 F4"),
              ("E2", "G3 B3 E4"), ("A1", "A3 C4 E4"), ("Bb1", "Bb3 D4 F4"), ("E2", "G3 B3 E4"))

    def drag(beat, root, force=96, brass=False):
        """Um passo dela: duas pancadas, um arrasto e a queda num trítono."""
        for at, step, length, loud in ((0, 0, 0.8, 16), (1, 0, 0.4, -8), (1.5, 1, 0.4, 2), (2, 0, 0.8, 10), (3, 6, 0.8, 4)):
            value = root + step if step != 6 else root - 6
            bass.play(beat + at, [value if value >= 28 else value + 12], length, force + loud)
            low.play(beat + at, [value + 12], length, force + loud - 4)
            if brass:
                bones.play(beat + at, [value + 12], length, 100)
                tuba.play(beat + at, [value if value >= 28 else value + 12], length, 100)

    def steps(beat, level):
        """Tambores: as quatro mãos caindo."""
        taiko.play(beat, "C3", 2, 104 + 4 * level)
        taiko.play(beat + 2, "C3", 2, 90 + 4 * level)
        kit.play(beat, [36], 2, 100)
        if level >= 2:
            for at in (1.5, 2.75, 3, 3.5):
                taiko.play(beat + at, "G3", 1, 64 + 6 * level)
        if level >= 3:
            timpani.play(beat, "E2", 1.5, 104)
            timpani.play(beat + 2, "E2", 0.9, 90)
            timpani.play(beat + 3, "Bb1", 0.9, 98)

    # Entrada: sobe do rio.
    drone.play(0, "E2", 16)
    drone.swell((0, 20), (12, 112), (16, 90))
    cluster.play(0, "B3 C4 E4 F4", 16)
    cluster.swell((0, 5), (8, 50), (15, 120), (15.9, 10))
    for beat, force in ((0, 80), (4, 92), (8, 104), (10, 96), (12, 112), (13, 100), (14, 112), (14.5, 100), (15, 116), (15.5, 110)):
        taiko.play(beat, "C3", 2, force)
    bones.play(8, "E2 Bb2", 7.6)
    bones.swell((0, 20), (8, 24), (15.5, 120), (16, 100))
    church.play(0, "E3", 8, 90)
    church.play(8, "E3", 8, 100)

    # A: ela anda. Cordas graves, sinos, e da segunda vez o coro responde.
    a = 16
    kit.play(a, [49], 5, 108)
    for bar in range(16):
        beat = a + bar * 4
        drag(beat, 40 if bar % 4 != 3 else 41, 92 if bar < 8 else 100, bar >= 8)
        steps(beat, 1 if bar < 4 else 2)
        if bar % 4 == 0:
            bell.play(beat, "E4", 6, 92)
        if bar % 4 == 2:
            church.play(beat, "B2", 6, 84)
        for k in range(8):
            if bar >= 4:
                mid.play(beat + k * 0.5, "E3 F3" if k % 4 == 3 else "E3", 0.35, 84 if k % 2 == 0 else 64)
    bones.swell((a, 102), (a + 64, 108))
    tuba.swell((0, 90), (a, 100), (a + 64, 108))
    chant = "E4+B3:3 F4+C4:1 | E4+B3:4 | G4+D4:2 F4+C4:2 | E4+B3:4"
    for k, lift in enumerate((0, 0, 0, 5)):
        choir.line(a + k * 16, chant, up=lift - (12 if k == 0 else 0))
        top = (64, 84, 98, 116)[k]
        choir.swell((a + k * 16, top - 16), (a + k * 16 + 8, top), (a + k * 16 + 15.9, top - 20))

    # B: a canção de ninar. Quase tudo para; só o peso dela continua.
    b = a + 64
    drone.play(b, "E2", 16.1)
    drone.play(b + 16, "D2", 8.1)
    drone.play(b + 24, "E2", 8)
    drone.swell((a, 0), (b - 1, 0), (b, 60), (b + 16, 78), (b + 31.9, 50))
    box.line(b, lullaby, 88, legato=1.8, up=12)
    voice.line(b + 16, "B4:1.5 C5:0.5 B4:1 G4:1 | D5:2 C5:2 | Bb4:2 A4:1 F4:1 | E4:4")
    voice.swell((0, 0), (b + 16, 60), (b + 22, 104), (b + 31.9, 30))
    glass.play(b, "B5 C6", 32)
    glass.swell((0, 0), (b, 6), (b + 12, 46), (b + 20, 26), (b + 31, 90), (b + 32, 0))
    for bar in range(0, 8, 2):
        taiko.play(b + bar * 4, "C3", 3, 92)
        taiko.play(b + bar * 4 + 0.75, "C3", 3, 64)
        church.play(b + bar * 4, "E3", 6, 78)
    for bar, (root, names) in enumerate(chords):
        mid.play(b + bar * 4 + 1, names, 0.5, 56)
        mid.play(b + bar * 4 + 3, names, 0.5, 48)

    # C: o grito. Tudo sobe de meio em meio tom.
    c = b + 32
    kit.play(c, [49, 36], 5, 112)
    for bar in range(8):
        beat = c + bar * 4
        root = 40 + bar // 2
        drag(beat, root, 98, True)
        steps(beat, 2)
        notes = [root + 12, root + 13, root + 18]
        for k in range(8):
            mid.play(beat + k * 0.5, [notes[(0, 1, 0, 2, 0, 1, 2, 1)[k]]], 0.4, 92 if k % 2 == 0 else 72)
        choir.play(beat, [root + 12, root + 19, root + 24], 2.05)
        choir.play(beat + 2, [root + 13, root + 19, root + 25], 2.05)
        horns.line(beat, "E4:0.75 F4:0.25 E4:1 Bb4:2", up=bar // 2)
    choir.swell((c, 84), (c + 30, 124), (c + 32, 104))
    horns.swell((0, 90), (c, 92), (c + 30, 124), (c + 32, 104))
    bones.swell((c, 100), (c + 30, 122), (c + 32, 108))
    tuba.swell((c, 100), (c + 32, 110))
    cluster.play(c + 16, "B4 C5 F5", 15.9)
    cluster.swell((b, 0), (c + 16, 10), (c + 31, 122), (c + 32, 0))

    # D: a canção de ninar vira marcha, com a orquestra inteira.
    d = c + 32
    for turn in (0, 1):
        at = d + turn * 32
        violins.line(at, lullaby, up=12)
        horns.line(at, lullaby)
        if turn:
            voice.line(at, lullaby, up=12)
        for bar, (root, names) in enumerate(chords):
            beat = at + bar * 4
            value = pitch(root)
            for k, loud in ((0, 112), (1, 84), (1.5, 92), (2, 106), (3, 98)):
                bass.play(beat + k, [value if value >= 28 else value + 12], 0.45, loud)
                low.play(beat + k, [value + 12], 0.45, loud)
            bones.play(beat, [value + 12, value + 19], 3.9)
            tuba.play(beat, [value if value >= 28 else value + 12], 3.9)
            choir.play(beat, [p + 12 * turn for p in pitches(names)], 4.05)
            notes = pitches(names)
            for k in range(8):
                mid.play(beat + k * 0.5, [notes[(0, 1, 2, 1)[k % 4]]], 0.4, 92 if k % 2 == 0 else 72)
            steps(beat, 3)
            if bar % 4 == 0:
                kit.play(beat, [49], 5, 112)
                bell.play(beat, "E4" if bar == 0 else "B3", 6, 104)
    for part, top in ((violins, 122), (horns, 116), (bones, 108), (tuba, 108), (choir, 118)):
        part.swell((d, top - 14), (d + 20, top), (d + 32, top - 12), (d + 52, top + 4), (d + 63.9, top - 18))
    voice.swell((d, 0), (d + 31.9, 0), (d + 32, 104), (d + 54, 120), (d + 63.9, 60))
    return s


# O tema de Jonathan é o de Matteo virado de cabeça para baixo: os dois saíram da mesma Ordem.
JONATHAN = ("C#5:2 F#4:2 | G4:1 F#4:1 A4:2 | B4:1.5 A4:0.5 C#5:2 | D5:4 |"
            "C#5:2 F4:2 | F#4:1 G#4:1 B4:2 | A4:1.5 B4:0.5 D5:2 | C#5:4")


def floresta():
    """Floresta enfeitiçada: harpa em roda, corne-inglês, madeira que range. O tema de Jonathan aparece de longe."""
    s = Song("floresta", bpm=63, intro=4, body=64, loudness=-21, room=4.2, bar=3)
    basses = s.part("baixos", -4, 0.3, 0.4)
    cellos = s.part("celos", -5, 0.35, 0.5)
    violas = s.part("violas_trem", -7, 0.15, 0.7)
    glass = s.part("violinos", -7, -0.4, 0.8)
    harp = s.part("harpa", 0, -0.25, 0.6, loose=0.018)
    horn = s.part("corne", -2, -0.15, 0.65)
    flute = s.part("flauta", -9, 0.35, 0.85)
    clarinet = s.part("clarinete", -6, 0.2, 0.6)
    pizz = s.part("celos_pizz", 1, 0.3, 0.6, loose=0.014)
    celesta = s.part("celesta", -3, 0.4, 0.9, loose=0.02)
    voices = s.part("vozes", -8, 0, 0.9)
    wood = s.part("taiko", -3, -0.3, 0.9)

    def breath(part, beat, names, length, top):
        part.play(beat, names, length)
        part.swell((beat - 0.01, 2), (beat + length * 0.5, top), (beat + length - 0.05, 2))

    # Fá sustenido menor com a segunda abaixada. Cada linha: baixo, violoncelo e a roda da harpa.
    wheel = (("F#1", "C#3", "F#3 C#4 A4"), ("F#1", "C#3", "F#3 C#4 G4"), ("B1", "D3", "F#3 B3 D4"), ("F#1", "C#3", "A3 C#4 F#4"),
             ("D2", "A2", "F#3 A3 D4"), ("G1", "B2", "G3 B3 D4"), ("C#2", "G#2", "F3 G#3 C#4"), ("F#1", "C#3", "F#3 A3 C#4"))
    breath(basses, 0, "F#1", 11, 56)
    harp.line(6, "F#3:1 C#4:1 A4:4", 46, legato=2)
    b = 12
    for group in range(32):  # cada acorde dura dois compassos
        beat = b + group * 6
        low, cello, arp = wheel[group % 8]
        section = group // 8
        if group % 2 == 0:
            breath(basses, beat, low, 11, 62)
        if section in (1, 3):
            breath(cellos, beat, cello, 5.9, 54)
        if section == 2 and group % 4:  # no meio a harpa se cala e volta aos pedaços
            continue
        notes = arp.split()
        harp.line(beat, f"{notes[0]}:1 {notes[1]}:1 {notes[2]}:4", 56, legato=1.9)
        if section in (1, 3):
            harp.line(beat + 3, f"-:1 {notes[1]}:1 {notes[0]}:1", 44, legato=1.9)
            pizz.play(beat, low.replace("1", "2") if low[-1] == "1" else low, 1, 62)
    # O corne-inglês canta; a flauta, longe, responde com o tema de Jonathan.
    first = b + 24
    end = horn.line(first, "C#4:3 D4:2 C#4:1 A3:3 B3:2 A3:1 G#3:3 F3:3 | -:6 | F#4:3 E4:2 D4:1 C#4:4 G3:2 F#3:6")
    horn.swell((0, 0), (first, 30), (first + 6, 92), (first + 17.9, 20), (first + 24, 36), (first + 30, 98), (end - 1, 8), (end, 0))
    answer = b + 66
    end = flute.line(answer, "C#5:3 F#4:3 G4:2 F#4:1 A4:5")
    flute.swell((0, 0), (answer, 20), (answer + 6, 86), (end, 0))
    middle = b + 96
    for beat, names, top in ((0, "F#3 C#4 G4", 60), (18, "D4 F#4 A4", 64), (42, "C#4 F#4 A4", 58)):
        breath(voices, middle + beat, names, 11, top)
    end = clarinet.line(middle + 6, "F#3:2 G3:1 F#3:3 | D3:2 F#3:1 C#3:6")
    clarinet.swell((0, 0), (middle + 6, 20), (middle + 10, 82), (end, 0))
    end = flute.line(middle + 33, "C#5:3 F4:3 F#4:1.5 G#4:1.5 A4:5")
    flute.swell((middle + 33, 20), (middle + 40, 84), (end, 0))
    second = b + 144
    end = horn.line(second, "C#4:3 D4:2 C#4:1 A3:3 B3:2 A3:1 D4:3 F#4:3 | -:3 A4:3 | F#4:2 D4:1 A3:3 | G4:3 B3:3 | C#4:3 F4:3 | F#4:5")
    horn.swell((second, 30), (second + 6, 94), (second + 17.9, 30), (second + 21, 40), (second + 27, 102), (end - 2, 20), (end, 0))
    for beat, note, top in ((18, "G5", 44), (52, "C#6", 46), (92, "G5", 50), (118, "D6", 46), (160, "F#6", 42), (178, "G5", 48)):
        breath(glass, b + beat, note, 9, top)
    for beat, names in ((44, "C#4 D4"), (84, "F#3 G3"), (126, "F4 F#4"), (170, "C#4 D4")):
        breath(violas, b + beat, names, 7, 62)
    for beat, text in ((20, "C#6:0.5 A5:0.5 G5:3"), (61, "F#6:1 D6:3"), (104, "G5:0.5 C#6:0.5 F#6:4"), (140, "B5:1 G#5:3"), (183, "A5:0.5 G5:0.5 F#5:3")):
        celesta.line(b + beat, text, 50, legato=2)
    for beat in (11, 40.5, 71, 95.5, 113, 133, 158.5, 186):
        wood.play(b + beat, "E4", 1, 52)
        wood.play(b + beat + 0.4, "C4", 1, 38)
    return s


def jonathan():
    """O traidor da Ordem: cantochão e órgão por cima de um redemoinho de cordas em tercinas."""
    s = Song("jonathan", bpm=126, intro=5, body=60, loudness=-15, room=3.2)
    organ = s.part("orgao", -6, 0, 0.5)
    runs = s.part("violinos_curto", 1, -0.4, 0.35)
    swirl = s.part("violas_curto", 0, 0.15, 0.3)
    low = s.part("celos_curto", 1, 0.35, 0.3)
    bass = s.part("baixos_curto", 2, 0.25, 0.25)
    violins = s.part("violinos", 6, -0.45, 0.45)
    violins2 = s.part("violinos2", 3, -0.2, 0.45)
    fiddle = s.part("violino_solo", -1, -0.2, 0.55)
    horns = s.part("trompas", 0, -0.3, 0.5)
    bones = s.part("trombones", -6, 0.3, 0.45)
    choir = s.part("coro", 0, 0, 0.65)
    harp = s.part("harpa", 0, 0.35, 0.6)
    bell = s.part("sinos_tubulares", -6, 0.3, 0.7)
    taiko = s.part("taiko", 1, 0, 0.35)
    timpani = s.part("timpanos", 0, 0.1, 0.4)
    kit = s.part("percussao", -4, 0, 0.5)
    third = 1 / 3

    chords = (("F#1", "A3 C#4 F#4"), ("G1", "B3 D4 G4"), ("B1", "B3 D4 F#4"), ("D2", "A3 D4 F#4"),
              ("C#2", "G#3 C#4 F4"), ("B1", "B3 D4 F#4"), ("D2", "A3 D4 F#4"), ("C#2", "G#3 C#4 F4"))

    def whirl(beat, names, parts, force, up=0):
        """Um compasso de tercinas subindo e descendo pelo acorde."""
        notes = pitches(names)
        ladder = notes + [n + 12 for n in notes]
        for k in range(12):
            for part in parts:
                part.play(beat + k * third, [ladder[(0, 1, 2, 3, 4, 5, 4, 3, 2, 1, 2, 1)[k]] + up], 0.28, force + (16 if k % 3 == 0 else -8))

    def pulse(beat, root, force):
        value = pitch(root)
        value = value if value >= 28 else value + 12
        for k in range(4):
            bass.play(beat + k, [value], 0.5, force + (10 if k % 2 == 0 else 0))
            low.play(beat + k, [value + 12], 0.3, force + 6)
            low.play(beat + k + 2 * third, [value + 12 + (7 if k % 2 else 0)], 0.28, force - 10)

    def drums(beat, level):
        taiko.play(beat, "C3", 1, 96 + 5 * level)
        taiko.play(beat + 2, "C3", 1, 84 + 5 * level)
        for k in (1 + 2 * third, 3, 3 + 2 * third):
            taiko.play(beat + k, "G3", 0.5, 60 + 8 * level)
        if level >= 2:
            kit.play(beat, [36], 1, 104)
            timpani.play(beat, "F#2", 1, 92)
            timpani.play(beat + 2 + 2 * third, "C#2", 0.6, 84)
            timpani.play(beat + 3, "C#2", 0.9, 94)

    # Entrada: a missa começa errada.
    organ.play(0, "F#2 C#3 F#3 A3 C#4", 7.8, 90)
    organ.play(8, "G2 D3 G3 B3 D4", 7.8, 94)
    organ.play(16, "C#2 C#3 G#3 B3 F4", 3.6, 100)
    choir.line(4, "C#4:1 C#4:1 D4:1 C#4:1 | B3:2 D4:2 | C#4:1 C#4:1 B3:1 D4:1 | C#4+F4:3.6")
    choir.swell((0, 30), (4, 64), (12, 90), (18, 122), (19.8, 90))
    bell.play(0, "F#4", 7, 92)
    bell.play(8, "F#4", 7, 98)
    for k in range(12):
        runs.play(16 + k * third, [61 + (0, 1, 4, 5, 7, 8, 11, 12, 13, 16, 17, 19)[k]], 0.28, 70 + 4 * k)
        taiko.play(16 + k * third, "C3" if k % 3 == 0 else "G3", 0.5, 64 + 4 * k)

    # A: cantochão sobre o redemoinho.
    a = 20
    kit.play(a, [49], 4, 104)
    chant = ("F#4:1 F#4:1 G4:1 F#4:1 | F#4:1 E4:1 D4:2 | F#4:1 F#4:1 A4:1 B4:1 | A4:1 G4:1 F#4:2 |"
             "C#4:1 C#4:1 D4:1 C#4:1 | F#4:1 G4:1 B4:2 | A4:1 G4:1 F#4:1 D4:1 | C#4:4")
    for bar in range(16):
        beat = a + bar * 4
        root, names = chords[bar % 8]
        whirl(beat, names, (swirl,) if bar < 8 else (swirl, runs), 78 if bar < 8 else 84, 0 if bar < 8 else 12)
        pulse(beat, root, 92)
        drums(beat, 1)
        organ.play(beat, [pitch(root) + 12], 3.95, 84)
    for turn in (0, 1):
        choir.line(a + turn * 32, chant)
        choir.line(a + turn * 32, chant, up=-12 if turn == 0 else -5)
    choir.swell((a, 78), (a + 14, 96), (a + 32, 88), (a + 56, 112), (a + 64, 96))

    # B: o tema dele nas trompas.
    b = a + 64
    horns.line(b, JONATHAN, up=-12)
    horns.line(b, JONATHAN)
    horns.swell((0, 90), (b, 100), (b + 14, 118), (b + 18, 100), (b + 30, 122), (b + 32, 90))
    for bar, (root, names) in enumerate(chords):
        beat = b + bar * 4
        whirl(beat, names, (swirl, runs), 84, 12)
        pulse(beat, root, 98)
        drums(beat, 2)
        bones.play(beat, [pitch(root) + 12, pitch(root) + 19], 3.8)
        if bar % 4 == 0:
            bell.play(beat, "F#4", 6, 96)
            kit.play(beat, [49], 4, 96)
    bones.swell((0, 90), (b, 92), (b + 32, 106))

    # C: a voz dele de perto. Violino sozinho, harpa, e o começo do tema de Matteo embaixo.
    c = b + 32
    fiddle.line(c, JONATHAN)
    fiddle.swell((0, 0), (c, 76), (c + 14, 112), (c + 17, 80), (c + 28, 118), (c + 32, 60))
    for bar, (root, names) in enumerate(chords):
        beat = c + bar * 4
        notes = pitches(names)
        for k in range(6):
            harp.play(beat + k * 2 * third, [(notes + [n + 12 for n in notes])[(0, 1, 2, 4, 2, 1)[k]]], 1.5, 70)
        organ.play(beat, [pitch(root) + 12, pitch(root) + 24], 3.95, 62)
        taiko.play(beat, "C3", 2, 84)
        bass.play(beat, [pitch(root) + (12 if pitch(root) < 28 else 0)], 0.8, 84)
        if bar >= 4:
            whirl(beat, names, (swirl,), 52 + 6 * (bar - 4))
    horns.line(c, "F#3:2 C#4:2 | C4:1 B3:1 G3:2 | F#3:1.5 G#3:0.5 B3:2 | A3:4 | G#3:2 F3:2 | F#3:1 G#3:1 B3:2 | A3:1.5 G#3:0.5 F#3:2 | F3:4")
    horns.swell((c + 0.01, 56), (c + 28, 82), (c + 32, 92))

    # D: ele sai do chão. Tudo gira e sobe.
    d = c + 32
    for bar in range(12):
        beat = d + bar * 4
        lift = bar // 2
        names = [54 + lift, 57 + lift, 60 + lift]
        ladder = names + [n + 12 for n in names]
        for k in range(12):
            note = ladder[(0, 2, 1, 3, 2, 4, 3, 5, 4, 3, 2, 1)[k]]
            runs.play(beat + k * third, [note + 12], 0.28, 88 + bar if k % 3 == 0 else 70 + bar)
            swirl.play(beat + k * third, [note], 0.28, 86 + bar if k % 3 == 0 else 66 + bar)
        pulse(beat, "F#1", 94 + bar)
        drums(beat, 1 if bar < 4 else 2)
        choir.play(beat, [n + 12 * (bar >= 6) for n in names], 4.05)
        if bar % 2 == 0:
            bones.play(beat, [42, 48], 7.6)
            bones.swell((beat, 70 + 3 * bar), (beat + 5, 100 + 2 * bar), (beat + 7.9, 76 + 2 * bar))
            organ.play(beat, [42, 54 + lift], 7.8, 82)
    choir.swell((d, 64), (d + 24, 92), (d + 46, 126), (d + 48, 104))

    # E: a Ordem inteira contra um homem só.
    e = d + 48
    kit.play(e, [49, 36], 5, 118)
    for turn in (0, 1):
        at = e + turn * 32
        violins.line(at, JONATHAN, up=12)
        violins2.line(at, JONATHAN)
        horns.line(at, JONATHAN, up=-12 if turn == 0 else 0)
        if turn:
            fiddle.line(at, "F#5:2 C#6:2 | B5:1 A5:1 G5:2 | F#5:1.5 G5:0.5 B5:2 | A5:4 |"
                            "F5:2 G#5:2 | B5:2 F#5:2 | A5:1 B5:1 D6:2 | C#6:4")  # Matteo responde por cima
        for bar, (root, names) in enumerate(chords):
            beat = at + bar * 4
            whirl(beat, names, (swirl, runs) if turn else (swirl,), 90, 12)
            pulse(beat, root, 106)
            drums(beat, 3)
            choir.play(beat, [p + 12 * turn for p in pitches(names)], 4.05)
            bones.play(beat, [pitch(root) + 12, pitches(names)[0]], 3.8)
            organ.play(beat, [pitch(root) + 12] + pitches(names), 3.9, 86)
            if bar % 4 == 0:
                bell.play(beat, "F#4" if bar == 0 else "C#4", 6, 104)
                kit.play(beat, [49], 4, 108)
    for part, top in ((violins, 120), (violins2, 116), (horns, 116), (bones, 104), (choir, 114)):
        part.swell((e, top - 14), (e + 14, top), (e + 32, top - 10), (e + 56, top + 4), (e + 63.9, top - 20))
    fiddle.swell((e, 0), (e + 31.9, 0), (e + 32, 100), (e + 56, 124), (e + 63.9, 80))
    return s


def cacador():
    """O caçador da cidade: caçada a galope em seis por oito. O tema de Matteo foge, e uma cópia dele vem atrás, em cânone."""
    s = Song("cacador", bpm=186, intro=8, body=112, loudness=-15, room=2.8, bar=3)
    low = s.part("celos_curto", 1, 0.35, 0.25)
    bass = s.part("baixos_curto", 3, 0.25, 0.2)
    mid = s.part("violas_curto", 0, 0.1, 0.3)
    runs = s.part("violinos_curto", 2, -0.4, 0.35)
    violins = s.part("violinos", 4, -0.45, 0.4)
    chaser = s.part("violas", 1, 0.45, 0.4)
    fiddle = s.part("violino_solo", -1, -0.3, 0.5)
    cello = s.part("celo_solo", 0, 0.35, 0.5)
    bassoon = s.part("fagote", -3, 0.15, 0.45)
    horns = s.part("trompas", -1, -0.3, 0.5)
    bones = s.part("trombones", -4, 0.3, 0.45)
    choir = s.part("coro", -1, 0, 0.6)
    pizz = s.part("celos_pizz", 3, 0.25, 0.45)
    cluster = s.part("violinos_trem", -4, -0.2, 0.6)
    bell = s.part("sinos_tubulares", -6, 0.3, 0.7)
    taiko = s.part("taiko", 1, 0, 0.35)
    timpani = s.part("timpanos", 0, -0.1, 0.4)
    kit = s.part("percussao", -4, 0, 0.45)

    chords = {"Dm": ("D2", "A3 D4 F4"), "A7": ("A1", "A3 C#4 G4"), "Bb": ("Bb1", "Bb3 D4 F4"), "Gm": ("G1", "Bb3 D4 G4")}
    # O tema de Matteo no passo da caçada, e a harmonia dele.
    hunted = ("D4:3 | A4:3 | G#4:1.5 A4:1.5 | F4:3 | E4:2 F4:1 | D4:3 | C#4:6 |"
              "D4:3 | Bb4:3 | A4:1.5 G4:1.5 | E4:3 | F4:2 E4:1 | C#4:3 | D4:6")
    path = "Dm Dm Dm Dm Bb Bb A7 A7 Gm Gm A7 A7 A7 A7 Dm Dm".split()
    # Ré menor e lá com sétima se alternam, então a cópia pode entrar dois compassos depois e ainda combinar.
    chase = ("D5:1 A4:0.5 D5:1 F5:0.5 | E5:1 C#5:0.5 A4:1.5 | F5:1 D5:0.5 A5:1 F5:0.5 | G5:1 E5:0.5 C#5:1.5 |"
             "A5:1 G#5:0.5 A5:1 F5:0.5 | E5:1 G5:0.5 Bb5:1 A5:0.5 | F5:1 E5:0.5 D5:1 F5:0.5 | E5:1 C#5:0.5 A4:1.5")
    call = "D4:0.5 D4:0.5 D4:0.5 A4:1.5 | A4:1 F4:0.5 D4:1.5"

    def gallop(beat, chord, force=90, upper=True):
        """Um compasso de galope: grave nos dois apoios, resposta nas colcheias."""
        root, names = chords[chord]
        value = pitch(root)
        for k in (0, 1.5):
            bass.play(beat + k, [value if value >= 28 else value + 12], 0.6, force + (14 if k == 0 else 4))
        for k, loud in ((0, 12), (1, -8), (1.5, 6), (2.5, -6)):
            low.play(beat + k, [value + 12], 0.35, force + loud)
        if upper:
            for k in (0.5, 1, 2, 2.5):
                mid.play(beat + k, names, 0.3, force - 22)

    def drums(beat, level, odd):
        taiko.play(beat, "C3", 1, 90 + 6 * level)
        if level >= 1:
            taiko.play(beat + 1.5, "C3", 1, 74 + 6 * level)
            taiko.play(beat + 2.5, "G3", 0.5, 62 + 6 * level)
        if level >= 2:
            for k, loud in ((0, 74), (1, 52), (1.5, 66), (2, 50), (2.5, 60)):
                kit.play(beat + k, [38], 0.3, loud)
        if level >= 3:
            timpani.play(beat, "D2" if odd else "A2", 1, 100)
            timpani.play(beat + 1.5, "A2" if odd else "D2", 0.8, 84)

    def shots(beat):
        """As duas bestas: dois estalos secos."""
        for k in (0, 0.5):
            kit.play(beat + k, [40], 0.4, 118)
            taiko.play(beat + k, "C4", 0.4, 112)

    # Entrada: a trompa de caça chama, longe e depois perto.
    horns.line(0, call)
    horns.line(6, call, up=5)
    horns.line(12, "D4:0.5 D4:0.5 D4:0.5 A4:1.5 | A4+D4:3 | Bb4+E4:3 | A4+C#4:3")
    horns.swell((0, 44), (5, 62), (6, 78), (11, 92), (12, 104), (18, 96), (23, 124), (24, 104))
    cluster.play(0, "A4 Bb4", 23)
    cluster.swell((0, 6), (12, 40), (22.5, 116), (23.5, 0))
    for bar in range(4, 8):
        for k in range(6):
            taiko.play(bar * 3 + k * 0.5, "C3" if k % 3 == 0 else "G3", 0.5, 52 + bar * 6 + (14 if k % 3 == 0 else 0))
    shots(23)

    # A: a caçada sai. Galope, trompas em quintas.
    a = 24
    kit.play(a, [49, 36], 4, 108)
    for bar in range(16):
        beat = a + bar * 3
        gallop(beat, ("Dm", "Dm", "Bb", "A7")[bar // 2 % 4], 88 + bar // 2)
        drums(beat, 1 if bar < 8 else 2, bar % 2 == 0)
        if bar % 8 == 7:
            shots(beat + 2)
    for at, notes in ((12, "F4+Bb4:0.5 F4+Bb4:0.5 F4+Bb4:0.5 D5+Bb4:1.5 | D5+Bb4:1 Bb4+F4:0.5 F4+D4:1.5 | E4+A4:3 | C#5+A4:3"),
                      (24, "D4+A4:0.5 D4+A4:0.5 D4+A4:0.5 D5+A4:1.5 | D5+A4:1 A4+F4:0.5 F4+D4:1.5 | A4+F4:3 | D5+A4:3"),
                      (36, "D5+Bb4:0.5 D5+Bb4:0.5 D5+Bb4:0.5 F5+D5:1.5 | F5+D5:1 D5+Bb4:0.5 Bb4+F4:1.5 | C#5+A4:3 | E5+A4:3")):
        horns.line(a + at, notes)
    horns.swell((a + 12, 92), (a + 22, 110), (a + 24, 96), (a + 34, 112), (a + 36, 104), (a + 47, 122), (a + 48, 90))

    # B: o cânone. Violinos fogem, violas vêm dois compassos atrás.
    b = a + 48
    for bar in range(16):
        beat = b + bar * 3
        gallop(beat, "Dm" if bar % 2 == 0 else "A7", 84, bar >= 8)
        drums(beat, 1 if bar < 8 else 2, bar % 2 == 0)
    violins.line(b, chase)
    violins.line(b + 24, chase)
    chaser.line(b + 6, chase, up=-12)
    chaser.line(b + 30, chase[:chase.rindex("F5:1 E5:0.5")].rstrip(" |"), up=-12)
    violins.swell((0, 90), (b, 96), (b + 20, 116), (b + 24, 100), (b + 44, 120), (b + 48, 100))
    chaser.swell((0, 90), (b + 6, 102), (b + 26, 120), (b + 30, 106), (b + 47, 124))

    # C: o tema de Matteo inteiro nos metais, com as cordas correndo por cima.
    c = b + 48
    kit.play(c, [49, 36], 4, 112)
    bones.line(c, hunted, up=-12)
    horns.line(c, hunted)
    bones.swell((0, 90), (c, 98), (c + 18, 114), (c + 24, 98), (c + 40, 118), (c + 48, 92))
    horns.swell((c, 102), (c + 18, 116), (c + 24, 102), (c + 40, 124), (c + 47.9, 92))
    for bar, chord in enumerate(path):
        beat = c + bar * 3
        gallop(beat, chord, 92)
        drums(beat, 3, bar % 2 == 0)
        notes = pitches(chords[chord][1])
        ladder = notes + [n + 12 for n in notes]
        for k in range(6):
            runs.play(beat + k * 0.5, [ladder[((0, 2, 1, 3, 2, 4), (5, 3, 4, 2, 3, 1))[bar % 2][k]] + 12], 0.34, 88 if k % 3 == 0 else 68)
        if bar % 4 == 0:
            bell.play(beat, "D4" if chord == "Dm" else "A3", 5, 92)

    # D: os dois se escondem na neblina. Passos em pizzicato, e cada frase recebe a resposta do outro.
    d = c + 48
    for bar in range(16):
        beat = d + bar * 3
        chord = ("Dm", "Dm", "Bb", "A7")[bar // 2 % 4]
        root = pitch(chords[chord][0]) + 12
        pizz.play(beat, [root], 0.6, 96)
        pizz.play(beat + 1.5, [root + 7], 0.6, 74)
        if bar % 2:
            pizz.play(beat + 2.5, [root + 6], 0.5, 66)
        taiko.play(beat, "C3", 2, 66 + bar)
        taiko.play(beat + 0.5, "C3", 2, 44 + bar)
        if bar % 4 == 3:
            shots(beat + 2)
    fiddle.line(d, "D5:1 A4:0.5 D5:1 F5:0.5 | A5:1 G#5:0.5 A5:1.5 | -:6 | F5:1 D5:0.5 Bb5:1 F5:0.5 | D5:3 | -:6 |"
                   "A5:1 F5:0.5 D5:1 F5:0.5 | A5:1 G#5:0.5 D6:1.5 | -:6 | D6:1 Bb5:0.5 F5:1 D5:0.5 | Bb4:3 | -:6")
    cello.line(d, "-:6 | D3:1 A2:0.5 D3:1 F3:0.5 | A3:1 G#3:0.5 A3:1.5 | -:6 | E3:1 C#3:0.5 A3:1 G3:0.5 | E3:3 |"
                  "-:6 | A3:1 F3:0.5 D3:1 F3:0.5 | A3:1 G#3:0.5 D4:1.5 | -:6 | C#4:1 A3:0.5 G3:1 E3:0.5 | A2:3")
    fiddle.swell((0, 0), (d, 84), (d + 24, 98), (d + 48, 112))
    cello.swell((0, 0), (d, 88), (d + 24, 102), (d + 48, 118))
    bassoon.line(d + 24, "D3:3 | D3:3 | F3:3 | F3:3 | Bb2:3 | D3:3 | C#3:3 | E3:3")
    bassoon.swell((0, 0), (d + 24, 60), (d + 47, 96), (d + 48, 0))
    cluster.play(d + 24, "D5 Eb5", 23.5)
    cluster.swell((c, 0), (d + 24, 4), (d + 47, 112), (d + 47.5, 0))

    # E: o cânone aperta. Três vozes, cada uma no encalço da outra.
    e = d + 48
    kit.play(e, [49, 36], 4, 112)
    for bar in range(16):
        beat = e + bar * 3
        gallop(beat, "Dm" if bar % 2 == 0 else "A7", 92 + bar // 2, True)
        drums(beat, 2 if bar < 8 else 3, bar % 2 == 0)
        choir.play(beat, ("A3 D4 F4" if bar < 8 else "D4 F4 A4") if bar % 2 == 0 else ("A3 C#4 E4" if bar < 8 else "C#4 G4 A4"), 3.05)
    for at in (0, 24):
        violins.line(e + at, chase)
        chaser.line(e + 6 + at, chase if at == 0 else chase[:chase.rindex("F5:1 E5:0.5")].rstrip(" |"), up=-12)
    horns.line(e + 12, chase, up=-12)
    horns.line(e + 36, "D4:1 A3:0.5 D4:1 F4:0.5 | E4:1 C#4:0.5 A3:1.5 | F4:1 D4:0.5 A4:1 F4:0.5 | G4:1 E4:0.5 C#4:1.5")
    violins.swell((e, 102), (e + 24, 110), (e + 47, 124))
    chaser.swell((e + 6, 108), (e + 47, 126))
    horns.swell((e + 11, 90), (e + 12, 94), (e + 36, 108), (e + 47, 124))
    choir.swell((0, 0), (e, 60), (e + 24, 86), (e + 46, 122), (e + 48, 100))

    # F: o confronto. O tema de Matteo em cima, a trompa de caça embaixo, coro e sinos.
    f = e + 48
    for turn in (0, 1):
        at = f + turn * 48
        kit.play(at, [49, 36], 5, 118)
        violins.line(at, hunted, up=12 + 12 * turn)
        chaser.line(at, hunted, up=12 * turn)
        bones.line(at, hunted, up=-12)
        for bar, chord in enumerate(path):
            beat = at + bar * 3
            root, names = chords[chord]
            gallop(beat, chord, 98)
            drums(beat, 3, bar % 2 == 0)
            choir.play(beat, [p + 12 * turn for p in pitches(names)], 3.05)
            notes = pitches(names)
            if bar % 2 == 0:  # chamada de caça nas notas do acorde
                top = notes[1:]
                for k in (0, 0.5, 1):
                    horns.play(beat + k, top, 0.4, 100)
                horns.play(beat + 1.5, top, 2.9, 100)
            ladder = notes + [n + 12 for n in notes]
            for k in range(6):
                runs.play(beat + k * 0.5, [ladder[((0, 2, 1, 3, 2, 4), (5, 3, 4, 2, 3, 1))[bar % 2][k]] + 12], 0.34, 86 if k % 3 == 0 else 66)
            if bar % 4 == 0:
                bell.play(beat, "D4" if chord == "Dm" else "A3", 5, 104)
                kit.play(beat, [49], 4, 100)
        shots(at + 46.5)
    for part, top in ((violins, 122), (chaser, 118), (bones, 112), (horns, 106), (choir, 116)):
        part.swell((f, top - 14), (f + 40, top), (f + 48, top - 10), (f + 88, top + 4), (f + 95.9, top - 20))
    return s


SONGS = {song.__name__: song for song in (menu, exploracao, lobisomem, vampiro, matriarca, floresta, jonathan, cacador)}

if __name__ == "__main__":
    for chosen in sys.argv[1:] or SONGS:
        SONGS[chosen]().render()
