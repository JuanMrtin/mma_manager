"""El puño del icono, con fondo transparente, para el inicio del juego.

Uso, desde la raíz:  python -X utf8 tool/icon/build_marca.py
"""
import sys
from pathlib import Path

from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import arte  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]


def main():
    f = RAIZ / 'assets/marca/puno.png'
    f.parent.mkdir(parents=True, exist_ok=True)
    svg = ('<svg xmlns="http://www.w3.org/2000/svg" width="1024" height="1024" viewBox="0 0 1024 1024">'
           f'{arte.defs()}{arte.capa_puno(.9)}</svg>')
    arte.pintar(svg, f)
    Image.open(f).convert('RGBA').resize((640, 640), Image.LANCZOS).save(f, optimize=True)
    print(f, f.stat().st_size)


if __name__ == '__main__':
    main()
