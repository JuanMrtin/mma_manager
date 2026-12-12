"""Lee la ficha de Fight Matrix de cada ligero de la lista de fm_lista.py:
nacimiento, récord, debut, gimnasio y fecha y promotora de su última pelea.

Uso:
    python tool/ligero/fm_fichas.py LISTA.tsv SALIDA.tsv

Una ficha por segundo. Si SALIDA.tsv ya existe, sigue donde se quedó.
"""
import html
import os
import re
import sys
import time
import urllib.request

CAMPOS = ['puesto', 'nombre', 'pais', 'puntos', 'nacimiento', 'record', 'debut',
          'gimnasio', 'ultima_fecha', 'ultima_promotora', 'ficha']


def texto(url):
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
    h = urllib.request.urlopen(req, timeout=30).read().decode('utf-8', 'replace')
    h = re.sub(r'<(script|style).*?</\1>', '', h, flags=re.S)
    t = re.sub(r'<[^>]+>', ' | ', h)
    return html.unescape(re.sub(r'(\s*\|\s*)+', ' | ', t))


def campo(t, etiqueta):
    m = re.search(re.escape(etiqueta) + r':? \| ([^|]+?) \|', t)
    return m.group(1).strip() if m else ''


def main():
    lista, salida = sys.argv[1], sys.argv[2]
    hechos = set()
    if os.path.exists(salida):
        with open(salida, encoding='utf-8') as f:
            hechos = {l.split('\t')[-1].strip() for l in f}
    nuevo = not os.path.exists(salida)
    with open(lista, encoding='utf-8') as f, open(salida, 'a', encoding='utf-8') as o:
        if nuevo:
            o.write('\t'.join(CAMPOS) + '\n')
        next(f)
        for linea in f:
            puesto, nombre, pais, puntos, ficha = linea.rstrip('\n').split('\t')
            if ficha in hechos:
                continue
            try:
                t = texto(ficha)
            except Exception as e:  # una ficha caída no para la lectura
                print('fallo', nombre, e, flush=True)
                time.sleep(5)
                continue
            m = re.search(r'Last Fight Date:\s*\|?\s*([\d/]+)\s*\[([^\]]+)\]', t)
            fila = [puesto, nombre, pais, puntos, campo(t, 'Birth Date'), campo(t, 'Pro Record'),
                    campo(t, 'Pro Debut Date'), campo(t, 'Association'),
                    m.group(1) if m else '', m.group(2) if m else '', ficha]
            o.write('\t'.join(fila) + '\n')
            o.flush()
            time.sleep(1)


if __name__ == '__main__':
    main()
