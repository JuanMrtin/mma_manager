"""Genera las imágenes de las apps del móvil en assets/imagenes/ (WebP):

  fondo_0..5          pabellones neutros (la app les pone el color del canal)
  peleador_<gesto>_N  peleadores con volumen, de cuatro gestos y ocho aspectos
  persona_hN, mN      retratos de quien no pelea (12 hombres, 8 mujeres)
  persona_kiko        el de Kiko Reacciona, con sus cascos
  canal_<id>          logos de los canales inventados
  cabecera_<id>       cabeceras de los canales inventados
  medio_<id>          logos de los medios

Uso:  python tool/imagenes/generar.py [--hoja]   (--hoja: una hoja de muestra
en build/imagenes_hoja.png para revisarlas de un vistazo)

Todo inventado y dibujado aquí: ninguna foto ni marca real. MMARC lleva su
foto y su cabecera, que no salen de aquí.
"""
import sys
import tempfile
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

sys.path.insert(0, str(Path(__file__).parent))
import fondos  # noqa: E402
import logos  # noqa: E402
import peleador  # noqa: E402
import persona  # noqa: E402
from pintor import RAIZ, a_webp, mezcla, pintar_lote  # noqa: E402

SALIDA = RAIZ / 'assets' / 'imagenes'
GESTOS = ['guardia', 'celebra', 'golpe', 'quieto']

NOMBRES_CANAL = {
    'sala': 'La Sala de Análisis', 'rincon': 'El Rincón del Octágono', 'grada': 'La Grada MMA',
    'reja': 'Contra la Reja', 'datos': 'Datos de Jaula', 'diez': 'Diez Minutos de Jaula',
    'lab': 'Breakdown Lab', 'kiko': 'Kiko Reacciona', 'historias': 'Historias del Octágono',
    'tecnica': 'Puños y Palancas',
}
COLOR_CANAL = dict({k: v[0] for k, v in logos.CANALES.items()}, kiko='#FFD23F')


def superponer(img, color, fuerza=0.8):
    """El color de un canal encima de un fondo, en modo superposición (como la app)."""
    a = np.asarray(img.convert('RGB')).astype(float) / 255
    c = np.array([int(color[i:i + 2], 16) for i in (1, 3, 5)], float) / 255
    o = np.where(a < 0.5, 2 * a * c, 1 - 2 * (1 - a) * (1 - c))
    return Image.fromarray(((a + (o - a) * fuerza) * 255).clip(0, 255).astype('uint8')).convert('RGBA')


def texto_svg(nombre, ancho, alto, x, color):
    claro = mezcla(color, '#ffffff', 0.75)
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{ancho}" height="{alto}"><defs>'
            f'<linearGradient id="t" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffffff"/><stop offset="1" stop-color="{claro}"/></linearGradient>'
            '<filter id="s" x="-10%" y="-30%" width="120%" height="160%"><feGaussianBlur in="SourceAlpha" stdDeviation="6" result="b"/>'
            '<feOffset in="b" dy="5" result="o"/><feFlood flood-color="#000" flood-opacity=".8"/><feComposite in2="o" operator="in" result="sh"/>'
            '<feMerge><feMergeNode in="sh"/><feMergeNode in="SourceGraphic"/></feMerge></filter></defs>'
            f'<text x="{x}" y="{alto * 0.62:.0f}" font-family="Oswald" font-style="italic" font-size="{min(alto * 0.34, 820 / (len(nombre) * 0.5)):.0f}" letter-spacing="3" '
            f'fill="url(#t)" stroke="#0b0b0e" stroke-width="7" paint-order="stroke" filter="url(#s)">{nombre.upper()}</text></svg>')


