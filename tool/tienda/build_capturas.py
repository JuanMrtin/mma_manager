"""Compone las capturas de la ficha de Google Play: la pantalla de verdad del juego
en su aparato, con el estilo del icono (fuego, jaula de oro y puño), un titular y
el trozo que se destaca.

Uso, desde la raíz:
  CAPTURAS=1 FLUTTER_ROOT=C:/dev/flutter flutter test test/capturas_tienda_test.dart
  python -X utf8 tool/tienda/build_capturas.py [aparato] [idioma] [p:pantalla]
  python -X utf8 tool/tienda/build_capturas.py ios [iphone|ipad] [idioma] [p:pantalla]

Escribe docs/store/capturas/<idioma>/<aparato>/N-nombre.jpg: móvil a 1080 x 1920 y
tabletas a 1440 x 2560 (9:16, lo que pide Google).

Con el filtro `ios`, escribe las variantes específicas de App Store en
docs/store/capturas_ios/<idioma>/<iphone|ipad>/: iPhone 1179 x 2556 e iPad
13 pulgadas 2064 x 2752. Usa las capturas crudas de móvil y tableta10,
respectivamente, pero recompone la composición para cada proporción.
"""
import json
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from PIL import Image, ImageFont

RAIZ = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(RAIZ / 'tool/icon'))
import arte  # noqa: E402

CRUDAS = RAIZ / 'build/capturas/crudas'
SALIDA = RAIZ / 'docs/store/capturas'
SALIDA_IOS = RAIZ / 'docs/store/capturas_ios'
OSWALD = (RAIZ / 'assets/fonts/Oswald-Bold.ttf')

# pantalla: fondo, (dos líneas y apoyo) por idioma.
PANTALLAS = [
    ('cartel', 'fuego', {
        'es': ('DE AMATEUR', 'AL CINTURÓN', 'Crea tu peleador y llévalo a lo más alto'),
        'en': ('FROM AMATEUR', 'TO CHAMPION', 'Create your fighter and reach the top'),
        'pt': ('DE AMADOR', 'AO CINTURÃO', 'Crie seu lutador e chegue ao topo')}),
    ('combate', 'azul', {
        'es': ('TÚ MANDAS', 'EN CADA ASALTO', 'Presión, derribo o distancia: tú decides'),
        'en': ('CALL THE SHOTS', 'EVERY ROUND', 'Pressure, takedown or distance: you decide'),
        'pt': ('VOCÊ MANDA', 'EM CADA ROUND', 'Pressão, queda ou distância: você decide')}),
    ('modos', 'fuego', {
        'es': ('CUATRO MANERAS', 'DE JUGAR', 'Peleador, entrenador, promotor o mánager'),
        'en': ('FOUR WAYS', 'TO PLAY', 'Fighter, coach, promoter or manager'),
        'pt': ('QUATRO JEITOS', 'DE JOGAR', 'Lutador, treinador, promotor ou empresário')}),
    ('ficha', 'noche', {
        'es': ('FORJA A TU', 'CAMPEÓN', 'Habilidades, récord, público y legado'),
        'en': ('BUILD YOUR', 'CHAMPION', 'Skills, record, fans and legacy'),
        'pt': ('FORJE O SEU', 'CAMPEÃO', 'Habilidades, cartel, público e legado')}),
    ('negocia', 'azul', {
        'es': ('NEGOCIA CADA', 'CONTRATO', 'Bolsa, bonus, taquilla y cláusulas'),
        'en': ('NEGOTIATE', 'EVERY DEAL', 'Purse, bonuses, gate and clauses'),
        'pt': ('NEGOCIE CADA', 'CONTRATO', 'Bolsa, bônus, bilheteria e cláusulas')}),
    ('noche', 'fuego', {
        'es': ('MONTA TUS', 'VELADAS', 'Funda tu promotora y llena el pabellón'),
        'en': ('RUN YOUR OWN', 'FIGHT NIGHTS', 'Start your promotion and fill the arena'),
        'pt': ('MONTE SUAS', 'NOITES DE LUTA', 'Crie sua organização e lote o ginásio')}),
    ('movil', 'noche', {
        'es': ('TU VIDA FUERA', 'DE LA JAULA', 'Prensa, marcas, mensajes y negocios'),
        'en': ('YOUR LIFE', 'OUTSIDE THE CAGE', 'Press, brands, messages and business'),
        'pt': ('SUA VIDA FORA', 'DA JAULA', 'Imprensa, marcas, mensagens e negócios')}),
    ('gimnasio', 'fuego', {
        'es': ('CADA GOLPE', 'SE ENTRENA', 'Campamento, sparring y plan de pelea'),
        'en': ('TRAIN', 'EVERY STRIKE', 'Fight camp, sparring and game plan'),
        'pt': ('CADA GOLPE', 'SE TREINA', 'Camp, sparring e plano de luta')}),
]

