"""Gera os personagens de Venator: um .glb de cada e um .blend com todos para editar.
Uso: pip install bpy && python personagens.py
Medidas em metros, tiradas das imagens de referência de Ramon."""
import math
import os
import sys

import bpy

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from anims import gait, idle  # noqa: E402
from lowpoly import (Mesh, animate, export, humanoid, make_armature, mix, reset,  # noqa: E402
                     save_atlas, side)

OUT = os.path.dirname(HERE)


# ---------- peças comuns ----------

def hand(m, s, wrist, size, color, claw=None, claw_len=0.0, spread=0.0):
    """Mão em pose T: palma, bloco de dedos (ou garras separadas) e polegar."""
    L = side(s)
    x, y, z = wrist
    k = size
    m.tube([((s * x, y, z), .032 * k, .028 * k, L + "Hand", color),
            ((s * (x + .03 * k), y, z), .05 * k, .028 * k, L + "Hand", color),
            ((s * (x + .1 * k), y, z), .052 * k, .024 * k, mix(L + "Hand", L + "MiddleProximal", .5), color)],
           axis="x", n=6)
    F = L + "MiddleProximal"
    kx = x + .1 * k
    if claw is None:
        m.tube([((s * kx, y, z), .05 * k, .023 * k, mix(L + "Hand", F, .5), color),
                ((s * (kx + .05 * k), y, z - .006 * k), .048 * k, .022 * k, F, color),
                ((s * (kx + .1 * k), y, z - .022 * k), .036 * k, .016 * k, F, color)], axis="x", n=6)
    else:
        for i in range(4):
            fy = y + (i - 1.5) * .03 * k
            sp = (i - 1.5) * spread
            mid = (s * (kx + .07 * k), fy + sp * .6, z + .004 * k)
            end = (s * (kx + .12 * k), fy + sp, z - .04 * k)
            m.tube([((s * (kx - .01 * k), fy, z), .015 * k, .018 * k, mix(L + "Hand", F, .5), color),
                    (mid, .014 * k, .016 * k, F, color),
                    (end, .011 * k, .013 * k, F, color)], axis="x", n=4)
            m.spike(end, (end[0] + s * claw_len * .35, end[1] + sp * .3, end[2] - claw_len), .014 * k, F, claw, n=4)
    # polegar, para a frente
    a = (s * (x + .035 * k), y - .04 * k, z - .004 * k)
    b = (s * (x + .085 * k), y - .085 * k, z - .018 * k)
    m.tube([(a, .018 * k, .018 * k, L + "Hand", color), (b, .014 * k, .014 * k, L + "Hand", color)], axis="y", n=4)
    if claw is not None:
        m.spike(b, (b[0] + s * claw_len * .4, b[1] - claw_len * .3, b[2] - claw_len * .8), .013 * k, L + "Hand", claw, n=4)


def boot(m, s, ankle, length, width, color, sole):
    L = side(s)
    x, y, _ = ankle
    x *= s
    heel, toe = y + length * .28, y - length * .72
    for z0, z1, c, g in ((0.0, .028, sole, .008), (.028, .1, color, 0)):
        h = z1 - z0
        m.box((x, (heel + y - length * .3) / 2, (z0 + z1) / 2), (width + g, heel - (y - length * .3) + g, h), L + "Foot", c,
              taper=(.95, .95))
        m.box((x, (toe + y - length * .28) / 2, z0 + h * .5 * (.8 if g == 0 else 1)),
              (width * .96 + g, y - length * .28 - toe + g, h * (.8 if g == 0 else 1)), L + "Toes", c, taper=(.8, .75) if g == 0 else (1, 1))


SKIRT = ("FL", "BL", "BR", "FR")


def skirt_bones(prefix, parent, top, mid, low, r, dirs=SKIRT):
    """Duas juntas por canto do casaco, para balançar com as pernas."""
    out = []
    for d in dirs:
        x = 1 if "L" in d else -1
        y = -1 if d[0] == "F" else 1
        p = [(x * a * .7, y * a * .55, z) for a, z in zip(r, (top, mid, low))]
        out += [(f"{prefix}{d}1", parent, p[0], p[1]), (f"{prefix}{d}2", f"{prefix}{d}1", p[1], p[2])]
    return out


def skirt_weight(prefix, angle, z, top, mid, low, parent):
    """angle: 0 = frente, 90 = esquerda. Mistura os cantos vizinhos e a altura."""
    f = ((angle - 45) / 90) % 4
    i = int(f)
    near = {SKIRT[i]: 1 - (f - i), SKIRT[(i + 1) % 4]: f - i}
    out = {}
    h = max(0.0, min(1.0, (top - z) / (top - mid) * 1.3))
    k = max(0.0, min(1.0, (mid - z) / (mid - low) * 1.3 + .15))
    for corner, w in near.items():
        out[f"{prefix}{corner}1"] = w * h * (1 - k)
        out[f"{prefix}{corner}2"] = w * h * k
    out[parent] = 1 - h
    return out


def coat(m, rows, opening, cols, outer, inner, thickness=.022, trim=.045):
    """rows: (z, raio_x, raio_y, centro_y, abertura, peso(ang)). outer(linha, coluna) dá a cor."""
    grid = []
    for z, a, b, cy, open_deg, weight in rows:
        row = []
        for c in range(cols + 1):
            # primeira e última coluna estreitas: são o debrum
            k = 0 if c == 0 else 1 if c == cols else trim + (1 - 2 * trim) * (c - 1) / (cols - 2)
            t = open_deg + (360 - 2 * open_deg) * k
            r = math.radians(t)
            row.append(((a * math.sin(r), cy - b * math.cos(r), z), weight(t)))
        grid.append(row)
    m.sheet(grid, outer, inner, thickness)


def spring_skirt(prefix, amount):
    """Casaco acompanhando a passada: a frente abre com a coxa que avança."""
    def extra(t):
        out = {}
        for s, c in ((1, "L"), (-1, "R")):
            swing = s * math.cos(math.tau * t)
            out[f"{prefix}F{c}1"] = (-amount * max(0, swing) + 3, 0, 0)
            out[f"{prefix}B{c}1"] = (amount * .9 * max(0, -swing) + amount * .25, 0, 0)
            out[f"{prefix}F{c}2"] = (amount * .3, 0, 0)
            out[f"{prefix}B{c}2"] = (amount * .2 * math.sin(math.tau * 2 * t), 0, 0)
        return out
    return extra


# ---------- Matteo ----------

