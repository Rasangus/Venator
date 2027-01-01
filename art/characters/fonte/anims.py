"""Ciclos básicos (parado, andar, correr), iguais para todos, com postura própria de cada um."""
import math


def sym(pose: dict) -> dict:
    """Copia ossos Left* para Right*, espelhando."""
    out = dict(pose)
    for k, (x, y, z) in pose.items():
        if k.startswith("Left"):
            out.setdefault("Right" + k[4:], (x, -y, -z))
    return out


def add(base: dict, extra: dict) -> dict:
    out = dict(base)
    for k, v in extra.items():
        out[k] = tuple(a + b for a, b in zip(out.get(k, (0, 0, 0)), v))
    return out


def idle(stance, breath=1.5):
    def pose(t):
        s = math.sin(math.tau * t)
        p = add(sym(stance), sym({
            "Chest": (breath * s, 0, 0), "Head": (-breath * 0.6 * s, 0, 0),
            "LeftUpperArm": (0, -1.5 * s * breath, 0), "LeftLowerArm": (0, 0, -2 * s * breath)}))
        return p
    return pose


def gait(stance, leg, knee, arm, lean, air, twist=6, extra=None):
    """Passada: leg/knee/arm em graus, air em metros. t=0 é o contato do pé esquerdo à frente."""
    def pose(t):
        p = sym(stance)
        d = {"Spine": (lean * 0.6, 0, 0), "Chest": (lean * 0.4, 0, 0), "Head": (-lean * 0.7, 0, 0)}
        for s, name in ((1, "Left"), (-1, "Right")):
            a = math.tau * t + (0 if s > 0 else math.pi)
            swing = math.cos(a)  # 1 = perna à frente
            lift = max(0.0, -math.sin(a))  # a perna volta para a frente com o joelho dobrado
            d[name + "UpperLeg"] = (-leg * swing - knee * 0.35 * lift, 0, 0)
            d[name + "LowerLeg"] = (knee * lift + knee * 0.12, 0, 0)
            d[name + "Foot"] = (-10 * max(0, swing) + 18 * max(0, -swing) * (1 - lift), 0, 0)
            d[name + "UpperArm"] = (arm * swing, 0, 0)
            d[name + "LowerArm"] = (0, 0, -s * arm * 0.35 * (1 - swing))
        c = math.cos(math.tau * t)
        d["Hips"] = (0, 0, -twist * c)
        d["Chest"] = (lean * 0.4, 0, 2 * twist * c)
        d["Head"] = (-lean * 0.7, 0, -twist * c)
        p = add(p, d)
        if extra:
            p = add(p, extra(t))
        if air:
            p["_air"] = air * max(0.0, math.cos(2 * math.tau * t))
        return p
    return pose
