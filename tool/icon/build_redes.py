"""Genera la foto de perfil y los banners de las redes con la marca de diciembre
de 2026 (la del gráfico de la tienda): el pabellón en grises, el emblema de oro
y el logo del nombre.

Uso, desde la raíz del proyecto:  python -X utf8 tool/icon/build_redes.py

Escribe en campana_bestar_mma/redes/ (fuera del repositorio):
  - perfil.png          1080 x 1080, para X, Instagram, TikTok y YouTube. Lo
                        importante cabe en el círculo con el que lo recortan.
  - banner_x.jpg        1500 x 500. Abajo a la izquierda lo tapa la foto de
                        perfil: ahí no va nada.
  - banner_youtube.jpg  2560 x 1440. En el móvil solo se ve la franja central
                        (1546 x 423): todo lo que se lee va dentro.
"""
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter, ImageFont, ImageOps

sys.path.insert(0, str(Path(__file__).resolve().parent))
import emblema_fuente  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
SALIDA = RAIZ / 'campana_bestar_mma' / 'redes'
ORO = (255, 194, 31)
FRASE = 'DE AMATEUR AL CINTURÓN'
SUB = 'PELEADOR · ENTRENADOR · PROMOTOR · MÁNAGER'


def pabellon(w, h, oscuro_izq=0.0, centrado=(0.5, 0.4), brillo=0.55):
    """El pabellón en blanco y negro, oscurecido; [oscuro_izq] oscurece la
    izquierda (donde va el texto) en esa fracción del ancho."""
    foto = Image.open(RAIZ / 'assets/imagenes/escena_pabellon_2.webp').convert('RGB')
    foto = ImageOps.fit(foto, (w, h), Image.LANCZOS, centering=centrado)
    foto = ImageEnhance.Brightness(ImageOps.grayscale(foto).convert('RGB')).enhance(brillo)
    if oscuro_izq > 0:
        velo = Image.new('L', (w, h))
        d = ImageDraw.Draw(velo)
        for i in range(w):
            d.line([(i, 0), (i, h)], fill=int(215 * max(0, 1 - i / (w * oscuro_izq)) ** 1.2))
        foto = Image.composite(Image.new('RGB', (w, h), (8, 8, 9)), foto, velo)
    return foto


def foco(im, caja, color=(120, 92, 30), radio=160):
    """Un foco dorado difuminado en [caja]."""
    luz = Image.new('RGB', im.size, (0, 0, 0))
    ImageDraw.Draw(luz).ellipse(caja, fill=color)
    return ImageChops.add(im, luz.filter(ImageFilter.GaussianBlur(radio)))


def emblema(im, lado, x, y, sombra=150):
    em = emblema_fuente.recorte(lado)
    capa = Image.new('RGBA', im.size, (0, 0, 0, 0))
    capa.paste((0, 0, 0, sombra), (x + lado // 76, y + lado // 25), em.split()[3])
    im.alpha_composite(capa.filter(ImageFilter.GaussianBlur(max(6, lado // 40))))
    im.alpha_composite(em, (x, y))


def logo(ancho):
    l = Image.open(RAIZ / 'assets/marca/logo_nombre.webp').convert('RGBA')
    return l.resize((ancho, int(ancho * l.height / l.width)), Image.LANCZOS)


def texto(im, x, y, escala):
    """La raya de oro, la frase y los cuatro oficios, desde (x, y)."""
    d = ImageDraw.Draw(im)
    negrita = ImageFont.truetype(str(RAIZ / 'assets/fonts/Oswald-Bold.ttf'), int(72 * escala))
    media = ImageFont.truetype(str(RAIZ / 'assets/fonts/Oswald-SemiBold.ttf'), int(40 * escala))
    d.rectangle((x, y, x + int(120 * escala), y + int(10 * escala)), fill=ORO)
    d.text((x, y + int(34 * escala)), FRASE, font=negrita, fill=(255, 255, 255))
    d.text((x + 2, y + int(134 * escala)), SUB, font=media, fill=(200, 200, 205))


def perfil():
    """El emblema solo, grande, sobre el pabellón muy oscuro con su foco: se
    reconoce en pequeño y no se corta en el círculo."""
    n = 2160
    im = pabellon(n, n, centrado=(0.5, 0.45), brillo=0.32)
    im = foco(im, (n * 0.12, n * 0.12, n * 0.88, n * 0.88), color=(130, 98, 30), radio=260)
    # Viñeta: los bordes, casi negros.
    vin = Image.new('L', (n, n), 0)
    ImageDraw.Draw(vin).ellipse((-n * 0.15, -n * 0.15, n * 1.15, n * 1.15), fill=255)
    vin = vin.filter(ImageFilter.GaussianBlur(220))
    im = Image.composite(im, Image.new('RGB', (n, n), (6, 6, 7)), vin).convert('RGBA')
    lado = int(n * 0.74)
    emblema(im, lado, (n - lado) // 2, (n - lado) // 2 - n // 60, sombra=170)
    return im.convert('RGB').resize((1080, 1080), Image.LANCZOS)


def banner_x():
    w, h = 3000, 1000
    im = foco(pabellon(w, h, oscuro_izq=0.7, centrado=(0.5, 0.35)), (1900, 0, 2900, 1000)).convert('RGBA')
    lado = 820
    emblema(im, lado, 2020, (h - lado) // 2 - 10)
    # El logo y la frase, en el centro y arriba: abajo a la izquierda va la
    # foto de perfil.
    lg = logo(1050)
    x = 820
    im.alpha_composite(lg, (x, 90))
    texto(im, x + 20, 90 + lg.height + 50, 1.0)
    return im.convert('RGB').resize((1500, 500), Image.LANCZOS)


def banner_youtube():
    w, h = 2560, 1440
    im = pabellon(w, h, centrado=(0.5, 0.4), brillo=0.5)
    # Lo que se ve en todos los aparatos: 1546 x 423 en el centro.
    sx, sy = (w - 1546) // 2, (h - 423) // 2
    velo = Image.new('L', (w, h), 0)
    ImageDraw.Draw(velo).rectangle((0, sy - 120, w, sy + 423 + 120), fill=170)
    velo = velo.filter(ImageFilter.GaussianBlur(90))
    im = Image.composite(Image.new('RGB', (w, h), (8, 8, 9)), im, velo)
    im = foco(im, (sx + 1000, sy - 200, sx + 1700, sy + 620), radio=140).convert('RGBA')
    lado = 400
    emblema(im, lado, sx + 1546 - lado - 10, sy + (423 - lado) // 2)
    lg = logo(640)
    im.alpha_composite(lg, (sx + 40, sy + 10))
    texto(im, sx + 56, sy + 10 + lg.height + 28, 0.62)
    return im.convert('RGB')


def main():
    SALIDA.mkdir(parents=True, exist_ok=True)
    perfil().save(SALIDA / 'perfil.png')
    banner_x().save(SALIDA / 'banner_x.jpg', quality=93)
    banner_youtube().save(SALIDA / 'banner_youtube.jpg', quality=93)
    print('Perfil y banners generados en', SALIDA)


if __name__ == '__main__':
    main()
