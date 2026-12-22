"""Renderiza clips de Mixamo con un solo luchador, de lado y con fondo
transparente, para los sprites de la pelea en 3D. Abre Blender una vez y saca
todos los clips pedidos para cada personaje.

Uso (Blender 5.3, el que abre lean.blend; ver LEEME.md):

  blender -b --factory-startup -P tool/sprites3d/render.py -- \
      --blend handoff/handoff/modelo/lean.blend \
      --ayudas handoff/handoff/scripts_blender \
      --animaciones "C:/Users/.../Animaciones" \
      --impactos handoff/handoff/datos/catalogo_impactos.json \
      --clips tool/sprites3d/clips.txt --personajes A,B \
      --salida build/sprites3d

Deja en <salida>/<personaje>/<clip>/ un PNG por fotograma y `clip.json`
con lo que necesita atlas.py: el anclaje de los pies, la cabeza, el pecho y
la cadera en cada fotograma, y dónde está el miembro que pega en el
fotograma del impacto (catálogo del traspaso), todo en píxeles.

La cámara es ortográfica, de lado y algo elevada, mirando al luchador por su
izquierda: mira a la derecha de la imagen. El rival es el mismo sprite en
espejo (el espejo horizontal de una vista de lado es exacto con cualquier
inclinación). Todos los clips con la misma escala (píxeles por metro), para
que el luchador no cambie de tamaño de un clip a otro.

Un clip ya hecho (con su clip.json) se salta: se puede cortar y seguir.

En clips.txt, además del nombre del FBX:
  Nombre @ 1-90                      solo esos fotogramas (un baile de 10 s
                                     no cabe en un resumen)
  = derribo | Atacante | Víctima | -1.40
                                     una pareja: los dos clips con la misma
                                     cámara, el atacante girado 180° y a esa
                                     distancia (en metros, por el eje Y). Salen
                                     dos carpetas, derribo_ataca y derribo_recibe,
                                     con el mismo anclaje: se pintan una encima
                                     de la otra sin calcular distancias.
El derribo de Mixamo (Double Leg Takedown) no está roto: el atacante va girado
y a 1,40 m (medido en diciembre de 2026: con eso sus manos están en las
piernas del rival a 7-14 cm durante el agarre y los cuerpos solo se cruzan en
1 fotograma de 218). Atacante va con Víctima (1), y Atacante (1) con Víctima:
cada pareja dura lo mismo.

Los materiales y la luz son los del prototipo (pelea_render3.py).
"""
import argparse
import json
import math
import os
import sys
import time

import bmesh
import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
from mathutils.kdtree import KDTree

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
ap = argparse.ArgumentParser()
ap.add_argument('--blend', required=True)
ap.add_argument('--ayudas', required=True, help='scripts_blender del traspaso (vestir.py, ojos_mat.py)')
ap.add_argument('--animaciones', required=True, help='carpeta con los FBX de Mixamo')
ap.add_argument('--clips', required=True, help='un clip por línea (nombre del FBX sin extensión)')
ap.add_argument('--llaves', default=None,
                help='carpeta con más FBX que no son de Mixamo (las llaves, tool/sprites3d/llaves): se buscan antes')
ap.add_argument('--personajes', default='A,B')
ap.add_argument('--impactos', default=None)
ap.add_argument('--salida', required=True)
ap.add_argument('--px-por-metro', type=float, default=280)
ap.add_argument('--paso', type=int, default=2, help='1 de cada N fotogramas del clip (30 fps / 2 = 15)')
ap.add_argument('--motor', default='eevee', choices=['eevee', 'cycles'])
ap.add_argument('--muestras', type=int, default=32)
ap.add_argument('--inclinacion', type=float, default=8, help='grados que mira hacia abajo la cámara')
ap.add_argument('--margen', type=float, default=0.18, help='metros alrededor de los huesos')
ap.add_argument('--solo', type=int, default=0, help='solo los N primeros fotogramas (pruebas)')
ap.add_argument('--choques', default=None,
                help='en vez de pintar las parejas juntas, mide cuánto se mete una malla en la otra (JSON)')
ap.add_argument('--pulir', default=None,
                help='script que retoca una pareja juntos en este esqueleto (pulir_palanca.py) y la guarda en --llaves')
ap.add_argument('--fotogramas', default=None, help='solo estos fotogramas del clip, separados por comas (pruebas)')
ap.add_argument('--medir', default=None,
                help='no renderiza: guarda en este JSON los huesos de cada clip a 30 fps (para coreografia.py)')
A = ap.parse_args(argv)

sys.path.insert(0, os.path.abspath(A.ayudas))
from vestir import curvar_puños, quitar_dedos_de_accion  # noqa: E402
import ojos_mat as OM  # noqa: E402

PRE = 'mixamorig1:'

# ── El personaje ─────────────────────────────────────────────────────────────
bpy.ops.wm.open_mainfile(filepath=os.path.abspath(A.blend))
arm = [o for o in bpy.data.objects if o.type == 'ARMATURE'][0]
arm.animation_data_clear()
for p in arm.pose.bones:
    p.rotation_mode = 'QUATERNION'
    p.rotation_quaternion = (1, 0, 0, 0)
    p.location = (0, 0, 0)
arm.data.pose_position = 'POSE'
curvar_puños(arm)
bpy.context.view_layer.update()
dg = bpy.context.evaluated_depsgraph_get()
cu = bpy.data.objects['cuerpo']
ev = cu.evaluated_get(dg)
me = ev.to_mesh()
zmin = min(v.co.z for v in me.vertices)
ev.to_mesh_clear()
arm.location.z = -zmin
# El giro y el sitio de fábrica del esqueleto (el FBX de Mixamo viene girado
# 90° en X): las parejas giran sobre esto, no lo pisan.
GIRO0 = tuple(arm.rotation_euler)
SITIO0 = tuple(arm.location)
# Las mallas van con el esqueleto: sin padre, al girar o mover el esqueleto
# (el atacante de una pareja, girado 180° y a 1,40 m) el modificador
# Armature las deformaba desde el sitio de antes y salían estiradas en arcos.
bpy.context.view_layer.update()
for o in bpy.data.objects:
    if o.type == 'MESH' and o.parent is None and any(md.type == 'ARMATURE' for md in o.modifiers):
        mw = o.matrix_world.copy()
        o.parent = arm
        o.matrix_parent_inverse = arm.matrix_world.inverted()
        o.matrix_world = mw
