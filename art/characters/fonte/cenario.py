"""Gera as figuras e os panos do cenário: mortos sob lençóis, camas, armaduras de enfeite, enforcados, santos de pedra.
Um .glb de cada em art/props/, com paleta própria (cores_cenario.png).
Uso: pip install bpy && python cenario.py

Os lençóis caem sobre a figura de verdade: a altura dela é medida por cima e o pano a cobre como uma tenda."""
import math
import os
import random
import sys

import bpy  # noqa: F401  carrega o mathutils
from mathutils import Vector
from mathutils.bvhtree import BVHTree

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import corpos  # noqa: E402
from corpos import DOWN, UP, arms, body, joints, lay, legs, slab, torso  # noqa: E402
from lowpoly import Mesh, export, humanoid, mix, reset, save_atlas, side  # noqa: E402
from personagens import boot, hand  # noqa: E402

OUT = os.path.join(os.path.dirname(os.path.dirname(HERE)), "props")
LINEN, LINEN_L, LINEN_D = "a3adb8", "d4d7da", "64748a"
BLOOD, BLOOD_D = "571119", "350b12"
SKIN, SHADE = "9a938f", "736c70"
TICKING, TICKING_D = "8a8478", "6b665e"


# ---------- panos ----------

def heights(m, step=.045):
    """Altura da malha vista de cima, por amostras: {(i, j): z}."""
    tree = BVHTree.FromPolygons([tuple(v) for v in m.verts], m.faces)
    out = {}
    for i in range(-20, 21):
        for j in range(-30, 31):
            hit = tree.ray_cast(Vector((i * step, j * step, 5)), DOWN)[0]
            if hit:
                out[(i, j)] = hit.z
    # um terço mais alto que o real: na imagem reduzida, o relevo de verdade sumiria
    return [(i * step, j * step, z * 1.35) for (i, j), z in out.items()]


def tent(points, slope):
    """Altura do pano apoiado nos pontos, descendo `slope` metros por metro."""
    def at(x, y):
        return max([0.0] + [z - slope * max(0.0, math.hypot(x - a, y - b) - .035) for a, b, z in points])
    return at


def lay_cloth(m, grid, paint, under, move):
    """Pano deitado, com avesso logo abaixo; nas abas que caem, o avesso fica do lado da cama."""
    rows, cols = len(grid), len(grid[0])
    top, low = [], []
    for row in grid:
        line = []
        for c, (p, _) in enumerate(row):
            near = row[max(c - 1, 0)][0], row[min(c + 1, cols - 1)][0]
            drop = abs(near[1].z - near[0].z) > abs(near[1].x - near[0].x)
            line.append(p + Vector((-.012 if p.x > 0 else .012, 0, 0) if drop else (0, 0, -.012)))
        top.append([m.vert(p + Vector((move, 0, 0)), "x") for p, _ in row])
        low.append([m.vert(p + Vector((move, 0, 0)), "x") for p in line])
    for r in range(rows - 1):
        for c in range(cols - 1):
            m.face((top[r][c], top[r][c + 1], top[r + 1][c + 1], top[r + 1][c]), paint(r, c))
            m.face((low[r][c], low[r + 1][c], low[r + 1][c + 1], low[r][c + 1]), under)
    edge = [(0, c) for c in range(cols)] + [(r, cols - 1) for r in range(1, rows)] + [(rows - 1, c) for c in range(cols - 2, -1, -1)] + [(r, 0) for r in range(rows - 2, 0, -1)]
    for a, b in zip(edge, edge[1:] + edge[:1]):
        m.face((top[a[0]][a[1]], low[a[0]][a[1]], low[b[0]][b[1]], top[b[0]][b[1]]), under)


def drape(m, z0, half, ys, over, height, stain=None, hang=(1, 1), seed=1, cols=9, color=(LINEN, LINEN_L, LINEN_D), ripple=.012, skew=0.0, move=0.0, plain=False):
    """Lençol sobre um tampo de altura z0 e meia largura `half`, entre as linhas ys[0] e ys[1].
    `over` é quanto cai de cada lado; `hang` o multiplica à esquerda e à direita."""
    rng = random.Random(seed)
    n = max(4, round(abs(ys[1] - ys[0]) / .125))
    grid = []
    for r in range(n + 1):
        y = ys[0] + (ys[1] - ys[0]) * r / n
        row = []
        edge = rng.uniform(-.03, .03)
        for s, k in ((-1, hang[0]),):
            if k:
                for f in (1, .45):
                    row.append((Vector((s * (half + .035 + (.03 if r % 2 else 0) * f), y + edge * f, z0 - over * k * f * (1 + (rng.uniform(-.16, .16) if f == 1 else 0)))), "x"))
        for c in range(cols + 1):
            x = -half + 2 * half * c / cols
            inside = 0 < c < cols
            jx = rng.uniform(-.018, .018) if inside else 0
            z = height(x + jx, y)
            z = max(z + .016, .016 + (ripple if (r + c) % 2 else 0))
            row.append((Vector((x + jx + skew * (y - ys[0]), y + (rng.uniform(-.02, .02) if 0 < r < n else edge), z0 + z)), "x"))
        for s, k in ((1, hang[1]),):
            if k:
                for f in (.45, 1):
                    row.append((Vector((s * (half + .035 + (.03 if r % 2 else 0) * f), y + edge * f, z0 - over * k * f * (1 + (rng.uniform(-.16, .16) if f == 1 else 0)))), "x"))
        grid.append(row)

    def paint(r, c):
        p = sum((grid[a][b][0] for a, b in ((r, c), (r + 1, c), (r, c + 1), (r + 1, c + 1))), Vector()) / 4
        for x, y, rad in stain or ():
            d = math.hypot(p.x - x, (p.y - y)) + (.05 if (r * 7 + c * 3) % 4 == 0 else 0)
            if d < rad * .6:
                return BLOOD_D
            if d < rad:
                return BLOOD
        # o relevo também vai na cor: claro no alto do corpo, escuro onde o pano encosta no tampo
        rise = p.z - z0
        flap = abs(p.x) > half
        return color[2] if flap and (r % 2) else color[1] if rise > .17 else color[0] if rise > .05 or flap or plain else color[2]
    lay_cloth(m, grid, paint, color[2], move)


