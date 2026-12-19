"""Mide cada pareja golpe-reacción con los huesos de los clips y deja solo las
que cuadran. De aquí sale lo que usa el juego para que golpe y reacción vayan
a la vez y el puño llegue justo a la cara.

  python tool/sprites3d/coreografia.py build/sprites3d/medidas.json \
      handoff/handoff/datos/tabla.csv assets/sprites3d/coreografia.json \
      --informe tool/sprites3d/parejas.md

medidas.json sale de `render.py --medir` (huesos a 30 fps, de lado: h hacia
donde mira el luchador, z arriba, en metros desde la cadera del primer
fotograma, que es también el anclaje del atlas).

Qué se mide, pareja a pareja:
- El impacto: no se fía del catálogo del traspaso (fallaba en ~10 clips). Es el
  fotograma en que el puño, pie, rodilla o codo llega más lejos hacia delante
  después de ir rápido hacia allí. Su altura dice a qué va: cabeza, cuerpo o
  pierna.
- La reacción: cuándo empieza a moverse de verdad su cabeza (o su pecho). Se
  coloca para que ese movimiento empiece un fotograma (33 ms) después del
  golpe: ni se mueve antes de que le den ni se queda quieto después.
- El hueco: a qué distancia tienen que estar los dos para que el puño (con el
  guante) toque la cara, o el pie las costillas, en ese fotograma.
- Que cuadre: la altura del golpe contra la de la cabeza o el cuerpo en ese
  instante (12 cm de margen en la cara), que la reacción se vaya hacia atrás
  (no hacia el golpe) y que los cuerpos no se metan uno en otro.
Lo que no pasa alguna, fuera, con el motivo en el informe.

Cada golpe tiene su reacción (la "afinidad" de la pareja, de 0 a 2): un gancho
llega de lado y la cabeza se va hacia ese lado; un uppercut sube y la cabeza
salta hacia atrás; un directo la echa atrás; una patada alta o un codo, una
reacción grande; una rodilla al cuerpo dobla al otro; una patada al costado, el
costado; una patada baja, la pierna que cede. El tipo de golpe sale de cómo
llega el miembro (hacia delante, hacia arriba o de lado, m/s en los tres
fotogramas de antes) y el de la reacción, de cómo se mueve su cabeza.

Las defensas, igual de medidas:
- Bloqueo: los guantes suben a la cara y la cabeza se va atrás. El golpe da en
  los guantes (no en la cara) justo cuando la cabeza empieza a irse.
- Agacharse: el golpe va a donde estaba la cara y pasa por encima de la
  coronilla en el instante en que la cabeza está más baja.
Las dos empiezan antes del golpe (se ve venir), desde el principio del clip:
"desde" dice cuánto antes del impacto.
"""
import argparse
import csv
import json
import math

ap = argparse.ArgumentParser()
ap.add_argument('medidas')
ap.add_argument('tabla')
ap.add_argument('salida')
ap.add_argument('--informe', default=None)
A = ap.parse_args()

M = json.load(open(A.medidas, encoding='utf-8'))
CAT = {}
for fila in list(csv.reader(open(A.tabla, encoding='utf-8')))[1:]:
    CAT[fila[0]] = (fila[1], fila[2])
DT = 1 / 30

# Lo que asoma el miembro por delante de su hueso (el guante, el empeine...).
PUNTA = {'puno_L': 0.05, 'puno_R': 0.05, 'pie_L': 0.04, 'pie_R': 0.04,
         'rod_L': 0.07, 'rod_R': 0.07, 'codo_L': 0.05, 'codo_R': 0.05}
# Lo que tiene que asomar respecto a la cadera para contar como golpe, y lo
# rápido que tiene que llegar (m/s en los tres fotogramas de antes).
ASOMA = {'puno': 0.42, 'pie': 0.50, 'rod': 0.30, 'codo': 0.28}
RAPIDO = {'puno': 1.4, 'pie': 1.6, 'rod': 1.0, 'codo': 1.0}


