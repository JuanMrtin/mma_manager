// Huevos de Pascua (noviembre de 2026). El jugador pidió "bastantes",
// empezando por el apodo "The Great"; se le propusieron veintiuno y los quiso
// todos. Lo que hace cada uno, en lib/huevos.dart.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/huevos.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/premios.dart';
import 'package:mma_manager/random_events.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _lw = 'Lightweight (155 lbs)';

Fighter _f(String apodo, {String nombre = 'Yo Mismo', int stat = 50}) => Fighter(
      name: nombre, nickname: apodo, age: 21, weightClass: _lw,
      striking: stat, grappling: stat, submissions: stat, takedownDefense: stat, power: stat, cardio: stat,
      chin: stat, discipline: 60, injuryProneness: 60, fightIq: stat, charisma: 50,
    );

League _liga(String siglas) => availableLeagues.firstWhere((l) => l.acronym == siglas);

final List<Fighter> _base = generateDatabase();

/// Un profesional con contrato en [liga] y un rival de su liga.
(Manager, Fighter) _pro({String apodo = '', String liga = 'AFL'}) {
  final yo = _f(apodo, stat: 70);
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(_base.map((f) => f).toList())
    ..isProfessional = true
    ..currentLeagueOffer = null
    ..currentLeague = _liga(liga)
    ..fightsLeftOnContract = 3
    ..contractSize = 3
    ..currentContractPurse = 1000;
  final rival = m.mundo.firstWhere((f) => f.weightClass == _lw && f.leagueTag == liga && f.rank > 0);
  return (m, rival);
}

FightRecord _registro(String rival, String resultado, {String liga = '', bool titulo = false}) =>
    FightRecord(
        opponentName: rival, result: resultado, method: 'DEC', round: 3, leagueName: liga, porTitulo: titulo);

void _pelea(Manager m, Fighter rival,
    {bool gana = true, String metodo = 'KO', int asalto = 1, int segundo = 0, bool bocina = false}) {
  m.resolveProfessionalFight(
    opponent: rival,
    playerWon: gana,
    isDraw: false,
    winMethod: metodo,
    round: asalto,
    finalPurse: 1000,
    originalContractSize: 3,
    segundoFinal: segundo,
    sobreLaBocina: bocina,
  );
}

bool _noticia(Manager m, String trozo) => m.socialNewsFeed.any((n) => n.contains(trozo));