def pillow(m, c, size, color=LINEN_L, shade=LINEN, turn=0.0, dent=.3):
    """Travesseiro: borda fina, miolo alto e a marca da cabeça."""
    a0 = math.radians(turn)
    nx, ny = 6, 4
    top, low = [], []
    for j in range(ny + 1):
        for i in range(nx + 1):
            u, v = 2 * i / nx - 1, 2 * j / ny - 1
            round_ = max(0.0, (1 - u * u) * (1 - v * v)) ** .45
            x, y = u * size[0] / 2 * (1 - .07 * abs(v)), v * size[1] / 2 * (1 - .07 * abs(u))
            hollow = 1 - dent * max(0, 1 - (u * u + v * v) * 2)
            p = Vector((x * math.cos(a0) - y * math.sin(a0), x * math.sin(a0) + y * math.cos(a0), 0)) + Vector(c)
            top.append(m.vert(p + UP * size[2] * (.25 + .75 * round_ * hollow), "x"))
            low.append(m.vert(p + UP * size[2] * .2 * (1 - round_), "x"))
    at = lambda i, j: j * (nx + 1) + i
    for j in range(ny):
        for i in range(nx):
            q = (at(i, j), at(i + 1, j), at(i + 1, j + 1), at(i, j + 1))
            m.face([top[k] for k in q], shade if (i + j) % 3 == 0 else color)
            m.face([low[k] for k in reversed(q)], shade)
    ring = [at(i, 0) for i in range(nx)] + [at(nx, j) for j in range(ny)] + [at(i, ny) for i in range(nx, 0, -1)] + [at(0, j) for j in range(ny, 0, -1)]
    for a, b in zip(ring, ring[1:] + ring[:1]):
        m.face((low[a], low[b], top[b], top[a]), shade)


def mattress(m, half, length, z0, z1):
    """Colchão de palha: cantos moles, meio afundado."""
    rows = []
    n = 8
    for i in range(n + 1):
        y = -length / 2 + length * i / n
        e = .05 if i in (0, n) else 0
        rows.append(((0, y, (z0 + z1) / 2 - (.02 if 2 < i < 7 else 0)), half - e, (z1 - z0) / 2 - e * .6, "x", TICKING if i % 2 else TICKING_D))
    m.tube(rows, axis="y", n=8, square=.5)


# ---------- mortos cobertos ----------

def corpse(pose, k=1.0, shirt="8d8a84"):
    """Um morto de camisola, no chão, com a cabeça em Y+."""
    def build(m, j, k):
        torso(m, k, shirt, lambda a: shirt)
        arms(m, k, j, shirt, SKIN)
        x = j["hip"][0]
        for s in (1, -1):
            L = side(s)
            m.tube([((s * x, 0, .95 * k), .09, .1, "Hips", SKIN), ((s * x, 0, .8 * k), .085, .095, L + "UpperLeg", SKIN), ((s * (x + .02), -.01, .5 * k), .06, .068, mix(L + "UpperLeg", L + "LowerLeg", .5), SKIN),
                    ((s * (x + .025), .01, .32 * k), .058, .068, L + "LowerLeg", SKIN), ((s * (x + .03), .02, .1 * k), .036, .044, L + "LowerLeg", SKIN)], n=6)
            # pé descalço
            m.tube([((s * (x + .03), .06, .035), .032, .034, L + "Foot", SKIN), ((s * (x + .03), .01, .065), .04, .058, L + "Foot", SKIN),
                    ((s * (x + .035), -.12, .035), .05, .032, L + "Foot", SKIN), ((s * (x + .037), -.19, .025), .046, .022, L + "Foot", SHADE)], axis="y", n=6)
        corpos.head(m, k, SKIN, SHADE, "4a3e3a", "curto")
    return body(k, build, (0, -.05, .12), pose)[0]


LYING = {"Hips": (0, 0, UP), "Chest": (0, 2, UP), "Neck": (0, 2, UP), "Head": (4, 0, (.15, 0, 1)),
         "LeftUpperArm": (168, None, UP), "LeftLowerArm": (176, None, UP), "LeftHand": (178, None, UP),
         "RightUpperArm": (-168, None, UP), "RightLowerArm": (-176, None, UP), "RightHand": (-178, None, UP),
         "LeftUpperLeg": (176, None, UP), "LeftLowerLeg": (178, None, UP), "LeftFoot": (160, 62, (.2, 1, 0)),
         "RightUpperLeg": (-176, None, UP), "RightLowerLeg": (-178, None, UP), "RightFoot": (-155, 58, (-.2, 1, 0))}
CROSSED = {"LeftUpperArm": (160, None, UP), "LeftLowerArm": (-108, 22, UP), "LeftHand": (-92, 0, UP),
           "RightUpperArm": (-160, None, UP), "RightLowerArm": (112, 24, UP), "RightHand": (96, 2, UP)}
BENT = {"LeftUpperLeg": (158, 40, (.3, 0, 1)), "LeftLowerLeg": (176, -44, (.2, 0, 1)), "LeftFoot": (172, 0, UP)}


def shown(m, keep):
    """Só as faces que o pano deixa à vista."""
    picked = [(f, c) for f, c in zip(m.faces, m.colors) if all(keep(m.verts[i]) for i in f)]
    used = sorted({i for f, _ in picked for i in f})
    at = {old: new for new, old in enumerate(used)}
    out = Mesh()
    for i in used:
        out.vert(m.verts[i], "x")
    for f, c in picked:
        out.face([at[i] for i in f], c)
    return out


