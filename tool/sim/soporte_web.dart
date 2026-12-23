// En el navegador (tool/sim/web/medir.mjs lo abre y lo lee): las partidas se piden
// al servidor y el resultado sale por la consola.
import 'dart:async';

import 'package:http/http.dart' as http;

Future<List<int>> leerPartida(String cual) async => (await http.get(Uri.base.resolve('partidas/$cual.json.gz'))).bodyBytes;

/// Lo que se mide (vacío, todo).
Future<String> queMedir() async => Uri.base.queryParameters['solo'] ?? '';

int _escrito = 0;
void escribe(String todo) {
  // ignore: avoid_print
  if (todo.length > _escrito) print('MEDIDA ${todo.substring(_escrito).trimRight()}');
  _escrito = todo.length;
}

// ignore: avoid_print
void cierra() => print('MEDIDA-FIN');
int memoriaMb() => 0;
