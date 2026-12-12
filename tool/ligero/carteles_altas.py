"""Quien pelea en las promotoras del juego y no está en la base. El jugador:
"que haya el máximo de peleadores posibles en todas las compañías".

Fight Matrix solo trae a los que tienen ranking, y la búsqueda de Sherdog sale
de sus nombres: un debutante de Naiza, de JCK o de Octagon no salía en
ninguna parte. Aquí se leen los carteles de cada promotora desde 2025
(sherdog.py eventos + carteles) y entra quien falta.

Uso:
    python tool/ligero/carteles_altas.py mujeres CARTELES.tsv CONOCIDAS.txt FM_FICHAS_GLOB SALIDA.txt
        Las mujeres de los carteles. Sherdog no dice el sexo y mujeres.py
        mira los nombres de pila, que no reconoce si son japoneses o chinos
        (DEEP Jewels, JCK). Tampoco sirven los grupos de rivales enteros: un
        cartel mal emparejado une a hombres y mujeres, y Lucia Szabova acababa
        en un grupo de 5.535. Se vota por rival directo, en varias rondas: es
        mujer quien tiene nombre de mujer, peleó en el peso átomo o es una
        mujer ya conocida, y quien tiene más rivales mujeres que hombres
        conocidos (de la base o de las listas de Fight Matrix, que son de
        hombres).
    python tool/ligero/carteles_altas.py candidatos CARTELES.tsv MUJERES.txt URLS.txt
        Las fichas de Sherdog que hay que bajar: quien aparece en un cartel y no
        está en la base (ni con el nombre al revés) ni es mujer (mujeres.py).
    python tool/ligero/carteles_altas.py decidir CARTELES.tsv FICHAS.tsv MUJERES.txt DECISIONES.tsv
        Las altas para revision.py: profesionales con pelea desde 2025 (los
        amateurs, solo en la AFL), en el peso de su ficha (o del cartel, si la
        ficha no lo dice) y en la liga del juego de su última pelea.
"""
import csv
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import base  # noqa: E402
import cruzar  # noqa: E402

DESDE = '2025-01-01'
# Clase de Sherdog → clave de base.PESOS. El juego no tiene paja ni superpesado.
CLASES = {}
for clave, p in base.PESOS.items():
    CLASES[p['sherdog']] = clave
    for t in p.get('tambien', ()):
        CLASES[t] = clave


def apariciones(carteles):
    """Por ficha: su última aparición en un cartel (fecha, etiqueta, peso, nombre)."""
    ultima = {}
    for r in csv.DictReader(open(carteles, encoding='utf-8'), delimiter='\t'):
        tag = cruzar.etiqueta(r['nombre_evento']) or cruzar.etiqueta(r['org'].replace('-', ' '))
        for lado in ('a', 'b'):
            url, nombre = r[f'{lado}_url'], r[f'{lado}_nombre']
            if url and (url not in ultima or r['fecha'] > ultima[url][0]):
                ultima[url] = (r['fecha'], tag, r['peso'], nombre)
    return ultima


def mujeres_de_carteles(carteles, conocidas, fm_glob, salida):
    import glob
    from collections import defaultdict
    import mujeres as m
    muj = {l.strip() for l in open(conocidas, encoding='utf-8') if l.strip()}
    hombres = set()
    filas, _ = base.leer()
    hombres |= {base.normal(f['nombre']) for f in filas}
    for ruta in glob.glob(fm_glob):
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            if r.get('nombre'):
                hombres.add(base.normal(r['nombre']))
    rivales, nombre, atomo = defaultdict(set), {}, set()
    for r in csv.DictReader(open(carteles, encoding='utf-8'), delimiter='\t'):
        a, b = r['a_url'], r['b_url']
        if not (a and b):
            continue
        rivales[a].add(b)
        rivales[b].add(a)
        nombre[a], nombre[b] = r['a_nombre'], r['b_nombre']
        libras = ''.join(c for c in r['peso'] if c.isdigit())
        if r['peso'] == 'Atomweight' or (libras and int(libras) <= 112):
            atomo |= {a, b}
    hombre = {u for u in rivales if base.normal(nombre[u]) in hombres and u not in muj}
    mujer = {u for u in rivales if u not in hombre and (
        u in muj or u in atomo or (base.normal(nombre[u]).split() or [''])[0] in m.FEMENINOS)}
    for _ in range(4):
        nuevas = set()
        for u in rivales:
            if u in mujer or u in hombre:
                continue
            f = sum(1 for v in rivales[u] if v in mujer)
            h = sum(1 for v in rivales[u] if v in hombre)
            if f > h:
                nuevas.add(u)
        if not nuevas:
            break
        mujer |= nuevas
    open(salida, 'w', encoding='utf-8').write('\n'.join(sorted(mujer | muj)) + '\n')
    print(len(mujer), 'mujeres en los carteles;', len(hombre), 'hombres conocidos')


