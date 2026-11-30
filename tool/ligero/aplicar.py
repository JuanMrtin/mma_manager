"""Aplica a lib/fighter_database.dart el plan de cruzar.py y las decisiones a
mano de manual_<peso>.tsv.

Uso:
    python tool/ligero/aplicar.py CARPETA [PESO] [--escribir]

PESO es una clave de base.PESOS ('ligero' por defecto, 'pluma'...). Sin
--escribir solo cuenta lo que haría.
"""
import csv
import glob
import os
import re
import sys
from collections import Counter, defaultdict

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import base  # noqa: E402
import generar  # noqa: E402
import sherdog  # noqa: E402

PESOS = {'LW': 'Lightweight (155 lbs)', 'WW': 'Welterweight (170 lbs)', 'FW': 'Featherweight (145 lbs)',
         'BW': 'Bantamweight (135 lbs)', 'FLY': 'Flyweight (125 lbs)', 'MW': 'Middleweight (185 lbs)',
         'LHW': 'Light Heavyweight (205 lbs)', 'HW': 'Heavyweight (265 lbs)'}

# Lo propio de cada peso. Los campeones salen de los carteles de 2025-26; el
# top 15 de la UFA, de ufc.com (primer bloque).
CONFIG = {
    'ligero': {
        # El de la AFL está vacante: los cinturones de Tabi y Nifanti son
        # amateur, y David Mora, el último campeón profesional (AFL 33, 2023),
        # pelea ya en el wélter. Hace de campeón el mejor profesional, como en KSV.
        'campeones': {'WOW': 'Umakhan Ibragimov'},
        # Ya llevan su nombre real, escrito como lo escribe su promotora.
        'no_renombrar': {'Benoit Saint Denis', 'Alexander Shabliy', 'Roberto Satoshi Souza', 'Lom-Ali Eskijew'},
        'ufa_top': ['Ilia Topuria', 'Arman Tsarukyan', 'Charles Oliveira', 'Max Holloway', 'Paddy Pimblett',
                    'Benoit Saint Denis', 'Quillan Salkilld', 'Mauricio Ruffy', 'Salahdine Parnasse',
                    'Mateusz Gamrot', 'Rafael Fiziev', 'Tom Nolan', 'Renato Moicano', 'Dan Hooker',
                    'Grant Dawson'],
        'titulo': 'PESO LIGERO, TERCERA PASADA (noviembre de 2026)',
        'titulo_rescate': 'PESO LIGERO, RESCATE POR HISTORIAL (noviembre de 2026)',
        # El ligero ya estaba en la vara de medir de Fight Matrix desde la
        # segunda pasada.
        'renivelar': False,
    },
}
try:
    from pluma import CONFIG_PLUMA  # noqa: E402
    CONFIG['pluma'] = CONFIG_PLUMA
except ImportError:
    pass
try:
    from espanoles import CONFIG_ESPANOLES  # noqa: E402
    CONFIG.update(CONFIG_ESPANOLES)
except ImportError:
    pass
# Después de los españoles: el wélter entero sustituye a su pasada española.
try:
    from welter import CONFIG_WELTER  # noqa: E402
    CONFIG['welter'] = CONFIG_WELTER
except ImportError:
    pass
try:
    from medio import CONFIG_MEDIO  # noqa: E402
    CONFIG['medio'] = CONFIG_MEDIO
except ImportError:
    pass
# Los cuatro que quedaban, peinados enteros en noviembre de 2026: cada uno en
# su archivo (mosca.py, gallo.py...), con CONFIG_<PESO>.
for _peso in ('mosca', 'gallo', 'semipesado', 'pesado'):
    try:
        CONFIG[_peso] = getattr(__import__(_peso), 'CONFIG_' + _peso.upper())
    except (ImportError, AttributeError):
        pass


def poner(linea, campo, valor):
    """Cambia ..campo=valor en la cola de la línea, o lo añade antes de leagueTag."""
    if campo == 'leagueTag':
        return re.sub(r"\.\.leagueTag='[^']*'", f"..leagueTag='{valor}'", linea)
    if re.search(r'\.\.' + campo + r'=\d+', linea):
        return re.sub(r'\.\.' + campo + r'=\d+', f'..{campo}={valor}', linea)
    if not valor:
        return linea
    return linea.replace("..leagueTag=", f'..{campo}={valor}..leagueTag=', 1)


