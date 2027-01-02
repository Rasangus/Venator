"""Peças das áreas novas das fases, em scenes/props/. Uso: python3 tools/pecas_fases.py
Sobrescreve o que foi editado à mão nesses arquivos."""
import random

from gerar_cidade import WARM, Scene, xf
from gerar_hospital import CANDLE

rnd = random.Random(31)


def cyl(s, name, top, bottom, h, seg, mat, pos, r=(0, 0, 0), **k):
    s.mesh(name, (top, bottom, h, seg), mat, pos, r, "cyl", **k)


def items():
    # Maleta de médico com amostras: o achado comum das áreas opcionais.
    s = Scene("Maleta", "Node3D", "sample_case", label='"Abrir a maleta"', radius=2.4)
    s.mesh("Fundo", (.9, .3, .5), "couro", (0, .15, 0))
    s.mesh("Forro", (.8, .04, .4), "faixa", (0, .3, 0))
    s.mesh("Tampa", (.9, .5, .08), "couro", (0, .5, -.3), (-16, 0, 0))
    s.node("Item", "Node3D")
    for x in (-.24, 0, .24):
        cyl(s, "Frasco", .05, .07, .26, 6, "faixa", (x, .44, 0), parent="Item")
        cyl(s, "Rolha", .04, .04, .07, 6, "moldura", (x, .6, 0), parent="Item")
    s.light("Brilho", (0, .9, .3), "1, 0.55, 0.45", 1.8, 2.6, "Item")
    s.save("props/maleta")

    s = Scene("ChaveNoCroque", "Node3D", "pickup", label='"Pegar a chave"', radius=2.4)
    s.inst("Corpo", "props/corpos/operario", (0, 0, 0))
    s.node("Item", "Node3D", transform=xf((.8, .08, .1)))
    cyl(s, "Argola", .16, .16, .06, 8, "lampiao_luz", (0, 0, -.25), parent="Item")
    s.mesh("Haste", (.07, .06, .5), "lampiao_luz", (0, 0, .1), parent="Item")
    s.mesh("Dente", (.16, .06, .07), "lampiao_luz", (.1, 0, .3), parent="Item")
    s.light("Brilho", (0, .7, 0), WARM, 1.8, 2.4, "Item")
    s.save("props/corpo_chave_barqueiro")

    # Mesa do diretor, com a chave sobre os papéis.
    s = Scene("MesaDiretor", "Node3D", "pickup", label='"Pegar a chave"', radius=2.8)
    s.node("Mesa", "StaticBody3D")
    s.mesh("Corpo", (2.6, .85, 1.1), "madeira", (0, .43, 0), parent="Mesa")
    s.mesh("Tampo", (2.8, .1, 1.3), "couro", (0, .9, 0), parent="Mesa")
    for x, z, a in ((-.6, .1, 12), (-.2, -.2, -20), (.75, .15, 6)):
        s.mesh("Papel", (.36, .02, .5), "moldura", (x, .96, z), (0, a, 0), parent="Mesa")
    cyl(s, "Tinteiro", .06, .08, .14, 6, "cartola", (1.1, 1.02, -.3), parent="Mesa")
    s.solid((2.8, 1.2, 1.3), (0, .6, 0), parent="Mesa")
    s.node("Item", "Node3D", transform=xf((.25, 1, .2), (0, 70, 0)))
    cyl(s, "Argola", .16, .16, .06, 8, "lampiao_luz", (0, 0, -.25), parent="Item")
    s.mesh("Haste", (.07, .06, .5), "lampiao_luz", (0, 0, .1), parent="Item")
    s.mesh("Dente", (.16, .06, .07), "lampiao_luz", (.1, 0, .3), parent="Item")
    s.light("Brilho", (0, .7, .3), WARM, 1.8, 2.6, "Item")
    s.save("props/mesa_diretor")


    # Armas de fogo e besta das áreas novas: sobre um caixote, com um pano.
    for weapon, label in (("besta", "Pegar besta"), ("mosquete", "Pegar mosquete")):
        s = Scene(weapon.capitalize() + "NoCaixote", "Node3D", "pickup", label=f'"{label}"', radius=2.4)
        s.node("Caixote", "StaticBody3D")
        s.mesh("Corpo", (1.9, .8, .9), "madeira", (0, .4, 0), parent="Caixote")
        for x in (-.85, .85):
            s.mesh("Ripa", (.12, .86, .96), "couro", (x, .42, 0), parent="Caixote")
        s.mesh("Pano", (1.3, .05, 1), "faixa", (0, .82, 0), (0, 4, 0), parent="Caixote")
        s.solid((1.9, 1, .9), (0, .5, 0), parent="Caixote")
        s.node("Item", "Node3D")
        s.inst(weapon.capitalize(), f"weapons/{weapon}", (0, 0, 0), parent="Item")
        s.nodes[-1] = s.nodes[-1].split("\ntransform")[0] + "\ntransform = " + xf((.45 if weapon == "mosquete" else .2, .95, .1), (0, 12, 90), 1.4)
        s.light("Brilho", (0, 1.6, .6), WARM, 1.8, 2.8, "Item")
        s.save(f"props/{weapon}_no_caixote")


