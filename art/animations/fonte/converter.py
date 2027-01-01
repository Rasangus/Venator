"""Converte movimentos prontos para scripts/motion_clip.gd, servindo a qualquer esqueleto do jogo.
Uso: python3 converter.py pasta_dos_glb ..   (precisa de numpy; grava os .tres na segunda pasta)
adventurer.glb: personagem animado do Quaternius (quaternius.com), CC0 1.0, só com o esqueleto.
Também lê as bibliotecas de animação do KayKit (rig-*.glb), CC0. Novos movimentos entram em JOBS e STILL."""
import json, math, struct, sys, os
import numpy as np
SRC, OUT = sys.argv[1], sys.argv[2]; FPS = 30

def qm(q):
    x, y, z, w = np.array(q) / np.linalg.norm(q)
    return np.array([[1-2*(y*y+z*z), 2*(x*y-z*w), 2*(x*z+y*w)], [2*(x*y+z*w), 1-2*(x*x+z*z), 2*(y*z-x*w)], [2*(x*z-y*w), 2*(y*z+x*w), 1-2*(x*x+y*y)]])
def mq(m):
    t = np.trace(m)
    K = np.array([[m[0,0]-m[1,1]-m[2,2],0,0,0],[m[0,1]+m[1,0],m[1,1]-m[0,0]-m[2,2],0,0],[m[0,2]+m[2,0],m[1,2]+m[2,1],m[2,2]-m[0,0]-m[1,1],0],[m[2,1]-m[1,2],m[0,2]-m[2,0],m[1,0]-m[0,1],t]])/3
    w, v = np.linalg.eigh(K); q = v[:, -1]; return q if q[3] >= 0 else -q
def orth(m):
    u, _, v = np.linalg.svd(m); return u @ v
def between(a, b):
    a = a/np.linalg.norm(a); b = b/np.linalg.norm(b); c = np.cross(a, b); d = a @ b
    k = np.array([[0,-c[2],c[1]],[c[2],0,-c[0]],[-c[1],c[0],0]]); return np.eye(3)+k+k@k/(1+d)

class Glb:
    def __init__(s, path):
        b = open(path, 'rb').read(); n = struct.unpack('<I', b[12:16])[0]
        s.j = json.loads(b[20:20+n]); s.bin = b[28+n:]; s.N = s.j['nodes']
        s.par = {c: i for i, x in enumerate(s.N) for c in x.get('children', [])}
        s.id = {x.get('name'): i for i, x in enumerate(s.N)}
        s.bind = {}
        for sk in s.j.get('skins', []):
            M = s.acc(sk['inverseBindMatrices']).reshape(-1, 4, 4).transpose(0, 2, 1)
            for k, i in enumerate(sk['joints']): s.bind.setdefault(i, np.linalg.inv(M[k]))
    def acc(s, i):
        a = s.j['accessors'][i]; v = s.j['bufferViews'][a['bufferView']]
        w = {'SCALAR':1,'VEC3':3,'VEC4':4,'MAT4':16}[a['type']]; t = {5126:'<f4',5122:'<i2',5120:'i1'}[a['componentType']]
        o = v.get('byteOffset',0)+a.get('byteOffset',0); sz = np.dtype(t).itemsize*w; st = v.get('byteStride') or sz
        r = np.stack([np.frombuffer(s.bin, t, w, o+k*st) for k in range(a['count'])]).astype(float)
        return r if t == '<f4' else np.maximum(r/(32767 if t=='<i2' else 127), -1)
    def clip(s, name):
        a = next(x for x in s.j['animations'] if x['name'] == name or x['name'].split('|')[-1] == name)
        ch = {}; end = 0
        for c in a['channels']:
            sm = a['samplers'][c['sampler']]; t = s.acc(sm['input'])[:,0]; v = s.acc(sm['output'])
            if sm.get('interpolation') == 'CUBICSPLINE': v = v[1::3]
            ch[c['target']['node'], c['target']['path']] = (t, v, sm.get('interpolation')); end = max(end, t[-1])
        return ch, end
    def pose(s, ch, t):
        G = {}
        def val(i, p, d):
            if (i, p) not in ch: return np.array(s.N[i].get(p, d), float)
            T, V, m = ch[i, p]; k = np.searchsorted(T, t, 'right')-1
            if k < 0: return V[0]
            if k >= len(T)-1: return V[-1]
            f = (t-T[k])/(T[k+1]-T[k]); a, b = V[k], V[k+1]
            if m == 'STEP': return a
            if p == 'rotation':
                if a@b < 0: b = -b
                r = a+(b-a)*f; return r/np.linalg.norm(r)
            return a+(b-a)*f
        def g(i):
            if i in G: return G[i]
            M = np.eye(4); M[:3,:3] = qm(val(i,'rotation',[0,0,0,1]))*val(i,'scale',[1,1,1]); M[:3,3] = val(i,'translation',[0,0,0])
            G[i] = g(s.par[i])@M if i in s.par else M; return G[i]
        for i in range(len(s.N)): g(i)
        return G