def main():
    carpeta = sys.argv[1]
    escribir = '--escribir' in sys.argv
    # Sobre un peso ya aplicado: solo entra quien no está (los rescatados por
    # su historial) y se corrige el Road to UFC; lo demás ya se hizo.
    solo_altas = '--solo-altas' in sys.argv
    # Y con --mover-a ACR,ACR..., también se mueve a esas ligas a quien ya está
    # pero pelea allí (las promotoras nuevas de noviembre de 2026).
    mover_a = set(sys.argv[sys.argv.index('--mover-a') + 1].split(',')) if '--mover-a' in sys.argv else set()
    nombre_peso = next((a for a in sys.argv[2:] if a in base.PESOS), 'ligero')
    clase = base.PESOS[nombre_peso]['clase']
    cfg = CONFIG[nombre_peso]
    NO_RENOMBRAR = cfg['no_renombrar']
    cache = os.path.join(carpeta, 'cache')
    os.chdir(os.path.join(AQUI, '..', '..'))
    filas, lineas = base.leer()
    por_nombre = {base.normal(f['nombre']): f for f in filas}
    nuevas_lineas = {}   # índice → línea nueva (None: se borra)
    renombrados = {}     # nombre de antes → nombre real, para las partidas guardadas
    altas = []           # (liga, línea)
    cuenta = Counter()
    detalle = defaultdict(list)   # nombres de cada caso, para revisar (--detalle)

    sd = {}
    for ruta in glob.glob(os.path.join(carpeta, 'fichas_*.tsv')):
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            sd[base.normal(r['nombre'])] = r
    # Fichas de Sherdog encontradas por nombre: las de Fight Matrix
    # (sherdog.py buscar) y las de los que no tenían fuente (rastro.py).
    sd_url = {}
    for ruta in glob.glob(os.path.join(carpeta, 'buscar_*_out.tsv')) + glob.glob(os.path.join(carpeta, 'rastro*.tsv')):
        for l in open(ruta, encoding='utf-8'):
            n, u = (l.rstrip('\n').split('\t') + [''])[:2]
            if u:
                sd_url[base.normal(n)] = u

    def ficha_sd(nombre):
        """Ficha de Sherdog (de los carteles o de la búsqueda) como diccionario."""
        k = base.normal(nombre)
        if k in sd:
            return sd[k]
        if k in sd_url:
            tmp = os.path.join(carpeta, '_una.txt')
            open(tmp, 'w', encoding='utf-8').write(sd_url[k] + '\n')
            out = os.path.join(carpeta, '_una.tsv')
            sherdog.fichas(cache, tmp, out)
            r = next(csv.DictReader(open(out, encoding='utf-8'), delimiter='\t'), None)
            if r:
                sd[k] = r
            return r
        return None

    def ultimo_resultado(nombre):
        f = ficha_sd(nombre)
        if not f:
            return ''
        t = sherdog.plano(sherdog.bajar(cache, f['url']))
        h = sherdog.historial(t, 'FIGHT HISTORY - PRO')
        return h[0][0] if h else ''

    def actual(b):
        return nuevas_lineas.get(b['linea'], lineas[b['linea']])

    def actualizar(b, p, mover_a=None, nombre=None, peso=None, amateur=False, forzar=False):
        l = actual(b)
        if nombre and nombre != b['nombre']:
            l = l.replace(f'Fighter(name: "{b["nombre"]}"', f'Fighter(name: "{nombre}"', 1)
        # Comprobado a mano que es la misma persona: la base le inflaba el récord.
        forzar = forzar or b['nombre'] in cfg.get('mismo', ())
        if p.get('edad'):
            l = re.sub(r'age: \d+', f"age: {int(float(p['edad']))}", l, count=1)
        if peso:
            l = l.replace(f'weightClass: "{b["peso"]}"', f'weightClass: "{peso}"', 1)
        f = ficha_sd(nombre or p.get('nombre') or b['nombre'])
        if amateur:
            v = d = e = ko = sub = 0
        else:
            v, d, e = int(p['v'] or 0), int(p['d'] or 0), int(p['e'] or 0)
            # Un récord que baja es de otra persona con el mismo nombre (salvo
            # en las decisiones a mano, ya comprobadas en su ficha).
            if not forzar and (v < b['v'] - 1 or d < b['d'] - 1):
                cuenta['homonimo'] += 1
                detalle['homonimo'].append(f"{b['nombre']} {b['v']}-{b['d']} / {v}-{d}")
                return
            if f and f.get('ko') not in (None, ''):
                ko, sub = int(f['ko']), int(f['sub'])
            elif b['v']:
                ko, sub = round(b['ko'] * v / b['v']), round(b['sub'] * v / b['v'])
            else:
                ko, sub = round(v * 0.35), round(v * 0.25)
            ko, sub = min(ko, v), min(sub, v - min(ko, v))
        for campo, valor in (('wins', v), ('losses', d), ('draws', e), ('kos', ko), ('subs', sub)):
            l = poner(l, campo, valor)
        if not b['apodo'] and f and f.get('apodo'):
            l = l.replace('nickname: ""', f'nickname: "{f["apodo"]}"', 1)
        # Quien pasa a amateur (0-0) recibe el nivel de un amateur: si no,
        # conservaba el de su récord inventado y quedaba por encima de los
        # profesionales de la AFL.
        if amateur and b['v'] + b['d'] > 0:
            am_v, am_d = (int(f['am_v']), int(f['am_d'])) if f else (b['v'], b['d'])
            edad_ = int(re.search(r'age: (\d+)', l).group(1))
            n = generar.nivel('AFL', edad_, 0, 0, None, am_v, am_d)
            attrs = generar.atributos(nombre or b['nombre'], n, 0, 0, 0, 0, 0, 0)
            for k, val in attrs.items():
                l = re.sub(r'\b' + k + r': \d+', f'{k}: {val}', l, count=1)
        # Quien cambia de liga, o de peso, empieza sin ranking.
        if (mover_a and mover_a != b['liga']) or (peso and peso != b['peso']):
            if mover_a:
                l = poner(l, 'leagueTag', mover_a)
            l = re.sub(r'\.\.rank=\d+', '..rank=99', l)
        nuevas_lineas[b['linea']] = l
        # El renombre se apunta para las partidas guardadas solo si se aplica.
        if nombre and nombre != b['nombre']:
            renombrados[b['nombre']] = nombre

    plan = list(csv.DictReader(open(os.path.join(carpeta, 'plan.tsv'), encoding='utf-8'), delimiter='\t'))
    manual = {}
    ruta = os.path.join(AQUI, f'manual_{nombre_peso}.tsv')
    if os.path.exists(ruta):
        for r in csv.DictReader(open(ruta, encoding='utf-8'), delimiter='\t'):
            manual[r['base']] = r
    usados_por_manual = {base.normal(m['real']) for m in manual.values() if m['real']}
    # Un nombre que ya es un nombre cambiado de antes (tool/nombres/nombres_abril.dart)
    # no puede entrar: una partida guardada lo llevaría al real de otra persona.
    # Pasó con Jordi Ribas, amateur de la AFL, y el antiguo Jordi Ribas, que es
    # Jordi Riba.
    antiguos = set(re.findall(r'^  "([^"]*)": ', open('tool/nombres/nombres_abril.dart', encoding='utf-8').read(), re.M))
    usados_por_manual |= {base.normal(n) for n in antiguos}
    # Los renombres van antes que las altas: si no, el nombre real entraba como
    # alta y la misma persona quedaba dos veces, con el nombre cambiado y el real.
    renombres = {}
    for p in plan:
        if p['accion'] != 'renombrar?' or p['base_nombre'] in manual or p['base_nombre'] in NO_RENOMBRAR:
            continue
        real = re.match(r'(.*) \(\d', p['parecido']).group(1)
        if base.normal(real) not in por_nombre and base.normal(real) not in usados_por_manual:
            renombres[p['base_nombre']] = real
    usados_por_manual |= {base.normal(r) for r in renombres.values()}
    plan.sort(key=lambda p: p['accion'] != 'renombrar?')

    for p in plan:
        a = p['accion']
        if p['base_nombre'] in manual:
            continue
        if solo_altas and a != 'nuevo' and not (a == 'mover' and ('Road to UFC' in p['promotora']
                                                                 or p['destino'] in mover_a)):
            continue
        if a in ('actualizar', 'sin_liga'):
            b = por_nombre[base.normal(p['base_nombre'])]
            destino = p['destino'] if (p['fuente'] == 'sherdog' and p['amateur'] == 'True') else None
            actualizar(b, p, mover_a=destino, amateur=p['amateur'] == 'True')
            cuenta[a] += 1
        elif a == 'mover':
            b = por_nombre[base.normal(p['base_nombre'])]
            destino = p['destino']
            # El campeón no se mueve, salvo que el cinturón ya sea de otro: Losene
            # Keita lo perdió en Oktagon y pelea en la UFC.
            if b['rank'] == 0 and cfg['campeones'].get(b['liga'], b['nombre']) == b['nombre']:
                cuenta['campeon_no_se_mueve'] += 1
                detalle['campeon_no_se_mueve'].append(f"{b['nombre']} {b['liga']} -> {destino}")
                destino = None
            elif 'Road to UFC' in p['promotora'] and b['liga'] != 'UFA':
                # Quien cae en el Road to UFC vuelve a su liga. Si la base lo
                # tenía en la UFA (Fight Matrix lo llama UFC), va a la Contender.
                destino = None
            elif (destino == 'DWCS' and b['liga'] == 'UFA' and 'Road to UFC' not in p['promotora']
                  and ultimo_resultado(p['nombre']) == 'win'):
                cuenta['gano_contrato'] += 1
                detalle['gano_contrato'].append(p['nombre'])
                destino = None
            actualizar(b, p, mover_a=destino)
            cuenta['mover' if destino else 'no_mover'] += 1
        elif a == 'cambiar_peso':
            b = por_nombre[base.normal(p['base_nombre'])]
            # Otra persona aunque el récord no lo delate (en la base es 0-0).
            if b['nombre'] in cfg.get('no_cambiar_peso', ()):
                cuenta['otra_persona'] += 1
                detalle['otra_persona'].append(f"{b['nombre']} {b['peso']} (a mano)")
                continue
            # Comprobado a mano que es la misma persona ('mismo'): el récord
            # de la base estaba inventado.
            if b['nombre'] not in cfg.get('mismo', ()) and (
                    int(p['v'] or 0) < b['v'] or int(p['d'] or 0) < b['d'] or int(p['d'] or 0) - b['d'] > 4):
                cuenta['otra_persona'] += 1
                detalle['otra_persona'].append(f"{b['nombre']} {b['peso']} {b['v']}-{b['d']} / {p['v']}-{p['d']}")
                continue
            # Fight Matrix clasifica a algunos en dos divisiones: manda el peso
            # que les da Sherdog. Si Sherdog los tiene en otro, se quedan.
            f = ficha_sd(p['nombre'])
            if (f and f.get('clase') and not base.de_este_peso(base.PESOS[nombre_peso], f['clase'])
                    and b['nombre'] not in cfg.get('forzar_peso', ())):
                cuenta['otro_peso_en_sherdog'] += 1
                detalle['otro_peso_en_sherdog'].append(f"{b['nombre']} {b['peso']} ({f['clase']})")
                continue
            actualizar(b, p, mover_a=p['destino'], peso=clase)
            cuenta['cambiar_peso'] += 1
        elif a == 'renombrar?':
            b = por_nombre[base.normal(p['base_nombre'])]
            real = re.match(r'(.*) \(\d', p['parecido']).group(1)
            fuente = next((q for q in plan if q['nombre'] == real and q['fuente'] != 'base'), None)
            if p['base_nombre'] in NO_RENOMBRAR and fuente:
                actualizar(b, fuente)
                cuenta['actualizar'] += 1
                continue
            if p['base_nombre'] not in renombres:
                cuenta['renombre_choca'] += 1
                detalle['renombre_choca'].append(p['base_nombre'])
                continue
            if not fuente:
                continue
            # El parecido ya se ha medido en cruzar.py (nombre, récord y liga):
            # el récord de un nombre cambiado puede ser inventado.
            actualizar(b, fuente, nombre=real, mover_a=fuente['destino'] if fuente['destino'] in ('AFL', 'WOW')
                       or b['liga'] in ('AFL', 'WOW') else None, amateur=fuente['amateur'] == 'True', forzar=True)
            por_nombre[base.normal(real)] = b
            cuenta['renombrar'] += 1
        elif a == 'sin_fuente':
            # Fuera de Fight Matrix y de los carteles, pero con ficha en Sherdog
            # (Yair Rodriguez: 20-5, la base le daba 16-5). Más exigente con el
            # parecido: el nombre se ha buscado sin récord.
            b = por_nombre.get(base.normal(p['base_nombre']))
            f = ficha_sd(p['base_nombre']) if b and base.normal(p['base_nombre']) in sd_url else None
            if not f or not f.get('v') or f.get('pro_peleas') == '0':
                continue
            # La ficha se ha buscado solo por el nombre: la de otro peso es de
            # otra persona (el "Sultan Aliev" mosca de la base no es el wélter
            # de la UFC de 2019). Pasó en el mosca, noviembre de 2026.
            if (b['nombre'] not in cfg.get('mismo', ()) and f.get('clase')
                    and not base.de_este_peso(base.PESOS[nombre_peso], f['clase'])):
                cuenta['otra_persona'] += 1
                detalle['otra_persona'].append(f"{b['nombre']} {b['v']}-{b['d']} / {f['v']}-{f['d']} ({f['clase']})")
                continue
            if b['nombre'] not in cfg.get('mismo', ()) and (int(f['v']) - b['v'] > 6 or int(f['d']) - b['d'] > 4):
                cuenta['otra_persona'] += 1
                detalle['otra_persona'].append(f"{b['nombre']} {b['v']}-{b['d']} / {f['v']}-{f['d']}")
                continue
            import cruzar
            q = {'v': f['v'], 'd': f['d'], 'e': f['e'], 'edad': cruzar.edad(f['nacimiento']) or '',
                 'nombre': b['nombre']}
            antes_ = actual(b)
            actualizar(b, q)
            if actual(b) != antes_:
                cuenta['sin_fuente_al_dia'] += 1
                detalle['sin_fuente_al_dia'].append(f"{b['nombre']} {b['v']}-{b['d']} -> {f['v']}-{f['d']}")
        elif a == 'nuevo':
            if (base.normal(p['nombre']) in por_nombre or base.normal(p['nombre']) in usados_por_manual
                    or p['nombre'] in cfg.get('no_alta', ())):
                cuenta['nuevo_choca'] += 1
                detalle['nuevo_choca'].append(p['nombre'])
                continue
            f = ficha_sd(p['nombre'])
            amateur = p['amateur'] == 'True'
            destino = cfg.get('destino', {}).get(p['nombre'], p['destino'])
            # Quien gana en la Contender Series firma con la UFA. En el Road to
            # UFC, solo el que gana el torneo.
            if destino == 'DWCS' and 'Road to UFC' not in p['promotora'] and ultimo_resultado(p['nombre']) == 'win':
                destino = 'UFA'
                cuenta['gano_contrato'] += 1
                detalle['gano_contrato'].append(p['nombre'])
            p = dict(p, destino=destino)
            # Sin fecha de nacimiento (casi todos los amateurs), una edad
            # repartida y fija para cada nombre: con 23 para todos, 180 de los
            # 246 de la AFL tenían la misma edad.
            sem = generar.semilla(p['nombre'])
            edad = int(float(p['edad'])) if p['edad'] else (19 + sem % 8 if amateur else 24 + sem % 9)
            v, d, e = (0, 0, 0) if amateur else (int(p['v']), int(p['d']), int(p['e'] or 0))
            # Fight Matrix sin récord (un debutante de Rizin, Santiago Valencia
            # Mondragon): un 0-0 profesional fuera de la AFL no puede entrar.
            if not amateur and v + d + e == 0:
                cuenta['sin_record'] += 1
                detalle['sin_record'].append(p['nombre'])
                continue
            if f and not amateur:
                ko, sub, kr, sr = int(f['ko']), int(f['sub']), int(f['ko_rec']), int(f['sub_rec'])
            else:
                ko, sub, kr, sr = round(v * 0.35), round(v * 0.25), round(d * 0.3), round(d * 0.3)
            ko, sub = min(ko, v), min(sub, max(0, v - min(ko, v)))
            puntos = int(p['puntos']) if p['puntos'] else None
            am_v = int(p['am_v'] or 0) if p['am_v'] else (int(f['am_v']) if f else 0)
            am_d = int(p['am_d'] or 0) if p['am_d'] else (int(f['am_d']) if f else 0)
            n = generar.nivel(p['destino'], edad, v, d, puntos, am_v, am_d)
            attrs = generar.atributos(p['nombre'], n, v, ko, sub, d, kr, sr)
            apodo = (f or {}).get('apodo', '') or ''
            altas.append((p['destino'], generar.linea(p['nombre'], apodo, edad, p['destino'], attrs, 99, v, d, e, ko, sub,
                                                     peso=clase)))
            por_nombre[base.normal(p['nombre'])] = {'nombre': p['nombre']}
            cuenta['nuevo_' + ('amateur' if amateur else 'pro')] += 1

    # ── Decisiones a mano ────────────────────────────────────────────────────
    for nombre_base, m in ({} if solo_altas else manual).items():
        b = next((f for f in filas if f['nombre'] == nombre_base), None)
        if not b:
            print('no está en la base:', nombre_base)
            continue
        if m['accion'] == 'borrar':
            nuevas_lineas[b['linea']] = None
            # Un duplicado lleva al real; uno inventado no lleva a nadie.
            if m['real']:
                renombrados[b['nombre']] = m['real']
            cuenta['borrar'] += 1
            continue
        # Si el real ya está en la base (en otro peso, de la pasada del ligero),
        # este es un duplicado: se borra y las partidas van al real.
        if m['real'] and any(base.normal(o['nombre']) == base.normal(m['real']) and o is not b for o in filas):
            nuevas_lineas[b['linea']] = None
            renombrados[b['nombre']] = m['real']
            cuenta['duplicado'] += 1
            continue
        f = sd.get(base.normal(m['real']))
        amateur = m['accion'] == 'amateur' or (f and f['pro_peleas'] == '0')
        p = {'edad': '', 'v': f['v'] if f else b['v'], 'd': f['d'] if f else b['d'], 'e': f['e'] if f else b['e'],
             'nombre': m['real']}
        if f and f.get('nacimiento'):
            import cruzar
            p['edad'] = cruzar.edad(f['nacimiento']) or ''
        elif not f:
            # Sin ficha de Sherdog, el récord y la edad de Fight Matrix.
            q = next((q for q in plan if q['fuente'] == 'fm' and base.normal(q['nombre']) == base.normal(m['real'])), None)
            if q:
                p.update(v=q['v'], d=q['d'], e=q['e'], edad=q['edad'])
        destino = m['liga'] or ('AFL' if amateur else None)
        actualizar(b, p, nombre=m['real'], mover_a=destino, peso=PESOS.get(m['peso']), amateur=amateur, forzar=True)
        cuenta['manual'] += 1

    # ── Escribir ─────────────────────────────────────────────────────────────
    texto = []
    for i, l in enumerate(lineas):
        nl = nuevas_lineas.get(i, l)
        if nl is not None:
            texto.append(nl)
    fin = max(i for i, l in enumerate(texto) if l.strip() == '];')
    if '--titulo' in sys.argv:
        cabecera = [f"    // {sys.argv[sys.argv.index('--titulo') + 1]}",
                    '    // Los del circuito español (Sherdog) que faltaban. Los amateurs',
                    '    // reales entran con 0-0 como profesionales, todos en la AFL.']
    elif solo_altas:
        cabecera = [f"    // {cfg['titulo_rescate']}",
                    '    // Extranjeros cuya última promotora no está en el juego, en la última',
                    '    // liga del juego que pisaron desde 2023 (historial de Fight Matrix).']
    else:
        cabecera = [f"    // {cfg['titulo']}",
                    '    // Altas de Fight Matrix y del circuito español (Sherdog). Los amateurs',
                    '    // reales entran con 0-0 como profesionales, todos en la AFL.']
    bloque = ['', '    // ========================================================================'] + cabecera + [
              '    // ========================================================================']
    for liga in sorted({a for a, _ in altas}):
        bloque.append(f'    // --- {liga}: {clase} ---')
        bloque += [l for a, l in altas if a == liga]
    texto[fin:fin] = bloque
    nuevo = '\n'.join(texto)
    print(cuenta)
    if '--detalle' in sys.argv:
        for k, v in sorted(detalle.items()):
            print(k, len(v), '|', '; '.join(v))
    if escribir:
        open(base.RUTA, 'w', encoding='utf-8', newline='').write(nuevo)
        with open(os.path.join(carpeta, 'renombres.tsv'), 'w', encoding='utf-8') as o:
            for a, b_ in sorted(renombrados.items()):
                o.write(f'{a}\t{b_}\n')
        if cfg['renivelar'] and not solo_altas:
            renivelar(clase, carpeta, cfg.get('ancla'))
        if cfg.get('anclar'):
            anclar(clase, cfg['anclar'], cfg['ancla'])
        if cfg.get('renivelar_puntos'):
            renivelar(clase, carpeta, solo_puntos=True)
        rankings(clase, cfg)
        campeones_al_nivel(clase, cfg)
        huecos()
        print('escrito')


