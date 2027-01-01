"""Gera os efeitos sonoros provisórios em sounds/. Uso: python3 tools/gerar_sons.py"""
import wave
from pathlib import Path

import numpy as np

SR = 44100
OUT = Path(__file__).resolve().parent.parent / "sounds"
rng = np.random.default_rng(1)


def t(d):
    return np.arange(int(SR * d)) / SR


def noise(d, lo, hi):
    """Ruído limitado a uma faixa de frequências (Hz)."""
    n = int(SR * d)
    spec = np.fft.rfft(rng.standard_normal(n))
    f = np.fft.rfftfreq(n, 1 / SR)
    spec *= 1 / (1 + (lo / np.maximum(f, 1)) ** 4) / (1 + (f / hi) ** 4)
    x = np.fft.irfft(spec, n)
    return x / np.abs(x).max()


def sweep(d, f0, f1):
    f = f0 * (f1 / f0) ** (t(d) / d)
    return np.cumsum(f) / SR * 2 * np.pi


def decay(d, k, attack=0.002):
    x = t(d)
    return np.minimum(x / attack, 1) * np.exp(-x * k)


def bump(d, peak, width):
    return np.exp(-((t(d) - peak) / width) ** 2)


def voice(d, f0, f1, rough, formants):
    """Dente de serra áspero passado por formantes: rosnados e gritos."""
    wobble = np.interp(t(d), np.linspace(0, d, int(d * 45) + 2), rng.uniform(-1, 1, int(d * 45) + 2))
    f = f0 * (f1 / f0) ** (t(d) / d) * (1 + rough * wobble)
    saw = (np.cumsum(f) / SR) % 1 * 2 - 1
    src = saw + 0.35 * rng.standard_normal(len(saw))
    spec = np.fft.rfft(src)
    fr = np.fft.rfftfreq(len(src), 1 / SR)
    shape = sum(a * np.exp(-((fr - c) / w) ** 2) for c, w, a in formants)
    x = np.fft.irfft(spec * shape, len(src))
    return np.tanh(2.5 * x / np.abs(x).max())


def save(name, x, peak=0.8, loop=False):
    x = x if loop else x * np.minimum(1, (len(x) - np.arange(len(x))) / (0.01 * SR))
    x = (x / np.abs(x).max() * peak * 32767).astype("<i2")
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(x.tobytes())


