"""Gera scenes/mansao_world.tscn e as peças dela em scenes/props/. Uso: python3 tools/gerar_mansao.py
Sobrescreve o que foi editado à mão nesses arquivos."""
import random

from gerar_cidade import ROOT, WARM, Scene, cells, xf
from gerar_hospital import CANDLE, frame, group, mount, passage, walls

rnd = random.Random(23)
GOLD = "1, 0.8, 0.45"


# --- Peças ---

def props():
    # Cavaleiro de pedra ajoelhado, com a espada cravada à frente.
    s = Scene("ClaymoreNoJardim", "Node3D", "pickup", label='"Pegar claymore"', radius=3.2)
    s.node("Base", "StaticBody3D")
    s.mesh("Degrau", (2.5, 2.7, .25, 8), "pedra_fuligem", (0, .125, 0), kind="cyl", parent="Base")
    s.mesh("Degrau", (1.9, 2, .25, 8), "pedra", (0, .375, 0), kind="cyl", parent="Base")
    for name, size, pos, r in (
            ("Coxa", (.34, .36, .8), (-.25, .95, .1), (0, 0, 0)), ("Canela", (.3, .6, .3), (-.25, .75, .42), (0, 0, 0)),
            ("Perna", (.34, .3, .95), (.25, .65, -.35), (0, 0, 0)), ("Quadril", (.8, .4, .5), (0, 1.1, -.25), (0, 0, 0)),
            ("Tronco", (.85, .95, .5), (0, 1.65, -.12), (18, 0, 0)), ("Ombreira", (.38, .34, .46), (-.55, 2, .05), (0, 0, 14)),
            ("Ombreira", (.38, .34, .46), (.55, 2, .05), (0, 0, -14)), ("Braco", (.24, .24, .85), (-.36, 1.75, .45), (12, 24, 0)),
            ("Braco", (.24, .24, .85), (.36, 1.75, .45), (12, -24, 0)), ("Elmo", (.42, .5, .46), (0, 2.38, .18), (22, 0, 0)),
            ("Crista", (.1, .2, .6), (0, 2.68, .08), (22, 0, 0)), ("Manto", (.95, 1.5, .14), (0, 1.35, -.52), (-10, 0, 0))):
        s.mesh(name, size, "pedra", pos, r, parent="Base")
    s.solid((3.4, 1, 3.4), (0, .25, 0), parent="Base")
    s.solid((1.1, 2.6, 1.3), (0, 1.3, -.1), parent="Base")
    s.node("Item", "Node3D")
    s.inst("Claymore", "weapons/claymore", (0, 0, 0), parent="Item")
    s.nodes[-1] = s.nodes[-1].split("\ntransform")[0] + "\ntransform = " + xf((0, 2, .95), (176, 90, 0), 1.25)
    s.light("Brilho", (0, 2, 1.6), WARM, 2.2, 3.4, "Item")
    s.save("props/claymore_no_jardim")

    s = Scene("Sebe", "StaticBody3D")
    s.mesh("Folhas", (3.6, 1.1, .9), "folhagem", (0, .55, 0))
    for x in (-1.3, -.2, 1):
        s.mesh("Folhas", (.9, .3, .8), "folhagem", (x, 1.16 + rnd.uniform(-.06, .06), 0), (0, rnd.uniform(-12, 12), rnd.uniform(-5, 5)))
    s.solid((3.6, 1.3, .9), (0, .65, 0))
    s.save("props/sebe")

    # Mesa do banquete, com o último jantar ainda servido.
    s = Scene("MesaBanquete", "StaticBody3D")
    s.mesh("Tampo", (9, .14, 1.9), "madeira", (0, .95, 0))
    for x in (-4, 0, 4):
        s.mesh("Pe", (.3, .9, 1.3), "couro", (x, .45, 0))
    s.mesh("Toalha", (8.4, .04, 1.3), "moldura", (0, 1.04, 0))
    for side in (-1, 1):
        s.mesh("Barra", (8.4, .34, .04), "moldura", (0, .89, side * .97))
        for x in (-3.3, -1.1, 1.1, 3.3):
            s.mesh("Prato", (.22, .18, .05, 8), "aco", (x, 1.08, side * .6), kind="cyl")
            s.mesh("Taca", (.06, .03, .22, 6), "latao", (x + .35, 1.16, side * .5), kind="cyl")
    for x, h in ((-2.2, .3), (2.2, .24), (0, .36)):
        s.mesh("Vela", (.05, .06, h, 6), "moldura", (x, 1.05 + h / 2, 0), kind="cyl")
        s.mesh("Chama", (.08, .15, .08), "lampiao_luz", (x, 1.14 + h, 0))
    s.mesh("Mancha", (1.5, .02, .8), "faixa", (3, 1.07, .1), (0, 14, 0))
    s.mesh("Mancha", (.5, .5, .03), "faixa", (3, .88, 1))
    s.light("Luz", (0, 2, 0), CANDLE, 1.8, 7)
    s.solid((9, 1.3, 1.9), (0, .65, 0))
    s.save("props/mesa_banquete")

    s = Scene("Lareira", "StaticBody3D")
    s.mesh("Corpo", (3.2, 2, .8), "pedra_fuligem", (0, 1, 0))
    s.mesh("Cornija", (3.6, .2, 1.1), "pedra", (0, 2.1, .05))
    s.mesh("Coifa", (2.3, 1.6, .6), "pedra_escura", (0, 3, -.1))
    s.mesh("Boca", (1.8, 1.3, .1), "cartola", (0, .75, .4))
    for x in (-1.25, 1.25):
        s.mesh("Coluna", (.4, 1.9, .2), "pedra", (x, .95, .45))
    for x, h in ((-.4, .5), (0, .8), (.38, .6)):
        s.mesh("Fogo", (0, .2, h, 5), "fogo_laranja", (x, .15 + h / 2, .48), kind="cyl")
    s.mesh("Lenha", (1.3, .16, .2), "madeira", (0, .14, .52))
    s.light("Luz", (0, 1, 1.3), "1, 0.55, 0.25", 2.4, 7)
    s.solid((3.4, 2.5, 1), (0, 1.25, .05))
    s.save("props/lareira")

    s = Scene("Estante", "StaticBody3D")
    s.mesh("Fundo", (2.4, 3.2, .1), "madeira", (0, 1.6, -.25))
    for x in (-1.2, 1.2):
        s.mesh("Lado", (.1, 3.2, .6), "madeira", (x, 1.6, 0))
    for i in range(5):
        y = .12 + i * .72
        s.mesh("Prateleira", (2.4, .08, .56), "couro", (0, y, 0))
        if i == 4:
            break
        x = -1.08
        while x < 1:
            w, h = rnd.uniform(.16, .36), rnd.uniform(.38, .58)
            if rnd.random() < .86:
                s.mesh("Livros", (w, h, .34), rnd.choice(("tapete", "folhagem", "couro", "batina", "moldura")), (x + w / 2, y + .04 + h / 2, .02))
            x += w + .02
    s.mesh("Topo", (2.6, .14, .7), "madeira", (0, 3.24, 0))
    s.solid((2.5, 3.2, .65), (0, 1.6, 0))
    s.save("props/estante")

    s = Scene("MesaLeitura", "StaticBody3D")
    s.mesh("Tampo", (2.2, .1, 1.2), "madeira", (0, .9, 0))
    for x in (-.95, .95):
        s.mesh("Pe", (.12, .88, 1), "couro", (x, .44, 0))
    s.mesh("Livro", (.5, .06, .36), "moldura", (-.3, .98, .1), (0, 14, 0))
    s.mesh("Livro", (.34, .14, .46), "tapete", (.5, 1.02, -.15), (0, -20, 0))
    s.mesh("Livro", (.32, .1, .42), "folhagem", (.52, 1.14, -.13), (0, 8, 0))
    s.mesh("Vela", (.05, .05, .2, 6), "moldura", (-.85, 1.05, -.3), kind="cyl")
    s.mesh("Chama", (.07, .13, .07), "lampiao_luz", (-.85, 1.21, -.3))
    s.light("Luz", (-.7, 1.7, 0), CANDLE, 1.3, 5)
    s.solid((2.2, 1.2, 1.2), (0, .6, 0))
    s.save("props/mesa_leitura")

    s = Scene("Armadura", "StaticBody3D")
    s.mesh("Base", (.9, .2, .9), "pedra_fuligem", (0, .1, 0))
    for x in (-.17, .17):
        s.mesh("Perna", (.24, .85, .28), "aco", (x, .62, 0))
        s.mesh("Ombro", (.3, .28, .36), "aco", (x * 2.5, 1.78, 0))
        s.mesh("Braco", (.18, .7, .2), "ferro", (x * 2.7, 1.35, .04))
    s.mesh("Saiote", (.6, .25, .4), "ferro", (0, 1.1, 0))
    s.mesh("Peito", (.62, .68, .42), "aco", (0, 1.55, 0))
    s.mesh("Elmo", (.32, .38, .36), "aco", (0, 2.1, .02))
    s.mesh("Viseira", (.26, .05, .05), "cartola", (0, 2.13, .2))
    s.mesh("Haste", (.06, 2.7, .06), "madeira", (.62, 1.4, .2))
    s.mesh("Lamina", (0, .12, .5, 4), "aco", (.62, 2.95, .2), kind="cyl")
    s.solid((1, 2.2, .9), (0, 1.1, 0))
    s.save("props/armadura")

    s = Scene("MesaCozinha", "StaticBody3D")
    s.mesh("Tampo", (3.4, .16, 1.3), "madeira", (0, .92, 0))
    for x in (-1.5, 1.5):
        for z in (-.5, .5):
            s.mesh("Pe", (.16, .86, .16), "madeira", (x, .43, z))
    s.mesh("Carne", (.9, .3, .5), "faixa", (-.5, 1.14, 0), (0, 24, 0))
    s.mesh("Osso", (.6, .1, .1), "moldura", (.05, 1.12, .2), (0, 24, 0))
    s.mesh("Cutelo", (.5, .34, .04), "aco", (.75, 1.2, -.1), (0, 15, 8))
    s.mesh("Cabo", (.3, .07, .07), "couro", (1.12, 1.26, -.2), (0, 15, 8))
    s.mesh("Mancha", (1.5, .02, .9), "tapete", (-.3, 1.01, .05), (0, 9, 0))
    s.solid((3.4, 1.3, 1.3), (0, .65, 0))
    s.save("props/mesa_cozinha")

    s = Scene("Caldeirao", "StaticBody3D")
    s.mesh("Brasa", (.5, .6, .16, 8), "fogo_laranja", (0, .08, 0), kind="cyl")
    s.mesh("Panela", (.72, .5, .8, 9), "ferro", (0, .72, 0), kind="cyl")
    s.mesh("Borda", (.8, .8, .1, 9), "aco", (0, 1.12, 0), kind="cyl")
    s.mesh("Caldo", (.66, .66, .02, 9), "tapete", (0, 1.18, 0), kind="cyl")
    s.light("Luz", (0, .6, 1), "1, 0.5, 0.25", 1.6, 5)
    s.solid((1.5, 1.3, 1.5), (0, .65, 0))
    s.save("props/caldeirao")

    for name, opened in (("caixao", False), ("caixao_aberto", True)):
        s = Scene("Caixao", "StaticBody3D")
        s.mesh("Base", (1.3, .3, 2.7), "pedra_fuligem", (0, .15, 0))
        s.mesh("Corpo", (1.1, .6, 2.4), "pedra", (0, .6, 0))
        if opened:
            s.mesh("Fundo", (.84, .06, 2.1), "tapete", (0, .9, 0))
            s.mesh("Tampa", (1.16, .16, 2.5), "pedra_escura", (1, .75, .15), (0, 7, 58))
            s.solid((2, 1.1, 2.7), (.35, .55, 0))
        else:
            s.mesh("Tampa", (1.2, .18, 2.5), "pedra_escura", (0, .98, 0))
            s.mesh("Cruz", (.12, .06, 1.1), "latao", (0, 1.1, 0))
            s.mesh("Cruz", (.6, .06, .12), "latao", (0, 1.1, -.25))
            s.solid((1.3, 1.1, 2.7), (0, .55, 0))
        s.save(f"props/{name}")

    s = Scene("Pilar", "StaticBody3D")
    s.mesh("Base", (1, .5, 1), "pedra_fuligem", (0, .25, 0))
    s.mesh("Fuste", (.32, .38, 3.5, 8), "pedra", (0, 2.2, 0), kind="cyl")
    s.mesh("Anel", (.42, .42, .12, 8), "latao", (0, .62, 0), kind="cyl")
    s.mesh("Capitel", (.95, .35, .95), "pedra_fuligem", (0, 4.1, 0))
    s.solid((1, 4.3, 1), (0, 2.15, 0))
    s.save("props/pilar")

    # Metade do brasão sobre um pedestal.
    s = Scene("Brasao", "Node3D", "pickup", label='"Pegar a metade do brasão"', radius=2.6)
    s.node("Base", "StaticBody3D")
    s.mesh("Coluna", (.35, .45, .9, 8), "pedra", (0, .45, 0), kind="cyl", parent="Base")
    s.mesh("Tampo", (.95, .14, .95), "pedra_fuligem", (0, .96, 0), parent="Base")
    s.solid((.95, 1.2, .95), (0, .6, 0), parent="Base")
    s.node("Item", "Node3D", transform=xf((0, 1.04, 0), (-14, 0, 0)))
    s.mesh("Escudo", (.5, .6, .1), "latao", (0, .32, 0), parent="Item")
    s.mesh("Ponta", (.35, .35, .1), "latao", (0, .06, 0), (0, 0, 45), parent="Item")
    s.mesh("Campo", (.36, .44, .14), "faixa", (0, .34, 0), parent="Item")
    s.mesh("Dente", (.08, .3, .18), "lampiao_luz", (-.08, .32, 0), parent="Item")
    s.light("Brilho", (0, .9, .6), GOLD, 2, 3, "Item")
    s.save("props/brasao")

    s = Scene("Orgao", "StaticBody3D")
    s.mesh("Movel", (4.6, 1.5, 1.2), "madeira", (0, .75, 0))
    s.mesh("Teclado", (1.8, .1, .4), "moldura", (0, 1.05, .75))
    s.mesh("Apoio", (2, .9, .4), "couro", (0, .5, .75))
    for i in range(11):
        h = 1.6 + abs(i - 5) * .32
        s.mesh("Tubo", (.16, .16, h, 7), "latao" if i % 2 else "aco", ((i - 5) * .4, 1.5 + h / 2, -.1 - .1 * (i % 2)), kind="cyl")
    s.solid((4.6, 3, 1.4), (0, 1.5, .1))
    s.save("props/orgao")

    s = Scene("Trono", "StaticBody3D")
    s.mesh("Estrado", (3.2, .2, 2.4), "pedra_fuligem", (0, .1, .2))
    s.mesh("Assento", (1.1, .6, .9), "madeira", (0, .5, 0))
    s.mesh("Almofada", (.9, .12, .8), "faixa", (0, .86, .04))
    s.mesh("Encosto", (1.2, 2.3, .2), "madeira", (0, 1.5, -.45))
    s.mesh("Estofo", (.8, 1.5, .06), "faixa", (0, 1.65, -.33))
    for x in (-.55, .55):
        s.mesh("Braco", (.16, .5, .9), "latao", (x, 1, 0))
        s.mesh("Pinaculo", (0, .14, .5, 4), "latao", (x, 2.85, -.45), kind="cyl")
    s.solid((3.2, 2.6, 2.4), (0, 1.3, .2))
    s.save("props/trono")


