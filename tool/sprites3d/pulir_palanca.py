"""La palanca de brazo desde la guardia, cerrada como es debido.

No se lanza solo: lo lanza render.py con --pulir, que monta la pareja juntos
(el que pierde en el esqueleto del luchador y el que gana en su copia, con sus
mallas) y le pasa los dos. Aquí se retoca la animación de los dos FBX de la
llave sobre los huesos y las mallas que se pintan, y render.py la guarda en
--llaves como <nombre>.json (NOMBRE: _v6_ pasa a _v7_):

- El brazo atrapado del que pierde se estira con el codo sobre la cadera del
  que gana (el punto de apoyo) y al final se pasa de recto: la hiperextensión.
- Las dos manos del que gana van a esa muñeca y la sujetan contra su pecho.
- La pierna derecha del que gana pasa por encima de la cabeza del otro (la
  corva sobre la cara, el pie al otro lado) y la izquierda le cruza el pecho.
- El que pierde palmea con la mano libre en la espinilla del que gana.
- Los tirones sueltos de un fotograma se rehacen entre sus vecinos y cada uno
  se apoya en la lona (ni flota ni se hunde).
- Nadie atraviesa a nadie: con las mallas de verdad se mira qué vértices de uno
  quedan dentro del otro y se aparta el brazo o la pierna que toque (nunca el
  tronco ni la cabeza), poco a poco y suave en el tiempo.

Cada brazo y cada pierna se mueve con una IK de dos huesos que conserva las
longitudes; lo que cuelga de ellos les sigue. Los ajustes, en AJ (o en el JSON
de la variable de entorno AJUSTES_PALANCA, para probar).

    blender -b --factory-startup -P tool/sprites3d/render.py -- <lo de siempre> \\
        --llaves <carpeta con armbar_v6_*.fbx> --clips <la línea de la palanca con _v6_> \\
        --personajes A --pulir tool/sprites3d/pulir_palanca.py [--choques medida.json]
"""
import json
import math
import os
import time

import numpy as np
from mathutils import Matrix, Quaternion, Vector
from mathutils.bvhtree import BVHTree

# Los pone render.py.
bpy = globals()['bpy']
P, G = globals()['pierde'], globals()['gana']
sc, PRE, es_dedo = globals()['sc'], globals()['PRE'], globals()['es_dedo']
FS = list(range(globals()['f0'], globals()['f1'] + 1))
if os.environ.get('SOLO_PALANCA'):  # para probar: solo un tramo (a-b)
    _a, _b = (int(x) for x in os.environ['SOLO_PALANCA'].split('-'))
    FS = [f for f in FS if _a <= f <= _b]
CUERPO = {P.name: globals()['cuerpo_pierde'], G.name: globals()['cuerpo_gana']}

# ── Ajustes (fotogramas del clip: 2-78 a 30 fps; distancias en metros) ──
AJ = {
    'brazo': [44, 54],        # el brazo atrapado se estira
    'manos': [42, 52],        # las manos del que gana van a la muñeca
    'piernas': [44, 55],      # las piernas a su sitio
    'palmea': [53, 63],       # la mano libre va a palmear
    'hiper': [57, 67],        # la hiperextensión
    'grados_hiper': 12.0,
    # Pegado: el que pierde se acerca al que gana (el hombro atrapado contra su
    # ingle) para que las piernas le pasen por encima de la cabeza y del pecho.
    'acercar': 0.04, 'acercar_en': [42, 54],
    'cabeza': [44, 54],       # la pierna le aprieta la cara: la cabeza, atrás
    'cabeza_grados': 8.0,     # lo que queda levantada la cabeza sobre la horizontal
    'apoyo_alto': 0.22, 'apoyo_pies': 0.03,
    # Las piernas del que gana: la rodilla alta sobre el lado de acá del cuerpo
    # del otro (sobre la cara la derecha, sobre el pecho la izquierda) y el pie
    # en la lona al otro lado. Lo que haga falta más, lo suben los choques.
    # (hacia la cabeza: a lo largo de la espalda del que pierde, desde su cuello
    # la derecha y desde su pecho la izquierda; al otro lado: de su costado de
    # acá al de allá). Más allá de la cabeza está su hombro derecho: el pie
    # derecho baja en diagonal, por detrás de la coronilla.
    # Los muslos suben empinados (unos 60°: la rodilla alta y cerca) y los
    # talones se enganchan al otro lado.
    'der_hacia_cabeza': 0.14, 'der_atras': 0.20, 'der_rodilla_z': 0.52,
    'der_pie_hacia_cabeza': 0.22, 'der_al_otro_lado': 0.22, 'der_tobillo': 0.15,
    'izq_hacia_cabeza': -0.14, 'izq_atras': 0.20, 'izq_rodilla_z': 0.54,
    'izq_pie_hacia_cabeza': -0.10, 'izq_al_otro_lado': 0.22, 'izq_tobillo': 0.18,
    'manos_abajo': 0.04, 'manos_lado': 0.045, 'manos_brazo': 0.05,
    'palmea_en': 0.45, 'palmea_alto': 0.05, 'palmea_cada': 8,
    'pierde_rodillas': [40, 56], 'pierde_pie_lejos': 0.42, 'pierde_abre': 0.06,
    'pierde_tobillo': 0.08, 'pierde_rodilla_z': 0.42,
    'guardia': [9, 20], 'guardia_rodilla': 0.15, 'guardia_pie': 0.28,
    'suave': 1, 'latigazo': [33, 43], 'suave_latigazo': 3,
    'raiz_cerrada': 0.5,      # cuánto se aparta aún el cuerpo entero ya cerrada la llave
    'suelo': 0.004,           # lo que queda entre lo más bajo de cada uno y la lona
    'holgura': 0.006,         # lo que se aparta de más al quitar un choque
    'vueltas': 9,             # pasadas para quitar choques
    'tope': 0.45,             # lo más que se aparta una rodilla o un pie de lo diseñado
    'tope_cuerpo': 0.12,      # lo más que se aparta el cuerpo entero del que pierde
    'brazo_cede': 0.7,       # cuánto cede el brazo atrapado a un choque, ya estirado
}
if os.environ.get('AJUSTES_PALANCA'):
    AJ.update(json.load(open(os.environ['AJUSTES_PALANCA'], encoding='utf-8')))


