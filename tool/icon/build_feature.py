"""Genera el gráfico de funciones de Google Play (1024 x 500), uno por idioma:
la jaula de la marca a la derecha, BeStar MMA en Oswald cursiva y la frase de
la casa, con la estética de "Noche de velada" (casi negro, plano, rojo).

Uso, desde la raíz del proyecto:  python tool/icon/build_feature.py

Escribe docs/store/feature_graphic.png (español), feature_graphic_en.png y
feature_graphic_pt.png.
"""
from pathlib import Path
import sys

from PIL import Image, ImageDraw, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
from build_icon import FONDO, ROJO, TIZA, marca, octogono  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
BOLD = RAIZ / 'assets/fonts/Oswald-Bold.ttf'
SEMI = RAIZ / 'assets/fonts/Oswald-SemiBold.ttf'
ANCHO, ALTO = 1024, 500
ESCALA = 2
GRIS = (154, 160, 168, 255)

FRASES = {
    '': ('DEL AMATEUR AL CINTURÓN', 'Y al otro lado, como entrenador'),
    '_en': ('FROM AMATEUR TO CHAMPION', 'And the other side, as a coach'),
    '_pt': ('DO AMADOR AO CINTURÃO', 'E do outro lado, como treinador'),
}


def cursiva(texto, fuente, color, cizalla=0.2):
    """El texto en cursiva, como los titulares del juego."""
    caja = fuente.getbbox(texto)
    ancho, alto = caja[2] - caja[0], caja[3] - caja[1]
    capa = Image.new('RGBA', (int(ancho * 1.3) + 10, int(alto * 1.6)), (0, 0, 0, 0))
    ImageDraw.Draw(capa).text((alto * 0.2 - caja[0], alto * 0.3 - caja[1]), texto, font=fuente, fill=color)
    return capa.transform(capa.size, Image.AFFINE, (1, cizalla, -cizalla * capa.size[1] / 2, 0, 1, 0), Image.BICUBIC)


def grafico(frase, sub):
    w, h = ANCHO * ESCALA, ALTO * ESCALA
    lienzo = Image.new('RGBA', (w, h), FONDO)

    # La malla de la jaula, a media luz, recortada por un octágono grande a la derecha.
    lado = h * 1.15
    x0, y0 = w * 0.62, (h - lado) / 2
    malla = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(malla)
    paso = 26 * ESCALA
    for x in range(-h, w + h, paso):
        d.line([(x, 0), (x + h, h)], fill=(244, 242, 236, 22), width=ESCALA)
        d.line([(x + h, 0), (x, h)], fill=(244, 242, 236, 22), width=ESCALA)
    mascara = Image.new('L', (w, h), 0)
    ImageDraw.Draw(mascara).polygon(octogono(lado, x0, y0), fill=255)
    recortada = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    recortada.paste(malla, (0, 0), mascara)
    lienzo.alpha_composite(recortada)
    borde = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    ImageDraw.Draw(borde).polygon(octogono(lado, x0, y0), outline=(244, 242, 236, 40), width=3 * ESCALA)
    lienzo.alpha_composite(borde)

    # La marca, dentro de la jaula.
    marca(lienzo, (x0 + lado * 0.38, h * 0.5), h * 0.52)

    # BeStar MMA y la frase.
    izq = int(w * 0.06)
    bestar = cursiva('BeStar', ImageFont.truetype(str(BOLD), int(h * 0.30)), TIZA)
    lienzo.alpha_composite(bestar, (izq, int(h * 0.10)))
    mma = cursiva('MMA', ImageFont.truetype(str(BOLD), int(h * 0.22)), ROJO)
    lienzo.alpha_composite(mma, (izq + int(w * 0.005), int(h * 0.40)))
    barra = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    yb = int(h * 0.70)
    ImageDraw.Draw(barra).polygon(
        [(izq + 16, yb), (izq + 16 + 130 * ESCALA, yb), (izq + 130 * ESCALA, yb + 9 * ESCALA), (izq, yb + 9 * ESCALA)],
        fill=ROJO)
    lienzo.alpha_composite(barra)
    lienzo.alpha_composite(cursiva(frase, ImageFont.truetype(str(SEMI), int(h * 0.075)), TIZA, 0.12),
                           (izq - 6, int(h * 0.73)))
    lienzo.alpha_composite(cursiva(sub, ImageFont.truetype(str(SEMI), int(h * 0.05)), GRIS, 0.12),
                           (izq - 6, int(h * 0.87)))
    return lienzo.resize((ANCHO, ALTO), Image.LANCZOS).convert('RGB')


def main():
    tienda = RAIZ / 'docs/store'
    tienda.mkdir(parents=True, exist_ok=True)
    for sufijo, (frase, sub) in FRASES.items():
        grafico(frase, sub).save(tienda / f'feature_graphic{sufijo}.png')
    print('Gráficos de funciones generados')


if __name__ == '__main__':
    main()