# --- Mapa: áreas livres (x0, x1, z0, z1). Norte é -Z. ---
OPEN = {
    "jardim": (-14, 14, -24, 3),
    "porta": (-2, 2, -27, -24),
    "saguao": (-10, 10, -43, -27),
    "porta_jantar": (-13, -10, -37, -34),
    "jantar": (-31, -13, -44, -27),
    "porta_cozinha": (-25, -22, -47, -44),
    "cozinha": (-31, -13, -60, -47),
    "porta_servico": (-13, -10, -55, -52),
    "porta_biblioteca": (10, 13, -37, -34),
    "biblioteca": (13, 31, -44, -27),
    "porta_cripta": (22, 25, -47, -44),
    "cripta": (13, 31, -62, -47),
    "atalho_cripta": (10, 13, -56, -52),
    "atalho_saguao": (-2, 2, -46, -43),
    "galeria": (-10, 10, -60, -46),
    "porta_salao": (-2, 2, -65, -60),
    "salao": (-16, 16, -91, -65),
    "porta_terraco": (-2, 2, -94, -91),
    "terraco": (-9, 9, -104, -94),
}
FLOOR = {"jardim": "calcamento", "cozinha": "laje", "porta_cozinha": "laje", "cripta": "laje", "porta_cripta": "laje",
         "atalho_cripta": "laje", "jantar": "assoalho", "biblioteca": "assoalho", "salao": "marmore_frio", "terraco": "calcamento"}
