// Lo que cambia entre medir en el escritorio o el móvil y en el navegador
// (soporte_web.dart).
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// En el PC, también por variable de entorno: medir otra cosa sin volver a compilar.
final String _salida = Platform.environment['SALIDA'] ?? const String.fromEnvironment('SALIDA');
/// Las partidas de medir (con las de décadas), si no son las de test/partidas.
final String? _partidas = Platform.environment['PARTIDAS'];
const String _raiz = String.fromEnvironment('RAIZ');

/// El archivo de una partida de test/partidas/v8, tal cual. En el móvil no está:
/// se le pide al PC (`python -m http.server 8099 -d test/partidas/v8` y
/// `adb reverse tcp:8099 tcp:8099`).
Future<List<int>> leerPartida(String cual) async =>
    Platform.isAndroid ? await _pide('$cual.json.gz') : File('${_partidas ?? '$_raiz/test/partidas/v8'}/$cual.json.gz').readAsBytesSync();

Future<List<int>> _pide(String que, [int veces = 5]) async {
  try {
    return await _pideUnaVez(que);
  } on IOException {
    if (veces <= 1) rethrow;
    return _pide(que, veces - 1);
  }
}

Future<List<int>> _pideUnaVez(String que) async {
  final r = await (await HttpClient().getUrl(Uri.parse('http://127.0.0.1:8099/$que'))).close();
  return r.statusCode == 200 ? consolidateHttpClientResponseBytes(r, autoUncompress: false) : const [];
}

/// Lo que se mide (vacío, todo).
Future<String> queMedir() async =>
    Platform.isAndroid ? String.fromCharCodes(await _pide('solo.txt')).trim() : Platform.environment['SOLO'] ?? const String.fromEnvironment('SOLO');

int _escrito = 0;

/// Al archivo SALIDA; en el móvil, al registro (`adb logcat -s flutter`).
void escribe(String todo) {
  if (!Platform.isAndroid) return File(_salida).writeAsStringSync(todo);
  for (final l in todo.substring(_escrito).trimRight().split('\n')) {
    // ignore: avoid_print
    print('MEDIDA $l');
  }
  _escrito = todo.length;
}

void cierra() {
  // ignore: avoid_print
  if (Platform.isAndroid) return print('MEDIDA-FIN');
  exit(0);
}

int memoriaMb() => ProcessInfo.currentRss ~/ 1048576;
