"""El octógono y el pabellón para la pelea en tiempo real, ligeros para el móvil:
la malla de la jaula es una textura con transparencia, no geometría.

  blender -b -P tool/pelea3d/octogono.py -- --salida assets/pelea3d/
"""
import math
import random
import sys
from pathlib import Path

import bpy
from mathutils import Vector

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
SALIDA = Path(argv[argv.index('--salida') + 1]) if '--salida' in argv else Path('assets/pelea3d')
TMP = Path(bpy.app.tempdir or '.')

bpy.ops.wm.read_factory_settings(use_empty=True)


def srgb(h):
    c = [int(h[i:i + 2], 16) / 255 for i in (1, 3, 5)]
    return tuple(x / 12.92 if x <= 0.04045 else ((x + 0.055) / 1.055) ** 2.4 for x in c)


def imagen(nombre, ancho, alto, pintar):
    """Una textura pintada píxel a píxel (lista plana RGBA)."""
    im = bpy.data.images.new(nombre, ancho, alto, alpha=True)
    px = [0.0] * (ancho * alto * 4)
    pintar(px, ancho, alto)
    im.pixels = px
    im.filepath_raw = str(TMP / f'{nombre}.png')
    im.file_format = 'PNG'
    im.save()
    return im


def mat(nombre, color, rug=0.6, metal=0.0, tex=None, alfa=False, emision=None):
    m = bpy.data.materials.new(nombre)
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes['Principled BSDF']
    p.inputs['Base Color'].default_value = (*srgb(color), 1)
    p.inputs['Roughness'].default_value = rug
    p.inputs['Metallic'].default_value = metal
    if tex:
        t = nt.nodes.new('ShaderNodeTexImage')
        t.image = tex
        nt.links.new(t.outputs['Color'], p.inputs['Base Color'])
        if alfa:
            nt.links.new(t.outputs['Alpha'], p.inputs['Alpha'])
            m.blend_method = 'CLIP'
            m.alpha_threshold = 0.5
    if emision:
        p.inputs['Emission Color'].default_value = (*srgb(emision[0]), 1)
        p.inputs['Emission Strength'].default_value = emision[1]
    return m


def malla(px, w, h):
    """Rombos de alambre negro, como la valla de la jaula."""
    paso = 16
    for y in range(h):
        for x in range(w):
            a = (x + y) % paso
            b = (x - y) % paso
            alambre = a < 2 or b < 2
            i = (y * w + x) * 4
            px[i:i + 4] = (0.03, 0.03, 0.035, 1.0) if alambre else (0, 0, 0, 0)


def lona(px, w, h):
    random.seed(3)
    manchas = [(random.uniform(0, w), random.uniform(0, h), random.uniform(20, 70)) for _ in range(30)]
    for y in range(h):
        for x in range(w):
            v = 0.62 + random.uniform(-0.025, 0.025)
            for mx, my, r in manchas:
                d = ((x - mx) ** 2 + (y - my) ** 2) / (r * r)
                if d < 1:
                    v -= 0.06 * (1 - d)
            # El círculo del centro.
            d = math.hypot(x - w / 2, y - h / 2) / (w / 2)
            i = (y * w + x) * 4
            if abs(d - 0.38) < 0.012:
                px[i:i + 4] = (0.45, 0.04, 0.04, 1)
            else:
                px[i:i + 4] = (v, v * 0.985, v * 0.96, 1)


def publico(px, w, h):
    """Gradas oscuras: siluetas y luces de móvil."""
    random.seed(9)
    for y in range(h):
        for x in range(w):
            i = (y * w + x) * 4
            fila = (y // 10) % 2
            v = 0.02 + 0.015 * fila + random.uniform(0, 0.01)
            px[i:i + 4] = (v, v, v * 1.1, 1)
    for _ in range(500):
        x, y = random.randrange(w), random.randrange(h // 3, h)
        i = (y * w + x) * 4
        px[i:i + 4] = (1, 0.95, 0.85, 1)


R = 4.2
tex_malla = imagen('malla', 128, 128, malla)
tex_lona = imagen('lona', 512, 512, lona)
tex_publico = imagen('publico', 512, 128, publico)
m_malla = mat('malla', '#ffffff', rug=0.5, metal=0.6, tex=tex_malla, alfa=True)
m_lona = mat('lona', '#ffffff', rug=0.85, tex=tex_lona)
m_negro = mat('acolchado', '#0c0c0d', rug=0.4)
m_publico = mat('publico', '#ffffff', rug=1.0, tex=tex_publico)

# La lona: un octógono con sus coordenadas de textura.
bpy.ops.mesh.primitive_circle_add(vertices=8, radius=R, fill_type='NGON', rotation=(0, 0, math.pi / 8))
suelo = bpy.context.object
suelo.name = 'lona'
me = suelo.data
uv = me.uv_layers.new()
for loop in me.loops:
    co = me.vertices[loop.vertex_index].co
    uv.data[loop.index].uv = (co.x / (2 * R) + 0.5, co.y / (2 * R) + 0.5)
me.materials.append(m_lona)

for k in range(8):
    a0 = math.pi / 8 + k * math.pi / 4
    a1 = a0 + math.pi / 4
    p0 = Vector((R * math.cos(a0), R * math.sin(a0), 0))
    p1 = Vector((R * math.cos(a1), R * math.sin(a1), 0))
    medio = (p0 + p1) / 2
    largo = (p1 - p0).length
    ang = math.atan2(p1.y - p0.y, p1.x - p0.x)
    bpy.ops.mesh.primitive_plane_add(size=1, location=(medio.x, medio.y, 1.0), rotation=(math.pi / 2, 0, ang))
    pl = bpy.context.object
    pl.scale = (largo, 1.7, 1)
    bpy.ops.object.transform_apply(scale=True)
    uvl = pl.data.uv_layers[0]
    for loop in pl.data.loops:
        u, v = uvl.data[loop.index].uv
        uvl.data[loop.index].uv = (u * largo / 0.35, v * 1.7 / 0.35)
    pl.data.materials.append(m_malla)
    for z, h in ((1.85, 0.14), (0.1, 0.2)):
        bpy.ops.mesh.primitive_cube_add(location=(medio.x, medio.y, z), rotation=(0, 0, ang))
        b = bpy.context.object
        b.scale = (largo / 2, 0.07, h / 2)
        b.data.materials.append(m_negro)
    bpy.ops.mesh.primitive_cylinder_add(vertices=10, radius=0.09, depth=1.95, location=(p0.x, p0.y, 0.97))
    bpy.context.object.data.materials.append(m_negro)

# Las gradas: un cilindro hacia dentro con el público pintado.
bpy.ops.mesh.primitive_cylinder_add(vertices=32, radius=11, depth=7, location=(0, 0, 2.5), end_fill_type='NOTHING')
g = bpy.context.object
g.data.flip_normals() if hasattr(g.data, 'flip_normals') else None
g.data.materials.append(m_publico)
bpy.ops.mesh.primitive_circle_add(vertices=32, radius=11, fill_type='NGON', location=(0, 0, -0.01))
bpy.context.object.data.materials.append(mat('suelo', '#08080a', rug=0.9))

SALIDA.mkdir(parents=True, exist_ok=True)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=str(SALIDA / 'octogono.glb'), export_format='GLB', use_selection=True,
                          export_yup=True, export_materials='EXPORT', export_image_format='AUTO')
print('exportado octogono')
