// Avisos del jugador: "un sistema muy detallado para subir y bajar de peso,
// con riesgos, realista", y después "haz más realista lo de subidas y bajadas
// de peso, mucho". El cuerpo es músculo y grasa; el campamento baja grasa a un
// ritmo; la semana de pelea se saca agua; en la jaula cuenta lo que pesa cada
// uno ya rehidratado.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/gym.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/peso.dart';
import 'package:mma_manager/random_events.dart';
import 'package:mma_manager/save_game.dart';

const _fw = 'Featherweight (145 lbs)';
const _lw = 'Lightweight (155 lbs)';
const _ww = 'Welterweight (170 lbs)';

Manager _en(String acr, {int rank = 99, int disciplina = 80}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 27, weightClass: _lw,
    striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
    power: 80, cardio: 80, chin: 80, discipline: disciplina,
    injuryProneness: 85, fightIq: 80, charisma: 70,
  )..rank = rank;
  final l = availableLeagues.firstWhere((l) => l.acronym == acr);
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..firstLeagueOfferSent = true
    ..currentLeague = l
    ..fightsLeftOnContract = 20
    ..contractSize = 20
    ..currentContractPurse = l.basePurse;
  m.currentLeagueOffer = null;
  return m;
}

/// Un cuerpo concreto: [peso] kilos con [magra] de músculo.
void _cuerpo(Manager m, double peso, {double magra = 67, double techo = 75}) {
  m.currentFighter
    ..currentWeightKg = peso
    ..masaMagraKg = magra
    ..techoMagraKg = techo;
}

/// Firma una pelea dentro de [avances] (0: hoy).
void _firmar(Manager m, Fighter rival, int avances, {String? peso}) {
  int w = m.week, mo = m.month, y = m.year;
  for (int i = 0; i < avances; i++) {
    w++;
    if (w > 15) {
      w = 1;
      mo++;
      if (mo > 12) {
        mo = 1;
        y++;
      }
    }
  }
  m.scheduledFight = ScheduledFight(rival, w, mo, y, 1000, peso: peso);
}

/// Un rival del peso ligero de la AFL que no es el campeón.
Fighter _rival(Manager m, {bool corta = false}) => m.mundo.firstWhere((f) =>
    f.weightClass == _lw &&
    f.leagueTag == 'AFL' &&
    f.rank >= 3 &&
    (!corta || probabilidadDeFallarDe(f.name, _lw) == 7));

/// Deja el pesaje de hoy listo para repetirlo.
void _otraVez(Manager m, double peso, Fighter rival) {
  m.clearWeightCutEffects();
  _cuerpo(m, peso);
  m.currentFighter
    ..weightClass = _lw
    ..cortesExtremos = 0
    ..morale = 70;
  m
    ..fatigue = 0
    ..injuredWeeks = 0
    ..fallosDePeso = 0
    ..fallosConLaPromotora.clear() // si no, la multa sube por reincidir
    ..subidaObligada = false;
  _firmar(m, rival, 0);
}

/// Pesajes repetidos: cuántos dan el peso, cuántos fallan y cuántos acaban en
/// el hospital.
({int dan, int fallan, int hospital}) _pesajes(double peso, {int metodo = 0, int veces = 300}) {
  final m = _en('AFL');
  final rival = _rival(m);
  int dan = 0, fallan = 0, hospital = 0;
  for (int i = 0; i < veces; i++) {
    _otraVez(m, peso, rival);
    final String r = m.attemptWeightCut(metodo);
    if (r.startsWith('AL HOSPITAL')) {
      hospital++;
    } else if (r.startsWith('NO DAS EL PESO')) {
      fallan++;
    } else {
      dan++;
    }
  }
  return (dan: dan, fallan: fallan, hospital: hospital);
}

