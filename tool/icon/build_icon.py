"""Genera el icono de la app a partir del dibujo de `arte.py`: el puño con
guantilla que sale de la jaula dorada.

Uso, desde la raíz del proyecto:  python -X utf8 tool/icon/build_icon.py

Escribe los ic_launcher de Android (normal y adaptativo), los de iOS y el de
512 px que pide Google Play en docs/store/ (cuadrado, a sangre, sin esquinas ni
sombra: las pone Google).
"""
import json
import sys
import tempfile
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import arte  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
RES = RAIZ / 'android/app/src/main/res'
DENSIDADES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}

# El adaptativo son 108 dp y se ven 72: lo de delante va en la zona segura.
ZONA_SEGURA = 0.63


def capa(**k):
    with tempfile.TemporaryDirectory() as d:
        p = Path(d) / 'capa.png'
        arte.pintar(arte.svg('fuego', **k), p)
        return Image.open(p).convert('RGBA').copy()


def main():
    entero = capa()
    fondo = capa(figura=False, marco=False)
    delante = capa(fondo=False, contenido=ZONA_SEGURA)

    def a(im, px):
        return im.resize((px, px), Image.LANCZOS)

    for nombre, factor in DENSIDADES.items():
        carpeta = RES / f'mipmap-{nombre}'
        carpeta.mkdir(exist_ok=True)
        a(entero, int(48 * factor)).convert('RGB').save(carpeta / 'ic_launcher.png')
        a(delante, int(108 * factor)).save(carpeta / 'ic_launcher_foreground.png')
        a(fondo, int(108 * factor)).convert('RGB').save(carpeta / 'ic_launcher_background.png')

    tienda = RAIZ / 'docs/store'
    tienda.mkdir(parents=True, exist_ok=True)
    a(entero, 512).convert('RGB').save(tienda / 'icon_512.png')
    # iOS: los tamaños que pide el catálogo del proyecto.
    ios = RAIZ / 'ios' / 'Runner' / 'Assets.xcassets' / 'AppIcon.appiconset'
    for im in json.loads((ios / 'Contents.json').read_text(encoding='utf-8'))['images']:
        px = round(float(im['size'].split('x')[0]) * float(im['scale'][0]))
        a(entero, px).convert('RGB').save(ios / im['filename'])
    print('Iconos generados')


if __name__ == '__main__':
    main()
