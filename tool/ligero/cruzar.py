"""Cruza Fight Matrix y los carteles españoles de Sherdog con la base y escribe
un plan: quién se queda, se mueve, se actualiza, se renombra o entra nuevo, y
en qué liga.

Uso:
    python tool/ligero/cruzar.py CARPETA [PESO]

PESO es una clave de base.PESOS ('ligero' por defecto, 'pluma'...).

CARPETA tiene fm_fichas.tsv (fm_fichas.py), fichas_*.tsv (sherdog.py fichas) y
cache/ (las páginas de Sherdog). Escribe plan.tsv en la misma carpeta.

Reglas (las puso el usuario, noviembre de 2026):
  - Cada uno en su última promotora, si está en el juego.
  - Los de la AFL a la AFL y los de WOW a WOW.
  - Un español cuya promotora no está en el juego, o que va cambiando de una a
    otra, a la AFL: es la cantera española.
  - Quien es amateur en la vida real entra con 0-0 como profesional.
  - Un extranjero cuya promotora no está en el juego entra en la última liga del
    juego que pisó desde 2022; si no pisó ninguna, se queda fuera.
"""
import csv
import difflib
import glob
import os
import re
import sys
from datetime import date

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import base  # noqa: E402
import sherdog  # noqa: E402

HOY = date(2026, 11, 9)
DESDE_ACTIVO = '2024-01-01'

# Promotora (como la escriben Fight Matrix o los carteles de Sherdog) → etiqueta
# de la base. Lo que no está aquí no está en el juego.
PROMOTORAS = [
    # Las de noviembre de 2026 (lib/league.dart), antes que las de nombre
    # parecido: "Shooto Brazil" no es el Shooto japonés.
    (r'^Shooto Brazil|^Shooto Brasil', 'SHB'),
    (r'^Octagon$|^Octagon Promotion|^Octagon \d', 'OCG'),
    (r'^OpenFC|^Open FC|Open Fighting Championship', 'OPF'),
    (r'^Pancrase', 'PNK'),
    (r'^Cage Fury|^CFFC', 'CFF'),
    (r'^Ares Fighting|^ARES FC|^Ares FC|^ARES \d', 'ARS'),
    (r'^Mangu', 'MPL'),
    (r'^Naiza', 'NZF'),
    (r'^Alash Pride', 'ALP'),
    (r'Russian Cagefighting|^RCC ', 'RCH'),
    (r'^Brave', 'BCF'),
    (r'^UFC|Ultimate Fighting Championship', 'UFA'),
    (r'Contender Series', 'DWCS'),
    (r'^PFL|Professional Fighters League', 'PFL'),
    (r'^ACA|Absolute Championship A', 'ACA'),
    (r'^Oktagon|^OKTAGON', 'OKT'),
    (r'^Cage Warriors|^CW \d|^CW$', 'CW'),
    (r'^LFA|Legacy Fighting Alliance', 'LGA'),
    (r'^Rizin', 'RIZIN'),
    (r'^KSW', 'KOC'),
    (r'Jue Cheng King|^JCK', 'JSK'),
    (r'Fight Nation Championship|^FNC', 'FNT'),
    (r'Fight Nights Global|^AMC Fight Nights|^AMC|^Fight Nights', 'AMC'),
    (r'^Black Combat', 'BKC'),
    (r'^Fury ?FC', 'FUR'),
    (r'^One ?FC|^One Championship|^ONE ', 'ONE'),
    (r'^Jungle Fight', 'SLV'),
    (r'^UAE Warriors', 'GWR'),
    (r'^Shooto$|^Shooto - |^Shooto Japan', 'SHO'),
    (r'^Road Fighting Championship|^Road FC', 'SFC'),
    # Sherdog escribe los carteles como "HXMMA 47", "CFFC 158", "ARES 44" o
    # "Deep - 130 Impact"; Fight Matrix, con el nombre entero.
    (r'^Hexagone|^HXMMA', 'HXM'),
    (r'^DEEP|^Deep -', 'ABYSS'),
    (r'The Way of Warrior|^WOW', 'WOW'),
    # "AFL 4 - Arequipa Fight League" es de Perú, no la Ansgar.
    (r'Ansgar Fighting League|^AFL(?!.*(Arequipa|Azteca))', 'AFL'),
    (r'^M-1', 'M1'),
    (r'^Combate Global', 'GC'),
    (r'African Knockout|^AKO', 'AKO'),
]


