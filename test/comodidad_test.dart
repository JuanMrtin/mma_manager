// Que la página se mueva sola cuando toca y los botones principales estén a mano.
// El jugador (diciembre de 2026): "haz todo el juego más intuitivo, sin quitar
// cosas, que la página scrollee cuando tenga que hacerlo sola".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/tutorial.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/theme/promo_skin.dart';
import 'package:mma_manager/widgets/desplazar.dart';
import 'package:mma_manager/widgets/kit.dart';
import 'package:shared_preferences/shared_preferences.dart';

Manager _mgr() => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: 'Yo Mismo', nickname: '', age: 25, weightClass: 'Lightweight (155 lbs)',
        striking: 72, grappling: 72, submissions: 72, takedownDefense: 72, power: 72, cardio: 72, chin: 72,
        discipline: 70, injuryProneness: 80, fightIq: 70, charisma: 60,
      ),
    )
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..money = 50000
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
      ..fightsLeftOnContract = 3
      ..contractSize = 4
      ..currentContractPurse = 20000;

Future<void> _montar(WidgetTester t, Widget w) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(
    theme: AppTheme.theme,
    builder: (ctx, h) => MediaQuery(data: MediaQuery.of(ctx).copyWith(disableAnimations: true), child: h!),
    home: w,
  ));
  await _espera(t);
}

Future<void> _espera(WidgetTester t) async {
  for (int i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 80));
  }
}

ScrollPosition _pos(WidgetTester t) => t
    .stateList<ScrollableState>(find.byType(Scrollable))
    .firstWhere((s) => s.position.axis == Axis.vertical)
    .position;

