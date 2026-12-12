"""Los peleadores de las imágenes: de frente, hasta medio muslo, con volumen y
luz de contra. Cuatro gestos (guardia, celebra, golpe, quieto) y varios
aspectos (piel, pelo, barba, colores de esquina).

Lienzo de 400 x 560; se recorta en la app.
"""
from pintor import mezcla, miembro, volumen

ANCHO, ALTO = 400, 560

PIELES = ['#f1c6a0', '#dba37b', '#c4865a', '#a8693f', '#86502e', '#5e3720']
PELOS = ['#16110e', '#2b1d14', '#4b3121', '#7a5132', '#a8743c', '#c9a36b', '#8a8178']

# Esquina: pantalón y guantes (color, color claro de la cinta).
ESQUINAS = {
    'rojo': ('#c8102e', '#ff6b6b'),
    'azul': ('#1d4ed8', '#7cb4ff'),
    'negro': ('#1b1d22', '#e8b923'),
    'oro': ('#b8860b', '#ffe08a'),
    'verde': ('#0f7a4a', '#7af0b0'),
    'blanco': ('#e9e9ec', '#c8102e'),
}

# Las articulaciones de cada gesto (x, y). I = el brazo de la izquierda de la
# imagen; D = el de la derecha. Hombros y caderas no se mueven.
HOMBRO_I, HOMBRO_D = (128, 192), (272, 192)
CADERA_I, CADERA_D = (170, 420), (230, 420)
GESTOS = {
    'guardia': dict(codoI=(116, 300), punoI=(172, 214), codoD=(284, 300), punoD=(232, 202), cabeza=(200, 112), giro=-4),
    'celebra': dict(codoI=(92, 104), punoI=(120, 20), codoD=(308, 104), punoD=(280, 20), cabeza=(200, 112), giro=0, baja=78),
    'golpe': dict(codoI=(118, 298), punoI=(176, 212), codoD=(330, 196), punoD=(372, 178), cabeza=(194, 116), giro=-8),
    'quieto': dict(codoI=(112, 302), punoI=(118, 400), codoD=(288, 302), punoD=(282, 400), cabeza=(200, 110), giro=0),
}


def _filtros(piel):
    return ''.join([
        '<filter id="blando" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="1.6"/></filter>',
        volumen('vP', alto=9, desenfoque=7, ambiente=0.16, brillo=0.4),
        volumen('vB', alto=9, desenfoque=7, ambiente=0.16, brillo=0.4, sombra=0.55),  # brazos: sombra sobre el pecho
        volumen('vPs', alto=3, desenfoque=5, brillo=0.15, fuerza_contra=0.15),  # músculos sobre el pecho
        volumen('vA', alto=1.6, desenfoque=5, brillo=0.12, fuerza_contra=0, ambiente=0.3),  # abdominales
        volumen('vG', alto=10, desenfoque=6, brillo=0.8, contra='#ffffff', fuerza_contra=0.5, sombra=0.6),  # guantes de cuero
        volumen('vT', alto=5, desenfoque=8, brillo=0.25),       # pantalón
        volumen('vC', alto=7, desenfoque=6, ambiente=0.2, sombra=0.45),  # cabeza
        volumen('vH', alto=5, desenfoque=3, brillo=0.5, contra='#ffe9c9'),  # pelo
    ])


def _guante(c, color, cinta, r=31):
    x, y = c
    return (f'<g filter="url(#vG)">'
            f'<rect x="{x - r:.1f}" y="{y - r * 0.95:.1f}" width="{2 * r:.1f}" height="{2.05 * r:.1f}" rx="{r * 0.8:.1f}" fill="{color}"/>'
            f'<rect x="{x - r * 0.82:.1f}" y="{y + r * 0.62:.1f}" width="{1.64 * r:.1f}" height="{r * 0.52:.1f}" rx="{r * 0.2:.1f}" fill="{cinta}"/>'
            f'</g>'
            # La costura de los nudillos.
            f'<path d="M{x - r * 0.62:.1f},{y - r * 0.12:.1f} Q{x:.1f},{y + r * 0.08:.1f} {x + r * 0.62:.1f},{y - r * 0.12:.1f}" '
            f'stroke="#000" stroke-opacity=".28" stroke-width="2.2" fill="none"/>')


