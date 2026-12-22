// Medida, no test (no está en test/): cuánto cuesta y cómo queda el mundo en
// una partida larga. Con semilla: dos ejecuciones dan el mismo mundo, así que
// antes y después de un cambio se pueden comparar (los tiempos, de la máquina).
// Uso:
//   flutter test tool/sim/mundo_largo_test.dart
//   ANOS=30 SEMILLA=3 flutter test tool/sim/mundo_largo_test.dart
// Los números de referencia están en DATABASE_AUDIT.md («Realismo, fase 1»).
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cinturones.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

int _env(String k, int siNo) => int.tryParse(Platform.environment[k] ?? '') ?? siNo;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('el mundo a la larga', () async {
    SharedPreferences.setMockInitialValues({});
    final int anos = _env('ANOS', 20), semilla = _env('SEMILLA', 1);
    sembrarAzar(semilla);
    addTearDown(() => sembrarAzar(null));
    final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
    final yo = Fighter(
      name: 'Jugador Prueba', nickname: '', age: 26, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70, power: 70, cardio: 70, chin: 70,
      discipline: 70, injuryProneness: 75, fightIq: 70, charisma: 60,
    );
    final m = Manager(name: 'P', currentFighter: yo)
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = l
      ..fightsLeftOnContract = 5000
      ..contractSize = 5000
      ..currentContractPurse = l.basePurse;
    m.currentLeagueOffer = null;

    // Meses seguidos que lleva sin campeón cada división con gente.
    final vacantes = <String, int>{};
    int laPeorVacante = 0;
    String cual = '';
    void mirarVacantes() {
      clasificadosPorDivision(m.mundo).forEach((k, g) {
        final liga = availableLeagues.firstWhere((x) => x.acronym == k.split('|').first);
        final bool sin = g.length >= 6 && Manager.ligaTieneTitulo(liga) && !g.any((f) => f.rank == 0);
        final int v = vacantes[k] = sin ? (vacantes[k] ?? 0) + 1 : 0;
        if (v > laPeorVacante) {
          laPeorVacante = v;
          cual = '$k, ${m.month}/${m.year}, ${g.length} clasificados';
        }
      });
    }

    Future<void> informe(int ano, List<int> us) async {
      final sw = Stopwatch()..start();
      await SaveGame.save(m);
      final int guardar = sw.elapsedMilliseconds;
      final p = await SharedPreferences.getInstance();
      int kb(String k) => (p.getString(k)?.length ?? 0) ~/ 1024;
      us.sort();
      int divisiones = 0, conCampeon = 0;
      for (final e in clasificadosPorDivision(m.mundo).entries) {
        final liga = availableLeagues.firstWhere((x) => x.acronym == e.key.split('|').first);
        if (e.value.length < 6 || !Manager.ligaTieneTitulo(liga)) continue;
        divisiones++;
        if (e.value.any((f) => f.rank == 0)) conCampeon++;
      }
      final ufa = m.mundo.where((f) => f.rank == 0 && ligaDeEtiqueta(f.leagueTag) == 'UFA').length;
      final int novatos = m.mundo.where((f) => f.name.startsWith('Novato ')).length;
      final int reinados = m.historiaTitulos.values.fold(0, (s, r) => s + r.length);
      print('año ${'$ano'.padLeft(2)} | avance ${us.isEmpty ? '-' : '${(us[us.length ~/ 2] / 1000).toStringAsFixed(1)} ms '
          '(el peor ${us.last ~/ 1000})'} | guardar $guardar ms | partida ${kb('mma_manager_save_v1')} KB, mundo '
          '${kb('mma_manager_world_v1')} KB | gente ${m.mundo.length} | divisiones con campeón $conCampeon/$divisiones '
          '(UFA $ufa) | reinados $reinados | sin nombre $novatos');
      final cuenta = <String, int>{};
      for (final h in m.archivo.hechos) {
        final String k = '${h.tipo.name} ${h.importancia}';
        cuenta[k] = (cuenta[k] ?? 0) + 1;
      }
      print('       $cuenta');
      print('       archivo ${kb('mma_manager_archivo_v1')} KB, ${m.archivo.hechos.length} hechos, '
          '${m.archivo.fichas.length} fichas');
      print('       vacantes de más de seis meses: ${vacantes.values.where((v) => v > 6).length}; la más larga, '
          '$laPeorVacante meses ($cual)');
    }

    await informe(0, []);
    for (int ano = 1; ano <= anos; ano++) {
      final us = <int>[];
      final sw = Stopwatch();
      final int y0 = m.year;
      while (m.year == y0 && us.length < 400) {
        m
          ..pendingEvent = null
          ..currentOffer = null
          ..currentLeagueOffer = null
          ..injuredWeeks = 0;
        m.currentFighter.age = 26;
        sw
          ..reset()
          ..start();
        m.advanceWeek();
        us.add(sw.elapsedMicroseconds);
        if (m.week == 1) mirarVacantes();
      }
      if (ano == 1 || ano % 5 == 0) await informe(ano, us);
    }
  }, timeout: const Timeout(Duration(minutes: 20)));
}
