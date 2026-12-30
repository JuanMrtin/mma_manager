// El cinturón interino, la eliminatoria por el título y el doble campeón que
// tiene que defender los dos o soltar uno.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/titulos.dart';
import 'package:mma_manager/tu_gente.dart';

const _fw = 'Featherweight (145 lbs)';
const _lw = 'Lightweight (155 lbs)';
const _clave = 'UFA_$_lw';

Manager _en(String peso, {int rank = 8}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 28, weightClass: peso,
    striking: 85, grappling: 85, submissions: 84, takedownDefense: 85, power: 85, cardio: 85, chin: 85,
    discipline: 80, injuryProneness: 100, fightIq: 85, charisma: 70,
  )
    ..wins = 20
    ..losses = 2;
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
    ..fightsLeftOnContract = 8
    ..contractSize = 8
    ..currentContractPurse = 100000;
  m.currentLeagueOffer = null;
  m.getLeagueRanking(m.currentLeague!);
  yo.rank = rank;
  return m;
}

/// Avanza hasta que se cumpla [hasta]; sin contestar sucesos ni ofertas, y sin
/// que un interino al azar se cuele si [sinInterinoNuevo].
bool _avanzar(Manager m, bool Function() hasta, {int tope = 600, bool guardarOferta = false, bool sinInterinoNuevo = false}) {
  for (int g = 0; g < tope; g++) {
    if (hasta()) return true;
    m.pendingEvent = null;
    m.historias.abiertas.clear();
    if (!guardarOferta) m.currentOffer = null;
    if (sinInterinoNuevo) m.interinosDeLiga.clear();
    m.advanceWeek();
  }
  return hasta();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    sembrarAzar(11);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  test('con el campeón de baja, otros dos se juegan el interino y al volver se unifica', () {
    final m = _en(_lw, rank: 9);
    final String campeon = m.getChampion('UFA', _lw)!.fighterName;
    m.interinosDeLiga[_clave] = Interino(campeon: campeon, vuelve: m.mesDeHoy + 9, plazo: m.mesDeHoy);
    expect(_avanzar(m, () => m.interinosDeLiga[_clave]?.nombre.isNotEmpty ?? false), isTrue);
    final String interino = m.interinosDeLiga[_clave]!.nombre;
    expect(interino, isNot(campeon));
    expect(m.delMundo(interino)!.cinturonPorUnificar, kInterino);
    expect(m.leagueChampions[_clave]!.fighterName, campeon, reason: 'el de baja sigue siendo el campeón');

    expect(_avanzar(m, () => !m.interinosDeLiga.containsKey(_clave)), isTrue);
    expect([campeon, interino], contains(m.leagueChampions[_clave]!.fighterName));
    expect(m.delMundo(interino)?.cinturonPorUnificar ?? '', '');
  });

  test('si el campeón pierde el cinturón peleando, el interino no lo hereda', () {
    final m = _en(_lw, rank: 1);
    final String campeon = m.getChampion('UFA', _lw)!.fighterName;
    final Fighter interino =
        m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.weightClass == _lw && f.rank == 2);
    interino.cinturonPorUnificar = kInterino;
    m.interinosDeLiga[_clave] =
        Interino(campeon: campeon, vuelve: m.mesDeHoy, plazo: m.mesDeHoy, nombre: interino.name);
    final Fighter rival = m.delMundo(campeon)!;
    m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 100000);
    m.resolveProfessionalFight(
        opponent: rival, playerWon: true, isDraw: false, winMethod: 'KO', round: 2,
        finalPurse: 100000, originalContractSize: 8);
    expect(m.leagueChampions[_clave]!.fighterName, 'Yo');

    for (int g = 0; g < 8; g++) {
      m.pendingEvent = null;
      m.historias.abiertas.clear();
      m.currentOffer = null;
      m.advanceWeek();
      expect(m.leagueChampions[_clave]!.fighterName, 'Yo', reason: 'no se pierde sin pelear');
      expect(m.currentFighter.rank, 0);
    }
  });

  test('si el campeón al que ganaste ya no está en la división, el interino no te quita el cinturón', () {
    final m = _en(_lw, rank: 1);
    final Fighter campeon = m.delMundo(m.getChampion('UFA', _lw)!.fighterName)!;
    final Fighter interino =
        m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.weightClass == _lw && f.rank == 2);
    m.scheduledFight = ScheduledFight(campeon, m.week, m.month, m.year, 100000);
    m.resolveProfessionalFight(
        opponent: campeon, playerWon: true, isDraw: false, winMethod: 'KO', round: 2,
        finalPurse: 100000, originalContractSize: 8);
    expect(m.leagueChampions[_clave]!.fighterName, 'Yo');
    // Quedaba un interino colgando del campeón de antes, que se ha ido.
    campeon.leagueTag = '';
    interino.cinturonPorUnificar = kInterino;
    m.interinosDeLiga[_clave] =
        Interino(campeon: campeon.name, vuelve: m.mesDeHoy, plazo: m.mesDeHoy, nombre: interino.name);

    for (int g = 0; g < 8; g++) {
      m.pendingEvent = null;
      m.historias.abiertas.clear();
      m.currentOffer = null;
      m.advanceWeek();
      expect(m.leagueChampions[_clave]!.fighterName, 'Yo', reason: 'no se pierde sin pelear');
      expect(m.currentFighter.rank, 0);
    }
  });

  test('si eres de los dos primeros, te lo ofrecen; ganarlo te hace campeón interino', () {
    final m = _en(_lw, rank: 1);
    final String campeon = m.getChampion('UFA', _lw)!.fighterName;
    m.interinosDeLiga[_clave] = Interino(campeon: campeon, vuelve: m.mesDeHoy + 10, plazo: m.mesDeHoy + 8);
    expect(_avanzar(m, () => m.currentOffer != null, guardarOferta: true), isTrue);
    expect(m.currentOffer!.interino, isTrue);
    expect(m.currentOffer!.opponent.name, isNot(campeon));
    expect(m.currentOffer!.opponent.rank, inInclusiveRange(1, 10));
    m.acceptOffer();
    final ScheduledFight sf = m.scheduledFight!;
    expect(sf.interino, isTrue);
    expect(m.asaltosDe(sf.opponent), 5);
    expect(m.pesajeDeTitulo, isTrue);

    m.resolveProfessionalFight(
        opponent: sf.opponent, playerWon: true, isDraw: false, winMethod: 'DEC', round: 5,
        finalPurse: sf.basePurse, originalContractSize: 8);
    expect(m.eresCampeonInterino, isTrue);
    expect(m.currentFighter.cinturonPorUnificar, kInterino);
    expect(m.currentFighter.rank, isNot(0));
    expect(m.leagueChampions[_clave]!.fighterName, campeon);
  });

  test('ganar una eliminatoria deja el título para la siguiente; perderla, no', () {
    for (final bool gana in [true, false]) {
      final m = _en(_lw, rank: 3);
      final Fighter rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.weightClass == _lw && f.rank == 2);
      m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 100000)..eliminatoria = true;
      m.resolveProfessionalFight(
          opponent: rival, playerWon: gana, isDraw: false, winMethod: 'DEC', round: 3,
          finalPurse: 100000, originalContractSize: 8);
      expect(m.tienesElTiroPrometido, gana);
    }
  });

  test('con la eliminatoria ganada, la siguiente oferta es por el título', () {
    final m = _en(_lw, rank: 3);
    m.tiroPorElTitulo = (_clave, m.mesDeHoy);
    expect(_avanzar(m, () => m.currentOffer != null, guardarOferta: true, sinInterinoNuevo: true), isTrue);
    final FightOffer o = m.currentOffer!;
    expect(o.opponent.name, m.getChampion('UFA', _lw)!.fighterName);
    expect(m.esPeleaPorTitulo(o.opponent), isTrue);
  });

  test('con el segundo cinturón a punto de perderse, la promotora te pide que decidas', () {
    final m = _en(_fw, rank: 0);
    for (final f in m.mundo.where((f) => f.weightClass == _fw && f.leagueTag == 'UFA' && f.rank == 0)) {
      f.rank = 1;
    }
    m.leagueChampions['UFA_$_fw'] = LeagueChampion('UFA', _fw, 'Yo', monthWon: 1, yearWon: m.year)..defenses = 2;
    m.cambiarDeCategoria(1);
    expect(m.rangosEnOtrosPesos[_fw], 0);
    expect(_avanzar(m, () => m.pendingEvent?.title == 'DOS CINTURONES' || !m.rangosEnOtrosPesos.containsKey(_fw)), isTrue);
    expect(m.pendingEvent?.title, 'DOS CINTURONES', reason: 'se avisa antes de quitarlo');
    expect(m.pendingEvent!.optionA, 'Bajar a defenderlo');
    m.resolveEvent(optionA: false);
    expect(m.rangosEnOtrosPesos, isEmpty);
    expect(m.leagueChampions['UFA_$_fw']?.fighterName, isNot('Yo'));
  });

  test('el interino y la promesa se guardan', () async {
    final m = _en(_lw, rank: 3);
    m.interinosDeLiga[_clave] = Interino(campeon: 'Alguien', vuelve: 5, plazo: 3, nombre: 'Otro');
    m.tiroPorElTitulo = (_clave, m.mesDeHoy);
    await SaveGame.save(m);
    final Manager c = (await SaveGame.load())!;
    expect(c.interinosDeLiga[_clave]!.toJson(), m.interinosDeLiga[_clave]!.toJson());
    expect(c.tiroPorElTitulo, m.tiroPorElTitulo);
  });
}
