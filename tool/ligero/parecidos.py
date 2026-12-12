"""¿La misma persona escrita de otra forma? Compara los de la base sin fuente
con las altas del plan (Fight Matrix o Sherdog) del mismo peso, más a lo ancho
que cruzar.py: sin espacios ni guiones ("Sumudaerji" / "Su Mudaerji"), con una
letra de más o de menos ("Assu" / "Asu") o con el apellido igual y el récord
casi igual.

Uso:
    python tool/ligero/parecidos.py CARPETA

Solo enseña las parejas, para decidir a mano en manual_<peso>.tsv (renombrar
el de la base al nombre real y no dar el alta). cruzar.py exige las tres
primeras letras del nombre iguales y se le escapaban.
"""
import csv
import difflib
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import base  # noqa: E402

ALTAS = {'nuevo', 'cambiar_peso', 'mover'}


def junto(n):
    return base.normal(n).replace(' ', '').replace('-', '')


def main():
    carpeta = sys.argv[1]
    plan = list(csv.DictReader(open(os.path.join(carpeta, 'plan.tsv'), encoding='utf-8'), delimiter='\t'))
    sin = [p for p in plan if p['accion'] in ('sin_fuente', 'renombrar?')]
    altas = [p for p in plan if p['accion'] in ALTAS]
    for b in sin:
        jb = junto(b['nombre'])
        ab = base.normal(b['nombre']).split()[-1]
        bv, bd = int(b['v'] or 0), int(b['d'] or 0)
        mejores = []
        for p in altas:
            jp = junto(p['nombre'])
            r = difflib.SequenceMatcher(None, jb, jp).ratio()
            v, d = int(p['v'] or 0), int(p['d'] or 0)
            cerca = abs(v - bv) <= 3 and abs(d - bd) <= 2
            apellido = base.normal(p['nombre']).split()[-1] == ab
            if (r >= 0.85) or (cerca and (r >= 0.7 or apellido)):
                mejores.append((r, p))
        for r, p in sorted(mejores, key=lambda x: -x[0])[:2]:
            print(f"{b['nombre']} ({b['base_liga']} {b['base_record']})  ~  {p['nombre']} "
                  f"({p['accion']} {p['destino']} {p['v']}-{p['d']}-{p['e']}, {p['fuente']})  {r:.2f}")


if __name__ == '__main__':
    main()
