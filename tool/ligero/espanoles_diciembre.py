"""Los treinta españoles que pidió el jugador (diciembre de 2026), puestos al día
en la base con los nombres del juego (retocados).

El jugador: "te mando 30 y asegúrate de que esté todo; los grandes prospectos
son buenos y quiero que lleguen a la UFC casi siempre; los buenos prospectos son
buenos pero no tanto; investiga bien su peso y su promotora. Manuel del Valle
está a la espera de disputar el título vacante de Cage Warriors wélter".

Fuentes (diciembre de 2026): las fichas de next-fight.com (récord, peso,
gimnasio, última pelea) y, para Gabriel Gómez, combatreg.com (2-0, gallo, dos
sumisiones en Inglaterra; Lilius Barnatt es un gimnasio inglés). Donde la lista
del jugador trae un récord más alto que la ficha, manda la lista (es más nueva).

El techo y el talento de los prospectos no van aquí: salen de
`kProspectosFijos` en lib/world_sim.dart. Aquí, el nivel de ahora (cuánto se
suma a cada uno de los ocho atributos de pelea), el peso, el récord, la liga y
el puesto.

Uso: python tool/ligero/espanoles_diciembre.py   (escribe lib/fighter_database.dart)
Se puede pasar más de una vez: los cambios de nivel van marcados y no se suman dos veces.
"""
import os
import re
import sys

BASE = 'lib/fighter_database.dart'

STATS = ['striking', 'grappling', 'submissions', 'takedownDefense', 'power', 'cardio', 'chin', 'fightIq']

# nombre del juego: cambios. 'nivel' es lo que se suma a cada atributo de pelea.
CAMBIOS = {
    # Grandes prospectos. El mundo solo crece hasta los 31 (world_sim.dart,
    # evolucionar): los de 29-31 salen ya cerca del listón del top 15 de la UFA,
    # y los jóvenes, más abajo, con años para llegar a su techo.
    # Sin cinturón profesional: sus títulos de WOW (2022 y 2023) son del
    # Campeonato de España amateur. #1 del medio de WOW.
    'David Hervás': dict(wins=4, losses=0, kos=2, subs=1, rank=1, nivel=8),
    'Yunus Emre Batano': dict(rank=2),
    'Pepe Torrejón': dict(wins=12, losses=1, nivel=12),
    'Manuel del Vallejo': dict(wins=9, losses=1, kos=6, subs=2, rank=1, nivel=7),
    'Miguel Navarros': dict(peso='Lightweight (155 lbs)', wins=5, losses=0, kos=0, subs=4, liga='WOW', rank=99, nivel=6),
    'Diego Esteban': dict(wins=2, losses=0, kos=2, subs=0, nivel=9),
    'Daniel Richardet': dict(wins=3, losses=1, nivel=9),
    # Buenos prospectos
    'Antonio Fofirco': dict(wins=4, losses=1, nivel=2),
    'Theo Bashfield': dict(wins=9, losses=1, nivel=2),
    # El resto: peso, récord y promotora
    'Oriol Arezki': dict(wins=6, losses=0),
    'Jonathan Garcés': dict(wins=7, losses=2, kos=0, subs=4, liga='AFL', rank=0),
    # La AFL no tiene campeón profesional del pluma: hace de campeón el mejor, y lo es García.
    'Daniel Requejo': dict(rank=1),
    'Enrique Expositos': dict(wins=5, losses=2),
    'Josep Flores': dict(wins=3, losses=0),
    'David Moraes': dict(wins=11, losses=7, liga='PFL', rank=99),
    # El cinturón wélter de Cage Warlords queda vacante: Burlingon ganó el
    # título en abril de 2025 y en diciembre de 2026 ya pelea en medio.
    'Justin Burlingon': dict(peso='Middleweight (185 lbs)', wins=11, losses=2, kos=2, subs=8, rank=99),
    # El wélter de Cage Warlords, sin campeón: del Valle #1 y el rival #2.
    'Callum Bellandi': dict(rank=2),
    'Ross Houstoyan': dict(rank=3),
    'Sean Clancy Jr': dict(rank=4),
    'Leon Hillman': dict(rank=5),
}

# Quien no estaba en la base.
ALTAS = [
    'Fighter(name: "Gabriel Gomar", nickname: "", age: 25, weightClass: "Bantamweight (135 lbs)", '
    'striking: 62, grappling: 66, submissions: 68, takedownDefense: 63, power: 60, cardio: 64, chin: 63, '
    'discipline: 66, injuryProneness: 82, fightIq: 63, charisma: 55)'
    "..rank=99..wins=2..losses=0..kos=0..subs=2..leagueTag='AFL',",
]

