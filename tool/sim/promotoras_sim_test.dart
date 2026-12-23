// Medida, no test: cómo les va a las promotoras en una partida larga.
//   ANOS=20 SEMILLA=1 flutter test tool/sim/promotoras_sim_test.dart
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/promotoras_del_mundo.dart';

int _env(String k, int siNo) => int.tryParse(Platform.environment[k] ?? '') ?? siNo;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('las promotoras a la larga', () {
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
    void lista() {
      for (final x in m.todasLasPromotoras) {
        final p = m.promotoraDe(x)!;
        print('  ${x.acronym.padRight(4)} ${m.ligaActiva(x) ? '  ' : '--'} pres ${x.prestige} púb ${p.publico.toStringAsFixed(0).padLeft(3)} '
            '${saludDe(p).name.padRight(12)} caja ${p.caja} deuda ${p.deuda} tele ${p.tele} gasto ${p.gasto} gestión ${p.gestion} rojos ${p.rojos} '
            '${p.dueno.name}/${p.estrategia.name} roces ${p.roces} aliadas ${p.aliadas}');
      }
    }

    lista();
    int us = 0, n = 0;
    final salud = <SaludDeLiga, int>{};
    int cerradas = 0;
    for (int a = 0; a < _env('ANOS', 20); a++) {
      final int y = m.year;
      while (m.year == y) {
        m.currentFighter.age = 25;
        m.pasarElMes();
        final s = Stopwatch()..start();
        m.gustoDeLasPromotoras(l, m.currentFighter);
        us += s.elapsedMicroseconds;
        n++;
        m.pendingEvent = null;
        m.historias.abiertas.clear();
        for (final x in m.todasLasPromotoras) {
          if (m.ligaActiva(x)) salud[saludDe(m.promotoraDe(x)!)] = (salud[saludDe(m.promotoraDe(x)!)] ?? 0) + 1;
        }
      }
      cerradas += m.todasLasPromotoras.where((x) => !m.ligaActiva(x)).length;
    }
    lista();
    print('mes: ${us ~/ n} us · salud $salud · cerradas de media ${cerradas / _env('ANOS', 20)}');
    final cuenta = <String, int>{};
    for (final h in m.archivo.hechos.where((h) => h.tipo == TipoDeHecho.organizacion)) {
      final String k = '${h.datos['que']}';
      cuenta[k] = (cuenta[k] ?? 0) + 1;
      if (const {'quiebra', 'fusion', 'fondo', 'dueno'}.contains(k)) {
        print('  ${h.ano}-${h.mes} ${h.org} ${m.contarDeLaPromotora(h)}${h.causa > 0 ? ' [viene de ${h.causa}]' : ''}');
      }
    }
    print(cuenta);
    print('ocupa ${jsonEncode(m.promotoras.toJson()).length ~/ 1024} KB');
  }, timeout: const Timeout(Duration(minutes: 4)));
}
