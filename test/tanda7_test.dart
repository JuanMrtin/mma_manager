// Séptima tanda, el modo entrenador más completo: el desbloqueo como carrera
// libre (AppPrefs), el entrenador que empieza de cero, la confianza según
// quién eres, el viaje de ojeo, la escuela y lo que pide el pupilo.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/entrenador.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 70, int edad = 36}) => Fighter(
      name: n, nickname: '', age: edad, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    );

/// Una carrera de entrenador libre, como la crea la pantalla.
Manager _libre({PasadoDeEntrenador pasado = PasadoDeEntrenador.veterano}) {
  final m = Manager(name: 'P', currentFighter: _f('Entrenador Libre'));
  final e = entrenadorLibre(
      nombre: 'Entrenador Libre', edad: 44, pasado: pasado, especialidad: 'lucha', ano: m.year);
  m
    ..initGlobalFighters(generateDatabase())
    ..rellenarPlantillas()
    ..ponerMundoAlDia()
    ..empezarComoEntrenadorLibre(e, pais: 'España');
  return m;
}

/// Entrenando a alguien en una liga, listo para avanzar.
Manager _entrenando() {
  final m = _libre();
  m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(2)).first);
  m
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
    ..fightsLeftOnContract = 3
    ..money = 50000;
  return m;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('el modo entrenador se desbloquea una vez y para todas las partidas', () async {
    AppPrefs.modoEntrenador = false;
    expect(await AppPrefs.desbloquearModoEntrenador(), isTrue);
    expect(await AppPrefs.desbloquearModoEntrenador(), isFalse, reason: 'el logro se enseña una sola vez');
    AppPrefs.modoEntrenador = false;
    await AppPrefs.cargar();
    expect(AppPrefs.modoEntrenador, isTrue, reason: 'queda guardado');
  });

  test('quién fuiste decide lo que sabes y cuánto se fían de ti', () {
    CarreraDeEntrenador de(PasadoDeEntrenador p, String esp) =>
        entrenadorLibre(nombre: 'X', edad: 40, pasado: p, especialidad: esp, ano: 2026);
    final campeon = de(PasadoDeEntrenador.campeon, 'golpeo');
    final regional = de(PasadoDeEntrenador.regional, 'golpeo');
    final estudioso = de(PasadoDeEntrenador.estudioso, 'cardio');
    expect(campeon.golpeo, greaterThan(regional.golpeo));
    expect(campeon.golpeo, campeon.lucha + 10, reason: 'la especialidad sube diez');
    expect(campeon.especialidad, 'Golpeo');
    expect(estudioso.especialidad, 'Preparación física');
    expect(estudioso.vision, greaterThan(campeon.vision), reason: 'lo ha visto todo en vídeo');
    expect(campeon.titulosComoPeleador, 2);
    expect(confianzaInicialCon(campeon), greaterThan(confianzaInicialCon(regional)));
    for (final p in PasadoDeEntrenador.values) {
      expect(nombreDelPasado(p), isNotEmpty);
      expect(descripcionDelPasado(p), isNotEmpty);
    }
  });

  test('la carrera libre empieza sin pupilo y con el logro del modo', () {
    final m = _libre(pasado: PasadoDeEntrenador.campeon);
    expect(m.isRetired, isTrue);
    expect(m.entrenador!.sinPupilo, isTrue);
    expect(m.paisDelJugador, 'España');
    expect(m.unlockedAchievements, contains('coach_mode'));
    final candidatos = m.candidatosAPupiloAhora(rng: Random(1));
    expect(candidatos, isNotEmpty);
    m.empezarComoEntrenador(candidatos.first);
    expect(m.isRetired, isFalse);
    expect(m.currentFighter.name, candidatos.first.name);
    expect(m.entrenador!.confianza, confianzaInicialCon(m.entrenador!));
    expect(m.socialNewsFeed.any((n) => n.contains('primer pupilo')), isTrue);
  });

  test('hacerse entrenador al acabar la carrera también da el logro', () {
    final m = Manager(name: 'P', currentFighter: _f('Yo'))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true;
    m.retire('Se retira', voluntaria: true);
    m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(4)).first);
    expect(m.unlockedAchievements, contains('coach_mode'));
  });

  test('el viaje de ojeo: cuesta, trae promesas de techo alto y espera meses', () {
    final m = _entrenando();
    final int dinero = m.money;
    expect(m.viajeDeOjeo(), contains('Vuelves'));
    expect(m.money, dinero - Manager.kCosteDelOjeo);
    final ojeadas = m.promesasOjeadas;
    expect(ojeadas, hasLength(4));
    expect(ojeadas.every((f) => f.age <= 22), isTrue);
    final int techoMedioMundo =
        m.mundo.where((f) => f.age <= 22).map((f) => f.potentialCap).reduce((a, b) => a + b) ~/
            m.mundo.where((f) => f.age <= 22).length;
    final int techoMedioOjeado = ojeadas.map((f) => f.potentialCap).reduce((a, b) => a + b) ~/ ojeadas.length;
    expect(techoMedioOjeado, greaterThan(techoMedioMundo),
        reason: 'el ojeo trae lo que mejor pinta; alguno puede ser un chasco, pero de media es mejor');
    expect(m.viajeDeOjeo(), contains('meses'));
    expect(m.mesesParaOjear, Manager.kMesesEntreOjeos);
    expect(m.ficharParaElEstablo(ojeadas.first), contains('establo'));
    expect(m.promesasOjeadas.map((f) => f.name), isNot(contains(ojeadas.first.name)));
  });

  test('la escuela: pupilos con cabeza que se retiran contigo acaban entrenando', () {
    final m = _entrenando();
    for (int i = 0; i < 12 && m.entrenador!.escuela.isEmpty; i++) {
      m.currentFighter
        ..fightIq = 95
        ..discipline = 95;
      final int exp = m.entrenador!.experiencia;
      m.retire('Se retira', voluntaria: true);
      if (m.entrenador!.escuela.isNotEmpty) {
        expect(m.entrenador!.experiencia, greaterThan(exp));
        break;
      }
      m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(i)).first);
    }
    expect(m.entrenador!.escuela, isNotEmpty);
  });

  test('lo que pide el pupilo según su carácter', () {
    final m = _entrenando();
    final f = m.currentFighter;
    f
      ..discipline = 40
      ..charisma = 60;
    final rebelde = m.peticionDelPupiloAhora()!;
    expect(rebelde.title, contains('a su manera'));
    final int conf = m.entrenador!.confianza;
    rebelde.onOptionA(m);
    expect(m.entrenador!.confianza, greaterThan(conf));
    expect(f.discipline, lessThan(40));

    f
      ..discipline = 65
      ..charisma = 90;
    final showman = m.peticionDelPupiloAhora()!;
    expect(showman.title, contains('cámaras'));
    final int seguidores = f.socialMediaFollowers;
    showman.onOptionA(m);
    expect(f.socialMediaFollowers, greaterThan(seguidores));

    f.charisma = 60;
    m.scheduledFight = null;
    m.currentOffer = null;
    final trabajador = m.peticionDelPupiloAhora()!;
    expect(trabajador.title, contains('pelear ya'));
    trabajador.onOptionA(m);
    expect(m.weeksSinceLastFight, greaterThan(21));

    f.discipline = 85;
    expect(m.peticionDelPupiloAhora()!.title, contains('planificar'));
  });

  test('el ojeo y la escuela se guardan', () async {
    final m = _entrenando();
    m.viajeDeOjeo();
    m.entrenador!.escuela.add('Discípulo');
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.ojeados, m.ojeados);
    expect(c.ultimoOjeo, m.ultimoOjeo);
    expect(c.entrenador!.escuela, ['Discípulo']);
  });
}