/// La semana de pelea con [peso] kilos encima (67 de músculo).
void _semanaDePelea(Manager m, double peso, Fighter rival) {
  m.currentFighter
    ..currentWeightKg = peso
    ..masaMagraKg = 67
    ..techoMagraKg = 75;
  m
    ..fallosDePeso = 0 // que no lo suban de categoría
    ..injuredWeeks = 0
    ..scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 1400);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('los apodos y el nombre', () {
    test('con el apodo "The Great" la carrera sale siempre generacional', () {
      for (final apodo in ['The Great', 'the great', '  THE GREAT ', '"The Great"']) {
        for (int i = 0; i < 20; i++) {
          expect((_f(apodo)..rollCareerPotential()).talentGrade, 'GENERACIONAL', reason: apodo);
        }
      }
    });

    test('se reconocen sin mayúsculas, comillas ni artículo', () {
      expect(apodoEspecial('El Matador'), Apodo.matador);
      expect(apodoEspecial('matador'), Apodo.matador);
      expect(apodoEspecial('“The Notorious”'), Apodo.notorious);
      expect(apodoEspecial('ROCKY'), Apodo.rocky);
      expect(apodoEspecial('Iceman'), Apodo.iceman);
      expect(apodoEspecial('El Martillo'), isNull);
      expect(esDeLaFamilia('Ansgar Martínez'), isTrue);
      expect(esDeLaFamilia('Juan Ansgarez'), isFalse);
      expect(esCobraKai('  cobra KAI '), isTrue);
    });

    test('El Matador pega más, y The Iceman encaja mejor', () {
      final matador = _f('El Matador')..rollCareerPotential(Random(1));
      final normal = _f('')..rollCareerPotential(Random(1));
      aplicarHuevosDeCreacion(matador);
      expect(matador.power, normal.power + 6);
      final ice = _f('The Iceman')..rollCareerPotential(Random(1));
      aplicarHuevosDeCreacion(ice);
      expect(ice.chin, normal.chin + 6);
      expect(ice.power, normal.power + 3);
    });

    test('The Notorious: carisma 99, seguidores y poca disciplina', () {
      final f = _f('The Notorious');
      final int antes = f.socialMediaFollowers;
      aplicarHuevosDeCreacion(f);
      expect(f.charisma, 99);
      // Llega con nombre: los seguidores de un profesional conocido del
      // circuito (realistas desde noviembre de 2026), no los de una estrella.
      expect(f.socialMediaFollowers, antes + 20000);
      expect(f.discipline, 45);
    });

    test('Rocky sale peor y llega más lejos', () {
      final rocky = _f('Rocky')..rollCareerPotential(Random(3));
      final normal = _f('')..rollCareerPotential(Random(3));
      aplicarHuevosDeCreacion(rocky);
      expect(rocky.striking, normal.striking - 5);
      expect(rocky.cardio, normal.cardio - 5);
      expect(rocky.potentialCap, min(97, normal.potentialCap + 6));
    });

    test('The Notorious atrae la polémica', () {
      const polemica = {'rivalProvoca', 'criticaEntrevista', 'podcast', 'diaDePrensa'};
      int cuenta(String apodo) {
        final (m, _) = _pro(apodo: apodo);
        int n = 0;
        for (int i = 0; i < 300; i++) {
          m.eventosRecientes.clear();
          buildRandomEvent(m, Random(i));
          if (polemica.contains(m.eventosRecientes.last)) n++;
        }
        return n;
      }

      expect(cuenta('The Notorious'), greaterThan(cuenta('') * 2));
    });

    test('quien se llama Ansgar cobra la mitad más en su primer contrato de la AFL', () {
      int primeraBolsa(String nombre) {
        final m = Manager(name: 'P', currentFighter: _f('', nombre: nombre))
          ..initGlobalFighters(_base.map((f) => f).toList())
          ..isProfessional = true
          ..currentLeagueOffer = null;
        m.advanceWeek();
        expect(m.currentLeagueOffer?.isFirstPro, isTrue, reason: nombre);
        return m.currentLeagueOffer!.purse;
      }

      final int normal = primeraBolsa('Juan Pérez');
      expect(primeraBolsa('Ansgar Pérez'), closeTo(normal * 1.5, 50));
    });
  });

  group('la jaula', () {
    test('el reloj de la jaula', () {
      expect(reloj(13), '0:13');
      expect(reloj(296), '4:56');
      expect(reloj(60), '1:00');
    });

    test('el motor apunta el segundo del final y lo enseña', () {
      int finales = 0;
      for (int i = 0; i < 300 && finales < 20; i++) {
        final e = FightEngine(rng: Random(i));
        final a = _f('', nombre: 'A', stat: 85)..power = 95;
        final b = _f('', nombre: 'B', stat: 45)..chin = 30;
        for (int g = 0; g < 400 && !e.isFinished; g++) {
          e.playNextMinute(a, Tactic.seekKnockout, b, Tactic.balanced);
        }
        if (e.segundoFinal == 0) continue;
        finales++;
        expect(e.segundoFinal, inInclusiveRange(5, 300));
        expect(e.matchResult, contains('(R${e.asaltoFinal}, ${reloj(e.segundoFinal)})'));
        expect(e.segundosDePelea, (e.asaltoFinal - 1) * 300 + e.segundoFinal);
      }
      expect(finales, 20);
    });

    test('The Iceman: sus KO se cantan fríos como el hielo', () {
      int vistos = 0;
      for (int i = 0; i < 300 && vistos < 3; i++) {
        final e = FightEngine(rng: Random(i));
        final a = _f('The Iceman', nombre: 'A', stat: 85)..power = 95;
        final b = _f('', nombre: 'B', stat: 45)..chin = 30;
        String ultima = '';
        for (int g = 0; g < 400 && !e.isFinished; g++) {
          ultima = e.playNextMinute(a, Tactic.seekKnockout, b, Tactic.balanced);
        }
        if (e.wonBy(a) && e.winMethod == 'KO') {
          vistos++;
          expect(ultima, contains('Frío como el hielo'));
        }
      }
      expect(vistos, 3);
    });

    test('el final relámpago y el de la bocina se llevan el bono seguro', () {
      final a = _f('', nombre: 'A');
      final e = FightEngine(rng: Random(1))
        ..isFinished = true
        ..fightWinner = a
        ..winMethod = 'KO'
        ..currentRound = 1
        ..segundoFinal = 11;
      expect(e.koRelampago, isTrue);
      expect(e.bonoDeLaNoche(a), bonoActuacion);
      e
        ..winMethod = 'SUB'
        ..maxRounds = 3
        ..currentRound = 3
        ..segundoFinal = 298;
      expect(e.sobreLaBocina, isTrue);
      expect(e.bonoDeLaNoche(a), bonoActuacion);
    });

    test('un KO en 13 segundos o menos sale en portada y da el logro secreto', () {
      var (m, rival) = _pro();
      _pelea(m, rival, segundo: 40);
      expect(m.unlockedAchievements, isNot(contains('trece_segundos')));
      (m, rival) = _pro();
      _pelea(m, rival, segundo: 9);
      expect(m.unlockedAchievements, contains('trece_segundos'));
      expect(_noticia(m, 'PORTADA'), isTrue);
      expect(_noticia(m, 'en 9 segundos'), isTrue);
      expect(_noticia(m, 'LOGRO SECRETO'), isTrue);
    });

    test('sobre la bocina', () {
      final (m, rival) = _pro();
      _pelea(m, rival, metodo: 'SUB', asalto: 3, segundo: 298, bocina: true);
      expect(m.unlockedAchievements, contains('bocina'));
    });

    test('venganza servida fría: noquear a quien te ganó', () {
      final (m, rival) = _pro();
      m.currentFighter.history.add(_registro(rival.name, 'L'));
      _pelea(m, rival, metodo: 'KO', asalto: 2, segundo: 150);
      expect(m.unlockedAchievements, contains('venganza'));
      // Ganarle a los puntos no cuenta.
      final (m2, rival2) = _pro();
      m2.currentFighter.history.add(_registro(rival2.name, 'L'));
      _pelea(m2, rival2, metodo: 'DEC', asalto: 3);
      expect(m2.unlockedAchievements, isNot(contains('venganza')));
    });

    test('10-0 y 20-0', () {
      final (m, rival) = _pro();
      m.currentFighter.wins = 9;
      _pelea(m, rival, metodo: 'DEC', asalto: 3);
      expect(m.unlockedAchievements, contains('invicto_10'));
      expect(_noticia(m, '10-0'), isTrue);
      final (m2, rival2) = _pro();
      m2.currentFighter
        ..wins = 9
        ..losses = 1;
      _pelea(m2, rival2, metodo: 'DEC', asalto: 3);
      expect(m2.unlockedAchievements, isNot(contains('invicto_10')));
      final (m3, rival3) = _pro();
      m3.currentFighter.wins = 19;
      _pelea(m3, rival3, metodo: 'DEC', asalto: 3);
      expect(m3.unlockedAchievements, contains('invicto_20'));
    });

    test('El Matador: la prensa le compara en su primera victoria', () {
      final (m, rival) = _pro(apodo: 'El Matador');
      _pelea(m, rival, metodo: 'DEC', asalto: 3);
      expect(_noticia(m, 'otro Matador'), isTrue);
    });

    test('Rocky: tras perder, la moral no baja de 50', () {
      final (m, rival) = _pro(apodo: 'Rocky');
      m.currentFighter.morale = 20;
      _pelea(m, rival, gana: false, metodo: 'KO', asalto: 1, segundo: 100);
      expect(m.currentFighter.morale, greaterThanOrEqualTo(50));
    });

    test('la quinta derrota seguida trae el montaje de entrenamiento', () {
      // Puede taparlo otro evento que salga el mismo día: se reintenta.
      for (int intento = 0; intento < 20; intento++) {
        final (m, rival) = _pro();
        for (int i = 0; i < 4; i++) {
          m.currentFighter.history.add(_registro('Otro $i', 'L'));
        }
        _pelea(m, rival, gana: false, metodo: 'DEC', asalto: 3);
        if (m.pendingEvent?.title != 'MONTAJE DE ENTRENAMIENTO') continue;
        expect(m.pendingEvent!.epico, isTrue);
        m.resolveEvent(optionA: true);
        expect(m.avancesDeMontaje, 4);
        expect(m.unlockedAchievements, contains('montaje'));
        m.advanceWeek();
        expect(m.avancesDeMontaje, 3);
        return;
      }
      fail('no salió el montaje');
    });

    test('ganar la semana de tu cumpleaños', () {
      final (m, rival) = _pro();
      m
        ..cumpleMes = m.month
        ..cumpleSemana = m.week;
      _pelea(m, rival, metodo: 'DEC', asalto: 3);
      expect(m.unlockedAchievements, contains('cumple'));
      expect(m.socialFeed.any((p) => p.isPlayer && p.content.contains('cumpleaños')), isTrue);
    });

    test('la triple corona: AFL, WOW y UFA', () {
      final (m, rival) = _pro(liga: 'UFA');
      m.currentFighter.history
        ..add(_registro('Uno', 'W', liga: _liga('AFL').name, titulo: true))
        ..add(_registro('Dos', 'W', liga: _liga('WOW').name, titulo: true));
      _pelea(m, rival, metodo: 'DEC', asalto: 3);
      expect(m.unlockedAchievements, isNot(contains('triple_corona')), reason: 'aún sin el de la UFA');
      m.currentFighter.history.add(_registro('Tres', 'W', liga: _liga('UFA').name, titulo: true));
      _pelea(m, m.mundo.firstWhere((f) => f.weightClass == _lw && f.leagueTag == 'UFA' && f.rank > 3),
          metodo: 'DEC', asalto: 3);
      expect(m.unlockedAchievements, contains('triple_corona'));
      expect(_noticia(m, 'TRIPLE CORONA'), isTrue);
    });

    test('lo del vestuario se va sumando', () {
      final (m, rival) = _pro();
      m.resolveProfessionalFight(
        opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC', round: 3, finalPurse: 1000,
        originalContractSize: 3, golpesDados: 120, golpesRecibidos: 80, segundosDePelea: 900,
      );
      expect(m.golpesDados, 120);
      expect(m.golpesRecibidos, 80);
      expect(m.segundosEnLaJaula, 900);
    });
  });

  group('el calendario', () {
    test('el 1 de abril y el 28 de diciembre, inocentadas', () {
      final m = Manager(name: 'P', currentFighter: _f(''))..initGlobalFighters(_base.map((f) => f).toList());
      m
        ..month = 3
        ..week = 15;
      m.advanceWeek();
      expect(m.month, 4);
      expect(m.socialNewsFeed.where((n) => n.contains('Feliz 1 de abril')).length, 2);
      m
        ..month = 12
        ..week = 13;
      m.advanceWeek();
      expect(m.socialNewsFeed.where((n) => n.contains('Inocente, inocente')).length, 2);
    });

    test('en Nochebuena, el turrón', () {
      final m = Manager(name: 'P', currentFighter: _f(''))..initGlobalFighters(_base.map((f) => f).toList());
      m
        ..month = 12
        ..week = 11;
      final double antes = m.pesoNatural;
      m.advanceWeek();
      expect(m.pendingEvent?.title, 'TURRÓN EN LA MESA');
      m.resolveEvent(optionA: true);
      expect(m.pesoNatural, greaterThan(antes + 0.8));
      // Una vez al año.
      m.advanceWeek();
      expect(m.pendingEvent?.title, isNot('TURRÓN EN LA MESA'));
    });

    test('el cumpleaños se celebra, y se ve en la ficha', () {
      final m = Manager(name: 'P', currentFighter: _f(''))..initGlobalFighters(_base.map((f) => f).toList());
      expect(m.cumpleMes, inInclusiveRange(1, 12));
      expect(m.cumpleSemana, inInclusiveRange(1, 15));
      m
        ..cumpleMes = 5
        ..cumpleSemana = 7
        ..month = 5
        ..week = 6;
      expect(m.cumpleanos, '14 de mayo');
      m.advanceWeek();
      expect(_noticia(m, 'Feliz cumpleaños'), isTrue);
    });
  });

  group('la carrera', () {
    test('tres pesos fallados: El Panadero', () {
      final (m, rival) = _pro();
      for (int i = 0; i < 3; i++) {
        _semanaDePelea(m, 90, rival);
        m.attemptWeightCut(2); // no dar el peso a propósito también es fallarlo
        if (i < 2) expect(_noticia(m, 'El Panadero'), isFalse);
      }
      expect(m.pesosFalladosCarrera, 3);
      expect(_noticia(m, 'El Panadero'), isTrue);
      expect(_noticia(m, 'báscula de regalo'), isTrue);
      expect(m.unlockedAchievements, contains('panadero'));
    });

    test('alguna vez se da el peso al gramo', () {
      final (m, rival) = _pro();
      for (int i = 0; i < 600 && !m.unlockedAchievements.contains('al_gramo'); i++) {
        _semanaDePelea(m, 73.5, rival);
        final String t = m.attemptWeightCut(0);
        if (!t.contains('AL GRAMO')) continue;
        expect(m.pesaje!.bascula, m.pesaje!.limite + m.pesaje!.tolerancia);
        expect(t, contains('te escribe'));
      }
      expect(m.unlockedAchievements, contains('al_gramo'));
      expect(m.kilosCortados, greaterThan(0));
    });

    test('dos K.O.T.S.: el Rey de la Calle', () {
      final (m, _) = _pro();
      m.kotsTrophies = 2;
      m.checkAchievements();
      expect(m.unlockedAchievements, contains('rey_calle'));
    });

    test('retirarse campeón pasados los 40', () {
      final (m, _) = _pro(liga: 'UFA');
      m.currentFighter
        ..age = 41
        ..rank = 0;
      m.retire('Cuelga los guantes', voluntaria: true);
      final r = m.buildCareerSummary();
      expect(r.seVaCampeon, isTrue);
      expect(r.ligaDelAdios, _liga('UFA').name);
      expect(m.unlockedAchievements, contains('despedida'));
      // A los 39, no.
      final (m2, _) = _pro(liga: 'UFA');
      m2.currentFighter
        ..age = 39
        ..rank = 0;
      m2.retire('Cuelga los guantes', voluntaria: true);
      expect(m2.buildCareerSummary().seVaCampeon, isFalse);
    });

    test('los logros secretos están en la lista, marcados', () {
      final ids = Manager.achievementDefs.map((d) => d['id']).toList();
      expect(ids.toSet().length, ids.length, reason: 'sin repetidos');
      for (final d in kLogrosSecretos) {
        expect(ids, contains(d['id']));
        expect(d['secreto'], isTrue);
      }
    });

    test('lo nuevo se guarda y se carga', () async {
      final (m, _) = _pro();
      m
        ..pesosFalladosCarrera = 2
        ..avancesDeMontaje = 3
        ..cumpleMes = 7
        ..cumpleSemana = 9
        ..anoDelTurron = 2027
        ..golpesDados = 1234
        ..golpesRecibidos = 999
        ..segundosEnLaJaula = 4321
        ..kilosCortados = 12.5
        ..kmCorridos = 840.2;
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.pesosFalladosCarrera, 2);
      expect(c.avancesDeMontaje, 3);
      expect(c.cumpleMes, 7);
      expect(c.cumpleSemana, 9);
      expect(c.anoDelTurron, 2027);
      expect(c.golpesDados, 1234);
      expect(c.golpesRecibidos, 999);
      expect(c.segundosEnLaJaula, 4321);
      expect(c.kilosCortados, 12.5);
      expect(c.kmCorridos, closeTo(840.2, 0.001));
    });
  });
}
