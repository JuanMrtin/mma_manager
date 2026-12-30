"""Saca del código las frases que se ven en pantalla, como plantillas para el
diccionario de traducción (lib/traduccion/traducir.dart).

Cada literal de Dart se convierte en plantilla: lo interpolado (`$x`,
`${expr}`) pasa a `{0}`, `{1}`... en orden; los literales seguidos
('a' 'b') se unen; los saltos de línea parten la frase en varias (se traducen
línea a línea). Se quedan fuera los comentarios, los identificadores, las
siglas cortas y los archivos que ya se traducen por su cuenta.

Uso (desde la raíz):
    python tool/traduccion/extraer.py            resumen
    python tool/traduccion/extraer.py faltan     las que no están en tool/traduccion/*.txt
    python tool/traduccion/extraer.py faltan F   solo las de los archivos que contienen F

El test test/traduccion_test.dart hace la misma extracción en Dart.
"""
import json
import os
import re
import sys

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
LIB = os.path.join(RAIZ, 'lib')

# Ya traducidos por su cuenta, o datos que no se traducen (nombres).
EXCLUIR = {
    'fighter_database.dart', 'atletas_banco.dart', 'historicos.dart', 'app_lang.dart', 'eventos_texto.dart', 'narrativa.dart', 'name_pools.dart',
    'es_en.dart', 'es_pt.dart', 'traducir.dart', 'tx.dart', 'nombres_abril.dart', 'prensa_claves.dart',
    'prospectos.dart', 'cercanos_nombres.dart', 'continentes.dart', 'tipos.dart',
    # Las palabras de cada deporte: patrones para vigilar, no texto.
    'voz_de_deporte.dart',
    # Los luchadores en 3D: solo nombres de clips (en inglés, de Mixamo) y
    # avisos de depuración; nada se ve en pantalla.
    'resumen_3d.dart',
    # Los nombres de lo que trae el navegador para comprimir.
    'compresion_web.dart',
}

LETRA = re.compile(r'[A-Za-zÁÉÍÓÚÑÜáéíóúñü]')
ACENTO = re.compile(r'[ÁÉÍÓÚÑÜáéíóúñü¿¡]')
IDENT = re.compile(r'^[a-z][A-Za-z0-9]*$')
PALABRAS = re.compile(r'^[a-záéíóúñü]{3,}( [a-záéíóúñü]+)*$')

# Los literales que van dentro de una interpolación, según se leen.
_ANIDADOS = []


def _saltar_espacio(src, i):
    n = len(src)
    while i < n:
        if src[i] in ' \t\r\n':
            i += 1
        elif src.startswith('//', i):
            j = src.find('\n', i)
            i = n if j < 0 else j
        elif src.startswith('/*', i):
            j = src.find('*/', i)
            i = n if j < 0 else j + 2
        else:
            break
    return i


def _un_literal(src, i):
    """Lee el literal que empieza en i (la comilla o la r). Devuelve (texto, huecos, fin)."""
    raw = src[i] == 'r'
    if raw:
        i += 1
    c = src[i]
    triple = src.startswith(c * 3, i)
    q = c * 3 if triple else c
    j = i + len(q)
    n = len(src)
    out = []
    huecos = 0
    while j < n:
        if src.startswith(q, j):
            return ''.join(out), huecos, j + len(q)
        ch = src[j]
        if not raw and ch == '\\':
            s = src[j + 1] if j + 1 < n else ''
            out.append({'n': '\n', 't': '\t', '$': '$', "'": "'", '"': '"', '\\': '\\'}.get(s, s))
            j += 2
            continue
        if not raw and ch == '$':
            if src.startswith('${', j):
                k = j + 2
                d = 1
                while k < n and d:
                    if src[k] in '\'"':
                        # literal anidado dentro de la expresión: también es texto
                        # ('pelea' : 'peleas', 'más' : 'menos')
                        t, _, k = _un_literal(src, k)
                        _ANIDADOS.append(t)
                        continue
                    if src[k] == '{':
                        d += 1
                    elif src[k] == '}':
                        d -= 1
                    k += 1
                out.append('\u0001')
                huecos += 1
                j = k
                continue
            m = re.match(r'\$[A-Za-z_][A-Za-z0-9_]*', src[j:])
            if m:
                out.append('\u0001')
                huecos += 1
                j += len(m.group(0))
                continue
        out.append(ch)
        j += 1
    return ''.join(out), huecos, n


