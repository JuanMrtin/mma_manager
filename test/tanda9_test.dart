// Novena tanda: la vida fuera de la jaula (lib/vida.dart) y la entrevista en
// la jaula (lib/entrevista.dart).
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/entrevista.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/mensajes.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/vida.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 75}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    );

Manager _pro({String liga = 'AFL'}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == liga)
    ..fightsLeftOnContract = 5
    ..money = 100000;
  m.currentLeagueOffer = null;
  m.advanceWeek();
  m.pendingEvent = null;
  return m;
}

void main() {
  group('la vida fuera de la jaula', () {
    // Aviso del jugador: "pone que vivo junto con Javier? Solo con mujeres:
    // solo puedes echarte novia".
    test('la pareja es siempre una novia, también en las partidas de antes', () {
      const chicos = {'Daniel', 'Javier', 'Álvaro', 'Marcos', 'Rubén', 'Adrián', 'Iván', 'Sergio'};
      final rng = Random(1);
      for (int i = 0; i < 500; i++) {
        expect(chicos.contains(nombreDePareja(rng)), isFalse);
      }
      final vieja = Vida.fromJson({'e': EstadoSentimental.pareja.index, 'p': 'Javier'});
      expect(vieja.pareja, isNot('Javier'));
      expect(chicos.contains(vieja.pareja), isFalse);
      expect(Vida.fromJson({'e': EstadoSentimental.pareja.index, 'p': 'Laura'}).pareja, 'Laura');
    });

    test('las etapas: conocer, vivir juntos, la boda y un bebé', () {
      final m = _pro();
      m.vida.meses = 10;
      final conocer = m.siguienteEtapaDeLaVida()!;
      expect(conocer.title, 'Conoces a alguien');
      conocer.onOptionA(m);
      expect(m.vida.estado, EstadoSentimental.saliendo);
      expect(m.vida.pareja, isNotEmpty);
      expect(m.mensajes.first.de, m.vida.pareja);

      expect(m.siguienteEtapaDeLaVida(), isNull, reason: 'cada etapa lleva su tiempo');
      m.vida.meses = 10;
      final int dinero = m.money;
      m.siguienteEtapaDeLaVida()!.onOptionA(m);
      expect(m.vida.estado, EstadoSentimental.pareja);
      expect(m.money, dinero - 1500);

      m.vida.meses = 20;
      final boda = m.siguienteEtapaDeLaVida()!;
      expect(boda.title, 'La boda');
      boda.onOptionA(m);
      expect(m.vida.estado, EstadoSentimental.casado);
      expect(m.hitos.last.titulo, contains('Te casas'));

      m.vida.meses = 12;
      m.siguienteEtapaDeLaVida()!.onOptionA(m);
      expect(m.vida.bebeEnCamino, 8);
    });

    test('si la carrera aprieta, primero la casa', () {
      final m = _pro();
      m.vida
        ..estado = EstadoSentimental.pareja
        ..pareja = 'Laura'
        ..tension = 80;
      final crisis = m.siguienteEtapaDeLaVida()!;
      expect(crisis.title, contains('casi no te ve'));
      m.fatigue = 60;
      crisis.onOptionA(m);
      expect(m.vida.tension, lessThan(80));
      expect(m.fatigue, lessThan(60));
      expect(tensionDelMes(enCampamento: true, fatiga: 70), greaterThan(tensionDelMes(enCampamento: false, fatiga: 0)));
    });

    test('el hijo que nace la semana de la pelea: pelear con la cabeza en casa o aplazar', () {
      /// Lleva el mes hasta que nace, con la pelea a dos semanas del cambio de mes.
      Manager casiPadre() {
        final m = _pro();
        m.vida
          ..estado = EstadoSentimental.casado
          ..pareja = 'Marta'
          ..bebeEnCamino = 1;
        m.week = 15;
        final int mes = m.month == 12 ? 1 : m.month + 1;
        final int ano = m.month == 12 ? m.year + 1 : m.year;
        m.scheduledFight = ScheduledFight(_f('Rival'), 3, mes, ano, 1000);
        m.pendingEvent = null;
        m.advanceWeek();
        return m;
      }

      final m = casiPadre();
      expect(m.vida.bebeEnCamino, 0);
      expect(m.pendingEvent?.title, 'Nace tu hijo la semana de la pelea');
      final double antes = m.castigoFormaJugador;
      m.pendingEvent!.onOptionA(m);
      expect(m.vida.hijos, 1);
      expect(m.cabezaEnCasa, isTrue);
      expect(m.castigoFormaJugador, greaterThan(antes));
      expect(m.hitos.last.titulo, 'Nace tu primer hijo');

      final m2 = casiPadre();
      final int sat = m2.promoterSatisfaction;
      final int semana = m2.scheduledFight!.targetWeek;
      m2.pendingEvent!.onOptionB(m2);
      expect(m2.vida.hijos, 1);
      expect(m2.scheduledFight!.targetWeek, semana + 3, reason: 'aplazada tres semanas');
      expect(m2.promoterSatisfaction, lessThan(sat));
      expect(costeDeLaBoda(1000000), 40000);
      expect(costeDeLaBoda(0), 4000);
    });

    test('tu pareja te escribe tras la pelea', () {
      final m = _pro();
      m.vida
        ..estado = EstadoSentimental.pareja
        ..pareja = 'Irene';
      m.calificarPelea(resultado: 'W', metodo: 'DEC', asalto: 3, maxAsaltos: 3, rival: 'X');
      expect(m.mensajes.map((x) => x.de), contains('Irene'));
      expect(mensajeDePareja(Random(1), gano: false, ko: true, hijos: 0), isNotEmpty);
    });
  });

  group('la entrevista en la jaula', () {
    test('pedir al que está justo por encima; a veces la promotora escucha', () {
      final m = _pro();
      final ranking = m.getLeagueRanking(m.currentLeague!).where((f) => f.rank >= 1 && f.rank <= 15).toList();
      expect(ranking, isNotEmpty);
      m.currentFighter.rank = 9;
      final Fighter? r = m.rivalParaPedir();
      expect(r, isNotNull);
      expect(r!.rank, lessThan(9));
      expect(r.rank, greaterThanOrEqualTo(5));
      final int tiron = m.tiron;
      expect(m.responderEntrevista(OpcionEntrevista.pedirRival), contains(r.name));
      expect(m.rivalPedido, r.name);
      expect(m.tiron, tiron + tironDeEntrevista(OpcionEntrevista.pedirRival));
      expect(m.mensajes.first.de, r.name, reason: 'el aludido contesta');
      m.currentFighter.rank = 2;
      expect(m.rivalParaPedir()?.rank, 0, reason: 'de los tres primeros, se pide al campeón');
    });

    test('la promotora: el rival pedido sale en la oferta muchas veces', () {
      int dado = 0;
      for (int i = 0; i < 6; i++) {
        final m = _pro();
        m.currentFighter.rank = 9;
        final String? pedido = m.rivalParaPedir()?.name;
        m.responderEntrevista(OpcionEntrevista.pedirRival);
        for (int j = 0; j < 400 && m.currentOffer == null; j++) {
          m.pendingEvent = null;
          m.advanceWeek();
        }
        expect(m.rivalPedido, isNull, reason: 'pedirlo vale para la siguiente oferta');
        if (m.currentOffer?.opponent.name == pedido) dado++;
      }
      expect(dado, greaterThan(0));
    });

    test('calentar al público: más tirón, pero el siguiente rival llega con ganas', () {
      final m = _pro();
      final int seguidores = m.currentFighter.socialMediaFollowers;
      m.responderEntrevista(OpcionEntrevista.provocar);
      expect(m.rivalMotivado, isTrue);
      expect(m.castigoFormaRival, lessThan(0), reason: 'castigo negativo es premio para el rival');
      expect(m.currentFighter.socialMediaFollowers, greaterThan(seguidores));
      m.calificarPelea(resultado: 'W', metodo: 'DEC', asalto: 3, maxAsaltos: 3, rival: 'X');
      expect(m.rivalMotivado, isFalse, reason: 'vale para una pelea');
    });

    test('agradecer se lo dedica a los suyos', () {
      final m = _pro();
      m.vida
        ..estado = EstadoSentimental.casado
        ..pareja = 'Lucía';
      expect(m.responderEntrevista(OpcionEntrevista.agradecer), contains('Lucía'));
      m.vida.hijos = 2;
      expect(m.responderEntrevista(OpcionEntrevista.agradecer), contains('hijos'));
      expect(kMama, isNotEmpty);
    });
  });

  test('la vida y lo pedido se guardan', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final m = _pro();
    m.vida
      ..estado = EstadoSentimental.casado
      ..pareja = 'Elena'
      ..hijos = 2
      ..tension = 33
      ..bebeEnCamino = 4;
    m.rivalPedido = 'Alguien';
    m.rivalMotivado = true;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.vida.estado, EstadoSentimental.casado);
    expect(c.vida.pareja, 'Elena');
    expect(c.vida.hijos, 2);
    expect(c.vida.tension, 33);
    expect(c.vida.bebeEnCamino, 4);
    expect(c.rivalPedido, 'Alguien');
    expect(c.rivalMotivado, isTrue);
  });
}