def island():
    s = Scene("Barco", "StaticBody3D")
    s.mesh("Fundo", (1.1, .12, 3), "madeira", (0, .12, 0))
    for x in (-1, 1):
        s.mesh("Costado", (.1, .5, 3), "couro", (x * .6, .36, 0), (0, 0, -x * 14))
        s.mesh("Proa", (.1, .5, 1), "couro", (x * .34, .36, -1.9), (0, x * 36, 0))
    s.mesh("Popa", (1.2, .5, .1), "couro", (0, .36, 1.5))
    for z in (-.7, .5):
        s.mesh("Banco", (1.2, .07, .3), "madeira", (0, .46, z))
    s.mesh("Remo", (.08, .06, 2.6), "madeira", (.2, .6, 0), (4, 12, 0))
    s.solid((1.4, 1, 4), (0, .5, -.3))
    s.save("props/barco")

    s = Scene("Redes", "StaticBody3D")
    for x in (-1.7, 1.7):
        s.mesh("Poste", (.12, 2, .12), "madeira", (x, 1, 0))
    s.mesh("Vara", (3.6, .1, .1), "madeira", (0, 1.95, 0))
    for i in range(9):
        s.mesh("Corda", (.04, rnd.uniform(1.1, 1.6), .04), "moldura", (-1.5 + i * .375, 1.25, 0), (0, 0, rnd.uniform(-6, 6)))
    for y in (.8, 1.2, 1.6):
        s.mesh("Malha", (3.2, .04, .04), "moldura", (0, y, 0), (0, 0, rnd.uniform(-2, 2)))
    s.solid((3.7, 2, .4), (0, 1, 0))
    s.save("props/redes")

    # Moinho: casa de pedra, com a roda na parede do leste. A frente olha para +Z.
    s = Scene("Moinho", "StaticBody3D", "building")
    s.mesh("Paredes", (8, 5, 7), "pedra_escura_predio", (0, 2.5, -3.5))
    s.mesh("Madeira", (8.3, 2.4, 7.3), "madeira_predio", (0, 6, -3.5))
    s.mesh("Telhado", (7.8, 3.2, 8.8), "telha_escura_predio", (0, 8.7, -3.5), (0, 90, 0), "prism")
    s.mesh("Porta", (1.6, 2.8, .2), "couro_predio", (-2, 1.4, .05))
    s.mesh("Janela", (1, 1.2, .2), "janela_acesa_predio", (1.6, 6, .15))
    cyl(s, "Aro", 2.7, 2.7, .7, 12, "couro_predio", (4.5, 2, -3.5), (0, 0, 90))
    cyl(s, "Miolo", 2.2, 2.2, .76, 12, "cartola_predio", (4.5, 2, -3.5), (0, 0, 90))
    for a in (0, 45, 90, 135):
        s.mesh("Raio", (.8, 5.3, .22), "madeira_predio", (4.52, 2, -3.5), (a, 0, 0))
    cyl(s, "Eixo", .3, .3, 1.2, 8, "ferro_predio", (4.5, 2, -3.5), (0, 0, 90))
    s.solid((8, 7, 7), (0, 3.5, -3.5))
    s.solid((1, 5, 5.6), (4.5, 2.5, -3.5))
    s.save("props/moinho")

    s = Scene("Sacas", "StaticBody3D")
    for x, y, z, a in ((-.5, .22, 0, 8), (.45, .22, .1, -12), (0, .62, 0, 20), (.1, .22, .8, 80)):
        s.mesh("Saca", (.9, .42, .6), "moldura", (x, y, z), (0, a, 0))
        s.mesh("Boca", (.14, .2, .3), "couro", (x + .48, y, z), (0, a, 0))
    s.solid((2, 1, 1.6), (0, .5, .3))
    s.save("props/sacas")


