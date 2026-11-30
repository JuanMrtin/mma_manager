"""Genera el icono de la app: la jaula, oscura y con filo rojo, y MMA en Oswald cursiva.

Uso, desde la raíz del proyecto:  python tool/icon/build_icon.py

Escribe los ic_launcher de Android (normal y adaptativo) y el de 512 px que pide
Google Play en docs/store/.
"""
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parents[2]
FUENTE = RAIZ / 'assets/fonts/Oswald-Bold.ttf'
RES = RAIZ / 'android/app/src/main/res'

FONDO = (7, 8, 10, 255)
ROJO = (229, 24, 47, 255)
TIZA = (244, 242, 236, 255)
LONA = (20, 23, 28, 255)

DENSIDADES = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
ESCALA = 4  # se dibuja a mayor tamaño y se reduce, para que los bordes salgan limpios


def octogono(lado, x0, y0):
    c = lado * 0.293
    x1, y1 = x0 + lado, y0 + lado
    return [
        (x0 + c, y0), (x1 - c, y0), (x1, y0 + c), (x1, y1 - c),
        (x1 - c, y1), (x0 + c, y1), (x0, y1 - c), (x0, y0 + c),
    ]


def marca(lienzo, centro, lado):
    """Pinta el octágono, las letras en cursiva y la barra de la casa."""
    capa = Image.new('RGBA', lienzo.size, (0, 0, 0, 0))
    dibujo = ImageDraw.Draw(capa)
    x0, y0 = centro[0] - lado / 2, centro[1] - lado / 2
    dibujo.polygon(octogono(lado, x0, y0), fill=ROJO)
    borde = lado * 0.05
    dibujo.polygon(octogono(lado - borde * 2, x0 + borde, y0 + borde), fill=LONA)
    lienzo.alpha_composite(capa)

    objetivo = lado * 0.68
    fuente = ImageFont.truetype(str(FUENTE), int(lado * 0.5))
    caja = fuente.getbbox('MMA')
    fuente = ImageFont.truetype(str(FUENTE), int(lado * 0.5 * objetivo / (caja[2] - caja[0])))
    caja = fuente.getbbox('MMA')
    ancho, alto = caja[2] - caja[0], caja[3] - caja[1]

    letras = Image.new('RGBA', (int(ancho * 1.5), int(alto * 1.5)), (0, 0, 0, 0))
    ImageDraw.Draw(letras).text((ancho * 0.25 - caja[0], alto * 0.25 - caja[1]), 'MMA', font=fuente, fill=TIZA)
    cizalla = 0.2
    letras = letras.transform(
        letras.size, Image.AFFINE, (1, cizalla, -cizalla * letras.size[1] / 2, 0, 1, 0), Image.BICUBIC)
    subida = alto * 0.12
    lienzo.alpha_composite(
        letras, (int(centro[0] - letras.size[0] / 2), int(centro[1] - letras.size[1] / 2 - subida)))

    # La barra inclinada que firma los titulares del juego.
    capa = Image.new('RGBA', lienzo.size, (0, 0, 0, 0))
    y = centro[1] + alto / 2 + lado * 0.035
    grueso = lado * 0.055
    izquierda = centro[0] - ancho * 0.5
    largo = ancho * 0.72
    inclinacion = grueso * cizalla * 2
    ImageDraw.Draw(capa).polygon([
        (izquierda + inclinacion, y), (izquierda + largo + inclinacion, y),
        (izquierda + largo, y + grueso), (izquierda, y + grueso),
    ], fill=ROJO)
    lienzo.alpha_composite(capa)


def icono(px, fondo=True, proporcion=0.84):
    s = px * ESCALA
    lienzo = Image.new('RGBA', (s, s), FONDO if fondo else (0, 0, 0, 0))
    marca(lienzo, (s / 2, s / 2), s * proporcion)
    return lienzo.resize((px, px), Image.LANCZOS)


def main():
    for nombre, factor in DENSIDADES.items():
        carpeta = RES / f'mipmap-{nombre}'
        carpeta.mkdir(exist_ok=True)
        icono(int(48 * factor)).convert('RGB').save(carpeta / 'ic_launcher.png')
        # Adaptativo: el sistema recorta, así que la marca va en la zona segura.
        icono(int(108 * factor), fondo=False, proporcion=0.56).save(carpeta / 'ic_launcher_foreground.png')

    tienda = RAIZ / 'docs/store'
    tienda.mkdir(parents=True, exist_ok=True)
    icono(512).convert('RGB').save(tienda / 'icon_512.png')
    # iOS: los tamaños que pide el catálogo del proyecto.
    ios = RAIZ / 'ios' / 'Runner' / 'Assets.xcassets' / 'AppIcon.appiconset'
    for im in json.loads((ios / 'Contents.json').read_text(encoding='utf-8'))['images']:
        px = round(float(im['size'].split('x')[0]) * float(im['scale'][0]))
        icono(px).convert('RGB').save(ios / im['filename'])
    print('Iconos generados')


if __name__ == '__main__':
    main()