def merge(m, other, lift=0.0):
    base = len(m.verts)
    for v in other.verts:
        m.vert(v + UP * lift, "x")
    for f, c in zip(other.faces, other.colors):
        m.face([i + base for i in f], c)


def covered(pose, z0, half, over, ys, stain, seed, feet=True, hang=(1, 1), slope=2.6):
    """O morto sob o lençol. Com `feet`, os pés ficam de fora, com a etiqueta do necrotério."""
    figure = corpse({**LYING, **pose})
    m = Mesh()
    drape(m, z0, half, ys, over, tent(heights(figure), slope), stain, hang, seed, 13, ripple=.006)
    if feet:
        merge(m, shown(figure, lambda v: v.y < ys[0] + .14), z0)
        toe = min((v for v in figure.verts if v.x > 0 and v.y < -.8), key=lambda v: -v.z)
        m.box((toe.x + .02, toe.y - .045, z0 + toe.z - .07), (.07, .006, .1), "x", "b9986f", rot=(-8, 14, 0))
        m.box((toe.x + .01, toe.y - .02, z0 + toe.z - .015), (.008, .05, .008), "x", "94704f")
    return m


def hanging_arm(m, x, y, z):
    """Braço caído para fora da mesa, com a manga da camisola."""
    a = Mesh()
    a.tube([((-.14, 0, .05), .05, .05, "x", SKIN), ((0, 0, .03), .046, .046, "x", SKIN), ((.05, 0, -.03), .042, .042, "x", SKIN)], axis="x", n=6)
    a.tube([((.045, 0, .02), .044, .044, "x", SKIN), ((.06, .0, -.14), .046, .046, "x", SKIN), ((.07, .01, -.3), .03, .034, "x", SKIN), ((.07, .01, -.34), .03, .03, "x", SHADE)], n=6)
    h = Mesh()
    hand(h, 1, (0, 0, 0), 1.0, SKIN)
    for v in h.verts:
        v.x, v.z = v.z * .9 + .07, -v.x - .33
    merge(a, h)
    for v in a.verts:
        v += Vector((x, y, z))
    merge(m, a)
    m.tube([((x + .075, y + .012, z - .2), .012, .034, "x", BLOOD), ((x + .088, y + .012, z - .42), .01, .016, "x", BLOOD)], n=4)


SLAB = dict(z0=.86, half=.44, over=.3)


def morto_a():
    """Pés de fora, com a etiqueta; sangue no peito."""
    return covered(CROSSED, ys=(-.62, .98), hang=(0, 0), stain=((.06, .36, .2), (-.1, .2, .1)), seed=3, **SLAB)


def morto_b():
    """Todo coberto, um joelho dobrado e um braço para fora."""
    m = covered(BENT, ys=(-1.06, 1.0), stain=((-.02, .7, .15), (.12, .56, .09)), seed=8, feet=False, **{**SLAB, "half": .55})
    hanging_arm(m, .58, .18, .84)
    return m


def morto_c():
    """Coberto até os pés, com um segundo pano fino sobre o rosto."""
    m = covered({}, ys=(-.68, .58), hang=(0, 0), stain=((.02, -.02, .17),), seed=14, **SLAB)
    figure = corpse({**LYING})
    drape(m, .875, .27, (.46, .98), .0, tent(heights(figure), 3), ((.0, .78, .07),), (0, 0), 4, 6, (LINEN_L, LINEN_L, LINEN))
    return m


BED = dict(z0=.585, half=.43, over=.2)


def leito_morto():
    """Morto na cama da enfermaria."""
    m = Mesh()
    mattress(m, .44, 1.94, .4, .59)
    merge(m, covered({**BENT, "Head": (-20, 0, (-.5, 0, 1))}, ys=(-.94, .95), stain=((.02, .28, .2), (.1, .06, .1)), seed=21, feet=False, **BED))
    return m


def leito_sujo():
    """Cama desfeita: o lençol embolado nos pés e a mancha no colchão."""
    m = Mesh()
    mattress(m, .44, 1.94, .4, .59)
    pillow(m, (.03, .73, .58), (.62, .36, .15), turn=7)
    slab(m, (.0, .12), (.25, .33), BLOOD, .0, BLOOD_D, 11, 5, 20)
    for v in m.verts[-22:]:
        v.z += .583
    humps = [(-.2, -.35, .11), (.1, -.42, .16), (.26, -.3, .08), (-.06, -.62, .1), (.2, -.72, .07), (-.28, -.7, .05)]
    drape(m, .585, .43, (-.95, -.16), .28, tent(humps, .75), ((.05, -.22, .11),), (1.5, .7), 6, 8, skew=.1, ripple=.03, plain=True)
    return m


def leito_arrumado():
    """Cama feita: cobertor verde, dobra do lençol e o travesseiro liso."""
    m = Mesh()
    mattress(m, .44, 1.94, .4, .59)
    pillow(m, (0, .73, .58), (.64, .38, .15), dent=.1)
    flat = lambda x, y: .012 + .03 * (1 - (x / .44) ** 2)
    drape(m, .585, .43, (-.96, .44), .17, flat, None, (1, 1), 2, 6, ("4b6157", "566d62", "3c4f47"), ripple=.004, plain=True)
    drape(m, .6, .44, (.28, .5), .13, flat, None, (1, 1), 5, 6, (LINEN_L, LINEN_L, LINEN), ripple=.006, plain=True)
    return m


def leito_caido():
    """Colchão e lençol escorridos da cama tombada. Origem no chão; a cama fica em X+."""
    m = Mesh()
    pillow(m, (-.85, .5, .0), (.6, .38, .15), turn=-30)
    folds = [(-.3, -.1, .2), (-.5, -.35, .13), (-.2, .2, .16), (-.7, .0, .09), (-.05, -.3, .28), (-.55, .35, .07)]
    drape(m, .0, .5, (-.62, .58), .0, tent(folds, .8), ((-.1, .1, .15),), (0, 0), 9, 9, ripple=.03, move=-.35, plain=True)
    return m


