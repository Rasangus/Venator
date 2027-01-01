"""Peças básicas para montar personagens lowpoly com esqueleto no Blender.

Eixos do Blender: X+ é a esquerda do personagem, Y- é a frente, Z+ é para cima.
Cada peça é fechada e já nasce com a cor e os pesos dos ossos.
"""
import math
import os

import bpy
from mathutils import Euler, Matrix, Vector

ATLAS = 16  # cores.png tem 16x16 amostras, uma cor por pixel
_swatches: dict[str, int] = {}


def swatch_uv(color: str) -> tuple[float, float]:
    i = _swatches.setdefault(color, len(_swatches))
    assert i < ATLAS * ATLAS
    return ((i % ATLAS + 0.5) / ATLAS, 1 - (i // ATLAS + 0.5) / ATLAS)


def save_atlas(path: str) -> None:
    img = _atlas_image()
    px = [0.0] * (ATLAS * ATLAS * 4)
    for color, i in _swatches.items():
        rgb = [int(color[k:k + 2], 16) / 255 for k in (0, 2, 4)]
        row = ATLAS - 1 - i // ATLAS
        o = (row * ATLAS + i % ATLAS) * 4
        px[o:o + 4] = [*rgb, 1.0]
    img.pixels = px
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()


def _atlas_image():
    img = bpy.data.images.get("cores")
    return img or bpy.data.images.new("cores", ATLAS, ATLAS)


def _material():
    mat = bpy.data.materials.get("personagens")
    if mat:
        return mat
    mat = bpy.data.materials.new("personagens")
    mat.use_nodes = True
    tree = mat.node_tree
    bsdf = next(n for n in tree.nodes if n.type == "BSDF_PRINCIPLED")
    tex = tree.nodes.new("ShaderNodeTexImage")
    tex.image = _atlas_image()
    tex.interpolation = "Closest"
    tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 1.0
    return mat


def mix(a: str, b: str, t: float) -> dict[str, float]:
    return {a: 1 - t, b: t}


def _weights(w):
    return {w: 1.0} if isinstance(w, str) else w


class Mesh:
    def __init__(self):
        self.verts, self.weights, self.faces, self.colors = [], [], [], []

    def vert(self, p, w) -> int:
        self.verts.append(Vector(p))
        self.weights.append(_weights(w))
        return len(self.verts) - 1

    def face(self, idx, color) -> None:
        self.faces.append(tuple(idx))
        self.colors.append(color)

    def tube(self, rings, axis="z", n=6, square=1.0, turn=0.5) -> None:
        """Liga anéis (centro, raio_a, raio_b, pesos, cor). A cor vale do anel até o próximo
        e pode ser uma função do ângulo em graus (z: 0 = frente, 90 = esquerda)."""
        u, v = {"z": ((1, 0, 0), (0, -1, 0)), "x": ((0, -1, 0), (0, 0, 1)),
                "y": ((1, 0, 0), (0, 0, 1))}[axis]
        u, v = Vector(u), Vector(v)
        loops = []
        for c, a, b, w, _ in rings:
            loop = []
            for k in range(n):
                t = math.tau * (k + turn) / n
                s, co = math.sin(t), math.cos(t)
                s = math.copysign(abs(s) ** square, s)
                co = math.copysign(abs(co) ** square, co)
                loop.append(self.vert(Vector(c) + u * a * s + v * b * co, w))
            loops.append(loop)
        for i in range(len(rings) - 1):
            col = rings[i][4]
            for k in range(n):
                j = (k + 1) % n
                angle = 360 * ((k + 0.5 + turn) / n % 1)
                self.face((loops[i][k], loops[i][j], loops[i + 1][j], loops[i + 1][k]),
                          col(angle) if callable(col) else col)
        for loop, ring in ((loops[0], rings[0]), (loops[-1], rings[-1])):
            col = ring[4]
            self.face(loop, col(180) if callable(col) else col)

    def sheet(self, grid, outer, inner, thickness=0.02, center=None) -> None:
        """Pano com espessura. grid[linha][coluna] = (ponto, pesos); outer(l, c) dá a cor."""
        rows, cols = len(grid), len(grid[0])
        out = [[self.vert(*g) for g in row] for row in grid]
        inn = []
        for row in grid:
            line = []
            for p, w in row:
                p = Vector(p)
                axis = Vector((0, 0, p.z)) if center is None else Vector((center[0], center[1], p.z))
                line.append(self.vert(p + (axis - p).normalized() * thickness, w))
            inn.append(line)
        color = outer if callable(outer) else (lambda r, c: outer)
        for r in range(rows - 1):
            for c in range(cols - 1):
                q = ((r, c), (r, c + 1), (r + 1, c + 1), (r + 1, c))
                self.face([out[a][b] for a, b in q], color(r, c))
                self.face([inn[a][b] for a, b in reversed(q)], inner)
        edge = ([(0, c) for c in range(cols)] + [(r, cols - 1) for r in range(1, rows)]
                + [(rows - 1, c) for c in range(cols - 2, -1, -1)] + [(r, 0) for r in range(rows - 2, 0, -1)])
        for i, (r, c) in enumerate(edge):
            r2, c2 = edge[(i + 1) % len(edge)]
            col = color(min(r, r2, rows - 2), min(c, c2, cols - 2))
            self.face((out[r][c], out[r2][c2], inn[r2][c2], inn[r][c]), col)

    def box(self, c, size, w, color, rot=(0, 0, 0), taper=(1, 1)) -> None:
        """Caixa; taper estreita o topo em X e Y."""
        m = Euler([math.radians(a) for a in rot]).to_matrix()
        ids = []
        for z in (-0.5, 0.5):
            tx, ty = taper if z > 0 else (1, 1)
            for x, y in ((-0.5, -0.5), (0.5, -0.5), (0.5, 0.5), (-0.5, 0.5)):
                p = Vector((x * size[0] * tx, y * size[1] * ty, z * size[2]))
                ids.append(self.vert(Vector(c) + m @ p, w))
        for f in ((3, 2, 1, 0), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)):
            self.face([ids[i] for i in f], color)

    def spike(self, base, tip, radius, w, color, n=3, flat=1.0) -> None:
        """Cone pontudo: garras, dentes, tufos de pelo. flat achata a base."""
        base, tip = Vector(base), Vector(tip)
        d = (tip - base).normalized()
        u = d.cross(Vector((0, 0, 1)) if abs(d.z) < 0.9 else Vector((0, 1, 0))).normalized()
        v = d.cross(u)
        ring = [self.vert(base + (u * math.cos(t) + v * math.sin(t) * flat) * radius, w)
                for t in (math.tau * k / n + math.pi / 2 for k in range(n))]
        apex = self.vert(tip, w)
        self.face(ring, color)
        for k in range(n):
            self.face((ring[k], ring[(k + 1) % n], apex), color)

    def scale_head(self, pivot, k: float) -> None:
        """Cabeça maior que o real: na câmera isométrica ela tem poucos pixels."""
        for i, w in enumerate(self.weights):
            if "Head" in w or "Jaw" in w:
                self.verts[i] = Vector(pivot) + (self.verts[i] - Vector(pivot)) * k

    def build(self, name: str, armature=None):
        me = bpy.data.meshes.new(name)
        me.from_pydata(self.verts, [], self.faces)
        import bmesh
        bm = bmesh.new()
        bm.from_mesh(me)
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        bm.to_mesh(me)
        bm.free()
        uv = me.uv_layers.new(name="UVMap")
        for poly, color in zip(me.polygons, self.colors):
            poly.use_smooth = False
            for li in poly.loop_indices:
                uv.data[li].uv = swatch_uv(color)
        me.materials.append(_material())
        ob = bpy.data.objects.new(name, me)
        bpy.context.scene.collection.objects.link(ob)
        if armature:
            groups = {b.name: ob.vertex_groups.new(name=b.name) for b in armature.data.bones}
            for i, w in enumerate(self.weights):
                total = sum(w.values())
                for bone, x in w.items():
                    if x > 0:
                        groups[bone].add([i], x / total, "REPLACE")
            ob.parent = armature
            ob.modifiers.new("Esqueleto", "ARMATURE").object = armature
        return ob


def side(s: int) -> str:
    return "Left" if s > 0 else "Right"


def humanoid(j: dict, extra=()) -> list:
    """Ossos com os nomes do perfil humanoide da Godot. j = articulações do lado esquerdo."""
    bones = [("Root", None, (0, 0, 0), (0, 0.15, 0)),
             ("Hips", "Root", j["hips"], j["spine"]),
             ("Spine", "Hips", j["spine"], j["chest"]),
             ("Chest", "Spine", j["chest"], j["neck"]),
             ("Neck", "Chest", j["neck"], j["head"]),
             ("Head", "Neck", j["head"], j["top"])]
    for s in (1, -1):
        L = side(s)
        m = {k: (v[0] * s, v[1], v[2]) for k, v in j.items()}
        bones += [(L + "Shoulder", "Chest", m["clav"], m["shoulder"]),
                  (L + "UpperArm", L + "Shoulder", m["shoulder"], m["elbow"]),
                  (L + "LowerArm", L + "UpperArm", m["elbow"], m["wrist"]),
                  (L + "Hand", L + "LowerArm", m["wrist"], m["knuckle"]),
                  (L + "MiddleProximal", L + "Hand", m["knuckle"], m["tip"]),
                  (L + "UpperLeg", "Hips", m["hip"], m["knee"]),
                  (L + "LowerLeg", L + "UpperLeg", m["knee"], m["ankle"]),
                  (L + "Foot", L + "LowerLeg", m["ankle"], m["ball"]),
                  (L + "Toes", L + "Foot", m["ball"], m["toe"])]
    return bones + list(extra)


def make_armature(name: str, bones: list):
    data = bpy.data.armatures.new(name)
    ob = bpy.data.objects.new(name, data)
    bpy.context.scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.object.mode_set(mode="EDIT")
    for bone, parent, head, tail in bones:
        b = data.edit_bones.new(bone)
        b.head, b.tail = head, tail
        if parent:
            b.parent = data.edit_bones[parent]
    bpy.ops.object.mode_set(mode="OBJECT")
    for pb in ob.pose.bones:
        pb.rotation_mode = "QUATERNION"
    return ob


def rotation(rx, ry, rz):
    r = [Matrix.Rotation(math.radians(a), 3, ax) for a, ax in ((rx, "X"), (ry, "Y"), (rz, "Z"))]
    return r[0] @ r[1] @ r[2]


def _apply(arm, pose: dict, move) -> None:
    for pb in arm.pose.bones:
        rest = pb.bone.matrix_local.to_3x3()
        pb.rotation_quaternion = (rest.inverted() @ rotation(*pose.get(pb.name, (0, 0, 0))) @ rest).to_quaternion()
        if pb.name == "Hips":
            pb.location = rest.inverted() @ Vector(move)


def _foot_points(arm, ob, sides=("Left", "Right")):
    names = {ob.vertex_groups[s + b].index for s in sides for b in ("Foot", "Toes")}
    bpy.context.view_layer.update()
    me = ob.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    return [me.vertices[v.index].co.copy() for v in ob.data.vertices
            if any(g.group in names and g.weight > .4 for g in v.groups)]


def animate(arm, ob, name: str, frames: int, pose, step=3) -> None:
    """pose(t) com t de 0 a 1 devolve {osso: (rx, ry, rz)} em graus, nos eixos do personagem
    e relativo ao osso pai. A chave "_hips" é o deslocamento do quadril em metros; a altura
    é corrigida para o pé mais baixo tocar o chão, e "_air" soma o salto da corrida."""
    action = bpy.data.actions.new(name)
    arm.animation_data_create()
    arm.animation_data.action = action
    keys = sorted({*range(0, frames, step), frames})
    last = {}
    stance = []
    for f in keys:
        p = pose(f / frames)
        move = Vector(p.pop("_hips", (0, 0, 0)))
        air = p.pop("_air", 0.0)
        _apply(arm, p, move)
        move.z += air - min(v.z for v in _foot_points(arm, ob))
        _apply(arm, p, move)
        left = _foot_points(arm, ob, ("Left",))
        stance.append((f, sum(v.y for v in left) / len(left)))
        for pb in arm.pose.bones:
            q = pb.rotation_quaternion.copy()
            if pb.name in last:
                q.make_compatible(last[pb.name])
                pb.rotation_quaternion = q
            last[pb.name] = q
            pb.keyframe_insert("rotation_quaternion", frame=f)
            if pb.name == "Hips":
                pb.keyframe_insert("location", frame=f)
    if "idle" not in name:
        # Velocidade em que o pé apoiado não desliza.
        half = [y for f, y in stance if f <= frames / 2]
        print(f"ritmo {arm.name} {name} {(half[-1] - half[0]) / (frames / 2 / 30):.2f} m/s")
    track = arm.animation_data.nla_tracks.new()
    track.name = name
    track.strips.new(name, 0, action)
    track.mute = True
    arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)


def export(objects, path: str) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    for o in objects:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objects[0]
    bpy.ops.export_scene.gltf(
        filepath=path, export_format="GLB", use_selection=True, export_yup=True,
        export_animations=True, export_animation_mode="NLA_TRACKS", export_force_sampling=False,
        export_optimize_animation_size=False, export_normals=True)


def reset() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.context.scene.render.fps = 30
