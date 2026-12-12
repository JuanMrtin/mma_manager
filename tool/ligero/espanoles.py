"""Los pesos que solo se repasan en el circuito español (noviembre de 2026).

El jugador: "céntrate en los españoles, igual que antes, el máximo". En el
mosca, el gallo, el wélter, el medio, el semipesado y el pesado entran los
españoles reales y los extranjeros del circuito, con las reglas del ligero y
el pluma, y los españoles de Fight Matrix; el resto del peso se queda como
estaba hasta que se repase entero. Los campeones, de la última pelea
profesional por el título de cada promotora (tool/ligero/titulos.py).
"""


def _config(nombre, campeones=None, no_renombrar=(), mismo=()):
    return {
        'campeones': campeones or {},
        'no_renombrar': set(no_renombrar),
        'mismo': set(mismo),
        'no_alta': set(),
        # Sin lista: la UFA de este peso se queda como estaba.
        'ufa_top': [],
        'titulo': f'PESO {nombre}: ESPAÑOLES (noviembre de 2026)',
        'renivelar': False,
        # Las altas llegan con la vara de medir de Fight Matrix; lo que ya había
        # en la AFL y WOW, de la escala antigua, se pone a su nivel del ligero.
        'anclar': ['AFL', 'WOW'],
        # Y los españoles con puntos en Fight Matrix, a su nivel uno a uno.
        'renivelar_puntos': True,
        'ancla': 'Lightweight (155 lbs)',
    }


CONFIG_ESPANOLES = {
    # Fabià Sintes ganó el de WOW en 2025 y lo defendió en marzo de 2026, pero
    # debutó en la UFC en septiembre: el de WOW, vacante, y hace de campeón el
    # mejor. Los de la AFL (Marc Cabrera, Ares Aragonés) son títulos amateur.
    'mosca': _config('MOSCA', {'WOW': None}),
    # Hecher Sosa, campeón de WOW en junio de 2025, pelea en la UFC desde marzo
    # de 2026. Se queda el campeón de la base, Muhammad Mokaev, que ganó en WOW
    # en junio. El último de la AFL, Daniel Requeijo (2024), pelea en el pluma.
    'gallo': _config('GALLO'),
    # "Alexander Mikaelo" no es Alexander Mateo: el apellido no se parece lo
    # bastante. Manuel del Valle sí es el de Fight Matrix (9-1 en Cage
    # Warriors), aunque la base le diera 12-2 en KSW.
    'welter': _config('WÉLTER', no_renombrar={'Alexander Mikaelo'}, mismo={'Manuel del Valle'}),
    # Joan Arastey ganó el de la AFL en abril de 2025.
    'medio': _config('MEDIO', {'AFL': 'Joan Arastey'}),
    # Enoc Solves Torres: campeón de la AFL (abril de 2025) y de WOW (septiembre
    # de 2025); pelea en WOW. El de la AFL hace de campeón el mejor.
    # La base le daba 26-16; Sherdog, 26-11. Es él.
    'semipesado': _config('SEMIPESADO', {'WOW': 'Enoc Solves Torres'}, mismo={'Enoc Solves Torres'}),
    'pesado': _config('PESADO'),
}