KAY = dict(Hips='hips', Spine='spine', Chest='chest', Neck='chest', Head='head', **{f'{S}{b}': f'{n}.{l}' for S, l in (('Left','l'),('Right','r')) for b, n in
      (('UpperArm','upperarm'),('LowerArm','lowerarm'),('Hand','hand'),('UpperLeg','upperleg'),('LowerLeg','lowerleg'),('Foot','foot'))})
Q = dict(Hips='Hips', Spine='Abdomen', Chest='Torso', Neck='Neck', Head='Head', **{f'{S}{b}': f'{n}.{l}' for S, l in (('Left','L'),('Right','R')) for b, n in
      (('UpperArm','UpperArm'),('LowerArm','LowerArm'),('Hand','Wrist'),('UpperLeg','UpperLeg'),('LowerLeg','LowerLeg'),('Foot','Foot'))})
ORDER = ['Hips','Spine','Chest','Neck','Head','LeftUpperArm','LeftLowerArm','LeftHand','RightUpperArm','RightLowerArm','RightHand']
PAR = dict(Hips=None, Spine='Hips', Chest='Spine', Neck='Chest', Head='Neck', LeftUpperArm='Chest', LeftLowerArm='LeftUpperArm', LeftHand='LeftLowerArm', RightUpperArm='Chest', RightLowerArm='RightUpperArm', RightHand='RightLowerArm')

