"""Gera scenes/mansao_world.tscn e as peças dela em scenes/props/. Uso: python3 tools/gerar_mansao.py
Sobrescreve o que foi editado à mão nesses arquivos."""
import random

from gerar_cidade import ROOT, WARM, Scene, cells, group, places, xf
from gerar_hospital import CANDLE, frame, mount, passage, walls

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
    "cripta": (13, 31, -60, -47),
    "atalho_cripta": (10, 13, -56, -52),
    "atalho_saguao": (-2, 2, -46, -43),
    "galeria": (-10, 10, -60, -46),
    "porta_salao": (-2, 2, -65, -60),
    "salao": (-16, 16, -91, -65),
    "porta_terraco": (-2, 2, -94, -91),
    "terraco": (-9, 9, -104, -94),
    # Ao lado do jardim.
    "porta_estufa": (-17, -14, -13, -10),
    "estufa": (-38, -17, -22, 0),
    "porta_cocheira": (14, 17, -13, -10),
    "cocheira": (17, 38, -22, 0),
    # Ala oeste: quartos dos criados, adega e aposentos do lorde.
    "porta_criados": (-34, -31, -37, -34),
    "criados": (-56, -34, -42, -27),
    "porta_adega": (-34, -31, -55, -52),
    "adega": (-58, -34, -63, -46),
    "porta_aposentos": (-48, -45, -66, -63),
    "aposentos": (-50, -20, -84, -66),
    "volta_aposentos": (-24, -20, -66, -61),
    "corredor_oeste": (-20, -5, -64, -61),
    "volta_oeste": (-9, -5, -61, -60),
    # Ala leste: observatório, laboratório e capela profana.
    "porta_observatorio": (31, 34, -37, -34),
    "observatorio": (34, 54, -43, -27),
    "porta_laboratorio": (31, 34, -57, -54),
    "laboratorio": (34, 58, -63, -47),
    "porta_profana": (44, 47, -66, -63),
    "profana": (20, 50, -84, -66),
    "volta_profana": (20, 24, -66, -61),
    "corredor_leste": (5, 20, -64, -61),
    "volta_leste": (5, 9, -61, -60),
}
FLOOR = {"jardim": "calcamento", "cozinha": "laje", "porta_cozinha": "laje", "cripta": "laje", "porta_cripta": "laje",
         "atalho_cripta": "laje", "jantar": "assoalho", "biblioteca": "assoalho", "salao": "marmore_frio", "terraco": "calcamento",
         "estufa": "terra", "porta_estufa": "calcamento", "cocheira": "calcamento", "porta_cocheira": "calcamento", "criados": "assoalho",
         "adega": "laje", "porta_adega": "laje", "aposentos": "assoalho", "observatorio": "assoalho", "laboratorio": "laje",
         "porta_laboratorio": "laje", "profana": "marmore_frio", "porta_profana": "laje"}
WALL = {"jardim": "pedra_escura", "terraco": "pedra", "saguao": "papel_vinho", "jantar": "papel_vinho", "biblioteca": "papel_verde",
        "galeria": "papel_azul", "salao": "papel_vinho", "cozinha": "pedra", "cripta": "pedra_escura", "estufa": "pedra", "cocheira": "madeira",
        "criados": "reboco_ocre", "adega": "pedra_escura", "aposentos": "papel_vinho", "observatorio": "papel_azul", "laboratorio": "pedra",
        "profana": "pedra_escura"}
NAMES = {"jardim": "Jardim", "saguao": "Saguão", "jantar": "Sala de jantar", "cozinha": "Cozinha", "biblioteca": "Biblioteca", "cripta": "Cripta",
         "galeria": "Galeria", "salao": "Salão de baile", "terraco": "Terraço", "estufa": "Estufa", "cocheira": "Cocheira", "criados": "Criadagem",
         "adega": "Adega", "aposentos": "Aposentos do lorde", "observatorio": "Observatório", "laboratorio": "Laboratório", "profana": "Capela profana"}
ZONES = ("adega", "aposentos", "laboratorio", "profana")
FACADE = 8.5


def is_facade(rooms, z):
    return "jardim" in rooms and z == -25


def height(rooms, z):
    if is_facade(rooms, z):
        return FACADE
    # Estufa: paredes baixas, de canteiro alto, para ver o jardim por cima.
    inside = [r for r in rooms if r not in ("jardim", "terraco")]
    if not inside:
        return 1.1 if "terraco" in rooms else 3
    return 4.8 if {"saguao", "salao", "galeria", "profana"} & set(rooms) else 4


