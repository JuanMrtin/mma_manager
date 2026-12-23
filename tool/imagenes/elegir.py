"""Pasa las imágenes generadas por `ia.py` a assets/imagenes/ (WebP, al tamaño
en que se enseñan) y compone las cabeceras de los canales inventados (la foto
ancha, el logo y el nombre).

Uso:  python tool/imagenes/elegir.py [--hoja]
Las que se descartan al revisarlas van en DESCARTADAS: no se copian y la app
no las pide (los recuentos de `imagenes_apps.dart` salen de aquí).
"""
import re
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

sys.path.insert(0, str(Path(__file__).parent))
from generar import COLOR_CANAL, NOMBRES_CANAL, texto_svg  # noqa: E402
from ia import SALIDA as GENERADAS  # noqa: E402
from pintor import RAIZ, pintar_lote  # noqa: E402

DESTINO = RAIZ / 'assets' / 'imagenes'

# Las que no pasaron la revisión (manos raras, caras deformes, texto).
DESCARTADAS = {'prensa_0', 'cara_2', 'hombre_1', 'hombre_0',
               # De los deportes: con cosas de otro (guantes sin guantes, cuerdas en un tapiz, jaula) o posturas imposibles.
               'dep-sinGuantes_0', 'dep-sinGuantes_1', 'dep-sinGuantes_2', 'dep-judo_1', 'dep-judo_2', 'dep-sanda_0', 'dep-sanda_1',
               'dep-sanda_2', 'dep-greco_1', 'dep-greco_2', 'dep-libre_2', 'dep-jiujitsu_0', 'dep-muayThai_2', 'dep-sinGi_2', 'dep-sambo_0', 'dep-sambo_2',
               'dep-combatSambo_0', 'dep-combatSambo_1', 'dep-combatSambo_2', 'dep-karate_1', 'dep-taekwondo_1', 'dep-taekwondo_2',
               'dep-boxeoAmateur_1', 'dep-fullContact_1', 'dep-lethwei_0', 'dep-lethwei_1', 'dep-lethwei_2', 'dep-universitaria_0', 'dep-universitaria_1',
               'dep-combateDeSuelo_0', 'dep-combateDeSuelo_1', 'dep-combateDeSuelo_2', 'dep-soloSumision_0', 'dep-soloSumision_1',
               'dep-soloSumision_2', 'dep-judo_6', 'dep-sinGuantes_3', 'dep-sanda_3', 'dep-sanda_4',
               'dep-combatSambo_5', 'dep-combatSambo_6', 'dep-greco_3', 'dep-lethwei_5', 'dep-lethwei_6', 'dep-sambo_3', 'dep-sambo_4', 'dep-sambo_5', 'dep-sambo_6', 'dep-sanda_5', 'dep-sanda_6', 'dep-taekwondo_3', 'dep-taekwondo_4', 'dep-taekwondo_5', 'dep-taekwondo_6',
               # De un solo deportista, pero con cuerdas o rejas detrás donde el deporte no las tiene, o con otra ropa.
               'dep-greco_13', 'dep-jiujitsu_13', 'dep-karate_10', 'dep-libre_10', 'dep-universitaria_12', 'dep-taekwondo_11', 'dep-taekwondo_13',
               'dep-combatSambo_10', 'dep-combatSambo_12', 'dep-combatSambo_13', 'dep-sambo_10', 'dep-sambo_12', 'dep-sinGi_10', 'dep-sanda_12', 'dep-sanda_13',
               'dep-soloSumision_10', 'dep-soloSumision_11', 'dep-soloSumision_12', 'dep-soloSumision_13', 'dep-combateDeSuelo_11', 'dep-combateDeSuelo_12', 'dep-combateDeSuelo_13', 'dep-fullContact_10', 'dep-fullContact_11', 'dep-fullContact_12', 'dep-fullContact_13',
               # Brazos de más, manos que no son de nadie o cuerpos fundidos.
               'dep-universitaria_2', 'dep-greco_6', 'dep-sinGi_1', 'suelo_3', 'golpe_0', 'golpe_4', 'golpe_12', 'golpe_14', 'celebra_3', 'dep-libre_0', 'dep-boxeo_0', 'dep-boxeoAmateur_0', 'dep-combatSambo_3', 'dep-fullContact_0', 'dep-greco_0', 'dep-greco_4', 'dep-greco_5', 'dep-jiujitsu_1', 'dep-jiujitsu_2', 'dep-judo_3', 'dep-judo_5', 'dep-kickboxing_1', 'dep-kickboxing_2', 'dep-muayAmateur_1', 'dep-sambo_1', 'dep-sinGi_0', 'dep-taekwondo_0', 'golpe_1', 'golpe_3', 'suelo_0', 'suelo_1', 'suelo_2', 'careo_0', 'careo_4', 'celebra_1', 'firma_0'}  # prensa_0: logo de una marca real; cara_2: dibujo con letras; hombre_1: collage; hombre_0: cara demasiado cerca.