def anclar(clase, ligas, ancla):
    """Pone los profesionales de LIGAS de este peso al nivel que esas ligas
    tienen en el peso ANCLA (ya medido con Fight Matrix). Para un peso que solo
    se repasa en el circuito español: las altas llegan con la vara de medir de
    Fight Matrix y lo que ya había en la AFL y WOW estaba en la escala antigua.
    Las altas de este bloque no se tocan."""
    filas, lineas = base.leer()
    inicio = max((i for i, l in enumerate(lineas) if 'ESPAÑOLES' in l and '//' in l), default=len(lineas))
    ocho = ['striking', 'grappling', 'submissions', 'takedownDefense', 'power', 'cardio', 'chin', 'fightIq']
    for liga in ligas:
        ref = [f['nivel'] for f in filas if f['peso'] == ancla and f['liga'] == liga and f['v'] + f['d'] > 0]
        propios = [f for f in filas if f['peso'] == clase and f['liga'] == liga and f['v'] + f['d'] > 0
                   and f['linea'] < inicio]
        if not ref or not propios:
            continue
        delta = sum(ref) / len(ref) - sum(f['nivel'] for f in propios) / len(propios)
        for f in propios:
            l = lineas[f['linea']]
            for k in ocho:
                l = re.sub(r'\b' + k + r': \d+', f'{k}: {max(35, min(99, round(f["attrs"][k] + delta)))}', l, count=1)
            lineas[f['linea']] = l
        print('anclado', liga, round(delta, 1), len(propios))
    open(base.RUTA, 'w', encoding='utf-8', newline='').write('\n'.join(lineas))


