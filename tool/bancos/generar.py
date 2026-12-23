"""Genera los bancos de frases del juego y sus traducciones.

    python tool/bancos/generar.py

Lee `mensajes.py`, `prensa.py` y `videos.py` (cada frase en español, inglés y
portugués) y escribe:
  - lib/mensajes_banco.dart  (kBancoMensajes, kOpcionesMensajes)
  - lib/prensa_banco.dart    (kBancoPrensa)
  - lib/videos_banco.dart    (kBancoVideos: la app Tubo, MMARC en redes y prensa)
  - lib/narrador_banco.dart  (kBancoNarrador: lo que pasa dentro de cada minuto de la pelea)
  - lib/deportes_banco.dart  (kBancoDeportes: lo que se cuenta en cada deporte, de `deportes/*.txt`)
  - tool/traduccion/bancos.txt (los bloques ES/EN/PT)
Después hay que correr `python tool/traduccion/generar.py`.
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.dirname(os.path.dirname(AQUI))
sys.path.insert(0, AQUI)

import mensajes  # noqa: E402
import prensa  # noqa: E402
import interfaz  # noqa: E402
import videos  # noqa: E402
import narrador  # noqa: E402
import deportes  # noqa: E402


HUECO = __import__('re').compile(r'\{(\d+)\}')


def renumerar(es, en, pt):
    """Los huecos de la frase española, en orden de aparición ({0}, {1}...),
    como los numera el extractor de traducciones; inglés y portugués se
    reescriben igual. Devuelve también el mapa: hueco k → argumento."""
    mapa = [int(m.group(1)) for m in HUECO.finditer(es)]
    k = iter(range(len(mapa)))
    es2 = HUECO.sub(lambda m: '{%d}' % next(k), es)

    def otro(t):
        return HUECO.sub(lambda m: '{%d}' % mapa.index(int(m.group(1))), t)
    return es2, otro(en), otro(pt), mapa


def dart(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$').replace('\n', '\\n') + "'"


def comprobar(frases, donde):
    import re
    for es, en, pt in frases:
        n = set(re.findall(r'\{\d+\}', es))
        for otro in (en, pt):
            if set(re.findall(r'\{\d+\}', otro)) != n:
                raise SystemExit(f'{donde}: los huecos no cuadran en «{es}» / «{otro}»')


def banco_dart(nombre, banco):
    lineas = [f'const Map<String, List<String>> {nombre} = {{']
    mapas = []
    for clave in banco:
        comprobar(banco[clave], clave)
        lineas.append(f'  {dart(clave)}: [')
        for i, (es, en, pt) in enumerate(banco[clave]):
            es2, _, _, mapa = renumerar(es, en, pt)
            lineas.append(f'    {dart(es2)},')
            if mapa != list(range(len(mapa))):
                mapas.append(f'  {dart(clave + "#" + str(i))}: {mapa},')
        lineas.append('  ],')
    lineas.append('};')
    lineas += ['', '/// Qué argumento va en cada hueco cuando no es el orden de aparición.',
               f'const Map<String, List<int>> {nombre}Huecos = {{'] + mapas + ['};']
    return lineas


def opciones_dart(opciones):
    lineas = ['const Map<String, List<OpcionDeBanco>> kOpcionesMensajes = {']
    for clave, lista in opciones.items():
        lineas.append(f'  {dart(clave)}: [')
        for efecto, resp, frases in lista:
            comprobar(frases, clave)
            textos = ', '.join(dart(es) for es, _, _ in frases)
            lineas.append(f'    OpcionDeBanco({dart(efecto)}, {dart(resp)}, [{textos}]),')
        lineas.append('  ],')
    lineas.append('};')
    return lineas


CABECERA = [
    '// GENERADO por tool/bancos/generar.py desde tool/bancos/*.py. No editar a mano.',
    '// ignore_for_file: lines_longer_than_80_chars',
    '',
]


def main():
    m = CABECERA + [
        '/// Una respuesta posible a un mensaje: su efecto en la partida, el banco',
        '/// de lo que te contestan y las formas de decirla.',
        'class OpcionDeBanco {',
        '  final String efecto;',
        '  final String contestacion;',
        '  final List<String> textos;',
        '  const OpcionDeBanco(this.efecto, this.contestacion, this.textos);',
        '}',
        '',
    ] + banco_dart('kBancoMensajes', mensajes.B) + [''] + opciones_dart(mensajes.O) + ['']
    open(os.path.join(RAIZ, 'lib', 'mensajes_banco.dart'), 'w', encoding='utf-8', newline='\n').write('\n'.join(m))

    p = CABECERA + banco_dart('kBancoPrensa', prensa.B) + ['']
    open(os.path.join(RAIZ, 'lib', 'prensa_banco.dart'), 'w', encoding='utf-8', newline='\n').write('\n'.join(p))

    v = CABECERA + banco_dart('kBancoVideos', videos.B) + ['']
    open(os.path.join(RAIZ, 'lib', 'videos_banco.dart'), 'w', encoding='utf-8', newline='\n').write('\n'.join(v))

    n = CABECERA + banco_dart('kBancoNarrador', narrador.B) + ['']
    open(os.path.join(RAIZ, 'lib', 'narrador_banco.dart'), 'w', encoding='utf-8', newline='\n').write('\n'.join(n))

    d = CABECERA + banco_dart('kBancoDeportes', deportes.B) + ['']
    open(os.path.join(RAIZ, 'lib', 'deportes_banco.dart'), 'w', encoding='utf-8', newline='\n').write('\n'.join(d))

    todas = []
    for banco in (mensajes.B, prensa.B, videos.B, narrador.B, deportes.B):
        for frases in banco.values():
            todas += frases
    for lista in mensajes.O.values():
        for _, _, frases in lista:
            todas += frases
    todas += mensajes.ROTULOS + prensa.ROTULOS + interfaz.ROTULOS + videos.ROTULOS + narrador.ROTULOS
    vistas = set()
    bloques = ['# GENERADO por tool/bancos/generar.py. No editar a mano: cambiar tool/bancos/*.py.', '']
    for es, en, pt in todas:
        es, en, pt, _ = renumerar(es, en, pt)
        if es in vistas:
            continue
        vistas.add(es)
        bloques += [f'ES: {es}', f'EN: {en}', f'PT: {pt}', '']
    open(os.path.join(RAIZ, 'tool', 'traduccion', 'bancos.txt'), 'w', encoding='utf-8', newline='\n').write('\n'.join(bloques))
    n_m = sum(len(v) for v in mensajes.B.values())
    n_p = sum(len(v) for v in prensa.B.values())
    print(f'mensajes: {len(mensajes.B)} bancos, {n_m} frases, {len(mensajes.O)} grupos de respuestas')
    print(f'prensa: {len(prensa.B)} bancos, {n_p} frases')
    print(f'vídeos: {len(videos.B)} bancos, {sum(len(x) for x in videos.B.values())} frases')
    print(f'narrador: {len(narrador.B)} bancos, {sum(len(x) for x in narrador.B.values())} frases')
    print(f'deportes: {len(deportes.B)} bancos, {sum(len(x) for x in deportes.B.values())} frases')
    print(f'traducciones: {len(vistas)}')


if __name__ == '__main__':
    main()
