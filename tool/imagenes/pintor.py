"""Lo común de las imágenes de las apps (Tubo, Prensa, Redes): pintar un SVG
con Chrome sin ventana y pasarlo a WebP, y las piezas con volumen.

Las imágenes se dibujan en SVG con filtros de luz (feDiffuseLighting,
feSpecularLighting) por pieza: cada brazo, cada pierna y la cabeza tienen su
volumen, su luz de frente y su luz de contra. Como `tool/icon/arte.py`.
"""
import math
import os
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

RAIZ = Path(__file__).resolve().parents[2]
FUENTES = RAIZ / 'assets' / 'fonts'

CHROME = [
    r'C:\Program Files\Google\Chrome\Application\chrome.exe',
    r'C:\Program Files (x86)\Google\Chrome\Application\chrome.exe',
    r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
]


def css_fuentes():
    """Las fuentes del juego, para el texto de las cabeceras."""
    f = []
    for nombre, archivo in [('Oswald', 'Oswald-Bold.ttf'), ('Roboto', 'Roboto-Black.ttf'),
                            ('MaterialIcons', 'materialicons-regular.otf')]:
        ruta = FUENTES / archivo
        if not ruta.exists():
            ruta = Path(r'C:/dev/flutter/bin/cache/artifacts/material_fonts') / archivo
        f.append(f"@font-face{{font-family:'{nombre}';src:url('{ruta.as_uri()}')}}")
    return ''.join(f)


def pintar_lote(lote, escala=1):
    """Pinta varios SVG de golpe: [(svg, salida_png, ancho, alto)]. Cada uno, una
    captura de Chrome (con su tamaño exacto)."""
    chrome = next(c for c in CHROME if os.path.exists(c))
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as d:
        for i, (svg, salida, ancho, alto) in enumerate(lote):
            pagina = Path(d) / f'p{i}.html'
            pagina.write_text(
                '<!doctype html><meta charset="utf-8"><style>' + css_fuentes() +
                'html,body{margin:0;background:transparent;overflow:hidden}svg{display:block}</style>' + svg,
                encoding='utf-8')
            subprocess.run([chrome, '--headless=new', '--disable-gpu', '--hide-scrollbars',
                            f'--force-device-scale-factor={escala}', '--default-background-color=00000000',
                            f'--user-data-dir={d}/perfil', f'--window-size={ancho},{alto}',
                            '--virtual-time-budget=3000', f'--screenshot={salida}', pagina.as_uri()],
                           check=True, capture_output=True, timeout=120)


def a_webp(png, salida, tam=None, calidad=86, alfa=True):
    """De la captura a WebP, reducida a [tam] con buen filtro."""
    im = Image.open(png).convert('RGBA' if alfa else 'RGB')
    if tam:
        im = im.resize(tam, Image.LANCZOS)
    salida.parent.mkdir(parents=True, exist_ok=True)
    im.save(salida, 'WEBP', quality=calidad, method=6)


# ── Formas ────────────────────────────────────────────────────────────────

def p(x, y):
    return f'{x:.1f},{y:.1f}'


def miembro(a, b, wa, wb, bulto=0.0, donde=0.4):
    """Un hueso con carne: de [a] a [b], ancho [wa] a [wb], con un bulto (el
    músculo) en [donde]. Devuelve el `d` de un path cerrado y redondeado."""
    (ax, ay), (bx, by) = a, b
    dx, dy = bx - ax, by - ay
    l = math.hypot(dx, dy) or 1
    ux, uy = dx / l, dy / l
    nx, ny = -uy, ux
    m = (ax + dx * donde, ay + dy * donde)
    wm = (wa + (wb - wa) * donde) / 2 + bulto
    pa1 = (ax + nx * wa / 2, ay + ny * wa / 2)
    pa2 = (ax - nx * wa / 2, ay - ny * wa / 2)
    pb1 = (bx + nx * wb / 2, by + ny * wb / 2)
    pb2 = (bx - nx * wb / 2, by - ny * wb / 2)
    c1 = (m[0] + nx * wm, m[1] + ny * wm)
    c2 = (m[0] - nx * wm, m[1] - ny * wm)
    ra, rb = wa / 2, wb / 2
    return (f'M{p(*pa1)} Q{p(*c1)} {p(*pb1)} '
            f'A{rb:.1f},{rb:.1f} 0 0 0 {p(*pb2)} '
            f'Q{p(*c2)} {p(*pa2)} '
            f'A{ra:.1f},{ra:.1f} 0 0 0 {p(*pa1)} Z')