sub = cu.modifiers.new('sub', 'SUBSURF')
sub.levels = 0
sub.render_levels = 0
bpy.context.view_layer.objects.active = cu
bpy.ops.object.modifier_move_to_index(modifier='sub', index=0)


def mat(nombre, col, rough=0.5, sheen=0.0, sss=0.0, bump=0.0, escala=200):
    m = bpy.data.materials.new(nombre)
    m.use_nodes = True
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = col
    b.inputs['Roughness'].default_value = rough
    for k, v in (('Sheen Weight', sheen), ('Subsurface Weight', sss)):
        if k in b.inputs:
            b.inputs[k].default_value = v
    if sss and 'Subsurface Radius' in b.inputs:
        b.inputs['Subsurface Radius'].default_value = (1.0, 0.35, 0.25)
        b.inputs['Subsurface Scale'].default_value = 0.02
    if bump:
        tx = nt.nodes.new('ShaderNodeTexNoise')
        tx.inputs['Scale'].default_value = escala
        tx.inputs['Detail'].default_value = 8
        bp = nt.nodes.new('ShaderNodeBump')
        bp.inputs['Strength'].default_value = bump
        bp.inputs['Distance'].default_value = 0.01
        nt.links.new(tx.outputs['Fac'], bp.inputs['Height'])
        nt.links.new(bp.outputs['Normal'], b.inputs['Normal'])
    return m


def mat_fade(nombre, col, piel):
    m = mat(nombre, col, 0.62, 0, 0, 0.35, 700)
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    at = nt.nodes.new('ShaderNodeAttribute')
    at.attribute_type = 'GEOMETRY'
    at.attribute_name = 'fade'
    mx = nt.nodes.new('ShaderNodeMix')
    mx.data_type = 'RGBA'
    sk = tuple(c * 0.66 for c in piel[:3]) + (1,)
    mx.inputs[6].default_value = tuple(sk[i] + (col[i] - sk[i]) * 0.15 for i in range(3)) + (1,)
    mx.inputs[7].default_value = col
    nt.links.new(at.outputs['Fac'], mx.inputs[0])
    nt.links.new(mx.outputs[2], b.inputs['Base Color'])
    return m


# Los dos luchadores del prototipo (pelea_render3.py): A con calzona azul y
# barba; B con calzona roja, sin barba y la piel más oscura.
PERSONAJES = {
    'A': {'piel': (0.52, 0.34, 0.26, 1), 'calzona': (0.035, 0.055, 0.15, 1),
          'visibles': {'ojos_natural_1', 'ojos_natural_-1', 'labios_natural', 'hair_ceja_natural', 'hair_n_corto',
                       'beard_n_completa'}},
    'B': {'piel': (0.34, 0.21, 0.15, 1), 'calzona': (0.42, 0.03, 0.03, 1),
          'visibles': {'ojos_natural_1', 'ojos_natural_-1', 'labios_natural', 'hair_ceja_natural', 'hair_n_corto'}},
}
PELOS = ('pelo_m', 'barba_m', 'ceja_m', 'bigote_m', 'patilla_m')


def vestir(per):
    piel, calzona = per['piel'], per['calzona']
    asign = {
        'cuerpo': [mat('piel', piel, 0.52, 0, 0.10, 0.05, 400)],
        'dedos_m': [mat('piel2', piel, 0.52, 0, 0.10, 0.05, 400)],
        'short': [mat('short', calzona, 0.45, 0.5, 0, 0.25, 260),
                  mat('cintura', (0.012, 0.012, 0.016, 1), 0.7, 0, 0, 0.3, 500)],
        'guante': [mat('guante', (0.014, 0.014, 0.018, 1), 0.38, 0.5, 0, 0.05, 160),
                   mat('hilo', (0.16, 0.16, 0.17, 1), 0.85, 0, 0, 0.3, 900)],
        'correa': [mat('correa', (0.11, 0.11, 0.12, 1), 0.9, 0, 0, 0.5, 600)],
        'venda': [mat('venda', (0.50, 0.03, 0.03, 1), 0.95, 0, 0, 0.5, 700)],
    }
    for n, ms in asign.items():
        o = bpy.data.objects[n]
        o.data.materials.clear()
        for m in ms:
            o.data.materials.append(m)
        for p in o.data.polygons:
            p.use_smooth = True
    colh = (0.075, 0.045, 0.030, 1)
    for o in bpy.data.objects:
        if o.type != 'MESH':
            continue
        if o.name.startswith(('hair_', 'beard_')) or o.name in PELOS:
            o.data.materials.clear()
            if o.name in ('ceja_m', 'bigote_m') or 'ceja' in o.name:
                c = (0.05, 0.031, 0.021, 1)
            elif o.name == 'beard_n_tres':
                c = (0.13, 0.095, 0.075, 1)
            else:
                c = colh
            o.data.materials.append(mat_fade(o.name, c, piel) if 'fade' in o.data.attributes
                                    else mat(o.name, c, 0.62, 0, 0, 0.35, 700))
        if o.name.startswith(('ojos_', 'labios_', 'hair_', 'beard_')) or o.name in PELOS:
            o.hide_render = o.name not in per['visibles']
    for o in bpy.data.objects:
        if o.type == 'MESH' and o.name.startswith('ojos_') and not o.hide_render:
            OM.ojo_colores(o.data.materials[0], piel, (0.10, 0.055, 0.03, 1))
        if o.type == 'MESH' and o.name.startswith('labios_') and not o.hide_render:
            OM.labios_colores(o.data.materials[0], piel, None)
    # Lo que no se usa, fuera (si no, el archivo crece con cada personaje).
    for m in list(bpy.data.materials):
        if m.users == 0:
            bpy.data.materials.remove(m)


