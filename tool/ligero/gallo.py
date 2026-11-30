"""Lo propio del peso gallo para aplicar.py (primera pasada entera, noviembre de
2026). El jugador: "arregla, añade y corrige los pesos que faltan por repasar,
uno a uno, como hemos hecho antes". Sustituye a la configuración de la pasada
de los españoles (espanoles.py), que solo tocó el circuito español.

La ONE llama "flyweight" a sus 135 libras: en Sherdog y en Fight Matrix es gallo.
"""

CONFIG_GALLO = {
    # Campeones según su última pelea profesional por el título en los carteles
    # de 2024-26 (tool/ligero/titulos.py), solo de hombres (los últimos de
    # Oktagon, KSW, Jungle Fight, la LFA, CFFC, DEEP y OFC son femeninos).
    'campeones': {
        'UFA': 'Petr Yan',
        # El último título del gallo de la PFL (MENA, diciembre de 2025). El
        # ganador del torneo de 2025, Marcirley Alves, pelea ya en el pluma.
        'PFL': 'Nawras Abzakh',
        'ONE': 'Avazbek Kholmirzaev',
        'RIZIN': 'Danny Sabatello',
        'ACA': 'Josiel Silva',
        'KOC': 'Vitalii Yakymenko',
        'OKT': 'Igor Severino',
        'CW': 'Weslley Maia',
        'LGA': 'Rafael Pereira',
        # Campeón de FNC desde 2025; la base lo tenía en el pluma de KSW.
        'FNT': 'Miljan Zdravkovic',
        'SHO': 'Haruki Kawakita',
        'SFC': 'Hyun Woo Kim',
        'BKC': 'Jae Woong Kim',
        'JSK': 'Jimuwusha',
        'NZF': 'Sairan Sagyndykov',
        'ARS': 'Aboubakar Younousov',
        'ALP': 'Bekzat Zhassiya',
        'SLV': 'Tiago Pereira',
        'OPF': 'Sergey Shishkin',
        'PNK': 'Nahoru Miyagi',
        'CFF': 'Lucas Seibert',
        # Campeón del gallo de Fury desde 2025; la base lo tenía en el mosca.
        'FUR': 'Abdul Kamara',
        'SHB': 'Joshuah Magalhaes',
        # Vacantes (hace de campeón el mejor): el de DEEP (Jinnosuke Kashimura)
        # pelea ya en Rizin; los de los UAE Warriors (Asaf Chopurov), Brave
        # (Borislav Nikolic) y WOW (Hecher Sosa) en la UFC; el de Hexagone
        # (Baris Adiguzel) en la PFL. La AFL no tiene título profesional del
        # gallo desde 2024 (Daniel Requeijo pelea en el pluma).
    },
    # La misma persona aunque el récord de la base no cuadre (desfasado o
    # inventado), comprobado en su ficha: Rani Yahya y Victor Henry, de la UFC;
    # Bryce Meredith y Edgars Skrīvers, de la PFL.
    'mismo': {'Rani Yahya', 'Victor Henry', 'Bryce Meredith', 'Edgars Skrīvers'},
    'no_cambiar_peso': set(),
    'forzar_peso': set(),
    'destino': {},
    # Se queda con el nombre de la UFC.
    'no_renombrar': {"Sean O'Malley"},
    'no_alta': {'Sean OMalley'},
    # Ranking oficial de la UFC, 12-11-2026 (ufc.com, primer bloque), con los
    # nombres de la base. Bryce Mitchell ha bajado del pluma.
    'ufa_top': ['Merab Dvalishvili', "Sean O'Malley", 'Song Yadong', 'Umar Nurmagomedov', 'Mario Bautista',
                'Cory Sandhagen', 'Payton Talbott', 'David Martinez', 'Aiemann Zahabi', 'Raul Rosas Jr.',
                'Marlon Vera', 'Deiveson Figueiredo', 'Marcus McGhee', 'Raoni Barcelos', 'Bryce Mitchell'],
    'titulo': 'PESO GALLO, PRIMERA PASADA ENTERA (noviembre de 2026)',
    # A la vara de medir de Fight Matrix, la del ligero.
    'renivelar': True,
    'ancla': 'Lightweight (155 lbs)',
}
