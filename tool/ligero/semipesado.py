"""Lo propio del semipesado para aplicar.py (primera pasada entera, noviembre de
2026). El jugador: "arregla, añade y corrige los pesos que faltan por repasar,
uno a uno, como hemos hecho antes". Sustituye a la configuración de la pasada
de los españoles (espanoles.py), que solo tocó el circuito español.
"""

CONFIG_SEMIPESADO = {
    # Campeones según su última pelea profesional por el título en los carteles
    # de 2024-26 (tool/ligero/titulos.py).
    'campeones': {
        'UFA': 'Carlos Ulberg',
        'PFL': 'Corey Anderson',
        'ACA': 'Muslim Magomedov',
        'KOC': 'Bartosz Lesko',
        # Ganó el título del semipesado de Oktagon en agosto de 2026 a Will
        # Fleury; la base lo tenía en el medio.
        'OKT': 'Makhmud Muradov',
        'CW': 'James Webb',
        'FNT': 'Jakob Nedoh',
        'BCF': 'Mohamed Said Maalem',
        'HXM': 'Bafode Gassama',
        'OPF': 'Evgeny Shalomaev',
        'CFF': 'Jon Cunningham',
        'SLV': 'Luis Henrique',
        'NZF': 'Saykhan Dzhemukhaev',
        'WOW': 'Enoc Solves Torres',
        # Vacantes (hace de campeón el mejor): los de la LFA (Lucas Fernando),
        # los UAE Warriors (Magomed Tuchalov) y Shooto Brasil (Wildemar Souza
        # Santos) pelean ya en la UFC o en la LFA, y el de ARES (Moustapha
        # Diakhate) en la PFL. La AFL no tiene título profesional desde que Enoc
        # Solves Torres subió a WOW.
    },
    # La misma persona aunque el récord de la base no cuadre (estaba inventado
    # o desfasado), comprobado en su ficha: Rasul Magomedov (10-0) y Donegi
    # Abena (1-0) pelean en la PFL en 2026; Erko Jun, aspirante al título de
    # Brave en junio; los demás, con nombre poco corriente.
    'mismo': {'Rasul Magomedov', 'Donegi Abena', 'Guilherme Cadena', 'Julius Anglickas', 'Tafon Nchukwi',
              'Karl Albrektsson', 'Kleber Silva', 'Erko Jun', 'Batraz Agnaev'},
    'no_cambiar_peso': set(),
    'forzar_peso': set(),
    'destino': {},
    # Se queda con el nombre de la UFC.
    'no_renombrar': {'Khalil Rountree Jr.'},
    'no_alta': {'Khalil Rountree'},
    # Ranking oficial de la UFC, 12-11-2026 (ufc.com, primer bloque), con los
    # nombres de la base. Reinier de Ridder ha subido del medio.
    'ufa_top': ['Magomed Ankalaev', 'Jiri Prochazka', 'Alex Pereira', 'Khalil Rountree Jr.', 'Navajo Stirling',
                'Paulo Costa', 'Dominick Reyes', 'Bogdan Guskov', 'Azamat Murzakanov', 'Robert Whittaker',
                'Jan Blachowicz', 'Abdul-Rakhman Yakhyaev', 'Alonzo Menifield', 'Reinier de Ridder', 'Nikita Krylov'],
    'titulo': 'PESO SEMIPESADO, PRIMERA PASADA ENTERA (noviembre de 2026)',
    # A la vara de medir de Fight Matrix, la del ligero.
    'renivelar': True,
    'ancla': 'Lightweight (155 lbs)',
}