def renivelar(clase, carpeta, ancla=None, solo_puntos=False):
    """Pasa un peso a la vara de medir de Fight Matrix (ver generar.nivel).

    Quien tiene puntos recibe su nivel y conserva su forma: se mueven sus ocho
    atributos de nivel lo mismo. Quien no los tiene se mueve como la media de su
    liga. Los amateurs (0-0) y las altas ya vienen con su nivel.

    SOLO_PUNTOS: solo quien tiene puntos, sin mover las ligas. Para un peso que
    solo se repasa en el circuito español, donde Fight Matrix da únicamente los
    españoles: Fabià Sintes seguía en la UFA con el nivel de WOW.
    """
    filas, lineas = base.leer()
    fm = {base.normal(r['nombre']): r for r in csv.DictReader(
        open(os.path.join(carpeta, 'fm_fichas.tsv'), encoding='utf-8'), delimiter='\t')}
    ocho = ['striking', 'grappling', 'submissions', 'takedownDefense', 'power', 'cardio', 'chin', 'fightIq']
    inicio_altas = max((i for i, l in enumerate(lineas) if 'Altas de Fight Matrix' in l), default=len(lineas))
    deltas = {}
    for f in filas:
        if f['peso'] != clase or f['linea'] > inicio_altas or f['v'] + f['d'] == 0:
            continue
        r = fm.get(base.normal(f['nombre']))
        if r and r['puntos']:
            objetivo = generar.nivel(f['liga'], f['edad'], f['v'], f['d'], int(r['puntos']))
            f['_delta'] = objetivo - f['nivel']
            deltas.setdefault(f['liga'], []).append(f['_delta'])
    media = {} if solo_puntos else {liga: sum(d) / len(d) for liga, d in deltas.items()}
    # Una liga sin nadie con puntos en este peso se pone al nivel que tiene en
    # el peso de referencia: el M-2 del pluma estaba por encima de la ACA.
    if ancla and not solo_puntos:
        ref, propios = {}, {}
        for f in filas:
            if f['v'] + f['d'] == 0:
                continue
            if f['peso'] == ancla:
                ref.setdefault(f['liga'], []).append(f['nivel'])
            elif f['peso'] == clase and f['linea'] <= inicio_altas and f['liga'] not in media:
                propios.setdefault(f['liga'], []).append(f['nivel'])
        for liga, ns in propios.items():
            if ref.get(liga):
                media[liga] = sum(ref[liga]) / len(ref[liga]) - sum(ns) / len(ns)
    for f in filas:
        if f['peso'] != clase or f['linea'] > inicio_altas or f['v'] + f['d'] == 0:
            continue
        delta = f.get('_delta', media.get(f['liga'], 0))
        l = lineas[f['linea']]
        for k in ocho:
            v = max(35, min(99, round(f['attrs'][k] + delta)))
            l = re.sub(r'\b' + k + r': \d+', f'{k}: {v}', l, count=1)
        lineas[f['linea']] = l
    print('renivelado:', {liga: round(m, 1) for liga, m in sorted(media.items())})
    open(base.RUTA, 'w', encoding='utf-8', newline='').write('\n'.join(lineas))