MARCA = '/*dic26*/'


def poner(linea, campo, valor, texto=False):
    if texto:
        return re.sub(rf'{campo}: "[^"]*"', f'{campo}: "{valor}"', linea, count=1)
    if re.search(rf'\.\.{campo}=\d+', linea):
        return re.sub(rf'\.\.{campo}=\d+', f'..{campo}={valor}', linea, count=1)
    # Un campo que no estaba (p. ej. kos=0): delante de leagueTag.
    return linea.replace("..leagueTag=", f"..{campo}={valor}..leagueTag=", 1)


def main():
    src = open(BASE, encoding='utf-8', newline='').read()
    nl = '\r\n' if '\r\n' in src else '\n'
    lineas = src.split(nl)
    vistos = set()
    for i, l in enumerate(lineas):
        m = re.search(r'Fighter\(name: "([^"]+)"', l)
        if not m or m.group(1) not in CAMBIOS:
            continue
        nombre = m.group(1)
        if nombre in vistos:
            print('repetido', nombre, file=sys.stderr)
            sys.exit(1)
        vistos.add(nombre)
        c = CAMBIOS[nombre]
        if 'peso' in c:
            l = poner(l, 'weightClass', c['peso'], texto=True)
        for campo in ('rank', 'wins', 'losses', 'kos', 'subs'):
            if campo in c:
                l = poner(l, campo, c[campo])
        if 'liga' in c:
            l = re.sub(r"leagueTag='[^']*'", f"leagueTag='{c['liga']}'", l, count=1)
        if c.get('nivel') and MARCA not in l:
            for s in STATS:
                l = re.sub(rf'\b{s}: (\d+)', lambda x: f'{s}: {min(99, int(x.group(1)) + c["nivel"])}', l, count=1)
            l = l.rstrip() + ' ' + MARCA
        lineas[i] = l
    faltan = set(CAMBIOS) - vistos
    if faltan:
        print('no están:', faltan, file=sys.stderr)
        sys.exit(1)
    out = nl.join(lineas)
    for alta in ALTAS:
        nombre = re.search(r'name: "([^"]+)"', alta).group(1)
        if f'name: "{nombre}"' in out:
            continue
        # Con los gallos de la AFL.
        j = max(k for k, l in enumerate(lineas) if 'Bantamweight' in l and "leagueTag='AFL'" in l)
        ind = re.match(r'\s*', lineas[j]).group(0)
        lineas.insert(j + 1, ind + alta)
        out = nl.join(lineas)
    out = compactar(out, nl)
    open(BASE, 'w', encoding='utf-8', newline='').write(out)
    print('hecho:', len(vistos), 'cambiados,', len(ALTAS), 'altas')


# Cada liga junta varias etiquetas (kEtiquetasPorLiga en lib/world_sim.dart) y un solo ranking.
def liga_de(etiqueta, _cache={}):
    if not _cache:
        ws = open(os.path.join(os.path.dirname(BASE), 'world_sim.dart'), encoding='utf-8').read()
        bloque = ws[ws.index('kEtiquetasPorLiga = {'):]
        bloque = bloque[:bloque.index('};')]
        for liga, tags in re.findall(r"'(\w+)':\s*\[([^\]]*)\]", bloque):
            for t in re.findall(r"'(\w+)'", tags):
                _cache[t] = liga
    return _cache.get(etiqueta, etiqueta)


# Quien primero, cuando dos comparten puesto (el que baja de campeón, delante).
DELANTE = {'Daniel Requejo'}


def compactar(out, nl):
    """Los rankings 1-15 sin huecos ni repetidos en cada etiqueta y peso: quien
    se va (otra liga, otro peso) deja su puesto al siguiente."""
    lineas = out.split(nl)
    grupos = {}
    for i, l in enumerate(lineas):
        m = re.search(r'Fighter\(name: "([^"]+)".*?weightClass: "([^"]+)"', l)
        r = re.search(r'\.\.rank=(\d+)', l)
        t = re.search(r"leagueTag='([^']*)'", l)
        if not (m and r and t):
            continue
        rank = int(r.group(1))
        if 1 <= rank <= 15:
            grupos.setdefault((liga_de(t.group(1)), m.group(2)), []).append((rank, m.group(1) not in DELANTE, i))
    for lista in grupos.values():
        lista.sort()
        for n, (_, _, i) in enumerate(lista, start=1):
            lineas[i] = re.sub(r'\.\.rank=\d+', f'..rank={n if n <= 15 else 99}', lineas[i], count=1)
    return nl.join(lineas)


if __name__ == '__main__':
    main()
