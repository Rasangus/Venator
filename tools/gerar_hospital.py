"""Gera scenes/hospital_world.tscn e as peças dele em scenes/props/. Uso: python3 tools/gerar_hospital.py
Sobrescreve o que foi editado à mão nesses arquivos."""
import random

from gerar_cidade import ROOT, WARM, Scene, cells, group, places, xf

rnd = random.Random(11)
CANDLE = "1, 0.72, 0.4"
HEIGHT = 4


def item(s, scene, pos, r, scale):
    """Arma deitada dentro do nó Item."""
    s.inst(scene.split("/")[1].capitalize(), scene, (0, 0, 0), parent="Item")
    s.nodes[-1] = s.nodes[-1].split("\ntransform")[0] + "\ntransform = " + xf(pos, r, scale)


# --- Peças ---

def bed(s, parent=".", tidy=False):
    """Cabeceira em -Z."""
    for z, h in ((-1.02, 1.15), (1.02, .75)):
        for x in (-.44, .44):
            s.mesh("Pe", (.07, h, .07), "ferro", (x, h / 2, z), parent=parent)
        for y in (h - .05, h - .4):
            s.mesh("Barra", (.9, .06, .06), "ferro", (0, y, z), parent=parent)
        s.mesh("Barra", (.05, .4, .05), "ferro", (0, h - .2, z), parent=parent)
    s.mesh("Estrado", (.9, .08, 2), "ferro", (0, .36, 0), parent=parent)
    s.mesh("Colchao", (.86, .2, 1.94), "pedra", (0, .49, 0), parent=parent)
    s.mesh("Travesseiro", (.6, .14, .36), "aco", (0, .64, -.74), (8, 0, 0), parent=parent)
    if tidy:
        s.mesh("Coberta", (.94, .1, 1.2), "reboco_verde", (0, .6, .36), parent=parent)
    else:
        s.mesh("Lencol", (.96, .12, .75), "aco", (.05, .6, .5), (0, 9, 3), parent=parent)
        s.mesh("Mancha", (.5, .02, .6), "faixa", (.03, .6, -.1), (0, 20, 0), parent=parent)


