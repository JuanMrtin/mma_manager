// La tarjeta para compartir: se abre desde «Tu carrera», dice lo tuyo y sale
// como imagen. Con CAPTURAS=1 deja la imagen en build/capturas/tarjeta/.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/tarjeta_de_peleador.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/widgets/tarjeta_peleador_ui.dart';

import 'apoyo/capturas.dart';
import 'apoyo/inversiones.dart';

void main() {
  setUpAll(fuentesDeVerdad);

  test('la tarjeta dice lo que has hecho y no saca cifras a cero', () {
    final m = carreraConDinero();
    final f = m.currentFighter
      ..wins = 14
      ..losses = 2
      ..kos = 9
      ..subs = 0
      ..titleWins = 1
      ..rank = 0
      ..socialMediaFollowers = 48200;
    var d = DatosDeTarjeta.de(m);
    expect(d.record, '14-2-0');
    expect(d.estado, 'CAMPEÓN');
    expect(d.campeon, isTrue);
    expect([for (final c in d.cifras) c.rotulo], ['CINTURONES', 'NOCAUTS', 'SEGUIDORES']);
    expect(d.cifras.last.valor, '48K');

    f.rank = 4;
    d = DatosDeTarjeta.de(m);
    expect(d.estado, 'N.º 4 DEL RANKING');
    expect(d.campeon, isFalse);

    f.rank = 40;
    expect(DatosDeTarjeta.de(m).estado, '');
    m.isRetired = true;
    expect(DatosDeTarjeta.de(m).estado, 'RETIRADO');
  });

  for (final (int ancho, int alto) in [(360, 640), (411, 915)]) {
    testWidgets('se abre, cabe y sale como imagen a ${ancho}x$alto', (t) async {
      t.view.physicalSize = Size(ancho * 3, alto * 3);
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final m = carreraConDinero();
      m.currentFighter
        ..name = 'Juan Martín Prueba Larguísimo'
        ..nickname = 'El Huracán del Guadalquivir'
        ..wins = 14
        ..losses = 2
        ..kos = 9
        ..subs = 3
        ..titleWins = 2
        ..rank = 0
        ..socialMediaFollowers = 1250000;

      List<int>? salio;
      final antes = enviarTarjeta;
      addTearDown(() => enviarTarjeta = antes);
      enviarTarjeta = (png, origen) async => salio = png;

      await t.pumpWidget(MaterialApp(
        theme: AppTheme.theme,
        debugShowCheckedModeBanner: false,
        builder: enmarcada,
        home: Scaffold(
          body: Builder(
            builder: (c) => Center(
              child: TextButton(onPressed: () => abrirTarjetaDePeleador(c, DatosDeTarjeta.de(m)), child: const Text('abrir')),
            ),
          ),
        ),
      ));
      await t.tap(find.text('abrir'));
      // Las texturas de la figura se cargan de verdad.
      for (int i = 0; i < 20; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await t.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(TarjetaDePeleador), findsOneWidget);
      expect(t.takeException(), isNull);
      await foto(t, 'tarjeta', 'dialogo_$ancho');

      await t.tap(find.byKey(const Key('enviarTarjeta')));
      for (int i = 0; i < 20 && salio == null; i++) {
        await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
        await t.pump(const Duration(milliseconds: 50));
      }
      expect(salio, isNotNull);
      // La firma de un PNG.
      expect(salio!.sublist(1, 4), [0x50, 0x4E, 0x47]);
      if (hayCapturas) {
        Directory('build/capturas/tarjeta').createSync(recursive: true);
        File('build/capturas/tarjeta/imagen_$ancho.png').writeAsBytesSync(salio!);
      }

      await t.tap(find.byKey(const Key('cerrarTarjeta')));
      await t.pumpAndSettle();
      expect(find.byType(TarjetaDePeleador), findsNothing);
    });
  }
}
