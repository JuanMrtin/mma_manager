"""Genera el gráfico de funciones de Google Play (1024 x 500), uno por idioma: el
puño del icono a la derecha, BeStar MMA y la frase de la casa. Lo importante,
lejos de los bordes, que Google puede recortar.

Uso, desde la raíz del proyecto:  python -X utf8 tool/icon/build_feature.py

Escribe docs/store/feature_graphic.png (español), feature_graphic_en.png y
feature_graphic_pt.png.
"""
import base64
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import arte  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
FRASES = {
    '': ('DE AMATEUR AL CINTURÓN', 'PELEADOR · ENTRENADOR · PROMOTOR · MÁNAGER'),
    '_en': ('FROM AMATEUR TO CHAMPION', 'FIGHTER · COACH · PROMOTER · MANAGER'),
    '_pt': ('DE AMADOR AO CINTURÃO', 'LUTADOR · TREINADOR · PROMOTOR · EMPRESÁRIO'),
}


def fuente():
    def f(n):
        return base64.b64encode((RAIZ / f'assets/fonts/Oswald-{n}.ttf').read_bytes()).decode()
    return (f"<style>@font-face{{font-family:O;font-weight:700;src:url(data:font/ttf;base64,{f('Bold')})}}"
            f"@font-face{{font-family:O;font-weight:600;src:url(data:font/ttf;base64,{f('SemiBold')})}}"
            "text{font-family:O;font-style:normal}</style>")


def grafico(frase, sub):
    t = arte.TINTA
    return f'''{fuente()}<svg xmlns="http://www.w3.org/2000/svg" width="2048" height="1000" viewBox="0 0 2048 1000">{arte.defs()}
<rect width="2048" height="1000" fill="url(#fuego)"/>{arte.rayos(1490, 500, 22, 2200, "#ffb02e", .18)}
<linearGradient id="velo" x1="0" x2="1"><stop offset="0" stop-color="#12030a" stop-opacity=".94"/><stop offset=".5" stop-color="#12030a" stop-opacity=".78"/><stop offset=".72" stop-color="#12030a" stop-opacity="0"/></linearGradient>
<rect width="2048" height="1000" fill="url(#velo)"/>
<g transform="translate(1012 8) scale(.96)">{arte.detras("fuego")}{arte.capa_puno()}</g>
<g transform="skewX(-10)">
<text x="212" y="420" font-size="320" font-weight="700" fill="#fff" stroke="{t}" stroke-width="24" paint-order="stroke" textLength="760" lengthAdjust="spacingAndGlyphs">BeStar</text>
<text x="256" y="660" font-size="250" font-weight="700" fill="#ffc21f" stroke="{t}" stroke-width="24" paint-order="stroke" textLength="560" lengthAdjust="spacingAndGlyphs">MMA</text>
<rect x="272" y="704" width="740" height="18" fill="#ff2438"/>
<text x="290" y="802" font-size="66" font-weight="700" fill="#fff" textLength="740" lengthAdjust="spacingAndGlyphs">{frase}</text>
<text x="304" y="866" font-size="38" font-weight="600" fill="#ffd9a0" textLength="740" lengthAdjust="spacingAndGlyphs">{sub}</text>
</g></svg>'''


def main():
    tienda = RAIZ / 'docs/store'
    for sufijo, (frase, sub) in FRASES.items():
        p = tienda / f'feature_graphic{sufijo}.png'
        arte.pintar(grafico(frase, sub), p, 2048, 1000)
        Image.open(p).convert('RGB').resize((1024, 500), Image.LANCZOS).save(p)
    print('Gráficos de funciones generados')


if __name__ == '__main__':
    main()