def colchao():
    m = Mesh()
    mattress(m, .44, 1.94, .4, .59)
    return m


def lencol_vazio():
    """Lençol puxado de um lado da laje vazia, com a mancha do corpo que saiu."""
    m = Mesh()
    slab(m, (-.08, .28), (.3, .42), BLOOD, .0, BLOOD_D, 13, 9, 8)
    for v in m.verts:
        v.z += .863
    humps = [(.3, -.5, .1), (.1, -.7, .07), (.38, -.15, .08), (.2, -.32, .12)]
    drape(m, .86, .55, (-.98, -.02), .55, tent(humps, .7), None, (0, 1.1), 12, 8, skew=.12, ripple=.025, plain=True)
    for v in m.verts[26:]:  # recolhido para a direita
        if v.x < -.2:
            v.x = -.2 + (v.x + .2) * .25
    return m


def mancha():
    """Mancha de sangue de 1 m, para pôr em qualquer tampo."""
    m = Mesh()
    slab(m, (0, 0), (.5, .5), BLOOD, .008, BLOOD_D, 15, 3, 0, .24)
    slab(m, (.5, .34), (.09, .07), BLOOD, .006, BLOOD_D, 7, 5)
    slab(m, (-.42, -.44), (.06, .05), BLOOD, .006, BLOOD_D, 6, 6)
    return m


def coberta_dossel():
    """Roupa de cama do dossel: colcha vinho até o chão e dois travesseiros."""
    m = Mesh()
    bumps = [(-.5, -.3, .1), (.35, .1, .13), (.1, -.7, .08), (.6, -.6, .09)]
    drape(m, 0, 1.1, (-1.36, .42), .25, tent(bumps, .35), None, (1, 1), 31, 10, ("5e1f2a", "6f2633", "43141e"), ripple=.014, plain=True)
    drape(m, .012, 1.11, (.28, .62), .17, lambda x, y: .03, None, (1, 1), 32, 10, (LINEN_L, LINEN_L, LINEN), ripple=.014, plain=True)
    for s in (1, -1):
        pillow(m, (s * .52, .98, .0), (.86, .5, .24), turn=s * 5)
    return m


def sacas():
    """Sacas de pano cheias, amarradas na boca."""
    m = Mesh()
    CLOTH, CLOTH_L, CLOTH_D, TIE = "9c8765", "b39b74", "7a6850", "50382a"
    for x, y, z, turn, tilt, s in ((-.5, 0, .0, 8, 0, 1), (.5, -.05, .0, -14, 0, .95), (.02, -.03, .4, 24, 4, .92), (.1, -.85, .0, 80, 0, 1.0)):
        sack = Mesh()
        sack.tube([((-.46, 0, .15), .1, .1, "x", CLOTH_D), ((-.4, 0, .2), .25, .19, "x", CLOTH), ((-.16, 0, .22), .31, .22, "x", CLOTH_L), ((.14, 0, .21), .31, .21, "x", CLOTH),
                   ((.36, 0, .19), .22, .17, "x", CLOTH_D), ((.45, 0, .18), .06, .06, "x", TIE), ((.49, 0, .18), .06, .06, "x", CLOTH_L), ((.58, 0, .2), .13, .1, "x", CLOTH)], axis="x", n=8)
        rng = random.Random(x)
        for v in sack.verts:
            v += Vector((0, rng.uniform(-.02, .02), rng.uniform(-.015, .015)))
            v.z = max(v.z, .0)
        a, b = math.radians(turn), math.radians(tilt)
        for v in sack.verts:
            v.x, v.z = v.x * math.cos(b) - v.z * math.sin(b), v.x * math.sin(b) + v.z * math.cos(b)
            v.x, v.y = (v.x * math.cos(a) - v.y * math.sin(a)) * s + x, (v.x * math.sin(a) + v.y * math.cos(a)) * s + y
            v.z = v.z * s + z
        merge(m, sack)
    return m


def pernil():
    """Peça de carne com osso, para a mesa da cozinha."""
    m = Mesh()
    FLESH, FLESH_L, FAT, BONE = "7a2a2c", "96403a", "b9986f", "cfc5ad"
    m.tube([((-.3, 0, .12), .08, .07, "x", FLESH), ((-.26, 0, .13), .17, .13, "x", lambda a: FAT if a < 180 else FLESH_L), ((-.08, 0, .15), .2, .15, "x", lambda a: FAT if 40 < a < 170 else FLESH),
            ((.12, 0, .12), .14, .11, "x", FLESH), ((.28, 0, .09), .07, .06, "x", FLESH_L), ((.33, 0, .085), .05, .045, "x", FLESH_L)], axis="x", n=8)
    m.tube([((.3, 0, .085), .025, .025, "x", BONE), ((.46, 0, .08), .022, .022, "x", BONE), ((.48, 0, .08), .045, .035, "x", BONE), ((.52, 0, .08), .035, .03, "x", BONE)], axis="x", n=5)
    return m


# ---------- armaduras ----------

STEEL, STEEL_L, STEEL_D, DARK, BRASS, WOOD = "707b93", "a0a9bc", "414a60", "14151c", "a8844a", "50382a"


def toward(a, b):
    d = Vector(b) - Vector(a)
    return math.degrees(math.atan2(d.x, d.y)), math.degrees(math.asin(d.z / d.length))


