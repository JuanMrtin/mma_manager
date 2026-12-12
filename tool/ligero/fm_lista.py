"""Descarga una clasificación de Fight Matrix: puesto, nombre, país, puntos y
ficha de cada uno.

Uso:
    python tool/ligero/fm_lista.py SALIDA.tsv [ISSUE] [DIVISION]

DIVISION: 5 ligero (por defecto), 6 pluma, 7 gallo, 8 mosca, 4 wélter, 3 medio,
2 semipesado, 1 pesado.

Fight Matrix no restringe el acceso automatizado (robots.txt sin Disallow); se
pide una página por segundo.
"""
import html
import re
import sys
import time
import urllib.parse
import urllib.request

URL = 'https://www.fightmatrix.com/historical-mma-rankings/ranking-snapshots/?Issue={}&Division={}&Page={}'
FILA = re.compile(
    r'<td[^>]*class="tdRank(?:Alt)?"[^>]*>(\d+)</td>.*?'
    r'<img src="/images/flag/([A-Z_-]+)\.png".*?'
    r'<a name="([^"]+)"[^>]*href="(/fighter-profile/[^"]+)"[^>]*class="sherLink">.*?'
    r'<div class="tdBar"[^>]*>(\d+)</div>', re.S)


def pagina(issue, division, n):
    req = urllib.request.Request(URL.format(issue, division, n),
                                 headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
    return urllib.request.urlopen(req, timeout=30).read().decode('utf-8', 'replace')


def main():
    salida = sys.argv[1]
    issue = sys.argv[2] if len(sys.argv) > 2 else '1048'
    division = sys.argv[3] if len(sys.argv) > 3 else '5'
    n_filas = 0
    with open(salida, 'w', encoding='utf-8') as o:
        o.write('puesto\tnombre\tpais\tpuntos\tficha\n')
        for n in range(1, 101):
            try:
                h = pagina(issue, division, n)
            except Exception as e:  # una página caída no para la descarga
                print('fallo', n, e, flush=True)
                time.sleep(5)
                continue
            filas = FILA.findall(h)
            if not filas:
                break
            for puesto, pais, nombre, ficha, puntos in filas:
                nombre = html.unescape(urllib.parse.unquote(nombre)).strip()
                o.write(f'{puesto}\t{nombre}\t{pais}\t{puntos}\thttps://www.fightmatrix.com{ficha}\n')
                n_filas += 1
            time.sleep(1)
    print(n_filas, 'peleadores', flush=True)


if __name__ == '__main__':
    main()
