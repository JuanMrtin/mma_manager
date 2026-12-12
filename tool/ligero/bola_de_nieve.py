"""Una vuelta más al circuito español: los eventos en España desde DESDE que
salen en los historiales de los españoles y aún no se han leído, y los demás
eventos de esas promotoras. Escribe sus carteles y las fichas que faltan.

Uso:
    python tool/ligero/bola_de_nieve.py CACHE FICHAS.tsv MUJERES.txt DESDE CARTELES_NUEVOS.tsv URLS_NUEVAS.txt \
        CARTELES_LEIDOS.tsv...

Lee tres páginas a la vez: Sherdog tarda unos 20 segundos en servir cada una.
"""
import csv
import re
import sys
from concurrent.futures import ThreadPoolExecutor

import sherdog

MENU = {'/organizations/Ultimate-Fighting-Championship-UFC-2', '/organizations/Professional-Fighters-League-12241'}


def en_espana(h):
    m = re.search(r'<span itemprop="location">([^<]*)</span>', h)
    return bool(m) and m.group(1).strip().endswith('Spain')


def fecha(h):
    m = re.search(r'itemprop="startDate" content="(\d{4}-\d\d-\d\d)', h)
    return m.group(1) if m else ''


def organizacion(h):
    return next((o for o in re.findall(r'href="(/organizations/[^"]+)"', h) if o not in MENU), None)


def main():
    cache, fichas, mujeres, desde, salida_carteles, salida_urls = sys.argv[1:7]
    leidos = sys.argv[7:]
    conocidos, peleadores = set(), set()
    for ruta in leidos:
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            conocidos.add(r['evento'])
    con_ficha = {r['url'] for r in csv.DictReader(open(fichas, encoding='utf-8'), delimiter='\t')}
    ellas = {l.strip() for l in open(mujeres, encoding='utf-8')}
    espanoles = [r['url'] for r in csv.DictReader(open(fichas, encoding='utf-8'), delimiter='\t')
                 if r['pais'] == 'Spain' and r['url'] not in ellas]
    hilos = ThreadPoolExecutor(3)

    def paginas(urls):
        return dict(zip(urls, hilos.map(lambda u: sherdog.bajar(cache, u), urls)))

    # Solo las peleas desde DESDE, y no las de las grandes de fuera: sus
    # españoles ya están, y leer cada evento cuesta 20 segundos.
    fuera = re.compile(r'^(IMMAF|CW |Cage Warriors|PFL|Professional Fighters|Brave|Oktagon|LFA|UFC|One Champ|'
                       r'UAE Warriors|Bellator|Combate Global|FNC|Fight Nation|Hexagone|HXMMA|KSW|ACA|Rizin)')
    fila = re.compile(r'href="(/events/[^"]+)"><span itemprop="award">([^<]*)</span></a><br\s*/?>'
                      r'<span class="sub_line">\w{3} / \d\d / (\d{4})</span>')
    candidatos = set()
    for u, h in paginas(espanoles).items():
        for ev, nombre_ev, ano in fila.findall(h):
            if ano >= desde[:4] and not fuera.match(nombre_ev) and sherdog.BASE + ev not in conocidos:
                candidatos.add(sherdog.BASE + ev)
    print(len(candidatos), 'eventos de los historiales sin leer', flush=True)
    eventos, orgs = {}, set()
    for u, h in paginas(sorted(candidatos)).items():
        if fecha(h) >= desde and en_espana(h):
            org = organizacion(h)
            eventos[u] = org.split('/')[-1] if org else ''
            if org:
                orgs.add(sherdog.BASE + org)
    print(len(eventos), 'en España desde', desde, '; promotoras:', len(orgs), flush=True)
    de_orgs = set()
    for org, h in paginas(sorted(orgs)).items():
        for ev in dict.fromkeys(re.findall(r'href="(/events/[^"]+)"', h)):
            if sherdog.BASE + ev not in conocidos and sherdog.BASE + ev not in eventos:
                de_orgs.add((org.split('/')[-1], sherdog.BASE + ev))
    for (org, u), h in zip(sorted(de_orgs), hilos.map(lambda x: sherdog.bajar(cache, x[1]), sorted(de_orgs))):
        if fecha(h) >= desde and en_espana(h):
            eventos[u] = org
    print(len(eventos), 'eventos en total', flush=True)
    lista = salida_carteles + '.eventos'
    with open(lista, 'w', encoding='utf-8') as o:
        for u, org in sorted(eventos.items()):
            o.write(f'{org}\t{u}\n')
    sherdog.carteles(cache, lista, salida_carteles, desde)
    for r in csv.DictReader(open(salida_carteles, encoding='utf-8'), delimiter='\t'):
        for k in ('a_url', 'b_url'):
            if r[k] and r[k] not in con_ficha:
                peleadores.add(r[k])
    open(salida_urls, 'w', encoding='utf-8').write('\n'.join(sorted(peleadores)) + '\n')
    print(len(peleadores), 'peleadores sin ficha')


if __name__ == '__main__':
    main()
