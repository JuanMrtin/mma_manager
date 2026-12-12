"""Lo propio del peso mosca para aplicar.py (primera pasada entera, noviembre de
2026). El jugador: "arregla, añade y corrige los pesos que faltan por repasar,
uno a uno, como hemos hecho antes". Sustituye a la configuración de la pasada
de los españoles (espanoles.py), que solo tocó el circuito español.

El juego no tiene paja: los de 115 libras van al mosca (base.PESOS). Y la ONE
llama "strawweight" a sus 125 libras: en Sherdog y en Fight Matrix es mosca.
"""

CONFIG_MOSCA = {
    # Campeones según su última pelea profesional por el título en los carteles
    # de 2024-26 (tool/ligero/titulos.py), solo de hombres: el título mosca de
    # la PFL es femenino, y los últimos de Oktagon, DEEP (Jewels) y Jungle Fight
    # también. Ryoga Arimoto sigue en Shooto: cayó en el Road to UFC.
    'campeones': {
        'UFA': 'Joshua Van',
        'ONE': 'Joshua Pacio',
        'RIZIN': 'Tony Laramie',
        'ACA': 'Anatoliy Kondratyev',
        'OKT': 'Zhalgas Zhumagulov',
        'CW': 'Nicolas Leblond',
        'SHO': 'Ryoga Arimoto',
        'ABYSS': 'Yutaro Muramoto',
        'BKC': 'Sung Hoon Woo',
        'SLV': 'Wagner Reis',
        'HXM': 'Leopold Goi',
        'GWR': 'Muhidin Abubakar',
        'CFF': 'Xhelal Lleshi',
        'PNK': 'Ryusei Tokida',
        'NZF': 'Elaman Sayassatov',
        'JSK': 'Zayundin Suleymanov',
        'SHB': 'Yan Teixeira',
        'ARS': 'Temerlan Azizov',
        'ALP': 'Aslan Utegaliev',
        'OPF': 'Gadzhimurad Gairbekov',
        # Vacantes (hace de campeón el mejor): la PFL no tiene mosca masculino;
        # Muhammad Mokaev, campeón de Brave, pelea ya en el gallo de WOW; los de
        # la LFA (Marcos Degli), Fury (Paris Moran), Road FC (Jung Hyun Lee) y
        # WOW (Fabià Sintes) se fueron a la UFC, la Contender o Rizin.
    },
    # La misma persona aunque el récord de la base no cuadre (estaba inventado
    # o desfasado), comprobado en su ficha: Joseph Morales (14-3, UFC Fight
    # Night 288), Jesús Santos Aguilar (12-4, de Combate a la UFC), Jimmy Flick
    # (17-9) y David Dvořák, el mosca de Oktagon (22-8): la base lo tenía en el
    # medio con 11-3, y no hay otro David Dvořák.
    # Y Hideo Tokoro (36-34): Sherdog lo pone ya en el gallo, pero es él.
    'mismo': {'Joseph Morales', 'Jesus Santos Aguilar', 'Jimmy Flick', 'David Dvořák', 'Hideo Tokoro'},
    'no_cambiar_peso': set(),
    # Mansur Malachiev peleó en julio de 2026 por el título de la ONE de 125
    # libras (la "paja" de la ONE); Sherdog le sigue poniendo gallo.
    'forzar_peso': {'Mansur Malachiev'},
    'destino': {},
    # Se quedan con el nombre de la UFC; el récord, el de Fight Matrix.
    'no_renombrar': {"Lone'er Kavanagh", 'Ramazan Temirov'},
    'no_alta': {'Loneer Kavanagh', 'Ramazonbek Temirov'},
    # Ranking oficial de la UFC, 12-11-2026 (ufc.com, primer bloque), con los
    # nombres de la base.
    'ufa_top': ['Alexandre Pantoja', 'Manel Kape', 'Brandon Royval', 'Tatsuro Taira', 'Kyoji Horiguchi',
                "Lone'er Kavanagh", 'Asu Almabayev', 'Brandon Moreno', 'Amir Albazi', 'Ramazan Temirov',
                'Tim Elliott', 'Steve Erceg', 'Su Mudaerji', 'Charles Johnson', 'Tagir Ulanbekov'],
    'titulo': 'PESO MOSCA, PRIMERA PASADA ENTERA (noviembre de 2026)',
    # A la vara de medir de Fight Matrix, la del ligero.
    'renivelar': True,
    'ancla': 'Lightweight (155 lbs)',
}
