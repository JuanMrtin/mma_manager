"""Los fondos de las miniaturas, las fotos de la prensa y las cabeceras: un
pabellón con focos, bruma, el público desenfocado con las luces de los móviles
y la reja de la jaula delante. En tonos neutros: la app les pone el color de
cada canal o medio por encima.
"""
import math
import random

from pintor import grano


def _publico(r, ancho, alto, y0, filas=4):
    s = []
    for f in range(filas):
        y = y0 + f * (alto - y0) / filas
        tam = 9 + f * 5
        x = -10 + r.random() * 8
        luz = 0.12 + f * 0.04
        while x < ancho + 10:
            h = y + r.uniform(-4, 6)
            s.append(f'<ellipse cx="{x:.1f}" cy="{h + tam * 1.9:.1f}" rx="{tam * 1.35:.1f}" ry="{tam * 1.4:.1f}" fill="#0b0b0e"/>')
            s.append(f'<circle cx="{x:.1f}" cy="{h:.1f}" r="{tam:.1f}" fill="#0d0d11"/>')
            # La luz de los focos en la coronilla.
            s.append(f'<ellipse cx="{x + tam * 0.2:.1f}" cy="{h - tam * 0.45:.1f}" rx="{tam * 0.7:.1f}" ry="{tam * 0.35:.1f}" fill="#fff" opacity="{luz:.2f}"/>')
            if r.random() < 0.07:
                s.append(f'<circle cx="{x + r.uniform(-6, 6):.1f}" cy="{h - tam * 1.2:.1f}" r="{1.5 + f * 0.6:.1f}" fill="#fffbe8" filter="url(#brillo)"/>')
            x += tam * r.uniform(1.6, 2.3)
    return ''.join(s)


def fondo(semilla=1, ancho=960, alto=540, focos=4, reja=True, publico=True, luz='#fff3dc'):
    """El SVG de un fondo de pabellón."""
    r = random.Random(semilla)
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{ancho}" height="{alto}" viewBox="0 0 {ancho} {alto}"><defs>',
         f'<radialGradient id="base" cx="{0.35 + r.random() * 0.3:.2f}" cy="0.15" r="1"><stop offset="0" stop-color="#4a4a52"/>'
         f'<stop offset=".45" stop-color="#1c1c22"/><stop offset="1" stop-color="#060608"/></radialGradient>',
         f'<linearGradient id="haz" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{luz}" stop-opacity=".95"/>'
         f'<stop offset=".7" stop-color="{luz}" stop-opacity=".12"/><stop offset="1" stop-color="{luz}" stop-opacity="0"/></linearGradient>',
         '<filter id="suave" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="14"/></filter>',
         '<filter id="dof" x="-5%" y="-5%" width="110%" height="110%"><feGaussianBlur stdDeviation="2.2"/></filter>',
         '<filter id="dof2" x="-5%" y="-5%" width="110%" height="110%"><feGaussianBlur stdDeviation="1.1"/></filter>',
         '<filter id="brillo" x="-300%" y="-300%" width="700%" height="700%"><feGaussianBlur stdDeviation="2.5" result="b"/>'
         '<feMerge><feMergeNode in="b"/><feMergeNode in="SourceGraphic"/></feMerge></filter>',
         f'<filter id="bruma" x="0" y="0" width="100%" height="100%"><feTurbulence type="fractalNoise" baseFrequency=".006 .012" numOctaves="3" seed="{semilla}"/>'
         '<feColorMatrix type="matrix" values="0 0 0 0 1  0 0 0 0 .97  0 0 0 0 .92  0 0 0 .55 -.18"/></filter>',
         '<radialGradient id="vineta" cx=".5" cy=".45" r=".75"><stop offset=".55" stop-color="#000" stop-opacity="0"/>'
         '<stop offset="1" stop-color="#000" stop-opacity=".75"/></radialGradient>',
         grano('grano', 0.05, semilla),
         '</defs>']
    s.append(f'<rect width="{ancho}" height="{alto}" fill="url(#base)"/>')
    # Las gradas del fondo, oscuras, con su borde de luz.
    s.append(f'<path d="M0,{alto * 0.42:.0f} Q{ancho / 2:.0f},{alto * 0.34:.0f} {ancho},{alto * 0.42:.0f} L{ancho},{alto} L0,{alto} Z" fill="#09090c" opacity=".8"/>')
    # Los focos del techo y sus haces.
    for i in range(focos):
        x = ancho * (i + 0.5 + r.uniform(-0.25, 0.25)) / focos
        abajo = x + r.uniform(-0.25, 0.25) * ancho
        w0, w1 = 10, ancho * r.uniform(0.16, 0.26)
        s.append(f'<path d="M{x - w0:.0f},-10 L{x + w0:.0f},-10 L{abajo + w1:.0f},{alto * 0.95:.0f} L{abajo - w1:.0f},{alto * 0.95:.0f} Z" '
                 f'fill="url(#haz)" opacity="{r.uniform(0.16, 0.3):.2f}" filter="url(#suave)" style="mix-blend-mode:screen"/>')
        s.append(f'<circle cx="{x:.0f}" cy="4" r="7" fill="#fff" filter="url(#brillo)"/>')
    # La bruma del humo, sobre todo arriba.
    s.append(f'<rect width="{ancho}" height="{alto}" filter="url(#bruma)" opacity=".55" style="mix-blend-mode:screen"/>')
    if publico:
        s.append(f'<g filter="url(#dof)">{_publico(r, ancho, alto, alto * 0.5)}</g>')
    if reja:
        # La reja: el acolchado de arriba y la malla, desenfocados (están cerca).
        y = alto * 0.62
        malla = []
        paso = 26
        for k in range(-int(alto / paso) - 2, int(ancho / paso) + 2):
            x0 = k * paso
            malla.append(f'M{x0},{y:.0f} L{x0 + (alto - y):.0f},{alto}')
            malla.append(f'M{x0 + (alto - y):.0f},{y:.0f} L{x0},{alto}')
        s.append(f'<g filter="url(#dof2)"><path d="{" ".join(malla)}" stroke="#c9ccd4" stroke-opacity=".22" stroke-width="2" fill="none"/>'
                 f'<rect x="-10" y="{y - 16:.0f}" width="{ancho + 20}" height="20" rx="8" fill="#141418"/>'
                 f'<rect x="-10" y="{y - 16:.0f}" width="{ancho + 20}" height="5" rx="2" fill="#fff" opacity=".18"/></g>')
    # Motas de luz delante, muy desenfocadas.
    for _ in range(7):
        s.append(f'<circle cx="{r.uniform(0, ancho):.0f}" cy="{r.uniform(0, alto * 0.6):.0f}" r="{r.uniform(10, 28):.0f}" '
                 f'fill="{luz}" opacity="{r.uniform(0.04, 0.1):.2f}" filter="url(#dof)"/>')
    s.append(f'<rect width="{ancho}" height="{alto}" fill="url(#vineta)"/>')
    s.append(f'<rect width="{ancho}" height="{alto}" fill="#888" filter="url(#grano)"/>')
    s.append('</svg>')
    return ''.join(s)
