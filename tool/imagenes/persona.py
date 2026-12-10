"""Los retratos de quien no pelea: creadores de vídeos, periodistas, cuentas de
las redes y quien comenta. Cabeza y hombros, vestidos, con el mismo volumen y
la misma luz que los peleadores (`peleador.py`), sobre un fondo de estudio.

Lienzo de 512 x 512; la app los enseña en un círculo.
"""
import math

from pintor import mezcla, volumen
from peleador import PELOS, PIELES, _cabeza

LADO = 512

# Ropa: (tipo, color)
ROPAS = ['camiseta', 'sudadera', 'camisa', 'chaqueta', 'polo']


def _fondo(c1, c2):
    return (f'<defs><radialGradient id="estudio" cx=".38" cy=".3" r=".9"><stop offset="0" stop-color="{c1}"/>'
            f'<stop offset="1" stop-color="{c2}"/></radialGradient>'
            '<filter id="bok" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="16"/></filter></defs>'
            f'<rect width="{LADO}" height="{LADO}" fill="url(#estudio)"/>'
            f'<circle cx="420" cy="110" r="60" fill="#fff" opacity=".08" filter="url(#bok)"/>'
            f'<circle cx="90" cy="380" r="40" fill="#fff" opacity=".05" filter="url(#bok)"/>')


def _ropa(tipo, color, piel):
    claro = mezcla(color, '#ffffff', 0.25)
    oscuro = mezcla(color, '#000000', 0.45)
    s = []
    # Los hombros y el pecho: una forma ancha abajo.
    cuerpo = 'M40,520 C46,440 96,392 178,378 L334,378 C416,392 466,440 472,520 Z'
    if tipo == 'sudadera':
        # La capucha, detrás del cuello.
        s.append(f'<path filter="url(#vR)" fill="{oscuro}" d="M150,392 C150,330 362,330 362,392 C330,420 182,420 150,392 Z"/>')
    s.append(f'<path filter="url(#vR)" fill="{color}" d="{cuerpo}"/>')
    if tipo in ('camiseta', 'polo', 'sudadera'):
        s.append(f'<path filter="url(#vP)" fill="{piel}" d="M206,372 Q256,430 306,372 L300,366 L212,366 Z"/>')
        s.append(f'<path d="M204,374 Q256,436 308,374" stroke="{oscuro}" stroke-width="9" fill="none"/>')
        if tipo == 'polo':
            s.append(f'<path filter="url(#vR)" fill="{claro}" d="M206,372 L246,420 L226,436 L190,384 Z M306,372 L266,420 L286,436 L322,384 Z"/>')
        if tipo == 'sudadera':
            for x in (232, 280):
                s.append(f'<path d="M{x},410 l{(x - 256) * 0.1:.0f},60" stroke="{claro}" stroke-width="5" stroke-linecap="round"/>')
    else:
        # Camisa (y chaqueta encima): el cuello en pico y las solapas.
        camisa = '#e9edf3' if tipo == 'chaqueta' else claro
        s.append(f'<path filter="url(#vR)" fill="{camisa}" d="M196,372 L256,452 L316,372 L300,520 L212,520 Z"/>')
        s.append(f'<path filter="url(#vP)" fill="{piel}" d="M214,372 Q256,410 298,372 L256,432 Z"/>')
        s.append(f'<path filter="url(#vR)" fill="{camisa}" d="M200,366 L256,430 L238,446 L188,382 Z M312,366 L256,430 L274,446 L324,382 Z"/>')
        if tipo == 'chaqueta':
            s.append(f'<path filter="url(#vR)" fill="{color}" d="M150,392 L230,520 L120,520 Z M362,392 L282,520 L392,520 Z"/>')
            s.append(f'<path filter="url(#vR)" fill="{oscuro}" d="M190,392 L248,500 L218,500 L168,410 Z M322,392 L264,500 L294,500 L344,410 Z"/>')
    return ''.join(s)


def _pelo_detras(peinado, pelo):
    """Detrás de la cabeza, en sus coordenadas (ojos en y = 0, ancho ±38)."""
    if peinado == 'melena':
        return (f'<path filter="url(#vH)" fill="{pelo}" d="M-43,-8 C-52,-72 52,-72 43,-8 C49,30 52,64 44,96 '
                f'L-44,96 C-52,64 -49,30 -43,-8 Z"/>')
    if peinado == 'coleta':
        return f'<path filter="url(#vH)" fill="{pelo}" d="M28,-34 C66,-26 66,40 48,76 C58,32 52,-4 24,-16 Z"/>'
    return ''


