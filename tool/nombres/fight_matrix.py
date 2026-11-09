"""Descarga los nombres de las clasificaciones de Fight Matrix, división a división.

La web pública enseña los puestos impares con enlace; los pares salen del texto
"[#N LW] Nombre" de la última pelea de sus rivales. Escribe una línea por
peleador: nombre, división y puesto (vacío si salió de ese texto).

Uso:
    python tool/nombres/fight_matrix.py SALIDA.tsv [ISSUE]

Fight Matrix no restringe el acceso automatizado (robots.txt sin Disallow); se
pide una página por segundo.
"""
import html
import re
import sys
import time
import urllib.parse
import urllib.request

DIVISIONES = {1: 'Heavyweight (265 lbs)', 2: 'Light Heavyweight (205 lbs)',
              3: 'Middleweight (185 lbs)', 4: 'Welterweight (170 lbs)',
              5: 'Lightweight (155 lbs)', 6: 'Featherweight (145 lbs)',
              7: 'Bantamweight (135 lbs)', 8: 'Flyweight (125 lbs)'}
URL = 'https://www.fightmatrix.com/historical-mma-rankings/ranking-snapshots/?Issue={}&Division={}&Page={}'


def pagina(issue, division, n):
    req = urllib.request.Request(URL.format(issue, division, n),
                                 headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
    return urllib.request.urlopen(req, timeout=30).read().decode('utf-8', 'replace')


def main():
    salida = sys.argv[1]
    issue = sys.argv[2] if len(sys.argv) > 2 else '1048'
    vistos = set()
    with open(salida, 'w', encoding='utf-8') as o:
        for division, peso in DIVISIONES.items():
            for n in range(1, 61):
                try:
                    h = pagina(issue, division, n)
                except Exception as e:  # una página caída no para la descarga
                    print('fallo', division, n, e, flush=True)
                    time.sleep(5)
                    continue
                enlaces = re.findall(r'<a name="([^"]+)"[^>]*class="sherLink"', h)
                if not enlaces:
                    break
                for nombre in enlaces:
                    nombre = html.unescape(urllib.parse.unquote(nombre)).strip()
                    if (nombre, peso) not in vistos:
                        vistos.add((nombre, peso))
                        o.write(f'{nombre}\t{peso}\tenlace\n')
                for nombre in re.findall(r'\[#\d+ [A-Z]+\] ([^<\[\]]+?)(?:<| \(|$)', h):
                    nombre = html.unescape(nombre).strip()
                    if nombre and (nombre, peso) not in vistos:
                        vistos.add((nombre, peso))
                        o.write(f'{nombre}\t{peso}\ttexto\n')
                time.sleep(1)
            print('división', division, 'hecha;', len(vistos), 'nombres', flush=True)


if __name__ == '__main__':
    main()
