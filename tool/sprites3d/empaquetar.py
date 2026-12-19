"""Empaqueta los clips renderizados (render.py) en atlas WebP para el juego,
con un índice JSON, y el escenario (escenario.py).

  python tool/sprites3d/empaquetar.py build/sprites3d/lote build/sprites3d/lote30 \
      --salida assets/sprites3d --alto-luchador 420 \
      --clips build/sprites3d/clips_15.txt build/sprites3d/clips_30.txt \
      --escenario build/sprites3d/escenario

Con varias carpetas de entrada, un clip que esté en dos sale de la última (el
render a 30 fps manda sobre el de 15). Con --clips, solo los clips de esas
listas (las de repartir.py): lo que la coreografía no usa no va en el juego.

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
  }}},
   "escenario": {"jaula": {"ppm": ..., "alto": ..., "ancla": [x, y] (el centro de la lona),
                           "trozos": [["escenario_jaula_0.webp", x, ancho], ...]}, "lejos": {...}}}
(el escenario va en tiras verticales de --tope de ancho como mucho).
Todo en píxeles del atlas, con el luchador mirando a la derecha.
"""
import argparse
import json
import os

from PIL import Image, ImageFilter

ap = argparse.ArgumentParser()
ap.add_argument('entradas', nargs='+')
ap.add_argument('--salida', required=True)
ap.add_argument('--clips', nargs='*', default=None, help='listas de clips (repartir.py); sin ellas, todos')
ap.add_argument('--escenario', default=None, help='la carpeta de escenario.py')
ap.add_argument('--desenfoque', type=float, default=3.5, help='del pabellón, en píxeles de su imagen')
ap.add_argument('--alto-luchador', type=float, default=420)
ap.add_argument('--calidad', type=int, default=78, help='78: a doble tamaño no se distingue de 86 y pesa un 13 %% menos')
ap.add_argument('--tope', type=int, default=2048)
ap.add_argument('--a-medio', nargs='*', default=['derribo ataca', 'derribo recibe', 'derribo_largo ataca',
                                                 'derribo_largo recibe'],
                help='clips que se quedan con un fotograma de cada dos (lentos y largos: los derribos)')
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


def nombres_de_listas(listas):
    """Los nombres de clip de las listas de clips (como en clip.json)."""
    nombres = set()
    for ruta in listas:
        for l in open(ruta, encoding='utf-8'):
            l = l.split('#')[0].strip()
            if not l:
                continue
            if l.startswith('='):
                campos = [c.strip() for c in l[1:].split('|')]
                n = campos[0]
                if len(campos) > 4 and campos[4].startswith('juntos'):
                    nombres.add(n)  # los dos en la misma imagen
                else:
                    nombres |= {n + ' ataca', n + ' recibe'}
            else:
                nombres.add(l.split('@')[0].strip())
    return nombres


QUIERO = nombres_de_listas(A.clips) if A.clips else None

# Cada clip, de la última entrada que lo tenga.
fuentes = {}
for entrada in A.entradas:
    for per in sorted(os.listdir(entrada)):
        dper = os.path.join(entrada, per)
        if not os.path.isdir(dper):
            continue
        for carpeta in sorted(os.listdir(dper)):
            d = os.path.join(dper, carpeta)
            ruta_meta = os.path.join(d, 'clip.json')
            if not os.path.exists(ruta_meta):
                continue
            meta = json.load(open(ruta_meta, encoding='utf-8'))
            if QUIERO is not None and meta['clip'] not in QUIERO:
                continue
            fuentes[(per, meta['clip'])] = (d, carpeta, meta)
if QUIERO is not None:
    for per in sorted({p for p, _ in fuentes}):
        faltan = sorted(QUIERO - {c for p, c in fuentes if p == per})
        if faltan:
            print('AVISO: a %s le faltan %d clips: %s' % (per, len(faltan), ', '.join(faltan)), flush=True)

indice = {'alto': A.alto_luchador, 'personajes': {}}
total_kb = 0
total_mb = 0.0
for (per, _), (d, carpeta, meta) in sorted(fuentes.items()):
    indice['personajes'].setdefault(per, {})
    esc = A.alto_luchador / (1.80 * meta['px_por_metro'])
    recortes, tams, origen = [], [], []
    # Un derribo es lento y largo (hasta 218 fotogramas, 15 páginas): a la
    # mitad de fotogramas no se nota y pesa la mitad.
    salto = 2 if meta['clip'] in A.a_medio and meta['fps'] > 20 else 1
    for k in range(0, meta['fotogramas'], salto):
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

    # Solo lo que pinta el juego: los golpes y los huesos van aparte, en
    # coreografia.json (medidos a 30 fps, no en los fotogramas del render).
    indice['personajes'][per][meta['clip']] = {
        'fps': meta['fps'] / salto,
        'ppm': round(meta['px_por_metro'] * esc, 3),
        'ancla': esc_p(meta['ancla_pies']),
        'paginas': nombres,
        'f': f,
    }
    print('%s %-28s %3d fotogramas, %d página(s) %s' % (
        per, meta['clip'], len(recortes), len(lienzos), ' '.join('%dx%d' % l.size for l in lienzos)), flush=True)

if A.escenario:
    E = json.load(open(os.path.join(A.escenario, 'escenario.json'), encoding='utf-8'))
    indice['escenario'] = {}
    for capa in ('lejos', 'jaula'):
        e = E[capa]
        im = Image.open(os.path.join(A.escenario, e['archivo'])).convert('RGBA')
        ax, ay = e['centro_lona']
        if capa == 'lejos':
            # Desenfocado como lo saca una cámara enfocada en la jaula.
            im = im.filter(ImageFilter.GaussianBlur(A.desenfoque)).convert('RGB')
        else:
            # Lo transparente de arriba (sobre la jaula), fuera.
            caja = im.getchannel('A').point(lambda a: 255 if a > 3 else 0).getbbox()
            im = im.crop(caja)
            ax, ay = ax - caja[0], ay - caja[1]
        # En tiras iguales de --tope de ancho como mucho (más ancho no va en
        # todas las GPU).
        n = -(-im.width // A.tope)
        trozos = []
        for k in range(n):
            x0, x1 = im.width * k // n, im.width * (k + 1) // n
            nombre = 'escenario_%s_%d.webp' % (capa, k)
            im.crop((x0, 0, x1, im.height)).save(os.path.join(A.salida, nombre), 'WEBP',
                                                 quality=84 if capa == 'lejos' else 88, alpha_quality=90, method=6)
            trozos.append([nombre, x0, x1 - x0])
            total_kb += os.path.getsize(os.path.join(A.salida, nombre)) / 1024
        total_mb += im.width * im.height * 4 / 1e6
        indice['escenario'][capa] = {'ppm': e['px_por_metro'], 'alto': im.height, 'ancla': [round(ax, 1), round(ay, 1)],
                                     'trozos': trozos}
        print('escenario %s %dx%d en %d tira(s)' % (capa, im.width, im.height, n), flush=True)

json.dump(indice, open(os.path.join(A.salida, 'indice.json'), 'w', encoding='utf-8'), ensure_ascii=False,
          separators=(',', ':'))
print('Total: %.1f MB en disco, %.0f MB si se decodificara todo a la vez' % (total_kb / 1024, total_mb))
