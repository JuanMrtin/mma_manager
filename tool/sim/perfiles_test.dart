// Medida, no test: el realismo cambia cuánta vida hay alrededor, no lo fácil que
// es. La misma carrera, varias semillas, con cada perfil: nivel, dinero, cansancio
// y decisiones a los cuatro años. PERFIL=rapida flutter test tool/sim/perfiles_test.dart
// ignore_for_file: avoid_print, invalid_use_of_visible_for_testing_member
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/realismo_de_la_partida.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('perfiles', () async {
    final p = Perfil.values.byName(Platform.environment['PERFIL'] ?? 'equilibrada');
    final int semillas = int.parse(Platform.environment['SEMILLAS'] ?? '6'), anos = int.parse(Platform.environment['ANOS'] ?? '4');
    final datos = (jsonDecode(utf8.decode(gzip.decode(File('test/partidas/v8/peleador.json.gz').readAsBytesSync()))) as Map).cast<String, Object>();
    final sube = <double>[], gana = <double>[], decide = <double>[], cansa = <double>[];
    for (int s = 1; s <= semillas; s++) {
      sembrarAzar(s);
      SharedPreferences.setMockInitialValues(datos);
      final Manager m = (await SaveGame.load())!;
      m.opciones.realismo.cambiarDePerfil(p, ano: m.year, mes: m.month);
      // Con recorrido por delante: al borde de su techo no se vería nada.
      final f = m.currentFighter
        ..age = 23
        ..potentialCap = 95;
      for (final k in f.subSkills.keys.toList()) {
        f.subSkills[k] = 66;
      }
      f.syncStatsFromSubSkills();
      final r = Random(s);
      final double nivel = nivelDe(f);
      final int dinero = m.money, fin = m.year + anos;
      int decisiones = 0;
      double fatiga = 0;
      int dias = 0;
      while (m.year < fin && !m.isRetired) {
        if (m.pendingEvent case final RandomEvent e) {
          decisiones++;
          m.decidir(e.orden[r.nextInt(e.orden.length)]);
          continue;
        }
        m
          ..scheduledFight = null
          ..currentOffer = null
          ..currentLeagueOffer = null;
        fatiga += m.fatigue;
        dias++;
        final claves = m.entrenaTuEntrenador ? m.loQueTocaEntrenar() : m.loQueTocaEntrenar(cuantas: 2);
        m.fatigue > 60 || m.injuredWeeks > 0 ? m.restFromHome() : m.trainFromHome(claves);
      }
      sube.add(nivelDe(f) - nivel);
      gana.add((m.money - dinero) / 1000);
      decide.add(decisiones / anos);
      cansa.add(fatiga / dias);
    }
    String t(List<double> l) {
      final media = l.reduce((a, b) => a + b) / l.length;
      final dt = sqrt(l.map((x) => (x - media) * (x - media)).reduce((a, b) => a + b) / l.length);
      return '${media.toStringAsFixed(1)} ± ${dt.toStringAsFixed(1)}';
    }

    print('${p.name}: nivel +${t(sube)} · dinero ${t(gana)}K · decisiones al año ${t(decide)} · fatiga ${t(cansa)}');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
