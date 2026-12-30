// Elegir rival, superpeleas, el torneo de la PFC y el reality de la UFA.
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/grand_prix.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/reality.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _peso = 'Lightweight (155 lbs)';

Fighter _f(String n, {int rank = 8}) => Fighter(
      name: n, nickname: '', age: 26, weightClass: _peso,
      striking: 75, grappling: 75, submissions: 75, takedownDefense: 75,
      power: 75, cardio: 75, chin: 75, discipline: 70,
      injuryProneness: 75, fightIq: 75, charisma: 60,
    )
      ..rank = rank
      ..wins = 6
      ..losses = 1;

Manager _en(String liga, {int rank = 8}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == liga);
  final m = Manager(name: 'P', currentFighter: _f('Yo', rank: rank))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = l
    ..fightsLeftOnContract = 6
    ..contractSize = 6
    ..currentContractPurse = l.basePurse
    ..money = 100000;
  m.currentLeagueOffer = null;
  return m;
}

/// Avanza hasta que llega una oferta de pelea.
FightOffer? _esperarOferta(Manager m) {
  m.weeksSinceLastFight = 40;
  for (int i = 0; i < 60 && m.currentOffer == null; i++) {
    m.pendingEvent = null;
    m.pendingSponsorOffer = null;
    m.advanceWeek();
  }
  return m.currentOffer;
}

