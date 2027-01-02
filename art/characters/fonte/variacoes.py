"""Gera as variações dos ghouls: um .glb de cada, com paleta própria (cores_variacoes.png).
Uso: pip install bpy && python variacoes.py
Reaproveita a cabeça, os membros e os ciclos de personagens.py e muda proporções, roupa e pele."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import personagens as base  # noqa: E402
from lowpoly import Mesh, export, humanoid, make_armature, mix, reset, save_atlas, side  # noqa: E402

OUT = os.path.dirname(HERE)
SKINS = dict(SKIN=base.SKIN, SKIN_D=base.SKIN_D, SKIN_L=base.SKIN_L, BLOOD=base.BLOOD, BLOOD_L=base.BLOOD_L, DARK=base.DARK, TOOTH=base.TOOTH)


def skin(**colors):
    """Cores de pele usadas pelas peças de personagens.py até a próxima chamada."""
    for name, color in {**SKINS, **colors}.items():
        setattr(base, name, color)


def reshape(m, joints, warp):
    """Muda as proporções da malha e das articulações juntas."""
    for i, v in enumerate(m.verts):
        m.verts[i] = type(v)(warp(*v))
    return {name: warp(*at) for name, at in joints.items()}


def finish(name, m, joints, stance, extra=(), head=1.16, speed=1.0, sway=1.0):
    arm = make_armature(name, humanoid(joints, extra))
    m.scale_head(joints["head"], head)
    ob = m.build(name + "Malha", arm)
    base.ghoul_anims(arm, ob, stance, sway, speed)
    return arm, ob


def jaw_of(joints):
    x, y, z = joints["head"]
    return [("Jaw", "Head", (x, y - .01, z + .02), (x, y - .11, z - .02))]


def cacador():
    """De quatro: pernas curtas, braços compridos, carne viva e espinhas altas nas costas."""
    skin(SKIN="7c2a2c", SKIN_D="4a1822", SKIN_L="a03c36", BLOOD="3a1420", BLOOD_L="d6cdb4")
    j = base.ghoul_joints()
    m = Mesh()
    S, D, L_ = base.SKIN, base.SKIN_D, base.SKIN_L
    ribs = lambda a: D if 50 < min(a, 360 - a) < 120 else S
    m.tube([((0, .01, .98), .1, .085, "Hips", S), ((0, .01, 1.08), .125, .095, "Hips", S), ((0, .012, 1.19), .1, .08, "Spine", D),
            ((0, .02, 1.3), .12, .095, mix("Spine", "Chest", .5), ribs), ((0, .028, 1.42), .16, .125, "Chest", ribs),
            ((0, .035, 1.53), .18, .12, "Chest", S), ((0, .035, 1.6), .085, .07, "Chest", S)], n=8)
    for s in (1, -1):
        for z in (1.24, 1.31, 1.38, 1.45):
            m.box((s * .1, .09 + (z - 1.24) * .16, z), (.13, .03, .024), "Chest" if z > 1.3 else "Spine", L_, rot=(0, s * 14, s * -24))
    # espinhas: o que a câmera mais vê
    for i in range(7):
        z = 1.1 + i * .075
        y = .1 + .04 * min(1, i / 3)
        m.spike((0, y - .01, z), (0, y + .15 - .012 * abs(i - 3), z - .02), .038, "Hips" if i < 1 else "Spine" if i < 3 else "Chest", "d6cdb4", n=4)
    base.ghoul_head(m)
    base.ghoul_limbs(m)

    def warp(x, y, z):
        side_ = math.copysign(1, x)
        if abs(x) > .2 and z > 1.3:  # braços
            return (side_ * (.2 + (abs(x) - .2) * 1.2), y, z - .36)
        if z > 1.06:
            return (x, y, z - .36)
        # pernas abertas e curtas; os pés mantêm a altura
        return (x * 1.5 if z < .95 else x * 1.15, y, z if z < .12 else .12 + (z - .12) * (.58 / .94))
    j = reshape(m, j, warp)
    stance = {"Spine": (42, 0, 0), "Chest": (40, 0, 0), "Neck": (-16, 0, 0), "Head": (-54, 0, 0), "LeftShoulder": (0, 4, -6),
              "LeftUpperArm": (-88, 52, 0), "LeftLowerArm": (0, 0, -26), "LeftHand": (0, -30, 0), "LeftMiddleProximal": (0, 0, 0),
              "LeftUpperLeg": (-30, -12, 0), "LeftLowerLeg": (50, 0, 0), "LeftFoot": (-20, 10, 0)}
    return finish("GhoulCacador", m, j, stance, jaw_of(j), head=1.25, speed=1.5)


def mega():
    """Gigante: tronco em V, braços enormes, ossos furando a pele e correntes partidas nos pulsos."""
    skin(SKIN="8d869f", SKIN_D="5a4a66", SKIN_L="b3adc0")
    IRON, IRON_L, RAG = "36425c", "788a9c", "50382a"
    j = base.ghoul_joints()
    m = Mesh()
    S, D, L_ = base.SKIN, base.SKIN_D, base.SKIN_L

    def chest(a):
        a = min(a, 360 - a)
        return L_ if a < 45 else D if 80 < a < 120 else S
    m.tube([((0, .02, .92), .15, .13, "Hips", RAG), ((0, .02, 1.06), .2, .16, "Hips", RAG), ((0, .015, 1.2), .2, .16, "Spine", chest),
            ((0, .0, 1.34), .27, .21, mix("Spine", "Chest", .6), chest), ((0, .0, 1.49), .34, .26, "Chest", chest),
            ((0, .05, 1.6), .27, .22, "Chest", S), ((0, .05, 1.68), .13, .13, "Chest", S)], n=8)
    for s in (1, -1):
        m.box((s * .13, -.22, 1.52), (.2, .07, .15), "Chest", L_, rot=(-10, 0, s * 10))
        m.box((s * .2, .2, 1.56), (.2, .1, .2), "Chest", L_, rot=(10, s * 12, s * -14))
        for i in range(3):  # ossos nos ombros
            m.spike((s * (.22 + .07 * i), .1, 1.62 - .01 * i), (s * (.27 + .1 * i), .2, 1.76 - .04 * i), .045, mix("Chest", side(s) + "Shoulder", .5), "d6cdb4", n=4)
        for i in range(3):
            m.spike((s * (.07 + .05 * i), -.02 + .1 * i, 1.0), (s * (.1 + .05 * i), -.06 + .12 * i, .68), .1, mix("Hips", side(s) + "UpperLeg", .5), RAG, n=4, flat=.5)
    for i in range(6):
        z = 1.2 + i * .085
        y = .16 + .1 * min(1, i / 3)
        m.spike((0, y - .02, z), (0, y + .13, z + .03), .05, "Spine" if i < 2 else "Chest", "d6cdb4", n=4)
    m.box((.06, -.25, 1.42), (.05, .03, .3), "Chest", "64202a", rot=(6, 24, 0))
    base.ghoul_head(m)
    limbs = Mesh()
    base.ghoul_limbs(limbs)
    for i, v in enumerate(limbs.verts):
        x, y, z = v
        if z > 1.3:
            k = 2.3 if abs(x) < .5 else 2.0 if abs(x) < .66 else 1.6
            limbs.verts[i] = type(v)((x, .035 + (y - .035) * k, 1.58 + (z - 1.58) * k))
        else:
            c = math.copysign(.115, x)
            k = 1.75 if z > .15 else 1.35
            limbs.verts[i] = type(v)((c + (x - c) * k, y * k if z > .15 else y * 1.1, z))
    join(m, limbs)
    for s in (1, -1):
        w = side(s) + "LowerArm"
        m.tube([((s * .6, .035, 1.58), .1, .1, w, IRON), ((s * .66, .035, 1.58), .1, .1, w, IRON)], axis="x", n=8)
        for i in range(3):
            m.box((s * .63, .035 - .02 * (i % 2), 1.45 - i * .07), (.05 if i % 2 else .02, .02 if i % 2 else .05, .08), w, IRON_L)

    def warp(x, y, z):
        s = math.copysign(1, x)
        k = 1.3
        if abs(x) > .17 and z > 1.3:  # braços: mais longe do pescoço
            x += s * .14 * min(1, (abs(x) - .17) / .1)
        elif z < 1.0:
            x += s * .05 * min(1, abs(x) / .05)
        if z > 1.64 and abs(x) < .13:  # cabeça baixa, à frente
            y -= .15
            z += .09
        return (x * k, y * k, z * k)
    head = dict(j)
    j = reshape(m, head, warp)
    stance = {**base.HUNCH, "Spine": (14, 0, 0), "Chest": (16, 0, 0), "Head": (-22, 0, 0), "LeftUpperArm": (-24, 58, 0), "LeftLowerArm": (0, 0, -34),
              "LeftUpperLeg": (-18, -7, 0), "LeftLowerLeg": (28, 0, 0), "LeftFoot": (-10, 7, 0)}
    return finish("GhoulMega", m, j, stance, jaw_of(j), head=1.22, speed=.6, sway=1.3)


def join(m, other):
    """Acrescenta as peças de outra malha."""
    first = len(m.verts)
    m.verts += other.verts
    m.weights += other.weights
    m.faces += [tuple(k + first for k in f) for f in other.faces]
    m.colors += other.colors


def sombrio():
    """Sem olhos, quase preto, com boca enorme, garras pálidas e farrapos de fumaça."""
    skin(SKIN="2e2338", SKIN_D="191524", SKIN_L="4d3a55", BLOOD="191524", BLOOD_L="c0bbc9", DARK="64202a", TOOTH="e6dfd0")
    j = base.ghoul_joints()
    m = Mesh()
    S, D, L_ = base.SKIN, base.SKIN_D, base.SKIN_L
    m.tube([((0, .01, .98), .09, .08, "Hips", S), ((0, .01, 1.08), .12, .09, "Hips", D), ((0, .012, 1.19), .085, .07, "Spine", D),
            ((0, .02, 1.3), .1, .08, mix("Spine", "Chest", .5), S), ((0, .028, 1.42), .145, .11, "Chest", S),
            ((0, .035, 1.53), .17, .11, "Chest", S), ((0, .035, 1.6), .08, .07, "Chest", S)], n=8)
    for s in (1, -1):
        for z in (1.28, 1.35, 1.42):
            m.box((s * .08, -.08 - (z - 1.28) * .2, z), (.1, .03, .02), "Chest", "75597a", rot=(0, s * -18, s * 30))
    head = Mesh()
    base.ghoul_head(head)
    for i, f in enumerate(head.faces):
        z = sum(head.verts[k].z for k in f) / len(f)
        y = sum(head.verts[k].y for k in f) / len(f)
        if head.colors[i] == "e0463c" or (head.colors[i] == "64202a" and z > 1.79) or (z > 1.76 and y < -.05):
            head.colors[i] = "98a4ac"  # rosto pálido e liso onde haveria olhos
    join(m, head)
    # boca rasgada de orelha a orelha
    for i in range(7):
        x = (i - 3) * .021
        m.spike((x, -.112 + abs(x) * .5, 1.79), (x, -.118 + abs(x) * .5, 1.735), .012, "Head", "e6dfd0", n=4)
    base.ghoul_limbs(m)
    # farrapos: ombros, costas e cintura
    import random
    rnd = random.Random(3)
    for i in range(16):
        a = math.tau * i / 16
        x, y = math.sin(a), -math.cos(a)
        if y > -.6:
            m.spike((x * .15, .03 + y * .1, 1.6), (x * (.24 + rnd.uniform(0, .08)), .05 + y * .26, 1.22 - rnd.uniform(0, .25)), .07, "Chest", (D, S, L_)[i % 3], n=4, flat=.4)
        m.spike((x * .1, .01 + y * .09, 1.1), (x * (.2 + rnd.uniform(0, .08)), .01 + y * .22, .62 - rnd.uniform(0, .25)), .07, "Hips", (D, S)[i % 2], n=4, flat=.4)

    def warp(x, y, z):
        s = math.copysign(1, x)
        return (s * (.2 + (abs(x) - .2) * 1.22) if abs(x) > .2 and z > 1.3 else x, y, z)
    j = reshape(m, j, warp)
    stance = {**base.HUNCH, "LeftUpperArm": (-20, 58, 0), "LeftLowerArm": (0, 0, -30)}
    return finish("GhoulSombrio", m, j, stance, jaw_of(j), head=1.2, speed=.8, sway=.4)


def gargula():
    """Sem braços: asas de couro nos ossos dos braços, chifres, pele de pedra e pés de ave."""
    skin(SKIN="707c86", SKIN_D="4a5664", SKIN_L="98a4ac", BLOOD="64202a", BLOOD_L="963a30")
    WING, WING_D, BONE = "64202a", "3a1420", "98a4ac"
    j = base.ghoul_joints()
    m = Mesh()
    S, D, L_ = base.SKIN, base.SKIN_D, base.SKIN_L
    m.tube([((0, .01, .98), .09, .08, "Hips", S), ((0, .01, 1.08), .12, .09, "Hips", S), ((0, .012, 1.19), .1, .08, "Spine", D),
            ((0, .02, 1.3), .125, .11, mix("Spine", "Chest", .5), S), ((0, .01, 1.42), .165, .14, "Chest", lambda a: L_ if min(a, 360 - a) < 50 else S),
            ((0, .03, 1.53), .17, .12, "Chest", S), ((0, .035, 1.6), .085, .07, "Chest", S)], n=8)
    for i in range(5):
        z = 1.14 + i * .09
        m.spike((0, .1 + .01 * i, z), (0, .19 + .015 * i, z - .02), .035, "Spine" if i < 2 else "Chest", D, n=4)
    base.ghoul_head(m)
    limbs = Mesh()
    base.ghoul_limbs(limbs, arms=False)
    keep = [i for i, f in enumerate(limbs.faces) if all(limbs.verts[k].z < 1.3 for k in f)]  # só as pernas
    limbs.faces, limbs.colors = [limbs.faces[i] for i in keep], [limbs.colors[i] for i in keep]
    join(m, limbs)
    prune(m)
    for s in (1, -1):
        L = side(s)
        U, F, H, T = L + "UpperArm", L + "LowerArm", L + "Hand", L + "MiddleProximal"
        # chifres para trás
        m.spike((s * .06, .0, 1.93), (s * .12, .1, 2.08), .035, "Head", "d6cdb4", n=4)
        # dedo principal da asa: ombro, cotovelo, punho, ponta
        y = .1
        m.tube([((s * .12, .06, 1.55), .06, .06, L + "Shoulder", S), ((s * .2, y, 1.58), .05, .05, U, BONE), ((s * .43, y, 1.62), .032, .032, mix(U, F, .5), BONE),
                ((s * .7, y, 1.66), .026, .026, mix(F, H, .5), BONE), ((s * 1.15, y, 1.56), .01, .01, T, BONE)], axis="x", n=5)
        m.spike((s * .68, y, 1.67), (s * .7, y - .03, 1.8), .026, H, "d6cdb4", n=4)
        cols = ((.1, 1.5, .92, L + "Shoulder"), (.28, 1.58, .86, U), (.43, 1.61, .98, mix(U, F, .5)), (.58, 1.63, .84, F),
                (.72, 1.65, 1.0, mix(F, H, .5)), (.93, 1.6, .98, mix(H, T, .5)), (1.14, 1.56, 1.3, T))
        grid = []
        for k in range(4):
            h = k / 3
            row = []
            for x, top, bottom, w in cols:
                body = {"Chest": .8 * h} if x < .2 else {}
                near = {b: v * (1 - sum(body.values())) for b, v in ({w: 1.0} if isinstance(w, str) else w).items()}
                row.append(((s * x, y + .03 * math.sin(h * math.pi), top + (bottom - top) * h), {**near, **body}))
            grid.append(row)
        m.sheet(grid, lambda r, c: WING_D if c % 2 else WING, WING_D, .014, center=(0, -3))
        for x, top, bottom, w in (cols[1], cols[3], cols[5]):  # varetas
            m.tube([((s * x, y + .01, top), .016, .016, w, BONE), ((s * x, y + .01, bottom), .008, .008, w, BONE)], n=4)
    stance = {**base.HUNCH, "Spine": (12, 0, 0), "Chest": (12, 0, 0), "Head": (-20, 0, 0), "LeftUpperArm": (30, 50, 0), "LeftLowerArm": (0, 0, 0)}
    return finish("GhoulGargula", m, j, stance, jaw_of(j), head=1.2, speed=1.1)


def prune(m):
    """Tira os vértices que nenhuma face usa."""
    used = sorted({k for f in m.faces for k in f})
    at = {k: i for i, k in enumerate(used)}
    m.verts, m.weights = [m.verts[k] for k in used], [m.weights[k] for k in used]
    m.faces = [tuple(at[k] for k in f) for f in m.faces]


def arm_sleeves(m, color, shade, cuff, glove=None, r=1.0):
    for s in (1, -1):
        L = side(s)
        m.tube([((s * .1, .03, 1.55), .078, .08, L + "Shoulder", color), ((s * .18, .035, 1.578), .082 * r, .08 * r, mix(L + "Shoulder", L + "UpperArm", .6), color),
                ((s * .28, .038, 1.58), .07 * r, .07 * r, L + "UpperArm", color), ((s * .39, .043, 1.58), .058 * r, .058 * r, L + "UpperArm", color),
                ((s * .43, .045, 1.58), .058 * r, .058 * r, mix(L + "UpperArm", L + "LowerArm", .5), shade), ((s * .5, .042, 1.58), .06 * r, .06 * r, L + "LowerArm", color),
                ((s * .6, .035, 1.58), .052 * r, .052 * r, L + "LowerArm", cuff), ((s * .67, .03, 1.58), .056 * r, .056 * r, L + "LowerArm", cuff)], axis="x", n=6)


def hair(m, color, bun=False):
    for s in (1, -1):
        m.box((s * .08, .03, 1.88), (.035, .13, .1), "Head", color, taper=(.6, .8))
    m.tube([((0, .03, 1.88), .09, .1, "Head", color), ((0, .03, 1.95), .083, .1, "Head", color), ((0, .03, 1.985), .05, .07, "Head", color)], n=8)
    if bun:
        m.tube([((0, .14, 1.86), .04, .04, "Head", color), ((0, .16, 1.91), .065, .06, "Head", color), ((0, .15, 1.96), .04, .04, "Head", color)], n=6)


def mordomo():
    """Casaca preta, peitilho branco, luvas brancas e a bandeja de prata no braço esquerdo."""
    skin(BLOOD="d8dcd2", BLOOD_L="a6b4bb")
    COAT, COAT_D, SHIRT, GOLD, SILVER, SILVER_D = "15182a", "0b0c14", "d8dcd2", "b9986f", "c8d2d6", "788a9c"
    j = base.ghoul_joints()
    top, mid, low = 1.12, .88, .62
    extra = jaw_of(j) + base.skirt_bones("Tail", "Hips", top, mid, low, (.16, .2, .23), ("BL", "BR"))
    m = Mesh()
    vest = lambda a: COAT if min(a, 360 - a) > 32 else SHIRT
    m.tube([((0, .01, .98), .105, .09, "Hips", "36425c"), ((0, .01, 1.08), .145, .108, "Hips", COAT), ((0, .012, 1.19), .135, .105, "Spine", vest),
            ((0, .02, 1.3), .15, .115, mix("Spine", "Chest", .5), vest), ((0, .028, 1.42), .18, .135, "Chest", vest),
            ((0, .035, 1.54), .185, .125, "Chest", vest), ((0, .035, 1.62), .085, .08, "Chest", SHIRT)], n=8)
    m.box((0, -.095, 1.58), (.12, .04, .045), "Chest", COAT_D)
    for s in (1, -1):
        m.box((s * .085, -.11, 1.44), (.05, .03, .24), "Chest", COAT_D, rot=(-4, s * 16, 0))
        m.box((s * .2, .035, 1.655), (.11, .1, .022), side(s) + "Shoulder", GOLD, rot=(0, s * 10, 0))
        g = []
        tag = "L" if s > 0 else "R"
        for z, r in ((1.14, .15), (.9, .2), (.62, .235)):
            h = min(1, (top + .02 - z) / .2)
            w = {"Hips": 1 - h, f"TailB{tag}1": h * (1 if z > .8 else .2), f"TailB{tag}2": h * (0 if z > .8 else .8)}
            g.append([((s * r * math.sin(math.radians(t)), .01 - r * .8 * math.cos(math.radians(t)), z + (.16 if t < 125 and z < .8 else 0)), w) for t in (100, 124, 150, 176)])
        m.sheet(g, COAT, "3a1420", .016)
    base.ghoul_head(m)
    hair(m, COAT_D)
    arm_sleeves(m, COAT, COAT_D, SHIRT)
    limbs_without_forearms(m, "36425c")
    # bandeja, do lado de fora do antebraço
    w = "LeftLowerArm"
    m.tube([((.62, .03, 1.655), .33, .33, w, SILVER_D), ((.62, .03, 1.675), .35, .35, w, SILVER), ((.62, .03, 1.695), .33, .33, w, SILVER_D),
            ((.62, .03, 1.688), .27, .27, w, SILVER), ((.62, .03, 1.692), .1, .1, w, SILVER_D), ((.62, .03, 1.70), .05, .05, w, "d8dcd2")], n=12)
    # faca de trinchar na mão direita
    blade(m, -1, .34, .045)
    stance = {**base.HUNCH, "Spine": (3, 0, 0), "Chest": (6, 0, 0), "Head": (-4, 0, 0), "LeftUpperLeg": (-12, -3, 0), "LeftLowerLeg": (18, 0, 0),
              "LeftFoot": (-6, 3, 0), "LeftUpperArm": (-12, 70, 0), "RightMiddleProximal": (0, -80, 0)}
    return finish("GhoulMordomo", m, j, stance, extra, speed=.75)


def limbs_without_forearms(m, trousers):
    """Pernas e mãos do ghoul, sem o antebraço nu que sairia da manga."""
    base.ghoul_limbs(m, arms=False, trousers=trousers)


def blade(m, s, length, width, color="c8d2d6", thick=.02):
    """Lâmina na mão, para a frente quando o braço cai."""
    w = side(s) + "Hand"
    x = s * .775
    m.box((x, -.01, 1.555), (.04, .16, .04), w, "35251f")
    m.box((x, -.1, 1.555), (.07, .025, .05), w, "b9986f")
    m.box((x + s * (width / 2 - .02), -.11 - length / 2, 1.555), (width, length, thick), w, color)
    m.spike((x + s * (width / 2 - .02), -.11 - length + .01, 1.555), (x, -.11 - length - .09, 1.555), width * .65, w, color, n=4, flat=.4)


def cozinheiro():
    """Largo, de branco, chapéu alto, avental ensanguentado e cutelo."""
    skin()
    WHITE, WHITE_D, TROUSER = "d8dcd2", "a6b4bb", "52627a"
    BLOOD, BLOOD_L = "64202a", "963a30"
    j = base.ghoul_joints()
    m = Mesh()
    m.tube([((0, .01, .96), .16, .15, "Hips", TROUSER), ((0, .0, 1.06), .24, .22, "Hips", WHITE), ((0, -.02, 1.2), .255, .24, "Spine", WHITE),
            ((0, .0, 1.34), .245, .21, mix("Spine", "Chest", .5), WHITE), ((0, .028, 1.48), .235, .175, "Chest", WHITE),
            ((0, .035, 1.57), .2, .14, "Chest", WHITE), ((0, .035, 1.64), .1, .095, "Chest", "963a30")], n=8)
    for s in (1, -1):
        for z in (1.3, 1.38, 1.46):
            m.box((s * .06, -.2 + (z - 1.3) * .22, z), (.03, .03, .03), "Chest", "35251f")
    # avental comprido
    g = []
    for z, y in ((1.24, -.265), (1.08, -.25), (.88, -.235), (.7, -.235), (.56, -.24)):
        h = min(1, max(0, 1.08 - z) / .35)
        g.append([((x, y + abs(x) * .32, z), {"Hips": 1 - .6 * h, "LeftUpperLeg": .6 * h * (.5 + x * 2.6), "RightUpperLeg": .6 * h * (.5 - x * 2.6)})
                  for x in (-.185, -.065, .065, .185)])
    m.sheet(g, lambda r, c: (BLOOD, BLOOD_L)[(r + c) % 2] if (r, c) in ((0, 1), (1, 1), (1, 0), (2, 1), (2, 2), (3, 0)) else "a6b4bb", WHITE_D, .016, center=(0, .2))
    m.tube([((0, -.01, 1.1), .255, .235, "Hips", "50382a"), ((0, -.01, 1.145), .255, .235, "Hips", "50382a")], n=8)
    # facas no cinto, atrás
    for x in (-.1, 0, .1):
        m.box((x, .235, 1.02), (.04, .02, .2), "Hips", "788a9c")
        m.box((x, .24, 1.16), (.04, .035, .1), "Hips", "35251f")
    base.ghoul_head(m)
    # chapéu alto, murcho para um lado
    m.tube([((0, .01, 1.89), .1, .115, "Head", WHITE_D), ((0, .01, 1.96), .1, .115, "Head", WHITE), ((0, .015, 2.02), .11, .125, "Head", WHITE),
            ((.02, .02, 2.12), .165, .17, "Head", WHITE), ((.035, .03, 2.2), .15, .155, "Head", WHITE), ((.05, .035, 2.24), .07, .08, "Head", WHITE_D)], n=8)
    m.box((.09, -.1, 2.1), (.07, .06, .07), "Head", BLOOD_L)
    for s in (1, -1):  # bigode
        m.spike((s * .01, -.125, 1.79), (s * .1, -.12, 1.765), .024, "Head", "35251f", n=4)
    arm_sleeves(m, WHITE, WHITE_D, WHITE_D, r=1.35)
    limbs_without_forearms(m, TROUSER)
    # cutelo
    w = "RightHand"
    m.box((-.775, .0, 1.555), (.045, .22, .045), w, "35251f")
    m.box((-.84, -.27, 1.555), (.21, .33, .026), w, "a6b4bb")
    m.box((-.945, -.27, 1.555), (.03, .33, .012), w, "d8dcd2")
    m.box((-.86, -.36, 1.57), (.11, .1, .012), w, BLOOD_L)

    def warp(x, y, z):
        s = math.copysign(1, x)
        if abs(x) > .15 and z > 1.4:
            return (x + s * .05, y, z + .02)
        if z < .9:
            return (x + s * .04, y, z)
        return (x, y, z)
    j = reshape(m, j, warp)
    stance = {**base.HUNCH, "Spine": (4, 0, 0), "Chest": (8, 0, 0), "Head": (-6, 0, 0), "LeftUpperLeg": (-12, -5, 0), "LeftLowerLeg": (18, 0, 0),
              "LeftFoot": (-6, 5, 0), "LeftUpperArm": (-14, 58, 0), "RightMiddleProximal": (0, -80, 0)}
    return finish("GhoulCozinheiro", m, j, stance, jaw_of(j), speed=.75, sway=1.3)


def criada():
    """Vestido preto, avental e touca brancos, uma faca em cada mão."""
    skin(BLOOD="963a30", BLOOD_L="64202a")
    DRESS, DRESS_D, WHITE, WHITE_D = "2e2338", "15182a", "d8dcd2", "a6b4bb"
    j = base.ghoul_joints()
    top, mid, low = 1.1, .78, .42
    extra = jaw_of(j) + base.skirt_bones("Skirt", "Hips", top, mid, low, (.2, .28, .34))
    m = Mesh()
    bib = lambda a: WHITE if min(a, 360 - a) < 40 else DRESS
    m.tube([((0, .01, .98), .12, .1, "Hips", DRESS), ((0, .01, 1.1), .125, .1, "Hips", WHITE_D), ((0, .012, 1.16), .105, .085, "Spine", DRESS),
            ((0, .02, 1.3), .125, .1, mix("Spine", "Chest", .5), bib), ((0, .028, 1.42), .155, .125, "Chest", bib),
            ((0, .035, 1.54), .165, .115, "Chest", DRESS), ((0, .035, 1.62), .08, .075, "Chest", WHITE)], n=8)
    # saia rodada com o avental na frente
    rows = ((1.1, .13, .11), (1.0, .2, .175), (.84, .26, .24), (.64, .315, .3), (.46, .345, .33))
    grid = [[((a * math.sin(math.radians(t)), .01 - b * math.cos(math.radians(t)), z - (.05 if z < .5 and (t // 24) % 2 else 0)),
              base.skirt_weight("Skirt", t % 360, z, top, mid, low, "Hips")) for t in range(0, 361, 24)] for z, a, b in rows]

    def cloth(r, c):
        front = c in (0, 1, 13, 14)
        if front and r < 3:
            return "963a30" if (r, c) in ((1, 1), (2, 1), (2, 0)) else WHITE
        return DRESS_D if r == 3 else DRESS
    m.sheet(grid, cloth, DRESS_D, .016)
    # laço grande nas costas: lê de cima
    for s in (1, -1):
        m.box((s * .085, .15, 1.13), (.15, .05, .1), "Hips", WHITE, rot=(0, s * -18, s * -14), taper=(1, 1))
        m.box((s * .04, .19, .95), (.05, .02, .26), mix("Hips", "SkirtB" + side(s)[0] + "1", .6), WHITE, rot=(14, s * -8, 0))
        m.box((s * .1, -.045, 1.6), (.07, .18, .03), side(s) + "Shoulder", WHITE, rot=(0, s * 14, 0))
    base.ghoul_head(m)
    hair(m, "35251f", bun=True)
    # touca de babado
    m.tube([((0, .02, 1.925), .125, .135, "Head", WHITE_D), ((0, .025, 1.955), .13, .14, "Head", WHITE), ((0, .03, 2.01), .1, .11, "Head", WHITE),
            ((0, .035, 2.05), .045, .05, "Head", WHITE_D)], n=10)
    arm_sleeves(m, DRESS, DRESS_D, WHITE, r=.85)
    limbs_without_forearms(m, DRESS_D)
    for s in (1, -1):
        blade(m, s, .28, .05)
    stance = {**base.HUNCH, "Spine": (10, 0, 0), "Chest": (10, 0, 0), "Head": (-14, 8, 0), "LeftUpperArm": (-16, 60, 0), "LeftLowerArm": (0, 0, -58),
              "LeftUpperLeg": (-16, -2, 0), "LeftLowerLeg": (24, 0, 0), "LeftFoot": (-8, 2, 0),
              "LeftMiddleProximal": (0, 80, 0), "RightMiddleProximal": (0, -80, 0)}
    return finish("GhoulCriada", m, j, stance, extra, speed=1.2, sway=1.4)


def besteiro():
    """Couteiro da mansão: gibão de couro sobre a libré verde, capuz, aljava nas costas. A besta vai à parte."""
    skin()
    GREEN, GREEN_D, LEATHER, LEATHER_L = "27402f", "1a2a22", "50382a", "70503a"
    j = base.ghoul_joints()
    m = Mesh()
    vest = lambda a: LEATHER if min(a, 360 - a) > 20 else LEATHER_L
    m.tube([((0, .01, .96), .13, .11, "Hips", GREEN_D), ((0, .01, 1.08), .155, .118, "Hips", LEATHER), ((0, .012, 1.19), .135, .105, "Spine", vest),
            ((0, .02, 1.3), .15, .115, mix("Spine", "Chest", .5), vest), ((0, .028, 1.42), .18, .135, "Chest", vest),
            ((0, .035, 1.54), .185, .125, "Chest", GREEN), ((0, .035, 1.62), .1, .09, "Chest", GREEN)], n=8)
    m.tube([((0, .01, 1.1), .162, .125, "Hips", "1f1716"), ((0, .01, 1.145), .158, .12, "Hips", "1f1716")], n=8)
    m.box((0, -.125, 1.12), (.06, .02, .05), "Hips", "b9986f")
    m.box((.02, -.135, 1.36), (.045, .03, .42), "Chest", "b9986f", rot=(-4, 30, 0))
    for i in range(9):  # barra rasgada do gibão
        a = math.tau * i / 9
        m.spike((.13 * math.sin(a), .01 - .11 * math.cos(a), 1.08), (.19 * math.sin(a), .01 - .16 * math.cos(a), .8), .08, "Hips", LEATHER, n=4, flat=.4)
    # aljava com virotes de pena clara
    m.tube([((-.12, .2, 1.18), .05, .05, "Chest", LEATHER_L), ((.1, .2, 1.62), .065, .065, "Chest", LEATHER_L)], n=6)
    for dx, dz in ((-.03, .0), (.02, .03), (.05, -.02)):
        m.box((.13 + dx, .2 + dz, 1.72), (.02, .02, .18), "Chest", "94704f", rot=(0, 26, 0))
        m.box((.165 + dx, .2 + dz, 1.79), (.05, .05, .07), "Chest", "d8dcd2", rot=(0, 26, 0))
    base.ghoul_head(m)
    # capuz pontudo, aberto no rosto
    grid = []
    for z, a, b, cy in ((1.66, .15, .14, .03), (1.78, .125, .135, .02), (1.9, .115, .135, .015), (1.985, .06, .09, .03)):
        grid.append([((a * math.sin(math.radians(t)), cy - b * math.cos(math.radians(t)), z), "Head" if z > 1.7 else mix("Neck", "Head", .5)) for t in range(40, 321, 28)])
    m.sheet(grid, GREEN, GREEN_D, .016)
    m.spike((0, .06, 1.95), (0, .24, 1.9), .07, "Head", GREEN, n=4)
    m.tube([((0, .035, 1.56), .2, .15, "Chest", GREEN_D), ((0, .035, 1.64), .14, .12, "Chest", GREEN)], n=8)
    arm_sleeves(m, GREEN, GREEN_D, LEATHER)
    limbs_without_forearms(m, "3f3531")
    stance = {**base.HUNCH, "Spine": (6, 0, 0), "Chest": (10, 0, 0), "Head": (-10, 0, 0), "LeftUpperLeg": (-14, -3, 0), "LeftLowerLeg": (20, 0, 0),
              "LeftFoot": (-6, 3, 0), "LeftUpperArm": (-14, 68, 0), "RightMiddleProximal": (0, -80, 0)}
    return finish("GhoulBesteiro", m, j, stance, jaw_of(j), speed=.85)


def besta():
    """Besta com a empunhadura na origem; atira para Z+ e a corda fica em cima, em Y+."""
    m = Mesh()
    WOOD, WOOD_D, IRON, CORD = "70503a", "50382a", "a6b4bb", "d8dcd2"
    m.box((0, .03, .12), (.05, .06, .62), "x", WOOD)
    m.box((0, .0, -.2), (.06, .11, .2), "x", WOOD_D)
    m.box((0, -.04, .0), (.03, .1, .03), "x", IRON)
    m.box((0, .04, .42), (.07, .07, .05), "x", IRON)
    for s in (1, -1):
        pts = ((0, .42), (.17, .4), (.31, .3))
        for (x0, z0), (x1, z1) in zip(pts, pts[1:]):
            a = math.degrees(math.atan2(z1 - z0, x1 - x0))
            m.box((s * (x0 + x1) / 2, .05, (z0 + z1) / 2), (math.hypot(x1 - x0, z1 - z0) + .02, .035, .045), "x", IRON, rot=(0, -s * a, 0))
        m.box((s * .155, .065, .22), (.34, .014, .014), "x", CORD, rot=(0, -s * 27, 0))
    return m.build("Besta")


def main():
    reset()
    import bpy
    made = {"ghoul_" + f.__name__: f() for f in (cacador, mega, sombrio, gargula, mordomo, cozinheiro, criada, besteiro)}
    made["besta"] = (besta(),)
    save_atlas(os.path.join(OUT, "cores_variacoes.png"))
    for name, obs in made.items():
        export(obs, os.path.join(OUT, name + ".glb"))
        mesh = obs[-1].data
        mesh.calc_loop_triangles()
        print(f"{name:18} {len(mesh.loop_triangles)} triângulos")
    bpy.data.images["cores"].pack()
    for i, obs in enumerate(made.values()):
        obs[0].location.x = (i - 4) * 2.2
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "variacoes.blend"), compress=True)


if __name__ == "__main__":
    main()
