"""Lleva a tool/nombres/nombres_abril.dart los renombres de esta pasada del ligero,
para que una partida guardada con los nombres de antes pase a los reales.

Uso:
    python tool/ligero/nombres_partidas.py RENOMBRES.tsv

RENOMBRES.tsv (lo escribe aplicar.py) trae "antes<TAB>real". Los nombres se
encadenan: si el mapa llevaba "Freddy Villenas" a "Freddy Villegas" y ahora
"Freddy Villegas" es "Freddy Anthony Villena", el primero va directo al último.
También se apuntan en tool/nombres/aplicadas.tsv, para deshacerlos antes de
publicar (ver "Renombrado completo por derechos" en DATABASE_AUDIT.md).
"""
import os
import re
import sys

RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
DART = os.path.join(RAIZ, 'tool', 'nombres', 'nombres_abril.dart')
APLICADAS = os.path.join(RAIZ, 'tool', 'nombres', 'aplicadas.tsv')


def main():
    nuevos = dict(l.rstrip('\n').split('\t')[:2] for l in open(sys.argv[1], encoding='utf-8') if '\t' in l)
    texto = open(DART, encoding='utf-8').read()
    pares = re.findall(r'^  "((?:[^"\\]|\\.)*)": "((?:[^"\\]|\\.)*)",$', texto, re.M)
    mapa = {a: nuevos.get(b, b) for a, b in pares}
    for a, b in nuevos.items():
        mapa.setdefault(a, b)
    # Nadie se lleva a sí mismo, ni a quien ya no está en la base: un inventado
    # que se borra no tiene nombre real al que ir.
    en_base = set(re.findall(r'Fighter\(name: "([^"]*)"',
                             open(os.path.join(RAIZ, 'lib', 'fighter_database.dart'), encoding='utf-8').read()))
    fuera = sorted(a for a, b in mapa.items() if b not in en_base)
    mapa = {a: b for a, b in mapa.items() if a != b and b in en_base}
    cuerpo = ''.join(f'  "{a}": "{b}",\n' for a, b in sorted(mapa.items()))
    i = texto.index('const Map<String, String> kNombresReales = {\n') + len('const Map<String, String> kNombresReales = {\n')
    j = texto.index('};', i)
    texto = texto[:i] + cuerpo + texto[j:]
    texto = texto.replace('// Generado por tool/nombres/aplicar.py. No editar a mano.',
                          '// Generado por tool/nombres/aplicar.py y puesto al día por\n'
                          '// tool/ligero/nombres_partidas.py. No editar a mano.', 1)
    open(DART, 'w', encoding='utf-8', newline='\n').write(texto)
    with open(APLICADAS, 'a', encoding='utf-8') as o:
        for a, b in sorted(nuevos.items()):
            o.write(f'{a}\t{b}\t\t\n')
    print(len(nuevos), 'renombres;', len(mapa), 'en el mapa;', len(fuera), 'fuera porque ya no están:', fuera)


if __name__ == '__main__':
    main()