def liga_de_etiqueta():
    """Etiqueta → liga, como kEtiquetasPorLiga (lib/world_sim.dart): RIZIN y
    RISING son la misma liga, y el juego junta su ranking."""
    t = open('lib/world_sim.dart', encoding='utf-8').read()
    t = t[t.index('kEtiquetasPorLiga'):]
    t = t[:t.index('};')]
    return {tag: liga for liga, tags in re.findall(r"'(\w+)':\s*\[([^\]]*)\]", t)
            for tag in re.findall(r"'(\w+)'", tags)}


def rankings(clase, cfg):
    """Campeones, el top 15 oficial de la UFA y rankings sin huecos, por liga."""
    UFA_TOP = cfg['ufa_top']
    de = liga_de_etiqueta()
    # Por el nombre sin tildes: "Bartosz Lesko" de la configuración es el
    # "Bartosz Leśko" de la base (pasó en el semipesado y el de KSW no subió).
    CAMPEONES = {de.get(tag, tag): base.normal(n) for tag, n in cfg['campeones'].items()}
    filas, lineas = base.leer()
    nuevas = {}
    por_liga = {}
    for f in filas:
        if f['peso'] == clase:
            por_liga.setdefault(de.get(f['liga'], f['liga']), []).append(f)

    def puesto(f, r):
        nuevas[f['linea']] = re.sub(r'\.\.rank=\d+', f'..rank={r}', nuevas.get(f['linea'], lineas[f['linea']]))
        f['rank'] = r

    for liga, campeon in CAMPEONES.items():
        for f in por_liga.get(liga, []):
            if f['rank'] == 0 and base.normal(f['nombre']) != campeon:
                puesto(f, 1)
            if base.normal(f['nombre']) == campeon:
                puesto(f, 0)
    # AFL: el título está vacante; los profesionales, por nivel, y el mejor hace
    # de campeón.
    afl = por_liga.get('AFL', [])
    pros = sorted((f for f in afl if f['v'] + f['d'] > 0), key=lambda f: -f['nivel'])
    # Salvo que tenga campeón profesional reciente (Joan Arastey, medio).
    pros.sort(key=lambda f: base.normal(f['nombre']) != CAMPEONES.get('AFL'))
    for i, f in enumerate(pros):
        puesto(f, i if i <= 15 else 99)
    for f in afl:
        if f['v'] + f['d'] == 0:
            puesto(f, 99)
    # Una liga con cinturón y sin campeón (el suyo se fue, o la liga empieza en
    # este peso): hace de campeón el mejor. Y la que empieza sin ranking, lo
    # recibe por nivel.
    for liga, fs in por_liga.items():
        if liga in ('DWC', 'AFL') or not fs:
            continue
        pros = sorted((f for f in fs if f['v'] + f['d'] > 0), key=lambda f: -f['nivel'])
        if not any(f['rank'] == 0 for f in fs) and pros:
            puesto(pros[0], 0)
        if not any(1 <= f['rank'] <= 15 for f in fs):
            for i, f in enumerate([f for f in pros if f['rank'] != 0][:15]):
                puesto(f, i + 1)
    # UFA: el top 15 oficial (en un peso que solo se ha repasado en el
    # circuito español no hay lista, y la UFA se queda como estaba).
    ufa = {base.normal(f['nombre']): f for f in por_liga.get('UFA', [])}
    top = [base.normal(n) for n in UFA_TOP]
    for k, f in ufa.items():
        if top and 1 <= f['rank'] <= 15 and k not in top:
            puesto(f, 99)
    for i, n in enumerate(top):
        if n in ufa:
            puesto(ufa[n], i + 1)
    # Un solo campeón por liga: si dos etiquetas de la misma liga traían el
    # suyo, se queda el de más nivel.
    for liga, fs in por_liga.items():
        campeones = sorted((f for f in fs if f['rank'] == 0), key=lambda f: -f['nivel'])
        if liga in CAMPEONES:
            campeones.sort(key=lambda f: base.normal(f['nombre']) != CAMPEONES[liga])
        for f in campeones[1:]:
            puesto(f, 1)
    # Sin huecos: 1, 2, 3... en el orden que tenían, y quince como mucho.
    for liga, fs in por_liga.items():
        ranked = sorted((f for f in fs if 1 <= f['rank'] <= 15), key=lambda f: (f['rank'], -f['nivel']))
        for i, f in enumerate(ranked):
            r = i + 1 if i < 15 else 99
            if f['rank'] != r:
                puesto(f, r)
    for i, l in nuevas.items():
        lineas[i] = l
    open(base.RUTA, 'w', encoding='utf-8', newline='').write('\n'.join(lineas))