# Por aparato: lienzo, ancho del aparato, dónde empieza, marco y radios (sobre 1080 de ancho).
APARATOS = {
    'movil': dict(lienzo=(1080, 1920), ancho=700, arriba=500, marco=16, radio=70),
    'tableta7': dict(lienzo=(1440, 2560), ancho=800, arriba=500, marco=24, radio=44),
    'tableta10': dict(lienzo=(1440, 2560), ancho=850, arriba=510, marco=26, radio=40),
}

# Formatos requeridos por App Store Connect. `lienzoBase` conserva las
# coordenadas de composición antes de escalar; `fuente` indica qué captura
# real del juego se inserta en el marco.
APARATOS_IOS = {
    'iphone': dict(lienzo=(1179, 2556), lienzoBase=(1080, 2340), fuente='movil', ancho=700, arriba=500, marco=16, radio=70),
    'ipad': dict(lienzo=(2064, 2752), lienzoBase=(1080, 1440), fuente='tableta10', ancho=600, arriba=420, marco=24, radio=44),
}

# Cómo se pone el trozo que se destaca: ancho, y por encima de dónde está.
DESTACA = {
    'cartel': dict(ancho=985, sube=.50, giro=-3),
    'combate': dict(ancho=985, sube=.62, giro=-2.5),
    'ficha': dict(ancho=760, sube=.5, giro=3),
    'negocia': dict(ancho=960, sube=.5, giro=-2.5),
    'noche': dict(ancho=960, sube=.5, giro=-3),
}
GIROS = {'cartel': -3, 'combate': 3, 'modos': -3, 'ficha': -3, 'negocia': 3, 'noche': 3, 'movil': -3, 'gimnasio': 3}
ACENTO = {'fuego': '#ffc21f', 'noche': '#ff3b4a', 'azul': '#ffc21f'}


def cuerpo(texto, maximo, ancho):
    """El cuerpo con el que [texto] cabe en [ancho]."""
    f = ImageFont.truetype(str(OSWALD), 200)
    return min(maximo, 200 * ancho / f.getlength(texto))


def fondo(estilo, w, h, cy):
    rejilla = ''.join(f'<path d="M{x} 0 L{x + h} {h} M{x + h} 0 L{x} {h}" stroke="#fff" stroke-width="3" opacity=".055"/>'
                      for x in range(-h, w + h, 108))
    marco = {'fuego': 'url(#oro)', 'noche': '#ff2438', 'azul': 'url(#oro)'}[estilo]
    r = 720
    cx = w / 2
    jaula = (f'<polygon points="{arte.octogono(cx, cy, r + 34)}" fill="{arte.TINTA}" opacity=".9"/>'
             f'<polygon points="{arte.octogono(cx, cy, r + 14)}" fill="{marco}"/>'
             f'<polygon points="{arte.octogono(cx, cy, r - 36)}" fill="{arte.TINTA}"/>'
             f'<polygon points="{arte.octogono(cx, cy, r - 52)}" fill="url(#{"sol" if estilo != "noche" else "fuego"})"/>')
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="{h}" viewBox="0 0 {w} {h}" style="position:absolute;inset:0">{arte.defs()}'
            f'<linearGradient id="velo" x1="0" x2="0" y1="0" y2="1"><stop offset="0" stop-color="#0a0206" stop-opacity=".82"/>'
            f'<stop offset=".24" stop-color="#0a0206" stop-opacity=".35"/><stop offset=".4" stop-color="#0a0206" stop-opacity="0"/>'
            f'<stop offset=".8" stop-color="#0a0206" stop-opacity="0"/><stop offset="1" stop-color="#0a0206" stop-opacity=".75"/></linearGradient>'
            f'<rect width="{w}" height="{h}" fill="url(#{estilo})"/>'
            f'{arte.rayos(cx, cy, 22, 2400, {"fuego": "#ffb02e", "noche": "#ff2438", "azul": "#ffffff"}[estilo], .2 if estilo != "azul" else .13)}'
            f'{rejilla}{jaula}<rect width="{w}" height="{h}" fill="url(#velo)"/></svg>')


