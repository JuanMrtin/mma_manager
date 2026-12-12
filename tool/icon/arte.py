"""El dibujo del icono: un puño con guantilla de MMA que sale de la jaula hacia
quien mira. Todo vectorial y propio (SVG); lo pinta Chrome sin ventana.

Por qué así: una sola figura grande, sin texto, con contorno grueso y mucho
contraste, para que se reconozca a 48 px y destaque entre iconos.
"""
import math
import os
import subprocess
import tempfile
from pathlib import Path

CHROME = [
    r'C:\Program Files\Google\Chrome\Application\chrome.exe',
    r'C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe',
]

TINTA = '#14060a'
PIEL = ('#ffcf9f', '#f7a265', '#cf6f38')
CUERO = ('#6d7688', '#262b38', '#0c0e14')


def octogono(cx, cy, r):
    return ' '.join(f'{cx + r * math.cos(math.radians(22.5 + 45 * i)):.1f},{cy + r * math.sin(math.radians(22.5 + 45 * i)):.1f}'
                    for i in range(8))


def estallido(cx, cy, r1, r2, puntas, giro=0.0, alterna=1.0):
    p = []
    for i in range(puntas * 2):
        r = r1 if i % 2 == 0 else r2
        if i % 4 == 0:
            r *= alterna
        a = math.radians(giro + 180 * i / puntas)
        p.append(f'{cx + r * math.cos(a):.1f},{cy + r * math.sin(a):.1f}')
    return ' '.join(p)


def rayos(cx, cy, n, r, color, op):
    t = []
    for i in range(n):
        a = 360 / n * i
        b = a + 180 / n
        x1, y1 = cx + r * math.cos(math.radians(a)), cy + r * math.sin(math.radians(a))
        x2, y2 = cx + r * math.cos(math.radians(b)), cy + r * math.sin(math.radians(b))
        t.append(f'<polygon points="{cx},{cy} {x1:.0f},{y1:.0f} {x2:.0f},{y2:.0f}" fill="{color}" opacity="{op}"/>')
    return ''.join(t)


def puno():
    """El puño de frente, en un lienzo de 1000 x 1000 centrado en 500, 500."""
    s = []
    g = 30  # contorno
    # Muñeca y antebrazo, detrás, con su cinta.
    s.append(f'<path d="M262 620 L292 960 Q500 1010 708 960 L738 620 Z" fill="url(#cuero)" stroke="{TINTA}" stroke-width="{g}" stroke-linejoin="round"/>')
    s.append(f'<path d="M284 826 Q500 884 716 826 L706 916 Q500 972 294 916 Z" fill="url(#franja)" stroke="{TINTA}" stroke-width="16" stroke-linejoin="round"/>')
    # La mano, para cerrar la silueta.
    s.append(f'<path d="M160 320 L160 600 Q172 770 330 784 L690 784 Q836 768 844 600 L844 320 Z" fill="url(#cuero)" stroke="{TINTA}" stroke-width="{g}" stroke-linejoin="round"/>')
    # Los dedos, doblados: cuatro falanges anchas.
    x, w = 172, 162
    for i, (y, h) in enumerate([(400, 292), (388, 322), (390, 320), (404, 286)]):
        xi = x + i * (w + 4)
        s.append(f'<rect x="{xi}" y="{y}" width="{w}" height="{h}" rx="66" fill="url(#piel)" stroke="{TINTA}" stroke-width="22"/>')
        s.append(f'<rect x="{xi + 30}" y="{y + 112}" width="30" height="{h - 206}" rx="15" fill="#ffe6c8" opacity=".85"/>')
        s.append(f'<path d="M{xi + 10} {y + 20} L{xi + w - 10} {y + 20} L{xi + w - 10} {y + 78} Q{xi + w / 2} {y + 104} {xi + 10} {y + 78} Z" fill="url(#cuero)" stroke="{TINTA}" stroke-width="14" stroke-linejoin="round"/>')
    # El acolchado de los nudillos: cuatro bultos en una pieza, con su franja.
    s.append(f'<path d="M142 330 Q134 168 262 146 Q330 104 414 132 Q458 98 506 128 Q556 98 598 132 Q684 104 746 148 Q872 170 862 330 Q858 434 770 442 Q706 470 634 444 Q568 474 502 446 Q434 474 368 444 Q296 470 232 442 Q146 434 142 330 Z" fill="url(#cuero)" stroke="{TINTA}" stroke-width="{g}" stroke-linejoin="round"/>')
    s.append(f'<path d="M154 296 Q326 246 502 248 Q680 246 850 296 L850 372 Q680 322 502 324 Q326 322 154 372 Z" fill="url(#franja)" stroke="{TINTA}" stroke-width="14" stroke-linejoin="round"/>')
    for xb in (330, 502, 674):
        s.append(f'<path d="M{xb} 138 L{xb} 438" fill="none" stroke="{TINTA}" stroke-width="15" stroke-linecap="round"/>')
    for xb, yb in ((236, 206), (410, 178), (592, 178), (764, 206)):
        s.append(f'<ellipse cx="{xb}" cy="{yb}" rx="52" ry="21" fill="#fff" opacity=".5" transform="rotate({(xb - 500) * .05:.1f} {xb} {yb})"/>')
    # El pulgar, cruzado por delante y ancho.
    s.append(f'<path d="M846 520 Q916 640 846 742 Q806 800 716 800 L452 800 Q360 792 362 712 Q368 636 456 630 L640 630 Q700 520 790 500 Q826 496 846 520 Z" fill="url(#piel)" stroke="{TINTA}" stroke-width="26" stroke-linejoin="round"/>')
    s.append('<path d="M466 668 Q560 662 650 668" fill="none" stroke="#ffe6c8" stroke-width="26" stroke-linecap="round" opacity=".9"/>')
    # La guantilla, por el lado del pulgar.
    s.append(f'<path d="M726 512 Q846 470 884 560 Q912 650 870 728 Q846 778 800 796 Q806 706 752 640 Q716 600 668 590 Q688 534 726 512 Z" fill="url(#cuero)" stroke="{TINTA}" stroke-width="22" stroke-linejoin="round"/>')
    s.append('<path d="M776 540 Q838 530 854 600" fill="none" stroke="#fff" stroke-width="18" stroke-linecap="round" opacity=".35"/>')
    return ''.join(s)