def tipo(miembro):
    return miembro.split('_')[0]


def es_golpe(clip):
    return CAT.get(clip, ('', ''))[0] in ('Golpe', 'Patada')


def fuerza_de(clip):
    """leve, fuerte, caida o ko: lo que aguanta cada reacción."""
    cat, sub = CAT.get(clip, ('', ''))
    if sub == 'KO':
        return 'ko'
    if sub == 'caída':
        return 'caida'
    if 'fuerte' in sub or sub in ('uppercut', 'aturdido'):
        return 'fuerte'
    return 'leve'


# Lo que vale para una patada a la pierna: la pierna que cede y, si es la
# que acaba la pelea, doblarse y caer al suelo.
# (Knocked Down no: sale despedido hacia atrás, de más para una patada a la pierna.)
PIERNA = ('Hit Reaction', 'Livershot Knockdown')


def objetivo_de_reaccion(clip):
    cat, sub = CAT.get(clip, ('', ''))
    if clip == 'Livershot Knockdown':
        return 'body'
    if clip == 'Knocked Down':
        return 'head'
    if sub in ('KO',) or sub.startswith('cabeza') or sub in ('uppercut', 'aturdido'):
        return 'head'
    if sub.startswith('cuerpo'):
        return 'body'
    return None


def p(clip, k, f):
    """(h, z) del punto k en el fotograma f; el lado, con p3."""
    return p3(clip, k, f)[:2]


def p3(clip, k, f):
    pts = M[clip]['puntos'][k]
    return pts[max(0, min(len(pts) - 1, f))]


def impactos(clip):
    """Los golpes del clip: fotograma, miembro, a qué va y hasta dónde llega."""
    n = M[clip]['fotogramas']
    sal = []
    for mb in PUNTA:
        if mb not in M[clip]['puntos']:
            continue
        cand = []
        for f in range(3, n - 1):
            h = p(clip, mb, f)[0]
            if not (h >= p(clip, mb, f - 1)[0] and h >= p(clip, mb, f + 1)[0]):
                continue
            asoma = h - p(clip, 'cadera', f)[0]
            v = (h - p(clip, mb, f - 3)[0]) / (3 * DT)
            if asoma >= ASOMA[tipo(mb)] and v >= RAPIDO[tipo(mb)]:
                cand.append((f, h, v))
        # Dos máximos seguidos del mismo miembro son el mismo golpe.
        for f, h, v in cand:
            if sal and sal[-1]['miembro'] == mb and f - sal[-1]['f'] <= 5:
                if h > sal[-1]['h'] - PUNTA[mb]:
                    sal[-1].update(f=f, h=h + PUNTA[mb], z=p(clip, mb, f)[1])
                continue
            z = p(clip, mb, f)[1]
            # Entre la cara y el pecho, que decida la altura de quien lo recibe.
            objs = ['head'] if z >= 1.45 else (['head', 'body'] if z >= 1.22 else (['body'] if z >= 0.80 else ['pierna']))
            sal.append({'f': f, 'miembro': mb, 'objetivo': objs[0], 'objetivos': objs, 'h': h + PUNTA[mb], 'z': z,
                        'v': round(v, 1)})
    # La rodilla que se levanta para una patada y el codo que acompaña al
    # puño no son golpes: lo es el pie o el puño de ese lado.
    def acompana(x):
        lado = x['miembro'][-1]
        if tipo(x['miembro']) == 'rod':
            return any(y['miembro'] == 'pie_' + lado and 0 < y['f'] - x['f'] <= 12 for y in sal)
        if tipo(x['miembro']) == 'codo':
            return any(y['miembro'] == 'puno_' + lado and abs(y['f'] - x['f']) <= 8 for y in sal)
        return False
    sal = [x for x in sal if not acompana(x)]
    sal.sort(key=lambda x: x['f'])
    return sal


