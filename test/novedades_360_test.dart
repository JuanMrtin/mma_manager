// Las cartas, el vestuario y la última pelea en un móvil estrecho, con la letra
// ancha de las pruebas y en los tres idiomas: nada se sale.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/azar.dart';
import 'package:mma_manager/cartas.dart';
import 'package:mma_manager/cartas_screen.dart';
import 'package:mma_manager/fight_engine.dart';
import 'package:mma_manager/manager.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/tu_gente.dart';
import 'package:mma_manager/ultima_pelea.dart';
import 'package:mma_manager/ultima_pelea_screen.dart';
import 'package:mma_manager/vestuario.dart';
import 'package:mma_manager/vestuario_screen.dart';

import 'apoyo/decisiones.dart';

Future<void> _pinta(WidgetTester t, Widget w, {double alto = 640}) async {
  t.view
    ..physicalSize = Size(360, alto)
    ..devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(const SizedBox());
  await t.pumpWidget(MaterialApp(theme: AppTheme.theme, home: w));
  for (int i = 0; i < 12; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  expect(t.takeException(), isNull);
}

Future<Manager> _m() async {
  final m = await abrir();
  m
    ..scheduledFight = null
    ..currentOffer = null
    ..currentLeagueOffer = null
    ..pendingEvent = null
    ..injuredWeeks = 0
    ..suspensionMedica = 0
    ..isProfessional = true;
  m.asegurarLosTuyos();
  return m;
}

void main() {
  tearDown(() async {
    sembrarAzar(null);
    await setLang('es');
  });

  for (final lang in const ['es', 'en', 'pt']) {
    testWidgets('cartas ($lang)', (t) async {
      late Manager m;
      await t.runAsync(() async {
        await setLang(lang);
        m = await _m();
      });
      sembrarAzar(4);
      final e = FightEngine()..winMethod = 'KO';
      for (int i = 0; i < 3; i++) {
        m.cartasDeLaPelea(e, rivalDe(m, i), gano: true, rangoRival: i, titulo: i == 0, ganoElCinturon: i == 0, defendio: i == 1);
      }
      for (final mo in MotivoDeCarta.values) {
        m.guardarCarta(Carta(0, 'Maximiliano Fernández de la Vega', mo, Rareza.oro, m.mesDeHoy, 99, '100-20-5', 'Bartholomew Featherstonehaugh'));
      }
      for (int i = 0; i < 12; i++) {
        m.cartas.ultimoSobre = 0;
        m.abrirElSobre();
      }
      m.cartas.ultimoSobre = 0;
      await _pinta(t, Scaffold(body: CartasScreen(manager: m, alCambiar: () {})));
      for (final p in const ['directo', 'completar', 'coleccion']) {
        await t.tap(find.byKey(Key('paginaCartas_$p')));
        for (int i = 0; i < 8; i++) {
          await t.pump(const Duration(milliseconds: 100));
        }
        expect(t.takeException(), isNull, reason: p);
        await t.drag(find.byType(Scrollable).first, const Offset(0, -2000));
        await t.pump(const Duration(milliseconds: 300));
        expect(t.takeException(), isNull, reason: p);
      }
      await _pinta(t, Scaffold(body: ListView(children: [CartasGanadas(manager: m, cartas: m.cartas.todas.take(2).toList())])));
      await t.tap(find.byType(CartaWidget).first);
      await t.pump(const Duration(milliseconds: 400));
      expect(t.takeException(), isNull);
    });

    testWidgets('última pelea y vestuario ($lang)', (t) async {
      late Manager m;
      await t.runAsync(() async {
        await setLang(lang);
        m = await _m();
      });
      await _pinta(t, AnunciarLaUltimaScreen(manager: m), alto: 1600);
      m.firmarPelea(rivalDe(m, 1), avances: 10);
      m.scheduledFight!.campamento = 3;
      // Cada momento, antes y después de decidir.
      for (final mo in MomentoDeVestuario.values) {
        m.scheduledFight!.vestuario = '${mo.name}||0';
        await _pinta(t, VestuarioScreen(manager: m, alSalir: (_) {}), alto: 1600);
        m.scheduledFight!.vestuario = '${mo.name}|0|0';
        await _pinta(t, VestuarioScreen(manager: m, alSalir: (_) {}), alto: 1600);
      }
      m.scheduledFight = null;
      m.anunciarLaUltima(m.rivalesDeLaUltima.first.el, m.ciudadesDeLaUltima.first, m.quienTeAcompana.first);
      await _pinta(t, VestuarioScreen(manager: m, alSalir: (_) {}));
      final sf = m.scheduledFight!;
      m.scheduledFight = null;
      m.trasLaUltimaPelea(sf, gano: false, metodo: 'KO');
      await _pinta(t, DespuesDeLaUltimaScreen(manager: m));
    });
  }
}
