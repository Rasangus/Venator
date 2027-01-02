"""Gera scenes/cidade_world.tscn e as peças novas em scenes/props/. Uso: python3 tools/gerar_cidade.py
Sobrescreve o que foi editado à mão nesses arquivos."""
import math
import random
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
rnd = random.Random(7)


def f(x):
    return f"{round(x, 4) + 0:g}"


def rot(rx=0, ry=0, rz=0):
    """Graus; ordem YXZ, como na Godot."""
    a, b, c = (math.radians(v) for v in (rx, ry, rz))
    X = [[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]]
    Y = [[math.cos(b), 0, math.sin(b)], [0, 1, 0], [-math.sin(b), 0, math.cos(b)]]
    Z = [[math.cos(c), -math.sin(c), 0], [math.sin(c), math.cos(c), 0], [0, 0, 1]]
    mul = lambda p, q: [[sum(p[i][k] * q[k][j] for k in range(3)) for j in range(3)] for i in range(3)]
    return mul(mul(Y, X), Z)


def xf(pos=(0, 0, 0), r=(0, 0, 0), scale=1):
    m = rot(*r)
    return "Transform3D(" + ", ".join(f(v * scale) for row in m for v in row) + ", " + ", ".join(f(v) for v in pos) + ")"


class Scene:
    def __init__(self, name, kind="Node3D", script=None, **props):
        self.ext, self.sub, self.nodes, self.names = {}, {}, [], set()
        self.raw = []
        head = f'[node name="{name}" type="{kind}"]'
        if script:
            props = {"script": self.res("Script", f"res://scripts/{script}.gd"), **props}
        self.put(head, props)

    def res(self, kind, path):
        if path not in self.ext:
            self.ext[path] = (kind, f"{len(self.ext) + 1}_{Path(path).stem}")
        return f'ExtResource("{self.ext[path][1]}")'

    def subres(self, kind, body):
        key = (kind, body)
        if key not in self.sub:
            self.sub[key] = f"{kind}_{len(self.sub) + 1}"
        return f'SubResource("{self.sub[key]}")'

    def put(self, head, props):
        self.nodes.append(head + "".join(f"\n{k} = {v}" for k, v in props.items()))

    def unique(self, parent, name):
        n, i = name, 2
        while (parent, n) in self.names:
            n, i = f"{name}{i}", i + 1
        self.names.add((parent, n))
        return n

    def node(self, name, kind, parent=".", **props):
        name = self.unique(parent, name)
        self.put(f'[node name="{name}" type="{kind}" parent="{parent}"]', props)
        return name if parent == "." else f"{parent}/{name}"

    def inst(self, name, scene, pos, ry=0, parent=".", **props):
        name = self.unique(parent, name)
        r = self.res("PackedScene", f"res://scenes/{scene}.tscn")
        paths = [k for k, v in props.items() if str(v).startswith("NodePath")]
        extra = f' node_paths=PackedStringArray({", ".join(chr(34) + p + chr(34) for p in paths)})' if paths else ""
        self.put(f'[node name="{name}" parent="{parent}"{extra} instance={r}]', {"transform": xf(pos, (0, ry, 0)), **props})
        return name if parent == "." else f"{parent}/{name}"

    def mesh(self, name, size, mat, pos, r=(0, 0, 0), kind="box", parent=".", **props):
        if kind == "box":
            m = self.subres("BoxMesh", f"size = Vector3({', '.join(f(v) for v in size)})")
        elif kind == "prism":
            m = self.subres("PrismMesh", f"size = Vector3({', '.join(f(v) for v in size)})")
        else:
            top, bottom, h, seg = size
            m = self.subres("CylinderMesh", f"top_radius = {f(top)}\nbottom_radius = {f(bottom)}\nheight = {f(h)}\nradial_segments = {seg}\nrings = 0")
        return self.node(name, "MeshInstance3D", parent, transform=xf(pos, r),
                         material_override=self.res("Material", f"res://art/materials/{mat}.tres"), mesh=m, **props)

    def model(self, name, piece, pos=(0, 0, 0), r=(0, 0, 0), scale=1, parent="."):
        """Peça modelada de art/props/ (art/characters/fonte/cenario.py). Várias peças: uma por lugar do mapa."""
        if not isinstance(piece, str):
            parent = self.node(name, "Node3D", parent, transform=xf(pos, r), script=self.res("Script", "res://scripts/variant.gd"))
            for p in piece:
                self.model(p.capitalize(), p, scale=scale, parent=parent)
            return
        m = self.res("PackedScene", f"res://art/props/{piece}.glb")
        self.put(f'[node name="{self.unique(parent, name)}" parent="{parent}" instance={m}]', {"transform": xf(pos, r, scale)})

    def solid(self, size, pos, r=(0, 0, 0), parent="."):
        s = self.subres("BoxShape3D", f"size = Vector3({', '.join(f(v) for v in size)})")
        self.node("Collision", "CollisionShape3D", parent, transform=xf(pos, r), shape=s)

    def light(self, name, pos, color, energy, reach, parent="."):
        self.node(name, "OmniLight3D", parent, transform=xf(pos), light_color=f"Color({color}, 1)",
                  light_energy=energy, omni_range=reach)

    def save(self, path):
        out = ["[gd_scene format=3]", ""]
        out += [f'[ext_resource type="{k}" path="{p}" id="{i}"]' for p, (k, i) in self.ext.items()] + [""]
        for (kind, body), i in self.sub.items():
            out += [f'[sub_resource type="{kind}" id="{i}"]\n{body}\n']
        (ROOT / "scenes" / f"{path}.tscn").write_text("\n".join(out) + "\n" + "\n\n".join(self.nodes) + "\n")


WARM = "1, 0.85, 0.55"