def main():
    OUT.mkdir(exist_ok=True)
    save("corte_leve", noise(0.22, 1400, 5200) * bump(0.22, 0.07, 0.045), 0.45)
    save("corte_pesado", noise(0.38, 500, 2600) * bump(0.38, 0.14, 0.08), 0.6)
    save("acerto", np.sin(sweep(0.22, 190, 55)) * decay(0.22, 22)
         + 0.7 * noise(0.22, 300, 3000) * decay(0.22, 45), 0.8)
    save("acerto_pesado", np.sin(sweep(0.4, 150, 38)) * decay(0.4, 11)
         + 0.8 * noise(0.4, 200, 2400) * decay(0.4, 26), 0.95)
    ring = sum(a * np.sin(2 * np.pi * f * t(0.9)) * np.exp(-t(0.9) * k) for f, a, k in
               [(1870, 1, 6), (2790, .8, 8), (4130, .6, 11), (5480, .5, 15), (7350, .3, 22)])
    save("aparar", ring + 1.5 * noise(0.9, 2500, 9000) * decay(0.9, 60), 0.8)
    save("aparar_gesto", noise(0.16, 2200, 7000) * bump(0.16, 0.05, 0.03), 0.25)
    save("esquiva", noise(0.3, 250, 1300) * bump(0.3, 0.09, 0.07), 0.45)
    save("passo", noise(0.09, 120, 900) * decay(0.09, 55), 0.28)
    save("matteo_ferido", np.sin(sweep(0.3, 130, 50)) * decay(0.3, 14)
         + 0.6 * voice(0.3, 165, 105, 0.05, [(600, 150, 1), (1100, 200, .6)]) * decay(0.3, 11, 0.01), 0.8)
    gulp = sum(np.sin(sweep(0.7, 260 + 60 * i, 520 + 60 * i)) * bump(0.7, 0.1 + 0.2 * i, 0.035) for i in range(3))
    save("cura", gulp, 0.5)
    chime = sum(np.sin(2 * np.pi * f * t(0.8)) * decay(0.8, 5, 0.03) for f in (523, 659, 784))
    save("cura_efeito", chime, 0.3)
    save("estaca", np.sin(sweep(0.35, 240, 45)) * decay(0.35, 14)
         + noise(0.35, 700, 3800) * decay(0.35, 50), 0.95)
    save("cinzas", noise(1.2, 300, 3500) * bump(1.2, 0.25, 0.3)
         + 0.4 * voice(1.2, 420, 130, 0.12, [(700, 200, 1), (1700, 300, .7)]) * decay(1.2, 4, 0.02), 0.6)
    save("queda", np.sin(sweep(0.3, 100, 40)) * decay(0.3, 16) + 0.5 * noise(0.3, 80, 700) * decay(0.3, 22), 0.6)
    save("ghoul_rosnado", voice(0.55, 82, 118, 0.2, [(420, 130, 1), (950, 200, .6)]) * bump(0.55, 0.28, 0.2), 0.55)
    save("ghoul_grito", voice(0.7, 340, 720, 0.14, [(1100, 260, 1), (2600, 400, .8)]) * bump(0.7, 0.35, 0.25), 0.55)
    save("ghoul_ferido", voice(0.28, 290, 170, 0.14, [(800, 220, 1), (1900, 300, .6)]) * decay(0.28, 11, 0.008), 0.5)
    save("postura", noise(0.5, 900, 6000) * decay(0.5, 22) + np.sin(sweep(0.5, 320, 70)) * decay(0.5, 9), 0.9)
    save("sem_folego", np.sin(2 * np.pi * 110 * t(0.12)) * decay(0.12, 28), 0.3)

    # Armas de fogo e recarga.
    def shot(d, low, k, lo, hi):
        return (np.sin(sweep(d, low, 32)) * decay(d, k) + 1.3 * noise(d, lo, hi) * decay(d, k * 1.6, 0.0005)
                + 0.25 * noise(d, 150, 900) * decay(d, 4, 0.02))

    def clicks(d, *hits):
        """Estalos metálicos: (instante, frequência, volume)."""
        x = np.zeros(int(SR * d))
        for at, f, a in hits:
            n = len(x) - int(at * SR)
            s = np.arange(n) / SR
            x[-n:] += a * (np.sin(2 * np.pi * f * s) + 0.6 * np.sin(2 * np.pi * f * 2.76 * s)) * np.exp(-s * 70)
        return x + 0.04 * noise(d, 1500, 6000) * np.abs(x).max()

    save("tiro_flintlock", shot(0.7, 150, 12, 300, 5000), 0.9)
    save("tiro_bacamarte", shot(1.1, 110, 7, 120, 3200), 1.0)
    save("tiro_revolver", shot(0.5, 190, 17, 500, 7000), 0.85)
    save("clique_vazio", clicks(0.12, (0, 1500, 1)), 0.35)
    save("recarga_inicio", clicks(0.2, (0, 900, 0.6), (0.08, 1200, 1)), 0.35)
    save("recarga_acerto", clicks(0.3, (0, 1700, 1), (0.05, 2550, 0.9)), 0.6)
    save("recarga_fim", clicks(0.2, (0, 1100, 1)), 0.4)
    save("recarga_erro", np.sin(sweep(0.3, 170, 90)) * decay(0.3, 12) + clicks(0.3, (0, 480, 1), (0.07, 430, 0.8)), 0.6)
    save("recarga_pronta", clicks(0.4, (0, 1300, 0.8), (0.09, 1950, 1), (0.18, 2600, 1)), 0.65)
    save("troca_arma", noise(0.18, 1800, 6500) * bump(0.18, 0.06, 0.035) + 0.3 * clicks(0.18, (0.08, 1400, 1)), 0.35)

    # Ponte. O ruído filtrado emenda no próprio começo, então serve para repetir.
    swell = 1 + 0.35 * np.sin(2 * np.pi * t(8) / 8) + 0.2 * np.sin(2 * np.pi * t(8) * 3 / 8)
    save("rio_noite", noise(8, 90, 420) * swell + 0.12 * noise(8, 900, 2600) * (2 - swell), 0.5, loop=True)
    crackle = 0.25 * noise(4, 120, 700)
    for at in rng.uniform(0, 3.9, 38):
        pop = noise(0.05, 1200, 7000) * decay(0.05, 130) * rng.uniform(0.2, 1)
        i = int(at * SR)
        crackle[i:i + len(pop)] += pop
    save("fogueira", crackle, 0.5, loop=True)
    save("fogueira_acende", noise(0.9, 150, 1800) * bump(0.9, 0.18, 0.2) + 0.5 * chime_low(), 0.6)
    save("portao", voice(2.2, 62, 48, 0.1, [(300, 120, 1), (760, 160, .5)]) * bump(2.2, 1.0, 0.7)
         + 2 * np.concatenate([np.sin(sweep(0.4, 95, 38)) * decay(0.4, 12), np.zeros(len(t(2.2)) - len(t(0.4)))]), 0.7)

    # Cidade: vento pelas ruas e um sino distante.
    gust = 1 + 0.5 * np.sin(2 * np.pi * t(16) / 16) + 0.3 * np.sin(2 * np.pi * t(16) * 3 / 16 + 1)
    wind = noise(16, 140, 520) * gust
    bell = sum(a * np.sin(2 * np.pi * f * t(6)) * decay(6, k, 0.01) for f, a, k in ((196, 1, .7), (233, .5, 1), (392, .5, 1.3), (587, .25, 2)))
    for at in (4, 7.2):
        i = int(at * SR)
        wind[i:i + len(bell)] += 0.28 * bell
    save("cidade_noite", wind, 0.5, loop=True)
    crack = np.zeros(len(t(0.7)))
    for at, size in ((0, 1), (0.06, .8), (0.13, .9), (0.27, .4)):
        snap = noise(0.3, 250, 3200) * decay(0.3, 24) + np.sin(sweep(0.3, 210, 60)) * decay(0.3, 20)
        i = int(at * SR)
        crack[i:i + len(snap)] += size * snap
    save("madeira_quebra", crack, 0.85)
    bubbles = sum(np.sin(sweep(1.3, f, f * 1.7)) * bump(1.3, c, 0.05) for f, c in ((210, .42), (300, .58), (250, .75), (360, .9)))
    save("queda_agua", np.sin(sweep(1.3, 120, 40)) * decay(1.3, 9) + 1.4 * noise(1.3, 250, 3500) * decay(1.3, 5, 0.01)
         + 0.35 * bubbles, 0.85)


