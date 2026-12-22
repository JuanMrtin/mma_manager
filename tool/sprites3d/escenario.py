"""El escenario de los luchadores en 3D, renderizado en Blender.

Con la cámara de los luchadores (render.py: de lado, mira hacia +X, la derecha
de la imagen es -Y, inclinada los mismos grados), pero con perspectiva, como
una cámara de televisión a --distancia metros: en el plano de los luchadores
mide lo mismo que la de ellos (los pies cuadran), y lo de detrás se ve más
pequeño, como de verdad. Sin perspectiva, la reja del fondo salía del tamaño
de los luchadores y la jaula parecía enorme. Salen dos capas:

- jaula.png (con transparencia): la lona del octógono con su logo, la jaula de
  atrás y de los lados y el suelo hasta la banda de luces. Va con la escena.
- lejos.png: el pabellón (banda de luces, gradas con público, focos y sus haces).
  Va detrás y se mueve menos con la cámara (paralaje); empaquetar.py lo
  desenfoca, como una cámara de televisión enfocada en la jaula.

Y escenario.json con los píxeles por metro y el píxel del centro de la lona
(donde están los pies de los luchadores) de cada capa.

    blender -b --factory-startup -P tool/sprites3d/escenario.py -- \\
        --salida build/sprites3d/escenario --fuente assets/fonts/Oswald-Bold.ttf

Ninguna marca real: en la lona, BESTAR (el juego) y, en las lonas de la reja,
en el faldón y en la lona, los patrocinadores inventados del propio juego
(kMarcasDePeleadores y kMarcasDeGimnasio): ni bebidas ni suplementos.
"""
import argparse
import json
import math
import os
import random
import sys

import bpy
from bpy_extras.object_utils import world_to_camera_view
from mathutils import Vector

argv = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else []
ap = argparse.ArgumentParser()
ap.add_argument('--salida', required=True)
ap.add_argument('--fuente', required=True, help='Oswald-Bold.ttf, la de los titulares del juego')
ap.add_argument('--inclinacion', type=float, default=8, help='la misma que render.py')
ap.add_argument('--distancia', type=float, default=11, help='de la cámara al centro de la lona, en metros')
ap.add_argument('--px-jaula', type=float, default=240)
ap.add_argument('--px-lejos', type=float, default=120)
ap.add_argument('--muestras', type=int, default=64)
# Lo que se ve, en metros de la imagen: a lo ancho (±) y de abajo arriba,
# medido desde la altura en pantalla del centro de la lona.
ap.add_argument('--ancho', type=float, default=5.6)
ap.add_argument('--abajo', type=float, default=-1.7)
ap.add_argument('--arriba', type=float, default=4.3)
ap.add_argument('--solo', default='', help='jaula o lejos (pruebas)')
A = ap.parse_args(argv)
os.makedirs(A.salida, exist_ok=True)
random.seed(7)

INC = math.radians(A.inclinacion)
R = 4.6           # radio del octógono (a las esquinas), unos 9 m de lado a lado
ALTO_REJA = 1.75   # como la de una jaula de verdad (5 pies y 9 pulgadas)

# ── Escena vacía ─────────────────────────────────────────────────────────────
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o, do_unlink=True)
sc = bpy.context.scene
motores = {e.identifier for e in bpy.types.RenderSettings.bl_rna.properties['engine'].enum_items}
sc.render.engine = 'BLENDER_EEVEE' if 'BLENDER_EEVEE' in motores else 'BLENDER_EEVEE_NEXT'
sc.eevee.taa_render_samples = A.muestras
for k, v in (('use_shadows', True), ('use_raytracing', True), ('volumetric_end', 80.0),
             ('volumetric_tile_size', '4'), ('use_volumetric_shadows', True)):
    if hasattr(sc.eevee, k):
        try:
            setattr(sc.eevee, k, v)
        except Exception:
            pass
sc.view_settings.view_transform = 'Standard'
sc.render.image_settings.file_format = 'PNG'
sc.render.image_settings.color_mode = 'RGBA'
sc.render.image_settings.color_depth = '8'
sc.render.resolution_percentage = 100

capas = {'jaula': bpy.data.collections.new('jaula'), 'lejos': bpy.data.collections.new('lejos')}
for c in capas.values():
    sc.collection.children.link(c)


def poner(o, capa):
    capas[capa].objects.link(o)
    return o


def malla(nombre, verts, caras, capa, material):
    me = bpy.data.meshes.new(nombre)
    me.from_pydata(verts, [], caras)
    me.update()
    o = bpy.data.objects.new(nombre, me)
    o.data.materials.append(material)
    return poner(o, capa)


