"""Los mejores de la historia de cada deporte y sus salones de la fama.

Aquí van con su nombre real, que es como se comprueban los datos. Al juego salen
retocados, igual que los de la base (lib/historicos.dart, generado), y los
reales van en el paquete de la comunidad (retocar.py paquete).

Uso (desde la raíz del repo):
    python tool/nombres/historicos.py

Datos comprobados en diciembre de 2026. Los salones, contra su lista oficial o
la de Wikipedia; solo hay salón donde existe de verdad. Lo que no se sabe con
seguridad no lleva cifra.
"""
import csv
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import retocar as R  # noqa: E402

AQUI = os.path.dirname(os.path.abspath(__file__))
TSV = os.path.join(AQUI, 'historicos.tsv')
DART = os.path.join(AQUI, '..', '..', 'lib', 'historicos.dart')


def L(nombre, pais, oros=0, mundiales=0, nota=''):
    return (nombre, pais, oros, mundiales, nota)


# None es la jaula. El orden es el de la lista: el primero, el mejor.
MEJORES = {
    None: [
        L('Jon Jones', 'EE.UU.', nota='Campeón del semipesado y del pesado.'),
        L('Georges St-Pierre', 'Canadá', nota='Campeón del wélter y del medio.'),
        L('Anderson Silva', 'Brasil', nota='Dieciséis victorias seguidas en la grande.'),
        L('Fedor Emelianenko', 'Rusia', nota='Rey de los pesados en Japón: casi diez años sin perder.'),
        L('Khabib Nurmagomedov', 'Rusia', nota='Se retiró con 29-0.'),
        L('Demetrious Johnson', 'EE.UU.', nota='Once defensas seguidas en el mosca.'),
        L('Islam Makhachev', 'Rusia', nota='Campeón del ligero y del wélter.'),
        L('Alexander Volkanovski', 'Australia', nota='Campeón del pluma en dos etapas.'),
        L('Jose Aldo', 'Brasil', nota='Rey del pluma durante años.'),
        L('Amanda Nunes', 'Brasil', nota='Campeona en dos divisiones.'),
    ],
    'boxeo': [
        L('Muhammad Ali', 'EE.UU.', nota='Tres veces campeón del mundo del peso pesado.'),
        L('Sugar Ray Robinson', 'EE.UU.', nota='Campeón del wélter y cinco veces del medio.'),
        L('Joe Louis', 'EE.UU.', nota='Veinticinco defensas del peso pesado.'),
        L('Manny Pacquiao', 'Filipinas', nota='Campeón en ocho divisiones.'),
        L('Henry Armstrong', 'EE.UU.', nota='Tres cinturones a la vez en tres pesos.'),
        L('Roberto Duran', 'Panamá', nota='Campeón en cuatro divisiones.'),
        L('Willie Pep', 'EE.UU.', nota='El pluma al que casi no se podía tocar.'),
        L('Floyd Mayweather', 'EE.UU.', nota='Se retiró con 50-0.'),
        L('Sugar Ray Leonard', 'EE.UU.', nota='Campeón en cinco divisiones.'),
        L('Rocky Marciano', 'EE.UU.', nota='Se retiró con 49-0.'),
        L('Julio Cesar Chavez', 'México', nota='Campeón en tres divisiones.'),
        L('Mike Tyson', 'EE.UU.', nota='El campeón del peso pesado más joven de la historia.'),
    ],
    'sinGuantes': [
        L('Tom Cribb', 'Reino Unido', nota='Campeón de Inglaterra a puño limpio.'),
        L('Jem Mace', 'Reino Unido', nota='Campeón sin guantes y padre del boxeo con ellos.'),
        L('John L. Sullivan', 'EE.UU.', nota='El último gran campeón a puño limpio.'),
        L('Daniel Mendoza', 'Reino Unido', nota='El primero que peleó con técnica.'),
        L('Tom Sayers', 'Reino Unido', nota='Su pelea contra un americano paralizó el país.'),
    ],
    'kickboxing': [
        L('Ernesto Hoost', 'Países Bajos', nota='Cuatro Grand Prix mundiales.'),
        L('Semmy Schilt', 'Países Bajos', nota='Cuatro Grand Prix mundiales.'),
        L('Peter Aerts', 'Países Bajos', nota='Tres Grand Prix mundiales.'),
        L('Rico Verhoeven', 'Países Bajos', nota='Reinó muchos años entre los pesados.'),
        L('Remy Bonjasky', 'Países Bajos', nota='Tres Grand Prix mundiales.'),
        L('Giorgio Petrosyan', 'Italia', nota='El más fino de los pesos medios.'),
        L('Buakaw Banchamek', 'Tailandia', nota='Dos veces campeón del torneo de 70 kilos.'),
        L('Masato Kobayashi', 'Japón', nota='Dos veces campeón del torneo de 70 kilos.'),
        L('Andy Hug', 'Suiza', nota='Ganó el Grand Prix mundial de 1996.'),
    ],
    'muayThai': [
        L('Samart Payakaroon', 'Tailandia', nota='Campeón del gran estadio en cuatro pesos y del mundo de boxeo.'),
        L('Dieselnoi Chor Thanasukarn', 'Tailandia', nota='El rey de la rodilla.'),
        L('Saenchai', 'Tailandia', nota='Campeón del gran estadio en cuatro pesos.'),
        L('Apidej Sit-Hirun', 'Tailandia', nota='La leyenda de los años sesenta.'),
        L('Namsaknoi Yudthagarngamtorn', 'Tailandia', nota='Campeón del gran estadio durante años.'),
        L('Nong-O Gaiyanghadao', 'Tailandia', nota='Campeón del estadio y de la grande de Asia.'),
        L('Karuhat Sor Supawan', 'Tailandia', nota='De los más técnicos de los noventa.'),
        L('Ramon Dekkers', 'Países Bajos', nota='El europeo que conquistó Tailandia.'),
        L('Somrak Khamsing', 'Tailandia', nota='Oro olímpico de boxeo y figura del muay thai.'),
    ],
    'sanda': [
        L('Liu Hailong', 'China', nota='El primer rey de reyes del sanda.'),
        L('Muslim Salikhov', 'Rusia', nota='Varios Mundiales y rey del sanda.'),
    ],
    'jiujitsu': [
        L('Roger Gracie', 'Brasil', mundiales=10),
        L('Marcus Almeida', 'Brasil', mundiales=13),
        L('Marcelo Garcia', 'Brasil', mundiales=5),
        L('Lucas Lepri', 'Brasil', mundiales=7),
        L('Beatriz Mesquita', 'Brasil', nota='Campeona del mundo una y otra vez.'),
        L('Leandro Lo', 'Brasil', nota='Campeón del mundo en varios pesos.'),
        L('Rafael Mendes', 'Brasil', nota='El que cambió el juego de los ligeros.'),
        L('Rubens Charles', 'Brasil', nota='Leyenda del peso pluma.'),
        L('Alexandre Ribeiro', 'Brasil', nota='Campeón del peso y del absoluto.'),
    ],
    'sinGi': [
        L('Gordon Ryan', 'EE.UU.', nota='El más dominante del grappling actual.'),
        L('Andre Galvao', 'Brasil', nota='Campeón de peso y de superpelea durante años.'),
        L('Marcelo Garcia', 'Brasil', nota='Cuatro oros en el gran torneo.'),
        L('Roger Gracie', 'Brasil', nota='Ganó su peso y el absoluto, todo por sumisión.'),
        L('Royler Gracie', 'Brasil', nota='Tres oros seguidos en el gran torneo.'),
        L('Ricardo Arona', 'Brasil', nota='Campeón de su peso y de superpelea.'),
        L('Dean Lister', 'EE.UU.', nota='El que enseñó a atacar las piernas.'),
    ],
    'libre': [
        L('Buvaisar Saitiev', 'Rusia', 3, 6),
        L('Alexander Medved', 'Bielorrusia', 3, 7),
        L('Kaori Icho', 'Japón', 4, 10),
        L('Saori Yoshida', 'Japón', 3, 13),
        L('Sergei Beloglazov', 'Rusia', 2, 6),
        L('Arsen Fadzayev', 'Rusia', 2, 6),
        L('John Smith', 'EE.UU.', 2, 4),
        L('Jordan Burroughs', 'EE.UU.', 1, 6),
        L('Dan Gable', 'EE.UU.', 1, 1),
    ],
    'greco': [
        L('Aleksandr Karelin', 'Rusia', 3, 9),
        L('Mijain Lopez', 'Cuba', 5, 5),
        L('Carl Westergren', 'Suecia', 3),
        L('Valery Rezantsev', 'Rusia', 2, 5),
        L('Hamza Yerlikaya', 'Turquía', 2),
        L('Armen Nazaryan', 'Bulgaria', 2),
        L('Roman Vlasov', 'Rusia', 2),
    ],
    'judo': [
        L('Teddy Riner', 'Francia', 3, 11),
        L('Yasuhiro Yamashita', 'Japón', 1, 4),
        L('Tadahiro Nomura', 'Japón', 3, 1),
        L('Ryoko Tani', 'Japón', 2, 7),
        L('Anton Geesink', 'Países Bajos', 1, 2),
        L('Shohei Ono', 'Japón', 2, 3),
        L('David Douillet', 'Francia', 2, 4),
        L('Kosei Inoue', 'Japón', 1, 3),
        L('Jeon Ki-young', 'Corea del Sur', 1, 3),
        L('Ingrid Berghmans', 'Bélgica', 0, 6),
        L('Masahiko Kimura', 'Japón', nota='La llave que lleva su nombre la sigue haciendo todo el mundo.'),
    ],
    'sambo': [
        L('Murat Hasanov', 'Rusia', mundiales=11),
        L('Svetlana Galyant', 'Rusia', mundiales=7),
        L('Rais Rahmatulin', 'Rusia', mundiales=7),
        L('Marina Mokhnatkina', 'Rusia', mundiales=7),
        L('Sergey Lopovok', 'Rusia', mundiales=6),
        L('Jeykhun Mammadov', 'Azerbaiyán', mundiales=6),
        L('Viktor Savinov', 'Ucrania', mundiales=6),
    ],
    'combatSambo': [
        L('Fedor Emelianenko', 'Rusia', mundiales=4),
        L('Khabib Nurmagomedov', 'Rusia', mundiales=2),
        L('Vitaly Minakov', 'Rusia', nota='Varios Mundiales y pesado invicto en la jaula.'),
        L('Yaroslav Amosov', 'Ucrania', mundiales=4),
    ],
    'karate': [
        L('Rafael Aghayev', 'Azerbaiyán', nota='Varios Mundiales y plata olímpica.'),
        L('Sandra Sanchez', 'España', 1, nota='Oro olímpico en kata.'),
        L('Ryo Kiyuna', 'Japón', 1, nota='Oro olímpico en kata.'),
        L('Luigi Busa', 'Italia', 1),
        L('Steven Da Costa', 'Francia', 1),
        L('Feryal Abdelaziz', 'Egipto', 1),
        L('Antonio Diaz', 'Venezuela', mundiales=2),
        L('Damian Quintero', 'España', nota='Plata olímpica en kata.'),
    ],
    'taekwondo': [
        L('Hadi Saei', 'Irán', 2),
        L('Chen Zhong', 'China', 2),
        L('Jung Kook-hyun', 'Corea del Sur', mundiales=4),
        L('Hwang Kyung-seon', 'Corea del Sur', 2),
        L('Jade Jones', 'Reino Unido', 2),
        L('Wu Jingyu', 'China', 2),
        L('Cha Dong-min', 'Corea del Sur', 1),
        L('Joel Gonzalez', 'España', 1),
        L('Servet Tazegul', 'Turquía', 1),
    ],
    'boxeoAmateur': [
        L('Teofilo Stevenson', 'Cuba', 3, 3),
        L('Felix Savon', 'Cuba', 3, 6),
        L('Laszlo Papp', 'Hungría', 3),
        L('Vasyl Lomachenko', 'Ucrania', 2, 2),
        L('Julio Cesar La Cruz', 'Cuba', 2),
        L('Zou Shiming', 'China', 2),
        L('Mario Kindelan', 'Cuba', 2),
        L('Hector Vinent', 'Cuba', 2),
        L('Robeisy Ramirez', 'Cuba', 2),
    ],
    'fullContact': [
        L('Bill Wallace', 'EE.UU.', nota='Se retiró como campeón sin haber perdido.'),
        L('Benny Urquidez', 'EE.UU.', nota='El pionero que todos imitaron.'),
        L('Joe Lewis', 'EE.UU.', nota='Uno de los padres del full contact.'),
        L('Don Wilson', 'EE.UU.', nota='Campeón en muchas organizaciones.'),
        L('Dominique Valera', 'Francia', nota='El pionero en Europa.'),
    ],
    'lethwei': [
        L('Dave Leduc', 'Canadá', nota='Campeón del peso abierto en Birmania.'),
        L('Tun Tun Min', 'Birmania', nota='Figura de los pesos grandes.'),
        L('Too Too', 'Birmania', nota='Ídolo en su país.'),
    ],
    'universitaria': [
        L('Cael Sanderson', 'EE.UU.', nota='Invicto en la universidad: 159-0.'),
        L('Dan Gable', 'EE.UU.', nota='Una sola derrota en la universidad.'),
        L('Pat Smith', 'EE.UU.', nota='El primero con cuatro títulos.'),
        L('Kyle Dake', 'EE.UU.', nota='Cuatro títulos en cuatro pesos distintos.'),
        L('Yianni Diakomihalis', 'EE.UU.', nota='Cuatro títulos nacionales.'),
        L('John Smith', 'EE.UU.', nota='Dos títulos nacionales.'),
        L('David Taylor', 'EE.UU.', nota='Dos títulos nacionales.'),
        L('Spencer Lee', 'EE.UU.', nota='Tres títulos nacionales.'),
    ],
    'soloSumision': [
        L('Gordon Ryan', 'EE.UU.', nota='El más dominante del grappling actual.'),
        L('Garry Tonon', 'EE.UU.', nota='Buscaba la sumisión desde cualquier sitio.'),
        L('Eddie Cummings', 'EE.UU.', nota='Pionero de las llaves de pierna.'),
        L('Craig Jones', 'Australia', nota='El de los finales por las piernas.'),
    ],
}

