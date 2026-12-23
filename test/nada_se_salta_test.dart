// Lo que no se salta al avanzar (Manager.algoDeHoy): una pelea de tu establo
// con la esquina por decidir, la noche de tu evento y tu propia pelea. Desde
// el gimnasio y desde los negocios, avanzar lleva a ese momento en vez de
// pasar el día (antes lo resolvía solo: tu ayudante a la esquina, la noche sin
// ti). Y "Ir al evento" se para antes si pelea uno de los tuyos.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/despues.dart' show kPromocion;
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/establo.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/noche.dart';
import 'package:mma_manager/promotora_pro.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/selector_de_rol.dart';
import 'package:mma_manager/world_sim.dart' show ligaDeEtiqueta;
import 'package:shared_preferences/shared_preferences.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: '', age: 36, weightClass: 'Lightweight (155 lbs)',
      striking: 70, grappling: 70, submissions: 70, takedownDefense: 70,
      power: 70, cardio: 70, chin: 70, discipline: 70,
      injuryProneness: 75, fightIq: 70, charisma: 60,
    );

TipoDeRecinto get _pabellon => kTiposDeRecinto.firstWhere((t) => t.prestigioMinimo <= 10);

/// Entrenador con establo y promotor a la vez: el tiempo lo lleva el gimnasio.
Manager _doble({bool promotor = true}) {
  final m = Manager(name: 'P', currentFighter: _f('Yo'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'WOW')
    ..money = 600000
    ..mercadoVivo = false;
  m.currentLeagueOffer = null;
  m.retire('Se retira', voluntaria: true);
  m.empezarComoEntrenador(m.candidatosAPupiloAhora(rng: Random(4)).first);
  m.guiaEntrenadorVista = true;
  m.entrenador!.victorias = 30;
  m.companeros
    ..clear()
    ..addAll([
      for (final f in m.mundo)
        if (f.rank >= 1 && f.rank <= 15 && ligaDeEtiqueta(f.leagueTag) == 'WOW' && f.age <= 30) f.name,
    ].take(2));
  if (promotor) {
    m.empezarComoPromotor();
    m.segundaVida!.promotora!.prestigio = 50;
    m.meterEnLaCaja(300000);
  }
  m.pendingEvent = null;
  m.currentOffer = null;
  return m;
}

/// Una pelea de [suyo] dentro de [avances] avances (0: hoy).
PeleaDelEstablo _pelea(Manager m, String suyo, int avances) => PeleaDelEstablo(
      peleador: suyo,
      rival: m.mundo
          .firstWhere((f) => ligaDeEtiqueta(f.leagueTag) == 'WOW' && !m.esCompanero(f.name) && f.name != m.currentFighter.name)
          .name,
      liga: 'WOW',
      ano: m.year,
      mes: m.month,
      semana: m.week + avances,
      bolsa: 2400,
    );

/// Sin promotora no hay cartel que fichar: monta uno con gente del mundo.
void _cartel(Manager m) {
  final List<Fighter> l = [
    for (final f in m.mundo)
      if (f.weightClass == 'Welterweight (170 lbs)' && f.age <= 34 && !m.esCompanero(f.name) && m.porQueNoFirma(f) == null) f,
  ].take(6).toList();
  for (final f in l) {
    m.fichar(f);
  }
  m.usarLaPropuesta();
}

Future<void> _montar(WidgetTester t, Widget home) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: AppTheme.theme, home: home));
  await t.pump(const Duration(milliseconds: 500));
}

