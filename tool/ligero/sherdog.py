"""Lee Sherdog para peinar el ligero: carteles de una promotora y fichas de
peleadores.

Uso:
    python tool/ligero/sherdog.py eventos CACHE SALIDA.tsv ORGANIZACION...
        Lista los eventos de cada organización (URL de /organizations/...).
    python tool/ligero/sherdog.py carteles CACHE EVENTOS.tsv SALIDA.tsv DESDE
        Lee cada evento desde la fecha DESDE (AAAA-MM-DD): una línea por pelea,
        con su peso y los dos peleadores.
    python tool/ligero/sherdog.py fichas CACHE URLS.txt SALIDA.tsv
        Lee la ficha de cada peleador: nacionalidad, nacimiento, peso, gimnasio,
        récord profesional y amateur, y su última pelea de cada tipo.
    python tool/ligero/sherdog.py buscar CACHE NOMBRES.tsv SALIDA.tsv
        Busca la ficha de cada nombre (con su récord v-d-e al lado).

CACHE es una carpeta donde se guarda cada página descargada, para no pedirla
dos veces. Una petición por segundo.
"""
import hashlib
import html
import os
import re
import sys
import time
import urllib.parse
import urllib.request

BASE = 'https://www.sherdog.com'


def bajar(cache, url):
    os.makedirs(cache, exist_ok=True)
    ruta = os.path.join(cache, hashlib.md5(url.encode()).hexdigest() + '.html')
    if os.path.exists(ruta):
        with open(ruta, encoding='utf-8') as f:
            return f.read()
    for intento in range(3):
        try:
            req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
            h = urllib.request.urlopen(req, timeout=30).read().decode('utf-8', 'replace')
            break
        except Exception as e:  # una página caída no para la lectura
            print('fallo', url, e, flush=True)
            time.sleep(5 * (intento + 1))
    else:
        return ''
    with open(ruta, 'w', encoding='utf-8') as f:
        f.write(h)
    time.sleep(1)
    return h


def plano(h):
    h = re.sub(r'<(script|style).*?</\1>', '', h, flags=re.S)
    t = re.sub(r'<br\s*/?>', ' ', h)
    t = re.sub(r'<[^>]+>', ' | ', t)
    return html.unescape(re.sub(r'(\s*\|\s*)+', ' | ', t))


def eventos(cache, salida, organizaciones):
    with open(salida, 'w', encoding='utf-8') as o:
        for org in organizaciones:
            h = bajar(cache, org)
            tramo = org.rstrip('/').split('/')[-1]
            # La página de la organización también enseña los próximos eventos
            # de la UFC y la PFL en un recuadro: se quedan fuera.
            for ev in dict.fromkeys(re.findall(r'href="(/events/[^"]+)"', h)):
                if 'UFC-' in ev or 'Professional-Fighters-League' in ev:
                    continue
                o.write(f'{tramo}\t{BASE}{ev}\n')


TOKEN = re.compile(r'href="(/fighter/[^"]+)"><span itemprop="name">(.*?)</span>'
                   r'|class="weight_class">([^<]*)<'
                   r'|class="final_result ([a-z]+)"')


def carteles(cache, entrada, salida, desde):
    with open(entrada, encoding='utf-8') as f, open(salida, 'w', encoding='utf-8') as o:
        o.write('org\tevento\tfecha\tnombre_evento\tpeso\ta_url\ta_nombre\ta_res\tb_url\tb_nombre\tb_res\n')
        for linea in f:
            org, url = linea.rstrip('\n').split('\t')
            h = bajar(cache, url)
            m = re.search(r'itemprop="startDate" content="(\d{4}-\d\d-\d\d)', h)
            fecha = m.group(1) if m else ''
            if not fecha or fecha < desde:
                continue
            m = re.search(r'<h1[^>]*>\s*<span itemprop="name">(.*?)</span>', h, re.S)
            nombre_ev = html.unescape(re.sub(r'<[^>]+>', ' ', m.group(1))).strip() if m else ''
            peleadores, peso, resultados = [], '', []
            for f_url, f_nombre, w, res in TOKEN.findall(h):
                if w:
                    peso = w.strip()
                elif res:
                    resultados.append(res)
                elif f_url:
                    nombre = html.unescape(re.sub(r'<br\s*/?>', ' ', f_nombre)).strip()
                    peleadores.append((BASE + f_url, re.sub(r'\s+', ' ', nombre), peso, len(resultados)))
            # Las peleas van por parejas en el orden del cartel; el peso está
            # entre los dos peleadores, así que manda el del segundo.
            for i in range(0, len(peleadores) - 1, 2):
                a, b = peleadores[i], peleadores[i + 1]
                ra = resultados[a[3]] if a[3] < len(resultados) else ''
                rb = resultados[b[3]] if b[3] < len(resultados) else ''
                o.write('\t'.join([org, url, fecha, nombre_ev, b[2], a[0], a[1], ra, b[0], b[1], rb]) + '\n')


def historial(t, titulo):
    """Filas de una tabla del historial: (resultado, rival, evento, fecha)."""
    # "FIGHT HISTORY - PRO EXHIBITION" no es la tabla de profesionales: Jordi
    # Nacher pasaba por profesional con una exhibición.
    m = re.search(re.escape(titulo) + r' \|', t)
    i = m.start() if m else -1
    if i < 0:
        return []
    fin = min([j for j in (t.find('FIGHT HISTORY', i + 10), t.find('RELATED NEWS', i)) if j > 0] or [len(t)])
    trozo = t[i:fin]
    filas = re.findall(r'\| (win|loss|draw|NC) \| ([^|]+) \| ([^|]+) \| ([A-Z][a-z]{2}) / (\d\d) / (\d{4}) \|', trozo)
    meses = {m: n for n, m in enumerate(['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug',
                                         'Sep', 'Oct', 'Nov', 'Dec'], 1)}
    return [(r, rival.strip(), ev.strip(), f'{a}-{meses.get(mes, 1):02d}-{d}')
            for r, rival, ev, mes, d, a in filas]


