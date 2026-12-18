"""Renderiza un clip de Mixamo con un solo luchador, de lado y con fondo
transparente, para los sprites de la pelea (Fase 1 de peleas-3d: prueba de
viabilidad).

Uso (Blender 5.3, el que abre lean.blend):

  blender -b --factory-startup -P tool/sprites3d/render_clip.py -- \
      --blend handoff/handoff/modelo/lean.blend \
      --ayudas handoff/handoff/scripts_blender \
      --fbx "C:/Users/.../Animaciones/Lead Jab.fbx" \
      --impactos handoff/handoff/datos/catalogo_impactos.json \
      --salida build/sprites3d/lead_jab --px-por-metro 300

Deja en --salida un PNG por fotograma (a los 30 fps del clip) y `clip.json`
con lo que necesita tool/sprites3d/atlas.py: el anclaje de los pies y dónde
está el miembro que pega en el fotograma del impacto, en píxeles.

La cámara es ortográfica, de lado y algo elevada, mirando al luchador por su
izquierda: mira a la derecha de la imagen. Así, el rival es el mismo sprite en
espejo (el espejo horizontal de una vista de lado es exacto, con cualquier
inclinación de la cámara). Todos los clips con la misma escala (píxeles por
metro), para que el luchador no cambie de tamaño de un clip a otro.

Los materiales y la luz son los del prototipo (pelea_render3.py, personaje A).
"""
import argparse
import json
import math
import os
import sys

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
ap = argparse.ArgumentParser()
ap.add_argument('--blend', required=True)
ap.add_argument('--ayudas', required=True, help='scripts_blender del traspaso (vestir.py, ojos_mat.py)')
ap.add_argument('--fbx', required=True)
ap.add_argument('--impactos', default=None)
ap.add_argument('--salida', required=True)
ap.add_argument('--px-por-metro', type=float, default=300)
ap.add_argument('--muestras', type=int, default=48)
ap.add_argument('--inclinacion', type=float, default=8, help='grados que mira hacia abajo la cámara')
ap.add_argument('--margen', type=float, default=0.18, help='metros alrededor de los huesos')
ap.add_argument('--cpu', action='store_true')
ap.add_argument('--solo', type=int, default=0, help='solo los N primeros fotogramas (pruebas)')
A = ap.parse_args(argv)

sys.path.insert(0, os.path.abspath(A.ayudas))
from vestir import curvar_puños, quitar_dedos_de_accion  # noqa: E402
import ojos_mat as OM  # noqa: E402

PRE = 'mixamorig1:'
os.makedirs(A.salida, exist_ok=True)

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


