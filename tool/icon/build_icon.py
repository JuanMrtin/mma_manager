"""Genera el icono de la app a partir de `emblema_fuente.jpg`: el puño con
guantilla en la jaula de oro, sobre la penumbra.

Uso, desde la raíz del proyecto:  python -X utf8 tool/icon/build_icon.py

Escribe los ic_launcher de Android (normal y adaptativo), los de iOS y el de
512 px que pide Google Play en docs/store/ (cuadrado, a sangre, sin esquinas ni
sombra: las pone Google).
"""
import json
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import emblema_fuente  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
RES = RAIZ / 'android/app/src/main/res'
DENSIDADES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}

# El adaptativo son 108 dp y se ven 72: lo de delante va en la zona segura.
ZONA_SEGURA = 0.63


def main():
    entero = emblema_fuente.entero(1024)
    fondo = emblema_fuente.fondo(1024)
    delante = Image.new('RGBA', (1024, 1024), (0, 0, 0, 0))
    lado = int(1024 * ZONA_SEGURA)
    delante.alpha_composite(emblema_fuente.recorte(lado), ((1024 - lado) // 2, (1024 - lado) // 2))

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
    # La web: el icono entero, y el «maskable» con el emblema en su zona segura
    # (un círculo del 80 %).
    web = RAIZ / 'web'
    a(entero, 32).convert('RGB').save(web / 'favicon.png')
    for px in (192, 512):
        a(entero, px).convert('RGB').save(web / 'icons' / f'Icon-{px}.png')
        mascara = fondo.copy().convert('RGBA')
        lado = int(1024 * 0.7)
        mascara.alpha_composite(emblema_fuente.recorte(lado), ((1024 - lado) // 2, (1024 - lado) // 2))
        a(mascara, px).convert('RGB').save(web / 'icons' / f'Icon-maskable-{px}.png')
    print('Iconos generados')


if __name__ == '__main__':
    main()
