"""Las listas de en medio de una pasada: lo que hay que buscar en Sherdog, las
fichas que hay que bajar y los de la base sin fuente.

Uso:
    python tool/ligero/listas.py buscar CARPETA
        De plan.tsv, los de Fight Matrix que entran o cambian (nuevo,
        actualizar, cambiar_peso, mover): buscar_fm.tsv (nombre y récord) y
        buscar_parte_00..02, para sherdog.py buscar en tres trozos a la vez.
    python tool/ligero/listas.py urls CARPETA
        De buscar_*_out.tsv, las fichas que no están ya en fichas_*.tsv:
        urls_00..02.txt, para sherdog.py fichas en tres trozos.
    python tool/ligero/listas.py sin_fuente CARPETA
        De plan.tsv, los de la base sin fuente: sin_fuente.txt, para rastro.py.

Escrito para el mosca, el gallo, el semipesado y el pesado (noviembre de
2026): en el ligero, el pluma, el wélter y el medio estas listas se hicieron
a mano, igual.
"""
import csv
import glob
import os
import sys

ENTRAN = {'nuevo', 'actualizar', 'cambiar_peso', 'mover'}


def _plan(carpeta):
    return list(csv.DictReader(open(os.path.join(carpeta, 'plan.tsv'), encoding='utf-8'), delimiter='\t'))


def _trozos(lista, n=3):
    t = (len(lista) + n - 1) // n
    return [lista[i * t:(i + 1) * t] for i in range(n)]


def buscar(carpeta):
    fm = {r['nombre']: r for r in csv.DictReader(open(os.path.join(carpeta, 'fm_fichas.tsv'), encoding='utf-8'),
                                                delimiter='\t')}
    nombres = [r['nombre'] for r in _plan(carpeta) if r['accion'] in ENTRAN and r['nombre'] in fm]
    nombres = list(dict.fromkeys(nombres))
    filas = [f"{n}\t{fm[n]['record']}" for n in nombres]
    open(os.path.join(carpeta, 'buscar_fm.tsv'), 'w', encoding='utf-8').write('\n'.join(filas) + '\n')
    for i, t in enumerate(_trozos(filas)):
        open(os.path.join(carpeta, f'buscar_parte_{i:02d}'), 'w', encoding='utf-8').write('\n'.join(t) + '\n')
    print(len(filas), 'a buscar')


def urls(carpeta):
    ya = set()
    for ruta in glob.glob(os.path.join(carpeta, 'fichas_*.tsv')):
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            ya.add(r.get('url', ''))
    us = []
    for ruta in sorted(glob.glob(os.path.join(carpeta, 'buscar_*_out.tsv'))):
        for l in open(ruta, encoding='utf-8'):
            p = l.rstrip('\n').split('\t')
            if len(p) > 1 and p[1] and p[1] not in ya:
                us.append(p[1])
    us = list(dict.fromkeys(us))
    for i, t in enumerate(_trozos(us)):
        open(os.path.join(carpeta, f'urls_{i:02d}.txt'), 'w', encoding='utf-8').write('\n'.join(t) + '\n')
    print(len(us), 'fichas a bajar')


def sin_fuente(carpeta):
    ns = [r['nombre'] for r in _plan(carpeta) if r['accion'] == 'sin_fuente']
    open(os.path.join(carpeta, 'sin_fuente.txt'), 'w', encoding='utf-8').write('\n'.join(ns) + '\n')
    print(len(ns), 'sin fuente')


if __name__ == '__main__':
    {'buscar': buscar, 'urls': urls, 'sin_fuente': sin_fuente}[sys.argv[1]](sys.argv[2])
