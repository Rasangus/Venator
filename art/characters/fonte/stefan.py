"""Gera Stefan, tenente da guarda, antes de virar lobisomem: stefan.glb, com paleta própria (cores_stefan.png).
Faz também lobisomem_farda.glb: o lobisomem com os restos da farda dele.
Uso: pip install bpy && python stefan.py
Medidas tiradas da imagem de referência de Ramon; mãos, botas, abas e ciclos vêm de personagens.py."""
import math
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from anims import gait, idle  # noqa: E402
from lowpoly import (Mesh, animate, export, humanoid, make_armature, mix, reset,  # noqa: E402
                     save_atlas, side)
from personagens import boot, coat, hand, lobisomem, skirt_bones, skirt_weight, spring_skirt  # noqa: E402

OUT = os.path.dirname(HERE)
SIZE = 1.04  # mais alto e largo que Matteo


def stefan():
    COAT, COAT_L, TRIM, LINING = "2d1e1a", "37251f", "1b1a1c", "120e10"
    VEST, VEST_L, NAVY, PANTS, PANTS_L = "1b1d22", "4a4d55", "161c36", "181e38", "222a4a"
    BELT, STEEL, BRASS, BOOT, BOOT_L, SOLE = "3a261b", "9aa0a4", "a87c3a", "2c1c16", "3a261d", "171213"
    SKIN, SHADE, GREY, BROW, EYE = "cda286", "a87a62", "73726f", "3c3432", "1a1a22"
    j = dict(hips=(0, 0, 1.0), spine=(0, 0, 1.12), chest=(0, .01, 1.3), neck=(0, .02, 1.56), head=(0, 0, 1.63),
             top=(0, 0, 1.86), clav=(.04, .01, 1.5), shoulder=(.215, .015, 1.5), elbow=(.44, .025, 1.5),
             wrist=(.655, .015, 1.5), knuckle=(.765, .015, 1.5), tip=(.875, .015, 1.48), hip=(.1, 0, .97),
             knee=(.125, -.012, .53), ankle=(.14, .02, .1), ball=(.14, -.12, .03), toe=(.14, -.2, .03))
    top, mid, low = 1.1, .76, .42
    m = Mesh()

    # tronco: colete fechado de gola alta
    m.tube([((0, 0, .93), .15, .115, "Hips", PANTS), ((0, 0, 1.06), .17, .125, "Hips", VEST),
            ((0, 0, 1.16), .168, .124, "Spine", VEST), ((0, 0, 1.32), .2, .145, "Chest", VEST),
            ((0, .01, 1.45), .2, .132, "Chest", VEST), ((0, .02, 1.53), .105, .09, "Chest", VEST),
            ((0, .015, 1.58), .07, .068, mix("Chest", "Neck", .6), VEST)], n=8)
    for z in (1.17, 1.24, 1.31, 1.38, 1.45):
        m.box((0, -.128 - (.018 if z > 1.25 else 0), z), (.022, .018, .022), "Chest" if z > 1.25 else "Spine", VEST_L)
    m.tube([((0, 0, 1.045), .187, .141, "Hips", BELT), ((0, 0, 1.11), .187, .141, "Hips", BELT)], n=8)
    m.box((0, -.145, 1.078), (.1, .025, .09), "Hips", STEEL)
    m.box((0, -.155, 1.078), (.056, .02, .046), "Hips", BELT)
    # gola azul e pescoço
    m.tube([((0, .012, 1.54), .088, .084, "Neck", NAVY), ((0, .008, 1.625), .074, .074, "Neck", NAVY)], n=8)
    m.box((0, -.07, 1.585), (.03, .03, .08), "Neck", SHADE, taper=(1.8, 1))
    m.tube([((0, .01, 1.58), .06, .062, "Neck", SHADE), ((0, .005, 1.67), .06, .066, "Head", SHADE)], n=6)

    # cabeça raspada, queixo quadrado
    m.tube([((0, -.03, 1.612), .052, .055, "Head", SKIN), ((0, -.014, 1.645), .077, .085, "Head", SKIN),
            ((0, 0, 1.695), .084, .096, "Head", SKIN), ((0, .004, 1.75), .086, .102, "Head", SKIN),
            ((0, .008, 1.797), .083, .1, "Head", SKIN), ((0, .01, 1.838), .063, .078, "Head", "d8b096"),
            ((0, .01, 1.857), .03, .038, "Head", "d8b096")], n=8)
    m.box((0, -.108, 1.716), (.03, .042, .062), "Head", SKIN, taper=(.55, .4))
    # bigode em ferradura: farto no meio e descendo até o queixo
    m.box((0, -.112, 1.679), (.1, .042, .032), "Head", GREY, taper=(.6, .6))
    for s in (1, -1):
        m.box((s * .047, -.1, 1.65), (.026, .036, .066), "Head", GREY, rot=(0, s * 8, 0), taper=(1.1, 1))
        m.box((s * .036, -.098, 1.774), (.058, .028, .018), "Head", BROW, rot=(0, s * -16, 0))
        m.box((s * .036, -.097, 1.75), (.03, .012, .014), "Head", EYE)
        m.box((s * .086, .012, 1.728), (.02, .036, .056), "Head", SHADE)

    # casaco aberto, comprido e largo embaixo
    def skirt(z):
        return lambda t: skirt_weight("Coat", t, z, top, mid, low, "Hips")

    def const(w):
        return lambda t: w
    rows = [(1.535, .115, .1, .02, 42, const("Chest")), (1.5, .195, .14, .018, 36, const("Chest")),
            (1.4, .23, .172, .01, 38, const("Chest")), (1.25, .22, .165, .005, 38, const(mix("Chest", "Spine", .5))),
            (1.1, .215, .162, 0, 36, const("Hips")), (.94, .255, .195, .005, 33, skirt(.94)), (.76, .3, .235, .01, 30, skirt(.76)),
            (.58, .345, .275, .015, 28, skirt(.58)), (.45, .375, .3, .02, 27, skirt(.45)), (.38, .385, .31, .02, 27, skirt(.38))]
    cols = 12
    coat(m, rows, None, cols, lambda r, c: TRIM if r == 8 or c in (0, cols - 1) else COAT, LINING)
    # capa curta dos ombros: cai por cima das costas e do peito
    grid = []
    for z, a, b in ((1.56, .105, .095), (1.515, .2, .155), (1.4, .262, .205), (1.24, .285, .235)):
        line = []
        for k in range(13):
            t = 46 + (360 - 92) * k / 12
            x, y = math.sin(math.radians(t)), -math.cos(math.radians(t))
            # sob o braço ela se recolhe; a parte de cima do ombro é da manga
            line.append(((a * x, .015 + b * y, z + (.03 if k % 2 and z < 1.3 else 0)), "Chest"))
        grid.append(line)
    m.sheet(grid, lambda r, c: COAT_L, LINING, .02)
    # gola larga, dobrada para fora
    grid = []
    for z, a, b in ((1.545, .135, .125), (1.625, .108, .1), (1.6, .15, .14), (1.55, .175, .16)):
        grid.append([((a * math.sin(math.radians(t)), .025 - b * math.cos(math.radians(t)), z), "Chest") for t in range(50, 311, 26)])
    m.sheet(grid, TRIM, TRIM, .014)

    for s in (1, -1):
        L, sk = side(s), lambda a, z, s=s: skirt_weight("Coat", a if s > 0 else 360 - a, z, top, mid, low, "Hips")
        # lapela, bolso e dragona
        m.box((s * .125, -.155, 1.42), (.085, .03, .24), "Chest", TRIM, rot=(6, s * 18, s * 26), taper=(1.5, 1))
        m.box((s * .218, -.08, 1.06), (.05, .13, .06), "Hips", TRIM, rot=(0, 0, s * 20))
        # manga: ombro coberto pela capa, punho largo com botão
        sleeve = COAT
        m.tube([((s * .12, .015, 1.475), .09, .075, L + "Shoulder", sleeve), ((s * .2, .015, 1.497), .092, .086, mix(L + "Shoulder", L + "UpperArm", .6), sleeve),
                ((s * .28, .018, 1.5), .082, .08, L + "UpperArm", sleeve), ((s * .4, .023, 1.5), .074, .074, L + "UpperArm", sleeve),
                ((s * .44, .025, 1.5), .074, .074, mix(L + "UpperArm", L + "LowerArm", .5), sleeve),
                ((s * .48, .023, 1.5), .073, .073, L + "LowerArm", sleeve), ((s * .57, .018, 1.5), .07, .07, L + "LowerArm", sleeve)], axis="x", n=6)
        m.tube([((s * .09, .015, 1.5), .105, .088, L + "Shoulder", COAT_L), ((s * .2, .015, 1.507), .118, .105, mix(L + "Shoulder", L + "UpperArm", .6), COAT_L),
                ((s * .34, .02, 1.5), .122, .112, L + "UpperArm", TRIM), ((s * .355, .02, 1.5), .122, .112, L + "UpperArm", TRIM)], axis="x", n=8)
        m.box((s * .16, .015, 1.605), (.12, .062, .02), L + "Shoulder", TRIM, rot=(0, s * 10, 0))
        m.box((s * .125, .015, 1.62), (.03, .03, .018), L + "Shoulder", BRASS, rot=(0, s * 10, 0))
        m.tube([((s * .5, .02, 1.5), .09, .09, L + "LowerArm", TRIM), ((s * .62, .016, 1.5), .1, .1, L + "LowerArm", TRIM)], axis="x", n=6)
        m.box((s * .56, -.03, 1.592), (.034, .034, .02), L + "LowerArm", BRASS)
        m.tube([((s * .61, .015, 1.5), .056, .052, L + "LowerArm", NAVY), ((s * .642, .015, 1.5), .054, .05, L + "LowerArm", NAVY)], axis="x", n=6)
        hand(m, s, (.645, .015, 1.5), 1.15, SKIN)
        if s > 0:  # botões grandes da aba
            for z in (1.0, .88, .76, .64, .52):
                r = .25 + (.94 - z) * .25
                m.box((r * .6, -(r * .8) * .87, z), (.034, .032, .034), sk(38, z), BRASS)
        # calça azul folgada no joelho, para dentro da bota de cano alto
        pants = lambda a, s=s: PANTS_L if (a < 180) == (s > 0) and 50 < min(a, 360 - a) < 130 else PANTS
        m.tube([((s * .085, 0, .99), .092, .11, "Hips", pants), ((s * .1, 0, .9), .094, .11, L + "UpperLeg", pants),
                ((s * .12, -.01, .62), .076, .086, L + "UpperLeg", pants), ((s * .125, -.012, .53), .074, .084, mix(L + "UpperLeg", L + "LowerLeg", .5), pants),
                ((s * .13, .0, .44), .08, .088, L + "LowerLeg", pants), ((s * .133, .005, .4), .06, .066, L + "LowerLeg", pants)], n=6)
        m.tube([((s * .133, .005, .43), .078, .086, L + "LowerLeg", BOOT_L), ((s * .134, .006, .34), .08, .088, L + "LowerLeg", BOOT),
                ((s * .136, .01, .32), .066, .074, L + "LowerLeg", BOOT), ((s * .138, .013, .2), .063, .071, L + "LowerLeg", BOOT),
                ((s * .14, .015, .09), .061, .08, L + "Foot", BOOT)], n=6)
        m.tube([((s * .133, .005, .405), .083, .091, L + "LowerLeg", BRASS), ((s * .133, .005, .43), .083, .091, L + "LowerLeg", BRASS)], n=6)
        boot(m, s, (.14, .02, 0), .31, .12, BOOT, SOLE)

    # estatura
    grow = lambda p: type(p)([v * SIZE for v in p])
    m.verts = [grow(v) for v in m.verts]
    j = {k: grow(v) for k, v in j.items()}
    bones = humanoid(j, skirt_bones("Coat", "Hips", top * SIZE, mid * SIZE, low * SIZE, (.21, .29, .36)))
    arm = make_armature("Stefan", bones)
    m.scale_head(j["head"], 1.18)
    ob = m.build("StefanMalha", arm)
    stance = {"Chest": (2, 0, 0), "LeftUpperArm": (-4, 66, 0), "LeftLowerArm": (0, 0, -18), "LeftUpperLeg": (-5, -5, 0), "LeftLowerLeg": (8, 0, 0),
              "LeftFoot": (-3, 5, 0), "LeftMiddleProximal": (0, 22, 0)}
    animate(arm, ob, "idle-loop", 78, idle(stance, 1.4))
    animate(arm, ob, "walk-loop", 32, gait(stance, 25, 48, 18, 5, 0, extra=spring_skirt("Coat", 18)), 2)
    animate(arm, ob, "run-loop", 20, gait(stance, 40, 82, 34, 16, .03, 8, extra=spring_skirt("Coat", 30)), 2)
    return arm, ob


