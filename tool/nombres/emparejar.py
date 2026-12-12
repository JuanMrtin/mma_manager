"""Empareja cada peleador de la base con su nombre real.

La base lleva nombres cambiados por derechos desde la primavera de 2026. El
usuario pidió volver a los reales mientras se desarrolla ("ya los cambiaremos
más adelante").

El cambio conservó casi siempre el nombre de pila y el principio del apellido:
Justin Gaethje es "Justin Gaetzen", Max Holloway "Max Holliway". Lo que no
conservó son las estadísticas: entre abril y el cambio se reequilibró la base,
y después se peinó el ligero. Así que se empareja por nombre, y el peso, la
liga, la edad y el récord solo desempatan.

Fuentes de nombres reales:
- la copia de la base anterior al cambio (`fighter_database (1).dart`, 15 de
  abril de 2026), con peso, liga, edad y récord;
- las plantillas actuales de Wikipedia (`wiki/*.json`, descargadas con la API:
  UFC, PFL, ONE, Rizin, KSW, Oktagon, ACA, Brave, Road FC, Invicta, la lista
  general de peleadores y la de campeones), con el peso de cada sección;
- las clasificaciones de Fight Matrix (`fight_matrix.py`), con su división:
  cubren las ligas pequeñas que Wikipedia no tiene.

Uso:
    python tool/nombres/emparejar.py COPIA_ABRIL CARPETA_WIKI FIGHT_MATRIX.tsv

Escribe `correspondencias.tsv` (hoy, real, confianza, fuente) y
`sin_pareja.tsv` junto a este fichero.
"""
import collections
import difflib
import glob
import json
import os
import re
import sys
import unicodedata

AQUI = os.path.dirname(os.path.abspath(__file__))
BASE = os.path.join(AQUI, '..', '..', 'lib', 'fighter_database.dart')

PATRON = re.compile(
    r'Fighter\(name: "(?P<name>[^"]*)", nickname: "(?P<nick>[^"]*)", age: (?P<age>\d+), '
    r'weightClass: "(?P<peso>[^"]*)",[^\n]*?\)(?P<resto>[^\n]*)')

PESOS = ['Flyweight (125 lbs)', 'Bantamweight (135 lbs)', 'Featherweight (145 lbs)',
         'Lightweight (155 lbs)', 'Welterweight (170 lbs)', 'Middleweight (185 lbs)',
         'Light Heavyweight (205 lbs)', 'Heavyweight (265 lbs)']
CLAVES_PESO = [('light heavyweight', 6), ('heavyweight', 7), ('middleweight', 5),
               ('welterweight', 4), ('lightweight', 3), ('featherweight', 2),
               ('bantamweight', 1), ('flyweight', 0)]


def leer(ruta):
    out = []
    for m in PATRON.finditer(open(ruta, encoding='utf-8').read()):
        d = m.groupdict()
        resto = d.pop('resto')
        for campo in ('wins', 'losses'):
            x = re.search(r'\.\.%s=(\d+)' % campo, resto)
            d[campo] = int(x.group(1)) if x else 0
        x = re.search(r"\.\.leagueTag='([^']*)'", resto)
        d['liga'] = x.group(1) if x else ''
        d['age'] = int(d['age'])
        out.append(d)
    return out


def plano(s):
    s = unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode().lower()
    s = s.replace('-', ' ')
    return re.sub(r'[^a-z ]', '', s).split()


def peso_de_titulo(t):
    t = t.lower()
    if 'women' in t or 'strawweight' in t:
        return None
    for clave, i in CLAVES_PESO:
        if clave in t:
            return PESOS[i]
    return None