DEPURAR = int(os.environ.get('DEPURAR_PALANCA', '-1'))


def NOMBRE(n):
    return n.replace('_v6_', '_v7_')


T0 = time.time()
RIGS = (P, G)
ARRIBA = Vector((0, 0, 1))
CADENAS = {'brazoL': ('LeftArm', 'LeftForeArm', 'LeftHand'), 'brazoR': ('RightArm', 'RightForeArm', 'RightHand'),
           'piernaL': ('LeftUpLeg', 'LeftLeg', 'LeftFoot'), 'piernaR': ('RightUpLeg', 'RightLeg', 'RightFoot')}


def suave(f, ab):
    a, b = ab
    t = min(1.0, max(0.0, (f - a) / max(1e-6, b - a)))
    return t * t * (3 - 2 * t)


def orden(arm):
    out = []

    def bajar(b):
        out.append(b.name)
        for c in b.children:
            bajar(c)

    for b in arm.data.bones:
        if b.parent is None:
            bajar(b)
    return out


ORDEN = {r.name: orden(r) for r in RIGS}
CLAVES = {r.name: [n for n in ORDEN[r.name] if not es_dedo(n)] for r in RIGS}

# ── 1. La animación de partida, con los tirones rehechos ──
bases = {r.name: {} for r in RIGS}
ps_ = {}
for f in FS:
    sc.frame_set(f)
    for r in RIGS:
        bases[r.name][f] = {n: (r.pose.bones[n].rotation_quaternion.copy(), r.pose.bones[n].location.copy())
                            for n in CLAVES[r.name]}
    ps_[f] = [(r.matrix_world @ r.pose.bones[n].head).copy() for r in RIGS for n in CLAVES[r.name]]
salto = {f: max((ps_[f][j] - (ps_[f - 1][j] + ps_[f + 1][j]) / 2).length for j in range(len(ps_[f])))
         for f in FS[1:-1]}
tirones = []
for f, s in salto.items():
    vec = [salto.get(f + d, 0.0) for d in (-1, 1)]
    lejos = [salto[f + d] for d in (-3, -2, 2, 3) if f + d in salto]
    if s >= max(vec) and s > 0.05 and s > 2.5 * (sum(lejos) / max(1, len(lejos))):
        tirones.append(f)
print('TIRONES', tirones, flush=True)
for f in tirones:
    for r in RIGS:
        b = bases[r.name]
        for n in b[f]:
            qa, la = b[f - 1][n]
            qb, lb = b[f + 1][n]
            if qa.dot(qb) < 0:
                qb = -qb
            b[f][n] = (qa.slerp(qb, 0.5), la.lerp(lb, 0.5))

# Suave: cada giro, mezclado con el de antes y el de después (1-2-1); donde la
# captura da un latigazo (la caída), más pasadas. Quita los tirones sin cambiar el gesto.
def alisar_bases(desde, hasta, pasadas):
    for _ in range(pasadas):
        for r in RIGS:
            b = bases[r.name]
            nuevo = {}
            for f in FS:
                if not (desde <= f <= hasta) or f - 1 not in b or f + 1 not in b:
                    continue
                nuevo[f] = {}
                for n, (q, l) in b[f].items():
                    qa, la = b[f - 1][n]
                    qb, lb = b[f + 1][n]
                    qa = qa if qa.dot(q) >= 0 else -qa
                    qb = qb if qb.dot(q) >= 0 else -qb
                    m = (qa * 0.25 + q * 0.5 + qb * 0.25)
                    m.normalize()
                    nuevo[f][n] = (m, la * 0.25 + l * 0.5 + lb * 0.25)
            b.update(nuevo)


alisar_bases(FS[0], FS[-1], AJ['suave'])
alisar_bases(*AJ['latigazo'], AJ['suave_latigazo'])

# Desde aquí la pose se pone a mano (sin acción); al final se vuelve a grabar.
ACC = {r.name: r.animation_data.action for r in RIGS}
for r in RIGS:
    r.animation_data.action = None


def poner_bases(f):
    for r in RIGS:
        for n, (q, l) in bases[r.name][f].items():
            pb = r.pose.bones[n]
            pb.rotation_quaternion = q
            pb.location = l
    bpy.context.view_layer.update()


# ── Las mallas: dónde está cada vértice y de qué hueso es ──
subs = []
for o in CUERPO.values():
    for md in o.modifiers:
        if md.type == 'SUBSURF':
            subs.append((md, md.levels))
            md.levels = 0