def matteo():
    COAT, TRIM, LINING = "1b1d25", "08090e", "4a1a22"
    VEST, SHIRT, LEATHER, BELT = "5a3222", "0b0c12", "42312a", "6b4528"
    BRASS, SKIN, SHADE, HAIR = "b48a45", "c99a7e", "9c735d", "35241e"
    COLLAR, PANTS, BOOT, SOLE, GLASS = "e6dfd0", "090a10", "40322b", "1b171b", "c01820"
    j = dict(hips=(0, 0, 1.0), spine=(0, 0, 1.12), chest=(0, .01, 1.3), neck=(0, .02, 1.56), head=(0, 0, 1.63),
             top=(0, 0, 1.86), clav=(.04, .01, 1.5), shoulder=(.2, .015, 1.5), elbow=(.42, .025, 1.5),
             wrist=(.63, .015, 1.5), knuckle=(.74, .015, 1.5), tip=(.85, .015, 1.48), hip=(.1, 0, .97),
             knee=(.125, -.012, .53), ankle=(.14, .02, .1), ball=(.14, -.12, .03), toe=(.14, -.2, .03))
    top, mid, low = 1.1, .76, .42
    bones = humanoid(j, skirt_bones("Coat", "Hips", top, mid, low, (.2, .28, .35)))
    m = Mesh()  # sempre visível
    shirt = Mesh()  # só sem o sobretudo
    c = Mesh()  # sobretudo
    plus = Mesh()  # reforço, por cima do sobretudo

    # tronco: colete de couro na frente, camisa preta por baixo
    def front(a):
        return VEST if min(a, 360 - a) < 75 else SHIRT
    m.tube([((0, 0, .93), .145, .11, "Hips", PANTS), ((0, 0, 1.06), .165, .12, "Hips", front),
            ((0, 0, 1.16), .16, .118, "Spine", front), ((0, 0, 1.32), .185, .135, "Chest", front),
            ((0, .01, 1.45), .185, .125, "Chest", SHIRT), ((0, .02, 1.53), .1, .085, "Chest", SHIRT),
            ((0, .015, 1.58), .068, .066, mix("Chest", "Neck", .6), SHIRT)], n=8)
    m.box((0, -.137, 1.37), (.2, .03, .032), "Chest", BELT)
    m.box((-.045, -.155, 1.37), (.035, .02, .045), "Chest", BRASS)
    for z in (1.15, 1.22, 1.29):
        m.box((0, -.126 - (z - 1.15) * .08, z), (.018, .014, .018), "Spine", BRASS)
    # cinto, fivela e frascos
    m.tube([((0, 0, 1.05), .182, .136, "Hips", BELT), ((0, 0, 1.115), .182, .136, "Hips", BELT)], n=8)
    m.box((0, -.14, 1.083), (.085, .025, .075), "Hips", BRASS)
    m.box((0, -.15, 1.083), (.045, .02, .038), "Hips", LEATHER)
    m.box((-.1, -.135, 1.0), (.05, .045, .08), "Hips", "4d8a86")
    m.box((-.1, -.135, 1.05), (.025, .03, .03), "Hips", BRASS)
    m.box((.09, -.135, 1.0), (.065, .05, .095), "Hips", LEATHER)

    # colarinho de padre
    m.tube([((0, .012, 1.55), .082, .078, "Neck", SHIRT), ((0, .008, 1.61), .07, .07, "Neck", SHIRT)], n=8)
    m.box((0, -.066, 1.583), (.055, .03, .06), "Neck", COLLAR)
    m.tube([((0, .01, 1.58), .056, .058, "Neck", SHADE), ((0, .005, 1.66), .055, .06, "Head", SHADE)], n=6)

    # cabeça
    face = lambda a: SKIN if min(a, 360 - a) < 125 else HAIR
    low_face = lambda a: SKIN
    m.tube([((0, -.022, 1.622), .038, .045, "Head", low_face), ((0, -.012, 1.65), .064, .078, "Head", low_face),
            ((0, 0, 1.7), .076, .092, "Head", face), ((0, .002, 1.765), .082, .098, "Head", face),
            ((0, .004, 1.825), .078, .094, "Head", HAIR), ((0, .006, 1.85), .05, .062, "Head", HAIR)], n=8)
    # cabelo cacheado, volumoso em cima e raspado nos lados
    for x, y, z, sx, sy, r in ((-.045, -.055, 1.845, .075, .07, 20), (.02, -.066, 1.855, .08, .065, -15),
                               (.062, -.035, 1.84, .06, .075, 30), (-.055, .01, 1.85, .075, .08, -20),
                               (.015, 0, 1.868, .09, .09, 25), (.05, .05, 1.842, .07, .075, 10),
                               (-.035, .07, 1.835, .08, .065, -10)):
        m.box((x * .8, y, z), (sx * .88, sy, .055), "Head", HAIR if r > 0 else "4b342a", rot=(0, 0, r), taper=(.7, .7))
    m.box((0, -.104, 1.715), (.026, .035, .05), "Head", SKIN, taper=(.6, .4))
    m.box((0, -.108, 1.677), (.082, .03, .024), "Head", HAIR, taper=(.75, .8))
    for s in (1, -1):
        m.box((s * .046, -.1, 1.672), (.02, .024, .018), "Head", HAIR)
        m.box((s * .034, -.1, 1.773), (.05, .016, .013), "Head", HAIR, rot=(0, s * -14, 0))
        m.box((s * .084, .008, 1.72), (.018, .035, .05), "Head", SKIN)
        # óculos redondos
        m.tube([((s * .036, -.112, 1.738), .036, .036, "Head", "15131a"), ((s * .036, -.1, 1.738), .036, .036, "Head", "15131a")],
               axis="y", n=8)
        m.tube([((s * .036, -.1165, 1.738), .03, .03, "Head", GLASS), ((s * .036, -.108, 1.738), .03, .03, "Head", GLASS)],
               axis="y", n=8)
        m.box((s * .076, -.055, 1.742), (.008, .1, .01), "Head", "15131a")

    # sobretudo
    def skirt(z):
        return lambda t: skirt_weight("Coat", t, z, top, mid, low, "Hips")

    def const(w):
        return lambda t: w
    rows = [(1.535, .11, .1, .02, 42, const("Chest")), (1.5, .185, .135, .018, 36, const("Chest")),
            (1.4, .215, .165, .01, 40, const("Chest")), (1.25, .205, .158, .005, 42, const(mix("Chest", "Spine", .5))),
            (1.1, .205, .155, 0, 40, const("Hips")), (.94, .25, .19, .005, 34, skirt(.94)), (.76, .29, .23, .01, 30, skirt(.76)),
            (.58, .33, .265, .015, 28, skirt(.58)), (.46, .355, .285, .02, 27, skirt(.46)), (.42, .36, .29, .02, 27, skirt(.42))]
    cols = 12
    coat(c, rows, None, cols, lambda r, c: TRIM if r == 8 or c in (0, cols - 1) else COAT, LINING)
    # gola larga levantada e lapelas
    grid = []
    for z, a, b in ((1.53, .115, .105), (1.6, .125, .115), (1.655, .15, .135)):
        grid.append([((a * math.sin(math.radians(t)), .025 - b * math.cos(math.radians(t)), z - (.03 if t in (55, 305) and z > 1.6 else 0)), "Chest")
                     for t in range(55, 306, 25)])
    c.sheet(grid, TRIM, "2a1016", .018)
    for s in (1, -1):
        c.box((s * .13, -.14, 1.42), (.06, .03, .2), "Chest", TRIM, rot=(6, s * 20, s * 30), taper=(1.5, 1))
        L, sk = side(s), lambda a, z: skirt_weight("Coat", a if s > 0 else 360 - a, z, top, mid, low, "Hips")
        # bolsos e bolsas laterais
        c.box((s * .262, -.085, .8), (.045, .12, .3), sk(70, .85), TRIM, rot=(0, s * -12, s * 25), taper=(.9, .9))
        c.box((s * .232, .0, 1.04), (.07, .11, .11), "Hips", LEATHER)
        c.box((s * .25, .0, 1.075), (.06, .12, .04), "Hips", BELT)
        if s > 0:
            for z in (.93, .8, .67):
                r = .25 + (.94 - z) * .24
                c.box((r * .62, -(r * .8) * .84, z), (.032, .03, .032), sk(38, z), BRASS)
        # ombro, manga e punho largo
        c.tube([((s * .12, .015, 1.475), .085, .07, L + "Shoulder", COAT), ((s * .19, .015, 1.497), .088, .082, mix(L + "Shoulder", L + "UpperArm", .6), COAT),
                ((s * .27, .018, 1.5), .078, .076, L + "UpperArm", COAT), ((s * .38, .023, 1.5), .068, .068, L + "UpperArm", COAT),
                ((s * .42, .025, 1.5), .068, .068, mix(L + "UpperArm", L + "LowerArm", .5), COAT),
                ((s * .46, .023, 1.5), .066, .066, L + "LowerArm", COAT), ((s * .56, .018, 1.5), .064, .064, L + "LowerArm", COAT)], axis="x", n=6)
        c.tube([((s * .5, .02, 1.5), .083, .083, L + "LowerArm", TRIM), ((s * .61, .016, 1.5), .092, .092, L + "LowerArm", TRIM)], axis="x", n=6)
        c.box((s * .165, .015, 1.578), (.11, .06, .02), L + "Shoulder", TRIM, rot=(0, s * 12, 0))
        m.tube([((s * .6, .015, 1.5), .045, .042, L + "LowerArm", LEATHER), ((s * .64, .015, 1.5), .036, .032, L + "Hand", LEATHER)], axis="x", n=6)
        hand(m, s, (.625, .015, 1.5), 1.1, LEATHER)
        # pernas e botas
        # lateral cinza-escura: no breu, a calça preta sumiria inteira
        pants = lambda a, s=s: COAT if (a < 180) == (s > 0) and 50 < min(a, 360 - a) < 130 else PANTS
        m.tube([((s * .085, 0, .99), .088, .105, "Hips", pants), ((s * .1, 0, .9), .09, .105, L + "UpperLeg", pants),
                ((s * .12, -.01, .6), .07, .08, L + "UpperLeg", pants), ((s * .125, -.012, .53), .066, .076, mix(L + "UpperLeg", L + "LowerLeg", .5), pants),
                ((s * .128, -.005, .46), .065, .074, L + "LowerLeg", pants), ((s * .133, .005, .33), .08, .088, L + "LowerLeg", pants),
                ((s * .133, .005, .3), .06, .066, L + "LowerLeg", pants)], n=6)
        m.tube([((s * .133, .005, .335), .068, .075, L + "LowerLeg", BOOT), ((s * .137, .012, .2), .06, .068, L + "LowerLeg", BOOT),
                ((s * .14, .015, .09), .058, .078, L + "Foot", BOOT)], n=6)
        for z in (.3, .2):
            m.tube([((s * .135, .007, z), .075, .082, L + "LowerLeg", BELT), ((s * .135, .007, z + .026), .075, .082, L + "LowerLeg", BELT)], n=6)
            m.box((s * .205, -.02, z + .013), (.016, .03, .034), L + "LowerLeg", BRASS)
        boot(m, s, (.14, .02, 0), .3, .115, BOOT, SOLE)
    # bainha nas costas, atravessada: rente à camisa ou por cima do sobretudo
    for part, y in ((shirt, .155), (c, .2)):
        part.box((-.035, y, 1.24), (.065, .035, .78), "Chest", LEATHER, rot=(0, 28, 0), taper=(1.1, 1))
        part.box((.14, y, 1.57), (.08, .05, .05), "Chest", BRASS, rot=(0, 28, 0))
        part.box((-.207, y, .917), (.06, .045, .06), "Chest", BRASS, rot=(0, 28, 0))
    # camisa de padre: mangas justas, punhos brancos, correia da bainha e bolsas no cinto
    sleeve = lambda a: COAT if min(a, 360 - a) < 30 else SHIRT  # dorso do braço, pelo mesmo motivo da calça
    for s in (1, -1):
        L = side(s)
        shirt.tube([((s * .1, .012, 1.47), .07, .065, L + "Shoulder", sleeve), ((s * .19, .015, 1.495), .072, .07, mix(L + "Shoulder", L + "UpperArm", .6), sleeve),
                    ((s * .27, .018, 1.5), .062, .06, L + "UpperArm", sleeve), ((s * .38, .023, 1.5), .05, .05, L + "UpperArm", sleeve),
                    ((s * .42, .025, 1.5), .052, .052, mix(L + "UpperArm", L + "LowerArm", .5), sleeve), ((s * .47, .023, 1.5), .053, .053, L + "LowerArm", sleeve),
                    ((s * .575, .018, 1.5), .044, .044, L + "LowerArm", COLLAR), ((s * .61, .016, 1.5), .05, .05, L + "LowerArm", COLLAR)], axis="x", n=6)
        shirt.box((s * .185, .02, 1.04), (.06, .1, .1), "Hips", LEATHER)
        shirt.box((s * .195, .02, 1.075), (.055, .11, .035), "Hips", BELT)
    shirt.box((.0, -.138, 1.34), (.05, .025, .42), "Chest", BELT, rot=(-4, 28, 0))
    # reforço: chapéu de aba larga e bandana no rosto, abaixo dos óculos
    HAT, HAT_L, BAND, CLOTH, CLOTH_D = "1b1d25", "08090e", "08090e", "0b0c12", "06070a"
    plus.tube([((0, .008, 1.8), .102, .118, "Head", BAND), ((0, .01, 1.838), .104, .12, "Head", HAT), ((0, .014, 1.93), .092, .106, "Head", HAT_L),
               ((0, .016, 1.948), .07, .084, "Head", HAT_L)], n=10)
    brim = []
    for k, (rx, ry) in enumerate(((.09, .105), (.17, .185), (.235, .245))):
        line = []
        for i in range(17):
            t = math.radians(180 + 360 * i / 16)
            x, y = math.sin(t), -math.cos(t)
            # aba erguida dos lados e na frente, para os óculos continuarem à vista da câmera
            up = (0, .0, .034)[k] * abs(x) + (0, .012, .03)[k] * max(0, -y)
            line.append(((x * rx, .008 + y * ry * (.76 if y < 0 else 1), 1.806 + up - (0, .004, .01)[k] * max(0, y)), "Head"))
        brim.append(line)
    plus.sheet(brim, lambda r, k: HAT_L if r == 1 else HAT, HAT, .012, center=(0, 0))
    plus.tube([((0, -.018, 1.612), .06, .068, "Head", CLOTH_D), ((0, -.012, 1.65), .076, .092, "Head", CLOTH), ((0, -.002, 1.69), .086, .106, "Head", CLOTH),
               ((0, .0, 1.712), .087, .106, "Head", CLOTH)], n=8)
    plus.box((0, -.106, 1.702), (.05, .034, .036), "Head", CLOTH, taper=(.6, .7))
    plus.spike((0, -.07, 1.64), (0, -.125, 1.5), .085, mix("Head", "Chest", .35), CLOTH, n=4, flat=.5)
    # nó e pontas atrás
    plus.box((0, .112, 1.69), (.05, .035, .04), "Head", CLOTH_D)
    for s in (1, -1):
        plus.box((s * .035, .135, 1.625), (.04, .014, .12), "Head", CLOTH, rot=(14, s * -16, 0), taper=(.6, 1))

    arm = make_armature("Matteo", bones)
    m.scale_head(j["head"], 1.22)
    plus.scale_head(j["head"], 1.22)
    ob = m.build("MatteoMalha", arm)
    parts = [shirt.build("Camisa", arm), c.build("Sobretudo", arm), plus.build("Reforco", arm)]
    stance = {"LeftUpperArm": (-8, 66, 0), "LeftLowerArm": (0, 0, -28), "LeftUpperLeg": (-10, -5, 0), "LeftLowerLeg": (16, 0, 0),
              "LeftFoot": (-6, 5, 0), "Spine": (4, 0, 0), "LeftMiddleProximal": (0, 35, 0)}
    grip = {"RightMiddleProximal": (0, -95, 0), "RightLowerArm": (0, 0, 42)}
    animate(arm, ob, "idle-loop", 72, idle({**stance, **grip}))
    run = {**stance, **grip, "LeftUpperLeg": (0, -3, 0), "LeftLowerLeg": (4, 0, 0), "LeftFoot": (0, 3, 0)}
    animate(arm, ob, "walk-loop", 30, gait(run, 26, 50, 22, 7, 0, extra=spring_skirt("Coat", 20)), 2)
    animate(arm, ob, "run-loop", 20, gait(run, 42, 85, 34, 17, .035, extra=spring_skirt("Coat", 34)), 2)
    return arm, *parts, ob