def _cabeza(cx, cy, piel, pelo, peinado, barba, giro, amable=False):
    s = []
    oscuro = mezcla(piel, '#2a1408', 0.45)
    # Las orejas, detrás.
    for lado in (-1, 1):
        s.append(f'<ellipse cx="{cx + lado * 37:.1f}" cy="{cy + 6:.1f}" rx="8" ry="13" fill="{piel}" filter="url(#vC)"/>')
    # El cráneo y la mandíbula, en una pieza.
    s.append(f'<path filter="url(#vC)" fill="{piel}" d="M{cx - 38:.1f},{cy - 6:.1f} '
             f'C{cx - 40:.1f},{cy - 58:.1f} {cx + 40:.1f},{cy - 58:.1f} {cx + 38:.1f},{cy - 6:.1f} '
             f'C{cx + 38:.1f},{cy + 30:.1f} {cx + 26:.1f},{cy + 50:.1f} {cx:.1f},{cy + 54:.1f} '
             f'C{cx - 26:.1f},{cy + 50:.1f} {cx - 38:.1f},{cy + 30:.1f} {cx - 38:.1f},{cy - 6:.1f} Z"/>')
    # Los ojos en sombra bajo la ceja (luz de arriba), con su brillo.
    for lado in (-1, 1):
        ex = cx + lado * 15 + giro * 0.4
        s.append(f'<ellipse cx="{ex:.1f}" cy="{cy + 2:.1f}" rx="10" ry="6.5" fill="{oscuro}" opacity=".55"/>')
        s.append(f'<path d="M{ex - 7:.1f},{cy + 3:.1f} Q{ex:.1f},{cy - 2.5:.1f} {ex + 7:.1f},{cy + 3:.1f} Q{ex:.1f},{cy + 6:.1f} {ex - 7:.1f},{cy + 3:.1f} Z" fill="#1a0f0a"/>')
        s.append(f'<circle cx="{ex + 1.5:.1f}" cy="{cy + 1.8:.1f}" r="1.3" fill="#fff" opacity=".8"/>')
        # La ceja, recta y dura.
        if amable:
            s.append(f'<path d="M{ex - 10:.1f},{cy - 8:.1f} Q{ex:.1f},{cy - 13:.1f} {ex + 10:.1f},{cy - 9:.1f}" stroke="{pelo}" stroke-width="3.6" fill="none" stroke-linecap="round"/>')
        else:
            s.append(f'<path d="M{ex - 10:.1f},{cy - 7 + lado * 0.5:.1f} L{ex + 10:.1f},{cy - 8 - lado * 1.5:.1f}" stroke="{pelo}" stroke-width="4.2" stroke-linecap="round"/>')
    # La nariz: la sombra de un lado y la luz del otro.
    nx = cx + giro * 0.6
    s.append(f'<path d="M{nx - 2:.1f},{cy + 4:.1f} L{nx - 7:.1f},{cy + 22:.1f} Q{nx:.1f},{cy + 27:.1f} {nx + 7:.1f},{cy + 22:.1f}" '
             f'stroke="{oscuro}" stroke-opacity=".6" stroke-width="2.4" fill="none" stroke-linecap="round"/>')
    s.append(f'<path d="M{nx + 2:.1f},{cy + 6:.1f} L{nx + 4:.1f},{cy + 18:.1f}" stroke="#fff" stroke-opacity=".28" stroke-width="2.4" stroke-linecap="round"/>')
    # La boca: seria en la jaula; con media sonrisa fuera.
    if amable:
        s.append(f'<path d="M{nx - 12:.1f},{cy + 33:.1f} Q{nx:.1f},{cy + 41:.1f} {nx + 12:.1f},{cy + 33:.1f}" stroke="#3a1a12" stroke-opacity=".75" stroke-width="2.6" fill="none" stroke-linecap="round"/>')
    else:
        s.append(f'<path d="M{nx - 10:.1f},{cy + 35:.1f} Q{nx:.1f},{cy + 33:.1f} {nx + 10:.1f},{cy + 35:.1f}" stroke="#3a1a12" stroke-opacity=".7" stroke-width="2.6" fill="none" stroke-linecap="round"/>')
    # La barba.
    if barba == 'sombra':
        s.append(f'<path d="M{cx - 34:.1f},{cy + 14:.1f} C{cx - 30:.1f},{cy + 44:.1f} {cx - 18:.1f},{cy + 54:.1f} {cx:.1f},{cy + 55:.1f} '
                 f'C{cx + 18:.1f},{cy + 54:.1f} {cx + 30:.1f},{cy + 44:.1f} {cx + 34:.1f},{cy + 14:.1f} '
                 f'C{cx + 20:.1f},{cy + 40:.1f} {cx - 20:.1f},{cy + 40:.1f} {cx - 34:.1f},{cy + 14:.1f} Z" fill="{pelo}" opacity=".35"/>')
    elif barba in ('completa', 'perilla'):
        ancho = 36 if barba == 'completa' else 14
        s.append(f'<path filter="url(#vH)" fill="{pelo}" d="M{cx - ancho:.1f},{cy + 12:.1f} C{cx - ancho + 2:.1f},{cy + 50:.1f} {cx - 16:.1f},{cy + 64:.1f} {cx:.1f},{cy + 66:.1f} '
                 f'C{cx + 16:.1f},{cy + 64:.1f} {cx + ancho - 2:.1f},{cy + 50:.1f} {cx + ancho:.1f},{cy + 12:.1f} '
                 f'L{cx + 14:.1f},{cy + 30:.1f} Q{cx:.1f},{cy + 27:.1f} {cx - 14:.1f},{cy + 30:.1f} Z"/>')
        s.append(f'<path d="M{nx - 9:.1f},{cy + 36:.1f} Q{nx:.1f},{cy + 34:.1f} {nx + 9:.1f},{cy + 36:.1f}" stroke="#3a1a12" stroke-width="2.4" fill="none"/>')
    # El pelo.
    if peinado == 'rapado':
        s.append(f'<path d="M{cx - 38:.1f},{cy - 6:.1f} C{cx - 41:.1f},{cy - 60:.1f} {cx + 41:.1f},{cy - 60:.1f} {cx + 38:.1f},{cy - 6:.1f} '
                 f'C{cx + 30:.1f},{cy - 30:.1f} {cx - 30:.1f},{cy - 30:.1f} {cx - 38:.1f},{cy - 6:.1f} Z" fill="{pelo}" opacity=".55"/>')
    elif peinado == 'corto':
        s.append(f'<path filter="url(#vH)" fill="{pelo}" d="M{cx - 40:.1f},{cy - 2:.1f} C{cx - 46:.1f},{cy - 66:.1f} {cx + 46:.1f},{cy - 66:.1f} {cx + 40:.1f},{cy - 2:.1f} '
                 f'L{cx + 34:.1f},{cy - 20:.1f} C{cx + 14:.1f},{cy - 30:.1f} {cx - 14:.1f},{cy - 32:.1f} {cx - 34:.1f},{cy - 20:.1f} Z"/>')
    elif peinado == 'cresta':
        s.append(f'<path d="M{cx - 38:.1f},{cy - 6:.1f} C{cx - 41:.1f},{cy - 60:.1f} {cx + 41:.1f},{cy - 60:.1f} {cx + 38:.1f},{cy - 6:.1f} '
                 f'C{cx + 30:.1f},{cy - 30:.1f} {cx - 30:.1f},{cy - 30:.1f} {cx - 38:.1f},{cy - 6:.1f} Z" fill="{pelo}" opacity=".4"/>')
        s.append(f'<path filter="url(#vH)" fill="{pelo}" d="M{cx - 11:.1f},{cy - 28:.1f} C{cx - 14:.1f},{cy - 70:.1f} {cx + 14:.1f},{cy - 74:.1f} {cx + 11:.1f},{cy - 28:.1f} Z"/>')
    elif peinado == 'rizado':
        for i in range(9):
            ang = 3.14159 * (0.05 + 0.9 * i / 8)
            x = cx - 38 * __import__('math').cos(ang)
            y = cy - 20 - 34 * __import__('math').sin(ang)
            s.append(f'<circle filter="url(#vH)" cx="{x:.1f}" cy="{y:.1f}" r="15" fill="{pelo}"/>')
        s.append(f'<ellipse filter="url(#vH)" cx="{cx:.1f}" cy="{cy - 38:.1f}" rx="32" ry="20" fill="{pelo}"/>')
    elif peinado == 'mono':
        s.append(f'<path filter="url(#vH)" fill="{pelo}" d="M{cx - 39:.1f},{cy - 4:.1f} C{cx - 44:.1f},{cy - 64:.1f} {cx + 44:.1f},{cy - 64:.1f} {cx + 39:.1f},{cy - 4:.1f} '
                 f'L{cx + 33:.1f},{cy - 24:.1f} C{cx + 10:.1f},{cy - 38:.1f} {cx - 10:.1f},{cy - 38:.1f} {cx - 33:.1f},{cy - 24:.1f} Z"/>')
        s.append(f'<circle filter="url(#vH)" cx="{cx + 4:.1f}" cy="{cy - 66:.1f}" r="15" fill="{pelo}"/>')
    # calvo: nada; el brillo del cráneo lo pone la luz.
    return ''.join(s)