Future<void> _esperar(WidgetTester t, [int veces = 8]) async {
  for (int i = 0; i < veces; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

/// Toca "Avanzar 2 días" del gimnasio.
Future<void> _avanzar(WidgetTester t) async {
  final boton = find.byKey(const Key('avanzarGimnasio'));
  await t.scrollUntilVisible(boton, 250, scrollable: find.byType(Scrollable).first);
  // Al centro: arriba lo puede tapar el aviso fijo del móvil.
  await Scrollable.ensureVisible(t.element(boton), alignment: 0.5);
  await t.pump(const Duration(milliseconds: 300));
  await t.tap(boton);
  await _esperar(t);
}

/// Si al avanzar salta un suceso, se decide y se lee su resultado.
Future<void> _leerSucesos(WidgetTester t, Manager m) async {
  for (int i = 0; i < 3 && m.pendingEvent != null; i++) {
    final ev = m.pendingEvent!;
    final opcion = find.text(traducir(ev.opcion(ev.orden.first)).toUpperCase()).last;
    await t.ensureVisible(opcion);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(opcion);
    await _esperar(t);
    final entendido = find.text('ENTENDIDO');
    await t.ensureVisible(entendido);
    await t.pump(const Duration(milliseconds: 300));
    await t.tap(entendido);
    await _esperar(t);
  }
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('el modelo', () {
    test('algoDeHoy: la pelea de los tuyos, la noche y tu pelea', () {
      final m = _doble();
      expect(m.algoDeHoy, isNull);
      m.agendaDelEstablo = [_pelea(m, m.companeros.first, 0)];
      expect(m.algoDeHoy, AlgoDeHoy.peleaDelEstablo);
      m.agendaDelEstablo = [];
      expect(m.programarEvento(_pabellon, m.sedeDeCasa, kPromocion[0], dias: 0), isNull);
      expect(m.algoDeHoy, AlgoDeHoy.nocheDelEvento);
    });

    test('ir al evento se para el día que pelea uno de los tuyos, sin resolverlo', () {
      final m = _doble();
      _cartel(m);
      expect(m.programarEvento(_pabellon, m.sedeDeCasa, kPromocion[0], dias: 20), isNull);
      final PeleaDelEstablo p = _pelea(m, m.companeros.first, 4);
      m.agendaDelEstablo = [p];
      for (int i = 0; i < 12 && m.algoDeHoy == null; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.avanzarHastaElEvento();
      }
      expect(m.algoDeHoy, AlgoDeHoy.peleaDelEstablo);
      expect(m.agendaDelEstablo, contains(p), reason: 'la pelea sigue esperando tu decisión');
      expect(m.currentAbsWeek, p.avance);
      expect(m.eventoProgramado, isNotNull, reason: 'el evento sigue por llegar');
      m.resolverPeleaDelEstablo(p);
      // Decidida la esquina, ya se puede seguir hasta la noche.
      for (int i = 0; i < 12 && !m.esNocheDeEvento; i++) {
        m.pendingEvent = null;
        m.currentOffer = null;
        m.agendaDelEstablo.removeWhere((x) => x.avance <= m.currentAbsWeek);
        m.avanzarHastaElEvento();
      }
      expect(m.esNocheDeEvento, isTrue);
      expect(m.algoDeHoy, AlgoDeHoy.nocheDelEvento);
    });
  });

  group('el gimnasio', () {
    testWidgets('con una pelea de los tuyos hoy, avanzar abre su esquina y no pasa el día', (t) async {
      final m = _doble(promotor: false);
      final String suyo = m.companeros.first;
      m.agendaDelEstablo = [_pelea(m, suyo, 0)];
      final int hoy = m.currentAbsWeek;
      await _montar(t, HomeScreen(manager: m));
      await _avanzar(t);
      expect(m.currentAbsWeek, hoy, reason: 'no se salta la pelea');
      expect(find.byKey(const Key('esquinasDeHoy')), findsOneWidget);
      expect(find.byKey(Key('hojaEsquina-$suyo')), findsOneWidget);
      await t.tap(find.byKey(Key('hojaAyudante-$suyo')));
      await _esperar(t);
      expect(m.peleasDelEstabloHoy, isEmpty);
      expect(find.byKey(const Key('esquinasDeHoy')), findsNothing);
      await _avanzar(t);
      expect(m.currentAbsWeek, hoy + 1, reason: 'decidida la esquina, se avanza');
    });

    testWidgets('al llegar el día de pelea de uno de los tuyos, te lleva a su esquina', (t) async {
      final m = _doble(promotor: false);
      final String suyo = m.companeros.first;
      m.agendaDelEstablo = [_pelea(m, suyo, 1)];
      await _montar(t, HomeScreen(manager: m));
      await _avanzar(t);
      expect(m.peleasDelEstabloHoy, isNotEmpty, reason: 'la pelea llega y no se resuelve sola');
      // Si ese día salta un suceso, primero él; al leer su resultado, la esquina.
      await _leerSucesos(t, m);
      expect(find.byKey(const Key('esquinasDeHoy')), findsOneWidget);
    });

    testWidgets('al llegar la noche de tu evento, te lleva a ella; y no se puede pasar sin vivirla', (t) async {
      final m = _doble();
      _cartel(m);
      expect(m.programarEvento(_pabellon, m.sedeDeCasa, kPromocion[0], dias: 2), isNull);
      await _montar(t, HomeScreen(manager: m));
      await _avanzar(t);
      expect(m.esNocheDeEvento, isTrue);
      await _leerSucesos(t, m);
      expect(find.byKey(const Key('nocheDelEvento')), findsOneWidget, reason: 'te lleva a la noche');
      final int hoy = m.currentAbsWeek;
      // Atrás sin vivirla: avanzar vuelve a llevarte a ella.
      Navigator.of(t.element(find.byKey(const Key('nocheDelEvento')))).pop();
      await _esperar(t);
      expect(find.byKey(const Key('nocheDelEvento')), findsNothing);
      await _avanzar(t);
      expect(m.currentAbsWeek, hoy, reason: 'la noche no se salta');
      expect(find.byKey(const Key('nocheDelEvento')), findsOneWidget);
    });
  });

  group('los negocios', () {
    testWidgets('en la noche de tu evento, la barra y pasar el mes llevan a vivirla', (t) async {
      final m = Manager(name: 'P', currentFighter: _f('Yo Promotor'))
        ..initGlobalFighters(generateDatabase())
        ..isProfessional = true
        ..isRetired = true
        ..currentLeague = availableLeagues.firstWhere((x) => x.acronym == 'UFA')
        ..money = 600000
        ..mercadoVivo = false;
      m.empezarComoPromotor();
      m.segundaVida!.promotora!.prestigio = 50;
      m.meterEnLaCaja(300000);
      _cartel(m);
      expect(m.programarEvento(_pabellon, m.sedeDeCasa, kPromocion[0], dias: 0), isNull);
      final int dia = m.diaDeHoy;
      await _montar(t, DespuesScreen(manager: m, rolInicial: Rol.promotora));
      expect(find.byKey(const Key('avanzarDosDias')), findsNothing, reason: 'hoy no se avanza: hoy se vive');
      await t.tap(find.byKey(const Key('vivirLaNocheBarra')));
      await _esperar(t);
      expect(find.byKey(const Key('nocheDelEvento')), findsOneWidget);
      Navigator.of(t.element(find.byKey(const Key('nocheDelEvento')))).pop();
      await _esperar(t);
      final pasar = find.byKey(const Key('pasarMes'));
      final lista = find.descendant(of: find.byKey(const Key('listaPromotora')), matching: find.byType(Scrollable)).first;
      await t.scrollUntilVisible(pasar, 300, scrollable: lista);
      await t.pump(const Duration(milliseconds: 300));
      await t.tap(pasar);
      await _esperar(t);
      expect(find.byKey(const Key('nocheDelEvento')), findsOneWidget, reason: 'pasar el mes también lleva a la noche');
      expect(m.diaDeHoy, dia, reason: 'la noche no se salta');
    });
  });
}