# (nombre del salón, miembros). Solo los que existen de verdad.
SALONES = {
    None: ('Salón de la Fama de la UFA', [
        'Royce Gracie', 'Ken Shamrock', 'Dan Severn', 'Randy Couture', 'Chuck Liddell', 'Matt Hughes', 'B.J. Penn',
        'Ronda Rousey', 'Michael Bisping', 'Georges St-Pierre', 'Daniel Cormier', 'Khabib Nurmagomedov', 'Jose Aldo',
        'Anderson Silva', 'Joanna Jedrzejczyk', 'Amanda Nunes', 'Demetrious Johnson', 'Dominick Cruz',
    ]),
    'boxeo': ('Salón de la Fama Internacional del Boxeo', [
        'Muhammad Ali', 'Sugar Ray Robinson', 'Joe Louis', 'Rocky Marciano', 'Willie Pep', 'Henry Armstrong',
        'Sugar Ray Leonard', 'Marvin Hagler', 'Roberto Duran', 'Julio Cesar Chavez', 'Mike Tyson', 'Floyd Mayweather',
        'Manny Pacquiao', 'Gennadiy Golovkin',
    ]),
    'kickboxing': ('Salón de la Fama GLORYA', ['Semmy Schilt', 'Joe Valtellini', 'Alex Pereira']),
    'jiujitsu': ('Salón de la Fama IBJJK', [
        'Roger Gracie', 'Marcelo Garcia', 'Marcus Almeida', 'Andre Galvao', 'Rafael Mendes', 'Lucas Lepri',
        'Beatriz Mesquita', 'Gabi Garcia', 'Kyra Gracie', 'Leandro Lo', 'Alexandre Ribeiro', 'Saulo Ribeiro',
    ]),
    'sinGi': ('Salón de la Fama ADKC', [
        'Roger Gracie', 'Andre Galvao', 'Marcelo Garcia', 'Royler Gracie', 'Renzo Gracie', 'Ricardo Arona',
        'Mario Sperry', 'Dean Lister', 'Rafael Mendes', 'Saulo Ribeiro', 'Alexandre Ribeiro', 'Jean Jacques Machado',
        'Ronaldo Souza', 'Fabricio Werdum',
    ]),
    'libre': ('Salón de la Fama UWV', ['Saori Yoshida', 'Kaori Icho', 'Mavlet Batirov', 'Tonya Verbeek']),
    'greco': ('Salón de la Fama UWV', ['Aleksandr Karelin', 'Pertti Ukkola', 'Gheorghe Berceanu', 'Levon Julfalakyan']),
    'judo': ('Salón de la Fama IJK', [
        'Anton Geesink', 'Yasuhiro Yamashita', 'Ryoko Tani', 'Kosei Inoue', 'Ingrid Berghmans', 'David Douillet',
        'Jeon Ki-young', 'Willem Ruska', 'Neil Adams', 'Robert Van de Walle', 'Driulis Gonzalez', 'Hitoshi Saito',
        'Ayumi Tanimoto',
    ]),
    'sambo': ('Salón de la Fama FIAZ', [
        'Murat Hasanov', 'Svetlana Galyant', 'Rais Rahmatulin', 'Marina Mokhnatkina', 'Sergey Lopovok',
        'Jeykhun Mammadov', 'Viktor Savinov', 'Huseyin Khaibulaev', 'Ilya Khlybov', 'Vladimir Shkalov',
    ]),
    'combatSambo': ('Salón de la Fama FIAZ', ['Fedor Emelianenko']),
    'taekwondo': ('Salón de la Fama WTK', ['Jung Kook-hyun', 'Chen Zhong']),
    'universitaria': ('Salón de la Fama Nacional de la Lucha', ['Dan Gable', 'John Smith', 'Cael Sanderson']),
}


