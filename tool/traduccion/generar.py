"""Genera lib/traduccion/es_en.dart y es_pt.dart a partir de las fuentes
tool/traduccion/*.txt.

Formato de las fuentes, por bloques (una línea cada cosa):
    ES: {0} gana a {1}
    EN: {0} beats {1}
    PT: {0} vence {1}
"=" en EN o PT quiere decir "igual que en español" (nombres propios).
Los huecos de EN y PT tienen que existir en ES; `{n?si:no}` escribe "si" si el
hueco n no está vacío.

Uso (desde la raíz):  python tool/traduccion/generar.py
"""
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from extraer import RAIZ, leer_traducciones, plantillas_del_codigo  # noqa: E402

HUECO = re.compile(r'\{(\d+)(\?[^:{}]*:[^{}]*)?\}')


def dart(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$').replace('\n', '\\n') + "'"


NOMBRE = re.compile(r'\{([a-zA-Z_]+)\}')


def con_numeros(es, *otros):
    """Huecos con nombre (`{el}`, que el código sustituye antes de pintar) a
    huecos numerados detrás de los que ya hay."""
    n = len(re.findall(r'\{\d+\}', es))
    nombres = {}
    for m in NOMBRE.finditer(es):
        nombres.setdefault(m.group(1), n + len(nombres))
    if not nombres:
        return (es, *otros)
    poner = lambda t: NOMBRE.sub(lambda m: '{%d}' % nombres[m.group(1)] if m.group(1) in nombres else m.group(0), t)
    return (poner(es), *[poner(t) for t in otros])


EMOJI = re.compile('[\U0001F000-\U0001FFFF☀-➿️]')


def sin_emojis(t):
    """Como breve() en prensa.dart: sin emojis y con los espacios juntos."""
    return re.sub(r'\s+', ' ', EMOJI.sub('', t)).strip()


def main():
    hechas = leer_traducciones()
    codigo = plantillas_del_codigo()
    errores = []
    en, pt = {}, {}
    for es, (e, p, f) in hechas.items():
        e = es if e == '=' else e
        p = es if p == '=' else p
        es, e, p = con_numeros(es, e, p)
        # Los espacios de los bordes no cuentan: traducir() busca la frase
        # recortada y se los devuelve.
        es, e, p = es.strip(), e.strip(), p.strip()
        if es in en:
            continue
        n_es = len(re.findall(r'\{\d+\}', es))
        for idioma, t in (('EN', e), ('PT', p)):
            for m in HUECO.finditer(t):
                if int(m.group(1)) >= n_es:
                    errores.append(f'{f}: {idioma} usa el hueco {{{m.group(1)}}} y en español hay {n_es}: {es}')
        en[es] = e
        pt[es] = p
    if errores:
        print('\n'.join(errores))
        raise SystemExit(1)
    # Las breves de prensa quitan los emojis del texto (prensa.dart, breve()):
    # cada frase con emojis tiene también su entrada sin ellos.
    for d in (en, pt):
        for es, otro in list(d.items()):
            limpio = sin_emojis(es)
            if limpio != es and limpio and limpio not in d:
                d[limpio] = sin_emojis(otro)
    for nombre, var, d in (('es_en.dart', 'kEsEn', en), ('es_pt.dart', 'kEsPt', pt)):
        lineas = [
            '// GENERADO por tool/traduccion/generar.py desde tool/traduccion/*.txt. No editar a mano.',
            '// ignore_for_file: lines_longer_than_80_chars',
            '',
            f'const Map<String, String> {var} = {{',
        ]
        for k in sorted(d):
            lineas.append(f'  {dart(k)}: {dart(d[k])},')
        lineas.append('};')
        lineas.append('')
        open(os.path.join(RAIZ, 'lib', 'traduccion', nombre), 'w', encoding='utf-8', newline='\n').write('\n'.join(lineas))
    sobran = [k for k in hechas if k not in codigo]
    print(f'traducciones: {len(hechas)}  en el código: {len(codigo)}  sin traducir: {sum(1 for k in codigo if k.strip() not in {h.strip() for h in hechas})}'
          f'  ya no están en el código: {len(sobran)}')


if __name__ == '__main__':
    main()
