"""Gera os corpos caídos: moradores de Praga já na pose final, sem esqueleto, um .glb de cada.
Uso: pip install bpy && python corpos.py

Cada morador é montado em pose T, como em personagens.py, e depois deitado. Na pose, a cabeça
aponta para Y+ e cada osso recebe (azimute, elevação, referência): azimute 0 = Y+ e 90 = X+;
elevação None deixa o membro cair até o chão."""
import math
import os
import random
import sys

import bpy
from mathutils import Matrix, Vector

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from lowpoly import Mesh, export, humanoid, mix, reset, save_atlas, side  # noqa: E402
from personagens import boot, hand  # noqa: E402

OUT = os.path.join(os.path.dirname(HERE), "corpos")
FLOOR = .022
UP, DOWN = Vector((0, 0, 1)), Vector((0, 0, -1))
BLOOD, BLOOD_D = "571119", "350b12"
# Altura do centro da junta quando o membro descansa no chão.
REST = {"UpperArm": .06, "LowerArm": .045, "Hand": .03, "MiddleProximal": .02, "UpperLeg": .08, "LowerLeg": .065, "Foot": .05, "Toes": .03}


def joints(k=1.0, shoulder=.19, hip=.095):
    """Articulações de um adulto de 1,78 m vezes k."""
    j = dict(hips=(0, 0, .96), spine=(0, 0, 1.07), chest=(0, .01, 1.25), neck=(0, .02, 1.49), head=(0, 0, 1.56), top=(0, 0, 1.78),
             clav=(.04, .01, 1.43), shoulder=(shoulder, .015, 1.43), elbow=(shoulder + .22, .025, 1.43), wrist=(shoulder + .43, .015, 1.43),
             knuckle=(shoulder + .54, .015, 1.43), tip=(shoulder + .65, .015, 1.41), hip=(hip, 0, .93), knee=(hip + .02, -.012, .5),
             ankle=(hip + .03, .02, .1), ball=(hip + .03, -.12, .03), toe=(hip + .03, -.2, .03))
    return {n: tuple(a * k for a in p) for n, p in j.items()}


# ---------- pose ----------

def _frame(d, h):
    d = Vector(d).normalized()
    h = Vector(h)
    h = (h - d * h.dot(d)).normalized()
    return Matrix((d, h, d.cross(h))).transposed()


def _rest_frame(bone):
    """Direção do osso em pose T e a referência: frente no tronco e nas pernas, dorso nas mãos e nos pés."""
    if "Arm" in bone or "Hand" in bone or "Middle" in bone:
        return (1 if bone.startswith("Left") else -1, 0, 0), UP
    if "Foot" in bone or "Toes" in bone:
        return (0, -1, 0), UP
    return ((0, 0, -1) if "Leg" in bone else (0, 0, 1)), (0, -1, 0)


def lay(m, bones, at, pose, cloth=()):
    """Deita a malha. `cloth` são faixas de vértices de pano solto, que caem sobre as pernas."""
    rest = {b: (p, Vector(h), Vector(t)) for b, p, h, t in bones}
    turn, place = {}, {}
    for bone, (parent, head, tail) in rest.items():
        if parent is None or parent == "Root":
            place[bone] = Vector(at) if parent else Vector()
            turn[bone] = Matrix.Identity(3)
        else:
            place[bone] = place[parent] + turn[parent] @ (head - rest[parent][1])
            turn[bone] = turn[parent]
        if bone in pose:
            azimuth, lift, hint = pose[bone]
            if lift is None:
                kind = bone.removeprefix("Left").removeprefix("Right")
                fall = (REST[kind] - place[bone].z) / (tail - head).length
                lift = math.degrees(math.asin(max(-.95, min(.95, fall))))
            a, e = math.radians(azimuth), math.radians(lift)
            d = (math.sin(a) * math.cos(e), math.cos(a) * math.cos(e), math.sin(e))
            turn[bone] = _frame(d, hint) @ _frame(*_rest_frame(bone)).transposed()
    for i, w in enumerate(m.weights):
        total = sum(w.values())
        m.verts[i] = sum(((place[b] + turn[b] @ (m.verts[i] - rest[b][1])) * (x / total) for b, x in w.items()), Vector())
    limbs = []
    for s in ("Left", "Right"):
        knee, ankle = place[s + "LowerLeg"], place[s + "Foot"]
        limbs += [(place[s + "UpperLeg"], knee, .1, .075), (knee, ankle, .075, .06)]
    limbs.append((place["LeftUpperLeg"], place["RightUpperLeg"], .11, .11))
    for start, end in cloth:
        for i in range(start, end):
            m.verts[i].z = _drape(m.verts[i], limbs)
    for v in m.verts:
        v.z = max(v.z, FLOOR)
    return place


