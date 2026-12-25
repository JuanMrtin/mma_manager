"""Los peleadores que se eligen en el online: los recortes de Tubo sin su
contorno blanco, con el color más sereno y fundidos por abajo.

Uso, desde la raíz:  python3 tool/online/retratos.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

DIR = Path(__file__).resolve().parents[2] / 'assets' / 'imagenes'

for i in range(7):
    im = Image.open(DIR / f'recorte_{i}.webp').convert('RGBA')
    # El contorno blanco son unos 5 px: se come el borde y se suaviza.
    al = im.getchannel('A').filter(ImageFilter.MinFilter(15)).filter(ImageFilter.GaussianBlur(0.8))
    a = np.asarray(im).astype(np.float32)
    rgb = a[..., :3]
    lum = (rgb * np.array([0.2126, 0.7152, 0.0722])).sum(axis=-1, keepdims=True)
    rgb = lum + (rgb - lum) * 0.82
    rgb = (rgb - 128) * 0.94 + 122
    alfa = np.asarray(al).astype(np.float32)
    h = alfa.shape[0]
    y0 = int(h * 0.84)
    alfa[y0:] *= np.linspace(1, 0, h - y0)[:, None]
    out = np.dstack([rgb.clip(0, 255), alfa.clip(0, 255)]).astype(np.uint8)
    Image.fromarray(out, 'RGBA').save(DIR / f'online_{i}.webp', 'WEBP', quality=86, method=6)
