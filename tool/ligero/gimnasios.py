"""Los peleadores de cada gimnasio, según el buscador de Sherdog (fightfinder por
asociación, todas sus páginas). Sirve para encontrar españoles que no salen en
Fight Matrix ni en los carteles de la AFL y WOW: amateurs de gimnasios
españoles que pelean fuera, o profesionales de promotoras que no están en el
juego. El jugador: "fíjate que estén todos los españoles (Artur Kurtaev,
Basco...)".

Uso:
    python tool/ligero/gimnasios.py CACHE GIMNASIOS.txt SALIDA.tsv

GIMNASIOS.txt: un gimnasio por línea (o "cuenta<TAB>gimnasio"). SALIDA.tsv:
gimnasio, url y nombre de cada peleador encontrado. Después, sherdog.py fichas
con las URLs nuevas y revisar_espanoles.py, o un vistazo a mano.
"""
import hashlib
import os
import re
import sys
import time
import urllib.parse

import sherdog

FILA = re.compile(r'href="(/fighter/[^"]+)">([^<]+)</a>')


def pagina(cache, gimnasio, n):
    q = urllib.parse.urlencode({'association': gimnasio, 'weightclass': '', 'SearchTxt': '', 'page': n})
    url = f'{sherdog.BASE}/stats/fightfinder?{q}'
    h = sherdog.bajar(cache, url)
    i = h.find('fightfinder_result')
    if not h:
        # Una página que no llegó: se pide otra vez.
        ruta = os.path.join(cache, hashlib.md5(url.encode()).hexdigest() + '.html')
        if os.path.exists(ruta):
            os.remove(ruta)
        time.sleep(3)
        h = sherdog.bajar(cache, url)
    # Las páginas que hay, según los enlaces de abajo. Alguna sale vacía (la 2
    # de Sutemi MMA) y la siguiente no: no se para en la primera vacía.
    ultima = max((int(x) for x in re.findall(r'[?&]page=(\d+)', h)), default=n)
    i = h.find('fightfinder_result')
    if i < 0:
        return [], ultima
    # Solo la tabla de resultados: detrás vienen enlaces a fichas que no son
    # de la búsqueda (los más vistos de la web).
    j = h.find('</table>', i)
    return FILA.findall(h[i:j if j > 0 else None]), ultima


def main():
    cache, entrada, salida = sys.argv[1:4]
    gimnasios = []
    for l in open(entrada, encoding='utf-8'):
        g = l.rstrip('\n').split('\t')[-1].strip()
        if g and g not in gimnasios:
            gimnasios.append(g)
    vistos = set()
    with open(salida, 'w', encoding='utf-8') as o:
        o.write('gimnasio\turl\tnombre\n')
        for g in gimnasios:
            # Sherdog solo enlaza la página siguiente, y alguna sale vacía sin
            # serlo la de después (la 2 de Sutemi MMA): se sigue mientras haya
            # enlace a la siguiente o hasta dos vacías seguidas.
            n, total, ultima, vacias = 1, 0, 1, 0
            while n <= 40 and (n <= ultima or 0 < vacias < 2):
                try:
                    filas, hasta = pagina(cache, g, n)
                except Exception as e:  # noqa: BLE001 — una página caída no para el resto
                    print('fallo', g, n, e, file=sys.stderr)
                    break
                for url, nombre in filas:
                    total += 1
                    if url not in vistos:
                        vistos.add(url)
                        o.write(f'{g}\t{sherdog.BASE}{url}\t{nombre}\n')
                ultima = max(ultima, hasta)
                vacias = 0 if filas else vacias + 1
                n += 1
            print(g, total, file=sys.stderr)


if __name__ == '__main__':
    main()
