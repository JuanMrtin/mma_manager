// Dónde vives (lib/base.dart): mudarse cuesta y cansa, cada sitio tiene sus
// impuestos y su coste de vida, se entrena mejor lo de allí, el jet lag sale
// de donde vives, la pareja lo nota, el público de allí te adopta al año y,
// entrenando, no todo el establo se muda.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/base.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/sede.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

Manager _mgr() {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..fightsLeftOnContract = 3
    ..money = 100000
    ..paisDelJugador = 'España';
  m.currentLeagueOffer = null;
  return m;
}

BaseDeOperaciones _b(String id) => kBases.firstWhere((b) => b.id == id);

void main() {
  test('en casa, nada cambia: ni impuestos ni coste', () {
    final m = _mgr();
    expect(m.vivesFuera, isFalse);
    expect(m.diferenciaFiscal, 0);
    expect(m.impuestosDeLaBase(50000), isNull);
  });

  test('mudarse: cuesta, cansa y la pareja lo nota', () {
    final m = _mgr()
      ..fatigue = 0;
    m.vida
      ..pareja = 'Laura'
      ..tension = 10;
    final int dinero = m.money;
    final String texto = m.mudarseA(_b('dubai'));
    expect(texto, contains('Dubái'));
    expect(m.money, dinero - costeDeMudanza(_b('dubai')));
    expect(m.fatigue, greaterThan(0));
    if (m.vida.conPareja) expect(m.vida.tension, greaterThan(10));
    expect(m.vivesFuera, isTrue);
    expect(m.mudarseA(_b('dubai')), contains('Ya vives'));
  });

  test('los impuestos: en Dubái te ahorras, en Londres pagas más', () {
    final m = _mgr()..mudarseA(_b('dubai'));
    final int antes = m.money;
    expect(m.impuestosDeLaBase(100000), contains('ahorras'));
    expect(m.money, antes + 35000);
    m.mudarseA(_b('londres'));
    final int antes2 = m.money;
    expect(m.impuestosDeLaBase(100000), contains('más'));
    expect(m.money, antes2 - 5000);
  });

  test('con una pelea firmada no se muda nadie', () {
    final m = _mgr();
    final Fighter rival = m.mundo.firstWhere((f) => f.leagueTag == 'UFA');
    m.scheduledFight = ScheduledFight(rival, m.week + 4, m.month, m.year, 50000);
    expect(m.puedesMudarte, isFalse);
    expect(m.mudarseA(_b('phuket')), contains('pelea firmada'));
    expect(m.vivesFuera, isFalse);
  });

  test('el jet lag sale de donde vives', () {
    final m = _mgr();
    const Sede vegas = Sede('Las Vegas', 'EE.UU.', -8);
    final int desdeCasa = horasDeDiferencia(vegas, m.paisDeBase);
    expect(desdeCasa, greaterThan(6));
    m.mudarseA(_b('lasvegas'));
    expect(horasDeDiferencia(vegas, m.paisDeBase), lessThan(desdeCasa - 3));
  });

  test('allí se entrena mejor lo suyo', () {
    int mejoras(String? base) {
      int n = 0;
      for (int s = 0; s < 40; s++) {
        final m = _mgr();
        if (base != null) {
          m.mudarseA(_b(base));
        }
        m.fatigue = 0;
        m.currentFighter
          ..initSubSkills()
          ..potentialCap = 95;
        final int antes = m.currentFighter.subSkills[kJab]!;
        for (int i = 0; i < 20; i++) {
          m.debugProbarMejora(kJab, Random(s * 100 + i));
        }
        n += m.currentFighter.subSkills[kJab]! - antes;
      }
      return n;
    }

    expect(mejoras('phuket'), greaterThan(mejoras(null)));
  });

  test('al año, el público de allí te adopta; el de casa te va olvidando', () {
    final m = _mgr()..mudarseA(_b('lasvegas'));
    final int tiron = m.tiron;
    for (int i = 0; i < kMesesParaAdoptarte; i++) {
      m.debugMesEnLaBase();
    }
    expect(m.teHanAdoptado, isTrue);
    expect(m.tiron, lessThan(tiron));
  });

  test('entrenando, no todo el establo se muda', () {
    final m = _mgr();
    m.currentFighter
      ..wins = 18
      ..losses = 4;
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(5)).first);
    m.advanceWeek();
    m.pendingEvent = null;
    m.money = 200000;
    final int antes = m.companeros.length;
    m.mudarseA(_b('rio'));
    if (antes > 0) expect(m.companeros.length, lessThan(antes));
  });

  test('se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr()..mudarseA(_b('majachkala'));
    m.mesesEnLaBase = 5;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.ciudadBase, 'majachkala');
    expect(c.mesesEnLaBase, 5);
  });
}