def reach(j, s, target, pole, k):
    """Direções do braço e do antebraço para o pulso chegar a `target`."""
    a = Vector((s * j["shoulder"][0], j["shoulder"][1], j["shoulder"][2]))
    t = Vector(target)
    l1, l2 = (Vector(j["elbow"]) - Vector(j["shoulder"])).length, (Vector(j["wrist"]) - Vector(j["elbow"])).length
    d = min((t - a).length, (l1 + l2) * .995)
    u = (t - a).normalized()
    near = (l1 * l1 - l2 * l2 + d * d) / (2 * d)
    out = Vector(pole)
    out = (out - u * out.dot(u)).normalized()
    elbow = a + u * near + out * math.sqrt(max(0, l1 * l1 - near * near))
    L = side(s)
    up = (0, -1, .2)
    return {L + "UpperArm": (*toward(a, elbow), up), L + "LowerArm": (*toward(elbow, a + u * d), up)}


def harness(pose_of, plume):
    """Arnês completo em pé, vazio por dentro. Frente em Y-."""
    k = 1.14
    j = joints(k, shoulder=.215, hip=.1)
    m = Mesh()
    plate = lambda a: STEEL_L if min(a, 360 - a) < 50 else STEEL
    t = lambda rows, n=8, **q: m.tube([((x * k, y * k, z * k), a * k, b * k, w, c) for (x, y, z), a, b, w, c in rows], n=n, **q)
    b = lambda c, size, w, color, **q: m.box(tuple(v * k for v in c), tuple(v * k for v in size), w, color, **q)
    # couraça com quilha, cintura estreita e saiote de lâminas
    t([((0, .01, .9), .15, .125, "Hips", DARK), ((0, .01, 1.02), .15, .125, "Hips", DARK), ((0, .01, 1.06), .145, .12, "Spine", STEEL),
       ((0, -.005, 1.2), .195, .165, "Chest", plate), ((0, 0, 1.32), .21, .17, "Chest", plate), ((0, .01, 1.42), .17, .135, "Chest", STEEL), ((0, .012, 1.47), .1, .095, "Chest", STEEL_D)])
    m.spike((0, -.1 * k, 1.2 * k), (0, -.205 * k, 1.17 * k), .12 * k, "Chest", STEEL_L, n=4, flat=1.6)
    for z, r, c in ((1.05, .168, BRASS), (1.0, .182, STEEL), (.945, .198, STEEL_L), (.89, .215, STEEL)):
        t([((0, .01, z - .05), r * 1.06, r * .86, "Hips", c), ((0, .01, z), r, r * .8, "Hips", c)])
    for s in (1, -1):
        b((s * .035, -.155, 1.3), (.014, .012, .2), "Chest", BRASS, rot=(0, s * 12, 0))
    # gorjal e elmo de viseira pontuda
    t([((0, .01, 1.44), .12, .11, "Chest", STEEL_L), ((0, .008, 1.53), .088, .09, "Neck", STEEL)])
    t([((0, 0, 1.53), .078, .09, "Head", STEEL_D), ((0, 0, 1.6), .094, .112, "Head", STEEL), ((0, .004, 1.69), .1, .118, "Head", STEEL_L), ((0, .012, 1.77), .08, .096, "Head", STEEL),
       ((0, .02, 1.82), .03, .036, "Head", STEEL_L)])
    m.spike((0, -.06 * k, 1.635 * k), (0, -.225 * k, 1.615 * k), .1 * k, "Head", STEEL_L, n=6, flat=.95)
    b((0, -.112, 1.697), (.15, .03, .016), "Head", DARK)
    for s in (1, -1):
        for i in range(3):
            b((s * .028, -.168 + i * .018, 1.625 - i * .018), (.012, .02, .012), "Head", DARK)
        m.tube([((s * .096 * k, .01 * k, 1.69 * k), .024 * k, .024 * k, "Head", BRASS), ((s * .112 * k, .01 * k, 1.69 * k), .02 * k, .02 * k, "Head", BRASS)], axis="x", n=6)
    if plume:
        for i in range(5):
            m.spike((0, (.0 + i * .022) * k, (1.8 - i * .006) * k), (0, (.07 + i * .05) * k, (1.98 - i * .045) * k), .032 * k, "Head", plume if i % 2 else corpos.BLOOD, n=4, flat=.5)
    x0, e0, w0, z0 = j["shoulder"][0] / k, j["elbow"][0] / k, j["wrist"][0] / k, 1.43
    for s in (1, -1):
        L = side(s)
        U, F = L + "UpperArm", L + "LowerArm"
        a = lambda rows, n=6: m.tube([((s * x * k, .015 * k, z0 * k), r * k, r * k * q, w, c) for x, r, q, w, c in rows], axis="x", n=n)
        a([(x0 - .05, .07, 1, L + "Shoulder", DARK), (x0 + .05, .066, 1, U, DARK), (x0 + .09, .066, 1, U, STEEL), (e0 - .05, .058, 1, U, STEEL_L), (e0 - .03, .05, 1, U, DARK),
           (e0 + .03, .05, 1, mix(U, F, .5), DARK), (e0 + .05, .06, 1, F, STEEL_L), (w0 - .05, .052, 1, F, STEEL)])
        # ombreira em três lâminas, cotoveleira e manopla de punho largo
        for x, r, c, w in ((x0 - .055, .125, STEEL_L, mix(L + "Shoulder", U, .35)), (x0 + .005, .115, STEEL, mix(L + "Shoulder", U, .7)), (x0 + .055, .1, STEEL_D, U)):
            a([(x, r * .85, .9, w, c), (x + .07, r, .95, w, c)], 8)
        a([(e0 - .035, .066, 1, U, STEEL_L), (e0, .078, 1, mix(U, F, .5), STEEL_L), (e0 + .035, .066, 1, F, STEEL_L)])
        m.spike((s * e0 * k, .07 * k, z0 * k), (s * e0 * k, .125 * k, z0 * k), .05 * k, mix(U, F, .5), BRASS, n=5)
        a([(w0 - .07, .082, 1, F, STEEL_L), (w0 - .005, .055, 1, F, STEEL)])
        hand(m, s, (j["wrist"][0], .015 * k, z0 * k), 1.35 * k, STEEL_D)
        h, n = j["hip"][0] / k, j["knee"][0] / k
        K = mix(L + "UpperLeg", L + "LowerLeg", .5)
        t([((s * h, .01, .92), .09, .105, "Hips", DARK), ((s * h, .005, .84), .096, .108, L + "UpperLeg", plate), ((s * (n - .004), -.005, .58), .076, .086, L + "UpperLeg", STEEL),
           ((s * n, -.012, .5), .062, .07, K, DARK), ((s * (n + .003), 0, .44), .07, .078, L + "LowerLeg", STEEL_L), ((s * (n + .006), .012, .32), .076, .086, L + "LowerLeg", plate),
           ((s * (n + .01), .018, .12), .052, .062, L + "LowerLeg", STEEL), ((s * (n + .01), .02, .08), .058, .075, L + "Foot", STEEL_D)], n=6)
        t([((s * n, -.01, .46), .078, .09, K, STEEL_L), ((s * n, -.014, .51), .086, .1, K, STEEL_L), ((s * n, -.01, .56), .078, .09, K, STEEL_L)], n=6)
        m.spike((s * n * k, -.08 * k, .51 * k), (s * n * k, -.145 * k, .515 * k), .045 * k, K, BRASS, n=5)
        boot(m, s, (j["ankle"][0], .02 * k, 0), .33 * k, .11 * k, STEEL, STEEL_D)
    hip = Vector(j["hips"])
    pose = {"Hips": (0, 90, (0, -1, 0)), "Head": (0, 88, (0, -1, 0)), "LeftUpperLeg": (90, -87, (0, -1, 0)), "RightUpperLeg": (-90, -87, (0, -1, 0)),
            "LeftLowerLeg": (90, -89, (0, -1, 0)), "RightLowerLeg": (-90, -89, (0, -1, 0)), "LeftFoot": (168, -6, UP), "RightFoot": (192, -6, UP), **pose_of(j, k)}
    lay(m, humanoid(j), hip, pose)
    return m, k