def wikipedia(carpeta):
    """Nombres enlazados en las tablas, con el peso de la sección en la que salen."""
    nombres = collections.defaultdict(set)
    for ruta in glob.glob(os.path.join(carpeta, '*.json')):
        d = json.load(open(ruta, encoding='utf-8'))
        if 'parse' not in d:
            continue
        peso = None
        for linea in d['parse']['wikitext'].split('\n'):
            if linea.startswith('=='):
                peso = peso_de_titulo(linea)
                continue
            for m in re.finditer(r'\[\[([^\]|#]+)(?:\|([^\]]+))?\]\]', linea):
                texto = (m.group(2) or m.group(1)).strip()
                texto = re.sub(r'\s*\(.*?\)\s*', ' ', texto).strip()
                partes = texto.split()
                if not 2 <= len(partes) <= 5 or any(c.isdigit() for c in texto):
                    continue
                if not all(p[:1].isupper() for p in partes if len(p) > 3):
                    continue
                if peso:
                    nombres[texto].add(peso)
                else:
                    nombres[texto]  # sin peso conocido: vale para cualquiera
    return nombres


def cerca(peso, pesos):
    """El peso de hoy y alguno de los conocidos, a una división como mucho."""
    if not pesos or peso not in PESOS:
        return True
    i = PESOS.index(peso)
    return any(p in PESOS and abs(PESOS.index(p) - i) <= 1 for p in pesos)


def parecido(hoy, real):
    """0-1. Pesa el nombre de pila y el principio del apellido."""
    a, b = plano(hoy), plano(real)
    if not a or not b:
        return 0
    total = difflib.SequenceMatcher(None, ' '.join(a), ' '.join(b)).ratio()
    pila = difflib.SequenceMatcher(None, a[0], b[0]).ratio()
    ap_a, ap_b = ' '.join(a[1:]) or a[0], ' '.join(b[1:]) or b[0]
    ap = difflib.SequenceMatcher(None, ap_a, ap_b).ratio()
    prefijo = len(os.path.commonprefix([ap_a, ap_b]))
    return 0.3 * total + 0.3 * pila + 0.25 * ap + 0.15 * min(prefijo, 4) / 4


