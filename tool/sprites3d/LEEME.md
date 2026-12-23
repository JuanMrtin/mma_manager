# Luchadores en 3D (sprites renderizados en Blender)

> **Aparcado desde el 23-12-2026** (petición del dueño: «está verde, lo meteremos en una
> actualización más adelante»). El código y las imágenes siguen; no van en el juego ni sale la
> opción en Ajustes. Para volver a verlo: descomentar `assets/sprites3d/` en `pubspec.yaml` y
> compilar con `--dart-define=PELEAS_3D=true` (`AppPrefs.hay3d`).

Los momentos de la pelea se ven con luchadores renderizados en 3D (lo de
salida) o con el dibujo de siempre: cada jugador lo elige en Ajustes →
"Momentos de la pelea" (`AppPrefs.peleas3d`). El juego no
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
       --impactos handoff/handoff/datos/catalogo_impactos.json --clips tool/sprites3d/clips.txt
       --llaves $(pwd)/tool/sprites3d/llaves"

# 1. Medir los huesos de cada clip a 30 fps (sin renderizar, ~25 s): hacia
#    delante, arriba y de lado (el lado dice si un golpe es un gancho y hacia
#    dónde se va la cabeza en cada reacción).
$B -b --factory-startup -P tool/sprites3d/render.py -- $COMUN \
   --salida build/sprites3d/lote --medir build/sprites3d/medidas.json

# 2. Medir las parejas golpe-reacción (y golpe-defensa), quedarse con las
#    que cuadran y darle a cada una su afinidad (0-2) con ese tipo de golpe.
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

# 5. El escenario (unos 20 s a 64 muestras).
$B -b --factory-startup -P tool/sprites3d/escenario.py -- --salida build/sprites3d/escenario \
   --fuente assets/fonts/Oswald-Bold.ttf --muestras 64 --ancho 7.2 --abajo -2.4 --arriba 5.0

# 6. Empaquetar en atlas para el juego (el render a 30 manda sobre el de 15).
#    Los derribos se quedan con un fotograma de cada dos y el WebP va a
#    calidad 78: unos 69 MB los dos luchadores con el escenario. Dos
#    fotogramas seguidos que no se distinguen (--igual) comparten dibujo.
python tool/sprites3d/empaquetar.py build/sprites3d/lote build/sprites3d/lote30 \
   --salida assets/sprites3d --alto-luchador 420 \
   --clips build/sprites3d/clips_15.txt build/sprites3d/clips_30.txt \
   --escenario build/sprites3d/escenario