def _drape(p, limbs):
    """Altura do pano: por cima da perna mais próxima, descendo até o chão, ou por baixo dela."""
    top, axis = 0.0, 0.0
    for a, b, ra, rb in limbs:
        ab = (b - a).to_2d()
        t = max(0.0, min(1.0, (p.to_2d() - a.to_2d()).dot(ab) / max(ab.length_squared, 1e-6)))
        c, r = a.lerp(b, t), ra + (rb - ra) * t
        d = (p.to_2d() - c.to_2d()).length
        h = c.z + math.sqrt(r * r - d * d) if d < r else c.z - (d - r) * 1.1
        if h > top:
            top, axis = h, c.z
    return max(FLOOR + .012, top + .014) if p.z >= axis - .01 else FLOOR


# ---------- peças ----------

def torso(m, k, shirt, front, width=1.0, belly=1.0, waist=1.0):
    """front(ângulo) é a cor da frente do tronco; 0 = frente."""
    rows = [(.89, .14, .11, "Hips"), (1.01, .155 * waist, .12 * belly, "Hips"), (1.11, .15 * waist, .118 * belly, "Spine"),
            (1.26, .178, .135, "Chest"), (1.38, .18, .125, "Chest"), (1.46, .1, .085, "Chest"), (1.51, .066, .064, mix("Chest", "Neck", .6))]
    m.tube([((0, .01 * k, z * k), a * k * width, b * k, w, front if i < 5 else shirt) for i, (z, a, b, w) in enumerate(rows)], n=8)


def arms(m, k, j, sleeve, skin, cuff=None, puff=1.0, rolled=False, glove=None):
    x, _, z = j["shoulder"]
    e, w = j["elbow"][0], j["wrist"][0]
    for s in (1, -1):
        L = side(s)
        p = lambda a, r: ((s * a, .018 * k, z), r * k, r * k)
        m.tube([((s * (x - .09 * k), .013 * k, z - .028 * k), .075 * k, .068 * k, L + "Shoulder", sleeve), (*p(x, .078 * puff), mix(L + "Shoulder", L + "UpperArm", .6), sleeve),
                (*p(x + .08 * k, .07 * puff), L + "UpperArm", sleeve), (*p(e - .04 * k, .058), L + "UpperArm", sleeve),
                (*p(e, .058), mix(L + "UpperArm", L + "LowerArm", .5), sleeve), (*p(e + .05 * k, .056), L + "LowerArm", sleeve),
                (*p(e + .08 * k if rolled else w - .03 * k, .058 if rolled else .05), L + "LowerArm", sleeve)], axis="x", n=6)
        if rolled:
            m.tube([(*p(e + .06 * k, .046), L + "LowerArm", skin), (*p(w, .034), L + "LowerArm", skin)], axis="x", n=6)
        elif cuff:
            m.tube([(*p(w - .09 * k, .064), L + "LowerArm", cuff), (*p(w - .015 * k, .068), L + "LowerArm", cuff)], axis="x", n=6)
        m.tube([(*p(w - .03 * k, .036), L + "LowerArm", glove or skin), (*p(w + .01 * k, .032), L + "Hand", glove or skin)], axis="x", n=6)
        hand(m, s, (w, .015 * k, z), 1.08 * k, glove or skin)


def legs(m, k, j, cloth, shoe, sole, high=False, patch=None, hidden=False):
    hip, knee = j["hip"][0] / k, j["knee"][0] / k
    for s in (1, -1):
        L = side(s)
        r = lambda x, y, z, a, b, w, c=cloth: ((s * x * k, y * k, z * k), a * k, b * k, w, c)
        knees = patch if patch and s > 0 else cloth
        if hidden:  # sob a saia só aparecem as canelas
            m.tube([r(knee + .006, .005, .3, .058, .066, L + "LowerLeg"), r(knee + .008, .012, .12, .05, .06, L + "LowerLeg")], n=6)
        else:
            m.tube([r(hip - .012, 0, .95, .088, .105, "Hips"), r(hip, 0, .86, .09, .105, L + "UpperLeg"), r(knee - .004, -.01, .57, .07, .08, L + "UpperLeg", knees),
                    r(knee, -.012, .5, .066, .076, mix(L + "UpperLeg", L + "LowerLeg", .5), knees), r(knee + .003, -.004, .43, .064, .074, L + "LowerLeg"),
                    r(knee + .008, .01, .16, .058, .068, L + "LowerLeg"), r(knee + .008, .012, .12, .058, .068, L + "LowerLeg")], n=6)
        top = .4 if high else .17
        m.tube([r(knee + .006, .005, top, .074, .084, L + "LowerLeg", shoe), r(knee + .009, .014, .18 if high else .13, .058, .068, L + "LowerLeg", shoe),
                r(knee + .01, .016, .08, .056, .076, L + "Foot", shoe)], n=6)
        boot(m, s, (j["ankle"][0], .02 * k, 0), .29 * k, .11 * k, shoe, sole)


