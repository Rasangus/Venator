"""Gera scenes/floresta_world.tscn, scenes/floresta.tscn e as peças da mata em scenes/props/. Uso: python3 tools/gerar_floresta.py
Sobrescreve o que foi editado à mão nesses arquivos. Árvores, arbustos e pedras da borda são MultiMesh: mudam aqui, não no editor."""
import math
import random

from gerar_cidade import ROOT, WARM, Scene, f, group, places, xf
from gerar_hospital import passage

rnd = random.Random(53)

HEX = "0.8, 0.95, 0.5"
## Quanto cada metro atrás de um objeto fica tampado: a câmera olha de sudeste, 30 graus acima do chão.
SLOPE = math.tan(math.radians(30))


def cyl(s, name, top, bottom, h, seg, mat, pos, r=(0, 0, 0), **k):
    s.mesh(name, (top, bottom, h, seg), mat, pos, r, "cyl", **k)


def materials():
    # reveal_radius: o que tampa Matteo fica vazado neste raio em volta dele.
    for name, color, reveal in (("mata_folha", (.12, .17, .13), 5.5), ("mata_folha_clara", (.17, .23, .16), 5.5), ("mata_tronco", (.2, .15, .13), 5.5),
                                ("mata_raiz", (.27, .2, .17), 1.5), ("mata_chao", (.11, .135, .115), 1.5), ("mata_chao_claro", (.15, .18, .135), 1.5),
                                ("mata_trilha", (.2, .165, .14), 1.5), ("mata_osso", (.72, .7, .58), 1.5), ("mata_palha", (.5, .4, .25), 1.5)):
        (ROOT / f"art/materials/{name}.tres").write_text(f"""[gd_resource type="ShaderMaterial" format=3]

[ext_resource type="Shader" path="res://shaders/lowpoly.gdshader" id="1"]

[resource]
render_priority = 0
shader = ExtResource("1")
shader_parameter/albedo = Color({", ".join(map(str, color))}, 1)
shader_parameter/reveal_radius = {reveal}
""")


# --- Peças ---

