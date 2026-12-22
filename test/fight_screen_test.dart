// La pantalla de pelea es por donde pasa todo el juego y aquí se decide si una
// derrota cuenta. Estos tests la conducen como un jugador: campana, minutos,
// botón atrás de Android. Antes, atrás cerraba la pelea sin devolver el motor:
// perder y pulsarlo borraba la derrota y dejaba el combate programado.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/theme/promo_skin.dart';
import 'package:mma_manager/widgets/confetti_overlay.dart';

Fighter _f(String n, int nivel) => Fighter(
      name: n, nickname: '', age: 27, weightClass: 'Lightweight (155 lbs)',
      striking: nivel, grappling: nivel, submissions: nivel, takedownDefense: nivel,
      power: nivel, cardio: nivel, chin: nivel, discipline: 65,
      injuryProneness: 70, fightIq: nivel, charisma: 60,
    );

class _Salida {
  bool volvio = false;
  FightEngine? motor;
}

Future<_Salida> _abrirPelea(WidgetTester t, {int tu = 90, int rival = 40}) async {
  final salida = _Salida();
  await t.pumpWidget(MaterialApp(
    theme: AppTheme.theme,
    home: Builder(
      builder: (ctx) => TextButton(
        onPressed: () async {
          final r = await Navigator.push(
            ctx,
            MaterialPageRoute(
              builder: (_) => FightScreen(
                playerFighter: _f('Juan Tester', tu),
                opponentFighter: _f('Rival Tester', rival),
              ),
            ),
          );
          salida.volvio = true;
          salida.motor = r is FightEngine ? r : null;
        },
        child: const Text('ir'),
      ),
    ),
  ));
  await t.tap(find.text('ir'));
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
  return salida;
}

Future<void> _campana(WidgetTester t) async {
  await t.tap(find.text('QUE SUENE LA CAMPANA'));
  await t.pump(const Duration(milliseconds: 200));
}

Future<void> _acabarPelea(WidgetTester t) async {
  for (int i = 0; i < 40; i++) {
    final boton = find.text('SIGUIENTE MINUTO');
    if (boton.evaluate().isEmpty) break;
    await t.tap(boton, warnIfMissed: false);
    await t.pump(const Duration(seconds: 2));
  }
}

Future<void> _atras(WidgetTester t) async {
  await t.binding.handlePopRoute();
  await t.pump();
  await t.pump(const Duration(milliseconds: 400));
}

