// La hora antes, en el vestuario (lib/vestuario.dart).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/disciplinas.dart';
import 'package:mma_manager/fight_engine.dart' show Tactic;
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/plan_de_pelea.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/vestuario.dart';
import 'package:mma_manager/vestuario_screen.dart';
import 'package:mma_manager/voz_de_deporte.dart';

import 'apoyo/decisiones.dart';

Future<Manager> _noche([int i = 0]) async {
  final m = await abrir();
  m
    ..scheduledFight = null
    ..currentOffer = null
    ..isProfessional = true;
  m.asegurarLosTuyos();
  m.firmarPelea(rivalDe(m, i), avances: 10);
  return m;
}

void main() {
  tearDown(() => sembrarAzar(null));
  _soloDelRing();

  test('un equipo mejor ve más y se equivoca menos', () async {
    final m = await _noche();
    final s = m.scheduledFight!;
    s
      ..campamento = 0
      ..avancesConPlan = 0
      ..videoDelRival = false
      ..pocoAviso = true;
    final int flojo = m.calidadDelEstudio, notas = m.estudioDelRival().notas.length;
    s
      ..campamento = 3
      ..avancesConPlan = 8
      ..videoDelRival = true
      ..pocoAviso = false;
    expect(m.calidadDelEstudio, greaterThan(flojo));
    expect(m.estudioDelRival().notas.length, greaterThanOrEqualTo(notas));
    // A fondo no falla nunca; el rival va cambiando de fecha y sigue acertando.
    if (m.nivelDelEstudio == NivelDeEstudio.fondo) {
      for (int w = 1; w <= 15; w++) {
        s.targetWeek = w;
        final e = m.estudioDelRival();
        expect(e.acierta, isTrue);
        expect(acierto(e.ve, s.opponent), greaterThan(0));
      }
    }
  });

  test('hacer caso rinde si lo han visto bien, y si no, se paga poco', () async {
    final m = await _noche();
    final e = m.estudioDelRival();
    m.entrarEnElVestuario();
    final double antes = m.castigoDelVestuario;
    m.salirDelVestuario(e, e.sugiere);
    expect(m.castigoDelVestuario < antes, e.acierta);
    expect((m.castigoDelVestuario - antes).abs(), lessThan(0.02));
  });

  test('lo que pasa: una cosa como mucho, siempre la misma esa noche, y se guarda', () async {
    final m = await _noche();
    final Set<MomentoDeVestuario> vistos = {};
    int nada = 0, total = 0;
    for (int ano = 2030; ano < 2034; ano++) {
      for (int mes = 1; mes <= 12; mes++) {
        final s = m.scheduledFight!
          ..targetYear = ano
          ..targetMonth = mes
          ..vestuario = '';
        m.entrarEnElVestuario();
        final String va = s.vestuario;
        s.vestuario = '';
        m.entrarEnElVestuario();
        expect(s.vestuario, va);
        total++;
        final e = m.escenaDelVestuario;
        if (e == null) {
          nada++;
          continue;
        }
        vistos.add(e.cual);
        final int i = mes % 2;
        final String r = m.hacerEnElVestuario(i);
        expect(r, isNotEmpty);
        expect(m.hacerEnElVestuario(1 - i), r, reason: 'se decide una vez');
        expect(m.castigoDelVestuario.abs(), lessThan(0.05));
        expect(m.nerviosDelVestuario, inInclusiveRange(0.7, 1.4));
        for (final x in [e.titulo, e.texto, ...e.opciones, r]) {
          expect(x.contains('null'), isFalse, reason: x);
        }
      }
    }
    expect(vistos.length, greaterThanOrEqualTo(6));
    expect(nada / total, inInclusiveRange(0.25, 0.65));
    final String va = m.scheduledFight!.vestuario;
    await SaveGame.save(m);
    expect((await SaveGame.load())!.scheduledFight!.vestuario, va);
  });

  test('la charla va de lo que hay esa noche', () async {
    final m = await _noche();
    final f = m.currentFighter;
    final String el = m.scheduledFight!.opponent.name;
    f.history.insert(0, FightRecord(opponentName: el, result: 'L', method: 'KO', round: 1, leagueName: 'UFA'));
    expect(m.temaDeLaCharla, TemaDeCharla.revancha);
    expect(m.charlaDelVestuario.$2, isNotEmpty);
    f.history.removeAt(0);
    m.scheduledFight!.despedida = true;
    expect(m.temaDeLaCharla, isNot(TemaDeCharla.ultima));
  });

  testWidgets('la pantalla: un toque y sales con lo que sugieren', (t) async {
    late final Manager m;
    await t.runAsync(() async => m = await _noche());
    t.view
      ..physicalSize = const Size(360, 640) * 2
      ..devicePixelRatio = 2;
    addTearDown(t.view.reset);
    SalidaDelVestuario? s;
    await t.pumpWidget(MaterialApp(home: VestuarioScreen(manager: m, alSalir: (x) => s = x)));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.byKey(const Key('aLaJaula')));
    await t.pump();
    expect(s!.tactica, m.estudioDelRival().sugiere.tactica);
    expect(t.takeException(), isNull);
  });
}

/// En un ring no se habla de la jaula, ni se propone ir al suelo.
void _soloDelRing() {
  test('en una noche de ring, el vestuario solo habla de ese deporte', () async {
    for (final d in const [Deporte.boxeo, Deporte.kickboxing, Deporte.lethwei]) {
      final m = await abrir();
      m
        ..scheduledFight = null
        ..injuredWeeks = 0
        ..suspensionMedica = 0
        ..isProfessional = true;
      for (int i = 0; i < 30; i++) {
        final f = m.fechaDentroDe(4 + i);
        m.scheduledFight = ScheduledFight(rivalDe(m, i % 8), f.$1, f.$2, f.$3, 5000)
          ..boxeo = true
          ..kick = d != Deporte.boxeo
          ..deporte = d.name
          ..videoDelRival = i.isEven;
        expect(m.hayVestuario, isTrue);
        m.entrarEnElVestuario();
        final e = m.estudioDelRival();
        expect(e.sugiere.tactica, isNot(Tactic.takedownHeavy));
        final escena = m.escenaDelVestuario;
        for (final t in [
          m.charlaDelVestuario.$2,
          m.loQueSeOye,
          for (final n in e.notas) n.texto,
          porQueSaleAsi(e.ve),
          if (escena != null) ...[escena.texto, m.hacerEnElVestuario(0)],
        ]) {
          expect(ajenaA(d, t), isNull, reason: t);
        }
        m.salirDelVestuario(e, e.sugiere);
      }
    }
  });
}
