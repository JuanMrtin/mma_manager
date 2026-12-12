"""¿Existe este peleador? Busca en Sherdog cada nombre de ENTRADA (uno por
línea) y escribe en SALIDA el nombre, la ficha que lleva su mismo nombre (o
nada) y su récord. Los nombres coreanos y chinos pueden ir en el orden
contrario ("Kim Jae Woong" es "Jae Woong Kim"): cuenta el mismo juego de palabras.

Sirve para separar a los peleadores de la base que ninguna fuente encuentra:
uno real que lleva tiempo sin pelear, o uno inventado.

Uso:
    python tool/ligero/rastro.py CACHE ENTRADA SALIDA
"""
import re
import sys
import unicodedata
import urllib.parse

import base
import sherdog


def main():
    cache, entrada, salida = sys.argv[1:4]
    nombres = [l.strip() for l in open(entrada, encoding='utf-8') if l.strip()]
    with open(salida, 'w', encoding='utf-8') as o:
        for nombre in nombres:
            clave = sorted(base.normal(nombre).split())
            encontrado = ''
            record = ''
            # El buscador de Sherdog no encuentra nada con tildes ni letras
            # polacas ("Attila Végh", "Rafał Kijańczuk"): también sin ellas.
            llano = unicodedata.normalize('NFKD', nombre.translate(base.LETRAS)).encode('ascii', 'ignore').decode()
            consultas = dict.fromkeys([nombre, ' '.join(reversed(nombre.split())), llano,
                                       ' '.join(reversed(llano.split()))])
            for q in consultas:
                h = sherdog.bajar(cache, f'{sherdog.BASE}/stats/fightfinder?SearchTxt={urllib.parse.quote_plus(q)}')
                i = h.find('fightfinder_result')
                for url, texto in re.findall(r'href="(/fighter/[^"]+)">([^<]+)</a>', h[i:] if i >= 0 else ''):
                    if sorted(base.normal(texto).split()) == clave:
                        t = sherdog.plano(sherdog.bajar(cache, sherdog.BASE + url))
                        v = sherdog.numero(t, r'\| Wins \| (\d+) \|')
                        d = sherdog.numero(t, r'\| Losses \| (\d+) \|')
                        encontrado, record = sherdog.BASE + url, f'{v}-{d}'
                        break
                if encontrado or len(nombre.split()) < 2:
                    break
            o.write(f'{nombre}\t{encontrado}\t{record}\n')
            o.flush()


if __name__ == '__main__':
    main()
