"""Las imágenes realistas de las apps (Tubo, Prensa, Redes), generadas en local
con Stable Diffusion XL 1.0 (licencia CreativeML Open RAIL++-M, uso comercial
permitido) y su VAE para fp16 (madebyollin, MIT). Nada de servicios de pago.

Preparación (una vez, fuera del repositorio):
  python -m venv C:/Users/JUANM/ia_imagenes/venv
  venv/Scripts/python -m pip install torch --index-url https://download.pytorch.org/whl/cu126
  venv/Scripts/python -m pip install diffusers transformers accelerate safetensors

Uso:
  venv/Scripts/python tool/imagenes/ia.py [--solo prefijo] [--prueba]
Genera en C:/Users/JUANM/ia_imagenes/salida/ (lo que ya existe no se repite).
Luego `python tool/imagenes/elegir.py` las pasa a assets/imagenes/ en WebP.

Todo inventado: personas que no existen, sin logos ni texto. Ninguna marca real.
"""
import sys
import time
from pathlib import Path

SALIDA = Path('C:/Users/JUANM/ia_imagenes/salida')

FOTO = ('professional sports photography, 35mm, sharp focus, highly detailed skin texture, '
        'dramatic arena lighting, cinematic, shallow depth of field')
NEGATIVO = ('cartoon, illustration, painting, 3d render, cgi, anime, doll, text, watermark, logo, letters, '
            'numbers, brand, sponsor, nike, adidas, swoosh, brand logo on clothing, deformed, disfigured face, extra fingers, extra limbs, extra arms, '
            'fused fingers, bad anatomy, blurry, lowres, jpeg artifacts, blood, gore, cigarette, alcohol')

GENTES = ['hispanic', 'black', 'white', 'brazilian', 'middle eastern', 'east asian', 'eastern european', 'mixed race']
ROPA_H = ['navy blazer and white shirt', 'black hoodie', 'grey t-shirt', 'denim shirt', 'black polo shirt',
          'leather jacket', 'white t-shirt', 'dark green sweater']
ROPA_M = ['black blazer', 'white blouse', 'grey turtleneck sweater', 'denim jacket', 'dark red top', 'beige coat']

ESCENA = (1024, 576)
CUADRADO = (768, 768)
ANCHA = (1280, 512)
RECORTE = (832, 1024)