# Inimigos por letra, para os grupos.
FOES = {"g": "ghoul", "c": "ghoul_cacador", "v": "ghoul_gargula", "s": "ghoul_sombrio", "M": "ghoul_mega",
        "d": "ghoul_domestico", "m": "ghoul_mordomo", "k": "ghoul_cozinheiro", "a": "ghoul_criada", "b": "ghoul_besteiro",
        "lobisomem": "lobisomem", "linden": "linden", "vampiro": "vampiro"}


def group(s, name, wake, spots, feeding=True, foe="g", sight=True, **extra):
    """Grupo de inimigos. Cada lugar é (x, z, ângulo) ou (x, z, ângulo, letra de FOES); sem letra, vale `foe`."""
    found = lambda k: k if (ROOT / f"scenes/{FOES[k]}.tscn").exists() else "g"
    path = lambda k: s.res("PackedScene", f"res://scenes/{FOES[found(k)]}.tscn")
    if foe != "g":
        extra["creature"] = path(foe)
    g = s.node(name, "Node3D", "Encontros", script=s.res("Script", "res://scripts/encounter.gd"), wake_distance=wake,
               feeding=str(feeding).lower(), **({"needs_sight": "true"} if sight else {}), **extra)
    for x, z, a, *k in spots:
        other = {"metadata/creature": path(k[0])} if k and k[0] != foe else {}
        s.node("Ghoul", "Marker3D", g, transform=xf((x, 0, z), (0, a, 0)), **other)


def places(s, areas, names, zones=()):
    """Nó Areas: um filho por área livre. O mapa do jogo lê `rect` (X e Z) e `label`; Stage mostra o nome grande nas de `zone`."""
    s.node("Areas", "Node3D")
    for area, (x0, x1, z0, z1) in areas.items():
        s.node(area.capitalize(), "Node3D", "Areas", transform=xf(((x0 + x1) / 2, 0, (z0 + z1) / 2)),
               **{"metadata/rect": f"Rect2({f(x0)}, {f(z0)}, {f(x1 - x0)}, {f(z1 - z0)})",
                  "metadata/label": f'"{names.get(area, "")}"', "metadata/zone": str(area in zones).lower()})


# --- Peças ---

def lit_window(s, x, y, z, w=0.9, h=1.5, lit=False, side=0):
    """side 0: face +Z; 1: face +X; -1: face -X."""
    def at(dx, dy, dz, size, mat):
        if side == 0:
            s.mesh("Janela", size, mat, (x + dx, y + dy, z + dz))
        else:
            s.mesh("Janela", size, mat, (x + side * dz, y + dy, z + dx), (0, 90, 0))
    at(0, 0, 0, (w + .35, h + .35, .16), "moldura_predio")
    at(0, 0, .05, (w, h, .16), "janela_acesa_predio" if lit else "janela_predio")
    at(0, 0, .1, (.1, h, .16), "moldura_predio")


def prop_hospital():
    s = Scene("Hospital", "StaticBody3D", "building")
    W, D, H = 26, 9, 11
    s.mesh("Paredes", (W, H, D), "pedra_predio", (0, H / 2, -D / 2))
    s.mesh("Embasamento", (W + .3, 1, D + .3), "pedra_fuligem_predio", (0, .5, -D / 2))
    s.mesh("Cornija", (W + .6, .4, D + .6), "moldura_predio", (0, H, -D / 2))
    s.mesh("Faixa", (W + .2, .25, D + .2), "moldura_predio", (0, 5.4, -D / 2))
    s.mesh("Telhado", (D + .4, 4, W + .4), "ardosia_predio", (0, H + 2.2, -D / 2), (0, 90, 0), "prism")
    # Corpo central, com a entrada.
    s.mesh("Centro", (7, 13, 1.2), "pedra_predio", (0, 6.5, .5))
    s.mesh("Frontao", (7.6, 2.4, 1.4), "moldura_predio", (0, 14.2, .5), kind="prism")
    s.mesh("CruzV", (.35, 2.1, .2), "faixa_predio", (0, 11, 1.2))
    s.mesh("CruzH", (1.5, .35, .2), "faixa_predio", (0, 11.3, 1.2))
    s.mesh("Portal", (4, 4.6, .3), "moldura_predio", (0, 2.3, 1.15))
    s.mesh("Vao", (3, 4, .3), "cartola_predio", (0, 2, 1.25))
    for x in (-.76, .76):
        s.mesh("Porta", (1.42, 3.8, .3), "madeira_predio", (x, 1.9, 1.3))
        s.mesh("Ferragem", (1.42, .14, .34), "ferro_predio", (x, 1, 1.3))
        s.mesh("Ferragem", (1.42, .14, .34), "ferro_predio", (x, 2.9, 1.3))
    s.mesh("Degrau", (5.2, .18, 1), "pedra_escura_predio", (0, .09, 1.7))
    for side in (-1, 1):
        for i, x in enumerate((5.1, 7.7, 10.3)):
            for j, y in enumerate((3.2, 7.9)):
                lit_window(s, side * x, y, 0, 1.1, 2, lit=(i * 3 + j * 2 + (side > 0)) % 4 == 0)
    for x in (-2, 0, 2):
        lit_window(s, x, 7.6, 1.1, .9, 2, lit=x == 0)
    s.solid((W, H, D), (0, H / 2, -D / 2))
    s.solid((7, 11, 1.2), (0, 5.5, .6))
    s.save("props/hospital")


