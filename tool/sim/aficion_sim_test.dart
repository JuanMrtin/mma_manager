// Medida, no test: qué hacen las peñas y los rumores en una partida larga.
//   ANOS=20 SEMILLA=1 flutter test tool/sim/aficion_sim_test.dart
// ignore_for_file: avoid_print
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/aficion.dart';
import 'package:mma_manager/aficion_de_la_partida.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';

int _env(String k, int siNo) => int.tryParse(Platform.environment[k] ?? '') ?? siNo;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('la afición a la larga', () {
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
    int us = 0, n = 0;
    final cuenta = <Movida, int>{};
    void lista() {
      final l = m.laAficion.penas.values.toList()..sort((a, b) => b.gente.compareTo(a.gente));
      print('penas ${l.length} (recuerdo ${l.where((p) => p.recuerdo).length}, de antes ${l.where((p) => p.deAntes).length}) '
          '${{for (final t in TipoDePena.values) t.name: l.where((p) => p.tipo == t).length}}');
      for (final p in l.take(26)) {
        print('  ${m.nombreDeLaPena(p).padRight(34)} ${p.gente.round().toString().padLeft(7)} fiel ${p.fiel.round()} viejos ${p.viejos.round()}'
            '${p.recuerdo ? ' RECUERDO' : ''} ${p.alma.name} cuentan ${p.cuentan.length} con ${p.con.values.toList()}');
      }
    }

    lista();
    int ultimo = 0;
    for (int a = 0; a < _env('ANOS', 20); a++) {
      final int y = m.year;
      while (m.year == y) {
        m.currentFighter.age = 25;
        m.pasarElMes();
        final s = Stopwatch()..start();
        m.quienesTeSiguen;
        us += s.elapsedMicroseconds;
        n++;
        m.pendingEvent = null;
        m.historias.abiertas.clear();
        for (final x in m.aficion.movidas) {
          if (x.mes <= ultimo) break;
          cuenta[x.que] = (cuenta[x.que] ?? 0) + 1;
        }
        ultimo = m.year * 12 + m.month - 1;
      }
    }
    lista();
    final s = Stopwatch()..start();
    for (int i = 0; i < 20; i++) {
      m.mesDeLaAficion();
      m.pendingEvent = null;
    }
    print('mes ${s.elapsedMicroseconds ~/ 20} us (reparto ${us ~/ n}) movidas $cuenta');
    print('rumores ${m.aficion.rumores.length} aciertos ${{for (final e in m.aficion.aciertos.entries) kFuentes[e.key].$1: e.value}}');
    for (final x in m.aficion.rumores.take(12)) {
      print('  ${x.estado.name} ${m.textoDelRumor(x)}');
    }
    for (final x in m.aficion.movidas.take(12)) {
      print('  ${x.mes ~/ 12} ${m.contarMovida(x)}');
    }
    print('ocupa ${jsonEncode(m.aficion.toJson()).length ~/ 1024} KB');
  });
}
