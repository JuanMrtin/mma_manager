# Traducción (inglés y portugués)

El juego genera sus textos en español y se traducen **al pintarse** (`Tx` en lugar de `Text`, y
`traducir()` en pistas, tooltips y en los trozos que se pegan a mano): ver
`lib/traduccion/traducir.dart`. La lógica y las partidas guardadas siguen en español.

- Las fuentes son estos `*.txt`, por bloques:

      ES: {0} gana a {1}
      EN: {0} beats {1}
      PT: {0} vence {1}

  `=` quiere decir "igual que en español" (nombres propios). Los huecos `{0}`, `{1}` son lo
  interpolado en el código, en orden; en EN y PT pueden ir en otro orden. `{1?s:}` escribe "s" si el
  hueco 1 no está vacío y nada si lo está (plurales que en español van dentro de la interpolación:
  `método${n == 1 ? '' : 's'}`); `{1?ões:ão}` sirve para los irregulares.
- Los huecos con nombre (`{el}`, `{yo}`, `{rival}`), que el código sustituye antes de pintar, se
  escriben igual en las tres líneas: `generar.py` los numera.
- `python tool/traduccion/extraer.py` da el resumen; `extraer.py faltan [archivo]` lista lo que falta.
- `python tool/traduccion/generar.py` rehace `lib/traduccion/es_en.dart` y `es_pt.dart`.
- `test/traduccion_test.dart` falla si un texto del código no tiene traducción, y prueba los casos
  difíciles de `traducir()`.

Qué se extrae: cada literal de Dart que parece texto para el jugador, y además las palabras sueltas
de dentro de una interpolación (`${n == 1 ? 'pelea' : 'peleas'}`), que son las que eligen los
ternarios. No se extraen los rótulos cortos en mayúsculas ("RONDA", "PESO"), que se confunden con
siglas: van a mano en `zz_cortas.txt`. Tampoco las frases que el código compone por piezas (el
ordinal "2º", las fechas, "/mes"): van en `zz_extra.txt`.

Cómo busca `traducir()`: la frase entera; sin distinguir mayúsculas; por plantilla (las de más texto
fijo primero; una plantilla en mayúsculas solo casa con texto en mayúsculas); línea a línea; y trozo
a trozo si va partida con " · ". Lo que cae en un hueco se traduce también si es del diccionario
("golpeo" → "striking"), y si es otra frase con plantilla, una vez más ("Asalto 3: {crónica}").
Las frases con emojis tienen también su entrada sin ellos, porque las breves de prensa los quitan.

Al escribir texto nuevo en el juego: escribirlo en español como siempre, añadir su bloque aquí y
regenerar. Si la frase se compara en la lógica o se guarda en la partida, no pasa nada: se traduce solo
al enseñarla. Si un trozo traducible se pega a otro texto sin separador (`'"$apodo"  $peso'`), pasarlo
por `traducir()` en el código: la frase entera no tendría plantilla.

Revisar a ojo: `CAPTURAS=1 flutter test test/pantallas_360_test.dart` deja en
`build/capturas/idiomas/` cada pantalla en los tres idiomas.
