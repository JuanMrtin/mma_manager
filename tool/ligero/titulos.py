"""Peleas por el título en los carteles de Sherdog: de ahí sale el campeón real
de cada promotora y peso.

Uso:
    python tool/ligero/titulos.py CACHE SALIDA.tsv DESDE ORGANIZACION...

Lee los eventos de cada organización desde DESDE (AAAA-MM-DD) y escribe una
línea por pelea por el título: fecha, organización, evento, peso, ganador,
perdedor y si la pelea es profesional para el ganador (en su ficha está en la
tabla de profesionales y no en la amateur: la AFL corona también a amateurs).
"""
import html
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sherdog  # noqa: E402


def nombres(seg):
    return [(sherdog.BASE + u, re.sub(r'\s+', ' ', html.unescape(re.sub(r'<br\s*/?>', ' ', n))).strip())
            for u, n in re.findall(r'href="(/fighter/[^"]+)"><span itemprop="name">(.*?)</span>', seg)]


def main():
    cache, salida, desde = sys.argv[1], sys.argv[2], sys.argv[3]
    with open(salida, 'w', encoding='utf-8') as o:
        o.write('fecha\torganizacion\tevento\tpeso\tganador\tperdedor\tprofesional\tganador_url\n')
        for org in sys.argv[4:]:
            h = sherdog.bajar(cache, org)
            tramo = org.rstrip('/').split('/')[-1]
            for ev in dict.fromkeys(re.findall(r'href="(/events/[^"]+)"', h)):
                if 'UFC-' in ev and 'Ultimate-Fighting' not in tramo:
                    continue
                if 'Professional-Fighters-League' in ev and 'Professional-Fighters' not in tramo:
                    continue
                he = sherdog.bajar(cache, sherdog.BASE + ev)
                m = re.search(r'itemprop="startDate" content="(\d{4}-\d\d-\d\d)', he)
                if not m or m.group(1) < desde:
                    continue
                fecha = m.group(1)
                m = re.search(r'<h1[^>]*>\s*<span itemprop="name">(.*?)</span>', he, re.S)
                evento = html.unescape(re.sub(r'<[^>]+>', ' ', m.group(1))).strip() if m else ''
                for b in re.split(r'<div itemprop="subEvent"|<tr ', he):
                    if 'title_fight' not in b:
                        continue
                    w = re.findall(r'class="weight_class">([^<]*)<', b)
                    res = re.findall(r'class="final_result ([a-z]+)"', b)
                    n = nombres(b)
                    if len(n) < 2 or len(res) < 2 or 'win' not in res:
                        continue
                    g, p = (n[0], n[1]) if res[0] == 'win' else (n[1], n[0])
                    t = sherdog.plano(sherdog.bajar(cache, g[0]))
                    pro = any(evento in x[2] for x in sherdog.historial(t, 'FIGHT HISTORY - PRO'))
                    o.write('\t'.join([fecha, tramo, evento, w[0] if w else '', g[1], p[1],
                                       'si' if pro else 'no', g[0]]) + '\n')
                    o.flush()


if __name__ == '__main__':
    main()