# ── Materiales ───────────────────────────────────────────────────────────────
def principled(nombre, col, rough=0.5, metal=0.0, emision=None, fuerza=0.0):
    m = bpy.data.materials.new(nombre)
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*col, 1)
    b.inputs['Roughness'].default_value = rough
    b.inputs['Metallic'].default_value = metal
    if emision is not None:
        b.inputs['Emission Color'].default_value = (*emision, 1)
        b.inputs['Emission Strength'].default_value = fuerza
    return m


def con_ruido(m, escala, fuerza=0.15, oscurece=0.25):
    """Tela o goma: un poco de grano en el color y el relieve."""
    nt = m.node_tree
    b = nt.nodes['Principled BSDF']
    ru = nt.nodes.new('ShaderNodeTexNoise')
    ru.inputs['Scale'].default_value = escala
    ru.inputs['Detail'].default_value = 6
    mx = nt.nodes.new('ShaderNodeMix')
    mx.data_type = 'RGBA'
    mx.blend_type = 'MULTIPLY'
    mx.inputs['Factor'].default_value = oscurece
    mx.inputs['A'].default_value = b.inputs['Base Color'].default_value
    nt.links.new(ru.outputs['Fac'], mx.inputs['B'])
    nt.links.new(mx.outputs['Result'], b.inputs['Base Color'])
    bp = nt.nodes.new('ShaderNodeBump')
    bp.inputs['Strength'].default_value = fuerza
    nt.links.new(ru.outputs['Fac'], bp.inputs['Height'])
    nt.links.new(bp.outputs['Normal'], b.inputs['Normal'])
    return m


LONA = con_ruido(principled('lona', (0.026, 0.025, 0.026), 0.85), 260, 0.08, 0.35)
SUELO = principled('suelo', (0.004, 0.004, 0.005), 0.7)
ORO = principled('oro', (0.85, 0.62, 0.16), 0.35, 0.8)
PINTURA_ORO = principled('pintura_oro', (0.30, 0.21, 0.06), 0.7, 0.15)
NEGRO = principled('negro', (0.015, 0.015, 0.017), 0.3, 0.5)
ROJO = con_ruido(principled('acolchado_rojo', (0.55, 0.02, 0.03), 0.35), 40, 0.05, 0.15)
FALDON = con_ruido(principled('faldon', (0.03, 0.03, 0.035), 0.45), 40, 0.05, 0.2)


def malla_de_reja():
    """La malla de rombos de la jaula: alambre negro y el resto transparente,
    hecha con nodos (sin imágenes)."""
    m = bpy.data.materials.new('reja')
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    sal = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    bsdf.inputs['Base Color'].default_value = (0.04, 0.04, 0.045, 1)
    bsdf.inputs['Metallic'].default_value = 0.8
    bsdf.inputs['Roughness'].default_value = 0.4
    tr = nt.nodes.new('ShaderNodeBsdfTransparent')
    mezcla = nt.nodes.new('ShaderNodeMixShader')
    coord = nt.nodes.new('ShaderNodeTexCoord')
    mp = nt.nodes.new('ShaderNodeMapping')
    mp.inputs['Rotation'].default_value = (0, 0, math.radians(45))
    mp.inputs['Scale'].default_value = (14, 14, 1)  # rombos de ~7 cm (en UV de 1 m)
    nt.links.new(coord.outputs['UV'], mp.inputs['Vector'])
    sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    nt.links.new(mp.outputs['Vector'], sep.inputs['Vector'])
    lineas = []
    for eje in ('X', 'Y'):
        fr = nt.nodes.new('ShaderNodeMath')
        fr.operation = 'FRACT'
        nt.links.new(sep.outputs[eje], fr.inputs[0])
        # Distancia a la línea más cercana (0 en el alambre).
        cen = nt.nodes.new('ShaderNodeMath')
        cen.operation = 'SUBTRACT'
        cen.inputs[1].default_value = 0.5
        nt.links.new(fr.outputs[0], cen.inputs[0])
        ab = nt.nodes.new('ShaderNodeMath')
        ab.operation = 'ABSOLUTE'
        nt.links.new(cen.outputs[0], ab.inputs[0])
        lin = nt.nodes.new('ShaderNodeMath')
        lin.operation = 'GREATER_THAN'
        lin.inputs[1].default_value = 0.43
        nt.links.new(ab.outputs[0], lin.inputs[0])
        lineas.append(lin)
    mx = nt.nodes.new('ShaderNodeMath')
    mx.operation = 'MAXIMUM'
    nt.links.new(lineas[0].outputs[0], mx.inputs[0])
    nt.links.new(lineas[1].outputs[0], mx.inputs[1])
    nt.links.new(mx.outputs[0], mezcla.inputs['Fac'])
    nt.links.new(tr.outputs[0], mezcla.inputs[1])
    nt.links.new(bsdf.outputs[0], mezcla.inputs[2])
    nt.links.new(mezcla.outputs[0], sal.inputs['Surface'])
    for k, v in (('blend_method', 'HASHED'), ('surface_render_method', 'DITHERED')):
        if hasattr(m, k):
            try:
                setattr(m, k, v)
            except Exception:
                pass
    return m


