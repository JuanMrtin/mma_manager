"""Genera los efectos propios de MMA (WAV 16-bit mono 22,05 kHz) en assets/audio.

Basado en la herramienta de Draft to Glory: todo sintetizado aquí (ondas y ruido
con envolventes), sin ficheros externos ni licencias. Los efectos de interfaz
(tap, select, confirm...) ya vienen hechos de allí; aquí están los del octógono.

Uso (desde la raíz del proyecto): python tool/sfx/build_sfx.py
"""
import math
import os
import random
import struct
import wave

SR = 22050
OUT = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), 'assets', 'audio')
random.seed(11)


def env(i, n, a=0.01, r=0.2):
    t = i / SR
    d = n / SR
    att = min(1.0, t / a) if a > 0 else 1.0
    rel = min(1.0, max(0.0, (d - t) / r)) if r > 0 else 1.0
    return att * rel


def tone(freq, dur, vol=0.5, a=0.005, r=0.12, slide=0.0):
    n = int(SR * dur)
    out = []
    ph = 0.0
    for i in range(n):
        f = freq + slide * (i / n)
        ph += 2 * math.pi * f / SR
        out.append(math.sin(ph) * vol * env(i, n, a, r))
    return out


def noise(dur, vol=0.4, a=0.01, r=0.2, lp=0.0):
    n = int(SR * dur)
    out = []
    prev = 0.0
    for i in range(n):
        x = random.uniform(-1, 1)
        if lp:
            prev = prev + (x - prev) * lp
            x = prev
        out.append(x * vol * env(i, n, a, r))
    return out


def mix(*tracks, offsets=None):
    offsets = offsets or [0] * len(tracks)
    length = max(int(o * SR) + len(t) for t, o in zip(tracks, offsets))
    out = [0.0] * length
    for t, o in zip(tracks, offsets):
        s = int(o * SR)
        for i, v in enumerate(t):
            out[s + i] += v
    return out


def seq(*parts):
    out = []
    for p in parts:
        out.extend(p)
    return out


def save(name, samples):
    peak = max(1e-6, max(abs(v) for v in samples))
    k = min(1.0, 0.92 / peak)
    path = os.path.join(OUT, name + '.wav')
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        w.writeframes(b''.join(struct.pack('<h', int(max(-1, min(1, v * k)) * 32767)) for v in samples))
    print(name, os.path.getsize(path), 'bytes')


def campanada(dur=1.1, vol=0.5):
    """Una campanada metálica: parciales inarmónicos que se apagan a distinto ritmo."""
    n = int(SR * dur)
    parciales = [(830, 1.0, 3.2), (1990, 0.55, 5.0), (3310, 0.3, 8.0), (4720, 0.16, 12.0)]
    out = []
    for i in range(n):
        t = i / SR
        v = sum(a * math.exp(-t * d) * math.sin(2 * math.pi * f * t) for f, a, d in parciales)
        out.append(v * vol * min(1.0, t / 0.002))
    return out


os.makedirs(OUT, exist_ok=True)

# Campana de inicio de asalto: una campanada limpia.
save('bell', campanada(1.3, 0.55))

# Fin de asalto: tres campanadas seguidas, como en cualquier velada.
save('bell_end', mix(campanada(0.9, 0.5), campanada(0.9, 0.5), campanada(1.2, 0.5), offsets=[0, 0.24, 0.48]))

# Golpe: impacto grave y seco con un chasquido de guante encima.
save('punch', mix(tone(120, 0.13, 0.75, 0.001, 0.1, slide=-60), noise(0.06, 0.45, 0.0, 0.05, 0.55)))

# Golpe pesado: el knockdown, con más cuerpo.
save('impact', mix(tone(85, 0.28, 0.85, 0.001, 0.22, slide=-40), noise(0.1, 0.55, 0.0, 0.09, 0.4), tone(190, 0.08, 0.35, 0.001, 0.06)))

# Rugido de la grada tras un final: ruido filtrado en oleada.
save('crowd', noise(2.0, 0.6, 0.18, 1.1, lp=0.13))

# Abucheo: grave y corto.
save('boo', mix(noise(1.0, 0.4, 0.12, 0.6, lp=0.05), tone(140, 0.9, 0.3, 0.02, 0.6, slide=-40)))