def campeones_al_nivel(clase, cfg):
    """Un campeón de verdad no puede estar por debajo de su liga. Quien entra
    solo con su ficha de Sherdog (sin puntos de Fight Matrix) recibe el nivel de
    un peleador de circuito, 56-64 (generar.nivel): Muhidin Abubakar, campeón
    de los UAE Warriors con 14-1, quedaba en 64 con la liga en 70. Se le sube
    al nivel medio de los cinco mejores de su liga, con la misma forma."""
    de = liga_de_etiqueta()
    campeones = {de.get(tag, tag): n for tag, n in cfg['campeones'].items()}
    filas, lineas = base.leer()
    ocho = ['striking', 'grappling', 'submissions', 'takedownDefense', 'power', 'cardio', 'chin', 'fightIq']
    por_liga = {}
    for f in filas:
        if f['peso'] == clase and f['v'] + f['d'] > 0:
            por_liga.setdefault(de.get(f['liga'], f['liga']), []).append(f)
    subidos = []
    for liga, nombre in campeones.items():
        fs = por_liga.get(liga, [])
        c = next((f for f in fs if base.normal(f['nombre']) == base.normal(nombre) and f['rank'] == 0), None)
        otros = sorted((f['nivel'] for f in fs if f is not c), reverse=True)[:5]
        if not c or not otros:
            continue
        objetivo = sum(otros) / len(otros)
        if c['nivel'] >= objetivo - 1:
            continue
        delta = objetivo - c['nivel']
        l = lineas[c['linea']]
        for k in ocho:
            v = max(35, min(99, round(c['attrs'][k] + delta)))
            l = re.sub(r'\b' + k + r': \d+', f'{k}: {v}', l, count=1)
        lineas[c['linea']] = l
        subidos.append(f"{nombre} ({liga}) {c['nivel']:.0f}->{objetivo:.0f}")
    print('campeones al nivel de su liga:', subidos)
    open(base.RUTA, 'w', encoding='utf-8', newline='').write('\n'.join(lineas))