REJA = malla_de_reja()


def banda_de_luces():
    """La banda de LED que rodea el octógono: flechas naranjas sobre rojo."""
    m = bpy.data.materials.new('banda')
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    sal = nt.nodes.new('ShaderNodeOutputMaterial')
    em = nt.nodes.new('ShaderNodeEmission')
    coord = nt.nodes.new('ShaderNodeTexCoord')
    sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    nt.links.new(coord.outputs['UV'], sep.inputs['Vector'])
    # v en [0,1] a lo alto; la flecha: fract(u*k + |v - 0.5|) < 0.35
    ab = nt.nodes.new('ShaderNodeMath'); ab.operation = 'SUBTRACT'; ab.inputs[1].default_value = 0.5
    nt.links.new(sep.outputs['Y'], ab.inputs[0])
    ab2 = nt.nodes.new('ShaderNodeMath'); ab2.operation = 'ABSOLUTE'
    nt.links.new(ab.outputs[0], ab2.inputs[0])
    k = nt.nodes.new('ShaderNodeMath'); k.operation = 'MULTIPLY'; k.inputs[1].default_value = 9.0
    nt.links.new(sep.outputs['X'], k.inputs[0])
    su = nt.nodes.new('ShaderNodeMath'); su.operation = 'ADD'
    nt.links.new(k.outputs[0], su.inputs[0])
    nt.links.new(ab2.outputs[0], su.inputs[1])
    fr = nt.nodes.new('ShaderNodeMath'); fr.operation = 'FRACT'
    nt.links.new(su.outputs[0], fr.inputs[0])
    fl = nt.nodes.new('ShaderNodeMath'); fl.operation = 'LESS_THAN'; fl.inputs[1].default_value = 0.32
    nt.links.new(fr.outputs[0], fl.inputs[0])
    mx = nt.nodes.new('ShaderNodeMix'); mx.data_type = 'RGBA'
    mx.inputs['A'].default_value = (0.45, 0.02, 0.02, 1)
    mx.inputs['B'].default_value = (1.0, 0.42, 0.05, 1)
    nt.links.new(fl.outputs[0], mx.inputs['Factor'])
    nt.links.new(mx.outputs['Result'], em.inputs['Color'])
    em.inputs['Strength'].default_value = 1.3
    nt.links.new(em.outputs[0], sal.inputs['Surface'])
    return m


BANDA = banda_de_luces()

# ── Geometría ────────────────────────────────────────────────────────────────
# Las esquinas del octógono, con un lado plano de cara a la cámara (en -X).
ESQ = [(R * math.cos(math.radians(22.5 + 45 * k)), R * math.sin(math.radians(22.5 + 45 * k))) for k in range(8)]


def octogono(nombre, radio, z, capa, material, uv=False):
    vs = [(radio * math.cos(math.radians(22.5 + 45 * k)), radio * math.sin(math.radians(22.5 + 45 * k)), z) for k in range(8)]
    return malla(nombre, vs, [list(range(8))], capa, material)


def anillo(nombre, r0, r1, z, capa, material):
    vs = []
    for k in range(8):
        a = math.radians(22.5 + 45 * k)
        vs += [(r0 * math.cos(a), r0 * math.sin(a), z), (r1 * math.cos(a), r1 * math.sin(a), z)]
    caras = [[2 * k, 2 * k + 1, (2 * k + 3) % 16, (2 * k + 2) % 16] for k in range(8)]
    return malla(nombre, vs, caras, capa, material)


def cilindro(nombre, p0, p1, radio, capa, material):
    p0, p1 = Vector(p0), Vector(p1)
    bpy.ops.mesh.primitive_cylinder_add(vertices=24, radius=radio, depth=(p1 - p0).length,
                                        location=(p0 + p1) / 2)
    o = bpy.context.active_object
    o.rotation_euler = (p1 - p0).to_track_quat('Z', 'Y').to_euler()
    o.name = nombre
    o.data.materials.append(material)
    bpy.ops.object.shade_smooth()
    for c in o.users_collection:
        c.objects.unlink(o)
    return poner(o, capa)


def caja(nombre, centro, tam, capa, material, giro=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=centro)
    o = bpy.context.active_object
    o.scale = tam
    o.rotation_euler = (0, 0, giro)
    o.name = nombre
    o.data.materials.append(material)
    for c in o.users_collection:
        c.objects.unlink(o)
    return poner(o, capa)