def defs():
    return f'''<defs>
<linearGradient id="piel" x1="0" y1="0" x2="0.25" y2="1"><stop offset="0" stop-color="{PIEL[0]}"/><stop offset=".55" stop-color="{PIEL[1]}"/><stop offset="1" stop-color="{PIEL[2]}"/></linearGradient>
<linearGradient id="cuero" x1="0" y1="0" x2="0.15" y2="1"><stop offset="0" stop-color="{CUERO[0]}"/><stop offset=".5" stop-color="{CUERO[1]}"/><stop offset="1" stop-color="{CUERO[2]}"/></linearGradient>
<linearGradient id="franja" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ff4a3d"/><stop offset="1" stop-color="#c8001f"/></linearGradient>
<linearGradient id="oro" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#fff3a6"/><stop offset=".45" stop-color="#ffc21f"/><stop offset="1" stop-color="#d97700"/></linearGradient>
<radialGradient id="fuego" cx=".5" cy=".5" r=".75"><stop offset="0" stop-color="#ff6a2b"/><stop offset=".45" stop-color="#f0142f"/><stop offset="1" stop-color="#7a0016"/></radialGradient>
<radialGradient id="noche" cx=".5" cy=".5" r=".75"><stop offset="0" stop-color="#5a0b1a"/><stop offset=".55" stop-color="#1c0509"/><stop offset="1" stop-color="#060304"/></radialGradient>
<radialGradient id="azul" cx=".5" cy=".5" r=".75"><stop offset="0" stop-color="#36b7ff"/><stop offset=".5" stop-color="#0b5be0"/><stop offset="1" stop-color="#04194f"/></radialGradient>
<radialGradient id="sol" cx=".5" cy=".5" r=".5"><stop offset="0" stop-color="#fffef4"/><stop offset=".6" stop-color="#ffe95c"/><stop offset="1" stop-color="#ffb800"/></radialGradient>
</defs>'''


FONDOS = {
    # El fuego: rojo a sangre y la jaula en oro. Es el elegido; los otros, probados.
    'fuego': lambda: f'<rect width="1024" height="1024" fill="url(#fuego)"/>{rayos(512, 520, 18, 900, "#ffb02e", .20)}',
    'noche': lambda: f'<rect width="1024" height="1024" fill="url(#noche)"/>{rayos(512, 520, 18, 900, "#ff2438", .16)}',
    'azul': lambda: f'<rect width="1024" height="1024" fill="url(#azul)"/>{rayos(512, 520, 18, 900, "#ffffff", .10)}',
}


def detras(estilo):
    """La jaula, llena de luz: el puño sale de ella."""
    marco = {'fuego': 'url(#oro)', 'noche': '#ff2438', 'azul': 'url(#oro)'}[estilo]
    return (f'<polygon points="{octogono(512, 512, 540)}" fill="{TINTA}"/>'
            f'<polygon points="{octogono(512, 512, 514)}" fill="{marco}"/>'
            f'<polygon points="{octogono(512, 512, 462)}" fill="{TINTA}"/>'
            f'<polygon points="{octogono(512, 512, 440)}" fill="url(#sol)"/>'
            + ''.join(f'<polygon points="512,512 {512 + 402 * math.cos(math.radians(a)):.0f},{512 + 402 * math.sin(math.radians(a)):.0f} '
                      f'{512 + 402 * math.cos(math.radians(a + 11)):.0f},{512 + 402 * math.sin(math.radians(a + 11)):.0f}" fill="#fff" opacity=".55"/>'
                      for a in range(0, 360, 30)))


def capa_puno(escala=0.9, giro=-10):
    return f'<g transform="translate(516 520) rotate({giro}) scale({escala}) translate(-502 -536)">{puno()}</g>'


def svg(estilo='fuego', fondo=True, figura=True, marco=True, escala=0.9, contenido=1.0):
    """[contenido]: reduce lo de delante hacia el centro (zona segura del icono adaptativo)."""
    dentro = (detras(estilo) if marco else '') + (capa_puno(escala) if figura else '')
    if contenido != 1.0:
        dentro = f'<g transform="translate(512 512) scale({contenido}) translate(-512 -512)">{dentro}</g>'
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">{defs()}'
            f'{FONDOS[estilo]() if fondo else ""}{dentro}</svg>')


def pintar(html_svg, salida, ancho=1024, alto=1024):
    chrome = next(c for c in CHROME if os.path.exists(c))
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as d:
        pagina = Path(d) / 'p.html'
        pagina.write_text('<!doctype html><meta charset="utf-8"><style>html,body{margin:0;background:transparent;overflow:hidden}svg{display:block}</style>' + html_svg,
                          encoding='utf-8')
        subprocess.run([chrome, '--headless=new', '--disable-gpu', '--hide-scrollbars', '--force-device-scale-factor=1',
                        '--default-background-color=00000000', f'--user-data-dir={d}/perfil', f'--window-size={ancho},{alto}',
                        f'--screenshot={salida}', pagina.as_uri()], check=True, capture_output=True, timeout=90)
