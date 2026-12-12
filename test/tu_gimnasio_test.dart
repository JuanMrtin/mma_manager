// Tu gimnasio propio atrae gente (lib/tu_gimnasio.dart): mejor local y más
// nombre, mejores compañeros, más sparrings gratis y de más calidad.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/tu_gimnasio.dart';
import 'package:mma_manager/world_sim.dart' show nivelDe;

Fighter _yo({int nivel = 62}) => Fighter(
      name: 'Yo Mismo', nickname: '', age: 26,
      weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 70, fightIq: nivel, charisma: 60,
    );

Manager _mgr({int nivel = 62, String liga = 'AFL'}) {
  final m = Manager(name: 'P', currentFighter: _yo(nivel: nivel))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == liga)
    ..fightsLeftOnContract = 3
    ..money = 5000000;
  m.currentLeagueOffer = null;
  return m;
}

double _mediaDelEquipo(Manager m) =>
    m.equipo.isEmpty ? 0 : m.equipo.map(nivelDe).reduce((a, b) => a + b) / m.equipo.length;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('el atractivo sale del local y de ti', () {
    final g = PlayerGym(name: 'Casa');
    expect(puntosDelLocal(g).nivel, 0);
    g.level = 5;
    g.facilities.addAll(availableFacilities);
    g.coaches.addAll(availableCoaches);
    final l = puntosDelLocal(g);
    expect(l.nivel + l.instalaciones + l.tecnicos, 70, reason: 'todo al máximo da los 70 del local');
    final novato = puntosTuyos(media: 55, prestigioDeLiga: 8, rank: -1, victorias: 2, derrotas: 1);
    final campeon = puntosTuyos(media: 90, prestigioDeLiga: 100, rank: 0, victorias: 25, derrotas: 2);
    expect(novato.nivel + novato.liga + novato.ranking + novato.record, lessThan(5));
    expect(campeon.nivel + campeon.liga + campeon.ranking + campeon.record, 30);
  });

  test('más atractivo: más plazas, mejor gente, más estrellas y más lejos', () {
    const flojo = TironDelGimnasio(10);
    const top = TironDelGimnasio(95);
    expect(flojo.plazas, lessThan(top.plazas));
    expect(top.plazas, 10);
    expect(top.minimo, greaterThan(flojo.maximo - 5));
    expect(flojo.techoDeSparring, 1);
    expect(top.techoDeSparring, 5);
    expect(flojo.alcance, AlcanceDelGimnasio.pais);
    expect(top.alcance, AlcanceDelGimnasio.mundo);
  });

  test('al abrir y al mejorar llega gente mejor, y su sparring es gratis', () {
    final m = _mgr();
    final String abierto = m.buildPlayerGym('Casa');
    expect(m.playerGym, isNotNull);
    expect(m.equipo, isNotEmpty, reason: abierto);
    final int plazasAntes = m.tironDeTuGimnasio.plazas;
    final double nivelAntes = _mediaDelEquipo(m);
    final int atractivoAntes = m.atractivoDeTuGimnasio;
    expect(m.sparringsDelEquipo.every((p) => p.cost == 0), isTrue);

    // Todo lo que se puede poner en el local.
    while (!m.playerGym!.isMaxLevel) {
      m.upgradePlayerGym();
    }
    for (final f in availableFacilities) {
      m.installFacility(f);
    }
    for (final c in availableCoaches.where((c) => c.minReputation == 0)) {
      m.hireCoach(c);
    }
    expect(m.atractivoDeTuGimnasio, greaterThan(atractivoAntes + 40));
    expect(m.tironDeTuGimnasio.plazas, greaterThan(plazasAntes));
    expect(m.equipo.length, greaterThan(plazasAntes));
    expect(_mediaDelEquipo(m), greaterThan(nivelAntes + 5), reason: 'quien llega es mejor');
    final int mejorSparring = m.sparringsDelEquipo.map((p) => p.qualityLevel).reduce((a, b) => a > b ? a : b);
    expect(mejorSparring, greaterThanOrEqualTo(3));
    expect(m.sparringsDelEquipo.every((p) => p.cost == 0), isTrue);
  });

  test('con más nombre tuyo, en el mismo local, viene gente mejor', () {
    final novato = _mgr(nivel: 58, liga: 'AFL');
    final estrella = _mgr(nivel: 86, liga: 'UFA');
    estrella.currentFighter
      ..rank = 0
      ..wins = 22
      ..losses = 1;
    for (final m in [novato, estrella]) {
      m.buildPlayerGym('Casa');
      m.upgradePlayerGym();
      m.upgradePlayerGym();
    }
    expect(estrella.atractivoDeTuGimnasio, greaterThan(novato.atractivoDeTuGimnasio + 15));
    expect(_mediaDelEquipo(estrella), greaterThan(_mediaDelEquipo(novato)));
  });

  test('cada mes se pone al día: al subir llega gente sin tocar nada', () {
    final m = _mgr(nivel: 60);
    m.buildPlayerGym('Casa');
    final int antes = m.equipo.length;
    // Te haces mucho mejor peleador: al empezar el mes, se nota.
    m.currentFighter
      ..striking = 88
      ..grappling = 88
      ..submissions = 88
      ..takedownDefense = 88
      ..power = 88
      ..cardio = 88
      ..chin = 88
      ..fightIq = 88;
    final int mes = m.month;
    for (int i = 0; i < 16 && m.month == mes; i++) {
      m.advanceWeek();
      m.pendingEvent = null;
    }
    expect(m.equipo.length, greaterThanOrEqualTo(antes));
    expect(m.equipo.length, m.tironDeTuGimnasio.plazas);
  });
}
