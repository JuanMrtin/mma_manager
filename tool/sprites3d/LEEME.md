# Luchadores en 3D (sprites renderizados en Blender)

Los momentos de la pelea pueden verse con luchadores renderizados en 3D en vez
del dibujo (Ajustes → "Luchadores en 3D", apagado por defecto). El juego no
lleva ningún motor 3D: cada animación se renderiza aquí una vez, de lado y con
fondo transparente, y el juego pinta los fotogramas (atlas WebP) con la misma
cámara y efectos del dibujo (`lib/widgets/resumen_3d.dart`, parte de
`resumen_animado.dart`). El pabellón y la jaula también se renderizan aquí
(`escenario.py`) y sustituyen a los dibujados cuando hay 3D.

Todo se hace en local, en el PC, con Blender. Nada en la nube.

## Lo que hace falta (fuera del repositorio)

- Blender 5.3 (el modelo es un `.blend` de 5.3: Blender 4.x no lo abre).
  Portable en `C:/Users/JUANM/ia_imagenes/blender/blender-5.3.1-windows-x64/`.
- El traspaso: `handoff/handoff/modelo/lean.blend` (el luchador con esqueleto
  de Mixamo), `handoff/handoff/scripts_blender/` (`vestir.py`, `ojos_mat.py`) y
  `handoff/handoff/datos/` (`tabla.csv`, `catalogo_impactos.json`).
- Las animaciones de Mixamo en FBX (`C:/Users/JUANM/OneDrive/Escritorio/Animaciones`).

## Los pasos

```
B=C:/Users/JUANM/ia_imagenes/blender/blender-5.3.1-windows-x64/blender.exe
COMUN="--blend handoff/handoff/modelo/lean.blend --ayudas handoff/handoff/scripts_blender
       --animaciones C:/Users/JUANM/OneDrive/Escritorio/Animaciones
       --impactos handoff/handoff/datos/catalogo_impactos.json --clips tool/sprites3d/clips.txt"

# 1. Medir los huesos de cada clip a 30 fps (sin renderizar, ~25 s).
$B -b --factory-startup -P tool/sprites3d/render.py -- $COMUN \
   --salida build/sprites3d/lote --medir build/sprites3d/medidas.json

# 2. Medir las parejas golpe-reacción (y golpe-defensa) y quedarse con las
#    que cuadran.
python tool/sprites3d/coreografia.py build/sprites3d/medidas.json \
   handoff/handoff/datos/tabla.csv assets/sprites3d/coreografia.json \
   --informe tool/sprites3d/parejas.md

# 3. Repartir: lo rápido (golpes, reacciones, caídas, derribo) a 30 fps y
#    recortado a lo que se usa; lo lento (guardias, celebraciones) a 15.
#    Lo que la coreografía no usa no se renderiza.
python tool/sprites3d/repartir.py tool/sprites3d/clips.txt assets/sprites3d/coreografia.json build/sprites3d

# 4. Renderizar (Eevee en la GPU, ~1 s por fotograma; unas 2-3 horas los dos
#    personajes). Un clip ya hecho se salta: se puede cortar y seguir.
$B -b --factory-startup -P tool/sprites3d/render.py -- $COMUN --personajes A,B \
   --clips build/sprites3d/clips_30.txt --salida build/sprites3d/lote30 --paso 1 --px-por-metro 240 --muestras 16
$B -b --factory-startup -P tool/sprites3d/render.py -- $COMUN --personajes A,B \
   --clips build/sprites3d/clips_15.txt --salida build/sprites3d/lote --paso 2 --muestras 16

# 5. El escenario (~2 minutos a 64 muestras).
$B -b --factory-startup -P tool/sprites3d/escenario.py -- --salida build/sprites3d/escenario \
   --fuente assets/fonts/Oswald-Bold.ttf --muestras 64

# 6. Empaquetar en atlas para el juego (el render a 30 manda sobre el de 15).
python tool/sprites3d/empaquetar.py build/sprites3d/lote build/sprites3d/lote30 \
   --salida assets/sprites3d --alto-luchador 420 \
   --clips build/sprites3d/clips_15.txt build/sprites3d/clips_30.txt \
   --escenario build/sprites3d/escenario
```

