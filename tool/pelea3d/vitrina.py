"""Una foto de todos los luchadores exportados, en fila y en guardia, para revisarlos.

  blender -b -P tool/pelea3d/vitrina.py -- --desde assets/pelea3d/ --salida build/vitrina.png [--accion guardia] [--fotograma 1]
"""
import math
import sys
from pathlib import Path

import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
DESDE = Path(argv[argv.index('--desde') + 1])
SALIDA = argv[argv.index('--salida') + 1]
ACCION = argv[argv.index('--accion') + 1] if '--accion' in argv else 'guardia'
FOTOGRAMA = int(argv[argv.index('--fotograma') + 1]) if '--fotograma' in argv else 1

bpy.ops.wm.read_factory_settings(use_empty=True)
esc = bpy.context.scene
glbs = sorted(DESDE.glob('luchador_*.glb'))
for k, g in enumerate(glbs):
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(g))
    nuevos = [o for o in bpy.data.objects if o not in antes]
    raiz = [o for o in nuevos if o.parent is None]
    for o in raiz:
        o.location.x += (k - (len(glbs) - 1) / 2) * 0.95
        o.rotation_euler.z += math.radians(-25)
    for o in nuevos:
        if o.type == 'ARMATURE' and o.animation_data:
            acc = bpy.data.actions.get(ACCION) or next((a for a in bpy.data.actions if a.name.startswith(ACCION)), None)
            for a in bpy.data.actions:
                if a.name.startswith(ACCION) and o.name.split('.')[0] in a.name or a.name == ACCION:
                    acc = a
            if acc:
                o.animation_data.action = acc
            for t in o.animation_data.nla_tracks:
                t.mute = True

bpy.ops.mesh.primitive_plane_add(size=30)
suelo = bpy.context.object
m = bpy.data.materials.new('suelo')
m.use_nodes = True
m.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.25, 0.24, 0.23, 1)
suelo.data.materials.append(m)

for pos, e, c in (((0, -4, 6), 900, (1, 0.95, 0.9)), ((-5, 3, 4), 600, (0.7, 0.8, 1)), ((5, 3, 4), 600, (1, 0.85, 0.7))):
    bpy.ops.object.light_add(type='AREA', location=pos)
    l = bpy.context.object
    l.data.energy = e
    l.data.size = 4
    l.data.color = c
    l.rotation_euler = (Vector((0, 0, 1)) - l.location).to_track_quat('-Z', 'Y').to_euler()
w = bpy.data.worlds.new('w')
esc.world = w
w.use_nodes = True
w.node_tree.nodes['Background'].inputs['Color'].default_value = (0.02, 0.02, 0.025, 1)

bpy.ops.object.camera_add(location=(0, -7.2, 1.35))
cam = bpy.context.object
cam.data.lens = 32
cam.rotation_euler = (Vector((0, 0, 1.0)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
esc.camera = cam
esc.frame_set(FOTOGRAMA)
esc.render.engine = 'BLENDER_EEVEE_NEXT'
esc.eevee.taa_render_samples = 24
esc.render.resolution_x, esc.render.resolution_y = 1600, 700
esc.view_settings.view_transform = 'AgX'
esc.render.filepath = SALIDA
bpy.ops.render.render(write_still=True)