def etiqueta(promotora):
    for patron, tag in PROMOTORAS:
        if re.search(patron, promotora or ''):
            return tag
    return None


def edad(nacimiento):
    for fmt in ('%Y-%m-%d', '%b %d, %Y'):
        try:
            from datetime import datetime
            n = datetime.strptime(nacimiento.strip(), fmt).date()
            return HOY.year - n.year - ((HOY.month, HOY.day) < (n.month, n.day))
        except ValueError:
            continue
    return None


def fecha_fm(f):
    """'9/19/2026' → '2026-09-19'."""
    m = re.match(r'(\d+)/(\d+)/(\d{4})', f or '')
    return f'{m.group(3)}-{int(m.group(1)):02d}-{int(m.group(2)):02d}' if m else ''


def historial_completo(cache, url):
    """Todas las peleas de la ficha de Sherdog, pro y amateur, de la más reciente
    a la más antigua: (fecha, evento, es_pro)."""
    t = sherdog.plano(sherdog.bajar(cache, url))
    pro = [(f, ev, True) for _, _, ev, f in sherdog.historial(t, 'FIGHT HISTORY - PRO')]
    am = [(f, ev, False) for _, _, ev, f in sherdog.historial(t, 'FIGHT HISTORY - AMATEUR')]
    return sorted(pro + am, reverse=True)


