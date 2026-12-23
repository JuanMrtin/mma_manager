// Quince años de historia: cuántos entran en los Eternos, a qué intento, qué
// decisiones salen y cuántos hilos, escuelas y épocas deja el mundo.
// SEMILLAS=1,2 ANOS=15 flutter test tool/sim/historia_sim_test.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/historia_de_la_partida.dart';
import 'package:mma_manager/historia_escenas.dart';
import 'package:mma_manager/pelicula.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final semillas = [for (final s in (Platform.environment['SEMILLAS'] ?? '1,2').split(',')) int.parse(s)];
  final int anos = int.parse(Platform.environment['ANOS'] ?? '15');
  test('la historia de $anos años', () async {
    for (final s in semillas) {
      sembrarAzar(s);
      final bytes = File('test/partidas/v8/retirado.json.gz').readAsBytesSync();
      SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
      final m = (await SaveGame.load())!
        ..segundaVida = null
        ..pendingEvent = null
        ..money = 300000;
      m.empezarComoManager(clientesIniciales: 3);
      final t = Stopwatch()..start();
      final List<String> salen = [];
      int otras = 0;
      final azar = nuevoAzar();
      for (int i = 0; i < anos * 12; i++) {
        m.pasarElMes();
        for (int k = 0; m.pendingEvent != null && k < 9; k++) {
          final e = m.pendingEvent!;
          final int antes = m.laHistoria.hechas.length;
          m.decidir(azar.nextInt(e.optionC == null ? 2 : 3));
          m.laHistoria.hechas.length > antes ? salen.add('${m.year} ${e.title}') : otras++;
        }
      }
      // ignore: avoid_print
      print('''
semilla $s, ${t.elapsedMilliseconds ~/ 1000} s
  muros: ${{for (final x in m.eternos.muros.keys) m.siglasDeOrg(x): [for (final e in m.eternos.deMuro(x)) '${m.nombreDeId(e.quien)} ${e.ano} (${e.porcentaje}, ${e.intentos}º)']}}
  esperando: ${m.eternos.candidatos.length}; escuelas: ${m.linajes.lazos.length}; hilos: ${m.laHistoria.hallazgos.length}
  eras: ${[for (final e in m.erasDelMundo.take(6)) m.contarEra(e)]}
  hilos: ${[for (final h in m.laHistoria.hallazgos.take(5)) m.contarHallazgo(h)]}
  decisiones de la historia: $salen; otras: $otras
  película: ${m.tituloDeTuPelicula} ${[for (final c in m.tuPelicula) c.titulo]}''');
    }
  }, timeout: const Timeout(Duration(minutes: 20)));
}
