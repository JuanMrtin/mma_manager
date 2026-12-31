// Cambiar de imagen entre peleas: lo que cuesta, cuándo no se puede, lo que se
// comenta y que se guarde.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/aspecto.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/imagen.dart';
import 'package:mma_manager/league.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/phone/cambio_de_imagen.dart';
import 'package:mma_manager/save_game.dart';

import 'apoyo/mundo.dart';

Manager _en({int edad = 28}) {
  final yo = Fighter(
    name: 'Yo', nickname: '', age: edad, weightClass: kLigero,
    striking: 80, grappling: 80, submissions: 80, takedownDefense: 80, power: 80, cardio: 80, chin: 80,
    discipline: 80, injuryProneness: 100, fightIq: 80, charisma: 70,
  )
    ..wins = 10
    ..winStreak = 2
    ..socialMediaFollowers = 50000;
  return Manager(name: 'P', currentFighter: yo)
    ..initGlobalFighters(mundoDe())
    ..isProfessional = true
    ..currentLeague = availableLeagues.firstWhere((l) => l.acronym == 'AFL')
    ..money = 10000;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    sembrarAzar(5);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  test('cuesta según lo que cambies', () {
    const a = AspectoElegido(peinado: 1, pelo: 1, barba: 1, tatuajes: 0);
    expect(costeDeCambiarDeImagen(a, a), 0);
    expect(costeDeCambiarDeImagen(a, a.con(barba: 0)), 25);
    expect(costeDeCambiarDeImagen(a, a.con(pelo: 7)), 150);
    expect(costeDeCambiarDeImagen(a, a.con(tatuajes: 3)), 1800);
    expect(costeDeCambiarDeImagen(a.con(tatuajes: 3), a.con(tatuajes: 1)), 700);
    expect(tatuajesQueCambian(1, 2), (1, 1));
  });

  test('se cambia, se paga, se comenta y da seguidores; la segunda vez seguida, no', () {
    final m = _en();
    final AspectoElegido antes = m.tuAspecto;
    final int muro = m.socialFeed.length;
    final String dicho = m.cambiarDeImagen(antes.con(tatuajes: antes.tatuajes == 4 ? 1 : 4));
    expect(dicho, contains('Cambio hecho'));
    expect(dicho, contains('seguidores'));
    expect(m.money, lessThan(10000));
    expect(m.currentFighter.aspecto, isNotNull);
    expect(m.socialFeed.length, greaterThan(muro));
    final int seguidores = m.currentFighter.socialMediaFollowers;
    m.cambiarDeImagen(m.tuAspecto.con(peinado: (m.tuAspecto.peinado + 1) % 8));
    expect(m.currentFighter.socialMediaFollowers, seguidores);
    expect(m.socialFeed.first.content, contains('Otro cambio'));
  });

  test('la semana de la pelea no, el tatuaje con la pelea cerca tampoco, ni sin dinero ni de menor', () {
    final m = _en();
    final Fighter rival = m.mundo.firstWhere((f) => f.weightClass == kLigero);
    m.scheduledFight = ScheduledFight(rival, m.week, m.month, m.year, 5000);
    expect(m.porQueNoCambias(m.tuAspecto.con(barba: (m.tuAspecto.barba + 1) % 4)), contains('semana de la pelea'));
    final (int w, int mes, int a) = (m.week + 6 > 52 ? (m.week + 6 - 52, m.month, m.year + 1) : (m.week + 6, m.month, m.year));
    m.scheduledFight = ScheduledFight(rival, w, mes, a, 5000);
    if (m.weeksUntilFight() <= 3 && m.weeksUntilFight() > 1) {
      expect(m.porQueNoCambias(m.tuAspecto.con(tatuajes: m.tuAspecto.tatuajes == 4 ? 1 : 4)), contains('curarse'));
    }
    m.scheduledFight = null;
    m.money = 10;
    expect(m.porQueNoCambias(m.tuAspecto.con(pelo: (m.tuAspecto.pelo + 1) % 8)), contains('No te llega'));
    final nino = _en(edad: 16);
    expect(nino.porQueNoCambias(nino.tuAspecto.con(tatuajes: nino.tuAspecto.tatuajes == 4 ? 1 : 4)), contains('dieciocho'));
  });

  test('se guarda con la partida', () async {
    final m = _en();
    final AspectoElegido nuevo = m.tuAspecto.con(pelo: (m.tuAspecto.pelo + 1) % 8);
    m.cambiarDeImagen(nuevo);
    await SaveGame.save(m);
    final otra = (await SaveGame.load())!;
    expect(otra.currentFighter.aspecto!.toJson(), nuevo.toJson());
    expect(otra.ultimoCambioDeImagen, m.ultimoCambioDeImagen);
  });

  testWidgets('la pantalla: se elige, se ve el precio y se hace', (tester) async {
    tester.view
      ..physicalSize = const Size(720, 1400)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final m = _en();
    await tester.pumpWidget(MaterialApp(home: CambioDeImagenScreen(manager: m)));
    await tester.pump();
    final int barba = (m.tuAspecto.barba + 1) % 4;
    await tester.ensureVisible(find.byKey(Key('barba-$barba')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(Key('barba-$barba')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('hacerCambio')));
    await tester.pump(const Duration(seconds: 1));
    expect(m.currentFighter.aspecto!.barba, barba);
    expect(tester.takeException(), isNull);
  });
}
