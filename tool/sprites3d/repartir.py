"""Reparte los clips entre los dos renders: lo rápido a 30 fps y lo lento a 15.

A 15 fps los golpes se ven a saltos (cada postura dura cuatro refrescos de la
pantalla). Los golpes, las reacciones, las caídas, levantarse y el derribo van
a 30, y recortados a lo que el juego llega a enseñar: un golpe, hasta medio
segundo después de su último impacto; una reacción, hasta 0,85 s después de
que empieza a moverse (una caída, entera). La guardia, las celebraciones y los
bailes, enteros a 15. Lo que la coreografía no usa no se renderiza.

    python tool/sprites3d/repartir.py tool/sprites3d/clips.txt \\
        assets/sprites3d/coreografia.json build/sprites3d

Deja clips_15.txt y clips_30.txt en la carpeta de salida, con el formato de
clips.txt, para render.py (con --paso 2 y --paso 1).
"""
import json
import math
import os
import sys

# Los clips que el juego pide por su nombre (lib/widgets/resumen_3d.dart):
# a 15, enteros.
LENTOS = ['Fighting Idle', 'Mma Guardia parado', 'Idle', 'Defeat', 'Victory', 'Taunt', 'Taunt (1)',
          'Dancing Running Man', 'Macarena Dance']
# A 30, enteros.
ENTEROS_30 = ['Getting Up']

# Margen tras el último golpe y tras empezar la reacción (el juego usa 0,4 s y
# 0,75 s como mucho: ver _Coreografo.golpe).
TRAS_GOLPE = 0.5
TRAS_REACCION = 0.85


def main():
    clips_txt, coreo, salida = sys.argv[1:4]
    C = json.load(open(coreo, encoding='utf-8'))
    clips, parejas = C['clips'], C['parejas']

    # Hasta dónde hace falta cada clip, en segundos.
    hasta = {}
    for p in parejas:
        g = clips[p['g']]
        ultimo = max(im['t'] for im in g['imp'])
        hasta[p['g']] = min(g['dur'], ultimo + TRAS_GOLPE)
        r = clips[p['r']]
        fin = r['dur'] if r['suelo'] is not None else min(r['dur'], p['desde'] + TRAS_REACCION)
        hasta[p['r']] = max(hasta.get(p['r'], 0), fin)
    for n in ENTEROS_30:
        hasta[n] = clips[n]['dur']

    lentos, rapidos = [], []
    vistos = set()
    for linea in open(clips_txt, encoding='utf-8'):
        l = linea.split('#')[0].strip()
        if not l:
            continue
        if l.startswith('='):
            # El derribo, entero y a 30; una llave de los dos juntos (la
            # palanca: lenta y larga), a 15.
            (lentos if 'juntos' in l.split('|')[-1] else rapidos).append(l)
            continue
        nombre = l.split('@')[0].strip()
        vistos.add(nombre)
        if nombre in LENTOS:
            lentos.append(l)
        elif nombre in hasta:
            # Del fotograma 1 al último que hace falta (a 30 fps, el clip
            # empieza en 0 s).
            ultimo = math.ceil(hasta[nombre] * 30) + 1
            rapidos.append('%s @ 1-%d' % (nombre, ultimo))
    faltan = [n for n in list(hasta) + LENTOS if n not in vistos]
    if faltan:
        sys.exit('No están en %s: %s' % (clips_txt, ', '.join(faltan)))

    os.makedirs(salida, exist_ok=True)
    for nombre, lista in (('clips_15.txt', lentos), ('clips_30.txt', rapidos)):
        with open(os.path.join(salida, nombre), 'w', encoding='utf-8') as f:
            f.write('# Generado por tool/sprites3d/repartir.py: no editar a mano.\n')
            f.write('\n'.join(lista) + '\n')
    print('a 15: %d clips; a 30: %d (recortados)' % (len(lentos), len(rapidos)))


main()
