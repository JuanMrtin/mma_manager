"""Los peleadores recortados de las miniaturas de Tubo.

`ia.py --solo recorte` los genera sobre verde liso; esto quita el verde, les
pone el contorno blanco de las miniaturas de verdad y los guarda en
assets/imagenes/recorte_N.webp (con transparencia). También escribe
lib/widgets/recortes_datos.dart: la proporción de cada uno y dónde tiene la
cabeza, para que la flecha y el círculo de la miniatura señalen a la cara.

Uso, desde la raíz del proyecto:  python tool/imagenes/recortes.py [--ver]
Con --ver deja una hoja de contacto en build/capturas/recortes.png con la
cabeza marcada, para revisarlos (fuera los que tengan una marca o salgan mal:
DESCARTADOS).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).parent))
from ia import SALIDA as GENERADAS  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
DESTINO = RAIZ / 'assets' / 'imagenes'
DATOS = RAIZ / 'lib' / 'widgets' / 'recortes_datos.dart'

# Los que no pasaron la revisión.
DESCARTADOS: set[str] = {
    'recorte_0',  # un brazo sin mano
    'recorte_1',  # el brazo, doblado por donde no es
    'recorte_24',  # los hombros, cortados
    'recorte_7',  # dos peleadores
    'recorte_8',  # una mancha del fondo junto al guante
    'recorte_10',  # de cuerpo entero y agachado: la cara, diminuta
    'recorte_15',  # el pantalón, cortado y flotando
    'recorte_20',  # de cuerpo entero, con el suelo
    'recorte_21',  # de cuerpo entero
}

# Dónde está la cabeza cuando el cálculo se equivoca (fracciones del recorte).
CABEZA_A_MANO: dict[str, tuple[float, float]] = {
    # El cálculo cae en la frente o en el pelo: el centro de la cara, mirado.
    'recorte_1': (0.46, 0.25),
    'recorte_5': (0.55, 0.21),
    'recorte_12': (0.47, 0.22),
    'recorte_18': (0.45, 0.24),
    'recorte_24': (0.47, 0.27),
}

ALTO = 720  # alto del recorte guardado, en píxeles
MARGEN = 0.06  # aire arriba y a los lados (fracción del alto del peleador) para su brillo


def viveza(im: Image.Image) -> Image.Image:
    """El color de miniatura, ya puesto: saturación ×1,4, contraste ×1,2 y
    algo más de luz (lo mismo que `_kViveza` hacía en cada fotograma)."""
    a = np.asarray(im).astype(np.float32)
    rgb = a[..., :3]
    lum = (rgb * np.array([0.2126, 0.7152, 0.0722])).sum(axis=-1, keepdims=True)
    rgb = lum + (rgb - lum) * 1.4
    rgb = (rgb - 128) * 1.2 + 128 + 14
    a[..., :3] = rgb.clip(0, 255)
    return Image.fromarray(a.astype(np.uint8))


def brillo(im: Image.Image) -> Image.Image:
    """La silueta en blanco, difuminada: el brillo de color de detrás (el
    juego la tiñe). A la mitad de tamaño, que es borrosa."""
    al = im.getchannel('A').resize((im.width // 2, im.height // 2), Image.LANCZOS)
    al = al.filter(ImageFilter.GaussianBlur(im.height * 0.035 / 2))
    al = al.point(lambda v: min(255, int(v * 1.25)))
    out = Image.new('LA', al.size, 255)
    out.putalpha(al)
    return out


def quitar_verde(im: Image.Image) -> Image.Image:
    a = np.asarray(im.convert('RGB')).astype(np.float32)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    # Lo verde: cuánto le saca el verde al mayor de los otros dos, y en qué
    # proporción (el fondo tiene degradado y en lo oscuro saca poco).
    otro = np.maximum(r, b)
    verde = g - otro
    proporcion = g / (otro + 6)
    fondo = np.maximum(np.clip((verde - 10) / 28, 0, 1), np.clip((proporcion - 1.3) / 0.45, 0, 1) * (g > 16))
    alfa = 1 - fondo
    m = Image.fromarray((alfa * 255).astype(np.uint8))
    # Fuera las motas sueltas y un píxel de borde, que es donde queda el verde.
    m = m.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.MinFilter(3))
    m = m.filter(ImageFilter.GaussianBlur(0.7))
    # Lo que se queda, sin el reflejo verde: el verde no pasa de la media de
    # rojo y azul.
    g2 = np.minimum(g, (r + b) / 2 + 12)
    rgb = np.stack([r, g2, b], axis=-1).clip(0, 255).astype(np.uint8)
    out = Image.fromarray(rgb).convert('RGBA')
    out.putalpha(m)
    return out


def solo_el_mayor(im: Image.Image) -> Image.Image:
    """Quita lo que no está unido al cuerpo (manchas del fondo)."""
    m = im.getchannel('A').point(lambda v: 255 if v > 40 else 0)
    w, h = m.size
    # Relleno desde el centro de abajo, que siempre es el cuerpo.
    semilla = None
    for y in range(h - 1, h // 2, -1):
        if m.getpixel((w // 2, y)) == 255:
            semilla = (w // 2, y)
            break
    if semilla is None:
        return im
    marca = m.copy()
    ImageDraw.floodfill(marca, semilla, 128)
    cuerpo = marca.point(lambda v: 255 if v == 128 else 0).filter(ImageFilter.MaxFilter(5))
    a = np.minimum(np.asarray(im.getchannel('A')), np.asarray(cuerpo))
    im = im.copy()
    im.putalpha(Image.fromarray(a))
    return im


def cabeza(im: Image.Image) -> tuple[float, float]:
    """La cabeza: la primera franja de piel ancha empezando por arriba."""
    a = np.asarray(im).astype(np.int32)
    r, g, b, al = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    piel = (al > 200) & (r > 70) & (r > g) & (g > b) & (r - b > 18)
    w = im.width
    filas = piel.sum(axis=1)
    y0 = next((y for y in range(len(filas)) if filas[y] > w * 0.07), 0)
    banda = piel[y0:y0 + int(im.height * 0.1)]
    ys, xs = np.nonzero(banda)
    if len(xs) == 0:
        return 0.5, 0.15
    # La franja empieza en la frente: el centro de la cara, algo más abajo.
    return float(np.median(xs)) / w, (y0 + float(np.median(ys))) / im.height + 0.04


def contorno(im: Image.Image, grosor: int) -> Image.Image:
    """El borde blanco alrededor de la silueta."""
    al = im.getchannel('A')
    borde = al.filter(ImageFilter.MaxFilter(grosor * 2 + 1)).filter(ImageFilter.GaussianBlur(1))
    lienzo = Image.new('RGBA', im.size, (255, 255, 255, 0))
    lienzo.putalpha(borde)
    lienzo.alpha_composite(im)
    return lienzo


def lados_suaves(im: Image.Image) -> Image.Image:
    """Si un brazo llega al borde de la foto, que no se corte en recto: se
    funde en el último 7 %."""
    a = np.asarray(im.getchannel('A')).astype(np.float32)
    w = a.shape[1]
    tramo = max(4, int(w * 0.07))
    rampa = np.linspace(0, 1, tramo)
    if (a[:, 0] > 128).sum() > a.shape[0] * 0.03:
        a[:, :tramo] *= rampa
    if (a[:, -1] > 128).sum() > a.shape[0] * 0.03:
        a[:, -tramo:] *= rampa[::-1]
    im = im.copy()
    im.putalpha(Image.fromarray(a.clip(0, 255).astype(np.uint8)))
    return im


def main():
    fuentes = sorted(GENERADAS.glob('recorte_*.png'), key=lambda f: int(f.stem.split('_')[1]))
    fuentes = [f for f in fuentes if f.stem not in DESCARTADOS]
    for viejo in [*DESTINO.glob('recorte_*.webp'), *DESTINO.glob('brillo_*.webp')]:
        viejo.unlink()
    datos = []
    hoja = []
    i = 0
    for f in fuentes:
        im = solo_el_mayor(quitar_verde(Image.open(f)))
        # El fondo tiene que haberse ido entero: la fila de arriba y el tercio
        # de arriba de los lados (los brazos van más abajo), transparentes. Si
        # no (un verde apagado), fuera.
        al = np.asarray(im.getchannel('A')).astype(np.float32) / 255
        tercio = al.shape[0] // 3
        borde = np.concatenate([al[0], al[:tercio, 0], al[:tercio, -1]])
        if borde.mean() > 0.1:
            print(f'{f.stem}: el fondo no se va ({borde.mean():.2f}), fuera')
            continue
        caja = im.getchannel('A').point(lambda v: 255 if v > 30 else 0).getbbox()
        margen = 14
        caja = (max(0, caja[0] - margen), max(0, caja[1] - margen), min(im.width, caja[2] + margen), caja[3])
        im = im.crop(caja)
        im = im.resize((round(im.width * ALTO / im.height), ALTO), Image.LANCZOS)
        im = lados_suaves(contorno(im, 5))
        cx, cy = CABEZA_A_MANO.get(f.stem) or cabeza(im)
        # Aire arriba y a los lados para el brillo.
        m = round(ALTO * MARGEN)
        lienzo = Image.new('RGBA', (im.width + 2 * m, im.height + m), (0, 0, 0, 0))
        lienzo.alpha_composite(im, (m, m))
        cx, cy = (cx * im.width + m) / lienzo.width, (cy * im.height + m) / lienzo.height
        im = lienzo
        viveza(im).save(DESTINO / f'recorte_{i}.webp', 'WEBP', quality=82, method=6)
        brillo(im).save(DESTINO / f'brillo_{i}.webp', 'WEBP', quality=70, method=6)
        datos.append((im.width / im.height, cx, cy))
        hoja.append((f.stem, im, cx, cy))
        print(f'recorte_{i} <- {f.stem}  {im.size}  cabeza ({cx:.2f}, {cy:.2f})')
        i += 1
    lineas = [
        '// GENERADO por tool/imagenes/recortes.py: no editar a mano.',
        '// Los peleadores recortados de las miniaturas (assets/imagenes/recorte_N.webp):',
        '// ancho entre alto, y dónde tiene la cabeza (fracciones del recorte). Cada uno',
        '// lleva aire arriba y a los lados (kMargenRecorte del alto del peleador) para',
        '// su brillo (brillo_N.webp, la silueta difuminada que se tiñe).',
        f'const double kMargenRecorte = {MARGEN};',
        'const List<(double, double, double)> kRecortes = [',
        *[f'  ({p:.3f}, {x:.3f}, {y:.3f}),' for p, x, y in datos],
        '];',
        '',
    ]
    DATOS.write_text('\n'.join(lineas), encoding='utf-8')
    if '--ver' in sys.argv:
        ancho = 260
        filas = (len(hoja) + 6) // 7
        lienzo = Image.new('RGB', (7 * ancho, filas * (ancho * 1.3 + 20).__int__()), (40, 140, 200))
        d = ImageDraw.Draw(lienzo)
        for k, (nombre, im, cx, cy) in enumerate(hoja):
            alto = int(ancho * 1.3)
            pe = im.resize((round(im.width * alto / im.height), alto))
            x, y = (k % 7) * ancho, (k // 7) * (alto + 20)
            lienzo.paste(pe, (x, y), pe)
            hx, hy = x + cx * pe.width, y + cy * pe.height
            d.ellipse((hx - 6, hy - 6, hx + 6, hy + 6), outline=(255, 0, 0), width=3)
            d.text((x + 4, y + alto + 2), f'{k}: {nombre}', fill=(255, 255, 255))
        (RAIZ / 'build' / 'capturas').mkdir(parents=True, exist_ok=True)
        lienzo.save(RAIZ / 'build' / 'capturas' / 'recortes.png')


if __name__ == '__main__':
    main()
