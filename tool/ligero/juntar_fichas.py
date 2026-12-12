"""Junta las fichas de Sherdog del circuito español en un solo archivo y le
pone peso a quien Sherdog no se lo da (casi todos amateurs): el de sus
combates en los carteles, el más repetido. Un peso pactado ("150lb
Catchweight") cuenta para el peso de base.PESOS cuyo margen lo contiene.

Uso:
    python tool/ligero/juntar_fichas.py SALIDA.tsv --carteles C1.tsv C2.tsv --fichas F1.tsv F2.tsv...
"""
import csv
import re
import sys
from collections import Counter, defaultdict

import base


def clase_del_combate(peso):
    for p in base.PESOS.values():
        if peso == p['sherdog'] or peso in p.get('tambien', ()):
            return p['sherdog']
    m = re.match(r'(\d+)\s*lb', peso or '')
    if m:
        libras = int(m.group(1))
        for p in base.PESOS.values():
            if p['pactado'][0] <= libras <= p['pactado'][1]:
                return p['sherdog']
    return None


def main():
    salida = sys.argv[1]
    i, j = sys.argv.index('--carteles'), sys.argv.index('--fichas')
    carteles, fichas = sys.argv[i + 1:j], sys.argv[j + 1:]
    pesos = defaultdict(Counter)
    for ruta in carteles:
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            c = clase_del_combate(r['peso'])
            if c:
                for k in ('a_url', 'b_url'):
                    if r[k]:
                        pesos[r[k]][c] += 1
    filas, vistos, deducidas = [], set(), 0
    for ruta in fichas:
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            if r['url'] in vistos:
                continue
            vistos.add(r['url'])
            if not r['clase'] and pesos.get(r['url']):
                r['clase'] = pesos[r['url']].most_common(1)[0][0]
                deducidas += 1
            filas.append(r)
    w = csv.DictWriter(open(salida, 'w', encoding='utf-8', newline=''), list(filas[0].keys()), delimiter='\t')
    w.writeheader()
    w.writerows(filas)
    print(len(filas), 'fichas;', deducidas, 'con el peso de sus combates')


if __name__ == '__main__':
    main()
