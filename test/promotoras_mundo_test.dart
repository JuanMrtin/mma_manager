// Las promotoras por dentro (lib/promotoras_del_mundo.dart y
// lib/promotoras_de_la_partida.dart): sus cuentas, por qué cierran, lo que
// recuerdan de ti y que lo que dice cada decisión, pasa.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/archivo.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/memoria.dart';
import 'package:mma_manager/mercado.dart';
import 'package:mma_manager/negociacion.dart';
import 'package:mma_manager/promotoras_de_la_partida.dart';
import 'package:mma_manager/promotoras_del_mundo.dart';
import 'package:mma_manager/realismo_config.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta;
import 'package:shared_preferences/shared_preferences.dart';

League _liga(String acr) => availableLeagues.firstWhere((l) => l.acronym == acr);

Future<Manager> _abrir({String liga = 'OKT', int rango = 4}) async {
  sembrarAzar(5);
  final bytes = File('test/partidas/v8/peleador.json.gz').readAsBytesSync();
  SharedPreferences.setMockInitialValues((jsonDecode(utf8.decode(gzip.decode(bytes))) as Map).cast<String, Object>());
  final m = (await SaveGame.load())!
    ..pendingEvent = null
    ..currentOffer = null
    ..scheduledFight = null
    ..currentLeagueOffer = null
    ..currentLeague = _liga(liga)
    ..fightsLeftOnContract = 2
    ..currentContractPurse = 20000
    ..contrato = Contrato(peleas: 3, bolsa: 10000, bonus: 10000)
    ..injuredWeeks = 0;
  m.currentFighter.rank = rango;
  m.aplicarLigas();
  m.promotorasDelMundo;
  m.mesDeLasPromotoras();
  m.pendingEvent = null;
  return m;
}

PromotoraViva _casa(Manager m, [String acr = 'OKT']) => m.promotoras.casas[acr]!;

void _hundir(PromotoraViva p) => p
  ..caja = 40
  ..rojos = 8
  ..deuda = 100;