def town():
    for name, mat in (("tina_curtume", "faixa"), ("tina_cal", "moldura"), ("tina_agua", "rio")):
        s = Scene("Tina", "StaticBody3D")
        cyl(s, "Corpo", 1.1, .95, .9, 10, "madeira", (0, .45, 0))
        cyl(s, "Aro", 1.14, 1.12, .1, 10, "ferro", (0, .7, 0))
        cyl(s, "Aro", 1.04, 1.02, .1, 10, "ferro", (0, .2, 0))
        cyl(s, "Liquido", .96, .96, .04, 10, mat, (0, .9, 0))
        s.mesh("Pa", (.08, 1.6, .08), "couro", (.3, 1.2, .1), (20, 0, -24))
        s.solid((2, 1.2, 2), (0, .6, 0))
        s.save(f"props/{name}")

    for name, mats in (("varal_couros", ("couro", "reboco_ocre", "faixa")), ("varal_lencois", ("aco", "pedra", "aco"))):
        s = Scene("Varal", "StaticBody3D")
        for x in (-2, 2):
            s.mesh("Poste", (.14, 2.3, .14), "madeira", (x, 1.15, 0))
            s.mesh("Pe", (.1, .1, 1), "madeira", (x, .05, 0))
        s.mesh("Vara", (4.2, .09, .09), "madeira", (0, 2.2, 0))
        for i, x in enumerate((-1.25, 0, 1.25)):
            h = rnd.uniform(1.3, 1.75)
            s.mesh("Pano", (1, h, .07), mats[i], (x, 2.15 - h / 2, 0), (rnd.uniform(-4, 4), 0, rnd.uniform(-3, 3)))
        s.solid((4.2, 2.2, .5), (0, 1.1, 0))
        s.save(f"props/{name}")

    s = Scene("Fardos", "StaticBody3D")
    for x, y, z, a in ((-.75, .45, 0, 4), (.75, .45, .1, -5), (.05, 1.3, .05, 12)):
        s.mesh("Fardo", (1.3, .85, 1), "reboco_ocre", (x, y, z), (0, a, 0))
        for d in (-.3, .3):
            s.mesh("Corda", (.08, .9, 1.05), "couro", (x + d, y, z), (0, a, 0))
    s.solid((3, 1.8, 1.3), (0, .9, 0))
    s.save("props/fardos")

    s = Scene("Guindaste", "StaticBody3D")
    cyl(s, "Base", 1.2, 1.4, .5, 8, "pedra_fuligem", (0, .25, 0))
    s.mesh("Mastro", (.4, 4.6, .4), "madeira", (0, 2.5, 0))
    s.mesh("Lanca", (.3, 4.4, .3), "madeira", (1.5, 4, 0), (0, 0, -58))
    s.mesh("Escora", (.2, 2, .2), "madeira", (.7, 3.1, 0), (0, 0, -40))
    s.mesh("Corda", (.06, 2.8, .06), "moldura", (3.3, 3.7, 0))
    s.mesh("Carga", (1, .8, 1), "couro", (3.3, 2, 0), (0, 20, 0))
    cyl(s, "Roda", .6, .6, .2, 10, "ferro", (0, 1.2, .4), (90, 0, 0))
    s.solid((2.4, 4, 2.4), (0, 2, 0))
    s.save("props/guindaste")

    s = Scene("Cruzeiro", "StaticBody3D")
    for i, r in enumerate((1.5, 1.1)):
        cyl(s, "Degrau", r, r + .1, .3, 8, "pedra_fuligem", (0, .15 + i * .3, 0))
    s.mesh("Haste", (.4, 3.2, .4), "pedra", (0, 2.2, 0))
    s.mesh("Bracos", (1.7, .4, .36), "pedra", (0, 3, 0))
    for x in (-.8, -.3, .6):
        cyl(s, "Vela", .05, .06, .2, 6, "moldura", (x, .7, .7))
        s.mesh("Chama", (.07, .12, .07), "lampiao_luz", (x, .86, .7))
    s.light("Luz", (0, 1.2, 1.1), CANDLE, 1.5, 5)
    s.solid((2.2, 3, 2.2), (0, 1.5, 0))
    s.save("props/cruzeiro")