def arranque(clip, obj):
    """Cuándo empieza a moverse lo que recibe (fotograma), y si se mueve como
    debe en los 8 siguientes: a la cara, la cabeza hacia atrás (y no hacia el
    golpe); al cuerpo, se dobla (el pecho o la cabeza bajan) o se va atrás.
    Devuelve (fotograma, cuánto, motivo si no vale)."""
    k = 'cabeza' if obj == 'head' else 'pecho'
    x0, z0 = p(clip, k, 0)
    n = M[clip]['fotogramas']
    on = None
    for f in range(1, n):
        x, z = p(clip, k, f)
        if math.hypot(x - x0, z - z0) > 0.02:
            on = f
            break
    if on is None:
        return None
    ventana = range(on, min(n, on + 9))

    def mov(k2):
        b = p(clip, k2, max(0, on - 1))
        return (max(b[0] - p(clip, k2, f)[0] for f in ventana), max(p(clip, k2, f)[0] - b[0] for f in ventana),
                max(b[1] - p(clip, k2, f)[1] for f in ventana))
    atras, adelante, abajo = mov(k)
    if obj == 'head':
        if adelante > 0.03:
            return on, 0, 'la cabeza va hacia el golpe (%.0f cm)' % (adelante * 100)
        if atras < 0.03:
            return on, 0, 'la cabeza no se va hacia atrás (%.0f cm)' % (atras * 100)
        return on, atras, None
    _, _, abajo_cab = mov('cabeza')
    if max(atras, abajo, abajo_cab - 0.02) < 0.03:
        return on, 0, 'no se dobla ni se va hacia atrás'
    return on, max(atras, abajo, abajo_cab), None


def superficie(clip, f, obj):
    """Dónde está lo que recibe en el fotograma f: lo de delante (h) y su
    altura (z, o el tramo de alturas que vale)."""
    if obj == 'head':
        # El hueso de la cabeza nace en la nuca, a la altura de la mandíbula:
        # la cara va de un poco por debajo a unos 20 cm por encima.
        hx, hz = p(clip, 'cabeza', f)
        cx, cz = hx + 0.02, hz + 0.07
        return cx + 0.10, (cz - 0.16, cz + 0.15)
    if obj == 'body':
        px, pz = p(clip, 'pecho', f)
        cz = p(clip, 'cadera', f)[1]
        return px + 0.13, (cz - 0.05, pz + 0.18)
    rodillas = [p(clip, k, f) for k in ('rod_L', 'rod_R') if k in M[clip]['puntos']]
    rx, rz = max(rodillas)
    return rx + 0.07, (0.15, rz + 0.25)


def tipo_de_golpe(g, im):
    """directo, gancho, uppercut, codo, rodilla, patada_alta, patada_media o
    patada_baja, y el lado hacia el que llega (+1, -1 o 0)."""
    f = im['f']
    pts = M[g]['puntos'][im['miembro']]
    a, b = pts[max(0, f - 3)], pts[f]
    sube = (b[1] - a[1]) / (3 * DT)
    lado = (b[2] - a[2]) / (3 * DT) if len(b) > 2 else 0.0
    signo = (1 if lado > 0 else -1) if abs(lado) >= 1.5 else 0
    t = tipo(im['miembro'])
    if t == 'pie':
        return {'head': 'patada_alta', 'body': 'patada_media'}.get(im['objetivo'], 'patada_baja'), signo
    if t == 'rod':
        return ('rodilla', signo) if im['objetivo'] != 'pierna' else ('patada_baja', signo)
    if t == 'codo':
        return 'codo', signo
    if sube >= 1.5 and sube > abs(lado):
        return 'uppercut', signo
    if signo:
        return 'gancho', signo
    return 'directo', 0


