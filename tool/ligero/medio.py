"""Lo propio del peso medio para aplicar.py (primera pasada entera, noviembre de
2026). El jugador: "ahora vamos con el peso medio, igual que venimos
haciendo". Sustituye a la configuración de la pasada de los españoles
(espanoles.py), que solo tocó el circuito español.
"""

CONFIG_MEDIO = {
    # Campeones del medio según la última pelea profesional por el título de
    # cada promotora en sus carteles de 2024-26 (tool/ligero/titulos.py).
    'campeones': {
        'UFA': 'Sean Strickland',
        'PFL': 'Johnny Eblen',
        'ACA': 'Malik Abdurakhmanov',
        'KOC': 'Piotr Kuberski',
        'OKT': 'Krzysztof Jotko',
        'CW': 'Gustavo Sousa',
        'LGA': 'Jake Woodley',
        'SLV': 'Oton Jasse',
        'FNT': 'Djani Barbir',
        'SHO': 'Taiga Iwasaki',
        'BKC': 'Il Hak Oh',
        # Vacantes, porque su campeón pelea ya en otra parte o no pelea (hace de
        # campeón el mejor): Hexagone (Matthieu Letho Duclos está en la UFC) y
        # Fury (Adam Vigil no pelea desde 2024), y el Road FC (In Su Hwang ganó en
        # la Contender y firma con la UFA). Los títulos del medio de WOW y
        # DEEP de 2024-26 son amateur: siguen los campeones de la base.
        # El último título profesional de la AFL en el medio (abril de 2025).
        'AFL': 'Joan Arastey',
    },
    # La misma persona aunque el récord de la base no cuadre (estaba inventado o
    # desfasado), revisado nombre a nombre: Krzysztof Jotko es el campeón de
    # Oktagon (30-6; la base, 26-8 en KSW); Andrew Sanchez (13-9 en la PFL),
    # Mikhail Ragozin (25-7 en la RCC) y los demás, con nombres poco corrientes.
    # Los que en Fight Matrix son novatos (1-1, 0-1) y los de nombre corriente
    # (Magomed Magomedov, Gabriel Ramos) son otras personas.
    'mismo': {
        'Andrew Sanchez', 'Mikhail Ragozin', 'Krzysztof Jotko', 'Julio Cesar Spadaccini', 'César Almeida',
        'Dario Bellandi', 'Paddy McCorry', 'Aliaskhab Khizriev', 'Ivan Gnizditskiy', 'Khalid Murtazaliev',
        'Hamza Kooheji', 'Yoshiyuki Yoshida', 'Tomasz Drwal', 'Agilan Thani', 'Ruslan Emilbek Uulu',
        'Husein Kushagov', 'Kiyotaka Shimizu', 'Dmitry Samoilov',
    },
    # Otra persona con el mismo nombre: el Gustavo Rocha de la base es un
    # amateur del gallo de la AFL; el de Fight Matrix, un 6-3 del medio de la LFA.
    'no_cambiar_peso': {'Gustavo Rocha'},
    'forzar_peso': set(),
    'destino': {},
    'no_renombrar': set(),
    'no_alta': set(),
    # Ranking oficial de la UFC, 11-11-2026 (ufc.com, primer bloque), con los
    # nombres de Fight Matrix: "Shara Magomedov" es Sharabutdin Magomedov.
    'ufa_top': ['Khamzat Chimaev', 'Dricus Du Plessis', 'Nassourdine Imavov', 'Brendan Allen', 'Caio Borralho',
                'Joe Pyfer', 'Gregory Rodrigues', 'Anthony Hernandez', 'Israel Adesanya', 'Christian Leroy Duncan',
                'Abus Magomedov', 'Jared Cannonier', 'Ikram Aliskerov', 'Bo Nickal', 'Sharabutdin Magomedov'],
    'titulo': 'PESO MEDIO, PRIMERA PASADA ENTERA (noviembre de 2026)',
    # El medio estaba en la escala antigua, salvo el circuito español: se pasa a
    # la vara de medir de Fight Matrix, la del ligero, el pluma y el wélter.
    'renivelar': True,
    'ancla': 'Lightweight (155 lbs)',
}