def ward():
    # Frente de cela: barras com a porta arrombada.
    s = Scene("Cela", "StaticBody3D")
    for x in (-1.9, -1.4, -.9, 1.4, 1.9):
        cyl(s, "Barra", .05, .05, 2.5, 6, "ferro", (x, 1.25, 0))
    for y in (.1, 2.5):
        s.mesh("Travessa", (4, .1, .1), "ferro", (0, y, 0))
    s.node("Porta", "Node3D", transform=xf((-.7, 0, 0), (0, 64, 0)))
    for x in (.1, .6, 1.1, 1.6):
        cyl(s, "Barra", .05, .05, 2.2, 6, "ferro", (x, 1.25, 0), parent="Porta")
    for y in (.2, 2.3):
        s.mesh("Travessa", (1.7, .1, .1), "ferro", (.85, y, 0), parent="Porta")
    s.solid((1.3, 2.5, .2), (-1.4, 1.25, 0))
    s.solid((.8, 2.5, .2), (1.65, 1.25, 0))
    s.save("props/cela")

    s = Scene("BancoIgreja", "StaticBody3D")
    s.mesh("Assento", (3, .1, .5), "madeira", (0, .5, 0))
    s.mesh("Encosto", (3, .8, .08), "madeira", (0, .9, .26), (8, 0, 0))
    for x in (-1.5, 1.5):
        s.mesh("Lado", (.1, 1, .7), "couro", (x, .5, .05))
    s.solid((3.1, 1.2, .8), (0, .6, .05))
    s.save("props/banco_igreja")

    for name, cloth, cross in (("altar", "moldura", 1), ("altar_profano", "tapete", -1)):
        s = Scene("Altar", "StaticBody3D")
        s.mesh("Estrado", (4.6, .2, 2), "pedra_fuligem", (0, .1, .2))
        s.mesh("Mesa", (3, 1, 1), "pedra", (0, .7, 0))
        s.mesh("Toalha", (2, .06, 1.08), cloth, (0, 1.22, 0))
        s.mesh("Barra", (2, .5, .04), cloth, (0, .97, .54))
        s.mesh("Cruz", (.16, 1.5, .12), "latao", (0, 2, -.35))
        s.mesh("Cruz", (.8, .16, .12), "latao", (0, 2 + .32 * cross, -.35))
        for x in (-1.2, -.9, .9, 1.2):
            h = .24 + abs(x) * .1
            cyl(s, "Vela", .05, .06, h, 6, "moldura", (x, 1.2 + h / 2, -.1))
            s.mesh("Chama", (.07, .13, .07), "lampiao_luz", (x, 1.28 + h, -.1))
        s.light("Luz", (0, 2.2, 1), CANDLE if cross > 0 else "1, 0.4, 0.3", 2, 7)
        s.solid((3.2, 2, 1.2), (0, 1, 0))
        s.save(f"props/{name}")

    s = Scene("Fonte", "StaticBody3D")
    cyl(s, "Bacia", 2, 1.9, .7, 12, "pedra_escura", (0, .35, 0))
    cyl(s, "Agua", 1.75, 1.75, .04, 12, "tapete", (0, .7, 0))
    cyl(s, "Coluna", .3, .4, 1.9, 8, "pedra", (0, .95, 0))
    cyl(s, "Taca", .8, .3, .3, 10, "pedra", (0, 1.9, 0))
    s.mesh("Anjo", (.3, .8, .3), "pedra", (0, 2.45, 0))
    for x in (-1, 1):
        s.mesh("Asa", (.5, .6, .08), "pedra", (x * .32, 2.6, -.1), (0, x * 20, x * 24))
    s.solid((3.4, 1.6, 3.4), (0, .8, 0))
    s.save("props/fonte")

    s = Scene("Caldeira", "StaticBody3D")
    cyl(s, "Corpo", 1.3, 1.3, 3.4, 12, "ferro", (0, 1.6, 0), (0, 0, 90))
    for x in (-1.2, 0, 1.2):
        cyl(s, "Cinta", 1.36, 1.36, .14, 12, "aco", (x, 1.6, 0), (0, 0, 90))
    s.mesh("Base", (3.2, .5, 1.8), "pedra_fuligem", (0, .25, 0))
    s.mesh("Fornalha", (1.1, .7, .2), "fogo_laranja", (0, .95, 1.22))
    s.mesh("Moldura", (1.4, .16, .24), "ferro", (0, 1.38, 1.22))
    cyl(s, "Chamine", .3, .3, 2.2, 8, "ferro", (1, 3.6, -.3))
    s.light("Luz", (0, 1, 2), "1, 0.5, 0.25", 2.2, 6)
    s.solid((3.5, 3, 2.6), (0, 1.5, 0))
    s.save("props/caldeira")