def peleador(gesto='guardia', piel=PIELES[1], pelo=PELOS[0], peinado='corto', barba='sombra', esquina='rojo',
             tatuaje=False):
    """El SVG de un peleador (sin fondo)."""
    g = GESTOS[gesto]
    color, cinta = ESQUINAS[esquina]
    piel_os = mezcla(piel, '#1a0a04', 0.35)
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{ANCHO}" height="{ALTO}" viewBox="0 0 {ANCHO} {ALTO}"><defs>{_filtros(piel)}</defs>']
    s.append(f'<g transform="translate(0 {g.get("baja", 0)})">')
    hi, hd, ci, cd = HOMBRO_I, HOMBRO_D, CADERA_I, CADERA_D
    cx, cy = g['cabeza']
    # Las piernas, hasta medio muslo, y el pantalón.
    for c, sale in ((ci, -1), (cd, 1)):
        s.append(f'<path filter="url(#vP)" fill="{piel}" d="{miembro(c, (c[0] + sale * 6, 640), 76, 58, bulto=4, donde=0.25)}"/>')
    s.append(f'<path filter="url(#vT)" fill="{color}" d="M150,396 L250,396 L268,520 Q246,532 206,524 L200,470 L194,524 Q154,532 132,520 Z"/>')
    s.append(f'<rect x="148" y="394" width="104" height="18" rx="6" fill="{cinta}" opacity=".9" filter="url(#vT)"/>')
    s.append(f'<path d="M140,470 L154,525" stroke="{cinta}" stroke-width="6" opacity=".8"/>')
    s.append('<path d="M176,420 q6,40 -4,92 M226,420 q-4,46 6,96 M200,470 l-3,50" stroke="#000" stroke-opacity=".22" stroke-width="4" fill="none" filter="url(#blando)"/>')
    # El cuello y el trapecio.
    s.append(f'<path filter="url(#vP)" fill="{piel}" d="{miembro((cx, cy + 30), (200, 196), 52, 64)}"/>')
    # El tronco: hombros anchos, cintura estrecha.
    s.append(f'<path filter="url(#vP)" fill="{piel}" d="M{hi[0] - 4},{hi[1] - 6} C160,168 240,168 {hd[0] + 4},{hd[1] - 6} '
             f'C{hd[0] + 10},230 262,270 248,330 C242,360 244,385 248,404 L152,404 C156,385 158,360 152,330 '
             f'C138,270 {hi[0] - 10},230 {hi[0] - 4},{hi[1] - 6} Z"/>')
    # Pectorales y abdominales, cada uno con su relieve.
    for lado in (-1, 1):
        s.append(f'<path filter="url(#vPs)" fill="{piel}" d="M200,{216} C{200 + lado * 22},208 {200 + lado * 58},206 {200 + lado * 66},226 '
                 f'C{200 + lado * 66},256 {200 + lado * 44},272 {200 + lado * 4},266 Z"/>')
        # Los abdominales: surcos en sombra con luz debajo, no botones.
        for fila in range(3):
            y = 300 + fila * 32
            s.append(f'<path d="M{200 + lado * 4},{y} Q{200 + lado * 18},{y + 3 - fila} {200 + lado * (34 - fila * 3)},{y - 2}" '
                     f'stroke="{piel_os}" stroke-opacity=".55" stroke-width="3.2" fill="none" stroke-linecap="round" filter="url(#blando)"/>')
            s.append(f'<path d="M{200 + lado * 6},{y + 5} Q{200 + lado * 18},{y + 8 - fila} {200 + lado * (31 - fila * 3)},{y + 3}" '
                     f'stroke="#fff" stroke-opacity=".16" stroke-width="3" fill="none" stroke-linecap="round" filter="url(#blando)"/>')
        # El oblicuo y el serrato.
        s.append(f'<path d="M{200 + lado * 46},{280} Q{200 + lado * 44},{330} {200 + lado * 40},{380}" stroke="{piel_os}" stroke-opacity=".45" '
                 f'stroke-width="4" fill="none" filter="url(#blando)"/>')
    s.append(f'<path d="M200,270 L200,394" stroke="{piel_os}" stroke-opacity=".55" stroke-width="3.5" filter="url(#blando)"/>')
    if tatuaje:
        s.append(f'<path d="M{hd[0] - 10},{hd[1] + 10} q14,18 2,40 q-10,14 6,30" stroke="#1d2430" stroke-opacity=".55" stroke-width="5" fill="none"/>')
    # Los brazos: hombro, brazo, antebrazo; detrás de la cabeza si van en alto.
    brazos = []
    for lado, h, c, pu in (('I', hi, g['codoI'], g['punoI']), ('D', hd, g['codoD'], g['punoD'])):
        b = []
        b.append(f'<path filter="url(#vB)" fill="{piel}" d="{miembro(h, c, 54, 38, bulto=9, donde=0.5)}"/>')
        # El deltoides: del hombro a medio brazo, ancho arriba (con el brazo en
        # alto, lo tapa el propio brazo).
        mx, my = h[0] + (c[0] - h[0]) * 0.42, h[1] + (c[1] - h[1]) * 0.42
        if gesto != 'celebra':
          b.append(f'<path filter="url(#vB)" fill="{piel}" d="{miembro((h[0] + (200 - h[0]) * 0.12, h[1] - 4), (mx, my), 60, 32, bulto=6, donde=0.35)}"/>')
        b.append(f'<path filter="url(#vB)" fill="{piel}" d="{miembro(c, pu, 40, 30, bulto=7, donde=0.25)}"/>')
        b.append(_guante(pu, color, cinta, r=34 if lado == 'D' and gesto == 'golpe' else 31))
        brazos.append(''.join(b))
    arriba = gesto == 'celebra'
    if arriba:
        s.extend(brazos)
    s.append(_cabeza(cx, cy, piel, pelo, peinado, barba, g['giro']))
    if not arriba:
        s.extend(brazos)
    s.append('</g></svg>')
    return ''.join(s)


# Los aspectos de las imágenes: piel, pelo, peinado, barba, esquina, tatuaje.
ASPECTOS = [
    (PIELES[1], PELOS[0], 'corto', 'sombra', 'rojo', False),
    (PIELES[4], PELOS[0], 'calvo', 'completa', 'azul', True),
    (PIELES[0], PELOS[4], 'corto', 'nada', 'negro', False),
    (PIELES[2], PELOS[1], 'mono', 'completa', 'oro', True),
    (PIELES[5], PELOS[0], 'rizado', 'perilla', 'rojo', False),
    (PIELES[0], PELOS[3], 'rapado', 'completa', 'verde', True),
    (PIELES[3], PELOS[0], 'cresta', 'sombra', 'blanco', False),
    (PIELES[1], PELOS[2], 'rapado', 'nada', 'azul', True),
]
