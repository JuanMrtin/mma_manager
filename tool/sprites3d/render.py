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

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
ap = argparse.ArgumentParser()
ap.add_argument('--blend', required=True)
ap.add_argument('--ayudas', required=True, help='scripts_blender del traspaso (vestir.py, ojos_mat.py)')
ap.add_argument('--animaciones', required=True, help='carpeta con los FBX de Mixamo')
ap.add_argument('--clips', required=True, help='un clip por línea (nombre del FBX sin extensión)')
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


# Fuera todo lo que no es el luchador (suelos, cámaras y luces de la escena).
for o in list(bpy.data.objects):
    if o.type in ('CAMERA', 'LIGHT') or (o.type == 'MESH' and o.parent is None
                                        and o.name not in ('cuerpo', 'dedos_m', 'short', 'guante', 'correa', 'venda')
                                        and not o.name.startswith(('ojos_', 'labios_', 'hair_', 'beard_'))
                                        and not any(md.type == 'ARMATURE' for md in o.modifiers)):
        print('QUITO', o.name, o.type, flush=True)
        bpy.data.objects.remove(o, do_unlink=True)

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
    bpy.ops.import_scene.fbx(filepath=os.path.join(A.animaciones, nombre + '.fbx'))
    for o in [o for o in bpy.data.objects if o not in antes]:
        bpy.data.objects.remove(o, do_unlink=True)
    acc = [a for a in bpy.data.actions if a not in antes_a][-1]
    acc.use_fake_user = True
    ACCIONES[nombre] = acc
    return acc


def poner_accion(nombre, giro=False, dy=0.0):
    accion = cargar_accion(nombre)
    arm.animation_data_create()
    arm.animation_data.action = accion
    try:
        arm.animation_data.action_slot = accion.slots[0]
    except Exception:
        pass
    quitar_dedos_de_accion(arm)
    curvar_puños(arm)
    arm.rotation_euler = (GIRO0[0], GIRO0[1], GIRO0[2] + (math.pi if giro else 0))
    arm.location = (SITIO0[0], SITIO0[1] + dy, SITIO0[2])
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
    for f in marcos:
        sc.frame_set(f)
        puntos['cabeza'].append(a_pixel(hueso('Head')))
        puntos['pecho'].append(a_pixel(hueso('Spine2')))
        puntos['cadera'].append(a_pixel(hueso('Hips')))
    # Todo el clip en una sola llamada: fotograma a fotograma, cada render
    # se pasaba ~2 s preparándose (con 8 muestras o con 32, igual).
    sc.frame_start, sc.frame_end, sc.frame_step = f0, ultimo, A.paso
    sc.render.filepath = os.path.join(os.path.abspath(carpeta), 'r_')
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


def carpeta_de(nombre):
    return ''.join(c if c.isalnum() else '_' for c in nombre.lower()).strip('_').replace('__', '_')


def leer_clips():
    trabajos = []
    for l in open(A.clips, encoding='utf-8'):
        l = l.split('#')[0].strip()
        if not l:
            continue
        if l.startswith('='):
            nombre, ata, vic, dy = (x.strip() for x in l[1:].split('|'))
            trabajos.append(('pareja', nombre, ata, vic, float(dy)))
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
            trabajos.append((tr[1], tr[1], tr[2], False, 0.0, None))
        else:
            # La pareja: medida desde el sitio de la víctima, como su anclaje.
            _, nombre, ata, vic, dy = tr
            trabajos.append((nombre + ' ataca', ata, None, True, dy, 0.0))
            trabajos.append((nombre + ' recibe', vic, None, False, 0.0, 0.0))
    for clave, nombre, rango, giro, dy, h_fijo in trabajos:
        f0, f1 = tramo(poner_accion(nombre, giro, dy), rango)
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
            _, nombre, ata, vic, dy = tr
            ca = recuadro(ata, giro=True, dy=dy)
            cv = recuadro(vic)
            caja = (min(ca[0], cv[0]), max(ca[1], cv[1]), min(ca[2], cv[2]), max(ca[3], cv[3]))
            for lado, fbx, giro, d in (('ataca', ata, True, dy), ('recibe', vic, False, 0.0)):
                carpeta = os.path.join(A.salida, clave, '%s_%s' % (carpeta_de(nombre), lado))
                if os.path.exists(os.path.join(carpeta, 'clip.json')):
                    continue
                render_clip(fbx, carpeta, giro=giro, dy=d, caja=caja, pareja='%s %s' % (nombre, lado))
        print('HECHO %s %s %.1f s' % (clave, tr[1], time.time() - t), flush=True)
print('FIN', flush=True)
