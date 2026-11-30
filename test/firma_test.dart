// El golpe de firma (lib/firma.dart): con qué se acaba cada pelea, la firma
// que pone la prensa al tercer final con la misma arma, la del mundo deducida
// del récord, la del entrenador que el pupilo aprende antes y que en la jaula
// sale de verdad más a menudo.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/firma.dart';
import 'package:mma_manager/hitos.dart';
import 'package:mma_manager/informe.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/narrativa.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 75, FightingStyle estilo = FightingStyle.striker}) => Fighter(
      name: n, nickname: '', age: 28, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 70,
    )..fightingStyle = estilo;

Manager _mgr() {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
    ..fightsLeftOnContract = 3
    ..money = 100000;
  m.currentLeagueOffer = null;
  return m;
}

/// Pelea entera entre [a] y [b] con la IA en los dos lados.
FightEngine _pelea(Fighter a, Fighter b, int semilla) {
  a.resetFightStatus();
  b.resetFightStatus();
  final e = FightEngine(rng: Random(semilla));
  while (!e.isFinished) {
    e.playNextMinute(a, e.decidirTactica(a, b, esLadoA: true), b, e.decidirTactica(b, a, esLadoA: false));
  }
  return e;
}

void main() {
  test('cada frase de KO tiene su arma, y hay frases para cada arma de pie', () {
    final es = narrativaIdioma('es', 'ko');
    for (final idioma in kIdiomas) {
      expect(narrativaIdioma(idioma, 'ko').length, es.length,
          reason: 'las frases de KO van en paralelo en los tres idiomas: el arma se lee del español');
    }
    final armas = {for (final f in es) armaDeLaFrase(f)};
    for (final a in [ArmaDeFinal.cruzado, ArmaDeFinal.gancho, ArmaDeFinal.uppercut, ArmaDeFinal.patadaAlta,
      ArmaDeFinal.rodilla, ArmaDeFinal.codo]) {
      expect(armas, contains(a), reason: 'no hay ninguna frase de KO con $a');
    }
    expect(armaDeLaSumision('Mata-Leon (Rear-Naked Choke)'), ArmaDeFinal.mataleon);
    expect(armaDeLaSumision('Guillotina'), ArmaDeFinal.guillotina);
  });

  test('tres finales con la misma arma: la prensa le pone nombre', () {
    final f = _f('Uno');
    expect(apuntarFinalCon(f, ArmaDeFinal.guillotina), isNull);
    expect(apuntarFinalCon(f, ArmaDeFinal.cruzado), isNull);
    expect(apuntarFinalCon(f, ArmaDeFinal.guillotina), isNull);
    expect(firmaDe(f), isNull);
    expect(apuntarFinalCon(f, ArmaDeFinal.guillotina), ArmaDeFinal.guillotina);
    expect(firmaDe(f), ArmaDeFinal.guillotina);
    // Ya tiene la suya: otra arma no la cambia.
    for (int i = 0; i < 4; i++) {
      apuntarFinalCon(f, ArmaDeFinal.cruzado);
    }
    expect(firmaDe(f), ArmaDeFinal.guillotina);
  });

  test('la del mundo se deduce del récord y es siempre la misma', () {
    final pegador = _f('Pegador Uno')
      ..wins = 18
      ..kos = 12;
    expect(firmaDeducida(pegador), isNotNull);
    expect(firmaDeducida(pegador)!.esSumision, isFalse);
    expect(firmaDeducida(pegador), firmaDeducida(_f('Pegador Uno')
      ..wins = 18
      ..kos = 12));
    final llave = _f('Llave Dos', estilo: FightingStyle.bjj)
      ..wins = 14
      ..kos = 1
      ..subs = 9;
    expect(firmaDeducida(llave)!.esSumision, isTrue);
    expect(firmaDeducida(_f('Novato')..wins = 3..kos = 3), isNull, reason: 'pocas peleas para tener arma');
    // Al jugador se le siguen los finales: no se le deduce.
    final yo = _f('Yo')
      ..wins = 20
      ..kos = 15
      ..firmaSeguida = true;
    expect(firmaDe(yo), isNull);
  });

  test('en la jaula, el arma de firma sale de verdad más a menudo', () {
    int conEsa(String? firma) {
      int n = 0;
      for (int s = 0; s < 500; s++) {
        final a = _f('A', nivel: 82, estilo: FightingStyle.striker)
          ..golpeDeFirma = firma
          ..firmaSeguida = true;
        final b = _f('B', nivel: 70);
        final e = _pelea(a, b, s);
        if (e.armaDe(a) == ArmaDeFinal.uppercut) n++;
      }
      return n;
    }

    final sin = conEsa(null);
    final con = conEsa(ArmaDeFinal.uppercut.name);
    expect(con, greaterThan(sin * 2), reason: 'uppercut: $sin finales sin firma, $con con ella');
  });

  test('el motor apunta el arma de cada final, y solo del ganador', () {
    int finales = 0, conArma = 0;
    for (int s = 0; s < 300; s++) {
      final a = _f('A', nivel: 80);
      final b = _f('B', nivel: 68, estilo: FightingStyle.bjj);
      final e = _pelea(a, b, s);
      final bool porKoOSub = e.winMethod == 'KO' || e.winMethod == 'SUB';
      if (porKoOSub && !e.detalleFinal.contains('Médica')) {
        finales++;
        final Fighter ganador = identical(e.fightWinner, a) ? a : b;
        final Fighter perdedor = identical(ganador, a) ? b : a;
        if (e.armaDe(ganador) != null) conArma++;
        expect(e.armaDe(perdedor), isNull);
      }
    }
    expect(finales, greaterThan(20));
    expect(conArma / finales, greaterThan(0.85), reason: '$conArma de $finales finales con arma');
  });

  test('la carrera: aviso, noticia, hito y el rival lo tiene en el informe', () {
    final m = _mgr();
    expect(m.apuntarFinal(ArmaDeFinal.patadaAlta), isNull);
    expect(m.apuntarFinal(ArmaDeFinal.patadaAlta), isNull);
    final int repAntes = m.bonusReputation;
    final String? aviso = m.apuntarFinal(ArmaDeFinal.patadaAlta);
    expect(aviso, contains('Patada a la cabeza'));
    expect(m.bonusReputation, repAntes + 2);
    expect(m.hitos.last.tipo, TipoHito.finalizacion);
    expect(m.socialNewsFeed.first, contains('la patada a la cabeza'));
    // Lo que verá el que pelee contra ti.
    final informe = informeDe(m.currentFighter, _f('Otro'));
    expect(informe.datos.map((d) => d.texto).join(' '), contains('la patada a la cabeza'));
  });

  test('el pupilo aprende antes la firma de su entrenador', () {
    final m = _mgr();
    m.currentFighter
      ..wins = 20
      ..kos = 14
      ..golpeDeFirma = ArmaDeFinal.gancho.name
      ..firmaSeguida = true;
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(3)).first);
    expect(m.entrenador!.firma, ArmaDeFinal.gancho.name);
    m.currentFighter
      ..golpeDeFirma = null
      ..firmaSeguida = true
      ..finalesPorArma.clear();
    expect(m.apuntarFinal(ArmaDeFinal.gancho), isNull);
    expect(m.apuntarFinal(ArmaDeFinal.gancho), isNotNull, reason: 'con la del entrenador bastan dos');
  });

  test('se guarda y se carga', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr();
    m.apuntarFinal(ArmaDeFinal.kimura);
    m.apuntarFinal(ArmaDeFinal.kimura);
    m.apuntarFinal(ArmaDeFinal.kimura);
    m.apuntarFinal(ArmaDeFinal.cruzado);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.currentFighter.golpeDeFirma, ArmaDeFinal.kimura.name);
    expect(c.currentFighter.finalesPorArma, {'kimura': 3, 'cruzado': 1});
    expect(c.currentFighter.firmaSeguida, isTrue);
  });
}
