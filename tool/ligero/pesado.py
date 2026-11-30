"""Lo propio del peso pesado para aplicar.py (primera pasada entera, noviembre de
2026). El jugador: "arregla, añade y corrige los pesos que faltan por repasar,
uno a uno, como hemos hecho antes". Sustituye a la configuración de la pasada
de los españoles (espanoles.py), que solo tocó el circuito español.
"""

CONFIG_PESADO = {
    # Campeones según su última pelea profesional por el título en los carteles
    # de 2024-26 (tool/ligero/titulos.py), y el de la UFC según su ranking.
    'campeones': {
        'UFA': 'Ciryl Gane',
        'PFL': 'Vadim Nemkov',
        'ONE': 'Anatoly Malykhin',
        'ACA': 'Alikhan Vakhaev',
        # Ganó el título de KSW en septiembre de 2026 (Phil De Fries lo dejó).
        'KOC': 'Stefan Vojcak',
        # Campeón del pesado de Oktagon desde marzo de 2025; la base lo tenía en
        # el semipesado, donde perdió con Makhmud Muradov en agosto.
        'OKT': 'Will Fleury',
        'FNT': 'Darko Stosic',
        'ABYSS': 'Taisei Sekino',
        'ALP': 'Rassul Khatayev',
        'SLV': 'Andre Miranda',
        'CFF': 'Bevon Lewis',
        'BCF': 'Pavel Dailidko',
        'NZF': 'Hali Shalawati',
        'SFC': 'Tae In Kim',
        'LGA': 'Arslan Bilalov',
        'ARS': 'Xavier Lessou',
        # Vacantes (hace de campeón el mejor): el de Fury (Anthony Wint) pelea
        # en la UFC, el de Hexagone (Adama Diop) pasó por la Contender y el de
        # OFC (Anton Vinnikov) pelea en la ACA.
    },
    # La misma persona aunque el récord de la base no cuadre (inventado o
    # desfasado), comprobado en su ficha: Anatoly Malykhin, campeón de la ONE;
    # Parker Porter y Hamdy Abdelwahab, ex de la UFC; los demás, con nombre
    # poco corriente y en su liga.
    'mismo': {'Anatoly Malykhin', 'Hamdy Abdelwahab', 'Yukinori Akazawa', 'Oleg Kubanov', 'Parker Porter',
              'Marek Samociuk', 'Denis Polekhin', 'Zaur Gadzhibabayev', 'Shinnosuke Oba'},
    'no_cambiar_peso': set(),
    'forzar_peso': set(),
    'destino': {},
    'no_renombrar': set(),
    'no_alta': set(),
    # Ranking oficial de la UFC, 12-11-2026 (ufc.com, primer bloque), con los
    # nombres de la base. Johnny Walker y Vitor Petrino han subido del
    # semipesado.
    'ufa_top': ['Tom Aspinall', 'Alexander Volkov', 'Sergei Pavlovich', 'Josh Hokit', 'Curtis Blaydes',
                'Rizvan Kuniev', 'Johnny Walker', 'Waldo Cortes Acosta', 'Vitor Petrino', 'Serghei Spivac',
                'Ante Delija', 'Valter Walker', 'Tyrell Fortune', 'Derrick Lewis', 'Aleksandar Rakic'],
    'titulo': 'PESO PESADO, PRIMERA PASADA ENTERA (noviembre de 2026)',
    # A la vara de medir de Fight Matrix, la del ligero.
    'renivelar': True,
    'ancla': 'Lightweight (155 lbs)',
}