def manor():
    s = Scene("Canteiro", "StaticBody3D")
    s.mesh("Caixa", (3.6, .6, 1.3), "madeira", (0, .3, 0))
    s.mesh("Terra", (3.4, .06, 1.1), "terra", (0, .6, 0))
    for i in range(7):
        x, h = -1.5 + i * .5, rnd.uniform(.5, 1.2)
        s.mesh("Caule", (.08, h, .08), "folhagem", (x, .6 + h / 2, rnd.uniform(-.25, .25)), (rnd.uniform(-14, 14), 0, rnd.uniform(-14, 14)))
        s.mesh("Folhas", (.5, .16, .5), "folhagem", (x, .6 + h * .7, rnd.uniform(-.2, .2)), (0, rnd.uniform(0, 90), rnd.uniform(-20, 20)))
        if i % 2:
            s.mesh("Flor", (.22, .2, .22), "faixa", (x, .66 + h, 0), (0, 40, 0))
    s.solid((3.6, 1.2, 1.3), (0, .6, 0))
    s.save("props/canteiro")

    s = Scene("Baia", "StaticBody3D")
    for y in (.5, .95, 1.4):
        s.mesh("Tabua", (3.4, .3, .1), "madeira", (0, y, 0))
    for x in (-1.7, 1.7):
        s.mesh("Poste", (.22, 1.9, .22), "couro", (x, .95, 0))
    s.solid((3.6, 1.8, .3), (0, .9, 0))
    s.save("props/baia")

    s = Scene("Feno", "StaticBody3D")
    for x, y, z, a in ((-.5, .35, 0, 6), (.65, .35, .1, -8), (.05, .95, 0, 14)):
        s.mesh("Feno", (1.1, .65, .9), "reboco_ocre", (x, y, z), (0, a, 0))
        s.mesh("Cinta", (.06, .68, .94), "couro", (x, y, z), (0, a, 0))
    s.solid((2.4, 1.3, 1.1), (0, .65, 0))
    s.save("props/feno")

    s = Scene("Tonel", "StaticBody3D")
    cyl(s, "Corpo", 1.1, 1.1, 2, 12, "madeira", (0, 1.35, 0), (90, 0, 0))
    for z in (-.8, .8):
        cyl(s, "Aro", 1.16, 1.16, .14, 12, "ferro", (0, 1.35, z), (90, 0, 0))
    cyl(s, "Tampa", .95, .95, .08, 12, "couro", (0, 1.35, 1), (90, 0, 0))
    s.mesh("Torneira", (.1, .1, .3), "latao", (0, .7, 1.15))
    for z in (-.6, .6):
        s.mesh("Berco", (1.9, .5, .3), "couro", (0, .25, z))
    s.mesh("Poca", (.8, .02, .7), "tapete", (.1, .012, 1.5), (0, 20, 0))
    s.solid((2.1, 2.3, 2.2), (0, 1.15, 0))
    s.save("props/tonel")

    s = Scene("Garrafeira", "StaticBody3D")
    for x in (-1.4, 0, 1.4):
        s.mesh("Montante", (.1, 2.3, .5), "madeira", (x, 1.15, 0))
    for i, y in enumerate((.25, .8, 1.35, 1.9)):
        s.mesh("Prateleira", (2.9, .07, .5), "couro", (0, y - .14, 0))
        for j in range(8):
            if rnd.random() < .78:
                cyl(s, "Garrafa", .08, .1, .5, 6, rnd.choice(("folhagem", "cartola", "tapete")), (-1.2 + j * .34, y, .03), (90, 0, 0))
    s.solid((3, 2.3, .6), (0, 1.15, 0))
    s.save("props/garrafeira")

    s = Scene("CamaDossel", "StaticBody3D")
    s.mesh("Estrado", (2.4, .4, 3), "madeira", (0, .3, 0))
    s.mesh("Colchao", (2.2, .3, 2.8), "moldura", (0, .62, 0))
    s.mesh("Colcha", (2.3, .1, 1.9), "tapete", (0, .8, .45))
    for x in (-.55, .55):
        s.mesh("Travesseiro", (.8, .2, .5), "pedra", (x, .84, -1))
    s.mesh("Cabeceira", (2.4, 1.6, .16), "couro", (0, 1, -1.5))
    for x in (-1.15, 1.15):
        for z in (-1.45, 1.45):
            s.mesh("Coluna", (.14, 2.7, .14), "madeira", (x, 1.35, z))
        s.mesh("Cortina", (.1, 1.7, .6), "tapete", (x, 1.8, -1.05))
        s.mesh("Friso", (.1, .3, 3), "tapete", (x, 2.6, 0))
    for z in (-1.45, 1.45):
        s.mesh("Friso", (2.4, .3, .1), "tapete", (0, 2.6, z))
    s.solid((2.5, 1.8, 3.1), (0, .9, 0))
    s.save("props/cama_dossel")

    s = Scene("Telescopio", "StaticBody3D")
    for a in (0, 120, 240):
        s.mesh("Pe", (.1, 1.9, .1), "madeira", (0, .85, 0), (16, a, 0))
    cyl(s, "Tubo", .26, .18, 2.8, 10, "latao", (0, 2, 0), (-52, 30, 0))
    cyl(s, "Anel", .3, .3, .16, 10, "ferro", (0, 2, 0), (-52, 30, 0))
    s.solid((1.3, 2, 1.3), (0, 1, 0))
    s.save("props/telescopio")

    s = Scene("Globo", "StaticBody3D")
    cyl(s, "Base", .4, .5, .14, 8, "madeira", (0, .07, 0))
    s.mesh("Haste", (.1, .7, .1), "latao", (0, .45, 0))
    cyl(s, "Terra", .36, .62, .3, 10, "rio", (0, 1.1, 0), (0, 0, 20))
    cyl(s, "Terra", .62, .36, .3, 10, "folhagem", (.1, 1.38, 0), (0, 0, 20))
    cyl(s, "Aro", .74, .74, .06, 12, "latao", (.05, 1.24, 0), (0, 0, 20))
    s.solid((1.2, 1.7, 1.2), (0, .85, 0))
    s.save("props/globo")

    s = Scene("Alambique", "StaticBody3D")
    s.mesh("Tampo", (3, .1, 1.1), "madeira", (0, .92, 0))
    for x in (-1.3, 1.3):
        s.mesh("Pe", (.14, .88, .9), "couro", (x, .44, 0))
    cyl(s, "Balao", .2, .34, .5, 8, "reboco_verde", (-.9, 1.22, 0))
    cyl(s, "Gargalo", .07, .1, .5, 6, "reboco_verde", (-.9, 1.7, 0))
    s.mesh("Tubo", (1.3, .06, .06), "latao", (-.3, 1.86, 0), (0, 0, -14))
    cyl(s, "Retorta", .18, .28, .4, 8, "faixa", (.4, 1.18, 0))
    for x, m in ((.9, "aco"), (1.15, "faixa"), (1.35, "reboco_verde")):
        cyl(s, "Frasco", .06, .09, .28, 6, m, (x, 1.12, -.2))
    s.light("Luz", (-.8, 1.9, .4), "0.6, 1, 0.55", 1.5, 5)
    s.solid((3, 1.5, 1.1), (0, .75, 0))
    s.save("props/alambique")

    s = Scene("Jaula", "StaticBody3D")
    for y in (.08, 2.3):
        s.mesh("Chapa", (1.9, .14, 1.9), "ferro", (0, y, 0))
    for i in range(5):
        for a, b in ((-.9 + i * .45, .9), (-.9 + i * .45, -.9), (.9, -.9 + i * .45), (-.9, -.9 + i * .45)):
            s.mesh("Barra", (.07, 2.2, .07), "aco", (a, 1.2, b))
    s.mesh("Mancha", (1.1, .02, .9), "tapete", (0, .17, .1), (0, 16, 0))
    s.solid((1.9, 2.3, 1.9), (0, 1.15, 0))
    s.save("props/jaula")


if __name__ == "__main__":
    items()
    island()
    town()
    ward()
    manor()