def en_base():
    filas, _ = base.leer()
    # Un nombre que ya es un nombre cambiado de antes (tool/nombres/nombres_abril.dart)
    # tampoco puede entrar: una partida guardada lo llevaría al real. Pasó con
    # "Alimardan Abdykarov", que la base guarda como Alimardan Abdykaarov.
    import re
    antiguos = re.findall(r'^  "([^"]*)": ', open('tool/nombres/nombres_abril.dart', encoding='utf-8').read(), re.M)
    return ({base.normal(f['nombre']) for f in filas} | {base.normal(n) for n in antiguos},
            {tuple(sorted(base.normal(f['nombre']).split())) for f in filas})


def candidatos(carteles, mujeres, salida):
    muj = {l.strip() for l in open(mujeres, encoding='utf-8') if l.strip()}
    nombres, ordenados = en_base()
    fuera = {'base': 0, 'mujer': 0}
    urls = []
    for url, (fecha, tag, peso, nombre) in apariciones(carteles).items():
        n = base.normal(nombre)
        if n in nombres or tuple(sorted(n.split())) in ordenados:
            fuera['base'] += 1
        elif url in muj:
            fuera['mujer'] += 1
        else:
            urls.append(url)
    open(salida, 'w', encoding='utf-8').write('\n'.join(urls) + '\n')
    print(len(urls), 'fichas a bajar;', fuera)


def decidir(carteles, fichas, mujeres, salida):
    muj = {l.strip() for l in open(mujeres, encoding='utf-8') if l.strip()}
    ultima = apariciones(carteles)
    nombres, ordenados = en_base()
    vistos = set()
    cuenta = {}
    with open(salida, 'w', encoding='utf-8') as o:
        o.write('accion\tnombre\tliga\tpeso\tnota\n')
        for f in csv.DictReader(open(fichas, encoding='utf-8'), delimiter='\t'):
            n = base.normal(f['nombre'])
            if (not f.get('url') or f['url'] in muj or n in vistos or n in nombres
                    or tuple(sorted(n.split())) in ordenados):
                continue
            fecha, tag, peso_cartel, _ = ultima.get(f['url'], ('', None, '', ''))
            pro = int(f['pro_peleas'] or 0) > 0
            # Un profesional sin victorias ni derrotas (solo un empate o combates
            # sin resultado) no tiene récord que poner: fuera.
            if pro and int(f['v'] or 0) + int(f['d'] or 0) == 0:
                cuenta['sin_record'] = cuenta.get('sin_record', 0) + 1
                continue
            if pro and (f['pro_ultima_fecha'] or '') < DESDE:
                cuenta['inactivo'] = cuenta.get('inactivo', 0) + 1
                continue
            if not pro and (tag != 'AFL' or (f['am_ultima_fecha'] or '') < DESDE):
                cuenta['amateur'] = cuenta.get('amateur', 0) + 1
                continue
            peso = CLASES.get(f['clase']) or CLASES.get(peso_cartel)
            if not peso:
                cuenta['sin_peso'] = cuenta.get('sin_peso', 0) + 1
                continue
            # La liga: la de su última pelea profesional si está en el juego; si
            # no, la del cartel donde sale.
            liga = (cruzar.etiqueta(f['pro_ultimo_evento']) if pro else None) or tag
            if liga in (None, 'UFA', 'DWCS'):
                # La UFC y la Contender las trae Fight Matrix; quien sale aquí
                # con ellas es que viene de una pelea suelta.
                liga = tag if tag not in (None, 'UFA', 'DWCS') else None
            if not liga:
                cuenta['sin_liga'] = cuenta.get('sin_liga', 0) + 1
                continue
            vistos.add(n)
            cuenta[liga] = cuenta.get(liga, 0) + 1
            record = f"{f['v']}-{f['d']}-{f['e']}" if pro else 'amateur'
            o.write(f"alta\t{f['nombre']}\t{liga}\t{peso}\tCarteles de 2025-26: {record}, "
                    f"{(f['pro_ultimo_evento'] if pro else f['am_ultimo_evento'])[:60]}\n")
    print(dict(sorted(cuenta.items(), key=lambda x: -x[1])))


if __name__ == '__main__':
    orden = sys.argv[1]
    if orden == 'mujeres':
        mujeres_de_carteles(*sys.argv[2:6])
    elif orden == 'candidatos':
        candidatos(*sys.argv[2:5])
    elif orden == 'decidir':
        decidir(*sys.argv[2:6])