def armadura_espada():
    """As duas mãos no pomo da espada, ponta no pedestal."""
    grip = (0, -.33, 1.1)

    def pose(j, k):
        out = {}
        for s in (1, -1):
            L = side(s)
            wrist = (s * .125, grip[1] + .1, grip[2] + .17 + .015 * s)
            out |= reach(j, s, wrist, (s * 1, .15, -.3), k)
            out[L + "Hand"] = (*toward(wrist, (0, grip[1] - .01, grip[2] + .13)), (0, -.3, 1))
            out[L + "MiddleProximal"] = (180 - s * 60, -70, (0, -1, .2))
        return out
    m, k = harness(pose, None)
    x, y, z = grip
    m.tube([((x, y, .02), .006, .004, "x", STEEL_L), ((x, y, .14), .036, .012, "x", STEEL_L), ((x, y, .9), .05, .014, "x", STEEL_L)], n=4)
    m.box((x, y, .92), (.34, .045, .04), "x", BRASS, taper=(.92, .8))
    m.tube([((x, y, .93), .02, .02, "x", WOOD), ((x, y, 1.13), .018, .018, "x", WOOD)], n=6)
    m.tube([((x, y, 1.12), .025, .025, "x", BRASS), ((x, y, 1.16), .042, .036, "x", BRASS), ((x, y, 1.2), .022, .022, "x", BRASS)], n=6)
    return m


def armadura_alabarda():
    """Alabarda na mão direita, a esquerda no quadril, penacho vinho."""
    at = Vector((-.44, -.2, 0))

    def pose(j, k):
        out = reach(j, -1, (at.x + .035, at.y + .08, 1.24), (-1, .3, -.5), k)
        out |= reach(j, 1, (.3, -.06, 1.1), (1, .5, .1), k)
        out["RightHand"] = (196, 4, (-1, 0, .1))
        out["RightMiddleProximal"] = (110, 0, (-.2, -1, 0))
        out["LeftHand"] = (-150, -30, (.3, -1, .3))
        return out
    m, k = harness(pose, "7d2230")
    x, y = at.x, at.y
    m.tube([((x, y, .0), .022, .022, "x", STEEL_D), ((x, y, .1), .022, .022, "x", WOOD), ((x, y, 2.2), .02, .02, "x", WOOD)], n=6)
    m.tube([((x, y, 2.1), .03, .03, "x", STEEL_D), ((x, y, 2.42), .026, .026, "x", STEEL_D)], n=6)
    m.tube([((x, y, 2.4), .03, .014, "x", STEEL_L), ((x, y, 2.5), .042, .016, "x", STEEL_L), ((x, y, 2.86), .004, .003, "x", STEEL_L)], n=4)
    # lâmina em meia-lua, para fora, e o gancho do outro lado
    grid = []
    for z, w in ((2.12, .25), (2.18, .22), (2.27, .19), (2.36, .22), (2.43, .27)):
        grid.append([((x - .02, y, 2.2 + (z - 2.27) * .6), "x"), ((x - w * .55, y, 2.24 + (z - 2.27) * .8), "x"), ((x - w - .02, y, z), "x")])
    m.sheet(grid, lambda r, c: STEEL_L if c else STEEL, STEEL, .016, center=(x, y + 1))
    m.spike((x + .01, y, 2.28), (x + .2, y, 2.2), .045, "x", STEEL, n=4, flat=.5)
    return m


# ---------- enforcados ----------

