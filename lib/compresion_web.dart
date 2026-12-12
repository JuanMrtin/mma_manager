// Compresión de textos largos en el navegador, donde no existe dart:io: el
// mismo formato gzip, hecho en Dart. Sin esto la versión web no podía guardar
// el mundo, y el error cortaba el final del combate antes de enseñar el
// resultado (noviembre de 2026).
import 'dart:convert';

import 'package:archive/archive.dart';

String comprimirTexto(String s) => 'gz:${base64Encode(const GZipEncoder().encodeBytes(utf8.encode(s)))}';

String descomprimirTexto(String s) =>
    s.startsWith('gz:') ? utf8.decode(const GZipDecoder().decodeBytes(base64Decode(s.substring(3)))) : s;

/// En el navegador no se corre `flutter test`.
const bool enTestDeFlutter = false;
