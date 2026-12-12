"""Lee lib/fighter_database.dart: una fila por peleador con su línea, nombre,
peso, liga, edad, récord y atributos. Lo usan los demás guiones del ligero.
"""
import re
import unicodedata

RUTA = 'lib/fighter_database.dart'

# Cada peso que se peina: su nombre en la base, la clase de Sherdog, la división
# de Fight Matrix y los pesos pactados que cuentan como suyos en los carteles.
PESOS = {
    'ligero': {'clase': 'Lightweight (155 lbs)', 'sherdog': 'Lightweight', 'fm': 5, 'pactado': (150, 165)},
    'pluma': {'clase': 'Featherweight (145 lbs)', 'sherdog': 'Featherweight', 'fm': 6, 'pactado': (140, 149)},
    # Los demás pesos, de momento solo con el circuito español y los españoles
    # de Fight Matrix. El juego no tiene paja: los de 115 libras, al mosca.
    'mosca': {'clase': 'Flyweight (125 lbs)', 'sherdog': 'Flyweight', 'fm': 8, 'pactado': (116, 129),
              'tambien': ('Strawweight',)},
    'gallo': {'clase': 'Bantamweight (135 lbs)', 'sherdog': 'Bantamweight', 'fm': 7, 'pactado': (130, 139)},
    'welter': {'clase': 'Welterweight (170 lbs)', 'sherdog': 'Welterweight', 'fm': 4, 'pactado': (166, 177)},
    'medio': {'clase': 'Middleweight (185 lbs)', 'sherdog': 'Middleweight', 'fm': 3, 'pactado': (178, 192)},
    'semipesado': {'clase': 'Light Heavyweight (205 lbs)', 'sherdog': 'Light Heavyweight', 'fm': 2,
                   'pactado': (193, 212)},
    # Sherdog pone "Super Heavyweight" a los de más de 265 (Pudzianowski): el
    # juego no tiene ese peso, son pesados.
    'pesado': {'clase': 'Heavyweight (265 lbs)', 'sherdog': 'Heavyweight', 'fm': 1, 'pactado': (213, 300),
               'tambien': ('Super Heavyweight',)},
}


def de_este_peso(peso, clase_sherdog):
    """¿La clase de Sherdog cuenta como este peso?"""
    return clase_sherdog == peso['sherdog'] or clase_sherdog in peso.get('tambien', ())
LINEA = re.compile(r'Fighter\(name: "(?P<nombre>[^"]*)", nickname: "(?P<apodo>[^"]*)", age: (?P<edad>\d+), '
                   r'weightClass: "(?P<peso>[^"]+)", (?P<attrs>[^)]*)\)(?P<cola>[^\n]*)')
ATRIBUTOS = ['striking', 'grappling', 'submissions', 'takedownDefense', 'power', 'cardio', 'chin',
             'discipline', 'injuryProneness', 'fightIq', 'charisma']


LETRAS = str.maketrans({'ł': 'l', 'Ł': 'L', 'ø': 'o', 'Ø': 'O', 'đ': 'd', 'Đ': 'D', 'ß': 'ss', 'æ': 'ae',
                        'Æ': 'Ae', 'œ': 'oe', 'ı': 'i', 'ħ': 'h'})


def normal(nombre):
    """Nombre sin tildes, en minúsculas y sin signos, para comparar. Las letras
    que no se descomponen (ł, ø...) pasan a la simple: "Michał Domin" de la base
    no casaba con el "Michal Domin" de Fight Matrix y habría entrado dos veces."""
    s = unicodedata.normalize('NFKD', nombre.translate(LETRAS)).encode('ascii', 'ignore').decode()
    s = re.sub(r'[^a-z ]', ' ', s.lower())
    return ' '.join(s.split())


def cola(texto, campo, defecto=None):
    m = re.search(r'\.\.' + campo + r"=('?)([^.,']*)\1", texto)
    return m.group(2) if m else defecto


def leer(ruta=RUTA):
    filas = []
    with open(ruta, encoding='utf-8', newline='') as f:
        lineas = f.read().split('\n')
    for i, l in enumerate(lineas):
        m = LINEA.search(l)
        if not m:
            continue
        attrs = dict(re.findall(r'(\w+): (\d+)', m.group('attrs')))
        c = m.group('cola')
        filas.append({
            'linea': i, 'nombre': m.group('nombre'), 'apodo': m.group('apodo'),
            'edad': int(m.group('edad')), 'peso': m.group('peso'),
            'liga': cola(c, 'leagueTag', ''), 'rank': int(cola(c, 'rank', '99')),
            'v': int(cola(c, 'wins', '0')), 'd': int(cola(c, 'losses', '0')),
            'e': int(cola(c, 'draws', '0')), 'ko': int(cola(c, 'kos', '0')), 'sub': int(cola(c, 'subs', '0')),
            'attrs': {k: int(v) for k, v in attrs.items()},
            'nivel': sum(int(attrs[k]) for k in ['striking', 'grappling', 'submissions', 'takedownDefense',
                                                  'power', 'cardio', 'chin', 'fightIq']) / 8,
        })
    return filas, lineas