# El suelo y la lona.
malla('suelo', [(-14, -16, -0.02), (6.3, -16, -0.02), (6.3, 16, -0.02), (-14, 16, -0.02)], [[0, 1, 2, 3]], 'jaula', SUELO)
octogono('lona', R, 0.0, 'jaula', LONA)
anillo('borde_oro', R - 0.32, R - 0.26, 0.002, 'jaula', PINTURA_ORO)
BLANCO_LONA = principled('blanco_lona', (0.16, 0.15, 0.14), 0.85)
anillo('logo_fuera', 1.35, 1.43, 0.002, 'jaula', PINTURA_ORO)
anillo('logo_dentro', 1.22, 1.25, 0.002, 'jaula', PINTURA_ORO)
fuente = bpy.data.fonts.load(os.path.abspath(A.fuente))
cu = bpy.data.curves.new('logo', 'FONT')
cu.body = 'BESTAR'
cu.font = fuente
cu.align_x = 'CENTER'
cu.align_y = 'CENTER'
cu.size = 0.62
cu.shear = 0.22
txt = bpy.data.objects.new('logo', cu)
txt.data.materials.append(PINTURA_ORO)
txt.location = (0, 0, 0.003)
# Que se lea de izquierda a derecha en la imagen (la derecha es -Y).
txt.rotation_euler = (0, 0, -math.pi / 2)
poner(txt, 'jaula')
# Los patrocinadores pintados en la lona, entre el logo y el borde.
for marca, x, y in (('OCTO SPORT', 2.75, 0.0), ('KIMURA WEAR', -2.75, 0.0),
                    ('GUANTE ROJO', 0.0, 2.75), ('RELOJES LINCE', 0.0, -2.75)):
    cu = bpy.data.curves.new('lona_' + marca, 'FONT')
    cu.body = marca
    cu.font = fuente
    cu.align_x = 'CENTER'
    cu.align_y = 'CENTER'
    cu.size = 0.34
    cu.shear = 0.18
    o = bpy.data.objects.new('lona_' + marca, cu)
    o.data.materials.append(BLANCO_LONA)
    o.location = (x, y, 0.003)
    o.rotation_euler = (0, 0, -math.pi / 2)
    poner(o, 'jaula')

BLANCO_ROTULO = principled('blanco_rotulo', (0.72, 0.69, 0.63), 0.55)
FONDO_ROTULO = con_ruido(principled('fondo_rotulo', (0.035, 0.012, 0.014), 0.6), 30, 0.05, 0.15)
ROJO_ROTULO = principled('rojo_rotulo', (0.42, 0.03, 0.02), 0.5)
ORO_ROTULO = principled('oro_rotulo', (0.85, 0.60, 0.14), 0.45)


def texto(cuerpo, tam, material, ancho_max):
    """Un rótulo en la fuente del juego, de pie sobre el plano XZ local
    (se lee hacia +X y mira a -Y), encogido si no cabe en [ancho_max]."""
    cu = bpy.data.curves.new('rotulo', 'FONT')
    cu.body = cuerpo
    cu.font = fuente
    cu.align_x = 'CENTER'
    cu.align_y = 'CENTER'
    cu.size = tam
    cu.shear = 0.18
    o = bpy.data.objects.new('rotulo_' + cuerpo, cu)
    o.data.materials.append(material)
    bpy.context.scene.collection.objects.link(o)
    bpy.context.view_layer.update()
    if o.dimensions.x > ancho_max:
        cu.size = tam * ancho_max / o.dimensions.x
    bpy.context.scene.collection.objects.unlink(o)
    return o


def de_pie(o, centro, z, hacia_dentro, lectura):
    """Coloca un rótulo de texto() de pie en [centro] a la altura [z],
    mirando [hacia_dentro] y leyéndose en la dirección [lectura]."""
    th = math.atan2(lectura[1], lectura[0])
    mira = (math.sin(th), -math.cos(th))
    if mira[0] * hacia_dentro[0] + mira[1] * hacia_dentro[1] < 0:
        th += math.pi
    o.rotation_euler = (math.pi / 2, 0, th)
    o.location = (centro[0], centro[1], z)
    return poner(o, 'jaula')


def lectura_en_imagen(a0, a1):
    """La dirección del lado que en la imagen va hacia la derecha (-Y): así
    los rótulos se leen bien desde la cámara."""
    d = (a1[0] - a0[0], a1[1] - a0[1])
    n = math.hypot(*d)
    d = (d[0] / n, d[1] / n)
    return d if d[1] < 0 or (d[1] == 0 and d[0] > 0) else (-d[0], -d[1])