def cadena_de(g):
    """La cadena de un hueso (brazo o pierna, de qué lado) y en qué tramo va:
    0 el de arriba, 1 el de abajo, 2 mano o pie. El tronco y la cabeza: None."""
    for lado in ('Left', 'Right'):
        if g == lado + 'Arm':
            return 'brazo' + lado[0], 0
        if g == lado + 'ForeArm':
            return 'brazo' + lado[0], 1
        if g.startswith(lado + 'Hand'):
            return 'brazo' + lado[0], 2
        if g == lado + 'UpLeg':
            return 'pierna' + lado[0], 0
        if g == lado + 'Leg':
            return 'pierna' + lado[0], 1
        if g.startswith(lado + 'Foot') or g.startswith(lado + 'Toe'):
            return 'pierna' + lado[0], 2
    return None, 0


INFO = {}
for nombre_r, o in CUERPO.items():
    nombres = {g.index: g.name.replace(PRE, '') for g in o.vertex_groups}
    gs = []
    for v in o.data.vertices:
        g = max(v.groups, key=lambda x: x.weight, default=None)
        gs.append(nombres.get(g.group, '?') if g else '?')
    caras = [tuple(p.vertices) for p in o.data.polygons]
    INFO[nombre_r] = {'grupo': gs, 'cadena': [cadena_de(g)[0] for g in gs], 'tramo': [cadena_de(g)[1] for g in gs],
                      'dedo': [es_dedo(PRE + g) for g in gs], 'caras': caras, 'cara_v0': [c[0] for c in caras],
                      'n': len(o.data.vertices)}


def malla(r):
    o = CUERPO[r.name]
    dg = bpy.context.evaluated_depsgraph_get()
    ev = o.evaluated_get(dg)
    m = ev.to_mesh()
    n = len(m.vertices)
    co = np.empty(n * 3, dtype=np.float64)
    m.vertices.foreach_get('co', co)
    ev.to_mesh_clear()
    assert n == INFO[r.name]['n'], (n, INFO[r.name]['n'])
    mw = np.array(ev.matrix_world)
    return co.reshape(n, 3) @ mw[:3, :3].T + mw[:3, 3]


# ── 2. Los huesos en el mundo, apoyados en la lona ──
# Lo que se apoya: el tronco y la cabeza (los brazos y las piernas del que gana
# se retocan); del que pierde, también las piernas (de rodillas, al principio).
APOYA = {r.name: np.array([c is None or (r is P and c.startswith('pierna')) for c in INFO[r.name]['cadena']])
         for r in RIGS}
M0 = {r.name: {} for r in RIGS}
REL = {r.name: {} for r in RIGS}
bajo = {r.name: {} for r in RIGS}
for f in FS:
    poner_bases(f)
    for r in RIGS:
        m = {pb.name: (r.matrix_world @ pb.matrix).copy() for pb in r.pose.bones}
        M0[r.name][f] = m
        REL[r.name][f] = {n: (m[r.pose.bones[n].parent.name].inverted() @ m[n]) if r.pose.bones[n].parent else None
                          for n in m}
        co = malla(r)
        bajo[r.name][f] = float(co[APOYA[r.name], 2].min())
for r in RIGS:
    dz = {f: AJ['suelo'] - bajo[r.name][f] for f in FS}
    lisa = {f: sum(dz.get(f + d, dz[f]) for d in (-2, -1, 0, 1, 2)) / 5 for f in FS}
    print('SUELO %s de %+.3f a %+.3f' % (r.name, min(lisa.values()), max(lisa.values())), flush=True)
    for f in FS:
        t = Matrix.Translation((0, 0, lisa[f]))
        M0[r.name][f] = {n: t @ m for n, m in M0[r.name][f].items()}

LARGO = {}
for r in RIGS:
    m = M0[r.name][FS[0]]
    for a, b, e in CADENAS.values():
        LARGO[(r.name, a)] = (m[PRE + b].translation - m[PRE + a].translation).length
        LARGO[(r.name, b)] = (m[PRE + e].translation - m[PRE + b].translation).length

# ── 3. La pose de cada fotograma: lo diseñado más lo que aparta los choques ──
OFF = {(r.name, c): {f: [Vector(), Vector()] for f in FS} for r in RIGS for c in CADENAS}
# El cuerpo entero del que pierde, cuando chocan los troncos (en la caída).
RAIZ = {f: Vector() for f in FS}
# Y lo que se acerca al cerrar la llave: de su cuello hacia la cadera del que gana.
ACERCA = {}
for f in FS:
    m = M0[P.name][f]
    d = M0[G.name][f][PRE + 'Hips'].translation - m[PRE + 'Neck'].translation
    d.z = 0.0
    ACERCA[f] = d.normalized() * AJ['acercar'] * suave(f, AJ['acercar_en'])


def dos_huesos(h, t, a, b, polo):
    d = t - h
    largo = max(abs(a - b) + 1e-4, min(a + b - 1e-4, d.length))
    u = d.normalized()
    t2 = h + u * largo
    ca = (a * a + largo * largo - b * b) / (2 * a * largo)
    sa = math.sqrt(max(0.0, 1 - ca * ca))
    v = polo - h
    v = v - u * v.dot(u)
    v = v.normalized() if v.length > 1e-6 else ARRIBA.copy()
    return h + u * (a * ca) + v * (a * sa), t2


def girado(d, o):
    """La dirección [d] movida por [o] solo en su tangente (como mucho, 75°)."""
    u = d.normalized()
    t = o - u * o.dot(u)
    ang = min(math.radians(75), math.atan2(t.length, max(1e-6, d.length)))
    if t.length < 1e-9:
        return u
    return (u * math.cos(ang) + t.normalized() * math.sin(ang)).normalized()