def hanged(shirt, trousers, vest, shoe, sack, tilt, twist):
    """Pendurado pelo pescoço. Origem no laço; a corda sobe daqui."""
    def build(m, j, k):
        torso(m, k, shirt, lambda a: shirt if min(a, 360 - a) < 24 else vest)
        arms(m, k, j, shirt, SKIN, puff=1.1)
        legs(m, k, j, trousers, shoe, "1b171b")
        if sack:
            m.tube([((0, 0, 1.49), .1, .1, "Head", "7a6850"), ((0, 0, 1.55), .075, .08, "Head", "50382a"), ((0, 0, 1.6), .105, .12, "Head", "9c8765"), ((0, .005, 1.72), .108, .122, "Head", "8c7859"),
                    ((0, .01, 1.8), .08, .09, "Head", "9c8765"), ((0, .01, 1.83), .03, .035, "Head", "8c7859")], n=8)
        else:
            corpos.head(m, k, "8f8a90", "655f6a", "35241e", "curto")
        m.tube([((0, .01, .97), .16, .122, "Hips", "3a2b26"), ((0, .01, 1.01), .158, .12, "Hips", "3a2b26")], n=8)
        m.box((-.05, -.13, 1.2), (.13, .022, .2), "Chest", BLOOD, rot=(0, 20, 0), taper=(.5, 1))
    a = twist
    m, place = body(1.0, build, (0, 0, 3), {
        "Hips": (0, 90, (0, -1, 0)), "Chest": (180, 86, (0, -1, 0)), "Neck": (180 + tilt, 74, (0, -1, .2)), "Head": (150 + tilt, 46, (.2, -1, -.7)),
        "LeftUpperArm": (110, -80, UP), "LeftLowerArm": (176, -80, (.6, -.5, 0)), "LeftHand": (180, -84, (1, -.2, 0)), "LeftMiddleProximal": (200, -70, (1, 0, 0)),
        "RightUpperArm": (-106, -82, UP), "RightLowerArm": (-172, -78, (-.6, -.5, 0)), "RightHand": (180, -82, (-1, -.2, 0)), "RightMiddleProximal": (160, -66, (-1, 0, 0)),
        "LeftUpperLeg": (172, -86 + a, (0, -1, 0)), "LeftLowerLeg": (0, -84, (0, -1, 0)), "LeftFoot": (172, -62, (0, -1, 1)),
        "RightUpperLeg": (190, -84, (0, -1, 0)), "RightLowerLeg": (0, -78 + a, (0, -1, 0)), "RightFoot": (190, -66, (0, -1, 1))})
    neck = place["Neck"]
    for v in m.verts:
        v -= neck + Vector((0, .02, .07))
    ROPE, ROPE_D = "b39b74", "7a6850"
    m.tube([((0, 0, -.045), .078, .084, "x", ROPE_D), ((0, 0, .0), .082, .088, "x", ROPE), ((0, 0, .03), .07, .076, "x", ROPE_D)], n=8)
    m.tube([((0, .09, .0), .026, .026, "x", ROPE_D), ((0, .07, .14), .03, .03, "x", ROPE), ((0, .02, .26), .018, .018, "x", ROPE_D), ((0, 0, .4), .016, .016, "x", ROPE)], n=5)
    return m


def enforcado_a():
    return hanged("9a917f", "453c38", "4a3a30", "2c2220", False, 24, 0)


def enforcado_b():
    return hanged("6e6a66", "39404e", "59453a", "2c2220", True, -14, 8)


# ---------- santos de pedra ----------

STONE, STONE_L, STONE_D, GILT = "5c6473", "747d8b", "434a58", "94733f"