ESCENAS = ['guardia', 'celebra', 'careo', 'golpe', 'suelo', 'entreno', 'prensa', 'firma', 'pabellon', 'historia']
CARAS = {'hombre': 'persona_h', 'mujer': 'persona_m', 'cara': 'cara'}


def buenas(prefijo):
    return sorted((f for f in GENERADAS.glob(f'{prefijo}_*.png') if f.stem not in DESCARTADAS),
                  key=lambda f: int(f.stem.rsplit('_', 1)[1]))


def deportes():
    """Las de cada deporte (dep-<deporte>_N): `python tool/imagenes/elegir.py --deportes` hace solo estas."""
    from ia import DEPORTES
    for viejo in DESTINO.glob('dep_*.webp'):
        viejo.unlink()
    n = {}
    for d in DEPORTES:
        fs = buenas(f'dep-{d}')
        n[f'dep_{d}'] = len(fs)
        for i, f in enumerate(fs):
            im = Image.open(f).convert('RGB').resize((896, 512), Image.LANCZOS)
            im.save(DESTINO / f'dep_{d}_{i}.webp', 'WEBP', quality=72, method=6)
    return n


def escenas():
    """Las escenas de pelea. El pabellón no cambia de orden: el 2 es el fondo del juego (`kFotoDelFondo`)."""
    n = {}
    for e in ESCENAS:
        fs = buenas(e)
        n[e] = len(fs)
        for i, f in enumerate(fs):
            im = Image.open(f).convert('RGB').resize((896, 512), Image.LANCZOS)
            im.save(DESTINO / f'escena_{e}_{i}.webp', 'WEBP', quality=76, method=6)
    return n


def main():
    DESTINO.mkdir(parents=True, exist_ok=True)
    # `--deportes` y `--escenas`: solo esas, y las cuentas de las demás se quedan.
    if '--deportes' in sys.argv or '--escenas' in sys.argv:
        ya = (RAIZ / 'lib' / 'widgets' / 'imagenes_cuentas.dart').read_text(encoding='utf-8')
        cuentas = {k: int(v) for k, v in re.findall(r"'(\w+)': (\d+)", ya) if '--deportes' not in sys.argv or not k.startswith('dep_')}
        if '--escenas' in sys.argv:
            for viejo in DESTINO.glob('escena_*.webp'):
                viejo.unlink()
            cuentas.update(escenas())
        if '--deportes' in sys.argv:
            cuentas.update(deportes())
        cuentas_dart(cuentas)
        print('Recuentos:', cuentas)
        return
    # Los canales inventados de Tubo se quitaron (diciembre de 2026): ya no se
    # hacen sus cabeceras ni la cara de Kiko. Solo quedan los creadores reales,
    # con sus imágenes en assets/canales/.
    hay_anchas = False
    prefijos = ('escena_', 'persona_', 'cara_', 'streamer_', 'fondo_', 'peleador_')
    for viejo in DESTINO.glob('*.webp'):
        if viejo.name.startswith(prefijos):
            viejo.unlink()
    cuentas = escenas()
    for origen, nombre in CARAS.items():
        fs = buenas(origen)
        cuentas[nombre] = len(fs)
        for i, f in enumerate(fs):
            im = Image.open(f).convert('RGB')
            # De medio cuerpo, tal cual: sin acercar la cara.
            lado = min(im.size)
            x = (im.width - lado) // 2
            im = im.crop((x, 0, x + lado, lado)).resize((256, 256), Image.LANCZOS)
            im.save(DESTINO / f'{nombre}_{i}.webp', 'WEBP', quality=80, method=6)
    cuentas.update(deportes())
    if hay_anchas:
        cabeceras()
    cuentas_dart(cuentas)
    print('Recuentos:', cuentas)
    total = sum(f.stat().st_size for f in DESTINO.glob('*.webp'))
    print(f'{len(list(DESTINO.glob("*.webp")))} imágenes, {total / 1024:.0f} KB')
    if '--hoja' in sys.argv:
        hoja()