class Pose:
    def __init__(self, f):
        self.f = f
        self.m = {r.name: dict(M0[r.name][f]) for r in RIGS}
        if (RAIZ[f] + ACERCA[f]).length > 1e-6:
            t = Matrix.Translation(RAIZ[f] + ACERCA[f])
            self.m[P.name] = {n: t @ m for n, m in self.m[P.name].items()}
        self.edit = {r.name: {} for r in RIGS}

    def rehacer(self, r):
        m, e, rel = self.m[r.name], self.edit[r.name], REL[r.name][self.f]
        for n in ORDEN[r.name]:
            if n in e:
                m[n] = e[n]
            elif rel[n] is not None:
                m[n] = m[r.pose.bones[n].parent.name] @ rel[n]

    def p(self, r, n):
        return self.m[r.name][PRE + n].translation.copy()

    def girar(self, r, n, cab, hacia, hijo):
        m0 = self.m[r.name][PRE + n]
        d0 = self.p(r, hijo) - m0.translation
        giro = d0.normalized().rotation_difference((hacia - cab).normalized())
        _, rot, esc = m0.decompose()
        self.edit[r.name][PRE + n] = Matrix.LocRotScale(cab, giro @ rot, esc)
        return giro

    def cadena(self, r, c, codo, punta, directa=False):
        """La cadena [c] de [r] con la punta (mano o pie) en [punta] y el codo o la
        rodilla hacia [codo], más lo que aparta los choques en este fotograma.
        [directa]: la rodilla va hacia [codo] y la pierna, desde ella hacia
        [punta] (para pasar por encima de algo); si no, IK: la punta, donde se dice."""
        a, b, e = CADENAS[c]
        o_codo, o_punta = OFF[(r.name, c)][self.f]
        h = self.p(r, a)
        la, lb = LARGO[(r.name, a)], LARGO[(r.name, b)]
        if directa:
            # Lo que aparta, solo de lado (tangente a la esfera del hueso): si
            # contara de frente podría anular la dirección y el hueso saltaría.
            # Lo que el pie no puede hacer de lado (empujar a lo largo de la
            # espinilla) lo hace la rodilla.
            u = (punta - codo).normalized() if (punta - codo).length > 1e-6 else Vector((0, 0, 1))
            k = h + girado(codo - h, o_codo + u * o_punta.dot(u)) * la
            t2 = k + girado(punta - k, o_punta) * lb
        else:
            k, t2 = dos_huesos(h, punta + o_punta, la, lb, codo + o_codo)
        self.girar(r, a, h, k, b)
        giro = self.girar(r, b, k, t2, e)
        _, rot, esc = self.m[r.name][PRE + e].decompose()
        self.edit[r.name][PRE + e] = Matrix.LocRotScale(t2, giro @ rot, esc)
        self.rehacer(r)

    def tal_cual(self, r, c):
        a, b, e = CADENAS[c]
        o_codo, o_punta = OFF[(r.name, c)][self.f]
        if o_codo.length + o_punta.length > 1e-5:
            self.cadena(r, c, self.p(r, b), self.p(r, e), directa=True)


def horiz(v):
    return Vector((v.x, v.y, 0.0))