def props():
    for name, tidy in (("leito", False), ("leito_arrumado", True)):
        s = Scene("Leito", "StaticBody3D")
        bed(s, tidy=tidy)
        s.solid((1, 1.2, 2.1), (0, .6, 0))
        s.save(f"props/{name}")

    s = Scene("LeitoTombado", "StaticBody3D")
    s.node("Tombado", "Node3D", transform=xf((.5, .5, 0), (0, 0, 97)))
    bed(s, "Tombado")
    s.nodes = [n for n in s.nodes if 'name="Travesseiro"' not in n]
    s.mesh("Travesseiro", (.6, .14, .36), "aco", (-.9, .08, -.5), (0, 30, 0))
    s.solid((1.3, 1.2, 2.1), (0, .6, 0))
    s.save("props/leito_tombado")

    s = Scene("Biombo", "StaticBody3D")
    for i, a in enumerate((28, -28, 28)):
        x = -.95 + i * .95
        s.mesh("Quadro", (1.02, 1.8, .05), "madeira", (x, .98, 0), (0, a, 0))
        s.mesh("Pano", (.88, 1.5, .08), "pedra", (x, 1, 0), (0, a, 0))
    s.mesh("Mancha", (.3, .6, .1), "faixa", (.95, .95, 0), (0, 28, 0))
    s.solid((2.9, 1.9, .5), (0, .95, 0))
    s.save("props/biombo")

    s = Scene("Castical", "StaticBody3D")
    s.mesh("Base", (.2, .26, .1, 7), "ferro", (0, .05, 0), kind="cyl")
    s.mesh("Haste", (.06, 1.35, .06), "ferro", (0, .7, 0))
    s.mesh("Braco", (.62, .06, .06), "ferro", (0, 1.3, 0))
    for x, h in ((-.28, .2), (0, .3), (.28, .15)):
        s.mesh("Vela", (.05, .05, h, 6), "moldura", (x, 1.33 + h / 2, 0), kind="cyl")
        s.mesh("Chama", (.07, .13, .07), "lampiao_luz", (x, 1.4 + h, 0))
    s.light("Luz", (0, 1.9, 0), CANDLE, 1.5, 6)
    s.solid((.4, 1.6, .4), (0, .8, 0))
    s.save("props/castical_de_pe")

    s = Scene("Armario", "StaticBody3D")
    s.mesh("Fundo", (2, 2.5, .1), "madeira", (0, 1.25, -.2))
    for x in (-1, 1):
        s.mesh("Lado", (.1, 2.5, .5), "madeira", (x, 1.25, 0))
    colors = ("reboco_verde", "faixa", "aco", "moldura", "rio_predio", "reboco_ocre")
    for i, y in enumerate((.1, .75, 1.4, 2.05)):
        s.mesh("Prateleira", (2, .08, .5), "couro", (0, y, 0))
        x = -.8
        while x < .85 and i:
            h = rnd.uniform(.2, .42)
            if rnd.random() < .75:
                s.mesh("Frasco", (.07, .1, h, 6), rnd.choice(colors[:4]), (x, y + .04 + h / 2, rnd.uniform(-.05, .1)), kind="cyl")
            x += rnd.uniform(.22, .34)
    s.mesh("Topo", (2.2, .12, .6), "madeira", (0, 2.55, 0))
    s.solid((2.1, 2.5, .6), (0, 1.25, 0))
    s.save("props/armario_frascos")

    s = Scene("Balcao", "StaticBody3D")
    s.mesh("Corpo", (3.4, 1, .8), "madeira", (0, .5, 0))
    s.mesh("Tampo", (3.6, .1, 1), "couro", (0, 1.05, 0))
    for x in (-1.1, 0, 1.1):
        s.mesh("Almofada", (.85, .6, .06), "couro", (x, .5, .42))
    s.mesh("Livro", (.5, .08, .36), "moldura", (-.6, 1.14, .05), (0, 20, 0))
    s.mesh("Livro", (.34, .1, .44), "faixa", (.5, 1.15, -.1), (0, -12, 0))
    s.mesh("Campainha", (.03, .1, .1, 7), "latao", (1.2, 1.15, .1), kind="cyl")
    s.solid((3.5, 1.3, .9), (0, .65, 0))
    s.save("props/balcao")

    s = Scene("Bancada", "StaticBody3D")
    s.mesh("Tampo", (2.4, .08, .8), "pedra", (0, .95, 0))
    for x in (-1.1, 1.1):
        for z in (-.3, .3):
            s.mesh("Pe", (.08, .92, .08), "madeira", (x, .46, z))
    for x, h, m in ((-.9, .3, "reboco_verde"), (-.6, .2, "faixa"), (-.35, .36, "aco"), (.9, .25, "reboco_ocre")):
        s.mesh("Frasco", (.06, .1, h, 6), m, (x, 1 + h / 2, -.15), kind="cyl")
    s.mesh("Serra", (.7, .03, .1), "aco", (.3, 1.01, .15), (0, 25, 0))
    s.mesh("Cabo", (.2, .05, .12), "madeira", (.7, 1.02, -.03), (0, 25, 0))
    s.solid((2.5, 1.2, .9), (0, .6, 0))
    s.save("props/bancada")

    # Mesa de mármore com um morto coberto.
    s = Scene("LajeMorto", "StaticBody3D")
    s.mesh("Base", (.6, .7, 1.3), "pedra_fuligem", (0, .35, 0))
    s.mesh("Tampo", (1.1, .16, 2.2), "pedra", (0, .78, 0))
    for size, pos in (((.34, .26, .34), (0, .98, -.82)), ((.66, .3, .8), (0, 1, -.25)), ((.56, .24, .9), (0, .97, .5)), ((.44, .34, .2), (0, 1.02, .98))):
        s.mesh("Lencol", size, "aco", pos)
    s.mesh("Mancha", (.34, .02, .4), "faixa", (.05, 1.155, -.25), (0, 12, 0))
    s.mesh("Braco", (.1, .5, .12), "pele", (.6, .68, -.2), (0, 0, 8))
    s.solid((1.15, 1.2, 2.25), (0, .6, 0))
    s.save("props/laje_morto")

    s = Scene("LajeVazia", "StaticBody3D")
    s.mesh("Base", (.6, .7, 1.3), "pedra_fuligem", (0, .35, 0))
    s.mesh("Tampo", (1.1, .16, 2.2), "pedra", (0, .78, 0))
    s.mesh("Lencol", (.9, .06, .8), "aco", (.25, .88, .5), (0, 14, -3))
    s.mesh("Lencol", (.06, .7, .8), "aco", (.6, .55, .55), (0, 14, 0))
    s.mesh("Mancha", (.6, .02, .9), "faixa", (-.05, .87, -.4), (0, 8, 0))
    s.solid((1.15, 1.2, 2.25), (0, .6, 0))
    s.save("props/laje_vazia")

    # Arquibancada de madeira da sala de cirurgia.
    s = Scene("Arquibancada", "StaticBody3D")
    for i in range(3):
        s.mesh("Degrau", (6, .5 * (i + 1), .9), ("madeira", "couro")[i % 2], (0, .25 * (i + 1), -.45 - i * .9))
    s.mesh("Corrimao", (6, .1, .1), "latao", (0, 1, .1))
    for x in (-2.9, -1, 1, 2.9):
        s.mesh("Balaustre", (.1, 1, .1), "madeira", (x, .5, .1))
    s.solid((6, 2, 2.9), (0, 1, -1.35))
    s.save("props/arquibancada")

    s = Scene("Cadeira", "StaticBody3D")
    s.mesh("Assento", (.5, .07, .5), "madeira", (0, .5, 0))
    for x in (-.2, .2):
        for z in (-.2, .2):
            s.mesh("Pe", (.06, .5, .06), "madeira", (x, .25, z))
    s.mesh("Encosto", (.5, .6, .06), "madeira", (0, .85, -.22))
    s.solid((.5, 1, .5), (0, .5, 0))
    s.save("props/cadeira")

    # Revólver sobre a mesa de cirurgia; o cirurgião caiu ao lado.
    s = Scene("MesaCirurgia", "Node3D", "pickup", label='"Pegar revólver"', radius=3)
    s.node("Mesa", "StaticBody3D")
    s.mesh("Coluna", (.3, .45, .8, 8), "ferro", (0, .4, 0), kind="cyl", parent="Mesa")
    s.mesh("Tampo", (2.4, .14, 1), "madeira", (0, .86, 0), parent="Mesa")
    s.mesh("Mancha", (1.1, .02, .7), "faixa", (-.3, .94, 0), (0, 10, 0), parent="Mesa")
    for x in (-.75, .55):
        s.mesh("Correia", (.12, .03, 1.06), "couro", (x, .95, 0), parent="Mesa")
    s.solid((2.4, 1.2, 1), (0, .6, 0), parent="Mesa")
    s.node("Item", "Node3D")
    item(s, "weapons/revolver", (.35, .98, .25), (0, 30, 90), 1.7)
    s.light("Brilho", (.2, 1.7, .5), WARM, 1.8, 2.8, "Item")
    s.save("props/mesa_cirurgia")

    # Névoa que fecha o pátio na luta.
    s = Scene("Nevoa", "StaticBody3D", "fog_wall")
    mist = s.subres("ShaderMaterial", f'render_priority = 1\nshader = {s.res("Shader", "res://shaders/fog_wall.gdshader")}')
    quad = s.subres("QuadMesh", "size = Vector2(4, 3.6)")
    for z in (-.25, 0, .25):
        s.node("Veu", "MeshInstance3D", transform=xf((0, 1.8, z)), material_override=mist, cast_shadow=0, mesh=quad)
    s.solid((4, 5, .6), (0, 2.5, 0))
    s.save("props/nevoa")


