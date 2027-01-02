"""Monta os efeitos sonoros de sounds/. Uso: python3 tools/gerar_sons.py [nome ...]

Cada som é uma mistura em camadas de gravações CC0 (tools/fontes_sons/, ver CREDITOS.md) com graves e sopros
gerados aqui, mais o eco das ruas de pedra. Um som pode ter variações: nome.wav, nome_2.wav, nome_3.wav...;
Sfx.play sorteia uma delas. Os sons de LOOPS são .ogg e repetem sem emenda.

Nenhum som de ambiente tem notas nem pingos: um toque agudo repetido vira um sininho e cansa.

Precisa de ffmpeg, numpy e scipy.
"""
import subprocess
import sys
import wave
import zlib
from functools import lru_cache
from pathlib import Path

import numpy as np
from scipy.signal import butter, fftconvolve, sosfilt, sosfiltfilt

SR = 44100
ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "sounds"
SOURCES = ROOT / "tools" / "fontes_sons"
rng = np.random.default_rng(1)


# --- Blocos ---

@lru_cache(maxsize=None)
def _load(name):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", str(SOURCES / f"{name}.mp3"), "-ac", "1", "-ar", str(SR),
                          "-f", "f32le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, "f4").astype(float)


def band(x, lo=None, hi=None, order=2):
    if lo:
        x = sosfilt(butter(order, lo, "hp", fs=SR, output="sos"), x)
    if hi:
        x = sosfilt(butter(order, min(hi, 20000), "lp", fs=SR, output="sos"), x)
    return x