def skirt(m, k, rows, color, n=14, open_front=0.0):
    """Saia ou aba de casaco: rows = (z, raio_x, raio_y). Segue as pernas e depois cai sobre elas."""
    start = len(m.verts)
    grid = []
    for i, (z, a, b) in enumerate(rows):
        h = min(1.0, max(0.0, (.98 - z) / .2))
        low = min(1.0, max(0.0, (.56 - z) / .14))
        row = []
        for c in range(n + 1):
            t = math.radians(open_front + (360 - 2 * open_front) * c / n)
            fold = 1 + (.07 if c % 2 else -.05) * i / len(rows)
            x, y = math.sin(t), -math.cos(t)
            left = .5 + .5 * max(-1, min(1, x * 1.6))
            w = {"Hips": 1 - h}
            for s, q in (("Left", left), ("Right", 1 - left)):
                w[s + "UpperLeg"], w[s + "LowerLeg"] = h * q * (1 - low), h * q * low
            row.append(((a * k * fold * x, b * k * fold * y, z * k), w))
        grid.append(row)
    m.sheet(grid, color, color(0, 0) if callable(color) else color, .012)
    return start, len(m.verts)


def head(m, k, skin, shade, hair, style, beard=None, blood=False):
    z0 = 1.56
    at = lambda x, y, z: (x * k, y * k, (z0 + z) * k)
    size = lambda *v: tuple(a * k for a in v)
    face = lambda a: skin if min(a, 360 - a) < 125 else hair
    m.tube([(at(0, .01, -.05), .054 * k, .056 * k, "Neck", shade), (at(0, .005, .03), .053 * k, .058 * k, "Head", shade)], n=6)
    m.tube([(at(0, -.02, -.01), .038 * k, .045 * k, "Head", lambda a: skin), (at(0, -.01, .02), .062 * k, .076 * k, "Head", lambda a: skin),
            (at(0, 0, .07), .074 * k, .09 * k, "Head", face), (at(0, .002, .135), .08 * k, .096 * k, "Head", face),
            (at(0, .004, .195), .076 * k, .092 * k, "Head", skin if style == "calvo" else hair),
            (at(0, .006, .222), .048 * k, .06 * k, "Head", skin if style == "calvo" else hair)], n=8)
    m.box(at(0, -.1, .085), size(.026, .035, .05), "Head", skin, taper=(.6, .4))
    m.box(at(0, -.09, .035), size(.045, .018, .014), "Head", shade)
    for s in (1, -1):
        # olhos fechados, no fundo de uma olheira
        m.box(at(s * .034, -.088, .112), size(.044, .016, .03), "Head", shade)
        m.box(at(s * .034, -.097, .106), size(.036, .008, .009), "Head", "2a1c20")
        m.box(at(s * .034, -.093, .138), size(.048, .016, .012), "Head", hair, rot=(0, s * 10, 0))
        m.box(at(s * .082, .008, .09), size(.018, .035, .05), "Head", skin)
    if style == "curto":
        for x, y, z, r in ((-.04, -.055, .212, 20), (.03, -.06, .215, -15), (0, .01, .228, 30), (-.045, .055, .2, -20), (.045, .05, .202, 10)):
            m.box(at(x, y, z), size(.075, .08, .05), "Head", hair, rot=(0, 0, r), taper=(.7, .7))
    elif style == "coque":
        for s in (1, -1):
            m.box(at(s * .045, -.045, .2), size(.085, .11, .05), "Head", hair, rot=(0, s * 24, s * 16), taper=(.8, .8))
            m.box(at(s * .082, -.01, .12), size(.03, .09, .12), "Head", hair, taper=(.8, .8))
        m.tube([(at(0, .085, .13), .05 * k, .05 * k, "Head", hair), (at(0, .125, .135), .062 * k, .06 * k, "Head", hair),
                (at(0, .165, .14), .035 * k, .035 * k, "Head", hair)], axis="y", n=7)
    elif style == "calvo":
        for s in (1, -1):
            m.box(at(s * .082, .03, .1), size(.035, .1, .09), "Head", hair, taper=(.7, .8))
        m.box(at(0, .092, .09), size(.14, .04, .12), "Head", hair, taper=(.8, .7))
    if beard:
        m.box(at(0, -.082, .0), size(.11, .065, .1), "Head", beard, rot=(-8, 0, 0), taper=(1.15, 1.2))
        m.spike(at(0, -.08, -.03), at(0, -.085, -.15), .05 * k, "Head", beard, n=5)
        m.box(at(0, -.104, .052), size(.09, .03, .024), "Head", beard, taper=(.7, .8))
    if blood:
        m.box(at(.035, -.085, .165), size(.05, .035, .06), "Head", BLOOD, rot=(0, 15, 0), taper=(.5, .8))
        m.box(at(.05, -.088, .1), size(.016, .024, .09), "Head", BLOOD)


def body(k, build, at, pose, **shape):
    """Monta o morador com build(m, j, k), que devolve os panos soltos, e o deita."""
    j = joints(k, **shape)
    m = Mesh()
    cloth = build(m, j, k) or ()
    m.scale_head(j["head"], 1.2)
    return m, lay(m, humanoid(j), at, pose, cloth)


