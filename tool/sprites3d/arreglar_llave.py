"""Arregla una llave de dos (los dos FBX en el mismo origen) para que nadie
atraviese a nadie:

1. Los fotogramas con un salto suelto (un tirón de un fotograma, como el 36 que
   ya se quitó a mano) se rehacen entre sus vecinos.
2. En los demás, si un cuerpo se mete en el otro, se giran un poco los huesos
   que chocan (cuello, cabeza, tronco, piernas; los brazos no, para no romper
   el agarre), lo mínimo y sin tirones de un fotograma al siguiente.

No toca los FBX: escribe los arreglos en un JSON que `render.py` aplica al
copiar la llave sobre el luchador (`copiar_llave`).

    blender -b --factory-startup -P tool/sprites3d/arreglar_llave.py -- \\
        tool/sprites3d/llaves/armbar_v6_atacante.fbx tool/sprites3d/llaves/armbar_v6_defensor.fbx \\
        --salida tool/sprites3d/llaves/armbar_v6_arreglos.json
"""
import argparse
import json
import math
import os
import sys

import bpy
from mathutils import Euler, Quaternion

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
ap = argparse.ArgumentParser()
ap.add_argument('ataca')
ap.add_argument('recibe')
ap.add_argument('--salida', required=True)
ap.add_argument('--holgura', type=float, default=0.01, help='metros que se dejan entre los dos (capsulas)')
A = ap.parse_args(argv)

P = 'mixamorig1:'
bpy.ops.wm.read_factory_settings(use_empty=True)
arms = []
for r in (A.ataca, A.recibe):
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=os.path.abspath(r))
    arms.append([o for o in bpy.data.objects if o not in antes and o.type == 'ARMATURE'][0])
for a in arms:
    for pb in a.pose.bones:
        pb.rotation_mode = 'QUATERNION'
sc = bpy.context.scene
f0, f1 = (int(round(x)) for x in arms[0].animation_data.action.frame_range)

# El cuerpo en cápsulas (hueso a hueso, con su grosor).
CAP = {'torso': ('Hips', 'Spine2', 0.13), 'pecho': ('Spine2', 'Neck', 0.12), 'cabeza': ('Neck', 'HeadTop_End', 0.10),
       'muslo_L': ('LeftUpLeg', 'LeftLeg', 0.085), 'muslo_R': ('RightUpLeg', 'RightLeg', 0.085),
       'pierna_L': ('LeftLeg', 'LeftFoot', 0.06), 'pierna_R': ('RightLeg', 'RightFoot', 0.06),
       'pie_L': ('LeftFoot', 'LeftToe_End', 0.045), 'pie_R': ('RightFoot', 'RightToe_End', 0.045),
       'brazo_L': ('LeftArm', 'LeftForeArm', 0.05), 'brazo_R': ('RightArm', 'RightForeArm', 0.05),
       'antebrazo_L': ('LeftForeArm', 'LeftHand', 0.04), 'antebrazo_R': ('RightForeArm', 'RightHand', 0.04),
       'mano_L': ('LeftHand', 'LeftHandMiddle1', 0.045), 'mano_R': ('RightHand', 'RightHandMiddle1', 0.045)}
AGARRE = ('mano', 'antebrazo', 'brazo')
# Lo que se puede girar para apartarse, y cuánto como mucho.
MOVIBLES = [(0, n) for n in ('Spine1', 'LeftUpLeg', 'LeftLeg', 'RightUpLeg', 'RightLeg', 'LeftFoot', 'RightFoot')] + \
           [(1, n) for n in ('Spine1', 'Spine2', 'Neck', 'Head', 'LeftUpLeg', 'LeftLeg', 'RightUpLeg', 'RightLeg')]
TOPE = math.radians(28)


def segd(a0, a1, b0, b1):
    best = 9.0
    for i in range(9):
        for p, c0, c1 in ((a0 + (a1 - a0) * (i / 8), b0, b1), (b0 + (b1 - b0) * (i / 8), a0, a1)):
            ab = c1 - c0
            t = max(0.0, min(1.0, (p - c0).dot(ab) / max(ab.dot(ab), 1e-9)))
            best = min(best, (p - (c0 + ab * t)).length)
    return best


def capsulas():
    out = []
    for a in arms:
        d = {}
        for k, (x, y, r) in CAP.items():
            if P + x in a.pose.bones and P + y in a.pose.bones:
                d[k] = (a.matrix_world @ a.pose.bones[P + x].head, a.matrix_world @ a.pose.bones[P + y].head, r)
        out.append(d)
    return out


