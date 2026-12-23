// Medida, no test: qué les pasa a los gimnasios del mundo en una partida larga.
//   ANOS=20 SEMILLA=1 flutter test tool/sim/gimnasios_sim_test.dart
// ignore_for_file: avoid_print
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gimnasios_de_la_partida.dart';
import 'package:mma_manager/gimnasios_del_mundo.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

int _env(String k, int siNo) => int.tryParse(Platform.environment[k] ?? '') ?? siNo;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('los gimnasios a la larga', () async {
    SharedPreferences.setMockInitialValues({});
    sembrarAzar(_env('SEMILLA', 1));
    addTearDown(() => sembrarAzar(null));
    final l = availableLeagues.firstWhere((x) => x.acronym == 'UFA');
    final m = Manager(
        name: 'P',
        currentFighter: Fighter(
          name: 'Jugador Prueba', nickname: '', age: 22, weightClass: 'Lightweight (155 lbs)', striking: 70, grappling: 70,
          submissions: 70, takedownDefense: 70, power: 70, cardio: 70, chin: 70, discipline: 70, injuryProneness: 75,
          fightIq: 70, charisma: 60, //
        ))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = l
      ..fightsLeftOnContract = 5000
      ..contractSize = 5000
      ..currentContractPurse = l.basePurse;
    final sw = Stopwatch()..start();
    m.gimnasiosDelMundo;
    print('sembrar ${sw.elapsedMilliseconds} ms');
    void lista() {
      for (final g in m.gimnasios.casas.values) {
        print('  ${g.nombre.padRight(32)} ${g.abierto ? 'n${g.nivel}' : '--'} hoy ${g.hoy.toStringAsFixed(0).padLeft(2)} '
            'siempre ${g.siempre.toStringAsFixed(0).padLeft(2)} ${comoVaDeDinero(g).padRight(14)} caja ${g.caja} deuda ${g.deuda} '
            'gente ${g.gente.length}/${g.plazas} camp ${g.campeones.length} téc ${g.tecnicos} gestión ${g.gestion} ${m.entrenadorDeLaCasa(g)?.nombre}');
      }
    }

    lista();
    final int anos = _env('ANOS', 20);
    int us = 0, n = 0;
    for (int a = 0; a < anos; a++) {
      final int y = m.year;
      while (m.year == y) {
        final s = Stopwatch()..start();
        m.currentFighter.age = 25;
        m.pasarElMes();
        us += s.elapsedMicroseconds;
        n++;
        m.pendingEvent = null;
        m.historias.abiertas.clear();
      }
    }
    print('mes entero: ${us ~/ max1(n)} us');
    lista();
    final cuenta = <String, int>{};
    for (final h in m.archivo.hechos) {
      if (h.tipo == TipoDeHecho.institucion) cuenta['${h.datos['que']}'] = (cuenta['${h.datos['que']}'] ?? 0) + 1;
      if (h.tipo == TipoDeHecho.gimnasio) cuenta['mudanza ${h.datos['por']}'] = (cuenta['mudanza ${h.datos['por']}'] ?? 0) + 1;
      if (h.tipo == TipoDeHecho.proyeccion) cuenta['techo ${h.datos['por']}'] = (cuenta['techo ${h.datos['por']}'] ?? 0) + 1;
    }
    print(cuenta);
    print('conflictos: ${{for (final e in EstadoDelConflicto.values) e.name: m.gimnasios.conflictos.where((c) => c.estado == e).length}}');
    print('suma de techos: ${m.gimnasios.techos.values.fold(0, (a, t) => a + t.$1)} en ${m.gimnasios.techos.length}');
    for (final g in m.gimnasios.casas.values.where((g) => !g.abierto || g.clave.startsWith('casa.n')).take(6)) {
      print('· ${g.nombre}');
      for (final (h, t) in m.historiaDe(g).reversed) {
        print('    ${h.mes}/${h.ano} $t');
      }
    }
    await SaveGame.save(m);
    print('ocupa ${jsonEncode(m.gimnasios.toJson()).length ~/ 1024} KB, hechos ${m.archivo.hechos.length}');
  }, timeout: const Timeout(Duration(minutes: 10)));
}

int max1(int n) => n < 1 ? 1 : n;