# Los patrocinadores de cada lado de la reja (inventados, los del juego), de
# izquierda a derecha en la imagen; BESTAR en el del fondo.
LONAS_DE_REJA = {0: ['BESTAR'], 45: ['KIMURA WEAR', 'OCTO SPORT'], -45: ['GUANTE ROJO', 'RELOJES LINCE'],
                 90: ['TITÁN GEAR', 'VOLTIO'], -90: ['BRAVA SPORT', 'FORJA FIGHTWEAR']}

# La jaula: de los lados y de atrás (lo de delante taparía a los luchadores).
for k in range(8):
    a0, a1 = ESQ[k], ESQ[(k + 1) % 8]
    medio = math.degrees(math.atan2((a0[1] + a1[1]) / 2, (a0[0] + a1[0]) / 2))
    if abs(medio) > 100:
        continue
    # La malla, del faldón al acolchado de arriba.
    vs = [(a0[0], a0[1], 0.28), (a1[0], a1[1], 0.28), (a1[0], a1[1], ALTO_REJA - 0.05), (a0[0], a0[1], ALTO_REJA - 0.05)]
    pan = malla('reja_%d' % k, vs, [[0, 1, 2, 3]], 'jaula', REJA)
    largo = math.dist(a0, a1)
    uv = pan.data.uv_layers.new()
    for i, (u, v) in enumerate([(0, 0), (largo, 0), (largo, ALTO_REJA - 0.33), (0, ALTO_REJA - 0.33)]):
        uv.data[i].uv = (u, v)
    # Acolchado rojo arriba y faldón negro con su línea de oro abajo.
    cilindro('arriba_%d' % k, (a0[0], a0[1], ALTO_REJA), (a1[0], a1[1], ALTO_REJA), 0.10, 'jaula', ROJO)
    giro = math.atan2(a1[1] - a0[1], a1[0] - a0[0])
    c = ((a0[0] + a1[0]) / 2, (a0[1] + a1[1]) / 2)
    caja('faldon_%d' % k, (c[0], c[1], 0.14), (largo, 0.12, 0.28), 'jaula', FALDON, giro)
    caja('linea_%d' % k, (c[0] * 0.985, c[1] * 0.985, 0.285), (largo, 0.03, 0.02), 'jaula', ORO, giro)
    # Las lonas de los patrocinadores, por detrás de la malla, como en una
    # jaula de verdad; y BESTAR en el faldón.
    dentro = (-c[0] / math.hypot(*c), -c[1] / math.hypot(*c))
    lee = lectura_en_imagen(a0, a1)
    marcas = LONAS_DE_REJA.get(round(medio), [])
    trozo = (largo - 0.5) / max(1, len(marcas))
    for i, marca in enumerate(marcas):
        desp = -(largo - 0.5) / 2 + trozo * (i + 0.5)
        m = (c[0] - dentro[0] * 0.035 + lee[0] * desp, c[1] - dentro[1] * 0.035 + lee[1] * desp)
        caja('lona_%d_%d' % (k, i), (m[0], m[1], 0.62), (trozo - 0.12, 0.01, 0.46), 'jaula',
             ROJO_ROTULO if marca == 'BESTAR' else FONDO_ROTULO, giro)
        caja('lona_oro_%d_%d' % (k, i), (m[0] - dentro[0] * 0.008, m[1] - dentro[1] * 0.008, 0.62),
             (trozo - 0.06, 0.004, 0.50), 'jaula', ORO, giro)
        t = texto(marca, 0.30, ORO_ROTULO if marca == 'BESTAR' else BLANCO_ROTULO, trozo - 0.3)
        de_pie(t, (m[0] + dentro[0] * 0.012, m[1] + dentro[1] * 0.012), 0.62, dentro, lee)
    t = texto('BESTAR', 0.15, PINTURA_ORO, largo * 0.5)
    de_pie(t, (c[0] + dentro[0] * 0.065, c[1] + dentro[1] * 0.065), 0.15, dentro, lee)
for k, (x, y) in enumerate(ESQ):
    if x < -2.0:
        continue
    cilindro('poste_%d' % k, (x, y, 0), (x, y, ALTO_REJA + 0.12), 0.075, 'jaula', NEGRO)
    # La protección de oro del poste, como en el dibujo.
    cilindro('proteccion_%d' % k, (x, y, ALTO_REJA - 0.43), (x, y, ALTO_REJA - 0.19), 0.095, 'jaula', ORO)

