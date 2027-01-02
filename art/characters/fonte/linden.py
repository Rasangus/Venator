"""Gera Van Der Linden, o chefe da cidade, e a besta de mão dele, com paleta própria (cores_linden.png).
É um ghoul doméstico com a roupa de caçador de Matteo em branco e vermelho.
Uso: pip install bpy && python linden.py"""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import personagens as base  # noqa: E402
from lowpoly import Mesh, export, humanoid, make_armature, mix, reset, save_atlas, side  # noqa: E402

OUT = os.path.dirname(HERE)
WHITE, WHITE_D, WHITE_DD = "ebebf7", "b8bacb", "7e8296"
RED, RED_D, LINING = "8e1024", "6a0f1b", "4a0c18"
LEATHER, BELT, BRASS, SOLE = "3a2b26", "5a3a28", "c9a25a", "1b171b"
STEEL, STEEL_L, WOOD, WOOD_D = "8592a0", "d5dde0", "5a3222", "35201a"


def linden():
    base.SKIN, base.SKIN_D, base.SKIN_L = "a39db4", "77718c", "c0bbc9"
    j = dict(hips=(0, 0, 1.0), spine=(0, 0, 1.12), chest=(0, .01, 1.3), neck=(0, .02, 1.56), head=(0, 0, 1.63),
             top=(0, 0, 1.86), clav=(.04, .01, 1.5), shoulder=(.2, .015, 1.5), elbow=(.43, .025, 1.5),
             wrist=(.66, .015, 1.5), knuckle=(.77, .015, 1.5), tip=(.89, .015, 1.48), hip=(.1, 0, .97),
             knee=(.125, -.012, .53), ankle=(.14, .02, .1), ball=(.14, -.12, .03), toe=(.14, -.2, .03))
    top, mid, low = 1.1, .74, .36
    jaw = [("Jaw", "Head", (0, -.01, 1.65), (0, -.11, 1.61))]
    bones = humanoid(j, jaw + base.skirt_bones("Coat", "Hips", top, mid, low, (.2, .28, .36)))

    # cabeça do ghoul no corpo de Matteo: a máscara e a aba deixam só os olhos à vista
    m = Mesh()
    base.ghoul_head(m)
    for i, v in enumerate(m.verts):
        m.verts[i] = type(v)((v.x, v.y - .01, v.z - .1))

    # colete vermelho com botões, camisa branca por baixo
    vest = lambda a: RED if min(a, 360 - a) < 75 else WHITE_D
    m.tube([((0, 0, .93), .14, .108, "Hips", RED_D), ((0, 0, 1.06), .155, .118, "Hips", vest), ((0, 0, 1.16), .142, .112, "Spine", vest),
            ((0, 0, 1.32), .18, .135, "Chest", vest), ((0, .01, 1.45), .185, .125, "Chest", WHITE), ((0, .02, 1.53), .1, .085, "Chest", WHITE),
            ((0, .015, 1.58), .068, .066, mix("Chest", "Neck", .6), WHITE_D)], n=8)
    for z in (1.14, 1.21, 1.28):
        for s in (1, -1):
            m.box((s * .035, -.116 - (z - 1.14) * .1, z), (.02, .016, .02), "Spine" if z < 1.25 else "Chest", BRASS)
    m.tube([((0, 0, 1.045), .176, .136, "Hips", LEATHER), ((0, 0, 1.115), .174, .134, "Hips", LEATHER)], n=8)
    m.box((0, -.14, 1.08), (.09, .025, .08), "Hips", BRASS)
    m.box((0, -.15, 1.08), (.046, .02, .04), "Hips", RED_D)
    # bandoleira com virotes atravessada no peito
    m.box((0, -.155, 1.31), (.062, .026, .46), "Chest", LEATHER, rot=(-3, 31, 0))
    for i in range(5):
        k = (i - 2) * .078
        x, z = k * .515, 1.31 + k * .857
        m.box((x, -.178, z), (.022, .022, .12), "Chest", WOOD, rot=(0, 110, 0))
        m.box((x - .066, -.178, z + .024), (.03, .032, .036), "Chest", STEEL_L, rot=(0, 110, 0), taper=(.4, .4))
        m.box((x + .062, -.178, z - .022), (.046, .014, .04), "Chest", WHITE, rot=(0, 110, 0))

    def skirt(z):
        return lambda t: base.skirt_weight("Coat", t, z, top, mid, low, "Hips")

    def const(w):
        return lambda t: w
    # sobretudo branco, mais comprido que o de Matteo, com debrum e barra vermelhos e sangue seco embaixo
    rows = [(1.535, .11, .1, .02, 44, const("Chest")), (1.5, .185, .135, .018, 40, const("Chest")), (1.4, .215, .165, .01, 46, const("Chest")),
            (1.25, .2, .156, .005, 50, const(mix("Chest", "Spine", .5))), (1.1, .2, .153, 0, 46, const("Hips")), (.94, .25, .19, .005, 38, skirt(.94)),
            (.74, .3, .235, .01, 33, skirt(.74)), (.54, .345, .275, .015, 30, skirt(.54)), (.42, .375, .3, .02, 29, skirt(.42)), (.36, .385, .31, .02, 29, skirt(.36))]
    cols = 14

    def cloth(r, c):
        if r == 8 or c in (0, cols - 1):
            return RED
        if r == 7:
            return WHITE_D if c % 3 else WHITE_DD
        if r == 4:
            return WHITE_D
        return WHITE_D if c in (6, 7) else WHITE
    base.coat(m, rows, None, cols, cloth, LINING)
    # capa curta nos ombros, com barra vermelha: é a silhueta dele
    g = []
    for z, r in ((1.57, .12), (1.5, .225), (1.37, .275), (1.33, .285), (1.27, .29)):
        line = []
        for i in range(13):
            a = math.radians(48 + 22 * i)
            w = max(0, abs(math.sin(a)) - .5) * 1.2 * min(1, (1.57 - z) / .15)
            line.append(((r * math.sin(a), .025 - r * .78 * math.cos(a), z - (.03 if i % 2 and z < 1.3 else 0)),
                         {"Chest": 1 - w, ("Left" if math.sin(a) > 0 else "Right") + "UpperArm": w} if w > 0 else {"Chest": 1.0}))
        g.append(line)
    m.sheet(g, lambda r, c: RED if r == 3 or c in (0, 11) else WHITE_D if c % 3 == 2 else WHITE, LINING, .014)
    # gola alta
    grid = []
    for z, a, b in ((1.53, .115, .105), (1.6, .128, .118), (1.69, .165, .15)):
        grid.append([((a * math.sin(math.radians(t)), .03 - b * math.cos(math.radians(t)), z), "Chest") for t in range(65, 296, 23)])
    m.sheet(grid, WHITE, RED_D, .018)
    for s in (1, -1):
        L = side(s)
        UP, LO = L + "UpperArm", L + "LowerArm"
        sk = lambda a, z: base.skirt_weight("Coat", a if s > 0 else 360 - a, z, top, mid, low, "Hips")
        m.box((s * .125, -.14, 1.36), (.055, .03, .26), "Chest", RED, rot=(6, s * 16, s * 30), taper=(1.5, 1))
        m.box((s * .265, -.085, .8), (.045, .13, .07), sk(70, .85), RED, rot=(0, s * -12, s * 25))
        m.box((s * .22, .0, 1.03), (.07, .12, .12), "Hips", LEATHER)
        m.box((s * .238, .0, 1.07), (.06, .13, .04), "Hips", BELT)
        # mangas, com punho vermelho largo e luva
        m.tube([((s * .12, .015, 1.475), .085, .07, L + "Shoulder", WHITE), ((s * .19, .015, 1.497), .086, .08, mix(L + "Shoulder", UP, .6), WHITE),
                ((s * .28, .018, 1.5), .074, .072, UP, WHITE), ((s * .39, .023, 1.5), .062, .062, UP, WHITE_D),
                ((s * .43, .025, 1.5), .062, .062, mix(UP, LO, .5), WHITE_D), ((s * .48, .023, 1.5), .062, .062, LO, WHITE), ((s * .58, .018, 1.5), .06, .06, LO, WHITE)], axis="x", n=6)
        m.tube([((s * .5, .02, 1.5), .08, .08, LO, RED), ((s * .63, .016, 1.5), .094, .094, LO, RED), ((s * .645, .016, 1.5), .086, .086, LO, RED_D)], axis="x", n=6)
        m.box((s * .565, -.07, 1.5), (.03, .02, .03), LO, BRASS)
        m.tube([((s * .62, .015, 1.5), .045, .042, LO, LEATHER), ((s * .67, .015, 1.5), .036, .032, L + "Hand", LEATHER)], axis="x", n=6)
        base.hand(m, s, (.655, .015, 1.5), 1.2, LEATHER, claw="d6cdb4", claw_len=.045)
        # calça vermelho-escura e botas altas
        m.tube([((s * .085, 0, .99), .084, .1, "Hips", RED_D), ((s * .1, 0, .9), .086, .1, L + "UpperLeg", RED_D),
                ((s * .12, -.01, .6), .064, .074, L + "UpperLeg", RED_D), ((s * .125, -.012, .53), .06, .07, mix(L + "UpperLeg", L + "LowerLeg", .5), RED_D),
                ((s * .128, -.005, .46), .06, .07, L + "LowerLeg", RED_D), ((s * .133, .005, .38), .06, .066, L + "LowerLeg", RED_D)], n=6)
        m.tube([((s * .13, .0, .47), .082, .092, L + "LowerLeg", BELT), ((s * .131, .002, .41), .076, .086, L + "LowerLeg", LEATHER), ((s * .137, .012, .2), .058, .068, L + "LowerLeg", LEATHER),
                ((s * .14, .015, .09), .058, .078, L + "Foot", LEATHER)], n=6)
        for z in (.32, .2):
            m.tube([((s * .135, .007, z), .073, .082, L + "LowerLeg", BELT), ((s * .135, .007, z + .026), .073, .082, L + "LowerLeg", BELT)], n=6)
            m.box((s * .205, -.02, z + .013), (.016, .03, .034), L + "LowerLeg", BRASS)
        base.boot(m, s, (.14, .02, 0), .31, .115, LEATHER, SOLE)
        # cabelo ralo e comprido, caindo pela gola
        m.spike((s * .075, .05, 1.76), (s * .13, .02, 1.48), .05, mix("Head", "Chest", .3), "85808a", n=4, flat=.5)
    m.spike((0, .09, 1.76), (0, .17, 1.5), .07, mix("Head", "Chest", .3), "85808a", n=4, flat=.5)
    # aljava nas costas
    m.tube([((-.12, .24, 1.0), .05, .05, "Chest", LEATHER), ((.1, .24, 1.47), .066, .066, "Chest", LEATHER), ((.114, .24, 1.5), .074, .074, "Chest", RED)], n=6)
    for dx, dz in ((-.035, .0), (.01, .03), (.045, -.02)):
        m.box((.135 + dx, .24 + dz, 1.57), (.02, .02, .18), "Chest", WOOD, rot=(0, 26, 0))
        m.box((.17 + dx, .24 + dz, 1.65), (.055, .055, .07), "Chest", WHITE if dx else RED, rot=(0, 26, 0))

    # chapéu de aba larga, maior e mais pontudo que o de Matteo, com fita e pluma vermelhas
    m.tube([((0, .008, 1.8), .104, .122, "Head", RED), ((0, .01, 1.845), .106, .124, "Head", WHITE), ((0, .02, 1.95), .09, .104, "Head", WHITE),
            ((0, .04, 2.01), .05, .062, "Head", WHITE_D), ((0, .05, 2.02), .03, .035, "Head", WHITE_D)], n=10)
    brim = []
    for k, (rx, ry) in enumerate(((.09, .105), (.18, .2), (.265, .275))):
        line = []
        for i in range(17):
            t = math.radians(180 + 360 * i / 16)
            x, y = math.sin(t), -math.cos(t)
            up = (0, .0, .04)[k] * abs(x) + (0, .012, .03)[k] * max(0, -y)
            line.append(((x * rx, .008 + y * ry * (.78 if y < 0 else 1), 1.806 + up - (0, .006, .02)[k] * max(0, y)), "Head"))
        brim.append(line)
    m.sheet(brim, lambda r, k: RED if r == 1 else WHITE, LINING, .012, center=(0, 0))
    m.spike((.1, .03, 1.83), (.2, .25, 2.04), .05, "Head", RED, n=4, flat=.35)
    m.spike((.1, .05, 1.84), (.24, .31, 1.93), .04, "Head", RED_D, n=4, flat=.35)
    # bandana, do nariz ao peito
    m.tube([((0, -.04, 1.575), .066, .088, "Head", RED_D), ((0, -.034, 1.62), .088, .112, "Head", RED), ((0, -.024, 1.68), .094, .122, "Head", RED),
            ((0, -.018, 1.708), .092, .118, "Head", RED)], n=8)
    m.box((0, -.145, 1.7), (.05, .03, .035), "Head", RED, taper=(.6, .6))
    m.spike((0, -.1, 1.61), (0, -.17, 1.45), .1, mix("Head", "Chest", .35), RED, n=4, flat=.5)
    m.box((0, .115, 1.69), (.05, .035, .04), "Head", RED_D)
    for s in (1, -1):
        m.box((s * .035, .145, 1.62), (.04, .014, .13), "Head", RED, rot=(14, s * -16, 0), taper=(.6, 1))

    k = 1.14
    m.verts = [v * k for v in m.verts]
    j = {name: tuple(c * k for c in at) for name, at in j.items()}
    bones = [(n, p, tuple(c * k for c in h), tuple(c * k for c in t)) for n, p, h, t in bones]
    arm = make_armature("Linden", bones)
    m.scale_head(j["head"], 1.16)
    ob = m.build("LindenMalha", arm)
    stance = {"Spine": (7, 0, 0), "Chest": (9, 0, 0), "Head": (-12, 0, 0), "LeftShoulder": (0, 6, -4), "LeftUpperArm": (-16, 62, 0), "LeftLowerArm": (0, 0, -48),
              "LeftUpperLeg": (-15, -7, 0), "LeftLowerLeg": (23, 0, 0), "LeftFoot": (-8, 7, 0), "LeftMiddleProximal": (0, 90, 0), "RightMiddleProximal": (0, -90, 0)}
    base.ghoul_anims(arm, ob, stance, sway=.5, speed=.8)
    return arm, ob