def props():
    # Fetiche: cruz de galhos com caveira de cervo e palha. Queimado, sobra a estaca.
    s = Scene("Fetiche", "Node3D", "fetish", label='"Queimar o fetiche"', radius=2.6)
    s.node("Base", "StaticBody3D")
    cyl(s, "Estaca", .07, .1, 1.1, 6, "mata_tronco", (0, .55, 0), parent="Base")
    for x, z in ((.5, .2), (-.45, .3), (.1, -.5)):
        cyl(s, "Pedra", .12, .2, .24, 6, "pedra_escura", (x, .1, z), parent="Base")
    s.solid((.8, 1.8, .8), (0, .9, 0), parent="Base")
    s.node("Boneco", "Node3D")
    cyl(s, "Mastro", .05, .07, 1.2, 6, "mata_tronco", (0, 1.65, 0), parent="Boneco")
    cyl(s, "Travessa", .05, .05, 1.6, 6, "mata_tronco", (0, 1.75, 0), (0, 0, 84), parent="Boneco")
    cyl(s, "Palha", .12, .36, .9, 7, "mata_palha", (0, 1.35, 0), parent="Boneco")
    for y in (1.5, 1.66, 1.82):
        s.mesh("Costela", (.46, .05, .3), "mata_osso", (0, y, .02), parent="Boneco")
    s.mesh("Caveira", (.28, .3, .3), "mata_osso", (0, 2.3, .08), (-12, 0, 0), parent="Boneco")
    s.mesh("Focinho", (.16, .18, .3), "mata_osso", (0, 2.2, .3), (-12, 0, 0), parent="Boneco")
    for x in (-1, 1):
        cyl(s, "Chifre", .03, .05, .6, 5, "mata_osso", (x * .3, 2.6, 0), (0, 0, -x * 42), parent="Boneco")
        cyl(s, "Ponta", .015, .03, .4, 5, "mata_osso", (x * .5, 2.9, 0), (0, 0, x * 12), parent="Boneco")
        s.mesh("Olho", (.06, .07, .05), "lampiao_luz", (x * .08, 2.33, .24), parent="Boneco")
        for z in (-.1, .1):
            s.mesh("Trapo", (.09, .5, .03), "faixa", (x * .62, 1.5, z), (0, 0, x * 8), parent="Boneco")
    s.light("Brilho", (0, 2, .7), HEX, 2.2, 4.5)
    s.save("props/fetiche")

    # Raízes que fecham a trilha, em três feixes: cada fetiche queimado seca um (scripts/roots.gd).
    s = Scene("Raizes", "StaticBody3D", "roots")
    s.node("Feixes", "Node3D")
    for i in range(3):
        part = s.node("Feixe", "Node3D", "Feixes")
        for j in range(5):
            x, lean = -2 + (j * 3 + i) * .29, rnd.uniform(-38, 38)
            h = rnd.uniform(2.6, 3.8)
            cyl(s, "Raiz", .07, rnd.uniform(.2, .32), h, 6, "mata_raiz", (x, h * .42, (i - 1) * .32), (rnd.uniform(-10, 10), 0, lean), parent=part)
            cyl(s, "Espinho", .01, .07, .5, 4, "mata_raiz", (x + rnd.uniform(-.2, .2), h * .5, (i - 1) * .32 + .3), (70, rnd.uniform(-40, 40), 0), parent=part)
        cyl(s, "Travessa", .12, .2, 4.4, 6, "mata_raiz", (0, .9 + i * .8, (i - 1) * .3), (0, 0, 82 + i * 9), parent=part)
    s.solid((4.4, 4, 1.1), (0, 2, 0))
    s.nodes[-1] = s.nodes[-1].replace('name="Collision"', 'name="Collision"')
    s.save("props/raizes")

    s = Scene("PedraSolta", "StaticBody3D")
    cyl(s, "Pedra", .35, .6, .7, 6, "pedra_escura", (0, .4, 0), (8, 20, 6))
    cyl(s, "Topo", .2, .36, .3, 5, "pedra", (.05, .85, 0), (-6, 0, 10))
    s.solid((1, 1, 1), (0, .5, 0))
    s.save("props/pedra_solta")

    s = Scene("Menir", "StaticBody3D")
    s.mesh("Pedra", (.9, 2.1, .5), "pedra_escura", (0, 1, 0), (3, 0, 4))
    s.mesh("Ponta", (.62, .5, .42), "pedra_escura", (-.1, 2.1, .05), (3, 0, 16))
    for y, w in ((1.5, .3), (1.2, .16), (.9, .3)):
        s.mesh("Runa", (w, .07, .06), "mata_folha_clara", (0, y, .28), (3, 0, 20))
    s.solid((.95, 2.2, .6), (0, 1.1, 0))
    s.save("props/menir")

    s = Scene("Tora", "StaticBody3D")
    cyl(s, "Tronco", .38, .42, 2.6, 8, "mata_raiz", (0, .4, 0), (0, 0, 90))
    for x in (-1.31, 1.31):
        cyl(s, "Corte", .3, .3, .03, 8, "mata_palha", (x, .4, 0), (0, 0, 90))
    cyl(s, "Galho", .04, .09, .5, 5, "mata_raiz", (.4, .85, .1), (14, 0, -20))
    s.solid((2.6, 1, .9), (0, .5, 0))
    s.save("props/tora")

    s = Scene("Toco", "StaticBody3D")
    cyl(s, "Toco", .42, .58, .65, 8, "mata_raiz", (0, .32, 0))
    cyl(s, "Corte", .34, .34, .03, 8, "mata_palha", (0, .66, 0))
    for a in (20, 140, 260):
        cyl(s, "Raiz", .05, .14, .7, 5, "mata_raiz", (math.sin(math.radians(a)) * .6, .08, math.cos(math.radians(a)) * .6), (72, a, 0))
    s.solid((1, 1, 1), (0, .5, 0))
    s.save("props/toco")

    s = Scene("PilhaToras", "StaticBody3D")
    for x, y in ((-.8, .38), (0, .38), (.8, .38), (-.4, 1.05), (.4, 1.05), (0, 1.72)):
        cyl(s, "Tora", .37, .37, 3.4, 8, "mata_raiz", (x, y, rnd.uniform(-.15, .15)), (90, 0, 0))
        cyl(s, "Corte", .29, .29, 3.5, 8, "mata_palha", (x, y, 0), (90, 0, 0))
    for x in (-1.3, 1.3):
        s.mesh("Escora", (.14, 1.3, .14), "madeira", (x, .6, 1), (0, 0, x * 8))
    s.solid((2.5, 1.9, 3.5), (0, .95, 0))
    s.save("props/pilha_toras")

    # Bancada com a serra circular da água.
    s = Scene("Serra", "StaticBody3D")
    s.mesh("Tampo", (1.5, .16, 4), "madeira", (0, .9, 0))
    for x in (-.6, .6):
        for z in (-1.7, 0, 1.7):
            s.mesh("Pe", (.18, .85, .18), "couro", (x, .42, z))
    cyl(s, "Lamina", .7, .7, .05, 14, "aco", (0, 1.1, -.2), (0, 0, 90))
    cyl(s, "Mancha", .5, .5, .06, 10, "faixa", (0, 1.1, -.2), (0, 0, 90))
    cyl(s, "Tora", .3, .34, 1.9, 8, "mata_raiz", (.05, 1.25, 1.4), (90, 0, 0))
    s.mesh("Serragem", (1.3, .05, 1.1), "mata_palha", (.1, .03, -.4), (0, 24, 0))
    s.solid((1.6, 1.5, 4), (0, .75, 0))
    s.save("props/serra")

    # Cabana de tábuas; a frente olha para +Z.
    s = Scene("CabanaMata", "StaticBody3D", "building")
    s.mesh("Paredes", (6, 2.8, 5), "madeira_predio", (0, 1.4, -2.5))
    s.mesh("Base", (6.2, .4, 5.2), "pedra_fuligem_predio", (0, .2, -2.5))
    for x in (-2.9, -1, 1, 2.9):
        s.mesh("Viga", (.2, 2.8, .2), "couro_predio", (x, 1.4, .05))
    s.mesh("Telhado", (6.2, 2.4, 6.8), "telha_escura_predio", (0, 4, -2.5), (0, 90, 0), "prism")
    s.mesh("Porta", (1.2, 2.1, .2), "couro_predio", (-1.9, 1.15, .06))
    s.mesh("Janela", (1, .9, .2), "janela_acesa_predio", (1.9, 1.6, .06))
    s.mesh("Cruzeta", (.08, .9, .24), "couro_predio", (1.9, 1.6, .08))
    s.mesh("Chamine", (.7, 2.2, .7), "pedra_fuligem_predio", (1.8, 4.6, -3.8))
    s.solid((6, 4, 5), (0, 2, -2.5))
    s.save("props/cabana_mata")

    # Carvalho seco com os enforcados. Os galhos saem para o norte e o oeste, longe da câmera.
    s = Scene("ArvoreEnforcados", "StaticBody3D")
    cyl(s, "Tronco", .55, .95, 4.6, 8, "mata_tronco", (0, 2.3, 0), (0, 0, 3))
    for a in (10, 100, 190, 280):
        cyl(s, "Raiz", .1, .34, 1.9, 5, "mata_tronco", (math.sin(math.radians(a)) * 1.2, .2, math.cos(math.radians(a)) * 1.2), (68, a, 0))
    for a, y, l, up in ((-95, 4.2, 4.6, 74), (175, 4.5, 4.2, 70), (-140, 5, 3.4, 48), (40, 4.8, 2.6, 42), (95, 4.4, 3.2, 68)):
        d = (math.sin(math.radians(up)) * math.sin(math.radians(a)), math.cos(math.radians(up)), math.sin(math.radians(up)) * math.cos(math.radians(a)))
        cyl(s, "Galho", .1, .34, l, 6, "mata_tronco", tuple(v * l / 2 + o for v, o in zip(d, (0, y - .5, 0))), (up, a, 0))
        tip = tuple(v * l + o for v, o in zip(d, (0, y - .5, 0)))
        for t in (-34, 30):
            cyl(s, "Ramo", .02, .09, 1.6, 4, "mata_tronco", (tip[0], tip[1] + .45, tip[2]), (up - 30, a + t, 0), )
    for x, z, y, a in ((-2.9, -.2, 4.5, 20), (-3.9, -.3, 4.75, 70), (.3, -2.7, 4.8, 110)):
        drop = y - 3
        s.mesh("Corda", (.05, drop, .05), "mata_palha", (x, y - drop / 2, z))
        s.mesh("Corpo", (.5, 1.2, .36), "moldura", (x, 2.2, z), (0, a, 2))
        s.mesh("Cabeca", (.3, .36, .3), "moldura", (x + .03, 2.95, z), (0, a, 14))
        s.mesh("Pernas", (.34, .7, .26), "couro", (x, 1.3, z), (0, a, -2))
    s.solid((1.7, 4.5, 1.7), (0, 2.2, 0))
    s.save("props/arvore_enforcados")