def encargos():
    """[(nombre, prompt, (ancho, alto), semilla)]."""
    l = []
    for i in range(8):
        g = GENTES[i % len(GENTES)]
        l.append((f'guardia_{i}', f'{g} male mixed martial arts fighter in fighting stance inside an octagon cage, '
                  f'shirtless, muscular, wearing black open-finger MMA gloves and fight shorts, intense focused stare, '
                  f'standing on the right side of the frame, dark arena with spotlights and haze behind, {FOTO}', ESCENA, 100 + i))
    for i in range(6):
        g = GENTES[(i + 2) % len(GENTES)]
        l.append((f'celebra_{i}', f'{g} male MMA fighter celebrating victory with both arms raised inside the octagon cage, '
                  f'shirtless, sweaty, shouting with joy, spotlights and haze, crowd blurred in the dark, {FOTO}', ESCENA, 200 + i))
    for i in range(5):
        a, b = GENTES[i % 8], GENTES[(i + 3) % 8]
        l.append((f'careo_{i}', f'only two men, two male MMA fighters face to face in a tense staredown, close-up side profile view, nobody else, {a} fighter on the left '
                  f'and {b} fighter on the right, shirtless, fists raised, dark stage background with spotlights, {FOTO}', ESCENA, 300 + i))
    for i in range(5):
        l.append((f'golpe_{i}', f'mixed martial arts fight action inside the cage, a fighter throws a powerful punch at his opponent, '
                  f'sweat spraying, motion, wearing MMA gloves, crowd and spotlights behind, {FOTO}', ESCENA, 400 + i))
    for i in range(4):
        l.append((f'suelo_{i}', f'two MMA fighters grappling on the canvas of an octagon, jiu-jitsu ground fight, '
                  f'high angle view, cage fence, dramatic lights, {FOTO}', ESCENA, 500 + i))
    for i in range(4):
        g = GENTES[(i + 1) % 8]
        l.append((f'entreno_{i}', f'{g} male MMA fighter training, punching focus mitts held by his coach in a gritty boxing gym, '
                  f'sweat, window light, {FOTO}', ESCENA, 600 + i))
    for i in range(4):
        g = GENTES[(i + 4) % 8]
        l.append((f'prensa_{i}', f'{g} male MMA fighter in a black t-shirt speaking at a press conference table with microphones, '
                  f'camera flashes, dark background, plain unbranded backdrop, {FOTO}', ESCENA, 700 + i))
    for i in range(3):
        g = GENTES[(i + 5) % 8]
        l.append((f'firma_{i}', f'{g} male MMA fighter signing a contract at a table in an office, smiling, pen in hand, '
                  f'paper document, warm light, {FOTO}', ESCENA, 800 + i))
    for i in range(4):
        l.append((f'pabellon_{i}', f'empty octagon cage in the middle of a dark sports arena, bright spotlights from above, smoke and haze, '
                  f'audience in the dark stands with phone lights, wide angle, {FOTO}', ESCENA, 900 + i))
    for i in range(3):
        g = GENTES[(i + 6) % 8]
        l.append((f'historia_{i}', f'black and white vintage photograph of a {g} fighter with taped hands in an old gym, '
                  f'grainy film, 1970s, moody, {FOTO}', ESCENA, 1000 + i))
    # Las caras de quien no pelea.
    edades = ['young', 'thirty year old', 'forty year old', 'middle aged']
    for i in range(12):
        g = GENTES[i % 8]
        l.append((f'hombre_{i}', f'upper body portrait, medium shot from the waist up, of a {edades[i % 4]} {g} man, sports journalist, '
                  f'wearing {ROPA_H[i % len(ROPA_H)]}, {"glasses, " if i % 4 == 1 else ""}{"beard, " if i % 3 == 0 else ""}'
                  f'friendly expression, looking at the camera, soft studio light, dark neutral background, '
                  f'85mm portrait photography, sharp focus, detailed skin', CUADRADO, 1100 + i))
    for i in range(8):
        g = GENTES[(i + 1) % 8]
        l.append((f'mujer_{i}', f'upper body portrait, medium shot from the waist up, of a {edades[i % 4]} {g} woman, sports journalist, '
                  f'wearing {ROPA_M[i % len(ROPA_M)]}, {"glasses, " if i % 4 == 2 else ""}friendly smile, looking at the camera, '
                  f'soft studio light, dark neutral background, 85mm portrait photography, sharp focus, detailed skin', CUADRADO, 1200 + i))
    for i in range(1):
        l.append((f'streamer_{i}', 'portrait of a young bearded man streamer wearing a black gaming headset with microphone, '
                  'excited smile, sitting in his room with purple and blue led lights behind, looking at the camera, '
                  '85mm portrait photography, sharp focus, detailed skin', CUADRADO, 1300 + i))
    # El perfil del peleador: de medio cuerpo, no solo la cara.
    poses = ['arms crossed', 'fists raised in fighting guard', 'hands on hips', 'one fist raised to the camera']
    for i in range(10):
        g = GENTES[(i + 3) % 8]
        l.append((f'cara_{i}', f'half body portrait from the waist up of a {g} male MMA fighter, shirtless, muscular, '
                  f'wearing black open-finger MMA gloves, {poses[i % 4]}, confident look at the camera, head and shoulders '
                  f'fully in frame with space above the head, dark arena background with spotlights and rim light, '
                  f'85mm photography, sharp focus, detailed skin', CUADRADO, 1400 + i))
    # Los peleadores recortados de las miniaturas de Tubo: sobre verde liso,
    # que `recortes.py` quita. De cintura para arriba y con aire alrededor.
    # De la 14 en adelante, el verde pedido con más fuerza: a las primeras les
    # salía a veces gris o apagado (recortes.py las descarta).
    for i in range(30):
        g = GENTES[(i + 5) % 8]
        verde = ('isolated on a flat uniform pure bright green chroma key background' if i < 14 else
                 'in front of a solid saturated pure green screen #00ff00 that fills the whole background, no gradient, no vignette, no grey')
        l.append((f'recorte_{i}', f'waist up studio portrait of a {g} male MMA fighter, shirtless, muscular, '
                  f'wearing black open-finger MMA gloves and black shorts, {poses[(i + 1) % 4]}, intense confident look at the camera, '
                  f'whole head and both arms inside the frame with empty space around him, centered, '
                  f'{verde}, even soft studio lighting, '
                  f'85mm photography, sharp focus, detailed skin', RECORTE, 1600 + i))
    for i in range(6):
        l.append((f'ancha_{i}', f'wide panoramic photograph of a mixed martial arts arena interior, octagon cage lit by spotlights, '
                  f'smoke, crowd silhouettes in the dark, moody, {FOTO}', ANCHA, 1500 + i))
    # Una foto por deporte (lib/disciplinas.dart): cada uno en su sitio y con lo
    # suyo puesto. Nada de jaulas ni de guantillas donde no las hay.
    for k, (deporte, que) in enumerate(DEPORTES.items()):
        for i in range(3):
            l.append((f'dep-{deporte}_{i}', f'{que}, {FOTO}', ESCENA, 2000 + k * 10 + i))
    # Segunda vuelta de los que salieron con cosas de otro deporte.
    for k, (deporte, que) in enumerate(OTRA_VEZ.items()):
        for i in range(4):
            l.append((f'dep-{deporte}_{3 + i}', f'{que}, {FOTO}', ESCENA, 3000 + k * 10 + i))
    # Tercera: un deportista solo. Con dos agarrados salen brazos de más.
    for k, (deporte, que) in enumerate(DE_UNO.items()):
        for i in range(4):
            g = GENTES[(i * 3 + k) % 8]
            l.append((f'dep-{deporte}_{10 + i}', f'photo of one single {g} man alone, {que}, {POSES[i]}, {FOTO}', ESCENA, 4000 + k * 10 + i))
    for i in range(5):
        g = GENTES[(i + 2) % 8]
        l.append((f'golpe_{10 + i}', f'photo of one single {g} male MMA fighter alone throwing a straight punch towards the camera inside an octagon cage, '
                  f'shirtless, black open-finger MMA gloves, sweat, spotlights and haze behind, waist up, {FOTO}', ESCENA, 4500 + i))
    for i in range(5):
        g = GENTES[(i + 5) % 8]
        l.append((f'suelo_{10 + i}', f'photo of one single {g} male MMA fighter alone kneeling on one knee on the canvas of an octagon cage, '
                  f'shirtless, black fight shorts, catching his breath, hands resting on his thigh, spotlights and haze behind, {FOTO}', ESCENA, 4600 + i))
    return l