def besta():
    """Besta de mão. Empunhadura na origem, tiro para Z+, corda em cima (Y+) e lâmina embaixo."""
    m = Mesh()
    m.box((0, -.05, -.03), (.042, .15, .055), "x", WOOD_D, rot=(18, 0, 0))
    m.box((0, .045, .13), (.055, .06, .5), "x", WOOD)
    m.box((0, .078, .17), (.024, .014, .4), "x", BRASS)
    m.box((0, .05, -.13), (.07, .075, .06), "x", BRASS, taper=(.8, .8))
    m.box((0, .05, .37), (.085, .085, .06), "x", RED)
    m.box((0, -.03, .06), (.02, .05, .02), "x", BRASS)
    for s in (1, -1):
        pts = ((0, .38), (.13, .39), (.24, .33), (.31, .23))
        for i, ((x0, z0), (x1, z1)) in enumerate(zip(pts, pts[1:])):
            a = math.degrees(math.atan2(z1 - z0, x1 - x0))
            m.box((s * (x0 + x1) / 2, .06, (z0 + z1) / 2), (math.hypot(x1 - x0, z1 - z0) + .025, .046 - i * .007, .052 - i * .008), "x", STEEL if i else STEEL_L, rot=(0, -s * a, 0))
        m.box((s * .155, .085, .14), (math.hypot(.31, .18), .014, .014), "x", WHITE, rot=(0, -s * 30, 0))
    # lâmina curta e curva
    pts = [(.12, -.012, .03), (.3, -.03, .036), (.46, -.035, .03), (.62, -.005, .003)]
    for (z0, y0, h0), (z1, y1, h1) in zip(pts, pts[1:]):
        for lo, hi, c in ((-1, 0, STEEL_L), (0, 1, STEEL)):
            ids = [m.vert((x, y + t * h, z), "x") for z, y, h in ((z0, y0, h0), (z1, y1, h1)) for x, t in
                   ((-.004 if lo < 0 else -.011, lo), (.004 if lo < 0 else .011, lo), (.011, hi), (-.011, hi))]
            for f in ((0, 1, 2, 3), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
                m.face([ids[i] for i in f], c)
    return m.build("BestaLinden")


def main():
    reset()
    import bpy
    made = {"linden": linden(), "besta_linden": (besta(),)}
    save_atlas(os.path.join(OUT, "cores_linden.png"))
    for name, obs in made.items():
        export(obs, os.path.join(OUT, name + ".glb"))
        mesh = obs[-1].data
        mesh.calc_loop_triangles()
        print(f"{name:18} {len(mesh.loop_triangles)} triângulos")
    bpy.data.images["cores"].pack()
    made["besta_linden"][0].location.x = 2
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "linden.blend"), compress=True)


if __name__ == "__main__":
    main()