# --- Mapa: áreas livres. Norte é -Z. ---
## Clareiras: círculos (x, z, raio).
GLADES = {
    "encruzilhada": ((0, -40, 9.5),),
    "charco": ((-40, -48, 10), (-50, -55, 8.5)),
    "enforcados": ((-37, -90, 9.5),),
    "serraria": ((42, -42, 11), (52, -50, 8.5)),
    "capela": ((44, -91, 11.5),),
    "cabana": ((-46, -19, 7.5),),
    "barranco": ((24, -15, 6.5),),
    "clareira": ((0, -110, 14.5),),
}
## Trilhas: meia largura e pontos.
TRAILS = {
    "orla": (3.2, ((0, 3), (0, -9), (-3, -20), (0, -32))),
    "trilha_oeste": (2.7, ((-8, -41), (-19, -37), (-30, -45))),
    "trilha_charco": (2.7, ((-51, -62), (-47, -74), (-41, -82))),
    "volta_oeste": (2.3, ((-29, -86), (-19, -80), (-13, -72))),
    "trilha_leste": (2.7, ((8, -40), (20, -35), (32, -38))),
    "trilha_capela": (2.7, ((53, -57), (57, -69), (50, -82))),
    "volta_leste": (2.3, ((34, -88), (26, -80), (28, -64), (24, -59))),
    "desvio_cabana": (2.2, ((-43, -39), (-47, -32), (-46, -25))),
    "desvio_barranco": (2.2, ((-1, -13), (10, -18), (18, -16))),
    "trilha_norte": (3, ((0, -62), (2, -71), (-2, -81), (0, -92))),
}
## Trechos retos, com portão ou raízes: retângulos (x0, x1, z0, z1).
STRAIGHTS = {
    "portao_oeste": (-15, -11, -73, -56), "portao_oeste_fim": (-15, -6, -58, -46),
    "portao_leste": (10, 25, -61, -57), "portao_leste_fim": (5, 11, -61, -46),
    "raizes": (-2, 2, -63, -48), "nevoa": (-2, 2, -98, -91), "saida": (-2, 2, -144, -123),
}
NAMES = {"orla": "Orla da Mata", "encruzilhada": "Encruzilhada", "charco": "Charco", "enforcados": "Árvore dos Enforcados", "serraria": "Serraria",
         "capela": "Capela da Ordem", "cabana": "Cabana", "barranco": "Barranco", "clareira": "Clareira"}
ZONES = ("charco", "enforcados", "serraria", "capela", "clareira")
## Construções na borda: nenhuma árvore nasce aqui.
BUILT = ((37, 45, -59, -52), (-60, -52, -22, -13), (-8, 8, 3, 8), (-14, 14, -134, -129))


def near_line(x, z, points):
    best = math.inf
    for (x0, z0), (x1, z1) in zip(points, points[1:]):
        dx, dz = x1 - x0, z1 - z0
        t = max(0, min(1, ((x - x0) * dx + (z - z0) * dz) / (dx * dx + dz * dz)))
        best = min(best, math.hypot(x - x0 - t * dx, z - z0 - t * dz))
    return best


def wobble(x, z):
    """Borda irregular, a mesma em toda geração."""
    return .55 * math.sin(x * .9 + z * .35) + .45 * math.sin(z * 1.1 - x * .5 + 1.7)