def quitar_piel_tapada():
    """La piel de debajo del pantalón, fuera: con la cadera muy doblada
    asomaba a través de la tela. Cerca de los bordes (cintura y perneras) se
    queda, que por ahí se ve."""
    cuerpo, short = bpy.data.objects['cuerpo'], bpy.data.objects['short']
    ms = short.data
    a_cuerpo = cuerpo.matrix_world.inverted() @ short.matrix_world
    pts = [a_cuerpo @ v.co for v in ms.vertices]
    tela = BVHTree.FromPolygons(pts, [p.vertices[:] for p in ms.polygons])
    caras = {}
    for p in ms.polygons:
        for e in p.edge_keys:
            caras[e] = caras.get(e, 0) + 1
    sueltos = {i for e, n in caras.items() if n == 1 for i in e}
    borde = KDTree(len(sueltos))
    for i in sueltos:
        borde.insert(pts[i], i)
    borde.balance()
    fuera = set()
    for v in cuerpo.data.vertices:
        if tela.find_nearest(v.co, 0.04)[0] is not None and borde.find(v.co)[2] > 0.05:
            fuera.add(v.index)
    bm = bmesh.new()
    bm.from_mesh(cuerpo.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if all(v.index in fuera for v in f.verts)], context='FACES')
    bm.to_mesh(cuerpo.data)
    bm.free()
    print('PIEL TAPADA', len(fuera), 'puntos; bordes', len(sueltos), flush=True)


# Fuera todo lo que no es el luchador (suelos, cámaras y luces de la escena).
for o in list(bpy.data.objects):
    if o.type in ('CAMERA', 'LIGHT') or (o.type == 'MESH' and o.parent is None
                                        and o.name not in ('cuerpo', 'dedos_m', 'short', 'guante', 'correa', 'venda')
                                        and not o.name.startswith(('ojos_', 'labios_', 'hair_', 'beard_'))
                                        and not any(md.type == 'ARMATURE' for md in o.modifiers)):
        print('QUITO', o.name, o.type, flush=True)
        bpy.data.objects.remove(o, do_unlink=True)

if not (A.medir or A.choques or A.pulir):
    quitar_piel_tapada()

# ── El render ────────────────────────────────────────────────────────────────
sc = bpy.context.scene
if A.motor == 'eevee':
    sc.render.engine = 'BLENDER_EEVEE' if 'BLENDER_EEVEE' in {e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items} else 'BLENDER_EEVEE_NEXT'
    sc.eevee.taa_render_samples = A.muestras
    for k, v in (('use_shadows', True), ('use_raytracing', True)):
        if hasattr(sc.eevee, k):
            setattr(sc.eevee, k, v)
else:
    sc.render.engine = 'CYCLES'
    sc.cycles.samples = A.muestras
    sc.cycles.use_denoising = True
    prefs = bpy.context.preferences.addons['cycles'].preferences
    for tipo in ('CUDA', 'OPTIX'):
        try:
            prefs.compute_device_type = tipo
            prefs.get_devices()
            if any(d.type == tipo for d in prefs.devices):
                for d in prefs.devices:
                    d.use = d.type == tipo
                sc.cycles.device = 'GPU'
                break
        except TypeError:
            continue
sc.render.use_persistent_data = True
sc.render.film_transparent = True
sc.render.image_settings.file_format = 'PNG'
sc.render.image_settings.color_mode = 'RGBA'
sc.render.image_settings.color_depth = '8'
sc.render.image_settings.compression = 15
sc.view_settings.view_transform = 'Standard'
print('MOTOR', sc.render.engine, flush=True)
w = bpy.data.worlds.new('w')
w.use_nodes = True
w.node_tree.nodes['Background'].inputs[0].default_value = (0.16, 0.16, 0.17, 1)
w.node_tree.nodes['Background'].inputs[1].default_value = 0.35
sc.world = w


