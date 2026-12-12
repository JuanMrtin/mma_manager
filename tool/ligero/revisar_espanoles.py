"""¿Falta algún español en un peso? Junta los españoles de Fight Matrix (bandera
ES) y los del circuito de Sherdog (nacionalidad Spain, en activo: profesionales
con pelea desde 2024, amateurs desde 2025, como en cruzar.py) y mira uno a uno
si están en la base, en su peso.

Uso:
    python tool/ligero/revisar_espanoles.py PESO FM_FICHAS.tsv FICHAS_SHERDOG.tsv [MUJERES.txt]

Escribe en la salida estándar los que faltan y los que están en otro peso, con
lo que dicen sus fuentes. No toca la base.
"""
import csv
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import base  # noqa: E402

DESDE_PRO = '2024-01-01'
DESDE_AMATEUR = '2025-01-01'


def main():
    peso_clave, fm_ruta, sd_ruta = sys.argv[1:4]
    mujeres = set()
    if len(sys.argv) > 4 and os.path.exists(sys.argv[4]):
        mujeres = {l.strip() for l in open(sys.argv[4], encoding='utf-8') if l.strip()}
    peso = base.PESOS[peso_clave]
    os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
    filas, _ = base.leer()
    por_nombre = {}
    for f in filas:
        por_nombre.setdefault(base.normal(f['nombre']), []).append(f)

    espanoles = {}
    for r in csv.DictReader(open(fm_ruta, encoding='utf-8'), delimiter='\t'):
        if r['pais'] == 'ES':
            espanoles[base.normal(r['nombre'])] = {
                'nombre': r['nombre'], 'fuente': 'Fight Matrix', 'record': r['record'],
                'ultima': r['ultima_fecha'], 'promotora': r['ultima_promotora'], 'amateur': False}
    for r in csv.DictReader(open(sd_ruta, encoding='utf-8'), delimiter='\t'):
        if r.get('pais') != 'Spain' or r.get('url') in mujeres:
            continue
        if not base.de_este_peso(peso, r.get('clase', '')):
            continue
        amateur = r.get('pro_peleas') in ('0', '')
        ultima = max(r.get('pro_ultima_fecha') or '', r.get('am_ultima_fecha') or '')
        if ultima < (DESDE_AMATEUR if amateur else DESDE_PRO):
            continue
        clave = base.normal(r['nombre'])
        if clave in espanoles:
            continue
        espanoles[clave] = {
            'nombre': r['nombre'], 'fuente': 'Sherdog', 'amateur': amateur,
            'record': f"{r['v']}-{r['d']}-{r['e']}" if not amateur else f"amateur {r['am_v']}-{r['am_d']}",
            'ultima': ultima,
            'promotora': r.get('pro_ultimo_evento') if not amateur else r.get('am_ultimo_evento')}

    bien, otro_peso, faltan = [], [], []
    for clave, e in sorted(espanoles.items()):
        en_base = por_nombre.get(clave)
        if not en_base:
            # El nombre al revés ("Garcia Lopez Juan").
            alrevés = ' '.join(reversed(clave.split()))
            en_base = por_nombre.get(alrevés)
        if not en_base:
            faltan.append(e)
        elif all(f['peso'] != peso['clase'] for f in en_base):
            otro_peso.append((e, en_base[0]))
        else:
            bien.append((e, next(f for f in en_base if f['peso'] == peso['clase'])))

    print(f'{peso_clave}: {len(espanoles)} españoles en las fuentes; {len(bien)} en su peso, '
          f'{len(otro_peso)} en otro peso, {len(faltan)} no están')
    for e, f in otro_peso:
        print(f"  OTRO PESO  {e['nombre']} ({e['fuente']}, {e['record']}, {e['ultima']} {e['promotora']}) "
              f"-> base: {f['peso']} {f['liga']} {f['v']}-{f['d']}")
    for e in faltan:
        print(f"  FALTA      {e['nombre']} ({e['fuente']}, {e['record']}, {e['ultima']} {e['promotora']})")
    from collections import Counter
    print('  por liga:', dict(Counter(f['liga'] for _, f in bien).most_common()))


if __name__ == '__main__':
    main()