Después, `flutter test test/peleas_3d_test.dart`: comprueba en todos los
momentos que cada golpe llega en su fotograma, que la reacción empieza en el
suyo y que los dos están a la distancia medida (1 cm de margen).

## Qué hay en cada archivo

- `clips.txt`: los clips que se renderizan. Además del nombre del FBX:
  `Nombre @ 1-90` (solo esos fotogramas: los bailes enteros duran 8-11 s) y
  `= derribo | Atacante | Víctima | -1.40` (una pareja con la misma cámara).
- `render.py`: el render por lotes (Eevee o Cycles), y con `--medir`, los huesos.
- `coreografia.py`: la medida de las parejas. Su informe, `parejas.md`.
- `repartir.py`: qué clip va a 15 y cuál a 30 fps, y dónde se corta.
- `escenario.py`: el pabellón y la jaula en dos capas: `lejos` (público,
  focos, pantallas; se desenfoca al empaquetar y se mueve menos con la cámara)
  y `jaula` (lona, postes, reja, con fondo transparente). En la lona, solo
  BESTAR: ninguna marca real.
- `empaquetar.py`: los atlas (páginas de 2048×2048 como mucho, cada fotograma
  recortado a lo suyo), el escenario y `indice.json`.

## Cómo va en el móvil

- Las imágenes se cargan por momento: las del que se ve y las del siguiente.
  Las de antes se sueltan si pasan de 64 MB. Un momento ocupa 50-150 MB en
  memoria por luchador.
- Sin capas, filtros ni opacidades en el luchador: un `drawRawAtlas` por
  luchador y fotograma, con las listas preparadas de antemano.
- En 3D no se calcula el movimiento dibujado (solo lo usa el dibujo).

## Cómo se sincroniza golpe y reacción

No se fía de nada a ojo. Para cada golpe medido (el fotograma en que el puño,
pie, rodilla o codo llega más lejos tras ir rápido hacia delante) y cada
reacción:

1. La reacción se coloca para que su cabeza (o su pecho) empiece a moverse un
   fotograma después del golpe. En el juego entra dos fotogramas antes.
2. La distancia entre los dos es la que hace que el guante toque la cara (o el
   pie las costillas) en ese fotograma.
3. Se descarta si la altura no cuadra (12-15 cm de margen en la cara), si la
   cabeza va hacia el golpe, si el cuerpo no se dobla con un golpe al cuerpo o
   si los cuerpos se meten uno en otro.

En las combinaciones (varios golpes en un clip), cada golpe lleva su reacción y
el que pega se ajusta entre golpe y golpe como mucho 40 cm (un paso).

Las defensas se miden igual: en el bloqueo el golpe da en los guantes cuando la
cabeza empieza a irse; en la esquiva pasa por encima de la coronilla cuando
está más baja. Empiezan antes del golpe (se ve venir). Uno de cada tres golpes
que no deciden se para o se esquiva, siempre golpes sueltos.

## Lo que no está

- Las llaves, el suelo (ground and pound) y el sprawl siguen con el dibujo: no
  hay clips de Mixamo que valgan. La guillotina se abandonó en el traspaso
  (brazos cortos del esqueleto).
- El derribo: los clips de Mixamo no están rotos (el traspaso decía que sí):
  el atacante va girado 180° y a 1,40 m. Medido: manos en las piernas del rival
  a 7-14 cm durante el agarre.
- La personalización: hay dos luchadores renderizados (A, calzona azul y barba;
  B, calzona roja y piel más oscura). El rival es el que viste su color. Las
  capas de pelo, barba, tatuajes y el tinte de la calzona según
  `lib/aspecto.dart` están por hacer: cada capa multiplica los fotogramas.
- Medido solo en el emulador y en Windows; falta un móvil de gama baja real.