WALL = {"jardim": "pedra_escura", "terraco": "pedra", "saguao": "papel_vinho", "jantar": "papel_vinho", "biblioteca": "papel_verde",
        "galeria": "papel_azul", "salao": "papel_vinho", "cozinha": "pedra", "cripta": "pedra_escura"}
FACADE = 8.5


def is_facade(rooms, z):
    return "jardim" in rooms and z == -25


def height(rooms, z):
    if is_facade(rooms, z):
        return FACADE
    inside = [r for r in rooms if r not in ("jardim", "terraco")]
    if not inside:
        return 1.1 if "terraco" in rooms else 3
    return 4.8 if {"saguao", "salao", "galeria"} & set(rooms) else 4


def mansion():
    s = Scene("Mansao", "Node3D", "mansion", stage_name='"Mansão"', stage_subtitle='"O anfitrião o aguarda"', ambience='"mansao_noite"')
    s.inst("Clima", "clima", (0, 0, 0))
    s.nodes[-1] = s.nodes[-1].split("\ntransform")[0]

    s.node("Chao", "StaticBody3D")
    free = set()
    for name, (x0, x1, z0, z1) in OPEN.items():
        free |= cells(x0, x1, z0, z1)
        size, at = (x1 - x0, 1, z1 - z0), ((x0 + x1) / 2, -.5, (z0 + z1) / 2)
        s.mesh(name.capitalize(), size, FLOOR.get(name, "marmore"), at, parent="Chao")
        s.solid(size, at, parent="Chao")
    # Tapetes: do umbral ao fundo do saguão, na galeria e no salão.
    for x, z, w, d in ((0, -35, 2.6, 15.6), (0, -53, 2.6, 13.6), (0, -66.8, 3, 3), (-22.5, -35.5, 11, 6), (21.5, -35, 7, 6)):
        s.mesh("Tapete", (w, .02, d), "tapete", (x, .012, z), parent="Chao", cast_shadow=0)
        for side in (-1, 1):
            s.mesh("Galao", (.14, .03, d), "latao", (x + side * (w / 2 - .18), .012, z), parent="Chao", cast_shadow=0)

    # Medalhão no centro do salão, sob um lustre que não se vê.
    for i, (r, mat) in enumerate(((6.2, "latao"), (6.06, "tapete"), (5.3, "latao"), (5.16, "marmore_frio"))):
        s.mesh("Medalhao", (r, r, .02, 24), mat, (0, .006 + i * .004, -78), kind="cyl", parent="Chao", cast_shadow=0)
    s.light("Lustre", (0, 5.5, -78), CANDLE, 1.6, 12)

    s.node("Edificios", "Node3D")
    built = walls(s, free, OPEN, WALL, height, "latao_predio",
                  lambda rooms, z: ["saguao"] if is_facade(rooms, z) else [])
    # O portão por onde Matteo entrou, no muro do sul.
    name, x0, x1, z0, z1 = next(b for b in built if b[1] <= 0 < b[2] and b[3] == 3)
    for x in (-.8, .8):
        s.mesh("Porta", (1.5, 2.8, .2), "ferro_predio", (x - (x0 + x1) / 2, 1.4, -.5), parent=name)
    frame(s, -11.5, -35.5, 3, 3.1, True)
    frame(s, 11.5, -35.5, 3, 3.1, True)
    frame(s, -23.5, -45.5, 3, 3.1)
    frame(s, 23.5, -45.5, 3, 3.1)
    frame(s, -11.5, -53.5, 3, 3.1, True)
    decorate(s, built)
    furnish(s)
    return s, free