# --- Mapa: áreas livres (x0, x1, z0, z1). Norte é -Z. ---
OPEN = {
    "saguao": (-8, 8, -12, 0),
    "porta_enfermaria": (-11, -8, -8, -5),
    "enfermaria": (-25, -11, -28, -2),
    "porta_corredor": (-20, -17, -31, -28),
    "corredor": (-25, 20, -36, -31),
    "eixo": (-2, 2, -31, -12),
    "porta_botica": (2, 5, -23, -20),
    "botica": (5, 15, -26, -16),
    "porta_cirurgia": (20, 23, -35, -32),
    "cirurgia": (23, 39, -42, -26),
    "porta_necroterio": (29, 32, -45, -42),
    "necroterio": (23, 38, -59, -45),
    "porta_patio": (-2, 2, -42, -36),
    "patio": (-14, 14, -66, -42),
    "saida": (-2, 2, -76, -66),
    # Oeste: isolamento, claustro e gabinete do diretor.
    "porta_isolamento": (-28, -25, -35, -32),
    "isolamento": (-52, -28, -40, -22),
    "porta_claustro": (-42, -38, -46, -40),
    "claustro": (-60, -32, -72, -46),
    "porta_refeitorio": (-50, -47, -75, -72),
    "refeitorio": (-58, -38, -90, -75),
    "porta_diretor": (-32, -29, -62, -59),
    "diretor": (-29, -17, -70, -52),
    "volta_diretor": (-24, -20, -52, -36),
    # Leste: capela, passagem de serviço e lavanderia.
    "porta_capela": (38, 41, -54, -51),
    "capela": (41, 59, -66, -44),
    "servico": (43, 47, -44, -21),
    "lavanderia": (19, 47, -21, -4),
    "volta_lavanderia": (15, 19, -21, -17),
    "porta_caldeira": (47, 50, -13, -10),
    "caldeira": (50, 62, -20, -4),
}
FLOOR = {"enfermaria": "assoalho", "botica": "assoalho", "patio": "calcamento", "porta_patio": "laje", "saida": "calcamento",
         "necroterio": "laje", "porta_necroterio": "laje", "claustro": "calcamento", "diretor": "assoalho", "refeitorio": "assoalho",
         "porta_capela": "laje", "capela": "marmore", "servico": "laje", "caldeira": "laje", "porta_caldeira": "laje", "lavanderia": "laje"}
WALL = {"enfermaria": "reboco_verde", "cirurgia": "reboco_verde", "patio": "pedra", "necroterio": "pedra_escura",
        "isolamento": "reboco_verde", "claustro": "pedra", "refeitorio": "reboco_ocre", "diretor": "papel_verde", "capela": "pedra", "caldeira": "pedra_escura"}
NAMES = {"saguao": "Saguão", "enfermaria": "Enfermaria", "botica": "Botica", "cirurgia": "Cirurgia", "necroterio": "Necrotério", "patio": "Pátio",
         "isolamento": "Isolamento", "claustro": "Claustro", "refeitorio": "Refeitório", "diretor": "Gabinete de Matteo", "capela": "Capela",
         "lavanderia": "Lavanderia", "caldeira": "Caldeiras"}
ZONES = ("isolamento", "claustro", "capela")


