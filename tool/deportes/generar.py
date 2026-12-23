"""Los atletas de los otros deportes: de tool/deportes/atletas.txt (nombres
reales) a lib/atletas_banco.dart (retocados, como los de la base de MMA) y a
tool/deportes/retocados.tsv, que es de donde los coge el paquete de la comunidad
(python tool/nombres/retocar.py paquete).

    python tool/deportes/generar.py
"""
import csv
import os
import re
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.join(AQUI, '..', '..')
sys.path.insert(0, os.path.join(RAIZ, 'tool', 'nombres'))
import retocar as R  # noqa: E402

PAISES = {
    'AL': 'Albania', 'AM': 'Armenia', 'AR': 'Argentina', 'AU': 'Australia', 'AZ': 'Azerbaiyán', 'BE': 'Bélgica',
    'BG': 'Bulgaria', 'BH': 'Baréin', 'BR': 'Brasil', 'CA': 'Canadá', 'CD': 'Congo', 'CI': 'Costa de Marfil', 'CL': 'Chile',
    'CN': 'China', 'CO': 'Colombia', 'CU': 'Cuba', 'CZ': 'Chequia', 'DE': 'Alemania', 'DK': 'Dinamarca',
    'DO': 'República Dominicana', 'DZ': 'Argelia', 'EE': 'Estonia', 'EG': 'Egipto', 'ES': 'España', 'FI': 'Finlandia',
    'FR': 'Francia', 'GB': 'Reino Unido', 'GE': 'Georgia', 'GR': 'Grecia', 'HR': 'Croacia', 'HU': 'Hungría', 'IE': 'Irlanda',
    'IL': 'Israel', 'IN': 'India', 'IR': 'Irán', 'IT': 'Italia', 'JO': 'Jordania', 'JP': 'Japón', 'KG': 'Kirguistán',
    'KR': 'Corea del Sur', 'KZ': 'Kazajistán', 'LT': 'Lituania', 'MA': 'Marruecos', 'MD': 'Moldavia', 'MN': 'Mongolia',
    'MX': 'México', 'MY': 'Malasia', 'NG': 'Nigeria', 'NL': 'Países Bajos', 'NO': 'Noruega', 'NZ': 'Nueva Zelanda',
    'PE': 'Perú', 'PH': 'Filipinas', 'PL': 'Polonia', 'PR': 'Puerto Rico', 'PT': 'Portugal', 'RO': 'Rumanía', 'RS': 'Serbia',
    'RU': 'Rusia', 'SA': 'Arabia Saudí', 'SE': 'Suecia', 'SR': 'Surinam', 'TH': 'Tailandia', 'TJ': 'Tayikistán',
    'TN': 'Túnez', 'TR': 'Turquía', 'UA': 'Ucrania', 'MM': 'Birmania', 'PA': 'Panamá', 'NI': 'Nicaragua', 'CH': 'Suiza', 'AT': 'Austria', 'US': 'EE.UU.', 'UZ': 'Uzbekistán', 'VE': 'Venezuela', 'ZA': 'Sudáfrica',
    'AE': 'Emiratos', 'AF': 'Afganistán', 'BA': 'Bosnia', 'BY': 'Bielorrusia', 'CM': 'Camerún', 'CR': 'Costa Rica', 'CV': 'Cabo Verde',
    'EC': 'Ecuador', 'GH': 'Ghana', 'GN': 'Guinea', 'GT': 'Guatemala', 'HK': 'Hong Kong', 'ID': 'Indonesia', 'IQ': 'Irak', 'KH': 'Camboya',
    'KP': 'Corea del Norte', 'KW': 'Kuwait', 'LB': 'Líbano', 'LV': 'Letonia', 'ME': 'Montenegro', 'MK': 'Macedonia del Norte',
    'MU': 'Mauricio', 'QA': 'Catar', 'SI': 'Eslovenia', 'SK': 'Eslovaquia', 'SN': 'Senegal', 'TM': 'Turkmenistán', 'TW': 'Taiwán',
    'VN': 'Vietnam', 'XK': 'Kosovo',
}