def slab(m, center, radii, color, top=.03, edge=None, n=14, seed=1, turn=0.0, rough=.22):
    """Mancha ou pano no chão, de contorno irregular."""
    rng = random.Random(seed)
    a0 = math.radians(turn)
    ring, inner = [], []
    for i in range(n):
        t = math.tau * i / n
        r = 1 + rng.uniform(-rough, rough)
        x, y = math.cos(t) * radii[0] * r, math.sin(t) * radii[1] * r
        p = Vector((x * math.cos(a0) - y * math.sin(a0), x * math.sin(a0) + y * math.cos(a0), 0))
        ring.append(m.vert(Vector((center[0], center[1], .003)) + p, "x"))
        inner.append(m.vert(Vector((center[0], center[1], top)) + p * .8, "x"))
    for i in range(n):
        q = (i + 1) % n
        m.face((ring[i], ring[q], inner[q], inner[i]), edge or color)
    m.face(inner, color)


def spread(m, rows, color, hem, folds=4):
    """Pano aberto no chão, com dobras. rows = pares (ponta esquerda, ponta direita); a borda usa a cor hem."""
    grid = []
    for i, (a, b) in enumerate(rows):
        a, b = Vector((*a, 0)), Vector((*b, 0))
        grid.append([(a.lerp(b, c / folds) + UP * (FLOOR + .012 + (.03 if c % 2 else 0) * (.5 + .5 * (i % 2))), "x") for c in range(folds + 1)])
    last = len(rows) - 2
    m.sheet(grid, lambda r, c: hem if r == last or c == folds - 1 else color, hem, .012)


def blood(*spots):
    m = Mesh()
    for i, (x, y, rx, ry, turn) in enumerate(spots):
        slab(m, (x, y), (rx, ry), BLOOD, .01 + .003 * i, BLOOD_D, 13, 7 + i, turn)
    return m


class Turned:
    """Desenha um objeto em pé na origem e o deixa caído em `at`."""
    def __init__(self, m, at, rot):
        self.m, self.at, self.rot = m, Vector(at), rot

    def __enter__(self):
        self.start = len(self.m.verts)
        return self.m

    def __exit__(self, *_):
        r = [Matrix.Rotation(math.radians(a), 3, ax) for a, ax in zip(self.rot, "XYZ")]
        r = r[2] @ r[1] @ r[0]
        for i in range(self.start, len(self.m.verts)):
            self.m.verts[i] = self.at + r @ self.m.verts[i]
        low = min(v.z for v in self.m.verts[self.start:])
        for i in range(self.start, len(self.m.verts)):
            self.m.verts[i].z += FLOOR - low


# ---------- moradores ----------

def cavalheiro():
    """De costas, sobrecasaca aberta no chão, cartola e bengala ao lado."""
    COAT, LINING, VEST, GOLD, SHIRT = "4a3527", "5c2f30", "6e2732", "b48a45", "d5cdbb"
    PANTS, SHOE, SKIN, SHADE, HAIR = "57534f", "1f1a1e", "b8a291", "8a7469", "4b3223"

    def build(m, j, k):
        torso(m, k, SHIRT, lambda a: SHIRT if min(a, 360 - a) < 20 else VEST if min(a, 360 - a) < 70 else COAT, 1.06, 1.12, 1.08)
        arms(m, k, j, COAT, SKIN, "3a2a20", 1.05)
        legs(m, k, j, PANTS, SHOE, "15121a")
        head(m, k, SKIN, SHADE, HAIR, "curto", blood=True)
        m.box((0, -.086, 1.475), (.13, .05, .05), "Chest", "23202a", taper=(.8, 1))
        for z in (1.05, 1.13, 1.21):
            m.box((.03, -.142 + (1.13 - z) * .06, z), (.02, .014, .02), "Spine", GOLD)
        m.box((-.06, -.14, 1.1), (.09, .012, .012), "Spine", GOLD, rot=(0, 25, 0))
        for s in (1, -1):
            m.box((s * .1, -.128, 1.33), (.07, .03, .24), "Chest", "3a2a20", rot=(-4, 0, s * 16), taper=(1.3, 1))
            m.box((s * .035, -.135, 1.2), (.04, .02, .3), "Chest", VEST, rot=(0, s * 8, 0))
        m.box((.07, -.15, 1.24), (.1, .02, .14), "Chest", BLOOD, rot=(0, 20, 0), taper=(.6, 1))
    m, _ = body(1.0, build, (0, 0, .135), {
        "Hips": (0, 0, UP), "Chest": (4, 2, UP), "Neck": (12, -6, UP), "Head": (24, -4, (.75, -.1, 1)),
        "LeftUpperArm": (72, None, DOWN), "LeftLowerArm": (22, None, DOWN), "LeftHand": (10, None, DOWN), "LeftMiddleProximal": (4, 20, DOWN),
        "RightUpperArm": (-128, None, UP), "RightLowerArm": (-168, None, UP), "RightHand": (-178, None, UP),
        "LeftUpperLeg": (164, None, (.35, 0, 1)), "LeftLowerLeg": (176, None, (.5, 0, 1)), "LeftFoot": (130, 42, (0, 1, .4)),
        "RightUpperLeg": (-158, 30, (-.6, 0, 1)), "RightLowerLeg": (-196, None, (-.6, 0, 1)), "RightFoot": (-140, 8, (-.2, .4, 1))})
    # abas da sobrecasaca abertas sob o corpo
    for s in (1, -1):
        spread(m, [[(s * .1, -.02), (s * .25, 0)], [(s * .08, -.3), (s * (.34 if s > 0 else .4), -.26)],
                   [(s * .1, -.6), (s * (.4 if s > 0 else .5), -.52)], [(s * .14, -.8), (s * (.44 if s > 0 else .5), -.7)]], LINING, COAT)
    with Turned(m, (.58, .92, 0), (100, 0, 35)):
        m.tube([((0, 0, 0), .2, .17, "x", "1d1a22"), ((0, 0, .018), .2, .17, "x", "1d1a22")], n=10)
        m.tube([((0, 0, .018), .118, .11, "x", "6e2732"), ((0, 0, .06), .116, .108, "x", "2a2630"), ((0, 0, .24), .13, .12, "x", "2a2630")], n=10)
    with Turned(m, (-.72, -.1, 0), (90, 0, 14)):
        m.tube([((0, 0, 0), .014, .014, "x", "33231c"), ((0, 0, .84), .016, .016, "x", GOLD), ((0, 0, .92), .03, .03, "x", GOLD)], n=5)
    return m, blood((.2, .62, .5, .36, 20), (.42, .2, .2, .15, 0))


