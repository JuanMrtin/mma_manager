"""Escribe tool/ligero/manual_PESO.tsv para los pesos que solo se repasan en el
circuito español: los de la AFL y WOW que no salen en ninguna fuente.

- Si es un nombre cambiado de alguien del circuito (RENOMBRES, revisados a
  mano uno a uno: el parecido automático confunde "Daniel Oriolo" con Daniel
  Murillo), pasa al real; si el real ya está en la base, es un duplicado y se
  borra.
- Si su nombre está en alguna ficha del circuito o en Fight Matrix, se queda.
- Si no, no hay rastro de él en ningún cartel del circuito desde 2023 ni en
  Fight Matrix: se borra, como los inventados de la AFL y WOW del ligero y el
  pluma.

Uso (después de cruzar.py, antes de aplicar.py):
    python tool/ligero/manual_espanoles.py CARPETA PESO
"""
import csv
import glob
import os
import sys

import base

AQUI = os.path.dirname(os.path.abspath(__file__))

# Nombre en la base → nombre real (de su ficha de Sherdog o de Fight Matrix).
RENOMBRES = {
    # mosca
    'Marc Cabreras': 'Marc Cabrera Roman', 'Eric Garcés': 'Eric Garcia', 'Fabrizio Zapatta': 'Fabrizzio Zapata',
    'Rafael Amaros': 'Rafael Amaro', 'Cherif Laroussi': 'Cheriff Larossi', 'Isaac Gabarro': 'Isaac Gabarri',
    'Allan Ruizo': 'Allan Ruiz', 'Javier Segoviano': 'Javier Segovia', 'Imad Larabia': 'Imad Larabi',
    'Isai Villamor': 'Isai Villamur', 'Jose Berrajete': 'Jose Berrajet',
    # gallo
    'Roger Blanquer': 'Roger Blanque', 'Alberto del Campillo': 'Alberto del Campo',
    'Juanja Falcones': 'Juan Javier Falcon', 'Noa Carusso': 'Noa Caruso', 'Adrian Naranja': 'Adrian Naranjo',
    'Mohamad El Karchouni': 'Mohamed El Karchouh', 'Akhmed Amalov': 'Akhmad Amaev', 'José Gilartes': 'Jose Gilarte',
    'Kakha Kortkhonidze': 'Kakha Kortkhonjia', 'Alex Sanchis': 'Alex Sanches',
    # wélter
    'Juanma Suaréz': 'Juan Manuel Suarez', 'Lionel Padillo': 'Lionel Padilla', 'Diego G. Levantino': 'Diego Levante',
    'Leonardo Damiano': 'Leonardo Damiani', 'Ayman Zekhnina': 'Ayman Zekhnini', 'Rafo Manukov': 'Rafayel Manukyan',
    'Karson Koen': 'Karson Koe', 'Mouslim Saidoulov': 'Mouslim Saidoulaiev', 'Apollo Gomez': 'Apollo Gomes',
    'Willmar Quiroga': 'Willmar Quirama', 'Manuel Lanciotti': 'Manuel Lancioli', 'Dorian Jimena': 'Dorian Jimenez',
    'Jeffry Batisto': 'Jefferson Batista', 'Wemerson Vitoro': 'Wemerson Vitor Fernandes Lima',
    'Theo Pinos': 'Theo Pino Alvarez',
    # medio
    'Joan Arasteo': 'Joan Arastey', 'Guillermo Gascón': 'Guillermo Gasca',
    'Jose Augusto Aguilera': 'Jose Augusto Aguilar', 'David Matias': 'David Matas',
    'Carlos Gallardo Morena': 'Carlos Gallardo Moreno', 'Adonys Monteros': 'Adonis Montero',
    'Alvaro Ruizo': 'Alvaro Ruiz', 'Jorge Simoens': 'Jorge Simoes', 'Yunus Emre Batano': 'Yunus Emre Batan',
    'Geison Santaner': 'Geison Santana Moreno', 'Bruno Carvalhal': 'Bruno Carvalho',
    'Cristian Valenciano': 'Cristian Valencia Gomez', 'Luis Reboredas': 'Luis Reboredo Coronado',
    'Lee Hammell': 'Lee Hammond', 'Angel Bellucce': 'Angel Gabriel Bellucci',
    # semipesado
    'Antonio Fofirco': 'Antonio Fofirca', 'Daniel Laderas': 'Daniel Ladero Gartner', 'Arkaitz Ramaz': 'Arkaitz Ramos',
    'Klim Gusakov': 'Klim Gusiev', 'Pedro Enrique Diaz': 'Pedro Henrique Dias', 'Amas TJota': 'Amas T.J.',
    # pesado
    'Amiran Lipartelidze': 'Amiran Liparteliani Jamburidze',
}
# La misma persona aunque la base le diera otro récord, comprobado a mano.
FORZADOS = {
    # Peleó por el título del gallo de la AFL en 2024; pelea en el mosca y lleva
    # 19-11, no 6-4.
    'mosca': [('Marco Beltrán', 'Marco Beltran', 'renombrar', 'FLY', '', 'Sherdog: mosca, 19-11; la base le daba 6-4')],
    # Amateurs en Sherdog, con récord profesional inventado en WOW (5-1 y 7-5):
    # a la AFL con 0-0, como los del ligero. Richard Proano es del gallo, ya
    # aplicado; va aquí para no repasarlo entero.
    'medio': [('Oliver Buendía', 'Oliver Buendia', 'amateur', '', 'AFL', 'Sherdog: amateur; la base le daba 5-1 en WOW'),
              ('Richard Proano', 'Richard Proano', 'amateur', '', 'AFL', 'Sherdog: amateur; la base le daba 7-5 en WOW')],
    # Se parecía a Alexander Mateo, pero no es un nombre cambiado: no hay rastro.
    'welter': [('Alexander Mikaelo', '', 'borrar', '', '', 'Sin rastro en ningún cartel del circuito desde 2023 ni en Fight Matrix')],
}
CODIGO = {'Flyweight': 'FLY', 'Strawweight': 'FLY', 'Bantamweight': 'BW', 'Featherweight': 'FW', 'Lightweight': 'LW',
          'Welterweight': 'WW', 'Middleweight': 'MW', 'Light Heavyweight': 'LHW', 'Heavyweight': 'HW'}


