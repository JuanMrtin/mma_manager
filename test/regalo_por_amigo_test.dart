// Petición del dueño (24-12-2026): por cada amigo invitado, tres segundas
// oportunidades. Una vez por amigo, y diez amigos como mucho.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mma_manager/amigos_screen.dart';
import 'package:mma_manager/compras.dart';
import 'package:mma_manager/cuenta.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    await Compras.instancia.reiniciar();
  });

  test('tres por amigo, una sola vez, y se guardan', () async {
    final c = Compras.instancia;
    expect(await c.regalarPorAmigo('AAAAAAA'), isTrue);
    expect(c.cuantos(Articulo.segunda), 3);
    expect(await c.regalarPorAmigo('AAAAAAA'), isFalse);
    expect(await c.regalarPorAmigo('BBBBBBB'), isTrue);
    expect(c.cuantos(Articulo.segunda), 6);
    await c.cargar();
    expect(c.cuantos(Articulo.segunda), 6);
    expect(await c.regalarPorAmigo('BBBBBBB'), isFalse);
  });

  testWidgets('al compararte con quien canjeó tu código, llegan; con otro, no', (t) async {
    final EstadoDeCuenta yo = (await t.runAsync(Cuenta.cargar))!;
    Future<void> comparar(PerfilPublico p) async {
      await t.pumpWidget(MaterialApp(home: ComparacionScreen(key: UniqueKey(), amigo: p)));
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
      await t.pump(const Duration(seconds: 6));
    }

    final otro = EstadoDeCuenta.nueva(20261224, Random(1)), amigo = EstadoDeCuenta.nueva(20261224, Random(2))..invitadoPor = yo.codigo;
    await comparar(otro.perfilPublico(20261224));
    expect(Compras.instancia.cuantos(Articulo.segunda), 0);
    await comparar(amigo.perfilPublico(20261224));
    expect(Compras.instancia.cuantos(Articulo.segunda), 3);
    await comparar(amigo.perfilPublico(20261224));
    expect(Compras.instancia.cuantos(Articulo.segunda), 3);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 10));
  });
}