def prop_clock_tower():
    s = Scene("TorreRelogio", "StaticBody3D", "building")
    s.mesh("Torre", (8, 22, 8), "pedra_predio", (0, 11, -4))
    s.mesh("Embasamento", (8.4, 1.2, 8.4), "pedra_fuligem_predio", (0, .6, -4))
    for y in (8.6, 15.5, 22):
        s.mesh("Cornija", (8.6, .4, 8.6), "moldura_predio", (0, y, -4))
    s.mesh("Telhado", (0, 5.9, 9, 4), "ardosia_predio", (0, 26.6, -4), (0, 45, 0), "cyl")
    for y, r in ((6, 1.75), (2.75, 1.25)):
        s.mesh("Moldura", (r + .3, r + .3, .3, 16), "latao_predio", (0, y, .1), (90, 0, 0), "cyl")
        s.mesh("Mostrador", (r, r, .34, 16), "rio_predio", (0, y, .14), (90, 0, 0), "cyl")
        s.mesh("Centro", (r * .55, r * .55, .38, 12), "janela_acesa_predio", (0, y, .16), (90, 0, 0), "cyl")
    s.mesh("Ponteiro", (.14, 1.5, .1), "cartola_predio", (.3, 6.45, .42), (0, 0, -35))
    s.mesh("Ponteiro", (.14, 1, .1), "cartola_predio", (-.35, 5.9, .42), (0, 0, 75))
    for x in (-2.7, 2.7):
        s.mesh("Apostolo", (.5, 1.7, .5), "batina_predio", (x, 5.4, .3))
        s.mesh("Nicho", (1, .3, .8), "moldura_predio", (x, 4.4, .3))
    for x in (-2, 2):
        lit_window(s, x, 12.3, 0, .9, 2.4, lit=x > 0)
        lit_window(s, 4, 12.3, -4 + x, .9, 2.4, side=1)
    s.solid((8, 22, 8), (0, 11, -4))
    s.save("props/torre_relogio")


def prop_small():
    s = Scene("Barraca", "StaticBody3D")
    s.mesh("Balcao", (3, .95, 1.1), "madeira", (0, .475, 0))
    s.mesh("Tampo", (3.2, .1, 1.3), "couro", (0, 1, 0))
    for x in (-1.5, 1.5):
        s.mesh("Poste", (.12, 2.7, .12), "madeira", (x, 1.35, -.6))
        s.mesh("Poste", (.12, 2.2, .12), "madeira", (x, 1.1, .8))
    for i in range(6):
        s.mesh("Toldo", (.56, .08, 1.9), ("faixa", "moldura")[i % 2], (-1.4 + i * .56, 2.45, .1), (19, 0, 0))
    for x, m in ((-1, "reboco_ocre"), (-.3, "faixa"), (.6, "reboco_verde")):
        s.mesh("Cesto", (.28, .2, .25, 7), "couro", (x, 1.17, .1), kind="cyl")
        s.mesh("Fruta", (.1, .25, .12, 6), m, (x, 1.32, .1), kind="cyl")
    s.solid((3.1, 2, 1.3), (0, 1, 0))
    s.save("props/barraca")

    s = Scene("Barris", "StaticBody3D")
    for x, z in ((-.45, 0), (.5, .15), (.05, -.75)):
        s.mesh("Barril", (.34, .34, 1, 9), "madeira", (x, .5, z), kind="cyl")
        for y in (.25, .75):
            s.mesh("Aro", (.37, .37, .08, 9), "ferro", (x, y, z), kind="cyl")
    s.solid((1.7, 1.4, 1.5), (0, .7, -.25))
    s.save("props/barris")

    s = Scene("Tabuas", "StaticBody3D", "planks")
    s.node("Tabuas", "Node3D")
    for i, (y, a) in enumerate(((.5, 3), (1.05, -5), (1.65, 4), (2.25, -3))):
        s.mesh("Tabua", (4.3, .36, .12), ("madeira", "reboco_ocre", "couro")[i % 3], (0, y, .08 * (i % 2)), (0, 0, a), parent="Tabuas")
    for x in (-1.5, 1.4):
        s.mesh("Escora", (.22, 2.7, .16), "madeira", (x, 1.35, -.15), parent="Tabuas")
    s.mesh("Cruzada", (.3, 4.2, .1), "couro", (0, 1.4, .2), (0, 0, 62), parent="Tabuas")
    s.solid((4.3, 3, .5), (0, 1.5, 0))
    s.save("props/tabuas")

    # A grade (props/grade) foi ajustada à mão e não sai daqui.
    for name, kind in (("lapide", 0), ("lapide_cruz", 1), ("lapide_torta", 2)):
        s = Scene("Lapide", "StaticBody3D")
        s.mesh("Base", (1, .2, .5), "pedra_escura", (0, .1, 0))
        if kind == 1:
            s.mesh("Cruz", (.2, 1.5, .18), "pedra", (0, .9, 0))
            s.mesh("Bracos", (.85, .2, .18), "pedra", (0, 1.2, 0))
        else:
            tilt = (0, 0, 0) if kind == 0 else (-9, 0, 8)
            s.mesh("Pedra", (.8, 1, .2), "pedra", (0, .65, 0), tilt)
            s.mesh("Topo", (.4, .4, .2, 10), "pedra", (-.13 if kind else 0, 1.14, -.07 if kind else 0), (90 + tilt[0], 0, tilt[2]), "cyl")
        s.mesh("Terra", (.95, .14, 1.8), "couro", (0, .05, 1.1))
        s.solid((1, 1.4, .5), (0, .7, 0))
        s.save(f"props/{name}")

    s = Scene("Arvore", "StaticBody3D")
    s.mesh("Tronco", (.16, .32, 3, 6), "couro", (0, 1.5, 0), (4, 0, 3), "cyl")
    for y, ry, rz, l in ((2.3, 0, 52, 1.9), (2.7, 130, 44, 2.1), (2.9, 240, 35, 1.9), (2.0, 300, 60, 1.3)):
        a, b = math.radians(rz), math.radians(ry)
        d = (-math.sin(a) * math.cos(b), math.cos(a), math.sin(a) * math.sin(b))
        s.mesh("Galho", (.03, .11, l, 5), "couro", tuple(v * l / 2 + o for v, o in zip(d, (0, y, 0))), (0, ry, rz), "cyl")
        tip = tuple(v * l * .7 + o for v, o in zip(d, (0, y, 0)))
        s.mesh("Ramo", (.02, .06, .9, 4), "couro", (tip[0], tip[1] + .4, tip[2]), (20, ry, rz - 55), "cyl")
    s.solid((.6, 3, .6), (0, 1.5, 0))
    s.save("props/arvore")

    s = Scene("Poco", "StaticBody3D")
    s.mesh("Anel", (.95, 1.05, .9, 10), "pedra", (0, .45, 0), kind="cyl")
    s.mesh("Agua", (.72, .72, .06, 10), "cartola", (0, .9, 0), kind="cyl")
    for x in (-.95, .95):
        s.mesh("Poste", (.14, 2.3, .14), "madeira", (x, 1.15, 0))
    s.mesh("Eixo", (2, .14, .14), "madeira", (0, 1.9, 0))
    s.mesh("Cobertura", (1.7, .8, 2.3), "telha_escura", (0, 2.65, 0), (0, 90, 0), "prism")
    s.solid((1.9, 1.6, 1.9), (0, .8, 0))
    s.save("props/poco")

    s = Scene("Muro", "StaticBody3D")
    s.mesh("Parede", (4, 1.9, .5), "pedra_escura", (0, .95, 0))
    s.mesh("Topo", (4, .2, .75), "pedra", (0, 2, 0))
    s.solid((4, 2.4, .5), (0, 1.2, 0))
    s.save("props/muro")