def decorate(s, built):
    def window(x, z, west, lit=False, y=2.5):
        mount(s, built, x, z, west, (("Moldura", (1.5, 2.3, .16), "moldura_predio", y),
                                     ("Vidro", (1.2, 2, .22), "janela_acesa_predio" if lit else "rio_predio", y),
                                     ("Montante", (.08, 2, .26), "moldura_predio", y), ("Montante", (1.2, .08, .26), "moldura_predio", y + .3)))

    def curtained(x, z, west):
        window(x, z, west)
        for side in (-1, 1):
            dx, dz = (0, side * .95) if west else (side * .95, 0)
            mount(s, built, x + dx, z + dz, west, (("Cortina", (.5, 3, .3), "tapete_predio", 2.3),))
        mount(s, built, x, z, west, (("Varao", (2.6, .1, .34), "latao_predio", 3.8),))

    def portrait(x, z, west, color, face="pele_predio"):
        mount(s, built, x, z, west, (("Moldura", (1.3, 1.7, .14), "latao_predio", 2.6), ("Tela", (1.05, 1.45, .2), "cartola_predio", 2.6),
                                     ("Corpo", (.7, .6, .24), color, 2.2), ("Rosto", (.3, .38, .26), face, 2.75)))

    def sconce(x, z, west):
        mount(s, built, x, z, west, (("Arandela", (.12, .4, .3), "latao_predio", 2), ("Chama", (.1, .2, .34), "lampiao_luz_predio", 2.3)))

    # Fachada: dois andares, quase tudo apagado.
    for x in (-11.5, -8, -4.6, 4.6, 8, 11.5):
        window(x, -24, False, lit=x in (8,))
        window(x, -24, False, lit=x in (-4.6,), y=6)
    # Sobre a porta, a parede continua, com a janela acesa de quem observa.
    name = s.node("SobrePorta", "StaticBody3D", "Edificios", transform=xf((0, 0, -24.5)), script=s.res("Script", "res://scripts/building.gd"),
                  opens_for="Array[Rect2]([Rect2(-10, -43, 20, 16), Rect2(-2, -27, 4, 3)])")
    s.mesh("Parede", (4, FACADE - 5.6, 1), "pedra_escura_predio", (0, (FACADE + 5.6) / 2, 0), parent=name)
    s.mesh("Topo", (4, .2, 1), "cartola_predio", (0, FACADE + .1, 0), parent=name)
    s.mesh("Moldura", (1.9, 2, .2), "moldura_predio", (0, 7, .5), parent=name)
    s.mesh("Vidro", (1.5, 1.7, .3), "janela_acesa_predio", (0, 7, .5), parent=name)
    s.mesh("Vulto", (.4, .9, .34), "cartola_predio", (.1, 6.6, .5), parent=name)
    s.mesh("Vulto", (.26, .3, .34), "cartola_predio", (.1, 7.2, .5), parent=name)
    for x in (-2.6, 2.6):
        mount(s, built, x, -24, False, (("Pilastra", (.6, FACADE, .5), "moldura_predio", FACADE / 2),))

    for x in (-7.5, -4.2, 4.2, 7.5):
        portrait(x, -43, False, rnd.choice(("faixa_predio", "batina_predio", "reboco_verde_predio")))
    for z in (-30, -40):
        curtained(-10, z, True)
    for z in (-30.5, -35.5, -40.5):
        curtained(-31, z, True)
    for x in (-28.5, -16.5):
        portrait(x, -44, False, "faixa_predio")
    for z in (-50, -57):
        window(-31, z, True)
    window(-16, -60, False)
    for z in (-30, -41):
        curtained(13, z, True)
    # Galeria: os antepassados; o último quadro não tem rosto.
    for i, x in enumerate((-8, -5.4, 5.4, 8)):
        portrait(x, -60, False, ("batina_predio", "faixa_predio", "reboco_verde_predio", "batina_predio")[i],
                 "cartola_predio" if i == 3 else "pele_predio")
    for z in (-49.5, -57.5):
        portrait(-10, z, True, "faixa_predio")
    for x in (-3.4, 3.4):
        sconce(x, -60, False)
        sconce(x, -43, False)
    for x in (-12.5, -8, 8, 12.5):
        curtained(x, -91, False)
    for z in (-69.5, -75, -81, -86.5):
        curtained(-16, z, True)
    for x in (-3.4, 3.4):
        sconce(x, -91, False)


