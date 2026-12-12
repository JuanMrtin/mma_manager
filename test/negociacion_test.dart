// La mesa de negociación (noviembre de 2026). El jugador: "pon una mesa de
// negociaciones como la de Draft to Glory, detallada y que se pueda negociar
// el contrato, muy realista".
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/agent.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/negociacion.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/sede.dart';
import 'package:mma_manager/world_sim.dart';

const _peso = 'Lightweight (155 lbs)';
League _liga(String a) => availableLeagues.firstWhere((l) => l.acronym == a);

/// Un peleador con [v]-[d] y la oferta de [liga] encima de la mesa.
Manager _conOferta(String liga, {int v = 8, int d = 2, int rank = 99, bool renovacion = false, bool primero = false}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 26, weightClass: _peso,
    striking: 80, grappling: 80, submissions: 78, takedownDefense: 80, power: 80, cardio: 80, chin: 80,
    discipline: 80, injuryProneness: 80, fightIq: 80, charisma: 70,
  )
    ..wins = v
    ..losses = d
    ..rank = rank;
  final l = _liga(liga);
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true;
  m.currentLeagueOffer = LeagueOffer(l, 4, l.basePurse, isRenewal: renovacion, isFirstPro: primero);
  return m;
}

/// La pelea, en casa o fuera: ahora lo decide el país del jugador frente al
/// de la liga (lib/sede.dart), no un interruptor.
void _enCasa(Manager m, bool casa) =>
    m.paisDelJugador = casa ? (kPaisDeRegion[m.currentLeague!.region] ?? 'España') : 'Japón';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('lo que pone cada promotora', () {
    test('la UFA: 50/50 con subida, exclusiva, cláusula de campeón, seguro y marca oficial', () {
      final c = aperturaDeContrato(liga: 'UFA', prestigio: 100, peleas: 4, total: 24000, tieneTitulo: true);
      expect(c.bolsa, 12000);
      expect(c.bonus, 12000);
      expect(c.escalada, 15, reason: 'el 12/12 que pasa a 14/14');
      expect(c.exclusividad, 90);
      expect(c.campeon, 1);
      expect(c.seguro, isTrue);
      expect(c.pruebas, isFalse, reason: 'en la UFC las pruebas las paga el peleador');
      expect(c.patrocinio, -1, reason: 'marca oficial');
      expect(c.ppv, 0);
      expect(c.taquilla, -1);
      expect(c.esquina, 1, reason: 'la UFC paga el viaje del peleador y de uno de la esquina');
    });

    test('el circuito regional: casi todo por pelear, taquilla y nada de ataduras', () {
      final c = aperturaDeContrato(liga: 'AFL', prestigio: 8, peleas: 2, total: 800, tieneTitulo: true);
      expect(c.parteFija, closeTo(0.6, 0.05));
      expect(c.taquilla, 8, reason: 'del 5 al 10% de las entradas que vendes');
      expect(c.campeon, 0);
      expect(c.exclusividad, 0);
      expect(c.patrocinio, 2);
      expect(c.esquina, 0);
      expect(kPrestigioNoRegional, kPrestigioLigaDeEntrada);
    });

    test('la marca oficial paga por veteranía, y más al campeón y al aspirante', () {
      expect(pagoMarcaOficial(1), 4000);
      expect(pagoMarcaOficial(5), 4500);
      expect(pagoMarcaOficial(12), 11000);
      expect(pagoMarcaOficial(25), 21000);
      expect(pagoMarcaOficial(3, aspirante: true), 32000);
      expect(pagoMarcaOficial(3, campeon: true), 42000);
    });

    test('la oferta de la tarjeta ya enseña bolsa y bonus, no solo el total', () {
      final m = _conOferta('KSV');
      final t = m.terminosDe(m.currentLeagueOffer!);
      expect(t.total, m.currentLeagueOffer!.purse);
      expect(t.bolsa, greaterThan(0));
      expect(t.bonus, greaterThan(0));
    });
  });

  group('la palanca', () {
    test('un invicto del top 5 con un agente de élite aprieta mucho más que un debutante', () {
      final fuerte = _conOferta('PFC', v: 15, d: 0, rank: 3)
        ..agentContract = AgentContract(agent: availableAgents.last, monthsRemaining: 12, monthsTotal: 12);
      fuerte.currentFighter.winStreak = 7;
      final flojo = _conOferta('PFC', v: 4, d: 5);
      final pf = fuerte.palancaPara(fuerte.currentLeagueOffer!);
      final pd = flojo.palancaPara(flojo.currentLeagueOffer!);
      expect(pf.valor, greaterThan(pd.valor + 30), reason: '${pf.valor} frente a ${pd.valor}');
      expect(pf.motivos.map((e) => e.$1), contains('Tu agente'));
    });

    test('en el primer contrato no hay con qué apretar', () {
      final m = _conOferta('AFL', v: 0, d: 0, primero: true);
      final p = m.palancaPara(m.currentLeagueOffer!);
      expect(p.valor, lessThanOrEqualTo(25));
      final mesa = m.mesaDe(m.currentLeagueOffer!);
      expect(mesa.puedenLevantarse, isFalse);
    });
  });

  group('la mesa', () {
    test('su propia oferta se firma a la primera; el máximo razonable, también', () {
      for (final liga in ['AFL', 'KSV', 'PFC', 'UFA']) {
        final m = _conOferta(liga, v: 10, d: 1, rank: 4);
        final mesa = m.mesaDe(m.currentLeagueOffer!).copia();
        expect(pulsoDe(mesa, mesa.oferta).firman, isTrue, reason: liga);
        final max = maximoRazonable(mesa);
        expect(excesoDe(mesa, max), lessThan(kExcesoQueFirman), reason: liga);
        proponer(mesa, max);
        expect(mesa.acuerdo, isTrue, reason: liga);
        expect(mesa.oferta.total, greaterThan(mesa.apertura.total), reason: '$liga: con palanca se saca más');
      }
    });

    test('pedir el triple tensa la mesa hasta que se levantan', () {
      final m = _conOferta('KSV');
      final mesa = m.mesaDe(m.currentLeagueOffer!);
      final abuso = mesa.oferta.copia()
        ..bolsa = mesa.oferta.bolsa * 3
        ..bonus = mesa.oferta.bonus * 3
        ..peleas = 1;
      final pulso = pulsoDe(mesa, abuso);
      expect(pulso.firman, isFalse);
      final (fin, _) = siInsistes(mesa, abuso);
      expect(fin, 'levantan');
      while (!mesa.cerrada) {
        m.proponerEnLaMesa(abuso);
      }
      expect(mesa.seLevantan, isTrue);
      expect(mesa.humor, 0);
    });

    test('el aviso dice lo que pasa: sin azar, la proyección es exacta', () {
      final m = _conOferta('ACL', v: 9, d: 2, rank: 8);
      final mesa = m.mesaDe(m.currentLeagueOffer!);
      final pedido = mesa.oferta.copia()
        ..bolsa = (mesa.oferta.bolsa * 1.5).round()
        ..prima = mesa.oferta.total;
      final (fin, rondas) = siInsistes(mesa, pedido);
      int n = 0;
      while (!mesa.cerrada) {
        proponer(mesa, pedido);
        n++;
      }
      expect(n, rondas);
      expect(mesa.acuerdo ? 'acuerdo' : (mesa.seLevantan ? 'levantan' : 'ultima'), fin);
    });

    test('la contraoferta nunca pasa de sus topes ni de lo que pueden pagar', () {
      final m = _conOferta('OKT', v: 12, d: 1, rank: 2);
      final mesa = m.mesaDe(m.currentLeagueOffer!);
      final t = topesDe(mesa);
      final pedido = mesa.oferta.copia()
        ..bolsa = mesa.oferta.bolsa * 4
        ..bonus = mesa.oferta.bonus * 4
        ..escalada = 25
        ..esquina = 3
        ..taquilla = 20;
      proponer(mesa, pedido);
      expect(mesa.oferta.bolsa, lessThanOrEqualTo(t.bolsa + 100));
      expect(mesa.oferta.total, lessThanOrEqualTo(t.techoTotal + 200));
      expect(mesa.oferta.escalada, lessThanOrEqualTo(t.escalada));
      expect(mesa.oferta.esquina, lessThanOrEqualTo(t.esquina));
      expect(mesa.oferta.taquilla, lessThanOrEqualTo(t.taquilla));
    });

    test('quitar la cláusula de campeón solo se lo dan a una estrella', () {
      final normal = _conOferta('UFA', v: 9, d: 2, rank: 9);
      final mesa = normal.mesaDe(normal.currentLeagueOffer!);
      expect(topesDe(mesa).campeonMin, 1);
      final sinClausula = mesa.oferta.copia()..campeon = 0;
      expect(excesoDe(mesa, sinClausula), greaterThan(0.8));
    });

    test('pedir más bonus y menos bolsa sale barato: el bonus solo se paga si ganas', () {
      final m = _conOferta('KSV', v: 6, d: 3);
      final mesa = m.mesaDe(m.currentLeagueOffer!);
      final o = mesa.oferta;
      final cambio = o.copia()
        ..bolsa = o.bolsa - 1000
        ..bonus = o.bonus + 2000;
      expect(excesoDe(mesa, cambio), lessThan(kExcesoQueFirman));
      final alReves = o.copia()
        ..bolsa = o.bolsa + 2000
        ..bonus = o.bonus - 1000;
      expect(excesoDe(mesa, alReves), greaterThan(excesoDe(mesa, cambio)));
    });

    test('en el primer contrato no se levantan: se acaban las rondas y queda su oferta', () {
      final m = _conOferta('AFL', v: 0, d: 0, primero: true);
      final mesa = m.mesaDe(m.currentLeagueOffer!);
      final abuso = mesa.oferta.copia()..bolsa = mesa.oferta.bolsa * 5;
      while (!mesa.cerrada) {
        proponer(mesa, abuso);
      }
      expect(mesa.seLevantan, isFalse);
      expect(mesa.ultimaOferta, isTrue);
    });
  });

  group('el agente', () {
    test('uno de élite cierra sin romper la mesa y saca más que la apertura', () {
      final m = _conOferta('PFC', v: 12, d: 1, rank: 4)
        ..agentContract = AgentContract(agent: availableAgents.last, monthsRemaining: 12, monthsTotal: 12);
      m.negociaTuAgente(EstiloAgente.dinero);
      final mesa = m.currentLeagueOffer!.mesa!;
      expect(mesa.cerrada, isTrue);
      expect(mesa.seLevantan, isFalse);
      expect(mesa.oferta.total, greaterThan(mesa.apertura.total));
    });

    test('sin agente no hay a quién delegar', () {
      final m = _conOferta('PFC');
      m.negociaTuAgente(EstiloAgente.dinero);
      expect(m.currentLeagueOffer!.mesa, isNull);
    });
  });

  group('lo firmado se cumple', () {
    Manager firmado(String liga, Contrato Function(Contrato) ajuste) {
      final m = _conOferta(liga, v: 8, d: 2);
      final mesa = m.mesaDe(m.currentLeagueOffer!);
      mesa.oferta = ajuste(mesa.oferta.copia());
      m.acceptLeagueOffer();
      _enCasa(m, true);
      return m;
    }

    Fighter rival(Manager m) => m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 6);

    test('perder cobra la bolsa; ganar, bolsa y bonus, y sube lo pactado', () {
      final m = firmado('KSV', (c) => c
        ..bolsa = 9000
        ..bonus = 6000
        ..escalada = 10
        ..taquilla = 0
        ..pruebas = true);
      expect(m.currentContractPurse, 15000);
      m.resolveProfessionalFight(
          opponent: rival(m), playerWon: false, isDraw: false, winMethod: 'DEC', round: 3,
          finalPurse: 15000, originalContractSize: 4);
      expect(m.cuentasDelAno['Bolsas'], 9000);
      expect(m.currentContractPurse, 15000, reason: 'perdiendo no sube');
      m.resolveProfessionalFight(
          opponent: rival(m), playerWon: true, isDraw: false, winMethod: 'DEC', round: 3,
          finalPurse: 15000, originalContractSize: 4);
      expect(m.cuentasDelAno['Bolsas'], 9000 + 15000);
      expect(m.currentContractPurse, 16500, reason: '+10% tras ganar');
    });

    test('la taquilla, las pruebas médicas y el viaje de la esquina', () {
      final m = firmado('AFL', (c) => c
        ..taquilla = 10
        ..pruebas = false
        ..esquina = 0);
      _enCasa(m, false);
      m.resolveProfessionalFight(
          opponent: rival(m), playerWon: true, isDraw: false, winMethod: 'DEC', round: 3,
          finalPurse: 800, originalContractSize: 4);
      expect(m.cuentasDelAno['Taquilla'], greaterThan(0));
      expect(m.cuentasDelAno['Médico'], -Manager.costePruebasMedicas(_liga('AFL')));
      expect(m.cuentasDelAno['Viajes'], -2 * Manager.costeDeViaje(_liga('AFL')));
    });

    test('en la UFA paga la marca oficial', () {
      final m = firmado('UFA', (c) => c);
      m.resolveProfessionalFight(
          opponent: rival(m), playerWon: false, isDraw: false, winMethod: 'DEC', round: 3,
          finalPurse: 20000, originalContractSize: 4);
      expect(m.cuentasDelAno['Patrocinios'], 4000);
    });

    test('la prima se cobra al firmar, menos la comisión del agente', () {
      final m = _conOferta('PFC', v: 12, d: 0)
        ..agentContract = AgentContract(agent: availableAgents[1], monthsRemaining: 12, monthsTotal: 12);
      m.mesaDe(m.currentLeagueOffer!).oferta.prima = 10000;
      m.acceptLeagueOffer();
      expect(m.cuentasDelAno['Primas de firma'], 10000 - 10000 * availableAgents[1].feePercentage ~/ 100);
    });

    test('la cláusula de campeón alarga el contrato a quien acaba con el cinturón, si sigue', () {
      final m = firmado('KSV', (c) => c..campeon = 1);
      m.currentFighter.rank = 0;
      m.fightsLeftOnContract = 0;
      m.evaluateContractRenewal(4);
      // No se ejerce sola: decides tú (test/clausula_campeon_test.dart).
      expect(m.clausulaPendiente, isTrue);
      m.aceptarClausulaDeCampeon();
      expect(m.fightsLeftOnContract, 1);
      expect(m.currentLeague?.acronym, 'KSV');
    });

    test('sin la cláusula, el campeón llega al final del contrato como cualquiera', () {
      final m = firmado('KSV', (c) => c..campeon = 0);
      m.currentFighter.rank = 0;
      m.fightsLeftOnContract = 0;
      m.evaluateContractRenewal(4);
      expect(m.fightsLeftOnContract, 0);
    });

    test('la negociación exclusiva: quien deja ir la renovación no recibe otras ofertas', () {
      final m = firmado('KSV', (c) => c..exclusividad = 60);
      m.currentLeagueOffer = LeagueOffer(_liga('KSV'), 3, 15000, isRenewal: true);
      m.currentLeague = null;
      m.declineLeagueOffer();
      expect(m.exclusivaDe, 'KSV');
      expect(m.exclusivaHasta, m.currentAbsWeek + 30);
    });

    test('tus marcas, sin poder salir en la jaula, pagan menos', () {
      expect(firmado('KSV', (c) => c..patrocinio = 0).multiplicadorDeMarcas, 0.8);
      expect(firmado('KSV', (c) => c..patrocinio = 2).multiplicadorDeMarcas, 1.0);
    });
  });

  test('la mesa y el contrato sobreviven a guardar y cargar', () async {
    final m = _conOferta('ACL', v: 9, d: 1);
    final mesa = m.mesaDe(m.currentLeagueOffer!);
    proponer(mesa, mesa.oferta.copia()..bolsa = mesa.oferta.bolsa * 2);
    // Con 80 o más de prestigio la cláusula de campeón viene de serie.
    m.contrato = aperturaDeContrato(liga: 'KSV', prestigio: 85, peleas: 3, total: 15000, tieneTitulo: true);
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    final otra = c.currentLeagueOffer!.mesa!;
    expect(otra.ronda, 1);
    expect(otra.humor, mesa.humor);
    expect(otra.oferta.bolsa, mesa.oferta.bolsa);
    expect(otra.registro, mesa.registro);
    expect(c.contrato!.escalada, m.contrato!.escalada);
    expect(c.contrato!.campeon, 1);
  });
  // El jugador: "la UFC al principio que sea poco flexible; si vas ganando,
  // que te suban".
  group('la UFA con el novato', () {
    test('al novato apenas le deja palanca, aunque venga invicto', () {
      final m = _conOferta('UFA', v: 12, d: 0, rank: 1)
        ..agentContract = AgentContract(agent: availableAgents.last, monthsRemaining: 12, monthsTotal: 12);
      m.currentFighter.winStreak = 12;
      final p = m.palancaPara(m.currentLeagueOffer!);
      expect(p.valor, 20);
      expect(p.motivos.map((e) => e.$1), contains('Novato en la UFA: firmas lo que te dan'));
      final mesa = m.mesaDe(m.currentLeagueOffer!);
      expect(topesDe(mesa).prima, 0, reason: 'al novato no le dan prima');
      expect(topesDe(mesa).bolsa, lessThanOrEqualTo((mesa.apertura.bolsa * 1.13).round()));
    });

    test('con tres victorias seguidas y ranking, te ofrece un contrato mejor antes de tiempo', () {
      final m = _conOferta('UFA', v: 12, d: 1);
      m.acceptLeagueOffer();
      _enCasa(m, true);
      final purse = m.currentContractPurse;
      final rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 9);
      for (int i = 0; i < 3; i++) {
        m.currentFighter.rank = 10;
        m.currentLeagueOffer = null;
        m.fightsLeftOnContract = 4;
        m.resolveProfessionalFight(
            opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC', round: 3,
            finalPurse: purse, originalContractSize: 4);
      }
      final o = m.currentLeagueOffer;
      expect(o?.anticipada, isTrue);
      expect(o!.purse, greaterThan(m.currentContractPurse));
      // Si no lo firmas, sigues con el tuyo y sin castigo.
      m.declineLeagueOffer();
      expect(m.currentLeague?.acronym, 'UFA');
      expect(m.fightsLeftOnContract, greaterThan(0));
      expect(m.exclusivaDe, isNull);
    });

    // Aviso del jugador: "firmo 4 peleas con la UFC y cada vez que gano la
    // pelea me ofrecen un nuevo contrato".
    test('firmar el contrato nuevo y seguir ganando no trae otro en cada victoria', () {
      final m = _conOferta('UFA', v: 12, d: 1);
      m.acceptLeagueOffer();
      _enCasa(m, true);
      final rival = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 9);
      int ofertas = 0;
      for (int i = 0; i < 8; i++) {
        m.currentFighter.rank = 10;
        if (m.fightsLeftOnContract < 2) m.fightsLeftOnContract = 4;
        m.resolveProfessionalFight(
            opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC', round: 3,
            finalPurse: m.currentContractPurse, originalContractSize: 4);
        if (m.currentLeagueOffer?.anticipada == true) {
          ofertas++;
          m.acceptLeagueOffer();
        }
      }
      // Ocho victorias seguidas: una oferta al llegar a tres en el contrato, y
      // otra solo tras otras tres en el nuevo.
      expect(ofertas, 2);
    });
  });
}
