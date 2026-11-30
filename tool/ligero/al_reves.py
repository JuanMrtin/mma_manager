"""La misma persona dos veces con el nombre al revés: el orden coreano y chino
("Song Yadong" / "Yadong Song", "Kang Ji Won" / "Ji Won Kang"). cruzar.py
compara las tres primeras letras del nombre y no los ve; Sherdog y Fight Matrix
escriben cada uno a su manera.

Uso:
    python tool/ligero/al_reves.py [--escribir]

Una pareja es la misma persona si tiene las mismas palabras y el mismo récord.
Se queda la de la base de antes (la línea más arriba, con su historia en las
partidas) y fuera la otra; el nombre que sale va a tool/nombres/nombres_abril.dart
(nombres_partidas.py) para que una partida guardada lo encuentre. Con el
récord distinto solo se enseña: puede ser otra persona.
"""
import os
import sys
import tempfile

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import base  # noqa: E402


def main():
    os.chdir(os.path.join(AQUI, '..', '..'))
    filas, lineas = base.leer()
    grupos = {}
    for f in filas:
        grupos.setdefault(tuple(sorted(base.normal(f['nombre']).split())), []).append(f)
    fuera = {}
    for fs in grupos.values():
        nombres = {base.normal(f['nombre']) for f in fs}
        if len(fs) < 2 or len(nombres) < 2:
            continue
        fs.sort(key=lambda f: f['linea'])
        primero = fs[0]
        for f in fs[1:]:
            if (f['v'], f['d']) == (primero['v'], primero['d']) and base.normal(f['nombre']) != base.normal(primero['nombre']):
                fuera[f['linea']] = (f['nombre'], primero['nombre'])
                print(f"fuera {f['nombre']} ({f['peso'][:12]} {f['liga']} {f['v']}-{f['d']}) -> {primero['nombre']} "
                      f"({primero['peso'][:12]} {primero['liga']})")
            else:
                print(f"¿otra persona? {f['nombre']} ({f['peso'][:12]} {f['liga']} {f['v']}-{f['d']}) / "
                      f"{primero['nombre']} ({primero['peso'][:12]} {primero['liga']} {primero['v']}-{primero['d']})")
    print(len(fuera), 'fuera')
    if '--escribir' in sys.argv and fuera:
        open(base.RUTA, 'w', encoding='utf-8', newline='').write(
            '\n'.join(l for i, l in enumerate(lineas) if i not in fuera))
        ruta = os.path.join(tempfile.gettempdir(), 'al_reves_renombres.tsv')
        with open(ruta, 'w', encoding='utf-8') as o:
            for a, b in fuera.values():
                o.write(f'{a}\t{b}\n')
        print('renombres para nombres_partidas.py:', ruta)


if __name__ == '__main__':
    main()
