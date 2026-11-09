// Las tarjetas del Dashboard se reescribieron al chasis comun (`_panelCard`)
// y la de oferta de pelea y de liga cambiaron de estructura por completo: la
// cabecera con `Divider` desaparecio y el cuerpo paso a ser la lista de hijos
// del panel. Un fallo ahi solo se veria en el emulador justo cuando llega una
// oferta, asi que se comprueba que el Dashboard renderiza en cada uno de esos
// estados sin excepciones ni desbordes.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/widgets/kit.dart';

Fighter _f(String n) => Fighter(
      name: n, nickname: 'El Test', age: 27,
      weightClass: 'Lightweight (155 lbs)',
      striking: 72, grappling: 72, submissions: 72, takedownDefense: 72,
      power: 72, cardio: 72, chin: 72, discipline: 65,
      injuryProneness: 70, fightIq: 72, charisma: 60,
    );

Manager _mgr() => Manager(name: 'P', currentFighter: _f('Yo'))
  ..initGlobalFighters(generateDatabase())
  ..isProfessional = true
  ..money = 20000;

Future<void> _pump(WidgetTester tester, Manager m) async {
  await tester.pumpWidget(MaterialApp(home: HomeScreen(manager: m)));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('el Dashboard renderiza con una oferta de pelea', (tester) async {
    final m = _mgr()
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
      ..fightsLeftOnContract = 3
      ..currentContractPurse = 1500;
    m.currentOffer = FightOffer(_f('Rival Peligroso'), 5, 3, 2026, 2500);

    await _pump(tester, m);
    expect(find.byType(FightPoster), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('el Dashboard renderiza con una oferta de liga', (tester) async {
    final m = _mgr();
    m.currentLeagueOffer = LeagueOffer(
        availableLeagues.firstWhere((l) => l.acronym == 'KSV'), 4, 18000);

    await _pump(tester, m);
    expect(find.text('OFERTA DE LIGA'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('la oferta de la liga mayor se distingue de las demás', (tester) async {
    final m = _mgr();
    m.currentLeagueOffer = LeagueOffer(
        availableLeagues.firstWhere((l) => l.acronym == 'UFA'), 4, 150000);

    await _pump(tester, m);
    expect(find.text('LA UFA LLAMA'), findsOneWidget,
        reason: 'el techo de la carrera tiene que verse distinto de un '
            'contrato regional cualquiera');
    expect(tester.takeException(), isNull);
  });

  testWidgets('los momentos ocurren pero ya no ocupan sitio en el Dashboard',
      (tester) async {
    // La crónica "ESTOS DÍAS" se quitó de la pantalla porque empujaba el
    // botón de descansar fuera de vista. Los momentos siguen pasando y
    // siguen moviendo fatiga, moral y stats; solo dejaron de listarse.
    final m = _mgr();
    for (int i = 0; i < 40 && m.recentMoments.isEmpty; i++) {
      m.pendingEvent = null;
      m.advanceWeek();
    }
    expect(m.recentMoments, isNotEmpty,
        reason: 'en 40 avances tiene que haber pasado algo');

    await _pump(tester, m);
    expect(find.text('ESTOS DÍAS'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  // A 360dp (el ancho de un móvil pequeño real) quedan TRES desbordes
  // horizontales PREEXISTENTES, ninguno en las tarjetas reescritas: están en
  // la ficha del peleador y en un botón del cuerpo. Medido: eran 5 antes de
  // tocar nada y 3 después, así que el rediseño no los introdujo — arregló
  // dos, el de la cabecera y el del panel de dinero.
  //
  // Este test no los tapa: comprueba que el Dashboard SE CONSTRUYE a ese ancho
  // y deja el conteo por escrito para que se vea si empeora.
  testWidgets('el Dashboard se construye en un móvil pequeño (360dp)',
      (tester) async {
    tester.view.physicalSize = const Size(360 * 3, 740 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    final m = _mgr()
      ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'UFA')
      ..fightsLeftOnContract = 3
      ..currentContractPurse = 150000;
    m.currentOffer = FightOffer(
        _f('Nombre Larguísimo De Peleador'), 5, 3, 2026, 150000);

    await _pump(tester, m);
    expect(find.byType(FightPoster), findsOneWidget,
        reason: 'la tarjeta tiene que llegar a pintarse a este ancho');

    // Se cuentan los desbordes en vez de exigir cero: hay 3 preexistentes
    // fuera de las tarjetas rediseñadas. Si aparece uno más, este test lo
    // caza en lugar de dejarlo pasar en silencio.
    int desbordes = 0;
    dynamic e = tester.takeException();
    while (e != null) {
      if (e.toString().contains('overflowed')) desbordes++;
      e = tester.takeException();
    }
    expect(desbordes, lessThanOrEqualTo(3),
        reason: 'medido: 5 antes del rediseño, 3 después. Más de 3 significa '
            'que se ha roto algo nuevo');
  });
}
