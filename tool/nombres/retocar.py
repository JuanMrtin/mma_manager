"""Los nombres de la base: los reales, para trabajar los rosters, o los
retocados, los que se publican. El jugador (noviembre de 2026): "cambia los
nombres de los peleadores un poco, como estaban antes, reconocibles pero que
no sean iguales; los reales guárdalos para sacarlos como paquete de la
comunidad, y con las compañías igual".

Uso (desde la raíz del repo):
    python tool/nombres/retocar.py cambiar   base con nombres reales -> retocados
    python tool/nombres/retocar.py reales    base retocada -> nombres reales
    python tool/nombres/retocar.py paquete   rehace paquetes/nombres_reales.json
    python tool/nombres/retocar.py muestra   unos cuantos retocados al azar

`cambiar` reutiliza los nombres de la copia de abril (tool/nombres/aplicadas.tsv:
"Ilia Topurava" por Ilia Topuria) y, para quien entró después, retoca el
apellido con el mismo estilo (Babaev -> Babaliev, Niedzielski -> Niedzielsiak,
Nakano -> Nakanoda, Suzuki -> Suzukawa, Dobson -> Dobsen). Ningún nombre
retocado coincide con uno real de la base ni con otro retocado. El apodo que
lleva el apellido real se retoca igual.

Escribe:
- lib/fighter_database.dart con los nombres retocados;
- tool/nombres/cambiados.tsv: real, retocado, apodo real, apodo retocado. Es la
  verdad para volver atrás (`reales`) y para el paquete;
- paquetes/nombres_reales.json: el paquete de la comunidad con los nombres
  reales de los peleadores y de las promotoras. NO va dentro del juego.

Para peinar la base otra vez (tool/ligero): `reales`, peinar, `cambiar`.
"""
import csv
import json
import math
import os
import re
import sys
import unicodedata

AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.join(AQUI, '..', '..')
BASE = os.path.join(RAIZ, 'lib', 'fighter_database.dart')
TSV = os.path.join(AQUI, 'cambiados.tsv')
ABRIL = os.path.join(AQUI, 'aplicadas.tsv')
PAQUETE = os.path.join(RAIZ, 'paquetes', 'nombres_reales.json')

LINEA = re.compile(r'Fighter\(name: "(?P<nombre>[^"]*)", nickname: "(?P<apodo>[^"]*)"')

# Las promotoras: siglas del juego -> nombre y siglas reales (el juego ya las
# lleva cambiadas; el paquete las devuelve).
LIGAS_REALES = {
    'IMAF': ('IMMAF World Amateur Championship', 'IMMAF'),
    'AFL': ('Ansgar Fighting League', 'AFL'),
    'WOW': ('WOW FC', 'WOW'),
    'AKL': ('African Knockout', 'AKO'),
    'CBC': ('Combate Global', 'CG'),
    'MPL': ('Mangu', 'MANGU'),
    'ALP': ('Alash Pride', 'ALASH'),
    'SLV': ('Jungle Fight', 'JF'),
    'NZF': ('Naiza FC', 'NAIZA'),
    'JSK': ('Jue Cheng King', 'JCK'),
    'SHB': ('Shooto Brazil', 'SHB'),
    'SHO': ('Shooto', 'SHO'),
    'OCG': ('Octagon', 'OCT'),
    'BKC': ('Black Combat', 'BKC'),
    'OPF': ('Open FC', 'OFC'),
    'DPT': ('DEEP', 'DEEP'),
    'CFF': ('Cage Fury FC', 'CFFC'),
    'RFC': ('Road FC', 'ROAD'),
    'PNK': ('Pancrase', 'PNK'),
    'FUR': ('Fury FC', 'FURY'),
    'ARS': ('Ares FC', 'ARES'),
    'RCH': ('Russian Cagefighting Championship', 'RCC'),
    'HXM': ('Hexagone MMA', 'HEX'),
    'FNT': ('Fight Nation Championship', 'FNC'),
    'BCF': ('Brave CF', 'BRAVE'),
    'LGA': ('Legacy Fighting Alliance', 'LFA'),
    'OKT': ('Oktagon MMA', 'OKT'),
    'M2': ('M-1 Global', 'M-1'),
    'GWR': ('UAE Warriors', 'UAEW'),
    'AMK': ('AMC Fight Nights', 'AMC'),
    'CWL': ('Cage Warriors', 'CW'),
    'KSV': ('KSW', 'KSW'),
    'ACL': ('Absolute Championship Akhmat', 'ACA'),
    'RIZ': ('Rizin FF', 'RIZIN'),
    'ONI': ('ONE Championship', 'ONE'),
    'PFC': ('Professional Fighters League', 'PFL'),
    'DWC': ("Dana White's Contender Series", 'DWCS'),
    'UFA': ('Ultimate Fighting Championship', 'UFC'),
}