def pose_de(f):
    ps = Pose(f)
    # La cabeza del que pierde, apoyada hacia atrás (la pierna le aprieta la cara).
    w = suave(f, AJ['cabeza'])
    if w > 0:
        cu, co = ps.p(P, 'Neck'), ps.p(P, 'HeadTop_End')
        d0 = co - cu
        e0 = math.asin(max(-1.0, min(1.0, d0.z / d0.length)))
        e1 = math.radians(AJ['cabeza_grados'])
        if e1 < e0:
            e = e0 + (e1 - e0) * w
            h = horiz(d0).normalized()
            q = d0.normalized().rotation_difference((h * math.cos(e) + ARRIBA * math.sin(e)).normalized())
            giro = Matrix.Translation(cu) @ q.to_matrix().to_4x4() @ Matrix.Translation(-cu)
            ps.edit[P.name][PRE + 'Neck'] = giro @ ps.m[P.name][PRE + 'Neck']
            ps.rehacer(P)
    # El brazo atrapado: el codo sobre la cadera del que gana, la muñeca más allá.
    w = suave(f, AJ['brazo'])
    if w > 0:
        s = ps.p(P, 'LeftArm')
        e0, w0 = ps.p(P, 'LeftForeArm'), ps.p(P, 'LeftHand')
        a, b = LARGO[(P.name, 'LeftArm')], LARGO[(P.name, 'LeftForeArm')]
        pies = horiz((ps.p(G, 'LeftUpLeg') + ps.p(G, 'RightUpLeg')) / 2 - ps.p(G, 'Spine2')).normalized()
        apoyo = ps.p(G, 'Hips') + ARRIBA * AJ['apoyo_alto'] + pies * AJ['apoyo_pies']
        d1 = (apoyo - s).normalized()
        e_t = s + d1 * a
        th = math.radians(AJ['grados_hiper']) * suave(f, AJ['hiper'])
        eje = d1.cross(Vector((0, 0, -1)))
        d2 = (Quaternion(eje.normalized(), th) @ d1) if eje.length > 1e-6 else d1
        ps.cadena(P, 'brazoL', e0.lerp(e_t, w), w0.lerp(e_t + d2 * b, w))
    else:
        ps.tal_cual(P, 'brazoL')
    # Las manos del que gana, en esa muñeca.
    w = suave(f, AJ['manos'])
    mu, codo_p = ps.p(P, 'LeftHand'), ps.p(P, 'LeftForeArm')
    lado = (ps.p(G, 'RightArm') - ps.p(G, 'LeftArm')).normalized()
    brazo = (codo_p - mu).normalized()
    for ld, sg in (('Right', 1), ('Left', -1)):
        c = 'brazo' + ld[0]
        if w <= 0:
            ps.tal_cual(G, c)
            continue
        h = ps.p(G, ld + 'Arm')
        t_obj = mu + Vector((0, 0, -AJ['manos_abajo'])) + lado * (sg * AJ['manos_lado']) \
            + brazo * (AJ['manos_brazo'] if sg < 0 else 0.0)
        polo = h + lado * (sg * 0.4) + Vector((0, 0, -0.3))
        ps.cadena(G, c, ps.p(G, ld + 'ForeArm').lerp(polo, w), ps.p(G, ld + 'Hand').lerp(t_obj, w))
    # Las piernas: la derecha sobre la cabeza, la izquierda sobre el pecho.
    w = suave(f, AJ['piernas'])
    cuello, pecho = ps.p(P, 'Neck'), ps.p(P, 'Spine2')
    hacia_cabeza = horiz(ps.p(P, 'HeadTop_End') - pecho).normalized()
    otro_lado = horiz(cuello - ps.p(G, 'Hips'))
    otro_lado = (otro_lado - hacia_cabeza * otro_lado.dot(hacia_cabeza)).normalized()
    for ld, base, k in (('Right', cuello, 'der'), ('Left', pecho, 'izq')):
        c = 'pierna' + ld[0]
        if w <= 0:
            # La guardia del principio, algo más abierta: en la captura las
            # espinillas atravesaban los muslos del que está de rodillas.
            abre = 1.0 - suave(f, AJ['guardia'])
            if abre > 0:
                fuera = horiz(ps.p(G, ld + 'UpLeg') - ps.p(G, 'Hips')).normalized() * abre
                ps.cadena(G, c, ps.p(G, ld + 'Leg') + fuera * AJ['guardia_rodilla'],
                          ps.p(G, ld + 'Foot') + fuera * AJ['guardia_pie'], directa=True)
            else:
                ps.tal_cual(G, c)
            continue
        sobre = horiz(base) + hacia_cabeza * AJ[k + '_hacia_cabeza']
        rod_obj = sobre - otro_lado * AJ[k + '_atras']
        rod_obj.z = AJ[k + '_rodilla_z']
        pie_obj = horiz(base) + hacia_cabeza * AJ[k + '_pie_hacia_cabeza'] + otro_lado * AJ[k + '_al_otro_lado']
        pie_obj.z = AJ[k + '_tobillo']
        ps.cadena(G, c, ps.p(G, ld + 'Leg').lerp(rod_obj, w), ps.p(G, ld + 'Foot').lerp(pie_obj, w), directa=True)
    # El que pierde palmea en la espinilla izquierda del que gana.
    w = suave(f, AJ['palmea'])
    if w > 0:
        rod, tob = ps.p(G, 'LeftLeg'), ps.p(G, 'LeftFoot')
        # Cada palmada, una onda suave (sube y baja sin esquinas).
        fase = (1 - math.cos(2 * math.pi * (f - AJ['palmea'][1]) / AJ['palmea_cada'])) / 2 \
            if f >= AJ['palmea'][1] else 0.0
        t_obj = rod.lerp(tob, AJ['palmea_en']) + ARRIBA * (0.07 + AJ['palmea_alto'] * fase)
        h = ps.p(P, 'RightArm')
        # El codo, hacia arriba y hacia fuera: un polo lejos del eje hombro-mano
        # (cerca del eje, el codo saltaría de un lado al otro).
        polo = (h + t_obj) / 2 + ARRIBA * 0.35 + horiz(h - ps.p(P, 'Spine2')).normalized() * 0.15
        # El brazo resuelto del todo con ese polo, y de lo que traía a eso se pasa
        # poco a poco (mezclar el polo a medias es lo que hacía saltar el codo).
        k_ik, t_ik = dos_huesos(h, t_obj, LARGO[(P.name, 'RightArm')], LARGO[(P.name, 'RightForeArm')], polo)
        ps.cadena(P, 'brazoR', ps.p(P, 'RightForeArm').lerp(k_ik, w), ps.p(P, 'RightHand').lerp(t_ik, w), directa=True)
    else:
        ps.tal_cual(P, 'brazoR')
    # Las piernas del que pierde, dobladas: las rodillas arriba y las plantas en
    # la lona (como en el vídeo), no tiradas rectas.
    w = suave(f, AJ['pierde_rodillas'])
    for lado, c in (('Left', 'piernaL'), ('Right', 'piernaR')):
        if w <= 0:
            ps.tal_cual(P, c)
            continue
        cad, rod, pie = ps.p(P, lado + 'UpLeg'), ps.p(P, lado + 'Leg'), ps.p(P, lado + 'Foot')
        hacia = horiz(pie - cad).normalized()
        fuera = horiz(cad - ps.p(P, 'Hips')).normalized()
        pie_obj = cad + hacia * AJ['pierde_pie_lejos'] + fuera * AJ['pierde_abre']
        pie_obj.z = AJ['pierde_tobillo']
        rod_obj = cad + hacia * (AJ['pierde_pie_lejos'] * 0.5) + fuera * (AJ['pierde_abre'] * 1.4)
        rod_obj.z = AJ['pierde_rodilla_z']
        ps.cadena(P, c, rod.lerp(rod_obj, w), pie.lerp(pie_obj, w), directa=True)
    return ps


