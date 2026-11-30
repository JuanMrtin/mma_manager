"""La misma persona dos veces en la base, con el nombre en otro orden.

Los nombres coreanos y chinos llegan unas veces con el apellido delante ("Tang
Kai", "Kim Kyung-pyo") y otras detrás ("Kai Tang", "Kyung Pyo Kim"), y
base.normal() no los junta. Este guion enseña las parejas con las mismas
palabras en distinto orden y aplica las decisiones de DECISIONES: borra el
repetido, al que se queda le pone el récord del otro si es el que está al día,
cierra los huecos de los rankings y escribe RENOMBRES.tsv (repetido → el que
se queda) para nombres_partidas.py.

Uso:
    python tool/ligero/duplicados.py RENOMBRES.tsv [--escribir]
"""
import os
import re
import sys
from collections import defaultdict

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import aplicar  # noqa: E402
import base  # noqa: E402

# (se borra, se queda, récord del que se borra al que se queda)
DECISIONES = [
    # El campeón del ligero de la ONE, dos veces.
    ('Kai Tang', 'Tang Kai', False),
    # Fight Matrix lo tiene en el ligero de Black Combat; la base, además, en
    # el pluma de la ONE.
    ('Oh Ho Taek', 'Ho Taek Oh', False),
    # El de Rizin con su puesto en el ranking; el récord al día (15-6) es el
    # de Fight Matrix.
    ('Kyung Pyo Kim', 'Kim Kyung-pyo', True),
    # Del Road to UFC; en el pluma estaba con otro récord y otra edad.
    ('Hayisaer Maheshat', 'Maheshate Hayisaer', False),
    # El excampeón del ligero de la ONE (170 libras): la base lo tenía como "Ok
    # Rae Yoon" y la pasada del wélter lo metió otra vez como en Fight Matrix.
    # Se queda el de la base, con su puesto.
    ('Rae Yoon Ok', 'Ok Rae Yoon', False),
    # El medio de la UFC ("The Iron Turtle", 19-7); la base lo tenía además en
    # el semipesado de Road FC con un récord viejo.
    ('Park Jun-yong', 'Jun Yong Park', False),
]


def main():
    salida = sys.argv[1]
    escribir = '--escribir' in sys.argv
    os.chdir(os.path.join(AQUI, '..', '..'))
    filas, lineas = base.leer()
    grupos = defaultdict(list)
    for f in filas:
        grupos[tuple(sorted(base.normal(f['nombre']).split()))].append(f)
    for fs in grupos.values():
        if len(fs) > 1:
            print('pareja:', ' / '.join(f"{f['nombre']} ({f['peso']}, {f['liga']}, {f['v']}-{f['d']})" for f in fs))
    por_nombre = {f['nombre']: f for f in filas}
    hechas = []
    for borra, queda, record in DECISIONES:
        if borra not in por_nombre or queda not in por_nombre:
            print('ya no están los dos:', borra, queda)
            continue
        b, q = por_nombre[borra], por_nombre[queda]
        if record:
            l = lineas[q['linea']]
            for campo in ('wins', 'losses', 'draws', 'kos', 'subs'):
                valor = {'wins': b['v'], 'losses': b['d'], 'draws': b['e'], 'kos': b['ko'], 'subs': b['sub']}[campo]
                l = aplicar.poner(l, campo, valor)
            lineas[q['linea']] = l
        lineas[b['linea']] = None
        hechas.append((borra, queda))
    print(len(hechas), 'repetidos fuera')
    if escribir:
        open(base.RUTA, 'w', encoding='utf-8', newline='').write('\n'.join(l for l in lineas if l is not None))
        aplicar.huecos()
        with open(salida, 'w', encoding='utf-8') as o:
            for a, b_ in hechas:
                o.write(f'{a}\t{b_}\n')


if __name__ == '__main__':
    main()