def lado_de_reaccion(r):
    """Hacia qué lado se va la cabeza de la reacción (+1, -1 o 0) y cuánto."""
    P = M[r]['puntos']
    cab = P['coronilla'] if 'coronilla' in P else P['cabeza']
    n = len(cab)
    on = next((f for f in range(1, n) if math.dist(P['cabeza'][f][:2], P['cabeza'][0][:2]) > 0.02), None)
    if on is None or len(cab[0]) < 3:
        return 0, 0.0
    b = cab[on - 1]
    l = max((cab[f][2] - b[2] for f in range(on, min(n, on + 9))), key=abs)
    return ((1 if l > 0 else -1) if abs(l) >= 0.15 else 0), abs(l)


# A qué reacciones va bien cada tipo de golpe (2: la suya; 1: vale).
DIRECTO_CARA = {'Receive Punch To The Face': 2, 'Head Hit': 2, 'Head Hit (3)': 2, 'Head Hit (5)': 2}
CUERPO_RECTO = {'Stomach Hit': 2, 'Hit To Body': 2, 'Hit To Body (1)': 2, 'Hit To Body (2)': 2, 'Hit To Body (3)': 2,
                'Hit To Body (4)': 2, 'Big Stomach Hit': 1}
COSTADO = {'Rib Hit': 2, 'Big Side Hit': 2, 'Big Rib Hit': 2, 'Kidney Hit': 1, 'Big Kidney Hit': 1}
UPPERCUT = {'Receiving An Uppercut': 2, 'Receiving A Big Uppercut': 2}
GRANDE_CARA = {'Big Hit To Head': 2, 'Big Hit To Head (1)': 2, 'Big Hit To Head (2)': 2}


def afinidad(kind, signo, r, obj):
    if fuerza_de(r) in ('ko', 'caida'):
        return 1
    if obj == 'pierna':
        # La pierna cede; con un KO de patada baja, se va al suelo.
        return 2 if r == 'Hit Reaction' else (1 if r in PIERNA else 0)
    if obj == 'body':
        if kind in ('patada_media', 'patada_alta', 'gancho'):
            return COSTADO.get(r, 0)
        if kind in ('rodilla', 'uppercut'):
            return {'Big Stomach Hit': 2, 'Stomach Hit': 2}.get(r, 1 if r in CUERPO_RECTO else 0)
        return CUERPO_RECTO.get(r, 1 if r in COSTADO else 0)
    # A la cara: el lado tiene que cuadrar si el golpe llega de lado.
    lr, cuanto = lado_de_reaccion(r)
    if signo and lr == -signo:
        return 0
    if kind == 'uppercut' or kind == 'rodilla':
        return UPPERCUT.get(r, 1 if r in DIRECTO_CARA else 0)
    if kind in ('patada_alta', 'codo'):
        if r in GRANDE_CARA:
            return 2 if (lr == signo or not signo) else 1
        return 1 if cuanto >= 0.2 else 0
    if kind == 'gancho':
        return 2 if lr == signo else (1 if r in GRANDE_CARA else 0)
    return DIRECTO_CARA.get(r, 1 if lr == 0 else 0)


