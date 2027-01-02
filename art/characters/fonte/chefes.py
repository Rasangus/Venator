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


def main():
    reset()
    import bpy
    # A ordem fixa a paleta: personagem novo entra no fim.
    made = {"ghoul_cavaleiro": cavaleiro(), "espada": (espada(),)}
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
