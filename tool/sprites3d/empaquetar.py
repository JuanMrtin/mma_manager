"""Empaqueta todos los clips renderizados (render.py) en atlas WebP para el
juego, con un índice JSON.

  python tool/sprites3d/empaquetar.py build/sprites3d/lote assets/sprites3d --alto-luchador 420

Cada fotograma se recorta a lo suyo (lo que no es transparente) y se coloca
por estantes en páginas de 2048×2048 como mucho: más grandes iban por un
camino lento en el emulador y 2048 es el tope seguro en GPUs antiguas. Sin
celdas iguales, un KO (el luchador recorre metro y medio) no paga por el
recuadro de todo el clip en cada fotograma.

--alto-luchador: lo que mide en píxeles un luchador de 1,80 m en el atlas (ver
`_unidad` en lib/widgets/resumen_animado.dart: ~500 px en un 1080p, ~330 en un
720p). Nunca más de lo que se pinta.

Deja en la salida <personaje>_<clip>_<página>.webp y indice.json:
  {"alto": 420, "personajes": {"A": {"Lead Jab": {
     "fps": 15, "ppm": px por metro en el atlas, "ancla": [x, y] (los pies),
     "paginas": ["a_lead_jab_0.webp"],
     "f": [[página, x, y, ancho, alto, dx, dy], ...]   (dx, dy: dónde va el
          recorte respecto a la esquina del clip),
     "impactos": [{"t": s, "miembro": "puno_L", "objetivo": "head", "punto": [x, y]}],
     "puntos": {"cabeza": [[x, y], ...], "pecho": [...], "cadera": [...]}}}}}
Todo en píxeles del atlas, con el luchador mirando a la derecha.
"""
import argparse
import json
import os
import shutil

from PIL import Image

ap = argparse.ArgumentParser()
ap.add_argument('entrada')
ap.add_argument('salida')
ap.add_argument('--alto-luchador', type=float, default=420)
ap.add_argument('--calidad', type=int, default=86)
ap.add_argument('--tope', type=int, default=2048)
A = ap.parse_args()

if os.path.isdir(A.salida):
    for f in os.listdir(A.salida):
        if f.endswith('.webp') or f == 'indice.json':
            os.remove(os.path.join(A.salida, f))
os.makedirs(A.salida, exist_ok=True)


def estantes(tams, tope):
    """Coloca los recortes (ancho, alto) por estantes. Devuelve, para cada
    uno, (página, x, y) y el tamaño de cada página."""
    orden = sorted(range(len(tams)), key=lambda i: -tams[i][1])
    sitios = [None] * len(tams)
    paginas = []  # [ancho usado, alto usado]
    pag, x, y, alto_estante = 0, 0, 0, 0
    paginas.append([0, 0])
    for i in orden:
        w, h = tams[i]
        if x + w > tope:
            x, y = 0, y + alto_estante
            alto_estante = 0
        if y + h > tope:
            pag += 1
            paginas.append([0, 0])
            x, y, alto_estante = 0, 0, 0
        sitios[i] = (pag, x, y)
        x += w
        alto_estante = max(alto_estante, h)
        paginas[pag][0] = max(paginas[pag][0], x)
        paginas[pag][1] = max(paginas[pag][1], y + h)
    return sitios, paginas


indice = {'alto': A.alto_luchador, 'personajes': {}}
total_kb = 0
total_mb = 0.0
for per in sorted(os.listdir(A.entrada)):
    dper = os.path.join(A.entrada, per)
    if not os.path.isdir(dper):
        continue
    indice['personajes'][per] = {}
    for carpeta in sorted(os.listdir(dper)):
        d = os.path.join(dper, carpeta)
        ruta_meta = os.path.join(d, 'clip.json')
        if not os.path.exists(ruta_meta):
            continue
        meta = json.load(open(ruta_meta, encoding='utf-8'))
        esc = A.alto_luchador / (1.80 * meta['px_por_metro'])
        recortes, tams, origen = [], [], []
        for k in range(meta['fotogramas']):
            im = Image.open(os.path.join(d, 'f_%03d.png' % k)).convert('RGBA')
            caja = im.getchannel('A').point(lambda a: 255 if a > 3 else 0).getbbox() or (0, 0, 1, 1)
            caja = (max(0, caja[0] - 1), max(0, caja[1] - 1), min(im.width, caja[2] + 1), min(im.height, caja[3] + 1))
            # El recorte, ya a escala; su esquina en píxeles del atlas.
            x0, y0 = caja[0] * esc, caja[1] * esc
            w = max(1, round((caja[2] - caja[0]) * esc))
            h = max(1, round((caja[3] - caja[1]) * esc))
            recortes.append(im.crop(caja).resize((w, h), Image.LANCZOS))
            tams.append((w + 1, h + 1))  # un píxel de aire entre recortes
            origen.append((round(x0, 1), round(y0, 1)))
        sitios, paginas = estantes(tams, A.tope)
        prefijo = '%s_%s' % (per.lower(), carpeta)
        lienzos = [Image.new('RGBA', (max(1, p[0]), max(1, p[1])), (0, 0, 0, 0)) for p in paginas]
        f = []
        for k, (pag, x, y) in enumerate(sitios):
            lienzos[pag].paste(recortes[k], (x, y))
            w, h = recortes[k].size
            f.append([pag, x, y, w, h, origen[k][0], origen[k][1]])
        nombres = []
        for p, lienzo in enumerate(lienzos):
            nombre = '%s_%d.webp' % (prefijo, p)
            lienzo.save(os.path.join(A.salida, nombre), 'WEBP', quality=A.calidad, alpha_quality=85, method=5)
            nombres.append(nombre)
            total_kb += os.path.getsize(os.path.join(A.salida, nombre)) / 1024
            total_mb += lienzo.width * lienzo.height * 4 / 1e6

        def esc_p(p):
            return [round(p[0] * esc, 1), round(p[1] * esc, 1)]

        fps_clip = meta.get('fps_clip', meta['fps'])
        indice['personajes'][per][meta['clip']] = {
            'fps': meta['fps'],
            'ppm': round(meta['px_por_metro'] * esc, 3),
            'ancla': esc_p(meta['ancla_pies']),
            'paginas': nombres,
            'f': f,
            'impactos': [
                {'t': round((im['f'] - 1) / fps_clip, 4), 'miembro': im['limb'], 'objetivo': im['tg'],
                 'alcance_m': im['reach'], 'punto': esc_p(im['px'])}
                for im in meta['impactos']
            ],
            'puntos': {k: [esc_p(p) for p in v] for k, v in meta.get('puntos', {}).items()},
        }
        print('%s %-28s %3d fotogramas, %d página(s) %s' % (
            per, meta['clip'], meta['fotogramas'], len(lienzos), ' '.join('%dx%d' % l.size for l in lienzos)), flush=True)

json.dump(indice, open(os.path.join(A.salida, 'indice.json'), 'w', encoding='utf-8'), ensure_ascii=False,
          separators=(',', ':'))
print('Total: %.1f MB en disco, %.0f MB si se decodificara todo a la vez' % (total_kb / 1024, total_mb))