def titular(l1, l2, apoyo, acento, w):
    t = arte.TINTA
    hueco = w - 150
    c1, c2 = cuerpo(l1, 148, hueco), cuerpo(l2, 168, hueco)
    y1 = 46 + c1
    # Una tilde en la segunda línea necesita su hueco.
    y2 = y1 + c2 * (1.13 if any(x in l2 for x in 'ÁÉÍÓÚÃÂÊÔ') else 1.02)
    f = ImageFont.truetype(str(OSWALD), 46)
    ancho = f.getlength(apoyo) + 84
    k = min(1, (w - 90) / ancho)
    yb = y2 + 42
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{w}" height="520" viewBox="0 0 {w} 520" style="position:absolute;left:0;top:0;overflow:visible">'
            f'{arte.defs()}<g transform="translate({w / 2} 0) skewX(-9)" text-anchor="middle" font-family="O" stroke-linejoin="round" paint-order="stroke">'
            f'<text x="{y1 * .158:.0f}" y="{y1:.0f}" font-size="{c1:.0f}" font-weight="700" fill="#fff" stroke="{t}" stroke-width="22">{l1}</text>'
            f'<text x="{y2 * .158:.0f}" y="{y2:.0f}" font-size="{c2:.0f}" font-weight="700" fill="{acento}" stroke="{t}" stroke-width="22">{l2}</text>'
            f'<g transform="translate({(yb + 40) * .158:.0f} {yb:.0f}) scale({k:.3f})"><rect x="{-ancho / 2:.0f}" y="0" width="{ancho:.0f}" height="78" fill="{t}"/>'
            f'<rect x="{-ancho / 2:.0f}" y="0" width="14" height="78" fill="{acento}"/><rect x="{ancho / 2 - 14:.0f}" y="0" width="14" height="78" fill="{acento}"/>'
            f'<text x="0" y="57" font-size="46" font-weight="700" fill="#fff">{apoyo}</text></g></g></svg>')


