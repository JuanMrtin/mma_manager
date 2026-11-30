"""Pone en la base los nombres reales aceptados.

Entra:
- `correspondencias.tsv` (de `emparejar.py`): se aceptan las de confianza
  alta y, de las demás, las que solo alargan el apellido real ("Jin Aoida"
  por Jin Aoi). Nada de la AKO: allí la copia de abril ya venía recortada;
- `revisadas.tsv`: parejas "hoy<TAB>real" comprobadas a mano, que mandan sobre
  lo anterior (un real vacío deja el nombre de hoy);
- la copia de abril, para recuperar el apodo real de quien sale de ella.

Sale:
- `lib/fighter_database.dart` con los nombres (y apodos) reales;
- `tool/nombres/nombres_abril.dart`, el mapa de antes a ahora, para que las partidas
  ya empezadas, que guardan su propio mundo, también se renombren al cargar;
- las pruebas que citaban nombres de antes, al día;
- `tool/nombres/aplicadas.tsv`, lo que se ha cambiado, para deshacerlo cuando
  toque volver a cambiar los nombres.

Uso:
    python tool/nombres/aplicar.py COPIA_ABRIL
"""
import glob
import os
import re
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from emparejar import leer, plano  # noqa: E402

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.abspath(os.path.join(AQUI, '..', '..'))
BASE = os.path.join(RAIZ, 'lib', 'fighter_database.dart')


def tsv(ruta):
    if not os.path.exists(ruta):
        return []
    filas = [l.rstrip('\n').split('\t') for l in open(ruta, encoding='utf-8')]
    return filas[1:] if filas and filas[0][0] == 'hoy' else filas


def alargado(hoy, real):
    """El cambio más común: el apellido real con unas letras de más al final
    ("Jin Aoida" por Jin Aoi, "Hector Saenze" por Hector Saenz)."""
    a, b = plano(hoy), plano(real)
    if len(a) != len(b) or a[:-1] != b[:-1]:
        return False
    x, y = a[-1], b[-1]
    return len(y) >= 3 and x.startswith(y) and 1 <= len(x) - len(y) <= 3


def dart(s):
    return s.replace('\\', '\\\\').replace('"', '\\"').replace('$', '\\$')


def main():
    abril = {}
    for v in leer(sys.argv[1]):
        abril.setdefault(v['name'], v)

    cambios = {}
    for fila in tsv(os.path.join(AQUI, 'correspondencias.tsv')):
        if len(fila) < 7:
            continue
        hoy_n, real, _, conf, _, _, liga = fila[:7]
        # En la AKO la copia de abril ya traía nombres recortados ("Abas
        # Baro", "Modib Maig"): no hay nombre real que recuperar.
        if liga == 'AKO':
            continue
        if conf == 'alta' or alargado(hoy_n, real):
            cambios[hoy_n] = real
    for fila in tsv(os.path.join(AQUI, 'revisadas.tsv')):
        if len(fila) >= 2:
            if fila[1].strip():
                cambios[fila[0]] = fila[1].strip()
            else:
                cambios.pop(fila[0], None)
    cambios = {a: b for a, b in cambios.items() if a != b}

    hoy = {f['name']: f for f in leer(BASE)}
    # Un real no puede ser a la vez el nombre de otro de la base: quedarían
    # dos peleadores con el mismo nombre, y el juego los distingue por nombre.
    destinos = {}
    for a, b in list(cambios.items()):
        if b in hoy and b not in cambios:
            print('choca con uno que ya se llama así:', a, '->', b)
            del cambios[a]
        elif b in destinos:
            print('dos al mismo nombre:', destinos[b], 'y', a, '->', b)
            del cambios[a]
        else:
            destinos[b] = a

    texto = open(BASE, encoding='utf-8', newline='').read()
    aplicadas = []
    for a, b in cambios.items():
        viejo = f'Fighter(name: "{dart(a)}", nickname: "'
        if texto.count(viejo) != 1:
            print('no está una sola vez en la base:', a)
            continue
        apodo_hoy = hoy[a]['nick'] if a in hoy else ''
        apodo = apodo_hoy
        v = abril.get(b)
        if v and v['peso'] == hoy.get(a, {}).get('peso') and v['nick']:
            apodo = v['nick']
        texto = texto.replace(viejo + f'{dart(apodo_hoy)}"',
                              f'Fighter(name: "{dart(b)}", nickname: "{dart(apodo)}"', 1)
        aplicadas.append((a, b, apodo_hoy, apodo))
    open(BASE, 'w', encoding='utf-8', newline='').write(texto)

    hechos = {a: b for a, b, _, _ in aplicadas}
    with open(os.path.join(RAIZ, 'tool', 'nombres', 'nombres_abril.dart'), 'w', encoding='utf-8', newline='\n') as o:
        o.write('// Generado por tool/nombres/aplicar.py. No editar a mano.\n')
        o.write('\n')
        o.write('/// Nombre que llevaba cada peleador en la base (cambiado por derechos en la\n')
        o.write('/// primavera de 2026) y su nombre real. Las partidas empezadas antes guardan\n')
        o.write('/// su propio mundo con los nombres de antes: al cargarlas se renombran.\n')
        o.write('const Map<String, String> kNombresReales = {\n')
        for a, b in sorted(hechos.items()):
            o.write(f'  "{dart(a)}": "{dart(b)}",\n')
        o.write('};\n')

    # Las pruebas citan peleadores por nombre.
    for ruta in glob.glob(os.path.join(RAIZ, 'test', '*.dart')):
        s = open(ruta, encoding='utf-8', newline='').read()
        nuevo = s
        for a, b in hechos.items():
            nuevo = nuevo.replace(f"'{a}'", f"'{b}'").replace(f'"{a}"', f'"{b}"')
        if nuevo != s:
            open(ruta, 'w', encoding='utf-8', newline='').write(nuevo)
            print('prueba al día:', os.path.basename(ruta))

    with open(os.path.join(AQUI, 'aplicadas.tsv'), 'w', encoding='utf-8') as o:
        o.write('hoy\treal\tapodo_hoy\tapodo_real\n')
        for fila in aplicadas:
            o.write('\t'.join(fila) + '\n')
    print(f'{len(aplicadas)} nombres reales puestos')


if __name__ == '__main__':
    main()