def _pelo_delante(peinado, pelo):
    """Encima de la cabeza, en sus coordenadas: el flequillo con raya."""
    if peinado in ('melena', 'coleta'):
        return (f'<path filter="url(#vH)" fill="{pelo}" d="M-41,4 C-48,-66 48,-66 41,4 C38,-22 22,-36 6,-38 '
                f'C-6,-24 -24,-12 -38,16 Z"/>')
    return ''


def _gafas(cx, cy):
    s = []
    for lado in (-1, 1):
        x = cx + lado * 15
        s.append(f'<rect x="{x - 12:.1f}" y="{cy - 7:.1f}" width="24" height="17" rx="5" fill="#cfe6ff" fill-opacity=".12" stroke="#16181d" stroke-width="2.6"/>')
        s.append(f'<path d="M{x - 7:.1f},{cy - 3:.1f} l6,-2" stroke="#fff" stroke-opacity=".6" stroke-width="1.6"/>')
    s.append(f'<path d="M{cx - 3:.1f},{cy:.1f} q3,-3 6,0" stroke="#16181d" stroke-width="2.4" fill="none"/>')
    return ''.join(s)


def _cascos(cx, cy, color):
    return (f'<path d="M{cx - 44:.1f},{cy:.1f} C{cx - 48:.1f},{cy - 76:.1f} {cx + 48:.1f},{cy - 76:.1f} {cx + 44:.1f},{cy:.1f}" '
            f'stroke="#1a1c22" stroke-width="7" fill="none"/>'
            f'<rect filter="url(#vG2)" x="{cx - 52:.1f}" y="{cy - 14:.1f}" width="17" height="32" rx="7" fill="#22252c"/>'
            f'<rect filter="url(#vG2)" x="{cx + 35:.1f}" y="{cy - 14:.1f}" width="17" height="32" rx="7" fill="#22252c"/>'
            f'<rect x="{cx - 50:.1f}" y="{cy - 6:.1f}" width="4" height="16" rx="2" fill="{color}"/>'
            f'<path d="M{cx - 44:.1f},{cy + 14:.1f} Q{cx - 40:.1f},{cy + 44:.1f} {cx - 12:.1f},{cy + 40:.1f}" stroke="#1a1c22" stroke-width="3.5" fill="none"/>'
            f'<circle cx="{cx - 10:.1f}" cy="{cy + 40:.1f}" r="4.5" fill="#2a2d35"/>')


def persona(piel=PIELES[1], pelo=PELOS[0], peinado='corto', barba='nada', ropa='camiseta', color='#3a4a6a',
            fondo=('#3b4252', '#12151c'), gafas=False, cascos=None, mujer=False):
    """El SVG de un retrato."""
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{LADO}" height="{LADO}" viewBox="0 0 {LADO} {LADO}">',
         _fondo(*fondo),
         '<defs>', '<filter id="blando" x="-50%" y="-50%" width="200%" height="200%"><feGaussianBlur stdDeviation="1.6"/></filter>',
         volumen('vP', alto=8, desenfoque=7, ambiente=0.2, brillo=0.3, sombra=0.4),
         volumen('vC', alto=7, desenfoque=6, ambiente=0.22, brillo=0.35, sombra=0.5),
         volumen('vH', alto=5, desenfoque=3, brillo=0.5, contra='#ffe9c9', sombra=0.35),
         volumen('vR', alto=7, desenfoque=9, ambiente=0.25, brillo=0.12, sombra=0.5),
         volumen('vG', alto=10, desenfoque=6, brillo=0.8),
         volumen('vG2', alto=6, desenfoque=3, brillo=0.9, contra='#ffffff'),
         '</defs>']
    escala = 2.75
    ancho = 0.9 if mujer else 1.0
    cabeza = f'translate(256 222) scale({escala * ancho:.2f} {escala:.2f})'
    s.append(f'<g transform="{cabeza}">{_pelo_detras(peinado, pelo)}</g>')
    s.append(_ropa(ropa, color, piel))
    # El cuello.
    s.append(f'<path filter="url(#vP)" fill="{piel}" d="M210,300 L302,300 L308,390 Q256,414 204,390 Z"/>')
    # La cabeza del peleador, más grande; más fina si es mujer.
    cx, cy = 0, 0
    pein = 'calvo' if peinado in ('melena', 'coleta') else peinado
    cab = _cabeza(cx, cy, piel, pelo, pein, 'nada' if mujer else barba, 0, amable=True)
    if mujer:
        # Labios con color y la ceja más fina.
        cab = cab.replace('stroke-width="4.2"', 'stroke-width="2.6"')
        cab += (f'<path d="M-11,34 Q0,31 11,34 Q0,42 -11,34 Z" fill="{mezcla(piel, "#a8304a", 0.5)}"/>')
    extra = _gafas(cx, cy + 1) if gafas else ''
    if cascos:
        extra += _cascos(cx, cy + 6, cascos)
    s.append(f'<g transform="{cabeza}">{cab}{_pelo_delante(peinado, pelo)}{extra}</g>')
    s.append('</svg>')
    return ''.join(s)


