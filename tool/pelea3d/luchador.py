"""Los luchadores 3D de la pelea en tiempo real: un cuerpo de MPFB (MakeHuman,
CC0) con su esqueleto, guantes, calzona y la biblioteca de movimientos, exportado
a GLB para Filament (thermion). Todo se genera aquí: no hay nada hecho a mano.

  blender -b -P tool/pelea3d/luchador.py -- --salida assets/pelea3d/ [--solo id] [--foto]

Cada movimiento es una acción del GLB con su nombre (guardia, jab, cruzado...),
pensada para encadenarse con un fundido corto desde la guardia.
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Matrix, Vector

from bl_ext.user_default.mpfb.services.humanservice import HumanService
from bl_ext.user_default.mpfb.services.targetservice import TargetService

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
SALIDA = Path(argv[argv.index('--salida') + 1]) if '--salida' in argv else Path('assets/pelea3d')
SOLO = argv[argv.index('--solo') + 1] if '--solo' in argv else None


def srgb(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)


def mat(nombre, color, rug=0.5, metal=0.0, sss=0.0, coat=0.0):
    m = bpy.data.materials.new(nombre)
    m.use_nodes = True
    p = m.node_tree.nodes['Principled BSDF']
    p.inputs['Base Color'].default_value = (*srgb(color), 1)
    p.inputs['Roughness'].default_value = rug
    p.inputs['Metallic'].default_value = metal
    if sss:
        p.inputs['Subsurface Weight'].default_value = sss
    if coat:
        p.inputs['Coat Weight'].default_value = coat
    return m


# ── LOS ASPECTOS ────────────────────────────────────────────────────────────
# piel, pelo, calzona (fondo, franja, estilo), raza, cuerpo (músculo, peso, altura)
ASPECTOS = {
    'a': dict(piel='#c58c64', pelo='#1c130d', calzona=('#111111', '#c8102e', 'franja'), raza=(0.05, 0.0, 0.95), cuerpo=(0.95, 0.6, 0.55)),
    'b': dict(piel='#6b452e', pelo='#0d0a08', calzona=('#0d2a6b', '#e8e8e8', 'cinta'), raza=(0.85, 0.0, 0.15), cuerpo=(0.9, 0.65, 0.6)),
    'c': dict(piel='#e0b394', pelo='#5a3a1e', calzona=('#e9e6df', '#151515', 'lados'), raza=(0.0, 0.05, 0.95), cuerpo=(0.85, 0.5, 0.5)),
    'd': dict(piel='#a8754f', pelo='#120c08', calzona=('#0f5c2e', '#f2c230', 'franja'), raza=(0.3, 0.0, 0.7), cuerpo=(1.0, 0.75, 0.45)),
    'e': dict(piel='#d9a882', pelo='#0b0b0b', calzona=('#7a0c0c', '#111111', 'lados'), raza=(0.0, 0.85, 0.15), cuerpo=(0.8, 0.45, 0.4)),
    'f': dict(piel='#8a5a3b', pelo='#0b0806', calzona=('#151515', '#f2c230', 'cinta'), raza=(0.6, 0.0, 0.4), cuerpo=(1.0, 0.8, 0.65)),
}


def cuerpo(nombre, a):
    macro = TargetService.get_default_macro_info_dict()
    musculo, peso, alto = a['cuerpo']
    macro.update(gender=1.0, age=0.45, muscle=musculo, weight=peso, height=alto, proportions=0.9)
    af, asi, cau = a['raza']
    macro['race'] = {'african': af, 'asian': asi, 'caucasian': cau}
    obj = HumanService.create_human(macro_detail_dict=macro)
    obj.name = nombre
    arm = HumanService.add_builtin_rig(obj, 'game_engine')
    arm.name = nombre + '_esqueleto'
    # Hornear las formas y quitar los ayudantes: una malla simple para el móvil.
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)
    if obj.data.shape_keys:
        bpy.ops.object.shape_key_remove(all=True, apply_mix=True)
    for m in list(obj.modifiers):
        if m.type == 'MASK':
            bpy.ops.object.modifier_apply(modifier=m.name)
    materiales(obj, a)
    return obj, arm


def materiales(obj, a):
    fondo, franja, estilo = a['calzona']
    me = obj.data
    for m in (mat('piel', a['piel'], rug=0.48, sss=0.1, coat=0.2), mat('calzona', fondo, rug=0.6),
              mat('franja', franja, rug=0.5), mat('pelo', a['pelo'], rug=0.75), mat('ojo', '#1a120c', rug=0.1),
              mat('guante', '#121212', rug=0.38, coat=0.4)):
        me.materials.append(m)
    grupos = {g.index: g.name for g in obj.vertex_groups}
    peso = [{grupos[g.group]: g.weight for g in v.groups} for v in me.vertices]
    zs = [v.co.z for v in me.vertices]
    alto = max(zs)
    cadera = 0.53 * alto
    nuca = min(v.co.y for v in me.vertices if v.co.z > alto - 0.25)
    for f in me.polygons:
        c = f.center
        ws = [peso[i] for i in f.vertices]

        def w(*n):
            return sum(sum(d.get(x, 0) for x in n) for d in ws) / len(ws)
        dedos = sum(w(f'{d}_0{k}_{s}') for d in ('index', 'middle', 'ring', 'pinky', 'thumb') for k in (1, 2, 3) for s in 'lr')
        if dedos + w('hand_l', 'hand_r') > 0.45:
            f.material_index = 5
        elif cadera - 0.25 < c.z < cadera + 0.07 and abs(c.x) < 0.3:
            # Los estilos de calzona: franja en la cintura, cinta en la pernera o lados.
            if estilo == 'franja':
                f.material_index = 2 if c.z > cadera + 0.035 else 1
            elif estilo == 'cinta':
                f.material_index = 2 if c.z < cadera - 0.215 or c.z > cadera + 0.045 else 1
            else:
                f.material_index = 2 if abs(c.x) > 0.1 and abs(c.x) < 0.3 and abs(c.y - 0.0) < 0.035 + 0.06 * (abs(c.x) > 0.15) else 1
        elif c.z > alto - 0.085 and c.y > nuca + 0.04:
            f.material_index = 3
    for p in me.polygons:
        p.use_smooth = True


def guantes(arm, nombre):
    """El guante de MMA: el relleno de los nudillos y la muñequera, pegados a la mano."""
    negro = mat('guante', '#141414', rug=0.35, coat=0.4)
    cierre = mat('cierre', '#7a1010', rug=0.5)
    for s in 'lr':
        hb = arm.data.bones[f'hand_{s}']
        cabeza = arm.matrix_world @ hb.head_local
        cola = arm.matrix_world @ hb.tail_local
        eje = (cola - cabeza).normalized()
        largo = (cola - cabeza).length
        piezas = []
        bpy.ops.mesh.primitive_cylinder_add(vertices=14, radius=0.034, depth=0.045, location=cabeza + eje * 0.01)
        mu = bpy.context.object
        mu.rotation_euler = eje.to_track_quat('Z', 'Y').to_euler()
        mu.data.materials.append(cierre)
        piezas.append(mu)
        for p in piezas:
            for pol in p.data.polygons:
                pol.use_smooth = True
            p.name = f'{nombre}_guante_{s}'
            # Pegado al hueso de la mano, sin moverse de donde está.
            mw = p.matrix_world.copy()
            p.parent = arm
            p.parent_type = 'BONE'
            p.parent_bone = f'hand_{s}'
            bpy.context.view_layer.update()
            p.matrix_world = mw


# ── LAS POSTURAS (direcciones de cada hueso; mira a -Y, arriba +Z, su izquierda +X) ──
ORDEN = ['spine_01', 'spine_02', 'spine_03', 'neck_01', 'head',
         'upperarm_l', 'lowerarm_l', 'hand_l', 'upperarm_r', 'lowerarm_r', 'hand_r',
         'thigh_l', 'calf_l', 'foot_l', 'thigh_r', 'calf_r', 'foot_r']

GUARDIA = {
    'spine_01': (0, -0.08, 1), 'spine_02': (0, -0.12, 1), 'spine_03': (0, -0.15, 1), 'neck_01': (0, -0.2, 1), 'head': (0, -0.05, 1),
    'upperarm_l': (0.18, -0.55, -0.8), 'lowerarm_l': (-0.15, -0.55, 0.82), 'hand_l': (-0.1, -0.5, 0.85),
    'upperarm_r': (-0.22, -0.4, -0.88), 'lowerarm_r': (0.2, -0.45, 0.88), 'hand_r': (0.1, -0.4, 0.9),
    'thigh_l': (0.1, -0.32, -0.94), 'calf_l': (0.06, -0.08, -1), 'thigh_r': (-0.1, 0.28, -0.95), 'calf_r': (-0.06, 0.42, -0.9),
    'foot_l': (0, -1, -0.2), 'foot_r': (0, -1, -0.5),
}


def con(base, **cambios):
    d = dict(base)
    d.update(cambios)
    return d


GUARDIA_BAJA = con(GUARDIA, spine_01=(0, -0.12, 1), spine_03=(0, -0.22, 1), thigh_l=(0.1, -0.4, -0.9), calf_l=(0.06, 0.02, -1),
                   thigh_r=(-0.1, 0.22, -0.97), calf_r=(-0.06, 0.5, -0.86))
JAB = con(GUARDIA, spine_03=(0.05, -0.3, 1), neck_01=(0, -0.25, 1),
          upperarm_l=(-0.12, -1, 0.25), lowerarm_l=(-0.12, -1, 0.18), hand_l=(-0.1, -1, 0.15))
CRUZADO = con(GUARDIA, spine_02=(0, -0.25, 1), spine_03=(0, -0.38, 0.95), neck_01=(0, -0.3, 1), head=(0, -0.15, 1),
              upperarm_r=(0.3, -1, 0.3), lowerarm_r=(0.28, -1, 0.2), hand_r=(0.25, -1, 0.15),
              upperarm_l=(0.3, -0.3, -0.85), lowerarm_l=(-0.25, -0.35, 0.9),
              thigh_r=(-0.08, 0.36, -0.93), calf_r=(-0.04, 0.6, -0.8), foot_r=(0, -0.4, -1))
GANCHO_CARGA = con(GUARDIA, spine_03=(0.25, -0.1, 1), upperarm_l=(0.5, -0.3, -0.7))
GANCHO = con(GUARDIA, spine_02=(-0.15, -0.15, 1), spine_03=(-0.35, -0.2, 1), head=(-0.1, -0.1, 1),
             upperarm_l=(0.85, -0.45, 0.2), lowerarm_l=(-0.95, -0.3, 0.1), hand_l=(-1, -0.2, 0.1))
UPPER = con(GUARDIA, spine_03=(0.1, -0.35, 0.95), upperarm_r=(0.05, -0.55, -0.6), lowerarm_r=(0.1, -0.3, 1), hand_r=(0.1, -0.2, 1),
            thigh_r=(-0.1, 0.2, -0.97), calf_r=(-0.05, 0.35, -0.93))
PATADA_CARGA = con(GUARDIA, spine_02=(0, 0.05, 1), spine_03=(0, 0.15, 1), thigh_r=(-0.25, -0.5, -0.6), calf_r=(-0.2, 0.4, -0.85))
PATADA = con(GUARDIA, spine_01=(0.25, 0.15, 1), spine_02=(0.35, 0.25, 1), spine_03=(0.4, 0.3, 1), head=(0.1, 0.1, 1),
             upperarm_r=(-0.5, 0.6, -0.6), lowerarm_r=(-0.2, -0.2, -0.95),
             thigh_r=(0.25, -0.9, 0.3), calf_r=(0.5, -0.85, 0.2), foot_r=(0.6, -0.8, 0.1),
             thigh_l=(0.05, 0.05, -1), calf_l=(0.03, 0.08, -1))
PATADA_BAJA = con(GUARDIA, spine_03=(0.2, 0.1, 1), thigh_r=(0.35, -0.75, -0.5), calf_r=(0.6, -0.7, -0.4), foot_r=(0.7, -0.6, -0.3),
                  thigh_l=(0.05, 0, -1), calf_l=(0.03, 0.05, -1))
TOCADO = con(GUARDIA, spine_02=(0, 0.12, 1), spine_03=(0, 0.25, 1), neck_01=(0, 0.45, 0.9), head=(0.15, 0.85, 0.5),
             upperarm_l=(0.45, 0.1, -0.88), lowerarm_l=(0.2, -0.5, -0.8), upperarm_r=(-0.45, 0.1, -0.88), lowerarm_r=(-0.2, -0.5, -0.8))
TOCADO_CUERPO = con(GUARDIA, spine_01=(0, -0.35, 0.95), spine_02=(0, -0.5, 0.85), spine_03=(0, -0.55, 0.8), head=(0, -0.2, 1),
                    upperarm_l=(0.2, -0.2, -1), lowerarm_l=(-0.4, -0.6, 0.4), upperarm_r=(-0.2, -0.2, -1), lowerarm_r=(0.4, -0.6, 0.4))
ESQUIVA = con(GUARDIA_BAJA, spine_01=(0.25, -0.1, 1), spine_02=(0.4, -0.2, 1), spine_03=(0.55, -0.25, 0.9), neck_01=(0.3, -0.2, 1))
BLOQUEO = con(GUARDIA, upperarm_l=(0.15, -0.6, -0.55), lowerarm_l=(-0.1, -0.2, 1), hand_l=(-0.05, -0.1, 1),
              upperarm_r=(-0.15, -0.6, -0.55), lowerarm_r=(0.1, -0.2, 1), hand_r=(0.05, -0.1, 1), head=(0, -0.3, 1))
FLOJO = con(TOCADO, spine_03=(0, 0.1, 1), neck_01=(0, 0.3, 1), head=(0.25, 0.6, 0.75),
            upperarm_l=(0.35, 0.1, -0.95), lowerarm_l=(0.1, 0.05, -1), upperarm_r=(-0.35, 0.1, -0.95), lowerarm_r=(-0.1, 0.05, -1),
            thigh_l=(0.1, -0.15, -1), calf_l=(0.05, 0.1, -1), thigh_r=(-0.1, 0.1, -1), calf_r=(-0.05, 0.2, -1))
LONA = con(FLOJO, head=(0.35, 0.3, 0.9), upperarm_l=(0.9, 0.2, 0.3), lowerarm_l=(0.6, -0.2, 0.75),
           upperarm_r=(-0.9, 0.1, -0.1), lowerarm_r=(-0.5, -0.4, 0.2),
           thigh_l=(0.15, -0.25, -1), calf_l=(0.1, 0.1, -1), thigh_r=(-0.05, -0.05, -1), calf_r=(0, 0.05, -1))
VICTORIA = con(GUARDIA, spine_03=(0, 0.05, 1), head=(0, 0.2, 1),
               upperarm_l=(0.55, -0.1, 0.8), lowerarm_l=(0.2, 0, 1), upperarm_r=(-0.55, -0.1, 0.8), lowerarm_r=(-0.2, 0, 1),
               thigh_l=(0.12, -0.1, -1), calf_l=(0.05, 0, -1), thigh_r=(-0.12, 0.05, -1), calf_r=(-0.05, 0.05, -1))
VICTORIA2 = con(VICTORIA, upperarm_l=(0.7, -0.1, 0.65), upperarm_r=(-0.7, -0.1, 0.65), head=(0, 0.35, 1))

# Los movimientos: (nombre, [(fotograma, postura, (caída en grados, altura de la cadera))]).
# Todos empiezan y acaban en guardia salvo los de final.
MOVIMIENTOS = [
    ('guardia', [(0, GUARDIA, None), (12, GUARDIA_BAJA, None), (24, GUARDIA, None)]),
    ('jab', [(0, GUARDIA, None), (4, JAB, None), (6, JAB, None), (12, GUARDIA, None)]),
    ('cruzado', [(0, GUARDIA, None), (5, CRUZADO, None), (7, CRUZADO, None), (15, GUARDIA, None)]),
    ('gancho', [(0, GUARDIA, None), (3, GANCHO_CARGA, None), (7, GANCHO, None), (9, GANCHO, None), (17, GUARDIA, None)]),
    ('uppercut', [(0, GUARDIA, None), (3, GUARDIA_BAJA, None), (7, UPPER, None), (9, UPPER, None), (17, GUARDIA, None)]),
    ('patada', [(0, GUARDIA, None), (5, PATADA_CARGA, None), (10, PATADA, None), (13, PATADA, None), (22, GUARDIA, None)]),
    ('patada_baja', [(0, GUARDIA, None), (4, PATADA_CARGA, None), (8, PATADA_BAJA, None), (10, PATADA_BAJA, None), (18, GUARDIA, None)]),
    ('tocado', [(0, GUARDIA, None), (3, TOCADO, None), (7, TOCADO, None), (18, GUARDIA, None)]),
    ('tocado_cuerpo', [(0, GUARDIA, None), (3, TOCADO_CUERPO, None), (9, TOCADO_CUERPO, None), (20, GUARDIA, None)]),
    ('esquiva', [(0, GUARDIA, None), (4, ESQUIVA, None), (7, ESQUIVA, None), (14, GUARDIA, None)]),
    ('bloqueo', [(0, GUARDIA, None), (3, BLOQUEO, None), (8, BLOQUEO, None), (14, GUARDIA, None)]),
    ('victoria', [(0, VICTORIA, None), (15, VICTORIA2, None), (30, VICTORIA, None)]),
]


# Los huesos que se mueven: solo esos llevan una clave en cada fotograma. Los
# dedos (el puño cerrado) solo en el primero: es lo que más pesa del GLB.
_MUEVEN = set(ORDEN) | {'Root', 'pelvis'}


def clavar(arm, f, primero=False):
    for pb in arm.pose.bones:
        if pb.name in _MUEVEN or primero:
            pb.keyframe_insert('rotation_quaternion', frame=f)
        if pb.name == 'Root':
            pb.keyframe_insert('location', frame=f)


# ── EL ESQUELETO ────────────────────────────────────────────────────────────
# Cada hueso se pone con un marco entero, no con el giro más corto desde donde
# estaba: la dirección del hueso y su bisagra (el codo y la rodilla doblan en
# su plano; la columna, con la izquierda del cuerpo). Con el giro más corto el
# antebrazo daba vueltas sobre sí mismo al pasar de colgar a la guardia.

def _marco(y, h):
    """Una base ortonormal: Y a lo largo del hueso, X hacia la bisagra [h]."""
    y = Vector(y).normalized()
    h = Vector(h)
    x = h - y * h.dot(y)
    if x.length < 1e-6:
        x = Vector((1, 0, 0)) if abs(y.x) < 0.9 else Vector((0, 0, 1))
        x = x - y * x.dot(y)
    x.normalize()
    return Matrix((x, y, x.cross(y))).transposed()


_BISAGRA_REPOSO = {}


def _bisagra_reposo(arm, hueso):
    """La bisagra de cada hueso en la postura de reposo (espacio del esqueleto)."""
    if hueso in _BISAGRA_REPOSO:
        return _BISAGRA_REPOSO[hueso]
    b = arm.data.bones
    def eje(n):
        return (b[n].tail_local - b[n].head_local).normalized()
    if hueso.startswith(('upperarm', 'lowerarm')):
        s = hueso[-1]
        h = eje(f'upperarm_{s}').cross(eje(f'lowerarm_{s}'))
    else:
        # Columna, cabeza, piernas y pies: la izquierda del cuerpo (+X).
        h = Vector((1, 0, 0))
    _BISAGRA_REPOSO[hueso] = h.normalized()
    return _BISAGRA_REPOSO[hueso]


def poner(arm, hueso, d, h, actualizar=True):
    """Pone [hueso] mirando a [d] con su bisagra hacia [h] (espacio del esqueleto)."""
    if actualizar:
        bpy.context.view_layer.update()
    pb = arm.pose.bones[hueso]
    reposo = pb.bone.matrix_local
    yr = (pb.bone.tail_local - pb.bone.head_local).normalized()
    R = _marco(d, h) @ _marco(yr, _bisagra_reposo(arm, hueso)).transposed()
    M = (R @ reposo.to_3x3()).to_4x4()
    M.translation = pb.head
    pb.matrix = M


def girar(arm, hueso, grados):
    """Gira [hueso] sobre su propio eje (la pronación del antebrazo y la mano)."""
    from mathutils import Quaternion
    pb = arm.pose.bones[hueso]
    pb.rotation_mode = 'QUATERNION'
    pb.rotation_quaternion = pb.rotation_quaternion @ Quaternion((0, 1, 0), math.radians(grados))


def _hinge(a, b, respaldo):
    n = Vector(a).normalized().cross(Vector(b).normalized())
    if n.length < 0.08:
        n = Vector(a).normalized().cross(Vector(respaldo))
    return n.normalized()


def poner_brazo(arm, s, d_brazo, d_ante, delante, pronar=True):
    """El brazo [s] ('l' o 'r') con el codo en su plano. [delante]: hacia dónde
    mira el cuerpo, para cuando el brazo va estirado."""
    h = _hinge(d_brazo, d_ante, delante)
    poner(arm, f'upperarm_{s}', d_brazo, h)
    poner(arm, f'lowerarm_{s}', d_ante, h)
    pb = arm.pose.bones[f'hand_{s}']
    pb.rotation_mode = 'QUATERNION'
    pb.rotation_quaternion = (1, 0, 0, 0)
    if pronar:
        # Estirado, el puño gira palma abajo; en la guardia, de canto.
        estirado = max(0.0, Vector(d_brazo).normalized().dot(Vector(d_ante).normalized()))
        g = 70 * estirado ** 2 * (1 if s == 'l' else -1)
        girar(arm, f'lowerarm_{s}', g * 0.5)
        girar(arm, f'hand_{s}', g * 0.5)


def poner_pierna(arm, s, d_muslo, d_gemelo, d_pie, izquierda):
    h = _hinge(d_muslo, d_gemelo, izquierda)
    # La rodilla dobla hacia delante: la bisagra, hacia la izquierda del cuerpo.
    if h.dot(izquierda) < 0:
        h = -h
    poner(arm, f'thigh_{s}', d_muslo, h)
    poner(arm, f'calf_{s}', d_gemelo, h)
    poner(arm, f'foot_{s}', d_pie, h)


def ik(raiz, objetivo, a, b, polo):
    """Dos huesos de [a] y [b] desde [raiz] hasta [objetivo], la articulación
    del medio hacia [polo]. Devuelve las dos direcciones."""
    raiz, objetivo, polo = Vector(raiz), Vector(objetivo), Vector(polo)
    v = objetivo - raiz
    c = max(1e-4, min(v.length, (a + b) * 0.999))
    u = v.normalized()
    w = polo - u * polo.dot(u)
    if w.length < 1e-6:
        w = Vector((0, 0, -1)) - u * (-u.z)
    w.normalize()
    ca = max(-1.0, min(1.0, (a * a + c * c - b * b) / (2 * a * c)))
    medio = raiz + u * (a * ca) + w * (a * math.sqrt(1 - ca * ca))
    return (medio - raiz).normalized(), (raiz + u * c - medio).normalized()


def apuntar(arm, hueso, d):
    """Para las posturas de la biblioteca: la columna con la izquierda del cuerpo."""
    poner(arm, hueso, d, Vector((1, 0, 0)))


def _ejes_del_puno(arm):
    """Para cada falange, el giro (en su espacio) que la cierra hacia la palma."""
    from mathutils import Quaternion
    ejes = {}
    for s in 'lr':
        b = arm.data.bones
        nudillos = (b[f'index_01_{s}'].head_local - b[f'pinky_01_{s}'].head_local).normalized()
        palma = (b[f'hand_{s}'].tail_local - b[f'hand_{s}'].head_local).normalized().cross(nudillos)
        # La palma mira hacia donde están los pulgares respecto al dorso: se elige el signo
        # que lleva la punta del índice hacia el pulgar.
        pulgar = b[f'thumb_02_{s}'].head_local - b[f'index_01_{s}'].head_local
        if palma.dot(pulgar) < 0:
            palma = -palma
        for dedo in ('index', 'middle', 'ring', 'pinky', 'thumb'):
            for k in (1, 2, 3):
                hb = b[f'{dedo}_0{k}_{s}']
                d = (hb.tail_local - hb.head_local).normalized()
                if dedo == 'thumb':
                    # El pulgar se cierra por encima del índice y el corazón.
                    hacia = (b[f'middle_02_{s}'].head_local + palma * 0.02 - b[f'thumb_01_{s}'].head_local).normalized()
                    eje = d.cross(hacia).normalized()
                    angulo = d.angle(hacia) * {1: 0.75, 2: 0.35, 3: 0.3}[k]
                else:
                    hacia = palma
                    eje = d.cross(palma).normalized()
                    angulo = math.radians({1: 85, 2: 95, 3: 70}[k])
                # Que la punta vaya hacia la palma con este signo; si no, el contrario.
                q = Quaternion(eje, angulo)
                if (q @ d).dot(hacia) < d.dot(hacia):
                    q = Quaternion(eje, -angulo)
                local = hb.matrix_local.to_3x3().inverted() @ q.axis
                ejes[f'{dedo}_0{k}_{s}'] = Quaternion(local, q.angle)
    return ejes


_PUNO = {}


def puno(arm):
    if not _PUNO:
        _PUNO.update(_ejes_del_puno(arm))
    for nombre, q in _PUNO.items():
        pb = arm.pose.bones[nombre]
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = q


def postura(arm, p, caida, f):
    for pb in arm.pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
    bpy.context.view_layer.update()
    giro = Matrix.Identity(3)
    if caida:
        ang, alto = caida
        raiz = arm.pose.bones['Root']
        giro = Matrix.Rotation(math.radians(ang), 3, 'X')
        raiz.matrix = Matrix.Translation((0, 0, alto)) @ giro.to_4x4() @ raiz.bone.matrix_local
    izq, delante = giro @ Vector((1, 0, 0)), giro @ Vector((0, -1, 0))
    for h in ('spine_01', 'spine_02', 'spine_03', 'neck_01', 'head'):
        if h in p:
            poner(arm, h, giro @ Vector(p[h]), izq)
    for s in 'lr':
        poner_brazo(arm, s, giro @ Vector(p[f'upperarm_{s}']), giro @ Vector(p[f'lowerarm_{s}']), delante)
        pie = p.get(f'foot_{s}', (0, -1, -0.3))
        poner_pierna(arm, s, giro @ Vector(p[f'thigh_{s}']), giro @ Vector(p[f'calf_{s}']), giro @ Vector(pie), izq)
    puno(arm)
    clavar(arm, f, primero=f == 1)


def movimientos(arm):
    arm.animation_data_create()
    for nombre, claves in MOVIMIENTOS:
        accion = bpy.data.actions.new(nombre)
        accion.use_fake_user = True
        arm.animation_data.action = accion
        for f, p, caida in claves:
            postura(arm, p, caida, f + 1)
        pista = arm.animation_data.nla_tracks.new()
        pista.name = nombre
        pista.strips.new(nombre, 1, accion)
        pista.mute = True
        arm.animation_data.action = None
    # Los nocauts, con física: de espaldas, de cara (al hígado) y de lado.
    ko_de_trapo(arm, 'ko', (0, 1, 0))
    ko_de_trapo(arm, 'ko_frente', (0, -0.6, 0), sube=-0.6, fuerza=0.8, rodillas=1.4)
    ko_de_trapo(arm, 'ko_lado', (0.8, 0.5, 0), sube=0.1, fuerza=1.8)


# ── LOS GUIONES DEL RESUMEN, EN 3D ─────────────────────────────────────────
# `guiones.json` sale de `test/guiones_3d_test.dart` (EXPORTAR_3D=1): las mismas
# posturas de perfil que el resumen dibujado. Aquí cada una se vuelve una
# postura 3D: el plano del dibujo es el plano X-Z del mundo (X a la derecha,
# Z arriba) y la cámara mira desde -Y. Los dos luchadores van en el origen: la
# animación lleva dónde está cada uno (la raíz se mueve y gira).
GUIONES = Path(__file__).with_name('guiones.json')
PASO = 2  # Un fotograma clave de cada dos (a 30 fps): la mitad de peso.


def _dir(a, mira, arriba, lado=0.0, giro=90.0):
    """Una dirección del dibujo (ángulo desde arriba o desde abajo) en 3D, con
    un poco de [lado] hacia la izquierda del luchador."""
    x = math.sin(math.radians(a)) * mira
    z = math.cos(math.radians(a)) * (1 if arriba else -1)
    # La izquierda del luchador: mirando a +X (mira 1) es +Y; mirando a -X, -Y.
    iz = Vector((0, 1 if mira >= 0 else -1, 0))
    return (Vector((x, 0, z)) + iz * lado).normalized()


def _largo(arm, n):
    return arm.data.bones[n].length


def _postura_3d(arm, p, escala, cadera0):
    """Pone el esqueleto en la postura [p] del dibujo (de quien actúa o recibe).

    El dibujo es plano: aquí se le da fondo. Las manos van delante de la cara
    en la guardia y a los lados cuando cuelgan; los codos, hacia fuera y abajo;
    los pies, separados lo de una guardia. Brazos y piernas se resuelven con dos
    huesos (IK) para que la mano y el pie lleguen a su sitio sin atravesar el
    cuerpo."""
    for pb in arm.pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
    bpy.context.view_layer.update()
    mira = max(-1.0, min(1.0, p['mira']))
    giro = math.radians(90 * mira) if abs(mira) > 0.02 else 0.0
    R = Matrix.Rotation(giro, 4, 'Z')
    destino = Vector((p['x'] * escala, 0, p['y'] * escala))
    t = destino - (R @ cadera0)
    raiz = arm.pose.bones['Root']
    raiz.matrix = Matrix.Translation(t) @ R @ raiz.bone.matrix_local
    izq = (R @ Vector((1, 0, 0, 0))).xyz.normalized()
    delante = (R @ Vector((0, -1, 0, 0))).xyz.normalized()
    sgn = 1 if mira >= 0 else -1
    tronco = p['tronco']
    # La cadera va con el tronco: tumbado, la pelvis también se tumba (antes se
    # quedaba de pie y el cuerpo se rompía por la cintura en el suelo).
    up_cadera = _dir(tronco * 0.7, sgn, True)
    q = Vector((0, 0, 1)).rotation_difference(up_cadera)
    pel = arm.pose.bones['pelvis']
    y_pel = (R.to_3x3() @ (pel.bone.tail_local - pel.bone.head_local)).normalized()
    poner(arm, 'pelvis', q @ y_pel, q @ izq)
    for h, ang in (('spine_01', tronco * 0.6), ('spine_02', tronco * 0.85), ('spine_03', tronco),
                   ('neck_01', tronco + p['cabeza'] * 0.5), ('head', tronco + p['cabeza'])):
        poner(arm, h, _dir(ang, sgn, True), izq)
    bpy.context.view_layer.update()
    medio = destino.dot(izq)
    # El marco del cuerpo, no el del mundo: tumbado, "delante" es hacia arriba.
    arriba_c = _dir(tronco, sgn, True)
    delante = _dir(tronco + 90, sgn, True)
    abajo = -arriba_c
    for s, lado, hb, cb, mb, rb in (('l', 1, 'hD', 'cD', 'mD', 'rD'), ('r', -1, 'hT', 'cT', 'mT', 'rT')):
        # El brazo.
        hombro = arm.pose.bones[f'upperarm_{s}'].head.copy()
        a, b = _largo(arm, f'upperarm_{s}'), _largo(arm, f'lowerarm_{s}')
        mano = hombro + _dir(p[hb], sgn, False) * a + _dir(p[cb], sgn, False) * b
        alto = (mano - hombro).dot(arriba_c)
        lat = 0.09 + (0.24 - 0.09) * max(0.0, min(1.0, (-alto - 0.15) / 0.3))
        adelante = max(0.0, min(1.0, ((mano - hombro).dot(delante) - 0.2) / 0.25))
        lat = lat * (1 - adelante) + 0.03 * adelante
        mano += izq * (medio + lado * lat - mano.dot(izq))
        polo = izq * lado * 0.8 + abajo * 0.8 - delante * 0.2
        d1, d2 = ik(hombro, mano, a, b, polo)
        poner_brazo(arm, s, d1, d2, delante)
        # La pierna.
        cadera = arm.pose.bones[f'thigh_{s}'].head.copy()
        a, b = _largo(arm, f'thigh_{s}'), _largo(arm, f'calf_{s}')
        pie = cadera + _dir(p[mb], sgn, False) * a + _dir(p[rb], sgn, False) * b
        # En pie, separados lo de una guardia. De rodillas (montada, guardia de
        # arriba) las rodillas se abren a los lados del otro; tumbado, las
        # piernas abiertas para que quepa el de arriba.
        if p['y'] < 0.16:
            ancho = 0.24
        elif p['y'] < 0.34:
            ancho = 0.32
        else:
            ancho = 0.13
        pie += izq * (medio + lado * ancho - pie.dot(izq))
        d1, d2 = ik(cadera, pie, a, b, delante + izq * lado * (0.25 if ancho < 0.2 else 0.9))
        poner_pierna(arm, s, d1, d2, _dir(p[rb] + 90, sgn, False), izq)
    puno(arm)


# ── LA FÍSICA DE LAS CAÍDAS ────────────────────────────────────────────────
# Un nocaut no se dibuja: se suelta el cuerpo. Desde el golpe, el que cae es un
# muñeco de trapo (partículas con sus distancias, gravedad, lona con roce) que
# sale con la velocidad que llevaba más el empujón del golpe. Lo que dibuja el
# muñeco se vuelve otra vez huesos.

_PUNTOS = [
    ('P', 'pelvis', 'head', 0.10), ('C', 'spine_03', 'head', 0.11), ('N', 'neck_01', 'head', 0.07),
    ('H0', 'head', 'head', 0.08), ('Hd', 'head', 'tail', 0.09),
    ('shl', 'upperarm_l', 'head', 0.06), ('ell', 'lowerarm_l', 'head', 0.045), ('wrl', 'hand_l', 'head', 0.045),
    ('shr', 'upperarm_r', 'head', 0.06), ('elr', 'lowerarm_r', 'head', 0.045), ('wrr', 'hand_r', 'head', 0.045),
    ('hil', 'thigh_l', 'head', 0.08), ('knl', 'calf_l', 'head', 0.05), ('anl', 'foot_l', 'head', 0.045), ('tol', 'foot_l', 'tail', 0.025),
    ('hir', 'thigh_r', 'head', 0.08), ('knr', 'calf_r', 'head', 0.05), ('anr', 'foot_r', 'head', 0.045), ('tor', 'foot_r', 'tail', 0.025),
]
_RADIO = {n: r for n, _, _, r in _PUNTOS}
_RIGIDOS = [
    # La parte de abajo del tronco y la de arriba, unidas en C.
    ('P', 'hil'), ('P', 'hir'), ('hil', 'hir'), ('P', 'C'), ('C', 'hil'), ('C', 'hir'),
    ('C', 'N'), ('C', 'shl'), ('C', 'shr'), ('N', 'shl'), ('N', 'shr'), ('shl', 'shr'),
    ('N', 'H0'), ('H0', 'Hd'),
    ('shl', 'ell'), ('ell', 'wrl'), ('shr', 'elr'), ('elr', 'wrr'),
    ('hil', 'knl'), ('knl', 'anl'), ('anl', 'tol'), ('hir', 'knr'), ('knr', 'anr'), ('anr', 'tor'),
]
# Lo que no se puede doblar del todo: (a, b, mínimo y máximo, en partes de lo que mide en reposo).
_LIMITES = [
    ('P', 'N', 0.96, 1.01), ('N', 'Hd', 0.8, 1.0), ('H0', 'shl', 0.85, 1.25), ('H0', 'shr', 0.85, 1.25),
    ('hil', 'anl', 0.45, 1.0), ('hir', 'anr', 0.45, 1.0), ('knl', 'tol', 0.85, 1.08), ('knr', 'tor', 0.85, 1.08),
    ('shl', 'wrl', 0.3, 1.0), ('shr', 'wrr', 0.3, 1.0), ('hil', 'shr', 0.95, 1.04), ('hir', 'shl', 0.95, 1.04),
    ('hil', 'shl', 0.93, 1.03), ('hir', 'shr', 0.93, 1.03),
    ('hil', 'knr', 0.25, 9), ('hir', 'knl', 0.25, 9),
]


def _puntos(arm):
    bpy.context.view_layer.update()
    out = {}
    for n, hueso, donde, _ in _PUNTOS:
        pb = arm.pose.bones[hueso]
        out[n] = (pb.head if donde == 'head' else pb.tail).copy()
    return out


class Trapo:
    def __init__(self, ahora, antes, reposo, fps=30):
        self.x = {k: v.copy() for k, v in ahora.items()}
        # La velocidad que llevaba, repartida en los cuatro pasos de cada fotograma.
        self.prev = {k: ahora[k] - (ahora[k] - antes[k]) / 4 for k in ahora}
        self.dist = {(a, b): (reposo[a] - reposo[b]).length for a, b in _RIGIDOS + [(a, b) for a, b, _, _ in _LIMITES]}
        self.fps = fps

    def empujar(self, punto, v):
        # Verlet: la velocidad es la diferencia con el paso anterior.
        dt = 1 / (self.fps * 4)
        self.prev[punto] = self.prev[punto] - Vector(v) * dt

    def paso(self):
        dt = 1 / (self.fps * 4)
        g = Vector((0, 0, -9.8))
        for _ in range(4):
            for k in self.x:
                v = (self.x[k] - self.prev[k]) * 0.993
                # Nada va más rápido que un golpe: que no se dispare.
                if v.length > 7 * dt:
                    v = v.normalized() * 7 * dt
                self.prev[k] = self.x[k].copy()
                self.x[k] = self.x[k] + v + g * dt * dt
            for _ in range(10):
                for a, b in _RIGIDOS:
                    self._a(a, b, self.dist[(a, b)], self.dist[(a, b)])
                for a, b, lo, hi in _LIMITES:
                    d = self.dist[(a, b)]
                    self._a(a, b, d * lo, d * hi)
                self._rodillas()
                for k, p in self.x.items():
                    r = _RADIO[k]
                    if p.z < r:
                        p.z = r
                        # Roce con la lona: lo que se desliza se frena.
                        pr = self.prev[k]
                        pr.x += (p.x - pr.x) * 0.35
                        pr.y += (p.y - pr.y) * 0.35

    def _a(self, a, b, lo, hi):
        pa, pb = self.x[a], self.x[b]
        d = pb - pa
        L = d.length
        if L < 1e-6:
            return
        objetivo = min(max(L, lo), hi)
        if abs(L - objetivo) < 1e-6:
            return
        c = d * ((L - objetivo) / L * 0.5)
        pa += c
        pb -= c

    def _rodillas(self):
        """Las rodillas doblan hacia delante, nunca hacia atrás."""
        x = self.x
        izq = (x['hil'] - x['hir']).normalized()
        arriba = (x['C'] - x['P']).normalized()
        delante = izq.cross(arriba).normalized()
        for s in 'lr':
            medio = (x[f'hi{s}'] + x[f'an{s}']) * 0.5
            fuera = (x[f'kn{s}'] - medio).dot(delante)
            if fuera < 0.02:
                # Suave, y repartido: la rodilla hacia delante, cadera y tobillo hacia atrás.
                c = delante * (0.02 - fuera) * 0.3
                x[f'kn{s}'] += c * 0.66
                x[f'hi{s}'] -= c * 0.17
                x[f'an{s}'] -= c * 0.17
            # La cadera no se estira hacia atrás más de unos 20 grados: el muslo,
            # por delante del tronco (si no, cae arqueado como un puente).
            muslo = x[f'kn{s}'] - x[f'hi{s}']
            atras = muslo.dot(delante) / max(muslo.length, 1e-6)
            if atras < -0.35:
                c = delante * (-0.35 - atras) * muslo.length * 0.6
                x[f'kn{s}'] += c * 0.6
                x[f'an{s}'] += c * 0.2
                x['C'] -= c * 0.1
                x['N'] -= c * 0.1
        # Las rodillas no se cruzan: cada una por su lado.
        sep = (x['knl'] - x['knr']).dot(izq)
        if sep < 0.14:
            c = izq * (0.14 - sep) * 0.25
            x['knl'] += c
            x['knr'] -= c


def _postura_de_puntos(arm, x):
    """Los huesos que dibujan las partículas [x]."""
    for pb in arm.pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
    bpy.context.view_layer.update()
    izq = (x['hil'] - x['hir']).normalized()
    arriba = (x['C'] - x['P'])
    arriba = (arriba - izq * arriba.dot(izq)).normalized()
    atras = -(izq.cross(arriba))
    R = Matrix((izq, atras, arriba)).transposed().to_4x4()
    raiz = arm.pose.bones['Root']
    p0 = arm.pose.bones['pelvis'].head.copy()
    raiz.matrix = Matrix.Translation(x['P'] - (R @ p0)) @ R @ raiz.bone.matrix_local
    delante = -atras
    izq_arriba = (x['shl'] - x['shr']).normalized()
    poner(arm, 'spine_01', x['C'] - x['P'], izq)
    poner(arm, 'spine_02', x['C'] - x['P'], (izq + izq_arriba).normalized())
    poner(arm, 'spine_03', x['N'] - x['C'], izq_arriba)
    poner(arm, 'neck_01', x['H0'] - x['N'], izq_arriba)
    poner(arm, 'head', x['Hd'] - x['H0'], izq_arriba)
    for s in 'lr':
        poner_brazo(arm, s, x[f'el{s}'] - x[f'sh{s}'], x[f'wr{s}'] - x[f'el{s}'], delante, pronar=False)
        poner_pierna(arm, s, x[f'kn{s}'] - x[f'hi{s}'], x[f'an{s}'] - x[f'kn{s}'], x[f'to{s}'] - x[f'an{s}'], izq)
    puno(arm)


def _capturar(arm):
    return {pb.name: (pb.location.copy(), pb.rotation_quaternion.copy()) for pb in arm.pose.bones if pb.name in _MUEVEN}


def _aplicar(arm, cap, otra=None, t=0.0):
    for n, (loc, q) in cap.items():
        pb = arm.pose.bones[n]
        if otra is not None and t > 0:
            loc2, q2 = otra[n]
            pb.location = loc.lerp(loc2, t)
            pb.rotation_quaternion = q.slerp(q2, t)
        else:
            pb.location = loc
            pb.rotation_quaternion = q


def _reposo(arm):
    for pb in arm.pose.bones:
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
    return _puntos(arm)


# Hacia dónde empuja cada golpe (en el sentido en que mira quien pega): atrás y
# un poco arriba los de la cabeza; el hígado y la patada baja doblan.
_EMPUJON = {
    'manoT': (1.9, 0.2), 'manoD': (1.5, 0.15), 'pieT': (2.4, 0.5), 'rodillaT': (1.6, 0.8), 'codoT': (1.7, 0.1),
}


def guiones(arm):
    import json
    if not GUIONES.exists():
        return
    datos = json.loads(GUIONES.read_text(encoding='utf-8'))
    # La escala: la pierna del dibujo mide 0,5 y la del modelo, lo que mida.
    bpy.context.view_layer.update()
    reposo = _reposo(arm)
    cadera0 = arm.pose.bones['pelvis'].head.copy()
    escala = cadera0.z / 0.5
    elegidos = argv[argv.index('--guiones') + 1].split(',') if '--guiones' in argv else None
    for nombre, g in datos.items():
        if elegidos and nombre not in elegidos:
            continue
        n = len(g['r'])
        # El nocaut: desde el golpe de verdad, el que cae es un muñeco.
        golpe = next((h for h in g['golpes'] if h['actor'] and h['fuerza'] >= 0.99), None)
        caida = next((h for h in g['golpes'] if not h['actor'] and h['parte'] == 'cadera'), None)
        trapo_desde = trapo_hasta = None
        if golpe and (nombre.startswith('ko') or nombre.startswith('caida')) and nombre != 'ko_gnp':
            trapo_desde = round(golpe['t'] * n)
            trapo_hasta = n if nombre.startswith('ko') else min(n, round(caida['t'] * n) + 10)
        for rol in ('a', 'r'):
            accion = bpy.data.actions.new(f'{nombre}_{rol}')
            accion.use_fake_user = True
            arm.animation_data.action = accion
            posturas = g[rol]
            trapo = None
            dibujo_previo = None
            for f in range(n):
                p = posturas[f]
                if p is None:
                    continue
                usa_trapo = rol == 'r' and trapo_desde is not None and f >= trapo_desde
                if usa_trapo and trapo is None:
                    # Arranca con la postura de este fotograma y la velocidad que llevaba.
                    _postura_3d(arm, posturas[f - 1], escala, cadera0)
                    antes = _puntos(arm)
                    _postura_3d(arm, p, escala, cadera0)
                    ahora = _puntos(arm)
                    trapo = Trapo(ahora, antes, reposo)
                    fuerza, sube = _EMPUJON.get(golpe['parte'], (2.5, 0.3))
                    if 'higado' in nombre or 'patadaBaja' in nombre:
                        fuerza, sube = 0.6, -0.5
                        for k in ('knl', 'knr'):
                            trapo.empujar(k, Vector((0, 0, -1.2)))
                    # Quien pega está del otro lado: el empujón va en el sentido en que mira él.
                    mira_actor = g['a'][f]['mira'] if g['a'][f] else 1
                    hacia = Vector((1 if mira_actor >= 0 else -1, 0.15, 0))
                    for k, w in (('Hd', 1.0), ('H0', 0.9), ('N', 0.5), ('C', 0.25)):
                        trapo.empujar(k, (hacia * fuerza + Vector((0, 0, sube))) * w)
                    # Sin nadie dentro: las rodillas ceden un poco.
                    for k in ('knl', 'knr'):
                        trapo.empujar(k, Vector((0, 0, -0.25)) + hacia * -0.2)
                if usa_trapo and f < trapo_hasta:
                    trapo.paso()
                    _postura_de_puntos(arm, trapo.x)
                    dibujo_previo = _capturar(arm)
                elif usa_trapo:
                    # Tras la caída, del muñeco al dibujo poco a poco (se levanta).
                    _postura_3d(arm, p, escala, cadera0)
                    t = min(1.0, (f - trapo_hasta + 1) / 14)
                    dib = _capturar(arm)
                    _aplicar(arm, dibujo_previo, dib, t)
                else:
                    _postura_3d(arm, p, escala, cadera0)
                if f % PASO == 0 or f == n - 1:
                    clavar(arm, f + 1, primero=f == 0)
            pista = arm.animation_data.nla_tracks.new()
            pista.name = accion.name
            pista.strips.new(accion.name, 1, accion)
            pista.mute = True
            arm.animation_data.action = None


def ko_de_trapo(arm, nombre, hacia, sube=0.2, fuerza=1.6, rodillas=0.8, largo=60):
    """Un nocaut de la biblioteca, con la física: desde la guardia, el empujón y al suelo."""
    accion = bpy.data.actions.new(nombre)
    accion.use_fake_user = True
    arm.animation_data.action = accion
    reposo = _reposo(arm)
    postura(arm, GUARDIA, None, 1)
    postura(arm, TOCADO, None, 3)
    ahora = _puntos(arm)
    trapo = Trapo(ahora, ahora, reposo)
    hacia = Vector(hacia).normalized()
    for k, w in (('Hd', 1.0), ('H0', 0.9), ('N', 0.5), ('C', 0.25)):
        trapo.empujar(k, (hacia * fuerza + Vector((0, 0, sube))) * w)
    for k in ('knl', 'knr'):
        trapo.empujar(k, Vector((0, 0, -rodillas)) - hacia * 0.4)
    for f in range(4, largo):
        trapo.paso()
        _postura_de_puntos(arm, trapo.x)
        if f % PASO == 0 or f == largo - 1:
            clavar(arm, f, primero=False)
    pista = arm.animation_data.nla_tracks.new()
    pista.name = nombre
    pista.strips.new(nombre, 1, accion)
    pista.mute = True
    arm.animation_data.action = None


def exportar(clave, a):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    obj, arm = cuerpo(f'luchador_{clave}', a)
    guantes(arm, clave)
    movimientos(arm)
    if '--sin-guiones' not in argv:
        guiones(arm)
    SALIDA.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.export_scene.gltf(filepath=str(SALIDA / f'luchador_{clave}.glb'), export_format='GLB', use_selection=True,
                              export_animation_mode='NLA_TRACKS', export_apply=True, export_yup=True, export_skins=True,
                              export_morph=False, export_materials='EXPORT', export_image_format='NONE',
                              export_force_sampling=False, export_frame_step=1, export_optimize_animation_size=True)
    print('exportado', clave)


if __name__ == '__main__':
    for clave, a in ASPECTOS.items():
        if SOLO and clave != SOLO:
            continue
        exportar(clave, a)