PARTICULAS = {'jr', 'jr.', 'junior', 'filho', 'neto', 'ii', 'iii', 'iv', 'uulu', 'kyzy', 'de', 'da', 'do', 'dos',
              'das', 'del', 'la', 'van', 'von', 'el', 'al', 'ben', 'bin', 'e', 'y', 'le', 'di', 'du', 'der', 'den'}


# Apellidos de dos o tres letras que también son partículas (Junyi Du, Quang
# Le, Bai La, Emir-Can Al).
APELLIDOS_CORTOS = {'du', 'le', 'la', 'de', 'al', 'del', 'el', 'da', 'do'}


def plano(s):
    return unicodedata.normalize('NFKD', s).encode('ascii', 'ignore').decode().lower()


def fnv(s):
    h = 0x811c9dc5
    for c in s.encode('utf-8'):
        h = ((h ^ c) * 0x01000193) & 0xffffffff
    return h


CAMBIO_VOCAL = {'a': 'e', 'e': 'a', 'i': 'e', 'o': 'a', 'u': 'o'}


def letras(s):
    """[s] en minúsculas sin acentos, letra a letra (misma longitud que [s])."""
    out = []
    for c in s:
        p = unicodedata.normalize('NFKD', c).encode('ascii', 'ignore').decode().lower()
        out.append(p[:1] or c.lower())
    return ''.join(out)