def dama():
    """De lado, vestido longo espalhado, xale caído e uma luva estendida."""
    DRESS, DRESS_D, LACE, SHAWL = "47694a", "33503c", "cfc7ba", "7a3b34"
    SKIN, SHADE, HAIR = "c9b3a5", "96807a", "6b3a22"

    def build(m, j, k):
        torso(m, k, LACE, lambda a: DRESS_D if min(a, 360 - a) < 24 else DRESS, .92, .95, .8)
        arms(m, k, j, DRESS, SKIN, LACE, 1.22)
        legs(m, k, j, "b9b1a6", "2b2026", "17131a", hidden=True)
        head(m, k, SKIN, SHADE, HAIR, "coque")
        m.tube([((0, .01, 1.0 * k), .13 * k, .118 * k, "Hips", "2a2233"), ((0, .01, 1.06 * k), .128 * k, .116 * k, "Hips", "2a2233")], n=8)
        for z in (1.16, 1.24, 1.32):
            m.box((0, -.13 * k, z * k), (.022, .016, .022), "Chest", "b48a45")
        m.box((.03, .135 * k, 1.28 * k), (.15, .03, .16), "Chest", BLOOD, rot=(0, 25, 0), taper=(.6, 1))
        rows = [(1.02, .13, .12), (.9, .2, .18), (.7, .28, .25), (.48, .36, .32), (.28, .42, .38), (.13, .46, .42), (.07, .47, .43)]
        return [skirt(m, k, rows, lambda r, c: LACE if r == 5 else DRESS_D if c % 2 else DRESS, 16)]
    m, _ = body(.93, build, (0, 0, .15), {
        "Hips": (0, 0, (1, 0, .25)), "Chest": (10, -2, (1, 0, -.1)), "Neck": (26, -12, (1, 0, 0)), "Head": (34, -8, (1, -.2, .35)),
        "LeftUpperArm": (38, None, (1, 0, .2)), "LeftLowerArm": (12, None, UP), "LeftHand": (4, None, UP),
        "RightUpperArm": (112, None, UP), "RightLowerArm": (64, None, UP), "RightHand": (80, None, UP),
        "LeftUpperLeg": (158, None, (1, 0, .3)), "LeftLowerLeg": (192, None, (1, 0, .3)), "LeftFoot": (165, 0, (-.2, 1, .4)),
        "RightUpperLeg": (128, None, (1, 0, .5)), "RightLowerLeg": (196, None, (1, 0, .5)), "RightFoot": (160, 0, (0, 1, .6))})
    # xale de três pontas, com a barra clara
    spread(m, [[(-.12, .86), (-.2, .9)], [(-.14, .6), (-.46, .78)], [(-.14, .34), (-.62, .62)], [(-.18, .24), (-.72, .56)]], SHAWL, "8f6a48", 6)
    return m, blood((-.12, .5, .42, .3, 70), (.3, .74, .17, .12, 30))


