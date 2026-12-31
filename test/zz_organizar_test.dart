// Fotos de lo reorganizado (solo en la rama diag).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/app_prefs.dart';
import 'package:mma_manager/fighter.dart';
import 'package:mma_manager/hitos.dart';
import 'package:mma_manager/home_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tutorial.dart';

import 'apoyo/capturas.dart';
import 'apoyo/inversiones.dart';

Future<void> _esperar(WidgetTester t, [int n = 12]) async {
  for (int i = 0; i < n; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

void main() {
  setUpAll(fuentesDeVerdad);
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await AppPrefs.cargar();
    await AppPrefs.setTutorialVisto(true);
    Tutorial.instancia.saltar();
  });

  testWidgets('organizar', (t) async {
    t.view.physicalSize = const Size(1080, 2340);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    final m = carreraConDinero(dinero: 640000);
    m.currentFighter
      ..wins = 3
      ..losses = 1
      ..kos = 2;
    for (final (String rival, String res, String met) in [('Iker Soto', 'W', 'KO/TKO'), ('Nico Vidal', 'L', 'DEC'), ('Leo Marín', 'W', 'SUB'), ('Adrián Gil', 'W', 'KO/TKO')]) {
      m.currentFighter.history.add(FightRecord(opponentName: rival, result: res, method: met, round: 2, leagueName: 'AFL', ano: 2026, mes: 2)..nota = 8.2);
    }
    m.hitos
      ..add(const Hito(ano: 2025, mes: 5, tipo: TipoHito.otro, titulo: 'Tu primera victoria', detalle: 'Ante Adrián Gil, por KO.'))
      ..add(const Hito(ano: 2026, mes: 2, tipo: TipoHito.otro, titulo: 'Primera derrota', detalle: 'A los puntos, ante Nico Vidal.'));
    await t.pumpWidget(MaterialApp(theme: AppTheme.theme, debugShowCheckedModeBanner: false, builder: enmarcada, home: HomeScreen(manager: m)));
    await _esperar(t);

    Future<void> toca(Finder f) async {
      if (f.evaluate().isEmpty) {
        debugPrint('NO ESTÁ: $f');
        return;
      }
      await t.ensureVisible(f);
      await _esperar(t, 2);
      await t.tap(f, warnIfMissed: false);
      await _esperar(t);
    }

    Future<void> clave(String k) => toca(find.byKey(Key(k)));
    Future<void> app(String id) async {
      for (int i = 0; i < 4 && find.byKey(Key('app-$id')).evaluate().isEmpty; i++) {
        await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0));
        await _esperar(t);
      }
      await clave('app-$id');
    }

    await clave('botonMovil');
    await foto(t, 'organizar', '01_movil');
    await app('buscar');
    await foto(t, 'organizar', '02_buscar');
    await t.enterText(find.byKey(const Key('campoDeBuscar')), 'casa');
    await _esperar(t);
    await foto(t, 'organizar', '03_buscar_casa');
    await clave('ir_casa');
    await foto(t, 'organizar', '04_dinero_casa');
    await clave('dinero_resumen');
    await foto(t, 'organizar', '05_dinero_resumen');
    await clave('dinero_invertir');
    await foto(t, 'organizar', '06_dinero_invertir');
    await clave('dinero_deudas');
    await foto(t, 'organizar', '07_dinero_deudas');
    await clave('phoneHomeBar');
    await app('esquina');
    await foto(t, 'organizar', '08_mi_equipo');
    await clave('phoneHomeBar');
    await app('mensajes');
    await foto(t, 'organizar', '09_mensajes');
    await clave('phoneHomeBar');
    await app('logros');
    await foto(t, 'organizar', '10_trofeos');
    await clave('phoneHomeBar');
    await app('buzon');
    await foto(t, 'organizar', '19_buzon');
    await clave('phoneHomeBar');
    await app('marcas');
    await foto(t, 'organizar', '20_marcas');
    await clave('marcas_imagen');
    await foto(t, 'organizar', '21_marcas_imagen');
    await clave('phoneHomeBar');
    await foto(t, 'organizar', '22_movil_despues');
    await clave('phoneExit');

    await toca(find.text('PELEADOR').last);
    await foto(t, 'organizar', '11_peleador');
    await clave('entradaDesarrollo');
    await foto(t, 'organizar', '12_desarrollo');
    await clave('desarrollo_cuerpo');
    await foto(t, 'organizar', '13_desarrollo_cuerpo');
    await clave('cerrarDesarrollo');
    await foto(t, 'organizar', '15_peleador_despues');
    await clave('entradaCarrera');
    await foto(t, 'organizar', '16_carrera_peleas');
    await clave('carrera_publico');
    await foto(t, 'organizar', '17_carrera_publico');
    await clave('carrera_historia');
    await foto(t, 'organizar', '18_carrera_historia');
    await clave('cerrarCarrera');
    await toca(find.text('GIMNASIO').last);
    final entrada = find.byKey(const Key('entradaPeso'));
    for (int i = 0; i < 30 && entrada.evaluate().isEmpty; i++) {
      await t.dragFrom(const Offset(180, 450), const Offset(0, -250));
      await _esperar(t, 2);
    }
    if (entrada.evaluate().isNotEmpty) await t.ensureVisible(entrada);
    await _esperar(t);
    await foto(t, 'organizar', '14_gimnasio');

    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 6));
  });

  // Cada resultado del buscador lleva a algún sitio sin romper nada.
  for (final lang in ['es', 'en', 'pt']) {
    testWidgets('buscar entero y cada resultado ($lang)', (t) async {
      t.view.physicalSize = const Size(360 * 3, 640 * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      await setLang(lang);
      addTearDown(() => setLang('es'));
      const ids = ['saldo', 'negocios', 'promotoras', 'aMedias', 'academia', 'casa', 'coche', 'familia', 'deudas', 'tren',
        'marcas', 'esquina', 'personal', 'agente', 'contrato', 'clinica', 'vida', 'deportes', 'agenda', 'mensajes', 'buzon',
        'noticias', 'redes', 'tubo', 'imagen', 'video', 'tuNegocio', 'tuEquipo', 'logros', 'vitrina', 'cartas', 'archivo',
        'guia', 'entrenar', 'mudarte', 'peso', 'cabeza', 'atributos', 'potencial', 'historial', 'retirarte', 'ranking',
        'tienda', 'ajustes'];
      for (final String id in ids) {
        final m = carreraConDinero(dinero: 640000);
        await t.pumpWidget(MaterialApp(key: UniqueKey(), theme: AppTheme.theme, home: HomeScreen(manager: m)));
        await _esperar(t, 6);
        await t.tap(find.byKey(const Key('botonMovil')));
        await _esperar(t, 6);
        for (int i = 0; i < 4 && find.byKey(const Key('app-buscar')).evaluate().isEmpty; i++) {
          await t.drag(find.byKey(const Key('paginasApps')), const Offset(-300, 0));
          await _esperar(t, 4);
        }
        await t.tap(find.byKey(const Key('app-buscar')));
        await _esperar(t, 6);
        final f = find.byKey(Key('ir_$id'));
        final lista = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
        for (int i = 0; i < 40 && f.evaluate().isEmpty; i++) {
          await t.drag(lista.last, const Offset(0, -250), warnIfMissed: false);
          await _esperar(t, 2);
        }
        if (f.evaluate().isEmpty) {
          debugPrint('$lang NO SALE: $id');
        } else {
          await t.ensureVisible(f);
          await _esperar(t, 2);
          await t.tap(f, warnIfMissed: false);
          await _esperar(t, 10);
        }
        final Object? e = t.takeException();
        if (e != null) debugPrint('$lang FALLO EN $id: $e');
        expect(e, isNull, reason: '$lang $id');
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 6));
      }
    });
  }

}
