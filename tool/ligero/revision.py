"""Aplica a la base las decisiones de una revisión de pesos ya peinados.

Uso:
    python tool/ligero/revision.py DECISIONES.tsv FICHAS.tsv... [--escribir]

DECISIONES.tsv (con cabecera) tiene: accion, nombre, liga, peso, nota.
  - alta: entra con su ficha de Sherdog (FICHAS), en LIGA y PESO (clave de
    base.PESOS). Un 0-0 entra como amateur en la AFL.
  - peso: pasa a PESO, sin ranking (si era campeón, deja el cinturón: lo
    recoge el mejor al cerrar los huecos).
  - record: récord, KO y sumisiones de su ficha de hoy.
  - borrar: fuera de la base (retirado hace años).
  - rehacer: con su nombre había otra cosa (un récord inventado de otra liga):
    fuera, y entra el real con su ficha, como una alta.
Al final cierra los huecos de los rankings (aplicar.huecos). Sin --escribir
solo cuenta lo que haría.
"""
import csv
import os
import re
import sys
from collections import Counter

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import aplicar  # noqa: E402
import base  # noqa: E402
import cruzar  # noqa: E402
import generar  # noqa: E402


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    escribir = '--escribir' in sys.argv
    decisiones = list(csv.DictReader(open(args[0], encoding='utf-8'), delimiter='\t'))
    fichas = {}
    for ruta in args[1:]:
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            fichas[base.normal(r['nombre'])] = r
    os.chdir(os.path.join(AQUI, '..', '..'))
    filas, lineas = base.leer()
    por_nombre = {base.normal(f['nombre']): f for f in filas}
    nuevas = {}
    altas = []
    cuenta = Counter()

    for d in decisiones:
        clave = base.normal(d['nombre'])
        b = por_nombre.get(clave)
        f = fichas.get(clave)
        accion = d['accion']
        if accion == 'rehacer':
            # Con su nombre había otra cosa en la base (un récord inventado de
            # otra liga): fuera, y entra el real con su ficha.
            assert b, d['nombre']
            nuevas[b['linea']] = None
            cuenta['rehacer'] += 1
        if accion in ('alta', 'rehacer'):
            if b and accion == 'alta':
                print('ya está:', d['nombre'])
                continue
            assert f, d['nombre']
            clase = base.PESOS[d['peso']]['clase']
            amateur = f['pro_peleas'] in ('0', '')
            v, dd, e = (0, 0, 0) if amateur else (int(f['v']), int(f['d']), int(f['e']))
            liga = 'AFL' if amateur else d['liga']
            edad = cruzar.edad(f['nacimiento']) or (19 + generar.semilla(d['nombre']) % 8 if amateur
                                                     else 24 + generar.semilla(d['nombre']) % 9)
            ko, sub = (0, 0) if amateur else (min(int(f['ko']), v), min(int(f['sub']), max(0, v - int(f['ko']))))
            kr, sr = (0, 0) if amateur else (int(f['ko_rec']), int(f['sub_rec']))
            n = generar.nivel(liga, edad, v, dd, None, int(f['am_v'] or 0), int(f['am_d'] or 0))
            attrs = generar.atributos(d['nombre'], n, v, ko, sub, dd, kr, sr)
            altas.append((liga, clase, generar.linea(d['nombre'], f.get('apodo', '') or '', edad, liga, attrs, 99,
                                                     v, dd, e, ko, sub, peso=clase)))
            if accion == 'alta':
                cuenta['alta'] += 1
            continue
        if not b:
            print('no está en la base:', d['nombre'])
            continue
        l = nuevas.get(b['linea'], lineas[b['linea']])
        if accion == 'peso':
            clase = base.PESOS[d['peso']]['clase']
            l = l.replace(f'weightClass: "{b["peso"]}"', f'weightClass: "{clase}"', 1)
            l = re.sub(r'\.\.rank=\d+', '..rank=99', l)
            nuevas[b['linea']] = l
        elif accion == 'record':
            assert f, d['nombre']
            v, dd, e = int(f['v']), int(f['d']), int(f['e'])
            ko, sub = min(int(f['ko']), v), min(int(f['sub']), max(0, v - int(f['ko'])))
            for campo, valor in (('wins', v), ('losses', dd), ('draws', e), ('kos', ko), ('subs', sub)):
                l = aplicar.poner(l, campo, valor)
            nuevas[b['linea']] = l
        elif accion == 'borrar':
            nuevas[b['linea']] = None
        cuenta[accion] += 1

    texto = [nuevas.get(i, l) for i, l in enumerate(lineas)]
    texto = [l for l in texto if l is not None]
    if altas:
        fin = max(i for i, l in enumerate(texto) if l.strip() == '];')
        bloque = ['', '    // ========================================================================',
                  '    // REVISIÓN DE LIGERO, PLUMA Y WÉLTER (noviembre de 2026)',
                  '    // Los que pelean en las veladas recientes del circuito español (la AFL,',
                  '    // WOW y el "Spanish Showcase" de Cage Warriors) y aún no estaban.',
                  '    // ========================================================================']
        for liga, clase in sorted({(a, c) for a, c, _ in altas}):
            bloque.append(f'    // --- {liga}: {clase} ---')
            bloque += [x for a, c, x in altas if (a, c) == (liga, clase)]
        texto[fin:fin] = bloque
    print(dict(cuenta))
    if escribir:
        open(base.RUTA, 'w', encoding='utf-8', newline='').write('\n'.join(texto))
        aplicar.huecos()


if __name__ == '__main__':
    main()