def operario():
    """De bruços, um braço à frente, boina caída e martelo perto da mão."""
    SHIRT, VEST, BRACE, PANTS = "a59a86", "4b4a3c", "5b3b28", "54463a"
    SKIN, SHADE, HAIR = "ab8f7d", "7d665b", "2c2320"

    def build(m, j, k):
        torso(m, k, SHIRT, lambda a: VEST if min(a, 360 - a) > 30 else SHIRT, 1.1, 1.05, 1.08)
        arms(m, k, j, SHIRT, SKIN, puff=1.08, rolled=True)
        legs(m, k, j, PANTS, "3d2c24", "1b171b", high=True, patch="6b5a45")
        head(m, k, SKIN, SHADE, HAIR, "curto")
        m.tube([((0, .01, .97), .172, .13, "Hips", BRACE), ((0, .01, 1.02), .172, .134, "Hips", BRACE)], n=8)
        for s in (1, -1):
            m.box((s * .055, .143, 1.22), (.032, .018, .4), "Chest", BRACE, rot=(-3, s * 14, 0))
        m.box((0, .122, 1.455), (.15, .05, .05), "Chest", "8a2f2c", rot=(10, 0, 0))
        m.box((-.05, .15, 1.27), (.13, .03, .1), "Chest", BLOOD, rot=(0, -30, 0), taper=(.7, 1))
        m.box((.05, .152, 1.16), (.12, .024, .03), "Spine", BLOOD, rot=(0, -30, 0))
    m, _ = body(1.0, build, (0, 0, .13), {
        "Hips": (0, 0, DOWN), "Chest": (-5, 1, DOWN), "Neck": (-10, -8, DOWN), "Head": (-16, -6, (1, 0, -.35)),
        "RightUpperArm": (34, None, UP), "RightLowerArm": (8, None, UP), "RightHand": (-6, None, UP),
        "LeftUpperArm": (-104, None, UP), "LeftLowerArm": (-30, None, UP), "LeftHand": (-20, None, UP),
        "LeftUpperLeg": (-122, None, (-.5, 0, -1)), "LeftLowerLeg": (-196, None, (-1, 0, -.4)), "LeftFoot": (-150, -2, (.3, .8, .5)),
        "RightUpperLeg": (172, None, DOWN), "RightLowerLeg": (178, None, DOWN), "RightFoot": (168, -3, (0, .1, 1))})
    with Turned(m, (.5, .7, 0), (14, 8, 30)):
        m.tube([((0, 0, 0), .11, .12, "x", "5d5548"), ((0, 0, .035), .145, .155, "x", "5d5548"), ((0, 0, .07), .07, .08, "x", "6d6455")], n=8)
        m.box((0, -.14, .012), (.13, .09, .016), "x", "3a332c")
    with Turned(m, (.12, 1.32, 0), (90, 0, 62)):
        m.tube([((0, 0, 0), .017, .02, "x", "6b4a2e"), ((0, 0, .36), .015, .018, "x", "6b4a2e")], n=5)
        m.box((0, 0, .37), (.05, .16, .055), "x", "6a7080")
    return m, blood((.12, .36, .46, .3, 65), (-.34, .1, .18, .13, 10))


def criada():
    """De costas, avental branco manchado, touca e a cesta de pão virada."""
    DRESS, APRON, APRON_D = "6a3a3f", "cbc3b2", "a59c8c"
    SKIN, SHADE, HAIR = "c2a796", "8f766a", "8a6234"

    def build(m, j, k):
        torso(m, k, APRON, lambda a: APRON if min(a, 360 - a) < 48 else DRESS, .94, .98, .84)
        arms(m, k, j, DRESS, SKIN, puff=1.2, rolled=True)
        legs(m, k, j, "8f887d", "3a2a24", "1b171b", hidden=True)
        head(m, k, SKIN, SHADE, HAIR, "coque")
        # touca
        z = 1.56
        m.tube([((0, .03 * k, (z + .15) * k), .093 * k, .1 * k, "Head", APRON_D), ((0, .035 * k, (z + .19) * k), .1 * k, .105 * k, "Head", APRON),
                ((0, .045 * k, (z + .25) * k), .06 * k, .07 * k, "Head", APRON)], n=8)
        m.tube([((0, .01, 1.0 * k), .135 * k, .122 * k, "Hips", APRON_D), ((0, .01, 1.05 * k), .133 * k, .12 * k, "Hips", APRON_D)], n=8)
        m.box((.02, -.135 * k, 1.17 * k), (.12, .024, .15), "Spine", BLOOD, rot=(0, 20, 0), taper=(.7, 1))
        rows = [(1.02, .13, .12), (.9, .19, .17), (.7, .25, .22), (.48, .32, .28), (.3, .36, .32), (.2, .38, .34)]

        def color(r, c):
            if c < 3 or c > 12:
                return BLOOD if (r, c) in ((0, 1), (1, 1), (1, 0)) else APRON_D if c % 2 else APRON
            return DRESS if c % 2 else "552c33"
        return [skirt(m, k, rows, color, 16)]
    m, _ = body(.92, build, (0, 0, .13), {
        "Hips": (0, 0, UP), "Chest": (-8, 1, (.15, 0, 1)), "Neck": (-20, -6, UP), "Head": (-34, -6, (-.9, 0, .7)),
        "LeftUpperArm": (24, None, DOWN), "LeftLowerArm": (-16, None, DOWN), "LeftHand": (-20, None, DOWN), "LeftMiddleProximal": (-20, 25, DOWN),
        "RightUpperArm": (-96, None, DOWN), "RightLowerArm": (-62, None, DOWN), "RightHand": (-50, None, DOWN), "RightMiddleProximal": (-45, 25, DOWN),
        "LeftUpperLeg": (150, None, (.5, 0, 1)), "LeftLowerLeg": (208, None, (.9, 0, .6)), "LeftFoot": (170, 12, (.4, .8, .5)),
        "RightUpperLeg": (188, None, (-.3, 0, 1)), "RightLowerLeg": (178, None, (-.4, 0, 1)), "RightFoot": (-140, 44, (0, 1, .3))})
    with Turned(m, (-.95, .5, 0), (78, 0, 70)):
        m.tube([((0, 0, 0), .12, .1, "x", "7a5632"), ((0, 0, .08), .16, .13, "x", "8f6a3f"), ((0, 0, .15), .18, .15, "x", "7a5632"), ((0, 0, .17), .18, .15, "x", "3b281b")], n=9)
        for a, b in ((-1, -.5), (-.5, .5), (.5, 1)):
            p = [(.17 * t, 0, .17 + .2 * math.sqrt(1 - t * t)) for t in (a, b)]
            m.tube([(p[0], .014, .014, "x", "7a5632"), (p[1], .014, .014, "x", "7a5632")], axis="x", n=4)
    for x, y, t in ((-.72, .78, 30), (-.98, .9, -25)):
        m.tube([((x, y - .1, .03), .025, .02, "x", "a8743f"), ((x, y - .04, .04), .05, .035, "x", "b88549"),
                ((x + t * .0006, y + .05, .04), .05, .035, "x", "b88549"), ((x + t * .001, y + .11, .03), .025, .02, "x", "a8743f")], axis="y", n=6)
    for x, y in ((-.6, .98), (-.8, 1.06), (-1.18, .72)):
        m.tube([((x, y, .012), .022, .022, "x", "8a2f2c"), ((x, y, .045), .042, .042, "x", "a23a33"), ((x, y, .082), .02, .02, "x", "8a2f2c")], n=6)
    return m, blood((.12, .14, .42, .34, 40), (.4, -.12, .16, .2, 0))


