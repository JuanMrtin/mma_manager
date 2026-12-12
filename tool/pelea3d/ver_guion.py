"""Hoja de fotogramas de un guion en 3D, para revisarlo:

  blender -b -P tool/pelea3d/ver_guion.py -- --desde assets/pelea3d/ --guion ko_cruzado --salida build/guion.png [--video]
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index('--') + 1:]
DESDE = Path(argv[argv.index('--desde') + 1])
GUION = argv[argv.index('--guion') + 1]
SALIDA = argv[argv.index('--salida') + 1]
A = argv[argv.index('--actor') + 1] if '--actor' in argv else 'a'
R = argv[argv.index('--receptor') + 1] if '--receptor' in argv else 'b'

bpy.ops.wm.read_factory_settings(use_empty=True)
esc = bpy.context.scene
bpy.ops.import_scene.gltf(filepath=str(DESDE / 'octogono.glb'))
largo = 0
for clave, rol in ((A, 'a'), (R, 'r')):
    antes = set(bpy.data.objects)
    acciones_antes = set(bpy.data.actions)
    bpy.ops.import_scene.gltf(filepath=str(DESDE / f'luchador_{clave}.glb'))
    nuevas = [a for a in bpy.data.actions if a not in acciones_antes]
    arm = next(o for o in bpy.data.objects if o not in antes and o.type == 'ARMATURE')
    acc = next(a for a in nuevas if a.name.split('_luchador')[0] == f'{GUION}_{rol}' or a.name.startswith(f'{GUION}_{rol}'))
    for t in arm.animation_data.nla_tracks:
        t.mute = True
    arm.animation_data.action = acc
    largo = max(largo, int(acc.frame_range[1]))

bpy.ops.object.light_add(type='AREA', location=(0, 0, 6))
bpy.context.object.data.energy = 2500
bpy.context.object.data.size = 4
bpy.ops.object.light_add(type='SPOT', location=(0.5, -4, 4))
s = bpy.context.object
s.data.energy = 4000
s.rotation_euler = (Vector((0, 0, 1)) - s.location).to_track_quat('-Z', 'Y').to_euler()
bpy.ops.object.camera_add(location=(0.2, -3.6, 1.5))
cam = bpy.context.object
cam.data.lens = 30
cam.rotation_euler = (Vector((0.2, 0, 0.8)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
esc.camera = cam
w = bpy.data.worlds.new('w')
esc.world = w
w.use_nodes = True
w.node_tree.nodes['Background'].inputs['Color'].default_value = (0.03, 0.03, 0.035, 1)
esc.render.engine = 'BLENDER_EEVEE_NEXT'
esc.eevee.taa_render_samples = 16
esc.view_settings.view_transform = 'AgX'

if '--video' in argv:
    esc.render.resolution_x, esc.render.resolution_y = 960, 540
    esc.frame_start, esc.frame_end = 1, largo
    esc.render.fps = 30
    esc.render.image_settings.file_format = 'FFMPEG'
    esc.render.ffmpeg.format = 'MPEG4'
    esc.render.ffmpeg.codec = 'H264'
    esc.render.filepath = SALIDA
    bpy.ops.render.render(animation=True)
else:
    esc.render.resolution_x, esc.render.resolution_y = 480, 270
    fotos = [1 + round(k * (largo - 1) / 7) for k in range(8)]
    rutas = []
    for f in fotos:
        esc.frame_set(f)
        esc.render.filepath = f'{SALIDA}_{f}.png'
        bpy.ops.render.render(write_still=True)
        rutas.append(esc.render.filepath)
    hoja = bpy.data.images.new('hoja', 960, 1080)
    px = [0.0] * (960 * 1080 * 4)
    for k, r in enumerate(rutas):
        im = bpy.data.images.load(r)
        p = list(im.pixels)
        ox, oy = (k % 2) * 480, (3 - k // 2) * 270
        for y in range(270):
            fila = p[y * 480 * 4:(y + 1) * 480 * 4]
            i = ((oy + y) * 960 + ox) * 4
            px[i:i + 480 * 4] = fila
    hoja.pixels = px
    hoja.filepath_raw = SALIDA
    hoja.file_format = 'PNG'
    hoja.save()