def luz(loc, e, col=(1, 1, 1), size=3):
    l = bpy.data.lights.new('l', 'AREA')
    l.energy = e
    l.size = size
    l.color = col
    o = bpy.data.objects.new('l', l)
    sc.collection.objects.link(o)
    o.location = loc
    o.rotation_euler = (Vector((0, 0, 1.0)) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()


# La luz del prototipo, girada para la cámara de este lado (-X): la principal
# por delante-arriba del luchador, relleno frío y contraluz.
luz((-2.5, -2.5, 2.8), 90)
luz((-2.5, 1.5, 1.8), 35, (0.8, 0.85, 1))
luz((2.5, 0, 2.2), 40)
luz((2.2, -2.0, 2.0), 30, (1, 0.95, 0.9))

cam_d = bpy.data.cameras.new('cam')
cam_d.type = 'ORTHO'
cam = bpy.data.objects.new('cam', cam_d)
sc.collection.objects.link(cam)
sc.camera = cam
sc.render.resolution_percentage = 100

IMPACTOS = json.load(open(A.impactos, encoding='utf-8')) if A.impactos and os.path.exists(A.impactos) else {}
MIEMBRO = {'puno_L': 'LeftHandMiddle1', 'puno_R': 'RightHandMiddle1', 'pie_L': 'LeftToeBase', 'pie_R': 'RightToeBase',
           'rod_L': 'LeftLeg', 'rod_R': 'RightLeg', 'codo_L': 'LeftForeArm', 'codo_R': 'RightForeArm'}
PUNTAS = ['Hips', 'Head', 'HeadTop_End', 'LeftHand', 'RightHand', 'LeftHandMiddle1', 'RightHandMiddle1',
          'LeftFoot', 'RightFoot', 'LeftToeBase', 'RightToeBase', 'LeftToe_End', 'RightToe_End',
          'LeftForeArm', 'RightForeArm', 'LeftLeg', 'RightLeg', 'LeftShoulder', 'RightShoulder']
PUNTAS = [n for n in PUNTAS if PRE + n in arm.pose.bones]


def hueso(n):
    return arm.matrix_world @ arm.pose.bones[PRE + n].head


ACCIONES = {}


def cargar_accion(nombre):
    if nombre in ACCIONES:
        return ACCIONES[nombre]
    antes = set(bpy.data.objects)
    antes_a = set(bpy.data.actions)
    if A.llaves and os.path.exists(os.path.join(A.llaves, nombre + '.json')):
        acc = accion_de_json(os.path.join(A.llaves, nombre + '.json'), nombre)
        acc.use_fake_user = True
        ACCIONES[nombre] = acc
        return acc
    if A.llaves and os.path.exists(os.path.join(A.llaves, nombre + '.fbx')):
        acc = copiar_llave(os.path.join(A.llaves, nombre + '.fbx'), nombre)
        acc.use_fake_user = True
        ACCIONES[nombre] = acc
        return acc
    bpy.ops.import_scene.fbx(filepath=os.path.join(A.animaciones, nombre + '.fbx'))
    for o in [o for o in bpy.data.objects if o not in antes]:
        bpy.data.objects.remove(o, do_unlink=True)
    acc = [a for a in bpy.data.actions if a not in antes_a][-1]
    acc.use_fake_user = True
    ACCIONES[nombre] = acc
    return acc


def copiar_llave(ruta, nombre):
    """Una llave grabada en otro esqueleto de Mixamo cuyo reposo no es la T
    (el de la palanca es su primer fotograma): sus giros no valen tal cual.
    Se copia dónde está cada hueso en el mundo, fotograma a fotograma, y se
    pasa a giros sobre el reposo de este esqueleto (y el sitio de la cadera)."""
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=ruta)
    nuevos = [o for o in bpy.data.objects if o not in antes]
    src = [o for o in nuevos if o.type == 'ARMATURE'][0]
    f0, f1 = (int(round(x)) for x in src.animation_data.action.frame_range)
    for pb in src.pose.bones:
        pb.rotation_mode = 'QUATERNION'
    arm.rotation_euler = GIRO0
    arm.location = SITIO0
    bpy.context.view_layer.update()
    if arm.animation_data:
        arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.rotation_mode = 'QUATERNION'
    a_mundo_inv = arm.matrix_world.inverted()
    huesos = sorted(arm.pose.bones, key=lambda pb: len(pb.parent_recursive))
    claves = {pb.name: [] for pb in huesos}
    for f in range(f0, f1 + 1):
        sc.frame_set(f)
        pose = {}
        for pb in huesos:
            if pb.name not in src.pose.bones:
                continue
            pose[pb.name] = a_mundo_inv @ src.matrix_world @ src.pose.bones[pb.name].matrix
        for pb in huesos:
            if pb.name not in pose:
                continue
            reposo = pb.bone.matrix_local
            if pb.parent is not None and pb.parent.name in pose:
                rel = pb.parent.bone.matrix_local.inverted() @ reposo
                base = rel.inverted() @ pose[pb.parent.name].inverted() @ pose[pb.name]
            else:
                base = reposo.inverted() @ pose[pb.name]
            claves[pb.name].append((f, base.to_quaternion().normalized(), base.translation.copy()))
    for o in nuevos:
        bpy.data.objects.remove(o, do_unlink=True)
    arm.animation_data_create()
    for pb in huesos:
        q_antes = None
        for f, q, t in claves[pb.name]:
            # Sin saltos de signo entre un fotograma y el siguiente.
            if q_antes is not None and q.dot(q_antes) < 0:
                q.negate()
            q_antes = q
            pb.rotation_quaternion = q
            pb.keyframe_insert('rotation_quaternion', frame=f)
            if pb.parent is None:
                pb.location = t
                pb.keyframe_insert('location', frame=f)
    acc = arm.animation_data.action
    acc.name = nombre
    arm.animation_data.action = None
    return acc


def poner_accion(nombre, giro=False, dy=0.0, yaw=0.0, esq=None):
    """La acción en el esqueleto [esq] (el del luchador, si no se dice). [yaw]:
    grados que se gira la escena sobre la vertical (las llaves, a tres cuartos)."""
    esq = esq or arm
    accion = cargar_accion(nombre)
    esq.animation_data_create()
    esq.animation_data.action = accion
    try:
        esq.animation_data.action_slot = accion.slots[0]
    except Exception:
        pass
    quitar_dedos_de_accion(esq)
    curvar_puños(esq)
    g = math.radians(yaw)
    esq.rotation_euler = (GIRO0[0], GIRO0[1], GIRO0[2] + (math.pi if giro else 0) + g)
    x, y = SITIO0[0], SITIO0[1] + dy
    esq.location = (x * math.cos(g) - y * math.sin(g), x * math.sin(g) + y * math.cos(g), SITIO0[2])
    return accion


def tramo(accion, rango):
    f0, f1 = (int(round(x)) for x in accion.frame_range)
    if rango:
        f0, f1 = f0 + rango[0] - 1, min(f1, f0 + rango[1] - 1)
    return f0, f1


def recuadro(nombre, rango=None, giro=False, dy=0.0):
    """Lo que ocupa el clip entero, con los huesos de las puntas."""
    f0, f1 = tramo(poner_accion(nombre, giro, dy), rango)
    ys, zs = [], []
    for f in range(f0, f1 + 1):
        sc.frame_set(f)
        for n in PUNTAS:
            p = hueso(n)
            ys.append(p.y)
            zs.append(p.z)
    return min(ys), max(ys), min(zs), max(zs)