/// Un campamento de [avances] con el plan [ritmo], descansando: con cuánto se
/// llega, lo que se pierde de músculo y el cansancio que pone la dieta.
({double peso, double magra, double fatiga, double previsto}) _campamento(RitmoDeCorte ritmo,
    {double inicio = 80, int avances = 22}) {
  // Los tres, con la misma suerte: así lo que cambia es el ritmo.
  sembrarAzar(5);
  final m = _en('AFL');
  _cuerpo(m, inicio, magra: 67.5);
  m.ritmoDeCorte = ritmo;
  _firmar(m, _rival(m), avances);
  final double previsto = m.llegadaPrevista();
  double fatiga = 0;
  while (m.scheduledFight != null && m.weeksUntilFight() > 0) {
    m.pendingEvent = null;
    m.historias.abiertas.clear();
    m.consecuencias.pausa = null;
    m.currentOffer = null;
    m.injuredWeeks = 0;
    m.fatigue = 0;
    m.advanceWeek();
    fatiga += m.fatigue;
  }
  return (peso: m.pesoNatural, magra: m.masaMagra, fatiga: fatiga, previsto: previsto);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // Con semilla: pocos pesajes acaban en multa y a veces no llegaban a salir.
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    sembrarAzar(5);
  });
  tearDown(() => sembrarAzar(null));

  test('cada categoría tiene su límite real, y un ligero típico corta lo normal', () {
    expect(limiteKg(_lw), 70.3);
    expect(limiteKg(_ww), 77.1);
    expect(limiteKg('Heavyweight (265 lbs)'), 120.2);
    expect(categoriaVecina(_lw, 1), _ww);
    expect(categoriaVecina(_lw, -1), _fw);
    expect(categoriaVecina('Flyweight (125 lbs)', -1), isNull);
    expect(categoriaVecina('Heavyweight (265 lbs)', 1), isNull);
    // Un ligero de calle: 77 kg con 67 de músculo.
    expect(masaMagraTipica(_lw), closeTo(67.3, 0.1));
    expect(pesoNaturalTipico(_lw), closeTo(77.3, 0.1));
    final m = _en('AFL');
    _cuerpo(m, pesoNaturalTipico(_lw), magra: masaMagraTipica(_lw));
    final c = m.cuerpoEn(_lw);
    expect(c.grado, Corte.normal, reason: 'llegando con ${c.llegada} saca un ${c.pct}%');
    expect(c.pct, inInclusiveRange(5.5, 7));
    expect(c.jaula, greaterThan(limiteKg(_lw) + 3), reason: 'rehidratado sube con más de lo que dio');
  });

  test('una carrera nueva recibe un cuerpo de su categoría', () {
    final m = _en('AFL');
    expect(m.pesoNatural, inInclusiveRange(pesoNaturalTipico(_lw) * 0.95, pesoNaturalTipico(_lw) * 1.05));
    expect(m.grasa, closeTo(0.13, 0.005));
    expect(m.currentFighter.techoMagraKg, greaterThan(m.masaMagra));
  });

  test('sin pelea el cuerpo vuelve a su punto; con volumen y pesas se gana músculo', () {
    // Recién salido de una pelea, seco: 74 kg con 67 de músculo.
    final m = _en('AFL');
    _cuerpo(m, 74);
    for (int i = 0; i < 30; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.injuredWeeks = 0;
      m.advanceWeek();
    }
    expect(m.pesoNatural, greaterThan(75), reason: 'en dos meses rebota');
    expect(m.masaMagra, closeTo(67, 0.1), reason: 'sin entrenar no se gana músculo');

    final b = _en('AFL')..currentDiet = DietPlan.bulk;
    b.currentGym = starterGym;
    _cuerpo(b, 77);
    int sesiones = 0;
    for (int i = 0; i < 400 && sesiones < 60; i++) {
      b.pendingEvent = null;
      b.currentOffer = null;
      b.injuredWeeks = 0;
      b.fatigue = 0;
      if (b.trainSubSkills([kJab]).contains('Fatiga:')) sesiones++;
    }
    expect(sesiones, 60);
    expect(b.masaMagra, inInclusiveRange(68.2, 69.4), reason: 'unos 0,4 kg de músculo al mes');
    expect(b.pesoNatural, greaterThan(79.5), reason: 'el volumen también trae grasa');

    // Con techo genético.
    final t = _en('AFL')..currentDiet = DietPlan.bulk;
    t.currentGym = starterGym;
    _cuerpo(t, 77, techo: 67.3);
    for (int i = 0; i < 60; i++) {
      t.pendingEvent = null;
      t.injuredWeeks = 0;
      t.fatigue = 0;
      t.trainSubSkills([kJab]);
    }
    expect(t.masaMagra, lessThanOrEqualTo(67.3));
  });

  test('el campamento baja hacia el plan; el ritmo duro llega más seco y cuesta', () {
    final suave = _campamento(RitmoDeCorte.suave);
    final normal = _campamento(RitmoDeCorte.normal);
    final duro = _campamento(RitmoDeCorte.duro);
    // ignore: avoid_print
    print('suave $suave\nnormal $normal\nduro $duro');
    expect(normal.peso, closeTo(normal.previsto, 0.5), reason: 'la previsión es lo que pasa');
    expect(duro.peso, closeTo(duro.previsto, 0.5));
    expect(suave.peso, greaterThan(normal.peso + 1));
    expect(normal.peso, greaterThan(duro.peso + 1));
    expect(67.5 - duro.magra, greaterThan(0.3), reason: 'deprisa se pierde músculo');
    expect(duro.magra, lessThan(normal.magra));
    expect(duro.fatiga, greaterThan(normal.fatiga));
  });

  test('con poco aviso no da tiempo a la dieta', () {
    final m = _en('AFL');
    _cuerpo(m, 79);
    final double conTiempo = m.llegadaPrevista(avances: 30, peso: _lw);
    final double deRepente = m.llegadaPrevista(avances: 6, peso: _lw);
    expect(deRepente, greaterThan(conTiempo + 2));
    expect(gravedadDelCorte(m.aguaParaLlegada(deRepente, _lw)).index, greaterThanOrEqualTo(Corte.duro.index));

    // La oferta lo cuenta con las reglas de esa pelea: al campeón, sin margen.
    final rival = _rival(m);
    final normal = FightOffer(rival, 1, 1, 2030, 1000);
    expect(m.aguaParaOferta(normal, 75), closeTo(m.aguaParaLlegada(75, _lw), 1e-9));
    final c = _en('AFL', rank: 0);
    c.getLeagueRanking(c.currentLeague!);
    expect(c.aguaParaOferta(normal, 75), greaterThan(c.aguaParaLlegada(75, _lw) + 0.5));
  });

  test('un corte de agua normal casi siempre se da; uno imposible casi nunca', () {
    final normal = _pesajes(75.5);
    expect(normal.dan, greaterThan(285), reason: '$normal');
    expect(normal.hospital, 0);
    final imposible = _pesajes(81);
    expect(imposible.dan, lessThan(170), reason: '$imposible');
    expect(imposible.hospital, greaterThan(8), reason: 'un 13% acaba en el hospital: $imposible');
  });

  test('medio kilo de margen sin título; por el título, el límite exacto', () {
    final m = _en('AFL');
    _cuerpo(m, 70.6, magra: 64.5);
    _firmar(m, _rival(m), 0);
    expect(m.attemptWeightCut(0), startsWith('Das el peso sin cortar'));

    final c = _en('AFL', rank: 1);
    _cuerpo(c, 70.6, magra: 64.5);
    final campeon = c.getLeagueRanking(c.currentLeague!).firstWhere((f) => f.rank == 0);
    _firmar(c, campeon, 0);
    expect(c.pesajeDeTitulo, isTrue);
    expect(c.attemptWeightCut(0), startsWith('Das el peso:'), reason: 'por el título hay que cortar');
  });

  test('la sauna da el peso más a menudo, pero se rehidrata peor', () {
    final m = _en('AFL');
    _cuerpo(m, 78.5);
    _firmar(m, _rival(m), 0);
    final agua = m.planDeCorte(0), sauna = m.planDeCorte(1);
    expect(agua.pct, closeTo(10, 0.1));
    expect(sauna.prob, greaterThan(agua.prob));
    expect(sauna.cardio, greaterThan(agua.cardio));
    expect(sauna.hospital, greaterThanOrEqualTo(agua.hospital));
    expect(sauna.jaula, lessThan(agua.jaula));

    // Un corte normal casi no se nota.
    _cuerpo(m, 75.3);
    final normal = m.planDeCorte(0);
    expect(normal.prob, greaterThanOrEqualTo(95));
    expect(normal.cardio, lessThanOrEqualTo(4));
  });

  test('rehidratado pesas más en la jaula que en la báscula, y el tamaño cuenta', () {
    expect(efectoDeTamano(4, _lw).potencia, greaterThan(0));
    expect(efectoDeTamano(-4, _lw).potencia, lessThan(0));
    expect(efectoDeTamano(-4, _lw).cardio, greaterThan(0));
    expect(efectoDeTamano(0.5, _lw).hayEfecto, isFalse);
    // Cada rival sube a la jaula con su peso, siempre el mismo.
    final m = _en('AFL');
    final rival = _rival(m);
    expect(pesoEnLaJaulaDe(rival.name, rival.power, _lw), pesoEnLaJaulaDe(rival.name, rival.power, _lw));
    expect(pesoEnLaJaulaDe(rival.name, rival.power, _lw), inInclusiveRange(73.5, 80));

    for (int i = 0; i < 50; i++) {
      _otraVez(m, 76, rival);
      final int potencia = m.currentFighter.power;
      m.attemptWeightCut(0);
      final p = m.pesaje;
      if (p == null || !p.diste || p.pendiente != DecisionDePeso.ninguna) continue;
      expect(p.bascula, lessThanOrEqualTo(70.75));
      expect(p.jaula, greaterThan(p.bascula + 3));
      expect(p.jaula, lessThan(76));
      final tam = efectoDeTamano(p.jaula - p.rivalJaula, _lw);
      // El tamaño, y lo que resta la deshidratación (hasta 6 de potencia).
      expect(m.currentFighter.power - potencia, inInclusiveRange(tam.potencia - 6, tam.potencia));
      return;
    }
    fail('en 50 pesajes normales nunca se dio el peso');
  });

  test('te pasas por poco: una hora más de sauna, o la multa', () {
    final m = _en('AFL');
    final rival = _rival(m);
    int segunda = 0, tampoco = 0, multas = 0;
    for (int i = 0; i < 400 && (segunda + tampoco < 15 || multas < 10); i++) {
      _otraVez(m, 79.5, rival);
      m.attemptWeightCut(0);
      if (m.pesaje?.pendiente != DecisionDePeso.reintentar) continue;
      final int multa = m.activePursePenalty;
      expect(multa, isIn([20, 30]));
      if (i.isEven) {
        final String t = m.reintentarPeso();
        if (t.startsWith('A LA SEGUNDA')) {
          segunda++;
          expect(m.activePursePenalty, 0);
          expect(m.pesaje!.diste, isTrue);
        } else if (t.startsWith('TAMPOCO')) {
          tampoco++;
          expect(m.scheduledFight == null || m.activePursePenalty == multa, isTrue);
          expect(m.fallosDePeso, 1);
        }
      } else {
        multas++;
        m.aceptarMulta();
        expect(m.fallosDePeso, 1);
        expect(m.pesaje?.pendiente ?? DecisionDePeso.ninguna, DecisionDePeso.ninguna);
      }
    }
    expect(segunda, greaterThan(0));
    expect(tampoco, greaterThan(0));
    expect(multas, greaterThan(0));
  });

  test('tu rival no da el peso: pelear con su multa o cobrar lo de presentarte', () {
    final m = _en('AFL');
    final rival = _rival(m, corta: true);
    bool pelea = false, noPelea = false;
    for (int i = 0; i < 1500 && !(pelea && noPelea); i++) {
      _otraVez(m, 75, rival);
      m.attemptWeightCut(0);
      if (m.pesaje?.pendiente != DecisionDePeso.rivalFuera) continue;
      expect(m.pesaje!.rivalSobra, greaterThan(0));
      final int dinero = m.money;
      final int peleas = m.fightsLeftOnContract;
      if (!pelea) {
        pelea = true;
        m.decidirRivalFuera(true);
        expect(m.money, dinero + 250, reason: 'el 25% de una bolsa de 1.000');
        expect(m.scheduledFight, isNotNull);
      } else {
        noPelea = true;
        m.decidirRivalFuera(false);
        expect(m.money, dinero + 500, reason: 'lo de presentarse');
        expect(m.scheduledFight, isNull);
        expect(m.fightsLeftOnContract, peleas, reason: 'no cuenta para el contrato');
      }
    }
    expect(pelea && noPelea, isTrue);
  });

  group('pelea por el título con el peso fallado', () {
    Pesaje fallo(String quien) => Pesaje(
        antes: 75, bascula: 71.4, limite: 70.3, tolerancia: 0, pct: 6,
        jaula: 76, rivalJaula: 77, sobra: 1.1, titulo: true, sinTitulo: quien);
    void pelear(Manager m, Fighter rival, {required bool gano}) => m.resolveProfessionalFight(
        opponent: rival, playerWon: gano, isDraw: false, winMethod: 'KO',
        round: 2, finalPurse: 1000, originalContractSize: 20);

    test('el aspirante que no dio el peso gana, pero el cinturón sigue con el campeón', () {
      final m = _en('AFL', rank: 1);
      final campeon = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 0);
      _firmar(m, campeon, 0);
      m.pesaje = fallo('Yo');
      pelear(m, campeon, gano: true);
      expect(m.getChampion('AFL', _lw)!.fighterName, campeon.name);
      expect(m.currentFighter.rank, 1);
      expect(m.currentFighter.history.first.porTitulo, isTrue);
    });

    test('el campeón que no dio el peso gana, pero el cinturón queda vacante', () {
      final m = _en('AFL', rank: 0);
      final retador = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 1);
      _firmar(m, retador, 0);
      m.pesaje = fallo('Yo');
      pelear(m, retador, gano: true);
      final String nuevo = m.getChampion('AFL', _lw)!.fighterName;
      expect(nuevo, isNot('Yo'));
      expect(nuevo, isNot(retador.name));
      expect(m.currentFighter.rank, 1);
    });

    test('si el que falló es tu rival y gana, tú conservas el cinturón', () {
      final m = _en('AFL', rank: 0);
      final retador = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 1);
      _firmar(m, retador, 0);
      m.pesaje = fallo(retador.name);
      pelear(m, retador, gano: false);
      expect(m.getChampion('AFL', _lw)!.fighterName, 'Yo');
      expect(m.currentFighter.rank, 0);
      expect(m.delMundo(retador.name)!.rank, 1);
    });

    test('si el que falló pierde, todo va como siempre: tu defensa cuenta', () {
      final m = _en('AFL', rank: 0);
      final retador = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 1);
      final int defensas = m.getChampion('AFL', _lw)!.defenses;
      _firmar(m, retador, 0);
      m.pesaje = fallo(retador.name);
      pelear(m, retador, gano: true);
      expect(m.getChampion('AFL', _lw)!.fighterName, 'Yo');
      expect(m.getChampion('AFL', _lw)!.defenses, defensas + 1);
    });
  });

  test('dos pesos fallados: la promotora te sube de categoría', () {
    final m = _en('AFL', rank: 12);
    final rival = _rival(m);
    _otraVez(m, 76, rival);
    m.fallosDePeso = 1;
    m.attemptWeightCut(2);
    expect(m.fallosDePeso, anyOf(2, 0));
    if (m.scheduledFight != null) {
      expect(m.subidaObligada, isTrue);
      m.resolveProfessionalFight(
        opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC',
        round: 3, finalPurse: 1000, originalContractSize: 20,
      );
    }
    expect(m.currentFighter.weightClass, _ww);
    expect(m.fallosDePeso, 0);
  });

  test('los cortes extremos se apuntan, al tercero cuestan barbilla y se olvidan con los años', () {
    final m = _en('AFL');
    final rival = _rival(m);
    final int techo = m.currentFighter.maxChin;
    for (int i = 0; i < 50; i++) {
      _otraVez(m, 78.5, rival);
      m.currentFighter.cortesExtremos = 2;
      if (m.attemptWeightCut(0).startsWith('AL HOSPITAL')) continue;
      expect(m.currentFighter.cortesExtremos, 3);
      expect(m.currentFighter.maxChin, techo - 1);
      m.clearWeightCutEffects();
      m.scheduledFight = null;
      m.month = 12;
      m.week = 15;
      m.pendingEvent = null;
      m.advanceWeek();
      expect(m.currentFighter.cortesExtremos, 2, reason: 'cada año se olvida uno');
      return;
    }
    fail('cincuenta hospitales seguidos');
  });

  test('bajar con mucho músculo: no llegas sin comértelo; subir pequeño: serías de los pequeños', () {
    final m = _en('AFL');
    _cuerpo(m, 80, magra: 71);
    final c = m.cuerpoEn(_fw);
    expect(c.pierdeMusculo, isTrue);
    expect(c.grado.index, greaterThanOrEqualTo(Corte.peligroso.index));
    expect(m.textoDeCategoria(_fw).first, contains('sin comértelo'));

    _cuerpo(m, 77, magra: 67);
    final arriba = m.cuerpoEn(_ww);
    expect(arriba.grado, Corte.ninguno);
    expect(m.textoDeCategoria(_ww).join(' '), contains('de los pequeños'));
  });

  test('cambiar de categoría: sin defensas, el cinturón queda vacante y entras en el #3', () {
    final m = _en('UFA', rank: 0);
    m.getLeagueRanking(m.currentLeague!);
    final uno = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 1);
    m.scheduledFight = ScheduledFight(uno, 1, 1, 2027, 1);
    expect(m.cambiarDeCategoria(1), contains('pelea firmada'));
    m.scheduledFight = null;

    m.cambiarDeCategoria(1);
    expect(m.currentFighter.weightClass, _ww);
    expect(m.currentFighter.rank, 3, reason: 'el excampeón llega con nombre (ver cambio_categoria_test)');
    expect(m.getChampion('UFA', _lw)?.fighterName, uno.name, reason: 'el #1 hereda el cinturón');
    expect(m.historiaDelCinturon('UFA', _lw).first.nombre, uno.name);
    final ww = m.getLeagueRanking(m.currentLeague!);
    expect(ww.where((f) => f.rank == 0), hasLength(1));
    expect(ww.firstWhere((f) => f.name == 'Yo').rank, inInclusiveRange(3, 4));

    final n = _en('AFL', rank: 12)..cambiarDeCategoria(-1);
    expect(n.currentFighter.rank, 13, reason: 'del top 15, al #13');
    final s = _en('AFL', rank: 99)..cambiarDeCategoria(-1);
    expect(s.currentFighter.rank, 99, reason: 'sin nombre, sin ranking');
  });

  test('una noche en otro peso: se pesa con ese límite y no mueve ningún ranking', () {
    final m = _en('UFA', rank: 0);
    final campeonLw = m.getChampion('UFA', _lw)!.fighterName;
    final rivalWw = m.mundo.firstWhere((f) => f.weightClass == _ww && f.leagueTag == 'UFA' && f.rank == 4);
    m.currentOffer = FightOffer(rivalWw, 2, 1, 2027, 60000, peso: _ww);
    m.acceptOffer();
    expect(m.pesoDeLaPelea, _ww);
    expect(m.esPeleaPorTitulo(rivalWw), isFalse, reason: 'ni siendo campeón');
    _cuerpo(m, 77);
    expect(m.attemptWeightCut(0), startsWith('Das el peso sin cortar'), reason: '77 kg y límite de 77,1');

    final int derrotas = rivalWw.losses;
    m.resolveProfessionalFight(
      opponent: rivalWw, playerWon: true, isDraw: false, winMethod: 'KO',
      round: 1, finalPurse: 60000, originalContractSize: 20,
    );
    expect(m.currentFighter.rank, 0, reason: 'tu cinturón no se toca');
    expect(m.getChampion('UFA', _lw)?.fighterName, campeonLw);
    expect(rivalWw.rank, 4, reason: 'su ranking tampoco');
    expect(rivalWw.losses, derrotas + 1);
    expect(m.scheduledFight, isNull);
  });

  test('a veces la promotora ofrece una noche en la categoría de al lado', () {
    final m = _en('UFA', rank: 6);
    int ofertas = 0, otroPeso = 0;
    for (int i = 0; i < 6000 && ofertas < 150; i++) {
      m.pendingEvent = null;
      m.injuredWeeks = 0;
      m.advanceWeek();
      final o = m.currentOffer;
      if (o == null) continue;
      ofertas++;
      if (o.peso != null) {
        otroPeso++;
        expect(o.peso, isIn([_ww, _fw]));
        expect(o.opponent.weightClass, o.peso);
        expect(o.opponent.rank, inInclusiveRange(1, 15), reason: 'nunca un campeón');
        expect(m.currentFighter.rank, greaterThan(1), reason: 'el #1 espera su pelea por el título');
      }
      m.currentOffer = null; // sin rechazarla: rechazar te deja en la nevera
    }
    expect(ofertas, greaterThan(50));
    expect(otroPeso, greaterThan(0), reason: '$otroPeso de $ofertas');
    expect(otroPeso, lessThan(ofertas ~/ 4), reason: 'de vez en cuando, no siempre');
  });

  test('el cuerpo, el plan y un pesaje hecho sobreviven a guardar', () async {
    final m = _en('AFL');
    final rival = _rival(m);
    for (int i = 0; i < 50; i++) {
      _otraVez(m, 76.4, rival);
      m.attemptWeightCut(0);
      if (m.pesaje != null && m.pesaje!.pendiente == DecisionDePeso.ninguna) break;
    }
    expect(m.pesaje, isNotNull);
    m.currentFighter.cortesExtremos = 1;
    m
      ..ritmoDeCorte = RitmoDeCorte.duro
      ..fallosDePeso = 1;
    m.pesoReciente
      ..clear()
      ..addAll([77.0, 76.8, 76.4]);
    final mods = Map.of(m.modsDeCorte);
    final int cardio = m.currentFighter.cardio;
    final int multa = m.activePursePenalty;
    final String texto = m.pesaje!.texto;
    await SaveGame.save(m);

    final c = (await SaveGame.load())!;
    expect(c.pesoNatural, 76.4);
    expect(c.masaMagra, 67);
    expect(c.currentFighter.techoMagraKg, 75);
    expect(c.currentFighter.cortesExtremos, 1);
    expect(c.ritmoDeCorte, RitmoDeCorte.duro);
    expect(c.fallosDePeso, 1);
    expect(c.pesoReciente, [77.0, 76.8, 76.4]);
    expect(c.pesaje?.texto, texto, reason: 'cerrar la app no repite el pesaje');
    expect(c.modsDeCorte, mods);
    expect(c.currentFighter.cardio, cardio);
    expect(c.activePursePenalty, multa);
  });

  test('una partida de antes saca el músculo de lo que pesaba', () async {
    final m = _en('AFL');
    _cuerpo(m, 76.4);
    await SaveGame.save(m);
    final p = await SharedPreferences.getInstance();
    final String clave = p.getKeys().firstWhere((k) => (p.get(k) is String) && p.getString(k)!.contains('bodyWeight'));
    final d = jsonDecode(p.getString(clave)!) as Map<String, dynamic>;
    d['v'] = 4;
    (d['fighter'] as Map<String, dynamic>)
      ..remove('magra')
      ..remove('techoMagra');
    await p.setString(clave, jsonEncode(d));
    final vieja = (await SaveGame.load())!;
    expect(vieja.pesoNatural, 76.4);
    expect(vieja.masaMagra, closeTo(76.4 * 0.87, 0.01));
    expect(vieja.currentFighter.techoMagraKg, greaterThan(vieja.masaMagra));
  });

  test('peso pactado: el límite sube, deja de ser por el título y se guarda', () async {
    final m = _en('AFL', rank: 1);
    final campeon = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 0);
    _firmar(m, campeon, 10);
    expect(m.pesajeDeTitulo, isTrue);
    m.pactarPeso(2.3);
    expect(m.limiteDeLaPelea, closeTo(72.6, 0.01));
    expect(m.pesajeDeTitulo, isFalse, reason: 'a peso pactado no hay cinturón');
    expect(m.objetivoDeSemana(), closeTo(72.6 * 1.07, 0.01));
    expect(m.planDeCorte(0).limite, closeTo(72.6, 0.01));
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.scheduledFight!.kilosPactados, closeTo(2.3, 0.001));
  });

  test('vas pesado: el evento sale solo si de verdad vas pesado, y hace lo que dice', () {
    Manager con(double peso, int avances) {
      final m = _en('AFL');
      _cuerpo(m, peso);
      _firmar(m, _rival(m), avances);
      return m;
    }

    RandomEvent? vasPesado(Manager m) => crearEvento('vasPesado', m, Random(1));

    expect(vasPesado(con(74, 10)), isNull, reason: 'vas en tu peso');
    expect(vasPesado(con(81, 3)), isNull, reason: 'en la semana de pelea ya no da tiempo');
    expect(vasPesado(con(81, 10)), isNotNull);

    // Pedir el peso pactado: el límite sube 2,3 kg y le pagas al rival.
    final m = con(81, 10);
    final int dinero = m.money;
    vasPesado(m)!.onOptionA(m);
    expect(m.limiteDeLaPelea, closeTo(72.6, 0.01));
    expect(m.money, dinero - 100, reason: 'el 10% de una bolsa de 1.000');

    // La dieta de choque baja dos kilos, y medio es músculo.
    final h = con(81, 10);
    final double antes = h.pesoNatural, magra = h.masaMagra;
    vasPesado(h)!.onOptionB(h);
    expect(h.pesoNatural, closeTo(antes - 2, 0.01));
    expect(h.masaMagra, closeTo(magra - 0.5, 0.01));
  });

  test('en una pelea por el título no se ofrece peso pactado', () {
    final m = _en('AFL', rank: 0);
    _cuerpo(m, 81);
    _firmar(m, _rival(m), 10);
    expect(m.pesajeDeTitulo, isTrue);
    expect(crearEvento('vasPesado', m, Random(1)), isNull);
  });
}
