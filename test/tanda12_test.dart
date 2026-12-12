// Duodécima tanda: retirar a una leyenda, peleador del mes, galas benéficas
// y seminarios del entrenador.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/estadisticas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/hitos.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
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

void main() {
  test('un veterano con nombre puede retirarse tras perder contigo', () {
    int retirados = 0;
    for (int i = 0; i < 12 && retirados == 0; i++) {
      final m = _pro();
      final Fighter viejo = m.mundo.firstWhere((f) => f.rank != 0 && f.age < 30)
        ..age = 39
        ..wins = 22
        ..losses = 10;
      m.calificarPelea(resultado: 'W', metodo: 'KO/TKO', asalto: 1, maxAsaltos: 3, rival: viejo.name);
      if (m.delMundo(viejo.name) == null) {
        retirados++;
        expect(m.leyendasRetiradas.first.nombre, viejo.name);
        expect(m.hitos.any((h) => h.titulo == 'Retiras a una leyenda'), isTrue);
        expect(m.unlockedAchievements, contains('legend_retirer'));
      }
    }
    expect(retirados, 1, reason: 'con un 50% por intento, en doce sale seguro');
  });

  test('a un joven o a un campeón no se le retira así', () {
    final m = _pro();
    final Fighter joven = m.mundo.firstWhere((f) => f.age <= 28 && f.rank != 0);
    for (int i = 0; i < 20; i++) {
      m.calificarPelea(resultado: 'W', metodo: 'KO/TKO', asalto: 1, maxAsaltos: 3, rival: joven.name);
      m.pendingEvent = null;
    }
    expect(m.delMundo(joven.name), isNotNull);
  });

  test('peleador del mes: una nota alta, una vez al mes', () {
    final m = _pro();
    final int tiron = m.tiron;
    const dominio = EstadisticasPelea(
        golpes: 30, golpesLanzados: 50, derribos: 1, derribosIntentados: 1, caidas: 0, sumisiones: 0,
        controlSeg: 60, golpesRival: 3, golpesLanzadosRival: 20, derribosRival: 0, derribosIntentadosRival: 0,
        caidasRival: 1, sumisionesRival: 0, controlSegRival: 0);
    m.calificarPelea(resultado: 'W', metodo: 'KO/TKO', asalto: 1, maxAsaltos: 3, rival: 'X', stats: dominio);
    expect(m.ultimoPeleadorDelMes, m.year * 12 + m.month);
    expect(m.tiron, greaterThan(tiron));
    expect(m.socialNewsFeed.any((n) => n.contains('peleador del mes')), isTrue);
    final int rep = m.bonusReputation;
    m.pendingEvent = null;
    m.calificarPelea(resultado: 'W', metodo: 'KO/TKO', asalto: 1, maxAsaltos: 3, rival: 'Y', stats: dominio);
    expect(m.bonusReputation, rep, reason: 'uno al mes');
  });

  test('la gala benéfica: público y moral, a cambio de cansancio', () {
    final m = _pro();
    m.pendingEvent = m.galaBenefica();
    expect(m.pendingEvent?.title, 'Una gala benéfica');
    final int tiron = m.tiron;
    final double fatiga = m.fatigue;
    m.pendingEvent!.onOptionA(m);
    expect(m.tiron, tiron + 3);
    expect(m.fatigue, greaterThan(fatiga));
    expect(m.hitos.last.titulo, 'Gala benéfica');
  });

  test('los seminarios del entrenador: uno al mes, cobra según su nombre', () {
    final m = _pro();
    expect(m.puedeDarSeminario, isFalse, reason: 'peleando no hay seminarios');
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(2)).first);
    final int pagoNovato = m.pagoDelSeminario;
    final int dinero = m.money;
    expect(m.darSeminario(), contains('Seminario'));
    expect(m.money, dinero + pagoNovato);
    expect(m.puedeDarSeminario, isFalse);
    expect(m.darSeminario(), contains('Ya diste'));
    m.entrenador!.campeones.add('Alguien');
    expect(m.pagoDelSeminario, greaterThan(pagoNovato));
    final int exp = m.entrenador!.experiencia;
    m.entrenador!.seminarios += 3;
    expect(m.entrenador!.experiencia, exp + 1);
  });

  test('se guardan', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final m = _pro();
    m.ultimoPeleadorDelMes = 99;
    m.ultimoSeminario = 77;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.ultimoPeleadorDelMes, 99);
    expect(c.ultimoSeminario, 77);
    expect(TipoHito.otro, isNotNull);
  });
}
