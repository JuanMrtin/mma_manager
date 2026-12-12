"""Genera el gráfico de funciones de Google Play (1024 x 500), uno por idioma,
con la estética del inicio: el pabellón en penumbra, el emblema a la derecha,
el logo del nombre a la izquierda y la frase de la casa. Lo importante, lejos de
los bordes, que Google puede recortar.

Uso, desde la raíz del proyecto:  python -X utf8 tool/icon/build_feature.py

Escribe docs/store/feature_graphic.png (español), feature_graphic_en.png y
feature_graphic_pt.png.
"""
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter, ImageFont, ImageOps

sys.path.insert(0, str(Path(__file__).resolve().parent))
import emblema_fuente  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
FRASES = {
    '': ('DE AMATEUR AL CINTURÓN', 'PELEADOR · ENTRENADOR · PROMOTOR · MÁNAGER'),
    '_en': ('FROM AMATEUR TO CHAMPION', 'FIGHTER · COACH · PROMOTER · MANAGER'),
    '_pt': ('DE AMADOR AO CINTURÃO', 'LUTADOR · TREINADOR · PROMOTOR · EMPRESÁRIO'),
}
W, H = 2048, 1000
ORO = (255, 194, 31)


def fondo():
    """El pabellón en blanco y negro, oscurecido y con viñeta, como el inicio."""
    foto = Image.open(RAIZ / 'assets/imagenes/escena_pabellon_2.webp').convert('RGB')
    foto = ImageOps.fit(foto, (W, H), Image.LANCZOS, centering=(0.5, 0.4))
    foto = ImageEnhance.Brightness(ImageOps.grayscale(foto).convert('RGB')).enhance(0.55)
    velo = Image.new('L', (W, H))
    d = ImageDraw.Draw(velo)
    for i in range(W):
        # Más oscuro a la izquierda, donde va el texto.
        d.line([(i, 0), (i, H)], fill=int(215 * max(0, 1 - i / (W * 0.62)) ** 1.2))
    foto = Image.composite(Image.new('RGB', (W, H), (8, 8, 9)), foto, velo)
    # El foco dorado sobre el emblema.
    luz = Image.new('RGB', (W, H), (0, 0, 0))
    ImageDraw.Draw(luz).ellipse((1150, 40, 1950, 960), fill=(120, 92, 30))
    luz = luz.filter(ImageFilter.GaussianBlur(160))
    return ImageChops.add(foto, luz)


def grafico(frase, sub):
    im = fondo().convert('RGBA')
    lado = 760
    sombra = Image.new('RGBA', (W, H), (0, 0, 0, 0))
    em = emblema_fuente.recorte(lado)
    sombra.paste((0, 0, 0, 150), (1170, 150), em.split()[3])
    im.alpha_composite(sombra.filter(ImageFilter.GaussianBlur(18)))
    im.alpha_composite(em, (1160, 120))
    logo = Image.open(RAIZ / 'assets/marca/logo_nombre.webp').convert('RGBA')
    ancho = 1000
    logo = logo.resize((ancho, int(ancho * logo.height / logo.width)), Image.LANCZOS)
    im.alpha_composite(logo, (130, 150))
    d = ImageDraw.Draw(im)
    negrita = ImageFont.truetype(str(RAIZ / 'assets/fonts/Oswald-Bold.ttf'), 72)
    media = ImageFont.truetype(str(RAIZ / 'assets/fonts/Oswald-SemiBold.ttf'), 40)
    y = 150 + logo.height + 60
    d.rectangle((150, y, 150 + 120, y + 10), fill=ORO)
    d.text((150, y + 34), frase, font=negrita, fill=(255, 255, 255))
    d.text((152, y + 134), sub, font=media, fill=(200, 200, 205))
    return im.convert('RGB')


def main():
    tienda = RAIZ / 'docs/store'
    for sufijo, (frase, sub) in FRASES.items():
        p = tienda / f'feature_graphic{sufijo}.png'
        grafico(frase, sub).resize((1024, 500), Image.LANCZOS).save(p)
    print('Gráficos de funciones generados')


if __name__ == '__main__':
    main()
