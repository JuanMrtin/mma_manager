// Lo mismo que rendimiento_test.dart, pero con el juego compilado de verdad (los
// tests van en depuración y engañan). No abre ninguna partida del jugador: carga
// una de test/partidas en memoria.
//
//   flutter build windows --profile --no-pub -t tool/sim/compilado.dart --dart-define=SALIDA=<archivo> --dart-define=RAIZ=<carpeta del proyecto>
//   build/windows/x64/runner/Profile/mma_manager.exe
//
// Escribe el resultado en SALIDA y se cierra solo.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _salida = String.fromEnvironment('SALIDA');
const String _raiz = String.fromEnvironment('RAIZ');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SizedBox());
  final out = StringBuffer();
  try {
    for (final (cual, anos) in [('campeon', 10), ('entrenador', 30), ('promotor', 40)]) {
      await _mide(cual, anos, out);
      File(_salida).writeAsStringSync('$out');
    }
  } catch (e, s) {
    out.writeln('FALLO $e\n$s');
  }
  File(_salida).writeAsStringSync('$out');
  exit(0);
}

Future<void> _mide(String cual, int anos, StringBuffer out) async {
  sembrarAzar(1);
  final guardado = jsonDecode(utf8.decode(gzip.decode(File('$_raiz/test/partidas/v8/$cual.json.gz').readAsBytesSync()))) as Map;
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues(guardado.cast<String, Object>());
  int us(void Function() f) {
    final w = Stopwatch()..start();
    f();
    return w.elapsedMicroseconds;
  }

  final sw = Stopwatch()..start();
  final Manager m = (await SaveGame.load())!;
  final int cargar = sw.elapsedMilliseconds;
  final dia = <int>[], mes = <int>[], ano = <int>[];
  final int fin = m.year + anos;
  int vueltas = 0;
  while (m.year < fin && vueltas++ < anos * 200) {
    m
      ..pendingEvent = null
      ..currentOffer = null
      ..currentLeagueOffer = null
      ..injuredWeeks = 0
      ..money = m.money < 0 ? 50000 : m.money;
    if (m.scheduledFight != null && m.weeksUntilFight() <= 0) m.scheduledFight = null;
    m.historias.abiertas.clear();
    final int y = m.year, mm = m.month;
    final int t = us(() => m.isRetired && !m.entrenando ? m.pasarElMes() : m.advanceWeek());
    (m.year != y ? ano : m.month != mm ? mes : dia).add(t);
    if (vueltas % 50 == 0) await Future<void>.delayed(Duration.zero);
  }
  String t(List<int> l) {
    if (l.isEmpty) return '-';
    l.sort();
    return '${(l[l.length ~/ 2] / 1000).toStringAsFixed(1)} ms (95 %: ${(l[l.length * 95 ~/ 100] / 1000).toStringAsFixed(1)}, el peor ${(l.last / 1000).toStringAsFixed(1)})';
  }

  out.writeln('$cual hasta ${m.year} | cargar $cargar ms | día ${t(dia)} | mes ${t(mes)} | año ${t(ano)}');
  final guarda = <int>[];
  for (int i = 0; i < 5; i++) {
    m.pedirGuardadoDelMundo();
    sw
      ..reset()
      ..start();
    await SaveGame.save(m);
    guarda.add(sw.elapsedMicroseconds);
  }
  final p = await SharedPreferences.getInstance();
  final int kb = p.getKeys().fold(0, (s, k) => s + (p.get(k) is String ? p.getString(k)!.length : 0)) ~/ 1024;
  out.writeln('  guardar todo ${t(guarda)} | en disco $kb KB | memoria ${ProcessInfo.currentRss ~/ 1048576} MB | archivo ${m.archivo.hechos.length} hechos');
}
