"""Los logos de los canales inventados de Tubo y de los medios de la prensa:
una insignia con relieve (bisel, brillo y canto metálico), el color de cada
uno y su icono (de la fuente de iconos del juego) o sus letras.
"""
from pintor import mezcla

LADO = 512

# Los iconos, por su código en la fuente de iconos de Flutter (la de la app).
ICONOS = {
    'analytics': 0xf561, 'newspaper': 0xf0358, 'stadium': 0xf0387, 'fence': 0xf73e, 'bar_chart': 0xf5a9,
    'timer': 0xf023c, 'science': 0xf012f, 'mic': 0xf8bd, 'auto_stories': 0xf59c, 'sports_martial_arts': 0xf0384,
    'bolt': 0xf5ca, 'leaderboard': 0xf848, 'live_tv': 0xf860, 'location_on': 0xf884, 'sports_mma': 0xf01c2,
}


def _defs(color):
    claro = mezcla(color, '#ffffff', 0.35)
    oscuro = mezcla(color, '#000000', 0.55)
    return f'''<defs>
<radialGradient id="cara" cx=".35" cy=".28" r=".9"><stop offset="0" stop-color="{claro}"/><stop offset=".5" stop-color="{color}"/><stop offset="1" stop-color="{oscuro}"/></radialGradient>
<linearGradient id="canto" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#f4f6fa"/><stop offset=".35" stop-color="#9aa1ad"/>
<stop offset=".55" stop-color="#3a3f48"/><stop offset=".8" stop-color="#c9ced6"/><stop offset="1" stop-color="#5d636e"/></linearGradient>
<linearGradient id="vidrio" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff" stop-opacity=".42"/><stop offset=".5" stop-color="#fff" stop-opacity=".05"/>
<stop offset=".51" stop-color="#fff" stop-opacity="0"/></linearGradient>
<filter id="relieve" x="-20%" y="-20%" width="140%" height="140%" color-interpolation-filters="sRGB">
<feGaussianBlur in="SourceAlpha" stdDeviation="5" result="a"/>
<feSpecularLighting in="a" surfaceScale="6" specularConstant=".9" specularExponent="24" lighting-color="#fff" result="e"><feDistantLight azimuth="225" elevation="40"/></feSpecularLighting>
<feComposite in="e" in2="SourceAlpha" operator="in" result="e2"/>
<feDiffuseLighting in="a" surfaceScale="6" lighting-color="#fff" result="d"><feDistantLight azimuth="225" elevation="45"/></feDiffuseLighting>
<feComposite in="d" in2="SourceGraphic" operator="arithmetic" k1=".75" k3=".45" result="l"/>
<feMerge><feMergeNode in="l"/><feMergeNode in="e2"/></feMerge><feComposite in2="SourceAlpha" operator="in"/>
</filter>
<filter id="hundido" x="-20%" y="-20%" width="140%" height="140%">
<feOffset in="SourceAlpha" dx="0" dy="5" result="o"/><feGaussianBlur in="o" stdDeviation="5" result="ob"/>
<feFlood flood-color="#000" flood-opacity=".55"/><feComposite in2="ob" operator="in" result="s"/>
<feMerge><feMergeNode in="s"/><feMergeNode in="SourceGraphic"/></feMerge>
</filter>
<filter id="brillo" x="-30%" y="-30%" width="160%" height="160%"><feGaussianBlur in="SourceAlpha" stdDeviation="10" result="b"/>
<feFlood flood-color="#fff" flood-opacity=".35"/><feComposite in2="b" operator="in" result="g"/>
<feMerge><feMergeNode in="g"/><feMergeNode in="SourceGraphic"/></feMerge></filter>
</defs>'''


def _marca(icono, letras, tinta, tam):
    if icono:
        return (f'<text x="256" y="{256 + tam * 0.5:.0f}" font-family="MaterialIcons" font-size="{tam}" text-anchor="middle" '
                f'fill="{tinta}" filter="url(#hundido)">&#x{ICONOS[icono]:x};</text>')
    t = tam * (0.62 if len(letras) <= 2 else 0.42)
    return (f'<text x="256" y="{256 + t * 0.36:.0f}" font-family="Oswald" font-style="italic" font-size="{t:.0f}" text-anchor="middle" '
            f'letter-spacing="-4" fill="{tinta}" filter="url(#hundido)">{letras}</text>')