void main() {
  test('jugador y rival nunca visten del mismo color', () {
    addTearDown(() => PromoSkin.setLeague(null));
    for (final liga in availableLeagues) {
      PromoSkin.setLeague(liga.acronym);
      final double tono = HSLColor.fromColor(AppTheme.skin.ink).hue;
      final double rival = HSLColor.fromColor(AppTheme.rival).hue;
      final double distancia = (tono - rival).abs();
      expect(distancia < 180 ? distancia : 360 - distancia, greaterThan(40),
          reason: '${liga.acronym}: los dos lados del cartel se confunden');
    }
  });

  testWidgets('salir antes de la campana no cuenta como pelea', (t) async {
    final s = await _abrirPelea(t);
    await _atras(t);
    expect(s.volvio, isTrue);
    expect(s.motor, isNull);
  });

  testWidgets('atrás con la pelea acabada entrega el resultado', (t) async {
    final s = await _abrirPelea(t);
    await _campana(t);
    await _acabarPelea(t);
    expect(find.text('VER EL RESULTADO'), findsWidgets, reason: 'el telón del final');

    await _atras(t);
    expect(s.motor?.isFinished, isTrue,
        reason: 'atrás no puede perder el resultado de una pelea terminada');
    expect(t.takeException(), isNull);
  });

  testWidgets('cada minuto sale con su cabecera y varias líneas con su segundo', (t) async {
    // Igualados, para que la pelea dure y se vean varios minutos.
    await _abrirPelea(t, tu: 70, rival: 70);
    await _campana(t);
    for (int i = 0; i < 3; i++) {
      final boton = find.text('SIGUIENTE MINUTO');
      if (boton.evaluate().isEmpty) break;
      await t.tap(boton, warnIfMissed: false);
      await t.pump(const Duration(seconds: 1));
    }
    // La pelea es al azar: si acabó antes del tercer minuto, no hay más que mirar.
    if (find.text('SIGUIENTE MINUTO').evaluate().isEmpty) return;
    // El más nuevo, arriba.
    expect(find.text('MINUTO 3'), findsOneWidget);
    expect(find.text('MINUTO 2', skipOffstage: false), findsOneWidget);
    expect(t.getTopLeft(find.text('MINUTO 3')).dy, lessThan(t.getTopLeft(find.text('MINUTO 2', skipOffstage: false)).dy));
    // Las líneas del último minuto llevan su reloj (m:ss) delante.
    final relojes = find.textContaining(RegExp(r'^\d:\d\d$'));
    expect(relojes.evaluate().length, greaterThanOrEqualTo(4), reason: 'varias líneas por minuto');
    expect(t.takeException(), isNull);
  });

  // Suceso a suceso (el jugador, diciembre de 2026): las líneas del minuto
  // salen una a una, y tocar el botón mientras salen cuenta el minuto entero
  // en vez de pasar al siguiente.
  testWidgets('las líneas de cada minuto salen una a una', (t) async {
    FightScreen.sucesoASuceso = true;
    addTearDown(() => FightScreen.sucesoASuceso = false);
    await _abrirPelea(t, tu: 70, rival: 70);
    await _campana(t);
    // Lo que tiene m:ss: el reloj del asalto y el segundo de cada línea.
    final relojes = find.textContaining(RegExp(r'^\d:\d\d$'));
    final boton = find.text('SIGUIENTE MINUTO');
    final int antes = relojes.evaluate().length;
    await t.tap(boton);
    await t.pump();
    expect(relojes.evaluate().length, antes + 1, reason: 'al principio, solo la primera línea');
    await t.pump(const Duration(milliseconds: 300));
    expect(relojes.evaluate().length, antes + 1, reason: 'no salen todas a la vez');
    // La pelea es al azar: si acabó en este minuto, no hay más que mirar.
    if (boton.evaluate().isNotEmpty) {
      // Tocar mientras sale: el minuto entero, y sigue siendo el primero.
      await t.tap(boton);
      await t.pump();
      expect(relojes.evaluate().length, greaterThanOrEqualTo(antes + 2));
      expect(find.text('MINUTO 2'), findsNothing);
    }
    if (boton.evaluate().isNotEmpty) {
      // Con el minuto contado, el siguiente, y sus líneas van saliendo.
      await t.tap(boton);
      await t.pump();
      expect(find.text('MINUTO 2'), findsOneWidget);
      final int primera = relojes.evaluate().length;
      await t.pump(const Duration(milliseconds: 900));
      expect(relojes.evaluate().length, greaterThan(primera), reason: 'la segunda línea sale sola');
    }
    // Y sale solo hasta el final, sin nada pendiente.
    await t.pump(const Duration(seconds: 10));
    await _acabarPelea(t);
    await t.pump(const Duration(seconds: 3));
    expect(t.takeException(), isNull);
  });

  testWidgets('atrás a mitad de pelea pide tirar la toalla', (t) async {
    final s = await _abrirPelea(t, tu: 70, rival: 70);
    await _campana(t);

    await _atras(t);
    expect(s.volvio, isFalse, reason: 'una pelea empezada no se abandona gratis');
    expect(find.text('¿TIRAR LA TOALLA?'), findsOneWidget);

    await t.tap(find.byKey(const Key('seguirPeleando')));
    await t.pump(const Duration(milliseconds: 400));
    expect(s.volvio, isFalse);

    await _atras(t);
    await t.tap(find.byKey(const Key('tirarLaToalla')));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));

    final motor = s.motor;
    expect(motor, isNotNull);
    expect(motor!.isFinished, isTrue);
    expect(motor.fightWinner?.name, 'Rival Tester');
    expect(isKoMethod(motor.winMethod), isTrue, reason: 'cuenta como TKO en el récord');
  });

  test('la toalla es una derrota, pero no deja secuelas de un KO', () {
    final m = Manager(name: 'P', currentFighter: _f('Yo', 72))
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
      ..fightsLeftOnContract = 3
      ..contractSize = 3;
    final int barbillaAntes = m.currentFighter.maxChin;

    m.resolveProfessionalFight(
      opponent: _f('Otro', 72),
      playerWon: false,
      isDraw: false,
      winMethod: 'TKO (Toalla)',
      round: 2,
      finalPurse: 1000,
      originalContractSize: 3,
    );

    expect(m.currentFighter.losses, 1);
    expect(m.currentFighter.maxChin, barbillaAntes);
  });

  test('tras una decisión el asalto no se pasa del último disputado', () {
    final a = _f('A', 40);
    final b = _f('B', 40);
    a.resetFightStatus();
    b.resetFightStatus();
    final e = FightEngine();
    while (!e.isFinished) {
      e.playNextMinute(a, Tactic.keepDistance, b, Tactic.keepDistance);
    }
    expect(e.asaltoFinal, lessThanOrEqualTo(e.maxRounds));
  });

  testWidgets('el confeti se celebra y se va solo, sin bloquear nada', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: ConfettiOverlay(trigger: true, child: Text('debajo')),
    ));
    await t.pump(const Duration(seconds: 1));
    expect(t.takeException(), isNull);
    await t.pump(const Duration(seconds: 3));
    expect(find.text('debajo'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('con reducir movimiento no se pinta el confeti', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: ConfettiOverlay(trigger: true, child: Text('debajo')),
      ),
    ));
    await t.pump();
    expect(
      find.descendant(of: find.byType(ConfettiOverlay), matching: find.byType(CustomPaint)),
      findsNothing,
    );
  });
}
