# Paquete de la comunidad: nombres reales

`nombres_reales.json` devuelve a BeStar MMA los nombres reales de los peleadores (11.658) y de las
promotoras (38). El juego sale con los nombres retocados; este archivo **no va dentro del juego ni se
enlaza desde Google Play**. Es un paquete de la comunidad, como los de BeStar Football.

- Formato: `mma-manager-pack`, versión 1 (lo describe la cabecera de `lib/paquetes.dart`).
- Identificador: `comunidad.nombres-reales`. Versión: `2026.11`.
- Se rehace desde la base con `python tool/nombres/retocar.py paquete` (usa `tool/nombres/cambiados.tsv`).
  Hazlo cada vez que cambie la base y súbele la versión.

## Cómo publicarlo
Tiene que estar en una dirección **https** que lleve directamente al archivo (no a una página que lo
enseñe). Opciones sencillas:
- Un repositorio público de GitHub: el enlace "Raw" del archivo
  (`https://raw.githubusercontent.com/<usuario>/<repo>/main/nombres_reales.json`).
- Un Gist público: el enlace "Raw".

Publícalo desde una cuenta o un sitio aparte del juego, sin el logotipo de BeStar MMA, y explica que es un
paquete hecho por la comunidad.

## Cómo se instala en el juego
1. Ajustes → Paquetes de la comunidad.
2. "Descargar de un enlace" y pegar la dirección https del archivo; o abrir el archivo, copiar todo su
   texto y usar "Pegar un paquete".
3. Ver la vista previa y confirmar. Los nombres cambian en la partida al momento; se puede desactivar o
   quitar cuando se quiera y la carrera no se toca.