def prop_items():
    s = Scene("MachadoNoCepo", "Node3D", "pickup", label='"Pegar machado"', radius=2.6)
    s.node("Cepo", "StaticBody3D")
    s.mesh("Tronco", (.5, .55, .7, 9), "couro", (0, .35, 0), kind="cyl", parent="Cepo")
    s.mesh("Corte", (.44, .44, .04, 9), "moldura", (0, .71, 0), kind="cyl", parent="Cepo")
    s.solid((.9, .7, .9), (0, .35, 0), parent="Cepo")
    for p, a in (((.95, .12, .3), 20), ((-.8, .12, .6), 75), ((.7, .12, -.7), 130)):
        s.mesh("Lenha", (.12, .12, .8, 6), "madeira", p, (90, a, 0), "cyl")
    s.node("Item", "Node3D")
    s.inst("Machado", "weapons/machado", (0, 0, 0), parent="Item")
    s.nodes[-1] = s.nodes[-1].split("\ntransform")[0] + "\ntransform = " + xf((.5, 1.5, 0), (0, 90, 155), 1.5)
    s.light("Brilho", (.5, 1.7, .4), WARM, 1.8, 2.6, "Item")
    s.save("props/machado_no_cepo")

    s = Scene("BacamarteNaBarraca", "Node3D", "pickup", label='"Pegar bacamarte"', radius=2.4)
    s.inst("Barraca", "props/barraca", (0, 0, 0))
    s.node("Item", "Node3D")
    s.inst("Bacamarte", "weapons/bacamarte", (0, 0, 0), parent="Item")
    s.nodes[-1] = s.nodes[-1].split("\ntransform")[0] + "\ntransform = " + xf((-.2, 1.2, .4), (0, 20, 90), 1.5)
    s.light("Brilho", (0, 1.8, .9), WARM, 1.8, 2.6, "Item")
    s.save("props/bacamarte_na_barraca")

    s = Scene("CorpoChave", "Node3D", "pickup", label='"Pegar a chave"', radius=2.4)
    s.inst("Corpo", "props/corpos/velho", (0, 0, 0))
    s.node("Item", "Node3D", transform=xf((.8, .08, .1)))
    s.mesh("Argola", (.16, .16, .06, 8), "lampiao_luz", (0, 0, -.25), kind="cyl", parent="Item")
    s.mesh("Haste", (.07, .06, .5), "lampiao_luz", (0, 0, .1), parent="Item")
    s.mesh("Dente", (.16, .06, .07), "lampiao_luz", (.1, 0, .3), parent="Item")
    s.light("Brilho", (0, .7, 0), WARM, 1.8, 2.4, "Item")
    s.save("props/corpo_chave")

    s = Scene("FrascoExtra", "Node3D", "pickup", label='"Pegar o frasco"', radius=2.4)
    s.inst("Corpo", "props/corpos/cavalheiro", (0, 0, 0))
    s.node("Item", "Node3D", transform=xf((.85, 0, .2)))
    s.mesh("Vidro", (.06, .16, .3, 7), "frasco_cura", (0, .17, 0), kind="cyl", parent="Item")
    s.mesh("Rolha", (.05, .05, .1, 6), "moldura", (0, .36, 0), kind="cyl", parent="Item")
    s.light("Brilho", (0, .7, 0), "1, 0.55, 0.45", 1.8, 2.4, "Item")
    s.save("props/frasco_extra")


# --- Mapa: áreas livres (x0, x1, z0, z1). Norte é -Z. ---
OPEN = {
    "largo": (-9, 9, -8, 5),
    "karlova": (-3, 3, -30, -8),
    "karlova_leste": (-3, 15, -36, -30),
    "karlova_norte": (9, 15, -52, -36),
    "livreiros_entrada": (-18, -3, -24, -20),
    "livreiros": (-36, -18, -34, -12),
    "livreiros_beco": (-30, -26, -62, -34),
    "praca": (-16, 24, -82, -52),
    "beco": (-34, -16, -66, -62),
    "beco_norte": (-38, -34, -76, -62),
    "curtumes_entrada": (-46, -38, -74, -70),
    "curtumes": (-66, -46, -80, -62),
    "curtumes_rua": (-64, -59, -88, -80),
    "secadouro": (-66, -46, -106, -88),
    "curtumes_volta": (-46, -38, -94, -90),
    "beco_alto": (-38, -34, -98, -80),
    "beco_fim": (-34, -25, -84, -80),
    "cemiterio": (-42, -10, -124, -98),
    "atalho_cemiterio": (-15, -11, -98, -82),
    "viela": (24, 36, -78, -74),
    "mercado": (36, 58, -86, -58),
    "atalho_mercado": (24, 36, -64, -60),
    "alfandega_rua": (58, 70, -74, -70),
    "alfandega": (70, 96, -88, -60),
    "fardos_beco": (82, 86, -60, -54),
    "fardos": (76, 94, -54, -42),
    "armazem_porta": (80, 85, -92, -88),
    "armazem": (74, 94, -110, -92),
    "armazem_volta": (48, 74, -102, -98),
    "armazem_beco": (48, 53, -98, -86),
    "rua_portao": (15, 19, -86, -82),
    "rua_hospital": (14, 20, -112, -86),
    "capela_entrada": (10, 14, -108, -104),
    "capela": (-8, 10, -110, -101),
    "patio": (2, 32, -134, -112),
}
NAMES = {"largo": "Largo da Ponte", "livreiros": "Pátio dos Livreiros", "praca": "Praça da Cidade Velha", "curtumes": "Curtumes",
         "secadouro": "Secadouro", "cemiterio": "Cemitério", "mercado": "Mercado", "alfandega": "Alfândega", "fardos": "Beco dos Fardos",
         "armazem": "Armazém", "capela": "Capela", "patio": "Pátio do Hospital"}
