"""Quita de la base a las mujeres del circuito español (mujeres.py): el juego
es de hombres. Entraron amateurs de la AFL en las pasadas del ligero y el
pluma, antes de que hubiera filtro, y alguna más cuyo grupo de rivales tenía
nombres que la lista no conocía.

Uso:
    python tool/ligero/quitar_mujeres.py MUJERES.txt FICHAS.tsv [--escribir]
"""
import csv
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import aplicar  # noqa: E402
import base  # noqa: E402


def main():
    mujeres, fichas = sys.argv[1], sys.argv[2]
    ellas = {l.strip() for l in open(mujeres, encoding='utf-8') if l.strip()}
    nombres = {base.normal(r['nombre']) for r in csv.DictReader(open(fichas, encoding='utf-8'), delimiter='\t')
               if r['url'] in ellas}
    os.chdir(os.path.join(AQUI, '..', '..'))
    filas, lineas = base.leer()
    fuera = [f for f in filas if base.normal(f['nombre']) in nombres]
    for f in fuera:
        print(f"{f['nombre']} ({f['peso']}, {f['liga']})")
        lineas[f['linea']] = None
    print(len(fuera), 'mujeres fuera')
    if '--escribir' in sys.argv:
        open(base.RUTA, 'w', encoding='utf-8', newline='').write('\n'.join(l for l in lineas if l is not None))
        aplicar.huecos()


if __name__ == '__main__':
    main()