def sabre():
    """Sabre com a empunhadura na origem e a lâmina para Z+; o fio aponta para Y-."""
    m = Mesh()
    STEEL, EDGE, BRASS, GRIP = "a9b4c0", "e9eef0", "c9a25a", "3a2b26"
    m.box((0, 0, 0), (.034, .042, .17), "x", GRIP)
    m.box((0, .005, -.1), (.045, .055, .035), "x", BRASS)
    m.box((0, -.012, .095), (.085, .14, .024), "x", BRASS)
    m.box((0, -.075, .035), (.022, .02, .12), "x", BRASS, rot=(8, 0, 0))
    m.box((0, -.05, -.06), (.022, .09, .02), "x", BRASS, rot=(-38, 0, 0))
    pts = [(.1, 0, .031), (.35, -.012, .031), (.6, -.005, .029), (.8, .022, .025), (.95, .06, .004)]
    for a, b in zip(pts, pts[1:]):
        for lo, hi, col in ((-1, .1, EDGE), (.1, 1, STEEL)):
            ids = [m.vert((x, y + k * h, z), "x") for z, y, h in (a, b) for x, k in
                   ((-.004 if lo < 0 else -.011, lo), (.004 if lo < 0 else .011, lo), (.011, hi), (-.011, hi))]
            for f in ((0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
                m.face([ids[i] for i in f], col)
    return m.build("Sabre")


# ---------- ghouls ----------

def ghoul_joints():
    return dict(hips=(0, .01, 1.06), spine=(0, .015, 1.18), chest=(0, .03, 1.38), neck=(0, .045, 1.63), head=(0, .01, 1.73),
                top=(0, -.01, 1.95), clav=(.04, .03, 1.57), shoulder=(.185, .035, 1.58), elbow=(.43, .045, 1.58),
                wrist=(.68, .03, 1.58), knuckle=(.8, .03, 1.58), tip=(.93, .03, 1.54), hip=(.09, .01, 1.02),
                knee=(.115, -.01, .6), ankle=(.13, .045, .12), ball=(.13, -.12, .03), toe=(.13, -.21, .025))


SKIN, SKIN_D, SKIN_L = "a39db4", "77718c", "c0bbc9"
BLOOD, BLOOD_L, DARK, TOOTH = "5e141d", "7d1d24", "1d1016", "d6cdb4"


def ghoul_head(m):
    def skull(a):
        return SKIN_L if min(a, 360 - a) < 70 else SKIN
    m.tube([((0, .03, 1.58), .062, .062, "Chest", SKIN_D), ((0, .025, 1.66), .05, .055, "Neck", SKIN_D),
            ((0, .012, 1.76), .05, .055, "Head", SKIN_D)], n=6)
    m.tube([((0, -.005, 1.745), .058, .07, "Head", SKIN), ((0, -.01, 1.795), .072, .088, "Head", skull),
            ((0, 0, 1.855), .084, .104, "Head", skull), ((0, .008, 1.915), .08, .1, "Head", SKIN_L),
            ((0, .01, 1.958), .048, .062, "Head", SKIN_L)], n=8)
    # focinho de caveira: olhos fundos, nariz aberto, boca com dentes
    for s in (1, -1):
        m.box((s * .034, -.096, 1.838), (.046, .024, .04), "Head", DARK, rot=(0, s * 12, 0))
        m.box((s * .034, -.11, 1.836), (.016, .008, .014), "Head", "e0463c")
        m.box((s * .036, -.098, 1.795), (.018, .02, .055), "Head", BLOOD)
        m.box((s * .087, .012, 1.83), (.018, .035, .055), "Head", SKIN_D)
        m.box((s * .06, -.07, 1.8), (.03, .05, .03), "Head", SKIN_L)
    m.box((0, -.1, 1.805), (.022, .02, .026), "Head", DARK, taper=(.3, 1))
    m.box((0, -.088, 1.755), (.076, .035, .05), "Head", DARK)
    for i in range(4):
        x = (i - 1.5) * .019
        m.spike((x, -.106, 1.781), (x, -.11, 1.752), .01, "Head", TOOTH, n=4)
        m.spike((x, -.108, 1.716), (x, -.108, 1.742), .009, "Jaw", TOOTH, n=4)
    m.box((0, -.07, 1.707), (.085, .08, .034), "Jaw", SKIN, taper=(1.15, 1))
    m.box((0, -.108, 1.7), (.045, .01, .03), "Jaw", BLOOD)


def ghoul_limbs(m, legs=True, arms=True, trousers=None):
    for s in (1, -1):
        L = side(s)
        if arms:
            m.tube([((s * .1, .03, 1.55), .07, .075, L + "Shoulder", SKIN), ((s * .18, .035, 1.575), .07, .068, mix(L + "Shoulder", L + "UpperArm", .6), SKIN_L),
                    ((s * .26, .038, 1.58), .055, .055, L + "UpperArm", SKIN), ((s * .39, .043, 1.58), .038, .04, L + "UpperArm", SKIN)
                    , ((s * .43, .045, 1.58), .04, .042, mix(L + "UpperArm", L + "LowerArm", .5), SKIN)], axis="x", n=6)
        m.tube([((s * .43, .045, 1.58), .04, .042, mix(L + "UpperArm", L + "LowerArm", .5), SKIN), ((s * .49, .042, 1.58), .046, .046, L + "LowerArm", SKIN),
                ((s * .56, .038, 1.58), .04, .04, L + "LowerArm", BLOOD), ((s * .7, .03, 1.58), .032, .03, mix(L + "LowerArm", L + "Hand", .5), BLOOD)], axis="x", n=6)
        m.box((s * .535, .0, 1.595), (.05, .025, .03), L + "LowerArm", BLOOD_L, rot=(0, 0, s * 20))
        hand(m, s, (.69, .03, 1.58), 1.3, BLOOD, claw=BLOOD_L, claw_len=.075, spread=.018)
        skin, shade = (trousers, trousers) if trousers else (SKIN, SKIN_L)
        m.tube([((s * .065, .01, 1.07), .06, .075, "Hips", skin), ((s * .088, .01, .95), .078, .092, L + "UpperLeg", shade),
                ((s * .108, 0, .72), .06, .066, L + "UpperLeg", skin), ((s * .115, -.01, .6), .052, .058, mix(L + "UpperLeg", L + "LowerLeg", .5), skin),
                ((s * .118, 0, .52), .05, .056, L + "LowerLeg", skin)], n=6)
        m.tube([((s * .118, 0, .54), .05, .056, L + "LowerLeg", SKIN), ((s * .122, .02, .42), .055, .064, L + "LowerLeg", SKIN),
                ((s * .128, .04, .2), .032, .038, L + "LowerLeg", SKIN_D), ((s * .13, .045, .09), .035, .045, L + "Foot", SKIN)], n=6)
        # pé descalço comprido
        m.tube([((s * .13, .085, .035), .032, .035, L + "Foot", SKIN), ((s * .13, .02, .065), .042, .06, L + "Foot", SKIN),
                ((s * .135, -.12, .035), .06, .034, mix(L + "Foot", L + "Toes", .5), SKIN_L), ((s * .137, -.19, .022), .056, .02, L + "Toes", SKIN_D)], axis="y", n=6)
        for i in range(3):
            x = s * (.137 + (i - 1) * .036)
            m.spike((x, -.185, .02), (x, -.235, .008), .018, L + "Toes", SKIN_D, n=4)


def ghoul_anims(arm, ob, stance, sway=1.0, speed=1.0):
    def jaw(t):
        return {"Jaw": (14 + 8 * math.sin(math.tau * t), 0, 0)}
    base = idle(stance, 2.6)

    def still(t):
        p = base(t)
        p["Jaw"] = jaw(t)["Jaw"]
        h = p.get("Head", (0, 0, 0))
        p["Head"] = (h[0], h[1] + 5 * sway * math.sin(math.tau * t), h[2])
        return p
    animate(arm, ob, "idle-loop", int(60 / speed), still)
    move = {**stance, "LeftUpperLeg": (-8, -3, 0), "LeftLowerLeg": (14, 0, 0), "LeftFoot": (-6, 3, 0)}
    animate(arm, ob, "walk-loop", int(36 / speed), gait(move, 22, 38, 12, 6, 0, 9, extra=jaw), 2)
    animate(arm, ob, "run-loop", int(18 / speed), gait(move, 46, 80, 24, 18, .04, 10, extra=jaw), 2)


JAW = [("Jaw", "Head", (0, .0, 1.75), (0, -.1, 1.71))]
HUNCH = {"Spine": (16, 0, 0), "Chest": (16, 0, 0), "Neck": (4, 0, 0), "Head": (-24, 0, 0), "LeftShoulder": (0, 8, -8),
         "LeftUpperArm": (-26, 62, 0), "LeftLowerArm": (0, 0, -42), "LeftHand": (0, 18, 0), "LeftMiddleProximal": (0, 22, 0),
         "LeftUpperLeg": (-26, -5, 0), "LeftLowerLeg": (38, 0, 0), "LeftFoot": (-12, 5, 0)}


def ghoul():
    j = ghoul_joints()
    m = Mesh()
    belly = lambda a: SKIN_L if min(a, 360 - a) < 60 else SKIN
    ribs = lambda a: SKIN_D if 50 < min(a, 360 - a) < 130 else belly(a)
    m.tube([((0, .01, .98), .1, .085, "Hips", SKIN), ((0, .01, 1.08), .14, .1, "Hips", SKIN), ((0, .012, 1.19), .118, .088, "Spine", SKIN_D),
            ((0, .02, 1.3), .125, .095, mix("Spine", "Chest", .5), ribs), ((0, .028, 1.42), .16, .12, "Chest", belly),
            ((0, .035, 1.53), .175, .115, "Chest", SKIN), ((0, .035, 1.6), .085, .07, "Chest", SKIN)], n=8)
    # costelas e espinha saltadas, legíveis de cima
    for s in (1, -1):
        for z in (1.28, 1.335, 1.39):
            m.box((s * .085, -.075 - (z - 1.28) * .2, z), (.085, .03, .02), "Chest", SKIN_L, rot=(0, s * -18, s * 30))
        m.box((s * .075, -.085, 1.5), (.12, .03, .07), "Chest", SKIN_L, rot=(-12, 0, s * 14))
        m.box((s * .09, .135, 1.47), (.08, .03, .12), "Chest", SKIN_L, rot=(8, s * 15, s * -12))
    for i in range(6):
        z = 1.16 + i * .075
        m.spike((0, .1 + .035 * min(1, i / 3), z), (0, .145 + .045 * min(1, i / 3), z + .015), .026, "Spine" if i < 2 else "Chest", SKIN_L, n=4)
    m.box((.02, -.1, 1.45), (.07, .03, .09), "Chest", BLOOD, rot=(-8, 0, 0), taper=(.6, 1))
    ghoul_head(m)
    ghoul_limbs(m)
    arm = make_armature("Ghoul", humanoid(j, JAW))
    m.scale_head(j["head"], 1.16)
    ob = m.build("GhoulMalha", arm)
    ghoul_anims(arm, ob, HUNCH)
    return arm, ob


def ghoul_domestico():
    """Criado do vampiro: libré verde com botões dourados, camisa suja e avental. Sem referência própria."""
    LIVERY, LIVERY_D, GOLD = "2f5040", "213a30", "b48a45"
    SHIRT, SHIRT_D, TROUSER = "b0a68f", "83796a", "3f3531"
    j = ghoul_joints()
    top, mid, low = 1.12, .9, .68
    bones = humanoid(j, JAW + skirt_bones("Tail", "Hips", top, mid, low, (.16, .2, .23), ("BL", "BR")))
    m = Mesh()
    vest = lambda a: LIVERY if min(a, 360 - a) > 25 else SHIRT
    m.tube([((0, .01, .98), .105, .09, "Hips", TROUSER), ((0, .01, 1.08), .148, .11, "Hips", LIVERY), ((0, .012, 1.19), .135, .105, "Spine", LIVERY),
            ((0, .02, 1.3), .145, .112, mix("Spine", "Chest", .5), vest), ((0, .028, 1.42), .175, .132, "Chest", vest),
            ((0, .035, 1.54), .18, .12, "Chest", SHIRT), ((0, .035, 1.61), .085, .08, "Chest", SHIRT)], n=8)
    for s in (1, -1):
        L = side(s)
        for z in (1.2, 1.28, 1.36):
            m.box((s * .055, -.1 - (z - 1.2) * .12, z), (.024, .02, .024), "Chest" if z > 1.25 else "Spine", GOLD)
        m.box((s * .068, -.104, 1.47), (.05, .025, .19), "Chest", LIVERY_D, rot=(-4, s * 18, 0))
        # camisa bufante, rasgada no cotovelo
        m.tube([((s * .1, .03, 1.55), .08, .08, L + "Shoulder", SHIRT), ((s * .18, .035, 1.578), .085, .082, mix(L + "Shoulder", L + "UpperArm", .6), SHIRT),
                ((s * .28, .038, 1.58), .075, .075, L + "UpperArm", SHIRT), ((s * .38, .043, 1.58), .068, .068, L + "UpperArm", SHIRT_D),
                ((s * .43, .045, 1.58), .07, .07, mix(L + "UpperArm", L + "LowerArm", .5), SHIRT_D), ((s * .47, .045, 1.58), .052, .052, L + "LowerArm", SHIRT_D)], axis="x", n=6)
        for dy, dz in ((-.05, .02), (.05, -.02), (0, -.05)):
            m.spike((s * .46, .045 + dy, 1.58 + dz), (s * .53, .045 + dy * 1.1, 1.58 + dz * 1.2), .03, L + "LowerArm", SHIRT_D)
        m.box((s * .19, .035, 1.645), (.1, .09, .022), L + "Shoulder", GOLD, rot=(0, s * 10, 0))
        # barra da calça rasgada
        for i in range(5):
            a = math.tau * i / 5
            m.spike((s * .119 + .045 * math.sin(a), .0 - .052 * math.cos(a), .54), (s * .121 + .05 * math.sin(a), .01 - .06 * math.cos(a), .44 + .03 * (i % 2)),
                    .034, L + "LowerLeg", TROUSER, flat=.5)
        # abas da casaca
        g = []
        tag = "L" if s > 0 else "R"
        for z, r, tips in ((1.14, .15, 0), (.94, .2, 0), (.7, .235, 0)):
            h = min(1, (top + .02 - z) / .2)
            w = {"Hips": 1 - h, f"TailB{tag}1": h * (1 if z > .8 else .2), f"TailB{tag}2": h * (0 if z > .8 else .8)}
            g.append([((s * r * math.sin(math.radians(t)), .01 - r * .8 * math.cos(math.radians(t)), z + (.12 if t < 110 and z < .8 else 0)), w) for t in (95, 120, 148, 176)])
        m.sheet(g, lambda r, c: LIVERY, LIVERY_D, .016)
    # gravata, faixa e avental ensanguentado
    m.box((0, -.075, 1.59), (.1, .045, .045), "Chest", "7c2f3a")
    m.box((0, -.105, 1.53), (.05, .025, .1), "Chest", "7c2f3a", rot=(-14, 0, 0), taper=(.6, 1))
    m.tube([((0, .01, 1.1), .156, .118, "Hips", SHIRT_D), ((0, .01, 1.15), .15, .114, "Hips", SHIRT_D)], n=8)
    g = []
    for z, y in ((1.12, -.108), (.95, -.118), (.78, -.125), (.66, -.13)):
        h = min(1, (1.12 - z) / .35)
        g.append([((x, y + abs(x) * .25, z + (.04 if abs(x) > .1 and z < .7 else 0)),
                   {"Hips": 1 - .6 * h, "LeftUpperLeg": .6 * h * (.5 + x * 4), "RightUpperLeg": .6 * h * (.5 - x * 4)}) for x in (-.115, -.04, .04, .115)])
    m.sheet(g, lambda r, c: BLOOD if (r, c) in ((1, 1), (2, 1), (1, 2)) else SHIRT, SHIRT_D, .014, center=(0, .2))
    ghoul_head(m)
    # tufos ralos de cabelo, para não confundir com o ghoul comum
    for s in (1, -1):
        m.box((s * .082, .035, 1.865), (.03, .1, .075), "Head", "5b5560", taper=(.6, .8))
    m.box((0, .1, 1.85), (.13, .035, .1), "Head", "5b5560", taper=(.7, .6))
    ghoul_limbs(m, arms=False, trousers=TROUSER)
    arm = make_armature("GhoulDomestico", bones)
    m.scale_head(j["head"], 1.16)
    ob = m.build("GhoulDomesticoMalha", arm)
    stance = {**HUNCH, "Spine": (8, 0, 0), "Chest": (12, 0, 0), "Head": (-10, 7, 0), "LeftUpperLeg": (-14, -3, 0), "LeftLowerLeg": (20, 0, 0),
              "LeftFoot": (-6, 3, 0), "LeftUpperArm": (-14, 70, 0), "RightMiddleProximal": (0, -80, 0)}
    ghoul_anims(arm, ob, stance, speed=.75)
    return arm, ob


def castical():
    """Arma improvisada do ghoul doméstico. Origem na empunhadura, velas para Z+."""
    m = Mesh()
    GOLD, WAX, FLAME = "cfa54d", "efe6cf", "ffb347"
    m.tube([((0, 0, -.2), .07, .07, "x", GOLD), ((0, 0, -.17), .07, .07, "x", GOLD), ((0, 0, -.14), .02, .02, "x", GOLD),
            ((0, 0, .1), .02, .02, "x", GOLD), ((0, 0, .15), .038, .038, "x", GOLD), ((0, 0, .2), .02, .02, "x", GOLD), ((0, 0, .36), .018, .018, "x", GOLD)], n=6)
    m.box((0, 0, .27), (.34, .028, .028), "x", GOLD)
    for x, z in ((-.155, .3), (0, .36), (.155, .3)):
        m.box((x, 0, z), (.06, .06, .04), "x", GOLD, taper=(1.2, 1.2))
        m.box((x, 0, z + .07), (.032, .032, .1), "x", WAX)
        m.spike((x, 0, z + .12), (x, 0, z + .18), .017, "x", FLAME, n=4)
    return m.build("Castical")


# ---------- lobisomem ----------

def lobisomem(dress=None):
    """dress(m) acrescenta peças de roupa antes de montar; ver stefan.py."""
    FUR, FUR_D, FUR_L, MUZZLE = "3d3a4c", "292735", "585469", "6a6578"
    CLAW, EYE, NOSE, TOOTHW, MOUTH = "e4e0dc", "ffd45e", "17141d", "f2ecdc", "7a2530"
    j = dict(hips=(0, .03, 1.33), spine=(0, .03, 1.5), chest=(0, .02, 1.74), neck=(0, .0, 2.12), head=(0, -.05, 2.27),
             top=(0, -.08, 2.56), clav=(.07, .02, 2.0), shoulder=(.3, .03, 2.03), elbow=(.6, .045, 2.03),
             wrist=(.9, .03, 2.03), knuckle=(1.03, .03, 2.03), tip=(1.18, .03, 1.97), hip=(.14, .03, 1.27),
             knee=(.19, -.08, .82), ankle=(.215, .14, .3), ball=(.22, -.08, .05), toe=(.22, -.24, .04))
    tail = [(0, .17, 1.33), (0, .36, 1.16), (0, .5, .9), (0, .58, .62)]
    bones = humanoid(j, [("Jaw", "Head", (0, -.1, 2.29), (0, -.3, 2.24)),
                         ("Tail1", "Hips", tail[0], tail[1]), ("Tail2", "Tail1", tail[1], tail[2]), ("Tail3", "Tail2", tail[2], tail[3])])
    m = Mesh()
    chest = lambda a: FUR_L if min(a, 360 - a) < 50 else FUR
    m.tube([((0, .03, 1.24), .12, .12, "Hips", FUR), ((0, .035, 1.34), .2, .165, "Hips", FUR), ((0, .03, 1.5), .185, .145, "Spine", chest),
            ((0, .025, 1.66), .21, .165, mix("Spine", "Chest", .5), chest), ((0, .02, 1.84), .285, .215, "Chest", chest),
            ((0, .025, 2.0), .31, .22, "Chest", FUR), ((0, .03, 2.13), .2, .18, "Chest", FUR), ((0, .0, 2.22), .12, .13, "Neck", FUR)], n=8)
    for s in (1, -1):
        m.box((s * .125, -.185, 1.87), (.2, .06, .15), "Chest", FUR_L, rot=(-8, 0, s * 18), taper=(.85, .7))
    # juba: três fileiras de tufos para baixo e para fora
    import random
    rnd = random.Random(7)
    for z, rx, ry, n, size, drop, w in ((2.24, .13, .14, 9, .2, .1, "Neck"), (2.15, .21, .19, 11, .24, .17, "Chest"), (2.05, .29, .225, 13, .25, .22, "Chest")):
        for i in range(n):
            a = math.tau * (i + .5 * (z > 2.1)) / n
            x, y = math.sin(a), -math.cos(a)
            k = 1 + rnd.uniform(-.12, .15)
            m.spike((x * rx * .85, y * ry * .85 + .01, z), (x * (rx + size * .55 * k), y * (ry + size * .5 * k) + .01, z - drop * k), .095, w,
                    (FUR, FUR_D, FUR_L)[(i * 2 + int(z * 100)) % 3], n=4, flat=.6)
    # crista de pelo nas costas, visível de cima
    for i in range(6):
        z = 2.05 - i * .13
        y = (.22, .23, .2, .175, .165, .18)[i]
        m.spike((0, y - .03, z), (0, y + .13, z - .1), .075, "Chest" if i < 3 else "Spine" if i < 5 else "Hips", FUR_D, n=4)
    # cabeça
    m.tube([((0, .09, 2.34), .1, .11, "Head", FUR), ((0, .0, 2.37), .135, .135, "Head", FUR), ((0, -.1, 2.37), .125, .115, "Head", FUR),
            ((0, -.17, 2.345), .085, .075, "Head", MUZZLE), ((0, -.3, 2.31), .055, .045, "Head", MUZZLE), ((0, -.335, 2.31), .04, .032, "Head", MUZZLE)], axis="y", n=8)
    m.box((0, -.345, 2.335), (.055, .04, .038), "Head", NOSE)
    m.tube([((0, -.1, 2.275), .07, .035, "Jaw", FUR_D), ((0, -.2, 2.262), .055, .024, "Jaw", FUR_D), ((0, -.305, 2.25), .036, .018, "Jaw", FUR_D)], axis="y", n=6)
    m.box((0, -.21, 2.283), (.075, .19, .012), "Jaw", MOUTH)
    for s in (1, -1):
        L = side(s)
        m.box((s * .064, -.2, 2.392), (.056, .034, .032), "Head", EYE, rot=(0, s * -20, s * 25))
        m.box((s * .066, -.17, 2.402), (.085, .08, .018), "Head", FUR_D, rot=(14, s * -18, s * 20))
        m.spike((s * .088, .0, 2.45), (s * .125, .015, 2.67), .062, "Head", FUR, n=4, flat=.6)
        m.spike((s * .088, -.022, 2.45), (s * .118, -.012, 2.61), .038, "Head", "4a2c3c", n=4, flat=.5)
        for y, h in ((-.315, .05), (-.25, .03)):
            m.spike((s * .035, y, 2.285), (s * .037, y - .005, 2.285 - h), .013, "Head", TOOTHW, n=4)
        m.spike((s * .03, -.295, 2.26), (s * .03, -.3, 2.3), .011, "Jaw", TOOTHW, n=4)
        for z, out, dn in ((2.38, .11, .03), (2.31, .12, .09)):
            m.spike((s * .1, -.02, z), (s * (.1 + out), .05, z - dn), .06, "Head", FUR_L, n=4, flat=.6)
        # braços fortes
        m.tube([((s * .18, .03, 1.99), .15, .15, L + "Shoulder", FUR), ((s * .3, .032, 2.03), .15, .145, mix(L + "Shoulder", L + "UpperArm", .6), FUR),
                ((s * .42, .037, 2.03), .125, .12, L + "UpperArm", FUR), ((s * .55, .043, 2.03), .085, .085, L + "UpperArm", FUR),
                ((s * .6, .045, 2.03), .085, .085, mix(L + "UpperArm", L + "LowerArm", .5), FUR), ((s * .68, .043, 2.03), .105, .1, L + "LowerArm", FUR),
                ((s * .8, .035, 2.03), .075, .075, L + "LowerArm", FUR_D), ((s * .91, .03, 2.03), .055, .05, mix(L + "LowerArm", L + "Hand", .5), FUR_D)], axis="x", n=6)
        for x, r, w in ((.64, .09, "LowerArm"), (.72, .09, "LowerArm"), (.8, .065, "LowerArm"), (.42, .1, "UpperArm")):
            m.spike((s * x, .04 + r * .6, 2.03), (s * (x - .11), .04 + r + .1, 2.02), .06, L + w, FUR_L if x == .72 else FUR, n=4)
        hand(m, s, (.89, .03, 2.03), 1.75, FUR_D, claw=CLAW, claw_len=.13, spread=.03)
        # pernas de lobo
        m.tube([((s * .09, .03, 1.4), .09, .13, "Hips", FUR), ((s * .15, .02, 1.2), .145, .185, L + "UpperLeg", FUR),
                ((s * .175, -.03, .98), .115, .145, L + "UpperLeg", FUR), ((s * .19, -.075, .83), .088, .1, mix(L + "UpperLeg", L + "LowerLeg", .5), FUR),
                ((s * .195, -.04, .72), .088, .105, L + "LowerLeg", FUR), ((s * .205, .05, .5), .062, .075, L + "LowerLeg", FUR),
                ((s * .215, .135, .32), .05, .062, mix(L + "LowerLeg", L + "Foot", .5), FUR_D), ((s * .218, .09, .17), .055, .062, L + "Foot", FUR_D),
                ((s * .22, .02, .06), .07, .08, L + "Foot", FUR_D)], n=6)
        for z, x, y, w in ((1.2, .28, .05, "UpperLeg"), (1.05, .27, .03, "UpperLeg"), (.72, .26, .0, "LowerLeg")):
            m.spike((s * (x - .05), y, z), (s * (x + .05), y + .06, z - .16), .07, L + w, FUR_L if z > 1.1 else FUR, n=4, flat=.6)
        m.spike((s * .2, .04, .66), (s * .2, .19, .5), .06, L + "LowerLeg", FUR, n=4)
        m.tube([((s * .22, .06, .05), .06, .05, L + "Foot", FUR_D), ((s * .22, -.08, .062), .085, .06, mix(L + "Foot", L + "Toes", .5), FUR),
                ((s * .22, -.2, .04), .09, .038, L + "Toes", FUR)], axis="y", n=6)
        for i in range(4):
            x = s * (.22 + (i - 1.5) * .045)
            m.spike((x, -.19, .042), (x, -.29, .008), .022, L + "Toes", CLAW, n=4)
    # rabo peludo
    m.tube([((0, .14, 1.35), .05, .05, "Hips", FUR), ((0, .24, 1.27), .075, .075, "Tail1", FUR), ((0, .37, 1.13), .115, .1, mix("Tail1", "Tail2", .5), FUR),
            ((0, .46, .95), .13, .11, "Tail2", FUR), ((0, .53, .78), .1, .09, mix("Tail2", "Tail3", .5), FUR_D), ((0, .6, .55), .012, .012, "Tail3", FUR_D)], n=6)
    for s in (1, -1):
        m.spike((s * .07, .42, 1.05), (s * .16, .5, .82), .07, "Tail2", FUR_L, n=4)
        m.spike((s * .05, .5, .88), (s * .11, .6, .64), .06, "Tail3", FUR, n=4)
    if dress:
        dress(m)
    arm = make_armature("Lobisomem", bones)
    m.scale_head(j["head"], 1.14)
    ob = m.build("LobisomemMalha", arm)
    stance = {"Spine": (16, 0, 0), "Chest": (16, 0, 0), "Neck": (6, 0, 0), "Head": (-28, 0, 0), "LeftShoulder": (0, 8, -6),
              "LeftUpperArm": (-18, 56, 0), "LeftLowerArm": (0, 0, -48), "LeftHand": (0, 12, 0), "LeftMiddleProximal": (0, 18, 0), "Jaw": (10, 0, 0),
              "LeftUpperLeg": (-26, -9, 0), "LeftLowerLeg": (30, 0, 0), "LeftFoot": (-4, 9, 0)}

    def wag(t):
        s = math.sin(math.tau * t)
        return {"Tail1": (8, 0, 7 * s), "Tail2": (8, 0, 9 * s), "Tail3": (6, 0, 10 * s)}
    base = idle(stance, 2.4)

    def still(t):
        return {**base(t), **wag(t), "Jaw": (12 + 5 * math.sin(math.tau * t), 0, 0)}
    animate(arm, ob, "idle-loop", 66, still)
    move = {**stance, "LeftUpperLeg": (-12, -4, 0), "LeftLowerLeg": (12, 0, 0), "LeftFoot": (0, 4, 0)}
    animate(arm, ob, "walk-loop", 38, gait(move, 25, 40, 18, 4, 0, 8, extra=wag), 2)

    def run_tail(t):
        return {"Tail1": (38, 0, 0), "Tail2": (16 + 8 * math.sin(math.tau * 2 * t), 0, 0), "Tail3": (12, 0, 0)}
    animate(arm, ob, "run-loop", 20, gait(move, 46, 70, 36, 22, .06, 10, extra=run_tail), 2)
    return arm, ob


# ---------- vampiro ----------

def vampiro():
    COAT, COAT_L, RED, RED_L, LINING = "2a2733", "413d50", "6e1724", "86202b", "5c1420"
    WHITE, WHITE_D, PALE, PALE_D = "d8d2d0", "9d95a3", "b9adc6", "8b7c9c"
    HAIR, BEARD, BLACK, SILVER, EYE, BOOT = "1f1b28", "b9b4c0", "14121a", "9aa0b0", "ff3b3b", "24212b"
    j = dict(hips=(0, 0, 1.1), spine=(0, 0, 1.24), chest=(0, .01, 1.44), neck=(0, .02, 1.74), head=(0, 0, 1.81),
             top=(0, 0, 2.06), clav=(.045, .01, 1.67), shoulder=(.22, .015, 1.67), elbow=(.46, .025, 1.67),
             wrist=(.7, .015, 1.67), knuckle=(.81, .015, 1.67), tip=(.92, .015, 1.65), hip=(.1, 0, 1.06),
             knee=(.12, -.012, .6), ankle=(.135, .02, .11), ball=(.135, -.13, .03), toe=(.135, -.22, .03))
    top, mid, low = 1.22, 1.03, .84
    ctop, cmid, clow = 1.6, 1.0, .38
    cape = []
    for d, x in (("L", 1), ("C", 0), ("R", -1)):
        p = [(x * .2, .14, ctop), (x * .3, .24, cmid), (x * .4, .32, .68), (x * .46, .36, clow)]
        for i in range(3):
            cape.append((f"Cape{d}{i + 1}", "Chest" if i == 0 else f"Cape{d}{i}", p[i], p[i + 1]))
    bones = humanoid(j, skirt_bones("Coat", "Hips", top, mid, low, (.18, .23, .27)) + cape)
    m = Mesh()

    def vest(a):
        return RED if min(a, 360 - a) < 75 else COAT
    m.tube([((0, 0, 1.0), .14, .11, "Hips", BOOT), ((0, 0, 1.16), .16, .12, "Hips", vest), ((0, 0, 1.28), .155, .118, "Spine", vest),
            ((0, 0, 1.46), .195, .14, "Chest", vest), ((0, .01, 1.61), .2, .13, "Chest", COAT), ((0, .02, 1.71), .1, .09, "Chest", COAT),
            ((0, .015, 1.77), .068, .068, mix("Chest", "Neck", .6), COAT)], n=8)
    m.box((0, -.132, 1.38), (.022, .02, .36), "Chest", BLACK, rot=(-4, 0, 0))
    for z, w in ((1.3, "Spine"), (1.39, "Chest"), (1.48, "Chest")):
        m.box((0, -.138 - (z - 1.3) * .08, z), (.125, .018, .018), w, BLACK)
    # jabô branco
    m.box((0, -.145, 1.645), (.075, .05, .06), "Chest", WHITE)
    m.box((0, -.165, 1.555), (.15, .04, .15), "Chest", WHITE, rot=(-8, 0, 0), taper=(.5, .8))
    m.box((0, -.19, 1.54), (.05, .02, .13), "Chest", WHITE_D, rot=(-8, 0, 0), taper=(.5, .8))
    # cabeça
    face = lambda a: PALE if min(a, 360 - a) < 125 else HAIR
    m.tube([((0, .012, 1.75), .052, .056, "Neck", PALE_D), ((0, .005, 1.84), .052, .058, "Head", PALE_D)], n=6)
    m.tube([((0, -.03, 1.795), .032, .04, "Head", lambda a: PALE), ((0, -.014, 1.83), .062, .076, "Head", lambda a: PALE), ((0, 0, 1.885), .076, .092, "Head", face),
            ((0, .002, 1.95), .082, .098, "Head", face), ((0, .01, 2.01), .08, .096, "Head", HAIR), ((0, .012, 2.05), .05, .062, "Head", HAIR)], n=8)
    m.box((0, -.106, 1.9), (.022, .036, .06), "Head", PALE, taper=(.6, .3))
    m.box((0, -.092, 1.785), (.045, .035, .06), "Head", BEARD)
    m.spike((0, -.092, 1.76), (0, -.1, 1.705), .026, "Head", BEARD, n=4)
    m.box((0, .07, 1.87), (.13, .07, .13), "Head", HAIR)
    for s in (1, -1):
        m.spike((s * .008, -.104, 1.862), (s * .078, -.1, 1.878), .014, "Head", BEARD, n=4)
        m.box((s * .035, -.094, 1.925), (.032, .016, .015), "Head", EYE)
        m.box((s * .036, -.097, 1.95), (.05, .018, .012), "Head", HAIR, rot=(0, s * -22, 0))
        m.box((s * .084, .005, 1.9), (.016, .035, .06), "Head", PALE)
    # coroa com chifres e rubi
    m.tube([((0, 0, 1.985), .096, .112, "Head", BLACK), ((0, 0, 2.03), .1, .116, "Head", COAT_L), ((0, 0, 2.035), .085, .1, "Head", BLACK)], n=8)
    m.spike((0, -.112, 2.0), (0, -.13, 2.14), .035, "Head", COAT_L, n=4, flat=.6)
    m.box((0, -.126, 2.015), (.03, .025, .036), "Head", RED_L, rot=(0, 45, 0))
    for a, h in ((48, .1), (90, .15), (135, .09), (180, .12)):
        for s in ((1, -1) if a < 180 else (1,)):
            x, y = s * math.sin(math.radians(a)), -math.cos(math.radians(a))
            m.spike((x * .094, y * .11, 2.015), (x * .125, y * .135, 2.03 + h), .026, "Head", COAT_L, n=4)
    # casaca até a coxa, com lapela vermelha
    def skirt(z):
        return lambda t: skirt_weight("Coat", t, z, top, mid, low, "Hips")

    def const(w):
        return lambda t: w
    cols = 12
    rows = [(1.71, .11, .1, .02, 40, const("Chest")), (1.66, .2, .145, .018, 34, const("Chest")), (1.54, .225, .17, .01, 38, const("Chest")),
            (1.38, .205, .16, .005, 32, const(mix("Chest", "Spine", .5))), (1.24, .18, .142, 0, 24, const("Hips")),
            (1.1, .215, .17, 0, 22, skirt(1.1)), (.95, .25, .2, .005, 22, skirt(.95)), (.84, .275, .22, .01, 22, skirt(.84))]
    coat(m, rows, None, cols, lambda r, c: RED if c in (0, cols - 1) else COAT, LINING)
    m.tube([((0, 0, 1.215), .196, .158, "Hips", "5a3a33"), ((0, 0, 1.265), .194, .156, "Hips", "5a3a33")], n=8)
    m.box((0, -.155, 1.24), (.075, .03, .062), "Hips", SILVER)
    for s in (1, -1):
        L = side(s)
        m.box((s * .125, -.155, 1.545), (.075, .03, .27), "Chest", RED_L, rot=(0, s * 16, s * 26), taper=(1.6, 1))
        m.box((s * .135, -.172, 1.57), (.03, .02, .14), "Chest", BLACK, rot=(0, s * 24, s * 26))
        for z in (1.14, 1.04, .94):
            r = .185 + (1.24 - z) * .25
            m.box((s * r * .5, -r * .8 * .9, z), (.06, .02, .018), skirt_weight("Coat", 25 if s > 0 else 335, z, top, mid, low, "Hips"), BLACK, rot=(0, 0, s * 20))
        # broches, mangas, punhos e babados
        m.box((s * .165, -.135, 1.685), (.07, .03, .07), "Chest", SILVER, rot=(0, 45, s * 20))
        m.tube([((s * .12, .015, 1.645), .095, .08, L + "Shoulder", COAT), ((s * .21, .015, 1.672), .1, .09, mix(L + "Shoulder", L + "UpperArm", .6), COAT_L),
                ((s * .25, .016, 1.67), .078, .076, L + "UpperArm", COAT), ((s * .42, .023, 1.67), .064, .064, L + "UpperArm", COAT),
                ((s * .46, .025, 1.67), .064, .064, mix(L + "UpperArm", L + "LowerArm", .5), COAT), ((s * .5, .023, 1.67), .062, .062, L + "LowerArm", COAT),
                ((s * .6, .018, 1.67), .06, .06, L + "LowerArm", COAT)], axis="x", n=6)
        m.tube([((s * .535, .02, 1.67), .08, .08, L + "LowerArm", RED_L), ((s * .555, .019, 1.67), .082, .082, L + "LowerArm", COAT_L),
                ((s * .635, .016, 1.67), .092, .092, L + "LowerArm", RED_L), ((s * .66, .016, 1.67), .094, .094, L + "LowerArm", RED_L)], axis="x", n=6)
        m.tube([((s * .65, .016, 1.67), .05, .05, L + "LowerArm", WHITE), ((s * .71, .015, 1.67), .072, .07, L + "LowerArm", WHITE)], axis="x", n=6)
        hand(m, s, (.7, .015, 1.67), 1.1, PALE, claw=PALE_D, claw_len=.035, spread=.008)
        # calça e botas altas com dobra vermelha
        m.tube([((s * .085, 0, 1.08), .088, .1, "Hips", BOOT), ((s * .1, 0, .96), .088, .1, L + "UpperLeg", BOOT), ((s * .117, -.01, .68), .068, .076, L + "UpperLeg", BOOT),
                ((s * .12, -.012, .6), .064, .072, mix(L + "UpperLeg", L + "LowerLeg", .5), COAT_L), ((s * .123, -.004, .52), .066, .074, L + "LowerLeg", COAT_L),
                ((s * .13, .01, .25), .052, .06, L + "LowerLeg", COAT_L), ((s * .135, .015, .09), .056, .074, L + "Foot", COAT_L)], n=6)
        m.tube([((s * .122, -.006, .55), .076, .084, L + "LowerLeg", RED), ((s * .121, -.01, .61), .086, .096, mix(L + "LowerLeg", L + "UpperLeg", .25), RED)], n=6)
        boot(m, s, (.135, .02, 0), .31, .11, COAT_L, BLACK)
    # gola alta aberta: fora preta, dentro vermelha
    g = []
    for z, a, b in ((1.67, .13, .115), (1.77, .165, .145), (1.89, .225, .19)):
        g.append([((a * math.sin(math.radians(t)), .03 - b * math.cos(math.radians(t)), z + (.05 if t in (62, 298) and z > 1.8 else 0)), "Chest") for t in (62, 95, 130, 165, 195, 230, 265, 298)])
    m.sheet(g, COAT, RED_L, .018)
    # capa: preta por fora, forro vermelho
    g = []
    for z, a, b, cy, o in ((1.68, .16, .13, .03, 92), (1.6, .25, .165, .025, 88), (1.3, .31, .22, .03, 84), (1.0, .38, .28, .05, 82), (.68, .45, .34, .07, 80), (.44, .5, .38, .08, 79), (.38, .505, .385, .08, 79)):
        row = []
        for c in range(13):
            t = o + (360 - 2 * o) * c / 12
            r = math.radians(t)
            fold = 1 + (.05 if c % 2 else -.03) * (1.68 - z)
            x = math.sin(r)
            h = min(1, max(0, (1.62 - z) / .45))
            k2 = min(1, max(0, (1.1 - z) / .25))
            k3 = min(1, max(0, (.72 - z) / .2))
            seg = {1: (1 - k2), 2: k2 * (1 - k3), 3: k2 * k3}
            w = {"Chest": 1 - h}
            f = max(-1, min(1, x * 1.15))
            for d, q in (("L", max(0, f)), ("C", 1 - abs(f)), ("R", max(0, -f))):
                for i, sw in seg.items():
                    w[f"Cape{d}{i}"] = h * q * sw
            row.append(((a * fold * x, cy - b * fold * math.cos(r), z + (.035 if c % 2 and z < .5 else 0)), w))
        g.append(row)
    m.sheet(g, lambda r, c: RED if r == 5 or c in (0, 11) else COAT, RED, .02)
    arm = make_armature("Vampiro", bones)
    m.scale_head(j["head"], 1.16)
    ob = m.build("VampiroMalha", arm)
    stance = {"Chest": (-3, 0, 0), "Head": (4, 0, 0), "LeftUpperArm": (-4, 62, 0), "LeftLowerArm": (0, 0, -34), "LeftUpperLeg": (-3, -4, 0), "LeftLowerLeg": (5, 0, 0),
              "LeftFoot": (-2, 4, 0), "LeftMiddleProximal": (0, 14, 0), "RightMiddleProximal": (0, -40, 0)}

    def flow(amount, wave):
        sk = spring_skirt("Coat", amount)

        def extra(t):
            out = sk(t) if amount else {}
            for i, d in enumerate("LCR"):
                for n in (1, 2, 3):
                    out[f"Cape{d}{n}"] = (wave[0] * (1, .5, .4)[n - 1] + wave[1] * n * math.sin(math.tau * (t * wave[2] - n * .17 + i * .12)), 0, 0)
            return out
        return extra
    base, drift = idle(stance, 1.2), flow(0, (1, 1.2, 1))
    animate(arm, ob, "idle-loop", 90, lambda t: {**base(t), **drift(t)})
    animate(arm, ob, "walk-loop", 34, gait(stance, 22, 40, 12, 3, 0, 4, extra=flow(16, (10, 1.5, 2))), 2)
    animate(arm, ob, "run-loop", 20, gait(stance, 42, 82, 24, 20, .035, 6, extra=flow(28, (34, 3, 2))), 2)
    return arm, ob


def main():
    reset()
    made = {"matteo": matteo(), "ghoul": ghoul(), "ghoul_domestico": ghoul_domestico(), "lobisomem": lobisomem(), "vampiro": vampiro(),
            "sabre": (sabre(),), "castical": (castical(),)}
    save_atlas(os.path.join(OUT, "cores.png"))
    for name, obs in made.items():
        export(obs, os.path.join(OUT, name + ".glb"))
        total = 0
        for ob in obs:
            if ob.type == "MESH":
                ob.data.calc_loop_triangles()
                total += len(ob.data.loop_triangles)
        print(f"{name:16} {total} triângulos")
    bpy.data.images["cores"].pack()
    for i, obs in enumerate(made.values()):
        obs[0].location.x = (i - 2) * 2.4
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "personagens.blend"), compress=True)


if __name__ == "__main__":
    main()
