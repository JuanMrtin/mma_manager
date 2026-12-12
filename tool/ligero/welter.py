"""Lo propio del peso wélter para aplicar.py (primera pasada entera, noviembre
de 2026). El jugador: "ahora vamos con el peso wélter, igual que los otros
dos, añade el máximo, reales los peleadores y no te olvides de los españoles".

Sustituye a la configuración de la pasada de los españoles (espanoles.py), que
solo tocó el circuito español.
"""

CONFIG_WELTER = {
    # Campeones del wélter según la última pelea profesional por el título de
    # cada promotora en sus carteles de 2024-26 (tool/ligero/titulos.py). Los
    # cinturones de 2026 de Cage Warriors, FNC y Fury son amateur (sus
    # ganadores son 0-0 como profesionales): cuenta el último profesional.
    # Vacantes, porque su último campeón pelea ya en otra parte (hace de campeón
    # el mejor): Cage Warriors (Sean Clancy Jr. ganó en la Contender y firma con
    # la UFA), Hexagone (Oualy Tandia) y la LFA (Jonathan Piersma) pelean en la
    # PFL, y los UAE Warriors (Khotam Boynazarov pelea en Mangu).
    'campeones': {
        'UFA': 'Islam Makhachev',
        'PFL': 'Thad Jean',
        # El "lightweight" de la ONE es a 170 libras: el wélter.
        'ONE': 'Tye Ruotolo',
        'ACA': 'Zhakshylyk Myrzabekov',
        'KOC': 'Adrian Bartosiński',
        'OKT': 'Amiran Gogoladze',
        'AMC': 'Alexander Sarnavskiy',
        'BKC': 'Jun Seo Choi',
        'ABYSS': 'Ibuki Shimada',
        'FNT': 'Kamil Kraska',
        'FUR': 'Dilano Taylor',
        'JSK': 'Mulatebieke Aili',
        'SLV': 'Fabricio Jonas da Silva Martins',
        'SFC': 'Tae Young Yoon',
        'SHO': 'Ryuichiro Sumimura',
    },
    # La misma persona aunque el récord de la base no cuadre (estaba inventado):
    # Masayuki Kikuiri pelea en Pancrase (12-4; la base, 14-4 en la PFL); los de
    # la PFL, con su récord real en la PFL; Li Jingliang es 19-9, no 23-12; y
    # veteranos conocidos con muchas más peleas de las que les daba la base
    # (Norman Parke, 32-7; Hayato Sakurai, 38-13; Magomed Magomedkerimov, 34-6).
    # Revisado nombre a nombre. Los de nombre corriente (Sergey
    # Romanov, Vladimir Ivanov) y los que en Fight Matrix son novatos (0-1, 1-2),
    # no: son otras personas.
    'mismo': {
        'Masayuki Kikuiri', 'Florim Zendeli', 'James Vake', 'Franco Tenaglia', 'Giannis Bachar',
        'Li Jingliang', 'Rustam Khabilov', 'Masanori Kanehara', 'Takahiro Ashida', 'Kazuo Misaki',
        'Hernani Perpetuo', 'Matthew Semelsberger', 'Norman Parke', 'Hayato Sakurai',
        'Magomed Magomedkerimov', 'Murad Machaev', 'Jared Gooden', 'Abner Lloveras', 'Takeshi Inoue',
        'Maxim Butorin', 'Ibragim Tibilov', 'Yuki Kawana', 'Daiki Hata', 'Ryuta Sakurai',
        'Takumi Nakayama', 'Mikhail Ragozin', 'Alexey Makhno', 'Agilan Thani',
    },
    # Otra persona con el mismo nombre: el Isaac Moreno de la base es un
    # amateur español del mosca; el de Fight Matrix, un estadounidense 9-0 de
    # la Contender. El récord no lo delata (en la base es 0-0).
    'no_cambiar_peso': {'Isaac Moreno'},
    # Pelean ya en el wélter aunque Sherdog los siga poniendo en su peso de
    # antes: Sarnavskiy ganó el título del wélter de AMC el 4-11-2026; Soldic
    # pelea en el wélter de la UFC.
    'forzar_peso': {'Alexander Sarnavskiy', 'Roberto Soldic'},
    'destino': {},
    'no_renombrar': set(),
    'no_alta': set(),
    # Ranking oficial de la UFC, 10-11-2026 (ufc.com, primer bloque), con los
    # nombres de la base: "Uroš Medić" es Uros Medic.
    'ufa_top': ['Ian Machado Garry', 'Carlos Prates', 'Michael Morales', 'Jack Della Maddalena',
                'Gabriel Bonfim', 'Sean Brady', 'Belal Muhammad', 'Leon Edwards', 'Mike Malott',
                'Kamaru Usman', 'Uros Medic', 'Yaroslav Amosov', 'Joaquin Buckley', 'Daniel Rodriguez',
                'Kevin Holland'],
    'titulo': 'PESO WÉLTER, PRIMERA PASADA ENTERA (noviembre de 2026)',
    # El wélter estaba en la escala antigua, salvo el circuito español: se pasa
    # a la vara de medir de Fight Matrix, la del ligero y el pluma.
    'renivelar': True,
    'ancla': 'Lightweight (155 lbs)',
}