# Un solo deportista, con lo suyo puesto y en su sitio: cuerpos bien hechos.
POSES = ['waist up portrait, arms crossed, looking at the camera', 'waist up portrait, side profile, focused look, arms relaxed at his sides',
         'waist up portrait, hands on hips, confident', 'close up portrait of head and shoulders, intense look']
_PABELLON = 'open sports hall with empty bleachers blurred behind'
DE_UNO = {
    'jiujitsu': f'brazilian jiu-jitsu athlete wearing a white kimono gi with a black belt, tournament mats, {_PABELLON}',
    'judo': f'judoka wearing a white judogi with a black belt, yellow and red tatami mats, {_PABELLON}',
    'karate': f'karateka wearing a white karategi with a red belt, blue and red tatami mats, {_PABELLON}',
    'taekwondo': f'taekwondo athlete wearing a white dobok with a plain blue foam chest protector, foam mats, {_PABELLON}',
    'libre': f'freestyle wrestler wearing a plain blue wrestling singlet, orange and blue round wrestling mat, {_PABELLON}',
    'greco': f'greco-roman wrestler wearing a plain red wrestling singlet, orange and blue round wrestling mat, {_PABELLON}',
    'universitaria': 'american college wrestler wearing a plain dark singlet and wrestling ear guards, wrestling mat, college gymnasium blurred behind',
    'sambo': f'sambo wrestler wearing a plain red belted sambo jacket with short sleeves and red shorts, red and yellow round mat, {_PABELLON}',
    'combatSambo': f'combat sambo fighter wearing a plain blue belted sambo jacket and an open face helmet, red and yellow round mat, {_PABELLON}',
    'sanda': f'chinese sanda fighter wearing a plain red sleeveless shirt, red chest protector and an open face helmet, raised mat platform, {_PABELLON}',
    'sinGi': f'no-gi grappler wearing a plain black long sleeve rash guard, grey grappling mats, {_PABELLON}',
    'soloSumision': 'submission grappler wearing a plain dark red long sleeve rash guard, empty mat on a stage, dark arena, one spotlight',
    'combateDeSuelo': 'grappler wearing a plain black short sleeve rash guard, bare hands, empty mat, dark arena, blue light',
    'fullContact': 'full contact karate fighter, shirtless, long white satin pants with a black belt, ring ropes and spotlights blurred behind',
}


