"""El emblema del juego (el puño con guantilla en la jaula de oro) sale de una
imagen: `emblema_fuente.jpg`, el dibujo entero sobre fondo oscuro. Aquí se
recorta el octógono con su borde suave y se compone para cada uso: el inicio
del juego (`Emblema`), la pantalla de arranque y el icono de la app.

La medida que manda es la del octógono: de un vértice al opuesto mide lo
mismo que el lado de la caja que devuelve `recorte` (como `Marca.octogono`,
que pinta los vértices en el radio). Si cambia la imagen, medir otra vez
`CENTRO` y `ANCHO` (de lado plano a lado plano, con su raya de tinta).
"""
import math
from pathlib import Path

from PIL import Image, ImageDraw

FUENTE = Path(__file__).resolve().parent / 'emblema_fuente.jpg'

# Medido en la fuente de 1024 px.
CENTRO = (511.5, 513.0)
ANCHO = 725.0

# De lado plano a lado plano entre de vértice a vértice: cos(22,5°).
_PLANO = math.cos(math.pi / 8)


def _octogono(lado, ancho_plano, centro):
    """Los vértices de un octógono de lados planos arriba, abajo y a los lados."""
    m = ancho_plano / 2
    s = m * math.tan(math.pi / 8)
    cx, cy = centro
    return [(cx + x, cy + y) for x, y in
            [(-s, -m), (s, -m), (m, -s), (m, s), (s, m), (-s, m), (-m, s), (-m, -s)]]


def recorte(px):
    """El emblema solo, sin fondo, en una caja de `px` x `px`: el octógono va
    de vértice a vértice de borde a borde."""
    im = Image.open(FUENTE).convert('RGB')
    lado = ANCHO / _PLANO
    cx, cy = CENTRO
    caja = (cx - lado / 2, cy - lado / 2, cx + lado / 2, cy + lado / 2)
    # Cuatro veces más grande para que el borde salga suave.
    grande = px * 4
    color = im.resize((grande, grande), Image.LANCZOS, box=caja)
    mascara = Image.new('L', (grande, grande), 0)
    ImageDraw.Draw(mascara).polygon(
        _octogono(grande, ANCHO / lado * grande, (grande / 2, grande / 2)), fill=255)
    color.putalpha(mascara)
    return color.resize((px, px), Image.LANCZOS)


def entero(px, ocupa=0.86):
    """La imagen tal cual, cuadrada, con el octógono ocupando `ocupa` del lado
    (de vértice a vértice): para los iconos que no son transparentes."""
    im = Image.open(FUENTE).convert('RGB')
    lado = ANCHO / _PLANO / ocupa
    cx, cy = CENTRO
    caja = (cx - lado / 2, cy - lado / 2, cx + lado / 2, cy + lado / 2)
    return im.resize((px, px), Image.LANCZOS, box=caja)


def fondo(px):
    """El fondo de la fuente, sin el emblema: la penumbra con su luz en medio."""
    im = Image.new('RGB', (px, px))
    d = ImageDraw.Draw(im)
    for i in range(px // 2, 0, -1):
        t = i / (px / 2)
        v = int(14 + (36 - 14) * (1 - t) ** 1.5)
        d.ellipse((px / 2 - i, px / 2 - i, px / 2 + i, px / 2 + i), fill=(v, v, v))
    return im
