// Compresión de textos largos en el navegador, donde no existe dart:io: el
// mismo formato gzip, hecho en Dart. Sin esto la versión web no podía guardar
// el mundo, y el error cortaba el final del combate antes de enseñar el
// resultado (noviembre de 2026).
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:archive/archive.dart';

String comprimirTexto(String s) => 'gz:${base64Encode(const GZipEncoder().encodeBytes(utf8.encode(s)))}';

String descomprimirTexto(String s) =>
    s.startsWith('gz:') ? utf8.decode(const GZipDecoder().decodeBytes(base64Decode(s.substring(3)))) : s;

@JS('CompressionStream')
extension type _Compresor._(JSObject _) implements JSObject {
  external _Compresor(String formato);
}

@JS('DecompressionStream')
extension type _Descompresor._(JSObject _) implements JSObject {
  external _Descompresor(String formato);
}

@JS('Response')
extension type _Respuesta._(JSObject _) implements JSObject {
  external _Respuesta(JSObject cuerpo);
  external _Corriente get body;
  external JSPromise<JSArrayBuffer> arrayBuffer();
}

extension type _Corriente._(JSObject _) implements JSObject {
  external JSObject pipeThrough(JSObject por);
}

Future<Uint8List> _pasarPor(JSObject filtro, Uint8List datos) async =>
    (await _Respuesta(_Respuesta(datos.toJS).body.pipeThrough(filtro)).arrayBuffer().toDart).toDart.asUint8List();

/// Lo mismo con lo que trae el navegador, que lo hace fuera del hilo de la
/// pantalla y mucho más deprisa: en Dart, comprimir el mundo paraba el juego
/// entero (aquí no hay segundo plano). En un navegador sin ello, como antes.
Future<String> comprimirFuera(String s) async {
  try {
    return 'gz:${base64Encode(await _pasarPor(_Compresor('gzip'), utf8.encode(s)))}';
  } catch (_) {
    return comprimirTexto(s);
  }
}

Future<String> descomprimirFuera(String s) async {
  if (!s.startsWith('gz:')) return s;
  try {
    return utf8.decode(await _pasarPor(_Descompresor('gzip'), base64Decode(s.substring(3))));
  } catch (_) {
    return descomprimirTexto(s);
  }
}

/// En el navegador no se corre `flutter test`.
const bool enTestDeFlutter = false;
