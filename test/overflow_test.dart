// Barrido de desbordes de layout.
//
// El usuario los ve en el emulador como la banda amarilla y negra de "RIGHT
// OVERFLOWED". Se habían acumulado cinco en el Dashboard sin que nadie los
// midiera. Este test recorre las seis pestañas a cuatro anchos de móvil y
// exige CERO.
//
// Lección de los que había: casi todos venían de meter texto con letterSpacing
// dentro de un `Row` sin `Flexible`, `Expanded` ni `FittedBox`. Al añadir algo
// al lado de un Text en una fila, hay que dejarle una vía de encogerse.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: 'El Martillo de Hierro', age: 27,
      weightClass: 'Light Heavyweight (205 lbs)',
      striking: 78, grappling: 76, submissions: 74, takedownDefense: 77,
      power: 82, cardio: 75, chin: 74, discipline: 70,
      injuryProneness: 70, fightIq: 76, charisma: 68,
    )
      ..wins = 14
      ..losses = 3
      ..draws = 1
      ..kos = 8
      ..subs = 3
      ..rank = 4;

/// Estado cargado: contrato, oferta de pelea, momentos y dinero de sobra. Es
/// el peor caso para el ancho, que es justo lo que hay que probar.
Manager _mgr() {
  final m = Manager(
      name: 'Probe', currentFighter: _f('Bartolomé Ricardo Etxeberria'))
    ..initGlobalFighters(generateDatabase())
    ..isProfessional = true
    ..money = 1250000
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
    ..fightsLeftOnContract = 3
    ..currentContractPurse = 150000;
  for (int i = 0; i < 40 && m.recentMoments.isEmpty; i++) {
    m.pendingEvent = null;
    m.advanceWeek();
  }
  m.pendingEvent = null;
  m.currentOffer =
      FightOffer(_f('Aleksandr Konstantinovich'), 5, 3, 2026, 150000);
  return m;
}

/// Todos los desbordes acumulados tras pintar, con su tamaño.
List<String> _desbordes(WidgetTester tester) {
  final out = <String>[];
  dynamic e = tester.takeException();
  while (e != null) {
    final s = e.toString();
    if (s.contains('overflowed')) out.add(s.split('\n').first);
    e = tester.takeException();
  }
  return out;
}

void main() {
  // 320dp es un móvil muy pequeño (SE de primera generación); 412dp un Pixel.
  for (final ancho in [320.0, 360.0, 390.0, 412.0]) {
    testWidgets('sin desbordes a ${ancho.toInt()}dp, pestaña a pestaña',
        (tester) async {
      tester.view.physicalSize = Size(ancho * 3, 780 * 3);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(MaterialApp(home: HomeScreen(manager: _mgr())));
      await tester.pump(const Duration(milliseconds: 300));

      final fallos = <String>[];
      fallos.addAll(_desbordes(tester).map((d) => 'INICIO: $d'));

      // Las seis pestañas de la barra inferior.
      const nombres = ['INICIO', 'PERFIL', 'GYM', 'BIZZ', 'SOCIAL', 'RANK'];
      for (int i = 1; i < nombres.length; i++) {
        final destino = find.text(nombres[i]);
        if (destino.evaluate().isEmpty) continue;
        await tester.tap(destino.first, warnIfMissed: false);
        await tester.pump(const Duration(milliseconds: 300));
        fallos.addAll(_desbordes(tester).map((d) => '${nombres[i]}: $d'));
      }

      expect(fallos, isEmpty,
          reason: 'a ${ancho.toInt()}dp se sale de la pantalla:\n'
              '${fallos.join("\n")}');
    });
  }
}
