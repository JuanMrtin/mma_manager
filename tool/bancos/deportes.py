"""Lo que se cuenta en un combate de cada deporte, en tres idiomas.

Las frases están en `deportes/*.txt`:

    ## judo                     el deporte (el nombre del enum `Deporte`)
    # tanteo                    para qué es la frase
    {0} entra... | {0} ... | {0} ...      español | inglés | portugués

{0} es quien actúa y {1}, el otro. Cada técnica de lib/disciplinas.dart tiene su
apartado, con su nombre exacto (`# un uchi-mata`). Todo lo que se diga aquí tiene
que ser de ese deporte: lo vigila test/voz_de_deporte_test.dart.
"""
import glob
import os

AQUI = os.path.dirname(os.path.abspath(__file__))


def leer():
    banco = {}
    for ruta in sorted(glob.glob(os.path.join(AQUI, 'deportes', '*.txt'))):
        deporte = clave = None
        for n, linea in enumerate(open(ruta, encoding='utf-8'), 1):
            linea = linea.strip()
            if not linea:
                continue
            if linea.startswith('## '):
                deporte, clave = linea[3:], None
            elif linea.startswith('# '):
                clave = f'{deporte}|{linea[2:]}'
                if clave in banco:
                    raise SystemExit(f'{ruta}:{n}: «{clave}» repetida')
                banco[clave] = []
            else:
                partes = [p.strip() for p in linea.split(' | ')]
                if len(partes) != 3 or not all(partes) or clave is None:
                    raise SystemExit(f'{ruta}:{n}: hacen falta tres idiomas: {linea}')
                banco[clave].append(tuple(partes))
    return banco


B = leer()
