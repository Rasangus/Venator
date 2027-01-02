"""Gera os personagens dos chefes novos, com paleta própria (cores_chefes.png):
o ghoul doméstico de armadura que Dietrich invoca, a Matriarca e Jonathan.
Uso: pip install bpy && python chefes.py"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import personagens as base  # noqa: E402
from anims import gait, idle  # noqa: E402
from lowpoly import (Mesh, animate, export, humanoid, make_armature, mix, reset,  # noqa: E402
                     save_atlas, side)

OUT = os.path.dirname(HERE)


def enlarge(m, joints, k):
    """Aumenta a malha e as articulações juntas, a partir dos pés."""
    m.verts = [v * k for v in m.verts]
    return {name: tuple(c * k for c in at) for name, at in joints.items()}


# ---------- ghoul doméstico de armadura ----------

def cavaleiro():
    """Armadura de placas velha, elmo fechado e a libré verde da casa num tabardo rasgado."""
    STEEL, STEEL_L, STEEL_D, MAIL = "586270", "8592a0", "333a46", "23272f"
    GREEN, GREEN_D, GOLD, RUST, LEATHER = "2f5040", "213a30", "b48a45", "5f3a2c", "3a2b26"
    j = base.ghoul_joints()
    m = Mesh()
    plate = lambda a: STEEL_L if min(a, 360 - a) < 50 else STEEL
    # malha de ferro por baixo, couraça em dois volumes e gorjal
    m.tube([((0, .01, .97), .125, .11, "Hips", MAIL), ((0, .01, 1.09), .16, .125, "Hips", MAIL), ((0, .012, 1.19), .15, .12, "Spine", MAIL),
            ((0, .016, 1.25), .165, .135, mix("Spine", "Chest", .5), plate), ((0, .016, 1.36), .215, .175, "Chest", plate),
            ((0, .02, 1.5), .225, .17, "Chest", STEEL), ((0, .03, 1.585), .15, .13, "Chest", STEEL_D), ((0, .03, 1.625), .12, .11, "Chest", STEEL_D)], n=8)
    m.tube([((0, .025, 1.6), .125, .115, "Chest", STEEL_L), ((0, .02, 1.665), .1, .1, mix("Chest", "Neck", .5), STEEL)], n=8)
    # elmo fechado: fenda escura, respiros e cruz de latão
    m.tube([((0, .005, 1.68), .098, .112, "Head", STEEL), ((0, 0, 1.76), .104, .122, "Head", STEEL), ((0, .004, 1.855), .106, .124, "Head", STEEL_L),
            ((0, .01, 1.935), .092, .108, "Head", STEEL), ((0, .014, 1.97), .05, .06, "Head", STEEL_L)], n=8)
    m.box((0, -.115, 1.835), (.15, .03, .024), "Head", "0b0c12")
    for s in (1, -1):
        m.box((s * .035, -.126, 1.835), (.024, .012, .014), "Head", "e0463c")
        for z in (1.72, 1.75, 1.78):
            m.box((s * .045, -.112, z), (.03, .02, .009), "Head", "0b0c12")
    m.box((0, -.122, 1.79), (.02, .022, .2), "Head", GOLD)
    m.box((0, -.118, 1.862), (.16, .02, .018), "Head", GOLD)
    # penacho curto, já ralo
    for i in range(4):
        m.spike((0, -.03 + i * .05, 1.95), (0, .03 + i * .075, 2.06 - i * .035), .03, "Head", GREEN if i % 2 else GREEN_D, n=4, flat=.5)
    # tabardo verde rasgado, na frente e atrás
    for front in (1, -1):
        g = []
        for r, (z, y, w) in enumerate(((1.5, .178, .11), (1.3, .19, .12), (1.1, .165, .13), (.9, .17, .15), (.72, .18, .15))):
            h = max(0.0, min(1.0, (1.1 - z) / .3))
            line = []
            for c in range(5):
                x = (c / 2 - 1) * w
                torn = (0, .07, -.03, .05, -.02)[c] if r == 4 else 0
                bones = {"Chest": 1.0} if z > 1.2 else {"Hips": 1 - .55 * h, "LeftUpperLeg": .55 * h * (.5 + x * 3), "RightUpperLeg": .55 * h * (.5 - x * 3)}
                line.append(((x, .016 - front * (y - abs(x) * .22), z + torn), bones))
            g.append(line)
        m.sheet(g, lambda r, c: GREEN_D if r == 3 or c in (0, 3) else GREEN, GREEN_D, .014, center=(0, .016))
    m.box((0, -.185, 1.4), (.03, .014, .15), "Chest", GOLD)
    m.box((0, -.185, 1.425), (.1, .014, .03), "Chest", GOLD)
    m.tube([((0, .012, 1.11), .178, .15, "Hips", LEATHER), ((0, .012, 1.16), .174, .146, "Hips", LEATHER)], n=8)
    m.box((0, -.14, 1.135), (.07, .025, .065), "Hips", GOLD)
    for s in (1, -1):
        L = side(s)
        UP, LO = L + "UpperArm", L + "LowerArm"
        # braços: malha, ombreira em três lâminas, cotoveleira e manopla
        m.tube([((s * .11, .03, 1.55), .08, .08, L + "Shoulder", MAIL), ((s * .2, .035, 1.58), .078, .076, mix(L + "Shoulder", UP, .6), MAIL),
                ((s * .3, .04, 1.58), .062, .062, UP, STEEL), ((s * .385, .043, 1.58), .058, .058, UP, MAIL),
                ((s * .43, .045, 1.58), .056, .056, mix(UP, LO, .5), MAIL), ((s * .47, .044, 1.58), .06, .06, LO, STEEL),
                ((s * .58, .037, 1.58), .07, .068, LO, STEEL_L), ((s * .665, .031, 1.58), .056, .054, LO, STEEL_L)], axis="x", n=6)
        for x, r, c, w in ((.15, .125, STEEL_L, mix(L + "Shoulder", UP, .45)), (.215, .118, STEEL, mix(L + "Shoulder", UP, .75)), (.275, .1, RUST if s > 0 else STEEL_D, UP)):
            m.tube([((s * x, .035, 1.585), r * .88, r * .8, w, c), ((s * (x + .075), .038, 1.583), r, r * .92, w, c)], axis="x", n=8)
        m.tube([((s * .4, .045, 1.58), .07, .07, UP, STEEL_L), ((s * .45, .046, 1.58), .076, .076, mix(UP, LO, .5), STEEL_L)], axis="x", n=6)
        m.spike((s * .43, .1, 1.58), (s * .42, .17, 1.585), .045, mix(UP, LO, .5), STEEL, n=4)
        base.hand(m, s, (.67, .03, 1.58), 1.35, STEEL_D)
        m.box((s * .745, .03, 1.612), (.1, .1, .02), L + "Hand", STEEL)
        # saias de placas e pernas
        m.box((s * .135, -.06, 1.0), (.13, .03, .2), mix("Hips", L + "UpperLeg", .6), STEEL, rot=(-6, 0, s * 38), taper=(.9, 1))
        m.box((s * .175, .05, 1.0), (.03, .15, .2), mix("Hips", L + "UpperLeg", .5), STEEL_D, rot=(0, s * -8, 0))
        m.tube([((s * .07, .01, 1.06), .08, .095, "Hips", MAIL), ((s * .09, .01, .94), .092, .105, L + "UpperLeg", STEEL),
                ((s * .108, 0, .7), .076, .084, L + "UpperLeg", MAIL), ((s * .115, -.01, .6), .066, .074, mix(L + "UpperLeg", L + "LowerLeg", .5), MAIL),
                ((s * .118, .005, .5), .072, .08, L + "LowerLeg", STEEL_L), ((s * .124, .02, .38), .074, .084, L + "LowerLeg", STEEL),
                ((s * .13, .04, .16), .054, .062, L + "LowerLeg", STEEL_D), ((s * .13, .045, .09), .06, .075, L + "Foot", STEEL_D)], n=6)
        m.tube([((s * .114, -.008, .56), .082, .092, mix(L + "UpperLeg", L + "LowerLeg", .5), STEEL_L), ((s * .113, -.01, .65), .084, .094, mix(L + "UpperLeg", L + "LowerLeg", .35), STEEL_L)], n=6)
        m.spike((s * .114, -.08, .61), (s * .114, -.145, .62), .045, mix(L + "UpperLeg", L + "LowerLeg", .45), STEEL, n=4)
        base.boot(m, s, (.13, .045, 0), .32, .115, STEEL, STEEL_D)
    j = enlarge(m, j, 1.07)
    arm = make_armature("GhoulCavaleiro", humanoid(j, [("Jaw", "Head", (0, 0, 1.87), (0, -.1, 1.83))]))
    m.scale_head(j["head"], 1.12)
    ob = m.build("GhoulCavaleiroMalha", arm)
    stance = {**base.HUNCH, "Spine": (5, 0, 0), "Chest": (7, 0, 0), "Head": (-8, 0, 0), "LeftUpperLeg": (-15, -6, 0), "LeftLowerLeg": (22, 0, 0),
              "LeftFoot": (-7, 6, 0), "LeftUpperArm": (-12, 60, 0), "LeftLowerArm": (0, 0, -30), "RightMiddleProximal": (0, -80, 0)}
    base.ghoul_anims(arm, ob, stance, sway=.6, speed=.8)
    return arm, ob


def espada():
    """Espada longa do cavaleiro. Origem na empunhadura, lâmina para Z+ e fio em Y."""
    m = Mesh()
    STEEL, EDGE, RUST, GOLD, GRIP = "8592a0", "c3ccd2", "5f3a2c", "b48a45", "3a2b26"
    m.box((0, 0, 0), (.036, .042, .26), "x", GRIP)
    m.box((0, 0, -.155), (.055, .06, .06), "x", GOLD, taper=(.7, .7))
    m.box((0, 0, .145), (.05, .36, .04), "x", GOLD, taper=(.8, .92))
    pts = [(.16, .046), (.6, .042), (1.05, .036), (1.25, .003)]
    for (z0, w0), (z1, w1) in zip(pts, pts[1:]):
        for s in (1, -1):
            ids = [m.vert(p, "x") for p in ((0, s * w0, z0), (.012, 0, z0), (-.012, 0, z0), (0, s * w1, z1), (.012, 0, z1), (-.012, 0, z1))]
            for f, c in (((0, 1, 4, 3), EDGE), ((0, 3, 5, 2), STEEL), ((1, 2, 5, 4), STEEL), ((0, 2, 1), STEEL), ((3, 4, 5), STEEL)):
                m.face([ids[i] for i in f], c)
    m.box((0, 0, .4), (.027, .014, .4), "x", RUST, taper=(1, .5))
    return m.build("Espada")


# ---------- Matriarca ----------

FLESH, FLESH_D, FLESH_L, PUS, PUS_D = "3a1420", "200d17", "551a26", "a8a04e", "6f6a3a"


def rod(m, points, w, color, n=5):
    """Tubo por pontos quaisquer: [(ponto, raio)]. w e color valem para todos ou um por ponto."""
    from mathutils import Vector
    pts = [Vector(p) for p, _ in points]
    d = (pts[-1] - pts[0]).normalized()
    u = d.cross(Vector((0, 0, 1)) if abs(d.z) < .9 else Vector((0, 1, 0))).normalized()
    v = d.cross(u)
    loops = []
    for i, (p, r) in enumerate(points):
        bone = w[i] if isinstance(w, list) else w
        loops.append([m.vert(pts[i] + (u * math.cos(math.tau * k / n) + v * math.sin(math.tau * k / n)) * r, bone) for k in range(n)])
    tone = lambda i: color[min(i, len(color) - 1)] if isinstance(color, list) else color
    for i in range(len(loops) - 1):
        for k in range(n):
            a = (k + 1) % n
            m.face((loops[i][k], loops[i][a], loops[i + 1][a], loops[i + 1][k]), tone(i))
    m.face(loops[0], tone(0))
    m.face(loops[-1], tone(len(loops) - 1))


def ball(m, c, r, w, color, n=6, flat=1.0):
    m.tube([((c[0], c[1], c[2] + r * h * flat), r * a, r * a, w, color) for h, a in ((-.95, .3), (-.45, .88), (.35, .92), (.95, .35))], n=n)


def merge(m, other, names):
    """Junta outra malha trocando os nomes dos ossos."""
    at = len(m.verts)
    m.verts += other.verts
    m.weights += [{names.get(b, b): x for b, x in w.items()} for w in other.weights]
    m.faces += [tuple(i + at for i in f) for f in other.faces]
    m.colors += other.colors


def matriarca():
    """Ghoul gigante sem olhos, de quatro braços, que brota de um monte de mortos da peste."""
    SKIN, SKIN_L, SKIN_D, BLOOD, BLOOD_L = "756f74", base.SKIN, "57505c", "551a20", base.BLOOD
    DARK, TOOTH, HAIR, CLOTH, CLOTH_D = "120c12", "d3c2a0", "1c1a20", "4a4038", "2b2628"
    j = {"hips": (0, .12, .95), "spine": (0, .14, 1.55), "chest": (0, .12, 2.15), "neck": (0, -.06, 3.3), "head": (0, -.3, 3.62), "top": (0, -.35, 4.5),
         "clav": (.2, .02, 3.02), "shoulder": (.74, .06, 3.05), "elbow": (2.1, .12, 3.05), "wrist": (3.5, .02, 3.05), "knuckle": (3.95, .02, 3.05), "tip": (4.5, .02, 3.0),
         "hip": (.3, .12, .9), "knee": (.33, .06, .5), "ankle": (.35, .14, .12), "ball": (.35, -.1, .05), "toe": (.35, -.3, .05)}
    low = {"shoulder": (.56, .06, 2.1), "elbow": (1.6, .12, 2.1), "wrist": (2.75, .04, 2.1), "knuckle": (3.1, .04, 2.1), "tip": (3.55, .04, 2.06)}
    m = Mesh()
    # monte: carne fundida, com mortos da peste ainda de roupa
    tone = lambda seed: lambda a: (FLESH, FLESH_D, CLOTH_D, FLESH, "5b4a50", FLESH_D, FLESH_L)[int(a / 17 + seed) * 5 % 7]
    start = len(m.verts)
    m.tube([((0, .05, 0), 1.72, 1.72, "Root", tone(0)), ((.03, .05, .2), 1.62, 1.6, "Root", tone(2)), ((-.03, .08, .42), 1.38, 1.4, "Root", tone(5)), ((0, .08, .62), 1.16, 1.16, "Root", tone(3)),
            ((.02, .1, .84), .92, .92, "Root", tone(1)), ((0, .1, 1.08), .74, .72, mix("Root", "Hips", .5), tone(4))], n=17, turn=.3)
    # Calombos: cada ponto sai do lugar, sempre do mesmo jeito.
    for i in range(start, len(m.verts)):
        v = m.verts[i]
        k = 1 + .085 * math.sin(i * 12.9898) if v.z > .05 else 1
        m.verts[i] = type(v)((v.x * k, v.y * k, v.z + (.085 * math.sin(i * 78.233) if .05 < v.z < 1 else 0)))
    shirts = ["2c3444", "33272a", "262a36", "464350", "2a2f3a", "3a2026"]
    for i in range(11):
        a = math.tau * i / 11 + .25
        r, z = ((1.32, .24), (1.0, .66), (1.2, .46))[i % 3]
        t = (.5, -.46, .42)[i % 3]
        dip = .16 * math.sin(i * 2.4)  # cada corpo cai para um lado
        c, s_ = math.sin(a), -math.cos(a)
        out = lambda k, h, q=0.0: (c * k + s_ * q * t, .05 + s_ * k - c * q * t, max(.06, h + dip * q))
        rod(m, [(out(r, z, -.95), .13), (out(r + .1, z + .06, -.2), .215), (out(r + .06, z + .06, .6), .2), (out(r + .08, z + .04, .85), .09)], "Root", shirts[i % 6], n=6)
        ball(m, out(r + .17, z + .03, 1.12), .15, "Root", ("7d7480", "93858c", "6f6672")[i % 3])
        m.box(out(r + .13, z + .12, 1.16), (.25, .25, .1), "Root", "2b2628", rot=(20 * dip, 0, i * 33))
        if i % 2:
            rod(m, [(out(r + .1, z + .1, .4), .07), (out(1.5, z * .5 + .1, .1), .055), (out(1.76, .07, -.15), .04)], "Root", [shirts[i % 6], "7d7480"], n=5)
            m.box(out(1.78, .06, -.2), (.12, .12, .06), "Root", "7d7480", rot=(0, 0, i * 40))
        else:
            rod(m, [(out(r, z, -.9), .11), (out(r + .2, z + .16, -1.35), .1), (out(r + .28, z - .1, -1.8), .07)], "Root", ["2e2c34", "2e2c34", "7d7480"], n=5)
    # mãos que ainda se agarram a ela
    for a, h in ((.5, 1.35), (2.3, 1.45), (3.9, 1.3), (5.5, 1.5)):
        c, s_ = math.sin(a), -math.cos(a)
        rod(m, [((c * .95, .05 + s_ * .95, .75), .075), ((c * .8, .05 + s_ * .8, 1.1), .055), ((c * .62, .08 + s_ * .55, h), .045)],
            ["Root", mix("Root", "Hips", .4), "Hips"], [SKIN_D, SKIN], n=5)
    # ventre inchado e costelas à mostra
    front = lambda a: min(a, 360 - a)
    belly = lambda a: FLESH_L if front(a) < 28 else SKIN if front(a) < 100 else SKIN_D
    skin = lambda a: SKIN_L if front(a) < 65 else SKIN
    m.tube([((0, .1, .85), .68, .62, mix("Root", "Hips", .6), FLESH), ((0, .06, 1.15), .58, .56, "Hips", FLESH_L), ((0, 0, 1.45), .6, .64, mix("Hips", "Spine", .5), belly),
            ((0, 0, 1.75), .55, .58, "Spine", belly), ((0, .08, 2.0), .45, .42, mix("Spine", "Chest", .4), SKIN)], n=10)
    rings = [((0, .09, 1.98), .45, .4, mix("Spine", "Chest", .5), FLESH_D)]
    for i in range(6):
        z = 2.08 + i * .14
        wide = .5 + .13 * math.sin(math.pi * min(1, i / 5) * .62)
        rings += [((0, .07, z), wide, wide * .78, "Chest", lambda a: SKIN_L if front(a) > 14 else FLESH), ((0, .07, z + .08), wide - .045, wide * .78 - .05, "Chest", FLESH_D if i < 5 else SKIN)]
    rings += [((0, .05, 2.95), .62, .46, "Chest", SKIN), ((0, .02, 3.12), .56, .4, "Chest", SKIN_L), ((0, -.02, 3.28), .3, .28, "Chest", SKIN)]
    m.tube(rings, n=10)
    # espinha em pontas nas costas
    for i in range(9):
        z = 1.35 + i * .24
        m.spike((0, .42 + .1 * math.sin(i / 8 * math.pi), z), (0, .7 + .12 * math.sin(i / 8 * math.pi), z + .1), .09, "Hips" if z < 1.5 else "Spine" if z < 2.0 else "Chest", SKIN_L if i % 2 else TOOTH, n=4)
    # pescoço comprido
    m.tube([((0, -.02, 3.15), .24, .24, "Chest", SKIN), ((0, -.12, 3.36), .17, .18, "Neck", SKIN_D), ((0, -.24, 3.58), .16, .18, mix("Neck", "Head", .5), SKIN), ((0, -.3, 3.72), .2, .22, "Head", SKIN)], n=8)
    # cabeça sem olhos: testa lisa que desce até a boca, rasgada até as orelhas
    face = lambda a: SKIN_L if front(a) < 75 else SKIN
    m.tube([((0, -.3, 3.9), .28, .3, "Head", DARK), ((0, -.33, 3.93), .33, .4, "Head", BLOOD), ((0, -.34, 4.03), .345, .41, "Head", face), ((0, -.33, 4.2), .345, .4, "Head", face),
            ((0, -.28, 4.42), .31, .35, "Head", SKIN_L), ((0, -.22, 4.58), .19, .22, "Head", SKIN)], n=10)
    m.tube([((0, -.14, 3.66), .2, .17, "Head", SKIN_D), ((0, -.12, 3.95), .25, .2, "Head", SKIN_D)], n=8)
    for s in (1, -1):
        # onde haveria olhos, só a pele repuxada e costurada
        m.box((s * .145, -.69, 4.2), (.15, .05, .05), "Head", SKIN_D, rot=(0, s * 14, s * 18))
        for i in range(3):
            m.box((s * (.1 + i * .045), -.716 + i * .013, 4.2 + i * .011), (.014, .03, .1), "Head", DARK, rot=(0, s * 14, 0))
        m.box((s * .3, -.42, 4.02), (.08, .2, .09), "Head", SKIN_L, rot=(0, 0, s * 12))
        m.box((s * .035, -.745, 4.07), (.03, .03, .06), "Head", DARK)
    for i in range(11):
        a = math.radians(-100 + i * 20)
        x, y = math.sin(a) * .29, -.33 - math.cos(a) * .36
        big = .17 if i in (3, 7) else .12
        m.spike((x, y, 3.95), (x * .97, y * 1.0 + .01, 3.95 - big), .036, "Head", TOOTH, n=4)
        if 0 < i < 10:
            m.spike((x * .92, y + .03, 3.76), (x * .95, y + .03, 3.88), .03, "Jaw", TOOTH, n=4)
    # mandíbula
    m.tube([((0, -.3, 3.6), .15, .2, "Jaw", SKIN_D), ((0, -.33, 3.67), .24, .32, "Jaw", SKIN), ((0, -.33, 3.78), .29, .355, "Jaw", BLOOD), ((0, -.31, 3.74), .2, .25, "Jaw", FLESH_L)], n=10)
    rod(m, [((0, -.25, 3.76), .09), ((0, -.5, 3.8), .08), ((0, -.72, 3.74), .035)], "Jaw", BLOOD_L, n=5)
    # cabelo ralo e comprido
    for i, a in enumerate((70, 95, 120, 145, 168, 192, 215, 240, 265, 290)):
        t = math.radians(a)
        x, y = math.sin(t), -math.cos(t)
        g = []
        for r, (z, k) in enumerate(((4.5, .24), (4.15, .4), (3.7, .44), (3.2, .5), (2.75 - .25 * (i % 3), .56))):
            bone = "Head" if r < 2 else mix("Head", "Chest", .35) if r == 2 else mix("Head", "Chest", .8)
            half = .085 if r < 4 else .02
            g.append([((x * k + y * half, -.24 + y * k + .1 * max(0, r - 1) - x * half, z), bone), ((x * k - y * half, -.24 + y * k + .1 * max(0, r - 1) + x * half, z), bone)])
        m.sheet(g, HAIR if i % 2 else "2b2628", HAIR, .03, center=(0, -.24))
    # mortalha rasgada, atravessada no peito
    for r0, tone in ((0, CLOTH), (1, CLOTH_D)):
        g = []
        for r in range(4):
            line = []
            for c in range(5):
                x = -.52 + c * .26
                z = 2.95 - r * .2 - (c - 2) * .17 - r0 * .16
                y = .07 - math.sqrt(max(.02, 1 - (x / .68) ** 2)) * (.53 + .02 * r0)
                line.append(((x, y, z - (.09 if r == 3 and c % 2 else 0)), "Chest"))
            g.append(line)
        m.sheet(g[:2 + r0], tone, CLOTH_D, .03, center=(0, .1))
    # bubões
    for c, r, b in (((.34, -.42, 1.62), .15, "Spine"), ((.2, -.52, 1.42), .1, "Hips"), ((-.42, -.3, 1.5), .13, "Hips"), ((-.3, -.36, 2.0), .09, "Spine"), ((.5, .12, 2.9), .15, "Chest"), ((.42, .3, 2.7), .12, "Chest"),
                    ((-.46, .28, 2.98), .17, "Chest"), ((-.28, .42, 2.6), .11, "Chest"), ((.22, -.14, 3.25), .1, "Chest"), ((-.27, -.2, 4.38), .1, "Head"), ((-.18, -.12, 4.5), .08, "Head"),
                    ((.9, -.85, .62), .2, "Root"), ((-1.05, -.4, .66), .17, "Root"), ((-.5, -1.25, .42), .15, "Root"), ((.6, 1.1, .6), .2, "Root"), ((-.8, .95, .62), .16, "Root")):
        ball(m, c, r, b, PUS)
        ball(m, (c[0], c[1] - r * .25, c[2] + r * .45), r * .62, b, PUS_D if r < .11 else "c9b866", n=5)
    # braços: os de cima, enormes, e os de baixo
    for at, k, names in ((j, 1.0, {}), (low, .8, {L + b: L + b + "2" for L in ("Left", "Right") for b in ("UpperArm", "LowerArm", "Hand", "MiddleProximal")} | {"LeftShoulder": "Chest", "RightShoulder": "Chest"})):
        part = Mesh()
        for s in (1, -1):
            L = side(s)
            SH, UP, LO, HA = L + "Shoulder", L + "UpperArm", L + "LowerArm", L + "Hand"
            sx, sy, sz = at["shoulder"]
            ex, ey, wx, wy = at["elbow"][0], at["elbow"][1], at["wrist"][0], at["wrist"][1]
            part.tube([((s * (sx - .4), sy, sz - .06), .3 * k, .28 * k, SH, SKIN), ((s * (sx - .05), sy, sz), .29 * k, .27 * k, mix(SH, UP, .5), SKIN_L), ((s * (sx + .3), sy + .02, sz), .2 * k, .2 * k, UP, SKIN_L),
                       ((s * (ex - .45), ey - .01, sz), .14 * k, .14 * k, UP, SKIN), ((s * (ex - .1), ey, sz), .15 * k, .15 * k, mix(UP, LO, .3), SKIN_D), ((s * (ex + .1), ey, sz), .165 * k, .16 * k, mix(UP, LO, .7), SKIN),
                       ((s * (ex + .45), ey - .03, sz), .185 * k, .175 * k, LO, SKIN), ((s * (wx - .5), wy + .02, sz), .15 * k, .14 * k, LO, BLOOD), ((s * wx, wy, sz), .115 * k, .1 * k, mix(LO, HA, .5), BLOOD)], axis="x", n=8)
            # cotovelo em osso e farrapos de pele
            part.spike((s * ex, ey + .1 * k, sz), (s * (ex - .1), ey + .42 * k, sz + .03), .1 * k, mix(UP, LO, .5), TOOTH, n=4)
            for i in range(3):
                x = ex + .35 + i * .3
                part.spike((s * x, ey - .02, sz - .1 * k), (s * (x - .05), ey - .02, sz - (.38 - .07 * i) * k), .08 * k, LO, BLOOD if i % 2 else SKIN_D, n=4, flat=.35)
            ball(part, (s * (sx + .45), sy - .1 * k, sz + .1 * k), .11 * k, UP, PUS)
            base.hand(part, s, (wx - .04, wy, sz), 4.3 * k, BLOOD, claw=TOOTH, claw_len=.3 * k, spread=.1 * k)
        merge(m, part, names)
    # pés escondidos no monte: o esqueleto humanoide os pede
    for s in (1, -1):
        L = side(s)
        m.box((s * .35, -.05, .08), (.1, .4, .1), L + "Foot", FLESH_D)
    extra = [("Jaw", "Head", (0, -.18, 3.86), (0, -.6, 3.7))]
    for s in (1, -1):
        L = side(s)
        q = {k: (v[0] * s, v[1], v[2]) for k, v in low.items()}
        extra += [(L + "UpperArm2", "Chest", q["shoulder"], q["elbow"]), (L + "LowerArm2", L + "UpperArm2", q["elbow"], q["wrist"]),
                  (L + "Hand2", L + "LowerArm2", q["wrist"], q["knuckle"]), (L + "MiddleProximal2", L + "Hand2", q["knuckle"], q["tip"])]
    arm = make_armature("Matriarca", humanoid(j, extra))
    ob = m.build("MatriarcaMalha", arm)
    # Parada: a postura e a respiração vêm do código (matriarca_model.gd).
    animate(arm, ob, "idle-loop", 30, lambda t: {})
    return arm, ob


# ---------- Jonathan ----------

def jonathan():
    """O bruxo, traidor da ordem. Medidas da imagem de referência de Ramon: esguio, todo de preto,
    com a faixa escura sobre os olhos. As facetas de lado são cinza-escuras para não sumir no breu."""
    SKIN, SHADE, HAIR, HAIR_L, HAIR_D = "b9a3a0", "8d7779", "2f2424", "3d302e", "1f1819"
    BLACK, EDGE, BELT, BELT_L, BUCKLE, GLOVE, SOLE = "0b0c12", "1b1d25", "1b1a1c", "2b2c32", "5a5e66", "14151b", "090a10"
    j = dict(hips=(0, 0, 1.0), spine=(0, 0, 1.12), chest=(0, .01, 1.3), neck=(0, .02, 1.54), head=(0, 0, 1.62), top=(0, 0, 1.85),
             clav=(.04, .01, 1.49), shoulder=(.195, .015, 1.49), elbow=(.43, .025, 1.49), wrist=(.655, .015, 1.49), knuckle=(.76, .015, 1.49), tip=(.87, .015, 1.47),
             hip=(.09, 0, .97), knee=(.11, -.012, .53), ankle=(.125, .02, .1), ball=(.125, -.12, .03), toe=(.125, -.2, .03))
    m = Mesh()
    cloth = lambda a: EDGE if 55 < min(a, 360 - a) < 125 else BLACK
    # blusa justa: ombros largos e cintura fina
    m.tube([((0, 0, .93), .135, .108, "Hips", cloth), ((0, 0, 1.06), .145, .11, "Hips", cloth), ((0, 0, 1.15), .142, .108, "Spine", cloth), ((0, 0, 1.3), .178, .13, "Chest", cloth),
            ((0, .005, 1.42), .19, .128, "Chest", cloth), ((0, .015, 1.505), .125, .095, "Chest", cloth), ((0, .015, 1.55), .078, .074, mix("Chest", "Neck", .6), cloth)], n=8)
    # dobra do peito e bainha por cima do cinto
    m.box((0, -.128, 1.36), (.014, .018, .2), "Chest", EDGE)
    m.tube([((0, 0, 1.085), .156, .12, "Hips", EDGE), ((0, 0, 1.11), .15, .114, "Hips", BLACK)], n=8)
    # cinto largo com fivela e passadores
    m.tube([((0, 0, 1.015), .163, .128, "Hips", BELT_L), ((0, 0, 1.08), .163, .128, "Hips", BELT_L)], n=8)
    m.box((0, -.13, 1.047), (.085, .024, .07), "Hips", BUCKLE)
    m.box((0, -.138, 1.047), (.05, .02, .038), "Hips", BELT)
    for x in (-.085, .085):
        m.box((x, -.116, 1.047), (.022, .03, .08), "Hips", BUCKLE if x > 0 else BELT)
    # gola alta aberta em V
    m.tube([((0, .01, 1.58), .055, .058, "Neck", SHADE), ((0, .005, 1.67), .056, .062, "Head", SHADE)], n=6)
    grid = []
    for z, a, b in ((1.525, .095, .086), (1.58, .082, .078), (1.635, .084, .082)):
        gap = (8, 20, 34)[len(grid)]
        grid.append([((a * math.sin(math.radians(t)), .014 - b * math.cos(math.radians(t)), z), "Neck" if z > 1.55 else "Chest") for t in [gap + (360 - 2 * gap) * k / 10 for k in range(11)]])
    m.sheet(grid, lambda r, c: EDGE if c in (0, 2, 7, 9) else BLACK, BLACK, .014)

    # rosto magro, queixo marcado
    m.tube([((0, -.03, 1.618), .04, .05, "Head", SKIN), ((0, -.016, 1.648), .064, .08, "Head", SKIN), ((0, -.004, 1.695), .076, .094, "Head", SKIN),
            ((0, .002, 1.75), .08, .1, "Head", SKIN), ((0, .008, 1.8), .08, .098, "Head", SKIN), ((0, .01, 1.84), .06, .075, "Head", HAIR)], n=8)
    m.box((0, -.106, 1.712), (.026, .04, .06), "Head", SKIN, taper=(.55, .4))
    m.box((0, -.103, 1.668), (.046, .012, .01), "Head", "6b4f52")
    # faixa esfumada sobre os olhos
    m.box((0, -.088, 1.752), (.128, .034, .042), "Head", "15131a")
    for s in (1, -1):
        m.box((s * .038, -.1, 1.746), (.056, .024, .05), "Head", "0d0c12", rot=(0, s * 8, s * 12))
        m.box((s * .036, -.114, 1.75), (.02, .008, .01), "Head", "a9b4c4")
        m.box((s * .034, -.1, 1.782), (.055, .024, .014), "Head", HAIR_D, rot=(0, s * 14, 0))
        m.box((s * .081, .014, 1.728), (.018, .034, .052), "Head", SHADE)
    # cabelo ondulado, repartido no meio
    m.tube([((0, .03, 1.69), .07, .085, "Head", HAIR_D), ((0, .026, 1.75), .095, .1, "Head", HAIR), ((0, .018, 1.81), .103, .116, "Head", HAIR), ((0, .008, 1.862), .092, .108, "Head", HAIR_L),
            ((0, .01, 1.895), .05, .062, "Head", HAIR_L)], n=9)
    for s in (1, -1):
        for root, mid_, tip, r, c in (((.012, -.085, 1.885), (.07, -.118, 1.84), (.098, -.09, 1.765), .036, HAIR_L), ((.02, -.05, 1.895), (.1, -.06, 1.83), (.108, -.045, 1.74), .042, HAIR),
                                      ((.02, 0, 1.9), (.105, .005, 1.84), (.106, .03, 1.73), .045, HAIR_L), ((.02, .05, 1.89), (.095, .07, 1.82), (.088, .09, 1.69), .048, HAIR),
                                      ((.01, .08, 1.875), (.05, .118, 1.79), (.045, .125, 1.655), .05, HAIR_D)):
            at = lambda p: (s * p[0], p[1], p[2])
            rod(m, [(at(root), r * .6), (at(mid_), r), (at(tip), r * .45)], "Head", [c, c], n=5)
    for s in (1, -1):
        L = side(s)
        UP, LO = L + "UpperArm", L + "LowerArm"
        sleeve = lambda a: EDGE if 120 < a < 250 else BLACK
        m.tube([((s * .1, .012, 1.462), .078, .07, L + "Shoulder", sleeve), ((s * .185, .015, 1.487), .076, .074, mix(L + "Shoulder", UP, .6), sleeve), ((s * .26, .018, 1.49), .066, .066, UP, sleeve),
                ((s * .385, .023, 1.49), .055, .056, UP, sleeve), ((s * .43, .025, 1.49), .056, .057, mix(UP, LO, .5), sleeve), ((s * .49, .022, 1.49), .057, .057, LO, sleeve),
                ((s * .6, .017, 1.49), .048, .046, LO, sleeve), ((s * .625, .016, 1.49), .052, .05, LO, EDGE), ((s * .655, .015, 1.49), .05, .048, LO, EDGE)], axis="x", n=6)
        base.hand(m, s, (.65, .015, 1.49), 1.12, GLOVE)
        m.box((s * .735, .015, 1.518), (.06, .07, .012), L + "Hand", BELT_L)
        # calça reta, com a barra fofa sobre a bota
        leg = lambda a, s=s: EDGE if 50 < (a if s > 0 else 360 - a) < 150 else BLACK
        m.tube([((s * .075, 0, .99), .08, .1, "Hips", leg), ((s * .09, 0, .9), .088, .1, L + "UpperLeg", leg), ((s * .105, -.008, .64), .07, .078, L + "UpperLeg", leg),
                ((s * .11, -.012, .53), .063, .07, mix(L + "UpperLeg", L + "LowerLeg", .5), leg), ((s * .114, -.002, .42), .064, .072, L + "LowerLeg", leg), ((s * .12, .01, .2), .062, .068, L + "LowerLeg", leg),
                ((s * .121, .012, .145), .07, .077, L + "LowerLeg", EDGE), ((s * .122, .014, .11), .058, .066, L + "LowerLeg", BLACK)], n=6)
        m.tube([((s * .123, .015, .17), .052, .062, L + "LowerLeg", BELT), ((s * .125, .018, .08), .056, .074, L + "Foot", BELT)], n=6)
        base.boot(m, s, (.125, .02, 0), .29, .112, BELT, SOLE)
    arm = make_armature("Jonathan", humanoid(j))
    m.scale_head(j["head"], 1.2)
    ob = m.build("JonathanMalha", arm)
    stance = {"Chest": (1, 0, 0), "Head": (4, 0, 0), "LeftUpperArm": (-3, 70, 0), "LeftLowerArm": (0, 0, -14), "LeftUpperLeg": (-3, -4, 0), "LeftLowerLeg": (6, 0, 0), "LeftFoot": (-3, 4, 0),
              "LeftMiddleProximal": (0, 26, 0)}
    animate(arm, ob, "idle-loop", 84, idle(stance, 1.2))
    animate(arm, ob, "walk-loop", 34, gait(stance, 24, 44, 14, 4, 0), 2)
    animate(arm, ob, "run-loop", 20, gait(stance, 42, 84, 30, 16, .03, 8), 2)
    return arm, ob


def main():
    reset()
    import bpy
    # A ordem fixa a paleta: personagem novo entra no fim.
    made = {"ghoul_cavaleiro": cavaleiro(), "espada": (espada(),), "matriarca": matriarca(), "jonathan": jonathan()}
    save_atlas(os.path.join(OUT, "cores_chefes.png"))
    for name, obs in made.items():
        export(obs, os.path.join(OUT, name + ".glb"))
        mesh = obs[-1].data
        mesh.calc_loop_triangles()
        print(f"{name:18} {len(mesh.loop_triangles)} triângulos")
    bpy.data.images["cores"].pack()
    for i, obs in enumerate(made.values()):
        obs[0].location.x = i * 3
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "chefes.blend"), compress=True)


if __name__ == "__main__":
    main()