def huecos():
    """Cierra los huecos de los rankings de todos los pesos: quien pasa de un
    peso a otro deja su puesto libre en el de antes. Y si un ranking se queda
    con menos de quince, lo completan los mejores profesionales sin puesto: si
    no, el juego lo rellena con inventados (pasó en el ligero de la AFL al
    irse Oriol Arenas, Jose Sanchez e Iwanderson da Silva Caldas al pluma)."""
    de = liga_de_etiqueta()
    filas, lineas = base.leer()
    grupos = {}
    for f in filas:
        grupos.setdefault((f['peso'], de.get(f['liga'], f['liga'])), []).append(f)
    cambios = 0
    for (peso, liga), fs in grupos.items():
        ranked = sorted((f for f in fs if 1 <= f['rank'] <= 15), key=lambda f: (f['rank'], -f['nivel']))
        if len(ranked) < 15:
            libres = sorted((f for f in fs if f['rank'] > 15 and f['v'] + f['d'] > 0), key=lambda f: -f['nivel'])
            ranked += libres[:15 - len(ranked)]
        # Una liga con cinturón cuyo campeón se fue a otro peso: sube el número
        # uno (Miguel Navarro, campeón del ligero de la AFL, pelea en el wélter).
        if liga != 'DWC' and ranked and not any(f['rank'] == 0 for f in fs):
            campeon = ranked.pop(0)
            lineas[campeon['linea']] = re.sub(r'\.\.rank=\d+', '..rank=0', lineas[campeon['linea']])
            cambios += 1
        for i, f in enumerate(ranked):
            if f['rank'] != i + 1:
                lineas[f['linea']] = re.sub(r'\.\.rank=\d+', f'..rank={i + 1}', lineas[f['linea']])
                cambios += 1
    print('huecos cerrados:', cambios)
    open(base.RUTA, 'w', encoding='utf-8', newline='').write('\n'.join(lineas))


if __name__ == '__main__':
    main()
