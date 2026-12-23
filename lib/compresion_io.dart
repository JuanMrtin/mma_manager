// Compresión de textos largos (el mundo de la partida, los paquetes) en el
// móvil y el escritorio: la nativa, que es la rápida.
import 'dart:convert';
import 'dart:io' show Platform, gzip;

String comprimirTexto(String s) => 'gz:${base64Encode(gzip.encode(utf8.encode(s)))}';

String descomprimirTexto(String s) =>
    s.startsWith('gz:') ? utf8.decode(gzip.decode(base64Decode(s.substring(3)))) : s;

/// En la web las hace el navegador; aquí ya van en segundo plano (`compute`).
Future<String> comprimirFuera(String s) async => comprimirTexto(s);
Future<String> descomprimirFuera(String s) async => descomprimirTexto(s);

/// Si se está dentro de `flutter test`. Ahí un isolate no acaba mientras el
/// test avanza el reloj de mentira, así que lo de segundo plano se hace a mano.
final bool enTestDeFlutter = Platform.environment.containsKey('FLUTTER_TEST');