def velho():
    """Encolhido de lado, capote remendado, barba branca e o lampião apagado."""
    COAT, COAT_D, PATCH = "5a5548", "444036", "7a6a48"
    PANTS, SHOE, SKIN, SHADE, WHITE = "3c3a42", "3a2c25", "b59d8e", "86706a", "b9b6b4"

    def build(m, j, k):
        torso(m, k, COAT_D, lambda a: COAT_D if min(a, 360 - a) < 22 else COAT, 1.04, 1.1, 1.1)
        arms(m, k, j, COAT, SKIN, COAT_D)
        legs(m, k, j, PANTS, SHOE, "1b171b")
        head(m, k, SKIN, SHADE, WHITE, "calvo", beard=WHITE)
        m.tube([((0, .012, 1.4 * k), .115 * k, .1 * k, "Chest", "7c4a33"), ((0, .01, 1.47 * k), .1 * k, .092 * k, "Neck", "7c4a33")], n=8)
        m.box((-.13 * k, .09 * k, 1.28 * k), (.1, .05, .11), "Chest", PATCH, rot=(0, 10, 50))
        m.box((.04, .142 * k, 1.16 * k), (.13, .03, .16), "Spine", BLOOD, rot=(0, -24, 0), taper=(.7, 1))
        m.box((-.05, .14 * k, 1.27 * k), (.12, .026, .035), "Chest", BLOOD, rot=(0, -24, 0))
        rows = [(1.0, .17, .135), (.88, .2, .17), (.72, .24, .21), (.56, .28, .24), (.42, .3, .27)]
        return [skirt(m, k, rows, lambda r, c: PATCH if (r, c) in ((1, 9), (2, 9)) else COAT_D if r == 3 or c in (0, 11) else COAT, 12, 16)]
    m, _ = body(.95, build, (0, 0, .155), {
        "Hips": (-8, 0, (-1, 0, .1)), "Spine": (-14, 0, (-1, 0, 0)), "Chest": (-24, -2, (-1, 0, -.1)), "Neck": (-44, -10, (-1, -1, 0)), "Head": (-54, -8, (-1, -1, .15)),
        "RightUpperArm": (-120, None, (-.6, 0, 1)), "RightLowerArm": (-62, None, UP), "RightHand": (-60, None, UP),
        "LeftUpperArm": (-132, 12, (-.5, 0, 1)), "LeftLowerArm": (-98, None, UP), "LeftHand": (-90, None, UP),
        "RightUpperLeg": (-108, None, (-1, 0, .2)), "RightLowerLeg": (-206, None, (-1, .3, .1)), "RightFoot": (-160, 0, (.1, 1, .3)),
        "LeftUpperLeg": (-92, 6, (-1, 1, .4)), "LeftLowerLeg": (-190, None, (-1, .3, .3)), "LeftFoot": (-150, 0, (0, 1, .4))})
    with Turned(m, (-1.02, .62, 0), (84, 0, -40)):
        m.box((0, 0, .015), (.15, .15, .03), "x", "2c2a30")
        m.box((0, 0, .11), (.11, .11, .16), "x", "6b6a5c")
        for x in (-.06, .06):
            for y in (-.06, .06):
                m.box((x, y, .11), (.016, .016, .18), "x", "2c2a30")
        m.box((0, 0, .215), (.15, .15, .05), "x", "2c2a30", taper=(.5, .5))
        m.tube([((-.05, 0, .27), .01, .01, "x", "2c2a30"), ((.05, 0, .27), .01, .01, "x", "2c2a30")], axis="x", n=4)
    return m, blood((.16, .36, .36, .42, 20), (.42, .02, .15, .18, 40))


