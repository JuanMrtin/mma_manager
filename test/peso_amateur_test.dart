// Avisos del jugador (diciembre de 2026): "cuando estoy en el IMAF, si no doy
// el peso se cancela la pelea y me ofrecen otra más adelante; eso está mal, es
// un torneo: si te lesionas o no das el peso, fuera y a profesional"; "en
// amateur cuesta mucho dar el peso y muchas veces te vas al hospital: lo suyo
// es que en amateur suelas dar el peso"; y "dejar seleccionar la altura, y que
// según la altura cueste más dar el peso".
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/peso.dart' show DecisionDePeso;
import 'package:mma_manager/realismo.dart';
import 'package:mma_manager/save_game.dart';

const _lw = 'Lightweight (155 lbs)';

Fighter _yo({int? estatura}) => Fighter(
      name: 'Yo', nickname: '', age: 21, weightClass: _lw,
      striking: 50, grappling: 50, submissions: 50, takedownDefense: 50,
      power: 50, cardio: 50, chin: 50, discipline: 60,
      injuryProneness: 70, fightIq: 50, charisma: 50,
    )..estaturaCm = estatura;

/// Un amateur en el Mundial, con la pelea de hoy y [peso] kilos encima.
Manager _enElImaf(double peso, {bool pro = false}) {
  final m = Manager(name: 'P', currentFighter: _yo())..initGlobalFighters(generateDatabase());
  _preparar(m, peso, pro: pro);
  return m;
}

void _preparar(Manager m, double peso, {bool pro = false}) {
  m.clearWeightCutEffects();
  m.currentFighter
    ..weightClass = _lw
    ..currentWeightKg = peso
    ..masaMagraKg = 64
    ..techoMagraKg = 72
    ..cortesExtremos = 0
    ..morale = 70;
  m
    ..fatigue = 0
    ..injuredWeeks = 0
    ..fallosDePeso = 0
    // Cada prueba es un corte suelto: sin el desgaste de los anteriores.
    ..cargaDePeso = 0
    ..isProfessional = pro
    ..currentLeagueOffer = null
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == (pro ? 'AFL' : 'IMAF'));
  if (pro) {
    m
      ..fightsLeftOnContract = 5
      ..contractSize = 5;
  }
  final rival = m.mundo.firstWhere((f) => f.weightClass == _lw);
  m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, pro ? 1000 : 0);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('en el IMAF, no dar el peso te deja fuera del torneo y pasas a profesional', () {
    final m = _enElImaf(78);
    final String r = m.attemptWeightCut(2); // no cortar
    expect(r, contains('FUERA DEL TORNEO'));
    expect(m.scheduledFight, isNull, reason: 'no hay pelea');
    expect(m.isProfessional, isTrue);
    expect(m.currentLeagueOffer?.league.acronym, 'AFL', reason: 'el primer contrato profesional');
    expect(m.currentOffer, isNull, reason: 'no hay otra fecha del torneo');
    expect(m.activePursePenalty, 0, reason: 'en amateur no hay bolsa ni multa');
  });

  test('en el IMAF, el hospital también te deja fuera y pasas a profesional', () {
    final m = _enElImaf(84);
    String r = '';
    for (int i = 0; i < 400 && !r.startsWith('AL HOSPITAL'); i++) {
      _preparar(m, 84);
      r = m.attemptWeightCut(1);
    }
    expect(r, startsWith('AL HOSPITAL'));
    expect(r, contains('FUERA DEL TORNEO'));
    expect(m.isProfessional, isTrue);
    expect(m.scheduledFight, isNull);
    expect(m.currentLeagueOffer?.league.acronym, 'AFL');
  });

  test('en el IMAF, pasarse por poco deja reintentar o quedarse fuera, sin multa', () {
    final m = _enElImaf(78);
    for (int i = 0; i < 400; i++) {
      _preparar(m, 78);
      m.attemptWeightCut(0);
      if (m.pesaje?.pendiente == DecisionDePeso.reintentar) break;
    }
    expect(m.pesaje?.pendiente, DecisionDePeso.reintentar);
    expect(m.pesaje!.texto, contains('fuera del torneo'));
    final String r = m.aceptarMulta();
    expect(r, contains('FUERA DEL TORNEO'));
    expect(m.isProfessional, isTrue);
  });

  test('un amateur con un corte normal casi siempre da el peso, y sin hospital', () {
    int dan(bool pro) {
      int n = 0, hospital = 0;
      final m = _enElImaf(76.4, pro: pro);
      for (int i = 0; i < 300; i++) {
        _preparar(m, 76.4, pro: pro); // un 7,5% de agua: el corte típico del torneo
        final r = m.attemptWeightCut(0);
        if (r.startsWith('AL HOSPITAL')) hospital++;
        if (m.pesaje != null && m.pesaje!.sobra <= 0) n++;
      }
      expect(hospital, lessThan(3));
      return n;
    }

    final int amateur = dan(false), pro = dan(true);
    expect(amateur, greaterThan(282), reason: 'más de un 94%: $amateur de 300');
    expect(amateur, greaterThan(pro), reason: 'el equipo nacional ayuda: $amateur frente a $pro');
  });

  test('la estatura elegida manda: más alto, más músculo y más que cortar', () async {
    final int media = estaturaMediaDe(_lw);
    double magra(int estatura) {
      double total = 0;
      for (int i = 0; i < 20; i++) {
        final m = Manager(name: 'P', currentFighter: _yo(estatura: estatura));
        total += m.masaMagra;
      }
      return total / 20;
    }

    // Hasta kEstaturaExtrema de la media de su peso, y con un efecto acotado
    // (diciembre de 2026: que nadie elija una estatura con la que no da el peso).
    final double alto = magra(media + kEstaturaExtrema), normal = magra(media), bajo = magra(media - kEstaturaExtrema);
    expect(alto, greaterThan(normal * 1.02));
    expect(bajo, lessThan(normal * 0.98));
    expect(estaturaDe(_yo(estatura: media + kEstaturaExtrema)), media + kEstaturaExtrema);
    expect(envergaduraDe(_yo(estatura: media + kEstaturaExtrema)), greaterThan(media + 3));

    final int alta = media + kEstaturaExtrema;
    final m = Manager(name: 'P', currentFighter: _yo(estatura: alta))..initGlobalFighters(generateDatabase());
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.currentFighter.estaturaCm, alta);
    expect(estaturaDe(c.currentFighter), alta);
  });
}
