// Décima tanda: el campamento fuera (lib/campamento.dart), el pronóstico de
// los expertos (lib/pronostico.dart), los momentos clave (lib/momentos.dart)
// y la esquina del establo.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/campamento.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/judges.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/momentos.dart';
import 'package:mma_manager/pronostico.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/vida.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 75}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    );

Manager _pro() {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
    ..fightsLeftOnContract = 5
    ..money = 50000;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  return m;
}

LadoAsalto _lado({int golpes = 10, int derribos = 0, int caidas = 0, int sumisiones = 0}) => LadoAsalto(
    dano: 0, golpes: golpes, derribos: derribos, caidas: caidas, sumisiones: sumisiones,
    control: 0, presion: 0, ultimoMinuto: 0, minutos: 0);

void main() {
  group('el campamento fuera', () {
    test('solo con pelea firmada y tiempo; cuesta, cansa y se nota en casa', () {
      final m = _pro();
      expect(m.puedeIrseDeCampamento, isFalse, reason: 'sin pelea no hay campamento');
      m.scheduledFight = ScheduledFight(_f('Rival'), m.week + 10, m.month, m.year, 1000);
      m.vida
        ..estado = EstadoSentimental.pareja
        ..pareja = 'Sara';
      expect(m.puedeIrseDeCampamento, isTrue);
      final int dinero = m.money;
      final double fatiga = m.fatigue;
      expect(m.irDeCampamento(DestinoDeCampamento.tailandia), contains('Tailandia'));
      expect(m.money, dinero - costeDelDestino(DestinoDeCampamento.tailandia));
      expect(m.fatigue, fatiga + kFatigaDelViaje);
      expect(m.vida.tension, kTensionPorIrseFuera);
      expect(m.puedeIrseDeCampamento, isFalse, reason: 'una vez por pelea');
      expect(m.irDeCampamento(DestinoDeCampamento.brasil), contains('Ya no hay tiempo'));
    });

    test('lo de allí se entrena mejor, y se acaba con la pelea', () {
      final m = _pro();
      m.scheduledFight = ScheduledFight(_f('Rival'), m.week + 10, m.month, m.year, 1000);
      m.irDeCampamento(DestinoDeCampamento.daguestan);
      expect(m.isInCamp, isTrue);
      expect(m.entrenaFueraLoSuyo(kDerribo), isTrue);
      expect(m.entrenaFueraLoSuyo(kJab), isFalse);
      m.calificarPelea(resultado: 'W', metodo: 'DEC', asalto: 3, maxAsaltos: 3, rival: 'Rival');
      expect(m.campamentoFuera, isNull);
      for (final d in DestinoDeCampamento.values) {
        expect(nombreDelDestino(d), isNotEmpty);
        expect(descripcionDelDestino(d), isNotEmpty);
      }
    });
  });

  group('los expertos', () {
    test('la misma pelea, los mismos pronósticos; el favorito se lleva la mayoría', () {
      final a = pronosticos(probYo: 0.5, semilla: 42);
      final b = pronosticos(probYo: 0.5, semilla: 42);
      expect(a.map((p) => '${p.experto}${p.conmigo}'), b.map((p) => '${p.experto}${p.conmigo}'));
      expect(a, hasLength(7));
      expect(a.every((p) => p.medio.isNotEmpty), isTrue);
      int favorito = 0, tapado = 0;
      for (int s = 0; s < 200; s++) {
        favorito += pronosticos(probYo: 0.85, semilla: s).where((p) => p.conmigo).length;
        tapado += pronosticos(probYo: 0.15, semilla: s).where((p) => p.conmigo).length;
      }
      expect(favorito, greaterThan(tapado * 3));
    });

    test('los de la oferta son los de después de firmar', () {
      final m = _pro();
      final rival = m.mundo.firstWhere((f) => f.weightClass == m.currentFighter.weightClass);
      final antes = m.pronosticosContra(rival, ano: m.year, mes: m.month, semana: 9);
      m.scheduledFight = ScheduledFight(rival, 9, m.month, m.year, 1000);
      final despues = m.pronosticosContra(rival);
      expect(antes.map((p) => p.conmigo), despues.map((p) => p.conmigo));
    });

    test('callar a los expertos da tirón', () {
      expect(titularDeLosExpertos(conmigo: 1, total: 7, gano: true), contains('Callas'));
      expect(titularDeLosExpertos(conmigo: 6, total: 7, gano: false), contains('fallan'));
      expect(titularDeLosExpertos(conmigo: 4, total: 7, gano: true), contains('acertaron 4'));
      final m = _pro();
      m.tiron = 30;
      m.calificarPelea(
          resultado: 'W', metodo: 'DEC', asalto: 3, maxAsaltos: 3, rival: 'X', expertosConmigo: 1);
      final int conCallada = m.tiron;
      final m2 = _pro();
      m2.tiron = 30;
      m2.calificarPelea(
          resultado: 'W', metodo: 'DEC', asalto: 3, maxAsaltos: 3, rival: 'X', expertosConmigo: 6);
      expect(conCallada, greaterThan(m2.tiron));
      expect(m.avisosDeTemporada.any((a) => a.contains('Callas')), isTrue);
    });
  });

  test('los momentos clave: caídas, sumisiones, palizas y el final', () {
    final asaltos = [
      ResumenAsalto(numero: 1, a: _lado(golpes: 25, caidas: 1), b: _lado(golpes: 6)),
      ResumenAsalto(numero: 2, a: _lado(golpes: 8), b: _lado(golpes: 9, sumisiones: 1, derribos: 3)),
    ];
    final ms = momentosClave(asaltos, rival: 'Pérez', comoAcabo: 'KO en el asalto 2', asaltoFinal: 2, ganaste: true);
    final textos = ms.map((m) => m.texto).toList();
    expect(textos.first, 'Tumbas a Pérez.');
    expect(textos, contains(contains('Asalto tuyo')));
    expect(textos, contains(contains('sumisión')));
    expect(textos, contains(contains('Te derriba 3 veces')));
    expect(ms.last.texto, 'KO en el asalto 2.');
    expect(ms.last.tono, 1);
    final muchos = momentosClave([for (int i = 1; i <= 5; i++) ResumenAsalto(numero: i, a: _lado(caidas: 1), b: _lado(caidas: 1))],
        rival: 'X', comoAcabo: 'Decisión', asaltoFinal: 5, ganaste: false);
    expect(muchos, hasLength(5), reason: 'como mucho cinco, con el final siempre');
    expect(muchos.last.texto, 'Decisión.');
  });

  test('la esquina del establo empuja a los tuyos en las peleas del mundo', () {
    final m = _pro();
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(2)).first);
    final Fighter suyo = m.mundo.firstWhere((f) => !m.esCompanero(f.name) && f.name != m.currentFighter.name);
    expect(m.empujeDeEsquina(suyo), 0);
    m.companeros.clear(); // el establo que trae el gimnasio puede estar lleno
    expect(m.ficharParaElEstablo(suyo), contains('entra en tu establo'));
    expect(m.empujeDeEsquina(suyo), greaterThan(0));
    m.entrenador!.victorias = 40;
    expect(m.empujeDeEsquina(suyo), greaterThan(8), reason: 'más nivel, más empuje');
  });

  test('el campamento fuera se guarda', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final m = _pro();
    m.scheduledFight = ScheduledFight(_f('Rival'), m.week + 10, m.month, m.year, 1000);
    m.irDeCampamento(DestinoDeCampamento.altura);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.campamentoFuera, DestinoDeCampamento.altura);
  });
}
