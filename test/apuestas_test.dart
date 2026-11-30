// Las apuestas: cuotas realistas, la cartelera de las grandes, apostar,
// cobrar, anular y la investigación si apuestas en tu contra.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/apuestas.dart';
import 'package:mma_manager/cuotas.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n, {int nivel = 75}) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 70,
      injuryProneness: 75, fightIq: nivel, charisma: 60,
    )
      ..wins = 10
      ..losses = 2;

Manager _pro() {
  final m = Manager(name: 'P', currentFighter: _f('Pedro Salinas'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'WOW')
    ..fightsLeftOnContract = 5
    ..money = 100000
    ..mercadoVivo = false;
  m.currentLeagueOffer = null;
  return m;
}

final bool _capturas = Platform.environment['CAPTURAS'] != null;
final GlobalKey _marco = GlobalKey();

Future<void> _fuentes() async {
  for (final (familia, archivos) in [
    ('Oswald', ['Oswald-Regular', 'Oswald-Medium', 'Oswald-SemiBold', 'Oswald-Bold']),
    ('Roboto', ['Roboto-Regular', 'Roboto-Medium', 'Roboto-Bold', 'Roboto-Black']),
  ]) {
    final loader = FontLoader(familia);
    for (final a in archivos) {
      loader.addFont(Future.value(ByteData.sublistView(File('assets/fonts/$a.ttf').readAsBytesSync())));
    }
    await loader.load();
  }
  final iconos = FontLoader('MaterialIcons');
  final ruta = '${Platform.environment['FLUTTER_ROOT'] ?? ''}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';
  if (File(ruta).existsSync()) {
    iconos.addFont(Future.value(ByteData.sublistView(File(ruta).readAsBytesSync())));
    await iconos.load();
  }
}

Future<void> _esperar(WidgetTester t, [int veces = 8]) async {
  for (int i = 0; i < veces; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

Future<void> _foto(WidgetTester t, String nombre) async {
  final dynamic e = t.takeException();
  expect(e, isNull, reason: '$nombre: $e');
  if (!_capturas) return;
  await t.runAsync(() async {
    final boundary = _marco.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final ui.Image img = await boundary.toImage(pixelRatio: 2);
    final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
    Directory('build/capturas').createSync(recursive: true);
    File('build/capturas/$nombre.png').writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  setUpAll(() async {
    // La casa está oculta en el juego (apuestasActivas); aquí se prueba igual.
    apuestasActivas = true;
    if (_capturas) await _fuentes();
  });

  testWidgets('la app de apuestas: eventos, mercados, boleto y mis apuestas', (t) async {
    final m = _pro();
    final rival = m.mundo.firstWhere((f) => f.weightClass == m.currentFighter.weightClass && f.name != m.currentFighter.name);
    m.scheduledFight = ScheduledFight(rival, m.week + 4, m.month, m.year, 20000);
    t.view.physicalSize = const Size(360 * 3, 640 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      builder: (_, hijo) => RepaintBoundary(key: _marco, child: hijo),
      home: HomeScreen(manager: m),
    ));
    await t.pump(const Duration(milliseconds: 500));
    await t.tap(find.byKey(const Key('botonMovil')));
    await _esperar(t, 12);
    final app = find.byKey(const Key('app-apuestas'));
    if (app.evaluate().isEmpty) {
      await t.drag(find.byKey(const Key('paginasApps')), const Offset(-400, 0));
      await _esperar(t, 4);
    }
    await t.tap(find.byKey(const Key('app-apuestas')));
    await _esperar(t);
    expect(find.byKey(const Key('appApuestas')), findsOneWidget);
    await _foto(t, 'apuestas_1_eventos');
    final EventoDeApuestas e = m.carteleraDeApuestas.firstWhere((x) => !x.propia);
    final PeleaDeApuestas p = e.peleas.first;
    final lista = find.descendant(of: find.byKey(const Key('listaApuestas')), matching: find.byType(Scrollable)).first;
    await t.scrollUntilVisible(find.byKey(Key('cuota-${p.id}-A')), 200, scrollable: lista);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(find.byKey(Key('cuota-${p.id}-A')));
    await _esperar(t, 3);
    await _foto(t, 'apuestas_2_seleccion');
    await t.ensureVisible(find.byKey(Key('pelea-${p.id}')));
    await _esperar(t, 2);
    await t.tapAt(t.getTopLeft(find.byKey(Key('pelea-${p.id}'))) + const Offset(30, 24));
    await _esperar(t);
    expect(find.byKey(const Key('paginaDePelea')), findsOneWidget);
    await _foto(t, 'apuestas_3_mercados');
    await t.tap(find.byKey(const Key('mercado-metodo-A-KO')));
    await _esperar(t, 3);
    await t.scrollUntilVisible(find.byKey(const Key('verBoleto')), 200,
        scrollable: find.descendant(of: find.byKey(const Key('mercadosDePelea')), matching: find.byType(Scrollable)).first);
    await t.tap(find.byKey(const Key('verBoleto')));
    await _esperar(t);
    expect(find.byKey(const Key('hojaBoleto')), findsOneWidget);
    await t.tap(find.byKey(const Key('suma-100')));
    await t.tap(find.byKey(const Key('suma-50')));
    await t.pump(const Duration(milliseconds: 200));
    await _foto(t, 'apuestas_4_boleto');
    final int dinero = m.money;
    await t.tap(find.byKey(const Key('confirmarApuesta')));
    await _esperar(t);
    expect(m.money, dinero - 150);
    expect(m.apuestas.single.selecciones.single.mercado, Mercado.metodo,
        reason: 'el método sustituye a la otra opción de la misma pelea');
    ScaffoldMessenger.of(t.element(find.byKey(const Key('phoneBack')))).clearSnackBars();
    await _esperar(t, 4);
    await t.tap(find.byKey(const Key('phoneBack')));
    await _esperar(t);
    await t.tap(find.byKey(const Key('pestanaApuestas-1')));
    await _esperar(t, 3);
    await _foto(t, 'apuestas_5_mis_apuestas');
    // Tu pelea, con su aviso.
    await t.tap(find.byKey(const Key('pestanaApuestas-0')));
    await _esperar(t, 3);
    final EventoDeApuestas propia = m.carteleraDeApuestas.firstWhere((x) => x.propia);
    await t.ensureVisible(find.byKey(Key('pelea-${propia.peleas.single.id}')));
    await _esperar(t, 2);
    await t.tapAt(t.getTopLeft(find.byKey(Key('pelea-${propia.peleas.single.id}'))) + const Offset(30, 24));
    await _esperar(t);
    await _foto(t, 'apuestas_6_tu_pelea');
  });


  group('cuotas', () {
    test('nadie paga 1,01: el favorito más claro, 1,10', () {
      expect(cuotas(0.99).$1, greaterThanOrEqualTo(1.10));
      expect(cuotas(0.99).$2, lessThan(10));
      expect(cuotas(0.75).$1, inInclusiveRange(1.30, 1.50));
      final (a, b) = cuotas(0.5);
      expect(a, b);
      expect(1 / a + 1 / b, inInclusiveRange(1.03, 1.10), reason: 'el margen de la casa');
      expect(kEscalera, contains(cuotas(0.62).$1), reason: 'cuotas de la escalera de siempre');
    });

    test('los mercados de una pelea', () {
      final c = cuotasDeLaPelea(_f('A', nivel: 80)..kos = 8, _f('B', nivel: 72), 0.8, asaltos: 3);
      expect(c['ganador:A']!, lessThan(c['ganador:B']!));
      expect(c['metodo:A-KO']!, lessThan(c['metodo:B-KO']!));
      for (final k in ['jueces:si', 'jueces:no', 'asalto:R1', 'asalto:R3', 'asalto:DEC']) {
        expect(c[k], isNotNull, reason: k);
      }
      final double margen = 1 / c['ganador:A']! + 1 / c['ganador:B']!;
      expect(margen, greaterThan(1));
    });
  });

  test('la cartelera: las grandes, con peleas de verdad del mundo', () {
    final m = _pro();
    m.prepararCarteleraDeApuestas();
    final Set<String> ligas = {for (final e in m.carteleraDeApuestas) e.liga};
    expect(ligas.length, greaterThanOrEqualTo(4));
    for (final e in m.carteleraDeApuestas) {
      expect(e.peleas.length, greaterThanOrEqualTo(2));
      for (final p in e.peleas) {
        expect(m.delMundo(p.a), isNotNull);
        expect(p.cuota(Mercado.ganador, 'A'), greaterThan(1));
      }
    }
    final Set<String> nombres = {for (final e in m.carteleraDeApuestas) for (final p in e.peleas) ...[p.a, p.b]};
    final int total = m.carteleraDeApuestas.fold(0, (s, e) => s + e.peleas.length) * 2;
    expect(nombres.length, total, reason: 'nadie pelea dos veces a la vez');
  });

  test('apostar, cobrar y no repetir pelea en una combinada', () {
    final m = _pro();
    m.prepararCarteleraDeApuestas();
    final EventoDeApuestas e = m.carteleraDeApuestas.firstWhere((x) => !x.propia);
    final PeleaDeApuestas p = e.peleas.first;
    Seleccion sel(PeleaDeApuestas q, Mercado mk, String o) => Seleccion(
        evento: e.id, pelea: q.id, mercado: mk, opcion: o, cuota: q.cuota(mk, o), texto: q.textoDe(mk, o), partido: '${q.a} vs ${q.b}');
    expect(m.apostar([sel(p, Mercado.ganador, 'A'), sel(p, Mercado.jueces, 'si')], 100), contains('misma pelea'));
    expect(m.apostar([sel(p, Mercado.ganador, 'A')], 5), contains('mínima'));
    expect(m.apostar([sel(p, Mercado.ganador, 'A')], 999999), isNotNull);
    final int dinero = m.money;
    expect(m.apostar([sel(p, Mercado.ganador, 'A')], 1000), isNull);
    expect(m.apostar([sel(p, Mercado.ganador, 'B')], 1000), isNull);
    expect(m.money, dinero - 2000);
    final int victoriasA = m.delMundo(p.a)!.wins + m.delMundo(p.a)!.losses;
    for (int i = 0; i < 40 && !p.cerrada; i++) {
      m.pendingEvent = null;
      m.currentOffer = null;
      m.advanceWeek();
    }
    expect(p.cerrada, isTrue);
    if (!p.cancelada) {
      expect(m.delMundo(p.a)!.wins + m.delMundo(p.a)!.losses, victoriasA + 1, reason: 'se peleó de verdad');
      final List<Apuesta> dos = m.apuestas.where((a) => a.selecciones.single.pelea == p.id).toList();
      expect(dos.where((a) => a.estado == EstadoDeApuesta.ganada).length, 1);
      expect(dos.where((a) => a.estado == EstadoDeApuesta.perdida).length, 1);
    }
  });

  test('apostar en tu contra y dejarte: la comisión investiga y resuelve', () {
    int abiertas = 0;
    for (int intento = 0; intento < 6 && abiertas == 0; intento++) {
      final m = _pro();
      final rival = m.mundo.firstWhere((f) => f.weightClass == m.currentFighter.weightClass && f.name != m.currentFighter.name);
      m.scheduledFight = ScheduledFight(rival, m.week + 2, m.month, m.year, 20000);
      m.prepararCarteleraDeApuestas();
      final EventoDeApuestas e = m.carteleraDeApuestas.firstWhere((x) => x.propia);
      final PeleaDeApuestas p = e.peleas.single;
      expect(p.a, m.currentFighter.name);
      expect(m.apostar([
        Seleccion(evento: e.id, pelea: p.id, mercado: Mercado.ganador, opcion: 'B', cuota: p.cuota(Mercado.ganador, 'B'),
            texto: p.textoDe(Mercado.ganador, 'B'), partido: '${p.a} vs ${p.b}'),
      ], 20000), isNull);
      m.resolveProfessionalFight(
          opponent: rival, playerWon: false, isDraw: false, winMethod: 'TKO (Toalla)', round: 1,
          finalPurse: 20000, originalContractSize: 5, saludCabeza: 95);
      expect(m.apuestas.first.estado, EstadoDeApuesta.ganada, reason: 'la apuesta en tu contra se cobra');
      if (m.investigacionDeApuestas == null) continue;
      abiertas++;
      expect(m.mensajes.any((x) => x.chat == 'Comisión Atlética'), isTrue);
      for (int i = 0; i < 20 && m.investigacionDeApuestas != null; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.advanceWeek();
      }
      expect(m.investigacionDeApuestas, isNull, reason: 'se resuelve en unas semanas');
      expect(m.mensajes.where((x) => x.chat == 'Comisión Atlética').length, greaterThanOrEqualTo(2));
    }
    expect(abiertas, 1, reason: 'con la toalla en el primer asalto, casi seguro que investigan');
  });

  test('todo se guarda', () async {
    final m = _pro();
    m.prepararCarteleraDeApuestas();
    final EventoDeApuestas e = m.carteleraDeApuestas.first;
    final PeleaDeApuestas p = e.peleas.first;
    m.apostar([
      Seleccion(evento: e.id, pelea: p.id, mercado: Mercado.metodo, opcion: 'A-KO', cuota: p.cuota(Mercado.metodo, 'A-KO'),
          texto: p.textoDe(Mercado.metodo, 'A-KO'), partido: '${p.a} vs ${p.b}'),
    ], 500);
    m.sancionApuestas = 7;
    await SaveGame.save(m);
    final c = (await SaveGame.load())!;
    expect(c.carteleraDeApuestas.length, m.carteleraDeApuestas.length);
    expect(c.apuestas.single.selecciones.single.opcion, 'A-KO');
    expect(c.sancionApuestas, 7);
    expect(c.suspendido, isTrue);
  });

  group('se paga bien', () {
    /// En cada mercado acierta una sola opción (o ninguna si se anula).
    void unaPorMercado(PeleaDeApuestas p) {
      for (final mk in Mercado.values) {
        final List<bool?> r = [for (final o in p.opcionesDe(mk)) p.acierta(mk, o)];
        if (p.cancelada || p.resultado!.nula) {
          expect(r.every((x) => x == null), isTrue, reason: '${p.id} ${mk.name}: anulada');
        } else {
          expect(r.where((x) => x == true).length, 1, reason: '${p.id} ${mk.name}: $r');
        }
      }
    }

    test('las peleas del mundo: cada mercado, contra el récord', () {
      final m = _pro();
      m.prepararCarteleraDeApuestas();
      // Una apuesta a cada opción de cada mercado de cada pelea de la primera velada.
      final EventoDeApuestas e = m.carteleraDeApuestas.firstWhere((x) => !x.propia);
      for (final p in e.peleas) {
        for (final mk in Mercado.values) {
          for (final o in p.opcionesDe(mk)) {
            expect(m.apostar([
              Seleccion(evento: e.id, pelea: p.id, mercado: mk, opcion: o, cuota: p.cuota(mk, o),
                  texto: p.textoDe(mk, o), partido: '${p.a} vs ${p.b}'),
            ], 10), isNull);
          }
        }
      }
      for (int i = 0; i < 60; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.money = 100000;
        m.advanceWeek();
      }
      int comprobadas = 0;
      for (final ev in m.carteleraDeApuestas.where((x) => !x.propia && x.cerrado)) {
        for (final p in ev.peleas) {
          unaPorMercado(p);
          final ResultadoDePelea? r = p.resultado;
          if (p.cancelada || r == null || r.nula) continue;
          final Fighter a = m.delMundo(p.a)!;
          final FightRecord rec = a.history.firstWhere((h) => h.opponentName == p.b);
          expect(rec.result, r.ganador == 'A' ? 'W' : 'L', reason: '${p.a} vs ${p.b}: ganador');
          expect(rec.method, r.metodo, reason: '${p.a} vs ${p.b}: método');
          expect(r.asalto, inInclusiveRange(1, p.asaltos));
          if (r.metodo == 'DEC') {
            expect(r.asalto, p.asaltos);
          } else {
            expect(rec.round, r.asalto, reason: '${p.a} vs ${p.b}: asalto');
          }
          comprobadas++;
        }
      }
      expect(comprobadas, greaterThan(20));
      // Las apuestas de la primera velada: en cada pelea y mercado, una ganada.
      for (final p in e.peleas) {
        for (final mk in Mercado.values) {
          final List<Apuesta> l = m.apuestas.where((a) => a.selecciones.single.pelea == p.id && a.selecciones.single.mercado == mk).toList();
          expect(l.every((a) => a.estado != EstadoDeApuesta.abierta), isTrue);
          if (p.cancelada || p.resultado!.nula) {
            expect(l.every((a) => a.estado == EstadoDeApuesta.nula && a.cobrado == 10), isTrue);
          } else {
            expect(l.where((a) => a.estado == EstadoDeApuesta.ganada).length, 1, reason: '${p.id} ${mk.name}');
            final Apuesta g = l.firstWhere((a) => a.estado == EstadoDeApuesta.ganada);
            expect(g.cobrado, (10 * g.selecciones.single.cuota).round());
          }
        }
      }
    });

    for (final (metodo, gano, asalto, esperado) in [
      ('KO', true, 2, 'KO'),
      ('TKO (Cortes)', false, 3, 'KO'),
      ('SUB', true, 1, 'SUB'),
      ('DEC', false, 3, 'DEC'),
      ('DQ', true, 2, 'KO'),
      ('TKO (Toalla)', false, 1, 'KO'),
    ]) {
      test('tu pelea: $metodo', () {
        final m = _pro();
        final rival = m.mundo.firstWhere((f) => f.weightClass == m.currentFighter.weightClass && f.name != m.currentFighter.name);
        m.scheduledFight = ScheduledFight(rival, m.week + 2, m.month, m.year, 20000);
        m.prepararCarteleraDeApuestas();
        final EventoDeApuestas e = m.carteleraDeApuestas.firstWhere((x) => x.propia);
        final PeleaDeApuestas p = e.peleas.single;
        m.resolveProfessionalFight(
            opponent: rival, playerWon: gano, isDraw: false, winMethod: metodo, round: asalto,
            finalPurse: 20000, originalContractSize: 5, saludCabeza: 95);
        final ResultadoDePelea r = p.resultado!;
        expect(r.ganador, gano ? 'A' : 'B');
        expect(r.metodo, esperado);
        expect(r.asalto, esperado == 'DEC' ? p.asaltos : asalto);
        unaPorMercado(p);
        expect(p.acierta(Mercado.metodo, '${gano ? 'A' : 'B'}-$esperado'), isTrue);
        expect(p.acierta(Mercado.jueces, esperado == 'DEC' ? 'si' : 'no'), isTrue);
        expect(p.acierta(Mercado.asalto, esperado == 'DEC' ? 'DEC' : 'R$asalto'), isTrue);
      });
    }

    test('tu pelea: el empate anula y se devuelve; y una combinada con una pelea caída cuenta a 1,00', () {
      final m = _pro();
      final rival = m.mundo.firstWhere((f) => f.weightClass == m.currentFighter.weightClass && f.name != m.currentFighter.name);
      m.scheduledFight = ScheduledFight(rival, m.week + 2, m.month, m.year, 20000);
      m.prepararCarteleraDeApuestas();
      final EventoDeApuestas propia = m.carteleraDeApuestas.firstWhere((x) => x.propia);
      final PeleaDeApuestas p = propia.peleas.single;
      final EventoDeApuestas otra = m.carteleraDeApuestas.firstWhere((x) => !x.propia);
      final PeleaDeApuestas q = otra.peleas.first;
      Seleccion sel(EventoDeApuestas e, PeleaDeApuestas x, String o) => Seleccion(
          evento: e.id, pelea: x.id, mercado: Mercado.ganador, opcion: o, cuota: x.cuota(Mercado.ganador, o),
          texto: x.textoDe(Mercado.ganador, o), partido: '${x.a} vs ${x.b}');
      m.apostar([sel(propia, p, 'A')], 100);
      m.apostar([sel(propia, p, 'A'), sel(otra, q, 'A')], 100);
      final int dinero = m.money;
      m.resolveProfessionalFight(
          opponent: rival, playerWon: false, isDraw: true, winMethod: 'DRAW', round: 3,
          finalPurse: 20000, originalContractSize: 5, saludCabeza: 95);
      final Apuesta simple = m.apuestas.firstWhere((a) => !a.combinada);
      expect(simple.estado, EstadoDeApuesta.nula);
      expect(simple.cobrado, 100);
      final Apuesta combi = m.apuestas.firstWhere((a) => a.combinada);
      expect(combi.anuladas, contains(0));
      expect(combi.cuotaTotal, closeTo(q.cuota(Mercado.ganador, 'A'), 0.001), reason: 'la anulada cuenta a 1,00');
      expect(m.money, greaterThanOrEqualTo(dinero + 100 - 20000));
    });
  });
}
