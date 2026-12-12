"""Quita de los apodos el apellido cambiado por derechos.

Al volver a los nombres reales, a algunos peleadores se les quedó de apodo el
apellido inventado: Theodore Bashford se apodaba "Bashfield" y Josh Hokit,
"Hokum". El juego usa el apellido de apodo cuando no hay otro, así que el apodo
pasa a ser la palabra real que ocupa ese lugar en su nombre.

Lee tool/nombres/nombres_abril.dart (nombre de antes → real), corrige
lib/fighter_database.dart y apunta el apodo real en tool/nombres/aplicadas.tsv,
para que al volver a los nombres cambiados antes de publicar vuelva también el
apodo de antes.

Uso:
    python tool/nombres/apodos.py
"""
import os
import re
from collections import defaultdict

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
BASE = os.path.join(RAIZ, 'lib', 'fighter_database.dart')
DART = os.path.join(RAIZ, 'lib', 'nombres_reales.dart')
APLICADAS = os.path.join(RAIZ, 'tool', 'nombres', 'aplicadas.tsv')


def main():
    pares = re.findall(r'^  "([^"]*)": "([^"]*)",', open(DART, encoding='utf-8').read(), re.M)
    antes = defaultdict(list)
    for viejo, real in pares:
        antes[real].append(viejo)
    texto = open(BASE, encoding='utf-8', newline='').read()
    cambios = {}   # (nombre de antes, real) → (apodo de antes, apodo real)

    def arreglar(m):
        nombre, apodo = m.group(1), m.group(2)
        palabras = nombre.split()
        for viejo in antes.get(nombre, []):
            viejas = viejo.split()
            if apodo not in viejas or apodo in palabras:
                continue
            i = viejas.index(apodo)
            nuevo = palabras[i] if len(viejas) == len(palabras) else palabras[-1]
            cambios[(viejo, nombre)] = (apodo, nuevo)
            return f'Fighter(name: "{nombre}", nickname: "{nuevo}"'
        return m.group(0)

    texto = re.sub(r'Fighter\(name: "([^"]*)", nickname: "([^"]*)"', arreglar, texto)
    open(BASE, 'w', encoding='utf-8', newline='').write(texto)

    lineas = open(APLICADAS, encoding='utf-8', newline='').read().split('\n')
    for i, l in enumerate(lineas):
        fin = '\r' if l.endswith('\r') else ''
        c = l.rstrip('\r').split('\t')
        if len(c) >= 4 and (c[0], c[1]) in cambios:
            apodo_antes, apodo_real = cambios[(c[0], c[1])]
            c[2] = c[2] or apodo_antes
            c[3] = apodo_real
            lineas[i] = '\t'.join(c) + fin
    open(APLICADAS, 'w', encoding='utf-8', newline='').write('\n'.join(lineas))
    print(len(cambios), 'apodos corregidos')


if __name__ == '__main__':
    main()
