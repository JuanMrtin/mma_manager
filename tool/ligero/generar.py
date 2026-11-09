"""Nivel y atributos de un ligero, con la vara de medir de DATABASE_AUDIT.md
("Una sola vara de medir"): el nivel sale de los puntos de Fight Matrix, y la
forma de cómo gana y cómo pierde cada uno.
"""
import hashlib
import random

# Puntos de Fight Matrix → nivel (media de los ocho atributos de nivelDe).
TABLA = [(15, 66), (24, 70), (48, 74), (83, 77), (150, 81), (300, 85), (600, 88), (1200, 91), (2677, 94)]

# Suelo y techo por liga.
SUELO = {'UFA': 73}
TECHO = {'WOW': 75, 'AFL': 67}
EXTRA = {'UFA': 1.5, 'PFL': 0.5}


def nivel_de_puntos(p):
    if p <= TABLA[0][0]:
        return TABLA[0][1] - (TABLA[0][0] - p) * 0.3
    for (a, na), (b, nb) in zip(TABLA, TABLA[1:]):
        if p <= b:
            return na + (nb - na) * (p - a) / (b - a)
    return TABLA[-1][1]


def nivel(liga, edad, v, d, puntos=None, am_v=0, am_d=0):
    """Nivel de un ligero en [liga]. Sin puntos de Fight Matrix, manda el récord:
    los profesionales del circuito entre 57 y 64, y los amateurs (0-0) entre
    52 y 60, por debajo de ellos."""
    if puntos:
        n = nivel_de_puntos(puntos)
        if edad >= 36:
            n -= min(6, 0.7 * (edad - 35))
        if edad <= 25 and d <= 1:
            n += 1
        n += EXTRA.get(liga, 0)
    elif v + d > 0:
        n = 57 + 1.0 * min(v, 10) - 0.8 * min(d, 6) + (1 if edad <= 25 and d <= 1 else 0)
        n = max(56, min(64, n))
    else:
        n = 54 + 0.8 * min(am_v, 8) - 0.6 * min(am_d, 6)
        n = max(52, min(60, n))
    n = max(n, SUELO.get(liga, 0))
    return min(n, TECHO.get(liga, 99))


def semilla(nombre):
    return int(hashlib.md5(nombre.encode('utf-8')).hexdigest()[:8], 16)


def atributos(nombre, n, v, ko, sub, d, ko_rec, sub_rec):
    """Los once atributos. La media de los ocho de nivelDe es [n]; cuanto más
    bajo el nivel, menos picos: pegar en un circuito regional no es pegar en la
    élite."""
    rng = random.Random(semilla(nombre))
    picos = max(0.35, min(1.0, (n - 50) / 35))
    gan = max(v, 1)
    r_ko, r_sub = ko / gan, sub / gan
    r_dec = max(0.0, 1 - r_ko - r_sub)
    per = max(d, 1)
    r_kor, r_subr = (ko_rec / per, sub_rec / per) if d else (0.0, 0.0)
    forma = {
        'striking': 4 * r_ko + 2 * r_dec - 2 * r_sub,
        'power': 6 * r_ko - 2 * r_sub - 1,
        'grappling': 3 * r_sub + 1 * r_dec - 1.5 * r_ko,
        'submissions': 7 * r_sub - 2 * r_ko - 1,
        'takedownDefense': 1 - 4 * r_subr,
        'cardio': 3 * r_dec - 1,
        'chin': 1.5 - 6 * r_kor,
        'fightIq': 1 + 1.5 * r_dec,
    }
    vals = {k: n + v_ * 2.0 * picos + rng.uniform(-1.5, 1.5) * picos for k, v_ in forma.items()}
    # Se recentra para que la media de los ocho sea exactamente el nivel.
    ajuste = n - sum(vals.values()) / 8
    vals = {k: v_ + ajuste for k, v_ in vals.items()}
    out = {k: max(35, min(99, round(v_))) for k, v_ in vals.items()}
    out['discipline'] = max(50, min(95, round(n + rng.uniform(-6, 8))))
    out['injuryProneness'] = rng.randint(72, 86)
    out['charisma'] = rng.randint(45, 72)
    return out


ORDEN = ['striking', 'grappling', 'submissions', 'takedownDefense', 'power', 'cardio', 'chin',
         'discipline', 'injuryProneness', 'fightIq', 'charisma']


def linea(nombre, apodo, edad, liga, attrs, rank, v, d, e, ko, sub, peso='Lightweight (155 lbs)'):
    a = ', '.join(f'{k}: {attrs[k]}' for k in ORDEN)
    nombre = ' '.join(nombre.replace('"', "'").split())  # Sherdog trae dobles espacios
    apodo = apodo.replace('"', "'").replace('$', '')
    empates = f'..draws={e}' if e else ''
    return (f'    Fighter(name: "{nombre}", nickname: "{apodo}", age: {edad}, weightClass: "{peso}", {a})'
            f"..rank={rank}..wins={v}..losses={d}{empates}..kos={ko}..subs={sub}..leagueTag='{liga}',")