def open_cells():
    """Células de 1 m por área; (x, z) cobre de x a x + 1."""
    found = {}
    for x in range(-66, 72):
        for z in range(-146, 8):
            cx, cz = x + .5, z + .5
            edge = wobble(cx, cz) * .8
            for name, circles in GLADES.items():
                if any(math.hypot(cx - a, cz - b) < r + edge for a, b, r in circles):
                    found.setdefault(name, set()).add((x, z))
            for name, (half, points) in TRAILS.items():
                if near_line(cx, cz, points) < half + edge * .5:
                    found.setdefault(name, set()).add((x, z))
            for name, (x0, x1, z0, z1) in STRAIGHTS.items():
                if x0 <= x < x1 and z0 <= z < z1:
                    found.setdefault(name, set()).add((x, z))
    # Paredes firmes dos dois lados do que fecha a passagem.
    shut = {(x, z) for x0, x1, z0, z1 in ((-19, -15, -68, -62), (-11, -6, -68, -62), (-7, -2, -60, -52), (2, 5, -60, -52), (-8, -2, -98, -93), (2, 8, -98, -93),
                                          (-20, -2, -134, -126), (2, 20, -134, -126), (15, 20, -66, -61), (15, 20, -57, -52), (-9, -4, 3, 8), (4, 9, 3, 8), (-9, 9, 5, 8))
            for x in range(x0, x1) for z in range(z0, z1)}
    return {name: cells - shut for name, cells in found.items()}


def multi(s, name, mesh, mat, spots, shadow=True):
    """Muitas cópias de uma malha num nó só. `spots` são textos Transform3D."""
    rows = []
    for t in spots:
        v = [float(n) for n in t[12:-1].split(",")]
        rows += [v[0], v[1], v[2], v[9], v[3], v[4], v[5], v[10], v[6], v[7], v[8], v[11]]
    body = f'transform_format = 1\ninstance_count = {len(spots)}\nmesh = {mesh}\nbuffer = PackedFloat32Array({", ".join(f(v) for v in rows)})'
    extra = {} if shadow else {"cast_shadow": 0}
    s.node(name, "MultiMeshInstance3D", "Mata", multimesh=s.subres("MultiMesh", body), material_override=s.res("Material", f"res://art/materials/{mat}.tres"), **extra)


def cone(s, top, bottom, h, seg):
    return s.subres("CylinderMesh", f"top_radius = {f(top)}\nbottom_radius = {f(bottom)}\nheight = {f(h)}\nradial_segments = {seg}\nrings = 0")


def part_of(x, z, ry, scale, offset=(0, 0, 0), r=(0, 0, 0)):
    """Uma parte de um objeto inteiro em (x, z), girado e em escala."""
    a = math.radians(ry)
    ox, oy, oz = (v * scale for v in offset)
    return xf((x + ox * math.cos(a) + oz * math.sin(a), oy, z - ox * math.sin(a) + oz * math.cos(a)), (r[0], ry + r[1], r[2]), scale)


def woods(s, areas):
    """Borda fechada por colisão e coberta de arbustos, pedras e árvores. As do lado da câmera são baixas, para não tampar o caminho."""
    free = set().union(*areas.values())
    built = {(x, z) for x0, x1, z0, z1 in BUILT for x in range(x0, x1) for z in range(z0, z1)}
    ring = lambda cells: {(x + dx, z + dz) for x, z in cells for dx in (-1, 0, 1) for dz in (-1, 0, 1)}
    first = ring(free) - free
    wall = ring(ring(free)) - free

    s.node("Limite", "StaticBody3D")
    left = set(wall)
    while left:
        x, z = min(left, key=lambda c: (c[1], c[0]))
        x1, z1 = x + 1, z + 1
        while (x1, z) in left:
            x1 += 1
        while all((c, z1) in left for c in range(x, x1)):
            z1 += 1
        left -= {(a, b) for a in range(x, x1) for b in range(z, z1)}
        s.solid((x1 - x, 5, z1 - z), ((x + x1) / 2, 2.5, (z + z1) / 2), parent="Limite")

    depth, layer = {c: 0 for c in free}, free
    for d in range(1, 19):
        layer = ring(layer) - depth.keys()
        depth.update((c, d) for c in layer)

    def tallest(x, z):
        """A maior altura que não tampa o chão livre atrás."""
        top = 12.0
        for side in (-1.4, 0, 1.4):
            px, pz = x + side * .707, z - side * .707
            for i in range(1, 40):
                d = i * .5
                if (math.floor(px - d * .707), math.floor(pz - d * .707)) in free:
                    top = min(top, d * SLOPE + .9)
                    break
        return top

    pines, dead, bushes, stones, grass = [], [], [], [], []
    for x, z in sorted(first - built):
        px, pz = x + rnd.uniform(.25, .75), z + rnd.uniform(.25, .75)
        kind = rnd.random()
        if kind < .62:
            bushes.append((px, pz, rnd.uniform(0, 360), rnd.uniform(.75, 1.25)))
        elif kind < .84:
            stones.append((px, pz, rnd.uniform(0, 360), rnd.uniform(.6, 1.15)))
    taken = []
    spots = [c for c, d in depth.items() if d >= 2 and c not in built]
    rnd.shuffle(spots)
    for x, z in spots:
        px, pz, d = x + rnd.random(), z + rnd.random(), depth[(x, z)]
        gap = 1.9 if d < 6 else 2.5
        if any(abs(px - a) < gap and abs(pz - b) < gap and math.hypot(px - a, pz - b) < gap for a, b in taken):
            continue
        h = min(tallest(px, pz), rnd.uniform(6, 10.5))
        if h < 2.6:
            if rnd.random() < .7:
                bushes.append((px, pz, rnd.uniform(0, 360), rnd.uniform(.9, 1.4)))
            continue
        taken.append((px, pz))
        (dead if rnd.random() < .2 and h > 4 else pines).append((px, pz, rnd.uniform(0, 360), h / 8))
    for x, z in sorted(free):
        if depth.get((x, z)) == 0 and any((x + a, z + b) not in free for a, b in ((2, 0), (-2, 0), (0, 2), (0, -2))) and rnd.random() < .5:
            grass.append((x + rnd.random(), z + rnd.random(), rnd.uniform(0, 360), rnd.uniform(.6, 1.2)))

    s.node("Mata", "Node3D")
    multi(s, "Troncos", cone(s, .13, .24, 3, 6), "mata_tronco", [part_of(x, z, a, k, (0, 1.5, 0)) for x, z, a, k in pines])
    for i, (y, r, h) in enumerate(((2.6, 2.0, 2.6), (4.2, 1.6, 2.4), (5.7, 1.15, 2.2), (7.1, .7, 1.9))):
        multi(s, "Copas", cone(s, .12, r, h, 7), "mata_folha_clara" if i % 2 else "mata_folha", [part_of(x, z, a + i * 25, k, (0, y, 0)) for x, z, a, k in pines])
    multi(s, "Secas", cone(s, .1, .3, 6.4, 6), "mata_tronco", [part_of(x, z, a, k, (0, 3.2, 0)) for x, z, a, k in dead])
    for y, ry, rz, l in ((3.2, 0, 56, 2.2), (4.1, 130, 48, 2), (4.9, 240, 40, 1.8), (5.6, 60, 34, 1.5)):
        a, b = math.radians(rz), math.radians(ry)
        d = (-math.sin(a) * math.cos(b), math.cos(a), math.sin(a) * math.sin(b))
        at = tuple(v * l / 2 + o for v, o in zip(d, (0, y, 0)))
        multi(s, "Galhos", cone(s, .02, .1, l, 4), "mata_tronco", [part_of(x, z, t, k, at, (0, ry, rz)) for x, z, t, k in dead])
    for i, (at, r, h) in enumerate((((0, .4, 0), .7, .9), ((.4, .3, .2), .5, .7), ((-.35, .3, -.25), .5, .65))):
        multi(s, "Arbustos", cone(s, .16, r, h, 6), "mata_folha_clara" if i == 1 else "mata_folha", [part_of(x, z, a, k, at, (0, i * 40, 0)) for x, z, a, k in bushes])
    multi(s, "Pedras", cone(s, .35, .68, .8, 6), "pedra_escura", [part_of(x, z, a, k, (0, .35, 0), (8, 0, 6)) for x, z, a, k in stones])
    for i, (at, tilt) in enumerate((((0, .2, 0), 0), ((.14, .17, .05), -18), ((-.12, .17, .08), 20))):
        multi(s, "Capim", cone(s, .01, .07, .5, 4), "mata_folha_clara", [part_of(x, z, a, k, at, (0, 0, tilt)) for x, z, a, k in grass], shadow=False)
    print(f"{len(pines)} pinheiros, {len(dead)} secas, {len(bushes)} arbustos, {len(stones)} pedras")
    return free