ZONES = ("curtumes", "cemiterio", "alfandega")


def cells(x0, x1, z0, z1):
    return {(x, z) for x in range(math.floor(x0), math.ceil(x1)) for z in range(math.floor(z0), math.ceil(z1))}


def city():
    s = Scene("Cidade", "Node3D", "city", foe_strength=1.1, stage_name='"Cidade Velha"', stage_subtitle='"Praga, século XIX"', ambience='"cidade_noite"')
    s.inst("Clima", "clima", (0, 0, 0))
    s.nodes[-1] = s.nodes[-1].split("\ntransform")[0]

    s.node("Chao", "StaticBody3D")
    s.mesh("Calcamento", (200, 1, 190), "calcamento", (15, -.5, -62), parent="Chao")
    s.solid((200, 1, 190), (15, -.5, -62), parent="Chao")
    s.mesh("Terra", (32, .06, 26), "terra", (-26, .03, -111), parent="Chao")
    s.mesh("Trilha", (3, .1, 24), "calcamento", (-13, .03, -110), parent="Chao")
    s.mesh("Trilha", (24, .1, 3), "calcamento", (-25, .03, -101), parent="Chao")

    s.node("Edificios", "Node3D")
    free = set().union(*(cells(*r) for r in OPEN.values()))
    used = set()

    def block(x0, x1, z0, z1):
        used.update(cells(x0, x1, z0, z1))

    s.inst("TorrePonte", "props/torre_ponte", (0, 0, 8), parent="Edificios")
    s.inst("PortaFechada", "props/portao", (0, 0, 6), parent="Edificios")
    block(-5, 5, 5, 11)
    s.inst("TorreRelogio", "props/torre_relogio", (-16, 0, -74), 90, "Edificios")
    block(-24, -16, -78, -70)
    s.inst("Igreja", "props/igreja", (-2, 0, -82), parent="Edificios")
    block(-10, 6, -100, -82)
    s.inst("Hospital", "props/hospital", (17, 0, -134), parent="Edificios")
    block(4, 30, -143, -134)

    HOUSES = {7: "casa_ocre", 6: "casa_rosa", 8: "casa_verde"}
    last = [None]

    def house(x0, x1, z0, z1, w, ry, front):
        body = cells(x0, x1, z0, z1)
        if body & (free | used):
            return False
        used.update(body)
        s.inst("Casa" + HOUSES[w][5:].capitalize(), f"props/{HOUSES[w]}", front, ry, "Edificios")
        last[0] = w
        return True

    def widths():
        order = [6, 7, 8]
        rnd.shuffle(order)
        return sorted(order, key=lambda w: w == last[0])

    def row(area, side):
        x0, x1, z0, z1 = OPEN[area]
        at, end = (x0 - 7, x1 + 7) if side in "NS" else (z0 - 7, z1 + 7)
        lo, hi = (x0, x1) if side in "NS" else (z0, z1)
        while at < end:
            for w in widths():
                # A frente precisa tocar a rua.
                if at + w <= lo or at >= hi or at + w > end:
                    continue
                c = at + w / 2
                ok = {"N": lambda: house(at, at + w, z0 - 7, z0, w, 0, (c, 0, z0)),
                      "S": lambda: house(at, at + w, z1, z1 + 7, w, 180, (c, 0, z1)),
                      "W": lambda: house(x0 - 7, x0, at, at + w, w, 90, (x0, 0, c)),
                      "E": lambda: house(x1, x1 + 7, at, at + w, w, -90, (x1, 0, c))}[side]()
                if ok:
                    at += w
                    break
            else:
                at += 1

    # O cemitério tem muro baixo em vez de casas ao norte e a oeste.
    for side in "NWES":
        for area in OPEN:
            if area != "cemiterio":
                row(area, side)
    row("cemiterio", "S")

    x0, x1, z0, z1 = OPEN["cemiterio"]
    s.node("Objetos", "Node3D")
    for i in range(8):
        s.inst("Muro", "props/muro", (x0 + 2 + i * 4, 0, z0 - .25), parent="Objetos")
    for i in range(7):
        s.inst("Muro", "props/muro", (x0 - .25, 0, min(z0 + 2 + i * 4, z1 - 1.5)), 90, "Objetos")
    block(x0 - 1, x1, z0 - 1, z0)
    block(x0 - 1, x0, z0, z1)

    # Vãos que sobraram entre as casas: paredes cegas.
    gaps = {(x + dx, z + dz) for x, z in free for dx in (-1, 0, 1) for dz in (-1, 0, 1)} - free - used
    count = 0
    while gaps:
        x, z = min(gaps, key=lambda c: (c[1], c[0]))
        # Alarga para dentro do quarteirão até 6 m, sem tocar rua nem casa.
        x1 = x + 1
        while (x1, z) in gaps and x1 - x < 8:
            x1 += 1
        zz = z + 1
        while all((c, zz) in gaps for c in range(x, x1)) and zz - z < 8:
            zz += 1
        rect = [x, x1, z, zz]
        for k, step in ((0, -1), (1, 1), (2, -1), (3, 1)):
            for _ in range(6):
                if (rect[1] - rect[0] if k < 2 else rect[3] - rect[2]) >= 6:
                    break
                grown = rect[:]
                grown[k] += step
                if cells(*grown) & (free | used):
                    break
                rect = grown
        block(*rect)
        gaps -= cells(*rect)
        filler(s, rect, count)
        count += 1

    furnish(s)
    return s, free, used