def bake(file, clip, loop=True, a=0.0, b=None):
    g = Glb(f'{SRC}/{file}.glb'); kay = file.startswith('rig'); M = dict(KAY if kay else Q)
    if 'Chest' in g.id: M['Chest'] = 'Chest'
    for k in ('LeftHand', 'RightHand'):
        if M[k] not in g.id: M[k] = M[k.replace('Hand', 'LowerArm')]
    idx = {k: g.id[v] for k, v in M.items()}
    if kay:
        ref = g.pose({}, 0)
    else:
        arm = g.pose({}, 0)[g.id['CharacterArmature']]
        ref = {**g.pose({}, 0)}
        # bind no espaço da malha; só a orientação relativa importa
        X = np.array([[1,0,0,0],[0,0,1,0],[0,-1,0,0],[0,0,0,1.]])
        ref.update({i: X@m for i, m in g.bind.items()})
        # a escala da malha pode diferir da dos nós
    R0 = {k: orth(ref[i][:3,:3]) for k, i in idx.items()}; P0 = {k: ref[i][:3,3] for k, i in idx.items()}
    def d(k, nxt): return P0[nxt]-P0[k]
    C = {k: np.eye(3) for k in idx}
    for S, x in (('Left', 1), ('Right', -1)):
        ax = np.array([x, 0, 0.]); dn = np.array([0, -1., 0])
        C[S+'UpperArm'] = between(ax, d(S+'UpperArm', S+'LowerArm'))
        fore = P0[S+'Hand']-P0[S+'LowerArm'] if np.linalg.norm(P0[S+'Hand']-P0[S+'LowerArm']) > 1e-6 else R0[S+'LowerArm'][:,1]
        C[S+'LowerArm'] = C[S+'Hand'] = between(ax, fore)
        C[S+'UpperLeg'] = between(dn, d(S+'UpperLeg', S+'LowerLeg')); C[S+'LowerLeg'] = between(dn, d(S+'LowerLeg', S+'Foot'))
    ch, end = g.clip(clip); b = b or end; n = max(2, round((b-a)*FPS)); ts = [a+(b-a)*i/n for i in range(n + (0 if loop else 1))]
    L0 = np.linalg.norm(d('LeftUpperLeg','LeftLowerLeg'))+np.linalg.norm(d('LeftLowerLeg','LeftFoot'))
    G0 = g.pose(ch, 0); pos = lambda G, k: G[idx[k]][:3,3]
    L = np.linalg.norm(pos(G0,'LeftUpperLeg')-pos(G0,'LeftLowerLeg'))+ (np.linalg.norm(pos(G0,'LeftLowerLeg')-pos(G0,'LeftFoot')) if kay else 0)
    scale = 1.0 if kay else np.linalg.norm(pos(G0,'LeftUpperLeg')-pos(G0,'LeftLowerLeg'))/np.linalg.norm(d('LeftUpperLeg','LeftLowerLeg'))
    L = L0*scale; mid = lambda f, A, B: (f(A)+f(B))/2
    hip0 = mid(lambda k: P0[k], 'LeftUpperLeg', 'RightUpperLeg')*scale; off = np.zeros(3)
    fl = {S: P0[S+'Foot']*scale for S in ('Left','Right')}
    if not kay:
        ci, _ = g.clip('Idle'); GI = g.pose(ci, 0); ground = min(GI[idx[S+'Foot']][1,3] for S in ('Left','Right')); mx = abs(fl['Left'][0])
        drop = np.array([0, ground-fl['Left'][1], -fl['Left'][2]])
        fl = {S: v+drop for S, v in fl.items()}; hip0 = np.array([0, hip0[1]+drop[1], 0])
    out = dict(turns=[], hips=[], feet=[], foot_turns=[], poles=[])
    for t in ts:
        G = g.pose(ch, t); W = {k: orth(G[i][:3,:3])@R0[k].T@C[k] for k, i in idx.items()}
        for k in ORDER:
            out['turns'].append(mq(W[k] if PAR[k] is None else W[PAR[k]].T@W[k]))
        h = mid(lambda k: pos(G,k), 'LeftUpperLeg', 'RightUpperLeg'); out['hips'].append((h-hip0)/L)
        for S in ('Left','Right'):
            out['feet'].append((pos(G,S+'Foot')-fl[S])/L); out['foot_turns'].append(mq(W[S+'Foot'])); out['poles'].append(W[S+'UpperLeg']@np.array([0,0,1.]))
    r = {k: np.array(v) for k, v in out.items()}; r['length'] = b-a; r['n'] = len(ts); r['loop'] = loop; r['L'] = L; r['fl'] = fl; r['hip0']=hip0
    # continuidade dos quatérnios
    for k, w in (('turns', len(ORDER)), ('foot_turns', 2)):
        q = r[k].reshape(len(ts), w, 4)
        for i in range(1, len(ts)):
            s = np.sign((q[i]*q[i-1]).sum(-1)); s[s==0] = 1; q[i] *= s[:,None]
        r[k] = q
    r['feet'] = r['feet'].reshape(-1,2,3); r['poles'] = r['poles'].reshape(-1,2,3)
    return r

# Sola de referência, em pernas, a partir do tornozelo: calcanhar e bola do pé.
HEEL, BALL = np.array([0, -.105, -.06]), np.array([0, -.105, .16])
def nlerp(a, b, f):
    if a @ b < 0: b = -b
    q = a+(b-a)*f; return q/np.linalg.norm(q)
def mirror_q(q): return q*np.array([1, -1, -1, 1])
def mirror_v(v): return v*np.array([-1, 1, 1])
SWAP = [ORDER.index(k.replace('Left','#').replace('Right','Left').replace('#','Right')) for k in ORDER]
def sole(r, i, s, o): return r['feet'][i, s]+qm(r['foot_turns'][i, s])@o-o*np.array([0, 1, 0])