# ── El pabellón (lejos) ──────────────────────────────────────────────────────
DISTANCIA_GRADA = 6.6
# Banda de luces alrededor, por fuera de la jaula.
vs, caras = [], []
for k in range(9):
    a = math.radians(-100 + 25 * k)
    vs += [(DISTANCIA_GRADA * math.cos(a), DISTANCIA_GRADA * math.sin(a), 0.35),
           (DISTANCIA_GRADA * math.cos(a), DISTANCIA_GRADA * math.sin(a), 0.72)]
for k in range(8):
    caras.append([2 * k, 2 * k + 2, 2 * k + 3, 2 * k + 1])
banda = malla('banda', vs, caras, 'lejos', BANDA)
uvb = banda.data.uv_layers.new()
for poly in banda.data.polygons:
    for li, vi in zip(poly.loop_indices, poly.vertices):
        uvb.data[li].uv = ((vi // 2) * 1.0, float(vi % 2))
malla('suelo_lejos', [(-14, -30, -0.02), (40, -30, -0.02), (40, 30, -0.02), (-14, 30, -0.02)], [[0, 1, 2, 3]], 'lejos', SUELO)

# Las gradas: una pared empinada llena de público pequeño (de lejos, en una
# cámara sin perspectiva, solo se nota así).
GRADA = principled('grada', (0.02, 0.012, 0.014), 0.8)
malla('grada', [(DISTANCIA_GRADA + 0.4, -14, 0.9), (DISTANCIA_GRADA + 0.4, 14, 0.9),
                (DISTANCIA_GRADA + 4.0, 14, 7.5), (DISTANCIA_GRADA + 4.0, -14, 7.5)], [[0, 1, 2, 3]], 'lejos', GRADA)

ROPA = [principled('ropa_%d' % i, c, 0.7) for i, c in enumerate(
    [(0.03, 0.03, 0.04), (0.2, 0.04, 0.04), (0.05, 0.08, 0.18), (0.34, 0.33, 0.33), (0.1, 0.08, 0.07),
     (0.26, 0.21, 0.16), (0.04, 0.04, 0.05), (0.28, 0.18, 0.05), (0.12, 0.12, 0.14)])]
PIEL_PUBLICO = [principled('piel_%d' % i, c, 0.6) for i, c in enumerate(
    [(0.55, 0.36, 0.27), (0.36, 0.21, 0.14), (0.18, 0.11, 0.08), (0.6, 0.43, 0.34)])]
PELO_PUBLICO = [principled('pelo_%d' % i, c, 0.6) for i, c in enumerate(
    [(0.015, 0.012, 0.01), (0.06, 0.035, 0.02), (0.22, 0.14, 0.06)])]
MOVIL = principled('movil', (1, 1, 1), 0.5, emision=(0.85, 0.92, 1), fuerza=7)


def persona_malla(ropa, piel, pelo, brazos):
    """Uno del público, de cara a la jaula: tronco, hombros, cabeza con pelo y,
    si celebra, los [brazos] (0, 1 o 2) en alto."""
    piezas = []

    def bola(radio, loc, escala, mat, giro=(0, 0, 0)):
        bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=radio, location=loc, rotation=giro)
        o = bpy.context.active_object
        o.scale = escala
        o.data.materials.append(mat)
        piezas.append(o)

    bola(1, (0, 0, 0), (0.12, 0.19, 0.26), ropa)
    bola(1, (0, 0, 0.17), (0.09, 0.23, 0.08), ropa)
    bola(0.088, (0.02, 0, 0.36), (1, 0.88, 1.15), piel)
    bola(0.092, (-0.018, 0, 0.385), (1, 0.95, 1.1), pelo)
    for k in range(brazos):
        lado = 1 if k else -1
        bola(1, (0.03, lado * 0.25, 0.36), (0.045, 0.045, 0.2), ropa, (lado * 0.25, 0, 0))
        bola(0.05, (0.03, lado * 0.2, 0.57), (1, 1, 1), piel)
    bpy.ops.object.select_all(action='DESELECT')
    for o in piezas:
        o.select_set(True)
    bpy.context.view_layer.objects.active = piezas[0]
    bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    bpy.ops.object.shade_smooth()
    o = bpy.context.active_object
    me = o.data
    for c in o.users_collection:
        c.objects.unlink(o)
    bpy.data.objects.remove(o)
    return me


MODELOS = [persona_malla(random.choice(ROPA), random.choice(PIEL_PUBLICO), random.choice(PELO_PUBLICO), b)
           for b in [0] * 16 + [1] * 5 + [2] * 5]
# Dos alturas con una franja luminosa entre medias y pasillos con luz en los
# escalones: así se lee un pabellón y no una pared.
LED = principled('led', (1, 0.6, 0.15), 0.5, emision=(1, 0.33, 0.04), fuerza=0.9)
ESCALON = principled('escalon', (1, 0.8, 0.5), 0.5, emision=(1, 0.6, 0.28), fuerza=0.45)
PASILLOS = (-7.8, -2.6, 2.6, 7.8)
Z_FRANJA = 3.95


def x_de_grada(z):
    return DISTANCIA_GRADA + 0.4 + (z - 0.9) / 6.6 * 3.6


n_publico = 0
fila = 0
z = 1.1
while z < 7.4:
    x = x_de_grada(z) - 0.12
    if abs(z - Z_FRANJA) < 0.22:
        caja('franja', (x - 0.12, 0, z + 0.02), (0.06, 27, 0.16), 'lejos', LED)
        z += 0.42
        continue
    for yp in PASILLOS:
        caja('escalon', (x, yp, z - 0.08), (0.05, 0.42, 0.025), 'lejos', ESCALON)
    y = -13.0 + random.uniform(0, 0.4)
    while y < 13:
        if all(abs(y - yp) > 0.42 for yp in PASILLOS) and random.random() > 0.05:
            o = bpy.data.objects.new('p', random.choice(MODELOS))
            o.location = (x + random.uniform(-0.05, 0.05), y, z + random.uniform(-0.04, 0.07))
            o.rotation_euler = (0, 0, math.pi + random.uniform(-0.35, 0.35))
            o.scale = [random.uniform(0.92, 1.12)] * 3
            poner(o, 'lejos')
            n_publico += 1
            # Alguno graba con el móvil: los puntos de luz del público.
            if random.random() < 0.03:
                bpy.ops.mesh.primitive_plane_add(size=0.06, location=(x - 0.22, y, z + 0.5), rotation=(0, -math.pi / 2, 0))
                pl = bpy.context.active_object
                pl.data.materials.append(MOVIL)
                for c in pl.users_collection:
                    c.objects.unlink(pl)
                poner(pl, 'lejos')
        y += random.uniform(0.42, 0.52)
    z += 0.44
    fila += 1
print('PUBLICO', n_publico, 'en', fila, 'filas', flush=True)

# El techo de focos: una barra negra con focos que miran a la lona.
X_FOCOS, Z_FOCOS = 6.0, 3.05
cilindro('barra', (X_FOCOS, -8, Z_FOCOS + 0.25), (X_FOCOS, 8, Z_FOCOS + 0.25), 0.05, 'lejos', NEGRO)
LENTE = principled('lente', (1, 1, 1), 0.2, emision=(1, 0.95, 0.85), fuerza=60)
for i, y in enumerate([-4.6, -2.75, -0.92, 0.92, 2.75, 4.6]):
    cilindro('foco_%d' % i, (X_FOCOS, y, Z_FOCOS + 0.24), (X_FOCOS - 0.12, y, Z_FOCOS - 0.05), 0.12, 'lejos', NEGRO)
    bpy.ops.mesh.primitive_circle_add(vertices=24, radius=0.1, fill_type='NGON', location=(X_FOCOS - 0.14, y, Z_FOCOS - 0.06),
                                      rotation=(0, -math.pi / 2 + 0.4, 0))
    le = bpy.context.active_object
    le.data.materials.append(LENTE)
    for c in le.users_collection:
        c.objects.unlink(le)
    poner(le, 'lejos')
    # El haz: un foco de verdad hacia el centro de la lona.
    l = bpy.data.lights.new('haz_%d' % i, 'SPOT')
    l.energy = 1500
    l.spot_size = math.radians(14)
    l.spot_blend = 0.6
    l.color = (1, 0.9, 0.75)
    l.shadow_soft_size = 0.05
    o = bpy.data.objects.new('haz_%d' % i, l)
    o.location = (X_FOCOS - 0.2, y, Z_FOCOS - 0.1)
    o.rotation_euler = (Vector((0, y * 0.25, 0)) - o.location).to_track_quat('-Z', 'Y').to_euler()
    poner(o, 'lejos')

# ── La luz ───────────────────────────────────────────────────────────────────
mundo = bpy.data.worlds.new('mundo')
mundo.use_nodes = True
fondo = mundo.node_tree.nodes['Background']
fondo.inputs[0].default_value = (0.02, 0.006, 0.008, 1)
fondo.inputs[1].default_value = 0.5
sc.world = mundo


def humo(si):
    """El aire con humo, para que se vean los haces de los focos (solo lejos)."""
    nt = mundo.node_tree
    for n in [n for n in nt.nodes if n.type == 'PRINCIPLED_VOLUME' or n.bl_idname == 'ShaderNodeVolumeScatter']:
        nt.nodes.remove(n)
    if si:
        v = nt.nodes.new('ShaderNodeVolumeScatter')
        v.inputs['Density'].default_value = 0.018
        v.inputs['Anisotropy'].default_value = 0.55
        nt.links.new(v.outputs[0], nt.nodes['World Output'].inputs['Volume'])


def area(nombre, loc, e, col, tam, capa, hacia=(0, 0, 1.0)):
    l = bpy.data.lights.new(nombre, 'AREA')
    l.energy = e
    l.size = tam
    l.color = col
    o = bpy.data.objects.new(nombre, l)
    o.location = loc
    o.rotation_euler = (Vector(hacia) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
    return poner(o, capa)


# Sobre la lona, el foco grande del centro (la luz que tienen los luchadores:
# principal por delante-arriba, relleno frío y contraluz, como en render.py).
# El cenital, un foco que solo alumbra la lona (fuera, oscuro).
_l = bpy.data.lights.new('cenital', 'SPOT')
_l.energy = 5200
_l.spot_size = math.radians(58)
_l.spot_blend = 0.7
_l.shadow_soft_size = 1.2
_l.color = (1, 0.93, 0.82)
_o = bpy.data.objects.new('cenital', _l)
_o.location = (0, 0, 9)
poner(_o, 'jaula')
area('principal', (-3.5, -3.0, 4.0), 260, (1, 0.95, 0.88), 3, 'jaula', (0, 0, 0.8))
area('relleno', (-3.5, 2.5, 3.0), 120, (0.8, 0.85, 1), 3, 'jaula', (0, 0, 0.8))
area('contra', (4.0, 0, 3.5), 220, (1, 0.6, 0.45), 4, 'jaula', (0, 0, 1.0))
# En las gradas: la luz cálida que rebota de la lona, una fría de lado a cada
# extremo que recorta a la gente, y el reflejo de la banda.
area('grada_luz', (1.5, 0, 4.5), 210, (1, 0.7, 0.5), 9, 'lejos', (9, 0, 3.2))
area('grada_fria_i', (5.5, 11, 8), 330, (0.35, 0.5, 1), 5, 'lejos', (8.5, 4, 3))
area('grada_fria_d', (5.5, -11, 8), 330, (0.35, 0.5, 1), 5, 'lejos', (8.5, -4, 3))
area('banda_luz', (5.6, 0, 0.6), 180, (1, 0.3, 0.08), 10, 'lejos', (0, 0, 0.3))

# ── La cámara ────────────────────────────────────────────────────────────────
cam_d = bpy.data.cameras.new('cam')
cam_d.type = 'PERSP'
cam_d.sensor_fit = 'HORIZONTAL'
cam_d.clip_start = 0.1
cam_d.clip_end = 200
cam = bpy.data.objects.new('cam', cam_d)
sc.collection.objects.link(cam)
sc.camera = cam
mira = Vector((math.cos(INC), 0, -math.sin(INC)))
arriba = Vector((math.sin(INC), 0, math.cos(INC)))
ancho_m = 2 * A.ancho
alto_m = A.arriba - A.abajo
centro = arriba * ((A.arriba + A.abajo) / 2)
# El centro de la lona está en el plano que la cámara ve a su distancia: ahí
# mide ancho_m de lado a lado (los píxeles por metro de los luchadores).
cam.location = centro - mira * A.distancia
cam.rotation_euler = (math.pi / 2 - INC, 0, -math.pi / 2)
cam_d.lens = cam_d.sensor_width * A.distancia / ancho_m

datos = {'inclinacion': A.inclinacion}
for nombre, px in (('lejos', A.px_lejos), ('jaula', A.px_jaula)):
    if A.solo and A.solo != nombre:
        continue
    for k, c in capas.items():
        c.hide_render = k != nombre
    humo(nombre == 'lejos')
    sc.render.film_transparent = nombre == 'jaula'
    sc.render.resolution_x = int(round(ancho_m * px / 2) * 2)
    sc.render.resolution_y = int(round(alto_m * px / 2) * 2)
    bpy.context.view_layer.update()
    v = world_to_camera_view(sc, cam, Vector((0, 0, 0)))
    datos[nombre] = {
        'archivo': nombre + '.png',
        'px_por_metro': px,
        'ancho': sc.render.resolution_x,
        'alto': sc.render.resolution_y,
        'centro_lona': [round(v.x * sc.render.resolution_x, 1), round((1 - v.y) * sc.render.resolution_y, 1)],
    }
    sc.render.filepath = os.path.join(os.path.abspath(A.salida), nombre + '.png')
    bpy.ops.render.render(write_still=True)
    print('HECHO', nombre, flush=True)
json.dump(datos, open(os.path.join(A.salida, 'escenario.json'), 'w', encoding='utf-8'), indent=1)
print('FIN', flush=True)