# Los retratos que se generan: variedad de pieles, pelos, ropa y fondos.
FONDOS = [('#3b4252', '#12151c'), ('#4a3a2c', '#140e0a'), ('#2c4a48', '#0a1414'), ('#4a2c3a', '#140a10'),
          ('#2f3d5c', '#0b0f1a'), ('#3d4a2c', '#10140a')]


def retratos():
    """[(nombre, kwargs)]: 12 hombres y 8 mujeres."""
    hombres = [
        dict(piel=PIELES[1], pelo=PELOS[1], peinado='corto', barba='sombra', ropa='camiseta', color='#2b3a55'),
        dict(piel=PIELES[0], pelo=PELOS[4], peinado='corto', barba='completa', ropa='camisa', color='#5b7aa6', gafas=True),
        dict(piel=PIELES[4], pelo=PELOS[0], peinado='calvo', barba='completa', ropa='chaqueta', color='#23262e'),
        dict(piel=PIELES[2], pelo=PELOS[0], peinado='rizado', barba='perilla', ropa='sudadera', color='#7a1f2b'),
        dict(piel=PIELES[0], pelo=PELOS[6], peinado='rapado', barba='sombra', ropa='polo', color='#1f5e4a'),
        dict(piel=PIELES[3], pelo=PELOS[0], peinado='corto', barba='nada', ropa='chaqueta', color='#3a3f4b', gafas=True),
        dict(piel=PIELES[1], pelo=PELOS[2], peinado='mono', barba='completa', ropa='sudadera', color='#2d2f36'),
        dict(piel=PIELES[5], pelo=PELOS[0], peinado='rapado', barba='perilla', ropa='camiseta', color='#c99a2e'),
        dict(piel=PIELES[0], pelo=PELOS[3], peinado='corto', barba='sombra', ropa='camisa', color='#8a5a3a'),
        dict(piel=PIELES[2], pelo=PELOS[1], peinado='cresta', barba='sombra', ropa='camiseta', color='#4b2a6a'),
        dict(piel=PIELES[1], pelo=PELOS[5], peinado='corto', barba='completa', ropa='polo', color='#1d4d7a', gafas=True),
        dict(piel=PIELES[4], pelo=PELOS[0], peinado='rizado', barba='nada', ropa='chaqueta', color='#3b2f2a'),
    ]
    mujeres = [
        dict(piel=PIELES[0], pelo=PELOS[3], peinado='melena', ropa='chaqueta', color='#24324a'),
        dict(piel=PIELES[2], pelo=PELOS[0], peinado='coleta', ropa='camiseta', color='#9a2a3a'),
        dict(piel=PIELES[1], pelo=PELOS[5], peinado='melena', ropa='camisa', color='#4d6a8a', gafas=True),
        dict(piel=PIELES[4], pelo=PELOS[0], peinado='melena', ropa='chaqueta', color='#2a2a30'),
        dict(piel=PIELES[0], pelo=PELOS[1], peinado='coleta', ropa='sudadera', color='#2f5a4a'),
        dict(piel=PIELES[3], pelo=PELOS[1], peinado='melena', ropa='polo', color='#6a3a6a'),
        dict(piel=PIELES[1], pelo=PELOS[4], peinado='coleta', ropa='camisa', color='#a8743c'),
        dict(piel=PIELES[5], pelo=PELOS[0], peinado='coleta', ropa='chaqueta', color='#3a2a22', gafas=True),
    ]
    l = []
    for i, k in enumerate(hombres):
        l.append((f'h{i}', dict(k, fondo=FONDOS[i % len(FONDOS)])))
    for i, k in enumerate(mujeres):
        l.append((f'm{i}', dict(k, fondo=FONDOS[(i + 3) % len(FONDOS)], mujer=True)))
    return l