def hospital():
    s = Scene("Hospital", "Node3D", "hospital", foe_strength=1.25, stage_name='"Hospital"', stage_subtitle='"Onde a praga começou"', ambience='"hospital_noite"')
    s.inst("Clima", "clima", (0, 0, 0))
    s.nodes[-1] = s.nodes[-1].split("\ntransform")[0]

    s.node("Chao", "StaticBody3D")
    free = set()
    for name, (x0, x1, z0, z1) in OPEN.items():
        free |= cells(x0, x1, z0, z1)
        size, at = (x1 - x0, 1, z1 - z0), ((x0 + x1) / 2, -.5, (z0 + z1) / 2)
        s.mesh(name.capitalize(), size, FLOOR.get(name, "ladrilho"), at, parent="Chao")
        s.solid(size, at, parent="Chao")

    s.node("Edificios", "Node3D")
    built = walls(s, free)
    # A porta por onde Matteo entrou, na parede do sul.
    name, x0, x1, z0, z1 = next(b for b in built if b[1] <= 0 < b[2] and b[3] == 0)
    for x in (-.8, .8):
        s.mesh("Porta", (1.5, 3.4, .2), "madeira_predio", (x - (x0 + x1) / 2, 1.7, -.5), parent=name)
    lintels(s)
    windows(s, built)
    furnish(s)
    return s, free


def hospital_height(rooms, z):
    return HEIGHT + (.6 if {"patio", "saguao", "claustro", "capela"} & set(rooms) else 0)


def walls(s, free, areas=OPEN, mats=WALL, height=hospital_height, trim="madeira_predio", also=lambda rooms, z: []):
    """Cada parede é um prédio próprio, de até 7 m, para só abrir o trecho que tampa a vista.
    `also` dá outros cômodos, não vizinhos, em que ela também se abre."""
    built = []
    left = {(x + dx, z + dz) for x, z in free for dx in (-1, 0, 1) for dz in (-1, 0, 1)} - free
    side = [(name, cells(x0 - 1, x1 + 1, z0 - 1, z1 + 1)) for name, (x0, x1, z0, z1) in areas.items()]
    while left:
        x, z = min(left, key=lambda c: (c[1], c[0]))
        x1 = x + 1
        while (x1, z) in left and x1 - x < 7:
            x1 += 1
        z1 = z + 1
        while z1 - z < 7 and all((c, z1) in left for c in range(x, x1)):
            z1 += 1
        body = cells(x, x1, z, z1)
        left -= body
        rooms = [name for name, around in side if around & body]
        mat = next((mats[r] for r in rooms if r in mats), "pedra_escura")
        w, d = x1 - x, z1 - z
        # Paredes ao sul e ao leste de um cômodo ficam entre ele e a câmera.
        near = [f"Rect2({areas[r][0]}, {areas[r][2]}, {areas[r][1] - areas[r][0]}, {areas[r][3] - areas[r][2]})"
                for r in [*rooms, *also(rooms, z)] if z >= areas[r][3] or x >= areas[r][1]]
        h = height(rooms, z)
        name = s.node("Parede", "StaticBody3D", "Edificios", transform=xf(((x + x1) / 2, 0, (z + z1) / 2)),
                      script=s.res("Script", "res://scripts/building.gd"),
                      opens_for=f"Array[Rect2]([{', '.join(near)}])")
        s.mesh("Parede", (w, h, d), mat + "_predio", (0, h / 2, 0), parent=name)
        if h > 1.5:
            s.mesh("Lambri", (w + .06, 1.15, d + .06), "pedra_fuligem_predio", (0, .575, 0), parent=name)
            s.mesh("Friso", (w + .12, .1, d + .12), trim, (0, 1.2, 0), parent=name)
        s.mesh("Topo", (w, .2, d), "cartola_predio", (0, h + .1, 0), parent=name)
        s.solid((w, h, d), (0, h / 2, 0), parent=name)
        built.append((name, x, x1, z, z1))
    return built


def frame(s, x, z, width, depth, turned=False):
    """Batente de madeira em uma passagem."""
    name = s.node("Batente", "Node3D", "Edificios", transform=xf((x, 0, z), (0, 90 if turned else 0, 0)))
    s.nodes[-1] = s.nodes[-1].replace('type="Node3D"', 'type="StaticBody3D"') + f'\nscript = {s.res("Script", "res://scripts/building.gd")}'
    s.mesh("Verga", (width, 1, depth), "madeira_predio", (0, 3.55, 0), parent=name)
    for side in (-1, 1):
        s.mesh("Ombreira", (.16, 3.1, depth + .16), "madeira_predio", (side * (width / 2 - .02), 1.55, 0), parent=name)


def lintels(s):
    frame(s, -9.5, -6.5, 3, 3.1, True)
    frame(s, -18.5, -29.5, 3, 3.1)
    frame(s, 3.5, -21.5, 3, 3.1, True)
    frame(s, 21.5, -33.5, 3, 3.1, True)
    frame(s, 30.5, -43.5, 3, 3.1)
    frame(s, -26.5, -33.5, 3, 3.1, True)
    frame(s, -48.5, -73.5, 3, 3.1)
    frame(s, -30.5, -60.5, 3, 3.1, True)
    frame(s, 39.5, -52.5, 3, 3.1, True)
    frame(s, 48.5, -11.5, 3, 3.1, True)


