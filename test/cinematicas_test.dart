// Las escenas de los momentos grandes: se ven, se saltan tocando y no salen si
// están quitadas.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/cinematicas.dart';
import 'package:mma_manager/disciplinas.dart' show Deporte;
import 'package:mma_manager/portadas.dart';
import 'package:mma_manager/widgets/cinematica_ui.dart';
import 'package:mma_manager/widgets/figura_de_cine.dart';
import 'package:mma_manager/widgets/resumen_animado.dart' show PoseDeCine;

const Portada _portada = Portada(
    nombre: 'Juan Prueba', titular: '¡CAMPEÓN!', detalle: 'Campeón de UFA', ano: 2031, mes: 4, org: 'UFA', siglas: 'UFA', peso: 'Ligero');

Cine _de(TipoDeCine t, {Deporte? deporte}) => Cine(
    tipo: t,
    nombre: 'Juan Prueba',
    detalle: 'Puño de Triana',
    rival: 'Marco Ríos',
    record: '14-1-0',
    org: 'UFA',
    siglas: 'UFA',
    peso: 'Ligero',
    deporte: deporte,
    portada: t == TipoDeCine.portada ? _portada : null);

Future<BuildContext> _monta(WidgetTester tester, {bool quieto = false}) async {
  tester.view
    ..physicalSize = const Size(720, 1280)
    ..devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  late BuildContext ctx;
  await tester.pumpWidget(MaterialApp(
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: quieto), child: child!),
    home: Builder(builder: (c) {
      ctx = c;
      return const Scaffold();
    }),
  ));
  return ctx;
}

/// Deja que carguen la foto y se dibujen los luchadores.
Future<void> _carga(WidgetTester tester) async {
  for (int i = 0; i < 25; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
    await tester.pump(const Duration(milliseconds: 1));
  }
}

void main() {
  // Las texturas se cargan en la zona de verdad antes que nada: empezadas
  // dentro de una prueba no acaban, y las pruebas van en orden al azar.
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await cargarTexturasDeEscena(vestidos: true);
  });
  setUp(() => AppPrefs.cinematicas = true);
  tearDown(() => AppPrefs.cinematicas = false);

  testWidgets('el luchador de una escena, vestido de cada deporte y de calle', (tester) async {
    await tester.runAsync(() async {
      await cargarTexturasDeEscena(vestidos: true);
      for (final Deporte d in Deporte.values) {
        for (final PoseDeCine p in PoseDeCine.values) {
          final l = luchadorDeEscena('Juan Prueba', const Color(0xFFC0342B), p, alto: 120, deporte: d, fase: 0.3);
          expect(l.imagen.width, greaterThan(0), reason: '${d.name} ${p.name}');
          expect(l.pecho.dy, lessThan(l.pies.dy), reason: '${d.name} ${p.name}');
          l.dispose();
        }
      }
      final calle = luchadorDeEscena('Juan Prueba', const Color(0xFFC0342B), PoseDeCine.espera,
          alto: 120, camiseta: const Color(0xFF2A3350));
      expect(calle.imagen.height, greaterThan(0));
      calle.dispose();
    });
    expect(tester.takeException(), isNull);
  });

  test('de ganar un título, solo una por noche; las demás, una de cada', () {
    final List<Cine> cola = [];
    apuntarCine(cola, _de(TipoDeCine.campeon));
    apuntarCine(cola, _de(TipoDeCine.retenido));
    expect(cola.map((c) => c.tipo), [TipoDeCine.campeon]);
    apuntarCine(cola, _de(TipoDeCine.interino), manda: true);
    expect(cola.map((c) => c.tipo), [TipoDeCine.interino]);
    apuntarCine(cola, _de(TipoDeCine.boda));
    apuntarCine(cola, _de(TipoDeCine.boda));
    expect(cola.length, 2);
    for (final t in [TipoDeCine.hijo, TipoDeCine.debut, TipoDeCine.gimnasio]) {
      apuntarCine(cola, _de(t));
    }
    expect(cola.length, 4);
  });

  for (final TipoDeCine t in TipoDeCine.values) {
    testWidgets('${t.name}: sale, se toca y se cierra', (tester) async {
      final BuildContext ctx = await _monta(tester);
      bool cerrada = false;
      verCine(ctx, _de(t)).then((_) => cerrada = true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await _carga(tester);
      expect(tester.takeException(), isNull);
      for (int i = 0; i < 70; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull);
      if (t == TipoDeCine.salida) {
        // La salida a la jaula termina sola.
      } else if (t == TipoDeCine.portada) {
        await tester.tap(find.byKey(const Key('seguirPortada')));
      } else {
        await tester.tap(find.byKey(const Key('seguirCine')));
      }
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(cerrada, isTrue);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('en un deporte, con su foto', (tester) async {
    final BuildContext ctx = await _monta(tester);
    verCine(ctx, _de(TipoDeCine.oro, deporte: Deporte.judo));
    await tester.pump();
    await _carga(tester);
    await tester.pump(const Duration(seconds: 6));
    expect(tester.takeException(), isNull);
    await tester.tap(find.byKey(const Key('seguirCine')));
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('quitadas, o con «reducir movimiento», no sale ninguna', (tester) async {
    BuildContext ctx = await _monta(tester);
    AppPrefs.cinematicas = false;
    expect(hayCinematicas(ctx), isFalse);
    final List<Cine> cola = [_de(TipoDeCine.campeon)];
    await verCinesPendientes(ctx, cola);
    expect(cola, isEmpty);
    AppPrefs.cinematicas = true;
    ctx = await _monta(tester, quieto: true);
    expect(hayCinematicas(ctx), isFalse);
  });
}
