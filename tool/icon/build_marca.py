"""El emblema (el puño en la jaula de oro), recortado de `emblema_fuente.jpg`,
para el inicio del juego, y el mismo emblema para la pantalla de arranque de
Android e iOS.

Uso, desde la raíz:  python -X utf8 tool/icon/build_marca.py
"""
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import emblema_fuente  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]


def main():
    # El de `Emblema` (lib/theme/marca.dart): el octógono de vértice a vértice.
    f = RAIZ / 'assets/marca/emblema.webp'
    f.parent.mkdir(parents=True, exist_ok=True)
    emblema_fuente.recorte(768).save(f, 'WEBP', quality=92, method=6)
    print(f, f.stat().st_size)

    # El de arranque, a la misma medida que `Emblema`: 176 dp dentro de los 288
    # que pide Android 12 (se ve el círculo de 192).
    px = 1152
    r = 176 * 4 / 2
    im = Image.new('RGBA', (px, px), (0, 0, 0, 0))
    lado = int(2 * r)
    im.alpha_composite(emblema_fuente.recorte(lado), ((px - lado) // 2, (px - lado) // 2))
    for nombre, factor in {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}.items():
        carpeta = RAIZ / f'android/app/src/main/res/drawable-{nombre}'
        carpeta.mkdir(exist_ok=True)
        lado = int(288 * factor)
        im.resize((lado, lado), Image.LANCZOS).save(carpeta / 'emblema_arranque.png', optimize=True)
        # Android 12 lo pinta algo más pequeño (155 dp, medido): antes de Android
        # 12 se pone tal cual, así que va ya a esa medida.
        viejo = int(155 * factor)
        hueco = int(px * (288 - 176) / 2 / 288)
        im.crop((hueco, hueco, px - hueco, px - hueco)).resize((viejo, viejo), Image.LANCZOS).save(
            carpeta / 'emblema_antes.png', optimize=True)
    ios = RAIZ / 'ios/Runner/Assets.xcassets/LaunchImage.imageset'
    for nombre, lado in {'LaunchImage.png': 288, 'LaunchImage@2x.png': 576, 'LaunchImage@3x.png': 864}.items():
        im.resize((lado, lado), Image.LANCZOS).save(ios / nombre, optimize=True)


if __name__ == '__main__':
    main()
