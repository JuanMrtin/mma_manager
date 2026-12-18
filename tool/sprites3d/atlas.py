"""Empaqueta los fotogramas de un clip (los de render_clip.py) en un atlas
WebP con su JSON, a la escala y los fotogramas por segundo que se pidan.

  python tool/sprites3d/atlas.py build/sprites3d/lead_jab assets/sprites3d/lead_jab_h500_24 \
      --alto-luchador 500 --fps 24

--alto-luchador: lo que mide en píxeles un luchador de 1,80 m en el atlas
(el tamaño al que se pinta en pantalla; ver `_unidad` en
lib/widgets/resumen_animado.dart: unos 500 px en un 1080p, unos 330 en un
720p). Nunca más que lo que se pinta.

Recorta todos los fotogramas al mismo recuadro (la unión de lo que no es
transparente), así el anclaje de los pies es el mismo en cada celda. El atlas
no pasa de 4096 de lado (el tope de textura de muchos móviles de gama baja).

Deja <salida>.webp y <salida>.json.
"""
import argparse
import glob
import json
import math
import os

from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument('entrada')
ap.add_argument('salida', help='ruta sin extensión')
ap.add_argument('--alto-luchador', type=float, required=True)
ap.add_argument('--fps', type=float, default=24)
ap.add_argument('--calidad', type=int, default=88)
ap.add_argument('--sin-perdida', action='store_true')
ap.add_argument('--tope', type=int, default=4096)
A = ap.parse_args()

meta = json.load(open(os.path.join(A.entrada, 'clip.json'), encoding='utf-8'))
rutas = sorted(glob.glob(os.path.join(A.entrada, 'f_*.png')))
if not rutas:
    raise SystemExit('No hay fotogramas en ' + A.entrada)
fps_clip = meta['fps']
total = len(rutas)
duracion = total / fps_clip

# Los fotogramas que se quedan: uno cada 1/fps segundos del clip.
n = max(1, int(round(duracion * A.fps)))
elegidos = sorted({min(total - 1, int(round(i * fps_clip / A.fps))) for i in range(n)})

imgs = [Image.open(r).convert('RGBA') for r in rutas]
caja = None
for im in imgs:
    b = im.getchannel('A').point(lambda a: 255 if a > 2 else 0).getbbox()
    if b:
        caja = b if caja is None else (min(caja[0], b[0]), min(caja[1], b[1]), max(caja[2], b[2]), max(caja[3], b[3]))
pad = 2
caja = (max(0, caja[0] - pad), max(0, caja[1] - pad), min(imgs[0].width, caja[2] + pad), min(imgs[0].height, caja[3] + pad))

escala = A.alto_luchador / (1.80 * meta['px_por_metro'])
cw = max(1, int(round((caja[2] - caja[0]) * escala)))
ch = max(1, int(round((caja[3] - caja[1]) * escala)))

cols = max(1, min(len(elegidos), A.tope // cw))
filas = math.ceil(len(elegidos) / cols)
# Lo más cuadrado posible sin pasar del tope.
for c in range(1, cols + 1):
    f = math.ceil(len(elegidos) / c)
    if c * cw <= A.tope and f * ch <= A.tope and c >= f * ch / cw:
        cols, filas = c, f
        break
if cols * cw > A.tope or filas * ch > A.tope:
    raise SystemExit('No cabe en %d: %d×%d celdas de %d×%d' % (A.tope, cols, filas, cw, ch))

atlas = Image.new('RGBA', (cols * cw, filas * ch), (0, 0, 0, 0))
for k, i in enumerate(elegidos):
    celda = imgs[i].crop(caja).resize((cw, ch), Image.LANCZOS)
    atlas.paste(celda, ((k % cols) * cw, (k // cols) * ch))

os.makedirs(os.path.dirname(os.path.abspath(A.salida)), exist_ok=True)
if A.sin_perdida:
    atlas.save(A.salida + '.webp', 'WEBP', lossless=True, method=6)
else:
    atlas.save(A.salida + '.webp', 'WEBP', quality=A.calidad, alpha_quality=90, method=6)


def a_celda(p):
    return [round((p[0] - caja[0]) * escala, 1), round((p[1] - caja[1]) * escala, 1)]


def fotograma_del_atlas(f_clip):
    # El elegido más cercano en el tiempo al del clip.
    return min(range(len(elegidos)), key=lambda k: abs(elegidos[k] - f_clip))


salida = {
    'clip': meta['clip'],
    'celda': [cw, ch],
    'columnas': cols,
    'fotogramas': len(elegidos),
    'fps': A.fps,
    'duracion_ms': round(duracion * 1000),
    'px_por_metro': round(meta['px_por_metro'] * escala, 2),
    'ancla_pies': a_celda(meta['ancla_pies']),
    'impactos': [
        {
            'fotograma': fotograma_del_atlas(im['f'] - 1),
            'miembro': im['limb'],
            'objetivo': im['tg'],
            'alcance_m': im['reach'],
            'punto': a_celda(im['px']),
        }
        for im in meta['impactos']
    ],
}
json.dump(salida, open(A.salida + '.json', 'w', encoding='utf-8'), ensure_ascii=False, indent=1)
print('%s: %d fotogramas, celda %d×%d, atlas %d×%d, %.0f KB, decodificado %.1f MB' % (
    os.path.basename(A.salida), len(elegidos), cw, ch, atlas.width, atlas.height,
    os.path.getsize(A.salida + '.webp') / 1024, atlas.width * atlas.height * 4 / 1e6))