class Corpus:
    """Los apellidos reales de la base: de ellos salen los retoques. Primero,
    otro apellido real que empieza igual (Soto -> Sotelo, Silva -> Silveira,
    Park -> Parker); si no hay, el apellido hasta un punto y un final real que
    sigue a las mismas letras (Figuer + edo). Así el retoque suena a nombre y
    no a errata."""

    def __init__(self, nombres, pila=False):
        """Con [pila], el corpus son los nombres de pila (para "Edson Junior",
        donde lo que se retoca es el nombre)."""
        self.apellidos = {}   # plano -> como se escribe
        self.veces = {}       # plano -> cuántos lo llevan
        self.por_inicio = {}  # tres primeras letras -> apellidos
        self.colas = {}       # tres letras -> {lo que sigue: veces}
        self.colas2 = {}      # dos letras -> {lo que sigue: veces}
        self.finales = {}     # final -> cuántos apellidos acaban así
        self.tri = {}         # trigramas de letras, para ver si algo suena a apellido
        self.bi = {}
        for n in nombres:
            partes = [p for p in n.split(' ') if letras(p).strip('.') not in PARTICULAS]
            if len(partes) < 2:
                continue
            seg = (partes[0] if pila else partes[-1]).split('-')[-1]
            s = letras(seg)
            if len(s) < 3 or not s.isalpha():
                continue
            self.veces[s] = self.veces.get(s, 0) + 1
            if s in self.apellidos:
                continue
            self.apellidos[s] = seg
            self.por_inicio.setdefault(s[:3], []).append(s)
            for j in range(2, len(s)):
                cola = s[j:]
                if 2 <= len(cola) <= 4:
                    d = self.colas2.setdefault(s[j - 2:j], {})
                    d[cola] = d.get(cola, 0) + 1
                    if j >= 3:
                        d = self.colas.setdefault(s[j - 3:j], {})
                        d[cola] = d.get(cola, 0) + 1
            for k in range(1, 6):
                if len(s) > k + 1:
                    self.finales[s[-k:]] = self.finales.get(s[-k:], 0) + 1
            w = '^^' + s + '$'
            for i in range(2, len(w)):
                self.tri[w[i - 2:i + 1]] = self.tri.get(w[i - 2:i + 1], 0) + 1
                self.bi[w[i - 2:i]] = self.bi.get(w[i - 2:i], 0) + 1

    def candidatos(self, tok):
        """Formas retocadas de [tok], de la más natural a la menos, con su nota."""
        s = letras(tok)
        n = len(s)
        puntos = {}

        def poner(c, p):
            if letras(c) != s and len(c) >= 3:
                puntos[c] = max(puntos.get(c, -99), p)

        # 1. Otro apellido real que empieza igual.
        minimo = max(3, -(-n // 2))
        for t in self.por_inicio.get(s[:3], ()):
            if t == s or abs(len(t) - n) > 3:
                continue
            L = 0
            while L < min(n, len(t)) and t[L] == s[L]:
                L += 1
            cambio = (n - L) + (len(t) - L)
            # Que compartan al menos la mitad del más largo (Pita no es
            # Pitbull) y que cambien dos letras o más (Isaes parece errata).
            if L < minimo or 2 * L < max(n, len(t)) or cambio < 2:
                continue
            p = 4 + 6 * L / n - 0.4 * abs(len(t) - n) + 0.3 * math.log(1 + self.veces[t])
            if t[-2:] == s[-2:]:
                p += 1.5
            poner(tok[:L] + self.apellidos[t][L:].lower(), p)
        # 2. El apellido hasta un punto y un final real que sigue a las
        #    mismas letras.
        for k in range(n - 1, max(3, -(-n * 6 // 10)) - 1, -1):
            for tabla, extra in ((self.colas.get(s[k - 3:k], {}), 1.0), (self.colas2.get(s[k - 2:k], {}), 0.0)):
                for cola, veces in tabla.items():
                    c = tok[:k] + cola
                    fin = self.finales.get(cola, 0)
                    if (n - k) + len(cola) < 3 or not (n - 2 <= len(c) <= n + 2) or fin < 5:
                        continue
                    # La misma última letra: un apellido portugués no acaba en
                    # -ov (Ribeiro no da Ribeirov). Y no vale meter letras
                    # delante del mismo final (Umarov no da Umaronov).
                    if cola[-1] != s[-1] or cola.endswith(s[k:]):
                        continue
                    p = extra + 6 * k / n + 0.35 * math.log(1 + veces) + 0.25 * math.log(1 + fin)
                    if cola[-2:] == s[-2:]:
                        p += 1.0
                    poner(c, p)
        # 3. Si no hay nada de lo anterior: otra vocal en la última sílaba
        #    (Baudot -> Baudet) o un final corto (Havran -> Havranek), lo que
        #    mejor suene según los apellidos de la base. Por debajo de todo
        #    lo anterior.
        if n >= 3:  # siempre, por si lo anterior ya está cogido
            for i in range(n - 1, 1, -1):
                if s[i] in CAMBIO_VOCAL:
                    for v in 'aeiou':
                        if v != s[i]:
                            poner(tok[:i] + v + tok[i + 1:], -10 + self.suena(letras(tok[:i] + v + tok[i + 1:]), i))
                    break
            finales = ['s', 'es', 'er', 'an', 'i', 'o', 'a', 'e', 'ek', 'is', 'y', 'el']
            if s.endswith(('ov', 'ev', 'in', 'iy', 'yi', 'ko', 'uk', 'bek', 'ali')):
                finales += ['ov', 'in', 'ev']
            for f in finales:
                c = tok + f
                poner(c, -10 + self.suena(letras(c), n) - 0.25 * len(f))
        return sorted(puntos.items(), key=lambda kv: (-kv[1], kv[0]))

    def suena(self, c, desde):
        """Lo que se parece [c] a un apellido de la base desde la letra
        [desde] (media del logaritmo de cada trigrama)."""
        w = '^^' + c + '$'
        total, k = 0.0, 0
        for i in range(max(2, desde + 1), len(w)):
            total += math.log((self.tri.get(w[i - 2:i + 1], 0) + 0.05) / (self.bi.get(w[i - 2:i], 0) + 1.5))
            k += 1
        return total / max(1, k)


def corto(tok):
    """Un apellido de tres letras o menos (Tau, Kim, Wu): una letra cambia o se
    añade."""
    out = []
    lo = letras(tok)
    for i in range(len(tok) - 1, 0, -1):
        if lo[i] in CAMBIO_VOCAL:
            out.append(tok[:i] + CAMBIO_VOCAL[lo[i]] + tok[i + 1:])
            break
    out.append(tok + ('n' if lo[-1:] in 'aeiou' else 'e'))
    out.append(tok + ('g' if lo.endswith('n') else 'h'))
    return out


def retocar(nombre, ocupados, reales, corpus, corpus_pila):
    """El nombre retocado de [nombre], que no esté en [ocupados] ni sea real.
    Devuelve el nombre, la palabra que cambió y cómo quedó."""
    partes = nombre.split(' ')
    # El apellido: la última palabra que no sea partícula ni sufijo.
    idx = [i for i, p in enumerate(partes) if letras(p).strip('.') not in PARTICULAS]
    if not idx:
        idx = [len(partes) - 1]
    i = idx[-1]
    if i == 0 and len(partes) == 2 and letras(partes[1]) in APELLIDOS_CORTOS:
        i = 1
    tok = partes[i]
    # Coreanos en su orden (Kim Dong-hyun) o apellidos compuestos: el trozo
    # tras el guion.
    pre = ''
    if '-' in tok:
        pre, tok = tok.rsplit('-', 1)
        pre += '-'
    # Si lo que se toca es el nombre de pila (Edson Junior, Junyi Du), con
    # nombres de pila.
    de = corpus_pila if i == 0 and len(partes) > 1 else corpus
    puntuados = de.candidatos(tok) if len(tok) >= 3 else []
    lista = [c for c, _ in puntuados]
    # Variedad: entre los dos mejores, si están igual de bien, el que toque
    # por el nombre.
    if puntuados:
        cerca = [c for c, p in puntuados[:2] if p >= puntuados[0][1] - 0.8]
        elegido = cerca[fnv(nombre) % len(cerca)]
        lista = [elegido] + [c for c in lista if c != elegido]
    if len(lista) < 3 and len(tok) <= 4:
        lista += [c for c in corto(tok) if c not in lista]
    for c in lista:
        nuevo = ' '.join(partes[:i] + [pre + c] + partes[i + 1:])
        if nuevo not in ocupados and letras(nuevo) not in reales:
            return nuevo, tok, c
    # Como último recurso, una letra más en el nombre de pila.
    for extra in 'aeiosn':
        nuevo = ' '.join([partes[0] + extra] + partes[1:])
        if nuevo not in ocupados and letras(nuevo) not in reales:
            return nuevo, partes[0], partes[0] + extra
    raise SystemExit(f'Sin nombre retocado para {nombre}')


def leer_base():
    with open(BASE, encoding='utf-8', newline='') as f:
        return f.read().split('\n')


def escribir_base(lineas):
    with open(BASE, 'w', encoding='utf-8', newline='') as f:
        f.write('\n'.join(lineas))


def leer_tsv():
    if not os.path.exists(TSV):
        return []
    return list(csv.DictReader(open(TSV, encoding='utf-8'), delimiter='\t'))


def _apodo(apodo, real, nuevo):
    """El apodo que lleva el apellido real ("Aby" de Aaron Aby) cambia igual."""
    if not apodo:
        return apodo
    viejas, nuevas = real.split(' '), nuevo.split(' ')
    if len(viejas) != len(nuevas):
        return apodo
    for v, n in zip(viejas, nuevas):
        if v != n and len(v) >= 4 and v.lower() in apodo.lower():
            apodo = re.sub(re.escape(v), n, apodo, flags=re.I)
    return apodo


def _abril_vale(real, hoy):
    """El nombre de abril sirve si no trae letras rotas y si cambió el apellido:
    los que solo tocaban el nombre de pila (Aleksandara Jankovic, Cyril Gane)
    se quedaban demasiado cerca del real o sonaban mal."""
    r, h = real.split(' '), hoy.split(' ')
    if '\ufffd' in hoy:
        return False
    return not (len(r) >= 2 and r[1:] == h[1:])


def cambiar():
    lineas = leer_base()
    anteriores = {r['real']: r for r in leer_tsv()}
    nombres = [m.group('nombre') for m in map(LINEA.search, lineas) if m]
    # Si la base ya está retocada, retocarla otra vez la estropea.
    ya = {r['retocado'] for r in anteriores.values()}
    if sum(1 for n in nombres if n in ya) > len(nombres) // 2:
        raise SystemExit('La base ya lleva los nombres retocados. Para peinarla: reales, peinar, cambiar.')
    reales = {letras(n) for n in nombres}
    corpus = Corpus(nombres)
    corpus_pila = Corpus(nombres, pila=True)
    # La copia de abril: real -> fila (hoy, apodo de entonces).
    abril = {}
    for r in csv.DictReader(open(ABRIL, encoding='utf-8'), delimiter='\t'):
        if r['real'] and r['hoy'] and r['real'] != r['hoy']:
            abril.setdefault(r['real'], r)
    ocupados = set()
    filas = []
    usados_abril = 0
    for k, l in enumerate(lineas):
        m = LINEA.search(l)
        if not m:
            continue
        real, apodo = m.group('nombre'), m.group('apodo')
        r = anteriores.get(real)
        a = abril.get(real)
        if r and r['retocado'] not in ocupados and letras(r['retocado']) not in reales:
            nuevo, apodo_nuevo = r['retocado'], r['apodo_retocado']
        elif a and _abril_vale(real, a['hoy']) and a['hoy'] not in ocupados and letras(a['hoy']) not in reales:
            nuevo = a['hoy']
            apodo_nuevo = a['apodo_hoy'] if a['apodo_real'] == apodo and a['apodo_hoy'] else _apodo(apodo, real, nuevo)
            usados_abril += 1
        else:
            nuevo, _, _ = retocar(real, ocupados, reales, corpus, corpus_pila)
            apodo_nuevo = _apodo(apodo, real, nuevo)
        ocupados.add(nuevo)
        filas.append({'real': real, 'retocado': nuevo, 'apodo_real': apodo, 'apodo_retocado': apodo_nuevo})
        l2 = l.replace(f'name: "{real}"', f'name: "{nuevo}"', 1)
        l2 = l2.replace(f'nickname: "{apodo}"', f'nickname: "{apodo_nuevo}"', 1)
        lineas[k] = l2
    escribir_base(lineas)
    with open(TSV, 'w', encoding='utf-8', newline='') as o:
        w = csv.DictWriter(o, fieldnames=['real', 'retocado', 'apodo_real', 'apodo_retocado'], delimiter='\t',
                           lineterminator='\n')
        w.writeheader()
        for f in sorted(filas, key=lambda f: f['real']):
            w.writerow(f)
    paquete(filas)
    iguales = sum(1 for f in filas if letras(f['real']) == letras(f['retocado']))
    print(f'{len(filas)} peleadores; {usados_abril} con el nombre de abril; {iguales} iguales al real')


def muestra(n=60):
    """Unos cuantos retocados al azar, para mirarlos (python retocar.py muestra)."""
    import random
    filas = [f for f in leer_tsv()]
    random.seed(int(sys.argv[2]) if len(sys.argv) > 2 else 1)
    for f in random.sample(filas, n):
        print(f"{f['real']:34} {f['retocado']}")


def atletas(ya):
    """Los de los otros deportes (tool/deportes/retocados.tsv) y los de la
    historia (tool/nombres/historicos.tsv), si no están ya."""
    pares = {}
    for ruta in (os.path.join('tool', 'deportes', 'retocados.tsv'), os.path.join('tool', 'nombres', 'historicos.tsv')):
        with open(ruta, encoding='utf-8') as f:
            for a, b in [l.rstrip('\n').split('\t') for l in f][1:]:
                pares.setdefault(b, a)
    return [{'id': b, 'name': a} for b, a in sorted(pares.items()) if b not in ya]


def paquete(filas):
    os.makedirs(os.path.dirname(PAQUETE), exist_ok=True)
    p = {
        'format': 'mma-manager-pack',
        'formatVersion': 1,
        'id': 'comunidad.nombres-reales',
        'name': 'Nombres reales',
        'version': '2026.11',
        'author': 'Comunidad',
        'description': 'Los nombres reales de los peleadores y de las promotoras. Paquete de la comunidad: '
                       'no forma parte del juego.',
        'language': 'es',
        'fighters': [
            {'id': f['retocado'], 'name': f['real'],
             **({'nickname': f['apodo_real']} if f['apodo_real'] != f['apodo_retocado'] else {})}
            for f in sorted(filas, key=lambda f: f['retocado'])
        ] + atletas({f['retocado'] for f in filas}),
        'leagues': [{'id': k, 'name': n, 'acronym': s} for k, (n, s) in LIGAS_REALES.items()],
    }
    with open(PAQUETE, 'w', encoding='utf-8', newline='\n') as o:
        json.dump(p, o, ensure_ascii=False, indent=1)
        o.write('\n')


def reales():
    filas = leer_tsv()
    por_retocado = {f['retocado']: f for f in filas}
    lineas = leer_base()
    n = 0
    for k, l in enumerate(lineas):
        m = LINEA.search(l)
        if not m or m.group('nombre') not in por_retocado:
            continue
        f = por_retocado[m.group('nombre')]
        l2 = l.replace(f'name: "{f["retocado"]}"', f'name: "{f["real"]}"', 1)
        l2 = l2.replace(f'nickname: "{m.group("apodo")}"', f'nickname: "{f["apodo_real"]}"', 1)
        lineas[k] = l2
        n += 1
    escribir_base(lineas)
    print(f'{n} nombres reales puestos')


if __name__ == '__main__':
    {'cambiar': cambiar, 'reales': reales, 'muestra': muestra, 'paquete': lambda: paquete(leer_tsv())}[sys.argv[1]]()