def ground(s, areas):
    s.node("Chao", "StaticBody3D")
    s.mesh("Terra", (190, 1, 200), "mata_chao", (3, -.5, -68), parent="Chao")
    s.solid((190, 1, 200), (3, -.5, -68), parent="Chao")
    worn, moss = [], []
    straights = [(1.6, ((x0 + x1) / 2, z0 + 1, (x0 + x1) / 2, z1 - 1) if z1 - z0 > x1 - x0 else (x0 + 1, (z0 + z1) / 2, x1 - 1, (z0 + z1) / 2)) for x0, x1, z0, z1 in STRAIGHTS.values()]
    lines = [(half - .9, points) for half, points in TRAILS.values()] + [(w, ((a, b), (c, d))) for w, (a, b, c, d) in straights]
    # As trilhas seguem pela encruzilhada e pelas clareiras.
    lines += [(1.8, ((0, -32), (0, -50))), (1.5, ((-8, -41), (8, -40))), (1.6, ((-30, -45), (-40, -48), (-51, -62))), (1.6, ((32, -38), (44, -44), (53, -57))),
              (1.5, ((-41, -82), (-33, -87), (-29, -86))), (1.5, ((50, -82), (44, -84), (34, -88))), (1.8, ((0, -96), (0, -125)))]
    for half, points in lines:
        for (x0, z0), (x1, z1) in zip(points, points[1:]):
            steps = max(1, round(math.hypot(x1 - x0, z1 - z0) / 1.1))
            for i in range(steps + 1):
                t = i / steps
                worn.append(xf((x0 + (x1 - x0) * t + rnd.uniform(-.4, .4), .012, z0 + (z1 - z0) * t + rnd.uniform(-.4, .4)), (0, rnd.uniform(0, 90), 0), half * rnd.uniform(.75, 1.15)))
    for name in GLADES:
        cells = sorted(areas[name])
        for x, z in rnd.sample(cells, len(cells) // 11):
            moss.append(xf((x, .004, z), (0, rnd.uniform(0, 90), 0), rnd.uniform(.6, 1.9)))
    litter(s, areas)
    multi(s, "Trilhas", cone(s, 1, 1, .004, 9), "mata_trilha", worn, shadow=False)
    multi(s, "Musgo", cone(s, 1, 1, .004, 8), "mata_chao_claro", moss, shadow=False)


def litter(s, areas):
    """Folhas caídas e raízes à flor da terra. Sorteio próprio, para não mudar o resto do mapa de lugar."""
    own = random.Random(110)
    leaves = {"mata_palha": [], "mata_folha_clara": []}
    cells = sorted(set().union(*areas.values()))
    for x, z in own.sample(cells, len(cells) // 2) + [c for c in sorted(areas["clareira"]) for _ in range(2)]:
        for _ in range(own.randint(1, 4)):
            leaves[own.choice(tuple(leaves))].append(xf((x + own.uniform(0, 1), .035, z + own.uniform(0, 1)), (own.uniform(-14, 14), own.uniform(0, 360), 0), own.uniform(.7, 1.4)))
    for mat, spots in leaves.items():
        multi(s, "Folhas", s.subres("BoxMesh", "size = Vector3(0.16, 0.012, 0.1)"), mat, spots, shadow=False)
    # Cada raiz serpenteia da beira da clareira para dentro, afinando.
    parts = []
    for i in range(17):
        a = math.tau * (i + own.uniform(-.3, .3)) / 17
        x, z, turn = math.sin(a) * 14.2, -110 + math.cos(a) * 14.2, a + math.pi
        for k in range(own.randint(5, 9)):
            turn += own.uniform(-.45, .45)
            size = 1.25 - k * .12
            dx, dz = math.sin(turn) * .8, math.cos(turn) * .8
            parts.append(xf((x + dx / 2, 0, z + dz / 2), (90, math.degrees(turn), 0), size))
            x, z = x + dx, z + dz
    multi(s, "RaizesDoChao", cone(s, .07, .11, 1.05, 5), "mata_raiz", parts)


def furnish(s):
    s.node("Objetos", "Node3D")

    def put(name, prop, *spots):
        for x, z, *r in spots:
            s.inst(name, f"props/{prop}", (x, 0, z), r[0] if r else 0, "Objetos")

    # Orla, com a carruagem do hospital que não passou.
    put("Carruagem", "carruagem", (-1.6, -14.5, 24))
    put("Lampiao", "lampiao", (2.8, 1), (-5.2, -21.5), (2.6, -33.2), (-2.8, -47.4), (6.4, -34))
    put("LampiaoApagado", "lampiao_apagado", (-2.9, -8))
    put("Cruzeiro", "cruzeiro", (-4.6, -44.5, 30))
    put("Tora", "tora", (6.8, -44.6, 40), (-6.4, -35.4, -30))
    put("Toco", "toco", (6.2, -37.2))
    # Barranco.
    put("Pedra", "pedra_solta", (20.5, -11.5, 30), (28.5, -12.5, 80), (27, -19, 140))
    put("Tora", "tora", (23, -19.5, 12))
    # Charco: água parada e quem afundou nela.
    for i, (x, z, r) in enumerate(((-37, -44.5, 3), (-44.5, -50.5, 2.4), (-36.5, -52.8, 2.1), (-53, -52, 2.8), (-48.5, -58.8, 1.9), (-43, -42.5, 1.6))):
        cyl(s, "Poca", r, r, .02, 11, "rio", (x, .02 + i * .001, z), (0, i * 17, 0), parent="Objetos", cast_shadow=0)
    put("Barco", "barco", (-37.6, -44.2, 50))
    put("Tora", "tora", (-45, -50.2, 65), (-55.5, -56, 20), (-32.6, -51, 100))
    put("Toco", "toco", (-52, -48.6), (-34, -41.6))
    put("Pedra", "pedra_solta", (-41.5, -55.5, 20), (-46.5, -45))
    put("Arvore", "arvore", (-48.5, -52.6, 60), (-38.8, -55.3, 210))
    put("Lampiao", "lampiao", (-31.5, -47.2), (-52.6, -61.4))
    # Árvore dos enforcados.
    put("Enforcados", "arvore_enforcados", (-37, -91.5))
    put("Lapide", "lapide_torta", (-42.5, -88, 70), (-43, -92.5, 100), (-40.6, -96, 20))
    put("Lapide", "lapide_cruz", (-33.5, -97, -10), (-31, -94, -40))
    put("Lampiao", "lampiao", (-38.8, -83.4),)
    put("LampiaoApagado", "lampiao_apagado", (-29.8, -90.6))
    # Serraria.
    put("Serra", "serra", (40, -41.5, 20))
    put("PilhaToras", "pilha_toras", (36.5, -35.5, 70), (48, -36.2, 15), (56.4, -47, 100))
    put("Tora", "tora", (45.6, -46.5, 20), (37, -47.6, 80), (50.5, -55, 130))
    put("Toco", "toco", (44.4, -38.2), (53.2, -44.5), (34.6, -42.3))
    put("Caixotes", "caixotes", (48.6, -51.8, 20))
    put("Barris", "barris", (46.3, -51, 0))
    put("Lampiao", "lampiao", (37.7, -50.8), (54.5, -54.5), (33.3, -36.6), (47.3, -42))
    s.inst("Cabana", "props/cabana_mata", (41, 0, -53), 0, "Objetos")
    # Capela da ordem, em ruínas: paredes altas só ao norte e a oeste.
    ruin = s.node("Ruina", "StaticBody3D", "Objetos")
    for x0, z0, x1, z1, h in ((37.5, -99, 41, -99, 3.6), (41, -99, 46, -99, 4.8), (46, -99, 50.5, -99, 2.9), (37.5, -99, 37.5, -95, 3.4), (37.5, -95, 37.5, -92.5, 2),
                              (37.5, -88.5, 37.5, -86, 1.5), (37.5, -86, 42, -86, .8), (46.5, -86, 50.5, -86, .6), (50.5, -99, 50.5, -95, 1.7), (50.5, -95, 50.5, -91.5, 1), (50.5, -89, 50.5, -86, .6)):
        size = (abs(x1 - x0) + .6, h, abs(z1 - z0) + .6)
        at = ((x0 + x1) / 2, h / 2, (z0 + z1) / 2)
        s.mesh("Parede", size, "pedra_escura", at, parent=ruin)
        s.mesh("Topo", (size[0] * .6, .35, size[2] * .6), "pedra", (at[0] + .2, h + .12, at[2]), (0, 0, 4 if size[0] > 1 else 0), parent=ruin)
        s.solid((size[0], max(h, 1.6), size[2]), (at[0], max(h, 1.6) / 2, at[2]), parent=ruin)
    put("Banco", "banco_igreja", (41, -90.5, 170), (47.2, -90, 200), (41.2, -93.6, 184))
    put("Estatua", "estatua", (39, -97.3))
    put("Castical", "castical_de_pe", (41.4, -97.6), (46.8, -97.6))
    put("Lapide", "lapide", (52.6, -97, -80), (53.4, -92.8, -95))
    put("Lapide", "lapide_cruz", (35.5, -94.5, 90))
    put("Lampiao", "lampiao", (47.5, -84.2), (35.4, -85.8))
    # Cabana.
    s.inst("Cabana", "props/cabana_mata", (-52.5, 0, -17.5), 90, "Objetos")
    put("PilhaToras", "pilha_toras", (-44.5, -14.4, 90))
    put("Toco", "toco", (-42, -21.5))
    put("Lampiao", "lampiao", (-50.6, -21.8))
    # Trilha do norte.
    put("Lampiao", "lampiao", (3.9, -66.5), (-3, -90.4))
    put("LampiaoApagado", "lampiao_apagado", (-4.4, -79))
    put("Menir", "menir", (4.6, -72, -50), (-4.8, -83.6, 60))
    # Muros do hospital e da mansão.
    s.inst("PortaHospital", "props/portao", (0, 0, 5.3), 180, "Objetos")
    for x in (-5.4, 5.4):
        put("Muro", "muro", (math.copysign(4.3, x), 5.3))
    for i in range(3):
        put("Muro", "muro", (-4.3 - i * 4, -131), (4.3 + i * 4, -131))
    put("Lampiao", "lampiao", (-1.5, -126.4), (1.6, -137.5))

    for kind, x, z, a in (("cavalheiro", 1.6, -12, 70), ("operario", -3.2, -24.6, 200), ("velho", 4, -47, 20), ("dama", -18.5, -38.2, 100), ("operario", -41.2, -46.2, 30),
                          ("criada", -51.2, -57, 240), ("velho", -46.5, -70, 10), ("operario", -33.8, -86.2, 120), ("operario", 43, -35.8, 50), ("operario", 54.5, -50.5, 200),
                          ("cavalheiro", 55.6, -68.5, 320), ("velho", 44.5, -88.4, 90), ("dama", 47.8, -94.4, 30), ("criada", -43.5, -17, 150), ("dama", 1.8, -76, 260)):
        s.inst("Corpo", f"props/corpos/{kind}", (x, 0, z), a, "Objetos")

    # Clareira: círculo de pedras. Jonathan arranca do chão tudo o que está em Arremessos.
    for i, (r, mat) in enumerate(((6.2, "mata_trilha"), (5.7, "mata_chao"), (3.1, "mata_trilha"), (2.7, "mata_chao_claro"))):
        cyl(s, "Circulo", r, r, .01, 28, mat, (0, .02 + i * .006, -111), parent="Objetos", cast_shadow=0)
    s.node("Arremessos", "Node3D")
    for prop, deg, r in (("menir", 20, 10.4), ("pedra_solta", 48, 8), ("tora", 70, 11), ("lapide", 98, 8.6), ("menir", 125, 10.8), ("toco", 150, 8.2), ("barris", 200, 11.4),
                         ("lapide_cruz", 222, 8.2), ("menir", 240, 11), ("pedra_solta", 262, 8.6), ("tora", 285, 10.6), ("lapide_torta", 310, 8), ("menir", 335, 10.6), ("caixotes", 166, 11.6)):
        a = math.radians(deg)
        s.inst(prop.capitalize().replace("_", ""), f"props/{prop}", (math.sin(a) * r, 0, -110 + math.cos(a) * r), rnd.uniform(0, 360) if prop != "menir" else deg + 180, "Arremessos")
        s.nodes[-1] = s.nodes[-1].replace(" instance=", ' groups=["arremessos"] instance=', 1)

    s.node("Neblina", "Node3D")
    mist = lambda amount, strength: s.subres("ShaderMaterial", f'render_priority = 1\nshader = {s.res("Shader", "res://shaders/mist.gdshader")}\nshader_parameter/amount = {amount}\nshader_parameter/strength = {strength}')
    for name, size, pos, mat in (("Mata", (140, 160), (3, .4, -68), mist(.36, .28)), ("Charco", (34, 30), (-45, .7, -50), mist(.5, .3)), ("Clareira", (32, 32), (0, .5, -110), mist(.45, .26))):
        m = s.subres("PlaneMesh", f"size = Vector2({size[0]}, {size[1]})")
        s.node(name, "MeshInstance3D", "Neblina", transform=xf(pos), material_override=mat, cast_shadow=0, mesh=m)


def forest():
    s = Scene("Floresta", "Node3D", "forest", foe_strength=1.32, stage_name='"Floresta"', stage_subtitle='"A caminho da mansão"', ambience='"floresta_noite"')
    s.inst("Clima", "clima", (0, 0, 0))
    s.nodes[-1] = s.nodes[-1].split("\ntransform")[0]
    areas = open_cells()
    free = woods(s, areas)
    ground(s, areas)
    furnish(s)

    s.node("Passagens", "Node3D")
    passage(s, "AtalhoOeste", "grade", (-13, 0, -65), 180, "Abrir o portão", one_way="true")
    passage(s, "AtalhoLeste", "grade", (17.5, 0, -59), 90, "Abrir o portão", one_way="true")
    passage(s, "Raizes", "raizes", (0, 0, -56), 0, "Examinar as raízes")
    s.inst("PortaoMansao", "props/portao", (0, 0, -131))
    s.inst("Nevoa", "props/nevoa", (0, 0, -95.5))

    s.inst("Fogueira", "props/fogueira", (-.8, 0, -40.5))
    s.node("Fetiches", "Node3D")
    s.inst("Charco", "props/fetiche", (-33.6, 0, -91.2), 30, "Fetiches")
    s.inst("Serraria", "props/fetiche", (51.5, 0, -47.5), -20, "Fetiches")
    s.inst("Capela", "props/fetiche", (44, 0, -96.5), 0, "Fetiches")
    for x, z, a in ((27.4, -15.6, -90), (-41.5, -17.5, -60), (-56, -58.5, 60)):
        s.inst("Maleta", "props/maleta", (x, 0, z), a)
    s.inst("FogoGrego", "props/fogo_grego", (-49.6, 0, -14.6), 40)
    s.inst("Frasco", "props/frasco_extra", (38.9, 0, -88.5), 120)

    s.node("Encontros", "Node3D")
    group(s, "Orla", 7.5, ((-3.8, -19.5, 0), (-1.4, -22, 160, "c")))
    group(s, "Barranco", 7.5, ((23, -14, 90), (25.5, -17, 60, "c"), (21.5, -17, 90, "v")))
    group(s, "TrilhaOeste", 7.5, ((-20.5, -38.4, -90, "c"), (-22.5, -37.5, -90, "c")), feeding=False)
    group(s, "Charco", 8.5, ((-40.5, -46, -60), (-39, -49.5, -90), (-44, -47, -90, "v")))
    group(s, "CharcoFundo", 8, ((-50.5, -55.5, 30, "M"), (-54.5, -57, 60, "s")), feeding=False)
    group(s, "TrilhaCharco", 7.5, ((-47.3, -73, 180, "s"), (-46, -75, 180, "s")), feeding=False)
    group(s, "Enforcados", 8, ((-39.8, -87.8, 150), (-35, -87, 200), (-41, -93.5, 120, "v")))
    group(s, "FeticheCharco", 9, ((-31, -87.5, 100, "M"), (-38.5, -96.5, 200, "c"), (-43.8, -90.3, -90, "c")), feeding=False, ambush="true")
    group(s, "VoltaOeste", 7, ((-20, -80, -60),))
    group(s, "Cabana", 7.5, ((-46, -19.5, 180), (-48.8, -17.5, 180, "s"), (-42.8, -16.8, 200, "c")), feeding=False)
    group(s, "TrilhaLeste", 7.5, ((21, -36, 90), (23.5, -35, 90, "c")))
    group(s, "Serraria", 8.5, ((42, -44.2, 90), (43.6, -41, 60), (38, -38.5, 90, "v")))
    group(s, "FeticheSerraria", 9, ((49, -44.5, -90, "M"), (55.5, -51.5, 200, "c"), (47.4, -48.6, 90, "c"), (52.8, -56, 180, "v")), feeding=False, ambush="true")
    group(s, "TrilhaCapela", 7.5, ((56.6, -69.8, 0), (55.2, -72, 180, "c"), (54, -74, 180, "s")))
    group(s, "Capela", 8, ((44, -89.4, 180), (42.6, -92.4, 180), (47.6, -92.4, 180, "v")))
    group(s, "FeticheCapela", 9, ((44, -84.4, 0, "M"), (39.2, -91, -90, "s"), (48.9, -88.2, 90, "c"), (52.3, -90, 90, "v")), feeding=False, ambush="true")
    group(s, "VoltaLeste", 7, ((27, -71, 180, "c"), (26.6, -73, 180)), feeding=False)
    group(s, "TrilhaNorte", 8, ((1, -73, 180, "M"), (2.8, -75, 180, "c")), feeding=False)
    group(s, "TrilhaNorteFim", 7.5, ((-1.6, -84, 180, "s"), (.6, -86, 180, "v")), feeding=False)
    s.nodes.append(f'[node name="Jonathan" type="Node3D" parent="Encontros"]\nscript = {s.res("Script", "res://scripts/encounter.gd")}\nwake_distance = 11\nfeeding = false\n'
                   f'boss = true\ncreature = {s.res("PackedScene", "res://scenes/jonathan.tscn")}')
    s.node("Ghoul", "Marker3D", "Encontros/Jonathan", transform=xf((0, 0, -113), (0, 180, 0)))

    rects = {}
    for name, cells in areas.items():
        xs, zs = [c[0] for c in cells], [c[1] for c in cells]
        rects[name] = (min(xs), max(xs) + 1, min(zs), max(zs) + 1)
    places(s, rects, NAMES, ZONES)

    s.inst("Player", "player", (0, .1, 1.5), camera_rig='NodePath("../CameraRig")',
           melee_found='Array[String](["sabre", "machado"])', guns_found='Array[String](["flintlock", "bacamarte", "revolver", "besta"])',
           relics_found='Array[String](["fogo_grego", "cruz"])', max_fires=3)
    s.inst("CameraRig", "camera_rig", (0, 0, 0), target='NodePath("../Player")')
    s.nodes[-1] = "\n".join(l for l in s.nodes[-1].split("\n") if not l.startswith("transform"))
    return s, free


if __name__ == "__main__":
    materials()
    props()
    s, free = forest()
    s.save("floresta_world")
    (ROOT / "scenes/floresta.tscn").write_text((ROOT / "scenes/cidade.tscn").read_text().replace("cidade_world", "floresta_world").replace('"Cidade"', '"Floresta"'))
    for z in range(-146, 8, 2):
        print(f"{z:5}", "".join("." if (x, z) in free else " " for x in range(-62, 68)))