def cuentas_dart(cuentas):
    """Cuántas hay de cada una, para `imagenes_apps.dart`: lo genera esto."""
    filas = ''.join(f"  '{k}': {v},\n" for k, v in cuentas.items())
    (RAIZ / 'lib' / 'widgets' / 'imagenes_cuentas.dart').write_text(
        '// GENERADO por tool/imagenes/elegir.py: no editar a mano.\n'
        '// Cuántas imágenes hay de cada clase en assets/imagenes/.\n'
        f'const Map<String, int> kCuentasDeImagenes = {{\n{filas}}};\n', encoding='utf-8')


def cabeceras():
    """La foto ancha con el color del canal, su logo y su nombre."""
    anchas = buenas('ancha')
    textos = []
    tmp = RAIZ / 'build' / 'cabeceras_tmp'
    tmp.mkdir(parents=True, exist_ok=True)
    for canal, nombre in NOMBRES_CANAL.items():
        textos.append((texto_svg(nombre, 1500, 236, 250, COLOR_CANAL[canal]), str(tmp / f'{canal}.png'), 1500, 236))
    pintar_lote(textos)
    for k, canal in enumerate(NOMBRES_CANAL):
        foto = Image.open(anchas[k % len(anchas)]).convert('RGB')
        foto = foto.resize((1500, int(foto.height * 1500 / foto.width)), Image.LANCZOS)
        y = (foto.height - 236) // 2
        img = foto.crop((0, y, 1500, y + 236)).convert('RGBA')
        # Un velo del color del canal y oscuro a la izquierda, donde va el nombre.
        c = COLOR_CANAL[canal]
        velo = np.zeros((236, 1500, 4), 'uint8')
        velo[..., 0], velo[..., 1], velo[..., 2] = int(c[1:3], 16) // 3, int(c[3:5], 16) // 3, int(c[5:7], 16) // 3
        velo[..., 3] = (np.clip(1 - np.arange(1500) / 1100, 0.25, 1) * 200)[None, :]
        img = Image.alpha_composite(img, Image.fromarray(velo))
        nombre_logo = f'{"persona_kiko" if canal == "kiko" else "canal_" + canal}.webp'
        logo = Image.open(DESTINO / nombre_logo).convert('RGBA').resize((176, 176), Image.LANCZOS)
        if canal == 'kiko':
            m = Image.new('L', logo.size, 0)
            ImageDraw.Draw(m).ellipse((2, 2, 173, 173), fill=255)
            logo.putalpha(m)
        sombra = Image.new('RGBA', (236, 236), (0, 0, 0, 0))
        sombra.paste((0, 0, 0, 170), (30, 38, 206, 214), logo.split()[3])
        img.alpha_composite(sombra.filter(ImageFilter.GaussianBlur(10)), (24, 0))
        img.alpha_composite(logo, (54, 30))
        img.alpha_composite(Image.open(tmp / f'{canal}.png').convert('RGBA'))
        img.convert('RGB').save(DESTINO / f'cabecera_{canal}.webp', 'WEBP', quality=84, method=6)


def hoja():
    fs = sorted(DESTINO.glob('*.webp'))
    col, lado = 8, 190
    h = Image.new('RGB', (col * lado, ((len(fs) + col - 1) // col) * lado), (24, 24, 28))
    for i, f in enumerate(fs):
        im = Image.open(f).convert('RGB')
        im.thumbnail((lado - 6, lado - 6))
        h.paste(im, ((i % col) * lado + 3, (i // col) * lado + 3))
    h.save(RAIZ / 'build' / 'imagenes_hoja.png')


if __name__ == '__main__':
    main()
