// Aviso del jugador: "los patrocinios de 5.000 al mes son mucho; el dinero tiene
// que estar apretado, como en la vida real de un peleador". En su partida tenía
// 284.000 dólares en la AFL al segundo año.
//
// Carreras que empiezan en la AFL con lo que trae una carrera nueva, decidiendo
// como un jugador (sin ver anuncios), y las cuentas de cada año por concepto.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/random_events.dart';
import 'package:mma_manager/eventos_texto.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/shop.dart';
import 'dart:convert';

const _peso = 'Lightweight (155 lbs)';

Manager _nuevaCarrera() {
  final yo = Fighter(
    name: 'Juan Prueba', nickname: '', age: 22, weightClass: _peso,
    striking: 78, grappling: 78, submissions: 76, takedownDefense: 78,
    power: 78, cardio: 80, chin: 80, discipline: 80,
    injuryProneness: 75, fightIq: 78, charisma: 75,
  )
    ..potentialCap = 92
    ..talent = 85;
  final liga = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = liga
    ..fightsLeftOnContract = 4
    ..contractSize = 4
    ..currentContractPurse = liga.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

void _decidir(Manager m, Random rng) {
  final yo = m.currentFighter;
  if (m.pendingEvent != null) m.resolveEvent(optionA: rng.nextBool());
  // Un campeón regional que ya lo ha defendido dos veces busca algo más: no
  // renueva. Sin esto, se quedaba años arrasando en una liga pequeña, que solo
  // pasa si el jugador quiere.
  final bool quiereSubir = yo.titleDefenses >= 2 && m.currentLeague?.acronym != 'UFA';
  if (m.clausulaPendiente) {
    quiereSubir ? m.dejarElCinturonEIrte() : m.aceptarClausulaDeCampeon();
  }
  final oferta = m.currentLeagueOffer;
  if (oferta != null) {
    final bool dominaAbajo = oferta.isRenewal &&
        oferta.league.acronym != 'UFA' &&
        yo.wins - yo.losses >= 3 &&
        (yo.rank != 0 || yo.titleDefenses >= 2);
    if (dominaAbajo) {
      m.declineLeagueOffer();
    } else {
      m.acceptLeagueOffer();
    }
  }
  if (m.currentOffer != null) m.acceptOffer();
  if (m.pendingSponsorOffer != null) m.acceptSponsorOffer();
  m.pendingAgentOffer = null;
  m.pendingAgentRenewalOffer = null;
  for (final r in m.pendingRenewalOffers.toList()) {
    final idx = m.activeSponsors.indexWhere((c) => c.sponsor.name == r.sponsor.name);
    if (idx >= 0) m.renewSponsorContractAt(idx);
    m.pendingRenewalOffers.remove(r);
  }
}

void _pelear(Manager m, ScheduledFight pelea) {
  final yo = m.currentFighter;
  final rival = pelea.opponent;
  yo.resetFightStatus();
  rival.resetFightStatus();
  if (pelea.boxeo) {
    m.resolverBoxeo(m.pelearBoxeo());
    return;
  }
  final motor = FightEngine()..maxRounds = m.asaltosDe(rival);
  while (!motor.isFinished) {
    motor.playNextMinute(
      yo, motor.decidirTactica(yo, rival, esLadoA: true),
      rival, motor.decidirTactica(rival, yo, esLadoA: false),
      cornerA: m.currentCorner, referee: m.assignedReferee,
    );
  }
  if (pelea.nacional) {
    m.resolverPeleaNacional(
        gano: motor.wonBy(yo) && !motor.isDraw, empate: motor.isDraw, metodo: motor.winMethod, asalto: motor.asaltoFinal, rival: rival);
    return;
  }
  if (pelea.reality) {
    m.resolverPeleaDelReality(
        gano: motor.wonBy(yo) && !motor.isDraw, metodo: motor.winMethod, asalto: motor.asaltoFinal, rival: rival);
    return;
  }
  if (pelea.isKotsFight) {
    m.resolveKotsFight(motor.wonBy(yo), motor.winMethod);
    if (!m.isInKots) m.scheduledFight = null;
    m.advanceWeek();
    return;
  }
  final int comision = pelea.basePurse * m.currentAgent.feePercentage ~/ 100;
  m.resolveProfessionalFight(
    opponent: rival, playerWon: motor.wonBy(yo), isDraw: motor.isDraw,
    winMethod: motor.winMethod, round: motor.asaltoFinal,
    finalPurse: pelea.basePurse - comision, originalContractSize: m.contractSize,
    detalle: motor.resumenOficial, decisionPolemica: motor.decisionPolemica,
    bono: motor.bonoDeLaNoche(yo),
  );
}

class _Ano {
  final int ano;
  final String liga;
  final int dinero;
  final Map<String, int> cuentas;

  /// El prestigio de la mejor promotora en la que ha estado hasta hoy.
  final int tope;
  _Ano(this.ano, this.liga, this.dinero, this.cuentas, this.tope);
}

/// Una carrera de [anos] años. Devuelve las cuentas de cada año cerrado.
List<_Ano> _carrera(int semilla, int anos) {
  // Con todo el azar sembrado: sin esto, la misma semilla daba 384.000 o doce
  // millones, y la prueba fallaba de vez en cuando sin que nada estuviera mal.
  sembrarAzar(semilla);
  addTearDown(() => sembrarAzar(null));
  final rng = Random(semilla);
  final m = _nuevaCarrera();
  final int inicio = m.year;
  final List<_Ano> out = [];
  int anoVisto = m.year;
  int tope = 0;
  for (int paso = 0; paso < 3000 && !m.isRetired && m.year < inicio + anos; paso++) {
    _decidir(m, rng);
    m.galaPendiente = null;
    tope = max(tope, m.ligaDelJugador?.prestige ?? 0);
    final pelea = m.scheduledFight;
    if (pelea != null && m.weeksUntilFight() <= 0 && m.injuredWeeks <= 0) {
      _pelear(m, pelea);
    } else if (m.injuredWeeks > 0) {
      m.descansarLesionado();
    } else if (m.fatigue > 45) {
      m.restFighter();
    } else if (pelea != null) {
      m.conductCampWeekTrainingMulti([kJab, kCruzado]);
    } else {
      m.trainSubSkills([kJab, kDerribo]);
    }
    if (m.year != anoVisto) {
      out.add(_Ano(anoVisto, m.ligaDelJugador?.acronym ?? '-', m.money, Map.of(m.cuentasAnoPasado), tope));
      anoVisto = m.year;
    }
  }
  return out;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('en la AFL el dinero va justo, y las marcas pagan lo que vale una regional', () {
    for (final semilla in [1, 2, 3, 4]) {
      final anos = _carrera(semilla, 2);
      for (final a in anos) {
        final orden = a.cuentas.entries.toList()..sort((x, y) => y.value.compareTo(x.value));
        // ignore: avoid_print
        print('semilla $semilla ${a.ano} ${a.liga}: saldo ${a.dinero}  '
            '${orden.map((e) => '${e.key} ${e.value}').join(', ')}');
        final liga = availableLeagues.where((l) => l.acronym == a.liga).firstOrNull;
        if (liga == null || liga.prestige >= 40) continue;
        // Medido antes del arreglo: 33.000-106.000 en patrocinios y bonos de 5.000.
        expect(a.cuentas['Patrocinios'] ?? 0, lessThan(9000), reason: 'semilla $semilla ${a.ano}');
        expect(a.cuentas['Bonos'] ?? 0, lessThan(3000), reason: 'semilla $semilla ${a.ano}');
        expect(a.cuentas['Premios'] ?? 0, lessThan(3000), reason: 'semilla $semilla ${a.ano}');
      }
      // Empieza con 10.000. Antes acababa el segundo año con 46.000-101.000.
      // Solo si no ha salido de las regionales: arriba ya se cobra de verdad.
      // La liga del 31 de diciembre no basta: se puede acabar el año sin contrato.
      final bool regional = anos.every((a) => a.tope < 40);
      if (regional) expect(anos.last.dinero, lessThan(25000), reason: 'semilla $semilla');
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('quien llega arriba se hace rico', () {
    int mejor = 0;
    for (final semilla in [1, 2]) {
      final anos = _carrera(semilla, 10);
      mejor = max(mejor, anos.last.dinero);
      // ignore: avoid_print
      print('semilla $semilla: ${anos.map((a) => '${a.ano % 100} ${a.liga} ${(a.dinero / 1000).round()}K').join(' | ')}');
    }
    expect(mejor, greaterThan(1000000));
  }, timeout: const Timeout(Duration(minutes: 5)));

  test('perder cobra la mitad de la bolsa', () {
    for (final gana in [true, false]) {
      final m = _nuevaCarrera();
      final rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 5);
      final int antes = m.money;
      m.resolveProfessionalFight(
        opponent: rival, playerWon: gana, isDraw: false, winMethod: 'DEC',
        round: 3, finalPurse: 1000, originalContractSize: 4,
      );
      expect(m.cuentasDelAno['Bolsas'], gana ? 1000 : 500);
      // Tras la pelea pasa un día, y a veces un momento cuesta algo (la
      // licencia federativa, 60): fallaba una de cada ocho veces.
      final int momentos = m.cuentasDelAno['Eventos'] ?? 0;
      expect(m.money - antes - momentos, greaterThanOrEqualTo(gana ? 1000 : 500));
    }
  });

  test('anuncios: media bolsa de tu liga y uno al mes', () {
    final m = _nuevaCarrera();
    expect(m.premioAnuncio, 400, reason: 'la mitad de los 800 de la AFL');
    expect(m.quedanAnuncios, isTrue);
    m.cobrarAnuncio();
    expect(m.quedanAnuncios, isFalse, reason: 'el jugador: "dos al mes es demasiado"');
    expect(m.cuentasDelAno['Anuncios'], 400);
    final int mes = m.month;
    while (m.month == mes) {
      m.pendingEvent = null;
      m.advanceWeek();
    }
    expect(m.quedanAnuncios, isTrue, reason: 'el mes nuevo trae otro');
    m.currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    expect(m.premioAnuncio, 15000, reason: 'con techo');
  });

  test('el rescate por deuda deja la cuenta en positivo, no te hace rico', () {
    final m = _nuevaCarrera()..money = -5000;
    final int rescate = m.rescateDeDeuda;
    expect(m.money + rescate, 1000);
  });

  test('los eventos de fama no llaman a quien pelea en la AFL', () {
    final fama = {for (final k in ['teleNacional', 'anuncioNacional']) evento(k)[0]};
    final rng = Random(4);
    final afl = _nuevaCarrera();
    final ufa = _nuevaCarrera()..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA');
    final vistosAfl = <String>{}, vistosUfa = <String>{};
    for (int i = 0; i < 3000; i++) {
      vistosAfl.add(buildRandomEvent(afl, rng).title);
      vistosUfa.add(buildRandomEvent(ufa, rng).title);
    }
    expect(vistosAfl.intersection(fama), isEmpty);
    expect(vistosUfa.intersection(fama), isNotEmpty, reason: 'arriba sí llegan');
  });

  test('una inversión paga lo que dice y devuelve el capital', () {
    // Antes: "+80/sem" que se cobraba al mes durante 52 meses y el capital no
    // volvía nunca. El fondo "seguro" hacía perder 840.
    final Set<int> posibles = {
      360, // doce meses de 30 y el capital de vuelta
      for (int k = 0; k < 12; k++) 30 * k - 1000, // se hunde en el mes k+1: recupera el 80%
    };
    for (int i = 0; i < 30; i++) {
      final m = _nuevaCarrera()..money = 20000;
      m.investMoney(0);
      for (int s = 0; s < 15 * 13; s++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      expect(m.activeInvestments, isEmpty);
      final int neto = (m.cuentasAnoPasado['Inversiones'] ?? 0) + (m.cuentasDelAno['Inversiones'] ?? 0);
      expect(posibles, contains(neto), reason: 'resultado de la inversión: $neto');
    }
  });

  test('una partida de antes recalcula los patrocinios que firmó con la economía vieja', () async {
    final m = _nuevaCarrera();
    m.activeSponsors.add(ActiveSponsorContract(Sponsor('Inmobiliaria TuCasa', '', 16000, 15), 24, 20, 1, 2026));
    m.activeSponsors.add(ActiveSponsorContract(Sponsor('Chronos Prestige Athletes', '', 20000, 118), 24, 20, 1, 2026));
    await SaveGame.save(m);
    final p = await SharedPreferences.getInstance();
    final String clave = p.getKeys().firstWhere((k) => (p.get(k) is String) && (p.getString(k)!.contains('activeSponsors')));
    final d = jsonDecode(p.getString(clave)!) as Map<String, dynamic>;
    d['v'] = 2;
    await p.setString(clave, jsonEncode(d));
    final c = (await SaveGame.load())!;
    // Tarifa de catálogo 920 al 20% de una regional; y una marca de élite, que
    // hoy no llamaría a nadie de la AFL, como mucho lo que paga la mejor que sí.
    final pagos = [for (final s in c.activeSponsors) s.sponsor.monthlyIncome];
    expect(pagos.first, lessThanOrEqualTo(200));
    expect(pagos.last, lessThanOrEqualTo(250));
    // Con la versión nueva no se toca.
    await SaveGame.save(c);
    final otra = (await SaveGame.load())!;
    expect([for (final s in otra.activeSponsors) s.sponsor.monthlyIncome], pagos);
  });
}