PIEL = (0.52, 0.34, 0.26, 1)
asign = {
    'cuerpo': [mat('piel', PIEL, 0.52, 0, 0.10, 0.05, 400)],
    'dedos_m': [mat('piel2', PIEL, 0.52, 0, 0.10, 0.05, 400)],
    'short': [mat('short', (0.035, 0.055, 0.15, 1), 0.45, 0.5, 0, 0.25, 260),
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

COLH = (0.075, 0.045, 0.030, 1)


def mat_fade(nombre, col):
    m = mat(nombre, col, 0.62, 0, 0, 0.35, 700)
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    at = nt.nodes.new('ShaderNodeAttribute')
    at.attribute_type = 'GEOMETRY'
    at.attribute_name = 'fade'
    mx = nt.nodes.new('ShaderNodeMix')
    mx.data_type = 'RGBA'
    sk = tuple(c * 0.66 for c in PIEL[:3]) + (1,)
    mx.inputs[6].default_value = tuple(sk[i] + (col[i] - sk[i]) * 0.15 for i in range(3)) + (1,)
    mx.inputs[7].default_value = col
    nt.links.new(at.outputs['Fac'], mx.inputs[0])
    nt.links.new(mx.outputs[2], b.inputs['Base Color'])
    return m


PELOS = ('pelo_m', 'barba_m', 'ceja_m', 'bigote_m', 'patilla_m')
for o in list(bpy.data.objects):
    if o.name.startswith(('hair_', 'beard_')) or o.name in PELOS:
        o.data.materials.clear()
        if o.name in ('ceja_m', 'bigote_m') or 'ceja' in o.name:
            c = (0.05, 0.031, 0.021, 1)
        elif o.name == 'beard_n_tres':
            c = (0.13, 0.095, 0.075, 1)
        else:
            c = COLH
        o.data.materials.append(mat_fade(o.name, c) if 'fade' in o.data.attributes else mat(o.name, c, 0.62, 0, 0, 0.35, 700))

# El personaje A del prototipo: pelo corto, barba completa, ojos y labios.
VISIBLES = {'ojos_natural_1', 'ojos_natural_-1', 'labios_natural', 'hair_ceja_natural', 'hair_n_corto', 'beard_n_completa'}
for o in bpy.data.objects:
    if o.type != 'MESH':
        continue
    if o.name.startswith(('ojos_', 'labios_', 'hair_', 'beard_')) or o.name in PELOS:
        o.hide_render = o.name not in VISIBLES
for o in bpy.data.objects:
    if o.name.startswith('ojos_') and not o.hide_render:
        OM.ojo_colores(o.data.materials[0], PIEL, (0.10, 0.055, 0.03, 1))
    if o.name.startswith('labios_') and not o.hide_render:
        OM.labios_colores(o.data.materials[0], PIEL, None)
print('VISTOS', sorted(o.name for o in bpy.data.objects if o.type == 'MESH' and not o.hide_render), flush=True)
# Fuera todo lo que no es el luchador (suelos, cámaras y luces de la escena).
for o in list(bpy.data.objects):
    if o.type in ('CAMERA', 'LIGHT') or (o.type == 'MESH' and o.parent is None and o.name not in asign
                                        and not o.name.startswith(('ojos_', 'labios_', 'hair_', 'beard_'))
                                        and not any(md.type == 'ARMATURE' for md in o.modifiers)):
        print('QUITO', o.name, o.type, flush=True)
        bpy.data.objects.remove(o, do_unlink=True)

# ── El render ────────────────────────────────────────────────────────────────
sc = bpy.context.scene
sc.render.engine = 'CYCLES'
sc.cycles.samples = A.muestras
sc.cycles.use_denoising = True
if not A.cpu:
    prefs = bpy.context.preferences.addons['cycles'].preferences
    for tipo in ('CUDA', 'OPTIX'):
        try:
            prefs.compute_device_type = tipo
            prefs.get_devices()
            if any(d.type == tipo for d in prefs.devices):
                for d in prefs.devices:
                    d.use = d.type == tipo
                sc.cycles.device = 'GPU'
                print('GPU', tipo, [d.name for d in prefs.devices if d.use], flush=True)
                break
        except TypeError:
            continue
sc.render.film_transparent = True
sc.render.image_settings.file_format = 'PNG'
sc.render.image_settings.color_mode = 'RGBA'
sc.render.image_settings.color_depth = '8'
sc.view_settings.view_transform = 'Standard'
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

# ── El clip ──────────────────────────────────────────────────────────────────
antes = set(bpy.data.objects)
antes_a = set(bpy.data.actions)
bpy.ops.import_scene.fbx(filepath=os.path.abspath(A.fbx))
nuevos = [o for o in bpy.data.objects if o not in antes]
accion = [a for a in bpy.data.actions if a not in antes_a][-1]
for o in nuevos:
    bpy.data.objects.remove(o, do_unlink=True)
accion.use_fake_user = True
arm.animation_data_create()
arm.animation_data.action = accion
try:
    arm.animation_data.action_slot = accion.slots[0]
except Exception:
    pass
quitar_dedos_de_accion(arm)
curvar_puños(arm)
f0, f1 = (int(round(x)) for x in accion.frame_range)
nombre_clip = os.path.splitext(os.path.basename(A.fbx))[0]
print('CLIP', nombre_clip, f0, f1, flush=True)


def hueso(n):
    return arm.matrix_world @ arm.pose.bones[PRE + n].head


# El recuadro del clip entero, con los huesos de las puntas.
PUNTAS = ['Hips', 'Head', 'HeadTop_End', 'LeftHand', 'RightHand', 'LeftHandMiddle1', 'RightHandMiddle1',
          'LeftFoot', 'RightFoot', 'LeftToeBase', 'RightToeBase', 'LeftToe_End', 'RightToe_End',
          'LeftForeArm', 'RightForeArm', 'LeftLeg', 'RightLeg', 'LeftShoulder', 'RightShoulder']
PUNTAS = [n for n in PUNTAS if PRE + n in arm.pose.bones]
ys, zs = [], []
for f in range(f0, f1 + 1):
    sc.frame_set(f)
    for n in PUNTAS:
        p = hueso(n)
        ys.append(p.y)
        zs.append(p.z)
m = A.margen
y_min, y_max = min(ys) - m, max(ys) + m
z_min, z_max = 0.0 - 0.04, max(zs) + m
inc = math.radians(A.inclinacion)
# Con la cámara inclinada, la altura que se ve crece un poco por la
# profundidad del luchador (unos ±0,4 m).
alto_m = (z_max - z_min) * math.cos(inc) + 0.8 * math.sin(inc)
ancho_m = y_max - y_min
px = A.px_por_metro
res_x = int(math.ceil(ancho_m * px / 2) * 2)
res_y = int(math.ceil(alto_m * px / 2) * 2)
cam_d = bpy.data.cameras.new('cam')
cam_d.type = 'ORTHO'
cam_d.ortho_scale = max(ancho_m, alto_m)
cam = bpy.data.objects.new('cam', cam_d)
sc.collection.objects.link(cam)
cy, cz = (y_min + y_max) / 2, (z_min + z_max) / 2
dist = 10.0
cam.location = (-dist * math.cos(inc), cy, cz + dist * math.sin(inc))
# Mira hacia +X; inclinada hacia abajo. La derecha de la imagen es -Y, hacia
# donde mira el luchador.
cam.rotation_euler = (math.pi / 2 - inc, 0, -math.pi / 2)
sc.camera = cam
sc.render.resolution_x, sc.render.resolution_y = res_x, res_y
sc.render.resolution_percentage = 100
print('CAMARA', res_x, res_y, 'ortho %.3f' % cam_d.ortho_scale, flush=True)


def a_pixel(p):
    v = world_to_camera_view(sc, cam, p)
    return [round(v.x * res_x, 1), round((1 - v.y) * res_y, 1)]


sc.frame_set(f0)
cad = hueso('Hips')
ancla = a_pixel(Vector((cad.x, cad.y, 0.0)))

impactos = []
if A.impactos and os.path.exists(A.impactos):
    cat = json.load(open(A.impactos, encoding='utf-8'))
    MIEMBRO = {'puno_L': 'LeftHandMiddle1', 'puno_R': 'RightHandMiddle1', 'pie_L': 'LeftToeBase', 'pie_R': 'RightToeBase',
               'rod_L': 'LeftLeg', 'rod_R': 'RightLeg', 'codo_L': 'LeftForeArm', 'codo_R': 'RightForeArm'}
    for im in cat.get(nombre_clip, []):
        sc.frame_set(f0 + im['f'] - 1)
        impactos.append({**im, 'px': a_pixel(hueso(MIEMBRO[im['limb']]))})

# ── Fotogramas ───────────────────────────────────────────────────────────────
ultimo = f1 if not A.solo else min(f1, f0 + A.solo - 1)
for f in range(f0, ultimo + 1):
    sc.frame_set(f)
    sc.render.filepath = os.path.join(os.path.abspath(A.salida), 'f_%03d.png' % (f - f0))
    bpy.ops.render.render(write_still=True)
    print('FOTOGRAMA', f - f0, flush=True)

json.dump({
    'clip': nombre_clip,
    'fps': round(sc.render.fps / sc.render.fps_base, 3),
    'fotogramas': ultimo - f0 + 1,
    'ancho': res_x,
    'alto': res_y,
    'px_por_metro': px,
    'inclinacion': A.inclinacion,
    'ancla_pies': ancla,
    'impactos': impactos,
}, open(os.path.join(A.salida, 'clip.json'), 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('FIN', nombre_clip, flush=True)