def gait(r, sign=-1, limit=.045):
    """Fase zero no contato do pé esquerdo, lados iguais e apoio em velocidade constante."""
    n = r['n'] - r['n'] % 2
    at = lambda a, x: a[int(x) % r['n']]
    h = n//2; c = {k: np.array([r[k][min(i, r['n']-1)] for i in range(n)]) for k in ('turns','hips','feet','foot_turns','poles')}
    a = {k: v.copy() for k, v in c.items()}
    for i in range(n):
        j = (i+h) % n
        for k in range(len(ORDER)): a['turns'][i, k] = nlerp(c['turns'][i, k], mirror_q(c['turns'][j, SWAP[k]]), .5)
        a['hips'][i] = (c['hips'][i]+mirror_v(c['hips'][j]))/2
        for s in (0, 1):
            a['feet'][i, s] = (c['feet'][i, s]+mirror_v(c['feet'][j, 1-s]))/2; a['poles'][i, s] = (c['poles'][i, s]+mirror_v(c['poles'][j, 1-s]))/2
            a['foot_turns'][i, s] = nlerp(c['foot_turns'][i, s], mirror_q(c['foot_turns'][j, 1-s]), .5)
    a['n'] = n
    low = np.array([min(sole(a, i, 0, HEEL)[1], sole(a, i, 0, BALL)[1]) for i in range(n)])
    bz = np.array([sole(a, i, 0, BALL)[2] for i in range(n)]); v = np.roll(bz, -1)-bz
    on = (low < low.min()+limit) & ((sign*v > 0) | (sign*np.roll(v, 1) > 0))
    first = next(i for i in range(n) if on[i] and not on[i-1]); k = 0
    while on[(first+k) % n]: k += 1
    for q in ('turns','hips','feet','foot_turns','poles'): a[q] = np.roll(a[q], -first, axis=0)
    # apoio: bola do pé em linha reta e velocidade constante, sola no chão
    for s in (0, 1):
        f = [(i+s*h) % n for i in range(k)]; z0, z1 = sole(a, f[0], s, BALL)[2], sole(a, f[-1], s, BALL)[2]; fix = []
        x0 = np.mean([a['feet'][i, s, 0] for i in f])
        for e, i in enumerate(f):
            b = sole(a, i, s, BALL); lo = min(b[1], sole(a, i, s, HEEL)[1])
            fix.append(np.array([x0-a['feet'][i, s, 0], -lo, z0+(z1-z0)*e/(k-1)-b[2]]))
        for e, i in enumerate(f): a['feet'][i, s] += fix[e]
        # no balanço a correção se dissolve e a sola não entra no chão
        for e in range(n-k):
            i = (f[-1]+1+e) % n; u = (e+1)/(n-k+1); w = u*u*(3-2*u)
            a['feet'][i, s] += fix[-1]*(1-w)+fix[0]*w
            lo = min(sole(a, i, s, BALL)[1], sole(a, i, s, HEEL)[1]); a['feet'][i, s, 1] += max(0, .07*math.sin(math.pi*u)-lo)
    a['duty'] = (k-1)/n; a['speed'] = abs(z1-z0)/((k-1)/FPS*r['length']*FPS/n)
    a['length'] = r['length']; a['loop'] = True
    return a

def write(path, r, src):
    F = lambda v: ', '.join(('%.4f' % (x+0.0)).rstrip('0').rstrip('.').replace('-0,', '0,') for x in np.asarray(v).flatten())
    vec = lambda v: np.asarray(v)*np.array([-1, 1, -1]); qt = lambda q: np.asarray(q)*np.array([-1, 1, -1, 1])
    with open(path, 'w') as f:
        f.write('[gd_resource type="Resource" script_class="MotionClip" load_steps=2 format=3]\n\n[ext_resource type="Script" path="res://scripts/motion_clip.gd" id="1"]\n\n[resource]\nscript = ExtResource("1")\n')
        f.write(f'source = "{src}"\nframes = {len(r["hips"])}\nlength = {r["length"]:.4f}\nloop = {"true" if r["loop"] else "false"}\nspeed = {r.get("speed", 0):.4f}\nduty = {r.get("duty", 0):.4f}\n')
        f.write(f'turns = PackedFloat32Array({F(qt(r["turns"]))})\nhips = PackedVector3Array({F(vec(r["hips"]))})\nfeet = PackedVector3Array({F(vec(r["feet"]))})\n')
        f.write(f'foot_turns = PackedFloat32Array({F(qt(r["foot_turns"]))})\npoles = PackedVector3Array({F(vec(r["poles"]))})\n')
JOBS = [('andar', 'adventurer', 'Walk', -1), ('correr', 'adventurer', 'Run', -1), ('correr_atras', 'adventurer', 'Run_Back', 1)]
STILL = [('guarda', 'adventurer', 'Idle_Sword')]
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for name, f, c, sign in JOBS:
        r = gait(bake(f, c), sign); print(name, 'duty %.2f speed %.2f len %.2f' % (r['duty'], r['speed'], r['length']), 'quadril', r['hips'][:,1].min().round(3), r['hips'][:,1].max().round(3), 'z', r['feet'][:,0,2].min().round(2), r['feet'][:,0,2].max().round(2), 'y', r['feet'][:,0,1].max().round(2))
        write(f'{OUT}/{name}.tres', r, f'Quaternius, {c}')
    for name, f, c in STILL: write(f'{OUT}/{name}.tres', bake(f, c), f'Quaternius, {c}')