def main():
    carpeta = sys.argv[1]
    peso = base.PESOS[sys.argv[2] if len(sys.argv) > 2 else 'ligero']
    cache = os.path.join(carpeta, 'cache')
    os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
    filas, _ = base.leer()
    por_nombre = {}
    for f in filas:
        por_nombre.setdefault(base.normal(f['nombre']), []).append(f)

    plan = []

    def apuntar(**k):
        plan.append(k)

    # ── Fight Matrix ─────────────────────────────────────────────────────────
    fm = list(csv.DictReader(open(os.path.join(carpeta, 'fm_fichas.tsv'), encoding='utf-8'), delimiter='\t'))
    fm_por_nombre = {base.normal(r['nombre']): r for r in fm}

    # ── Sherdog: carteles españoles ──────────────────────────────────────────
    sd = {}
    for ruta in glob.glob(os.path.join(carpeta, 'fichas_*.tsv')):
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            if r.get('url'):
                sd[r['url']] = r

    # Mujeres del circuito (mujeres.txt, una ficha por línea): el juego es de
    # hombres, y en el mosca y el gallo hay muchas.
    ruta = os.path.join(carpeta, 'mujeres.txt')
    mujeres = {l.strip() for l in open(ruta, encoding='utf-8')} if os.path.exists(ruta) else set()
    vistos = set()
    for r in sd.values():
        if not base.de_este_peso(peso, r['clase']) or r['url'] in mujeres:
            continue
        hist = historial_completo(cache, r['url'])
        if not hist or hist[0][0] < DESDE_ACTIVO:
            continue
        nombre = r['nombre']
        clave = base.normal(nombre)
        if clave in vistos:
            continue
        ultima = etiqueta(hist[0][1])
        espanol = r['pais'] == 'Spain'
        # Su última promotora, si está en el juego. Si no, la última del juego
        # que ha pisado desde 2025: Zebenzui Ruiz peleó por el título de WOW en
        # mayo y en octubre en una promotora pequeña, y sigue siendo de WOW.
        # Un español sin ninguna va a la AFL, la cantera; un extranjero, a la
        # última liga española que pisó desde 2022, o fuera.
        # Un español que va rotando entre promotoras pequeñas, con alguna pelea
        # suelta en una grande (Kevin Perdomo: The Battle Championship, una en
        # la ONE, otra vez The Battle), es de la cantera, no de la ONE.
        ligas_recientes = ('AFL', 'WOW') if espanol else None
        reciente = next((etiqueta(ev) for f, ev, _ in hist if f >= '2025-01-01' and etiqueta(ev)
                         and (ligas_recientes is None or etiqueta(ev) in ligas_recientes)), None)
        destino = ultima or reciente
        if not destino:
            destino = 'AFL' if espanol else next(
                (etiqueta(ev) for f, ev, _ in hist if f >= '2022-01-01' and etiqueta(ev) in ('AFL', 'WOW')), None)
        if not destino:
            continue
        fmr = fm_por_nombre.get(clave)
        amateur = int(r['pro_peleas']) == 0
        # Los amateurs, a la cantera, y solo si siguen en activo: han peleado
        # desde 2025. WOW es profesional y está por encima: allí se llega
        # subiendo desde la AFL.
        if amateur:
            if hist[0][0] < '2025-01-01':
                continue
            destino = 'AFL'
        # Visto solo si entra aquí: quien se queda sin liga por sus carteles de
        # Sherdog sigue con lo de Fight Matrix. Antes desaparecía de las dos
        # partes (101 wélteres; el que más, Ibuki Shimada, campeón de DEEP).
        vistos.add(clave)
        apuntar(fuente='sherdog', nombre=nombre, apodo=r['apodo'], pais=r['pais'],
                edad=edad(r['nacimiento']) or (edad(fmr['nacimiento']) if fmr else None),
                destino=destino, v=0 if amateur else int(r['v']), d=0 if amateur else int(r['d']),
                e=0 if amateur else int(r['e']), ko=0 if amateur else int(r['ko']),
                sub=0 if amateur else int(r['sub']), ko_rec=int(r['ko_rec']), sub_rec=int(r['sub_rec']),
                am_v=int(r['am_v']), am_d=int(r['am_d']), puntos=int(fmr['puntos']) if fmr else None,
                ultima=hist[0][0], promotora=hist[0][1], amateur=amateur, url=r['url'])

    # Historial de Fight Matrix de quien se quedaba fuera (fm_historial.py).
    historial_fm = {}
    ruta = os.path.join(carpeta, 'fm_historial.tsv')
    if os.path.exists(ruta):
        for l in open(ruta, encoding='utf-8'):
            n, fecha, ev = (l.rstrip('\n').split('\t') + ['', ''])[:3]
            if fecha:
                historial_fm.setdefault(n, []).append((fecha, ev))

    for r in fm:
        clave = base.normal(r['nombre'])
        if clave in vistos:
            continue
        vistos.add(clave)
        tag = etiqueta(r['ultima_promotora'])
        espanol = r['pais'] == 'ES'
        destino = tag or ('AFL' if espanol else None)
        promotora = r['ultima_promotora']
        # Fight Matrix pone "UFC" al Road to UFC, el torneo asiático que da
        # contrato solo al ganador: quien viene de allí es un aspirante, como
        # los de la Contender Series.
        ultimo = max(historial_fm.get(r['nombre'], []), default=None)
        if tag == 'UFA' and ultimo and 'Road to UFC' in ultimo[1]:
            destino, promotora = 'DWCS', ultimo[1]
        # Un extranjero cuya última promotora no está va a la última liga del
        # juego que ha pisado desde 2023. La UFC y la Contender Series no
        # cuentan: quien pelea fuera después de estar allí es que ya no sigue.
        # Y un "AFL" sin más no es la Ansgar: hay una Arequipa Fight League en
        # Perú, una Azteca en México y otras en Kirguistán y Egipto.
        if not destino:
            destino = next((etiqueta(ev) for fecha, ev in sorted(historial_fm.get(r['nombre'], []), reverse=True)
                            if fecha >= '2023-01-01' and etiqueta(ev) not in (None, 'UFA', 'DWCS')
                            and (etiqueta(ev) != 'AFL' or 'Ansgar' in ev)), None)
        v, d, e = (int(x) for x in (r['record'] or '0-0-0').split('-')[:3])
        apuntar(fuente='fm', nombre=r['nombre'], apodo='', pais=r['pais'], edad=edad(r['nacimiento']),
                destino=destino, v=v, d=d, e=e, ko=None, sub=None, ko_rec=None, sub_rec=None,
                am_v=0, am_d=0, puntos=int(r['puntos']), ultima=fecha_fm(r['ultima_fecha']),
                promotora=promotora, amateur=False, url=r['ficha'])

    # ── Contra la base ───────────────────────────────────────────────────────
    usados = set()
    salida = []
    for p in plan:
        clave = base.normal(p['nombre'])
        en_base = por_nombre.get(clave, [])
        if en_base:
            b = en_base[0]
            usados.add(b['linea'])
            accion = 'actualizar'
            if p['destino'] and p['destino'] != b['liga']:
                accion = 'mover'
            if b['peso'] != peso['clase']:
                accion = 'cambiar_peso'
            if not p['destino']:
                accion = 'sin_liga'
            salida.append(dict(p, accion=accion, base_nombre=b['nombre'], base_liga=b['liga'],
                               base_peso=b['peso'], base_record=f"{b['v']}-{b['d']}-{b['e']}"))
        else:
            salida.append(dict(p, accion='nuevo' if p['destino'] else 'fuera', base_nombre='',
                               base_liga='', base_peso='', base_record=''))

    # Ligeros de la base que nadie ha encontrado: candidatos a nombre cambiado.
    # Solo cuenta como el mismo si el récord se parece y la liga cuadra:
    # Renato Moicano se parecía a "Renato Canuto", y son dos personas.
    en_base_ya = {base.normal(f['nombre']) for f in filas}
    candidatos = [p for p in plan if base.normal(p['nombre']) not in en_base_ya]
    for b in filas:
        if b['peso'] != peso['clase'] or b['linea'] in usados:
            continue
        cb = base.normal(b['nombre'])
        mejor, nota = None, 0.0
        for p in candidatos:
            c = base.normal(p['nombre'])
            if c.split()[0][:3] != cb.split()[0][:3]:
                continue
            if abs(p['v'] - b['v']) > 3 or abs(p['d'] - b['d']) > 2:
                if not (p.get('amateur') and b['liga'] in ('AFL', 'WOW')):
                    continue
            if p['destino'] not in (b['liga'], 'AFL', 'WOW') and b['liga'] not in ('AFL', 'WOW'):
                continue
            r = difflib.SequenceMatcher(None, cb, c).ratio()
            if r > nota:
                mejor, nota = p['nombre'], r
        salida.append(dict(fuente='base', nombre=b['nombre'], apodo=b['apodo'], pais='', edad=b['edad'],
                           destino=b['liga'], v=b['v'], d=b['d'], e=b['e'], ko=b['ko'], sub=b['sub'],
                           ko_rec='', sub_rec='', am_v='', am_d='', puntos='', ultima='', promotora='',
                           amateur='', url='', accion='renombrar?' if nota >= 0.8 else 'sin_fuente',
                           base_nombre=b['nombre'], base_liga=b['liga'], base_peso=b['peso'],
                           base_record=f"{b['v']}-{b['d']}-{b['e']}", parecido=f'{mejor} ({nota:.2f})' if mejor else ''))

    campos = ['accion', 'fuente', 'nombre', 'base_nombre', 'pais', 'edad', 'base_liga', 'destino', 'base_peso',
              'base_record', 'v', 'd', 'e', 'ko', 'sub', 'ko_rec', 'sub_rec', 'am_v', 'am_d', 'amateur', 'puntos',
              'ultima', 'promotora', 'apodo', 'url', 'parecido']
    with open(os.path.join(carpeta, 'plan.tsv'), 'w', encoding='utf-8', newline='') as o:
        w = csv.DictWriter(o, campos, delimiter='\t', extrasaction='ignore')
        w.writeheader()
        for s in salida:
            w.writerow(s)
    from collections import Counter
    print(Counter((s['accion'], s['fuente']) for s in salida))


if __name__ == '__main__':
    main()