def componer(aparato, idioma, n, pantalla, estilo, textos, *, ios=False):
    a = (APARATOS_IOS if ios else APARATOS)[aparato]
    W, H = a['lienzo']
    w, h = a.get('lienzoBase', (1080, 1920))
    z = W / w
    fuente = a.get('fuente', aparato)
    cruda = CRUDAS / fuente / idioma / f'{pantalla}.png'
    iw, ih = Image.open(cruda).size
    ancho, marco = a['ancho'], a['marco']
    alto = ancho * ih / iw
    cy = a['arriba'] + min(alto, h - a['arriba']) * .52
    giro = GIROS[pantalla]
    izq = (w - ancho) / 2
    uri = cruda.as_uri()
    rect = json.loads((CRUDAS / fuente / idioma / f'{pantalla}.json').read_text(encoding='utf-8'))
    pop = ''
    if rect and pantalla in DESTACA:
        d = DESTACA[pantalla]
        x, y, rw, rh = rect
        if pantalla == 'ficha' and rw > rh * 1.45:  # en tableta, solo el radar
            x, rw = x + (rw - rh * 1.45) / 2, rh * 1.45
        pw = d['ancho']
        e = pw / rw
        ph = rh * e
        centro = a['arriba'] + marco + (y + rh / 2) / ih * alto
        arr = max(a['arriba'] + 40, centro - ph * d['sube'])
        pop = (f'<div style="position:absolute;left:{(w - pw) / 2}px;top:{arr}px;width:{pw}px;height:{ph}px;transform:rotate({d["giro"]}deg);'
               f'background:url({uri}) {-x * e}px {-y * e}px / {iw * e}px {ih * e}px;outline:7px solid #ffc21f;'
               f'box-shadow:0 0 0 14px {arte.TINTA},0 40px 70px 16px rgba(0,0,0,.75),0 0 90px rgba(255,194,31,.45)"></div>')
    adorno = ''
    if pantalla in ('cartel', 'modos', 'gimnasio'):
        lado = 560 if pantalla == 'cartel' else 470
        px, py = (w - lado * .78, h - lado * .84) if pantalla != 'gimnasio' else (-lado * .24, h - lado * .84)
        espejo = 'scale(-1 1) translate(-1024 0)' if pantalla == 'gimnasio' else ''
        adorno = (f'<svg width="{lado}" height="{lado}" viewBox="0 0 1024 1024" style="position:absolute;left:{px}px;top:{py}px;overflow:visible;'
                  f'filter:drop-shadow(0 24px 34px rgba(0,0,0,.75))">{arte.defs()}'
                  f'<polygon points="{arte.estallido(512, 520, 640, 400, 14, 4, 1.16)}" fill="{arte.TINTA}"/>'
                  f'<polygon points="{arte.estallido(512, 520, 590, 380, 14, 4, 1.16)}" fill="url(#oro)"/>'
                  f'<polygon points="{arte.estallido(512, 520, 480, 320, 14, 9, 1.1)}" fill="#ff3427"/>'
                  f'<g transform="{espejo}">{arte.capa_puno(.86)}</g></svg>')
    aparato_html = (
        f'<div style="position:absolute;left:{izq - marco}px;top:{a["arriba"]}px;width:{ancho + marco * 2}px;height:{alto + marco * 2}px;'
        f'transform-origin:50% 40%;transform:perspective(2600px) rotateY({giro * 1.6}deg) rotateZ({giro * .55}deg);border-radius:{a["radio"]}px;'
        f'background:linear-gradient(135deg,#5b6170,#15171d 22%,#0a0b0f 70%,#4a4f5c);'
        f'box-shadow:0 0 0 3px #000,0 60px 110px 20px rgba(0,0,0,.8)">'
        f'<div style="position:absolute;inset:{marco}px;border-radius:{a["radio"] - marco}px;overflow:hidden;background:#000">'
        f'<img src="{uri}" style="width:100%;display:block"></div>'
        f'<div style="position:absolute;inset:{marco}px;border-radius:{a["radio"] - marco}px;'
        f'background:linear-gradient(115deg,rgba(255,255,255,.10) 0,rgba(255,255,255,.03) 22%,transparent 23%)"></div></div>')
    destino = (SALIDA_IOS if ios else SALIDA) / idioma / aparato
    destino.mkdir(parents=True, exist_ok=True)
    html = (f'<style>@font-face{{font-family:O;font-weight:700;src:url({OSWALD.as_uri()})}}</style>'
            f'<div style="position:absolute;left:0;top:0;width:{w}px;height:{h}px;overflow:hidden;transform-origin:0 0;transform:scale({z})">'
            f'{fondo(estilo, w, h, cy)}{aparato_html}{pop}{adorno}{titular(*textos, ACENTO[estilo], w)}</div>')
    f = destino / f'{n}-{pantalla}.png'
    arte.pintar(html, f, W, H)
    # En JPEG, que Google también admite: pesan una cuarta parte.
    g = f.with_suffix('.jpg')
    Image.open(f).convert('RGB').resize((W, H)).save(g, quality=93, subsampling=0, optimize=True)
    f.unlink()
    return g


def main():
    filtro = sys.argv[1:]
    ios = 'ios' in filtro
    filtro = [x for x in filtro if x != 'ios']
    aparatos = APARATOS_IOS if ios else APARATOS
    tareas = [(ap, id_, n, p, e, t[id_]) for ap in aparatos for id_ in ('es', 'en', 'pt')
              for n, (p, e, t) in enumerate(PANTALLAS, 1) if all(x in (ap, id_) or x == f'p:{p}' for x in filtro)]
    # Los lienzos de App Store son mucho mayores; un renderizado cada vez evita
    # que Chrome agote sus recursos al componer 48 capturas en paralelo.
    with ThreadPoolExecutor(1 if ios else 3) as ex:
        for f in ex.map(lambda t: componer(*t, ios=ios), tareas):
            print(f.relative_to(RAIZ))


if __name__ == '__main__':
    main()