int _plantilla(Manager m, String acr) => m.mundo.where((f) => ligaDeEtiqueta(f.leagueTag) == acr).length;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  tearDown(() => sembrarAzar(null));

  test('cada una tiene dueño, director y una manera de ser, y se guarda entera', () async {
    final m = await _abrir();
    expect(m.promotoras.casas.length, greaterThan(30));
    expect(m.promotoras.casas.values.map((p) => p.estrategia).toSet().length, 5);
    for (final p in m.promotoras.casas.values) {
      expect(p.director, isNotEmpty);
      expect(p.director, isNot(p.nombreDelDueno));
      expect(m.delMundo(p.director), isNull, reason: 'no es un peleador');
    }
    _casa(m)
      ..roces['KSV'] = 44
      ..aliadas.add('LGA')
      ..cancelo = 7;
    m.loTuyoCon('AFL')
      ..saldo = -20
      ..salida = Salida.teEcharon;
    m.promotoras
      ..palabra = ('KSV', m.mesDeHoy + 9)
      ..aplazada = true
      ..pendientes.add((org: 'OKT', cuanto: 9000, mes: m.mesDeHoy + 3, parte: true));
    final String antes = jsonEncode(m.promotoras.toJson());
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(jsonEncode(c.promotoras.toJson()), antes);
  });

  test('sin tele y sin llenar, las cuentas no salen; con las dos, sí', () {
    PromotoraViva p({int tele = 24, double publico = 50}) => PromotoraViva('X',
        estrategia: Estrategia.deCasa, dueno: DuenoDeLiga.familia, nombreDelDueno: 'A', director: 'B', directorDesde: 0, publico: publico, tele: tele);
    expect(entraAlMes(p(), 50) - saleAlMes(p()), inInclusiveRange(-2, 2));
    expect(entraAlMes(p(tele: 0), 50), lessThan(saleAlMes(p()) - 15));
    expect(entraAlMes(p(publico: 40), 50), lessThan(saleAlMes(p()) - 10));
    expect(entraAlMes(p(publico: 58), 50), greaterThan(saleAlMes(p()) + 8));
  });

  test('cierra por un motivo, y el motivo queda escrito con lo que lo provocó', () async {
    final m = await _abrir(liga: 'UFA');
    // Se queda sin tele y se le acaba el dinero, hasta que algo pasa.
    final p = _casa(m)
      ..tele = 1
      ..teleHasta = 0
      ..publico = 26
      ..caja = 60
      ..deuda = 700
      ..rojos = 9;
    bool pasa = false;
    for (int i = 0; i < 60 && !pasa; i++) {
      p
        ..publico = min(p.publico, 26)
        ..caja = min(p.caja, 20)
        ..rojos = max(p.rojos, 9)
        ..deuda = max(p.deuda, 700);
      m.pasarElMes();
      m.pendingEvent = null;
      pasa = m.archivo.hechos.any((h) => h.org == 'OKT' && const {'quiebra', 'fusion', 'fondo', 'dueno'}.contains(h.datos['que']));
    }
    expect(pasa, isTrue);
    final Hecho h = m.archivo.hechos.lastWhere((h) => h.org == 'OKT' && const {'quiebra', 'fusion', 'fondo', 'dueno'}.contains(h.datos['que']));
    expect(MotivoDeLiga.values.map((x) => x.name), contains(h.datos['por']));
    expect(m.contarDeLaPromotora(h), contains('·'), reason: 'se cuenta el porqué');
  });

  test('ninguna zona se queda vacía y las que sostienen la carrera no caen', () async {
    final m = await _abrir(liga: 'UFA');
    for (final l in availableLeagues.toList()) {
      if (puedeDesaparecer(l, m.ligaActiva)) m.quebrarLiga(l);
    }
    for (final e in kMinimoPorZona.entries) {
      final int hay = availableLeagues
          .where((l) => l.acronym != 'IMAF' && l.acronym != 'DWC' && zonaDeLaLiga(l.region) == e.key && m.ligaActiva(l))
          .length;
      expect(hay, greaterThanOrEqualTo(1), reason: e.key);
    }
    for (final a in kLigasProtegidas) {
      expect(m.ligaActiva(_liga(a)), isTrue, reason: a);
    }
    expect(availableLeagues.where((l) => !m.ligaActiva(l)).length, lessThanOrEqualTo(kLigasCerradasALaVez));
  });

  test('el dinero manda: quien no lo tiene ficha menos, paga menos y no llama', () async {
    final m = await _abrir(liga: 'UFA');
    final p = _casa(m);
    p
      ..caja = 1100
      ..rojos = 0
      ..deuda = 0;
    expect(m.bolsilloDeLasPromotoras['OKT'], greaterThan(1));
    expect(m.loQuePagaHoy(_liga('OKT')), greaterThan(1));
    _hundir(p);
    expect(saludDe(p), SaludDeLiga.enLasUltimas);
    expect(m.bolsilloDeLasPromotoras['OKT'], 0.5);
    expect(m.loQuePagaHoy(_liga('OKT')), lessThan(0.9));
    expect(m.teLlamarian(_liga('OKT')), isFalse);
  });

  test('cada una ve a gente distinta', () {
    final joven = Fighter(
        name: 'J', nickname: '', age: 21, weightClass: 'Lightweight (155 lbs)', striking: 60, grappling: 60, submissions: 60, takedownDefense: 60,
        power: 60, cardio: 60, chin: 60, discipline: 60, injuryProneness: 60, fightIq: 60, charisma: 40);
    final cara = Fighter(
        name: 'C', nickname: '', age: 33, weightClass: 'Lightweight (155 lbs)', striking: 60, grappling: 60, submissions: 60, takedownDefense: 60,
        power: 60, cardio: 60, chin: 60, discipline: 60, injuryProneness: 60, fightIq: 60, charisma: 92);
    double ve(Estrategia e, Fighter f, [String r = 'A']) => loQueVeEn(e, f, suRegion: r, region: 'A');
    expect(ve(Estrategia.cantera, joven), greaterThan(ve(Estrategia.cantera, cara)));
    expect(ve(Estrategia.estrellas, cara), greaterThan(ve(Estrategia.estrellas, joven)));
    expect(ve(Estrategia.deCasa, joven), greaterThan(ve(Estrategia.deCasa, joven, 'B')));
  });

  group('lo tuyo con ellas', () {
    test('lo que haces allí se queda cuando te vas, y lo recuerdan al volver', () async {
      final m = await _abrir();
      final l = _liga('OKT');
      m.currentFighter.history.insertAll(0, [
        FightRecord(opponentName: 'Uno', result: 'W', method: 'KO', round: 1, leagueName: l.name, ano: m.year, mes: 1),
        FightRecord(opponentName: 'Dos', result: 'W', method: 'DEC', round: 3, leagueName: l.name, ano: m.year, mes: 2),
      ]);
      m.loTuyoCon('OKT').saldo = 60;
      m.promotoras.tuya = 'OKT';
      m.currentLeague = _liga('KSV');
      m.mesDeLasPromotoras();
      expect(m.promotoras.contigo['OKT']!.salida, Salida.porContrato);
      final double como = m.promotoras.contigo['OKT']!.saldo;
      expect(como, greaterThan(50));
      for (int i = 0; i < 30; i++) {
        m.month++;
        if (m.month > 12) {
          m.month = 1;
          m.year++;
        }
        m.mesDeLasPromotoras();
        m.pendingEvent = null;
      }
      expect(m.promotoras.contigo['OKT']!.saldo, como, reason: 'el tiempo no lo borra');
      final paso = m.tuPasoPor(l);
      expect(paso.g, greaterThanOrEqualTo(2));
      m.currentLeague = l;
      m.mesDeLasPromotoras();
      expect(m.archivo.de(m.tuId).last.datos['que'], 'vuelves');
      expect(m.tuPasoPor(l), paso, reason: 'el historial no empieza de cero');
    });

    test('faltar a tu palabra se paga, y cumplirla se agradece', () async {
      final m = await _abrir();
      m.promotoras.palabra = ('KSV', m.mesDeHoy + 20);
      expect(m.laQueTeEspera?.acronym, 'KSV');
      m.currentLeague = _liga('AMK');
      m.mesDeLasPromotoras();
      expect(m.promotoras.palabra, isNull);
      expect(m.loTuyoCon('KSV').saldo, lessThan(-30));
      m.promotoras.palabra = ('CWL', m.mesDeHoy + 20);
      m.currentLeague = _liga('CWL');
      m.mesDeLasPromotoras();
      expect(m.loTuyoCon('CWL').saldo, greaterThan(8));
    });

    test('la bolsa aplazada se cobra después, y si cierran, no', () async {
      for (final cierra in [false, true]) {
        final m = await _abrir();
        m.promotoras.aplazada = true;
        // Lo que se cobra por cumplir una meta es otra cosa.
        m.objetivos.clear();
        final int antes = m.money;
        final Fighter r = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 8);
        m.resolveProfessionalFight(
            opponent: r, playerWon: true, isDraw: false, winMethod: 'DEC', round: 3, finalPurse: 16000, originalContractSize: 3);
        expect(m.cuentasDelAno['Bolsa aplazada'], -16000);
        expect(m.money - antes, lessThan(6000), reason: 'esa noche no se cobra');
        expect(m.promotoras.pendientes.single.cuanto, 16000);
        if (cierra) {
          m.quebrarLiga(_liga('OKT'));
          expect(m.promotoras.pendientes, isEmpty);
          expect(m.avisosDeTemporada.join(), contains('te debía'));
          continue;
        }
        _casa(m)
          ..caja = 900
          ..rojos = 0;
        for (int i = 0; i < kMesesDeAplazo; i++) {
          m.month++;
          if (m.month > 12) {
            m.month = 1;
            m.year++;
          }
          m.mesDeLasPromotoras();
          m.pendingEvent = null;
        }
        expect(m.promotoras.pendientes, isEmpty);
        expect((m.cuentasDelAno['Bolsa atrasada'] ?? 0) + (m.cuentasAnoPasado['Bolsa atrasada'] ?? 0), 16000);
      }
    });
  });

  test('en cada decisión, cada opción cambia algo de verdad', () async {
    for (final x in LioDePromotora.values) {
      for (final op in [0, 1, 2]) {
        final m = await _abrir(rango: 3);
        final p = _casa(m);
        switch (x) {
          case LioDePromotora.aplazan:
            _hundir(p);
            m.scheduledFight = ScheduledFight(m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank == 7), 4, m.month, m.year, 20000);
          case LioDePromotora.tePidenMenos:
            _hundir(p);
          case LioDePromotora.recortan:
            _hundir(p);
            final Fighter f = m.getLeagueRanking(m.currentLeague!).firstWhere((f) => f.rank > 15);
            if (m.companeros.isEmpty) m.companeros.add(f.name);
            m.companeros[0] = f.name;
          case LioDePromotora.paisNuevo:
            p
              ..expansion = m.mesDeHoy - 2
              ..donde = 'Irlanda';
          case LioDePromotora.directorNuevo:
            p
              ..directorDesde = m.mesDeHoy
              ..estrategia = Estrategia.cantera;
            m.currentFighter.age = 32;
          case LioDePromotora.teTantean:
            m.currentFighter.rank = 1;
            m.bonusReputation += 120;
        }
        final e = m.lioConTuPromotora(x, Random(4));
        expect(e, isNotNull, reason: '${x.name} tiene que salir en su situación');
        if (op == 2 && e!.onOptionC == null) continue;
        String foto() => jsonEncode([
              m.promoterSatisfaction, m.money, m.currentContractPurse, m.currentLeague?.acronym, p.caja, m.promotoras.toJson(), m.fatigue,
              m.scheduledFight?.basePurse, m.archivo.hechos.length, m.currentFighter.morale, _plantilla(m, 'OKT'), //
            ]);
        final String antes = foto();
        final String dice = switch (op) { 0 => e!.onOptionA(m), 1 => e!.onOptionB(m), _ => e!.onOptionC!(m) };
        expect(foto(), isNot(antes), reason: '${x.name} $op: $dice');
        if (dice.contains('agente libre')) expect(m.currentLeague, isNull);
        if (dice.contains('a deber')) expect(m.promotoras.aplazada, isTrue);
        if (dice.contains('Será la primera')) expect(m.promotoras.palabra, isNotNull);
        if (dice.contains('Y un papel')) expect(m.promotoras.pendientes.single.parte, isTrue);
        if (dice.contains('Desde hoy,')) expect(m.currentContractPurse, 15000);
        if (dice.contains('Le echan') || dice.contains('otra promotora')) {
          expect(ligaDeEtiqueta(m.delMundo(m.companeros[0])!.leagueTag), isNot('OKT'));
        }
      }
    }
  });

  test('apagado, el mercado va como antes y nadie te pide nada', () async {
    final m = await _abrir();
    m.opciones.realismo.poner(Sistema.promotoras, const Ajuste(activo: false));
    final String antes = jsonEncode(m.promotoras.toJson());
    for (int i = 0; i < 24; i++) {
      m.mesDeLasPromotoras();
    }
    expect(jsonEncode(m.promotoras.toJson()), antes);
    expect(m.loQuePagaHoy(_liga('OKT')), 1);
    expect(m.bolsilloDeLasPromotoras, isEmpty);
    expect(m.gustoDeLasPromotoras(_liga('OKT'), m.currentFighter), 0);
  });
}