def insignia(color, icono=None, letras='', forma='circulo'):
    """Un logo de 512 x 512 con fondo transparente. [forma]: circulo (canal),
    cuadrado (medio) u octogono."""
    claro = int(color[1:3], 16) * 0.299 + int(color[3:5], 16) * 0.587 + int(color[5:7], 16) * 0.114 > 165
    tinta = '#1a1206' if claro else '#ffffff'
    s = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{LADO}" height="{LADO}" viewBox="0 0 {LADO} {LADO}">', _defs(color)]
    if forma == 'circulo':
        s.append('<circle cx="256" cy="256" r="250" fill="url(#canto)"/>')
        s.append('<circle cx="256" cy="256" r="226" fill="#0b0b0e"/>')
        s.append('<circle cx="256" cy="256" r="218" fill="url(#cara)" filter="url(#relieve)"/>')
        s.append(f'<circle cx="256" cy="256" r="188" fill="none" stroke="{tinta}" stroke-opacity=".22" stroke-width="5"/>')
        s.append('<path d="M60,256 A196,196 0 0 1 452,256 Q256,214 60,256 Z" fill="url(#vidrio)"/>')
    else:
        if forma == 'octogono':
            import math
            pts = ' '.join(f'{256 + 248 * math.cos(math.radians(22.5 + 45 * i)):.1f},{256 + 248 * math.sin(math.radians(22.5 + 45 * i)):.1f}' for i in range(8))
            pts2 = ' '.join(f'{256 + 222 * math.cos(math.radians(22.5 + 45 * i)):.1f},{256 + 222 * math.sin(math.radians(22.5 + 45 * i)):.1f}' for i in range(8))
            s.append(f'<polygon points="{pts}" fill="url(#canto)"/><polygon points="{pts2}" fill="url(#cara)" filter="url(#relieve)"/>')
        else:
            s.append('<rect x="6" y="6" width="500" height="500" rx="110" fill="url(#canto)"/>')
            s.append('<rect x="26" y="26" width="460" height="460" rx="94" fill="url(#cara)" filter="url(#relieve)"/>')
        s.append('<path d="M40,250 Q40,40 250,40 L262,40 Q472,40 472,250 Q256,206 40,250 Z" fill="url(#vidrio)"/>')
    s.append(f'<g filter="url(#brillo)">{_marca(icono, letras, tinta, 250)}</g>')
    s.append('</svg>')
    return ''.join(s)


CANALES = {
    'sala': ('#3D7BFF', 'analytics'), 'rincon': ('#FFB020', 'newspaper'), 'grada': ('#2BD47D', 'stadium'),
    'reja': ('#FF5C8A', 'fence'), 'datos': ('#8E6CF0', 'bar_chart'), 'diez': ('#FF8A00', 'timer'),
    'lab': ('#20C5E8', 'science'), 'historias': ('#B0835A', 'auto_stories'), 'tecnica': ('#4FD1C5', 'sports_martial_arts'),
}

MEDIOS = {
    'ultimahora': ('#FF3B47', 'bolt', '', 'cuadrado'), 'lajaula': ('#E5484D', None, 'LJ', 'cuadrado'),
    'octagono': ('#8E6CF0', None, 'O', 'octogono'), 'cuerpo': ('#2EA8FF', None, 'C·C', 'cuadrado'),
    'golpebajo': ('#FF8A00', None, 'GB', 'cuadrado'), 'datos': ('#2BD47D', 'leaderboard', '', 'cuadrado'),
    'cagereport': ('#3D7BFF', None, 'CR', 'cuadrado'), 'arena': ('#FFC23D', 'live_tv', '', 'cuadrado'),
    'local': ('#26C6B0', 'location_on', '', 'cuadrado'),
}