def poner(ps, actualizar=True):
    """La pose en los esqueletos (para que las mallas la sigan)."""
    for r in RIGS:
        inv = r.matrix_world.inverted()
        arm_m = {n: inv @ ps.m[r.name][n] for n in ORDEN[r.name]}
        for n in CLAVES[r.name]:
            pb = r.pose.bones[n]
            if pb.parent:
                rel = pb.parent.bone.matrix_local.inverted() @ pb.bone.matrix_local
                base = rel.inverted() @ arm_m[pb.parent.name].inverted() @ arm_m[n]
            else:
                base = pb.bone.matrix_local.inverted() @ arm_m[n]
            loc, q, _ = base.decompose()
            pb.rotation_quaternion = q
            if not pb.parent:
                pb.location = loc
    if actualizar:
        bpy.context.view_layer.update()


# ── 4. Los choques ──
DIRS = [Vector((0, 0, 1)), Vector((0.8, 0.6, 0)), Vector((-0.6, 0.8, -0.1)).normalized()]
SALIDAS = [Vector(v) for v in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]


def salida(arbol, v, nor, d, pref=None):
    """Por dónde sale antes el punto [v] (que está dentro): el rayo más corto
    entre seis direcciones y la normal de la cara más cercana. Con [pref], esa
    dirección cuenta como un 40 % más corta."""
    mejor, puntos, largo = nor, d, d
    for u in SALIDAS:
        loc, _, _, dist = arbol.ray_cast(v, u, 0.6)
        if loc is None:
            continue
        k = dist * (0.6 if pref is not None and u.dot(pref) > 0.99 else 1.0)
        if k < puntos:
            mejor, puntos, largo = u, k, dist
    return mejor * (largo + AJ['holgura'])


HIJO = {'UpLeg': 'Leg', 'Leg': 'Foot', 'Arm': 'ForeArm', 'ForeArm': 'Hand'}


def segmento(ps, r, g):
    """El hueso [g] de [r] como segmento (de su cabeza a la de su hijo), o None."""
    for lado in ('Left', 'Right'):
        if g.startswith(lado) and g[len(lado):] in HIJO:
            return ps.p(r, g), ps.p(r, lado + HIJO[g[len(lado):]])
    return None


def entre_segmentos(a0, a1, b0, b1):
    """Los puntos más cercanos de dos segmentos."""
    u, v, w = a1 - a0, b1 - b0, a0 - b0
    aa, bb, cc, dd, ee = u.dot(u), u.dot(v), v.dot(v), u.dot(w), v.dot(w)
    den = aa * cc - bb * bb
    s = 0.0 if den < 1e-9 else max(0.0, min(1.0, (bb * ee - cc * dd) / den))
    t = max(0.0, min(1.0, (bb * s + ee) / cc)) if cc > 1e-9 else 0.0
    s = max(0.0, min(1.0, (bb * t - dd) / aa)) if aa > 1e-9 else 0.0
    return a0 + u * s, b0 + v * t


def dentro(arbol, p):
    """Por paridad: un punto está dentro si los rayos cruzan la malla un número
    impar de veces (dos de tres rayos; el cuerpo tiene algún agujero)."""
    impares = 0
    for d in DIRS:
        n, q = 0, p
        for _ in range(16):
            loc, nor, idx, dist = arbol.ray_cast(q, d, 3.0)
            if loc is None:
                break
            n += 1
            q = loc + d * 1e-4
        impares += n % 2
    return impares >= 2


def movible(r, c, f):
    """Cuánto se puede apartar una cadena (0-1): el brazo atrapado, ya estirado,
    no (manda el diseño); el tronco y la cabeza nunca."""
    if c is None:
        return 0.0
    if r is P and c == 'brazoL':
        return 1.0 - (1.0 - AJ['brazo_cede']) * suave(f, AJ['brazo'])
    return 1.0