def main():
    hoja = '--hoja' in sys.argv
    SALIDA.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        t = Path(tmp)
        lote = []
        # Los fondos.
        for i in range(6):
            lote.append((fondos.fondo(semilla=11 + i * 7, ancho=1280, alto=720, focos=3 + i % 3, reja=i % 3 != 2),
                         str(t / f'fondo_{i}.png'), 1280, 720))
        # Los fondos anchos de las cabeceras.
        for k, canal in enumerate(NOMBRES_CANAL):
            lote.append((fondos.fondo(semilla=50 + k, ancho=1500, alto=236, focos=7), str(t / f'fc_{canal}.png'), 1500, 236))
        # Los peleadores.
        for g in GESTOS:
            for n, aspecto in enumerate(peleador.ASPECTOS):
                lote.append((peleador.peleador(g, *aspecto), str(t / f'peleador_{g}_{n}.png'), peleador.ANCHO, peleador.ALTO))
        # Las personas.
        for nombre, k in persona.retratos():
            lote.append((persona.persona(**k), str(t / f'persona_{nombre}.png'), 512, 512))
        kiko = dict(persona.retratos()[6][1], cascos='#ffd23f', fondo=('#5a4a1a', '#141006'))
        lote.append((persona.persona(**kiko), str(t / 'persona_kiko.png'), 512, 512))
        # Los logos.
        for canal, (color, icono) in logos.CANALES.items():
            lote.append((logos.insignia(color, icono), str(t / f'canal_{canal}.png'), 512, 512))
        for medio, (color, icono, letras, forma) in logos.MEDIOS.items():
            lote.append((logos.insignia(color, icono, letras, forma), str(t / f'medio_{medio}.png'), 512, 512))
        # El texto de las cabeceras.
        for canal, nombre in NOMBRES_CANAL.items():
            lote.append((texto_svg(nombre, 1500, 236, 250, COLOR_CANAL[canal]), str(t / f'tc_{canal}.png'), 1500, 236))
        print(f'Pintando {len(lote)} imágenes...')
        pintar_lote(lote)

        for i in range(6):
            a_webp(t / f'fondo_{i}.png', SALIDA / f'fondo_{i}.webp', calidad=80, alfa=False)
        for g in GESTOS:
            for n in range(len(peleador.ASPECTOS)):
                a_webp(t / f'peleador_{g}_{n}.png', SALIDA / f'peleador_{g}_{n}.webp', calidad=88)
        for nombre, _ in persona.retratos():
            a_webp(t / f'persona_{nombre}.png', SALIDA / f'persona_{nombre}.webp', tam=(256, 256), calidad=86, alfa=False)
        a_webp(t / 'persona_kiko.png', SALIDA / 'persona_kiko.webp', tam=(256, 256), calidad=86, alfa=False)
        for canal in logos.CANALES:
            a_webp(t / f'canal_{canal}.png', SALIDA / f'canal_{canal}.webp', tam=(256, 256), calidad=90)
        for medio in logos.MEDIOS:
            a_webp(t / f'medio_{medio}.png', SALIDA / f'medio_{medio}.webp', tam=(192, 192), calidad=90)

        # Las cabeceras: el fondo con el color del canal, dos peleadores cara a
        # cara a la derecha, el logo y el nombre.
        for k, canal in enumerate(NOMBRES_CANAL):
            color = COLOR_CANAL[canal]
            img = superponer(Image.open(t / f'fc_{canal}.png'), color, 0.75)
            # El suelo y los bordes, en sombra (debajo de los peleadores).
            g = np.zeros((236, 1500, 4), 'uint8')
            g[..., 3] = (np.clip((np.arange(236) - 120) / 116, 0, 1) ** 1.6 * 190)[:, None]
            img = Image.alpha_composite(img, Image.fromarray(g))
            for j, x in enumerate((1080, 1270)):
                n = (k * 3 + j * 5) % len(peleador.ASPECTOS)
                p = Image.open(t / f'peleador_guardia_{n}.png')
                esc = 236 / 300
                p = p.resize((int(p.width * esc), int(p.height * esc)), Image.LANCZOS)
                if j == 1:
                    p = p.transpose(Image.FLIP_LEFT_RIGHT)
                img.alpha_composite(p, (x, 10))
            # Los peleadores se funden con el suelo por abajo.
            g = np.zeros((236, 1500, 4), 'uint8')
            g[..., 3] = (np.clip((np.arange(236) - 170) / 66, 0, 1) * 120)[:, None]
            img = Image.alpha_composite(img, Image.fromarray(g))
            logo = Image.open(t / (f'persona_kiko.png' if canal == 'kiko' else f'canal_{canal}.png')).convert('RGBA')
            if canal == 'kiko':
                m = Image.new('L', logo.size, 0)
                from PIL import ImageDraw
                ImageDraw.Draw(m).ellipse((8, 8, logo.width - 8, logo.height - 8), fill=255)
                logo.putalpha(m)
            logo = logo.resize((176, 176), Image.LANCZOS)
            sombra = Image.new('RGBA', (236, 236), (0, 0, 0, 0))
            sombra.paste((0, 0, 0, 170), (30, 38, 206, 214), logo.split()[3])
            img.alpha_composite(sombra.filter(ImageFilter.GaussianBlur(10)), (24, 0))
            img.alpha_composite(logo, (54, 30))
            img.alpha_composite(Image.open(t / f'tc_{canal}.png').convert('RGBA'))
            img.convert('RGB').save(SALIDA / f'cabecera_{canal}.webp', 'WEBP', quality=86, method=6)

    total = sum(f.stat().st_size for f in SALIDA.glob('*.webp'))
    print(f'{len(list(SALIDA.glob("*.webp")))} imágenes, {total / 1024:.0f} KB en {SALIDA}')
    if hoja:
        hacer_hoja()


def hacer_hoja():
    """Una hoja de muestra para revisarlas."""
    fs = sorted(SALIDA.glob('*.webp'))
    cab = [f for f in fs if f.name.startswith('cabecera_')]
    resto = [f for f in fs if not f.name.startswith('cabecera_')]
    col, lado = 10, 150
    filas = (len(resto) + col - 1) // col
    h = Image.new('RGB', (col * lado, filas * lado + len(cab) * 120), (24, 24, 28))
    for i, f in enumerate(resto):
        im = Image.open(f).convert('RGBA')
        im.thumbnail((lado - 6, lado - 6))
        h.paste(im, ((i % col) * lado + 3, (i // col) * lado + 3), im)
    for i, f in enumerate(cab):
        im = Image.open(f).resize((col * lado, int(col * lado * 236 / 1500)))
        h.paste(im, (0, filas * lado + i * 120))
    (RAIZ / 'build').mkdir(exist_ok=True)
    h.save(RAIZ / 'build' / 'imagenes_hoja.png')


if __name__ == '__main__':
    main()
