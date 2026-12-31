// Marcas · Estilo: el pantalón, la salida, la celebración y la camiseta. Con
// CAPTURAS=1 deja las fotos en build/capturas/estilo/.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/aspecto.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cinematicas.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/imagen.dart';
import 'package:mma_manager/momentos.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/cinematica_ui.dart';
import 'package:mma_manager/widgets/figura_de_cine.dart';
import 'package:mma_manager/widgets/resumen_animado.dart';

import 'apoyo/capturas.dart';
import 'apoyo/inversiones.dart';

Future<void> _esperar(WidgetTester t, [int veces = 8]) async {
  for (int i = 0; i < veces; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void _telefono(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 1920);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await fuentesDeVerdad();
    await cargarTexturasDeEscena(vestidos: true);
  });
  setUp(() {
    sembrarAzar(3);
    SharedPreferences.setMockInitialValues({});
  });
  tearDown(() => sembrarAzar(null));

  test('la camiseta: cuesta sacarla, se vende según quién te sigue y se ve en la grada', () {
    int ventas(int seguidores, int tiron) => ventasDeCamisetas(seguidores: seguidores, tiron: tiron);
    expect(ventas(0, 0), 0);
    expect(ventas(100000, 50), greaterThan(ventas(10000, 50)));
    expect(ventas(100000, 90), greaterThan(ventas(100000, 10)));
    expect(publicoConTuCamiseta(100), 0);
    expect(publicoConTuCamiseta(200000), greaterThan(publicoConTuCamiseta(20000)));
    expect(publicoConTuCamiseta(100000000), lessThanOrEqualTo(0.45));

    final m = carreraConDinero(dinero: 1000);
    m.currentFighter.socialMediaFollowers = 80000;
    expect(m.ventasDeLaCamiseta, 0);
    m.venderCamisetas(true);
    expect(m.estilo.enVenta, isFalse, reason: 'no llega para sacarla');
    m.money = 10000;
    m.venderCamisetas(true);
    expect(m.estilo.enVenta, isTrue);
    expect(m.money, 10000 - kCosteDeSacarCamiseta);
    expect(m.ventasDeLaCamiseta, greaterThan(0));
    m.venderCamisetas(false);
    expect(m.ventasDeLaCamiseta, 0);
  });

  test('lo que eliges se guarda', () {
    final TuEstilo e = TuEstilo()
      ..celebracion = Celebracion.bandera
      ..bandera = true
      ..capucha = true
      ..efecto = EfectoDeSalida.fuego
      ..colorDeCamiseta = 3
      ..motivo = 2
      ..enVenta = true;
    final TuEstilo v = TuEstilo.fromJson(e.toJson());
    expect(v.toJson(), e.toJson());
    expect(TuEstilo.fromJson(null).celebracion, Celebracion.brazos);

    final m = carreraConDinero();
    m.ponerPantalon(color: 4, franja: 2, corte: 3);
    final AspectoElegido a = AspectoElegido.fromJson(m.currentFighter.aspecto!.toJson())!;
    expect((a.pantalon, a.franja, a.corte), (4, 2, 3));
  });

  testWidgets('la pestaña Estilo', (t) async {
    _telefono(t);
    final m = carreraConDinero();
    m.currentFighter.socialMediaFollowers = 90000;
    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, debugShowCheckedModeBanner: false, builder: enmarcada, home: HomeScreen(manager: m)));
    await _esperar(t);

    Future<void> toca(Finder f) async {
      await t.ensureVisible(f);
      await _esperar(t, 3);
      await t.tap(f);
      await _esperar(t);
    }

    Future<void> baja(Finder f) async {
      await t.scrollUntilVisible(f, 220, scrollable: find.byType(Scrollable).last);
      await _esperar(t, 3);
    }

    await toca(find.byKey(const Key('botonMovil')));
    await toca(find.byKey(const Key('app-marcas')));
    await toca(find.byKey(const Key('marcas_estilo')));
    expect(find.byKey(const Key('cambiarImagen')), findsOneWidget);
    await foto(t, 'estilo', '01_aspecto_y_pantalon');

    await baja(find.byKey(const Key('pantalon-6')));
    await toca(find.byKey(const Key('pantalon-6')));
    await baja(find.byKey(const Key('corte-3')));
    await toca(find.byKey(const Key('corte-3')));
    expect(m.tuAspecto.pantalon, 6);
    expect(m.tuAspecto.corte, 3);
    await foto(t, 'estilo', '02_pantalon');

    await baja(find.byKey(const Key('salidaCapucha')));
    await toca(find.byKey(const Key('salidaCapucha')));
    expect(m.estilo.capucha, isTrue);
    await baja(find.byKey(const Key('efecto-laser')));
    await toca(find.byKey(const Key('efecto-laser')));
    expect(m.estilo.efecto, EfectoDeSalida.laser);
    await foto(t, 'estilo', '03_salida');

    await baja(find.byKey(const Key('celebracion-baile')));
    await toca(find.byKey(const Key('celebracion-baile')));
    expect(m.estilo.celebracion, Celebracion.baile);

    await baja(find.byKey(const Key('motivo-2')));
    await toca(find.byKey(const Key('motivo-2')));
    await baja(find.byKey(const Key('venderCamiseta')));
    await toca(find.byKey(const Key('venderCamiseta')));
    expect(m.estilo.enVenta, isTrue);
    await foto(t, 'estilo', '04_camiseta');
    expect(t.takeException(), isNull);
  });

  testWidgets('cada celebración se ve al final del vídeo', (t) async {
    _telefono(t);
    addTearDown(() => ResumenAnimado.celebracion = Celebracion.brazos);
    const MomentoClave ko = MomentoClave(2, 'KO en el asalto 2.', 1, tipo: TipoDeMomento.ko);
    final yo = carreraConDinero().currentFighter;
    final rival = carreraConDinero().currentFighter;
    for (final Celebracion c in Celebracion.values) {
      ResumenAnimado.celebracion = c;
      await t.pumpWidget(MaterialApp(
          theme: AppTheme.theme,
          debugShowCheckedModeBanner: false,
          builder: enmarcada,
          home: Scaffold(body: ResumenAnimado(momentos: const [ko], yo: yo.name, rival: rival.name))));
      final int ms = ResumenAnimado.duracionDe(ko.tipo).inMilliseconds;
      await t.pump(Duration(milliseconds: (ms * 0.97).round()));
      await foto(t, 'estilo', 'celebra_${c.name}');
      expect(t.takeException(), isNull, reason: c.name);
      await t.pumpWidget(const SizedBox());
    }
  });

  testWidgets('la salida, con bandera, capucha, luces y tu gente', (t) async {
    _telefono(t);
    AppPrefs.cinematicas = true;
    addTearDown(() => AppPrefs.cinematicas = false);
    for (final (int i, EfectoDeSalida efecto) in EfectoDeSalida.values.indexed) {
      late BuildContext ctx;
      await t.pumpWidget(MaterialApp(
          theme: AppTheme.theme,
          debugShowCheckedModeBanner: false,
          builder: enmarcada,
          home: Builder(builder: (c) {
            ctx = c;
            return const Scaffold();
          })));
      verCine(
          ctx,
          Cine(
              tipo: TipoDeCine.salida,
              nombre: 'Juan Prueba',
              detalle: 'Puño de Triana',
              rival: 'Marco Ríos',
              record: '14-1-0',
              org: 'UFA',
              siglas: 'UFA',
              peso: 'Ligero',
              bandera: i.isEven ? 'España' : 'Brasil',
              capucha: i.isOdd,
              efecto: efecto,
              camiseta: 1,
              publico: 0.4));
      await t.pump();
      await t.pump(const Duration(milliseconds: 500));
      // La salida dibuja a todos antes de empezar: de uno en uno.
      for (int k = 0; k < 70; k++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await t.pump(const Duration(milliseconds: 1));
      }
      await _esperar(t, 6);
      await foto(t, 'estilo', 'salida_${efecto.name}_a');
      await _esperar(t, 20);
      await foto(t, 'estilo', 'salida_${efecto.name}_b');
      if (efecto == EfectoDeSalida.deSiempre) {
        await _esperar(t, 22);
        await foto(t, 'estilo', 'salida_${efecto.name}_c');
      }
      expect(t.takeException(), isNull, reason: efecto.name);
      await _esperar(t, 70);
      await t.pumpWidget(const SizedBox());
      await _esperar(t, 3);
    }
  });
}