def chime_low():
    return sum(np.sin(2 * np.pi * f * t(0.9)) * decay(0.9, 4, 0.05) for f in (196, 294)) / 2


def hospital():
    """Lobisomem e o interior do hospital. Sorteio próprio, para não mudar os outros sons."""
    global rng
    rng = np.random.default_rng(3)
    body = [(210, 90, 1), (480, 140, .9), (980, 220, .4)]
    save("lobisomem_rosnado", voice(0.8, 48, 70, 0.28, body) * bump(0.8, 0.38, 0.28), 0.75)
    save("lobisomem_grito", voice(0.95, 95, 190, 0.2, [(380, 150, 1), (900, 260, .8), (1900, 400, .4)]) * bump(0.95, 0.42, 0.3), 0.8)
    save("lobisomem_ferido", voice(0.6, 210, 95, 0.16, [(420, 160, 1), (1050, 260, .7)]) * decay(0.6, 5, 0.02), 0.75)
    d = 3.0
    pitch = np.interp(t(d), [0, .5, .9, 1.9, 2.6, d], [130, 190, 372, 392, 300, 210])
    pitch = pitch * (1 + 0.012 * np.sin(2 * np.pi * 5.5 * t(d)) * (t(d) > 1))
    phase = np.cumsum(pitch) / SR * 2 * np.pi
    howl = sum(a * np.sin(phase * k) for k, a in ((1, 1), (2, .55), (3, .3), (4, .12))) + 0.12 * noise(d, 400, 1800)
    swell = np.interp(t(d), [0, .35, .8, 1.1, 2.1, d], [0, .25, .7, 1, .8, 0])
    dry = howl * swell
    for delay, a in ((.11, .35), (.23, .25), (.41, .18)):
        i = int(delay * SR)
        dry[i:] += a * dry[:-i]
    save("lobisomem_uivo", dry, 0.85)
    # Ar parado, goteiras e um rangido ao longe.
    air = noise(16, 60, 210) * (1 + 0.3 * np.sin(2 * np.pi * t(16) / 16)) * 0.5
    for at in (1.3, 3.9, 5.2, 8.1, 9.6, 12.4, 13.9):
        drop = np.sin(sweep(0.25, rng.uniform(900, 1300), rng.uniform(1700, 2300))) * decay(0.25, 28)
        for delay, a in ((0, .22), (.13, .1), (.29, .05)):
            i = int((at + delay) * SR)
            air[i:i + len(drop)] += a * drop
    creak = voice(1.4, 95, 140, 0.05, [(520, 120, 1), (1300, 200, .5)]) * bump(1.4, 0.7, 0.3)
    i = int(10.6 * SR)
    air[i:i + len(creak)] += 0.13 * creak
    save("hospital_noite", air, 0.5, loop=True)


if __name__ == "__main__":
    main()
    hospital()
