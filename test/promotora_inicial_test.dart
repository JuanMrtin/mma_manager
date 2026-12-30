// La promotora con sus categorías de peso y una plantilla para empezar, y la
// agencia con sus primeros clientes. El jugador (diciembre de 2026): "el modo
// promotor, que sea más fácil tener una plantilla inicial de los pesos que
// quieras y ya vayas fichando".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/despues.dart';
import 'package:mma_manager/despues_screen.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/fighter_database.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/save_game.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _ligero = 'Lightweight (155 lbs)';
const String _welter = 'Welterweight (170 lbs)';
const String _pluma = 'Featherweight (145 lbs)';

Manager _negocio({int dinero = 250000, int fama = 10}) {
  final m = Manager(
    name: 'Tú',
    currentFighter: Fighter(
      name: 'Javier Mendoza', nickname: '', age: 40, weightClass: _ligero,
      striking: 50, grappling: 50, submissions: 50, takedownDefense: 50,
      power: 50, cardio: 50, chin: 50, discipline: 75, injuryProneness: 60, fightIq: 60, charisma: 65,
    ),
  );
  m
    ..initGlobalFighters(generateDatabase())
    ..isRetired = true
    ..money = dinero
    ..paisDelJugador = 'España'
    ..segundaVida = SegundaVida(desde: m.year, fama: fama);
  return m;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('quien empieza de promotor o de mánager no ha sido seleccionado para el Mundial Amateur', () {
    for (final (nombre, empezar) in [
      ('promotor', (Manager m) => m.empezarComoPromotor()),
      ('mánager', (Manager m) => m.empezarComoManager()),
    ]) {
      final m = _negocio();
      bool mundial(String s) => s.contains('IMAF') && s.contains('Javier Mendoza');
      expect(m.socialNewsFeed.any(mundial), isTrue, reason: 'toda carrera nueva la trae');
      empezar(m);
      expect(m.socialNewsFeed.any(mundial), isFalse, reason: nombre);
      expect(m.socialFeed.any((p) => mundial(p.content)), isFalse, reason: nombre);
      expect(m.noticias.any((n) => mundial('${n.toJson()}')), isFalse, reason: nombre);
      expect(m.currentLeagueOffer, isNull, reason: nombre);
    }
  });

  group('la promotora', () {
    test('nace con las categorías elegidas y cuatro en cada una', () {
      final m = _negocio();
      m.empezarComoPromotor(pesos: [_welter, _ligero, _pluma], plantillaInicial: 4);
      final Promotora p = m.segundaVida!.promotora!;
      expect(m.pesosDeLaPromotora, [_pluma, _ligero, _welter], reason: 'en el orden de los pesos');
      for (final w in m.pesosDeLaPromotora) {
        expect(m.plantillaDelPeso(w).length, 4, reason: w);
        expect(m.disponiblesEnElPeso(w), 4);
      }
      expect(p.contratos.length, 12);
      // A su alcance: nadie de la UFA ni de las grandes.
      for (final n in p.contratos.keys) {
        expect(m.delMundo(n)!.age, lessThanOrEqualTo(37));
      }
      expect(m.avisosDeLaPromotora.any((a) => a.$2.contains('dos peleadores listos')), isFalse);
    });

    test('desde cero: sin nadie, y el aviso de que faltan peleadores', () {
      final m = _negocio();
      m.empezarComoPromotor(pesos: [_ligero]);
      expect(m.segundaVida!.promotora!.contratos, isEmpty);
      expect(m.avisosDeLaPromotora.any((a) => a.$2.contains('dos peleadores listos')), isTrue);
    });

    test('fichables del peso: del peso, y el precio al que firman', () {
      final m = _negocio();
      m.empezarComoPromotor(pesos: [_ligero]);
      final l = m.fichablesDelPeso(_ligero);
      expect(l, isNotEmpty);
      expect(l.every((f) => f.weightClass == _ligero), isTrue);
      final f = l.firstWhere((f) => m.bolsaParaQueFirme(f) != null);
      final int b = m.bolsaParaQueFirme(f)!;
      expect(m.porQueNoFirma(f, bolsa: b), isNull);
      m.fichar(f, bolsa: b);
      expect(m.plantillaDelPeso(_ligero).map((x) => x.name), contains(f.name));
    });

    test('completar el peso, abrir y cerrar categorías', () {
      final m = _negocio();
      m.empezarComoPromotor(pesos: [_ligero]);
      expect(m.completarElPeso(_welter, hasta: 3), contains('Fichas'));
      expect(m.pesosDeLaPromotora, [_ligero, _welter], reason: 'completar abre la categoría');
      expect(m.plantillaDelPeso(_welter).length, 3);
      expect(m.cerrarCategoria(_welter), contains('carta de libertad'), reason: 'con gente no se cierra');
      for (final f in m.plantillaDelPeso(_welter)) {
        m.soltar(f.name);
      }
      expect(m.cerrarCategoria(_welter), contains('cierra'));
      expect(m.pesosDeLaPromotora, [_ligero]);
      m.abrirCategoria(_pluma);
      expect(m.pesosDeLaPromotora, [_pluma, _ligero]);
    });

    test('el campeón encabeza su peso', () {
      final m = _negocio();
      m.empezarComoPromotor(pesos: [_ligero], plantillaInicial: 4);
      final Promotora p = m.segundaVida!.promotora!;
      final String ultimo = m.plantillaDelPeso(_ligero).last.name;
      p.campeones[_ligero] = ultimo;
      expect(m.plantillaDelPeso(_ligero).first.name, ultimo);
    });

    test('las categorías se guardan', () async {
      final m = _negocio();
      m.empezarComoPromotor(pesos: [_ligero, _welter], plantillaInicial: 2);
      await SaveGame.save(m);
      final c = (await SaveGame.load())!;
      expect(c.pesosDeLaPromotora, [_ligero, _welter]);
      expect(c.segundaVida!.promotora!.contratos.length, 4);
    });

    test('una partida de antes (sin categorías) toma las de su plantilla', () {
      final m = _negocio();
      m.empezarComoPromotor(pesos: [_welter], plantillaInicial: 2);
      m.segundaVida!.promotora!.pesos = [];
      expect(m.pesosDeLaPromotora, [_welter]);
      m.abrirCategoria(_ligero);
      expect(m.pesosDeLaPromotora, [_ligero, _welter]);
    });
  });

  group('el título', () {
    test('tres seguidas contigo y pide el título; si no se lo das, se impacienta', () {
      final m = _negocio();
      m.empezarComoPromotor(pesos: [_ligero], plantillaInicial: 4);
      final Promotora p = m.segundaVida!.promotora!;
      final List<Fighter> l = m.plantillaDelPeso(_ligero);
      p.campeones[_ligero] = l[0].name;
      p.rachas[l[1].name] = 3;
      p.rachas[l[2].name] = 2;
      expect(m.pidenElTitulo, [l[1].name], reason: 'con campeón, hacen falta tres');
      expect(m.avisosDeLaPromotora.any((a) => a.$2.contains('pide pelear por el título')), isTrue);
      final int antes = p.contratos[l[1].name]!.animo;
      m.pasarElMes();
      expect(p.contratos[l[1].name]!.animo, lessThan(antes));
      // Con la pelea por el título en el cartel ya no lo pide.
      expect(m.ponerPelea(l[0].name, l[1].name, titulo: true), isNull);
      expect(m.pidenElTitulo, isEmpty);
    });

    test('con el cinturón vacante bastan dos', () {
      final m = _negocio();
      m.empezarComoPromotor(pesos: [_ligero], plantillaInicial: 4);
      final Promotora p = m.segundaVida!.promotora!;
      final String n = m.plantillaDelPeso(_ligero).last.name;
      p.rachas[n] = 2;
      expect(m.pidenElTitulo, [n]);
    });

    test('el campeón parado medio año: aviso', () {
      final m = _negocio();
      m.empezarComoPromotor(pesos: [_ligero], plantillaInicial: 4);
      final Promotora p = m.segundaVida!.promotora!;
      final String c = m.plantillaDelPeso(_ligero).first.name;
      p.campeones[_ligero] = c;
      expect(m.campeonesSinDefender, isEmpty);
      p.contratos[c]!.ultimaPelea -= 7;
      expect(m.campeonesSinDefender, [c]);
      expect(m.avisosDeLaPromotora.any((a) => a.$2.contains('sin defender el cinturón')), isTrue);
    });
  });

  test('la agencia nace con sus primeros clientes, de pesos distintos', () {
    final m = _negocio();
    m.empezarComoManager(clientesIniciales: 2);
    final a = m.segundaVida!.agencia!;
    expect(a.representados.length, 2);
    final pesos = {for (final n in a.representados.keys) m.delMundo(n)!.weightClass};
    expect(pesos.length, 2);
  });

  testWidgets('la plantilla por pesos: ver, completar y negociar un fichaje', (t) async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.cargar();
    await AppPrefs.setTutorialVisto(true);
    final m = _negocio();
    m.empezarComoPromotor(pesos: [_ligero, _welter], plantillaInicial: 4);
    t.view.physicalSize = const Size(360 * 3, 740 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, home: DespuesScreen(manager: m)));
    Future<void> espera() async {
      for (int i = 0; i < 8; i++) {
        await t.pump(const Duration(milliseconds: 100));
      }
    }

    await espera();
    await t.tap(find.byKey(const Key('pagina-Plantilla')));
    await espera();
    expect(find.byKey(const Key('verPeso-$_ligero')), findsOneWidget);
    await t.tap(find.byKey(const Key('verPeso-$_welter')));
    await espera();
    // El primero del peso: #1 (sin campeón).
    expect(find.text('#1'), findsOneWidget);
    expect(find.text(m.plantillaDelPeso(_welter).first.name), findsOneWidget);

    // Negociar con el primero de los fichajes del peso: en Fichar, arriba.
    await t.tap(find.byKey(const Key('sub-Fichar')));
    await espera();
    final Fighter f = m.fichablesDelPeso(_welter).firstWhere((x) => m.bolsaParaQueFirme(x) != null && !m.esDeTuGente(x));
    final Finder negociar = find.byKey(Key('negociar-${f.name}'));
    await t.scrollUntilVisible(negociar, 300,
        scrollable: find.descendant(of: find.byKey(const Key('listaPromotora')), matching: find.byType(Scrollable)).first);
    await t.ensureVisible(negociar);
    await espera();
    await t.tap(negociar);
    await espera();
    expect(find.byKey(const Key('firmarFichaje')), findsOneWidget);
    await t.tap(find.byKey(const Key('peleasContrato-5')));
    await t.tap(find.byKey(const Key('masBolsa')));
    await espera();
    await t.tap(find.byKey(const Key('firmarFichaje')));
    await espera();
    expect(m.segundaVida!.promotora!.contratos[f.name]?.peleas, 5);
    expect(m.segundaVida!.promotora!.contratos[f.name]!.bolsa, greaterThan(m.bolsaParaQueFirme(f) ?? 0));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 5));
  });
}
