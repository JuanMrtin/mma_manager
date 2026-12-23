// UFA BJJ y las demás veladas del tapiz: un rival por noche, sus reglas y un
// cinturón que se gana, se defiende y se pierde (OrgDeporte.porVeladas).
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/carrera_deportes.dart';
import 'package:mma_manager/deportes_de_la_partida.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tatami.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Manager> _abrir() async {
  sembrarAzar(5);
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..scheduledFight = null
    ..injuredWeeks = 0;
  m.abrirLosDeportes();
  return m;
}

/// Una noche entera en [o]; ganas o pierdes según [gano].
CierreDeDeporte _noche(Manager m, OrgDeporte o, {required bool gano}) {
  m
    ..scheduledFight = null
    ..pendingEvent = null
    ..injuredWeeks = 0;
  final s = m.queTeLlamen(o);
  expect(s.propuesta!.rivalId, greaterThan(0));
  m.firmarPropuesta(s);
  final sf = m.scheduledFight!
    ..targetWeek = m.week
    ..targetMonth = m.month
    ..targetYear = m.year;
  expect(sf.orgDeporte, o.clave);
  final c = m.cuadroDeHoy();
  expect(c.suelta, isTrue);
  expect(c.ronda(0), 'Combate');
  for (int i = 0; i < 400; i++) {
    final x = m.siguienteCombate(c, rng: Random(i))..resolver();
    if (c.gano(x) != gano) continue;
    c.hechos.add(x);
    break;
  }
  expect(c.acabado, isTrue);
  return m.cerrarElTorneo(c, rng: Random(1));
}

void main() {
  test('tres asaltos enteros si nadie se rinde, y ni un punto a la vista', () {
    final o = orgDeDeporte('gr.ufa')!, x = disciplina(Deporte.sinGi);
    int decisiones = 0;
    for (int i = 0; i < 300; i++) {
      final c = CombateDeTapiz(x, EnElTapiz(1, 'Aldo', 88), EnElTapiz(2, 'Berto', 87), rng: Random(i), reglas: o.tapizPropio)..resolver();
      expect(c.forma, isIn([FormaDeGanar.final_, FormaDeGanar.arbitro]));
      expect(c.relato.where((l) => l.nota.isNotEmpty), isEmpty);
      expect(c.resumen, isNot(matches(r'\d+-\d+')));
      expect(c.lineas.where((l) => RegExp(r'\b(Dos|Tres|Cuatro)( de golpe)?\.|punt[uú]an').hasMatch(l)), isEmpty);
      if (c.forma == FormaDeGanar.arbitro) {
        decisiones++;
        expect(c.periodo, 3);
        expect(c.cerrados, hasLength(3));
      }
    }
    expect(decisiones, inInclusiveRange(90, 260));
    // ONI: uno solo de diez minutos.
    for (int i = 0; i < 60; i++) {
      final c = CombateDeTapiz(x, EnElTapiz(1, 'Aldo', 88), EnElTapiz(2, 'Berto', 87), rng: Random(i), reglas: orgDeDeporte('gr.oni')!.tapizPropio)..resolver();
      expect(c.periodo, 1);
      expect(c.forma, isIn([FormaDeGanar.final_, FormaDeGanar.arbitro]));
    }
  });

  test('ganando ahí se llega al cinturón, se defiende y se pierde', () async {
    final m = await _abrir();
    final o = orgDeDeporte('gr.ufa')!;
    final f = m.fichaDe(Deporte.sinGi)
      ..hecho = 90
      ..cima = 90
      ..desde = m.mesDeHoy - 30;
    TituloDeporte? mio() => f.titulos.where((t) => t.org == o.clave && t.hasta == 0 && !t.torneo).firstOrNull;
    int noches = 0;
    while (mio() == null && noches < 20) {
      _noche(m, o, gano: true);
      noches++;
    }
    expect(noches, inInclusiveRange(3, 19), reason: 'hay que hacer cola');
    final int yo = m.idDe(m.currentFighter), cat = disciplina(Deporte.sinGi).categoriaPara(m.currentFighter.weightClass);
    expect(m.mundoDeDeportes.trono(o.clave, cat)!.id, yo);
    expect(f.combates.last.titulo, isTrue);
    _noche(m, o, gano: true);
    expect(mio()!.defensas, 1);
    final r = _noche(m, o, gano: false);
    expect(r.texto, contains(o.nombre));
    expect(mio(), isNull);
    expect(m.mundoDeDeportes.trono(o.clave, cat)!.id, isNot(yo));
  });

  test('en el mundo, el campeón defiende y no cambia cada noche', () async {
    final m = await _abrir();
    final w = m.mundoDeDeportes;
    final Map<String, Set<int>> campeones = {};
    int defensas = 0;
    for (int k = 0; k < 60; k++) {
      w.pasarMes(ano: 2030 + k ~/ 12, mes: k % 12 + 1, rng: Random(k));
      for (final o in kOrgsDeDeporte.where((o) => o.porVeladas && disciplina(o.deporte).formato == Formato.torneo)) {
        final t = w.trono(o.clave, 1);
        if (t == null) continue;
        campeones.putIfAbsent(o.clave, () => {}).add(t.id);
        defensas = max(defensas, t.defensas);
      }
    }
    expect(campeones.keys, containsAll(['gr.ufa', 'gr.oni', 'gr.pulso', 'lb.tapiz']));
    for (final e in campeones.entries) {
      expect(e.value.length, lessThan(12), reason: e.key);
    }
    expect(defensas, greaterThan(0));
  });
}
