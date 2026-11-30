// Los rivales te estudian (lib/estudio.dart): ganar siempre igual te hace
// previsible y el rival llega preparado; un plan que no espera le pilla sin
// preparar; ganar de varias maneras protege.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/estudio.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/plan_de_pelea.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 28, weightClass: 'Lightweight (155 lbs)',
      striking: 75, grappling: 75, submissions: 75, takedownDefense: 75,
      power: 75, cardio: 75, chin: 75, discipline: 70,
      injuryProneness: 75, fightIq: 75, charisma: 70,
    )
      ..rank = 99
      ..firmaSeguida = true;

FightRecord _w(String metodo) =>
    FightRecord(opponentName: 'X', result: 'W', method: metodo, round: 1, leagueName: 'UFA');

void _victorias(Fighter f, List<String> metodos) => f.history.insertAll(0, [for (final m in metodos) _w(m)]);

void main() {
  test('con pocas victorias no hay nada que estudiar', () {
    final f = _f('A');
    _victorias(f, ['KO (R1 1:00)', 'KO (R1 1:00)']);
    expect(lecturaDe(f).previsibilidad, 0);
  });

  test('ganar siempre igual te hace previsible; variado, no', () {
    final igual = _f('Igual');
    _victorias(igual, List.filled(6, 'KO (R1 2:00)'));
    final variado = _f('Variado');
    _victorias(variado, ['KO (R1 2:00)', 'Sumisión por Tap (R2 1:00)', 'Decisión Unánime', 'KO (R2 1:00)',
      'Sumisión Técnica (R1 3:00)', 'Decisión Dividida']);
    final li = lecturaDe(igual);
    expect(li.teTienenEstudiado, isTrue);
    expect(li.patron, PatronDeVictoria.ko);
    expect(li.conElPatron, 6);
    expect(lecturaDe(variado).teTienenEstudiado, isFalse);
    expect(lecturaDe(variado).patron, isNull);
  });

  test('una firma y estar arriba dan más vídeo que estudiar', () {
    final a = _f('A');
    _victorias(a, ['KO (R1 2:00)', 'KO (R1 2:00)', 'KO (R1 2:00)', 'KO (R1 2:00)', 'Decisión Unánime', 'Decisión Unánime']);
    final int base = lecturaDe(a).previsibilidad;
    a.golpeDeFirma = 'cruzado';
    final int conFirma = lecturaDe(a).previsibilidad;
    a.rank = 3;
    final int arriba = lecturaDe(a).previsibilidad;
    expect(conFirma, greaterThan(base));
    expect(arriba, greaterThan(conFirma));
  });

  test('el plan que esperan cuesta; el que no esperan sorprende', () {
    final f = _f('A');
    _victorias(f, List.filled(6, 'KO (R1 2:00)'));
    final l = lecturaDe(f);
    expect(castigoPorEstudio(l, null), greaterThan(0));
    expect(castigoPorEstudio(l, PlanDePelea.barbilla), greaterThan(0), reason: 'el pegador que va a por la barbilla: lo esperan');
    expect(castigoPorEstudio(l, PlanDePelea.derribo), lessThan(0), reason: 'el pegador que lleva al suelo: sorpresa');
    expect(castigoPorEstudio(l, null), lessThanOrEqualTo(kCastigoPorEstudio));
  });

  test('en la carrera: entra en la forma de la noche y el rival lo dice al firmar', () {
    final m = Manager(name: 'P', currentFighter: _f('Yo'))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
      ..fightsLeftOnContract = 3
      ..money = 100000;
    _victorias(m.currentFighter, List.filled(6, 'Sumisión por Tap (R1 2:00)'));
    final Fighter rival = m.mundo.firstWhere((f) => f.leagueTag == 'UFA');
    final double sinPelea = m.castigoFormaJugador;
    // Firmas varias veces: casi siempre el campamento rival lo dice.
    bool loDijo = false;
    for (int i = 0; i < 6 && !loDijo; i++) {
      m.scheduledFight = null;
      m.currentOffer = FightOffer(rival, m.week + 8, m.month, m.year, 50000);
      m.acceptOffer();
      loDijo = m.socialNewsFeed.any((n) => n.contains('Sabemos lo que va a hacer'));
    }
    expect(loDijo, isTrue);
    expect(m.castigoPorElEstudio, greaterThan(0));
    expect(m.castigoFormaJugador, greaterThan(sinPelea));
    m.scheduledFight!.plan = PlanDePelea.barbilla.index;
    expect(m.castigoPorElEstudio, lessThan(0), reason: 'el de las sumisiones que sale a por la barbilla');
  });
}