def literales(src):
    """Las cadenas del código (sin comentarios), con los literales seguidos ya unidos."""
    res = []
    i = 0
    n = len(src)
    while i < n:
        if src.startswith('//', i):
            j = src.find('\n', i)
            i = n if j < 0 else j
            continue
        if src.startswith('/*', i):
            j = src.find('*/', i)
            i = n if j < 0 else j + 2
            continue
        ch = src[i]
        es_lit = ch in '\'"' or (ch == 'r' and i + 1 < n and src[i + 1] in '\'"' and (i == 0 or not (src[i - 1].isalnum() or src[i - 1] == '_')))
        if es_lit:
            # las líneas de import/export/part no cuentan
            inicio_linea = src.rfind('\n', 0, i) + 1
            cabeza = src[inicio_linea:i].lstrip()
            texto, _, fin = _un_literal(src, i)
            k = _saltar_espacio(src, fin)
            while k < n and (src[k] in '\'"' or (src[k] == 'r' and k + 1 < n and src[k + 1] in '\'"')):
                t2, _, fin = _un_literal(src, k)
                texto += t2
                k = _saltar_espacio(src, fin)
            if not cabeza.startswith(('import ', 'export ', 'part ', 'part of')):
                res.append(texto)
            for t in _ANIDADOS:
                res.append('\u0002' + t)
            _ANIDADOS.clear()
            i = fin
            continue
        if ch.isalnum() or ch == '_':
            # salta identificadores enteros (que no se lea la r de 'para' como raw)
            j = i
            while j < n and (src[j].isalnum() or src[j] == '_'):
                j += 1
            i = j
            continue
        i += 1
    return res


def plantilla(texto):
    """'\u0001 gana a \u0001' -> '{0} gana a {1}'."""
    out = []
    k = 0
    for ch in texto:
        if ch == '\u0001':
            out.append('{%d}' % k)
            k += 1
        else:
            out.append(ch)
    return ''.join(out)


def es_visible(linea):
    """Si una línea de plantilla parece texto para el jugador."""
    t = linea.strip()
    if not t or not LETRA.search(t):
        return False
    # Claves («judo|un uchi-mata») y patrones («Lo tienes|Vas ganando»): no se enseñan.
    if re.search(r'\S\|\S', t):
        return False
    sin_huecos = re.sub(r'\{\d+\}', '', t)
    if len(LETRA.findall(sin_huecos)) < 2:
        return False
    if t.startswith(('package:', 'dart:', 'assets/', 'http', 'mma_', 'ca-app-pub')):
        return False
    if ' ' not in t:
        if ACENTO.search(t):
            return True
        if IDENT.match(t) or '_' in t or '/' in t or '.' in t.strip('.'):
            return False
        letras = LETRA.findall(t)
        if all(l == l.upper() for l in letras) and len(letras) <= 5:
            return False   # siglas: UFA, KO, DEC
        if not t[0].isupper():
            return False
    return True


def plantillas_del_codigo():
    """{plantilla: [archivos]} de todo lib/."""
    todas = {}
    for d, _, fs in os.walk(LIB):
        for f in fs:
            if not f.endswith('.dart') or f in EXCLUIR:
                continue
            p = os.path.join(d, f)
            rel = os.path.relpath(p, LIB).replace('\\', '/')
            for lit in literales(open(p, encoding='utf-8').read()):
                anidado = lit.startswith('\u0002')
                lit = lit.lstrip('\u0002')
                for linea in plantilla(lit).split('\n'):
                    # Los huecos se renumeran por línea.
                    k = [0]
                    def renum(m):
                        r = '{%d}' % k[0]
                        k[0] += 1
                        return r
                    linea = re.sub(r'\{\d+\}', renum, linea)
                    # Dentro de una interpolación, también las palabras sueltas en
                    # minúscula: son las que eligen los ternarios.
                    if es_visible(linea) or (anidado and PALABRAS.match(linea.strip())):
                        todas.setdefault(linea, [])
                        if rel not in todas[linea]:
                            todas[linea].append(rel)
    return todas


def leer_traducciones():
    """Las fuentes de traducción: tool/traduccion/*.txt, bloques ES/EN/PT."""
    hechas = {}
    carpeta = os.path.join(RAIZ, 'tool', 'traduccion')
    for f in sorted(os.listdir(carpeta)):
        if not f.endswith('.txt'):
            continue
        es = en = None
        for n, linea in enumerate(open(os.path.join(carpeta, f), encoding='utf-8').read().split('\n'), 1):
            if linea.startswith('ES: '):
                es = linea[4:]
            elif linea.startswith('EN: '):
                en = linea[4:]
            elif linea.startswith('PT: '):
                if es is None or en is None:
                    raise SystemExit(f'{f}:{n}: PT sin ES/EN delante')
                hechas[es] = (en, linea[4:], f)
                es = en = None
    return hechas


if __name__ == '__main__':
    todas = plantillas_del_codigo()
    # Los espacios de los bordes no cuentan (generar.py los quita).
    hechas = {k.strip(): v for k, v in leer_traducciones().items()}
    todas = {k: v for k, v in todas.items()}
    if len(sys.argv) > 1 and sys.argv[1] == 'faltan':
        filtro = sys.argv[2] if len(sys.argv) > 2 else ''
        faltan = [(t, fs) for t, fs in todas.items() if t.strip() not in hechas and any(filtro in x for x in fs)]
        for t, fs in faltan:
            print(json.dumps(t, ensure_ascii=False))
        print(f'# faltan {len(faltan)}', file=sys.stderr)
    else:
        por = {}
        for t, fs in todas.items():
            por.setdefault(fs[0], [0, 0])
            por[fs[0]][0] += 1
            if t.strip() in hechas:
                por[fs[0]][1] += 1
        print(f'plantillas: {len(todas)}  traducidas: {sum(1 for t in todas if t.strip() in hechas)}')
        for f, (n, h) in sorted(por.items(), key=lambda x: -x[1][0]):
            print(f'{n:6d} {h:6d}  {f}')