def main():
    carpeta, peso = sys.argv[1], sys.argv[2]
    os.chdir(os.path.join(AQUI, '..', '..'))
    clase = base.PESOS[peso]
    filas, _ = base.leer()
    en_base = {}
    for f in filas:
        en_base.setdefault(base.normal(f['nombre']), []).append(f)
    fichas = {base.normal(r['nombre']): r for ruta in glob.glob(os.path.join(carpeta, 'fichas_*.tsv'))
              for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t')}
    fm = set()
    for ruta in glob.glob(os.path.join(carpeta, '..', 'fm_lista_*.tsv')) + glob.glob(os.path.join(carpeta, 'fm_fichas.tsv')):
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            fm.add(base.normal(r['nombre']))
    plan = list(csv.DictReader(open(os.path.join(carpeta, 'plan.tsv'), encoding='utf-8'), delimiter='\t'))
    salida = list(FORZADOS.get(peso, []))
    for p in plan:
        if p['accion'] != 'sin_fuente' or p['base_liga'] not in ('AFL', 'WOW'):
            continue
        n = p['base_nombre']
        if n in RENOMBRES:
            real = RENOMBRES[n]
            otros = [f for f in en_base.get(base.normal(real), []) if f['nombre'] != n]
            if otros:
                salida.append((n, real, 'borrar', '', '', 'Duplicado: es ' + real))
                continue
            f = fichas.get(base.normal(real))
            codigo = CODIGO.get(f['clase'], '') if f else ''
            codigo = '' if codigo and base.PESOS[peso]['sherdog'] in (f['clase'],) else codigo
            salida.append((n, real, 'renombrar', codigo, '', 'Nombre cambiado: ' + (
                f"Sherdog {f['clase'] or 'sin peso'}, {f['v']}-{f['d']}" if f else 'Fight Matrix')))
        elif base.normal(n) in fichas or base.normal(n) in fm:
            continue
        else:
            salida.append((n, '', 'borrar', '', '', 'Sin rastro en ningún cartel del circuito desde 2023 ni en Fight Matrix'))
    ruta = os.path.join(AQUI, f'manual_{peso}.tsv')
    with open(ruta, 'w', encoding='utf-8') as o:
        o.write('base\treal\taccion\tpeso\tliga\tnota\n')
        for fila in salida:
            o.write('\t'.join(fila) + '\n')
    print(peso, clase['clase'], len(salida), 'decisiones:', sum(1 for s in salida if s[2] == 'renombrar'), 'renombres,',
          sum(1 for s in salida if s[2] == 'borrar' and s[1]), 'duplicados,',
          sum(1 for s in salida if s[2] == 'borrar' and not s[1]), 'sin rastro')


if __name__ == '__main__':
    main()
