"""Gera scenes/ponte_ilha.tscn, a Ilha Kampa e a guarita da fase da ponte. Uso: python3 tools/gerar_ilha.py
Sobrescreve o que foi editado à mão nesse arquivo. Grades, itens e fogueiras ficam em scenes/ponte_world.tscn."""
import random

from gerar_cidade import Scene, cells, group, places, xf

rnd = random.Random(5)

# Áreas livres (x0, x1, z0, z1). Norte é -Z; a ponte ocupa x de -5,5 a 5,5.
OPEN = {
    "ponte": (-5.5, 5.5, -133, 10),
    "ida": (-18, -5.5, -55, -50),
    "largo": (-38, -18, -62, -44),
    "rua_cais": (-35, -30, -44, -34),
    "cais": (-52, -20, -34, -18),
    "molhe": (-46, -42, -18, -5),
    "rua_moinho": (-46, -38, -60, -54),
    "moinho": (-62, -46, -70, -46),
    "portao_ilha": (-56, -51, -76, -70),
    "margem": (-62, -42, -92, -76),
    "pomar": (-42, -20, -92, -65),
    "volta": (-20, -5.5, -70, -65),
    "guarita_ponte": (5.5, 9, -115, -110),
    "guarita": (9, 21, -120, -105),
}
NAMES = {"ponte": "Ponte Carlos", "largo": "Ilha Kampa", "cais": "Cais", "moinho": "Moinho", "margem": "Margem", "pomar": "Pomar", "guarita": "Guarita"}


def parapets(s):
    """Mureta em toda beira que não dá para outra área."""
    half = lambda r: [round(v * 2) for v in r]
    free = set()
    for r in OPEN.values():
        x0, x1, z0, z1 = half(r)
        free |= {(x, z) for x in range(x0, x1) for z in range(z0, z1)}
    bridge = {(x, z) for x in range(-11, 11) for z in range(-266, 20)}
    for dx, dz in ((-1, 0), (1, 0), (0, -1), (0, 1)):
        edge = {(x, z) for x, z in free - bridge if (x + dx, z + dz) not in free}
        while edge:
            x, z = min(edge)
            n = 0
            while (x + (n if dz else 0), z + (n if dx else 0)) in edge:
                edge.remove((x + (n if dz else 0), z + (n if dx else 0)))
                n += 1
            length = n / 2
            cx = x / 2 + (length / 2 if dz else .25 + dx * .25)
            cz = z / 2 + (length / 2 if dx else .25 + dz * .25)
            size = lambda w, h: (length + (.5 if dz else 0), h, w) if dz else (w, h, length)
            s.mesh("Mureta", size(.5, 1), "pedra_escura", (cx, .5, cz), parent="Muretas")
            s.mesh("Pingadeira", size(.7, .18), "pedra", (cx, 1.08, cz), parent="Muretas")
            s.solid(size(.6, 2.5), (cx, 1.25, cz), parent="Muretas")