def choques(margen):
    """Lo que se meten (metros) los dos cuerpos, cápsula a cápsula."""
    c = capsulas()
    res = []
    for ka, (a0, a1, ra) in c[0].items():
        for kb, (b0, b1, rb) in c[1].items():
            if ka.startswith(('mano', 'antebrazo')) and kb.startswith(AGARRE):
                continue
            if kb.startswith(('mano', 'antebrazo')) and ka.startswith(AGARRE):
                continue
            pen = ra + rb + margen - segd(a0, a1, b0, b1)
            if pen > 0:
                res.append((pen, ka, kb))
    return res


def puntos():
    return [[(a.matrix_world @ pb.head).copy() for pb in a.pose.bones] for a in arms]


# ── 1. Los tirones sueltos ──
ps = {}
for f in range(f0, f1 + 1):
    sc.frame_set(f)
    ps[f] = puntos()
salto = {}
for f in range(f0 + 1, f1):
    salto[f] = max((ps[f][i][j] - (ps[f - 1][i][j] + ps[f + 1][i][j]) / 2).length
                   for i in range(2) for j in range(len(ps[f][i])))
# Un tirón de un fotograma también hace raros a sus dos vecinos (la mitad):
# cuenta el pico, si destaca de lo que hay dos fotogramas a cada lado.
tirones = []
for f, s_ in salto.items():
    vec = [salto.get(f + d, 0.0) for d in (-1, 1)]
    lejos = [salto[f + d] for d in (-3, -2, 2, 3) if f + d in salto]
    if s_ >= max(vec) and s_ > 0.05 and s_ > 2.5 * (sum(lejos) / max(1, len(lejos))):
        tirones.append(f)
print('SALTOS', {f: round(v, 3) for f, v in salto.items()}, flush=True)
print('TIRONES', tirones, flush=True)
if os.environ.get('SOLO_TIRONES'):
    sys.exit(0)

# ── 2. Apartar lo que se mete ──
NOMBRES = [os.path.splitext(os.path.basename(r))[0] for r in (A.ataca, A.recibe)]
arreglos = {NOMBRES[0]: {}, NOMBRES[1]: {}}
corr = {k: (0.0, 0.0, 0.0) for k in MOVIBLES}


def aplicar(base, c):
    for (i, n), (x, y, z) in c.items():
        pb = arms[i].pose.bones.get(P + n)
        if pb is not None:
            pb.rotation_quaternion = base[(i, n)] @ Euler((x, y, z)).to_quaternion()
    bpy.context.view_layer.update()


def coste(base, c, antes):
    aplicar(base, c)
    pen = sum(p * p for p, _, _ in choques(A.holgura))
    reg = sum(x * x + y * y + z * z for x, y, z in c.values())
    suave = sum((a - b) ** 2 for k in c for a, b in zip(c[k], antes[k]))
    return pen * 400 + reg * 0.02 + suave * 0.2, pen


for f in range(f0, f1 + 1):
    if f in tirones:
        continue
    sc.frame_set(f)
    base = {(i, n): arms[i].pose.bones[P + n].rotation_quaternion.copy() for (i, n) in MOVIBLES
            if P + n in arms[i].pose.bones}
    antes = dict(corr)
    # Empieza donde quedó el anterior, pero que vuelva a cero si ya no choca.
    c = {k: tuple(v * 0.85 for v in corr[k]) for k in corr}
    val, pen = coste(base, c, antes)
    for paso in (0.12, 0.06, 0.03, 0.015):
        mejora = True
        vueltas = 0
        while mejora and vueltas < 6:
            mejora = False
            vueltas += 1
            for k in MOVIBLES:
                if k not in base:
                    continue
                for eje in range(3):
                    for sg in (1, -1):
                        v = list(c[k])
                        v[eje] += sg * paso
                        if math.sqrt(sum(x * x for x in v)) > TOPE:
                            continue
                        c2 = dict(c)
                        c2[k] = tuple(v)
                        v2, p2 = coste(base, c2, antes)
                        if v2 < val - 1e-9:
                            c, val, pen = c2, v2, p2
                            mejora = True
                            break
    corr = c
    aplicar(base, c)
    quedan = choques(0.0)
    peor = max([p for p, _, _ in quedan], default=0.0)
    for (i, n), v in c.items():
        if max(abs(x) for x in v) > 1e-4:
            q = Euler(v).to_quaternion()
            arreglos[NOMBRES[i]].setdefault(str(f), {})[n] = [round(x, 5) for x in q]
    print('F', f, 'se mete %.3f' % peor, flush=True)

json.dump({'tirones': tirones, **arreglos}, open(A.salida, 'w', encoding='utf-8'), indent=1)
print('FIN', flush=True)