def volumen(id_, azimut=225, elevacion=34, alto=7, desenfoque=6, contra='#ffd7a8', contra2='#8fc8ff',
            dx=-4, dy=3, brillo=0.3, ambiente=0.24, fuerza_contra=0.7, sombra=0.0):
    """El filtro que da volumen a una pieza: la luz principal en relieve sobre
    su propia forma, un brillo suave y dos luces de contra en el borde."""
    return f'''<filter id="{id_}" x="-25%" y="-25%" width="150%" height="150%" color-interpolation-filters="sRGB">
<feGaussianBlur in="SourceAlpha" stdDeviation="{desenfoque}" result="alto"/>
<feDiffuseLighting in="alto" surfaceScale="{alto}" diffuseConstant="1" lighting-color="#ffffff" result="dif">
  <feDistantLight azimuth="{azimut}" elevation="{elevacion}"/></feDiffuseLighting>
<feComposite in="dif" in2="SourceGraphic" operator="arithmetic" k1="0.95" k2="0" k3="{ambiente}" k4="0" result="luz"/>
<feSpecularLighting in="alto" surfaceScale="{alto}" specularConstant="{brillo}" specularExponent="22" lighting-color="#fff1e0" result="esp">
  <feDistantLight azimuth="{azimut}" elevation="{elevacion + 12}"/></feSpecularLighting>
<feComposite in="esp" in2="SourceAlpha" operator="in" result="esp2"/>
<feOffset in="SourceAlpha" dx="{dx}" dy="{dy}" result="o1"/>
<feComposite in="SourceAlpha" in2="o1" operator="out" result="b1"/>
<feGaussianBlur in="b1" stdDeviation="2" result="b1b"/>
<feFlood flood-color="{contra}" flood-opacity="{fuerza_contra}"/><feComposite in2="b1b" operator="in" result="r1"/>
<feOffset in="SourceAlpha" dx="{-dx * 0.7:.1f}" dy="{dy * 0.4:.1f}" result="o2"/>
<feComposite in="SourceAlpha" in2="o2" operator="out" result="b2"/>
<feGaussianBlur in="b2" stdDeviation="1.4" result="b2b"/>
<feFlood flood-color="{contra2}" flood-opacity="{fuerza_contra * 0.6:.2f}"/><feComposite in2="b2b" operator="in" result="r2"/>
<feMerge result="todo"><feMergeNode in="luz"/><feMergeNode in="esp2"/><feMergeNode in="r1"/><feMergeNode in="r2"/></feMerge>
<feComposite in="todo" in2="SourceAlpha" operator="in" result="pieza"/>
<feGaussianBlur in="SourceAlpha" stdDeviation="5" result="som"/>
<feOffset in="som" dx="2" dy="5" result="som2"/>
<feComponentTransfer in="som2" result="som3"><feFuncA type="linear" slope="{sombra}"/></feComponentTransfer>
<feFlood flood-color="#120804"/><feComposite in2="som3" operator="in" result="sombra"/>
<feMerge><feMergeNode in="sombra"/><feMergeNode in="pieza"/></feMerge>
</filter>'''


def grano(id_, fuerza=0.06, semilla=3):
    """Grano de foto, para que nada parezca plano."""
    return f'''<filter id="{id_}" x="0" y="0" width="100%" height="100%">
<feTurbulence type="fractalNoise" baseFrequency=".9" numOctaves="2" seed="{semilla}" result="r"/>
<feColorMatrix in="r" type="matrix" values="0 0 0 0 .5  0 0 0 0 .5  0 0 0 0 .5  0 0 0 {fuerza * 4:.2f} {-fuerza:.2f}"/>
<feComposite in2="SourceGraphic" operator="in"/>
</filter>'''


def mezcla(c1, c2, t):
    a = [int(c1[i:i + 2], 16) for i in (1, 3, 5)]
    b = [int(c2[i:i + 2], 16) for i in (1, 3, 5)]
    return '#' + ''.join(f'{round(x + (y - x) * t):02x}' for x, y in zip(a, b))