def choques(ps, contar=False):
    """Lo que hay que apartar cada cadena en este fotograma: {(rig, cadena): [codo, punta]}."""
    poner(ps)
    co = {r.name: malla(r) for r in RIGS}
    arboles = {r.name: BVHTree.FromPolygons(co[r.name].tolist(), INFO[r.name]['caras']) for r in RIGS}
    empujes = {}
    peor = 0.0
    hondo = {}

    def empujar(r, c, tramo, p, vec):
        """Para mover el punto [p] de la cadena [vec], cuánto hay que mover el
        codo o la rodilla y la punta: con palanca (cerca del hombro o de la
        cadera hace falta mover mucho la rodilla; pegado a ellos no se puede)."""
        a, b, e = CADENAS[c]
        h, k, t = ps.p(r, a), ps.p(r, b), ps.p(r, e)
        if tramo == 0:
            s = max(0.0, min(1.0, (p - h).dot(k - h) / max(1e-6, (k - h).length_squared)))
            if s < 0.3:
                return False
            pesos = (1.0 / s, 0.0)
        elif tramo == 1:
            s = max(0.0, min(1.0, (p - k).dot(t - k) / max(1e-6, (t - k).length_squared)))
            if r is G and c.startswith('pierna'):
                # El pie se queda clavado en la lona: lo que toca la espinilla lo
                # aparta la rodilla (con palanca desde el pie).
                pesos = (1.0 / (1 - s), 0.0) if s < 0.7 else (0.0, 1.0)
            else:
                q = (1 - s) ** 2 + s ** 2
                pesos = ((1 - s) / q, s / q)
        else:
            pesos = (0.0, 1.0)
        lista = empujes.setdefault((r.name, c), ([], []))
        for i in (0, 1):
            if pesos[i] > 0.05:
                lista[i].append((pesos[i], vec))
        return True

    def cuerpo(vec):
        empujes.setdefault('raiz', ([], []))[1].append((1.0, vec))

    hondo_dep = []
    for x, y in ((P, G), (G, P)):
        ix, iy = INFO[x.name], INFO[y.name]
        arbol = arboles[y.name]
        cx = co[x.name]
        for i in range(0, ix['n'], 2):
            if ix['dedo'][i]:
                continue
            v = Vector(cx[i])
            loc, nor, idx, d = arbol.find_nearest(v, 0.10)
            if loc is None or (v - loc).dot(nor) >= 0:
                continue
            j = iy['cara_v0'][idx]
            if iy['dedo'][j] or not dentro(arbol, v):
                continue  # los dedos van dentro del guante: un agarre, no un choque
            if contar:
                k = '%s>%s' % (ix['grupo'][i], iy['grupo'][j])
                hondo[k] = max(hondo.get(k, 0.0), d)
            peor = max(peor, d)
            ca, cb = ix['cadena'][i], iy['cadena'][j]
            ma, mb = movible(x, ca, ps.f), movible(y, cb, ps.f)
            # Las piernas del que gana pasan por encima del otro: se apartan hacia
            # arriba (y si es el otro el que se mete en ellas, ellas suben igual).
            pierna_x = x is G and ca and ca.startswith('pierna')
            pierna_y = y is G and cb and cb.startswith('pierna')
            # La mano que palmea se aparta ella: si empujara la pierna, la
            # perseguiría y la iría subiendo.
            if x is P and ca == 'brazoR' and pierna_y:
                mb = 0.0
            if y is P and cb == 'brazoR' and pierna_x:
                ma = 0.0
            # Arriba, el muslo; la espinilla y el pie salen por donde antes salgan
            # (si no, el pie se queda en el aire en vez de bajar al otro lado).
            pref = ARRIBA if pierna_x and ix['tramo'][i] == 0 else None
            vec = salida(arbol, v, nor, d, pref)
            # Dos extremidades: se separan por la línea que une sus huesos (si
            # cada punto saliera por su lado más corto, al rodear una pierna a
            # la otra los empujes se anularían).
            sa, sb = segmento(ps, x, ix['grupo'][i]), segmento(ps, y, iy['grupo'][j])
            if sa and sb and pref is None:
                qa, qb = entre_segmentos(sa[0], sa[1], sb[0], sb[1])
                if (qa - qb).length > 0.01:
                    vec = (qa - qb).normalized() * (d + AJ['holgura'])
            hecho = False
            if pierna_y and not pierna_x and ma <= 0:
                hecho = True  # ya lo cuenta la pierna desde su lado
            elif ma + mb > 0:
                if ma > 0:
                    hecho = empujar(x, ca, ix['tramo'][i], v, vec * (ma / (ma + mb)))
                if mb > 0:
                    hecho = empujar(y, cb, iy['tramo'][j], loc, -vec * (mb / (ma + mb))) or hecho
            if contar and DEPURAR == ps.f and d > 0.03 and len(hondo_dep) < 14:
                hondo_dep.append(1)
                print('DEP f%d %s %s>%s d=%.3f z=%.2f vec=(%.2f %.2f %.2f) ma=%.2f mb=%.2f tramos=%d,%d hecho=%s' % (
                    ps.f, 'P>G' if x is P else 'G>P', ix['grupo'][i], iy['grupo'][j], d, v.z, *vec, ma, mb,
                    ix['tramo'][i], iy['tramo'][j], hecho), flush=True)
            if not hecho:
                # Tronco contra tronco (o pegado a la cadera): se aparta el que pierde.
                cuerpo(vec if x is P else -vec)
    # La lona: nada por debajo.
    for r in RIGS:
        info = INFO[r.name]
        zs = co[r.name][:, 2]
        for i in np.nonzero(zs < 0.0)[0][::2]:
            c = info['cadena'][i]
            if c is None or movible(r, c, ps.f) <= 0:
                continue
            empujar(r, c, info['tramo'][i], Vector(co[r.name][i]), Vector((0, 0, -float(zs[i]) + AJ['holgura'])))
    res = {}
    if 'raiz' in empujes:
        lista = empujes.pop('raiz')[1]
        suma = sum((v * w for w, v in lista), Vector())
        if suma.length > 1e-9:
            dirc = suma.normalized()
            res['raiz'] = dirc * max(0.0, max(w * v.dot(dirc) for w, v in lista))
    for k, listas in empujes.items():
        out = []
        for lista in listas:
            suma = sum((v * w for w, v in lista), Vector())
            if suma.length < 1e-9:
                out.append(Vector())
                continue
            dirc = suma.normalized()
            out.append(dirc * max(0.0, max(w * v.dot(dirc) for w, v in lista)))
        res[k] = out
    return res, peor, hondo


def alisar(serie):
    """Una serie de vectores por fotograma: primero lo más grande de los
    vecinos (para no quedarse corto) y luego suave."""
    gordo = {}
    for f in serie:
        gordo[f] = max((serie[g] for g in range(f - 2, f + 3) if g in serie), key=lambda v: v.length)
    pesos = {-3: 0.05, -2: 0.12, -1: 0.2, 0: 0.26, 1: 0.2, 2: 0.12, 3: 0.05}
    out = {}
    for f in serie:
        acc, tot = Vector(), 0.0
        for d, w in pesos.items():
            if f + d in gordo:
                acc += gordo[f + d] * w
                tot += w
        out[f] = acc / tot
    return out


