// La pantalla de legado tiene que renderizar sin desbordar con carreras muy
// distintas: un campeón con historial largo y un debutante que apenas peleó.
// Sin esto, un error de layout solo se vería en el emulador al retirarse, que
// es justo el momento en el que menos se puede recuperar la partida.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/career_legacy.dart';
import 'package:mma_manager/retirement_screen.dart';

Manager _mgr(String nombre, int edad) => Manager(
      name: 'P',
      currentFighter: Fighter(
        name: nombre, nickname: 'El Martillo de Hierro', age: edad,
        weightClass: 'Lightweight (155 lbs)',
        striking: 80, grappling: 80, submissions: 80, takedownDefense: 80,
        power: 80, cardio: 80, chin: 80, discipline: 70,
        injuryProneness: 70, fightIq: 80, charisma: 70,
      ),
    )
      ..initGlobalFighters(generateDatabase())
      ..isProfessional = true;

Future<void> _render(WidgetTester tester, Manager m) async {
  await tester.pumpWidget(MaterialApp(
      home: RetirementScreen(resumen: m.buildCareerSummary())));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('carrera de campeón: muestra récord, título y legado',
      (tester) async {
    final m = _mgr('Alejandro Fernández de la Torre', 38);
    m.currentFighter
      ..wins = 27
      ..losses = 3
      ..kos = 15
      ..subs = 7
      ..titleWins = 2
      ..titleDefenses = 5;
    for (int i = 0; i < 30; i++) {
      m.currentFighter.history.add(FightRecord(
        opponentName: 'Rival $i', result: i % 10 == 0 ? 'L' : 'W',
        method: 'KO', round: 1, leagueName: 'UFC',
      ));
    }
    m.retire('Te retiras invicto en tus propios términos.', voluntaria: true);

    await _render(tester, m);
    // El récord grande y el de su liga, que es la misma.
    expect(find.text('27-3'), findsWidgets);
    expect(find.text('FIN DE LA CARRERA'), findsOneWidget);
    expect(find.textContaining('TÍTULOS MUNDIALES'), findsOneWidget);
    expect(find.text('LEYENDA'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('carrera corta y sin títulos: renderiza igual, sin bloque de título',
      (tester) async {
    final m = _mgr('Ana', 29);
    m.currentFighter
      ..wins = 1
      ..losses = 4;
    m.retire('Cuatro derrotas seguidas. Nadie te llama.');

    await _render(tester, m);
    expect(find.text('1-4'), findsOneWidget);
    expect(find.textContaining('TÍTULO'), findsNothing);
    expect(find.text('Ninguna liga registrada'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('en pantalla estrecha tampoco desborda', (tester) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final m = _mgr('Bartolomé Ricardo Etxeberria', 41);
    m.currentFighter
      ..wins = 18
      ..losses = 9
      ..draws = 2
      ..kos = 9
      ..subs = 4
      ..titleWins = 1;
    m.money = 1250000;
    m.retire('La comisión no te renueva la licencia.');

    await _render(tester, m);
    expect(find.text('18-9-2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  _pruebasSalon();
}

// El salón de la fama solo se pinta si hay carreras anteriores guardadas, y a
// eso no se llega con toques a ciegas en el emulador: hay que sembrar el
// almacenamiento. Aquí se comprueba que aparece y que no desborda.
void _pruebasSalon() {
  testWidgets('el salón de la fama lista las carreras anteriores',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    // Dos carreras ya terminadas.
    for (final datos in [
      ['Marcos Delgado', 20, 3, 1],
      ['Iván Serrano', 31, 8, 2],
    ]) {
      final m = _mgr(datos[0] as String, 35);
      m.currentFighter
        ..wins = datos[1] as int
        ..losses = datos[2] as int
        ..titleWins = datos[3] as int;
      m.retire('Fin');
      await CareerLegacy.registrar(m.buildCareerSummary());
    }

    final actual = _mgr('Tercer Peleador', 33);
    actual.currentFighter
      ..wins = 15
      ..losses = 6;
    actual.retire('Se acabó.');

    await tester.pumpWidget(MaterialApp(
        home: RetirementScreen(resumen: actual.buildCareerSummary())));
    await tester.pumpAndSettle();

    expect(find.text('TUS CARRERAS ANTERIORES'), findsOneWidget);
    expect(find.textContaining('Iván Serrano'), findsOneWidget);
    expect(find.textContaining('Marcos Delgado'), findsOneWidget);
    expect(find.textContaining('3 títulos en total'), findsOneWidget,
        reason: 'suma los de las anteriores más los de esta');
    expect(tester.takeException(), isNull);
  });

  testWidgets('sin carreras anteriores no se pinta el bloque', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final m = _mgr('Primerizo', 30)..currentFighter.wins = 4;
    m.retire('Fin');
    await tester.pumpWidget(
        MaterialApp(home: RetirementScreen(resumen: m.buildCareerSummary())));
    await tester.pumpAndSettle();
    expect(find.text('TUS CARRERAS ANTERIORES'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
