"""El puño del icono, con fondo transparente, para el inicio del juego, y el
emblema entero para la pantalla de arranque de Android e iOS.

Uso, desde la raíz:  python -X utf8 tool/icon/build_marca.py
"""
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import arte  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]


def main():
    f = RAIZ / 'assets/marca/puno.png'
    f.parent.mkdir(parents=True, exist_ok=True)
    svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">'
           f'{arte.defs()}{arte.capa_puno(.9)}</svg>')
    arte.pintar(svg, f)
    Image.open(f).convert('RGBA').resize((640, 640), Image.LANCZOS).save(f, optimize=True)
    print(f, f.stat().st_size)

    # El emblema, con el mismo dibujo que `Emblema` (lib/theme/marca.dart): 176 dp
    # dentro de los 288 que pide Android 12 (se ve el círculo de 192).
    px = 1152
    c, r = px / 2, 176 * 4 / 2
    e = 2 * r * 1.02 / 1024
    rayos = arte.rayos(c, c, 12, r * .82, '#ffffff', .5)
    emblema = (
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{px}" height="{px}" viewBox="0 0 {px} {px}">{arte.defs()}'
        f'<clipPath id="o"><polygon points="{arte.octogono(c, c, r * .815)}"/></clipPath>'
        f'<polygon points="{arte.octogono(c, c, r)}" fill="{arte.TINTA}"/>'
        f'<polygon points="{arte.octogono(c, c, r * .95)}" fill="url(#oro)"/>'
        f'<polygon points="{arte.octogono(c, c, r * .855)}" fill="{arte.TINTA}"/>'
        f'<polygon points="{arte.octogono(c, c, r * .815)}" fill="url(#sol)"/><g clip-path="url(#o)">{rayos}</g>'
        f'<g transform="translate({c - 512 * e} {c - 512 * e}) scale({e})">{arte.capa_puno(.9)}</g></svg>')
    g = RAIZ / 'build/emblema.png'
    g.parent.mkdir(exist_ok=True)
    arte.pintar(emblema, g, px, px)
    im = Image.open(g).convert('RGBA')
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
