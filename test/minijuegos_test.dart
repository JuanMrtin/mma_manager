// Aviso del jugador: "minijuegos para entrenar igual que en Draft to Glory".
// Cada sesión se puede jugar: la precisión la hace de ×0,7 a ×1,3.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/theme/promo_skin.dart';
import 'package:mma_manager/widgets/minijuegos.dart';

import 'apoyo/capturas.dart';

Manager _m() {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: 24, weightClass: 'Lightweight (155 lbs)',
    striking: 60, grappling: 60, submissions: 60, takedownDefense: 60,
    power: 60, cardio: 60, chin: 60, discipline: 70,
    injuryProneness: 99, fightIq: 60, charisma: 60,
  );
  final m = Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL');
  m.currentLeagueOffer = null;
  return m;
}

Widget _app(Widget hijo) => MaterialApp(theme: AppTheme.theme, home: Scaffold(body: Center(child: hijo)));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PromoSkin.setLeague('AFL');
  });

  test('cada trabajo tiene su juego y la precisión da la calidad de la sesión', () {
    expect(minijuegoPara([kJab]), Minijuego.manoplas);
    expect(minijuegoPara([kPatadas]), Minijuego.saco);
    expect(minijuegoPara([kDerribo]), Minijuego.entrada);
    expect(minijuegoPara([kClinch]), Minijuego.entrada);
    expect(minijuegoPara([kEstrang]), Minijuego.suelo);
    expect(minijuegoPara([kControlSuelo]), Minijuego.suelo);
    expect(minijuegoPara([kSprawl]), Minijuego.esquiva);
    expect(minijuegoPara([kMovimiento]), Minijuego.comba);
    expect(calidadDeSesion(0), closeTo(0.7, 1e-9));
    expect(calidadDeSesion(1), closeTo(1.3, 1e-9));
  });

  test('una sesión bien jugada mejora más que una floja', () {
    int mejoras(double calidad) {
      final m = _m();
      int n = 0;
      for (int i = 0; i < 600; i++) {
        m.currentFighter.initSubSkills();
        m.currentFighter.subSkills[kJab] = 60;
        m.fatigue = 0;
        m.injuredWeeks = 0;
        m.pendingEvent = null;
        m.trainSubSkills([kJab], calidad: calidad);
        if ((m.currentFighter.subSkills[kJab] ?? 60) > 60) n++;
      }
      return n;
    }

    final int floja = mejoras(0.7), perfecta = mejoras(1.3);
    expect(perfecta, greaterThan(floja * 1.3), reason: 'floja $floja, perfecta $perfecta');
  });

  testWidgets('manoplas: tocar da una precisión', (t) async {
    double? p;
    await t.pumpWidget(_app(ManoplasGame(alResolver: (v) => p = v)));
    await t.pump(const Duration(milliseconds: 475)); // la manopla pasa por el centro
    await t.tap(find.byType(ManoplasGame));
    await t.pump();
    expect(p, isNotNull);
    expect(p, inInclusiveRange(0.0, 1.0));
  });

  testWidgets('saco: soltar en la franja es buena patada', (t) async {
    double? p;
    await t.pumpWidget(_app(SacoGame(alResolver: (v) => p = v)));
    final g = await t.startGesture(t.getCenter(find.byType(SacoGame)));
    await t.pump(); // la carga arranca en este fotograma
    await t.pump(const Duration(milliseconds: 1066)); // 0,82 de la carga
    await g.up();
    await t.pump();
    expect(p, greaterThan(0.85));
  });

  testWidgets('entrada: adelantarse falla, entrar rápido acierta', (t) async {
    double? p;
    await t.pumpWidget(_app(EntradaGame(alResolver: (v) => p = v, esperaFija: const Duration(milliseconds: 500))));
    await t.tap(find.byType(EntradaGame));
    await t.pump();
    expect(p, 0, reason: 'antes de que baje la guardia');

    p = null;
    await t.pumpWidget(_app(EntradaGame(key: UniqueKey(), alResolver: (v) => p = v, esperaFija: const Duration(milliseconds: 500))));
    await t.pump(const Duration(milliseconds: 520));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.byType(EntradaGame));
    await t.pump();
    expect(p, greaterThan(0.9));
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('esquiva: apartarse al lado del golpe es comérselo', (t) async {
    double? p;
    await t.pumpWidget(_app(EsquivaGame(alResolver: (v) => p = v, ladoFijo: 1)));
    await t.pump(const Duration(milliseconds: 720));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.text('DERECHA'));
    await t.pump();
    expect(p, 0);

    p = null;
    await t.pumpWidget(_app(EsquivaGame(key: UniqueKey(), alResolver: (v) => p = v, ladoFijo: 1)));
    await t.pump(const Duration(milliseconds: 720));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.text('IZQUIERDA'));
    await t.pump();
    expect(p, greaterThan(0.9));
    await t.pump(const Duration(seconds: 2));
  });

  testWidgets('comba: saltar a ritmo puntúa y no saltar no', (t) async {
    for (final bool salta in const [true, false]) {
      double? p;
      await t.pumpWidget(_app(CombaGame(key: UniqueKey(), alResolver: (v) => p = v)));
      await t.pump();
      await t.pump(const Duration(milliseconds: 350)); // la cuerda, en los pies
      for (int i = 0; i < CombaGame.saltos; i++) {
        if (salta) await t.tap(find.byType(CombaGame));
        await t.pump(CombaGame.vuelta);
      }
      await t.pump(const Duration(seconds: 1));
      expect(p, salta ? greaterThan(0.9) : 0.0, reason: 'salta: $salta');
    }
  });

  testWidgets('suelo: empujar contra el peso aguanta más que no hacer nada', (t) async {
    Future<double> jugar(bool empuja) async {
      double? p;
      await t.pumpWidget(_app(SueloGame(key: UniqueKey(), alResolver: (v) => p = v, faseFija: 0.4)));
      await t.pump();
      double mio = 0;
      for (int ms = 0; ms < 6200; ms += 50) {
        if (empuja) {
          final double s = (ms + 50) / 1000;
          final double el = 0.62 * sin(s * 1.9 + 0.4) + 0.3 * sin(s * 4.3 + 0.8);
          if (el + mio > 0.2) {
            await t.tap(find.text('IZQUIERDA'));
            mio -= SueloGame.empujon;
          } else if (el + mio < -0.2) {
            await t.tap(find.text('DERECHA'));
            mio += SueloGame.empujon;
          }
        }
        await t.pump(const Duration(milliseconds: 50));
      }
      return p!;
    }

    final double quieto = await jugar(false), activo = await jugar(true);
    expect(activo, greaterThan(0.85), reason: 'quieto $quieto, activo $activo');
    expect(quieto, lessThan(0.6));
  });

  testWidgets('los juegos nuevos, a 360, con foto', (t) async {
    await t.runAsync(fuentesDeVerdad);
    t.view.physicalSize = const Size(720, 1280);
    t.view.devicePixelRatio = 2;
    addTearDown(t.view.reset);
    for (final (juego, nombre) in const [
      (Minijuego.comba, 'comba'),
      (Minijuego.suelo, 'suelo'),
      (Minijuego.manoplas, 'manoplas'),
      (Minijuego.saco, 'saco'),
      (Minijuego.entrada, 'entrada'),
      (Minijuego.esquiva, 'esquiva'),
    ]) {
      await t.pumpWidget(MaterialApp(
        theme: AppTheme.theme,
        builder: enmarcada,
        home: Builder(
          builder: (ctx) => Scaffold(
            key: UniqueKey(),
            body: TextButton(
              onPressed: () => jugarSesion(ctx, juego, entrenando: 'Movimiento'),
              child: const Text('abrir'),
            ),
          ),
        ),
      ));
      await t.tap(find.text('abrir'));
      await t.pumpAndSettle();
      await t.tap(find.text('EMPEZAR'));
      await t.pump();
      await t.pump(const Duration(milliseconds: 360));
      final Object? roto = t.takeException();
      expect(roto, isNull, reason: '$nombre ${roto is FlutterError ? roto.toStringDeep() : ''}');
      await foto(t, 'minijuegos', nombre);
      // La comba y el suelo se mueven: otras dos fotos a media vuelta.
      if (juego == Minijuego.comba || juego == Minijuego.suelo) {
        for (final String otra in const ['b', 'c']) {
          await t.pump(const Duration(milliseconds: 230));
          await foto(t, 'minijuegos', '${nombre}_$otra');
        }
      }
      await t.pumpWidget(const SizedBox());
      await t.pump(const Duration(seconds: 1));
    }
  });

  testWidgets('la sesión: explicación, juego y resultado; cancelar no entrena', (t) async {
    double? devuelto = -1;
    await t.pumpWidget(MaterialApp(
      theme: AppTheme.theme,
      home: Builder(
        builder: (ctx) => Scaffold(
          body: TextButton(
            onPressed: () async => devuelto = await jugarSesion(ctx, Minijuego.manoplas, entrenando: 'Jab'),
            child: const Text('abrir'),
          ),
        ),
      ),
    ));
    await t.tap(find.text('abrir'));
    await t.pumpAndSettle();
    expect(find.text('MANOPLAS'), findsOneWidget);
    await t.tap(find.text('CANCELAR'));
    await t.pumpAndSettle();
    expect(devuelto, isNull);

    await t.tap(find.text('abrir'));
    await t.pumpAndSettle();
    await t.tap(find.text('EMPEZAR'));
    await t.pump(const Duration(milliseconds: 475));
    await t.tap(find.byType(ManoplasGame));
    await t.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('Sesión ×'), findsOneWidget);
    await t.tap(find.text('CONTINUAR'));
    await t.pumpAndSettle();
    expect(devuelto, inInclusiveRange(0.0, 1.0));
  });
}