```

Después, `flutter test test/peleas_3d_test.dart`: comprueba en todos los
momentos que cada golpe llega en su fotograma, que la reacción empieza en el
suyo, que los dos están a la distancia medida (1 cm de margen), que nadie cae
encima del otro y que casi todos los golpes llevan la reacción de su tipo.

## Qué hay en cada archivo

- `clips.txt`: los clips que se renderizan. Además del nombre del FBX:
  `Nombre @ 1-90` (solo esos fotogramas: los bailes enteros duran 8-11 s) y
  `= derribo | Atacante | Víctima | -1.40` (una pareja con la misma cámara: el
  atacante se gira 180° y se pinta aparte; con `| tal cual`, sin girarlo) y
  `= palanca | Gana | Pierde | 0 | juntos -40` (los dos en la misma imagen,
  girados 40°: se tapan como de verdad; el atlas de cada luchador lo tiene
  ganando y el juego no pinta al otro, que solo cuenta para la cámara).
- `llaves/`: la palanca de brazo. Los FBX (`armbar_v6_*.fbx`, hechos con otro
  esqueleto: en ellos el "atacante" es el que está abajo y gana) y lo que se
  pinta, `armbar_v7_*.json`: la palanca ya pasada al esqueleto del modelo y
  pulida. `render.py` carga `llaves/<nombre>.json` si existe, y si no, el FBX
  (copiando dónde está cada hueso en el mundo: los giros no valen tal cual).
- `pulir_palanca.py`: hace los `armbar_v7_*.json` desde los FBX, dentro de
  `render.py` (`--pulir`), con las medidas de este modelo. Rehace los tirones
  de la captura y la suaviza; estira el brazo atrapado con el codo sobre la
  cadera del que gana y lo pasa de recto (la hiperextensión); lleva las manos
  del que gana a esa muñeca; le pasa la pierna derecha por encima de la cabeza
  del otro y la izquierda por el pecho; el que pierde dobla las rodillas y
  palmea en la espinilla. Luego, con las mallas de verdad, mira qué vértices de
  uno quedan dentro del otro (el más cercano y su normal, y si un rayo cruza la
  malla un número impar de veces) y aparta el brazo o la pierna que toque, poco
  a poco y suave en el tiempo (dos extremidades, por la línea que une sus
  huesos). La guardia del principio va algo más abierta que en la captura, que
  metía las espinillas en los muslos. Para rehacerla:

  ```
  $B -b --factory-startup -P tool/sprites3d/render.py -- $COMUN --personajes A \
     --clips <una lista con la línea de la palanca en v6> --salida build/sprites3d/pulir \
     --pulir tool/sprites3d/pulir_palanca.py
  ```

  Escribe `llaves/armbar_v7_*.json` y cuenta lo que queda: la media de lo que
  se mete un cuerpo en el otro (mm) y los fotogramas que pasan de 1,5 cm.
  `--choques <json>` mide lo mismo en cualquier pareja `juntos` sin pulir y
  `--fotogramas 2,40,78` pinta solo esos (para mirar sin esperar al clip).
- `render.py`: el render por lotes (Eevee o Cycles), y con `--medir`, los huesos.
  Las mallas del modelo se enganchan al esqueleto al abrirlo: sin eso, el
  atacante del derribo (girado 180° y a 1,40 m) salía estirado en arcos.
- `coreografia.py`: la medida de las parejas. Su informe, `parejas.md`.
- `repartir.py`: qué clip va a 15 y cuál a 30 fps, y dónde se corta.
- `render.py` quita la piel tapada por el pantalón (asomaba con la cadera muy
  doblada) y, en las llaves (`juntos`), la tela va sin «conservar volumen», que
  con giros de cerca de 180° la rompía en tiras.
- `escenario.py`: el pabellón y la jaula en dos capas: `lejos` (gradas con
  público, pasillos, franja de luz y focos; se desenfoca al empaquetar y se mueve menos con la cámara)
  y `jaula` (lona, postes, reja, con fondo transparente), con una cámara en
  perspectiva a 11 m que en el plano de los luchadores mide como la suya: la
  reja del fondo sale más pequeña, como de verdad. Reja de 1,75 m. Marcas: BESTAR
  (lona, faldón y la lona roja del fondo) y los patrocinadores inventados del
  juego (`kMarcasDePeleadores`, `kMarcasDeGimnasio`) en las lonas de la reja y
  en la lona; ninguna real, ni bebidas ni suplementos.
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
el que pega se ajusta entre golpe y golpe como mucho 28 cm (medio paso).

Cada golpe tiene su tipo (directo, gancho, uppercut, codo, rodilla, patada
alta, media o baja) y cada reacción su afinidad con él: un gancho echa la
cabeza hacia su lado, un uppercut hacia arriba, una patada alta o un codo dan
una reacción grande, una rodilla dobla por el estómago, una patada baja hace
ceder la pierna. Se elige primero la más afín y sin repetir la de antes.

Al elegir, manda el arma: un KO de rodilla acaba con una rodilla, uno de gancho
con un gancho. Nadie cae encima del otro: quien cae tumbado queda como poco a
40 cm de la cadera del que pega; quien cae de rodillas, a 15.

Las defensas se miden igual: en el bloqueo el golpe da en los guantes cuando la
cabeza empieza a irse; en la esquiva pasa por encima de la coronilla cuando
está más baja. Empiezan antes del golpe (se ve venir). Uno de cada tres golpes
que no deciden se para o se esquiva, siempre golpes sueltos y solo los que la
defensa tiene medidos (golpes a la cara): si no, el golpe entra limpio.

## Lo que no está

- En 3D, lo del suelo que no acaba la pelea (llaves que no cierran, sprawl,
  reversión) no se enseña en vídeo: se cuenta con texto. Se ve en el dibujo
  (Ajustes, 2D). De las sumisiones que acaban la pelea, por ahora **solo la
  palanca de brazo** sale en 3D (entera, con los dos en la misma imagen); el
  mataleón, el triángulo, la kimura y la guillotina no se enseñan en vídeo en
  3D (se cuentan con texto) hasta que tengan su propia llave grabada. Lo
  decide `_seVeEn3d` (`resumen_3d.dart`) con el arma del final. El ground and
  pound final sí: con el derribo, y el que gana se levanta a celebrar mientras
  el otro se queda en la lona.
- El derribo: los clips de Mixamo no están rotos (el traspaso decía que sí):
  el atacante va girado 180° y a 1,40 m. Medido: manos en las piernas del rival
  a 7-14 cm durante el agarre.
- La personalización: hay dos luchadores renderizados (A, calzona azul y barba;
  B, calzona roja y piel más oscura). El rival es el que viste su color. Las
  capas de pelo, barba, tatuajes y el tinte de la calzona según
  `lib/aspecto.dart` están por hacer: cada capa multiplica los fotogramas.
- El KO de patada baja acaba con una patada baja y la caída que se dobla
  (Livershot Knockdown, afinidad 1): no hay una caída hecha para la pierna.
- Medido solo en el emulador y en Windows; falta un móvil de gama baja real.
  En el emulador el 3D va algo más fluido que el dibujo (26 ms por fotograma
  frente a 31) y los dos tienen los mismos tirones, que son del emulador.
