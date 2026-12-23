// Medida, no test: lo que cuesta jugar. Con una partida de verdad y sus años
// encima: el avance normal, el que cierra el mes y el que cierra el año, guardar
// (lo que para la pantalla y lo que va por detrás) y qué ocupa cada cosa.
// Uso: PARTIDA=campeon ANOS=3 flutter test tool/sim/rendimiento_test.dart
// Los tiempos son de la máquina: sirven para comparar antes y después.
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('lo que cuesta', () async {
    final String cual = Platform.environment['PARTIDA'] ?? 'campeon';
    final int anos = int.parse(Platform.environment['ANOS'] ?? '3');
    sembrarAzar(1);
    final guardado = jsonDecode(utf8.decode(gzip.decode(File('test/partidas/v8/$cual.json.gz').readAsBytesSync()))) as Map;
    SharedPreferences.setMockInitialValues(guardado.cast<String, Object>());
    final sw = Stopwatch()..start();
    final Manager m = (await SaveGame.load())!;
    print('cargar ${sw.elapsedMilliseconds} ms');
    final dia = <int>[], mes = <int>[], ano = <int>[];
    final bool negocios = m.isRetired;
    for (int i = 0; i < anos * (negocios ? 12 : 180); i++) {
      m
        ..pendingEvent = null
        ..currentOffer = null
        ..currentLeagueOffer = null
        ..injuredWeeks = 0
        ..money = m.money < 0 ? 50000 : m.money;
      if (m.scheduledFight != null && m.weeksUntilFight() <= 0) m.scheduledFight = null;
      m.historias.abiertas.clear();
      final int y = m.year, mm = m.month;
      sw
        ..reset()
        ..start();
      negocios ? m.pasarElMes() : m.advanceWeek();
      (m.year != y ? ano : m.month != mm ? mes : dia).add(sw.elapsedMicroseconds);
    }
    String t(List<int> l) {
      if (l.isEmpty) return '-';
      l.sort();
      return '${(l[l.length ~/ 2] / 1000).toStringAsFixed(1)} ms (el peor ${(l.last / 1000).toStringAsFixed(1)})';
    }

    print('$cual, $anos años | día ${t(dia)} | mes ${t(mes)} | año ${t(ano)}');
    sw
      ..reset()
      ..start();
    m.pedirGuardadoDelMundo();
    await SaveGame.save(m);
    print('guardar todo ${sw.elapsedMilliseconds} ms');
    final p = await SharedPreferences.getInstance();
    for (final k in p.getKeys().where((k) => k.contains('_v1') && !k.contains('backup'))) {
      print('  $k ${(p.getString(k)?.length ?? 0) ~/ 1024} KB');
    }
    final d = jsonDecode(p.getString('mma_manager_save_v1')!) as Map<String, dynamic>;
    final l = [for (final e in d.entries) (e.key, jsonEncode(e.value).length)]..sort((a, b) => b.$2 - a.$2);
    print('  partida: ${l.take(14).map((e) => '${e.$1} ${(e.$2 / 1024).toStringAsFixed(1)}').join(' · ')}');
    print('  archivo: ${m.archivo.hechos.length} hechos, ${m.archivo.fichas.length} fichas');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