def island():
    s = Scene("Ilha", "Node3D")
    s.node("Chao", "StaticBody3D")
    FLOOR = {"pomar": "terra", "margem": "terra", "molhe": "madeira", "moinho": "laje"}
    for name, (x0, x1, z0, z1) in OPEN.items():
        if name == "ponte":
            continue
        size, at = (x1 - x0, 1, z1 - z0), ((x0 + x1) / 2, -.5, (z0 + z1) / 2)
        s.mesh(name.capitalize(), size, FLOOR.get(name, "calcamento"), at, parent="Chao")
        s.solid(size, at, parent="Chao")
        if name not in ("ida", "volta", "molhe"):
            s.mesh("Base", (size[0] + .8, 5, size[2] + .8), "pedra_escura", (at[0], -3.45, at[2]), parent="Chao")
    # Pilares da passarela, do retorno e do molhe.
    for x, z, w, d in ((-12, -52.5, 2.4, 5.4), (-13, -67.5, 2.4, 5.4), (-44, -15, 3, 1), (-44, -10, 3, 1), (-44, -6, 3, 1)):
        s.mesh("Pilar", (w, 5, d), "pedra_fuligem", (x, -3.4, z), parent="Chao")
    s.node("Muretas", "StaticBody3D")
    parapets(s)

    s.node("Edificios", "Node3D")
    for name, x, z, a in (("casa_ocre", -34.5, -55.2, 0), ("casa_rosa", -21.5, -55.5, 0), ("casa_verde", -45, -55 + 21.1 - .1, 0),
                          ("moinho", -56, -62.5, 0), ("casa_rosa", -25, -85, 0), ("casa_ocre", 16.9, -113, 0)):
        s.inst(name.split("_")[0].capitalize(), f"props/{name}", (x, 0, z), a, "Edificios")
    # A casa do cais fica atrás dele, fora da área de andar.
    s.node("Objetos", "Node3D")

    def put(name, prop, *spots):
        for x, z, *r in spots:
            s.inst(name, f"props/{prop}", (x, 0, z), r[0] if r else 0, "Objetos")
    put("Poco", "poco", (-27.5, -51, 20))
    put("Lampiao", "lampiao", (-17.5, -50.6), (-37, -45), (-30.6, -39), (-21, -19.2), (-45.4, -19.5), (-46.6, -46.8), (-50.4, -71.5), (-43, -77), (-21, -66), (-38, -75), (9.6, -119.2), (-61, -91))
    put("LampiaoApagado", "lampiao_apagado", (-19, -61), (-34.4, -35), (-51, -19), (-61, -47), (-61, -77), (-29, -91), (20, -106))
    put("Caixotes", "caixotes", (-24, -45, 10), (-50, -32, 90), (-24, -32.6), (-36.6, -19.6, 10), (-60.6, -69, 90), (10.2, -106.3, 15))
    put("Barris", "barris", (-36.6, -50, 90), (-30, -19.4, 180), (-48, -69), (19.8, -109, -90), (-43.2, -90.6, 40))
    put("Redes", "redes", (-27, -29, 20), (-41, -30.5, -8), (-47.5, -24, 70), (-56, -90.2, 5))
    put("Barco", "barco", (-38, -25, 70), (-32, -21.6, 105), (-58.6, -84, 15), (-49.5, -88.8, 80))
    put("Sacas", "sacas", (-50.4, -60), (-60, -59, 80), (-48.2, -50, 30), (12, -118.6))
    put("Carruagem", "carruagem", (-26.5, -60, 84))
    put("Arvore", "arvore", (-37, -70, 20), (-31, -68.5, 120), (-36.5, -80, 200), (-30.5, -76, 300), (-37.5, -87.5, 60), (-23, -73.5, 160), (-47, -84.5, 90))
    put("Lapide", "lapide_cruz", (-40.4, -88.6, 30))
    put("Barricada", "barricada", (-52, -81, 20), (-14, -52.8, 78), (14, -107.5, -10))
    for kind, x, z, a in (("operario", -24, -48, 70), ("dama", -32.5, -40, 160), ("velho", -41.5, -22, 30), ("operario", -44, -12, 100),
                          ("criada", -51, -65.8, 240), ("cavalheiro", -57, -79.5, 10), ("dama", -33, -83.5, 130), ("guarda", 13.5, -112.9, 180)):
        s.inst("Corpo", f"props/corpos/{kind}", (x, 0, z), a, "Objetos")

    s.node("Neblina", "Node3D")
    mist = s.subres("ShaderMaterial", f'render_priority = 1\nshader = {s.res("Shader", "res://shaders/mist.gdshader")}\nshader_parameter/amount = 0.38\nshader_parameter/strength = 0.3')
    m = s.subres("PlaneMesh", "size = Vector2(43, 76)")
    s.node("Ilha", "MeshInstance3D", "Neblina", transform=xf((-40.5, .4, -55)), material_override=mist, cast_shadow=0, mesh=m)

    s.node("Encontros", "Node3D")
    group(s, "IlhaLargo", 8, ((-27, -47.2, -90), (-31.5, -48.5, 200)))
    group(s, "IlhaRua", 7.5, ((-41.5, -57.5, -90, "c"), (-44, -56, -90, "c")), feeding=False)
    group(s, "RuaCais", 7, ((-33, -37.5, 30),))
    group(s, "Cais", 8, ((-43.5, -21, 60), (-36, -28.5, 90)))
    group(s, "Emboscada", 8, ((-22, -22, 90), (-31, -31.5, 90), (-26, -19.5, 90, "c")), feeding=False, ambush="true")
    group(s, "Molhe", 6, ((-44, -9, 0, "c"),), sight=False)
    group(s, "Moinho", 8.5, ((-52, -57, -90, "M"), (-58.5, -52.5, -60)), feeding=False)
    group(s, "Margem", 8, ((-47.5, -80, 90, "v"), (-55, -84.5, 200)))
    group(s, "Pomar", 8, ((-34, -73, 90), (-27.5, -79, 120, "c"), (-33.5, -86, 60)))
    group(s, "Guarita", 7.5, ((14, -109.8, 90), (18, -107.2, 120, "c")))
    return s


if __name__ == "__main__":
    s = island()
    s.save("ponte_ilha")
    # O nó Areas precisa ser filho direto da fase: sai em uma cena própria.
    p = Scene("Areas", "Node3D")
    places(p, OPEN, NAMES, ("largo",))
    p.nodes = [p.nodes[0]] + [n.replace('parent="Areas"', 'parent="."') for n in p.nodes[2:]]
    p.save("ponte_areas")