for vuelta in range(AJ['vueltas']):
    delta = {k: {f: [Vector(), Vector()] for f in FS} for k in OFF}
    delta_raiz = {f: Vector() for f in FS}
    peores = []
    for f in FS:
        res, peor, _ = choques(pose_de(f))
        peores.append(peor)
        for k, par in res.items():
            if k == 'raiz':
                delta_raiz[f] = par
            else:
                delta[k][f] = par
    for k in OFF:
        for i in (0, 1):
            lisa = alisar({f: delta[k][f][i] for f in FS})
            for f in FS:
                o = OFF[k][f][i] + lisa[f] * 0.9
                if o.length > AJ['tope']:
                    o = o.normalized() * AJ['tope']
                OFF[k][f][i] = o
    lisa = alisar(delta_raiz)
    for f in FS:
        # Una vez cerrada la llave están pegados a propósito: el cuerpo ya no se aparta.
        o = RAIZ[f] + lisa[f] * 0.7 * (1.0 - (1.0 - AJ['raiz_cerrada']) * suave(f, AJ['acercar_en']))
        o.z = max(0.0, o.z)  # hacia arriba sí (lo deja la lona); hundirse, no
        if o.length > AJ['tope_cuerpo']:
            o = o.normalized() * AJ['tope_cuerpo']
        RAIZ[f] = o
    print('VUELTA %d  peor %.3f  media %.4f  (%.0f s)' % (vuelta, max(peores), sum(peores) / len(peores),
                                                        time.time() - T0), flush=True)

# Lo que queda, para saberlo.
quedan = []
for f in FS:
    _, peor, hondo = choques(pose_de(f), contar=True)
    quedan.append(peor)
    if peor > 0.015:
        top = sorted(hondo.items(), key=lambda kv: -kv[1])[:3]
        print('QUEDA f%d %.3f %s' % (f, peor, ', '.join('%s %.3f' % kv for kv in top)), flush=True)
print('QUEDA_PEOR %.3f  fotogramas con más de 1,5 cm: %d de %d' % (
    max(quedan), sum(q > 0.015 for q in quedan), len(FS)), flush=True)

def ver(v):
    return '(%.2f %.2f %.2f)' % tuple(v)


for f in (FS[-1], 60):
    if f not in FS:
        continue
    ps = pose_de(f)
    print('VER f%d  G: cadera %s rodD %s pieD %s rodI %s pieI %s | P: cuello %s cabeza %s coronilla %s pecho %s' % (
        f, ver(ps.p(G, 'Hips')), ver(ps.p(G, 'RightLeg')), ver(ps.p(G, 'RightFoot')), ver(ps.p(G, 'LeftLeg')),
        ver(ps.p(G, 'LeftFoot')), ver(ps.p(P, 'Neck')), ver(ps.p(P, 'Head')), ver(ps.p(P, 'HeadTop_End')),
        ver(ps.p(P, 'Spine2'))), flush=True)
    for k in ((G.name, 'piernaR'), (G.name, 'piernaL'), (P.name, 'brazoR')):
        print('VER   OFF %s %s rodilla/codo %s punta %s' % (k[0], k[1], ver(OFF[k][f][0]), ver(OFF[k][f][1])), flush=True)

# ── 5. Otra vez a las acciones ──
# Sin volver a evaluar las acciones entre poner y grabar (la pisarían).
for r in RIGS:
    r.animation_data.action = ACC[r.name]
    try:
        r.animation_data.action_slot = ACC[r.name].slots[0]
    except Exception:
        pass
poses = [pose_de(f) for f in FS]
# Las sacudidas: cuánto se sale cada articulación de la línea entre el
# fotograma de antes y el de después (lo que se ve como un tirón).
sac = []
for i in range(1, len(FS) - 1):
    for r in RIGS:
        for n in CLAVES[r.name]:
            a, b, c = (poses[i + d].m[r.name][n].translation for d in (-1, 0, 1))
            sac.append(((b - (a + c) / 2).length, FS[i], n.replace(PRE, ''), r is P and 'pierde' or 'gana'))
sac.sort(reverse=True)
base_sac = []
for i in range(1, len(FS) - 1):
    for r in RIGS:
        for n in CLAVES[r.name]:
            a, b, c = (M0[r.name][FS[i + d]][n].translation for d in (-1, 0, 1))
            base_sac.append(((b - (a + c) / 2).length, FS[i], n.replace(PRE, ''), r is P and 'pierde' or 'gana'))
base_sac.sort(reverse=True)
print('SACUDIDAS_BASE', ', '.join('f%d %s %s %.3f' % (f, q, n, v) for v, f, n, q in base_sac[:6]), flush=True)
for f in range(50, 57):
    if f in FS:
        i = FS.index(f)
        print('VER brazoR f%d mano %s codo %s OFF codo %s mano %s' % (
            f, ver(poses[i].p(P, 'RightHand')), ver(poses[i].p(P, 'RightForeArm')),
            ver(OFF[(P.name, 'brazoR')][f][0]), ver(OFF[(P.name, 'brazoR')][f][1])), flush=True)
print('SACUDIDAS', ', '.join('f%d %s %s %.3f' % (f, q, n, v) for v, f, n, q in sac[:8]), flush=True)
previo = {}
for f, ps in zip(FS, poses):
    poner(ps, actualizar=False)
    for r in RIGS:
        for n in CLAVES[r.name]:
            pb = r.pose.bones[n]
            q = pb.rotation_quaternion.copy()
            k = (r.name, n)
            if k in previo and previo[k].dot(q) < 0:
                q.negate()
                pb.rotation_quaternion = q
            previo[k] = q
            pb.keyframe_insert('rotation_quaternion', frame=f)
            if not pb.parent:
                pb.keyframe_insert('location', frame=f)
for md, lv in subs:
    md.levels = lv
print('PULIDA en %.0f s' % (time.time() - T0), flush=True)
