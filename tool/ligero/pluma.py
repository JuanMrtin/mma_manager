"""Lo propio del peso pluma para aplicar.py (primera pasada, noviembre de 2026)."""

CONFIG_PLUMA = {
    # Campeones del pluma según la última pelea profesional por el título de cada
    # promotora en sus carteles de 2024-26 (tool/ligero/titulos.py). Las ligas que
    # no están aquí conservan el suyo, o hace de campeón el mejor.
    'campeones': {
        'UFA': 'Alexander Volkanovski',
        # La PFC: el último título mundial masculino (2024). El de Islam Reda es
        # de la PFL MENA, y las de Cyborg son peleas de mujeres.
        'PFL': 'Timur Khizriev',
        'ONE': 'Elbek Alyshov', 'RIZIN': 'Rajabali Shaidullaev', 'ACA': 'Islam Omarov',
        'KOC': 'Patryk Kaczmarczyk', 'OKT': 'Mochamed Machaev', 'CW': 'Nik Bagley',
        'SHO': 'Tateo Iida', 'ABYSS': 'Arata Mizuno', 'SFC': 'Yryskeldi Duisheev',
        'WOW': 'Ze Machado', 'FNT': 'Eduard Kexel', 'SLV': 'Emerson Augusto',
        'BKC': 'Seong Hyeok Bang', 'HXM': 'Nika Kobakhidze', 'JSK': 'Jizheng Wang',
        'GWR': 'Sylvester Chipfumbu',
        # Sin campeón profesional reciente, o se fue a otra liga, y hace de
        # campeón el mejor: AFL (sus títulos de 2025-26 son amateur), Fury
        # (Carlos Calderon debutó en la UFC en noviembre), LGA (Erick Visconde
        # ganó en la Contender Series), AMK (el de 2024, Tumer Ondar, pelea en
        # el ligero; Gleb Khabibullin, su campeón en la base, pelea en la ACA).
        'AMC': None,
    },
    # La misma persona aunque la base le diera más victorias o derrotas de las
    # que tiene: Nik Bagley (campeón de Cage Warriors, 10-1, no 12-2) y Teruto
    # Ishihara (14-15, no 17-10).
    'mismo': {'Nik Bagley', 'Teruto Ishihara'},
    # Fight Matrix lo clasifica en el pluma y pelea en él en FNC; Sherdog lo
    # deja en el ligero y la base lo tenía en el pesado.
    'forzar_peso': {'Antun Racic'},
    # Un campeón se queda en su liga aunque haya hecho una pelea suelta en otra,
    # como Juri Ohara en el ligero.
    'destino': {'Arata Mizuno': 'ABYSS'},
    # Michał Domin ya lleva su nombre real.
    'no_renombrar': {'Michał Domin'},
    # Ya están en la base con el nombre con el que pelean: Fight Matrix llama
    # "Jose Mariscal" a Chepe Mariscal.
    'no_alta': {'Jose Mariscal'},
    # Ranking oficial de la UFC, 3-11-2026 (ufc.com, primer bloque), con los
    # nombres de la base: Patricio Freire es "Patricio Pitbull" en ufc.com.
    'ufa_top': ['Movsar Evloev', 'Diego Lopes', 'Lerone Murphy', 'Aljamain Sterling', 'Jean Silva',
                'Arnold Allen', 'Yair Rodriguez', 'Youssef Zalal', 'Kevin Vallejos', 'Steve Garcia',
                'Aaron Pico', 'Melquizael Costa', 'Brian Ortega', 'Patricio Freire', 'David Onama'],
    'titulo': 'PESO PLUMA, PRIMERA PASADA (noviembre de 2026)',
    # El pluma estaba en la escala antigua (la UFA, en 85 de media): se pasa a la
    # vara de medir de Fight Matrix, la misma del ligero.
    'renivelar': True,
    # Las ligas sin nadie con puntos en el pluma (M-2, Combate, AKO...) se
    # ponen a su nivel del ligero, ya medido.
    'ancla': 'Lightweight (155 lbs)',
}