reacciones = [c for c in M if objetivo_de_reaccion(c)]
golpes = [c for c in M if es_golpe(c)]
parejas, informe, imp_de = [], [], {}
rechazos = {}
for g in golpes:
    imps = impactos(g)
    imp_de[g] = imps
    cat = [(x['f'], x['limb'], x['tg']) for x in M[g].get('impactos', [])]
    informe.append('\n### %s\n\nCatálogo del traspaso: %s\n' % (g, cat or 'nada'))
    if not imps:
        informe.append('- Sin golpes que lleguen: no se usa.\n')
    for i, im in enumerate(imps):
        buenas = []
        kind, signo = tipo_de_golpe(g, im)
        im['k'] = kind
        for r in reacciones:
            ro = objetivo_de_reaccion(r)
            if ro in im['objetivos']:
                obj = ro
            elif im['objetivo'] == 'pierna' and (ro == 'body' and fuerza_de(r) == 'leve' or r in PIERNA):
                obj = 'pierna'
            else:
                continue
            a = arranque(r, 'head' if obj == 'head' else 'body')
            if a is None:
                rechazos[(g, i, r)] = 'la reacción no se mueve'
                continue
            on, atras, malo = a
            if malo:
                rechazos[(g, i, r)] = malo
                continue
            desde = max(0, on - 1)  # el fotograma de la reacción en el instante del golpe
            h_obj, (z0, z1) = superficie(r, desde, obj)
            hueco = im['h'] + h_obj
            caderas = hueco - p(g, 'cadera', im['f'])[0] - p(r, 'cadera', desde)[0]
            motivo = None
            if not z0 <= im['z'] <= z1:
                motivo = 'altura: el golpe va a %.2f m y lo que recibe está entre %.2f y %.2f' % (im['z'], z0, z1)
            elif caderas < (0.30 if tipo(im['miembro']) == 'rod' else 0.45):
                motivo = 'se meten uno en otro: caderas a %.2f m' % caderas
            elif not 0.5 <= hueco <= 2.2:
                motivo = 'hueco imposible: %.2f m' % hueco
            if motivo:
                rechazos[(g, i, r)] = motivo
                continue
            par = {'g': g, 'i': i, 'r': r, 'o': obj, 'desde': round(desde * DT, 4), 'hueco': round(hueco, 3),
                   'fuerza': fuerza_de(r), 'atras': round(atras, 3), 'afin': afinidad(kind, signo, r, obj)}
            parejas.append(par)
            buenas.append(par)
        informe.append('- Golpe %d: %s a %s, fotograma %d (%.2f s), a %.2f m de altura, llega a %.1f m/s. '
                       'Reacciones que cuadran: %d%s\n' % (
                           i, im['miembro'], ' o '.join({'head': 'la cabeza', 'body': 'el cuerpo', 'pierna': 'la pierna'}[o] for o in im['objetivos']),
                           im['f'], im['f'] * DT, im['z'], im['v'], len(buenas),
                           (' (' + ', '.join('%s a %.2f m' % (b['r'], b['hueco']) for b in buenas[:6]) + (', ...' if len(buenas) > 6 else '') + ')') if buenas else ''))


# Las defensas: bloquear con los guantes o agacharse. Right Block (1) y
# Dodging (1) van hacia el golpe en vez de apartarse: fuera.
DEFENSAS = {'Center Block': 'bloqueo', 'Center Block (1)': 'bloqueo', 'Body Block': 'bloqueo',
            'Dodging': 'esquiva', 'Left Block': 'esquiva', 'Right Block': 'esquiva'}


def defensa(g, im, r, clase):
    """La pareja de un golpe a la cara con una defensa, o el motivo de que no valga."""
    if 'head' not in im['objetivos']:
        return None, 'la defensa es de golpes a la cara'
    P = M[r]['puntos']
    n = M[r]['fotogramas']
    if clase == 'bloqueo':
        a = arranque(r, 'head')
        if a is None or a[2]:
            return None, 'el bloqueo no echa la cabeza atrás'
        desde = max(0, a[0] - 1)
        manos = [P[k][desde] for k in ('puno_L', 'puno_R')]
        h_obj = max(m[0] for m in manos) + 0.05
        z0, z1 = min(m[1] for m in manos) - 0.15, max(m[1] for m in manos) + 0.15
        if not z0 <= im['z'] <= z1:
            return None, 'altura: el golpe va a %.2f m y los guantes están entre %.2f y %.2f' % (im['z'], z0, z1)
    else:
        # El instante en que la cabeza está más baja (en la primera mitad).
        tope = max(2, int(n * 0.6))
        desde = min(range(1, tope), key=lambda f: P['coronilla'][f][1])
        baja = P['coronilla'][0][1] - P['coronilla'][desde][1]
        if baja < 0.15:
            return None, 'no se agacha lo bastante (%.0f cm)' % (baja * 100)
        # Va a donde estaba la cara al principio, y pasa por encima.
        h_obj, (z0, z1) = superficie(r, 0, 'head')
        if not z0 <= im['z'] <= z1:
            return None, 'altura: el golpe no va a la cara (%.2f m)' % im['z']
        if im['z'] < P['coronilla'][desde][1] + 0.06:
            return None, 'el golpe no pasa por encima de la cabeza agachada'
    hueco = im['h'] + h_obj
    caderas = hueco - p(g, 'cadera', im['f'])[0] - p(r, 'cadera', desde)[0]
    if caderas < 0.45:
        return None, 'se meten uno en otro: caderas a %.2f m' % caderas
    if not 0.5 <= hueco <= 2.2:
        return None, 'hueco imposible: %.2f m' % hueco
    return {'g': g, 'i': None, 'r': r, 'o': 'head', 'desde': round(desde * DT, 4), 'hueco': round(hueco, 3),
            'fuerza': clase, 'atras': 0, 'afin': 1}, None