def main():
    base = R.leer_tsv()
    reales = {R.letras(r['real']) for r in base}
    ocupados = {r['retocado'] for r in base}
    corpus = R.Corpus([r['real'] for r in base])
    pila = R.Corpus([r['real'] for r in base], pila=True)
    orgs = set(re.findall(r"OrgDeporte\('([a-z]+\.[a-z]+)'", open(os.path.join(RAIZ, 'lib', 'disciplinas.dart'), encoding='utf-8').read()))
    # Uno por persona: si un nombre vuelve a salir, manda lo último, y conserva su
    # sitio (y con él, el nombre retocado que ya tenía).
    gente, disc, cat, tanda = {}, '', 0, 1
    for l in open(os.path.join(AQUI, 'atletas.txt'), encoding='utf-8'):
        l = l.strip()
        if not l or l.startswith('#'):
            continue
        if l.startswith('%%'):
            tanda = int(l[2:])
        elif l.startswith('=='):
            disc = l[2:].strip()
        elif l.startswith('@'):
            cat = int(l[1:])
        else:
            for x in l.split(';'):
                n, p, niv, ano, *o = x.split(',')
                o = o[0] if o else ''
                malas = [y for y in o.split('+') if y and y.rstrip('*') not in orgs]
                assert not malas, (n, malas)
                k = R.letras(n)
                de = gente.get(k)
                if de and de[4] != disc:
                    print('cambia de deporte:', n, de[4], '->', disc)
                gente[k] = (de[0] if de else n, p, int(niv), int(ano), disc, cat, o, de[7] if de else tanda)
    repetidos = [f[0] for k, f in gente.items() if k in reales]
    # Quien se llama de verdad como un retocado de la base, fuera: serían dos iguales.
    como_otro = {R.letras(n) for n in ocupados}
    print('se llaman como un retocado de la base:', [f[0] for k, f in gente.items() if k in como_otro and k not in reales])
    filas = [f for k, f in gente.items() if k not in reales and k not in como_otro]
    reales |= {R.letras(f[0]) for f in filas}
    out, tsv = {}, []
    for n, p, niv, ano, d, c, o, t in filas:
        nuevo, _, _ = R.retocar(n, ocupados, reales, corpus, pila)
        ocupados.add(nuevo)
        cola = f'|{o}|{t}' if t > 1 else f'|{o}' if o else ''
        out.setdefault(d, []).append(f'{nuevo}|{PAISES[p]}|{c}|{niv}|{ano}{cola}')
        tsv.append((n, nuevo))
    # Los que ya no compiten: "nombre|país|desde|hasta|campeonatos|juegos".
    ley, disc = {}, ''
    for l in open(os.path.join(AQUI, 'leyendas.txt'), encoding='utf-8'):
        l = l.strip()
        if not l or l.startswith('#'):
            continue
        if l.startswith('=='):
            disc = l[2:].strip()
            continue
        for x in l.split(';'):
            n, p, de, a, c, j = x.split(',')
            ya = {R.letras(r['real']): r['retocado'] for r in base} | {R.letras(a_): b_ for a_, b_ in tsv}
            nuevo = ya.get(R.letras(n))
            if nuevo is None:
                nuevo, _, _ = R.retocar(n, ocupados, reales, corpus, pila)
                ocupados.add(nuevo)
                tsv.append((n, nuevo))
            ley.setdefault(disc, []).append(f'{nuevo}|{PAISES[p]}|{de}|{a}|{c}|{j}')
    with open(os.path.join(AQUI, 'retocados.tsv'), 'w', encoding='utf-8', newline='\n') as o:
        o.write('real\tretocado\n' + ''.join(f'{a}\t{b}\n' for a, b in sorted(tsv)))
    with open(os.path.join(RAIZ, 'lib', 'atletas_banco.dart'), 'w', encoding='utf-8', newline='\n') as o:
        o.write('// Generado por tool/deportes/generar.py: no editar a mano.\n')
        o.write('// Los mejores de cada deporte, con el nombre retocado: "nombre|país|categoría|nivel|nació|dónde|tanda".\n')
        o.write('const Map<String, List<String>> kAtletasDeSalida = {\n')
        for d, l in out.items():
            o.write(f"  '{d}': [\n" + ''.join('    "' + x + '",\n' for x in l) + '  ],\n')
        o.write('};\n\n')
        o.write('/// Los que mandaron y ya no están: "nombre|país|desde|hasta|campeonatos|juegos".\n')
        o.write('const Map<String, List<String>> kLeyendasDeDeportes = {\n')
        for d, l in ley.items():
            o.write(f"  '{d}': [\n" + ''.join('    "' + x + '",\n' for x in l) + '  ],\n')
        o.write('};\n')
    print(len(tsv), 'atletas;', 'ya en la base de MMA:', repetidos)


main()
