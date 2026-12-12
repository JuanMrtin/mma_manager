"""Ver los luchadores sin exportar: arma los dos en Blender, les pone un guion
(o un movimiento de la biblioteca) y saca una hoja de fotogramas o un vídeo.

  blender -b -P tool/pelea3d/foto.py -- --guion ko_cruzado --salida build/g.png [--video] [--octogono ruta.glb]
  blender -b -P tool/pelea3d/foto.py -- --mov jab,cruzado,gancho,ko --salida build/m.png
"""
import sys
from pathlib import Path

import bpy
from mathutils import Vector

sys.path.insert(0, str(Path(__file__).parent))
import luchador as L  # noqa: E402

argv = L.argv
SALIDA = str(Path(argv[argv.index('--salida') + 1]).resolve())
GUION = argv[argv.index('--guion') + 1] if '--guion' in argv else None
MOVS = argv[argv.index('--mov') + 1].split(',') if '--mov' in argv else []
OCTO = argv[argv.index('--octogono') + 1] if '--octogono' in argv else None
if GUION and '--guiones' not in argv:
    argv += ['--guiones', GUION]

bpy.ops.wm.read_factory_settings(use_empty=True)
esc = bpy.context.scene
armas = []
for clave in ('a', 'b'):
    obj, arm = L.cuerpo(f'luchador_{clave}', L.ASPECTOS[clave])
    L.guantes(arm, clave)
    arm.animation_data_create()
    armas.append(arm)
    if not GUION:
        break
largo = 1
if GUION:
    for arm, rol in zip(armas, 'ar'):
        L.guiones(arm)
        for t in arm.animation_data.nla_tracks:
            t.mute = True
        acc = bpy.data.actions[f'{GUION}_{rol}']
        arm.animation_data.action = acc
        largo = max(largo, int(acc.frame_range[1]))
else:
    arm = armas[0]
    L.movimientos(arm)
    # Uno detrás de otro, con un hueco: una tira NLA por movimiento.
    for t in arm.animation_data.nla_tracks:
        t.mute = t.name not in MOVS
    inicio = 1
    for nombre in MOVS:
        pista = arm.animation_data.nla_tracks[nombre]
        tira = pista.strips[0]
        dur = tira.frame_end - tira.frame_start
        tira.frame_start = inicio if inicio < tira.frame_start else tira.frame_start
        tira.frame_end = tira.frame_start + dur
        tira.frame_start = inicio
        tira.frame_end = inicio + dur
        tira.extrapolation = 'NOTHING'
        inicio += int(dur) + 8
    largo = inicio

if OCTO:
    bpy.ops.import_scene.gltf(filepath=OCTO)
else:
    bpy.ops.mesh.primitive_plane_add(size=12)
    suelo = bpy.context.object
    suelo.data.materials.append(L.mat('lona', '#d9d6cf', rug=0.8))

bpy.ops.object.light_add(type='AREA', location=(0, 0, 6))
bpy.context.object.data.energy = 2500
bpy.context.object.data.size = 4
bpy.ops.object.light_add(type='SPOT', location=(0.5, -4, 4))
s = bpy.context.object
s.data.energy = 4000
s.rotation_euler = (Vector((0, 0, 1)) - s.location).to_track_quat('-Z', 'Y').to_euler()
CERCA = '--cerca' in argv
if CERCA:
    ojo, foco = (0.9, -2.3, 1.3), (0.4, 0, 0.25)
elif GUION:
    ojo, foco = (0.4, -3.8, 1.6), (0.3, 0, 0.7)
else:
    ojo, foco = (2.2, -2.8, 1.5), (0, 0, 0.9)
bpy.ops.object.camera_add(location=ojo)
cam = bpy.context.object
cam.data.lens = 30
cam.rotation_euler = (Vector(foco) - cam.location).to_track_quat('-Z', 'Y').to_euler()
esc.camera = cam
w = bpy.data.worlds.new('w')
esc.world = w
w.use_nodes = True
w.node_tree.nodes['Background'].inputs['Color'].default_value = (0.05, 0.05, 0.055, 1)
esc.render.engine = 'BLENDER_EEVEE_NEXT'
esc.eevee.taa_render_samples = 8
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
    n = int(argv[argv.index('--n') + 1]) if '--n' in argv else 8
    esc.render.resolution_x, esc.render.resolution_y = 480, 270
    fotos = [1 + round(k * (largo - 1) / (n - 1)) for k in range(n)]
    if '--fotogramas' in argv:
        fotos = [int(x) for x in argv[argv.index('--fotogramas') + 1].split(',')]
        n = len(fotos)
    rutas = []
    for f in fotos:
        esc.frame_set(f)
        esc.render.filepath = f'{SALIDA}_{f}.png'
        bpy.ops.render.render(write_still=True)
        rutas.append(esc.render.filepath)
    filas = (n + 1) // 2
    hoja = bpy.data.images.new('hoja', 960, 270 * filas)
    px = [0.0] * (960 * 270 * filas * 4)
    for k, r in enumerate(rutas):
        im = bpy.data.images.load(r)
        p = list(im.pixels)
        ox, oy = (k % 2) * 480, (filas - 1 - k // 2) * 270
        for y in range(270):
            i = ((oy + y) * 960 + ox) * 4
            px[i:i + 480 * 4] = p[y * 480 * 4:(y + 1) * 480 * 4]
    hoja.pixels = px
    hoja.filepath_raw = SALIDA
    hoja.file_format = 'PNG'
    hoja.save()
    for r in rutas:
        Path(r).unlink(missing_ok=True)
print('foto hecha', SALIDA)