for g in golpes:
    for i, im in enumerate(imp_de[g]):
        for r, clase in DEFENSAS.items():
            if r not in M:
                continue
            par, motivo = defensa(g, im, r, clase)
            if motivo:
                rechazos[(g, i, r)] = motivo
                continue
            par['i'] = i
            parejas.append(par)


def suelo_de(clip):
    """Cuándo toca la lona (la cadera por debajo de 40 cm y ya no sube)."""
    z = [c[1] for c in M[clip]['puntos']['cadera']]
    for f in range(len(z)):
        if z[f] < 0.40 and all(x < 0.55 for x in z[f:]):
            return round(f * DT, 4)
    return None


clips = {}
for c, d in M.items():
    cad = d['puntos']['cadera']
    cab = d['puntos']['cabeza']
    clips[c] = {
        'dur': round(d['fotogramas'] * DT, 4),
        # La cadera y la cabeza en cada fotograma (para seguir donde acaba un
        # clip, la sombra y la cámara), en centímetros.
        'cad': [[round(x * 100), round(z * 100)] for x, z, *_ in cad],
        'cab': [[round(x * 100), round(z * 100)] for x, z, *_ in cab],
        'suelo': suelo_de(c),
    }
    if c in imp_de:
        clips[c]['imp'] = [{'t': round(im['f'] * DT, 4), 'm': im['miembro'], 'o': im['objetivo'], 'k': im.get('k', ''),
                            'h': round(im['h'], 3), 'z': round(im['z'], 3)} for im in imp_de[c]]

json.dump({'clips': clips, 'parejas': parejas}, open(A.salida, 'w', encoding='utf-8'), ensure_ascii=False,
          separators=(',', ':'))
total_imp = sum(len(v) for v in imp_de.values())
con_pareja = len({(x['g'], x['i']) for x in parejas})
resumen = ('%d clips de golpe, %d golpes que llegan, %d con alguna reacción que cuadra; %d parejas buenas y %d descartadas.'
           % (len(golpes), total_imp, con_pareja, len(parejas), len(rechazos)))
print(resumen)
if A.informe:
    motivos = {}
    for m in rechazos.values():
        motivos[m.split(':')[0]] = motivos.get(m.split(':')[0], 0) + 1
    with open(A.informe, 'w', encoding='utf-8', newline='\r\n') as f:
        f.write('# Parejas golpe-reacción medidas\n\nGenerado por `coreografia.py` con los huesos de cada clip a 30 fps. '
                'No editar a mano.\n\n%s\n\nPor qué se descartan: %s.\n' % (
                    resumen, ', '.join('%s (%d)' % kv for kv in sorted(motivos.items(), key=lambda kv: -kv[1]))))
        f.write(''.join(informe))
