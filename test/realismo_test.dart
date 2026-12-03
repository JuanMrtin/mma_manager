// Veinte más de realismo, cinco por oficio (lib/realismo.dart). Aviso del
// jugador: "haz todos menos el 3: que te castiguen si fallas mucho pero que no
// te rescindan salvo un caso extremo, que no des 4 o 5 veces".
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/agencia_pro.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/establo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/pelea_rapida.dart';
import 'package:mma_manager/realismo.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/sede.dart';
import 'package:mma_manager/world_sim.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _lw = 'Lightweight (155 lbs)';

Fighter _f(String n, {int nivel = 70, String peso = _lw}) => Fighter(
      name: n, nickname: '', age: 30, weightClass: peso,
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 75,
    )
      ..wins = 12
      ..losses = 2;

Manager _en(String acr, {bool retirado = false}) {
  final l = availableLeagues.firstWhere((x) => x.acronym == acr);
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..isRetired = retirado
    ..firstLeagueOfferSent = true
    ..currentLeague = l
    ..fightsLeftOnContract = 20
    ..contractSize = 20
    ..currentContractPurse = l.basePurse
    ..money = 400000
    ..mercadoVivo = false;
  m.currentLeagueOffer = null;
  return m;
}

Fighter _rival(Manager m, String acr) =>
    m.mundo.firstWhere((f) => f.weightClass == _lw && f.leagueTag == acr && f.rank >= 3 && f.rank <= 10);

/// Un cuerpo que da el peso ligero sin cortar.
void _enSuPeso(Manager m) => m.currentFighter
  ..currentWeightKg = 69
  ..masaMagraKg = 62
  ..techoMagraKg = 70;

/// Falla el peso a propósito con una pelea firmada; si el rival no acepta, la
/// pelea se cae. Devuelve el texto del pesaje.
String _fallarElPeso(Manager m, Fighter rival) {
  m
    ..clearWeightCutEffects()
    ..fallosDePeso = 0
    ..subidaObligada = false
    ..injuredWeeks = 0;
  m.currentFighter.weightClass = _lw;
  m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 10000);
  return m.attemptWeightCut(2);
}