def render_clip(nombre, carpeta, rango=None, giro=False, dy=0.0, caja=None, pareja=None):
    caja = caja or recuadro(nombre, rango, giro, dy)
    accion = poner_accion(nombre, giro, dy)
    f0, f1 = tramo(accion, rango)
    m = A.margen
    y_min, y_max = caja[0] - m, caja[1] + m
    z_min, z_max = min(0.0, caja[2] - m) - 0.04, caja[3] + m
    inc = math.radians(A.inclinacion)
    # Con la cámara inclinada, la altura que se ve crece un poco por la
    # profundidad del luchador (unos ±0,4 m).
    alto_m = (z_max - z_min) * math.cos(inc) + 0.8 * math.sin(inc)
    ancho_m = y_max - y_min
    px = A.px_por_metro
    res_x = int(math.ceil(ancho_m * px / 2) * 2)
    res_y = int(math.ceil(alto_m * px / 2) * 2)
    cam_d.ortho_scale = max(ancho_m, alto_m)
    cy, cz = (y_min + y_max) / 2, (z_min + z_max) / 2
    dist = 10.0
    cam.location = (-dist * math.cos(inc), cy, cz + dist * math.sin(inc))
    # Mira hacia +X, inclinada hacia abajo: la derecha de la imagen es -Y,
    # hacia donde mira el luchador.
    cam.rotation_euler = (math.pi / 2 - inc, 0, -math.pi / 2)
    sc.render.resolution_x, sc.render.resolution_y = res_x, res_y

    def a_pixel(p):
        v = world_to_camera_view(sc, cam, p)
        return [round(v.x * res_x, 1), round((1 - v.y) * res_y, 1)]

    sc.frame_set(f0)
    cad = hueso('Hips')
    # En una pareja, los dos con el mismo anclaje (el sitio de la víctima).
    ancla = a_pixel(Vector((0.0, 0.0, 0.0)) if pareja else Vector((cad.x, cad.y, 0.0)))

    impactos = []
    for im in IMPACTOS.get(nombre, []):
        f_im = int(round(accion.frame_range[0])) + im['f'] - 1
        if not f0 <= f_im <= f1:
            continue
        sc.frame_set(f_im)
        impactos.append({**im, 'f': im['f'] - (rango[0] - 1 if rango else 0),
                         'px': a_pixel(hueso(MIEMBRO[im['limb']]))})

    ultimo = f1 if not A.solo else min(f1, f0 + A.solo - 1)
    os.makedirs(carpeta, exist_ok=True)
    puntos = {'cabeza': [], 'pecho': [], 'cadera': []}
    marcos = list(range(f0, ultimo + 1, A.paso))
    if A.fotogramas:
        marcos = [int(x) for x in A.fotogramas.split(',')]
    for f in marcos:
        sc.frame_set(f)
        puntos['cabeza'].append(a_pixel(hueso('Head')))
        puntos['pecho'].append(a_pixel(hueso('Spine2')))
        puntos['cadera'].append(a_pixel(hueso('Hips')))
    # Todo el clip en una sola llamada: fotograma a fotograma, cada render
    # se pasaba ~2 s preparándose (con 8 muestras o con 32, igual).
    sc.render.filepath = os.path.join(os.path.abspath(carpeta), 'r_')
    if A.fotogramas:
        for f in marcos:
            sc.frame_start = sc.frame_end = f
            bpy.ops.render.render(animation=True)
    else:
        sc.frame_start, sc.frame_end, sc.frame_step = f0, ultimo, A.paso
        bpy.ops.render.render(animation=True)
    for k, f in enumerate(marcos):
        os.replace(os.path.join(carpeta, 'r_%04d.png' % f), os.path.join(carpeta, 'f_%03d.png' % k))

    fps_clip = sc.render.fps / sc.render.fps_base
    json.dump({
        'clip': pareja or nombre,
        'fbx': nombre,
        'fps': round(fps_clip / A.paso, 3),
        'fps_clip': round(fps_clip, 3),
        'paso': A.paso,
        'fotogramas': len(marcos),
        'ancho': res_x,
        'alto': res_y,
        'px_por_metro': px,
        'inclinacion': A.inclinacion,
        'ancla_pies': ancla,
        'impactos': impactos,
        'puntos': puntos,
    }, open(os.path.join(carpeta, 'clip.json'), 'w', encoding='utf-8'), ensure_ascii=False)


def es_dedo(n):
    return 'Hand' in n and any(k in n for k in ('Thumb', 'Index', 'Middle', 'Ring', 'Pinky'))


def accion_a_json(esq, f0, f1, ruta):
    """La acción de [esq], ya en este esqueleto: el giro de cada hueso (sin los
    dedos, que van en puño) y el sitio de la cadera, fotograma a fotograma."""
    huesos = [pb for pb in esq.pose.bones if not es_dedo(pb.name)]
    d = {'f0': f0, 'giros': {pb.name.replace(PRE, ''): [] for pb in huesos}, 'cadera': []}
    for f in range(f0, f1 + 1):
        sc.frame_set(f)
        for pb in huesos:
            d['giros'][pb.name.replace(PRE, '')].append([round(x, 5) for x in pb.rotation_quaternion])
        d['cadera'].append([round(x, 5) for x in esq.pose.bones[PRE + 'Hips'].location])
    json.dump(d, open(ruta, 'w', encoding='utf-8'), separators=(',', ':'))


def accion_de_json(ruta, nombre):
    """Lo que guarda accion_a_json, otra vez acción."""
    d = json.load(open(ruta, encoding='utf-8'))
    arm.animation_data_create()
    arm.animation_data.action = None
    for n, qs in d['giros'].items():
        pb = arm.pose.bones.get(PRE + n)
        if pb is None:
            continue
        pb.rotation_mode = 'QUATERNION'
        for i, q in enumerate(qs):
            pb.rotation_quaternion = q
            pb.keyframe_insert('rotation_quaternion', frame=d['f0'] + i)
    cad = arm.pose.bones[PRE + 'Hips']
    for i, t in enumerate(d['cadera']):
        cad.location = t
        cad.keyframe_insert('location', frame=d['f0'] + i)
    acc = arm.animation_data.action
    acc.name = nombre
    arm.animation_data.action = None
    return acc