void main() {
  test('con ranking la promotora deja elegir rival, y elegir no cambia de sitio las opciones', () {
    FightOffer? o;
    Manager? m;
    for (int intento = 0; intento < 6 && (o == null || o.otras.isEmpty); intento++) {
      m = _en('UFA');
      o = _esperarOferta(m);
      // Pasa de vez en cuando: aquí se fuerza.
      if (o != null && o.otras.isEmpty) m.dejarElegirRival();
    }
    expect(o, isNotNull);
    expect(o!.otras, isNotEmpty, reason: 'un #8 de la UFA puede elegir');
    final Set<String> nombres = {o.opponent.name, ...o.otras.map((x) => x.opponent.name)};
    expect(nombres.length, 1 + o.otras.length, reason: 'sin repetir rival');
    final String elegido = o.otras.first.opponent.name;
    m!.elegirOpcion(0);
    expect(m.currentOffer!.opponent.name, elegido);
    expect({m.currentOffer!.opponent.name, ...m.currentOffer!.otras.map((x) => x.opponent.name)}, nombres);
    m.acceptOffer();
    expect(m.scheduledFight!.opponent.name, elegido);
  });

  // Aviso del jugador: "me gusta esa mecánica, pero no te la deben ofrecer
  // siempre; en la vida real pasa muy de vez en cuando".
  test('elegir rival pasa de vez en cuando, más con peso, y no dos veces en un año', () {
    final m = _en('UFA');
    m.currentFighter
      ..rank = 12
      ..winStreak = 0;
    m.tiron = 20;
    final int normal = m.probabilidadDeElegirRival;
    expect(normal, inInclusiveRange(1, 8), reason: 'un #12 cualquiera: casi nunca');
    m.currentFighter
      ..rank = 3
      ..winStreak = 4;
    m.tiron = 80;
    final int estrella = m.probabilidadDeElegirRival;
    expect(estrella, greaterThan(normal));
    expect(estrella, lessThanOrEqualTo(25), reason: 'ni siquiera a una estrella se la dan siempre');
    m.ultimaEleccionDeRival = m.currentAbsWeek - 10;
    expect(m.probabilidadDeElegirRival, 0, reason: 'no dos veces en el mismo año');
    m.currentFighter.rank = 99;
    m.ultimaEleccionDeRival = -9999;
    expect(m.probabilidadDeElegirRival, 0, reason: 'sin ranking, el rival lo pone la promotora');

  });

  test('superpelea: al campeón que defiende le ofrecen al de otra grande, sin cinturón en juego', () {
    FightOffer? o;
    Manager? m;
    // Sale una de cada cinco veces y depende de cómo se lleven: con pocos
    // intentos la prueba fallaba de vez en cuando sin que pasara nada.
    for (int intento = 0; intento < 80 && o?.superpelea != true; intento++) {
      m = _en('UFA', rank: 0);
      m.leagueChampions['UFA_$_peso'] = LeagueChampion('UFA', _peso, 'Yo', defenses: 2);
      o = _esperarOferta(m);
    }
    expect(o?.superpelea, isTrue, reason: 'una de cada cinco ofertas al campeón');
    expect(o!.rivalLiga, isNot('UFA'));
    m!.acceptOffer();
    expect(m.esPeleaPorTitulo(m.scheduledFight!.opponent), isFalse);
    expect(m.asaltosDe(m.scheduledFight!.opponent), 5);
    final int puesto = m.currentFighter.rank;
    final int rep = m.bonusReputation;
    m.resolveProfessionalFight(
        opponent: m.scheduledFight!.opponent, playerWon: false, isDraw: false, winMethod: 'DEC', round: 5,
        finalPurse: 100000, originalContractSize: 6);
    expect(m.currentFighter.rank, puesto, reason: 'perder la superpelea no quita el cinturón');
    expect(m.bonusReputation, lessThan(rep));
  });

  test('el torneo de la PFC: invitación en marzo, tres peleas y el millón', () {
    // Con semilla: otro suceso del mes puede quitarle el sitio a la invitación.
    sembrarAzar(1);
    addTearDown(() => sembrarAzar(null));
    final m = _en('PFC');
    m.month = 3;
    m.week = 1;
    for (int i = 0; i < 9 && m.pendingEvent?.title.contains('PFC') != true; i++) {
      m.pendingEvent = null;
      // Una historia sin contestar vuelve a preguntar en cada avance.
      m.historias.abiertas.clear();
      m.advanceWeek();
    }
    expect(m.pendingEvent?.title, contains('PFC'));
    m.resolveEvent(optionA: true);
    expect(m.enGrandPrix, isTrue);
    final GrandPrix gp = m.granPrix!;
    expect(gp.cuadro.length, 8);
    final int dinero = m.money;
    for (int ronda = 0; ronda < 3; ronda++) {
      final Fighter rival = m.delMundo(gp.rivalDe('Yo')!)!;
      m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 20000)..granPrix = true;
      m.resolveProfessionalFight(
          opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC', round: 3,
          finalPurse: 20000, originalContractSize: 6);
    }
    expect(gp.terminado, isTrue);
    expect(gp.campeon, 'Yo');
    expect(m.money, greaterThan(dinero + kGrandPrix['PFC']!.premio - 50000));
    expect(m.palmares.map((p) => p.titulo), contains(contains('PFC')));
  });

  test('si caes en el torneo, se pelea hasta el final sin ti', () {
    final m = _en('PFC');
    final List<Fighter> otros = m.getLeagueRanking(m.currentLeague!).where((x) => x.weightClass == _peso && x.rank >= 1).take(7).toList();
    m.granPrix = GrandPrix(liga: 'PFC', peso: _peso, ano: m.year, cuadro: sembrar(['Yo', ...otros.map((x) => x.name)]));
    final Fighter rival = m.delMundo(m.granPrix!.rivalDe('Yo')!)!;
    m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 20000)..granPrix = true;
    m.resolveProfessionalFight(
        opponent: rival, playerWon: false, isDraw: false, winMethod: 'DEC', round: 3,
        finalPurse: 20000, originalContractSize: 6);
    expect(m.enGrandPrix, isFalse);
    expect(m.granPrix!.terminado, isTrue);
    expect(m.granPrix!.campeon, isNot('Yo'));
  });

  test('el reality: exhibiciones fuera del récord, final oficial y contrato con la UFA', () {
    final m = _en('AFL', rank: 5);
    bool llaman({int edad = 24, int victorias = 6, int derrotas = 1, int racha = 3, int prestigio = 8, bool enLaUfa = false}) =>
        puedeIrAlCasting(edad: edad, victorias: victorias, derrotas: derrotas, racha: racha, prestigioDeSuLiga: prestigio, enLaUfa: enLaUfa, yaLoGano: false);
    expect(llaman(), isTrue);
    expect(llaman(prestigio: 100, enLaUfa: true), isFalse);
    // Solo a un buen prospecto.
    expect(llaman(victorias: 3, derrotas: 0), isFalse);
    expect(llaman(victorias: 5, derrotas: 3), isFalse);
    expect(llaman(racha: 1), isFalse);
    expect(llaman(edad: 31), isFalse);
    m.entrarAlCasting();
    expect(m.scheduledFight?.reality, isTrue);
    expect(m.asaltosDe(m.scheduledFight!.opponent), kAsaltosEnLaCasa);
    final int peleas = m.currentFighter.history.length;
    final int victorias = m.currentFighter.wins;
    for (int i = 0; i < 3; i++) {
      m.resolverPeleaDelReality(gano: true, metodo: 'DEC', asalto: 2, rival: m.scheduledFight!.opponent);
    }
    expect(m.currentFighter.history.length, peleas, reason: 'las de la casa son exhibiciones');
    expect(m.currentFighter.wins, victorias);
    expect(m.reality!.esLaFinal, isTrue);
    expect(m.asaltosDe(m.scheduledFight!.opponent), 3);
    m.resolverPeleaDelReality(gano: true, metodo: 'KO', asalto: 1, rival: m.scheduledFight!.opponent);
    expect(m.currentFighter.wins, victorias + 1, reason: 'la final es oficial');
    expect(m.currentFighter.history.first.leagueName, 'UFA');
    expect(m.currentLeagueOffer?.league.acronym, 'UFA');
    expect(m.realityGanado, isTrue);
    expect(m.reality, isNull);
  });

  test('el torneo y el reality sobreviven a cerrar la app', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    SharedPreferences.setMockInitialValues({});
    final m = _en('AFL', rank: 5);
    m.entrarAlCasting();
    m.resolverPeleaDelReality(gano: true, metodo: 'DEC', asalto: 2, rival: m.scheduledFight!.opponent);
    m.granPrix = GrandPrix(liga: 'PFC', peso: _peso, ano: 2026, cuadro: List.generate(8, (i) => 'N$i'))..elimina('N1');
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.reality?.fase, 1);
    expect(c.reality?.entrenador, m.reality!.entrenador);
    expect(c.scheduledFight?.reality, isTrue);
    expect(c.granPrix?.vivos.contains('N1'), isFalse);
    expect(c.granPrix?.cuadro.length, 8);
  });
}