def rec(name, start=0.0, end=None, semi=0.0, lo=None, hi=None, fade=0.02):
    """Trecho de uma gravação, com a altura mudada em semitons (muda a duração junto), pico em 1."""
    x = _load(name)[int(start * SR):int(end * SR) if end else None]
    rate = 2 ** (semi / 12)
    if semi > 0:
        x = sosfiltfilt(butter(4, 19000 / rate, "lp", fs=SR, output="sos"), x)
    x = np.interp(np.arange(0, len(x) - 1, rate), np.arange(len(x)), x)
    x = band(x, lo, hi)
    ramp = min(int(fade * SR), len(x) // 2)
    x[:32] *= np.linspace(0, 1, 32)
    x[-ramp:] *= np.linspace(1, 0, ramp)
    return x / np.abs(x).max()


def peaked(x, at):
    """Desloca o som para o instante mais forte cair em `at`."""
    power = np.convolve(x ** 2, np.ones(882), "same")
    shift = int(at * SR) - int(np.argmax(power))
    if shift >= 0:
        return np.concatenate([np.zeros(shift), x])
    x = x[-shift:].copy()
    x[:220] *= np.linspace(0, 1, 220)
    return x


def around_peak(x, at, rise, fall):
    """Mantém só o auge de uma gravação de sopro, sem a cauda de chiado."""
    away = np.arange(len(x)) / SR - at
    return x * np.exp(-(away / np.where(away < 0, rise, fall)) ** 2)


def t(d):
    return np.arange(int(SR * d)) / SR


def white(d):
    return rng.standard_normal(int(SR * d))


def env(d, *points):
    """Curva por pontos (instante, valor), com cantos suaves."""
    at, value = zip(*points)
    return np.interp(t(d), at, value) ** 1.5


def thump(d, f0, f1, k):
    """Batida grave que cai de altura: o peso do golpe."""
    f = f1 + (f0 - f1) * np.exp(-t(d) * 28)
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.minimum(t(d) / 0.002, 1) * np.exp(-t(d) * k)


def air(d, peak, width, f_low, f_high):
    """Sopro de lâmina: ruído cuja faixa sobe até o auge do golpe e desce depois."""
    shape = np.exp(-((t(d) - peak) / width) ** 2)
    low, high = band(white(d), f_low * 0.6, f_low * 1.5), band(white(d), f_high * 0.6, f_high * 1.5)
    return (low / low.std() * shape ** 0.5 * (1 - 0.6 * shape) + high / high.std() * shape ** 2) / 4


def pad(d, notes, hi, attack, release):
    """Acorde abafado e sem ataque, como um coro ao longe."""
    x = np.zeros(len(t(d)))
    for f in notes:
        for detune in (-0.005, 0.0, 0.006):
            x += (t(d) * f * (1 + detune) + rng.random()) % 1 * 2 - 1
    x = band(x, 70, hi, 3)
    return x / np.abs(x).max() * np.clip(t(d) / attack, 0, 1) ** 1.5 * np.clip((d - t(d)) / release, 0, 1) ** 2


@lru_cache(maxsize=None)
def _room(size, dark):
    n = np.random.default_rng(9)
    d = size * 1.3
    tail = n.standard_normal(int(SR * d)) * np.exp(-t(d) * 6.9 / size)
    tail = band(tail, 120, dark) * np.clip(t(d) / 0.02, 0, 1)
    for delay in (0.013, 0.021, 0.034, 0.047, 0.068):  # paredes próximas
        tail[int(delay * SR)] += tail.std() * 22 * n.choice((-1, 1))
    return tail / np.sqrt((tail ** 2).sum())


def room(x, wet=0.16, size=0.7, dark=3200):
    """Eco de rua estreita de pedra."""
    tail = fftconvolve(x, _room(size, dark))
    tail[:len(x)] += x / max(wet, 1e-6)
    return tail * wet


def mix(*layers):
    """Camadas (som, volume[, instante])."""
    end = max(len(x) + int((rest[0] if rest else 0) * SR) for x, _, *rest in layers)
    out = np.zeros(end)
    for x, gain, *rest in layers:
        i = int((rest[0] if rest else 0) * SR)
        out[i:i + len(x)] += x * gain
    return out


def drive(x, amount):
    """Saturação: junta as camadas e engrossa."""
    return np.tanh(x / np.abs(x).max() * amount)


def growl(x, rate, depth):
    """Aspereza de garganta: o volume treme depressa e sem regularidade."""
    n = int(len(x) / SR * rate) + 3
    shake = np.interp(np.arange(len(x)), np.linspace(0, len(x), n), rng.uniform(0, 1, n))
    return x * (1 - depth * shake)


# --- Saída ---

def loudness(x):
    """Volume do décimo de segundo mais forte, em dB, sem contar os graves que caixas pequenas não tocam."""
    k = min(len(x), 4410)
    power = np.cumsum(np.concatenate([[0], band(x, 150) ** 2]))
    return 10 * np.log10((power[k:] - power[:-k]).max() / k)


def level(x, target):
    x = x * 10 ** ((target - loudness(x)) / 20)
    # Limitador suave: só os picos acima de 0,7 são arredondados.
    over = np.abs(x) > 0.7
    x[over] = np.sign(x[over]) * (0.7 + 0.25 * np.tanh((np.abs(x[over]) - 0.7) / 0.25))
    return x


def finish(x, target):
    x = level(band(x, 35), target)
    quiet = np.abs(x) > 0.0008
    x = x[:len(x) - int(np.argmax(quiet[::-1]))].copy()
    ramp = min(len(x) // 3, int(0.03 * SR))
    x[-ramp:] *= np.linspace(1, 0, ramp)
    return x


def write(path, x):
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes((np.clip(x, -1, 1) * 32767).astype("<i2").tobytes())


# --- Receitas: nome -> (volume em dB, variações, função da variação) ---

SOUNDS = {}


def sound(target, count=1):
    def add(make):
        SOUNDS[make.__name__] = (target, count, make)
        return make
    return add


def pick(options, i):
    return options[i % len(options)]


WHOOSHES = ((0.0, 0.86), (0.87, 1.9), (1.92, 2.96), (2.98, 4.02))


@sound(-18.5, 4)
def corte_leve(i):
    swing = peaked(rec("whoosh-3", *WHOOSHES[i], semi=9 + i % 2, lo=300), 0.075)
    swing = around_peak(swing, 0.075, 0.05, 0.11)
    edge = rec(pick(("knifeSlice", "drawKnife1"), i), 0, 0.26, semi=3, lo=2500)
    return room(mix((air(0.26, 0.075, 0.04, 700, 3000 + 250 * i), 1.0), (swing, 0.8), (peaked(edge, 0.08), 0.18)), 0.1, 0.4)


@sound(-16.5, 4)
def corte_pesado(i):
    swing = peaked(rec("whoosh-3", *WHOOSHES[i], semi=-1 - i % 2, lo=70), 0.15)
    swing = around_peak(swing, 0.15, 0.1, 0.2)
    return room(mix((air(0.5, 0.15, 0.085, 260, 1150 + 120 * i), 1.0), (swing, 1.1),
                    (peaked(rec("drawKnife2", semi=-5, lo=900), 0.15), 0.14)), 0.14, 0.6)


@sound(-15.5, 4)
def acerto(i):
    flesh = rec(pick(("squish-3", "squish-4", "squish-5", "squish-1"), i), 0, 0.13, semi=-4, hi=5000)
    return room(drive(mix((rec(f"impactPunch_medium_00{i}"), 0.9), (thump(0.25, 170, 62, 20), 0.8), (flesh, 0.6),
                          (rec("slap-1", semi=-3 - i, lo=300), 0.45)), 1.6), 0.1, 0.45)


@sound(-12.5, 3)
def acerto_pesado(i):
    bone = rec(pick(("twig_snap-1", "ice-3", "twig_snap-1"), i), 0.08, semi=-9 + 2 * i, hi=6000)
    return room(drive(mix((rec(f"impactPunch_heavy_00{i}"), 1.0), (thump(0.5, 140, 42, 9), 1.0),
                          (rec(pick(("squish-1", "squish-4", "squish-3"), i), 0, 0.13, semi=-8, hi=4200), 0.7),
                          (rec("wood_chop-4", semi=-4 - i), 0.5), (bone, 0.4, 0.02)), 2.0), 0.15, 0.7)


@sound(-13.5, 3)
def aparar(i):
    # Choque de aço: muitas parciais desafinadas que somem logo, para não soar como sino.
    ring = np.zeros(len(t(0.5)))
    for f in rng.uniform(900, 7500, 26):
        ring += rng.uniform(0.3, 1) * np.sin(2 * np.pi * f * t(0.5) + rng.uniform(0, 6)) * np.exp(-t(0.5) * (9 + f / 260))
    scrape = rec("drawKnife1", semi=4 - i, lo=1500)
    return room(drive(mix((rec(f"impactMetal_heavy_00{i}", lo=200), 1.0), (ring / np.abs(ring).max(), 0.5),
                          (rec("clang-4", semi=-2 + i, lo=400), 0.7), (scrape, 0.5, 0.01), (thump(0.3, 200, 80, 20), 0.6)), 1.8),
                0.2, 0.8, 5000)


@sound(-25.0, 2)
def aparar_gesto(i):
    return mix((rec("cloth2", 0.03, semi=3 + i), 0.8), (rec("drawKnife1", semi=2 * i, lo=1500), 0.35, 0.02))


@sound(-18.5, 3)
def esquiva(i):
    cloth = rec(pick(("cloth4", "cloth2", "cloth1"), i), 0.02, 0.36, semi=-1, lo=120)
    return room(mix((cloth, 0.9), (air(0.36, 0.1, 0.075, 220, 850), 0.9),
                    (rec(pick(("footstep07", "footstep05", "footstep00"), i), 0, 0.12), 0.4, 0.2)), 0.08, 0.4)


@sound(-25.5, 6)
def passo(i):
    step = rec(("footstep00", "footstep01", "footstep02", "footstep05", "footstep07", "footstep08")[i], 0, 0.12, fade=0.05)
    grit = band(white(0.11), 1800, 6500) * np.exp(-((t(0.11) - 0.03) / 0.025) ** 2)
    return room(mix((step, 1.0), (rec(f"footstep_concrete_00{i % 5}"), 0.5), (grit / np.abs(grit).max(), 0.1),
                    (thump(0.09, 120, 70, 45), 0.35)), 0.12, 0.45)


@sound(-14.5, 3)
def matteo_ferido(i):
    grunt = rec(pick(("gasp-1", "gasp-2", "gasp-1"), i), 0.05, 0.34, semi=(-8, -9, -10)[i], hi=3500)
    return room(drive(mix((rec(f"impactPunch_medium_00{i + 2}"), 1.0), (thump(0.3, 150, 50, 14), 0.8),
                          (rec("cloth4", semi=-2), 0.35), (grunt, 0.75, 0.03)), 1.5), 0.08, 0.5)


@sound(-16.0, 2)
def cura(i):
    gulp = (rec("drink-5", 0.1, 0.3, semi=-7, hi=2600), rec("drink-4", 0.02, 0.35, semi=-8, hi=2600))
    return mix((rec("lever-1", 0, 0.1, semi=-5, hi=3000), 0.35), (gulp[i], 0.9, 0.14), (gulp[1 - i], 0.8, 0.36),
               (gulp[i], 0.6, 0.58), (rec("cloth2", semi=-2), 0.15, 0.1))


@sound(-20.0)
def cura_efeito(_):
    breath = rec("breath-2", semi=-7, hi=2600)
    return room(mix((pad(1.5, (146.8, 220, 293.7), 900, 0.35, 0.9), 1.0), (breath, 0.35, 0.05),
                    (thump(0.5, 90, 55, 8), 0.35)), 0.35, 1.4, 2000)


@sound(-12.0, 2)
def estaca(i):
    return room(drive(mix((rec("wood_chop-3", semi=-3 - i), 1.0), (rec(f"impactPlank_medium_00{i}"), 0.8),
                          (rec("impactPunch_heavy_000"), 0.8), (rec(pick(("squish-1", "squish-4"), i), 0, 0.13, semi=-7, hi=4500), 0.9, 0.03),
                          (rec("twig_snap-1", 0.08, semi=-10, hi=5000), 0.5, 0.04), (thump(0.5, 160, 45, 10), 0.9)), 2.0), 0.16, 0.8)


@sound(-16.0, 3)
def cinzas(i):
    embers = band(white(1.5), 900, 7000) * (rng.random(len(t(1.5))) ** 12) * env(1.5, (0, 0), (0.15, 1), (1.5, 0))
    moan = rec(pick(("zombie-4", "zombie-1", "zombie-2"), i), 0.02, 0.9, semi=-5, hi=1800, fade=0.5)
    return room(mix((rec("hiss-1", semi=-9 - i, lo=200), 0.7), (rec("leaves-2", 0, 1.3, semi=-8, hi=5000, fade=0.6), 0.5, 0.1),
                    (embers / np.abs(embers).max(), 0.4), (moan, 0.55)), 0.35, 1.3, 2200)


@sound(-19.0, 3)
def queda(i):
    return room(mix((rec(f"impactSoft_heavy_00{i}"), 1.0), (rec("dropLeather", semi=-3 + i), 0.7),
                    (rec("cloth1", 0.02, 0.45, semi=-3), 0.4, 0.03), (rec("ground_slam-3", semi=-2), 0.5)), 0.12, 0.5)


@sound(-13.5, 4)
def ghoul_rosnado(i):
    name, start, end, semi = (("zombie-4", 0, 0.78, -2), ("zombie-2", 0, 0.75, -1), ("zombie-4", 0.1, 0.78, -5), ("zombie-2", 0.7, 1.5, -3))[i]
    throat = growl(rec(name, start, end, semi, hi=5000, fade=0.15), 55, 0.5)
    under = growl(rec(name, start, end, semi - 7, hi=900, fade=0.2), 38, 0.6)
    return room(drive(mix((throat, 1.0), (under, 0.7)), 2.0), 0.14, 0.7)


@sound(-11.5, 3)
def ghoul_grito(i):
    name, semi = (("zombie-3", 2), ("zombie-5", 3), ("zombie-3", -1))[i]
    shriek = growl(rec(name, semi=semi, fade=0.15), 70, 0.35)
    rasp = rec(f"hiss-{i + 1}", 0, 0.6, semi=-6, lo=900, fade=0.2)
    return room(drive(mix((shriek, 1.0), (rec("zombie-1", 0.1, 1.0, semi=-3 + i, hi=3000, fade=0.3), 0.55), (rasp, 0.3)), 2.2), 0.24, 1.1)


@sound(-14.0, 4)
def ghoul_ferido(i):
    name, start, end, semi = (("zombie-5", 0.05, 0.4, 1), ("zombie-3", 0.02, 0.35, -2), ("zombie-5", 0.1, 0.5, -3), ("zombie-1", 0.3, 0.7, 2))[i]
    return room(drive(mix((growl(rec(name, start, end, semi, fade=0.18), 60, 0.4), 1.0),
                          (rec("squish-5", 0, 0.12, semi=-5, hi=4000), 0.3)), 1.7), 0.1, 0.5)


@sound(-11.0, 2)
def postura(i):
    return room(drive(mix((rec(pick(("ground_slam-2", "ground_slam-5"), i), semi=-3), 1.0), (rec("impactPunch_heavy_003"), 0.8),
                          (rec("ice-3", 0.1, 0.7, semi=-5, hi=6000), 0.6), (thump(0.9, 190, 38, 6), 1.1)), 2.2), 0.25, 1.1)


@sound(-25.0, 2)
def sem_folego(i):
    return rec(pick(("breath-1", "breath-2"), i), 0.01, 0.28, semi=-5, lo=150, hi=3500, fade=0.1)


# Armas de fogo e recarga.

@sound(-13.5, 2)
def tiro_flintlock(i):
    shot = rec("gunshot-1", *((0, 0.6), (2.035, 2.6))[i], semi=-2, fade=0.3)
    fizz = rec("matchstick-5", 0, 0.4, lo=1500)
    return room(drive(mix((shot, 1.0), (thump(0.5, 160, 45, 10), 1.0), (fizz, 0.35)), 2.2), 0.4, 1.5, 2600)


@sound(-12.0, 2)
def tiro_bacamarte(i):
    shot = rec("gunshot-1", *((0, 0.7), (2.035, 2.7))[i], semi=-6, fade=0.3)
    scrap = rec("explosionCrunch_002", 0, 1.0, semi=-2, fade=0.7)
    return room(drive(mix((shot, 1.0), (rec("lowFrequency_explosion_000", 0.1, semi=2), 0.8), (scrap, 0.6),
                          (thump(0.9, 130, 34, 5), 1.2)), 2.8), 0.5, 2.1, 2000)


@sound(-13.5, 3)
def tiro_revolver(i):
    shot = rec("gunshot-4", *((0, 0.4), (1.25, 1.58), (1.6, 1.88))[i], semi=1, fade=0.15)
    return room(drive(mix((shot, 1.0), (rec("gunshot-2", 1.405, 1.9, semi=2, lo=250, fade=0.3), 0.6),
                          (thump(0.35, 190, 60, 16), 0.8)), 2.2), 0.35, 1.2, 3600)


@sound(-12.0, 2)
def tiro_mosquete(i):
    shot = rec("gunshot-1", *((0, 0.7), (2.035, 2.7))[i], semi=-4, fade=0.3)
    crack = rec("gunshot-2", 1.405, 1.9, semi=-1, lo=400, fade=0.3)
    return room(drive(mix((shot, 1.0), (crack, 0.7), (thump(0.7, 145, 38, 7), 1.2)), 2.6), 0.5, 2.0, 2400)


@sound(-16.5, 2)
def tiro_besta(i):
    # A corda solta estala na madeira, e o virote sai com um sopro curto.
    return room(mix((rec("wood_chop-3", semi=-3 - i, hi=3500, fade=0.1), 0.8), (rec("slap-1", semi=-4, hi=3000), 0.7),
                    (rec("whoosh-3", 0, 0.35, semi=3, lo=500, fade=0.2), 0.5, 0.02), (thump(0.22, 190, 70, 18), 1.0)), 0.25, 0.9, 2600)


@sound(-25.0)
def clique_vazio(_):
    return mix((rec("lever-1", 0, 0.15, semi=-2, hi=5000), 1.0), (rec("impactWood_light_001", hi=2500), 0.4))


@sound(-23.5, 2)
def recarga_inicio(i):
    return mix((rec("handleSmallLeather2", 0.04, semi=-3), 0.7), (rec("metalLatch", 0.02, 0.15, semi=-5 - i, hi=6000), 0.8, 0.12))


@sound(-18.5, 3)
def recarga_acerto(i):
    # Encaixe firme: metal seco com corpo de madeira.
    return mix((rec("reload-4", 0.17, semi=-2 - i, hi=8000), 1.0), (rec("impactWood_medium_001"), 0.7, 0.01),
               (rec("lever-1", 0, 0.15, semi=-4), 0.6, 0.06), (thump(0.15, 170, 85, 30), 0.5))


@sound(-23.0, 2)
def recarga_fim(i):
    return mix((rec("lever-1", 0, 0.15, semi=-5 + i, hi=5000), 1.0), (rec("handleSmallLeather", 0.05, semi=-2), 0.4))


@sound(-17.5, 2)
def recarga_erro(i):
    jam = rec("impactMetal_medium_001", semi=-7 - i, hi=2600)
    return mix((jam, 0.9), (rec("drawKnife3", 0.04, 0.3, semi=-9, hi=3500), 0.7, 0.03), (thump(0.25, 130, 60, 16), 0.9),
               (rec("impactWood_heavy_003", hi=1800), 0.6, 0.08))


@sound(-17.5)
def recarga_pronta(_):
    return mix((rec("reload-2", 0.88, 1.28, semi=-2, hi=9000), 1.0), (rec("impactWood_medium_002"), 0.6, 0.18),
               (thump(0.25, 140, 65, 16), 0.7, 0.18))


@sound(-21.5, 2)
def troca_arma(i):
    return mix((rec(f"drawKnife{2 - i}", semi=-1, lo=400), 0.8), (rec("handleSmallLeather", 0.04, semi=-2), 0.7))


# Mundo.

@sound(-16.0)
def fogueira_acende(_):
    rise = band(white(1.6), 90, 700) * env(1.6, (0, 0), (0.25, 1), (0.7, 0.35), (1.6, 0))
    return room(mix((rec("matchstick-4", semi=-4), 0.45), (rise / np.abs(rise).max(), 1.0, 0.12),
                    (rec("campfire-2", 0, 1.8, lo=60, fade=1.0), 0.5, 0.25), (pad(1.8, (98, 146.8), 500, 0.6, 1.1), 0.35, 0.2)),
                0.25, 1.2, 1800)


@sound(-15.0)
def portao(_):
    return room(drive(mix((rec("gate-2", 0, 3.0, semi=-4, fade=0.5), 1.0), (rec("chain-1", 0.16, 1.2, semi=-10, hi=4000), 0.3, 0.1),
                          (rec("impactMetal_heavy_001", semi=-9), 0.5), (thump(0.8, 95, 36, 6), 1.0),
                          (rec("ground_slam-3", semi=-6), 0.7, 2.3), (thump(0.7, 80, 34, 6), 0.8, 2.3)), 1.5), 0.3, 1.8, 2200)


@sound(-11.5, 2)
def madeira_quebra(i):
    return room(drive(mix((rec("wood_chop-1", 0, 0.5, semi=-4, fade=0.3), 1.0), (rec("impactPlank_medium_003"), 0.9),
                          (rec("twig_snap-1", 0.08, semi=-12), 0.7, 0.05), (rec("impactWood_heavy_001", semi=-2), 0.7, 0.12),
                          (rec("twig_snap-2", 0.1, semi=-9 - i, hi=6000), 0.4, 0.16), (rec("impactPlank_medium_004", semi=3), 0.4, 0.31),
                          (thump(0.5, 170, 50, 11), 0.9)), 1.9), 0.16, 0.8)


@sound(-14.0)
def queda_agua(_):
    return room(mix((rec("splash-3", 0.24, semi=-5), 1.0), (rec("splash-1", 0.03, 0.5, semi=-7, hi=7000), 0.6),
                    (rec("bubbles-1", 0.05, 1.3, semi=-9, hi=1200), 0.4, 0.5), (thump(0.9, 130, 36, 6), 1.0)), 0.25, 1.4, 2200)


# Lobisomem.

@sound(-10.0, 3)
def lobisomem_rosnado(i):
    name, start, end, semi = (("roar-4", 0, 0.75, -4), ("roar-5", 0, 0.7, -6), ("roar-2", 0.1, 1.0, -2))[i]
    return room(drive(mix((growl(rec(name, start, end, semi, hi=5000, fade=0.25), 42, 0.4), 1.0),
                          (growl(rec(name, start, end, semi - 7, hi=600, fade=0.3), 28, 0.5), 0.9)), 2.2), 0.16, 0.9)


@sound(-7.5, 3)
def lobisomem_grito(i):
    name, end, semi = (("roar-1", 1.5, -2), ("roar-3", 1.6, 1), ("roar-1", 1.4, -5))[i]
    return room(drive(mix((rec(name, 0, end, semi, fade=0.6), 1.0), (growl(rec(name, 0, end, semi - 9, hi=900, fade=0.5), 34, 0.4), 0.8),
                          (rec("hiss-2", semi=-10, lo=500, fade=0.3), 0.2)), 2.4), 0.24, 1.5)


@sound(-8.5, 3)
def lobisomem_ferido(i):
    yelp = rec(pick(("dog-4", "dog-1", "dog-2"), i), semi=-7, fade=0.06)
    return room(drive(mix((rec(pick(("roar-4", "roar-5", "roar-4"), i), 0.02, 0.65, semi=(1, 0, 3)[i], fade=0.3), 1.0), (yelp, 0.6)), 2.0), 0.16, 0.8)


@sound(-9.0)
def lobisomem_uivo(_):
    howl = rec("wolf_howl-2", 0, 4.3, semi=-3, fade=1.2)
    chest = growl(rec("wolf_howl-2", 0, 4.3, semi=-15, hi=700, fade=1.0), 30, 0.5)[:len(howl)]
    return room(mix((howl, 1.0), (chest, 0.45), (rec("roar-3", 0.3, 2.3, semi=-5, hi=900, fade=1.2), 0.3)), 0.5, 2.4, 2400)


# Matriarca: várias gargantas ao mesmo tempo, muito graves, com um choro agudo por cima do grito.

@sound(-9.5, 3)
def matriarca_rosnado(i):
    name, end, semi = (("zombie-2", 1.4, -10), ("zombie-4", 0.78, -9), ("roar-2", 1.0, -9))[i]
    return room(drive(mix((growl(rec(name, 0, end, semi, hi=3500, fade=0.3), 30, 0.5), 1.0),
                          (growl(rec("zombie-1", 0.1, 1.0, semi=-7 - i, hi=2000, fade=0.3), 24, 0.6), 0.7, 0.05),
                          (rec("roar-5", 0, 0.7, semi=-13, hi=500, fade=0.3), 0.7)), 2.2), 0.22, 1.2)


@sound(-7.5)
def matriarca_grito(_):
    wail = growl(rec("zombie-3", semi=-5, lo=200, fade=0.3), 62, 0.35)
    second = growl(rec("zombie-5", semi=-8, lo=150, fade=0.3), 48, 0.4)
    return room(drive(mix((wail, 1.0), (second, 0.9, 0.18), (rec("zombie-3", semi=-9, lo=200, fade=0.3), 0.8, 0.5),
                          (rec("roar-1", 0, 1.5, semi=-9, hi=1200, fade=0.8), 0.9), (rec("roar-3", 0, 1.6, semi=-8, hi=900, fade=0.8), 0.7, 0.55),
                          (rec("hiss-2", 0, 0.9, semi=-9, lo=600, fade=0.4), 0.3, 0.2)), 2.3), 0.4, 2.2, 2600)


@sound(-9.0, 3)
def matriarca_ferido(i):
    name, start, end, semi = (("zombie-5", 0.05, 0.6, -7), ("zombie-3", 0.02, 0.6, -9), ("zombie-1", 0.3, 0.9, -6))[i]
    return room(drive(mix((growl(rec(name, start, end, semi, fade=0.25), 44, 0.45), 1.0),
                          (rec("roar-4", 0.02, 0.65, semi=-10, hi=900, fade=0.3), 0.8)), 2.0), 0.2, 1.0)


@sound(-13.0, 2)
def matriarca_praga(i):
    """Golfada: sai da boca dela e cai no chão."""
    return room(mix((rec(pick(("squish-3", "squish-5"), i), 0, 0.3, semi=-9, fade=0.08), 1.0), (rec("splash-1", 0.03, 0.5, semi=-11, hi=2600), 0.8),
                    (rec("bubbles-1", 0.05, 0.6, semi=-8, hi=1500), 0.4, 0.1), (thump(0.3, 130, 50, 12), 0.8)), 0.2, 0.9)


# Vampiro.

@sound(-9.0, 3)
def vampiro_grito(i):
    name, end, semi = (("zombie-3", None, 5), ("zombie-5", None, 6), ("roar-3", 1.3, 7))[i]
    shriek = growl(rec(name, 0, end, semi, lo=250, fade=0.2), 90, 0.25)
    return room(drive(mix((shriek, 1.0), (rec("roar-1", 0, 1.3, semi=-7, hi=1100, fade=0.6), 0.7),
                          (rec(f"hiss-{i + 1}", 0, 0.8, semi=-3, lo=900, fade=0.3), 0.4)), 2.2), 0.34, 1.8, 3000)


@sound(-13.0, 3)
def vampiro_sopro(i):
    """Respiração rouca, sem voz: arma os golpes de sangue e a transformação."""
    breath = rec(pick(("breath-2", "breath-1", "breath-2"), i), semi=-9 - i, hi=3000, fade=0.15)
    return room(drive(mix((breath, 1.0), (growl(rec("zombie-4", 0, 0.78, semi=-9, hi=1200, fade=0.3), 30, 0.6), 0.9),
                          (rec("hiss-3", 0, 0.8, semi=-10, fade=0.4), 0.4)), 1.8), 0.3, 1.5, 2400)


@sound(-11.5, 3)
def vampiro_ferido(i):
    name, start, end, semi = (("zombie-5", 0.05, 0.45, 4), ("zombie-3", 0.02, 0.4, 3), ("roar-4", 0.02, 0.5, 5))[i]
    return room(drive(mix((growl(rec(name, start, end, semi, fade=0.2), 75, 0.3), 1.0),
                          (rec("hiss-2", 0, 0.4, semi=-4, lo=700, fade=0.2), 0.4)), 1.8), 0.24, 1.2)


@sound(-15.0, 2)
def vampiro_nevoa(i):
    """Some em névoa: o pano da capa estala e o ar é sugado."""
    pull = rec("whoosh-1", 0, 1.0, semi=-6 - i, hi=4000)[::-1][-int(0.5 * SR):].copy()
    pull[:4410] *= np.linspace(0, 1, 4410)
    return room(mix((pull, 0.9), (rec("cloth4", 0.02, 0.4, semi=-3), 0.9), (air(0.7, 0.34, 0.16, 200, 900), 0.8),
                    (rec("leaves-2", 0, 0.9, semi=-6, hi=5000, fade=0.5), 0.3, 0.1)), 0.3, 1.2, 2600)


@sound(-14.0, 2)
def vampiro_sangue(i):
    return room(mix((rec(pick(("squish-3", "squish-5"), i), 0, 0.13, semi=-5), 1.0), (air(0.5, 0.1, 0.09, 240, 1300), 0.9),
                    (rec("splash-1", 0.03, 0.4, semi=-9, hi=3500), 0.5), (thump(0.3, 150, 60, 14), 0.7)), 0.22, 1.0)


# Fogo grego e cruz.

@sound(-20.0, 2)
def arremesso(i):
    return room(mix((air(0.4, 0.12, 0.08, 260, 1100), 1.0), (rec("cloth4", 0.02, 0.36, semi=-1 - i), 0.5), (rec("matchstick-5", semi=-3), 0.3)), 0.1, 0.5)


@sound(-11.5, 2)
def fogo_grego(i):
    """O pote quebra, a explosão abre e o óleo pega fogo."""
    roar = band(white(2.0), 70, 900) * env(2.0, (0, 0), (0.12, 1), (0.6, 0.5), (2.0, 0))
    return room(drive(mix((rec("ice-3", semi=-3 - i, lo=500), 0.6), (rec("lowFrequency_explosion_000", 0.1, semi=3 - i), 1.0, 0.02),
                          (rec("explosionCrunch_002", 0, 1.2, semi=-3, fade=0.8), 0.7, 0.02), (thump(0.9, 120, 32, 5), 1.2, 0.02),
                          (roar / np.abs(roar).max(), 0.7, 0.05), (rec("campfire-2", 0, 2.0, lo=80, fade=1.2), 0.5, 0.2)), 2.2), 0.4, 1.8, 2400)


@sound(-13.5, 2)
def agua_benta(i):
    """O vidro quebra, a água se espalha e chia na pele dos mortos."""
    return room(drive(mix((rec("ice-3", semi=1 - i, lo=600), 0.8), (rec("splash-1", semi=-2 - i, hi=6000), 1.0, 0.03),
                          (rec("hiss-1", semi=-4, lo=300, fade=0.4), 0.45, 0.08), (thump(0.4, 130, 50, 10), 0.8, 0.02),
                          (pad(1.2, (220, 329.6), 1200, 0.1, 0.9), 0.35, 0.05)), 1.5), 0.35, 1.6, 3200)


@sound(-15.0, 2)
def feitico(i):
    """Folhas secas sugadas por um sopro grave, sem nota."""
    pull = rec("whoosh-3", semi=-5 - i, hi=3500)[::-1].copy()
    return room(mix((pull, 0.9), (rec("leaves-2", 0, 0.9, semi=-4 - i, lo=300, fade=0.4), 0.7), (rec("breath-2", 0, 0.9, semi=-7, hi=2200, fade=0.3), 0.6),
                    (thump(0.6, 90, 45, 6), 0.5)), 0.28, 1.3, 2200)


@sound(-13.0, 2)
def raizes(i):
    """Terra que abre e madeira verde que estala."""
    return room(drive(mix((rec("ground_slam-2", semi=-3 - i, hi=2500, fade=0.3), 0.8), (rec("twig_snap-1", 0.05, semi=-9 - i), 0.8, 0.03),
                          (rec("twig_snap-2", 0.1, semi=-12, hi=5000), 0.6, 0.12), (rec("leaves-4", 0, 0.8, semi=-3, lo=250, fade=0.4), 0.6),
                          (thump(0.5, 130, 42, 9), 0.8)), 1.7), 0.15, 0.8)


@sound(-12.5, 2)
def pedra_quebra(i):
    return room(drive(mix((rec("ground_slam-3", semi=1 - i, fade=0.3), 1.0), (rec("explosionCrunch_002", 0, 0.6, semi=2 - i, lo=200, fade=0.4), 0.5),
                          (rec("wood_chop-3", 0, 0.5, semi=-5, fade=0.3), 0.5), (thump(0.4, 180, 55, 12), 0.9)), 1.8), 0.14, 0.7)


@sound(-12.0, 3)
def bruxo_ferido(i):
    """Um homem: gemido curto e grave, sem o rosnado das criaturas."""
    name, semi = (("gasp-1", -5), ("gasp-2", -4), ("gasp-1", -7))[i]
    return room(drive(mix((rec(name, 0, 0.6, semi, hi=5000, fade=0.25), 1.0), (rec("breath-1", 0, 0.4, semi=-5, fade=0.2), 0.3)), 1.6), 0.2, 1.0)


@sound(-12.5)
def cruz(_):
    """A luz da cruz, por 3 s: coro grave que se abre e se mantém, com um sopro de fogo por baixo."""
    burst = band(white(1.0), 300, 5000) * env(1.0, (0, 0), (0.03, 1), (0.25, 0.3), (1.0, 0))
    flow = band(white(3.3), 120, 1400) * env(3.3, (0, 0), (0.15, 1), (2.9, 0.9), (3.3, 0))
    return room(drive(mix((pad(3.4, (110, 164.8, 220, 329.6), 1600, 0.08, 0.5), 1.0), (burst / np.abs(burst).max(), 0.5),
                          (flow / np.abs(flow).max(), 0.55), (rec("campfire-2", 0, 3.0, lo=200, fade=0.6), 0.4, 0.1),
                          (thump(0.8, 130, 40, 6), 0.9)), 1.5), 0.35, 1.4, 3000)


@sound(-24.0)
def cruz_pronta(_):
    """A cruz recarregou: sopro grave e curto, sem toque agudo."""
    return room(mix((pad(0.9, (110, 164.8), 700, 0.2, 0.6), 1.0), (rec("breath-2", semi=-7, hi=2000), 0.25)), 0.25, 1.0, 1800)


# Itens, amostras e menu.

@sound(-20.0)
def item(_):
    """Arma ou chave encontrada."""
    return room(mix((rec("handleSmallLeather", 0.04, semi=-2), 0.8), (rec("reload-4", 0, 0.25, semi=-6, hi=5000), 0.7, 0.1),
                    (thump(0.3, 120, 62, 14), 0.7, 0.1), (pad(1.1, (110, 164.8), 600, 0.25, 0.7), 0.3, 0.1)), 0.2, 0.9, 2000)


@sound(-21.5, 4)
def amostra(i):
    """Toca a cada ghoul finalizado: gole de sangue no frasco e a rolha. Curto e sem nota."""
    return mix((rec(pick(("squish-3", "squish-5", "squish-4", "squish-1"), i), 0, 0.13, semi=-6, hi=3000), 0.8),
               (rec("handleSmallLeather", 0.05, semi=-3), 0.35, 0.05),
               (thump(0.07, 330, 190, 60), 0.5, 0.17 + 0.01 * i), (rec("impactWood_light_001", semi=-3, hi=2500), 0.35, 0.17 + 0.01 * i))


@sound(-18.0)
def melhoria(_):
    """Ponto comprado: o coração bate duas vezes e a força sobe."""
    return room(mix((thump(0.35, 95, 48, 12), 1.0), (thump(0.4, 85, 42, 10), 0.8, 0.2), (rec("impactSoft_heavy_000"), 0.4),
                    (rec("breath-2", semi=-8, hi=2200), 0.3, 0.3), (pad(2.0, (110, 164.8, 220, 277.2), 1100, 0.7, 1.1), 1.0, 0.1)),
                0.4, 1.8, 2200)


@sound(-18.0)
def amostras_recuperadas(_):
    """As amostras voltam: sopro que cresce e fecha com o peso dos frascos."""
    back = rec("whoosh-1", 0, 1.3, semi=-10, hi=3500)[::-1][-int(0.9 * SR):]
    back[:4410] *= np.linspace(0, 1, 4410)
    return room(mix((back, 0.8), (rec("squish-4", 0, 0.12, semi=-7, hi=3000), 0.5, 0.84), (rec("handleSmallLeather", 0.04, semi=-3), 0.5, 0.86),
                    (thump(0.4, 110, 52, 11), 1.0, 0.86), (pad(1.7, (110, 164.8, 220), 800, 0.8, 0.9), 0.6, 0.15)), 0.3, 1.4, 2200)


@sound(-27.0, 2)
def menu_mover(i):
    return rec("bookFlip3", 0, 0.1, semi=-4 - i, hi=5000, fade=0.05)


@sound(-20.0)
def menu_confirmar(_):
    return room(mix((rec("bookPlace1", 0.02, semi=-3), 0.8), (rec("metalLatch", 0.02, 0.2, semi=-7, hi=5000), 0.5, 0.02),
                    (thump(0.4, 110, 50, 10), 0.9)), 0.25, 1.2, 1800)


@sound(-23.0)
def menu_voltar(_):
    return room(mix((rec("bookClose", 0.01, semi=-3), 1.0), (rec("cloth2", 0.03, semi=-3), 0.3)), 0.12, 0.6, 1800)


# --- Ambientes, em estéreo e sem emenda ---

def around(make, d):
    """Dois canais independentes; o fim se funde com o começo."""
    channels = []
    extra = int(2 * SR)
    for _ in range(2):
        x = make(d + 2)
        fade = np.sin(np.linspace(0, np.pi / 2, extra))
        x[:extra] = x[:extra] * fade + x[-extra:] * fade[::-1]
        channels.append(x[:-extra])
    return np.stack(channels, 1)


def stretch(name, d, semi, lo, hi, start=0.0, end=None):
    """Cobre `d` segundos com trechos sorteados da gravação, fundidos uns nos outros: sem ritmo que se repita."""
    src = rec(name, start, end, semi, lo, hi, fade=0.001)
    src /= np.sqrt((src ** 2).mean())
    piece = min(int(len(src) * 0.8), int(5 * SR))
    window = np.sin(np.linspace(0, np.pi, piece))
    out = np.zeros(int(d * SR) + piece)
    for at in range(-piece // 2, int(d * SR), piece // 2):
        i = rng.integers(0, len(src) - piece + 1)
        cut = src[i:i + piece] * window
        a = max(at, 0)
        out[a:at + piece] += cut[a - at:]
    return out[:int(d * SR)]


def drift(d, low, every):
    """Volume que passeia devagar entre `low` e 1."""
    n = int(d / every) + 3
    x = np.interp(t(d), np.arange(n) * every, rng.uniform(low, 1, n))
    return sosfiltfilt(butter(1, 1 / every, "lp", fs=SR, output="sos"), x)


def wind(d, lo, hi):
    """Vento sem assobio."""
    x = band(white(d), lo, hi)
    return x / x.std()


def rio_noite(d):
    return (stretch("water_flow-2", d, -6, 60, 1400) * drift(d, 0.6, 3) + 0.5 * stretch("water_flow-3", d, -9, 50, 500)
            + 0.5 * wind(d, 120, 420) * drift(d, 0.1, 4))


def cidade_noite(d):
    return (wind(d, 90, 380) * drift(d, 0.25, 4) + 0.45 * wind(d, 400, 1100) * drift(d, 0, 3) ** 2
            + 0.1 * stretch("leaves-4", d, -7, 300, 4000) * drift(d, 0, 3) ** 2)


def hospital_noite(d):
    # Interior fechado: zumbido grave do prédio e o vento abafado lá fora.
    return wind(d, 45, 150) * drift(d, 0.6, 5) + 0.45 * wind(d, 180, 420) * drift(d, 0.05, 4) ** 2 + 0.04 * wind(d, 900, 2600)


def mansao_noite(d):
    # Salões vazios: vento na chaminé e a madeira da casa, longe.
    return (wind(d, 60, 200) * drift(d, 0.5, 5) + 0.5 * wind(d, 240, 620) * drift(d, 0.02, 3) ** 2
            + 0.05 * stretch("campfire-1", d, -8, 200, 2500))


def floresta_noite(d):
    # Copas altas ao vento e folhas secas no chão.
    return (wind(d, 110, 520) * drift(d, 0.2, 5) + 0.5 * wind(d, 500, 1600) * drift(d, 0, 4) ** 2
            + 0.22 * stretch("leaves-4", d, -5, 300, 5000) * drift(d, 0, 3) ** 2)


def fogueira(d):
    return (stretch("campfire-1", d, 0, 70, 6000) + 0.8 * stretch("campfire-2", d, 1, 200, 9000)
            + 0.5 * stretch("campfire-3", d, 2, 400, 9000))


LOOPS = {"rio_noite": (-18.0, 24, rio_noite), "cidade_noite": (-18.0, 32, cidade_noite),
         "hospital_noite": (-21.0, 32, hospital_noite),
         "floresta_noite": (-18.5, 32, floresta_noite),
         "mansao_noite": (-21.0, 32, mansao_noite), "fogueira": (-23.0, 20, fogueira)}


def write_loop(name):
    target, d, make = LOOPS[name]
    x = around(make, d)
    if name == "fogueira":  # tem posição no mundo: um canal só
        x = x[:, :1]
    x = np.stack([level(channel, target) for channel in x.T], 1)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(SR), "-ac", str(x.shape[1]), "-i", "-",
                    "-c:a", "libvorbis", "-q:a", "4", "-map_metadata", "-1", "-fflags", "+bitexact", "-flags:a", "+bitexact",
                    str(OUT / f"{name}.ogg")], input=x.astype("<f4").tobytes(), check=True)


def main(names):
    global rng
    for name in names or [*SOUNDS, *LOOPS]:
        # Sorteio próprio de cada som: refazer um não muda os outros.
        rng = np.random.default_rng(zlib.crc32(name.encode()))
        if name in LOOPS:
            write_loop(name)
            continue
        target, count, make = SOUNDS[name]
        for i in range(count):
            write(OUT / (f"{name}_{i + 1}.wav" if i else f"{name}.wav"), finish(make(i), target))


if __name__ == "__main__":
    main(sys.argv[1:])
