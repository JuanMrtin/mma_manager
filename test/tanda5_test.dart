// Quinta tanda, para los dos modos: la puesta a punto (lib/llegada.dart), el
// libro de récords (lib/records.dart), las leyendas que visitan el gimnasio y
// el ahijado que hereda el modo entrenador (lib/mentores.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/llegada.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mentores.dart';
import 'package:mma_manager/records.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 72, int edad = 30}) => Fighter(
      name: n, nickname: '', age: edad, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    )..rank = 99;

Manager _pro({int edad = 31}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: _f('Yo', nivel: 75, edad: edad)..wins = 12)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 6
    ..money = 200000;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  return m;
}

void main() {
  group('la puesta a punto', () {
    test('por la fatiga, y la preparación física la suaviza', () {
      expect(llegadaPorFatiga(5), Llegada.fresco);
      expect(llegadaPorFatiga(20), Llegada.aPunto);
      expect(llegadaPorFatiga(40), Llegada.cargado);
      expect(llegadaPorFatiga(70), Llegada.pasado);
      expect(castigoDeLlegada(Llegada.fresco), lessThan(0), reason: 'llegar fresco es premio');
      expect(castigoDeLlegada(Llegada.pasado, preparacionFisica: true),
          castigoDeLlegada(Llegada.pasado) / 2);
      for (final l in Llegada.values) {
        expect(nombreDeLlegada(l), isNotEmpty);
        expect(consejoDeLlegada(l), isNotEmpty);
      }
    });

    test('entra en la forma de la noche', () {
      final m = _pro();
      m.fatigue = 5;
      final double fresco = m.castigoFormaJugador;
      m.fatigue = 70;
      expect(m.castigoFormaJugador, greaterThan(fresco));
      expect(m.llegadaALaPelea, Llegada.pasado);
    });

    test('llegar pasado de vueltas se paga en la jaula', () {
      int pasado = 0, fresco = 0;
      for (int i = 0; i < 600; i++) {
        for (final bool cansado in [true, false]) {
          final a = _f('A')..resetFightStatus();
          final b = _f('B')..resetFightStatus();
          final e = FightEngine(rng: Random(9000 + i))
            ..maxRounds = 3
            ..castigoFormaA = castigoDeLlegada(cansado ? Llegada.pasado : Llegada.fresco);
          while (!e.isFinished) {
            e.playNextMinute(a, Tactic.balanced, b, Tactic.balanced);
          }
          if (e.wonBy(a)) cansado ? pasado++ : fresco++;
        }
      }
      expect(fresco, greaterThan(pasado + 30));
    });
  });

  group('récords', () {
    test('el que más tiene, con un mínimo, y a igualdad lo conserva quien lo tenía', () {
      final a = _f('A')..wins = 20..kos = 9..subs = 1;
      final b = _f('B')..wins = 20..kos = 2..subs = 6;
      final c = _f('C')..wins = 3;
      final r = recordsDe([a, b, c], actual: {TipoRecord.victorias: 'B'});
      expect(r.firstWhere((x) => x.tipo == TipoRecord.victorias).quien, b);
      expect(r.firstWhere((x) => x.tipo == TipoRecord.kos).quien, a);
      expect(r.firstWhere((x) => x.tipo == TipoRecord.sumisiones).quien, b);
      expect(r.firstWhere((x) => x.tipo == TipoRecord.finalizaciones).valor, 10);
      final pocos = recordsDe([c]);
      expect(pocos.every((x) => x.quien == null), isTrue, reason: 'con tres victorias no hay récord');
    });

    test('la primera vez solo se apunta; batirlo después es noticia', () {
      final m = _pro();
      m.revisarObjetivos();
      expect(m.recordsBatidos, 0);
      final int masVictorias = m.recordsDeLiga(m.currentLeague!)
          .firstWhere((r) => r.tipo == TipoRecord.victorias)
          .valor;
      m.currentFighter.wins = masVictorias + 1;
      final int rep = m.bonusReputation;
      m.revisarObjetivos();
      expect(m.recordsBatidos, greaterThanOrEqualTo(1));
      expect(m.bonusReputation, greaterThan(rep));
      expect(m.socialNewsFeed.any((n) => n.contains('récord de AFL')), isTrue);
      expect(m.unlockedAchievements, contains('record_breaker'));
      final int batidos = m.recordsBatidos;
      m.revisarObjetivos();
      expect(m.recordsBatidos, batidos, reason: 'un récord que ya tienes no se vuelve a batir');
    });
  });

  group('leyendas', () {
    test('la especialidad sale siempre igual y el precio sube con el cinturón', () {
      expect(especialidadDeLeyenda('Nombre Uno'), especialidadDeLeyenda('Nombre Uno'));
      expect(precioDeLaClinica(fueCampeon: true, bolsaDeTuLiga: 10000),
          greaterThan(precioDeLaClinica(fueCampeon: false, bolsaDeTuLiga: 10000)));
      expect(mejoraDeLaClinica(70, 85), 2);
      expect(mejoraDeLaClinica(85, 85), 0);
    });

    test('pagar la semana sube su especialidad; entrenando, aprendes tú', () {
      final m = _pro();
      m.currentFighter.potentialCap = 95;
      final l = LeyendaRetirada('Leyenda Inventada', '30-4-0', 39, m.year - 1, 'AFL', true);
      m.leyendaDeVisita(l);
      expect(m.pendingEvent, isNotNull);
      final f = m.currentFighter..initSubSkills();
      final int antes = f.subSkills.values.fold(0, (a, b) => a + b);
      final int dinero = m.money;
      final String texto = m.pendingEvent!.onOptionA(m);
      expect(texto, contains('Leyenda Inventada'));
      expect(m.money, lessThan(dinero));
      expect(f.subSkills.values.fold(0, (a, b) => a + b), greaterThan(antes));

      m.pendingEvent = null;
      m.retire('Se retira', voluntaria: true);
      m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(3)).first);
      m.currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'AFL');
      final CarreraDeEntrenador e = m.entrenador!;
      final int vision = e.vision;
      m.leyendaDeVisita(l);
      m.pendingEvent!.onOptionA(m);
      expect(e.vision, vision + 1);
    });
  });

  group('el ahijado', () {
    test('solo un veterano apadrina, y solo a los jóvenes', () {
      expect(puedeApadrinar(_f('Joven', edad: 23)), isFalse);
      expect(puedeApadrinar(_f('Veterano', edad: 31)), isTrue);
      expect(candidatosAAhijado([_f('a', edad: 22), _f('b', edad: 29)]).map((f) => f.name), ['a']);
    });

    test('mejora contigo y, al retirarte, es el primero que quiere que le entrenes', () {
      final m = _pro();
      final Fighter chaval = m.mundo.firstWhere((f) => f.age <= 22 && f.potentialCap >= 80);
      m.companeros.add(chaval.name);
      expect(m.candidatosAAhijadoAhora.map((f) => f.name), contains(chaval.name));
      m.apadrinar(chaval);
      expect(m.ahijado, chaval.name);

      // Lo que aprende en un año contigo (doce meses, semilla fija).
      final Fighter copia = _f('Copia', nivel: 60, edad: 21)..potentialCap = 85;
      final int antes = copia.striking + copia.grappling + copia.submissions + copia.takedownDefense + copia.cardio;
      final Random r = Random(4);
      for (int mes = 0; mes < 12; mes++) {
        mejorarAhijado(copia, r);
      }
      final int despues = copia.striking + copia.grappling + copia.submissions + copia.takedownDefense + copia.cardio;
      expect(despues, greaterThan(antes + 2));
      expect(despues, lessThanOrEqualTo(antes + 12), reason: 'como mucho un punto al mes');

      m.retire('Se retira', voluntaria: true);
      final candidatos = m.candidatosAPupiloAhora(rng: Random(1));
      expect(candidatos.first.name, chaval.name);
      m.empezarComoEntrenador(candidatos.first);
      expect(m.entrenador!.confianza, kConfianzaDelAhijado);
      expect(m.ahijado, isNull, reason: 'ahora es tu pupilo');
    });

    test('cada mes se mira al ahijado: si ya no pelea, se acaba', () {
      final m = _pro();
      m.ahijado = 'Alguien Que Ya No Pelea';
      final int mes = m.month;
      for (int i = 0; i < 40 && m.month == mes; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.scheduledFight = null;
        m.injuredWeeks = 0;
        m.advanceWeek();
      }
      expect(m.month, isNot(mes));
      expect(m.ahijado, isNull);
    });
  });

  test('récords y ahijado se guardan', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final m = _pro();
    m.revisarObjetivos();
    m.ahijado = m.mundo.first.name;
    m.recordsBatidos = 2;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.ahijado, m.ahijado);
    expect(c.recordsBatidos, 2);
    expect(c.poseedoresDeRecords, m.poseedoresDeRecords);
  });
}