DEPORTES = {
    'boxeo': 'professional boxing match, two shirtless male boxers with big boxing gloves exchanging punches in a boxing ring with ropes and corner posts, spotlights',
    'sinGuantes': 'bare knuckle boxing match, two shirtless male fighters with bare fists and white wrapped wrists fighting in a round ring with ropes, dramatic light',
    'kickboxing': 'kickboxing match, a shirtless male kickboxer with boxing gloves and shorts throws a high kick at his opponent in a ring with ropes, barefoot',
    'muayThai': 'muay thai match in a Bangkok stadium, two shirtless male fighters with boxing gloves, satin thai shorts and armbands, knee strike in the clinch, ring ropes',
    'sanda': 'sanda chinese kickboxing match on a raised platform without ropes, two male fighters with boxing gloves, head guard and chest protector, one throws the other',
    'jiujitsu': 'brazilian jiu-jitsu competition, two male athletes in white and blue kimono gi with belts grappling on the ground on tournament mats, sports hall',
    'sinGi': 'no-gi submission grappling competition, two male athletes in black rash guards and shorts grappling on the mat, one takes the back, sports hall lights',
    'libre': 'olympic freestyle wrestling match, two male wrestlers in red and blue singlets and wrestling shoes, one shoots a double leg takedown, round wrestling mat',
    'greco': 'greco-roman wrestling match, two male wrestlers in red and blue singlets locked upper body, one lifts the other for a suplex throw, round wrestling mat',
    'judo': 'judo competition, two male judokas in white and blue judogi with black belts, one throws the other over his hip in mid air, tatami mats, sports hall',
    'sambo': 'sambo competition, two male wrestlers in red and blue sambo jackets with belts, shorts and wrestling shoes, a throw on the round mat, sports hall',
    'combatSambo': 'combat sambo match, two male fighters in red and blue sambo jackets with belt, shorts, headgear, open gloves and shin guards, punching on the round mat',
    'karate': 'karate kumite competition, two male karatekas in white karategi, one with red belt and red mitts, one with blue belt and blue mitts, lunge punch, tatami mats',
    'taekwondo': 'taekwondo competition, two male athletes in white dobok with red and blue chest protectors and headgear, one throws a high head kick, mats, sports hall',
    'boxeoAmateur': 'olympic amateur boxing match, two male boxers in red and blue tank tops and boxing gloves, no headgear, jab, ring with ropes, sports hall',
    'muayAmateur': 'amateur muay thai tournament, two male fighters with headgear, chest protector, elbow pads, shin guards, boxing gloves and thai shorts, body kick, ring ropes',
    'fullContact': 'full contact karate kickboxing match, two shirtless male fighters with long satin pants, foot protectors, boxing gloves and headgear, side kick, ring ropes',
    'lethwei': 'lethwei burmese bareknuckle boxing match in Myanmar, two shirtless male fighters with hands wrapped in white gauze, shorts, elbow strike in the clinch, ring ropes',
    'universitaria': 'american college folkstyle wrestling match, two male wrestlers in singlets with ear guard headgear, one riding the other on top on the mat, gymnasium',
    'soloSumision': 'no-gi submission grappling superfight on a stage, two male athletes in rash guards, one applies a leg lock on the other, dark arena and one spotlight, mat',
    'combateDeSuelo': 'grappling match with open hand palm strikes, two male athletes in rash guard and shorts on the ground, one on top with open palm raised, mat, dark arena',
}