void main() {
  group('peleador: el cuerpo', () {
    test('estatura, envergadura y guardia salen del nombre y tienen sentido', () {
      final m = _en('UFA');
      final List<Fighter> todos = m.mundo.take(2000).toList();
      for (final f in todos) {
        expect(estaturaDe(f), estaturaDe(f), reason: 'siempre la misma');
        expect(estaturaDe(f), inInclusiveRange(150, 205));
        expect(envergaduraDe(f) - estaturaDe(f), inInclusiveRange(-3, 10));
      }
      final double zurdos = todos.where(esZurdo).length / todos.length;
      expect(zurdos, inInclusiveRange(0.12, 0.28), reason: 'uno de cada cinco');
      final pesados = todos.where((f) => f.weightClass.startsWith('Heavyweight'));
      final moscas = todos.where((f) => f.weightClass.startsWith('Flyweight'));
      if (pesados.isNotEmpty && moscas.isNotEmpty) {
        double media(Iterable<Fighter> l) => l.map(estaturaDe).reduce((a, b) => a + b) / l.length;
        expect(media(pesados), greaterThan(media(moscas) + 15));
      }
    });

    test('la envergadura y la guardia cuentan en el pesaje y en el mundo', () {
      final m = _en('UFA');
      final rival = _rival(m, 'UFA');
      // El mundo: alcance y guardia suman al nivel.
      final Fighter a = _f('Largo'), b = _f('Corto');
      expect(ventajaFueraDelNivel(a, b) - ventajaFueraDelNivel(b, a),
          closeTo(alcanceYGuardiaEnElMundo(a, b) - alcanceYGuardiaEnElMundo(b, a), 1e-9));
      // El pesaje: el golpeo de esta noche cambia lo que diga el cruce.
      m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 10000);
      final int antes = m.currentFighter.striking;
      final int esperado = ventajaDeAlcance(m.currentFighter, rival) + ventajaDeGuardia(m.currentFighter, rival);
      _enSuPeso(m);
      final String t = m.attemptWeightCut(0);
      if (m.scheduledFight != null && m.peleaTocado == 0) {
        expect(m.modsDeCorte['striking'] ?? 0, esperado);
        if (esperado != 0) expect(t, contains('golpeo'));
      }
      m.clearWeightCutEffects();
      expect(m.currentFighter.striking, antes);
    });
  });

  group('peleador: lesionado a escondidas', () {
    test('callar y pelear tocado, o decirlo y que se caiga', () {
      final m = _en('UFA');
      final rival = _rival(m, 'UFA');
      m.scheduledFight = ScheduledFight(rival, m.week + 2, m.month, m.year, 10000);
      m.lesionPorDecidir = 3;
      m.pendingEvent = m.eventoDeLesionOculta();
      expect(m.pendingEvent!.onOptionA(m), contains('tocado'));
      expect(m.peleaTocado, 3);
      expect(m.scheduledFight, isNotNull);
      expect(m.injuredWeeks, 0, reason: 'nadie lo sabe: no hay baja que tire la pelea');

      // Decirlo: se cae la pelea y te curas.
      final m2 = _en('UFA');
      m2.scheduledFight = ScheduledFight(rival, m2.week + 2, m2.month, m2.year, 10000);
      m2.lesionPorDecidir = 3;
      expect(m2.esconderLesion(false), contains('Se cae'));
      expect(m2.scheduledFight, isNull);
      expect(m2.injuredWeeks, 3);
    });

    test('la revisión médica a veces lo ve; si no, se pelea con menos', () {
      int vistos = 0, tocados = 0;
      for (int i = 0; i < 60; i++) {
        final m = _en('UFA');
        final rival = _rival(m, 'UFA');
        m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 10000);
        m.peleaTocado = 4;
        _enSuPeso(m);
        final String t = m.attemptWeightCut(0);
        if (m.scheduledFight == null && t.contains('MÉDICO')) {
          vistos++;
          expect(m.injuredWeeks, greaterThanOrEqualTo(6));
        } else if (m.scheduledFight != null) {
          tocados++;
          // El golpeo solo lo tocan la lesión, el alcance y la guardia.
          expect(m.modsDeCorte['striking'] ?? 0,
              -castigoPorPelearTocado(4) + ventajaDeAlcance(m.currentFighter, rival) + ventajaDeGuardia(m.currentFighter, rival));
          expect(t, contains('peleas tocado'));
        }
      }
      expect(vistos, greaterThan(3));
      expect(tocados, greaterThan(vistos));
    });
  });

  group('peleador: el peso con memoria', () {
    test('castigos que suben y rescisión solo al quinto', () {
      final m = _en('AFL');
      final rival = _rival(m, 'AFL');
      int fallos = 0;
      for (int i = 0; i < 4; i++) {
        _fallarElPeso(m, rival);
        fallos++;
        expect(m.fallosConLaPromotora['AFL'], fallos);
        expect(m.currentLeague?.acronym, 'AFL', reason: 'no rescinden hasta el quinto');
        if (m.scheduledFight != null) {
          expect(m.activePursePenalty, 30 + multaExtraPorReincidir(fallos));
        }
        if (fallos >= 3) expect(m.sinTituloPorPeso, isTrue);
        m.scheduledFight = null;
      }
      expect(m.buzon.any((x) => x.texto.contains('último aviso')), isTrue);
      // El quinto: sin pelea en pie, rescinden en el acto.
      m.scheduledFight = null;
      m.fallosConLaPromotora['AFL'] = 4;
      _fallarElPeso(m, rival);
      if (m.scheduledFight != null) {
        expect(m.rescisionPendiente, isTrue);
        m.resolveProfessionalFight(
          opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC',
          round: 3, finalPurse: 1000, originalContractSize: 20,
        );
      }
      expect(m.currentLeague, isNull);
      expect(m.rescisionPendiente, isFalse);
    });

    test('sin título hasta dar el peso dos veces seguidas', () {
      final m = _en('AFL');
      final rival = _rival(m, 'AFL');
      m.sinTituloPorPeso = true;
      final Fighter campeon = m.mundo.firstWhere((f) => f.leagueTag == 'AFL' && f.weightClass == _lw && f.rank == 0);
      // La promotora no te da al campeón.
      m.currentFighter.rank = 1;
      for (int i = 0; i < 20; i++) {
        final o = m.ofertaDeUltimaHora(Random(i));
        if (o != null) expect(o.opponent.rank, isNot(0));
      }
      expect(campeon.rank, 0);
      for (int i = 0; i < 2; i++) {
        m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 10000);
        m.clearWeightCutEffects();
        _enSuPeso(m);
        m.attemptWeightCut(0);
      }
      expect(m.pesosBuenosSeguidos, 2);
      expect(m.sinTituloPorPeso, isFalse);
    });
  });

  group('peleador: ropa e idioma', () {
    test('la ropa de las grandes: marcas al 75% y pago por pelea', () {
      final m = _en('UFA');
      expect(m.multiplicadorDeMarcas, lessThanOrEqualTo(kMarcasConRopaOficial));
      final m2 = _en('AFL');
      expect(m2.multiplicadorDeMarcas, greaterThan(kMarcasConRopaOficial));
      expect(pagoPorVestimenta(1), 4000);
      expect(pagoPorVestimenta(30), 30000);
      expect(pagoPorVestimenta(2, campeon: true), 40000);
      expect(pagoPorVestimenta(1, liga: 'PFC'), lessThan(pagoPorVestimenta(1)));

      final rival = _rival(m, 'UFA');
      m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 10000);
      final int dinero = m.money;
      m.resolveProfessionalFight(
        opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC',
        round: 3, finalPurse: 0, originalContractSize: 20,
      );
      expect(m.buzon.any((x) => x.texto.contains('ropa oficial')), isTrue);
      expect(m.money, greaterThan(dinero - 5000));
    });

    test('pelear fuera sin el idioma, y aprenderlo', () {
      final m = _en('UFA');
      expect(m.hablasIdioma(kEspanol), isTrue, reason: 'el de casa');
      expect(m.hablasIdioma(kIngles), isFalse);
      expect(m.apuntarseAClases(kIngles), contains('academia'));
      for (int i = 0; i < 12 && m.claseDeIdioma != null; i++) {
        m.mesDelPeleadorRealista();
      }
      expect(m.hablasIdioma(kIngles), isTrue);
      expect(m.claseDeIdioma, isNull);
      expect(idiomaDe('Brasil'), kPortugues);
      expect(seguidoresPorIdioma(hablas: true), greaterThan(seguidoresPorIdioma(hablas: false)));

      // Sin portugués, en Brasil: traductor.
      final rival = _rival(m, 'UFA');
      m.scheduledFight =
          ScheduledFight(rival, m.week, m.month, m.year, 10000, sede: Sede('Río de Janeiro', 'Brasil', husoDe('Brasil')));
      m.resolveProfessionalFight(
        opponent: rival, playerWon: true, isDraw: false, winMethod: 'DEC',
        round: 3, finalPurse: 1000, originalContractSize: 20,
      );
      expect(m.buzon.any((x) => x.texto.contains('traducción')), isTrue);
    });
  });

  group('entrenador', () {
    Manager entrenador() {
      final m = _en('WOW');
      m.retire('Se retira', voluntaria: true);
      m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(5)).first);
      m.entrenador!.victorias = 30;
      m.companeros
        ..clear()
        ..addAll([
          for (final f in m.mundo)
            if (f.rank >= 1 && f.rank <= 15 && ligaDeEtiqueta(f.leagueTag) == 'WOW' && f.weightClass == _lw) f.name,
        ].take(2));
      return m;
    }

    test('dos del establo en el mismo peso: aceptar, subir o negarse', () {
      final m = entrenador();
      final List<String> dos = [...m.companeros];
      expect(dos.length, 2);
      m.cruceDelEstablo = CruceEnElEstablo(dos[0], dos[1], 'WOW', mesAbsoluto(m.year, m.month));
      final int quimica = m.quimica;
      expect(m.responderAlCruce(RespuestaAlCruce.aceptar), contains('Cobras de los dos'));
      expect(m.quimica, quimica - kQuimicaPorCruce);
      final PeleaDelEstablo p = m.agendaDelEstablo.firstWhere((x) => x.peleador == dos[0]);
      expect(p.rival, dos[1]);
      final int dinero = m.money;
      m.resolverPeleaDelEstablo(p, rng: Random(3));
      expect(m.money, greaterThan(dinero), reason: 'cobras de los dos');

      m.cruceDelEstablo = CruceEnElEstablo(dos[0], dos[1], 'WOW', mesAbsoluto(m.year, m.month));
      expect(m.responderAlCruce(RespuestaAlCruce.cambiarDePeso), contains('sube'));
      expect(m.delMundo(dos[1])!.weightClass, isNot(_lw));
    });

    test('amateur, becas, marca y visados', () {
      final m = entrenador();
      final Fighter nuevo = _f('Chaval', nivel: 62)
        ..wins = 0
        ..losses = 0;
      m.mundo.add(nuevo);
      m.companeros.add(nuevo.name);
      expect(m.paraElAmateur().map((f) => f.name), contains('Chaval'));
      final String t = m.inscribirEnElAmateur('Chaval', rng: Random(1));
      expect(t, isNotEmpty);
      expect(m.amateur['Chaval'], isNotNull);
      expect(m.inscribirEnElAmateur('Chaval'), contains('hace nada'));
      expect(rondasGanadasEnElAmateur(90, Random(2)), greaterThanOrEqualTo(rondasGanadasEnElAmateur(40, Random(2))));

      expect(m.becar('Chaval', true), contains('becado'));
      m.gimnasio['Chaval']?.animo = 0;
      expect(m.becados, contains('Chaval'));

      m.ofertaDeMarcaDelGimnasio = kMarcasDeGimnasio.first;
      expect(m.responderAMarcaDelGimnasio(true), contains('patrocina'));
      expect(m.marcaDelGimnasio, kMarcasDeGimnasio.first);

      final Fighter fuera = m.mundo.firstWhere((f) => necesitaVisado(m.paisDe(f), m.paisDelJugador) && !m.esCompanero(f.name));
      m.entrenador!.victorias = 200;
      final String fichado = m.ficharParaElEstablo(fuera);
      if (m.esCompanero(fuera.name)) {
        expect(fichado, contains('visado'));
        expect(m.sinVisado(fuera.name), isTrue);
        expect(m.contratarGestor(fuera.name), contains('gestor'));
      }
      expect(necesitaVisado('Portugal', 'España'), isFalse);
      expect(necesitaVisado('Brasil', 'España'), isTrue);
    });
  });

  group('promotor', () {
    test('asociación, piratería, ranking, estelar y ropa', () {
      final m = _en('WOW', retirado: true);
      m.empezarComoPromotor();
      final p = m.segundaVida!.promotora!..prestigio = 60;
      m.peticionDeLaAsociacion = true;
      expect(m.responderALaAsociacion(RespuestaALaAsociacion.ignorar), contains('huelga'));
      expect(m.enHuelga, isTrue);
      m.peticionDeLaAsociacion = true;
      expect(m.responderALaAsociacion(RespuestaALaAsociacion.aceptar), contains('8%'));
      expect(m.subidaPorLaAsociacion, 8);

      expect(perdidaPorPirateria(servicio: true), lessThan(perdidaPorPirateria(servicio: false)));
      expect(m.cambiarAntipirateria(true), contains('antipiratería'));

      expect(demandaPorCredibilidad(100), greaterThan(demandaPorCredibilidad(0)));
      final Fighter a = _f('Uno'), b = _f('Dos', nivel: 60);
      expect(puntosParaElRanking(a, 3), greaterThan(puntosParaElRanking(b, 0)));

      m.ofertaDeRopa = 'Titán Gear';
      expect(m.responderAlAcuerdoDeRopa(true), contains('Titán Gear'));
      expect(m.marcaDeRopa, 'Titán Gear');
      expect(pagoDelAcuerdoDeRopa(60, 10), greaterThan(0));
      expect(p.prestigio, 60);
    });
  });

  group('agente', () {
    test('tentaciones, licencias, ley, agenda y retirada', () {
      final m = _en('WOW', retirado: true);
      m.empezarComoManager();
      final a = m.segundaVida!.agencia!;
      final Fighter f = m.mundo.firstWhere((x) => ligaDeEtiqueta(x.leagueTag) == 'WOW' && x.rank >= 1 && x.rank <= 5);
      a.representados[f.name] = Representado(desde: mesAbsoluto(m.year, m.month), comision: 25);
      final rep = a.representados[f.name]!;

      final t = Tentacion(f.name, kAgenciasRivales.first, mesAbsoluto(m.year, m.month));
      m.tentaciones.add(t);
      expect(m.responderATentacion(t, RespuestaATentacion.rebajarComision), contains('22%'));
      expect(rep.comision, 22);
      expect(m.tentaciones, isEmpty);

      expect(m.sacarLicencia('Brasil'), contains('Brasil'));
      expect(m.licenciasDeAgente, contains('Brasil'));

      expect(satisfaccionPorTransparencia(5000, 10000), lessThan(0));
      expect(satisfaccionPorTransparencia(20000, 10000), greaterThan(0));

      final o1 = OfertaDePelea(f.name, 'X', 'WOW', 1000, mesAbsoluto(m.year, m.month) + 1);
      final o2 = OfertaDePelea('Otro', 'Y', 'WOW', 1000, mesAbsoluto(m.year, m.month) + 1);
      expect(m.acompanar(o1), contains('Irás'));
      expect(m.acompanar(o2), contains('dos sitios'));
      expect(m.vasA(o1), isTrue);

      expect(m.planDeRetirada(f.name, true), contains('Plan'));
      expect(famaPorLaRetirada(conPlan: true), greaterThan(famaPorLaRetirada(conPlan: false)));
      expect(agenciaRivalDe(f), agenciaRivalDe(f));
      expect(valorDeMercado(f), greaterThan(0));
    });
  });

  test('todo se guarda', () async {
    SharedPreferences.setMockInitialValues({});
    final m = _en('UFA');
    m
      ..peleaTocado = 2
      ..fallosConLaPromotora = {'UFA': 3}
      ..sinTituloPorPeso = true
      ..idiomas = {kIngles: 40}
      ..claseDeIdioma = kIngles
      ..cruceDelEstablo = const CruceEnElEstablo('A', 'B', 'WOW', 5)
      ..amateur = {'A': PalmaresAmateur(victorias: 4, oros: 1)}
      ..becados = {'A'}
      ..marcaDelGimnasio = 'Titán Gear'
      ..visadoHasta = {'B': 999}
      ..huelgaHasta = 77
      ..antipirateria = true
      ..credibilidadDelRanking = 41
      ..marcaDeRopa = 'Brava Sport'
      ..tentaciones = [const Tentacion('A', 'Cumbre Sports', 3)]
      ..licenciasDeAgente = {'EE.UU.'}
      ..acompanadas = {'A|9'}
      ..planesDeRetirada = {'A'}
      ..lesionPorDecidir = 2;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.peleaTocado, 2);
    expect(c.fallosConLaPromotora, {'UFA': 3});
    expect(c.sinTituloPorPeso, isTrue);
    expect(c.idiomas[kIngles], 40);
    expect(c.claseDeIdioma, kIngles);
    expect(c.cruceDelEstablo?.b, 'B');
    expect(c.amateur['A']?.oros, 1);
    expect(c.becados, {'A'});
    expect(c.marcaDelGimnasio, 'Titán Gear');
    expect(c.visadoHasta['B'], 999);
    expect(c.huelgaHasta, 77);
    expect(c.antipirateria, isTrue);
    expect(c.credibilidadDelRanking, 41);
    expect(c.marcaDeRopa, 'Brava Sport');
    expect(c.tentaciones.single.agencia, 'Cumbre Sports');
    expect(c.licenciasDeAgente, {'EE.UU.'});
    expect(c.acompanadas, {'A|9'});
    expect(c.planesDeRetirada, {'A'});
    expect(c.lesionPorDecidir, 2);
    expect(c.pendingEvent?.title, 'UNA LESIÓN A DÍAS DE LA PELEA', reason: 'se vuelve a preguntar');
  });
}