def guarda():
    """Sentado contra uma parede em Y = 0, barretina ao lado. A frente é Y-."""
    COAT, RED, WHITE, BRASS = "34466a", "8a2f2c", "c9c3b6", "b48a45"
    PANTS, BOOT, SKIN, SHADE, HAIR = "8f8a84", "211b20", "b39b8c", "84706a", "4a3020"

    def build(m, j, k):
        torso(m, k, COAT, lambda a: RED if min(a, 360 - a) < 22 else COAT, 1.06)
        arms(m, k, j, COAT, SKIN, RED, glove=WHITE)
        legs(m, k, j, PANTS, BOOT, "15121a", high=True)
        head(m, k, SKIN, SHADE, HAIR, "curto", blood=True)
        m.tube([((0, .012, 1.44), .09, .082, "Chest", RED), ((0, .01, 1.5), .078, .076, "Neck", RED)], n=8)
        m.box((0, -.145, 1.23), (.05, .018, .46), "Chest", WHITE, rot=(0, 30, 0))
        m.box((0, -.15, 1.23), (.05, .018, .46), "Chest", WHITE, rot=(0, -30, 0))
        m.box((0, -.162, 1.23), (.06, .014, .06), "Chest", BRASS)
        m.tube([((0, .005, .965), .165, .13, "Hips", WHITE), ((0, .005, 1.01), .165, .13, "Hips", WHITE)], n=8)
        m.box((0, -.13, .99), (.07, .02, .055), "Hips", BRASS)
        for s in (1, -1):
            L = side(s)
            m.box((s * .17, .015, 1.505), (.13, .12, .025), L + "Shoulder", BRASS, rot=(0, s * 12, 0))
            for dy in (-.045, 0, .045):
                m.box((s * .24, .015 + dy, 1.48), (.025, .03, .05), L + "Shoulder", BRASS)
            for z in (1.1, 1.2, 1.3):
                m.box((s * .07, -.138, z), (.02, .016, .02), "Chest", BRASS)
        m.box((-.06, -.15, 1.1), (.15, .022, .13), "Spine", BLOOD, rot=(0, 20, 0), taper=(.7, 1))
        rows = [(.98, .165, .125), (.86, .2, .165), (.74, .22, .19), (.64, .235, .2)]
        return [skirt(m, k, rows, lambda r, c: RED if r == 2 else COAT, 10, 48)]
    m, _ = body(1.0, build, (0, -.3, .12), {
        "Hips": (0, 62, (0, -1, .5)), "Spine": (0, 70, (0, -1, .3)), "Chest": (10, 82, (.05, -1, 0)), "Neck": (170, 66, (.1, -1, -.4)), "Head": (150, 48, (.3, -1, -.8)),
        "LeftUpperArm": (128, None, UP), "LeftLowerArm": (160, None, DOWN), "LeftHand": (170, None, DOWN), "LeftMiddleProximal": (175, 20, DOWN),
        "RightUpperArm": (-142, -50, (-1, 0, .6)), "RightLowerArm": (152, -16, (0, -.3, 1)), "RightHand": (140, -20, (0, -.3, 1)),
        "LeftUpperLeg": (160, None, (.3, 0, 1)), "LeftLowerLeg": (166, None, (.4, 0, 1)), "LeftFoot": (150, 55, (0, 1, .6)),
        "RightUpperLeg": (-166, 34, (-.3, -.3, 1)), "RightLowerLeg": (-172, None, (-.3, -.4, 1)), "RightFoot": (-165, 4, UP)})
    with Turned(m, (-.72, -.62, 0), (82, 0, -28)):
        m.tube([((0, 0, 0), .115, .125, "x", "1d1a22"), ((0, 0, .03), .115, .125, "x", "26222c"), ((0, 0, .19), .13, .14, "x", "1d1a22"), ((0, 0, .215), .13, .14, "x", "1d1a22")], n=9)
        m.box((0, -.14, .005), (.16, .09, .014), "x", "15121a")
        m.box((0, -.135, .11), (.07, .02, .08), "x", BRASS)
        m.box((0, -.125, .25), (.03, .03, .09), "x", RED, taper=(1.5, 1.5))
    return m, blood((.05, -.42, .44, .36, 0), (-.28, -.78, .17, .13, 20))


PEOPLE = (cavalheiro, dama, operario, criada, velho, guarda)


def main():
    reset()
    os.makedirs(OUT, exist_ok=True)
    made = {}
    for person in PEOPLE:
        m, pool = person()
        made[person.__name__] = (m.build("Corpo"), pool.build("Sangue"))
    save_atlas(os.path.join(OUT, "cores_corpos.png"))
    for name, obs in made.items():
        for ob in obs:
            ob.data.calc_loop_triangles()
            ob.name = "Corpo" if ob is obs[0] else "Sangue"
        export(obs, os.path.join(OUT, name + ".glb"))
        print(f"{name:12} {sum(len(ob.data.loop_triangles) for ob in obs)} triângulos")
        for ob in obs:
            ob.name = name


if __name__ == "__main__":
    main()