def saint(bishop):
    """Santo da ponte, sobre pedestal moldurado. Frente em Y-; 4,7 m com o pedestal."""
    m = Mesh()
    ring = lambda z, r, c: ((0, 0, z), r, r, "x", c)
    m.tube([ring(0, 1.1, STONE_D), ring(.24, 1.1, STONE), ring(.34, .95, STONE_D), ring(.42, .9, STONE), ring(1.62, .84, STONE_D), ring(1.72, .95, STONE), ring(1.84, 1.06, STONE_L),
            ring(2.0, 1.06, STONE), ring(2.08, .84, STONE_D), ring(2.18, .8, STONE_D)], n=4, turn=.5)
    for s in ((0, -1), (1, 0), (-1, 0)):
        m.box((s[0] * .625, s[1] * .625, 1.02), (.06 if s[0] else .78, .06 if s[1] else .78, .84), "x", STONE_L)
    n = 14
    rows = ((2.16, .46, .4, 0), (2.4, .41, .35, 0), (2.9, .33, .27, -.01), (3.2, .27, .22, -.01), (3.34, .27, .215, 0), (3.6, .33, .23, .01), (3.8, .33, .2, .02), (3.9, .2, .15, .02), (3.95, .1, .1, .02))
    loops = []
    for i, (z, a, b, cy) in enumerate(rows):
        fold = .1 * max(0, 1 - i / 4.5)
        loops.append([m.vert((a * (1 + (fold if k % 2 else -fold)) * math.sin(math.tau * k / n), cy - b * (1 + (fold if k % 2 else -fold)) * math.cos(math.tau * k / n), z), "x") for k in range(n)])
    for i in range(len(loops) - 1):
        for k in range(n):
            q = (k + 1) % n
            m.face((loops[i][k], loops[i][q], loops[i + 1][q], loops[i + 1][k]), STONE_L if k % 2 and i < 4 else STONE)
    m.face(loops[0], STONE_D)
    m.face(loops[-1], STONE)
    # manto aberto na frente, com dobras
    grid = []
    for i, (z, a, b) in enumerate(((3.92, .2, .16), (3.78, .4, .25), (3.4, .42, .3), (2.9, .47, .36), (2.45, .53, .42), (2.2, .57, .46))):
        line = []
        for c in range(13):
            t = math.radians(52 + (360 - 104) * c / 12)
            f = 1 + (.05 if c % 2 else -.05) * min(1, i / 2)
            line.append(((a * f * math.sin(t), .03 - b * f * math.cos(t), z), "x"))
        grid.append(line)
    m.sheet(grid, lambda r, c: STONE_L if c % 2 else STONE, STONE_D, .03)
    # estola e cordão
    for s in (1, -1):
        m.box((s * .09, -.25, 3.05), (.09, .05, 1.25), "x", STONE_L, rot=(4, s * 3, 0))
    # braços: o direito segura a haste, o esquerdo junta um livro ao peito
    def limb(points, r, color=STONE):
        for a, b in zip(points, points[1:]):
            a, b = Vector(a), Vector(b)
            d = (b - a).normalized()
            u = d.cross(UP).normalized()
            v = d.cross(u)
            ra, rb = r[points.index(tuple(a))] if tuple(a) in points else r[0], r[-1]
            p = [[m.vert(c + (u * math.cos(math.tau * k / 6) + v * math.sin(math.tau * k / 6)) * q, "x") for k in range(6)] for c, q in ((a - d * .02, ra), (b + d * .02, rb))]
            for k in range(6):
                q = (k + 1) % 6
                m.face((p[0][k], p[0][q], p[1][q], p[1][k]), color if k % 2 else STONE_L)
            m.face(list(reversed(p[0])), color)
            m.face(p[1], color)
    limb([(-.34, .02, 3.74), (-.5, -.1, 3.36)], [.12, .11])
    limb([(-.5, -.1, 3.36), (-.44, -.42, 3.5)], [.12, .15])
    m.box((-.44, -.47, 3.52), (.1, .12, .12), "x", STONE_L, rot=(0, 0, 12), taper=(.8, .8))
    limb([(.34, .02, 3.74), (.48, -.14, 3.34)], [.12, .11])
    limb([(.48, -.14, 3.34), (.16, -.36, 3.42)], [.12, .14])
    m.box((.1, -.37, 3.45), (.12, .1, .12), "x", STONE_L, taper=(.8, .8))
    m.box((.1, -.33, 3.52), (.3, .1, .4), "x", STONE_D, rot=(10, 8, 0))
    m.box((.1, -.325, 3.52), (.27, .08, .42), "x", STONE_L, rot=(10, 8, 0))
    # cabeça curvada, barba, olhos fundos
    m.tube([((0, .0, 3.9), .085, .085, "x", STONE_D), ((0, -.02, 4.0), .08, .085, "x", STONE_D)], n=6)
    m.tube([((0, -.07, 3.97), .06, .07, "x", STONE), ((0, -.055, 4.04), .1, .12, "x", STONE_L), ((0, -.04, 4.14), .115, .14, "x", STONE_L), ((0, -.02, 4.24), .112, .135, "x", STONE), ((0, -.01, 4.31), .07, .085, "x", STONE)], n=8)
    m.box((0, -.185, 4.11), (.035, .05, .08), "x", STONE_L, taper=(.6, .4))
    m.spike((0, -.13, 4.03), (0, -.2, 3.78), .1, "x", STONE, n=6)
    for s in (1, -1):
        m.box((s * .048, -.168, 4.155), (.055, .02, .03), "x", "272c38")
        m.box((s * .048, -.178, 4.185), (.07, .03, .018), "x", STONE_L, rot=(0, s * 10, 0))
        m.box((s * .115, .0, 4.1), (.05, .16, .26), "x", STONE, taper=(.8, 1))
    x, y = -.45, -.52
    if bishop:
        # mitra e báculo
        m.tube([((0, -.015, 4.25), .13, .15, "x", GILT), ((0, -.01, 4.3), .135, .155, "x", STONE_L), ((0, .0, 4.46), .15, .12, "x", STONE_L), ((0, .01, 4.68), .03, .05, "x", STONE)], n=8)
        m.box((0, -.15, 4.4), (.035, .03, .24), "x", GILT, rot=(-14, 0, 0))
        m.tube([((x, y, 2.18), .03, .03, "x", GILT), ((x, y, 4.3), .028, .028, "x", GILT)], n=6)
        last = Vector((x, y, 4.3))
        for i in range(9):
            a = math.radians(180 - i * 42)
            r = .17 * (1 - i * .075)
            p = Vector((x + .17 + r * math.cos(a), y, 4.32 + r * math.sin(a) * 1.1))
            d = p - last
            m.box((last + p) / 2, (.035, .035, d.length + .03), "x", GILT, rot=(0, math.degrees(math.atan2(d.x, d.z)), 0))
            last = p
    else:
        # resplendor e cruz alta
        for i in range(12):
            a, b = math.tau * i / 12, math.tau * (i + 1) / 12
            p, q = Vector((.24 * math.cos(a), .1, 4.2 + .24 * math.sin(a))), Vector((.24 * math.cos(b), .1, 4.2 + .24 * math.sin(b)))
            d = q - p
            m.box((p + q) / 2, (.03, .03, d.length + .02), "x", GILT, rot=(0, math.degrees(math.atan2(d.x, d.z)), 0))
        m.tube([((x, y, 2.18), .036, .036, "x", GILT), ((x, y, 4.75), .034, .034, "x", GILT)], n=4)
        m.box((x, y, 4.42), (.56, .065, .065), "x", GILT)
        for dx, dz in ((-.28, 0), (.28, 0), (0, .35)):
            m.box((x + dx, y, 4.42 + dz), (.09, .08, .09), "x", GILT, rot=(0, 45, 0))
    return m


def santo():
    return saint(False)


def bispo():
    return saint(True)


PIECES = (morto_a, morto_b, morto_c, leito_morto, leito_sujo, leito_arrumado, leito_caido, colchao, lencol_vazio, mancha, coberta_dossel, sacas, pernil,
          armadura_espada, armadura_alabarda, enforcado_a, enforcado_b, santo, bispo)


def main():
    reset()
    os.makedirs(OUT, exist_ok=True)
    made = {piece.__name__: piece().build(piece.__name__) for piece in PIECES}
    save_atlas(os.path.join(OUT, "cores_cenario.png"))
    for name, ob in made.items():
        ob.data.calc_loop_triangles()
        export((ob,), os.path.join(OUT, name + ".glb"))
        print(f"{name:18} {len(ob.data.loop_triangles)} triângulos")


if __name__ == "__main__":
    main()