def uniform(m):
    """Restos da farda de Stefan no lobisomem: a capa rasgada nos ombros, o cinto e a calça."""
    COAT, COAT_L, TRIM, LINING = "2d1e1a", "37251f", "1b1a1c", "120e10"
    # capa curta, rasgada em pontas, por cima da juba das costas
    grid = []
    for z, a, b in ((2.2, .2, .2), (2.1, .33, .3), (1.93, .41, .36), (1.74, .45, .4)):
        line = []
        for k in range(15):
            t = 62 + (360 - 124) * k / 14
            x, y = math.sin(math.radians(t)), -math.cos(math.radians(t))
            torn = (0, .13, -.06, .09, -.1, .16, .02)[k % 7] if z < 1.8 else 0
            line.append(((a * x, .03 + b * y, z + torn), "Chest"))
        grid.append(line)
    m.sheet(grid, lambda r, c: TRIM if r == 0 else COAT_L if r == 1 else COAT, LINING, .02)
    # cinto com a fivela e barra do casaco em tiras
    m.tube([((0, .032, 1.39), .222, .185, "Hips", "3a261b"), ((0, .031, 1.46), .215, .178, "Hips", "3a261b")], n=8)
    m.box((0, -.155, 1.425), (.11, .03, .1), "Hips", "9aa0a4")
    m.box((0, -.167, 1.425), (.06, .02, .052), "Hips", "3a261b")
    for s in (1, -1):
        L = side(s)
        m.tube([((s * .24, .032, 2.03), .175, .172, mix(L + "Shoulder", L + "UpperArm", .6), COAT_L), ((s * .4, .036, 2.03), .165, .16, L + "UpperArm", TRIM),
                ((s * .425, .036, 2.03), .168, .162, L + "UpperArm", TRIM)], axis="x", n=8)
        m.box((s * .2, .02, 2.205), (.17, .08, .025), L + "Shoulder", TRIM, rot=(0, s * 14, 0))
        m.box((s * .15, .02, 2.23), (.045, .045, .025), L + "Shoulder", "a87c3a", rot=(0, s * 14, 0))
        # calça rasgada acima do joelho
        m.tube([((s * .1, .03, 1.41), .125, .165, "Hips", "181e38"), ((s * .15, .02, 1.2), .165, .205, L + "UpperLeg", "222a4a"),
                ((s * .175, -.03, .98), .138, .168, L + "UpperLeg", "181e38"), ((s * .18, -.045, .93), .14, .17, L + "UpperLeg", "181e38")], n=8)
        for k in range(4):
            t = math.radians(20 + 90 * k)
            x, y = s * .18 + .11 * math.sin(t), -.045 - .135 * math.cos(t)
            m.spike((x, y, .95), (x + .02 * math.sin(t), y - .02 * math.cos(t), .82), .06, L + "UpperLeg", "181e38", n=4, flat=.4)


def main():
    reset()
    import bpy
    made = {"stefan": stefan(), "lobisomem_farda": lobisomem(uniform)}
    save_atlas(os.path.join(OUT, "cores_stefan.png"))
    for name, obs in made.items():
        export(obs, os.path.join(OUT, name + ".glb"))
        obs[1].data.calc_loop_triangles()
        print(f"{name} {len(obs[1].data.loop_triangles)} triângulos")
    made["lobisomem_farda"][0].location.x = 2.4
    bpy.data.images["cores"].pack()
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(HERE, "stefan.blend"), compress=True)


if __name__ == "__main__":
    main()