def copiar_luchador():
    """Otro luchador igual: el esqueleto y todo lo que cuelga de él, con sus
    mallas y materiales propios (vestir al original no le cambia)."""
    viejos = [arm] + list(arm.children_recursive)
    sueltas = [o.name for o in bpy.data.objects if o.type == 'MESH' and o not in viejos]
    if sueltas:
        print('AVISO: mallas que no cuelgan del esqueleto (no se copian):', sueltas, flush=True)
    # Con el operador de Blender: reengancha modificadores, padres y lo demás
    # (copiado a mano, la malla de la copia salía estirada en arcos).
    for o in bpy.context.view_layer.objects:
        o.select_set(False)
    ocultos = [o for o in viejos if o.hide_get() or o.hide_viewport]
    for o in viejos:
        o.hide_set(False)
        o.hide_viewport = False
        o.select_set(True)
    bpy.context.view_layer.objects.active = arm
    antes = set(bpy.data.objects)
    bpy.ops.object.duplicate(linked=False)
    copias = [o for o in bpy.data.objects if o not in antes]
    for o in ocultos:
        o.hide_viewport = True
    esq2 = [o for o in copias if o.type == 'ARMATURE'][0]
    for c in copias:
        if c.type == 'MESH':
            if c.data.users > 1:
                c.data = c.data.copy()
            for i, m in enumerate(c.data.materials):
                if m is not None:
                    c.data.materials[i] = m.copy()
                    c.data.materials[i].use_fake_user = True
    return esq2, copias


def conservar_volumen(si):
    for md in bpy.data.objects['short'].modifiers:
        if md.type == 'ARMATURE':
            md.use_deform_preserve_volume = si


def render_juntos(nombre, ata, vic, yaw, quien_ataca, quien_recibe, carpeta):
    """Una pareja en la misma imagen: [quien_ataca] con la acción [ata] y
    [quien_recibe] con [vic], cada uno con su ropa, girados [yaw] grados. Se
    tapan uno a otro como de verdad (en una llave, piernas y brazos se cruzan)."""
    # Las dos acciones, antes de copiar (cargar una llave usa el esqueleto).
    cargar_accion(vic)
    cargar_accion(ata)
    # En el suelo la cadera gira cerca de 180° y «conservar volumen» rompe la
    # tela en tiras: aquí, sin él (la copia lo hereda).
    conservar_volumen(False)
    vestir(PERSONAJES[quien_ataca])
    esq2, copias = copiar_luchador()
    visibles = {c: c.hide_render for c in copias}
    mats = {c: list(c.data.materials) for c in copias if c.type == 'MESH'}
    vestir(PERSONAJES[quien_recibe])
    for c, h in visibles.items():
        c.hide_render = h
    for c, ms in mats.items():
        c.data.materials.clear()
        for m in ms:
            c.data.materials.append(m)
    acc_v = poner_accion(vic, yaw=yaw)
    acc_a = poner_accion(ata, yaw=yaw, esq=esq2)
    f0, f1 = tramo(acc_v, None)
    if A.pulir:
        # El retoque, aquí: con los huesos y las mallas que se pintan.
        ns = {'bpy': bpy, 'pierde': arm, 'gana': esq2, 'copias': copias, 'f0': f0, 'f1': f1, 'sc': sc, 'PRE': PRE,
              'es_dedo': es_dedo, 'cuerpo_pierde': bpy.data.objects['cuerpo'],
              'cuerpo_gana': [c for c in copias if c.type == 'MESH' and c.name.split('.')[0] == 'cuerpo'][0],
              '__file__': os.path.abspath(A.pulir), '__name__': 'pulir'}
        exec(compile(open(A.pulir, encoding='utf-8').read(), A.pulir, 'exec'), ns)
        for esq, n in ((arm, vic), (esq2, ata)):
            ruta = os.path.join(A.llaves, ns['NOMBRE'](n) + '.json')
            accion_a_json(esq, f0, f1, ruta)
            print('GUARDADA', ruta, flush=True)
    if A.choques:
        medir_choques(nombre, f0, f1, copias)
    if A.choques or A.pulir:
        limpiar_copia(copias)
        return

    def huesos_de(e, n):
        return e.matrix_world @ e.pose.bones[PRE + n].head

    ys, zs = [], []
    for f in range(f0, f1 + 1):
        sc.frame_set(f)
        for e in (arm, esq2):
            for n in PUNTAS:
                p = huesos_de(e, n)
                ys.append(p.y)
                zs.append(p.z)
    m = A.margen
    y_min, y_max = min(ys) - m, max(ys) + m
    z_min, z_max = min(0.0, min(zs) - m) - 0.04, max(zs) + m
    inc = math.radians(A.inclinacion)
    alto_m = (z_max - z_min) * math.cos(inc) + 1.6 * math.sin(inc)
    ancho_m = y_max - y_min
    px = A.px_por_metro
    res_x = int(math.ceil(ancho_m * px / 2) * 2)
    res_y = int(math.ceil(alto_m * px / 2) * 2)
    cam_d.ortho_scale = max(ancho_m, alto_m)
    cy, cz = (y_min + y_max) / 2, (z_min + z_max) / 2
    dist = 10.0
    cam.location = (-dist * math.cos(inc), cy, cz + dist * math.sin(inc))
    cam.rotation_euler = (math.pi / 2 - inc, 0, -math.pi / 2)
    sc.render.resolution_x, sc.render.resolution_y = res_x, res_y

    def a_pixel(p):
        v = world_to_camera_view(sc, cam, p)
        return [round(v.x * res_x, 1), round((1 - v.y) * res_y, 1)]

    ultimo = f1 if not A.solo else min(f1, f0 + A.solo - 1)
    os.makedirs(carpeta, exist_ok=True)
    puntos = {'cabeza': [], 'pecho': [], 'cadera': []}
    marcos = list(range(f0, ultimo + 1, A.paso))
    if A.fotogramas:
        marcos = [int(x) for x in A.fotogramas.split(',')]
    for f in marcos:
        sc.frame_set(f)
        puntos['cabeza'].append(a_pixel(huesos_de(arm, 'Head')))
        puntos['pecho'].append(a_pixel(huesos_de(arm, 'Spine2')))
        puntos['cadera'].append(a_pixel(huesos_de(arm, 'Hips')))
    sc.render.filepath = os.path.join(os.path.abspath(carpeta), 'r_')
    if A.fotogramas:
        for f in marcos:
            sc.frame_start = sc.frame_end = f
            bpy.ops.render.render(animation=True)
    else:
        sc.frame_start, sc.frame_end, sc.frame_step = f0, ultimo, A.paso
        bpy.ops.render.render(animation=True)
    for k, f in enumerate(marcos):
        os.replace(os.path.join(carpeta, 'r_%04d.png' % f), os.path.join(carpeta, 'f_%03d.png' % k))
    fps_clip = sc.render.fps / sc.render.fps_base
    json.dump({
        'clip': nombre, 'fbx': '%s + %s' % (ata, vic), 'contra': quien_recibe,
        'fps': round(fps_clip / A.paso, 3), 'fps_clip': round(fps_clip, 3), 'paso': A.paso,
        'fotogramas': len(marcos), 'ancho': res_x, 'alto': res_y, 'px_por_metro': px,
        'inclinacion': A.inclinacion, 'giro': yaw, 'ancla_pies': a_pixel(Vector((0.0, 0.0, 0.0))),
        'impactos': [], 'puntos': puntos,
    }, open(os.path.join(carpeta, 'clip.json'), 'w', encoding='utf-8'), ensure_ascii=False)
    limpiar_copia(copias)