def nombres_reales():
    todos = []
    for l in MEJORES.values():
        todos += [x[0] for x in l]
    for _, l in SALONES.values():
        todos += l
    return sorted(set(todos))


def retocados():
    """real -> retocado, con la misma regla que la base: quien ya está en ella
    (o en los de otros deportes) conserva su nombre del juego."""
    filas = R.leer_tsv()
    mapa = {f['real']: f['retocado'] for f in filas}
    ruta = os.path.join('tool', 'deportes', 'retocados.tsv')
    with open(ruta, encoding='utf-8') as f:
        for l in [x.rstrip('\n').split('\t') for x in f][1:]:
            mapa.setdefault(l[0], l[1])
    previos = {}
    if os.path.exists(TSV):
        with open(TSV, encoding='utf-8') as f:
            previos = {f_['real']: f_['retocado'] for f_ in csv.DictReader(f, delimiter='\t')}
    reales = list(mapa) + [n for n in nombres_reales() if n not in mapa]
    corpus = R.Corpus(reales)
    pila = R.Corpus(reales, pila=True)
    ocupados = set(mapa.values()) | set(previos.values())
    planos = {R.letras(n) for n in reales}
    out = {}
    for n in nombres_reales():
        if n in mapa:
            out[n] = mapa[n]
        elif n in previos:
            out[n] = previos[n]
        else:
            out[n] = R.retocar(n, ocupados, planos, corpus, pila)[0]
            ocupados.add(out[n])
    return out


