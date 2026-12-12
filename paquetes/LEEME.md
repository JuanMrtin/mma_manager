# Paquete de la comunidad: nombres reales

`nombres_reales.json` devuelve a BeStar MMA los nombres reales de los peleadores (11.667) y de las
promotoras (38). El juego sale con los nombres retocados; este archivo **no va dentro del juego ni se
enlaza desde Google Play**. Es un paquete de la comunidad, como los de BeStar Football.

- Formato: `mma-manager-pack`, versión 1 (lo describe la cabecera de `lib/paquetes.dart`).
- Identificador: `comunidad.nombres-reales`. Versión: `2026.11`.
- Se rehace desde la base con `python tool/nombres/retocar.py paquete` (usa `tool/nombres/cambiados.tsv`).
  Hazlo cada vez que cambie la base y súbele la versión.

## Cómo publicarlo
Lo más sencillo es pasar el archivo tal cual (Discord, Telegram, correo, Drive): quien juega lo guarda en el
móvil y lo elige. También vale cualquier enlace **https** al archivo; el juego entiende los de compartir de
GitHub (la página del archivo o el "Raw"), Gist, Google Drive, Dropbox y Pastebin. En Drive y Dropbox, con
permiso para cualquiera que tenga el enlace.

Publícalo desde una cuenta o un sitio aparte del juego, sin el logotipo de BeStar MMA, y explica que es un
paquete hecho por la comunidad.

## Cómo se instala en el juego
1. Ajustes → Paquetes de la comunidad.
2. "Elegir un archivo" (lo cómodo), "Descargar de un enlace" o "Pegar un paquete". Pegar no sirve para este:
   Android no deja copiar un texto tan grande.
3. Ver la vista previa e instalar. Desde dentro de una carrera, "Aplicar a mi partida" la guarda y la vuelve a
   cargar con los nombres nuevos; desde el menú, se ven al cargar la partida.

Se puede apagar, ordenar (manda el de más abajo) o quitar cuando se quiera y la carrera no se toca. Los
nombres cambiados con el editor del juego mandan sobre los paquetes.