def limpiar_copia(copias):
    """Fuera la copia: el luchador vuelve a estar solo."""
    for c in copias:
        for mm in (c.data.materials if c.type == 'MESH' else []):
            if mm is not None:
                mm.use_fake_user = False
        bpy.data.objects.remove(c, do_unlink=True)
    conservar_volumen(True)
    arm.rotation_euler = GIRO0
    arm.location = SITIO0


def medir_choques(nombre, f0, f1, copias):
    """Cuánto se mete cada luchador en el otro, fotograma a fotograma, con la
    malla del cuerpo (la única casi cerrada; calzona y guantes son láminas con
    grosor): un vértice está dentro si queda detrás de la cara más cercana del
    otro, a menos de 12 cm, y los rayos que salen de él cruzan esa malla un
    número impar de veces (dos de tres). Por pareja de huesos, lo más hondo."""
    from mathutils.bvhtree import BVHTree
    rayos = [Vector((0, 0, 1)), Vector((0.8, 0.6, 0)), Vector((-0.6, 0.8, -0.1)).normalized()]

    def dentro(arbol, p):
        impares = 0
        for d in rayos:
            n, q = 0, p
            for _ in range(16):
                loc, _, _, _ = arbol.ray_cast(q, d, 3.0)
                if loc is None:
                    break
                n += 1
                q = loc + d * 1e-4
            impares += n % 2
        return impares >= 2

    def mallas(objs):
        return [o for o in objs if o.type == 'MESH' and o.name.split('.')[0] == 'cuerpo']

    orig = mallas(arm.children_recursive)
    copia = mallas(copias)
    subs = []
    for o in orig + copia:
        for md in o.modifiers:
            if md.type == 'SUBSURF':
                subs.append((md, md.levels))
                md.levels = 0

    def grupos(o):
        nombres = {g.index: g.name.replace(PRE, '') for g in o.vertex_groups}
        out = []
        for v in o.data.vertices:
            g = max(v.groups, key=lambda x: x.weight, default=None)
            out.append(nombres.get(g.group, '?') if g else '?')
        return out

    info = {o.name: grupos(o) for o in orig + copia}

    def nube(objs, dg):
        vs, caras, quien = [], [], []
        for o in objs:
            ev = o.evaluated_get(dg)
            m = ev.to_mesh()
            base = len(vs)
            mw = ev.matrix_world
            g = info[o.name]
            for i, v in enumerate(m.vertices):
                vs.append(mw @ v.co)
                quien.append(g[i] if i < len(g) else '?')
            caras += [[base + i for i in p.vertices] for p in m.polygons]
            ev.to_mesh_clear()
        return vs, caras, quien

    res = []
    for f in range(f0, f1 + 1):
        sc.frame_set(f)
        dg = bpy.context.evaluated_depsgraph_get()
        a = nube(copia, dg)   # el que gana (la copia lleva la acción del que ataca)
        b = nube(orig, dg)
        fila = {'f': f, 'suelo_gana': round(min(v.z for v in a[0]), 3), 'suelo_pierde': round(min(v.z for v in b[0]), 3)}
        for clave, (va, _, qa), (vb, cb, qb) in (('gana_en_pierde', a, b), ('pierde_en_gana', b, a)):
            arbol = BVHTree.FromPolygons(vb, cb)
            peor = {}
            for v, q in zip(va, qa):
                loc, nor, idx, d = arbol.find_nearest(v, 0.12)
                if loc is None or (v - loc).dot(nor) >= 0 or not dentro(arbol, v):
                    continue
                otro = qb[cb[idx][0]]
                k = q + '>' + otro
                if d > peor.get(k, 0):
                    peor[k] = d
            fila[clave] = sorted(((round(d, 3), k) for k, d in peor.items()), reverse=True)[:6]
        res.append(fila)
        print('CHOQUE', f, fila['suelo_gana'], fila['suelo_pierde'], fila['gana_en_pierde'][:2], fila['pierde_en_gana'][:2],
              flush=True)
        if f in (60, f1):
            # El relieve del que pierde (sin el giro de la escena): lo más alto
            # de su cuerpo en cada cuadro de 5 cm, para saber por dónde pasar.
            giro = Matrix.Rotation(-arm.rotation_euler.z + GIRO0[2], 4, 'Z')
            rel = {}
            for v in b[0]:
                p = giro @ v
                k = (round(p.x / 0.05), round(p.y / 0.05))
                rel[k] = max(rel.get(k, -1.0), p.z)
            fila['relieve'] = {'%d,%d' % k: round(z, 3) for k, z in rel.items()}
    for md, lv in subs:
        md.levels = lv
    json.dump(res, open(A.choques, 'w', encoding='utf-8'), indent=0)


