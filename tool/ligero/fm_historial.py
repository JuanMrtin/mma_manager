"""Historial de peleas de Fight Matrix de quien se queda fuera del plan: los
extranjeros cuya última promotora no está en el juego. Con él, cruzar.py los
lleva a la última liga del juego que han pisado.

Uso:
    python tool/ligero/fm_historial.py CARPETA [PLAN]

Lee CARPETA/plan.tsv, o PLAN (las filas "fuera" de Fight Matrix), y escribe
CARPETA/fm_historial.tsv: nombre, fecha (AAAA-MM-DD) y evento, una pelea por
línea. Fight Matrix tarda unos 20 segundos en servir cada ficha: se leen seis a
la vez (menos de una petición cada tres segundos), de más a menos puntos. Si la
salida ya existe, sigue donde se quedó.
"""
import csv
import os
import re
import sys
import threading
import time
from concurrent.futures import ThreadPoolExecutor

import fm_fichas

MESES = {m: i for i, m in enumerate(['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August',
                                     'September', 'October', 'November', 'December'], 1)}
FILA = re.compile(r'\| ([^|]+?) \| (?:Monday|Tuesday|Wednesday|Thursday|Friday|Saturday|Sunday), '
                  r'(\w+) (\d+)(?:st|nd|rd|th) (\d{4}) \|')


def peleas(t):
    """(fecha, evento) de cada pelea de la ficha, de la más reciente a la más antigua."""
    return [(f'{a}-{MESES[m]:02d}-{int(d):02d}', ev.strip()) for ev, m, d, a in FILA.findall(t) if m in MESES]


def main():
    carpeta = sys.argv[1]
    plan_ruta = sys.argv[2] if len(sys.argv) > 2 else os.path.join(carpeta, 'plan.tsv')
    salida = os.path.join(carpeta, 'fm_historial.tsv')
    hechos = set()
    if os.path.exists(salida):
        with open(salida, encoding='utf-8') as f:
            hechos = {l.split('\t')[0] for l in f}
    plan = csv.DictReader(open(plan_ruta, encoding='utf-8'), delimiter='\t')
    pendientes = [r for r in plan if r['accion'] == 'fuera' and r['fuente'] == 'fm' and r['nombre'] not in hechos]
    pendientes.sort(key=lambda r: -int(r['puntos'] or 0))
    print(len(pendientes), 'pendientes', flush=True)
    cerrojo = threading.Lock()

    def leer(r):
        try:
            t = fm_fichas.texto(r['url'])
        except Exception as e:  # una ficha caída no para la lectura
            print('fallo', r['nombre'], e, flush=True)
            time.sleep(5)
            return
        filas = peleas(t) or [('', '')]
        with cerrojo:
            for fecha, ev in filas:
                o.write(f"{r['nombre']}\t{fecha}\t{ev}\n")
            o.flush()
        time.sleep(1)

    with open(salida, 'a', encoding='utf-8') as o, ThreadPoolExecutor(6) as hilos:
        list(hilos.map(leer, pendientes))
    print('hecho', flush=True)


if __name__ == '__main__':
    main()
