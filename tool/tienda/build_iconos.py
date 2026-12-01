"""Los iconos de las compras para Play Console (512 x 512, PNG de 32 bits, sin
texto ni marca): la jaula del icono y el símbolo de cada compra.

Uso, desde la raíz:  FLUTTER_ROOT=C:/dev/flutter python -X utf8 tool/tienda/build_iconos.py
"""
import os
import re
import sys
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RAIZ / 'tool/icon'))
import arte  # noqa: E402

FLUTTER = Path(os.environ.get('FLUTTER_ROOT', 'C:/dev/flutter'))
FUENTE = FLUTTER / 'bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf'
ICONOS = (FLUTTER / 'packages/flutter/lib/src/material/icons.dart').read_text(encoding='utf-8')

# id: (símbolo, fondo, color del símbolo)
PRODUCTOS = {
    'vip_sin_anuncios': ('workspace_premium', 'fuego', 'url(#oro)'),
    'editor_peleador': ('edit', 'azul', 'url(#oro)'),
    'tres_partidas': ('filter_none', 'azul', '#fff'),
    'rejuvenecer': ('hourglass_top', 'noche', 'url(#oro)'),
    'segunda_oportunidad': ('replay', 'fuego', '#fff'),
    'segunda_oportunidad_3': ('replay', 'fuego', '#fff'),
    'puesta_a_punto': ('healing', 'verde', '#fff'),
    'bolsa_campeon': ('payments', 'noche', 'url(#oro)'),
}


def glifo(nombre):
    return f'&#{int(re.search(rf"IconData {nombre} = IconData\((0x[0-9a-f]+)", ICONOS).group(1), 16)};'


def svg(producto):
    nombre, fondo, color = PRODUCTOS[producto]
    t = arte.TINTA
    marco = 'url(#oro)' if fondo != 'noche' else '#ff2438'
    g = glifo(nombre)

    def simbolo(x, y, cuerpo):
        return (f'<text x="{x}" y="{y}" font-family="MI" font-size="{cuerpo}" text-anchor="middle" dominant-baseline="central" '
                f'fill="{color}" stroke="{t}" stroke-width="30" paint-order="stroke" stroke-linejoin="round">{g}</text>')

    if producto == 'segunda_oportunidad_3':
        dentro = simbolo(512, 366, 350) + simbolo(352, 646, 350) + simbolo(672, 646, 350)
    elif producto == 'tres_partidas':
        dentro = ''.join(
            f'<rect x="{262 + i * 80}" y="{422 - i * 110 + 110}" width="340" height="250" rx="22" fill="{c}" stroke="{t}" stroke-width="26"/>'
            for i, c in ((2, '#ff2438'), (1, '#ffc21f'), (0, '#fff')))
        dentro += f'<path d="M330 594 L520 594 M330 660 L460 660" stroke="{t}" stroke-width="30" stroke-linecap="round"/>'
        dentro = f'<g transform="translate(0 -35)">{dentro}</g>'
    else:
        dentro = simbolo(512, 520, 560)
    return (f'<style>@font-face{{font-family:MI;src:url({FUENTE.as_uri()})}}</style>'
            f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">{arte.defs()}'
            f'<radialGradient id="verde"><stop offset="0" stop-color="#4be38a"/><stop offset=".6" stop-color="#12a150"/><stop offset="1" stop-color="#064d26"/></radialGradient>'
            f'<rect width="1024" height="1024" fill="url(#{fondo})"/>{arte.rayos(512, 512, 18, 900, "#fff", .12)}'
            f'<polygon points="{arte.octogono(512, 512, 490)}" fill="{t}"/><polygon points="{arte.octogono(512, 512, 466)}" fill="{marco}"/>'
            f'<polygon points="{arte.octogono(512, 512, 424)}" fill="{t}"/><polygon points="{arte.octogono(512, 512, 408)}" fill="url(#{fondo})"/>'
            f'{dentro}</svg>')


def main():
    salida = RAIZ / 'docs/store/compras'
    salida.mkdir(parents=True, exist_ok=True)
    for p in PRODUCTOS:
        f = salida / f'{p}.png'
        arte.pintar(svg(p), f)
        Image.open(f).convert('RGBA').resize((512, 512), Image.LANCZOS).save(f)
        print(f.name)


if __name__ == '__main__':
    main()