def cadena(s):
    return "'" + s.replace('\\', '\\\\').replace("'", "\\'").replace('$', '\\$') + "'"


def dart(mapa):
    def clave(d):
        return 'null' if d is None else f'Deporte.{d}'

    out = [
        '// GENERADO por tool/nombres/historicos.py. No editar a mano.',
        '//',
        '// Los mejores de la historia de cada deporte (null, la jaula) y los salones de la',
        '// fama que existen de verdad. Con los nombres retocados: los reales van en el',
        '// paquete de la comunidad.',
        "import 'disciplinas.dart';",
        '',
        '/// Alguien que está en la historia de un deporte.',
        'class Leyenda {',
        '  final String nombre, pais, nota;',
        '',
        '  /// Oros olímpicos y títulos mundiales; 0, no se cuenta.',
        '  final int oros, mundiales;',
        "  const Leyenda(this.nombre, this.pais, {this.oros = 0, this.mundiales = 0, this.nota = ''});",
        '}',
        '',
        '/// Un salón de la fama que existe.',
        'class SalonReal {',
        '  final String nombre;',
        '  final List<String> miembros;',
        '  const SalonReal(this.nombre, this.miembros);',
        '}',
        '',
        'const Map<Deporte?, List<Leyenda>> kMejoresDeSiempre = {',
    ]
    for d, l in MEJORES.items():
        out.append(f'  {clave(d)}: [')
        for (n, pais, oros, mundiales, nota) in l:
            extra = ''
            if oros:
                extra += f', oros: {oros}'
            if mundiales:
                extra += f', mundiales: {mundiales}'
            if nota:
                extra += f', nota: {cadena(nota)}'
            out.append(f'    Leyenda({cadena(mapa[n])}, {cadena(pais)}{extra}),')
        out.append('  ],')
    out.append('};')
    out.append('')
    out.append('const Map<Deporte?, SalonReal> kSalonesDeVerdad = {')
    for d, (nombre, l) in SALONES.items():
        miembros = ', '.join(cadena(mapa[n]) for n in l)
        out.append(f'  {clave(d)}: SalonReal({cadena(nombre)}, [{miembros}]),')
    out.append('};')
    out.append('')
    return '\n'.join(out)


def main():
    mapa = retocados()
    with open(TSV, 'w', encoding='utf-8', newline='\n') as f:
        f.write('real\tretocado\n')
        for n in sorted(mapa):
            f.write(f'{n}\t{mapa[n]}\n')
    with open(DART, 'w', encoding='utf-8', newline='\n') as f:
        f.write(dart(mapa))
    print(f'{len(mapa)} nombres; {sum(len(l) for l in MEJORES.values())} leyendas')


if __name__ == '__main__':
    main()