def mount(s, built, x, z, west, pieces):
    """Peças em uma parede virada para a câmera: do norte (Z+) ou do oeste (X+). Somem junto com ela."""
    name, x0, x1, z0, z1 = next(b for b in built if b[1] <= x - .01 * west <= b[2] and b[3] <= z - .01 * (not west) <= b[4])
    x, z = x - (x0 + x1) / 2, z - (z0 + z1) / 2
    for label, size, mat, y in pieces:
        s.mesh(label, size, mat, (x + .05 * west, y, z + .05 * (not west)), (0, 90 if west else 0, 0), parent=name)


def windows(s, built):
    def window(x, z, west, lit=False):
        mount(s, built, x, z, west, (("Moldura", (1.3, 2, .16), "moldura_predio", 2.5),
                           ("Vidro", (1, 1.7, .22), "janela_acesa_predio" if lit else "rio_predio", 2.5),
                           ("Montante", (.08, 1.7, .26), "moldura_predio", 2.5), ("Montante", (1, .08, .26), "moldura_predio", 2.7)))

    def cross(x, z, west):
        mount(s, built, x, z, west, (("Cruz", (.16, 1.3, .16), "latao_predio", 2.6), ("Cruz", (.8, .16, .16), "latao_predio", 2.9)))

    for z in (-5, -10, -15, -20, -25):
        window(-25, z, True)
    for x in (-23, -13):
        window(x, -28, False)
    for x in (-5.5, 5.5):
        window(x, -12, False)
    for x in (-12, -6, 6, 12, 17):
        window(x, -36, False)
    for x in (26, 36):
        window(x, -42, False)
    for x in (-10.5, -6, 6, 10.5):
        window(x, -66, False, lit=x == 6)
    for z in (-62, -50, -46):
        window(-14, z, True, lit=z == -50)
    window(23, -52, True)
    for z in (-37, -31, -25):
        window(-52, z, True)
    for z in (-68, -61, -54, -49):
        window(-60, z, True, lit=z == -54)
    for x in (-57, -53, -43, -36):
        window(x, -72, False)
    for x in (-54, -48, -42):
        window(x, -90, False)
    for z in (-67, -57):
        window(-29, z, True)
    window(-23, -70, False, lit=True)
    for x in (44, 56):
        window(x, -66, False, lit=True)
    for z in (-62, -47):
        window(41, z, True)
    for x in (24, 30, 36):
        window(x, -21, False)
    window(19, -10, True)
    window(56, -20, False)
    # Emblema da Ordem de São Miguel, de Matteo: a espada do arcanjo entre duas asas, sobre um escudo.
    def order(x, z, west):
        mount(s, built, x, z, west, (("Escudo", (1.5, 1.7, .12), "faixa_predio", 2.7), ("Borda", (1.7, .14, .18), "latao_predio", 3.5),
                                     ("Borda", (1.7, .14, .18), "latao_predio", 1.9), ("Lamina", (.14, 1.3, .2), "aco_predio", 2.55),
                                     ("Guarda", (.6, .12, .22), "latao_predio", 3.05), ("Punho", (.12, .3, .2), "latao_predio", 3.25)))
        for side in (-1, 1):
            for i in range(3):
                d = side * (.3 + i * .14)
                mount(s, built, x + (0 if west else d), z + (d if west else 0), west,
                      (("Asa", (.1, .7 - i * .16, .18), "moldura_predio", 2.75 + i * .1),))
    order(-29, -61 + 8, True)
    order(50, -66, False)
    cross(-15.2, -28, False)
    cross(-8, -2.5, True)
    cross(27, -59, False)


def passage(s, name, prop, pos, ry, label, **extra):
    """Portão filho direto da fase e, em Passagens, o que se usa para abri-lo. O lado de abrir é o +Z local da passagem."""
    gate = s.inst("Fecho" + name, f"props/{prop}", pos, ry)
    n = s.unique("Passagens", name)
    s.put(f'[node name="{n}" type="Node3D" parent="Passagens" node_paths=PackedStringArray("blocker")]',
          {"transform": xf(pos, (0, ry, 0)), "script": s.res("Script", "res://scripts/barrier.gd"),
           "blocker": f'NodePath("../../{gate}")', "label": f'"{label}"', "radius": 2.8, **extra})


