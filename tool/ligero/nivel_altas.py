"""Las altas de los carteles (carteles_altas.py), en la escala de su liga.

Quien entra solo con su ficha de Sherdog, sin puntos de Fight Matrix, recibe
el nivel de un peleador de circuito, 56-64 (generar.nivel). Para un debutante
de una promotora regional vale; para el que pelea en la ACA, Cage Warriors o
la LFA, no: Fight Matrix aún no lo puntúa porque ha peleado poco, no porque
sea de circuito. Entraron 60 plumas así en la ACA y su media cayó por debajo
de Oktagon (test/peso_pluma_test.dart, "la escala del ligero").

Aquí, por liga y peso, el grupo de altas se mueve entero (cada uno conserva su
forma y la distancia con los demás) hasta que su media queda DEBAJO puntos por
debajo de la media que tenía esa división antes de las altas. Solo se sube: si
ya estaban a ese nivel o por encima, no se tocan.

Uso:
    python tool/ligero/nivel_altas.py DECISIONES.tsv BASE_ANTES.dart [--escribir]
"""
import csv
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import aplicar  # noqa: E402
import base  # noqa: E402

DEBAJO = 3.0
OCHO = ['striking', 'grappling', 'submissions', 'takedownDefense', 'power', 'cardio', 'chin', 'fightIq']


def main():
    decisiones, antes = sys.argv[1], sys.argv[2]
    os.chdir(os.path.join(AQUI, '..', '..'))
    de = aplicar.liga_de_etiqueta()
    altas = {base.normal(r['nombre']) for r in csv.DictReader(open(decisiones, encoding='utf-8'), delimiter='\t')
             if r['accion'] == 'alta'}
    previas = {}
    filas_antes, _ = base.leer(antes)
    for f in filas_antes:
        if f['v'] + f['d'] > 0:
            previas.setdefault((de.get(f['liga'], f['liga']), f['peso']), []).append(f['nivel'])
    filas, lineas = base.leer()
    grupos = {}
    for f in filas:
        if base.normal(f['nombre']) in altas and f['v'] + f['d'] > 0:
            grupos.setdefault((de.get(f['liga'], f['liga']), f['peso']), []).append(f)
    movidos = 0
    for clave, fs in sorted(grupos.items()):
        if clave[0] in ('AFL', 'DWC') or not previas.get(clave):
            continue
        objetivo = sum(previas[clave]) / len(previas[clave]) - DEBAJO
        media = sum(f['nivel'] for f in fs) / len(fs)
        delta = objetivo - media
        if delta <= 0.5:
            continue
        for f in fs:
            l = lineas[f['linea']]
            for k in OCHO:
                v = max(35, min(99, round(f['attrs'][k] + delta)))
                l = re.sub(r'\b' + k + r': \d+', f'{k}: {v}', l, count=1)
            lineas[f['linea']] = l
        movidos += len(fs)
        print(f'{clave[0]:5} {clave[1][:12]:12} {len(fs):4} altas: {media:5.1f} -> {objetivo:5.1f} (+{delta:.1f})')
    print(movidos, 'altas en la escala de su liga')
    if '--escribir' in sys.argv:
        open(base.RUTA, 'w', encoding='utf-8', newline='').write('\n'.join(lineas))


if __name__ == '__main__':
    main()