def carpeta_de(nombre):
    return ''.join(c if c.isalnum() else '_' for c in nombre.lower()).strip('_').replace('__', '_')


def leer_clips():
    trabajos = []
    for l in open(A.clips, encoding='utf-8'):
        l = l.split('#')[0].strip()
        if not l:
            continue
        if l.startswith('='):
            # = nombre | atacante | víctima | dy [| tal cual]: "tal cual" si
            # las dos acciones ya están colocadas una frente a otra (las
            # llaves, grabadas en el mismo origen): ni se gira ni se aparta.
            # "juntos G": además, los dos en la misma imagen (se tapan bien
            # uno a otro: una llave), con la escena girada G grados.
            partes = [x.strip() for x in l[1:].split('|')]
            nombre, ata, vic, dy = partes[:4]
            extra = partes[4] if len(partes) > 4 else ''
            juntos = float(extra.split()[1]) if extra.startswith('juntos') else None
            trabajos.append(('pareja', nombre, ata, vic, float(dy), not extra, juntos))
        else:
            rango = None
            if '@' in l:
                l, r_ = (x.strip() for x in l.split('@'))
                rango = tuple(int(x) for x in r_.split('-'))
            trabajos.append(('clip', l, rango))
    return trabajos


if A.medir:
    for o in bpy.data.objects:
        if o.type == 'MESH':
            o.hide_viewport = True
    # De lado: h hacia donde mira el luchador (-Y), z arriba y l de lado (+X,
    # hacia el fondo de la imagen), en metros.
    MEDIR = {'cabeza': 'Head', 'coronilla': 'HeadTop_End', 'pecho': 'Spine2', 'cadera': 'Hips',
             **{k: v for k, v in MIEMBRO.items()}}
    medidas = {}
    trabajos = []
    for tr in leer_clips():
        if tr[0] == 'clip':
            trabajos.append((tr[1], tr[1], tr[2], False, 0.0, None, 0.0))
        else:
            # La pareja: medida desde el sitio de la víctima, como su anclaje.
            _, nombre, ata, vic, dy, gira, juntos = tr
            if juntos is not None:
                # Una sola imagen: el clip se mide con el que recibe (el
                # anclaje) y "gana" con el otro, para que la cámara siga a los dos.
                trabajos.append((nombre, vic, None, False, 0.0, 0.0, juntos))
                trabajos.append((nombre + ' gana', ata, None, False, 0.0, 0.0, juntos))
                continue
            trabajos.append((nombre + ' ataca', ata, None, gira, dy, 0.0, 0.0))
            trabajos.append((nombre + ' recibe', vic, None, False, 0.0, 0.0, 0.0))
    for clave, nombre, rango, giro, dy, h_fijo, yaw in trabajos:
        f0, f1 = tramo(poner_accion(nombre, giro, dy, yaw=yaw or 0.0), rango)
        sc.frame_set(f0)
        h0 = -hueso('Hips').y if h_fijo is None else h_fijo
        l0 = hueso('Hips').x
        datos = {k: [] for k in MEDIR}
        for f in range(f0, f1 + 1):
            sc.frame_set(f)
            for k, n in MEDIR.items():
                if PRE + n not in arm.pose.bones:
                    continue
                p = hueso(n)
                datos[k].append([round(-p.y - h0, 3), round(p.z, 3), round(p.x - l0, 3)])
        medidas[clave] = {'fps': sc.render.fps / sc.render.fps_base, 'fotogramas': f1 - f0 + 1,
                           'impactos': IMPACTOS.get(nombre, []), 'puntos': datos}
        print('MEDIDO', clave, flush=True)
    json.dump(medidas, open(A.medir, 'w', encoding='utf-8'), ensure_ascii=False, separators=(',', ':'))
    print('FIN', flush=True)
    sys.exit(0)

for clave in A.personajes.split(','):
    vestir(PERSONAJES[clave])
    for tr in leer_clips():
        t = time.time()
        if tr[0] == 'clip':
            _, nombre, rango = tr
            carpeta = os.path.join(A.salida, clave, carpeta_de(nombre))
            if os.path.exists(os.path.join(carpeta, 'clip.json')):
                continue
            render_clip(nombre, carpeta, rango)
        else:
            _, nombre, ata, vic, dy, gira, juntos = tr
            if juntos is not None:
                continue
            ca = recuadro(ata, giro=gira, dy=dy)
            cv = recuadro(vic)
            caja = (min(ca[0], cv[0]), max(ca[1], cv[1]), min(ca[2], cv[2]), max(ca[3], cv[3]))
            for lado, fbx, giro, d in (('ataca', ata, gira, dy), ('recibe', vic, False, 0.0)):
                carpeta = os.path.join(A.salida, clave, '%s_%s' % (carpeta_de(nombre), lado))
                if os.path.exists(os.path.join(carpeta, 'clip.json')):
                    continue
                render_clip(fbx, carpeta, giro=giro, dy=d, caja=caja, pareja='%s %s' % (nombre, lado))
        print('HECHO %s %s %.1f s' % (clave, tr[1], time.time() - t), flush=True)

# Las parejas juntas, al final (copian al luchador y lo visten de los dos).
for clave in A.personajes.split(','):
    for tr in leer_clips():
        if tr[0] != 'pareja' or tr[6] is None:
            continue
        t = time.time()
        _, nombre, ata, vic, dy, gira, juntos = tr
        carpeta = os.path.join(A.salida, clave, carpeta_de(nombre))
        if os.path.exists(os.path.join(carpeta, 'clip.json')):
            continue
        otro = 'B' if clave == 'A' else 'A'
        render_juntos(nombre, ata, vic, juntos, clave, otro, carpeta)
        print('HECHO %s %s %.1f s' % (clave, nombre, time.time() - t), flush=True)
print('FIN', flush=True)