def furnish(s):
    s.node("Objetos", "Node3D")

    def put(name, prop, *spots):
        for x, z, *r in spots:
            s.inst(name, f"props/{prop}", (x, 0, z), r[0] if r else 0, "Objetos")

    # Saguão.
    put("Balcao", "balcao", (3.9, -10.2))
    put("Cadeira", "cadeira", (4.2, -11.3), (7.2, -3, -90), (7.2, -4.2, -75), (5.6, -1.2, 160))
    put("Castical", "castical_de_pe", (6.9, -10.9), (-7.2, -11), (-7.2, -1, 90))
    put("Biombo", "biombo", (-5.3, -10.6, 15))
    put("LeitoTombado", "leito_tombado", (6.4, -6.9, 25))
    # Enfermaria: duas fileiras de leitos, com falhas.
    for i, z in enumerate((-4.8, -8.2, -11.4, -14.6, -17.8, -21, -24.2)):
        kind = ("leito", "leito_arrumado", "leito", "leito", None, "leito_arrumado", "leito")[i]
        if kind:
            put("Leito", kind, (-23.7, z, 90 + rnd.uniform(-4, 4)))
        kind = (None, None, "leito_arrumado", None, "leito", "leito", "leito_arrumado")[i]
        if kind:
            put("Leito", kind, (-12.3, z, -90 + rnd.uniform(-4, 4)))
    put("LeitoTombado", "leito_tombado", (-14.4, -14.8, 65), (-21.4, -18.4, -20))
    put("Biombo", "biombo", (-21.5, -13, 80), (-14.6, -19.4, 95), (-21.6, -6.5, 100))
    put("Castical", "castical_de_pe", (-24.3, -6.5), (-11.8, -13), (-24.3, -16.2), (-11.9, -26.9))
    # Corredor e eixo.
    put("Castical", "castical_de_pe", (-24.2, -35.2), (-7.5, -35.4), (9, -35.4), (1.4, -30.3, 90), (-1.5, -19.5, 90))
    put("Cadeira", "cadeira", (-10, -35.3), (-9.2, -35.3, 10), (14.6, -31.7, 180), (1.5, -26, -90))
    put("LeitoTombado", "leito_tombado", (-13.3, -32.5, 70))
    put("Leito", "leito", (13, -35, 88), (-1.1, -24.5, 2))
    put("Armario", "armario_frascos", (18, -35.6))
    # Botica.
    put("Armario", "armario_frascos", (7, -25.5), (9.6, -25.5), (12.8, -25.5), (5.4, -18.2, 90))
    put("Bancada", "bancada", (9.6, -21.4))
    put("Balcao", "balcao", (12.3, -17.6, 90))
    put("Castical", "castical_de_pe", (14.3, -25.2), (5.8, -16.8))
    # Sala de cirurgia.
    put("Arquibancada", "arquibancada", (35.7, -39.05))
    put("Bancada", "bancada", (25, -41.3), (38.3, -31, -90))
    put("Armario", "armario_frascos", (23.5, -38.5, 90), (23.5, -28.4, 90))
    put("Biombo", "biombo", (26.5, -28, 20))
    put("Castical", "castical_de_pe", (28.6, -36.2), (33.6, -31.2), (38.2, -27), (28.2, -31))
    # Necrotério.
    for x, z, kind in ((26.5, -48.5, "laje_morto"), (26.5, -52.3, "laje_vazia"), (26.5, -56.3, "laje_morto"),
                       (34.6, -48.5, "laje_vazia"), (34.6, -52.3, "laje_morto"), (34.6, -56.3, "laje_vazia")):
        put("Laje", kind, (x, z, 90 if x < 30 else -90))
    put("Castical", "castical_de_pe", (23.7, -46), (37.2, -58.2), (23.8, -58.2))
    put("Barris", "barris", (36.8, -46.2))
    # Isolamento: duas fileiras de celas arrombadas.
    for x in (-49, -44.6, -40.2, -35.8, -31.4):
        put("Cela", "cela", (x, -26.6))
        put("Biombo", "biombo", (x + 2.2, -24.3, 90))
        put("Leito", ("leito", "leito_tombado")[int(x) % 2], (x - .9, -23.8, rnd.uniform(-6, 6)))
    put("Castical", "castical_de_pe", (-51.2, -39), (-36, -39.3), (-28.8, -28), (-43.5, -39.3))
    put("LeitoTombado", "leito_tombado", (-33, -35.5, 40))
    put("Cadeira", "cadeira", (-47, -33, 120), (-37.5, -30, 30))
    put("Armario", "armario_frascos", (-31.5, -39.5))
    # Claustro: galeria de pilares em volta do jardim.
    for x in (-54.5, -50, -42, -37.5):
        put("Pilar", "pilar", (x, -51.5), (x, -66.5))
    for z in (-56.5, -61.5):
        put("Pilar", "pilar", (-54.5, z), (-37.5, z))
    put("Fonte", "fonte", (-46, -59))
    put("Arvore", "arvore", (-51.5, -63.8, 30), (-40.5, -54.5, 170))
    put("Lapide", "lapide_cruz", (-51.5, -55, 70), (-41, -63.8, -80))
    put("Lapide", "lapide", (-49.5, -64.2, 10))
    put("Banco", "banco_igreja", (-57, -71, 180), (-33.2, -51, 90), (-33.2, -69, 90))
    put("Lampiao", "lampiao", (-58.8, -47.2), (-33.2, -47.2), (-58.8, -70.8), (-34, -63.5))
    # Refeitório.
    put("MesaBanquete", "mesa_banquete", (-49, -83.5))
    for x in (-52.5, -49.5, -46):
        put("Cadeira", "cadeira", (x, -85.2, rnd.uniform(-20, 20)), (x, -81.8, 180 + rnd.uniform(-20, 20)))
    put("Lareira", "lareira", (-54, -89.3))
    put("Balcao", "balcao", (-42, -88.8))
    put("Armario", "armario_frascos", (-46, -89.5))
    put("Castical", "castical_de_pe", (-57.2, -76), (-38.8, -76.2), (-38.8, -87))
    # Gabinete do diretor.
    put("Estante", "estante", (-27.2, -69.5), (-18.7, -69.5), (-28.5, -65, 90))
    put("Cadeira", "cadeira", (-22.6, -68.4), (-23.8, -63.6, 170))
    put("Globo", "globo", (-18.5, -58))
    put("Castical", "castical_de_pe", (-27.6, -53), (-18, -66), (-20.7, -38.2))
    put("LeitoTombado", "leito_tombado", (-27, -56.3, 10))
    # Capela.
    put("Altar", "altar", (50, -63.6))
    for z in (-58.4, -55.2, -48.6):
        put("Banco", "banco_igreja", (46.6, z, 180 + rnd.uniform(-5, 5)), (53.4, z, 180 + rnd.uniform(-5, 5)))
    put("Banco", "banco_igreja", (54, -51.6, 130))
    put("Castical", "castical_de_pe", (42, -64.8), (58, -64.8), (58, -45.2), (42, -45.5))
    put("Estatua", "estatua", (43.2, -61), (56.8, -61))
    # Passagem de serviço e lavanderia.
    put("Barris", "barris", (46, -34))
    put("Sacas", "sacas", (43.9, -27.5, 90))
    put("Castical", "castical_de_pe", (46.5, -39), (43.5, -24))
    put("Tina", "tina_agua", (40, -17.5), (40, -8), (35.5, -18))
    put("Tina", "tina_cal", (30.5, -6.3), (26, -6.3))
    put("Varal", "varal_lencois", (24, -16.5, 12), (30, -15, -8), (26.5, -11.5, 6), (34.2, -11, 90))
    put("Caixotes", "caixotes", (21, -5.6, 20), (45.6, -5.4))
    put("Castical", "castical_de_pe", (19.8, -14), (32.8, -20), (38, -4.9), (46.2, -18.5))
    # Caldeiras.
    put("Caldeira", "caldeira", (53.4, -18.2), (58.8, -18.2))
    put("Sacas", "sacas", (60.5, -6, 60), (51.5, -5.4))
    put("Barris", "barris", (60.8, -12.5, 90))
    # Pátio: o centro fica livre para a luta.
    put("Coluna", "coluna", (-11, -46), (-11, -62))
    put("Arvore", "arvore", (-12, -54, 40), (12.3, -53, 200))
    put("Poco", "poco", (9.8, -57.8, 20))
    put("Lapide", "lapide", (-12.2, -58.5, 90), (-12.2, -50.2, 84))
    put("Lapide", "lapide_cruz", (12.4, -49.5, -90),)
    put("Lampiao", "lampiao", (-3.4, -65.2), (3.4, -65.2), (-3.4, -42.8), (3.4, -42.8))
    put("LampiaoApagado", "lampiao_apagado", (-13, -65), (13, -43))
    put("Lampiao", "lampiao", (1.5, -71))

    for kind, x, z, a in (("criada", 1.8, -9.3, 20), ("velho", -19.6, -9.8, 130), ("dama", -16.5, -22.4, 60), ("operario", 7, -33, 80),
                          ("criada", -17, -33.8, 200), ("guarda", -1.95, -28.3, -90), ("cavalheiro", 30.9, -35.6, 120),
                          ("guarda", 22.6 + .45, -49.8, -90), ("operario", 0, -54.3, 75), ("velho", -45.5, -36.6, 50), ("criada", -38.6, -24.4, 10),
                          ("dama", -44.5, -49, 80), ("operario", -56.6, -58, 180), ("criada", -41.5, -79, 220), ("cavalheiro", -50, -78.2, 90), ("velho", -24.5, -58.5, 300),
                          ("dama", 49.6, -52, 10), ("velho", 56.4, -56.8, 80), ("criada", 37.6, -14, 140), ("operario", 29.4, -18.7, 60), ("operario", 56.5, -9.5, 200),
                          ("dama", -5.4, -61, 20), ("velho", 6.3, -48.6, 250)):
        s.inst("Corpo", f"props/corpos/{kind}", (x, 0, z), a, "Objetos")

    s.node("Neblina", "Node3D")
    mist = s.subres("ShaderMaterial", f'render_priority = 1\nshader = {s.res("Shader", "res://shaders/mist.gdshader")}\nshader_parameter/amount = 0.45\nshader_parameter/strength = 0.3')
    for name, size, pos in (("Patio", (28, 24), (0, .5, -54)), ("Claustro", (28, 26), (-46, .5, -59)), ("Necroterio", (15, 14), (30.5, .4, -52))):
        m = s.subres("PlaneMesh", f"size = Vector2({size[0]}, {size[1]})")
        s.node(name, "MeshInstance3D", "Neblina", transform=xf(pos), material_override=mist, cast_shadow=0, mesh=m)

    # Portões são filhos diretos da fase: ficam fora do mapa de caminhos.
    s.node("Passagens", "Node3D")

    passage(s, "Atalho", "grade", (0, 0, -14), 180, "Abrir o portão", one_way="true")
    passage(s, "PortaoPatio", "grade", (0, 0, -37), 0, "Examinar o portão")
    s.inst("PortaoMansao", "props/portao", (0, 0, -67.5))
    passage(s, "AtalhoDiretor", "grade", (-22, 0, -41), 180, "Abrir o portão", one_way="true")
    passage(s, "AtalhoLavanderia", "grade", (17, 0, -19), 90, "Abrir o portão", one_way="true")
    s.inst("Nevoa", "props/nevoa", (0, 0, -42.4))

    s.inst("Fogueira", "props/fogueira", (-3.6, 0, -5.6))
    s.inst("Revolver", "props/mesa_cirurgia", (31, 0, -33.6), 0)
    s.inst("FogueiraClaustro", "props/fogueira", (-36.5, 0, -48.6))
    s.inst("FogueiraCapela", "props/fogueira", (44.6, 0, -63.8))
    s.inst("Chave", "props/corpo_chave", (51.6, 0, -60.3), 160)
    s.inst("ChaveDiretor", "props/mesa_diretor", (-22.6, 0, -66.6))
    s.inst("Besta", "props/besta_no_caixote", (30.4, 0, -57.3))
    for x, z, a in ((-40, -83, -90), (56.5, -6, 180)):
        s.inst("Maleta", "props/maleta", (x, 0, z), a)
    s.inst("Cruz", "props/cruz", (47.2, 0, -62.2))
    s.inst("AguaBenta", "props/agua_benta", (52.8, 0, -62.2))
    s.inst("FogoGrego", "props/fogo_grego", (-56.8, 0, -86.5), 90)
    s.inst("Frasco", "props/frasco_extra", (12.6, 0, -22), 200)

    s.node("Encontros", "Node3D")

    group(s, "Entrada", 7, ((-18.4, -9, 40),))
    group(s, "Enfermaria", 8, ((-17.2, -21.2, 30), (-18.5, -24.5, 180, "c")))
    group(s, "CorredorOeste", 7.5, ((-16, -33.2, 20), (-5, -33.5, -90)))
    group(s, "CorredorLeste", 7.5, ((6.2, -32.4, 200), (16.5, -33.5, 90)))
    group(s, "Botica", 6.5, ((8.5, -23.4, 180),), feeding=False)
    group(s, "Cirurgia", 7.5, ((31.2, -36.7, 180),))
    group(s, "Emboscada", 8, ((25, -36.5, -90), (36.5, -28.2, 90, "c"), (29.5, -27.3, 180)), feeding=False, ambush="true")
    group(s, "Necroterio", 7.5, ((30.5, -51, 180), (28.9, -55.3, 20), (36.6, -54.4, 90, "s")), feeding=False)
    group(s, "Lobisomem", 11, ((0, -55.5, 180),), foe="lobisomem", boss="true")

    group(s, "Isolamento", 8, ((-41, -34, -90), (-45, -31.5, -60)))
    group(s, "IsolamentoCelas", 7, ((-48.6, -29, 180, "c"), (-50.5, -35, -90, "c"), (-40, -29.3, 90, "s")), feeding=False)
    group(s, "Claustro", 8.5, ((-46.4, -53.6, 180), (-50.5, -59, -90), (-42, -61, 90, "v")))
    group(s, "ClaustroFundo", 8, ((-46, -69.3, 180, "M"), (-52, -69, 90)), feeding=False)
    group(s, "Refeitorio", 8, ((-44.5, -79, 180), (-55.5, -80, -60), (-42.5, -85.5, 90, "c")))
    group(s, "Diretor", 8, ((-18.7, -54.5, -30), (-27.3, -60, -90), (-19, -62, 90, "c")), feeding=False, ambush="true")
    group(s, "VoltaDiretor", 7, ((-22.6, -46.5, 180, "c"), (-21.3, -48, 180, "c")), feeding=False)
    group(s, "CapelaBancos", 8, ((50, -50, -60), (50, -56, 180), (56.4, -54, 90, "v")))
    group(s, "Capela", 8, ((56, -47, 120, "M"), (46, -46.3, 180), (57, -59.5, 90)), feeding=False, ambush="true")
    group(s, "Servico", 7, ((45.6, -31, 180, "c"), (44.4, -33, 180, "c")), feeding=False)
    group(s, "Lavanderia", 8, ((36, -14, 90), (32, -18, 60), (28, -8.6, 90, "s")))
    group(s, "LavanderiaFundo", 7.5, ((22.5, -11, -90, "M"),), feeding=False)
    group(s, "Caldeira", 7, ((55.8, -13.5, 90), (57, -10.2, 90, "s")))

    places(s, OPEN, NAMES, ZONES)

    s.inst("Player", "player", (0, .1, -2), camera_rig='NodePath("../CameraRig")',
           melee_found='Array[String](["sabre", "machado"])', guns_found='Array[String](["flintlock", "bacamarte"])',
           relics_found='Array[String](["fogo_grego", "agua_benta"])', max_fires=2, max_waters=3)
    s.inst("CameraRig", "camera_rig", (0, 0, 0), target='NodePath("../Player")')
    s.nodes[-1] = "\n".join(l for l in s.nodes[-1].split("\n") if not l.startswith("transform"))


if __name__ == "__main__":
    props()
    s, free = hospital()
    s.save("hospital_world")
    (ROOT / "scenes/hospital.tscn").write_text((ROOT / "scenes/cidade.tscn").read_text().replace("cidade_world", "hospital_world").replace('"Cidade"', '"Hospital"'))
    for z in range(-92, 3, 2):
        print(f"{z:5}", "".join("." if (x, z) in free else " " for x in range(-62, 64)))