def furnish(s):
    s.node("Objetos", "Node3D")

    def put(name, prop, *spots):
        for x, z, *r in spots:
            s.inst(name, f"props/{prop}", (x, 0, z), r[0] if r else 0, "Objetos")

    # Jardim: alamedas de sebe morta em volta do cavaleiro.
    put("Sebe", "sebe", (-9.5, -3.5), (9.5, -3.5), (-9.5, -16.5), (9.5, -16.5), (-7.6, -6, 90), (7.6, -6, 90), (-7.6, -14, 90), (7.6, -14, 90))
    put("Arvore", "arvore", (-11.5, -8, 30), (11.6, -10.5, 190), (-11.8, -20.5, 120), (11.8, -20.5, 260))
    put("Lapide", "lapide", (-11.5, -.5, 20), (11.8, -1.2, -25))
    put("Lapide", "lapide_cruz", (-12.4, -13, 60), (12, -14.6, -60))
    put("Estatua", "estatua", (-5.2, -22.6), (5.2, -22.6))
    put("Lampiao", "lampiao", (-3.6, -19.6), (3.6, -19.6), (-4.2, 1.2), (4.2, 1.2))
    put("LampiaoApagado", "lampiao_apagado", (-13, 1.8), (13, 1.8))

    # Saguão.
    put("Armadura", "armadura", (-9.2, -32.6, 90), (9.2, -32.6, -90), (9.2, -38.6, -90), (-9.2, -38.6, 90))
    put("Pilar", "pilar", (-5.6, -36.5), (5.6, -36.5), (5.6, -30.5))
    put("Castical", "castical_de_pe", (-3, -42.2), (3, -42.2), (9.2, -28), (-9.2, -28))

    # Sala de jantar.
    put("MesaBanquete", "mesa_banquete", (-22.5, -35.5))
    for side, a in ((-1, 0), (1, 180)):
        for x in (-25.8, -23.6, -21.4, -19.2):
            put("Cadeira", "cadeira", (x + rnd.uniform(-.1, .1), -35.5 + side * 1.5, a + rnd.uniform(-14, 14)))
    put("Lareira", "lareira", (-27, -27.9 - 15.4))
    put("Castical", "castical_de_pe", (-30.2, -28), (-13.9, -42.9), (-13.9, -28.2))
    put("Armario", "armario_frascos", (-19.5, -43.5))

    # Cozinha.
    put("MesaCozinha", "mesa_cozinha", (-22, -53.4))
    put("Caldeirao", "caldeirao", (-29.4, -58.2), (-29.4, -54.9))
    put("Barris", "barris", (-14.6, -48.5), (-29.8, -48.4))
    put("Caixotes", "caixotes", (-14.8, -58.4, 20))
    put("Armario", "armario_frascos", (-25.4, -59.4), (-21, -59.4))
    put("Castical", "castical_de_pe", (-18.4, -47.9), (-13.8, -56.2, 90))

    # Biblioteca: estantes formam corredores.
    for x in (15.4, 18, 29):
        put("Estante", "estante", (x, -43.5))
    for x, z in ((18, -39.5), (20.6, -39.5), (18, -31.2), (20.6, -31.2), (27, -31.2), (27, -39)):
        put("Estante", "estante", (x, z))
    put("MesaLeitura", "mesa_leitura", (26.8, -35.2, 90), (20, -35.2))
    put("Cadeira", "cadeira", (25.3, -35.2, 80), (20, -33.9, 170))
    put("Castical", "castical_de_pe", (30.2, -28), (14, -28.2), (30.2, -43), (15.4, -38.6))

    # Cripta.
    put("Caixao", "caixao", (16, -49.6, 90), (28.4, -51, 0), (28.4, -56, 0))
    put("Caixao", "caixao_aberto", (17.4, -58.8, 90), (25.4, -58.6, -90))
    put("Pilar", "pilar", (18.6, -53.6), (25, -53.6))
    put("Castical", "castical_de_pe", (20, -61.2), (23, -61.2), (30.3, -48), (14, -61))

    # Galeria.
    put("Armadura", "armadura", (-4, -47, 0), (4, -47, 0), (-9.2, -50.6, 90), (9.2, -49, -90))
    put("Pilar", "pilar", (-5.6, -53.4), (5.6, -53.4))
    put("Castical", "castical_de_pe", (-8.8, -58.9), (8.8, -58.9), (8.9, -47))

    # Salão de baile: o centro fica livre para a luta.
    put("Pilar", "pilar", (-12.4, -69.5), (12.4, -69.5), (-12.4, -78), (12.4, -78), (-12.4, -86.5), (12.4, -86.5))
    put("Trono", "trono", (-6.4, -89.3))
    put("Orgao", "orgao", (6.6, -89.9))
    put("Castical", "castical_de_pe", (-15, -66.2), (15, -66.2), (-15, -73.7), (15, -73.7), (-15, -82.2), (15, -82.2), (-15, -89.8), (15, -89.8),
        (-3.4, -66), (3.4, -66))
    # Terraço.
    put("Estatua", "estatua", (-7.6, -95.4), (7.6, -95.4))
    put("Sebe", "sebe", (-5.6, -102.9), (5.6, -102.9))

    for kind, x, z, a in (("guarda", -6.4, -11.2, -90), ("cavalheiro", 5.2, -18.6, 30), ("criada", -6.8, -41, 200), ("dama", -16, -33, 100),
                          ("cavalheiro", -28.2, -38, 250), ("criada", -18, -50.3, 70), ("operario", -24.6, -56.6, 160), ("velho", 15.6, -33.5, 20),
                          ("dama", 23.6, -42, 290), ("dama", 7, -56, 120), ("operario", 21.5, -50.4, 30), ("dama", -9.6, -71.6, 40),
                          ("cavalheiro", 9.4, -84.2, 220), ("dama", 9.8, -72.8, 130), ("cavalheiro", -9.2, -84, 310)):
        s.inst("Corpo", f"props/corpos/{kind}", (x, 0, z), a, "Objetos")

    s.node("Neblina", "Node3D")
    mist = s.subres("ShaderMaterial", f'render_priority = 1\nshader = {s.res("Shader", "res://shaders/mist.gdshader")}\nshader_parameter/amount = 0.45\nshader_parameter/strength = 0.3')
    for name, size, pos in (("Jardim", (28, 27), (0, .5, -10.5)), ("Cripta", (18, 15), (22, .4, -54.5))):
        m = s.subres("PlaneMesh", f"size = Vector2({size[0]}, {size[1]})")
        s.node(name, "MeshInstance3D", "Neblina", transform=xf(pos), material_override=mist, cast_shadow=0, mesh=m)

    # Portões são filhos diretos da fase: ficam fora do mapa de caminhos.
    s.node("Passagens", "Node3D")
    passage(s, "AtalhoSaguao", "grade", (0, 0, -44.5), 180, "Abrir o portão", one_way="true")
    passage(s, "AtalhoCripta", "grade", (12.2, 0, -54), 90, "Abrir o portão", one_way="true")
    passage(s, "PortaSalao", "portao", (0, 0, -61.6), 0, "Examinar a porta")
    s.inst("PortaEntrada", "props/portao", (0, 0, -24.6))
    s.inst("PortaTerraco", "props/portao", (0, 0, -91.6))
    s.inst("Nevoa", "props/nevoa", (0, 0, -65.4))

    s.inst("Fogueira", "props/fogueira", (-4.4, 0, -31.4))
    s.inst("Claymore", "props/claymore_no_jardim", (0, 0, -10.5))
    s.inst("BrasaoCozinha", "props/brasao", (-22, 0, -57.6))
    s.inst("BrasaoCripta", "props/brasao", (21.5, 0, -60))
    s.inst("Frasco", "props/frasco_extra", (29.4, 0, -41), 60)

    s.node("Encontros", "Node3D")
    servant = {"creature": s.res("PackedScene", "res://scenes/ghoul_domestico.tscn")}
    group(s, "JardimOeste", 6.5, ((-10.6, -5.6, 30),))
    group(s, "JardimLeste", 6.5, ((10.4, -13, 200),))
    group(s, "Recepcao", 5.5, ((-2.6, -21.6, 180), (2.6, -21.6, 180)), feeding=False, **servant)
    group(s, "Saguao", 7, ((3.2, -39.6, 180),), feeding=False, **servant)
    group(s, "Jantar", 7.5, ((-28.6, -35.5, -90), (-22.5, -39.6, 180)), feeding=False, **servant)
    group(s, "JantarFome", 6, ((-27.4, -30.3, 130),))
    group(s, "Cozinheiro", 8, ((-22, -55.8, 180),), feeding=False, **servant)
    group(s, "Cozinha", 7, ((-27, -51.6, 40), (-17.2, -56.4, 20)))
    group(s, "Galeria", 7.5, ((-3.6, -56.6, 180), (3.6, -56.6, 180)), feeding=False, **servant)
    group(s, "GaleriaFome", 6, ((6.6, -56.4, 120),))
    group(s, "Biblioteca", 7.5, ((23.6, -36.6, 90), (17, -41.4, 180)), feeding=False, **servant)
    group(s, "BibliotecaFundo", 6.5, ((28.6, -37.6, 200),))
    group(s, "CriptaGuarda", 7, ((23.4, -51.2, 180),), feeding=False, **servant)
    group(s, "Cripta", 8, ((17.4, -56.8, 180), (25.4, -56.6, 180), (28.6, -60.2, 90)), feeding=False, ambush="true")
    group(s, "Vampiro", 11, ((0, -81, 180),), feeding=False, boss="true", creature=s.res("PackedScene", "res://scenes/vampiro.tscn"))

    s.inst("Player", "player", (0, .1, 0), camera_rig='NodePath("../CameraRig")',
           melee_found='Array[String](["sabre", "machado"])', guns_found='Array[String](["flintlock", "bacamarte", "revolver"])')
    s.inst("CameraRig", "camera_rig", (0, 0, 0), target='NodePath("../Player")')
    s.nodes[-1] = "\n".join(l for l in s.nodes[-1].split("\n") if not l.startswith("transform"))


if __name__ == "__main__":
    props()
    s, free = mansion()
    s.save("mansao_world")
    (ROOT / "scenes/mansao.tscn").write_text((ROOT / "scenes/cidade.tscn").read_text().replace("cidade_world", "mansao_world").replace('"Cidade"', '"Mansao"'))
    for z in range(-106, 5, 2):
        print(f"{z:5}", "".join("." if (x, z) in free else " " for x in range(-34, 34)))