def main():
    abril = leer(sys.argv[1])
    wiki = wikipedia(sys.argv[2])
    fm = collections.defaultdict(set)
    if len(sys.argv) > 3:
        for linea in open(sys.argv[3], encoding='utf-8'):
            partes = linea.rstrip('\n').split('\t')
            if len(partes) >= 2:
                fm[partes[0]].add(partes[1])
    hoy = leer(BASE)

    # Universo: nombre real -> datos de la copia (si los hay), pesos y fuentes.
    universo = collections.OrderedDict()

    def entrada(n):
        return universo.setdefault(n, {'datos': [], 'pesos': set(), 'fuente': set()})

    for v in abril:
        e = entrada(v['name'])
        e['datos'].append(v)
        e['pesos'].add(v['peso'])
        e['fuente'].add('abril')
    for n, pesos in wiki.items():
        e = entrada(n)
        e['pesos'] |= pesos
        e['fuente'].add('wiki')
    for n, pesos in fm.items():
        e = entrada(n)
        e['pesos'] |= pesos
        e['fuente'].add('fm')

    reales = list(universo)
    planos = {n: plano(n) for n in reales}
    por_inicial = collections.defaultdict(list)
    for n in reales:
        if planos[n]:
            por_inicial[planos[n][0][:2]].append(n)

    propuestas = []
    for f in hoy:
        pf = plano(f['name'])
        if not pf:
            continue
        puntos = []
        for n in por_inicial.get(pf[0][:2], []):
            if not cerca(f['peso'], universo[n]['pesos']):
                continue
            p = parecido(f['name'], n)
            if p < 0.6:
                continue
            extra_p = 0
            for v in universo[n]['datos']:
                bonus = 0.04 if v['peso'] == f['peso'] else 0
                bonus += 0.03 if v['liga'] == f['liga'] else 0
                bonus += 0.03 if abs(v['age'] - f['age']) <= 2 else 0
                bonus += 0.02 if abs(v['wins'] - f['wins']) + abs(v['losses'] - f['losses']) <= 4 else 0
                extra_p = max(extra_p, bonus)
            puntos.append((p + extra_p, p, n))
        puntos.sort(reverse=True)
        if not puntos:
            propuestas.append((f, None, 0, 0, 0, False, 0))
            continue
        mejor = puntos[0]
        segundo = puntos[1][0] if len(puntos) > 1 else 0
        pa, pb = pf, planos[mejor[2]]
        mismo_pila = difflib.SequenceMatcher(None, pa[0], pb[0]).ratio() >= 0.85
        # El principio del apellido se mira en la última palabra: con nombres
        # compuestos, "Joao Pedro Dantes" y "Joao Pedro Saldanha" empiezan
        # igual después del nombre de pila y no son el mismo. Las palabras de
        # en medio tienen que coincidir casi del todo.
        prefijo = 0
        if len(pa) > 1 and len(pb) > 1:
            medio = difflib.SequenceMatcher(None, ' '.join(pa[1:-1]), ' '.join(pb[1:-1])).ratio()
            if medio >= 0.8 or (len(pa) == 2 and len(pb) == 2):
                prefijo = len(os.path.commonprefix([pa[-1], pb[-1]]))
        propuestas.append((f, mejor[2], mejor[0], mejor[1], mejor[0] - segundo, mismo_pila, prefijo))

    # Un nombre real va a un solo peleador: si dos lo reclaman, el más parecido.
    dueno = {}
    for i, (f, n, p, *_resto) in enumerate(propuestas):
        if n and (n not in dueno or p > propuestas[dueno[n]][2]):
            dueno[n] = i
    filas, sin = [], []
    for i, (f, n, p, nombre, margen, mismo_pila, prefijo) in enumerate(propuestas):
        if n is None or dueno.get(n) != i:
            sin.append((f, n, p))
            continue
        # Alta: mismo nombre de pila, el apellido empieza igual, se parece
        # mucho y no hay otro candidato cerca. Si el nombre solo sale en Fight
        # Matrix, que trae miles de las ligas pequeñas, se exige más: pila
        # idéntica, mismas palabras y cuatro letras del apellido. El resto se
        # revisa a mano.
        fuentes = universo[n]['fuente']
        solo_fm = fuentes == {'fm'}
        pila_igual = plano(f['name'])[0] == plano(n)[0]
        mismas_palabras = len(plano(f['name'])) == len(plano(n))
        if mismo_pila and prefijo >= 3 and nombre >= 0.75 and margen >= 0.04 and (
                not solo_fm or (pila_igual and mismas_palabras and prefijo >= 4)):
            conf = 'alta'
        elif nombre >= 0.7 and margen >= 0.03:
            conf = 'media'
        else:
            conf = 'baja'
        filas.append((f, n, p, conf, '+'.join(sorted(universo[n]['fuente']))))

    with open(os.path.join(AQUI, 'correspondencias.tsv'), 'w', encoding='utf-8') as o:
        o.write('hoy\treal\tpuntos\tconfianza\tfuente\tpeso\tliga\trecord\tedad\n')
        for f, n, p, conf, fuente in sorted(filas, key=lambda x: x[2]):
            o.write(f"{f['name']}\t{n}\t{p:.3f}\t{conf}\t{fuente}\t{f['peso']}\t{f['liga']}\t"
                    f"{f['wins']}-{f['losses']}\t{f['age']}\n")
    with open(os.path.join(AQUI, 'sin_pareja.tsv'), 'w', encoding='utf-8') as o:
        o.write('hoy\tpeso\tliga\trecord\tedad\tcandidato\tpuntos\n')
        for f, n, p in sin:
            o.write(f"{f['name']}\t{f['peso']}\t{f['liga']}\t{f['wins']}-{f['losses']}\t{f['age']}\t{n or ''}\t{p:.3f}\n")
    cuenta = collections.Counter(c for _, _, _, c, _ in filas)
    print(f'hoy {len(hoy)}; universo {len(reales)} (abril {len(abril)}, wikipedia {len(wiki)}, '
          f'fight matrix {len(fm)}); emparejados {len(filas)} {dict(cuenta)}; sin pareja {len(sin)}')


if __name__ == '__main__':
    main()
