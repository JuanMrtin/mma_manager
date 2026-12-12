"""Las texturas del resumen animado de la pelea: piel, tela del pantalón, cuero
del guante y lona. El resumen sigue animado (huesos y posturas); las texturas
solo le ponen el detalle de un juego realista encima de cada pieza (el jugador,
diciembre de 2026: «realista aunque sea en 2D, con texturas realistas, no
muñecos animados»).

Mismo modelo que ia.py (SDXL 1.0 en local, gratis), sin descargar nada nuevo.

Uso:
  venv/Scripts/python tool/imagenes/texturas.py          genera en C:/Users/JUANM/ia_imagenes/texturas/
  python tool/imagenes/texturas.py --pasar               las deja en assets/texturas/ (gris, solo el detalle)

Al pasarlas se quedan en gris con la media en el gris del medio y sin las
manchas grandes (paso alto): pintadas con BlendMode.overlay, el color lo pone
cada luchador y la textura solo añade poros, trama o grano.
"""
import sys
from pathlib import Path

GENERADAS = Path('C:/Users/JUANM/ia_imagenes/texturas')
RAIZ = Path(__file__).resolve().parents[2]
DESTINO = RAIZ / 'assets' / 'texturas'

NEGATIVO = 'text, watermark, logo, letters, numbers, brand, face, person, object, shadow, vignette, blurry, lowres'

TEXTURAS = {
    # Al tamaño del móvil los poros no se ven: lo que cuenta son las manchas
    # suaves y el brillo del sudor. Con «macro» y «poros» salía piel de reptil.
    'piel': ('close-up photograph of smooth tanned human back skin glistening with sweat, subtle natural '
             'tone variation, soft studio light, uniform, seamless texture', 21),
    'tela': ('macro photograph of shiny polyester satin sports fabric, fine woven threads, soft folds, uniform, '
             'seamless texture, top down, sharp focus', 12),
    'cuero': ('macro photograph of smooth black leather surface, fine grain, slight shine, uniform, seamless '
              'texture, top down, sharp focus', 13),
    'lona': ('macro photograph of white canvas mat fabric, coarse woven texture, uniform, seamless texture, '
             'top down, sharp focus', 14),
}


# El paso alto de cada una: lo que se queda. En la tela, los pliegues brillantes.
RADIO = {'piel': 40, 'tela': 70, 'cuero': 6, 'lona': 12}


def generar():
    import torch
    from diffusers import AutoencoderKL, StableDiffusionXLPipeline
    GENERADAS.mkdir(parents=True, exist_ok=True)
    vae = AutoencoderKL.from_pretrained('madebyollin/sdxl-vae-fp16-fix', torch_dtype=torch.float16)
    pipe = StableDiffusionXLPipeline.from_pretrained('stabilityai/stable-diffusion-xl-base-1.0', vae=vae,
                                                     torch_dtype=torch.float16, variant='fp16', use_safetensors=True)
    pipe.enable_model_cpu_offload()
    for nombre, (prompt, semilla) in TEXTURAS.items():
        ruta = GENERADAS / f'{nombre}.png'
        if ruta.exists():
            continue
        img = pipe(prompt=prompt, negative_prompt=NEGATIVO, width=1024, height=1024, num_inference_steps=28,
                   guidance_scale=6.0, generator=torch.Generator('cpu').manual_seed(semilla)).images[0]
        img.save(ruta)
        print(nombre, flush=True)


def pasar():
    import numpy as np
    from PIL import Image, ImageFilter
    DESTINO.mkdir(parents=True, exist_ok=True)
    for nombre in [n for n in TEXTURAS if n != 'lona']:
        # El cuero va en los guantes, que son pequeños: con 256 sobra.
        lado = 256 if nombre == 'cuero' else 512
        im = Image.open(GENERADAS / f'{nombre}.png').convert('L').resize((lado, lado), Image.LANCZOS)
        a = np.asarray(im, dtype=np.float32)
        # Paso alto: fuera lo grande (la luz de la foto), queda el detalle.
        fondo = np.asarray(im.filter(ImageFilter.GaussianBlur(RADIO[nombre])), dtype=np.float32)
        d = a - fondo
        d = d / (np.percentile(np.abs(d), 98) + 1e-3)
        # Blanco donde aclara y negro donde oscurece, con la fuerza en el alfa:
        # el juego la pinta con la mezcla normal, que es la barata.
        blanco = (d > 0).astype('uint8') * 255
        alfa = np.clip(np.abs(d) * 150, 0, 255).astype('uint8')
        rgba = np.dstack([blanco, blanco, blanco, alfa])
        Image.fromarray(rgba, 'RGBA').save(DESTINO / f'{nombre}.webp', 'WEBP', quality=82, method=6)
        print(nombre, 'pasada')


if __name__ == '__main__':
    pasar() if '--pasar' in sys.argv else generar()