def filler(s, r, i):
    w, d = r[1] - r[0], r[3] - r[2]
    h = rnd.choice((5, 6, 6.5))
    mat = ("reboco_rosa", "pedra_escura", "reboco_ocre")[i % 3]
    name = s.node("Anexo", "StaticBody3D", "Edificios", transform=xf(((r[0] + r[1]) / 2, 0, (r[2] + r[3]) / 2)),
                  script=s.res("Script", "res://scripts/building.gd"))
    s.mesh("Paredes", (w, h, d), mat + "_predio", (0, h / 2, 0), parent=name)
    s.mesh("Embasamento", (w + .12, .7, d + .12), "pedra_fuligem_predio", (0, .35, 0), parent=name)
    s.mesh("Cornija", (w + .3, .3, d + .3), "moldura_predio", (0, h, 0), parent=name)
    s.mesh("Cobertura", (w + .1, .5, d + .1), "telha_escura_predio", (0, h + .35, 0), parent=name)
    s.solid((w, h, d), (0, h / 2, 0), parent=name)


def furnish(s):
    def put(name, prop, *spots):
        for x, z, *r in spots:
            s.inst(name, f"props/{prop}", (x, 0, z), r[0] if r else 0, "Objetos")

    put("Lampiao", "lampiao", (-7.8, -6.8), (5.5, -2.5), (-6.5, 3.8), (-2.3, -20), (13.8, -31), (9.8, -45), (-14.8, -53.2), (22.6, -66), (7, -80.8),
        (-10, -71), (-24, -62.6), (-37.4, -83), (-11.6, -99.5), (-32.5, -122.5), (-26, -103.5), (28.5, -77.6), (37, -79.5), (56.8, -68), (45, -72.5),
        (14.6, -98), (3.5, -113.5), (10.5, -131.5), (23.5, -131.5), (23, -81), (-1, -63.8), (7, -70.2))
    put("LampiaoApagado", "lampiao_apagado", (7.8, 3.5), (2.3, -12.5), (-2.3, -35), (14.2, -50), (22.6, -53.5), (-14.5, -68.5),
        (-34.6, -95), (-15, -121), (30, -63.4), (56.5, -84.5), (19.4, -106), (30.5, -113.5))
    put("Coluna", "coluna", (3, -67))
    put("Carruagem", "carruagem", (1.4, -25, 15), (16, -60.5, 65), (28.5, -116, -30))
    put("Barricada", "barricada", (5.2, -35, 8), (-7, -57, 75), (10.5, -121, -10), (23.5, -121.5, 12), (17.5, -100, 5))
    put("Caixotes", "caixotes", (-8, 3.6), (-1.9, -9.4, 90), (13.6, -38.5, 90), (-26.5, -65.2), (-37.3, -72, 90), (55.8, -72, 80), (38, -59.2), (30.5, -113.6))
    put("Barris", "barris", (7.6, -6.6), (1.8, -17), (23, -79.2, 90), (-36.9, -96.5), (-30, -62.9, 180), (47, -84.8), (57, -65, -90), (18.9, -88.5), (3.5, -131.8))
    put("Barraca", "barraca", (10.5, -75.5, -15), (-8.5, -79.5, 10), (42, -66, 0), (48.5, -66, 0), (42, -78.5, 180), (55, -78, -90))
    put("Poco", "poco", (44.5, -72.3, 90))
    put("Arvore", "arvore", (-39.5, -119.5), (-18.5, -121, 80), (-38.5, -101.5, 200), (-24.5, -112, 130), (18, -54.5, 40))
    # Pátio dos livreiros.
    put("Barraca", "barraca", (-31, -31, 0), (-23, -31, 0), (-34, -20, 90))
    put("Estante", "estante", (-27, -33.4), (-20.2, -33.4), (-35.4, -26, 90))
    put("MesaLeitura", "mesa_leitura", (-29, -19, 20))
    put("Caixotes", "caixotes", (-20, -14, 15), (-34, -13.4))
    put("Poco", "poco", (-24, -24))
    put("Lampiao", "lampiao", (-18.8, -19), (-35.2, -33), (-26.6, -44), (-29.4, -56))
    put("LampiaoApagado", "lampiao_apagado", (-35, -12.8), (-10, -23.4))
    # Curtumes e secadouro.
    put("Tina", "tina_curtume", (-61, -66), (-57, -67.5), (-62, -76.5))
    put("Tina", "tina_cal", (-53, -65), (-58, -76), (-50, -77.5))
    put("Varal", "varal_couros", (-62, -71, 90), (-51, -68.6, 12), (-61, -93, 0), (-55, -93, 0), (-61, -97.5, 0), (-55, -97.5, 0), (-50, -102, 90), (-60, -102.5, 8))
    put("Lampiao", "lampiao", (-46.8, -75.4), (-65.2, -63), (-63.3, -84), (-65, -100), (-47, -95.5), (-54, -105))
    put("LampiaoApagado", "lampiao_apagado", (-46.4, -62.45), (-65, -79), (-65, -89), (-42, -90.6))
    put("Barris", "barris", (-47.4, -79), (-65, -105, 90), (-43.8, -73.3))
    put("Carruagem", "carruagem", (-50, -90.5, 80))
    # Alfândega, armazém e beco dos fardos.
    put("Guindaste", "guindaste", (88, -66, 200), (77, -101, 20))
    put("Fardos", "fardos", (73, -85, 90), (80, -79, 15), (93, -72, 80), (78, -44.5), (88, -50, 30), (92, -44, 90), (90, -95), (92, -104, 90), (76, -108, 10))
    put("Caixotes", "caixotes", (85, -86, 10), (94, -82, 90), (72, -72 + 10, 0), (82, -108.4), (62, -101.3), (86, -70, 40), (82, -46, 60))
    put("Barris", "barris", (94.4, -62), (74, -77, 40), (92.6, -99, -90), (52, -96, -90), (77.4, -52.5))
    put("Carruagem", "carruagem", (79, -68.5, 60))
    put("Lampiao", "lampiao", (64, -70.6), (71, -69), (95, -87), (82, -74), (83.5, -60.8), (77, -47), (93, -53), (79, -92.8), (93.2, -109.2), (58, -98.6), (48.6, -101.4), (84, -101))
    put("LampiaoApagado", "lampiao_apagado", (95, -61), (71, -87), (75, -93), (69, -101.4), (93, -43))
    # Capela da rua do hospital.
    put("Cruzeiro", "cruzeiro", (-3, -106.5, 20))
    put("Banco", "banco_igreja", (2, -104, 180), (2, -107.5, 180), (6, -104, 180))
    put("Lapide", "lapide_cruz", (-6.8, -102.4, 20))
    put("Lapide", "lapide", (-6.6, -109, 90))
    put("Lampiao", "lampiao", (9.3, -109.2), (-7.2, -105))
    graves = []
    for i, z in enumerate((-119.5, -114.5, -109.5, -105.5)):
        for j in range(6):
            x = -37 + j * 4 + (i % 2) * 1.2
            if (i, j) in ((0, 0), (1, 3), (2, 3), (1, 2), (3, 2)) or rnd.random() < .12:
                continue
            graves.append((x + rnd.uniform(-.3, .3), z + rnd.uniform(-.2, .2), rnd.uniform(-7, 7), rnd.choice(("lapide", "lapide", "lapide_cruz", "lapide_torta"))))
    for x, z, a, kind in graves:
        put("Lapide", kind, (x, z, a))
    for kind, x, z, a in (("operario", -5, -3, 30), ("dama", .2, -29.3, 100), ("cavalheiro", 12.5, -41.5, 200), ("dama", 1, -59.5, 60),
                          ("criada", -9.5, -74.5, 150), ("operario", -29, -64.8, 95), ("velho", -29, -104, 10), ("dama", 46, -62.5, 80),
                          ("criada", 51.5, -81, 210), ("cavalheiro", 16.3, -96, 40), ("operario", 25.5, -125, 300),
                          ("velho", -32, -24, 30), ("cavalheiro", -21, -20.5, 110), ("operario", -56, -72, 20), ("criada", -63.5, -80.9, 80),
                          ("operario", -49, -98.5, 200), ("guarda", 82, -65, 90), ("operario", 89, -77, 240), ("operario", 86, -98, 20),
                          ("cavalheiro", 90, -47.5, 60), ("dama", 4.5, -109, 100),
                          ("guarda", 21.5, -81.9, 180), ("guarda", 8.5, -133.9, 180), ("guarda", -37.9, -90, -90)):
        s.inst("Corpo", f"props/corpos/{kind}", (x, 0, z), a, "Objetos")

    s.node("Neblina", "Node3D")
    mist = s.subres("ShaderMaterial", f'render_priority = 1\nshader = {s.res("Shader", "res://shaders/mist.gdshader")}\nshader_parameter/amount = 0.3\nshader_parameter/strength = 0.3')
    dense = s.subres("ShaderMaterial", f'render_priority = 1\nshader = {s.res("Shader", "res://shaders/mist.gdshader")}\nshader_parameter/amount = 0.42\nshader_parameter/strength = 0.25')
    for name, mat, size, pos in (("Ruas", mist, (180, 160), (15, .35, -68)), ("Cemiterio", dense, (32, 26), (-26, .6, -111))):
        m = s.subres("PlaneMesh", f"size = Vector2({size[0]}, {size[1]})")
        s.node(name, "MeshInstance3D", "Neblina", transform=xf(pos), material_override=mat, cast_shadow=0, mesh=m)

    # Portões e tábuas são filhos diretos da fase: ficam fora do mapa de caminhos.
    s.node("Passagens", "Node3D")

    def passage(name, prop, pos, ry, label, **extra):
        """O lado de abrir é o +Z local da passagem."""
        gate = s.inst("Fecho" + name, f"props/{prop}", pos, ry)
        n = s.unique("Passagens", name)
        s.put(f'[node name="{n}" type="Node3D" parent="Passagens" node_paths=PackedStringArray("blocker")]',
              {"transform": xf(pos, (0, ry, 0)), "script": s.res("Script", "res://scripts/barrier.gd"),
               "blocker": f'NodePath("../../{gate}")', "label": f'"{label}"', "radius": 2.8, **extra})
    passage("Tabuas", "tabuas", (24.6, 0, -76), -90, "Examinar as tábuas")
    passage("PortaoHospital", "grade", (17, 0, -83), 0, "Examinar o portão")
    passage("AtalhoCemiterio", "grade", (-13, 0, -84), 180, "Abrir o portão", one_way="true")
    passage("AtalhoMercado", "grade", (26, 0, -62), 90, "Abrir o portão", one_way="true")
    passage("AtalhoLivreiros", "grade", (-28, 0, -59), 0, "Abrir o portão", one_way="true")
    passage("AtalhoArmazem", "grade", (50.5, 0, -89), 180, "Abrir o portão", one_way="true")

    s.inst("Fogueira", "props/fogueira", (12, 0, -57))
    s.inst("Machado", "props/machado_no_cepo", (-36.3, 0, -118.5), 20)
    s.inst("Bacamarte", "props/bacamarte_na_barraca", (48.5, 0, -78.5), 0)
    s.inst("FogueiraAlfandega", "props/fogueira", (75, 0, -62.5))
    s.inst("Chave", "props/corpo_chave", (87, 0, -106), -50)
    for x, z, a in ((-33, -15.5, 30), (-63.4, -103.5, 60), (89, -45, 200), (-6, -104, 40)):
        s.inst("Maleta", "props/maleta", (x, 0, z), a)
    s.inst("Frasco", "props/frasco_extra", (-26.5, 0, -82), 70)
    s.put('[node name="EntradaHospital" type="Node3D" parent="."]',
          {"transform": xf((17, 0, -131.6)), "script": s.res("Script", "res://scripts/interactable.gd"),
           "label": '"Entrar no hospital"', "radius": 2.2})

    s.inst("AguaBenta", "props/agua_benta", (-0.8, 0, -108.5))
    s.inst("FogoGrego", "props/fogo_grego", (-44.5, 0, -71))
    s.inst("FogoGregoFardos", "props/fogo_grego", (84, 0, -43.2), 180)

    s.inst("FogueiraHospital", "props/fogueira", (15.6, 0, -110))
    s.inst("Nevoa", "props/nevoa", (15.5, 0, -112))
    s.inst("Nevoa2", "props/nevoa", (18.5, 0, -112))

    s.node("Encontros", "Node3D")

    group(s, "Karlova", 7.5, ((-.6, -27.8, 0), (-1.8, -32.5, -120)))
    group(s, "Esquina", 7.5, ((12.8, -43.5, 30), (10.6, -47, 180)))
    group(s, "Praca", 9, ((1.5, -61, 200), (-3, -62.5, 90), (-7.5, -66, 180)))
    group(s, "Beco", 7, ((-28, -63.6, -90),))
    group(s, "BecoNorte", 7.5, ((-35.2, -73, 180), (-36.5, -74, 180, "c")), feeding=False)
    group(s, "Frasco", 6, ((-29.5, -81.6, -90),))
    group(s, "Cemiterio", 8.5, ((-28, -106.5, 0), (-24, -109.5, 90, "s"), (-31.5, -112, -90, "c")))
    group(s, "Viela", 7, ((32, -76, 90),))
    group(s, "Mercado", 9, ((45.5, -69, 90), (50, -71.5, 0), (43, -74.8, 120, "v")))
    group(s, "Emboscada", 8, ((39, -84.5, 200), (56, -84, 180), (38, -71, -90, "c")), ambush="true")
    group(s, "RuaHospital", 8, ((16, -94.5, 0), (18, -97.5, 180)))
    group(s, "Linden", 0, ((17, -123.5, 180),), feeding=False, foe="linden", sight=False, boss="true", ambush="true")

    # Pátio dos livreiros.
    group(s, "Livreiros", 8, ((-25, -18, 200), (-22, -27.5, 60, "c")))
    group(s, "LivreirosFundo", 8, ((-32, -28, 30), (-30.5, -23.5, 90, "v")))
    group(s, "LivreirosBeco", 7, ((-28, -47, 180, "c"), (-27.4, -51, 180, "s")))
    # Curtumes.
    group(s, "Curtumes", 8.5, ((-54, -70.5, -90), (-55.5, -74.5, -60), (-59.5, -69, -90, "v")))
    group(s, "CurtumesTinas", 7, ((-49.5, -65, 180, "c"), (-55, -64, 120, "c")))
    group(s, "CurtumesRua", 7.5, ((-61.5, -85.5, 180),), feeding=False)
    group(s, "Secadouro", 7.5, ((-58, -95.2, 40), (-63, -95, 0, "c"), (-52.5, -95.3, 90, "c")))
    group(s, "SecadouroFundo", 8, ((-54, -101.5, -120, "M"), (-58, -104, 200)), feeding=False)
    # Alfândega.
    group(s, "AlfandegaRua", 7.5, ((66, -72.5, 90), (68.5, -71.2, 120)))
    group(s, "Alfandega", 9, ((79, -75, 90, "M"), (84.5, -76.5, 30), (77, -81.5, 120)))
    group(s, "AlfandegaFundo", 8.5, ((91, -78, 90, "v"), (89, -82.5, 120, "c"), (91.5, -67, 60)))
    group(s, "Fardos", 7.5, ((85, -47.5, 180), (81, -49.5, 200, "s"), (80, -45, 200, "c")))
    group(s, "ArmazemPorta", 7, ((82.5, -96, 180), (87, -99, 120)))
    group(s, "Armazem", 8, ((78, -105.5, -90, "M"), (91.5, -108, 90), (89, -101.5, 180, "c")), feeding=False, ambush="true")
    group(s, "ArmazemVolta", 7.5, ((60, -100, -90, "c"), (57.5, -99.5, -90, "c"), (54, -101, -90, "v")))
    # Capela.
    group(s, "Capela", 7.5, ((4, -106, -90), (-1, -103, 60), (-4.5, -109, 30, "c")))

    places(s, OPEN, NAMES, ZONES)

    s.inst("Player", "player", (0, .1, 2.5), camera_rig='NodePath("../CameraRig")',
           melee_found='Array[String](["sabre"])', guns_found='Array[String](["flintlock"])')
    s.inst("CameraRig", "camera_rig", (0, 0, 0), target='NodePath("../Player")')
    s.nodes[-1] = "\n".join(l for l in s.nodes[-1].split("\n") if not l.startswith("transform"))


if __name__ == "__main__":
    prop_hospital()
    prop_clock_tower()
    prop_small()
    prop_items()
    s, free, used = city()
    s.save("cidade_world")
    (ROOT / "scenes/cidade.tscn").write_text((ROOT / "scenes/ponte.tscn").read_text().replace("ponte_world", "cidade_world").replace('"Ponte"', '"Cidade"'))
    for z in range(-144, 13, 2):
        print(f"{z:5}", "".join("." if (x, z) in free else "#" if (x, z) in used else " " for x in range(-68, 98)))