Future<void> _fin(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump(const Duration(seconds: 6));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.cargar();
    await AppPrefs.setTutorialVisto(true);
    // Ni lo que se explica la primera vez que se abre cada pestaña.
    Tutorial.instancia.saltar();
  });

  testWidgets('el Inicio sube solo cuando llega algo que decidir, y lleva a él', (t) async {
    final m = _mgr();
    await _montar(t, HomeScreen(manager: m));
    // En el gimnasio llega un suceso al avanzar: te lleva al Inicio, arriba.
    await t.tap(find.text('GIMNASIO'));
    await _espera(t);
    expect(find.byKey(const Key('barraDelGimnasio')), findsOneWidget);
    // Marcar qué entrenar ya no rehace la pantalla entera: el suceso llega al
    // avanzar, como en la partida.
    await t.tap(find.text('Jab'));
    await _espera(t);
    m.pendingEvent = m.galaBenefica();
    await t.tap(find.descendant(of: find.byKey(const Key('barraDelGimnasio')), matching: find.byType(CtaButton)));
    await _espera(t);
    expect(find.byKey(const Key('barraDelGimnasio')), findsNothing, reason: 'ya no es el gimnasio');
    expect(_pos(t).pixels, 0);
    await _fin(t);
  });

  testWidgets('lo que cambia otra pantalla se ve al volver a la carrera', (t) async {
    // Las pestañas no se rehacen si no ha cambiado nada (PestanaQuieta): lo que
    // toca la partida desde encima (el móvil, la tienda) tiene que verse igual.
    final m = _mgr();
    await _montar(t, HomeScreen(manager: m));
    expect(find.textContaining('hospital infantil'), findsNothing);
    final NavigatorState nav = t.state<NavigatorState>(find.byType(Navigator).first);
    nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await _espera(t);
    m.pendingEvent = m.galaBenefica();
    nav.pop();
    await _espera(t);
    expect(find.textContaining('hospital infantil'), findsOneWidget);
    await _fin(t);
  });

  testWidgets('el gimnasio: avanzar está siempre a la vista, y se apaga sin nada elegido', (t) async {
    final m = _mgr();
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.text('GIMNASIO'));
    await _espera(t);
    CtaButton boton() => t.widget<CtaButton>(
        find.descendant(of: find.byKey(const Key('barraDelGimnasio')), matching: find.byType(CtaButton)));
    expect(boton().onPressed, isNull);
    expect(find.text('Elige arriba qué entrenar.'), findsOneWidget);
    await t.tap(find.text('Jab'));
    await _espera(t);
    expect(boton().onPressed, isNotNull);
    final int antes = m.currentAbsWeek;
    await t.tap(find.descendant(of: find.byKey(const Key('barraDelGimnasio')), matching: find.byType(CtaButton)));
    await _espera(t);
    expect(m.currentAbsWeek, antes + 1);
    await _fin(t);
  });

  testWidgets('una baja larga se pasa de una vez, sin ir de dos en dos días', (t) async {
    final m = _mgr()
      ..injuredWeeks = 12
      ..currentLeagueOffer = null;
    await _montar(t, HomeScreen(manager: m));
    await t.ensureVisible(find.byKey(const Key('saltarLaBaja')));
    await t.pump();
    final int antes = m.currentAbsWeek;
    await t.tap(find.byKey(const Key('saltarLaBaja')));
    await _espera(t);
    // De una vez hasta el alta, o hasta que llega algo que decidir (un suceso,
    // una oferta, la gala...: al azar), y nunca más allá de la baja.
    expect(m.currentAbsWeek, greaterThan(antes));
    expect(m.currentAbsWeek - antes, lessThanOrEqualTo(12));
    if (m.injuredWeeks > 0) expect(find.text('Pasan ${(m.currentAbsWeek - antes) * 2} días y hay algo que mirar.'), findsOneWidget);
    await _fin(t);
  });

  testWidgets('y una suspensión, igual', (t) async {
    final m = _mgr()
      ..suspensionMedica = 20
      ..motivoSuspension = 'un KO'
      ..currentLeagueOffer = null;
    await _montar(t, HomeScreen(manager: m));
    await t.ensureVisible(find.byKey(const Key('saltarLaSuspension')));
    await t.pump();
    final int antes = m.currentAbsWeek;
    await t.tap(find.byKey(const Key('saltarLaSuspension')));
    await _espera(t);
    expect(m.currentAbsWeek, greaterThan(antes));
    if (m.suspendido) expect(find.text('Pasan ${(m.currentAbsWeek - antes) * 2} días y hay algo que mirar.'), findsOneWidget);
    await _fin(t);
  });

  testWidgets('tocar la pestaña puesta vuelve arriba', (t) async {
    await _montar(t, HomeScreen(manager: _mgr()));
    await t.tap(find.text('PELEADOR'));
    await _espera(t);
    _pos(t).jumpTo(300);
    await _espera(t);
    await t.tap(find.text('PELEADOR'));
    await _espera(t);
    expect(_pos(t).pixels, 0);
    await _fin(t);
  });

  testWidgets('al firmar, el Inicio se viste entero de la promotora', (t) async {
    final m = _mgr();
    await _montar(t, HomeScreen(manager: m));
    final Color antes = AppTheme.skin.primary;
    final fuera = availableLeagues.firstWhere((l) => PromoSkin.of(l.acronym).primary != antes);
    final antesDe = t.widgetList<CtaButton>(find.byType(CtaButton)).toList();
    expect(antesDe, isNotEmpty);
    // El color cambia sin que la carrera avise de nada más.
    PromoSkin.setLeague(fuera.acronym);
    (t.element(find.byType(HomeScreen)) as StatefulElement).markNeedsBuild();
    await _espera(t);
    final despues = t.widgetList<CtaButton>(find.byType(CtaButton)).toList();
    expect(identical(antesDe.first, despues.first), isFalse, reason: 'el Inicio guardado seguía con el color de antes');
    PromoSkin.setLeague(null);
    await _fin(t);
  });

  testWidgets('el ranking: ir a mi puesto', (t) async {
    final m = _mgr()..currentFighter.rank = 14;
    await _montar(t, HomeScreen(manager: m));
    await t.tap(find.text('RANKING'));
    await _espera(t);
    if (find.byKey(const Key('irAMiPuesto')).evaluate().isEmpty) {
      // Sin puesto en esta lista, no hay a dónde ir.
      expect(m.getLeagueRanking(m.currentLeague!).any((x) => x.name == m.currentFighter.name), isFalse);
    } else {
      await t.tap(find.byKey(const Key('irAMiPuesto')));
      await _espera(t);
      expect(find.text('Yo Mismo').hitTestable(), findsWidgets);
    }
    await _fin(t);
  });

  testWidgets('una sección que se abre abajo se trae a la vista', (t) async {
    await _montar(
      t,
      Scaffold(
        body: ListView(children: [
          const SizedBox(height: 520),
          SeccionPlegable(
            id: 'prueba-comodidad',
            titulo: 'Abajo',
            icono: Icons.add,
            resumen: 'resumen',
            children: const [SizedBox(height: 200, child: Text('lo de dentro'))],
          ),
        ]),
      ),
    );
    await t.tap(find.byKey(const Key('seccion-prueba-comodidad')));
    await _espera(t);
    expect(find.text('lo de dentro').hitTestable(), findsOneWidget);
    expect(_pos(t).pixels, greaterThan(50));
  });

  testWidgets('la pista de que hay más abajo se va al llegar al final', (t) async {
    await _montar(
      t,
      Scaffold(body: PistaDeMas(child: ListView(children: const [SizedBox(height: 1500)]))),
    );
    expect(find.byIcon(Icons.keyboard_double_arrow_down), findsOneWidget);
    _pos(t).jumpTo(_pos(t).maxScrollExtent);
    await _espera(t);
    expect(find.byIcon(Icons.keyboard_double_arrow_down), findsNothing);
  });
}