OTRA_VEZ = {
    'sinGuantes': 'close photo of a shirtless male bare knuckle fighter, naked bare fists raised, visible knuckles and fingers, thin white tape on the wrists only, ring ropes behind him, dramatic light',
    'judo': 'judo throw ippon seoi nage, a male judoka in white judogi flips a male judoka in blue judogi upside down over his shoulder, gripping his sleeve and lapel, yellow and red tatami mats, sports arena',
    'sanda': 'two male fighters in red and blue vests, chest protectors, helmets and boxing gloves, one catches the leg of the other and sweeps him, on an open raised mat platform with a red edge, chinese sports hall',
    'greco': 'greco-roman wrestling in an olympic sports hall, a male wrestler in a red singlet lifts a male wrestler in a blue singlet off the mat with a body lock, round orange and blue mat, spectators far away',
    'combatSambo': 'two male fighters in red and blue belted jackets, shorts, headgear and shin guards fighting on a large round red and yellow wrestling mat, open sports hall with bleachers',
    'sambo': 'two male wrestlers in red and blue belted jackets and short shorts, a hip throw in the air, large round red and yellow wrestling mat, open sports hall with bleachers',
    'taekwondo': 'two male athletes in white dobok with thick red and blue foam chest protectors and helmets, a high kick to the head, octagonal foam mat floor, open sports hall with bleachers',
    'lethwei': 'close photo of a shirtless burmese male fighter, naked bare fists wrapped in thin white gauze, visible fingers, guard up, ring ropes behind him, warm light, night',
}
# Lo que se les coló la primera vez.
FUERA_DE = {
    'sinGuantes': ', boxing gloves, gloves, mitts, padded hands',
    'lethwei': ', boxing gloves, gloves, mitts, padded hands',
    'judo': ', punch, karate stance, ring ropes, fist',
    'sanda': ', ring ropes, corner posts, shirtless, sword',
    'greco': ', ring ropes, corner posts, boxing ring',
    'combatSambo': ', ring ropes, corner posts, boxing ring',
    'sambo': ', ring ropes, corner posts, boxing ring',
    'taekwondo': ', ring ropes, corner posts, boxing ring, boxing gloves',
    'libre': ', ring ropes, corner posts, boxing ring',
}


def main():
    import torch
    from diffusers import AutoencoderKL, StableDiffusionXLPipeline

    solo = sys.argv[sys.argv.index('--solo') + 1] if '--solo' in sys.argv else ''
    lista = [e for e in encargos() if e[0].startswith(solo)]
    if '--prueba' in sys.argv:
        lista = lista[:1] + [e for e in lista if e[0] in ('celebra_0', 'careo_0', 'hombre_0', 'mujer_0', 'streamer_0')]
    SALIDA.mkdir(parents=True, exist_ok=True)
    lista = [e for e in lista if not (SALIDA / f'{e[0]}.png').exists()]
    if not lista:
        print('Nada que generar.')
        return
    vae = AutoencoderKL.from_pretrained('madebyollin/sdxl-vae-fp16-fix', torch_dtype=torch.float16)
    pipe = StableDiffusionXLPipeline.from_pretrained('stabilityai/stable-diffusion-xl-base-1.0', vae=vae,
                                                     torch_dtype=torch.float16, variant='fp16', use_safetensors=True)
    pipe.enable_model_cpu_offload()
    pipe.vae.enable_tiling()
    t0 = time.time()
    for nombre, prompt, (w, h), semilla in lista:
        neg = NEGATIVO + (', octagon, cage, chain link fence, women, referee in the foreground' + FUERA_DE.get(nombre[4:].split('_')[0], '') if nombre.startswith('dep-') else '') + (', two people, second person, opponent, crowd, fused hands, malformed hands, ring ropes' if int(nombre.rsplit('_', 1)[1]) >= 10 and nombre.startswith(('dep-', 'golpe', 'suelo')) else '') + (', green skin, green gloves, green shorts, green light on the body, shadow on the background, '
                          'cropped head, cropped arms' if nombre.startswith('recorte_') else '')
        img = pipe(prompt=prompt, negative_prompt=neg, width=w, height=h, num_inference_steps=26,
                   guidance_scale=6.5, generator=torch.Generator('cpu').manual_seed(semilla)).images[0]
        img.save(SALIDA / f'{nombre}.png')
        print(nombre, f'{time.time() - t0:.0f}s', flush=True)
        t0 = time.time()


if __name__ == '__main__':
    main()
