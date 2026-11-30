// Compresión de textos largos (el mundo de la partida, los paquetes) en el
// móvil y el escritorio: la nativa, que es la rápida.
import 'dart:convert';
import 'dart:io' show gzip;

String comprimirTexto(String s) => 'gz:${base64Encode(gzip.encode(utf8.encode(s)))}';

String descomprimirTexto(String s) =>
    s.startsWith('gz:') ? utf8.decode(gzip.decode(base64Decode(s.substring(3)))) : s;
