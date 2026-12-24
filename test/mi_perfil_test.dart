// Mi perfil, invitar y comparar, en pantalla (lib/mi_perfil_screen.dart y
// lib/amigos_screen.dart): se abre desde el menú, se canjea un código, se
// elige título, se compara pegando el código de un amigo y la creación ofrece
// la ventaja de salida. Lo de 360 dp en tres idiomas, en pantallas_360_test.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mma_manager/amigos_screen.dart';
import 'package:mma_manager/app_lang.dart';
import 'package:mma_manager/cuenta.dart';
import 'package:mma_manager/main.dart';
import 'package:mma_manager/mi_perfil_screen.dart';
import 'package:mma_manager/theme/app_theme.dart';
import 'package:mma_manager/traduccion/traducir.dart';
import 'package:mma_manager/widgets/kit.dart';

import 'ayudas/cuenta_llena.dart';

Future<void> _montar(WidgetTester t, Widget pantalla) async {
  t.view.physicalSize = const Size(360 * 3, 640 * 3);
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
  await t.pumpWidget(MaterialApp(debugShowCheckedModeBanner: false, theme: AppTheme.theme, home: pantalla));
  await t.pump(const Duration(milliseconds: 500));
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    Cuenta.olvidar();
    await setLang('es');
  });

  testWidgets('el menú abre Mi perfil y los logros nuevos se marcan vistos', (t) async {
    final e = await cuentaLlena(t);
    expect(e.sinVer, isNotEmpty);
    await _montar(t, const MainMenuScreen());
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await t.pump(const Duration(seconds: 1));
    expect(find.byKey(const Key('miPerfilDelMenu')), findsOneWidget);
    expect(find.byKey(const Key('logrosNuevosDelMenu')), findsOneWidget);
    await t.tap(find.byKey(const Key('miPerfilDelMenu')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('miPerfil')), findsOneWidget);
    expect(find.text('MAXIMILIANO FERNÁN'), findsWidgets);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump();
    expect(e.sinVer, isEmpty, reason: 'al abrir Mi perfil, los nuevos quedan vistos');
    // Los nuevos de esta visita se ven marcados en su grupo.
    final conAviso = t.widgetList<SeccionPlegable>(find.byType(SeccionPlegable, skipOffstage: false)).where((s) => s.aviso);
    expect(conAviso, isNotEmpty);
  });

  testWidgets('canjear el código de un amigo y lucir el título que da', (t) async {
    Cuenta.olvidar();
    final e = (await t.runAsync(Cuenta.cargar))!;
    final amigo = EstadoDeCuenta.nueva(20261218, Random(3));
    await _montar(t, const MiPerfilScreen());
    // Lo de abajo se construye fotograma a fotograma.
    await t.pumpAndSettle();
    await t.ensureVisible(find.byKey(const Key('canjearDesdePerfil')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('canjearDesdePerfil')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('campoCodigo')), codigoFormateado(amigo.codigo).toLowerCase());
    await t.tap(find.byKey(const Key('canjearCodigo')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump(const Duration(milliseconds: 300));
    expect(e.invitadoPor, amigo.codigo);
    expect(e.ventajasDisponibles, 1);
    // El aviso de la casa, no un SnackBar.
    expect(find.byType(SnackBar), findsNothing);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
    // El título Recomendado ya se puede lucir.
    await t.ensureVisible(find.byKey(const Key('titulo-recomendado')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('titulo-recomendado')));
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump();
    expect(e.tituloPuesto.id, 'recomendado');
    // Uno que no tienes no se pone.
    await t.tap(find.byKey(const Key('titulo-eterno')), warnIfMissed: false);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump();
    expect(e.tituloPuesto.id, 'recomendado');
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
  });

  testWidgets('comparar pegando el código de un amigo que canjeó el tuyo', (t) async {
    Cuenta.olvidar();
    final e = (await t.runAsync(Cuenta.cargar))!;
    final amigo = EstadoDeCuenta.nueva(20261218, Random(8))
      ..ponerAlias('Lucía')
      ..invitadoPor = e.codigo;
    amigo.anotar(const FotoDeCarrera(id: 'x', nombre: 'La Rayo', peleador: true, victorias: 30, derrotas: 1, cinturones: 3));
    await _montar(t, const CompararScreen());
    expect(find.byKey(const Key('tuQr')), findsOneWidget);
    await t.tap(find.byKey(const Key('pegarPerfil')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('campoPerfil')), textoDelPerfil(amigo.perfilPublico(20261218)));
    await t.tap(find.byKey(const Key('compararPegado')));
    await t.pumpAndSettle();
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('comparacion')), findsOneWidget);
    expect(find.text('Lucía'), findsWidgets);
    expect(find.byKey(const Key('amigoInvitado')), findsOneWidget);
    expect(e.amigosInvitados, 1);
    expect(e.ventajasDisponibles, 1);
    expect(t.takeException(), isNull);
  });

  testWidgets('un código mal copiado no abre nada', (t) async {
    Cuenta.olvidar();
    await t.runAsync(Cuenta.cargar);
    await _montar(t, const CompararScreen());
    await t.tap(find.byKey(const Key('pegarPerfil')));
    await t.pumpAndSettle();
    await t.enterText(find.byKey(const Key('campoPerfil')), 'BSM1.esto.nolees');
    await t.tap(find.byKey(const Key('compararPegado')));
    await t.pumpAndSettle();
    expect(find.byKey(const Key('comparacion')), findsNothing);
    await t.pump(const Duration(seconds: 5));
    await t.pumpAndSettle();
  });

  testWidgets('la creación ofrece la ventaja de salida si hay alguna', (t) async {
    Cuenta.olvidar();
    final e = (await t.runAsync(Cuenta.cargar))!;
    await _montar(t, const CharacterCreationScreen());
    await t.tap(find.text(traducir('CREAR MI PELEADOR')));
    await t.pump(const Duration(milliseconds: 500));
    expect(find.byKey(const Key('ventajaDeSalida')), findsNothing);
    e.ventajasConcedidas.add('canje');
    await _montar(t, const CharacterCreationScreen(key: ValueKey('con ventaja')));
    await t.tap(find.text(traducir('CREAR MI PELEADOR')));
    await t.pump(const Duration(milliseconds: 500));
    await t.scrollUntilVisible(find.byKey(const Key('ventajaDeSalida')), 200, scrollable: find.byType(Scrollable).first);
    expect(find.byKey(const Key('ventajaDeSalida')), findsOneWidget);
    await t.ensureVisible(find.byKey(const Key('usarVentaja')));
    await t.pumpAndSettle();
    await t.tap(find.byKey(const Key('usarVentaja')));
    await t.pump(const Duration(milliseconds: 300));
    expect(t.takeException(), isNull);
  });
}