def numero(t, patron):
    m = re.search(patron, t)
    return m.group(1) if m else ''


def fichas(cache, entrada, salida):
    with open(entrada, encoding='utf-8') as f:
        urls = [l.strip() for l in f if l.strip()]
    campos = ['url', 'nombre', 'apodo', 'pais', 'nacimiento', 'peso', 'clase', 'gimnasio',
              'v', 'd', 'e', 'ko', 'sub', 'ko_rec', 'sub_rec', 'pro_peleas', 'pro_ultima_fecha', 'pro_ultimo_evento',
              'am_v', 'am_d', 'am_ultima_fecha', 'am_ultimo_evento']
    with open(salida, 'w', encoding='utf-8') as o:
        o.write('\t'.join(campos) + '\n')
        for url in urls:
            h = bajar(cache, url)
            if not h:
                continue
            t = plano(h)
            nombre = numero(h, r'class="fn">([^<]+)<')
            apodo = numero(h, r'class="nickname"><em>"?([^<"]+)"?</em>')
            pais = numero(h, r'itemprop="nationality">([^<]+)<')
            nac = numero(h, r'itemprop="birthDate">([^<]+)<')
            peso = numero(h, r'itemprop="weight">([^<]+)<')
            clase = numero(t, r'CLASS \| ([A-Za-z ]+?) \|')
            gimnasio = numero(h, r'itemprop="memberOf"[^>]*>.*?itemprop="name">([^<]+)<') if 'memberOf' in h else ''
            v = numero(t, r'\| Wins \| (\d+) \|')
            d = numero(t, r'\| Losses \| (\d+) \|')
            e = numero(t, r'\| Draws \| (\d+) \|') or '0'
            ko = numero(t, r'\| Wins \| \d+ \| KO \| / \| TKO \| (\d+) \|')
            sub = numero(t, r'\| Wins \| \d+ \| KO \| / \| TKO \| \d+ \| \d+% \| SUBMISSIONS \| (\d+) \|')
            ko_rec = numero(t, r'\| Losses \| \d+ \| KO \| / \| TKO \| (\d+) \|')
            sub_rec = numero(t, r'\| Losses \| \d+ \| KO \| / \| TKO \| \d+ \| \d+% \| SUBMISSIONS \| (\d+) \|')
            pro = historial(t, 'FIGHT HISTORY - PRO')
            am = historial(t, 'FIGHT HISTORY - AMATEUR')
            fila = [url, nombre.strip(), apodo.strip(), pais.strip(), nac.strip(), peso.strip(), clase,
                    html.unescape(gimnasio).strip(), v or '0', d or '0', e, ko or '0', sub or '0',
                    ko_rec or '0', sub_rec or '0',
                    str(len(pro)), pro[0][3] if pro else '', pro[0][2] if pro else '',
                    str(sum(1 for x in am if x[0] == 'win')), str(sum(1 for x in am if x[0] == 'loss')),
                    am[0][3] if am else '', am[0][2] if am else '']
            o.write('\t'.join(fila) + '\n')
            o.flush()


def buscar(cache, entrada, salida):
    """Busca en Sherdog a cada peleador de ENTRADA (nombre y récord v-d-e, por
    tabuladores) y se queda con la ficha de mismo nombre cuyo récord cuadra:
    hay homónimos, y el récord es lo que los separa."""
    import unicodedata

    def normal(n):
        n = unicodedata.normalize('NFKD', n).encode('ascii', 'ignore').decode().lower()
        return ' '.join(re.sub(r'[^a-z ]', ' ', n).split())

    with open(entrada, encoding='utf-8') as f, open(salida, 'w', encoding='utf-8') as o:
        for linea in f:
            nombre, record = linea.rstrip('\n').split('\t')[:2]
            # Sin récord (Fight Matrix no lo da a algunos): no se puede separar
            # a los homónimos y no se busca.
            try:
                v, d = (int(x) for x in record.split('-')[:2])
            except ValueError:
                o.write(nombre + '\t\n')
                continue
            q = urllib.parse.quote_plus(nombre)
            h = bajar(cache, f'{BASE}/stats/fightfinder?SearchTxt={q}')
            i = h.find('fightfinder_result')
            enlaces = re.findall(r'href="(/fighter/[^"]+)">([^<]+)</a>', h[i:] if i >= 0 else '')
            mejor = ''
            for url, texto in enlaces:
                if normal(texto) != normal(nombre):
                    continue
                t = plano(bajar(cache, BASE + url))
                fv = numero(t, r'\| Wins \| (\d+) \|')
                fd = numero(t, r'\| Losses \| (\d+) \|')
                if fv and fd and abs(int(fv) - v) <= 1 and abs(int(fd) - d) <= 1:
                    mejor = BASE + url
                    break
            o.write(f'{nombre}\t{mejor}\n')
            o.flush()


if __name__ == '__main__':
    orden, cache = sys.argv[1], sys.argv[2]
    if orden == 'eventos':
        eventos(cache, sys.argv[3], sys.argv[4:])
    elif orden == 'carteles':
        carteles(cache, sys.argv[3], sys.argv[4], sys.argv[5])
    elif orden == 'fichas':
        fichas(cache, sys.argv[3], sys.argv[4])
    elif orden == 'buscar':
        buscar(cache, sys.argv[3], sys.argv[4])