def mansion():
    s = Scene("Mansao", "Node3D", "mansion", foe_strength=1.4, stage_name='"Mansão"', stage_subtitle='"O anfitrião o aguarda"', ambience='"mansao_noite"')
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
    for x, z, turned in ((-15.5, -11.5, True), (15.5, -11.5, True), (-32.5, -35.5, True), (-32.5, -53.5, True), (-46.5, -64.5, False),
                         (32.5, -35.5, True), (32.5, -55.5, True), (45.5, -64.5, False)):
        frame(s, x, z, 3, 3.1, turned)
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
    for z in (-30.5, -40.5):
        curtained(-31, z, True)
    for x in (-28.5, -16.5):
        portrait(x, -44, False, "faixa_predio")
    for z in (-49.5, -58):
        window(-31, z, True)
    window(-16, -60, False)
    for z in (-30, -41):
        curtained(13, z, True)
    # Galeria: os antepassados; o último quadro não tem rosto.
    for x, face in ((-4.2, "pele_predio"), (4.2, "cartola_predio")):
        portrait(x, -60, False, "batina_predio", face)
    for z in (-49.5, -57.5):
        portrait(-10, z, True, "faixa_predio")
    for x in (-3, 3):
        sconce(x, -60, False)
    for x in (-3.4, 3.4):
        sconce(x, -43, False)
    # Estufa: vidraças em todas as paredes.
    for x in (-35.5, -32.5, -29.5, -26.5, -23.5, -20.5):
        window(x, -22, False, lit=x == -26.5)
    for z in (-19, -15, -11, -7, -3):
        window(-38, z, True)
    for z in (-18, -4):
        window(17, z, True)
    for z in (-39, -30.5):
        window(-56, z, True)
    for x in (-52, -40):
        window(x, -42, False)
    for x in (-42, -36, -30, -24):
        curtained(x, -84, False)
    for z in (-79, -71):
        curtained(-50, z, True)
    portrait(-33, -84, False, "faixa_predio", "cartola_predio")
    for x in (38, 44, 50):
        window(x, -43, False, lit=x == 44)
    for z in (-40, -30.5):
        window(34, z, True)
    for x in (38, 54):
        window(x, -63, False)
    for x in (24, 30, 40, 46):
        window(x, -84, False, lit=x in (30, 40))
    for z in (-79, -71):
        window(20, z, True)
    for x in (-14, 14):
        sconce(x, -64, False)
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
    put("Castical", "castical_de_pe", (-30.2, -28), (-14.2, -40.6), (-13.9, -28.2))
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
    put("Caixao", "caixao", (16, -49.6, 90), (28.4, -51, 0))
    put("Caixao", "caixao_aberto", (16.6, -58.4, 90), (26.2, -58.4, -90))
    put("Pilar", "pilar", (18.6, -53.6), (25, -53.6))
    put("Castical", "castical_de_pe", (20, -59.4), (23, -59.4), (30.3, -48), (13.8, -56.8))

    # Galeria.
    put("Armadura", "armadura", (-4, -47, 0), (4, -47, 0), (-9.2, -50.6, 90), (9.2, -49, -90))
    put("Pilar", "pilar", (-5.6, -53.4), (5.6, -53.4))
    put("Castical", "castical_de_pe", (-9.4, -59.3), (9.4, -59.3), (8.9, -47))

    # Estufa.
    put("Canteiro", "canteiro", (-34, -18.5), (-29, -18.5), (-24, -18.5), (-34, -14), (-24, -14), (-34, -7), (-29, -7), (-24, -7), (-34, -2.5), (-28, -2.5), (-20, -2.4))
    put("Arvore", "arvore", (-29, -13.6, 60), (-19, -19.5, 200))
    put("Fonte", "poco", (-20.5, -6.5, 10))
    put("Lampiao", "lampiao", (-18, -14), (-36.8, -10.5), (-26.5, -10.6), (-37, -20.8))
    # Cocheira.
    for x in (22.5, 27.5, 32.5):
        put("Baia", "baia", (x, -18.5, 90), (x, -3.2, 90))
    put("Feno", "feno", (20, -20.5), (25, -20.6, 8), (35.5, -20.4, -12), (30, -1.4, 5), (36.6, -9, 90))
    put("Carruagem", "carruagem", (29.5, -11.3, 72))
    put("Barris", "barris", (36.6, -14.5, -90), (19, -1.4))
    put("Lampiao", "lampiao", (18, -14), (24, -7.6), (36.8, -1.2), (30, -16.6))
    # Quartos dos criados.
    for x in (-54, -50, -46, -42):
        put("Leito", "leito_arrumado", (x, -40.6, 0))
    for x in (-52, -44):
        put("Biombo", "biombo", (x, -39.6, 90))
    put("Leito", "leito", (-54, -28.6, 180), (-47, -28.6, 180))
    put("MesaCozinha", "mesa_leitura", (-42, -31.5, 8))
    put("Cadeira", "cadeira", (-42.4, -30.2, 170), (-40.3, -32, -80))
    put("Armario", "armario_frascos", (-37, -41.5))
    put("Castical", "castical_de_pe", (-55.2, -35), (-35, -28), (-48, -41), (-35, -41))
    # Adega.
    put("Tonel", "tonel", (-55.8, -61.5), (-52.8, -61.5), (-41, -61.5), (-38, -61.5), (-56.4, -50, 90), (-56.4, -53.5, 90))
    for x in (-50, -44):
        put("Garrafeira", "garrafeira", (x, -51.5, 90), (x, -56, 90))
    put("Garrafeira", "garrafeira", (-52, -46.7), (-46, -46.7), (-38, -46.7))
    put("Barris", "barris", (-35.4, -61.6), (-35.3, -48), (-56.6, -57.5, 90))
    put("Castical", "castical_de_pe", (-47, -50), (-49, -62.2), (-44, -62.2), (-34.8, -56.5))
    # Aposentos do lorde.
    put("CamaDossel", "cama_dossel", (-36.5, -81.6))
    put("Lareira", "lareira", (-27, -83.4))
    put("Estante", "estante", (-48.6, -75, 90), (-21, -75, -90), (-21, -72.2, -90))
    put("MesaLeitura", "mesa_leitura", (-44.5, -79.5, 20))
    put("Cadeira", "cadeira", (-44.2, -78, 190), (-28.5, -80.2, 170), (-25.4, -80, 200))
    put("Pilar", "pilar", (-41, -72), (-31, -72))
    put("Armadura", "armadura", (-41, -67, 0), (-31, -67, 0))
    put("Castical", "castical_de_pe", (-33, -83), (-40.2, -83), (-49, -67.2), (-20.8, -80), (-15, -61.6), (-20.6, -65))
    # Observatório.
    put("Telescopio", "telescopio", (44, -35, 30))
    put("Globo", "globo", (37, -40.5), (51, -29.5))
    put("Estante", "estante", (53.4, -38, -90), (53.4, -34, -90), (41, -42.5), (47.2, -42.5))
    put("MesaLeitura", "mesa_leitura", (38.5, -30, 30), (49, -40.2, -10))
    put("Cadeira", "cadeira", (39.2, -31.4, 20))
    put("Castical", "castical_de_pe", (35, -28.1), (53, -42), (43.5, -28.1))
    # Laboratório.
    put("Alambique", "alambique", (39, -50.5), (47.5, -50.5, 180), (54.5, -58, 90))
    put("Jaula", "jaula", (56.2, -49), (52.8, -49), (36, -61), (39.4, -61))
    put("Laje", "laje_morto", (44.6, -56.6, 90))
    put("Laje", "laje_vazia", (50.2, -56.2, 80))
    put("Armario", "armario_frascos", (42.2, -47.6), (51, -62.4))
    put("Castical", "castical_de_pe", (35, -48), (57, -62), (42.3, -62.2), (48.8, -62.2))
    # Capela profana.
    put("Altar", "altar_profano", (35, -81.6))
    for z in (-76, -72.6):
        put("Banco", "banco_igreja", (30.6, z, 180), (39.4, z, 180))
    put("Pilar", "pilar", (26, -79), (26, -72), (44, -79), (44, -72))
    put("Caixao", "caixao_aberto", (22.2, -80.5))
    put("Caixao", "caixao", (48, -80, 0), (48, -75, 0))
    put("Estatua", "estatua", (29.8, -82.4), (40.2, -82.4))
    put("Castical", "castical_de_pe", (21, -83), (49, -67.2), (34, -66.9), (21, -71), (49, -83), (14, -61.6), (23.4, -62))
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
                          ("dama", 23.6, -42, 290), ("dama", 7, -56, 120), ("operario", 21.5, -50.4, 30), ("operario", -27, -11, 60), ("velho", 24.4, -11.5, 200), ("criada", -49.2, -34.5, 80),
                          ("criada", -39.5, -56, 150), ("dama", -34, -77.5, 120), ("cavalheiro", -47, -69.5, 30), ("cavalheiro", 47, -32, 260), ("operario", 42, -59, 90),
                          ("dama", 35, -78.4, 90), ("velho", 41.5, -69, 300), ("criada", 31, -68.6, 20),
                          ("dama", -9.6, -71.6, 40),
                          ("cavalheiro", 9.4, -84.2, 220), ("dama", 9.8, -72.8, 130), ("cavalheiro", -9.2, -84, 310)):
        s.inst("Corpo", f"props/corpos/{kind}", (x, 0, z), a, "Objetos")

    s.node("Neblina", "Node3D")
    mist = s.subres("ShaderMaterial", f'render_priority = 1\nshader = {s.res("Shader", "res://shaders/mist.gdshader")}\nshader_parameter/amount = 0.45\nshader_parameter/strength = 0.3')
    for name, size, pos in (("Jardim", (28, 27), (0, .5, -10.5)), ("Cripta", (18, 13), (22, .4, -53.5)), ("Estufa", (21, 22), (-27.5, .5, -11)),
                            ("Adega", (24, 17), (-46, .4, -54.5)), ("Profana", (30, 18), (35, .4, -75))):
        m = s.subres("PlaneMesh", f"size = Vector2({size[0]}, {size[1]})")
        s.node(name, "MeshInstance3D", "Neblina", transform=xf(pos), material_override=mist, cast_shadow=0, mesh=m)

    # Portões são filhos diretos da fase: ficam fora do mapa de caminhos.
    s.node("Passagens", "Node3D")
    passage(s, "AtalhoSaguao", "grade", (0, 0, -44.5), 180, "Abrir o portão", one_way="true")
    passage(s, "AtalhoCripta", "grade", (12.2, 0, -54), 90, "Abrir o portão", one_way="true")
    passage(s, "AtalhoAposentos", "grade", (-7, 0, -60.8), 180, "Abrir o portão", one_way="true")
    passage(s, "AtalhoCapela", "grade", (7, 0, -60.8), 180, "Abrir o portão", one_way="true")
    passage(s, "PortaSalao", "portao", (0, 0, -61.6), 0, "Examinar a porta")
    s.inst("PortaEntrada", "props/portao", (0, 0, -24.6))
    s.inst("PortaTerraco", "props/portao", (0, 0, -91.6))
    s.inst("Nevoa", "props/nevoa", (0, 0, -65.4))

    s.inst("Fogueira", "props/fogueira", (-4.4, 0, -31.4))
    s.inst("Claymore", "props/claymore_no_jardim", (0, 0, -10.5))
    s.inst("FogueiraAdega", "props/fogueira", (-37.5, 0, -50.5))
    s.inst("FogueiraLaboratorio", "props/fogueira", (36.8, 0, -53.6))
    s.inst("BrasaoAposentos", "props/brasao", (-31.2, 0, -80.5))
    s.inst("BrasaoCapela", "props/brasao", (35, 0, -79.8))
    s.inst("Mosquete", "props/mosquete_no_caixote", (-16.5, 0, -42.6))
    s.inst("AguaBenta", "props/agua_benta", (45.5, 0, -82.2))
    s.inst("FogoGrego", "props/fogo_grego", (-36.5, 0, -40.4))
    for x, z, a in ((-36, -16.2, 90), (35, -4, -90), (-54.5, -31.5, 90), (51.5, -36, -90)):
        s.inst("Maleta", "props/maleta", (x, 0, z), a)
    s.inst("Frasco", "props/frasco_extra", (29.4, 0, -41), 60)

    s.node("Encontros", "Node3D")
    servant = {"foe": "d"}
    group(s, "JardimOeste", 6.5, ((-10.6, -5.6, 30),))
    group(s, "JardimLeste", 6.5, ((10.4, -13, 200),))
    group(s, "Recepcao", 5.5, ((-2.6, -21.6, 180), (2.6, -21.6, 180)), feeding=False, **servant)
    group(s, "Saguao", 7, ((3.2, -39.6, 180),), feeding=False, **servant)
    group(s, "Jantar", 7.5, ((-28.6, -35.5, -90, "b"), (-22.5, -39.6, 180, "a")), feeding=False, **servant)
    group(s, "JantarFome", 6, ((-27.4, -30.3, 130),))
    group(s, "Cozinheiro", 8, ((-22, -55.8, 180, "k"),), feeding=False, **servant)
    group(s, "Cozinha", 7, ((-27, -51.6, 40), (-17.2, -56.4, 20, "c")))
    group(s, "Galeria", 7.5, ((-3.6, -56.6, 180), (3.6, -56.6, 180, "m")), feeding=False, **servant)
    group(s, "GaleriaFome", 6, ((6.6, -56.4, 120),))
    group(s, "Biblioteca", 7.5, ((23.6, -36.6, 90), (17, -41.4, 180, "a")), feeding=False, **servant)
    group(s, "BibliotecaFundo", 6.5, ((28.6, -37.6, 200),))
    group(s, "CriptaGuarda", 7, ((23.4, -51.2, 180),), feeding=False, **servant)
    group(s, "Cripta", 8, ((17.4, -56.8, 180), (25.4, -56.6, 180), (28.8, -55.5, 90, "s")), feeding=False)
    group(s, "Vampiro", 11, ((0, -81, 180),), feeding=False, foe="vampiro", boss="true")

    group(s, "Estufa", 8, ((-22, -10.8, 90), (-31.5, -11, -90, "c")))
    group(s, "EstufaFundo", 8, ((-31.5, -16.3, 30, "v"), (-36, -12, 90, "c"), (-26.5, -4.8, 120)))
    group(s, "Cocheira", 8, ((25, -13.8, 90, "M"), (24.5, -5.5, 60)), feeding=False)
    group(s, "CocheiraFundo", 8, ((34.5, -7, 90, "c"), (35, -17, 120, "c"), (34.8, -11, 90)))
    group(s, "Criados", 8, ((-39.5, -35.6, -90, "a"), (-44, -35, -90, "a")), feeding=False, **servant)
    group(s, "CriadosFundo", 8, ((-51, -35.5, -90, "m"), (-51, -32, -90, "b")), feeding=False, **servant)
    group(s, "Adega", 8, ((-46.5, -53.6, -90), (-43.5, -59.5, -60, "a")), feeding=False, **servant)
    group(s, "AdegaFundo", 7.5, ((-47, -55.5, 180, "k"), (-53.2, -57.5, -90, "c")), feeding=False, **servant)
    group(s, "Aposentos", 8, ((-44.5, -73, 180, "m"), (-39.5, -75.5, 180, "a")), feeding=False, **servant)
    group(s, "AposentosEmboscada", 8, ((-27, -69.5, 180, "k"), (-46.5, -71, -90, "b"), (-23, -77.5, 90, "a")), feeding=False, ambush="true", **servant)
    group(s, "CorredorOeste", 7, ((-13, -62.5, 90, "a"),), feeding=False, **servant)
    group(s, "Observatorio", 8, ((40.5, -35.5, 90, "m"), (47, -37, 90, "a"), (51, -32, 90, "b")), feeding=False, **servant)
    group(s, "Laboratorio", 8, ((50.4, -52.6, 90), (52.3, -54.5, 90, "M"), (46.5, -61, 120)), feeding=False)
    group(s, "LaboratorioFundo", 8, ((54.5, -51.5, 90, "s"), (53.5, -61, 120, "c"), (50.5, -59.5, 90, "c")), feeding=False)
    group(s, "Profana", 8, ((45.5, -70, 180, "b"), (40, -70, -90, "m")), feeding=False, **servant)
    group(s, "ProfanaEmboscada", 8, ((28, -69, 180, "k"), (23.5, -76.5, -90, "a"), (46.5, -77.5, 90)), feeding=False, ambush="true", **servant)
    group(s, "CorredorLeste", 7, ((13, -62.5, -90),), feeding=False, **servant)

    places(s, OPEN, NAMES, ZONES)

    s.inst("Player", "player", (0, .1, 0), camera_rig='NodePath("../CameraRig")',
           melee_found='Array[String](["sabre", "machado"])', guns_found='Array[String](["flintlock", "bacamarte", "revolver", "besta"])',
           relics_found='Array[String](["fogo_grego", "cruz", "agua_benta"])', max_fires=2, max_waters=4)
    s.inst("CameraRig", "camera_rig", (0, 0, 0), target='NodePath("../Player")')
    s.nodes[-1] = "\n".join(l for l in s.nodes[-1].split("\n") if not l.startswith("transform"))


if __name__ == "__main__":
    props()
    s, free = mansion()
    s.save("mansao_world")
    (ROOT / "scenes/mansao.tscn").write_text((ROOT / "scenes/cidade.tscn").read_text().replace("cidade_world", "mansao_world").replace('"Cidade"', '"Mansao"'))
    for z in range(-106, 5, 2):
        print(f"{z:5}", "".join("." if (x, z) in free else " " for x in range(-60, 60)))
